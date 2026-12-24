class_name TeamPage
extends RefCounted
## The gladiators, and the page of one gladiator with the 3D dressing room.

const STAT_COLOR: Dictionary = {"str": Color("d1492e"), "agi": Color("7fb24a"), "end": Color("d29a2e"), "skl": Color("6aa7c9")}


static func build(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	box.add_child(Main.title("گلادیاتورها", "%d از %d" % [g.s["glads"].size(), g.capacity()]))
	var r: HBoxContainer = UI.row(10)
	r.add_child(UI.grow(UI.button("بهترین وسایل برای همه", func() -> void:
		var n: int = 0
		for x: Dictionary in g.s["glads"]:
			n += Kit.auto_equip(g, x)
		m.did("", "%d وسیله پوشیده شد." % n if n > 0 else "وسیله‌ی بهتری در انبار نیست."), "dark", 21)))
	r.add_child(UI.grow(UI.button("تمرین همه، هر نفر %d سکه" % Drill.train_cost(g), func() -> void:
		for x: Dictionary in g.s["glads"]:
			if int(x["camp"]) == 0 and x["train"] == "rest" and int(x["energy"]) >= 45:
				x["train"] = _weakest(x)
		m.did("", "خسته‌ها استراحت می‌کنند، بقیه تمرین."), "dark", 21)))
	box.add_child(r)
	var l: Array = g.s["glads"].duplicate()
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ia: bool = a["id"] in g.s["lineup"]
		var ib: bool = b["id"] in g.s["lineup"]
		return Glad.power(a) > Glad.power(b) if ia == ib else ia)
	var gr: GridContainer = GridContainer.new()
	gr.columns = 2
	gr.add_theme_constant_override("h_separation", 14)
	gr.add_theme_constant_override("v_separation", 14)
	for x: Dictionary in l:
		gr.add_child(UI.tap(UI.grow(poster(x)), func() -> void: open(m, x)))
	box.add_child(gr)


## A tall painted card: who he is, how strong, how he feels.
static func poster(x: Dictionary, h: int = 404) -> Control:
	var g: Game = App.game
	var on: bool = x["id"] in g.s["lineup"]
	var c: Control = Control.new()
	c.custom_minimum_size.y = h
	c.clip_contents = false
	var path: String = UI.face(x)
	var t: TextureRect = TextureRect.new()
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.texture = load(path) if path != "" else Fx.blurred("res://assets/art/places/ludus_1.webp")
	t.flip_h = bool(x.get("flip", false))
	if not x["injury"].is_empty():
		t.modulate = Color(0.72, 0.42, 0.38)
	elif int(x["energy"]) < 40:
		t.modulate = Color(0.62, 0.60, 0.62)
	c.add_child(UI.full(t))
	for k: Array in [["offset_left", 4], ["offset_top", 4], ["offset_right", -4], ["offset_bottom", -4]]:
		t.set(k[0], k[1])
	var fd: TextureRect = Fx.fade()
	c.add_child(fd)
	fd.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fd.anchor_top = 0.42
	fd.offset_top = 0
	fd.offset_left = 5
	fd.offset_right = -5
	fd.offset_bottom = -5
	var v: VBoxContainer = UI.col(4)
	v.alignment = BoxContainer.ALIGNMENT_END
	c.add_child(UI.full(v))
	v.offset_left = 18
	v.offset_right = -18
	v.offset_bottom = -18
	v.add_child(GiftView.strip(x, 34, 2))
	var n: Label = UI.bright(x["name"], 31, UI.SAND, UI.TITLE)
	v.add_child(n)
	v.add_child(UI.bright("%s، %s" % [DB.c()["classes"][x["cls"]]["name"], Renown.title(x)], 19, Color("d3b78e"), UI.BOLD))
	for q: Array in [["bolt", "energy", UI.GOLD], ["smile", "morale", UI.GREEN]]:
		var r: HBoxContainer = UI.row(6)
		r.add_child(UI.icon(q[0], 26))
		r.add_child(UI.grow(UI.bar(int(x[q[1]]) / 100.0, q[2], 13)))
		v.add_child(r)
	c.add_child(UI.full(UI.edging("frame", UI.GOLD if on else Color("a07a55"))))
	var pw: Control = Main.medal("", 78, Callable())          # strength on a round plate
	pw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l: Label = UI.bright(str(Glad.power(x)), 30, UI.GOLD, UI.TITLE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pw.add_child(UI.full(l))
	c.add_child(pw)
	pw.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	pw.offset_left = -4
	pw.offset_right = 74
	pw.offset_top = -6
	pw.offset_bottom = 72
	var lv: Control = UI.chip("سطح %d" % Renown.of(x), UI.GOLD, UI.GOLD, 18)
	lv.layout_direction = Control.LAYOUT_DIRECTION_LTR
	c.add_child(lv)
	lv.position = Vector2(10, 78)
	var marks: VBoxContainer = UI.col(4)
	marks.layout_direction = Control.LAYOUT_DIRECTION_LTR
	c.add_child(marks)
	marks.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	marks.offset_left = -58
	marks.offset_right = -12
	marks.offset_top = 14
	var ic: Array = []
	if on:
		ic.append("sword")
	if not x["injury"].is_empty():
		ic.append("medicine")
	if int(x["camp"]) > 0:
		ic.append("dummy")
	if int(x.get("away", 0)) > int(g.s["day"]):
		ic.append("flag")
	if Roster.promise_due(g, x):
		ic.append("laurel")
	for id: String in ic:
		marks.add_child(UI.icon(id, 46))
	return c


static func _weakest(x: Dictionary) -> String:
	var w: String = "str"
	for st: String in Glad.STATS:
		if int(x[st]) < int(x[w]):
			w = st
	return w


static func card(x: Dictionary) -> PanelContainer:
	var g: Game = App.game
	var on: bool = x["id"] in g.s["lineup"]
	var p: PanelContainer = UI.panel(UI.PANEL, 12, UI.GOLD.darkened(0.2) if on else UI.LINE)
	var r: HBoxContainer = UI.row(14)
	r.add_child(UI.portrait(x, 118))
	var c: VBoxContainer = UI.col(5)
	UI.grow(c)
	var h: HBoxContainer = UI.row(8)
	var n: Label = UI.label(Glad.full_name(x), 27, UI.SAND, UI.BOLD)
	n.clip_text = true
	h.add_child(UI.grow(n))
	h.add_child(UI.label("قدرت %d" % Glad.power(x), 22, UI.GOLD, UI.BOLD))
	c.add_child(h)
	c.add_child(UI.label("%s، %s، %d ساله" % [DB.c()["nations"][x["nation"]]["name"], DB.c()["classes"][x["cls"]]["name"], x["age"]], 20, UI.MUTED))
	var b: HBoxContainer = UI.row(8)
	b.add_child(UI.icon("bolt", 22))
	b.add_child(UI.grow(UI.bar(int(x["energy"]) / 100.0, UI.GOLD, 10)))
	b.add_child(UI.icon("smile", 22))
	b.add_child(UI.grow(UI.bar(int(x["morale"]) / 100.0, UI.GREEN, 10)))
	c.add_child(b)
	var f: HFlowContainer = UI.flow(6)
	if on:
		f.add_child(UI.chip("ترکیب", UI.GOLD, Color("2a1607"), 17))
	if not x["injury"].is_empty():
		f.add_child(UI.chip("%s، %d روز" % [DB.c()["injuries"][x["injury"]["part"]]["name"], x["injury"]["days"]], UI.RED, UI.SAND, 17))
	if int(x["camp"]) > 0:
		f.add_child(UI.chip("تمرین فشرده، %d روز" % x["camp"], UI.PANEL_2, UI.SAND, 17))
	elif x["train"] != "rest":
		f.add_child(UI.chip("تمرین %s" % DB.c()["stats"][x["train"]], UI.PANEL_2, UI.SAND, 17))
	if int(x.get("sale", 0)) > 0:
		f.add_child(UI.chip("برای فروش", UI.PANEL_2, UI.GOLD, 17))
	if x["gear"].is_empty():
		f.add_child(UI.chip("دست‌خالی", UI.PANEL_2, UI.MUTED, 17))
	c.add_child(f)
	r.add_child(c)
	p.add_child(r)
	return p


# ------------------------------------------------------------------ one gladiator

static func open(m: Main, x: Dictionary, foreign: bool = false) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop(Glad.full_name(x), Callable() if foreign else m.refresh)
	var room: DressRoom = DressRoom.make(x)
	var draw: Array = [Callable()]
	var at: Array = [0]
	var hero: HBoxContainer = UI.row(8)            # he stands in the middle, his things hang on both sides
	var sides: Array = [UI.col(4), UI.col(4)]
	hero.add_child(sides[0])
	room.custom_minimum_size.y = 470
	hero.add_child(UI.grow(room))
	hero.add_child(sides[1])
	box.add_child(hero)
	var head: VBoxContainer = UI.col(10)
	box.add_child(head)
	var body: VBoxContainer = UI.col(12)
	box.add_child(body)
	draw[0] = func() -> void:
		if not is_instance_valid(body):
			return
		room.fighter.wear(x["gear"])
		for i: int in 2:
			UI.clear(sides[i])
			for slot: String in Glad.SLOTS.slice(i * 4, i * 4 + 4):
				sides[i].add_child(_slot(m, x, slot, foreign, draw[0]))
		UI.clear(head)
		_head(head, x)
		head.add_child(Main.segments([["توانایی", "star"], ["اخلاق", "heart"]] if foreign else [["توانایی", "star"], ["تمرین", "dummy"], ["اخلاق", "heart"], ["تصمیم", "scroll"]], at[0], func(i: int) -> void:
			at[0] = i
			draw[0].call()))
		UI.clear(body)
		match at[0] if not foreign else at[0] * 2:
			0:
				body.add_child(GiftView.board(x))
				if not foreign and Gift.room(x) > 0:
					body.add_child(_vow(m, x, draw[0]))
				_numbers(body, x)
			1: _work(m, body, x, draw[0])
			2: _soul(body, x, foreign)
			3: _deeds(m, body, x, draw[0])
	draw[0].call()


## Who he is in three lines: class, stars, level, worth, how he feels.
static func _head(box: VBoxContainer, x: Dictionary) -> void:
	var r: HBoxContainer = UI.row(12)
	r.add_child(Card.level(Renown.of(x), 74))
	var c: VBoxContainer = UI.grow(UI.col(0))
	c.add_child(UI.label("%s، %s، %d ساله" % [DB.c()["classes"][x["cls"]]["name"], DB.c()["nations"][x["nation"]]["name"], x["age"]], 22, UI.SAND, UI.BOLD))
	c.add_child(UI.label("%s، %d برد، %d باخت" % [Renown.title(x), x["wins"], x["losses"]], 19, UI.MUTED))
	r.add_child(c)
	var v: VBoxContainer = UI.col(0)
	var stars: HBoxContainer = UI.row(1)
	for i: int in 5:
		var st: TextureRect = UI.icon("star", 28)
		st.modulate = Color.WHITE if i < int(x["talent"]) else Color(0.22, 0.18, 0.16)
		stars.add_child(st)
	v.add_child(stars)
	var mn: HBoxContainer = UI.row(6)
	mn.add_child(UI.label("ارزش", 19, UI.MUTED))
	mn.add_child(UI.label(str(Glad.value(x)), 24, UI.GOLD, UI.BOLD))
	mn.add_child(UI.icon("coin", 28))
	v.add_child(mn)
	r.add_child(v)
	box.add_child(r)
	var b: HBoxContainer = UI.row(8)
	for q: Array in [["bolt", "energy", UI.GOLD], ["smile", "morale", UI.GREEN], ["heart", "loyalty", Color("c8503c")]]:
		b.add_child(UI.icon(q[0], 30))
		b.add_child(UI.grow(UI.bar(int(x[q[1]]) / 100.0, q[2], 15)))
	box.add_child(b)
	if not x["injury"].is_empty():
		box.add_child(UI.label("زخمی: %s، %d روز دیگر" % [DB.c()["injuries"][x["injury"]["part"]]["name"], x["injury"]["days"]], 21, UI.RED.lightened(0.4), UI.BOLD))


static func _slot(m: Main, x: Dictionary, slot: String, foreign: bool, redraw: Callable) -> Control:
	var c: VBoxContainer = UI.col(0)
	var tile: Control
	if x["gear"].has(slot):
		tile = UI.item_pic(x["gear"][slot], 92)
	else:
		tile = PanelContainer.new()
		tile.custom_minimum_size = Vector2(92, 92)
		tile.add_theme_stylebox_override("panel", Plate.of("tile", 6, Color("6b5139")))
		var n: int = 0 if foreign else App.game.s["items"].filter(func(it: Dictionary) -> bool: return Items.slot(it) == slot).size()
		var e: Label = UI.label("+%d" % n if n > 0 else "خالی", 22, UI.GOLD if n > 0 else UI.LINE, UI.BOLD)
		e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		e.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tile.add_child(e)
	tile.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	c.add_child(tile)
	var l: Label = UI.label(DB.c()["slots"][slot], 16, UI.MUTED)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.clip_text = true
	c.add_child(l)
	return c if foreign else UI.tap(c, func() -> void: _choose(m, x, slot, redraw))


## Readiness: training fills it, one night of rest turns it into a peak for the next day.
static func _form(m: Main, box: VBoxContainer, x: Dictionary, redraw: Callable) -> void:
	var g: Game = App.game
	var p: PanelContainer = UI.plate("panel", 12)
	var c: VBoxContainer = UI.col(8)
	var h: HBoxContainer = UI.row(10)
	h.add_child(UI.label("آمادگی", 22, UI.SAND, UI.BOLD))
	h.add_child(UI.grow(UI.bar(Form.fit(x) / 100.0, Color("c28c28") if Form.promise(x) > 0 else Color("6b5a48"), 16)))
	h.add_child(UI.label("امروز در اوج: +%d٪" % Form.peak(x) if Form.peak(x) > 0 else "%d از ۱۰۰" % Form.fit(x), 20, UI.GOLD if Form.peak(x) > 0 else UI.MUTED, UI.BOLD))
	c.add_child(h)
	c.add_child(UI.wrap(
		"اگر امشب استراحت کند، فردا %d٪ بهتر می‌جنگد." % Form.promise(x) if Form.promise(x) > 0 else "تمرین پرش می‌کند. از %d که بگذرد، یک شب استراحت او را برای یک روز به اوج می‌رساند." % Form.NEED,
		19,
		UI.MUTED
	))
	var on: bool = x.get("taper", false)
	var d: int = Form.to_cup(g)
	c.add_child(UI.button("شب قبل از جام خودش استراحت می‌کند" if on else "برای جام به اوج برسان%s" % (" (%d روز دیگر)" % d if d > 0 else ""), func() -> void:
		x["taper"] = not on
		redraw.call(), "gold" if on else "dark", 21, "trophy"))
	p.add_child(c)
	box.add_child(p)


static func _choose(m: Main, x: Dictionary, slot: String, redraw: Callable) -> void:
	var g: Game = App.game
	var b: VBoxContainer = m.pop("%s برای %s" % [DB.c()["slots"][slot], x["name"]], redraw)
	if x["gear"].has(slot):
		b.add_child(MarketPage.item_card(x["gear"][slot], UI.button("دربیاور", func() -> void:
			Kit.unequip(g, x, slot)
			App.sfx("select", -6.0)
			m.close(), "dark", 21)))
	var l: Array = g.s["items"].filter(func(it: Dictionary) -> bool: return Items.slot(it) == slot)
	l.sort_custom(func(a: Dictionary, c: Dictionary) -> bool: return Items.power(a) > Items.power(c))
	var worn: int = Items.power(x["gear"][slot]) if x["gear"].has(slot) else 0
	for it: Dictionary in l:
		var by: int = Items.power(it) - worn
		b.add_child(MarketPage.item_card(it, UI.button("بپوشد" if slot != "weapon" and slot != "off" else "بگیرد", func() -> void:
			var no: String = Kit.equip(g, x, it["id"])
			if no != "":
				m.toast(no, true)
				return
			App.sfx("power_up", -8.0)
			m.close(), "gold" if by > 0 else "dark", 21), "%s%d قدرت" % ["+" if by > 0 else "−" if by < 0 else "", absi(by)] if worn > 0 else "", by > 0))
	if l.is_empty():
		b.add_child(UI.wrap("در انبار چیزی برای این جا نداری.", 23, UI.MUTED))
		b.add_child(UI.button("برو به بازار", func() -> void:
			m.close_all()
			m.sub["market"] = 0
			m.go("market"), "gold", 25, "shop"))


static func _numbers(box: VBoxContainer, x: Dictionary) -> void:
	var p: PanelContainer = UI.panel(UI.PANEL_2, 14)
	var c: VBoxContainer = UI.col(8)
	for st: String in Glad.STATS:
		var r: HBoxContainer = UI.row(10)
		var n: Label = UI.label(DB.c()["stats"][st], 21, UI.SAND, UI.BOLD)
		n.custom_minimum_size.x = 100
		r.add_child(n)
		r.add_child(UI.grow(UI.bar(int(x[st]) / 100.0, STAT_COLOR[st], 14)))
		var v: Label = UI.label(str(x[st]), 22, UI.SAND, UI.BOLD)
		v.custom_minimum_size.x = 40
		r.add_child(v)
		c.add_child(r)
	var d: Dictionary = Glad.derive(x, int(App.game.s["build"]["smithy"]))
	var f: HFlowContainer = UI.flow(8)
	var tip: Label = UI.wrap("روی هر عدد بزن تا بگویم یعنی چه.", 18, UI.MUTED)
	for k: Array in [
		["قدرت کل", Glad.power(x), "همه‌ی عددهای دیگر در یک عدد؛ برای مقایسه‌ی دو نفر."],
		["جان", d["hp"], "به صفر که برسد زمین می‌خورد. از بنیه می‌آید."],
		["ضربه", d["dmg"], "آسیب هر ضربه، پیش از زره حریف. از زور و سلاح می‌آید."],
		["زره", d["armor"], "هر %d زره، ضربه‌ها را نصف می‌کند." % 300],
		["دفاع", "%d٪" % d["block"], "شانس این‌که ضربه را با سپر یا سلاح کامل بگیرد."],
		["جاخالی", "%d٪" % d["dodge"], "شانس این‌که ضربه اصلاً نخورد. بار سنگین کمش می‌کند."],
		["ضربه‌ی سنگین", "%d٪" % d["crit"], "شانس ضربه‌ای که ۷۵٪ محکم‌تر است."],
		["نفس", d["stamina"], "هر ضربه نفس می‌خواهد. تمام که شود، فقط نگاه می‌کند."],
		["سرعت", d["speed"], "هرچه بیشتر، ضربه‌ها پشت سر هم‌تر."],
	]:
		f.add_child(UI.tap(UI.chip("%s %s" % [k[0], k[1]], UI.PANEL, UI.SAND, 21), func() -> void: tip.text = Fa.digits("%s: %s" % [k[0], k[2]])))
	c.add_child(f)
	c.add_child(tip)
	p.add_child(c)
	box.add_child(p)


static func _soul(box: VBoxContainer, x: Dictionary, foreign: bool) -> void:
	var c: Dictionary = DB.c()
	for id: String in x["traits"]:
		if id in x["seen"]:
			var t: Dictionary = c["traits"][id]
			_note(box, t["name"], "%s\n«%s»" % [t["desc"], t["quote"]], UI.GREEN if t["kind"] == "good" else UI.RED.lightened(0.25) if t["kind"] == "bad" else UI.GOLD)
		else:
			_note(box, "یک راز", "هنوز نمی‌دانی چه جور آدمی است. بعد از دو نبرد معلوم می‌شود.", UI.MUTED)
	for id: String in x.get("marks", []):
		_note(box, "نشان شکار: " + str(c["marks"][id]["name"]), c["marks"][id]["desc"], UI.GOLD)
	if foreign:
		return
	var g: Game = App.game
	var s: String = "آرزو: %s، وفاداری %d، محبوبیت %d، جای زخم %d" % [c["wishes"][x["wish"]], x["loyalty"], x["pop"], x["scars"]]
	for o: Dictionary in g.s["glads"]:
		var v: int = Bonds.of(g, x["id"], o["id"])
		if o != x and absi(v) >= 20:
			s += "\n%s: %s (%d)" % [o["name"], Bonds.title(v), v]
	_note(box, "دلش", s, UI.SAND)


static func _note(box: VBoxContainer, head: String, text: String, c: Color) -> void:
	var p: PanelContainer = UI.panel(UI.PANEL_2, 12)
	var v: VBoxContainer = UI.col(2)
	v.add_child(UI.label(head, 23, c, UI.BOLD))
	v.add_child(UI.wrap(text, 20, UI.SAND))
	p.add_child(v)
	box.add_child(p)


static func _work(m: Main, box: VBoxContainer, x: Dictionary, redraw: Callable) -> void:
	var g: Game = App.game
	var act: Callable = func(answer: String, good: String) -> void:
		if answer != "":
			m.toast(answer, true)
		else:
			m.toast(good)
			App.save()
			redraw.call()
	if not x["injury"].is_empty():
		box.add_child(UI.button("درمان فوری، %d روز زودتر: %d" % [x["injury"]["days"], Doctor.heal_cost(g, x)], func() -> void: act.call(Doctor.heal_now(g, x), "دیگر دردی ندارد."), "gold", 24, "gem"))
	if int(g.s["bag"]["vial"]) > 0 and int(x["energy"]) < 95 and int(x.get("drank", 0)) != int(g.s["day"]):
		box.add_child(UI.button("شیشه‌ی نیرو: +%d انرژی (%d داری)" % [Road.DRINK, g.s["bag"]["vial"]], func() -> void: act.call(Road.drink(g, x), "%s جان گرفت." % x["name"]), "green", 23, "vial"))
	if int(x["camp"]) > 0:
		box.add_child(UI.wrap("در تمرین فشرده است. %d روز مانده." % x["camp"], 23, UI.GOLD, UI.BOLD))
		box.add_child(UI.button("همین حالا تمام شود، %d روز زودتر: %d" % [x["camp"], Game.COST["camp"]], func() -> void: act.call(Drill.finish_camp(g, x), "از تمرین فشرده برگشت."), "dark", 23, "gem"))
	elif g.busy(x) != "":
		box.add_child(UI.wrap("در مدرسه نیست. %d روز دیگر برمی‌گردد." % (int(x["away"]) - int(g.s["day"])), 23, UI.GOLD, UI.BOLD))
	else:
		box.add_child(UI.label("تمرین هر شب، %d سکه" % Drill.train_cost(g), 25, UI.GOLD, UI.TITLE))
		var r: HBoxContainer = UI.row(6)
		for st: String in Glad.STATS + ["rest"]:
			var b: Button = UI.button("استراحت" if st == "rest" else DB.c()["stats"][st], func() -> void:
				x["train"] = st
				redraw.call(), "gold" if x["train"] == st else "dark", 19)
			b.custom_minimum_size.y = 62
			r.add_child(UI.grow(b))
		box.add_child(r)
		_form(m, box, x, redraw)
		box.add_child(UI.label("تمرین فشرده", 25, UI.GOLD, UI.TITLE))
		box.add_child(UI.wrap("دو روز، سه برابر رشد، %d سکه. خطر مصدومیت %d٪ است." % [g.money(20), Drill.camp_risk(g, x)], 20, UI.MUTED))
		var r2: HBoxContainer = UI.row(6)
		for st: String in Glad.STATS:
			var b: Button = UI.button(DB.c()["stats"][st], func() -> void: act.call(Drill.start_camp(g, x, st), "رفت اردو."), "dark", 20)
			b.custom_minimum_size.y = 62
			r2.add_child(UI.grow(b))
		box.add_child(r2)


## What the owner decides about him: reward, freedom, the trainer's stick, the market.
static func _deeds(m: Main, box: VBoxContainer, x: Dictionary, redraw: Callable) -> void:
	var g: Game = App.game
	var act: Callable = func(answer: String, good: String) -> void:
		if answer != "":
			m.toast(answer, true)
		else:
			m.toast(good)
			App.save()
			redraw.call()
	box.add_child(price(x))
	var q: HBoxContainer = UI.row(8)
	q.add_child(UI.grow(UI.button("پاداش: %d سکه" % g.money(30), func() -> void: act.call(Roster.give_bonus(g, x), "%s خوشحال شد." % x["name"]), "dark", 20)))
	if Roster.promise_due(g, x):
		q.add_child(UI.grow(UI.button("آزادش کن", func() -> void: m.ask("شمشیر چوبی", "%s به قولت رسیده. با آزاد کردنش از تیم می‌رود ولی بقیه به تو وفادارتر می‌شوند." % x["name"], "آزاد است!", func() -> void:
			Roster.free_glad(g, x)
			m.close_all()
			m.refresh()), "gold", 20)))
	elif int(x["promise"]) > 0:
		q.add_child(UI.grow(UI.button("آزادی: %d برد مانده" % (int(x["promise"]) - int(x["wins"])), func() -> void: m.ask("شکستن قول", "وفاداری %s و بقیه سقوط می‌کند. مطمئنی؟" % x["name"], "قول را می‌شکنم", func() -> void:
			Roster.break_promise(g, x)
			redraw.call(), "red"), "dark", 20)))
	else:
		q.add_child(UI.grow(UI.button("قول آزادی", func() -> void: m.ask("قول آزادی", "اگر ۶ برد دیگر بیاورد آزادش می‌کنی. از همین حالا با جان و دل می‌جنگد، ولی شکستن قول گران تمام می‌شود.", "قول می‌دهم", func() -> void:
			Roster.promise_freedom(g, x)
			redraw.call()), "dark", 20)))
	box.add_child(q)
	var q2: HBoxContainer = UI.row(8)
	q2.add_child(UI.grow(UI.button("مربی شود", func() -> void:
		var no: String = Roster.can_be_trainer(g, x)
		if no != "":
			m.toast(no, true)
			return
		m.ask("مربی مدرسه", "%s دیگر نمی‌جنگد و به بقیه درس می‌دهد. خوبی‌ها و بدی‌هایش کم‌کم به شاگردها می‌رسد." % x["name"], "مربی شود", func() -> void:
			Roster.make_trainer(g, x)
			m.close_all()
			m.refresh()), "dark", 20)))
	if int(x.get("sale", 0)) > 0:
		q2.add_child(UI.grow(UI.button("از فروش بردار", func() -> void:
			x.erase("sale")
			redraw.call(), "dark", 20)))
	else:
		q2.add_child(UI.grow(UI.button("بفروش", func() -> void: _sell(m, x, redraw), "red", 20)))
	box.add_child(q2)


static func _vow(m: Main, x: Dictionary, redraw: Callable) -> Control:
	var g: Game = App.game
	var p: PanelContainer = UI.plate("panel", 14)
	(p.get_theme_stylebox("panel") as Plate).wash = Card.VIOLET
	var c: VBoxContainer = UI.col(6)
	c.add_child(UI.bright("نذر برای فورتونا", 26, Color("e3c6ff"), UI.TITLE))
	c.add_child(UI.wrap("ایزدبانوی بخت همین حالا یک جای خالی را پر می‌کند. شاید موهبت بدهد، شاید نقص. هر فصل یک بار.", 19, UI.SAND))
	var done: bool = int(x.get("vow", 0)) == int(g.s["season"])
	var b: Button = UI.button("این فصل جوابش را داده" if done else "نذر کن: %d" % Roster.vow_cost(g, x), func() -> void:
		var no: String = Roster.vow(g, x)
		if no != "":
			m.toast(no, true)
			return
		App.save()
		m._top()
		if not GiftView.news(m, redraw):
			redraw.call(), "dark" if done else "gold", 25, "" if done else "gem")
	b.disabled = done or Roster.vow_cost(g, x) > int(g.s["gems"])
	c.add_child(b)
	p.add_child(c)
	return p


## Why he costs what he costs.
static func price(x: Dictionary) -> Control:
	var p: PanelContainer = UI.plate("panel", 14)
	var c: VBoxContainer = UI.col(6)
	var h: HBoxContainer = UI.row(8)
	h.add_child(UI.grow(UI.label("ارزش او در بازار", 24, UI.GOLD, UI.TITLE)))
	h.add_child(UI.money(Glad.value(x), "coin", 28))
	c.add_child(h)
	c.add_child(GiftView.strip(x, 52, 5))
	for q: Array in Glad.worth(x):
		var r: HBoxContainer = UI.row(8)
		r.add_child(UI.grow(UI.label(q[0], 20, UI.SAND)))
		r.add_child(UI.label("%s%d" % ["+" if int(q[1]) > 0 else "−", absi(int(q[1]))], 21, Color("a8dc78") if int(q[1]) > 0 else Color("ff9a80"), UI.BOLD))
		c.add_child(r)
	p.add_child(c)
	return p


static func _sell(m: Main, x: Dictionary, redraw: Callable) -> void:
	var g: Game = App.game
	var b: VBoxContainer = m.pop("قیمت %s" % x["name"], redraw)
	var gd: Dictionary = Trade.guide(g, x)
	b.add_child(price(x))
	b.add_child(Card.stats([[str(gd["low"]), "کف بازار"], [str(gd["mid"]), "معمول"], [str(gd["high"]), "سقف بازار"]]))
	b.add_child(UI.wrap(
		("از روی %d معامله‌ی اخیر روی آدم‌هایی مثل او." % gd["n"] if int(gd["n"]) > 0 else "هنوز معامله‌ی کافی نشده؛ این حدس فروشنده‌هاست.") + " %d٪ کارمزد بازار کم می‌شود و وسایلش در انبار می‌ماند." % Trade.FEE,
		21,
		UI.MUTED
	))
	for q: Array in [["فروش سریع", int(gd["low"]) * 92 / 100], ["قیمت بازار", gd["mid"]], ["گران‌تر", gd["high"]], ["رؤیایی", int(gd["high"]) * 130 / 100]]:
		var price: int = int(q[1])
		var card: PanelContainer = UI.plate("panel_gold" if q[0] == "قیمت بازار" else "panel", 14)
		var h: HBoxContainer = UI.row(12)
		var t: VBoxContainer = UI.col(0)
		UI.grow(t)
		t.add_child(UI.label(q[0], 24, UI.SAND, UI.BOLD))
		t.add_child(UI.label("شانس امشب %d٪، به تو می‌رسد %d" % [Trade.chance(g, x, price), price * (100 - Trade.FEE) / 100], 20, UI.MUTED))
		h.add_child(t)
		var bt: Button = UI.button(str(price), func() -> void:
			var no: String = Trade.list_for_sale(g, x, price)
			if no != "":
				m.toast(no, true)
				return
			m.close(), "green", 25, "coin")
		bt.custom_minimum_size = Vector2(170, 68)
		h.add_child(bt)
		card.add_child(h)
		b.add_child(card)
