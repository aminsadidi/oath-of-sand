class_name HomePage
extends RefCounted
## Today: guide, event, own fight, other fights to watch, end of the day.

const STYLES: Array = [["def", "محتاط"], ["bal", "متعادل"], ["aggr", "بی‌پروا"]]
const TARGETS: Array = [["near", "نزدیک‌ترین"], ["weak", "ضعیف‌ترین"], ["strong", "قوی‌ترین"]]
const YIELDS: Array = [[0, "تا آخر"], [15, "نزدیک مرگ"], [35, "زودتر"]]
const ROWS: Array = [["front", "جلو"], ["back", "عقب"]]


static func build(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	_guide(m, box)
	if not g.s["event"].is_empty():
		_event(m, box)
	_fight(m, box)
	_others(m, box)
	box.add_child(UI.button("پایان روز", func() -> void:
		if not g.my_pair().is_empty() and not g.is_played(g.my_pair()):
			m.ask("هنوز نجنگیده‌ای", "اگر روز را تمام کنی، تیمت بدون دستورهای تو می‌جنگد.", "باشد، تمامش کن", func() -> void: _end(m))
		else:
			_end(m), "dark", 28, "clock"))
	box.add_child(Main.title("روزنامه‌ی میدان"))
	for n: Dictionary in g.s["news"].slice(0, 5):
		box.add_child(UI.wrap("روز %d: %s" % [n["day"], n["t"]], 21, UI.MUTED))


static func _guide(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var i: int = g.s["tut"]
	if i >= Game.STEPS.size():
		return
	var p: PanelContainer = UI.panel(Color("3d2f14"), 16, UI.GOLD.darkened(0.3))
	var r: HBoxContainer = UI.row(12)
	var c: VBoxContainer = UI.col(2)
	UI.grow(c)
	c.add_child(UI.label("قدم %d از %d" % [i + 1, Game.STEPS.size()], 19, UI.GOLD, UI.BOLD))
	c.add_child(UI.wrap(Game.STEPS[i][0], 24, UI.SAND, UI.BOLD))
	r.add_child(c)
	var b: Button
	if g.step_done():
		b = UI.button("+۲۵ سکه", func() -> void:
			g.claim_step()
			App.sfx("coins")
			m.refresh(), "gold", 23)
	else:
		b = UI.button("برو", func() -> void: m.go(Game.STEPS[i][1]), "dark", 23)
	b.custom_minimum_size = Vector2(140, 64)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.add_child(b)
	p.add_child(r)
	box.add_child(p)


static func _event(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var e: Dictionary = g.event_def()
	var p: PanelContainer = UI.panel(Color("33211a"), 18, UI.RED)
	var c: VBoxContainer = UI.col(12)
	var pic: String = "res://assets/art/events/%s.webp" % e.get("art", "")
	if ResourceLoader.exists(pic):
		var t: TextureRect = TextureRect.new()
		t.texture = load(pic)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.custom_minimum_size.y = 240
		c.add_child(t)
	c.add_child(UI.label(e["title"], 32, UI.GOLD, UI.TITLE))
	c.add_child(UI.wrap(g.event_text(e["text"]), 24))
	for i: int in e["choices"].size():
		var cost: int = g.event_cost(i)
		var t: String = g.event_text(e["choices"][i]["t"]) + (" (%d سکه)" % cost if cost > 0 else "")
		var b: Button = UI.button(t, func() -> void:
			var lines: Array = g.choose_event(i)
			var d: VBoxContainer = m.pop(e["title"], m.refresh)
			for k: int in lines.size():
				d.add_child(UI.wrap(lines[k], 25 if k == 0 else 22, UI.SAND if k == 0 else UI.GOLD))
			d.add_child(UI.button("ادامه", m.close, "gold")), "dark", 24)
		b.disabled = cost > int(g.s["coins"])
		c.add_child(b)
	p.add_child(c)
	box.add_child(p)


static func _fight(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var pair: Array = g.my_pair()
	var p: PanelContainer = UI.panel(UI.PANEL, 18, UI.GOLD.darkened(0.25))
	var c: VBoxContainer = UI.col(14)
	p.add_child(c)
	box.add_child(p)
	if pair.is_empty():
		c.add_child(UI.label("امروز استراحت است", 32, UI.GOLD, UI.TITLE))
		c.add_child(UI.wrap("فصل تمام شد. روز را تمام کن تا جدول بسته شود و جایزه‌ات را بگیری.", 23, UI.MUTED))
		return
	var foe: Dictionary = g.s["teams"][pair[1 - pair.find(0)]]
	c.add_child(Main.title("نبرد امروز", "ساعت %d" % g.hour_of(pair)))
	if g.is_played(pair):
		var r: Dictionary = g.s["played"].filter(func(x: Dictionary) -> bool: return x["pair"] == pair)[0]
		var won: bool = pair[r["winner"]] == 0
		c.add_child(UI.wrap(("«%s» را شکست دادی!" if won else "به «%s» باختی. فردا روز دیگری است.") % foe["name"], 26, UI.GREEN if won else UI.MUTED, UI.BOLD))
		return
	var r: HBoxContainer = UI.row(10)
	r.add_child(_side(g.side_team(0), "جایگاه %d" % g.rank_of(Game.ME)))
	var vs: Label = UI.label("×", 40, UI.RED, UI.TITLE)
	r.add_child(vs)
	r.add_child(_side(g.side_team(pair[1 - pair.find(0)]), "جایگاه %d" % g.rank_of(int(foe["id"]))))
	c.add_child(r)
	if not g.can_field():
		c.add_child(UI.wrap("برای جنگیدن سه نفر سرپا لازم داری. یک گلادیاتور بخر یا بگذار استراحت کنند.", 22, UI.RED.lightened(0.3)))
		return
	c.add_child(UI.button("برو به میدان", func() -> void: _tactics(m, pair), "gold", 32, "sword"))


static func _side(t: Dictionary, note: String) -> Control:
	var c: VBoxContainer = UI.col(6)
	UI.grow(c)
	var n: Label = UI.label(t["name"], 24, UI.SAND, UI.BOLD)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.clip_text = true
	c.add_child(n)
	var r: HBoxContainer = UI.row(6)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	var pw: int = 0
	for g: Dictionary in t["glads"]:
		r.add_child(UI.portrait(g, 88))
		pw += Glad.power(g)
	c.add_child(r)
	var l: Label = UI.label("%s   قدرت %d" % [note, pw / maxi(1, t["glads"].size())], 19, UI.MUTED)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(l)
	return c


static func _others(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var l: Array = g.today().filter(func(p: Array) -> bool: return not (0 in p))
	if l.is_empty():
		return
	box.add_child(Main.title("نبردهای دیگر امروز", "تماشا کن"))
	for p: Array in l:
		var pn: PanelContainer = UI.panel(UI.PANEL, 12)
		var r: HBoxContainer = UI.row(10)
		var a: String = g.s["teams"][p[0]]["name"]
		var b: String = g.s["teams"][p[1]]["name"]
		var t: Label = UI.wrap("%s × %s" % [a, b], 23, UI.SAND, UI.BOLD)
		r.add_child(t)
		if g.is_played(p):
			var w: Dictionary = g.s["played"].filter(func(x: Dictionary) -> bool: return x["pair"] == p)[0]
			r.add_child(UI.label("برد %s" % (a if w["winner"] == 0 else b), 20, UI.MUTED))
		else:
			var bt: Button = UI.button("تماشا", func() -> void: _open(m, p, true), "dark", 21, "eye")
			bt.custom_minimum_size = Vector2(150, 58)
			r.add_child(bt)
		pn.add_child(r)
		box.add_child(pn)


# ------------------------------------------------------------------ before the fight

static func _tactics(m: Main, pair: Array) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop("ترکیب و دستورها", m.refresh)
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(box)
		g.fix_lineup()
		for i: int in g.s["lineup"].size():
			var x: Dictionary = g.glad(g.s["lineup"][i])
			var p: PanelContainer = UI.panel(UI.PANEL_2, 12)
			var c: VBoxContainer = UI.col(8)
			var h: HBoxContainer = UI.row(10)
			h.add_child(UI.portrait(x, 76))
			var tx: VBoxContainer = UI.col(0)
			UI.grow(tx)
			tx.add_child(UI.label(x["name"], 26, UI.SAND, UI.BOLD))
			tx.add_child(UI.label("%s   قدرت %d   انرژی %d" % [DB.c()["classes"][x["cls"]]["name"], Glad.power(x), x["energy"]], 19, UI.MUTED))
			h.add_child(tx)
			var sw: Button = UI.button("عوضش کن", func() -> void: _swap(m, i, draw[0]), "dark", 20)
			sw.custom_minimum_size = Vector2(130, 58)
			h.add_child(sw)
			c.add_child(h)
			var o: Dictionary = g.s["orders"][i]
			var r: HBoxContainer = UI.row(8)
			for k: Array in [["style", STYLES, "شیوه"], ["target", TARGETS, "هدف"], ["yield", YIELDS, "تسلیم"], ["row", ROWS, "جا"]]:
				r.add_child(UI.grow(_cycle(o, k[0], k[1], k[2], draw[0])))
			c.add_child(r)
			p.add_child(c)
			box.add_child(p)
		box.add_child(UI.button("شروع نبرد", func() -> void:
			m.close()
			_open(m, pair, false), "gold", 32, "sword"))
	draw[0].call()


static func _cycle(o: Dictionary, key: String, list: Array, name: String, redraw: Callable) -> Control:
	var at: int = 0
	for i: int in list.size():
		if o[key] == list[i][0]:
			at = i
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.box(UI.PANEL, 10, UI.LINE, 8))
	var c: VBoxContainer = UI.col(0)
	for t: Array in [[name, 16, UI.MUTED, UI.TEXT], [list[at][1], 20, UI.GOLD, UI.BOLD]]:
		var l: Label = UI.label(t[0], t[1], t[2], t[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
	p.add_child(c)
	return UI.tap(p, func() -> void:
		o[key] = list[(at + 1) % list.size()][0]
		redraw.call())


static func _swap(m: Main, i: int, redraw: Callable) -> void:
	var g: Game = App.game
	var b: VBoxContainer = m.pop("چه کسی بجنگد؟", redraw)
	for x: Dictionary in g.s["glads"]:
		if x["id"] in g.s["lineup"] or not g.can_fight(x):
			continue
		b.add_child(UI.tap(TeamPage.card(x), func() -> void:
			g.s["lineup"][i] = x["id"]
			m.close()))
	if b.get_child_count() == 0:
		b.add_child(UI.wrap("نیمکت خالی است؛ کس دیگری نمی‌تواند بجنگد.", 23, UI.MUTED))


# ------------------------------------------------------------------ the fight and after

static func _open(m: Main, pair: Array, watching: bool) -> void:
	var g: Game = App.game
	var b: Battle = g.make_battle(pair)
	var me: int = maxi(0, pair.find(0))
	m._frame.visible = false
	var s: BattleScreen = BattleScreen.open(b, me, int(g.s["league"]), watching)
	s.closed.connect(func(_r: Dictionary) -> void:
		m._frame.visible = true
		s.queue_free()
		if watching:
			_apply(m, pair, b, {}, true)
		else:
			_verdict(m, pair, b))
	m.add_child(s)


## The crowd decides about the fallen. Begging takes a little of the danger away.
static func _verdict(m: Main, pair: Array, b: Battle) -> void:
	var g: Game = App.game
	var me: int = pair.find(0)
	var fallen: Array = b.units.filter(func(u: Battle.Unit) -> bool: return u.side == me and g.death_risk(b, u) > 0)
	if fallen.is_empty():
		_apply(m, pair, b, {}, false)
		return
	var mercy: Dictionary = {}
	var left: Array = [12]
	var box: VBoxContainer = m.pop("مردم رأی می‌دهند", Callable(), false)
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(box)
		box.add_child(UI.wrap("انگشت شست بالا یا پایین؟ از مردم بخواه ببخشندشان. %d بار دیگر می‌توانی فریاد بزنی." % left[0], 23, UI.MUTED))
		for u: Battle.Unit in fallen:
			var risk: int = g.death_risk(b, u, int(mercy.get(u.i, 0)))
			var p: PanelContainer = UI.panel(UI.PANEL_2, 14)
			var r: HBoxContainer = UI.row(12)
			r.add_child(UI.portrait(u.g, 110))
			var c: VBoxContainer = UI.col(6)
			UI.grow(c)
			c.add_child(UI.label(Glad.full_name(u.g), 26, UI.SAND, UI.BOLD))
			c.add_child(UI.label("خطر مرگ: %d٪" % risk, 24, UI.RED.lightened(0.35), UI.BOLD))
			c.add_child(UI.bar(risk / 45.0, UI.RED, 12))
			r.add_child(c)
			var bt: Button = UI.button("ببخشید!", func() -> void:
				left[0] -= 1
				mercy[u.i] = mini(10, int(mercy.get(u.i, 0)) + 1)
				draw[0].call(), "gold", 24)
			bt.custom_minimum_size.x = 150
			bt.disabled = left[0] <= 0 or int(mercy.get(u.i, 0)) >= 10
			r.add_child(bt)
			p.add_child(r)
			box.add_child(p)
		box.add_child(UI.button("سرنوشت معلوم شود", func() -> void:
			m.close()
			_apply(m, pair, b, mercy, false), "dark", 28))
	draw[0].call()


static func _apply(m: Main, pair: Array, b: Battle, mercy: Dictionary, watching: bool) -> void:
	var g: Game = App.game
	var dead: Array = g.verdict(b, mercy)
	var out: Dictionary = g.apply_battle(pair, b, dead)
	App.save()
	if watching:
		m.refresh()
		m.toast("«%s» برنده شد." % b.teams[b.winner]["name"])
		return
	var me: int = pair.find(0)
	App.sfx("win" if out["win"] else "lose", -4.0)
	var box: VBoxContainer = m.pop("پیروزی!" if out["win"] else "شکست", m.refresh)
	box.add_child(UI.money(int(out["coins"]), "coin", 34))
	for u: Battle.Unit in b.units:
		if u.side != me:
			continue
		var gone: bool = u.i in dead
		var p: PanelContainer = UI.panel(UI.PANEL_2, 12)
		var r: HBoxContainer = UI.row(12)
		var pt: Control = UI.portrait(u.g, 84)
		if gone:
			pt.modulate = Color(0.35, 0.3, 0.3)
		r.add_child(pt)
		var c: VBoxContainer = UI.col(2)
		UI.grow(c)
		c.add_child(UI.label(Glad.full_name(u.g), 25, UI.SAND, UI.BOLD))
		var how: String = "روی شن ماند. یادش گرامی." if gone else "مردم بخشیدندش." if u.i in dead or u.out == "down" else "تسلیم شد." if u.out == "yield" else "سرپا ماند."
		c.add_child(UI.wrap(how, 21, UI.RED.lightened(0.3) if gone else UI.MUTED))
		r.add_child(c)
		r.add_child(UI.label("ضربه %d" % int(u.dealt), 21, UI.GOLD, UI.BOLD))
		p.add_child(r)
		box.add_child(p)
	for n: String in out["notes"]:
		box.add_child(UI.wrap("• " + n, 21, UI.SAND))
	box.add_child(UI.button("برگشت به مدرسه", m.close, "gold"))


static func _end(m: Main) -> void:
	var g: Game = App.game
	g.end_day()
	App.save()
	var after: Callable = func() -> void: m.go("home")
	if not g.s["season_end"].is_empty():
		var e: Dictionary = g.s["season_end"]
		g.s["season_end"] = {}
		after = func() -> void: _season(m, e)
	var box: VBoxContainer = m.pop("شب روز %d" % (int(g.s["day"]) - 1), after)
	for r: Dictionary in g.s["report"]:
		var h: HBoxContainer = UI.row(12)
		h.add_child(UI.icon(r["i"], 30))
		h.add_child(UI.wrap(r["t"], 22))
		box.add_child(h)
	box.add_child(UI.button("صبح شد", m.close, "gold"))


static func _season(m: Main, e: Dictionary) -> void:
	App.sfx("win" if int(e["rank"]) <= 5 else "lose", -4.0)
	var box: VBoxContainer = m.pop("پایان فصل %d" % e["season"], func() -> void: m.go("home"))
	box.add_child(UI.label("جایگاه %d از ۱۰" % e["rank"], 44, UI.SAND, UI.TITLE))
	var up: int = int(e["old"]) - int(e["new"])
	var ln: String = DB.c()["leagues"][int(e["new"]) - 1]["name"]
	box.add_child(UI.wrap("به %s صعود کردی! حریف‌ها قوی‌ترند، جایزه‌ها هم بزرگ‌ترند." % ln if up > 0 else "به %s سقوط کردی. دوباره می‌سازیمش." % ln if up < 0 else "در %s ماندی." % ln, 25, UI.GREEN if up > 0 else UI.MUTED, UI.BOLD))
	box.add_child(UI.wrap("قهرمان: «%s»" % e["champion"], 23))
	var r: HBoxContainer = UI.row(24)
	r.add_child(UI.money(int(e["coins"]), "coin", 30))
	r.add_child(UI.money(int(e["gems"]), "gem", 30))
	box.add_child(r)
	box.add_child(UI.button("فصل تازه", m.close, "gold"))
