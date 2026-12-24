class_name CityPage
extends RefCounted
## The town: the other fights of today and the newspaper.


## The town: what is fought today and what people talk about.
static func city(m: Main) -> void:
	if _rest(App.game).is_empty():
		_paper(m, m.pop("شهر"))
		return
	var box: VBoxContainer = m.pop("شهر")
	var body: VBoxContainer = UI.col(12)
	var draw: Array = [Callable()]
	draw[0] = func(on: int) -> void:
		UI.clear(box)
		box.add_child(Main.segments([["نبردهای امروز", "eye"], ["روزنامه", "flag"]], on, func(i: int) -> void: draw[0].call(i)))
		body = UI.col(12)
		box.add_child(body)
		if on == 0:
			_others(m, body)
		else:
			_paper(m, body)
	draw[0].call(0)


static func _paper(_m: Main, box: VBoxContainer) -> void:
	var h: HBoxContainer = UI.row(14)
	h.add_child(UI.portrait({"face": "@announcer", "name": "ج"}, 120, UI.GOLD))
	var hi: Array = ["«بشنوید و به همسایه بگویید!»", "«همه‌اش راست است. تقریباً.»", "«امروز خون کم بود، حرف زیاد!»", "«گوش تیز کنید، دو بار نمی‌گویم!»"]
	h.add_child(UI.grow(UI.wrap(hi[int(App.game.s["day"]) % hi.size()], 25, UI.SAND, UI.BOLD)))
	box.add_child(h)
	var last: int = -1
	for n: Dictionary in App.game.s["news"].slice(0, 30):
		if int(n["day"]) != last:
			last = int(n["day"])
			box.add_child(Main.title("روز %d" % last))
		box.add_child(UI.wrap(n["t"], 22, UI.SAND))


static func _rest(g: Game) -> Array:
	return g.today().filter(func(p: Array) -> bool: return not (0 in p))


static func _others(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	for p: Array in _rest(g):
		var pn: PanelContainer = UI.panel(UI.PANEL, 14)
		var c: VBoxContainer = UI.col(8)
		var r: HBoxContainer = UI.row(8)
		for k: int in 2:
			var t: Dictionary = g.party(p[k])
			var n: Label = UI.wrap(t["name"], 23, UI.SAND, UI.BOLD)
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if k == 0 else HORIZONTAL_ALIGNMENT_LEFT
			if k == 0:
				r.add_child(LeaguePage.badge(t, 62))
			r.add_child(n)
			if k == 1:
				r.add_child(LeaguePage.badge(t, 62))
			else:
				r.add_child(UI.bright("×", 30, Color("ff6a4a"), UI.TITLE))
		c.add_child(r)
		if g.is_played(p):
			var w: Dictionary = g.s["played"].filter(func(x: Dictionary) -> bool: return x["pair"] == p)[0]
			var l: Label = UI.label("برد با %s" % g.party(p[w["winner"]])["name"], 20, UI.GOLD, UI.BOLD)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(l)
		elif Clock.left(g, p) > 0:
			var hr: Label = UI.label("ساعت %d" % g.hour_of(p), 20, UI.MUTED, UI.BOLD)
			hr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(hr)
		else:
			var bt: Button = UI.button("تماشا", func() -> void:
				m.close_all()
				FightFlow.open(m, p, true), "dark", 21, "eye")
			bt.custom_minimum_size.y = 60
			c.add_child(bt)
		pn.add_child(c)
		box.add_child(pn)
