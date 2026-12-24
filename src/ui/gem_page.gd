class_name GemPage
extends RefCounted
## The stall for diamonds and coins, and the money changer.

const HEAP: Array = [[[0, 4, 92]], [[-34, 16, 80], [32, 18, 80], [0, -16, 88]], [[-62, 18, 74], [62, 18, 74], [-30, -14, 82], [30, -14, 82], [0, 22, 96]]]
## What a pack is good for, reckoned with the real prices.
const WORTH: Dictionary = {
	"gems_1": "۱۶ روز درمان فوری", "gems_2": "یک ساختمان از صفر تا آخر، بی‌انتظار", "gems_3": "سه ساختمان از صفر تا آخر، بی‌انتظار",
	"gems_4": "همه‌ی ساختمان‌ها و ورزشگاه، بی‌انتظار", "gems_5": "۲۲۵ تمرین فشرده، بی‌انتظار",
}
const STEPS: Array[int] = [10, 25, 50, 100]


static func open(m: Main, why: String = "", tab: int = 0) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop("فروشگاه", m.refresh)
	var now: Array = [tab]
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(box)
		m._top()
		if why != "":
			box.add_child(UI.wrap(why, 23, UI.GOLD, UI.BOLD))
		box.add_child(Main.segments([["الماس", "gem"], ["سکه", "coins"], ["صرافی", "coin"]], now[0], func(i: int) -> void:
			now[0] = i
			draw[0].call()))
		match now[0]:
			0: _gems(m, g, box, draw[0])
			1: _coins(m, g, box, draw[0])
			2: _changer(m, g, box, draw[0])
		if now[0] < 2 and not Store.LIVE:
			box.add_child(UI.wrap("نسخه‌ی آزمایشی: پرداخت هنوز وصل نیست. قیمت‌ها نمونه است و پولی کم نمی‌شود.", 20, UI.MUTED))
	draw[0].call()


static func _grid() -> GridContainer:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	return grid


static func _gems(m: Main, g: Game, box: VBoxContainer, redraw: Callable) -> void:
	if Store.can(g, "start"):
		box.add_child(_wide(m, g, "start", "%d روز دیگر" % (Store.START_DAYS + 1 - int(g.s["day"])), redraw))
	box.add_child(_wide(m, g, "card", "%d روز مانده" % Store.card(g) if Store.card(g) > 0 else "", redraw))
	var grid: GridContainer = _grid()
	for i: int in 4:
		grid.add_child(UI.grow(_pack(m, g, Store.PACKS[i], redraw)))
	box.add_child(grid)
	box.add_child(_pack(m, g, Store.PACKS[4], redraw))


static func _coins(m: Main, g: Game, box: VBoxContainer, redraw: Callable) -> void:
	box.add_child(UI.wrap("به پول «%s» حساب شده. هر لیگ که بالا بروی، کیسه‌ها پرتر می‌شوند." % DB.c()["leagues"][int(g.s["league"]) - 1]["name"], 21, UI.MUTED))
	var grid: GridContainer = _grid()
	for i: int in 2:
		grid.add_child(UI.grow(_pack(m, g, Store.PURSES[i], redraw)))
	box.add_child(grid)
	box.add_child(_pack(m, g, Store.PURSES[2], redraw))


## Two counters. What goes in and what comes out stands on each of them.
static func _changer(m: Main, g: Game, box: VBoxContainer, redraw: Callable) -> void:
	for way: int in 2:
		var p: PanelContainer = UI.plate("panel", 16)
		(p.get_theme_stylebox("panel") as Plate).wash = Card.TEAL if way == 0 else Card.BROWN
		var c: VBoxContainer = UI.col(10)
		p.add_child(c)
		c.add_child(UI.bright(["الماس بده، سکه بگیر", "سکه بده، الماس بگیر"][way], 28, Color.WHITE, UI.TITLE))
		var most: int = int(g.s["gems"]) if way == 0 else Exchange.most(g)
		var n: Array = [mini(10, most)]
		var row: HBoxContainer = UI.row(10)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		var go: Array = [null]
		var show: Callable = func() -> void:
			UI.clear(row)
			var a: Control = UI.money(n[0], "gem", 36)
			var b: Control = UI.money(Exchange.coins_for(g, n[0]) if way == 0 else Exchange.price_of(g, n[0]), "coin", 36)
			row.add_child(a if way == 0 else b)
			row.add_child(UI.bright("←", 36, UI.GOLD, UI.BOLD))
			row.add_child(b if way == 0 else a)
			go[0].disabled = n[0] <= 0
		var steps: HBoxContainer = UI.row(8)
		for k: int in STEPS:
			var b: Button = UI.button(str(k), func() -> void:
				n[0] = k
				show.call(), "dark", 22)
			b.disabled = k > most
			steps.add_child(UI.grow(b))
		var all: Button = UI.button("همه", func() -> void:
			n[0] = most
			show.call(), "dark", 22)
		all.disabled = most <= 0
		steps.add_child(UI.grow(all))
		go[0] = UI.button("عوض کن", func() -> void:
			var no: String = Exchange.to_coins(g, n[0]) if way == 0 else Exchange.to_gems(g, n[0])
			if no != "":
				m.toast(no, true)
				return
			App.save()
			App.sfx("coins" if way == 0 else "gem")
			redraw.call()
			m.reward("coin" if way == 0 else "gem"), "gold", 26)
		c.add_child(row)
		c.add_child(steps)
		c.add_child(go[0])
		show.call()
		box.add_child(p)


static func _pay(m: Main, id: String, redraw: Callable) -> Button:
	var b: Button = UI.button("%s تومان" % RoadPage._price(Store.PRODUCTS[id]["toman"]), func() -> void: RoadPage._buy(m, id, redraw), "green", 24)
	b.custom_minimum_size.y = 62
	return b


static func _wide(m: Main, g: Game, id: String, note: String, redraw: Callable) -> Control:
	var d: Dictionary = Store.PRODUCTS[id]
	var p: PanelContainer = UI.plate("panel_gold" if id == "start" else "panel", 14)
	if id != "start":
		(p.get_theme_stylebox("panel") as Plate).wash = Card.VIOLET
	var r: HBoxContainer = UI.row(14)
	r.add_child(_art("res://assets/art/ui/gift.webp", 150) if id == "start" else UI.icon("sun", 112))
	var v: VBoxContainer = UI.grow(UI.col(4))
	v.add_child(UI.bright(d["name"], 29, Color.WHITE, UI.TITLE))
	v.add_child(UI.wrap(d["text"], 20, Color("eadbc0")))
	if note != "":
		v.add_child(UI.label(note, 20, UI.GOLD, UI.BOLD))
	v.add_child(_pay(m, id, redraw))
	r.add_child(v)
	p.add_child(r)
	return p


static func _art(path: String, size: int) -> TextureRect:
	var x: TextureRect = TextureRect.new()
	x.texture = load(path)
	x.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	x.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	x.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	x.custom_minimum_size = Vector2(size, size)
	x.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return x


static func _pack(m: Main, g: Game, id: String, redraw: Callable) -> Control:
	var gold: bool = id in Store.PURSES
	var i: int = (Store.PURSES if gold else Store.PACKS).find(id)
	var big: bool = i == (2 if gold else 4)
	var twice: bool = Store.times(g, id) == 0
	var p: PanelContainer = UI.plate("panel_gold" if big else "panel", 12)
	if not big:
		(p.get_theme_stylebox("panel") as Plate).wash = Card.BROWN if gold else Card.TEAL
	var c: VBoxContainer = UI.col(2)
	var pic: Control = Control.new()
	pic.custom_minimum_size.y = 230 if big else 176
	pic.layout_direction = Control.LAYOUT_DIRECTION_LTR
	pic.clip_contents = true
	var put: Callable = func(x: Control, at: Vector2, s: float) -> void:
		pic.add_child(x)
		x.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		x.offset_left = at.x - s / 2.0
		x.offset_right = at.x + s / 2.0
		x.offset_top = at.y - s / 2.0
		x.offset_bottom = at.y + s / 2.0
	put.call(Fx.rays(Color(1.0, 0.8, 0.4, 0.55) if gold or big else Color(0.55, 0.85, 1.0, 0.5), 0), Vector2.ZERO, 330.0 if big else 260.0)
	if gold:
		for h: Array in HEAP[i]:
			put.call(UI.icon("coin", 0), Vector2(h[0], h[1]), float(h[2]) * (1.3 if big else 1.0))
	else:
		put.call(_art("res://assets/art/ui/%s.webp" % id, 0), Vector2.ZERO, 226.0 if big else 172.0)
	c.add_child(pic)
	var n: HBoxContainer = UI.row(8)
	n.alignment = BoxContainer.ALIGNMENT_CENTER
	var get_: int = Store.coins(g, id) if gold else Store.gems(g, id)
	n.add_child(UI.bright("%d" % get_, 38, UI.GOLD, UI.TITLE))
	if twice:
		n.add_child(UI.label("به‌جای %d" % (get_ / 2), 18, UI.MUTED))
	c.add_child(n)
	for t: Array in [[Store.PRODUCTS[id]["name"], 21, UI.SAND], [WORTH.get(id, ""), 17, Color("d9e6e2")], ["خرید اول، دو برابر" if twice else "", 18, Color("a8dc78")]]:
		if t[0] == "":
			continue
		var l: Label = UI.wrap(t[0], t[1], t[2], UI.BOLD)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
	var sp: Control = Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	c.add_child(sp)
	c.add_child(_pay(m, id, redraw))
	p.add_child(c)
	return p
