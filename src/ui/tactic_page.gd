class_name TacticPage
extends RefCounted
## Before the fight: what the rival did lately, the ring of tactics, three saved plans, the team; orders for single men on demand.

## What a fighter can be told, with the words for it.
const STYLES: Array = [["def", "محتاط"], ["bal", "متعادل"], ["aggr", "بی‌پروا"]]
const TARGETS: Array = [["near", "نزدیک‌ترین"], ["weak", "ضعیف‌ترین"], ["strong", "قوی‌ترین"]]
const YIELDS: Array = [[0, "تا آخر"], [15, "نزدیک مرگ"], [35, "زودتر"]]
const ROWS: Array = [["front", "جلو"], ["back", "عقب"]]


static func open(m: Main, pair: Array) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop("نقشه‌ی نبرد", m.refresh)
	var more: Array = [false]
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(box)
		g.fix_lineup()
		var few: int = g.size_today() - g.sent().size()
		if few > 0:
			box.add_child(UI.wrap("%d نفر کمتر می‌فرستی. حریف کامل می‌آید و هیچ امتیازی هم به تو نمی‌دهند." % few, 21, UI.RED.lightened(0.3)))
		var bet: Control = DealPage.reminder(draw[0])
		if bet:
			box.add_child(bet)
		box.add_child(scout(g, pair))
		var foe: Dictionary = g.party(pair[1 - maxi(0, pair.find(0))])
		var card: Array = [null]
		var w: Wheel = Wheel.make(g.s["tac"], Tactic.usual(Tactic.past(g, int(foe["id"]))), func(id: String) -> void:
			App.sfx("select", -6.0)
			g.s["tac"] = id
			draw[0].call())
		box.add_child(w)
		card[0] = about(g, g.s["tac"])
		box.add_child(card[0])
		box.add_child(_plans(m, g, draw[0]))
		box.add_child(Main.title("چه کسانی می‌روند", HomePage.versus(g.size_today())))
		if Fate.sky(g) != "clear":
			box.add_child(HomePage.sky(g))
		for i: int in g.s["lineup"].size():
			box.add_child(_man(m, g, i, more[0], draw[0]))
		box.add_child(UI.button("بستن دستورهای تک‌نفره" if more[0] else "دستور جدا برای هر نفر", func() -> void:
			more[0] = not more[0]
			draw[0].call(), "dark", 22, "plus" if not more[0] else ""))
		if not pair.is_empty() and 0 in pair and Clock.phase(g) == "wait":
			box.add_child(UI.wrap("ساعت %d می‌جنگند. اگر آن وقت این‌جا باشی، وسط نبرد دستور می‌دهی؛ اگر نباشی با همین نقشه می‌روند." % g.hour_of(pair), 21, UI.GOLD, UI.BOLD))
			box.add_child(UI.button("تیم آماده است", func() -> void:
				App.save()
				App.sfx("power_up", -8.0)
				m.close(), "gold", 34, "sword"))
			return
		box.add_child(UI.button("شروع نبرد", func() -> void:
			m.close()
			FightFlow.open(m, pair, false), "gold", 34, "sword"))
	draw[0].call()


## The last fights of the rival: tactic and result. Today's one stays his secret.
static func scout(g: Game, pair: Array) -> Control:
	var idx: int = pair[1 - maxi(0, pair.find(0))]
	var t: Dictionary = g.side_team(idx)
	var p: PanelContainer = UI.plate("panel_red", 14)
	var c: VBoxContainer = UI.col(8)
	var h: HBoxContainer = UI.row(8)
	h.add_child(UI.portrait({"face": "@scout", "name": "خ"}, 76, UI.RED.lightened(0.3)))
	var hv: VBoxContainer = UI.col(0)
	UI.grow(hv)
	var nm: Label = UI.label(t["name"], 27, Color("ffd9c4"), UI.TITLE)
	nm.clip_text = true
	hv.add_child(nm)
	hv.add_child(UI.label("پنج نبرد آخرشان، تازه‌ترین اول", 19, Color("e8bfa8")))
	h.add_child(hv)
	for x: Dictionary in t["glads"].slice(0, 5):
		if t["glads"].size() < 4:
			h.add_child(UI.portrait(x, 72, UI.RED.lightened(0.3)))
	c.add_child(h)
	if t["glads"].size() >= 4:
		var pr: HBoxContainer = UI.row(6)
		for x: Dictionary in t["glads"]:
			pr.add_child(UI.portrait(x, 72, UI.RED.lightened(0.3)))
		c.add_child(pr)
	var past: Array = Tactic.past(g, int(t["id"]))
	c.add_child(history(past))
	var u: String = Tactic.usual(past)
	c.add_child(UI.wrap(
		"بیشتر با «%s» می‌آیند. جوابش «%s» است، ولی قول نمی‌دهم امروز هم همان باشد." % [Tactic.name(u), Tactic.name(Tactic.beaten_by(u))],
		20,
		Color("ffe0cc"),
		UI.BOLD
	))
	p.add_child(c)
	return p


static func history(l: Array) -> Control:
	var r: HBoxContainer = UI.row(6)
	for x: Array in l:
		var v: VBoxContainer = UI.col(0)
		var ic: TextureRect = UI.icon(Tactic.icon(x[0]), 62)
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(ic)
		for q: Array in [[Tactic.name(x[0]), 17, UI.SAND], ["برد" if x[1] else "باخت", 17, Color("9fd36c") if x[1] else Color("ff9a80")]]:
			var lb: Label = UI.label(q[0], q[1], q[2], UI.BOLD)
			lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(lb)
		r.add_child(UI.grow(v))
	return r


## Good and bad sides of one tactic, whom it beats, how well the school knows it.
static func about(g: Game, id: String) -> Control:
	var d: Dictionary = Tactic.ALL[id]
	var p: PanelContainer = UI.plate("panel_gold", 14)
	var c: VBoxContainer = UI.col(8)
	var h: HBoxContainer = UI.row(12)
	h.add_child(UI.icon(Tactic.icon(id), 84))
	var v: VBoxContainer = UI.grow(UI.col(4))
	v.add_child(UI.bright(d["name"], 32, UI.GOLD, UI.TITLE))
	var lv: int = Tactic.level(g, id)
	var mr: HBoxContainer = UI.row(10)
	mr.add_child(UI.label("مهارت مدرسه", 19, UI.SAND, UI.BOLD))
	mr.add_child(UI.grow(Card.steps(lv, 5)))
	mr.add_child(UI.label("%d نبرد تا بعدی" % Tactic.left(g, id) if Tactic.left(g, id) > 0 else "کامل", 18, UI.MUTED))
	v.add_child(mr)
	h.add_child(v)
	c.add_child(h)
	for q: Array in [[d["pro"], "خوب: ", Color("a8dc78")], [d["con"], "بد: ", Color("ffa58c")]]:
		c.add_child(UI.wrap(q[1] + "، ".join(q[0]), 21, q[2], UI.BOLD))
	var b: String = Tactic.beats(id)
	var z: String = Tactic.beaten_by(id)
	c.add_child(UI.wrap("می‌برد از «%s»: %s." % [Tactic.name(b), d["why"]], 20, UI.SAND))
	c.add_child(UI.wrap("می‌بازد به «%s»: %s." % [Tactic.name(z), Tactic.ALL[z]["why"]], 20, UI.SAND))
	p.add_child(c)
	return p


## Three plans: the tactic with the orders of everybody. An empty place takes what is set now.
static func _plans(m: Main, g: Game, redraw: Callable) -> Control:
	var r: HBoxContainer = UI.row(8)
	for i: int in g.s["plans"].size():
		var pl: Dictionary = g.s["plans"][i]
		var empty: bool = pl.is_empty()
		var same: bool = not empty and pl["tac"] == g.s["tac"] and var_to_str(pl["orders"]) == var_to_str(g.s["orders"])
		var p: PanelContainer = UI.plate("panel_gold" if same else "panel_dim" if empty else "panel", 8)
		var c: HBoxContainer = UI.row(6)
		c.add_child(UI.icon("plus" if empty else Tactic.icon(pl["tac"]), 50))
		var v: VBoxContainer = UI.grow(UI.col(-2))
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(UI.label("نقشه‌ی %d" % (i + 1), 20, UI.SAND, UI.BOLD))
		v.add_child(UI.label("ذخیره کن" if empty else "همین حالا" if same else "بیاورش", 17, UI.MUTED))
		c.add_child(v)
		p.add_child(c)
		r.add_child(UI.grow(UI.tap(p, func() -> void:
			if empty:
				g.s["plans"][i] = {"tac": g.s["tac"], "orders": g.s["orders"].duplicate(true)}
				m.toast("نقشه‌ی %d ذخیره شد." % (i + 1))
				redraw.call()
			elif same:
				m.ask("پاک کردن نقشه‌ی %d" % (i + 1), "جایش خالی می‌شود تا نقشه‌ی دیگری ذخیره کنی.", "پاکش کن", func() -> void:
					g.s["plans"][i] = {}
					redraw.call(), "red")
			else:
				g.s["tac"] = pl["tac"]
				g.s["orders"] = pl["orders"].duplicate(true)
				App.sfx("select", -6.0)
				redraw.call())))
	return r


static func _man(m: Main, g: Game, i: int, more: bool, redraw: Callable) -> Control:
	if int(g.s["lineup"][i]) == 0:
		return UI.button("جای خالی؛ یکی را بفرست", func() -> void: BoutPage.swap(m, i, redraw), "dark", 24, "plus")
	var x: Dictionary = g.glad(g.s["lineup"][i])
	var p: PanelContainer = UI.plate("panel", 10)
	var c: VBoxContainer = UI.col(8)
	var h: HBoxContainer = UI.row(10)
	h.add_child(UI.portrait(x, 78))
	var tx: VBoxContainer = UI.grow(UI.col(4))
	var nr: HBoxContainer = UI.row(8)
	var nl: Label = UI.label(x["name"], 25, UI.SAND, UI.BOLD)
	nl.clip_text = true
	nr.add_child(UI.grow(nl))
	nr.add_child(UI.label("قدرت %d" % Glad.power(x), 20, UI.GOLD, UI.BOLD))
	tx.add_child(nr)
	var er: HBoxContainer = UI.row(6)
	er.add_child(UI.icon("bolt", 24))
	er.add_child(UI.grow(UI.bar(int(x["energy"]) / 100.0, UI.GOLD if int(x["energy"]) >= 50 else UI.RED, 12)))
	if Form.peak(x) > 0:
		er.add_child(UI.chip("در اوج +%d٪" % Form.peak(x), UI.GOLD, Color("2a1607"), 17))
	tx.add_child(er)
	h.add_child(tx)
	if int(x["energy"]) < 60 and int(g.s["bag"]["vial"]) > 0 and int(x.get("drank", 0)) != int(g.s["day"]):
		var vb: Button = UI.button(str(g.s["bag"]["vial"]), func() -> void:
			if m.did(Road.drink(g, x), "%s جان گرفت: +%d انرژی" % [x["name"], Road.DRINK]):
				redraw.call(), "green", 20, "vial")
		vb.custom_minimum_size = Vector2(96, 60)
		h.add_child(vb)
	var sw: Button = UI.button("تعویض", func() -> void: BoutPage.swap(m, i, redraw), "dark", 20)
	sw.custom_minimum_size = Vector2(110, 60)
	h.add_child(sw)
	c.add_child(h)
	if more:
		var o: Dictionary = g.s["orders"][i]
		var r: HBoxContainer = UI.row(8)
		for k: Array in [["style", STYLES, "شیوه"], ["target", TARGETS, "هدف"], ["yield", YIELDS, "تسلیم"], ["row", ROWS, "جا"]]:
			r.add_child(UI.grow(BoutPage.cycle(o, k[0], k[1], k[2], redraw)))
		c.add_child(r)
	p.add_child(c)
	return p
