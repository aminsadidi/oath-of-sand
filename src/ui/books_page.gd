class_name BooksPage
extends RefCounted
## The account book of the school and what the city wants this season.


static func aim(g: Game) -> Control:
	var a: Dictionary = g.s["aim"]
	var st: Array = Books.aim_state(g)
	var p: PanelContainer = UI.plate("panel_gold", 14)
	var c: VBoxContainer = UI.col(8)
	var h: HBoxContainer = UI.row(12)
	h.add_child(UI.icon("news", 66))
	var v: VBoxContainer = UI.grow(UI.col(0))
	v.add_child(UI.bright("خواسته‌ی شهر", 25, UI.GOLD, UI.TITLE))
	v.add_child(UI.wrap(Books.aim_text(a), 23, UI.SAND, UI.BOLD))
	h.add_child(v)
	c.add_child(h)
	if a["kind"] == "wins":
		c.add_child(Card.steps(mini(int(st[0]), int(st[1])), int(st[1])))
	c.add_child(UI.wrap(
		"جام هنوز شروع نشده" if a["kind"] == "cup" and int(g.s["cup"]["round"]) == 0 else "حالا: %s" % ("%d برد" % st[0] if a["kind"] == "wins" else "دست‌کم جایگاه %d" % st[0] if a["kind"] == "cup" and int(g.s["cup"].get("place", 0)) == 0 else "جایگاه %d" % st[0]),
		20,
		Color("a8dc78") if st[2] else UI.SAND,
		UI.BOLD
	))
	c.add_child(UI.wrap(
		"پاداش %d سکه و %d الماس. %s" % [g.money(int(a["coins"])), a["gems"], "در فصل اول جریمه ندارد." if int(a["fine"]) == 0 else "اگر نشود، %d سکه جریمه و کمی از شهرتت." % g.money(int(a["fine"]))],
		19,
		UI.MUTED
	))
	p.add_child(c)
	return p


static func build(_m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	Books.note(g, "other")
	var b: Dictionary = g.s["books"]
	box.add_child(aim(g))
	var p: PanelContainer = UI.plate("panel", 14)
	var c: VBoxContainer = UI.col(4)
	c.add_child(UI.label("موجودی هر روز", 26, UI.GOLD, UI.TITLE))
	var d: Array = b["days"]
	c.add_child(Chart.line(d.map(func(x: Array) -> int: return int(x[1])), 230, false, func(i: int) -> String: return "روز %d: %d سکه" % [d[i][0], d[i][1]], [[d.size() - 1, str(d[d.size() - 1][1])]] if d.size() > 1 else []))
	p.add_child(c)
	box.add_child(p)
	for q: Array in [["این فصل", b["now"]], ["فصل پیش", b["last"]]]:
		if (q[1] as Dictionary).is_empty():
			continue
		box.add_child(_sums(q[0], q[1]))


static func _sums(head: String, d: Dictionary) -> Control:
	var l: Array = Books.lines(d)
	var big: float = 1.0
	var sum: int = 0
	for x: Array in l:
		big = maxf(big, absf(x[1]))
		sum += int(x[1])
	var p: PanelContainer = UI.plate("panel", 14)
	var c: VBoxContainer = UI.col(8)
	var h: HBoxContainer = UI.row(10)
	h.add_child(UI.grow(UI.label(head, 26, UI.GOLD, UI.TITLE)))
	h.add_child(UI.label("%s: %d" % ["سود" if sum >= 0 else "زیان", absi(sum)], 24, Color("a8dc78") if sum >= 0 else Color("ff9a80"), UI.BOLD))
	h.add_child(UI.icon("coin", 34))
	c.add_child(h)
	for x: Array in l:
		var r: HBoxContainer = UI.row(10)
		var n: Label = UI.label(x[0], 20, UI.SAND, UI.BOLD)
		n.custom_minimum_size.x = 150
		r.add_child(n)
		r.add_child(UI.grow(UI.bar(absf(x[1]) / big, Chart.UP if x[1] > 0 else Chart.DOWN, 16)))
		var v: Label = UI.label("%s%d" % ["+" if x[1] > 0 else "−", absi(x[1])], 21, UI.SAND, UI.BOLD)
		v.custom_minimum_size.x = 96
		r.add_child(v)
		c.add_child(r)
	p.add_child(c)
	return p
