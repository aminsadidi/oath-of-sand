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
	box.add_child(UI.wrap("فروشنده هر روز با بار تازه می‌آید و فقط وسایل لیگ خودت را دارد. سلاح واقعی، روزی یکی.", 21, UI.MUTED))
	for it: Dictionary in g.s["shop"]:
		var cost: int = Items.price(it)
		var b: Button = UI.button(str(cost), func() -> void:
			if m.did(g.buy_item(it["id"]), "%s به انبار رفت." % Items.name(it)):
				App.sfx("purchase", -4.0), "gold", 24, "coin")
		b.disabled = cost > int(g.s["coins"])
		box.add_child(item_card(it, b))
	box.add_child(UI.button("بار تازه: %d الماس" % Game.COST["shop"], func() -> void: m.did(g.refresh_shop(), "بار تازه رسید."), "dark", 24, "gem"))


static func _store(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var fix: int = g.repair_cost()
	if fix > 0:
		box.add_child(UI.button("تعمیر همه‌ی وسایل تیم: %d سکه" % fix, func() -> void: m.did(g.repair_all(), "همه چیز مثل روز اول شد."), "gold", 24, "hammer"))
	if g.s["items"].is_empty():
		box.add_child(UI.wrap("انبار خالی است. هرچه بخری یا از تن کسی دربیاوری اینجا می‌آید.", 23, UI.MUTED))
	for it: Dictionary in g.s["items"]:
		box.add_child(item_card(it, UI.button("بفروش %d" % g.sell_price(it), func() -> void:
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
		r.add_child(UI.portrait(x, 130))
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
