class_name NightView
extends RefCounted
## The evening report, the cup and the end of the season.


## The day in three heaps: the purse, the people (one card each), the school.
static func night(g: Game, box: VBoxContainer) -> void:
	var days: Array = g.s["books"]["days"]
	var by: int = int(days.back()[1]) - int(days[-2][1]) if days.size() > 1 else 0
	var purse: Array = []
	var school: Array = []
	var people: Dictionary = {}
	for r: Dictionary in g.s["report"]:
		var x: Dictionary = g.glad(int(r.get("who", 0)))
		if not x.is_empty():
			people[int(x["id"])] = people.get(int(x["id"]), []) + [r]
		elif r["i"] == "coin":
			purse.append(r)
		else:
			school.append(r)
	var p: PanelContainer = UI.plate("panel_gold", 16)
	var c: VBoxContainer = UI.col(6)
	var h: HBoxContainer = UI.row(12)
	h.add_child(UI.icon("moon", 76))
	var v: VBoxContainer = UI.grow(UI.col(-4))
	v.add_child(UI.label("خزانه، نسبت به دیشب", 20, Color("d3b78e")))
	v.add_child(UI.bright("%s%d سکه" % ["+" if by > 0 else "−" if by < 0 else "", absi(by)], 36, Color("a8dc78") if by >= 0 else Color("ff9a80"), UI.TITLE))
	h.add_child(v)
	c.add_child(h)
	for r: Dictionary in purse:
		c.add_child(UI.wrap(r["t"], 20, Color("e8d3a8")))
	p.add_child(c)
	box.add_child(p)
	if not school.is_empty():
		box.add_child(Main.title("مدرسه"))
		var sp: PanelContainer = UI.plate("panel", 14)
		var sc: VBoxContainer = UI.col(8)
		for r: Dictionary in school:
			var q: HBoxContainer = UI.row(12)
			q.add_child(UI.icon(r["i"], 40))
			var l: Label = UI.wrap(r["t"], 21)
			l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			q.add_child(l)
			sc.add_child(q)
			if r != school.back():
				sc.add_child(FightFlow.line())
		sp.add_child(sc)
		box.add_child(sp)
	if not people.is_empty():
		box.add_child(Main.title("آدم‌ها"))
	for id: int in people:
		var bad: bool = people[id].any(func(r: Dictionary) -> bool: return r["i"] == "skull")
		var pp: PanelContainer = UI.plate("panel", 10, Color("c4452f") if bad else Color.TRANSPARENT)
		var q: HBoxContainer = UI.row(12)
		q.add_child(UI.portrait(g.glad(id), 74))
		var l: VBoxContainer = UI.grow(UI.col(2))
		l.alignment = BoxContainer.ALIGNMENT_CENTER
		for r: Dictionary in people[id]:
			var w: HBoxContainer = UI.row(8)
			w.add_child(UI.wrap(r["t"], 21))
			w.add_child(UI.icon(r["i"], 30))
			l.add_child(w)
		q.add_child(l)
		pp.add_child(q)
		box.add_child(pp)


## What waits in the morning: the rival, the sky, and who is in no shape for it.
static func tomorrow(g: Game) -> Control:
	var pair: Array = g.my_pair()
	var p: PanelContainer = UI.plate("panel_red", 14)
	var c: VBoxContainer = UI.col(8)
	p.add_child(c)
	c.add_child(UI.label("فردا", 21, UI.GOLD, UI.BOLD))
	if not pair.is_empty():
		var foe: Dictionary = g.party(pair[1 - pair.find(0)])
		var h: HBoxContainer = UI.row(14)
		h.add_child(LeaguePage.badge(foe, 92))
		var v: VBoxContainer = UI.col(0)
		UI.grow(v)
		v.add_child(UI.wrap(foe["name"], 26, UI.SAND, UI.BOLD))
		v.add_child(UI.label("جام حذفی، تک‌به‌تک" if g.is_cup() else "نبرد لیگ، %d به %d" % [g.size_today(), g.size_today()], 20, UI.MUTED))
		h.add_child(v)
		c.add_child(h)
	if Fate.sky(g) != "clear":
		c.add_child(HomePage.sky(g))
	var tired: Array = g.s["glads"].filter(func(x: Dictionary) -> bool: return int(x["energy"]) < 35 and x["injury"].is_empty()).map(func(x: Dictionary) -> String: return x["name"])
	var hurt: Array = g.s["glads"].filter(func(x: Dictionary) -> bool: return not x["injury"].is_empty()).map(func(x: Dictionary) -> String: return "%s (%d روز)" % [x["name"], x["injury"]["days"]])
	for q: Array in [["خسته: ", tired, "bolt"], ["زخمی: ", hurt, "medicine"]]:
		if not q[1].is_empty():
			var r: HBoxContainer = UI.row(10)
			r.add_child(UI.icon(q[2], 34))
			r.add_child(UI.wrap(q[0] + "، ".join(q[1]), 21, UI.SAND))
			c.add_child(r)
	return p


static func cup_won(m: Main, w: Dictionary, then: Callable) -> void:
	App.sfx("win", -3.0)
	App.sfx("cheer", -6.0)
	var box: VBoxContainer = m.pop("جام مال ماست!", then)
	box.add_child(emblem("trophy", true, int(w["league"])))
	Fx.burst(m, Vector2(m.size.x / 2.0, m.size.y * 0.4), 140)
	var t: Label = Fx.title("قهرمان جام %s" % DB.c()["leagues"][int(w["league"]) - 1]["place"], 42)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	for q: Array in [["مردم نام مدرسه‌ات را تا دم دروازه‌ی شهر فریاد زدند.", UI.SAND], ["جایزه: %s" % w["item"], UI.GOLD], ["۱۵+ شهرت", UI.GOLD]]:
		var l: Label = UI.wrap(q[0], 24, q[1], UI.BOLD)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(l)
	box.add_child(UI.button("بگذارش روی تاقچه", m.close, "gold", 28))


## The season is over: what it brought, who carried it, who stayed on the sand.
static func season(m: Main, e: Dictionary) -> void:
	var g: Game = App.game
	var up: int = int(e["old"]) - int(e["new"])
	var good: bool = int(e["rank"]) <= 3 or up > 0
	App.sfx("win" if int(e["rank"]) <= 5 else "lose", -4.0)
	var box: VBoxContainer = m.pop("پایان فصل %d" % e["season"], func() -> void: m.go("home"))
	box.add_child(emblem(
		"trophy" if int(e["rank"]) == 1 else "laurel" if good else "skull" if up < 0 else "league",
		good or up == 0,
		int(e["old"]) if int(e["rank"]) == 1 else 0
	))
	if good:
		Fx.burst(m, Vector2(m.size.x / 2.0, m.size.y * 0.3), 120)
	var t: Label = Fx.title("قهرمان لیگ!" if int(e["rank"]) == 1 else "جایگاه %d از ۱۰" % e["rank"], 46)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	var ln: String = DB.c()["leagues"][int(e["new"]) - 1]["name"]
	var w: Label = UI.wrap(
		"به %s صعود کردی! حریف‌ها قوی‌ترند، جایزه‌ها هم بزرگ‌ترند." % ln if up > 0 else "به %s سقوط کردی. دوباره می‌سازیمش." % ln if up < 0 else "در %s ماندی." % ln,
		25,
		UI.GREEN if up > 0 else UI.SAND,
		UI.BOLD
	)
	w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(w)
	var r: HBoxContainer = UI.row(24)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_child(UI.money(int(e["coins"]), "coin", 34))
	r.add_child(UI.money(int(e["gems"]), "gem", 34))
	box.add_child(r)
	if e.has("aim"):
		var ap: PanelContainer = UI.plate("panel_gold" if e["aim"]["ok"] else "panel_red", 14)
		var ar: HBoxContainer = UI.row(12)
		ar.add_child(UI.icon("laurel" if e["aim"]["ok"] else "news", 60))
		var av: VBoxContainer = UI.grow(UI.col(0))
		av.add_child(UI.wrap("خواسته‌ی شهر: %s" % e["aim"]["text"], 21, UI.SAND, UI.BOLD))
		av.add_child(UI.wrap(
			"انجام شد! %+d سکه، +%d الماس" % [e["aim"]["coins"], e["aim"]["gems"]] if e["aim"]["ok"] else "نشد. %s" % ("%d سکه جریمه و کمی از شهرتت." % -int(e["aim"]["coins"]) if int(e["aim"]["coins"]) < 0 else "این بار بخشیدند."),
			20,
			UI.SAND
		))
		ar.add_child(av)
		ap.add_child(ar)
		box.add_child(ap)
	if e.has("top"):
		var f: HFlowContainer = UI.flow(8)
		f.alignment = FlowContainer.ALIGNMENT_CENTER
		for x: String in [
			"%d برد، %d باخت" % [e["w"], e["l"]],
			"جام: جایگاه %d" % e["cup"],
			"رودررو با %s: %d به %d" % [Fate.rival(g)["owner"], Fate.rival(g)["won"], Fate.rival(g)["lost"]],
		]:
			f.add_child(UI.chip(x))
		box.add_child(f)
		var tb: PanelContainer = UI.plate("panel", 12)
		var tc: VBoxContainer = UI.col(6)
		for i: int in e["top"].size():
			var x: Dictionary = e["top"][i]
			var h: HBoxContainer = UI.row(12)
			h.add_child(UI.bright(str(i + 1), 28, [UI.GOLD, Color("c9c9cf"), Color("c98a52")][i], UI.TITLE))
			h.add_child(LeaguePage.badge(x, 58))
			h.add_child(UI.grow(UI.label(x["name"], 23, UI.GOLD if int(x["id"]) == Game.ME else UI.SAND, UI.BOLD)))
			h.add_child(UI.label("%d امتیاز" % x["pts"], 20, UI.MUTED))
			tc.add_child(h)
		tb.add_child(tc)
		box.add_child(tb)
		var star: Dictionary = g.glad(int(e["star"].get("id", 0)))
		if not star.is_empty() and int(e["star"]["wins"]) > 0:
			box.add_child(hero("مرد فصل" if not star["woman"] else "زن فصل", star, "%d برد در این فصل" % e["star"]["wins"]))
		if not e["fell"].is_empty():
			box.add_child(UI.wrap("روی شن ماندند: %s" % "، ".join(e["fell"]), 21, UI.MUTED))
	box.add_child(UI.button("فصل تازه", m.close, "gold", 30))


static func hero(head: String, g: Dictionary, note: String) -> Control:
	var bp: PanelContainer = UI.plate("panel_gold", 12)
	var br: HBoxContainer = UI.row(14)
	br.add_child(UI.portrait(g, 104, UI.GOLD))
	var bc: VBoxContainer = UI.col(0)
	UI.grow(bc)
	bc.add_child(UI.bright(head, 21, UI.GOLD))
	bc.add_child(UI.bright(g["name"], 31, UI.SAND, UI.TITLE))
	bc.add_child(UI.label(note, 20, Color("e8c98c"), UI.BOLD))
	br.add_child(bc)
	br.add_child(UI.icon("star", 66))
	bp.add_child(br)
	return bp


## A big picture with turning rays behind it.
static func emblem(icon: String, good: bool, league: int = 0) -> Control:
	var h: Control = Control.new()
	h.custom_minimum_size.y = 220
	var ray: ColorRect = Fx.rays(Color(1.0, 0.75, 0.25, 0.9) if good else Color(0.8, 0.12, 0.06, 0.7), 0)
	var ic: TextureRect = UI.cup(league, 0) if league > 0 else UI.icon(icon, 0)
	for x: Array in [[ray, 190], [ic, 88]]:
		h.add_child(x[0])
		x[0].set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		x[0].offset_left = -x[1]
		x[0].offset_right = x[1]
		x[0].offset_top = -x[1]
		x[0].offset_bottom = x[1]
	Fx.pulse(ic, 1.05, 0.9)
	return h
