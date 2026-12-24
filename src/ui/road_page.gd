class_name RoadPage
extends RefCounted
## The road of honour and the small shop.

const PIC: Dictionary = {"coins": "coins", "gems": "gem", "vial": "vial", "scroll": "scroll"}
const NAME: Dictionary = {"coins": "سکه", "gems": "الماس", "vial": "شیشه‌ی نیرو", "scroll": "تحلیل مربی"}


static func open(m: Main) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop("راه افتخار", m.refresh)
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(box)
		var now: int = Road.at(g)
		var pts: int = int(g.s["road"]["pts"])
		var p: PanelContainer = UI.plate("panel_gold", 16)
		var c: VBoxContainer = UI.col(8)
		var h: HBoxContainer = UI.row(12)
		h.add_child(Card.level(maxi(1, now), 74))
		var v: VBoxContainer = UI.grow(UI.col(4))
		v.add_child(UI.bright("پله‌ی %d از %d" % [now, Road.FREE.size()], 29, UI.GOLD, UI.TITLE))
		v.add_child(UI.bar(1.0 if now >= Road.FREE.size() else float(pts % Road.STEP) / Road.STEP, UI.GOLD, 18))
		v.add_child(UI.label(
			"%d روز مانده" % Road.left(g) if now >= Road.FREE.size() else "%d امتیاز تا پله‌ی بعد، %d روز مانده" % [Road.STEP - pts % Road.STEP, Road.left(g)],
			19,
			UI.SAND
		))
		h.add_child(v)
		c.add_child(h)
		c.add_child(UI.wrap(
			"هر نبرد %d امتیاز، برد %d تای دیگر، مأموریت %d، نبرد تمرینی %d. آخر ماه هر جایزه‌ی مانده خودش به تو می‌رسد." % [Road.FIGHT, Road.WIN, Road.MISSION, Road.BOUT],
			19,
			Color("e8d3a8")
		))
		var bag: HBoxContainer = UI.row(10)
		for k: String in ["scroll", "vial"]:
			var q: HBoxContainer = UI.row(8)
			q.add_child(UI.icon(k, 44))
			q.add_child(UI.label("%s: %d" % [NAME[k], g.s["bag"][k]], 21, UI.SAND, UI.BOLD))
			bag.add_child(UI.grow(q))
		c.add_child(bag)
		c.add_child(UI.button("طومار و شیشه‌ی بیشتر", func() -> void: store(m, ["coach_10", "coach_40", "vial_10"], "", draw[0]), "dark", 21, "shop"))
		p.add_child(c)
		box.add_child(p)
		if Road.waiting(g) > 1:
			box.add_child(UI.button("همه‌ی %d جایزه را بردار" % Road.waiting(g), func() -> void:
				for lane: int in 2:
					for i: int in Road.FREE.size():
						_take(m, g, lane, i, false)
				m.reward("coin")
				App.sfx("coins")
				App.save()
				m._top()
				draw[0].call(), "gold", 28, "chest"))
		var hd: HBoxContainer = UI.row(8)
		for t: Array in [["رایگان", UI.SAND], ["راه طلایی", UI.GOLD]]:
			var l: Label = UI.bright(t[0], 25, t[1], UI.TITLE)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			hd.add_child(UI.grow(l))
			if t[0] == "رایگان":
				var gap: Control = Control.new()
				gap.custom_minimum_size.x = 60
				hd.add_child(gap)
		box.add_child(hd)
		if not g.s["road"]["gold"]:
			box.add_child(UI.button("باز کردن راه طلایی", func() -> void: store(m, ["road"], "", draw[0]), "green", 25, "lock"))
		for i: int in Road.FREE.size():
			var r: HBoxContainer = UI.row(8)
			r.add_child(UI.grow(_tile(m, g, 0, i, draw[0])))
			r.add_child(_step(i, now, float(pts % Road.STEP) / Road.STEP))
			r.add_child(UI.grow(_tile(m, g, 1, i, draw[0])))
			box.add_child(r)
			if i == mini(now, Road.FREE.size() - 1) and i > 2 and Road.waiting(g) == 0:
				LeaguePage._show(r)
	draw[0].call()


## The number of a step on the road that runs through all of them; gold as far as you have come.
static func _step(i: int, now: int, part: float) -> Control:
	var c: Control = Control.new()
	c.custom_minimum_size.x = 64
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var x: float = c.size.x / 2.0
		var top: float = -7.0 if i > 0 else c.size.y / 2.0
		var end: float = c.size.y + 7.0 if i < Road.FREE.size() - 1 else c.size.y / 2.0
		c.draw_line(Vector2(x, top), Vector2(x, end), Color("150b06"), 14.0)
		c.draw_line(Vector2(x, top), Vector2(x, end), Color("4a3320"), 8.0)
		var mid: float = c.size.y / 2.0
		if i < now:
			c.draw_line(Vector2(x, top), Vector2(x, mid if i == now - 1 and part < 0.5 else end if i < now - 1 else mid), UI.GOLD, 8.0)
		if i == now - 1:
			c.draw_line(Vector2(x, mid), Vector2(x, lerpf(mid, end, minf(1.0, part * 2.0))), UI.GOLD, 8.0)
		if i == now:
			c.draw_line(Vector2(x, top), Vector2(x, lerpf(top, mid, maxf(0.0, part * 2.0 - 1.0))), UI.GOLD, 8.0))
	var k: Control = Card.level(i + 1, 64 if i == now else 54)
	if i > now:
		k.modulate = Color(0.55, 0.5, 0.48)
	c.add_child(k)
	k.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var h: float = 32.0 if i == now else 27.0
	k.offset_left = -h
	k.offset_right = h
	k.offset_top = -h
	k.offset_bottom = h
	return c


static func _tile(m: Main, g: Game, lane: int, i: int, redraw: Callable) -> Control:
	var pr: Array = (Road.GOLD if lane == 1 else Road.FREE)[i]
	var got: bool = i in g.s["road"]["got"][lane]
	var can: bool = Road.can(g, lane, i)
	var p: PanelContainer = UI.plate("panel_gold" if can else "panel_dim" if got or i >= Road.at(g) else "panel", 8)
	p.custom_minimum_size.y = 84
	var r: HBoxContainer = UI.row(8)
	r.add_child(UI.icon(PIC[pr[0]], 58))
	var v: VBoxContainer = UI.grow(UI.col(-4))
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(UI.bright("%d" % Road.amount(g, pr), 27, UI.GOLD if can else UI.SAND, UI.TITLE))
	v.add_child(UI.label("بردار!" if can else "گرفتی" if got else NAME[pr[0]], 17, UI.SAND if can else UI.MUTED, UI.BOLD))
	r.add_child(v)
	if lane == 1 and not g.s["road"]["gold"]:
		r.add_child(UI.icon("lock", 34))
	p.add_child(r)
	if got:
		p.modulate = Color(0.62, 0.58, 0.56)
	if not can:
		return p
	return UI.tap(p, func() -> void:
		_take(m, g, lane, i, true)
		redraw.call())


static func _take(m: Main, g: Game, lane: int, i: int, loud: bool) -> void:
	var t: Array = Road.take(g, lane, i)
	if t.is_empty() or not loud:
		return
	App.save()
	App.sfx("gem" if t[0] == "gems" else "coins")
	if t[0] in ["coins", "gems"]:
		m.reward("gem" if t[0] == "gems" else "coin")
		m._top()
	else:
		m.toast("%d %s" % [t[1], NAME[t[0]]])


## What costs real money. Until the platform's shop is connected nothing is charged and the sheet says so.
static func store(m: Main, ids: Array, why: String, back: Callable = Callable()) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop("فروشگاه", back)
	if why != "":
		box.add_child(UI.wrap(why, 22, UI.SAND, UI.BOLD))
	for id: String in ids:
		var d: Dictionary = Store.PRODUCTS[id]
		var p: PanelContainer = UI.plate("panel", 16)
		(p.get_theme_stylebox("panel") as Plate).wash = Card.VIOLET if id == "road" else Card.TEAL
		var r: HBoxContainer = UI.row(14)
		r.add_child(UI.icon("laurel" if id == "road" else "vial" if id == "vial_10" else "scroll", 96))
		var v: VBoxContainer = UI.grow(UI.col(4))
		v.add_child(UI.bright(d["name"], 29, Color.WHITE, UI.TITLE))
		v.add_child(UI.wrap(d["text"], 20, Color("eadbc0")))
		if id == "road" and Road.left(g) <= Road.LATE and Store.can(g, id):
			v.add_child(UI.wrap("فقط %d روز از این ماه مانده، پس ماه بعد هم رایگان رویش است." % Road.left(g), 20, UI.GOLD, UI.BOLD))
		var b: Button = UI.button("%s تومان" % _price(d["toman"]), func() -> void: _buy(m, id), "green", 25)
		b.disabled = not Store.can(g, id)
		v.add_child(b)
		r.add_child(v)
		p.add_child(r)
		box.add_child(p)
	if "road" in ids:
		var f: HFlowContainer = UI.flow(8)
		var sum: Dictionary = {}
		for x: Array in Road.GOLD:
			sum[x[0]] = int(sum.get(x[0], 0)) + Road.amount(g, x)
		for k: String in sum:
			f.add_child(UI.chip("%d %s" % [sum[k], NAME[k]], UI.PANEL_2, UI.SAND, 21))
		box.add_child(UI.label("روی هم در ۲۰ پله:", 21, UI.GOLD, UI.BOLD))
		box.add_child(f)
	if not Store.LIVE:
		box.add_child(UI.wrap("نسخه‌ی آزمایشی: پرداخت هنوز وصل نیست. قیمت‌ها نمونه است و پولی کم نمی‌شود.", 20, UI.MUTED))


static func _price(n: int) -> String:
	return "%d٬%03d" % [n / 1000, n % 1000]


static func _buy(m: Main, id: String, done: Callable = Callable()) -> void:
	if Store.LIVE:
		return                          # the payment of the platform comes here
	m.ask("خرید آزمایشی", "پرداخت واقعی هنوز وصل نیست. برای امتحان، «%s» بدون پول به تو داده می‌شود." % Store.PRODUCTS[id]["name"], "امتحانی بده", func() -> void:
		if Store.deliver(App.game, id):
			App.save()
			App.sfx("purchase")
			if done.is_valid():
				done.call()
				m.reward("coin" if id in Store.PURSES else "gem")
			else:
				m.close()
			m.toast("%s رسید." % Store.PRODUCTS[id]["name"]))
