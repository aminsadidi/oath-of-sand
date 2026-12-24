class_name MarketPage
extends RefCounted
## The daily merchant, the store room and the gladiator market.


static func build(m: Main, box: VBoxContainer) -> void:
	match m.tabs("market", [["فروشنده", "shop"], ["انبار", "chest"], ["گلادیاتور", "team"]], box):
		0: _shop(m, box)
		1: _store(m, box)
		2: _people(m, box)


static func item_card(it: Dictionary, side: Control = null, gain: String = "", good: bool = true) -> PanelContainer:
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
	if gain != "":
		c.add_child(UI.label(gain, 20, Color("a8dc78") if good else Color("ff9a80"), UI.BOLD))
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
	mr.add_child(UI.portrait({"face": "@merchant", "name": "ف"}, 126, UI.GOLD))
	var mc: VBoxContainer = UI.col(2)
	UI.grow(mc)
	var hi: Array = [
		"«تازه از بارانداز رسیده. دست نزن، بخر!»", "«این یکی را یک قهرمان مرده پوشیده بود. خوش‌یمن است!»",
		"«برای تو؟ همان قیمت همیشگی. یعنی گران.»", "«زنگ نیست، خون خشک است. ارزش دارد!»",
	]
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
	box.add_child(UI.button("بار تازه: %d" % Game.COST["shop"], func() -> void: m.did(Kit.refresh_shop(g), "بار تازه رسید."), "dark", 25, "gem"))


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
	c.add_child(_helps(it))
	var b: Button = UI.button(str(cost), func() -> void: _buy(m, it), "green", 26, "coin")
	b.custom_minimum_size.y = 66
	b.disabled = cost > int(g.s["coins"])
	c.add_child(b)
	c.add_child(_gem_button(Exchange.direct(g, cost), func() -> void: _buy(m, it, true)))
	p.add_child(c)
	return p


## The same thing for diamonds.
static func _gem_button(cost: int, call: Callable) -> Button:
	var b: Button = UI.button(str(cost), call, "dark", 23, "gem")
	b.custom_minimum_size.y = 56
	return b


## Whom of your people it helps most, and by how much. Bare hands come first.
static func _best(it: Dictionary) -> Array:
	var out: Array = [{}, 0]
	for x: Dictionary in App.game.s["glads"]:
		var now: Dictionary = x["gear"].get(Items.slot(it), {})
		var d: int = Items.power(it) * (100 if now.is_empty() else 1) - (0 if now.is_empty() else Items.power(now))
		if d > int(out[1]):
			out = [x, d]
	return out


## The same as a line on the card.
static func _helps(it: Dictionary) -> Control:
	var w: Array = _best(it)
	var best: Dictionary = w[0]
	var by: int = w[1]
	var r: HBoxContainer = UI.row(8)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.custom_minimum_size.y = 40
	if best.is_empty():
		r.add_child(UI.label("بهترش را داری", 18, UI.MUTED))
		return r
	r.add_child(UI.portrait(best, 38))
	var bare: bool = not best["gear"].has(Items.slot(it))
	r.add_child(UI.label("ندارد" if bare else "+%d قدرت" % by, 19, Color("a8dc78"), UI.BOLD))
	return r


static func _buy(m: Main, it: Dictionary, with_gems: bool = false) -> bool:
	if not m.did(Kit.buy_item(App.game, it["id"], with_gems), "%s به انبار رفت." % Items.name(it)):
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
			m.close_all(), "green", 32, "coin")
	b.disabled = cost > int(g.s["coins"])
	var two: HBoxContainer = UI.row(10)
	two.add_child(UI.grow(b))
	var gb: Button = _gem_button(Exchange.direct(g, cost), func() -> void:
		if _buy(m, it, true):
			m.close_all())
	gb.custom_minimum_size.x = 190
	two.add_child(gb)
	box.add_child(two)
	if not g.s["glads"].is_empty():
		var who: Dictionary = _best(it)[0]
		try_on.call(who if not who.is_empty() else g.s["glads"][0])


static func _store(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var fix: int = Kit.repair_cost(g)
	if fix > 0:
		box.add_child(UI.button("تعمیر همه‌ی وسایل تیم: %d سکه" % fix, func() -> void: m.did(Kit.repair_all(g), "همه چیز مثل روز اول شد."), "green", 24, "hammer"))
	if g.s["items"].is_empty():
		box.add_child(UI.wrap("انبار خالی است. هرچه بخری یا از تن کسی دربیاوری اینجا می‌آید.", 23, UI.MUTED))
	for it: Dictionary in g.s["items"]:
		box.add_child(item_card(it, UI.button("بفروش %d" % Kit.sell_price(g, it), func() -> void:
			m.reward("coin")
			Kit.sell_item(g, it["id"])
			App.sfx("coins", -6.0)
			m.refresh(), "dark", 20)))


const TALENT: Array[Color] = [Color("4a4038"), Color("3f5a34"), Color("1f5f8c"), Color("5b3486"), Color("8a5a12")]


## Gladiators for sale: the colour of the card is the talent, a lock shows who is still out of reach.
static func _people(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var mine: Array = g.s["glads"].filter(func(x: Dictionary) -> bool: return int(x.get("sale", 0)) > 0)
	box.add_child(Card.stats([
		[str(maxi(0, g.capacity() - g.s["glads"].size())), "تخت خالی"],
		[str(Trade.cap(g)), "سقف قدرت پایه"],
		[str(mine.size()), "فروشی از تیم تو"],
		["%d٪" % Trade.FEE, "کارمزد فروش"],
	]))
	for i: int in g.s["market"].size():
		box.add_child(_offer(m, i))
	box.add_child(UI.button("آدم‌های تازه: %d" % Game.COST["people"], func() -> void: m.did(Trade.refresh(g), "کاروان تازه رسید."), "dark", 25, "gem"))
	box.add_child(UI.wrap(
		"مدرسه‌های دیگر هم از همین بازار می‌خرند؛ هر پیشنهاد چند روز بیشتر نمی‌ماند. هرکس را بخری دست‌خالی می‌آید. نظر بازار از روی معامله‌های اخیر حساب می‌شود.",
		20,
		UI.MUTED
	))


static func _offer(m: Main, i: int) -> Control:
	var g: Game = App.game
	var o: Dictionary = g.s["market"][i]
	var x: Dictionary = o["g"]
	var need: int = Trade.need(g, x)
	var p: PanelContainer = UI.plate("panel", 14)
	(p.get_theme_stylebox("panel") as Plate).wash = TALENT[clampi(int(x["talent"]) - 1, 0, 4)]
	var c: VBoxContainer = UI.col(10)
	var r: HBoxContainer = UI.row(14)
	var face: Control = UI.portrait(x, 176, UI.GOLD)
	if need > 0:
		face.modulate = Color(0.5, 0.46, 0.45)
	var hold: Control = Control.new()
	hold.layout_direction = Control.LAYOUT_DIRECTION_LTR
	hold.custom_minimum_size = Vector2(176, 176)
	hold.add_child(UI.full(face))
	var coin: Control = Card.level(Renown.of(x), 54)
	hold.add_child(coin)
	coin.position = Vector2(-8, -8)
	r.add_child(UI.tap(hold, func() -> void: TeamPage.open(m, x, true)))
	var t: VBoxContainer = UI.col(5)
	UI.grow(t)
	t.add_child(UI.bright(x["name"], 30, Color.WHITE, UI.TITLE))
	t.add_child(UI.label("%s، %s، %d ساله" % [DB.c()["nations"][x["nation"]]["name"], DB.c()["classes"][x["cls"]]["name"], x["age"]], 20, Color("e4d3b6")))
	var stars: HBoxContainer = UI.row(1)
	for k: int in 5:
		var st: TextureRect = UI.icon("star", 26)
		st.modulate = Color.WHITE if k < int(x["talent"]) else Color(0.12, 0.10, 0.09, 0.8)
		stars.add_child(st)
	t.add_child(stars)
	var f: HFlowContainer = UI.flow(6)
	for id: String in x["seen"]:
		f.add_child(UI.chip(DB.trait_def(id)["name"], UI.PANEL_2, UI.GOLD, 17))
	f.add_child(UI.chip("%d روز مانده" % maxi(1, int(o.get("until", 0)) - int(g.s["day"])), UI.PANEL_2, UI.MUTED, 17))
	t.add_child(f)
	r.add_child(t)
	c.add_child(r)
	var gr: HBoxContainer = UI.row(10)
	gr.add_child(GiftView.strip(x, 62, 6))
	c.add_child(UI.tap(gr, func() -> void: TeamPage.open(m, x, true)))
	c.add_child(Card.stats(Glad.STATS.map(func(st: String) -> Array: return [str(x[st]), DB.c()["stats"][st]])))
	var gd: Dictionary = Trade.guide(g, x)
	var word: Array = ["ارزان", UI.GREEN.lightened(0.3)] if int(o["price"]) < int(gd["low"]) else ["گران", UI.RED.lightened(0.45)] if int(o["price"]) > int(gd["high"]) else ["منصفانه", UI.GOLD]
	if Trade.gems(g, o) > 0:
		c.add_child(UI.label("صاحبش فقط الماس می‌خواهد. قیمت %s است." % word[0], 20, word[1], UI.BOLD))
	else:
		c.add_child(UI.label("نظر بازار: %d تا %d سکه، %s" % [gd["low"], gd["high"], word[0]], 20, word[1], UI.BOLD))
	var q: HBoxContainer = UI.row(8)
	if not o["scouted"]:
		q.add_child(UI.grow(UI.button("پرس‌وجو: %d" % g.money(12), func() -> void: m.did(Trade.scout(g, i), "حالا اخلاقش را می‌دانی."), "dark", 21, "eye")))
	var b: Button
	if need > 0:
		b = UI.button("لیگ بالاتر" if need == 99 else "سطح %d مدرسه" % need, func() -> void: m._levels(), "dark", 22, "lock")
	else:
		var dear: int = Trade.gems(g, o)
		b = UI.button(str(dear if dear > 0 else o["price"]), func() -> void:
			if m.did(Trade.buy(g, i), "%s به مدرسه آمد." % x["name"]):
				App.sfx("purchase", -4.0), "gold" if dear > 0 else "green", 27, "gem" if dear > 0 else "coin")
		b.disabled = dear == 0 and int(o["price"]) > int(g.s["coins"])
	q.add_child(UI.grow(b))
	c.add_child(q)
	p.add_child(c)
	return p
