class_name GoalView
extends RefCounted
## Missions and honours: cards with a goal, a bar and a prize.


## The three open missions as small cards over the yard. A finished one glows; one tap takes the prize.
static func missions(m: Main, box: VBoxContainer) -> void:
	var r: HBoxContainer = UI.row(8)
	for x: Dictionary in Quest.open(App.game):
		var p: PanelContainer = UI.plate("panel_gold" if x["ready"] else "panel", 10)
		p.custom_minimum_size = Vector2(0, 150)
		var c: VBoxContainer = UI.col(3)
		var h: HBoxContainer = UI.row(4)
		h.add_child(UI.icon(x["icon"], 38))
		var gap: Control = UI.grow(Control.new())
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(gap)
		h.add_child(UI.label(str(x["coins"]), 22, UI.GOLD, UI.BOLD))
		h.add_child(UI.icon("coin", 28))
		c.add_child(h)
		var t: Label = UI.wrap(x["text"], 19, UI.SAND, UI.BOLD)
		t.size_flags_vertical = Control.SIZE_EXPAND_FILL
		t.max_lines_visible = 2
		c.add_child(t)
		if x["ready"]:
			var ok: Label = UI.bright("جایزه را بگیر", 20, UI.GOLD)
			ok.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(ok)
			Fx.pulse(ok, 1.06)
		else:
			var b: HBoxContainer = UI.row(6)
			b.add_child(UI.grow(UI.bar(float(x["have"]) / float(x["need"]), UI.GOLD, 12)))
			b.add_child(UI.label("%d/%d" % [x["have"], x["need"]], 17, UI.MUTED, UI.BOLD))
			c.add_child(b)
		p.add_child(c)
		r.add_child(UI.tap(UI.grow(p), func() -> void:
			if x["ready"]:
				_claim(m, x["n"])
				m.refresh()
			else:
				goals(m)))
	for q: Node in r.get_children():
		(q as Control).size_flags_stretch_ratio = 1.0
	box.add_child(r)


## The three open missions.
static func goals(m: Main) -> void:
	var box: VBoxContainer = m.pop("مأموریت‌ها", m.refresh)
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		var g: Game = App.game
		UI.clear(box)
		for x: Dictionary in Quest.open(g):
			var p: Control = _goal(x["text"], x["have"], x["need"], str(x["coins"]), "coin", false, func() -> void:
				_claim(m, x["n"])
				draw[0].call(), "+%d الماس" % x["gems"] if int(x["gems"]) > 0 else "", x["icon"], func() -> void:
				m.close_all()
				if x["page"] != "home":
					m.go(x["page"]))
			box.add_child(p)
		box.add_child(UI.wrap("جایزه را که بگیری، مأموریت بعدی جایش می‌آید.", 20, UI.MUTED))
	draw[0].call()


static func _goal(
	text: String, have: int, need: int, prize: String, icon: String, done: bool, call: Callable, note: String = "",
	pic: String = "", way: Callable = Callable()
) -> Control:
	var ready: bool = have >= need and not done
	var p: PanelContainer = UI.plate("panel_gold" if ready else "panel_dim" if done else "panel", 14)
	var r: HBoxContainer = UI.row(12)
	if pic != "":
		r.add_child(UI.icon(pic, 62))
	var c: VBoxContainer = UI.col(5)
	UI.grow(c)
	c.add_child(UI.wrap(text, 24, UI.MUTED if done else UI.SAND, UI.BOLD))
	var b: HBoxContainer = UI.row(8)
	b.add_child(UI.grow(UI.bar(float(have) / float(need), UI.GREEN if have >= need else UI.GOLD, 16)))
	b.add_child(UI.label("%d / %d" % [mini(have, need), need], 19, UI.MUTED, UI.BOLD))
	c.add_child(b)
	if note != "":
		c.add_child(UI.label(note, 18, UI.MUTED))
	r.add_child(c)
	if done:
		r.add_child(UI.icon("laurel", 62))
	else:
		if way.is_valid() and not ready:          # not done yet: what it pays, and the way there
			var v: VBoxContainer = UI.col(4)
			v.alignment = BoxContainer.ALIGNMENT_CENTER
			var w: HBoxContainer = UI.row(6)
			w.alignment = BoxContainer.ALIGNMENT_CENTER
			w.add_child(UI.label(prize, 22, UI.GOLD, UI.BOLD))
			w.add_child(UI.icon(icon, 30))
			v.add_child(w)
			var go: Button = UI.button("برو", way, "dark", 22)
			go.custom_minimum_size = Vector2(134, 58)
			v.add_child(go)
			r.add_child(v)
			p.add_child(r)
			return p
		var bt: Button = UI.button(prize, call, "gold", 25, icon)
		bt.custom_minimum_size = Vector2(134, 66)
		bt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bt.disabled = not ready
		if ready:
			Fx.pulse(bt)
		r.add_child(bt)
	p.add_child(r)
	return p


static func _claim(m: Main, n: int) -> void:
	var r: Dictionary = Quest.claim(App.game, n)
	if r.is_empty():
		return
	App.sfx("coins")
	m.reward("coin")
	if int(r["gems"]) > 0:
		App.sfx("gem")
		m.reward("gem")
	App.save()
	m._top()


static func _near(x: Dictionary) -> float:
	return -1.0 if x["full"] else minf(1.0, float(x["have"]) / float(x["need"]))


## Lasting honours, shown in the hall of memory.
static func honours(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var l: Array = Fate.honours(g)
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _near(a) > _near(b))
	for x: Dictionary in l:
		box.add_child(_goal("%s  %s" % [x["name"], "★".repeat(int(x["step"]))], int(x["have"]), int(x["need"]), str(x["gems"]), "gem", x["full"], func() -> void:
			Fate.claim_honour(g, x["id"])
			App.sfx("gem")
			m.reward("gem")
			App.save()
			m.refresh(), x["text"]))
