class_name GemPage
extends RefCounted
## The diamond stall: the parcel for new schools, the daily share and five packs.

const HEAP: Array = [[[0, 0, 84]], [[-26, 8, 72], [24, 10, 72], [0, -16, 80]], [[-44, 14, 66], [44, 14, 66], [-20, -14, 74], [22, -14, 74], [0, 18, 82]],
	[[-56, 20, 62], [56, 20, 62], [-34, -8, 70], [34, -8, 70], [0, -30, 76], [-18, 22, 78], [20, 22, 78]],
	[[-120, 22, 64], [120, 22, 64], [-84, 2, 72], [84, 2, 72], [-44, -20, 78], [44, -20, 78], [0, -34, 84], [-60, 28, 80], [60, 28, 80], [0, 20, 100]]]


static func open(m: Main, why: String = "") -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop("الماس", m.refresh)
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(box)
		m._top()
		if why != "":
			box.add_child(UI.wrap(why, 23, UI.GOLD, UI.BOLD))
		if Store.can(g, "start"):
			box.add_child(_wide(m, g, "start", "chest", "%d روز دیگر" % (Store.START_DAYS + 1 - int(g.s["day"])), draw[0]))
		box.add_child(_wide(m, g, "card", "sun", "%d روز مانده" % Store.card(g) if Store.card(g) > 0 else "", draw[0]))
		var grid: GridContainer = GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 12)
		for i: int in 4:
			grid.add_child(UI.grow(_pack(m, g, i, draw[0])))
		box.add_child(grid)
		box.add_child(_pack(m, g, 4, draw[0]))
		box.add_child(UI.wrap("الماس زمان می‌خرد: درمان، ساختن، تمرین فشرده، بار تازه‌ی بازار و نذر. سلاح و برد فروشی نیست.", 20, UI.MUTED))
		if not Store.LIVE:
			box.add_child(UI.wrap("نسخه‌ی آزمایشی: پرداخت هنوز وصل نیست. قیمت‌ها نمونه است و پولی کم نمی‌شود.", 20, UI.MUTED))
	draw[0].call()


static func _pay(m: Main, id: String, redraw: Callable) -> Button:
	var b: Button = UI.button("%s تومان" % RoadPage._price(Store.PRODUCTS[id]["toman"]), func() -> void: RoadPage._buy(m, id, redraw), "green", 24)
	b.custom_minimum_size.y = 62
	return b


static func _wide(m: Main, g: Game, id: String, icon: String, note: String, redraw: Callable) -> Control:
	var d: Dictionary = Store.PRODUCTS[id]
	var p: PanelContainer = UI.plate("panel_gold" if id == "start" else "panel", 14)
	if id != "start":
		(p.get_theme_stylebox("panel") as Plate).wash = Card.VIOLET
	var r: HBoxContainer = UI.row(14)
	r.add_child(UI.icon(icon, 112))
	var v: VBoxContainer = UI.grow(UI.col(4))
	v.add_child(UI.bright(d["name"], 29, Color.WHITE, UI.TITLE))
	v.add_child(UI.wrap(d["text"], 20, Color("eadbc0")))
	if note != "":
		v.add_child(UI.label(note, 20, UI.GOLD, UI.BOLD))
	v.add_child(_pay(m, id, redraw))
	r.add_child(v)
	p.add_child(r)
	return p


static func _pack(m: Main, g: Game, i: int, redraw: Callable) -> Control:
	var id: String = Store.PACKS[i]
	var twice: bool = Store.times(g, id) == 0
	var p: PanelContainer = UI.plate("panel_gold" if i == 4 else "panel", 12)
	if i != 4:
		(p.get_theme_stylebox("panel") as Plate).wash = Card.TEAL
	var c: VBoxContainer = UI.col(2)
	var pic: Control = Control.new()
	pic.custom_minimum_size.y = 148
	pic.layout_direction = Control.LAYOUT_DIRECTION_LTR
	pic.clip_contents = true
	var sun: ColorRect = Fx.rays(Color(0.55, 0.85, 1.0, 0.5), 0)
	pic.add_child(sun)
	sun.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	for k: Array in [["offset_left", -130], ["offset_right", 130], ["offset_top", -130], ["offset_bottom", 130]]:
		sun.set(k[0], k[1])
	for h: Array in HEAP[i]:
		var s: TextureRect = UI.icon("gem", 0)
		pic.add_child(s)
		s.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		s.offset_left = h[0] - h[2] / 2.0
		s.offset_right = h[0] + h[2] / 2.0
		s.offset_top = h[1] - h[2] / 2.0
		s.offset_bottom = h[1] + h[2] / 2.0
	c.add_child(pic)
	var n: HBoxContainer = UI.row(8)
	n.alignment = BoxContainer.ALIGNMENT_CENTER
	n.add_child(UI.bright("%d" % Store.gems(g, id), 38, UI.GOLD, UI.TITLE))
	if twice:
		n.add_child(UI.label("به‌جای %d" % Store.PRODUCTS[id]["gems"], 18, UI.MUTED))
	c.add_child(n)
	for t: Array in [[Store.PRODUCTS[id]["name"], 21, UI.SAND], ["خرید اول، دو برابر" if twice else " ", 18, Color("a8dc78")]]:
		var l: Label = UI.label(t[0], t[1], t[2], UI.BOLD)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
	c.add_child(_pay(m, id, redraw))
	p.add_child(c)
	return p
