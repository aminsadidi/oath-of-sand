class_name SchoolPage
extends RefCounted
## Buildings, trainers, hall of memory and settings.


static func build(m: Main, box: VBoxContainer) -> void:
	match m.tabs("school", [["ورزشگاه", "league"], ["ساختمان‌ها", "hammer"], ["کادر", "medicine"], ["یادبود", "trophy"], ["دفتر", "books"]], box):
		0: _arena(m, box)
		1: _buildings(m, box)
		2: _staff(m, box)
		3: _hall(m, box)
		4: BooksPage.build(m, box)


static func _pic(level: int) -> String:
	return "res://assets/art/places/arena_%d.webp" % (6 - level)          # the pictures count down to the greatest


## Button for the next step of a building or the arena, or how long the builders still need.
static func _raise(m: Main, id: String) -> Button:
	var g: Game = App.game
	var w: Dictionary = g.s["work"]
	if w.get("id", "") == id:
		return UI.button("تمامش کن: %d" % (int(w["days"]) * int(Game.COST["build"])), func() -> void: m.did(g.finish_build(), "ساخته شد!"), "dark", 23, "gem")
	if int(g.s["build"][id]) >= g.build_max(id):
		var full: Button = UI.button("کامل", func() -> void: pass, "dark", 23)
		full.disabled = true
		return full
	var b: Button = UI.button(str(g.build_cost(id)), func() -> void:
		if m.did(g.build(id), "بنّاها دست به کار شدند."):
			App.sfx("purchase", -6.0), "green", 27, "coin")
	b.disabled = not w.is_empty() or g.build_cost(id) > int(g.s["coins"])
	return b


## The own arena: how it looks, who comes, what it brings, and the next one.
static func _arena(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var lv: int = Venue.mine(g)
	box.add_child(Card.banner(_pic(lv), Venue.NAMES[lv - 1], "ورزشگاه «%s»، سطح %d از ۵" % [g.s["school"], lv], 330))
	var pair: Array = []
	for p: Array in g.s["fixtures"][0]:
		if 0 in p:
			pair = p
	var full: int = Venue.fill(g, pair)
	box.add_child(Card.stats([[Fa.digits(str(Venue.SEATS[lv - 1])), "صندلی"], ["%d٪" % full, "پر می‌شود"], ["+%d" % (g.money(Venue.TICKETS[lv - 1]) * full / 100), "سکه، هر نبرد خانگی"]]))
	var days: Array = Venue.home_days(g)
	var hp: PanelContainer = UI.plate("panel", 14)
	var hr: HBoxContainer = UI.row(12)
	hr.add_child(UI.icon("home", 52))
	hr.add_child(UI.grow(UI.wrap("نبردهای خانگی این فصل: روز %s" % "، ".join(days.map(func(d: int) -> String: return str(d))) if not days.is_empty() else "این فصل دیگر نبرد خانگی نداری.", 22, UI.SAND, UI.BOLD)))
	hp.add_child(hr)
	box.add_child(hp)
	if lv < 5:
		var need: int = Venue.NEED[lv - 1]
		var open: bool = Renown.level(g) >= need
		var going: bool = g.s["work"].get("id", "") == "arena"
		var b: Button = _raise(m, "arena")
		if not open:
			b = UI.button("سطح %d مدرسه" % need, func() -> void: m._levels(), "dark", 23, "lock")
		box.add_child(Main.title("قدم بعدی", "در حال ساخت" if going else ""))
		var next: Control = Card.banner(_pic(lv + 1), Venue.NAMES[lv], "%d روز مانده" % g.s["work"]["days"] if going else "%d روز ساخت" % g.build_days("arena"), 230)
		if not open:
			next.modulate = Color(0.62, 0.58, 0.56)
		box.add_child(next)
		box.add_child(Card.stats([[Fa.digits(str(Venue.SEATS[lv])), "صندلی"], ["+%d" % (g.money(Venue.TICKETS[lv]) * full / 100), "سکه، هر نبرد خانگی"], ["+%d" % Venue.roar(lv + 1), "شور شروع نبرد"]]))
		b.custom_minimum_size.y = 84
		box.add_child(b)
	box.add_child(UI.wrap("نیمی از نبردهای لیگ خانه‌ی توست و نیمی مهمانی. بلیت نبرد خانگی مال صاحبخانه است و مردمش از اول طرف او هستند. جام در میدان مرکزی است و هر مرحله به میدان بزرگ‌تری می‌رود. ستاره، رقیب، جایگاه و شهرت تماشاگر می‌آورند؛ باران نه.", 20, UI.MUTED))


const WASH: Dictionary = {"yard": Card.GREEN, "infirmary": Card.TEAL, "barracks": Card.BROWN, "kitchen": Card.WINE, "smithy": Card.STEEL}


## What a building gives at a level: [number, text]
static func _gives(id: String, lv: int) -> Array:
	match id:
		"yard": return ["+%d٪" % (lv * 10), "رشد تمرین"]
		"infirmary": return ["-%d٪" % (lv * 2), "خطر مرگ"]
		"barracks": return [str(7 + lv), "تخت"]
		"kitchen": return ["+%d" % (20 + lv * 3), "انرژی هر شب"]
		"smithy": return ["+%d٪" % (lv * 2), "سلاح و زره"]
	return ["", ""]


static func _buildings(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var w: Dictionary = g.s["work"]
	for id: String in DB.c()["buildings"]:
		if id == "arena":
			continue
		var d: Dictionary = DB.c()["buildings"][id]
		var lv: int = g.s["build"][id]
		var now: Array = _gives(id, lv)
		var l: Array = [[now[0], now[1]]]
		if lv < 5:
			l.append([_gives(id, lv + 1)[0], "سطح بعد"])
		var here: bool = w.get("id", "") == id
		box.add_child(Card.asset({"pic": "res://assets/art/buildings/%s.webp" % id, "wash": WASH[id], "tag": d["name"], "state": "%d روز مانده" % w["days"] if here else "" if lv >= 5 else "%d روز" % g.build_days(id), "state_on": here,
			"head": "سطح %d" % lv, "note": d["desc"], "bar": [lv, 5], "stats": l, "button": _raise(m, id)}))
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
		for t: String in ["Bear: “Armoured Spirit Bear” by borisvdb, CC BY 4.0", "Wolf: “Wolf” by HiagoTadeu, CC BY 4.0", "Lion: “Lion!” by Havoxious, CC BY 4.0", "sketchfab.com (all three changed)", "Hand of the crowd: “Thumb up” by Delapouite, game-icons.net, CC BY 3.0 (made into a coin)", "Signs on the flags and abilities: Lorc, Delapouite, Skoll, sbed, Cathelineau and others, game-icons.net, CC BY 3.0 (raised in gold)", "Bodies: MakeHuman, CC0", "Motions: Quaternius, CC0", "Music: SuperGamersGames, -Ryu-, Tozan and others on OpenGameArt, CC0", "Sounds: OpenGameArt authors, CC0", "Fonts: Vazirmatn, Lalezar, OFL 1.1", "Godot Engine, MIT"]:
			var l: Label = UI.wrap("", 20)
			l.text = t
			l.text_direction = Control.TEXT_DIRECTION_LTR
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(l), "dark", 21))
	box.add_child(UI.button("شروع دوباره", func() -> void: m.ask("مدرسه‌ی تازه", "همه چیز پاک می‌شود و دیگر برنمی‌گردد. مطمئنی؟", "پاک کن و از نو بساز", func() -> void:
		App.game = null
		App.wipe()
		m.tab = "home"
		m.sub.clear()
		m.close_all()
		Intro.build(m), "red"), "dark", 21))


## The physician works on a contract; trainers are old fighters of the house.
static func _staff(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var now: Dictionary = Doctor.now(g)
	var hurt: int = g.s["glads"].filter(func(x: Dictionary) -> bool: return not x["injury"].is_empty()).size()
	var b: Button = UI.button("عقد قرارداد" if now.is_empty() else "تمدید یا تغییر", func() -> void: _doctors(m), "green" if now.is_empty() else "dark", 25)
	var card: Dictionary = {"pic": "res://assets/art/people/physician.webp", "face": true, "wash": Card.TEAL, "tag": "پزشک", "state": "بدون قرارداد" if now.is_empty() else "%d روز مانده" % Doctor.left(g), "state_on": not now.is_empty(), "dark": now.is_empty(),
		"head": now.get("name", "کسی نیست"), "note": now.get("desc", "بدون پزشک، زخم‌ها فقط با گذشت زمان خوب می‌شوند."), "button": b}
	if now.is_empty():
		card["stats"] = [[str(hurt), "زخمی"]]
	else:
		card["bar"] = [mini(Doctor.DAYS, Doctor.left(g)), Doctor.DAYS]
		card["stats"] = [["%d٪" % now["fast"], "درمان دوبرابر"], ["-%d٪" % now["save"], "خطر مرگ"]]
	box.add_child(Card.asset(card))
	box.add_child(Main.title("مربی‌ها", "%d نفر" % g.s["trainers"].size()))
	_trainers(m, box)


static func _doctors(m: Main) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop("استخدام پزشک", m.refresh)
	box.add_child(UI.wrap("قرارداد هر پزشک ۱۳ روز است و هزینه‌اش جدا از درمانگاه. هر شب شانس دارد زخم‌ها را دو برابر جلو ببرد.", 21, UI.MUTED))
	for i: int in Doctor.LIST.size():
		var d: Dictionary = Doctor.LIST[i]
		var open: bool = Renown.level(g) >= int(d["level"])
		var p: PanelContainer = UI.plate("panel" if open else "panel_dim", 16)
		if open:
			(p.get_theme_stylebox("panel") as Plate).wash = [Card.BROWN, Card.TEAL, Card.WINE][i]
		var c: VBoxContainer = UI.col(8)
		c.add_child(UI.bright(d["name"], 30, Color.WHITE if open else UI.MUTED, UI.TITLE))
		c.add_child(UI.wrap(d["desc"], 20, UI.SAND if open else UI.MUTED))
		c.add_child(Card.stats([["%d٪" % d["fast"], "شانس درمان دوبرابر"], ["-%d٪" % d["save"], "خطر مرگ"], [str(Doctor.DAYS), "روز"]]))
		if open:
			var sign: Callable = func() -> void:
				var no: String = Doctor.hire(g, i)
				if no != "":
					m.toast(no, true)
					return
				App.sfx("purchase", -4.0)
				App.save()
				m.close()
			var b: Button = UI.button(str(Doctor.cost(g, i)), func() -> void:
				if not Doctor.now(g).is_empty() and int(g.s["doctor"]["grade"]) != i:
					m.ask("عوض کردن پزشک", "%d روز از قرارداد %s مانده و از دست می‌رود." % [Doctor.left(g), Doctor.now(g)["name"]], "عوضش کن", sign)
				else:
					sign.call(), "green", 27, "coin")
			b.disabled = Doctor.cost(g, i) > int(g.s["coins"])
			c.add_child(b)
		else:
			c.add_child(UI.button("سطح %d مدرسه" % d["level"], func() -> void: m.toast("با شهرت بیشتر باز می‌شود.", true), "dark", 22, "lock"))
		p.add_child(c)
		box.add_child(p)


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
	box.add_child(Main.title("افتخارها"))
	HomePage.honours(m, box)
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
