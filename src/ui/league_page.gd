class_name LeaguePage
extends RefCounted
## Table, own fixtures and the rival teams.


static func tone(t: Dictionary) -> Color:
	if int(t.get("id", -1)) == Game.ME:
		return Main.COLORS[int(App.game.s["color"])] if App.game else Main.COLORS[0]
	return Main.COLORS[(absi(str(t["name"]).hash()) / 7) % 6]


## Whoever calls himself a wolf wears a wolf.
const SIGNS: Dictionary = {"گرگ": 6, "عقاب": 1, "وولکان": 4, "سایه": 2, "شیر": 7, "نیزه": 9, "کلاغ": 1, "توفان": 11, "تیغ": 2, "آتش": 4, "زنجیر": 3, "سپر": 10, "مار": 8, "غول": 0, "ارواح": 11, "پنجه": 6, "خاندان": 5, "تاج": 3, "شاخ": 0, "دیوار": 5}


## Crest of any team. Rivals keep the same one for ever; free fighters show their face.
static func badge(t: Dictionary, size: int) -> Control:
	var s: Dictionary = App.game.s
	if int(t["id"]) == Game.ME:
		return Main.crest(int(s["emblem"]), int(s["color"]), size)
	if t["glads"].size() == 1:
		return UI.portrait(t["glads"][0], size)
	var h: int = absi(str(t["name"]).hash())
	var sign: int = h % Main.EMBLEMS
	for k: String in SIGNS:
		if str(t["name"]).begins_with(k):
			sign = SIGNS[k]
	return Main.crest(sign, (h / 7) % 6, size)


static func build(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var s: Dictionary = g.s
	box.add_child(Main.title(DB.c()["leagues"][int(s["league"]) - 1]["name"], "فصل %d" % s["season"]))
	if m.tabs("league", ["جدول", "جام", "برنامه‌ی من"], box) != 0:
		if m.sub["league"] == 1:
			_cup(m, box)
		else:
			_plan(box)
		return
	var t: Array = g.table()
	for i: int in t.size():
		var x: Dictionary = t[i]
		var mine: bool = int(x["id"]) == Game.ME
		var edge: Color = UI.GREEN if i < 2 and int(s["league"]) > 1 else UI.RED if i > 7 and int(s["league"]) < 5 else UI.LINE
		var p: PanelContainer = UI.panel(Color("3d2f14") if mine else UI.PANEL, 12, edge)
		var r: HBoxContainer = UI.row(12)
		var n: Label = UI.bright(str(i + 1), 30, UI.GOLD if i == 0 else edge.lightened(0.35), UI.TITLE)
		n.custom_minimum_size.x = 34
		r.add_child(n)
		r.add_child(badge(x, 58))
		if Fate.is_rival(g, g.s["teams"].find(x)):
			r.add_child(UI.icon("skull", 30))
		r.add_child(UI.wrap(x["name"], 24, UI.GOLD if mine else UI.SAND, UI.BOLD))
		r.add_child(UI.label("%d برد  %d باخت" % [x["w"], x["l"]], 19, UI.MUTED))
		var pt: Label = UI.bright(str(x["pts"]), 32, UI.GOLD, UI.TITLE)
		pt.custom_minimum_size.x = 48
		r.add_child(pt)
		p.add_child(r)
		if mine:
			box.add_child(p)
		else:
			box.add_child(UI.tap(p, func() -> void: _team(m, x)))
	box.add_child(UI.wrap("دو تیم اول بالا می‌روند و دو تیم آخر پایین. روی هر تیم بزن تا گلادیاتورهایش را ببینی.", 20, UI.MUTED))


## The road of a cup: today's pairs, own place, prizes.
static func _cup(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var c: Dictionary = g.s["cup"]
	var over: bool = int(c["round"]) >= 4
	var p: PanelContainer = UI.panel(Color("3d2f14"), 16, UI.GOLD.darkened(0.3))
	var h: VBoxContainer = UI.col(4)
	h.add_child(UI.label("جام تمام شد: جایگاه %d" % c["place"] if over else "تو: %s" % Cup.title(g), 30, UI.GOLD, UI.TITLE))
	h.add_child(UI.wrap("قهرمان %d سکه، %d الماس و یک وسیله‌ی کمیاب می‌برد. هر مرحله یک نفر؛ می‌توانی هر بار کس دیگری را بفرستی. بازنده‌ها برای جایگاه بهتر می‌جنگند." % [g.money(Cup.COINS[0]), Cup.GEMS[0]], 21, UI.SAND))
	var hr: HBoxContainer = UI.row(12)
	hr.add_child(UI.icon("trophy", 120))
	UI.grow(h)
	hr.add_child(h)
	p.add_child(hr)
	box.add_child(p)
	if over:
		for i: int in 16:
			var idx: int = c["line"][i]
			var r: HBoxContainer = UI.row(12)
			r.add_child(UI.label(str(i + 1), 24, UI.GOLD if i == 0 else UI.MUTED, UI.TITLE))
			r.add_child(UI.wrap(g.party(idx)["name"], 23, UI.GOLD if idx == 0 else UI.SAND, UI.BOLD))
			box.add_child(r)
		return
	var size: int = 16 >> int(c["round"])
	var l: Array = Cup.pairs(g)
	for i: int in l.size():
		if i * 2 % size == 0:
			var t: String = Cup.title(g, l[i][0])
			box.add_child(Main.title(t, "جدول اصلی" if i == 0 else ""))
		var pn: PanelContainer = UI.panel(Color("3d2f14") if 0 in l[i] else UI.PANEL, 12)
		var r: HBoxContainer = UI.row(8)
		for k: int in 2:
			if k == 0:
				r.add_child(badge(g.party(l[i][k]), 54))
			var n: Label = UI.wrap(g.party(l[i][k])["name"], 22, UI.GOLD if l[i][k] == 0 else UI.SAND, UI.BOLD)
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if k == 0 else HORIZONTAL_ALIGNMENT_LEFT
			r.add_child(n)
			if k == 0:
				r.add_child(UI.bright("×", 30, Color("ff6a4a"), UI.TITLE))
			else:
				r.add_child(badge(g.party(l[i][k]), 54))
		pn.add_child(r)
		box.add_child(pn if l[i] == [0] else UI.tap(pn, func() -> void: _team(m, g.party(l[i][0] if l[i][0] != 0 else l[i][1]))))


static func _plan(box: VBoxContainer) -> void:
	var g: Game = App.game
	for d: int in range(1, Game.DAYS + 1):
		var now: bool = d == int(g.s["sday"])
		var past: bool = d < int(g.s["sday"])
		var who: String = "جام حذفی"
		var note: String = "تک‌به‌تک"
		if not g.is_cup(d):
			for p: Array in g.s["fixtures"][g.round_of(d)]:
				if 0 in p:
					who = g.s["teams"][p[1 - p.find(0)]]["name"]
			note = HomePage.versus(g.size_of(d))
		var pn: PanelContainer = UI.panel(Color("3d2f14") if now else UI.PANEL.darkened(0.3) if past else UI.PANEL, 12)
		var r: HBoxContainer = UI.row(12)
		r.add_child(UI.label("روز %d" % d, 23, UI.GOLD if now else UI.MUTED, UI.BOLD))
		r.add_child(UI.icon("trophy" if g.is_cup(d) else "sword", 40))
		r.add_child(UI.wrap(who, 24, UI.MUTED if past else UI.GOLD if g.is_cup(d) else UI.SAND, UI.BOLD))
		r.add_child(UI.label(note, 21, UI.MUTED))
		pn.add_child(r)
		box.add_child(pn)


static func _team(m: Main, t: Dictionary) -> void:
	var b: VBoxContainer = m.pop(t["name"])
	for x: Dictionary in t["glads"]:
		var p: PanelContainer = UI.panel(UI.PANEL_2, 12)
		var r: HBoxContainer = UI.row(12)
		r.add_child(UI.portrait(x, 96))
		var c: VBoxContainer = UI.col(4)
		UI.grow(c)
		c.add_child(UI.label(Glad.full_name(x), 25, UI.SAND, UI.BOLD))
		c.add_child(UI.label("%s، قدرت %d، %d برد" % [DB.c()["classes"][x["cls"]]["name"], Glad.power(x), x["wins"]], 20, UI.MUTED))
		r.add_child(c)
		p.add_child(r)
		b.add_child(UI.tap(p, func() -> void: TeamPage.open(m, x, true)))
