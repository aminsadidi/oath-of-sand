class_name LeaguePage
extends RefCounted
## Table, own fixtures and the rival teams.


static func build(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var s: Dictionary = g.s
	box.add_child(Main.title(DB.c()["leagues"][int(s["league"]) - 1]["name"], "فصل %d" % s["season"]))
	if m.tabs("league", ["جدول", "برنامه‌ی من"], box) == 1:
		_plan(box)
		return
	var t: Array = g.table()
	for i: int in t.size():
		var x: Dictionary = t[i]
		var mine: bool = int(x["id"]) == Game.ME
		var edge: Color = UI.GREEN if i < 2 and int(s["league"]) > 1 else UI.RED if i > 7 and int(s["league"]) < 5 else UI.LINE
		var p: PanelContainer = UI.panel(Color("3d2f14") if mine else UI.PANEL, 12, edge)
		var r: HBoxContainer = UI.row(12)
		var n: Label = UI.label(str(i + 1), 26, edge.lightened(0.25), UI.TITLE)
		n.custom_minimum_size.x = 38
		r.add_child(n)
		r.add_child(UI.wrap(x["name"], 24, UI.GOLD if mine else UI.SAND, UI.BOLD))
		r.add_child(UI.label("%d برد  %d باخت" % [x["w"], x["l"]], 19, UI.MUTED))
		var pt: Label = UI.label(str(x["pts"]), 27, UI.SAND, UI.TITLE)
		pt.custom_minimum_size.x = 44
		r.add_child(pt)
		p.add_child(r)
		if mine:
			box.add_child(p)
		else:
			box.add_child(UI.tap(p, func() -> void: _team(m, x)))
	box.add_child(UI.wrap("دو تیم اول بالا می‌روند و دو تیم آخر پایین. روی هر تیم بزن تا گلادیاتورهایش را ببینی.", 20, UI.MUTED))


static func _plan(box: VBoxContainer) -> void:
	var g: Game = App.game
	for d: int in g.s["fixtures"].size():
		for p: Array in g.s["fixtures"][d]:
			if 0 in p:
				var foe: Dictionary = g.s["teams"][p[1 - p.find(0)]]
				var now: bool = d + 1 == int(g.s["sday"])
				var pn: PanelContainer = UI.panel(Color("3d2f14") if now else UI.PANEL, 12)
				var r: HBoxContainer = UI.row(12)
				r.add_child(UI.label("روز %d" % (d + 1), 23, UI.GOLD if now else UI.MUTED, UI.BOLD))
				r.add_child(UI.wrap(foe["name"], 24, UI.MUTED if d + 1 < int(g.s["sday"]) else UI.SAND, UI.BOLD))
				r.add_child(UI.label("جایگاه %d" % g.rank_of(int(foe["id"])), 20, UI.MUTED))
				pn.add_child(r)
				box.add_child(pn)


static func _team(m: Main, t: Dictionary) -> void:
	var b: VBoxContainer = m.pop(t["name"])
	for x: Dictionary in t["glads"]:
		var p: PanelContainer = UI.panel(UI.PANEL_2, 12)
		var r: HBoxContainer = UI.row(12)
		r.add_child(UI.portrait(x, 96))
		var c: VBoxContainer = UI.col(4)
		UI.grow(c)
		c.add_child(UI.label(Glad.full_name(x), 25, UI.SAND, UI.BOLD))
		c.add_child(UI.label("%s، قدرت %d، %d برد" % [DB.c()["classes"][x["cls"]]["name"], Glad.power(x), x["wins"]], 20, UI.MUTED))
		r.add_child(c)
		p.add_child(r)
		b.add_child(UI.tap(p, func() -> void: TeamPage.open(m, x, true)))
