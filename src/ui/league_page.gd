class_name LeaguePage
extends RefCounted
## Table, own fixtures and the rival teams.


static func tone(t: Dictionary) -> Color:
	if int(t.get("id", -1)) == Game.ME:
		return Main.COLORS[int(App.game.s["color"])] if App.game else Main.COLORS[0]
	return Main.COLORS[int(Crest.of(str(t["name"]))["a"])]


## Crest of any team. Rivals keep the same one for ever; free fighters show their face.
static func badge(t: Dictionary, size: int) -> Control:
	if int(t["id"]) == Game.ME:
		return Crest.make(Crest.mine(), size)
	if t["glads"].size() == 1:
		return UI.portrait(t["glads"][0], size)
	return Crest.make(Crest.of(str(t["name"])), size)


static func build(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var s: Dictionary = g.s
	box.add_child(Main.title(DB.c()["leagues"][int(s["league"]) - 1]["name"], "فصل %d" % s["season"]))
	if m.tabs("league", [["جدول", "laurel"], ["جام", "trophy"], ["برنامه", "clock"], ["راه روم", "flag"]], box) != 0:
		if m.sub["league"] == 1:
			_cup(m, box)
		elif m.sub["league"] == 3:
			_road(m, box)
		else:
			_plan(m, box)
		return
	var t: Array = g.table()
	var up: bool = int(s["league"]) > 1
	var down: bool = int(s["league"]) < Game.LAST
	for i: int in t.size():
		if i == 0 and up:
			box.add_child(_zone("صعود به %s" % DB.c()["leagues"][int(s["league"]) - 2]["name"], Color("7fc65a")))
		elif i == 2 and up:
			box.add_child(_zone("ماندن در لیگ", Color("c9a777")))
		elif i == 8 and down:
			box.add_child(_zone("سقوط به %s" % DB.c()["leagues"][int(s["league"])]["name"], Color("ff7a5c")))
		box.add_child(_place(m, t[i], i, Color("7fc65a") if i < 2 and up else Color("ff7a5c") if i > 7 and down else Color("c9a777")))
	box.add_child(UI.wrap("نقطه‌ها پنج نبرد آخر هر تیم است، تازه‌ترین سمت راست: سبز برد، سرخ باخت. روی هر تیم بزن تا گلادیاتورهایش را ببینی.", 20, UI.MUTED))


static func _zone(text: String, c: Color) -> Control:
	var r: HBoxContainer = UI.row(10)
	r.add_child(UI.label(text, 19, c, UI.BOLD))
	var l: ColorRect = ColorRect.new()
	l.color = Color(c, 0.45)
	l.custom_minimum_size.y = 2
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.add_child(UI.grow(l))
	return r


## One line of the table: place, crest, name, last fights, points.
static func _place(m: Main, x: Dictionary, i: int, edge: Color) -> Control:
	var g: Game = App.game
	var mine: bool = int(x["id"]) == Game.ME
	var p: PanelContainer = UI.plate("panel_gold" if mine else "panel", 7)
	var r: HBoxContainer = UI.row(10)
	var band: Panel = Panel.new()
	band.custom_minimum_size = Vector2(7, 0)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_theme_stylebox_override("panel", UI.box(edge, 3, Color.TRANSPARENT, 0))
	r.add_child(band)
	var n: Label = UI.bright(str(i + 1), 30, UI.GOLD if i == 0 else edge.lightened(0.3), UI.TITLE)
	n.custom_minimum_size.x = 34
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r.add_child(n)
	r.add_child(badge(x, 60))
	var v: VBoxContainer = UI.grow(UI.col(-4))
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var nm: Label = UI.label(x["name"], 24, UI.GOLD if mine else UI.SAND, UI.BOLD)
	nm.clip_text = true
	v.add_child(nm)
	v.add_child(UI.label("مدرسه‌ی تو" if mine else str(Bots.find(g, int(x["id"])).get("owner", "")), 18, UI.MUTED))
	r.add_child(v)
	if Fate.is_rival(g, g.s["teams"].find(x)):
		r.add_child(UI.icon("skull", 32))
	var f: HBoxContainer = UI.row(4)
	for k: int in 5:
		var form: Array = x.get("form", [])
		var dot: Panel = Panel.new()
		dot.custom_minimum_size = Vector2(16, 16)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.add_theme_stylebox_override("panel", UI.box(
			Color(0, 0, 0, 0.35) if k >= form.size() else Color("74b84c") if form[k] else Color("c8402c"),
			8,
			Color(1, 1, 1, 0.22),
			0,
			1
		))
		f.add_child(dot)
	r.add_child(f)
	var w: Label = UI.label("%d–%d" % [x["w"], x["l"]], 20, UI.MUTED, UI.BOLD)
	w.custom_minimum_size.x = 50
	w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r.add_child(w)
	var pt: Label = UI.bright(str(x["pts"]), 32, UI.GOLD, UI.TITLE)
	pt.custom_minimum_size.x = 46
	pt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r.add_child(pt)
	p.add_child(r)
	return UI.tap(p, func() -> void: _team(m, x))


## All ten leagues, Rome on top, and how far the school has come.
static func _road(m: Main, box: VBoxContainer) -> void:
	var s: Dictionary = App.game.s
	var now: int = int(s["league"])
	var best: int = mini(now, int(s.get("best_league", Game.LAST)))
	for i: int in range(1, Game.LAST + 1):
		var l: Dictionary = DB.c()["leagues"][i - 1]
		var here: bool = i == now
		var p: PanelContainer = UI.plate("panel_gold" if here else "panel", 12)
		var r: HBoxContainer = UI.row(14)
		var n: Label = UI.bright(str(i), 34, UI.GOLD if i >= best else UI.MUTED, UI.TITLE)
		n.custom_minimum_size.x = 48
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r.add_child(n)
		var v: VBoxContainer = UI.grow(UI.col(0))
		v.add_child(UI.wrap("%s، %s" % [l["name"], l["place"]], 25, UI.GOLD if here else UI.SAND, UI.BOLD))
		v.add_child(UI.wrap(l["say"], 20, UI.SAND if here else UI.MUTED))
		r.add_child(v)
		var won: int = s.get("shelf", []).filter(func(t: Dictionary) -> bool: return int(t["league"]) == i).size()
		r.add_child(UI.icon("league" if here else "trophy" if won > 0 else "star" if i >= best else "lock", 48))
		var strip: Control = Control.new()           # a look into the arena of that league
		strip.custom_minimum_size.y = 112
		strip.clip_contents = true
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pic: TextureRect = TextureRect.new()
		var cut: AtlasTexture = AtlasTexture.new()
		cut.atlas = load("res://assets/art/places/arena_%d.webp" % ceili(i / 2.0))
		cut.region = Rect2(0, 330 if i % 2 == 1 else 250, 720, 140)
		pic.texture = cut
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.flip_h = i % 2 == 1
		pic.modulate = Color.WHITE if here else Color(0.80, 0.74, 0.68) if i >= best else Color(0.36, 0.33, 0.32)
		strip.add_child(UI.full(pic))
		strip.add_child(UI.full(UI.edging("frame", UI.GOLD if here else UI.LINE)))
		var all: VBoxContainer = UI.col(8)
		all.add_child(strip)
		all.add_child(r)
		p.add_child(all)
		box.add_child(UI.tap(p, func() -> void: _elsewhere(m, i)))
		if here:
			_show(p)
	box.add_child(UI.wrap(
		"در هر لیگ دو تیم اول یک پله بالا می‌روند. سلاح‌ها، جایزه‌ها و حریف‌ها هم با هر پله بهتر می‌شوند. روی هر لیگ بزن تا جدولش را ببینی.",
		20,
		UI.MUTED
	))


## Rolls the page until this card stands in the middle.
static func _show(p: Control) -> void:
	var go: Callable = func() -> void:
		var tree: SceneTree = p.get_tree()       # the page may be gone after the first picture
		await tree.process_frame
		await tree.process_frame
		if not is_instance_valid(p) or not p.is_inside_tree():
			return
		var c: Node = p
		while c and not c is ScrollContainer:
			c = c.get_parent()
		if c:
			var s: ScrollContainer = c
			s.scroll_vertical += int(p.global_position.y + p.size.y / 2.0 - s.global_position.y - s.size.y / 2.0)
	if p.is_inside_tree():
		go.call()
	else:
		p.tree_entered.connect(go, CONNECT_ONE_SHOT)


## The road of a cup: today's pairs, own place, prizes.
static func _cup(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var c: Dictionary = g.s["cup"]
	var over: bool = int(c["round"]) >= 4
	var p: PanelContainer = UI.panel(Color("3d2f14"), 16, UI.GOLD.darkened(0.3))
	var h: VBoxContainer = UI.col(4)
	h.add_child(UI.label("جام تمام شد: جایگاه %d" % c["place"] if over else "تو: %s" % Cup.title(g), 30, UI.GOLD, UI.TITLE))
	h.add_child(UI.wrap(
		"قهرمان %d سکه، %d الماس و یک وسیله‌ی کمیاب می‌برد. هر مرحله یک نفر؛ می‌توانی هر بار کس دیگری را بفرستی. بازنده‌ها برای جایگاه بهتر می‌جنگند." % [g.money(Cup.COINS[0]), Cup.GEMS[0]],
		21,
		UI.SAND
	))
	var hr: HBoxContainer = UI.row(12)
	hr.add_child(UI.cup(int(g.s["league"]), 120))
	UI.grow(h)
	hr.add_child(h)
	p.add_child(hr)
	box.add_child(p)
	box.add_child(Bracket.make(func(idx: int) -> void: _team(m, g.party(idx))))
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
				r.add_child(badge(g.party(l[i][k]), 62))
			var n: Label = UI.wrap(g.party(l[i][k])["name"], 22, UI.GOLD if l[i][k] == 0 else UI.SAND, UI.BOLD)
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if k == 0 else HORIZONTAL_ALIGNMENT_LEFT
			r.add_child(n)
			if k == 0:
				r.add_child(UI.bright("×", 30, Color("ff6a4a"), UI.TITLE))
			else:
				r.add_child(badge(g.party(l[i][k]), 62))
		pn.add_child(r)
		box.add_child(pn if l[i] == [0] else UI.tap(pn, func() -> void: _team(m, g.party(l[i][0] if l[i][0] != 0 else l[i][1]))))


## The season as a calendar: thirteen tiles, what was won, who comes next.
static func _plan(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var tale: Dictionary = g.s.get("tale", {})
	var gr: GridContainer = GridContainer.new()
	gr.columns = 3
	gr.add_theme_constant_override("h_separation", 10)
	gr.add_theme_constant_override("v_separation", 10)
	for d: int in range(1, Game.DAYS + 1):
		var now: bool = d == int(g.s["sday"])
		var past: bool = d < int(g.s["sday"])
		var cup: bool = g.is_cup(d)
		var foe: Dictionary = {}
		var home: bool = false
		if not cup:
			for q: Array in g.s["fixtures"][g.round_of(d)]:
				if 0 in q:
					foe = g.s["teams"][q[1 - q.find(0)]]
					home = int(q[0]) == 0
		var p: PanelContainer = UI.plate("panel_gold" if now else "panel_dim" if past else "panel", 10)
		if cup and not now:
			(p.get_theme_stylebox("panel") as Plate).wash = Color("6b4a12", 0.8)
		var c: VBoxContainer = UI.col(3)
		var h: HBoxContainer = UI.row(4)
		h.add_child(UI.grow(UI.label("امروز" if now else "روز %d" % d, 20, UI.GOLD if now else UI.MUTED, UI.BOLD)))
		if not cup:
			h.add_child(UI.icon("home" if home else "flag", 28))
		c.add_child(h)
		var pic: Control = UI.cup(int(g.s["league"]), 78) if cup else badge(foe, 78)
		pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		c.add_child(pic)
		var n: Label = UI.label("جام" if cup else str(foe["name"]), 20, UI.GOLD if cup else UI.SAND, UI.BOLD)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n.clip_text = true
		c.add_child(n)
		var end: Label
		if tale.has(d):
			end = UI.bright("برد" if tale[d] else "باخت", 21, Color("a8dc78") if tale[d] else Color("ff8a70"))
		else:
			end = UI.label("تک‌به‌تک" if cup else HomePage.versus(g.size_of(d)), 19, UI.MUTED)
		end.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(end)
		p.add_child(c)
		var q: Control = UI.grow(p)
		q.custom_minimum_size.x = 100
		gr.add_child(q if cup else UI.tap(q, func() -> void: _team(m, foe)))
	box.add_child(gr)
	var k: HBoxContainer = UI.row(8)
	for q: Array in [["home", "در ورزشگاه تو، بلیتش مال توست"], ["flag", "مهمان"]]:
		k.add_child(UI.icon(q[0], 30))
		k.add_child(UI.label(q[1], 19, UI.MUTED))
	box.add_child(k)


static func _flag(m: Main) -> void:
	m.close_all()
	var b: VBoxContainer = m.pop("پرچم مدرسه")
	var pick: Dictionary = Crest.mine()
	b.add_child(Crest.editor(pick))
	b.add_child(UI.button("همین را بالا ببر", func() -> void:
		Crest.keep(pick)
		m.close_all()
		m.refresh(), "gold", 32))


static func _team(m: Main, t: Dictionary) -> void:
	var b: VBoxContainer = m.pop(t["name"])
	_account(b, t)
	if int(t["id"]) == Game.ME:
		b.add_child(UI.button("پرچم تازه", func() -> void: _flag(m)))
	var people: Array = App.game.s["glads"] if int(t["id"]) == Game.ME else t["glads"]
	if not people.is_empty():
		b.add_child(Main.title("گلادیاتورها", "%d نفر" % people.size()))
	for x: Dictionary in people:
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


## The account of a school, ours looks just the same: owner, honours, the road of the last seasons, latest doings.
static func _account(box: VBoxContainer, t: Dictionary) -> void:
	var g: Game = App.game
	var s: Dictionary = g.s
	var mine: bool = int(t["id"]) == Game.ME
	var b: Dictionary = {}
	if mine:
		var h: Array = s.get("hist", [])
		b = {"owner": "تو", "motto": "", "since": Bots.PAST + 1, "hist": h, "titles": s["titles"], "cups": s.get("cups", 0), "top": mini(int(s["league"]), int(s.get("best_league", Game.LAST))), "log": [], "lg": s["league"],
			"w": int(s.get("stat", {}).get("wins", 0)), "l": -1, "met": []}
	else:
		b = Bots.find(g, int(t["id"]))
	if b.is_empty():
		return
	var ws: int = int(s["world"]["ws"])
	var r: HBoxContainer = UI.row(16)
	r.add_child(badge({"id": t["id"], "name": t["name"], "glads": []}, 170))
	var c: VBoxContainer = UI.col(2)
	UI.grow(c)
	c.add_child(UI.label("صاحب: %s" % b["owner"], 25, UI.GOLD, UI.BOLD))
	var age: int = ws - int(b["since"])
	c.add_child(UI.label("تازه به لیگ آمده" if age <= 0 else "از %d فصل پیش" % age, 20, UI.MUTED))
	c.add_child(UI.label(DB.c()["leagues"][int(b["lg"]) - 1]["name"], 20, UI.SAND))
	if b["motto"] != "":
		c.add_child(UI.wrap("«%s»" % b["motto"], 21, UI.SAND))
	r.add_child(c)
	box.add_child(r)
	var f: HFlowContainer = HFlowContainer.new()
	f.add_theme_constant_override("h_separation", 8)
	f.add_theme_constant_override("v_separation", 6)
	if int(b["titles"]) > 0:
		f.add_child(UI.chip("%d قهرمانی لیگ" % b["titles"], UI.PANEL_2, UI.GOLD))
	if int(b["cups"]) > 0:
		f.add_child(UI.chip("%d جام" % b["cups"], UI.PANEL_2, UI.GOLD))
	f.add_child(UI.chip("%d برد" % (int(b["w"]) + (0 if mine else int(t.get("w", 0)))), UI.PANEL_2, UI.GREEN.lightened(0.35)))
	if not mine:
		f.add_child(UI.chip("%d باخت" % (int(b["l"]) + int(t.get("l", 0))), UI.PANEL_2, UI.RED.lightened(0.45)))
	f.add_child(UI.chip("بهترین لیگ: %s" % DB.c()["leagues"][int(b["top"]) - 1]["name"], UI.PANEL_2, UI.SAND))
	if not mine and int(b["met"][0]) + int(b["met"][1]) > 0:
		f.add_child(UI.chip("رو در رو: تو %d، او %d" % [b["met"][0], b["met"][1]], UI.PANEL_2, UI.SAND))
	box.add_child(f)
	if not b["hist"].is_empty():
		box.add_child(Main.title("فصل‌های قبل", ""))
		for x: Array in b["hist"].slice(0, 5):
			var h: HBoxContainer = UI.row(10)
			h.add_child(UI.icon("trophy" if int(x[2]) == 1 else "laurel" if int(x[2]) == 2 else "league", 34))
			var ago: int = ws - int(x[0])
			h.add_child(UI.grow(UI.label("%s، رتبه‌ی %d" % [DB.c()["leagues"][int(x[1]) - 1]["name"], x[2]], 21, UI.GOLD if int(x[2]) == 1 else UI.SAND)))
			h.add_child(UI.label("فصل قبل" if ago == 1 else "%d فصل پیش" % ago, 19, UI.MUTED))
			box.add_child(h)
	if not b["log"].is_empty():
		box.add_child(Main.title("کارهای تازه", ""))
		for x: Dictionary in b["log"].slice(0, 5):
			var h: HBoxContainer = UI.row(10)
			var ago: int = int(s["day"]) - int(x["day"])
			h.add_child(UI.wrap(x["t"], 20, UI.SAND))
			h.add_child(UI.label("امروز" if ago <= 0 else "دیروز" if ago == 1 else "%d روز پیش" % ago, 18, UI.MUTED))
			box.add_child(h)


## Another league as it stands today.
static func _elsewhere(m: Main, lg: int) -> void:
	var g: Game = App.game
	if lg == int(g.s["league"]):
		m.sub["league"] = 0
		m.go("league")
		return
	var b: VBoxContainer = m.pop(DB.c()["leagues"][lg - 1]["name"])
	var t: Array = Bots.standings(g, lg, g.round_of(int(g.s["sday"])))
	for i: int in t.size():
		var x: Dictionary = {"id": t[i]["id"], "name": t[i]["name"], "glads": Bots.find(g, int(t[i]["id"])).get("glads", []), "w": t[i]["w"], "l": t[i]["l"]}
		var p: PanelContainer = UI.panel(UI.PANEL_2, 10)
		var r: HBoxContainer = UI.row(12)
		var n: Label = UI.bright(str(i + 1), 27, UI.GOLD if i < 2 else UI.MUTED, UI.TITLE)
		n.custom_minimum_size.x = 34
		r.add_child(n)
		r.add_child(badge({"id": x["id"], "name": x["name"], "glads": []}, 62))
		var c: VBoxContainer = UI.col(0)
		UI.grow(c)
		c.add_child(UI.label(x["name"], 23, UI.SAND, UI.BOLD))
		c.add_child(UI.label(str(Bots.find(g, int(x["id"])).get("owner", "")), 18, UI.MUTED))
		r.add_child(c)
		r.add_child(UI.bright(str(t[i]["pts"]), 28, UI.GOLD, UI.TITLE))
		p.add_child(r)
		b.add_child(UI.tap(p, func() -> void: _team(m, x)))
