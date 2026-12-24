class_name DealPage
extends RefCounted
## The senator's bet and the black market.


static func _says(face: String, line: String, note: String, edge: Color) -> Control:
	var h: HBoxContainer = UI.row(16)
	h.add_child(UI.portrait({"face": face, "name": "؟"}, 190, edge))
	var t: VBoxContainer = UI.col(8)
	UI.grow(t)
	t.add_child(UI.wrap("«%s»" % line, 25, UI.SAND, UI.BOLD))
	t.add_child(UI.wrap(note, 20, UI.MUTED))
	h.add_child(t)
	return h


static func patron(m: Main) -> void:
	var g: Game = App.game
	var p: Dictionary = Patron.now(g)
	if p.is_empty():
		return
	var box: VBoxContainer = m.pop("شرط سناتور", m.refresh)
	box.add_child(_says("@senator", Patron.text(g, p), "فقط برای نبرد امروز", UI.GOLD))
	var c: PanelContainer = UI.plate("panel_gold", 16)
	var l: Label = Fx.title(Patron.name(p), 40)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(l)
	box.add_child(c)
	box.add_child(Card.stats([["+%d" % p["prize"], "سکه، اگر ببری و شرط را نگه داری"], ["-%d" % p["fine"], "سکه، اگر ببازی یا شرط بشکند"]]))
	if p["on"]:
		box.add_child(UI.wrap("دست داده‌ای. راه برگشت نیست.", 23, UI.GOLD, UI.BOLD))
		box.add_child(UI.button("باشه", m.close, "gold", 28))
		return
	box.add_child(UI.wrap("اگر قبول کنی دیگر نمی‌شود پس گرفت. رد کردنش هیچ ضرری ندارد.", 20, UI.MUTED))
	var r: HBoxContainer = UI.row(10)
	r.add_child(UI.grow(UI.button("نه، ممنون", func() -> void:
		g.s["patron"] = {}
		App.save()
		m.close(), "dark", 25)))
	r.add_child(UI.grow(UI.button("قبول", func() -> void:
		p["on"] = true
		App.save()
		m.close()
		m.toast("شرط بسته شد: %s" % Patron.name(p)), "gold", 28)))
	box.add_child(r)


## On the sheet where the team is chosen: does this team keep the word?
static func reminder(redraw: Callable) -> Control:
	var g: Game = App.game
	var p: Dictionary = Patron.now(g)
	if p.is_empty() or not p["on"]:
		return null
	var bad: String = Patron.wrong(g, p)
	var w: PanelContainer = UI.plate("panel_gold" if bad == "" else "panel_red", 12)
	var c: VBoxContainer = UI.col(8)
	var h: HBoxContainer = UI.row(10)
	h.add_child(UI.portrait({"face": "@senator", "name": "س"}, 64, UI.GOLD))
	h.add_child(UI.grow(UI.wrap(
		"شرط سناتور: %s. %s" % [Patron.name(p), "این ترکیب شرط را رعایت می‌کند." if bad == "" and p["id"] != "clean" else "هیچ‌کس نباید بیفتد." if bad == "" else bad],
		21,
		UI.SAND,
		UI.BOLD
	)))
	c.add_child(h)
	if bad != "" and p["id"] in Patron.SLOTS:
		c.add_child(UI.button("کنار بگذار؛ بعد از نبرد پس می‌گیرند", func() -> void:
			Patron.lay_down(g)
			App.save()
			redraw.call(), "dark", 22))
	w.add_child(c)
	return w


static func shady(m: Main) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop("بازار سیاه", m.refresh)
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(box)
		var x: Dictionary = Shady.now(g)
		if x.is_empty():
			return
		box.add_child(_says(
			"@merchant",
			"ارزان است، چون نمی‌پرسی از کجا آمده.",
			"فقط امروز. بیشتر جنس‌ها تقلبی‌اند و تا اولین نبرد معلوم نمی‌شود. پس‌گرفتن هم نداریم.",
			UI.RED.lightened(0.2)
		))
		box.add_child(Card.stats([["%d٪" % Shady.FAKE, "احتمال تقلبی بودن"], [str(Shady.LIMIT - int(x["n"])), "خرید باقی‌مانده"], ["%d٪" % Shady.EYE, "آهنگر درست می‌گوید"]]))
		for i: int in x["l"].size():
			var o: Dictionary = x["l"][i]
			if o["sold"]:
				continue
			var c: VBoxContainer = UI.col(8)
			c.add_child(MarketPage.item_card(o["it"]))
			if o["asked"]:
				c.add_child(UI.label(
					"آهنگر: «%s»" % ("به نظرم تقلبی است." if o["word"] else "به نظرم اصل است."),
					22,
					UI.RED.lightened(0.45) if o["word"] else UI.GREEN.lightened(0.3),
					UI.BOLD
				))
			var r: HBoxContainer = UI.row(8)
			if not o["asked"]:
				var a: Button = UI.button("نظر آهنگر: %d" % Shady.ask_cost(g), func() -> void:
					var no: String = Shady.ask(g, i)
					if no != "":
						m.toast(no, true)
						return
					App.save()
					m._top()
					draw[0].call(), "dark", 21, "hammer")
				a.disabled = Shady.ask_cost(g) > int(g.s["coins"])
				r.add_child(UI.grow(a))
			var b: Button = UI.button(str(o["price"]), func() -> void:
				var no: String = Shady.buy(g, i)
				if no != "":
					m.toast(no, true)
					return
				App.sfx("purchase", -4.0)
				App.save()
				m._top()
				m.toast("به انبار رفت. حالا فقط دعا کن.")
				draw[0].call(), "green", 26, "coin")
			b.disabled = int(o["price"]) > int(g.s["coins"]) or int(x["n"]) >= Shady.LIMIT
			r.add_child(UI.grow(b))
			c.add_child(r)
			box.add_child(c)
	draw[0].call()
