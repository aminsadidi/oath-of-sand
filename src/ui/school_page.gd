class_name SchoolPage
extends RefCounted
## Buildings, trainers, hall of memory and settings.


static func build(m: Main, box: VBoxContainer) -> void:
	match m.tabs("school", ["ساختمان‌ها", "مربی‌ها", "یادبود"], box):
		0: _buildings(m, box)
		1: _trainers(m, box)
		2: _hall(m, box)


static func _buildings(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var w: Dictionary = g.s["work"]
	var pics: Dictionary = {"yard": "dummy", "infirmary": "medicine", "barracks": "bed", "kitchen": "food", "smithy": "anvil", "stands": "league"}
	for id: String in DB.c()["buildings"]:
		var d: Dictionary = DB.c()["buildings"][id]
		var lv: int = g.s["build"][id]
		var p: PanelContainer = UI.panel(UI.PANEL, 14)
		var r: HBoxContainer = UI.row(14)
		var pic: String = "res://assets/art/buildings/%s.webp" % id
		if ResourceLoader.exists(pic):
			var t: TextureRect = UI.icon("home", 110)
			t.texture = load(pic)
			r.add_child(t)
		else:
			r.add_child(UI.icon(pics.get(id, d["icon"]), 118))
		var c: VBoxContainer = UI.col(3)
		UI.grow(c)
		c.add_child(UI.label(d["name"], 27, UI.SAND, UI.BOLD))
		var pips: HBoxContainer = UI.row(4)
		for i: int in 5:
			var pip: Panel = Panel.new()
			pip.custom_minimum_size = Vector2(34, 13)
			pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pip.add_theme_stylebox_override("panel", Plate.of("fill", 0, Color.TRANSPARENT, UI.GOLD.lightened(0.15)) if i < lv else Plate.of("trough", 0))
			pips.add_child(pip)
		c.add_child(pips)
		c.add_child(UI.wrap(d["desc"], 20, UI.MUTED))
		r.add_child(c)
		var b: Button
		if w.get("id", "") == id:
			c.add_child(UI.label("%d روز مانده" % w["days"], 20, UI.GOLD, UI.BOLD))
			b = UI.button(str(int(w["days"]) * int(Game.COST["build"])), func() -> void: m.did(g.finish_build(), "ساخته شد!"), "dark", 23, "gem")
		elif lv >= 5:
			b = UI.button("کامل", func() -> void: pass, "dark", 22)
			b.disabled = true
		else:
			c.add_child(UI.label("%d روز طول می‌کشد" % g.build_days(id), 18, UI.MUTED))
			b = UI.button(str(g.build_cost(id)), func() -> void: m.did(g.build(id), "بنّاها دست به کار شدند."), "gold", 23, "coin")
			b.disabled = not w.is_empty() or g.build_cost(id) > int(g.s["coins"])
		b.custom_minimum_size = Vector2(136, 66)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(b)
		p.add_child(r)
		box.add_child(p)
	box.add_child(UI.wrap("خرج غذای هر شب: %d سکه" % g.food_cost(), 21, UI.MUTED))
	var sb: Button = UI.button("صدا: روشن" if App.sound else "صدا: خاموش", func() -> void:
		App.sound = not App.sound
		m.refresh(), "dark", 23)
	var mb: Button = UI.button("موسیقی: روشن" if App.tunes else "موسیقی: خاموش", func() -> void:
		App.tunes = not App.tunes
		App.music("home")
		m.refresh(), "dark", 23)
	var au: HBoxContainer = UI.row(12)
	au.add_child(UI.grow(sb))
	au.add_child(UI.grow(mb))
	box.add_child(au)
	box.add_child(UI.button("سازندگان و سپاس", func() -> void:
		var c: VBoxContainer = m.pop("سازندگان")
		for t: String in ["Bear: “Armoured Spirit Bear” by borisvdb, CC BY 4.0", "Wolf: “Wolf” by HiagoTadeu, CC BY 4.0", "Lion: “Lion!” by Havoxious, CC BY 4.0", "sketchfab.com (all three changed)", "Hand of the crowd: “Thumb up” by Delapouite, game-icons.net, CC BY 3.0 (made into a coin)", "Signs on the flags: Lorc, Delapouite and others, game-icons.net, CC BY 3.0 (raised in gold)", "Bodies: MakeHuman, CC0", "Motions: Quaternius, CC0", "Music: SuperGamersGames, -Ryu-, Tozan and others on OpenGameArt, CC0", "Sounds: OpenGameArt authors, CC0", "Fonts: Vazirmatn, Lalezar, OFL 1.1", "Godot Engine, MIT"]:
			var l: Label = UI.wrap("", 20)
			l.text = t
			l.text_direction = Control.TEXT_DIRECTION_LTR
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(l), "dark", 21))
	box.add_child(UI.button("شروع دوباره", func() -> void: m.ask("مدرسه‌ی تازه", "همه چیز پاک می‌شود و دیگر برنمی‌گردد. مطمئنی؟", "پاک کن و از نو بساز", func() -> void:
		App.game = null
		App.wipe()
		m.tab = "home"
		Intro.build(m), "red"), "dark", 21))


static func _trainers(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	box.add_child(UI.wrap("گلادیاتورهای باتجربه می‌توانند مربی شوند. هر روز تمرین، ۴٪ شانس هست که خوبی یا فن مربی به شاگرد برسد و ۴٪ شانس که بدی‌اش. هر دو برای همیشه می‌مانند.", 21, UI.MUTED))
	for i: int in g.s["trainers"].size():
		var x: Dictionary = g.s["trainers"][i]
		var p: PanelContainer = UI.panel(UI.PANEL, 12)
		var r: HBoxContainer = UI.row(12)
		r.add_child(UI.portrait(x, 110))
		var c: VBoxContainer = UI.col(4)
		UI.grow(c)
		c.add_child(UI.label(Glad.full_name(x), 26, UI.SAND, UI.BOLD))
		var f: HFlowContainer = UI.flow(6)
		for st: String in Glad.STATS:
			f.add_child(UI.chip("%s %d" % [DB.c()["stats"][st], x[st]], UI.PANEL_2, UI.SAND, 17))
		for id: String in x["traits"]:
			f.add_child(UI.chip(DB.trait_def(id)["name"], UI.PANEL_2, UI.GOLD, 17))
		c.add_child(f)
		r.add_child(c)
		var b: Button = UI.button("برود", func() -> void: m.ask("خداحافظی", "%s برای همیشه می‌رود." % x["name"], "برود", func() -> void:
			g.dismiss_trainer(i)
			m.refresh(), "red"), "dark", 20)
		b.custom_minimum_size = Vector2(100, 60)
		r.add_child(b)
		p.add_child(r)
		box.add_child(p)
	if g.s["trainers"].is_empty():
		box.add_child(UI.wrap("هنوز مربی نداری. از صفحه‌ی گلادیاتوری که ۳ برد دارد، «مربی شود» را بزن.", 23))


static func _hall(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var shelf: Array = g.s.get("shelf", [])
	box.add_child(Main.title("تاقچه‌ی جام‌ها", "%d جام" % shelf.size()))
	var sp: PanelContainer = UI.panel(UI.PANEL_2, 14)
	if shelf.is_empty():
		var sr: HBoxContainer = UI.row(14)
		var sh: TextureRect = UI.icon("trophy", 84)
		sh.modulate = Color(0.08, 0.05, 0.04, 0.75)
		sr.add_child(sh)
		sr.add_child(UI.grow(UI.wrap("هنوز خالی است. جای اولین جامت را خودم گردگیری کرده‌ام.", 22, UI.MUTED)))
		sp.add_child(sr)
	else:
		var fl: HFlowContainer = UI.flow(14)
		for t: Dictionary in shelf.slice(0, 20):
			var tv: VBoxContainer = UI.col(0)
			tv.custom_minimum_size.x = 146
			var ti: TextureRect = UI.cup(int(t["league"]), 92) if t["kind"] == "cup" else UI.icon("laurel", 92)
			ti.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			tv.add_child(ti)
			for q: Array in [["جام" if t["kind"] == "cup" else "قهرمان", 21, UI.GOLD], [DB.c()["leagues"][int(t["league"]) - 1]["place"], 18, UI.SAND], ["فصل %d" % t["season"], 17, UI.MUTED]]:
				var tl: Label = UI.label(q[0], q[1], q[2], UI.BOLD)
				tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				tv.add_child(tl)
			fl.add_child(tv)
		sp.add_child(fl)
	box.add_child(sp)
	box.add_child(Main.title("دیوار یادبود"))
	if g.s["hall"].is_empty():
		box.add_child(UI.wrap("دیوار یادبود خالی است. نام کسانی که برایت جنگیدند اینجا می‌ماند.", 23, UI.MUTED))
	for h: Dictionary in g.s["hall"]:
		var p: PanelContainer = UI.panel(UI.PANEL, 12)
		var r: HBoxContainer = UI.row(12)
		var pt: Control = UI.portrait(h, 100)
		if h["why"] == "dead":
			pt.modulate = Color(0.6, 0.55, 0.52)
		r.add_child(pt)
		var c: VBoxContainer = UI.col(3)
		UI.grow(c)
		c.add_child(UI.label(h["name"], 26, UI.SAND, UI.BOLD))
		c.add_child(UI.wrap("%s، روز %d. %d برد، %d جای زخم." % [{"dead": "روی شن جان داد", "freed": "آزاد شد", "trainer": "مربی شد"}[h["why"]], h["day"], h["wins"], h["scars"]], 20, UI.MUTED))
		if h.has("even"):
			c.add_child(UI.label("حسابش با %s صاف شد" % h["even"], 20, UI.GOLD, UI.BOLD))
		r.add_child(c)
		p.add_child(r)
		box.add_child(p)
