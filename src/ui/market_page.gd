class_name MarketPage
extends RefCounted
## The daily merchant, the store room and the gladiator market.


static func build(m: Main, box: VBoxContainer) -> void:
	match m.tabs("market", ["فروشنده", "انبار", "گلادیاتور"], box):
		0: _shop(m, box)
		1: _store(m, box)
		2: _people(m, box)


static func item_card(it: Dictionary, side: Control = null) -> PanelContainer:
	var d: Dictionary = DB.item_def(it["type"])
	var p: PanelContainer = UI.panel(UI.PANEL, 12)
	var r: HBoxContainer = UI.row(12)
	r.add_child(UI.item_pic(it, 108))
	var c: VBoxContainer = UI.col(3)
	UI.grow(c)
	c.add_child(UI.wrap(Items.name(it), 24, UI.SAND if int(it["rar"]) == 0 else UI.RARITY[it["rar"]].lightened(0.2), UI.BOLD))
	var line: String = "%s، %s" % ["دست‌ساز" if Items.is_pit(it) else DB.c()["rarities"][it["rar"]]["name"], DB.c()["slots"][d["slot"]]]
	if d.has("dmg"):
		line += "، ضربه %d" % (int(d["dmg"]) * Items.power(it) / 100)
	if d.has("armor"):
		line += "، زره %d" % (int(d["armor"]) * Items.power(it) / 100)
	if d.has("block"):
		line += "، دفاع +%d" % d["block"]
	c.add_child(UI.wrap(line, 20, UI.MUTED))
	for k: String in it["perks"]:
		c.add_child(UI.wrap("%s: %s" % [DB.c()["perks"][k]["name"], DB.c()["perks"][k]["desc"]], 18, UI.GOLD))
	if Items.dur(it) < 100:
		c.add_child(UI.label("سلامت %d٪" % Items.dur(it), 18, UI.RED.lightened(0.3) if Items.dur(it) < 40 else UI.MUTED))
	r.add_child(c)
	if side:
		side.custom_minimum_size = Vector2(142, 66)
		side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(side)
	p.add_child(r)
	return p


static func _shop(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var mp: PanelContainer = UI.plate("panel", 14)
	var mr: HBoxContainer = UI.row(14)
	var who: String = "res://assets/art/people/merchant.webp"
	if ResourceLoader.exists(who):
		var t: TextureRect = UI.icon("shop", 130)
		t.texture = load(who)
		mr.add_child(t)
	else:
		mr.add_child(UI.icon("shop", 104))
	var mc: VBoxContainer = UI.col(2)
	UI.grow(mc)
	var hi: Array = ["«تازه از بارانداز رسیده. دست نزن، بخر!»", "«این یکی را یک قهرمان مرده پوشیده بود. خوش‌یمن است!»", "«برای تو؟ همان قیمت همیشگی. یعنی گران.»", "«زنگ نیست، خون خشک است. ارزش دارد!»"]
	mc.add_child(UI.wrap(hi[int(g.s["day"]) % hi.size()], 24, UI.SAND, UI.BOLD))
	mc.add_child(UI.wrap("هر روز بار تازه، فقط وسایل لیگ خودت. سلاح واقعی، روزی یکی.", 19, UI.MUTED))
	mr.add_child(mc)
	mp.add_child(mr)
	box.add_child(mp)
	var gr: GridContainer = GridContainer.new()
	gr.columns = 2
	gr.add_theme_constant_override("h_separation", 14)
	gr.add_theme_constant_override("v_separation", 14)
	for it: Dictionary in g.s["shop"]:
		gr.add_child(UI.grow(_ware(m, it)))
	box.add_child(gr)
	box.add_child(UI.button("بار تازه: %d" % Game.COST["shop"], func() -> void: m.did(g.refresh_shop(), "بار تازه رسید."), "dark", 25, "gem"))


const GLOW: Array = [Color(0.75, 0.55, 0.35, 0.35), Color(0.35, 0.70, 1.0, 0.8), Color(0.72, 0.35, 1.0, 0.85), Color(1.0, 0.72, 0.2, 1.0)]


## One thing on the stall: painted picture, light of its rarity, price plate. A tap shows it closer.
static func _ware(m: Main, it: Dictionary) -> Control:
	var g: Game = App.game
	var cost: int = Items.price(it)
	var rar: int = int(it["rar"])
	var p: PanelContainer = UI.plate("panel_gold" if rar == 3 else "panel", 14)
	var c: VBoxContainer = UI.col(6)
	var h: Control = show(it, 172)
	UI.tap(h, func() -> void: _look(m, it))
	c.add_child(h)
	var n: Label = UI.wrap(Items.name(it), 23, UI.SAND if rar == 0 else UI.RARITY[rar].lightened(0.25), UI.BOLD)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.custom_minimum_size.y = 62
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	c.add_child(n)
	var l: Label = UI.label(facts(it), 19, UI.MUTED)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(l)
	var b: Button = UI.button(str(cost), func() -> void: _buy(m, it), "gold", 26, "coin")
	b.custom_minimum_size.y = 66
	b.disabled = cost > int(g.s["coins"])
	c.add_child(b)
	p.add_child(c)
	return p


static func _buy(m: Main, it: Dictionary) -> bool:
	if not m.did(App.game.buy_item(it["id"]), "%s به انبار رفت." % Items.name(it)):
		return false
	App.sfx("purchase", -4.0)
	return true


## The picture floating in its own light.
static func show(it: Dictionary, size: int) -> Control:
	var h: Control = Control.new()
	h.custom_minimum_size.y = size
	var r: ColorRect = Fx.rays(GLOW[int(it["rar"])], 0)
	h.add_child(r)
	var t: TextureRect = UI.item_art(it)
	if t:
		h.add_child(t)
	for x: Control in [r, t]:
		if x:
			var k: float = size * (0.72 if x == r else 0.47)
			x.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
			x.offset_left = -k
			x.offset_right = k
			x.offset_top = -k
			x.offset_bottom = k
	if t and int(it["rar"]) > 0:
		t.ready.connect(func() -> void:
			var y: float = t.position.y
			var w: Tween = t.create_tween().set_loops()
			w.tween_property(t, "position:y", y - 7.0, 1.3).set_trans(Tween.TRANS_SINE)
			w.tween_property(t, "position:y", y + 3.0, 1.3).set_trans(Tween.TRANS_SINE), CONNECT_DEFERRED)
	return h


static func facts(it: Dictionary) -> String:
	var d: Dictionary = DB.item_def(it["type"])
	var l: Array = [DB.c()["slots"][d["slot"]]]
	for k: Array in [["dmg", "ضربه"], ["armor", "زره"]]:
		if d.has(k[0]):
			l.append("%s %d" % [k[1], int(d[k[0]]) * Items.power(it) / 100])
	if d.has("block"):
		l.append("دفاع +%d" % d["block"])
	return "، ".join(l)


## Close look: big picture, what it does, and how it looks on each of your people before you pay.
static func _look(m: Main, it: Dictionary) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop(Items.name(it))
	var top: HBoxContainer = UI.row(10)
	top.add_child(UI.grow(show(it, 330)))
	var room: Array = [null]
	var stand: Control = Control.new()
	stand.custom_minimum_size = Vector2(290, 400)
	top.add_child(stand)
	box.add_child(top)
	var note: Label = UI.wrap("", 22, UI.SAND, UI.BOLD)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var slot: String = Items.slot(it)
	var try_on: Callable = func(x: Dictionary) -> void:
		UI.clear(stand)
		var gear: Dictionary = x["gear"].duplicate()
		gear[slot] = it
		room[0] = DressRoom.make(x)
		room[0].fighter.wear(gear)
		stand.add_child(UI.full(room[0]))
		var now: Dictionary = x["gear"].get(slot, {})
		var d: int = Items.power(it) - (Items.power(now) if not now.is_empty() else 0)
		note.text = Fa.digits("%s الان %s دارد. قدرت این یکی %s%d است." % [x["name"], Items.name(now) if not now.is_empty() else "هیچ‌چیز", "+" if d >= 0 else "", d])
		note.add_theme_color_override("font_color", UI.GREEN.lightened(0.2) if d > 0 else UI.RED.lightened(0.3))
	var row: HFlowContainer = UI.flow(8)
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	for x: Dictionary in g.s["glads"]:
		row.add_child(UI.tap(UI.portrait(x, 84), func() -> void: try_on.call(x)))
	box.add_child(note)
	box.add_child(row)
	var l: Label = UI.wrap(facts(it), 23, UI.GOLD, UI.BOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(l)
	for k: String in it["perks"]:
		box.add_child(UI.wrap("%s: %s" % [DB.c()["perks"][k]["name"], DB.c()["perks"][k]["desc"]], 21, UI.SAND))
	var cost: int = Items.price(it)
	var b: Button = UI.button("بخر: %d" % cost, func() -> void:
		if _buy(m, it):
			m.close_all(), "gold", 32, "coin")
	b.disabled = cost > int(g.s["coins"])
	box.add_child(b)
	if not g.s["glads"].is_empty():
		try_on.call(g.s["glads"][0])


static func _store(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var fix: int = g.repair_cost()
	if fix > 0:
		box.add_child(UI.button("تعمیر همه‌ی وسایل تیم: %d سکه" % fix, func() -> void: m.did(g.repair_all(), "همه چیز مثل روز اول شد."), "gold", 24, "hammer"))
	if g.s["items"].is_empty():
		box.add_child(UI.wrap("انبار خالی است. هرچه بخری یا از تن کسی دربیاوری اینجا می‌آید.", 23, UI.MUTED))
	for it: Dictionary in g.s["items"]:
		box.add_child(item_card(it, UI.button("بفروش %d" % g.sell_price(it), func() -> void:
			m.reward("coin")
			g.sell_item(it["id"])
			App.sfx("coins", -6.0)
			m.refresh(), "dark", 20)))


static func _people(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	box.add_child(UI.wrap("جای خالی خوابگاه: %d. هرکس را بخری دست‌خالی می‌آید." % (g.capacity() - g.s["glads"].size()), 21, UI.MUTED))
	for i: int in g.s["market"].size():
		var o: Dictionary = g.s["market"][i]
		var x: Dictionary = o["g"]
		var p: PanelContainer = UI.panel(UI.PANEL, 12)
		var c: VBoxContainer = UI.col(10)
		var r: HBoxContainer = UI.row(14)
		r.add_child(UI.portrait(x, 168))
		var t: VBoxContainer = UI.col(4)
		UI.grow(t)
		t.add_child(UI.label(x["name"], 27, UI.SAND, UI.BOLD))
		t.add_child(UI.label("%s، %s، %d ساله" % [DB.c()["nations"][x["nation"]]["name"], DB.c()["classes"][x["cls"]]["name"], x["age"]], 20, UI.MUTED))
		var f: HFlowContainer = UI.flow(6)
		for st: String in Glad.STATS:
			f.add_child(UI.chip("%s %d" % [DB.c()["stats"][st], x[st]], UI.PANEL_2, UI.SAND, 17))
		for id: String in x["seen"]:
			f.add_child(UI.chip(DB.trait_def(id)["name"], UI.PANEL_2, UI.GOLD, 17))
		t.add_child(f)
		r.add_child(t)
		c.add_child(r)
		var q: HBoxContainer = UI.row(8)
		q.add_child(UI.grow(UI.button("ببین", func() -> void: TeamPage.open(m, x, true), "dark", 21)))
		if not o["scouted"]:
			q.add_child(UI.grow(UI.button("پرس‌وجو: %d" % g.money(12), func() -> void: m.did(g.scout(i), "حالا اخلاقش را می‌دانی."), "dark", 21, "eye")))
		var b: Button = UI.button(str(o["price"]), func() -> void:
			if m.did(g.buy_glad(i), "%s به مدرسه آمد." % x["name"]):
				App.sfx("purchase", -4.0), "gold", 24, "coin")
		b.disabled = int(o["price"]) > int(g.s["coins"])
		q.add_child(UI.grow(b))
		c.add_child(q)
		p.add_child(c)
		box.add_child(p)
