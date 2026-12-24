class_name BoutPage
extends RefCounted
## Training bouts: choosing, preparing, fighting.

const BOUT_FACE: Dictionary = {
	"wolves": "beast_wolf", "bear": "beast_bear", "lions": "beast_lion", "hunt": "beast_lion", "rookies": "gaul_rookie",
	"pros": "nubian_brute",
}


static func cycle(o: Dictionary, key: String, list: Array, name: String, redraw: Callable, mixed: bool = false) -> Control:
	var at: int = 0
	for i: int in list.size():
		if o[key] == list[i][0]:
			at = i
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", Plate.of("dark", 9))
	var c: VBoxContainer = UI.col(0)
	for t: Array in [[name, 16, UI.MUTED, UI.TEXT], ["متفاوت" if mixed else list[at][1], 20, UI.GOLD, UI.BOLD]]:
		var l: Label = UI.label(t[0], t[1], t[2], t[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
	p.add_child(c)
	return UI.tap(p, func() -> void:
		o[key] = list[(at + 1) % list.size()][0]
		redraw.call())


static func swap(m: Main, i: int, redraw: Callable) -> void:
	var g: Game = App.game
	var b: VBoxContainer = m.pop("چه کسی بجنگد؟", redraw)
	if g.size_today() > 1 and int(g.s["lineup"][i]) != 0:
		b.add_child(UI.button("کسی را نفرست؛ جا خالی بماند", func() -> void:
			var no: String = g.place(i, 0)
			if no != "":
				m.toast(no, true)
			else:
				m.close(), "dark", 22))
	for x: Dictionary in g.s["glads"]:
		if x["id"] in g.s["lineup"] or not g.can_fight(x):
			continue
		b.add_child(UI.tap(TeamPage.card(x), func() -> void:
			g.place(i, x["id"])
			m.close()))
	if b.get_child_count() == 0:
		b.add_child(UI.wrap("نیمکت خالی است؛ کس دیگری نمی‌تواند بجنگد.", 23, UI.MUTED))


static func bouts(m: Main) -> void:
	var g: Game = App.game
	if Clock.phase(g) == "wait" and Clock.left(g, g.my_pair()) < 300:
		m.toast("نبرد اصلی نزدیک است. تمرین بماند برای بعدش.", true)
		return
	var box: VBoxContainer = m.pop("نبرد تمرینی")
	box.add_child(UI.wrap(
		"تمرین امروز انجام شد. فردا دوباره." if Bout.done_today(g) else "روزی یک بار. با هر سطح شهرت یک نبرد تازه باز می‌شود. زخم و مرگ واقعی است.",
		22,
		UI.MUTED
	))
	for d: Dictionary in Bout.list():
		var on: bool = Bout.open(g, d)
		var p: PanelContainer = UI.plate("panel" if on else "panel_dim", 14)
		var r: HBoxContainer = UI.row(14)
		var pic: Control
		if d["id"] == "own" or not BOUT_FACE.has(d["id"]):
			pic = Main.medal("dummy", 128, Callable())
		else:
			pic = UI.portrait({"face": BOUT_FACE[d["id"]], "name": d["name"]}, 128, UI.RED.lightened(0.2) if on else Color("6b5a48"))
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if not on:
			pic.modulate = Color(0.35, 0.32, 0.3)
		r.add_child(pic)
		var c: VBoxContainer = UI.col(3)
		UI.grow(c)
		c.add_child(UI.label(d["name"], 27, UI.SAND if on else UI.MUTED, UI.BOLD))
		c.add_child(UI.wrap(d["desc"], 20, UI.MUTED))
		if on:
			c.add_child(UI.wrap(d["note"], 20, UI.GOLD, UI.BOLD))
			if not Bout.done_today(g):
				var b: Button = UI.button("آماده شو: %d" % Bout.cost(g, d), func() -> void:
					m.close_all()
					prepare(m, d), "green", 23, "coin")
				b.custom_minimum_size.y = 62
				b.disabled = Bout.cost(g, d) > int(g.s["coins"])
				c.add_child(b)
		else:
			var f: HBoxContainer = UI.row(8)
			f.add_child(UI.icon("lock", 30))
			f.add_child(UI.grow(UI.bar(float(Renown.top(g)) / float(Renown.SCHOOL[int(d["level"]) - 1]), UI.GOLD, 16)))
			f.add_child(UI.label("سطح %d مدرسه" % d["level"], 19, UI.SAND, UI.BOLD))
			c.add_child(f)
		r.add_child(c)
		p.add_child(r)
		box.add_child(p)


static func prepare(m: Main, d: Dictionary) -> void:
	var g: Game = App.game
	var own: bool = d["id"] == "own"
	var picked: Array = [[], []]
	var wooden: Array = [false]
	var box: VBoxContainer = m.pop(d["name"], m.refresh)
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(box)
		if own:
			box.add_child(UI.wrap("برای هر طرف یک یا دو نفر انتخاب کن. هر بار که روی کسی بزنی، طرفش عوض می‌شود.", 22, UI.MUTED))
			var w: Button = UI.button("شمشیر چوبی: کسی نمی‌میرد، نصف تمرین" if wooden[0] else "سلاح واقعی: خطر مرگ دارد، تمرین کامل", func() -> void:
				wooden[0] = not wooden[0]
				draw[0].call(), "dark", 21, "shield" if wooden[0] else "sword")
			box.add_child(w)
		else:
			var f: HFlowContainer = UI.flow(8)
			for w: Array in Bout.enemies(g, d):
				var n: Dictionary = {}
				for x: Dictionary in w:
					n[x["name"] if x.has("beast") else "گلادیاتور"] = int(n.get(x["name"] if x.has("beast") else "گلادیاتور", 0)) + 1
				for k: String in n:
					f.add_child(UI.chip("%d %s" % [n[k], k], UI.PANEL_2, UI.SAND, 20))
			box.add_child(f)
			box.add_child(UI.wrap("تا %d نفر بفرست. بعد از هر دسته می‌پرسند بس است یا ادامه. زخم، خستگی و مرگ مثل نبرد واقعی است." % d["max"], 22, UI.MUTED))
		var free: Array = Bout.ready(g)
		if free.size() < (2 if own else 1):
			box.add_child(UI.wrap("کسی نمانده: ترکیب امروز، خسته‌ها و کسانی که امروز جنگیده‌اند نمی‌توانند بیایند.", 23, UI.RED.lightened(0.3)))
		for x: Dictionary in free:
			var at: int = 0 if x in picked[0] else 1 if x in picked[1] else -1
			var card: PanelContainer = TeamPage.card(x)
			card.add_theme_stylebox_override("panel", Plate.of("panel_gold" if at == 0 else "panel_red" if at == 1 else "panel", 12))
			box.add_child(UI.tap(card, func() -> void:
				var next: int = at + 1
				picked[0].erase(x)
				picked[1].erase(x)
				while next < (2 if own else 1) and picked[next].size() >= int(d["max"]):
					next += 1
				if next < (2 if own else 1):
					picked[next].append(x)
				draw[0].call()))
		var go: Button = UI.button("دروازه را باز کنید", func() -> void:
			m.close()
			bout(m, d, picked[0], picked[1], wooden[0]), "gold", 30, "sword")
		go.disabled = picked[0].is_empty() or own and picked[1].is_empty()
		box.add_child(go)
	draw[0].call()


static func bout(m: Main, d: Dictionary, a: Array, z: Array, wooden: bool) -> void:
	if m.has_meta("night"):
		return
	var g: Game = App.game
	var ids: Callable = func(l: Array) -> Array: return l.map(func(x: Dictionary) -> int: return int(x["id"]))
	g.s["live"] = {"bout": d["id"], "a": ids.call(a), "z": ids.call(z), "wooden": wooden}
	App.save()
	var b: Battle = Bout.battle(g, d, a, z, wooden)
	FightFlow.play(m, b, 0, false, {"level": Venue.mine(g), "name": Venue.NAMES[Venue.mine(g) - 1], "note": "نبرد تمرینی در خانه"}, func(dead: Array) -> Callable:
		g.s.erase("live")
		var out: Dictionary = Bout.apply(g, d, b, dead)
		return func() -> void: FightFlow.result(m, b, 0, dead, out, d["id"] == "own"))
