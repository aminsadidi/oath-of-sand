class_name Bracket
extends Control
## The tree of the cup: eight crests on each side, the winners walk to the middle, where the cup stands.

const H: float = 600.0
const CREST: Array[float] = [54.0, 60.0, 68.0, 82.0]
const AT: Array[float] = [0.045, 0.165, 0.285, 0.405]          ## how far each round stands from the edge

var _spots: Array = []                 ## [round][n] -> centre as part of the width, y
var _who: Array = []                   ## [round][n] -> entrant, -1 = not known yet
var _nodes: Array = []


static func make(call: Callable) -> Bracket:
	var b: Bracket = Bracket.new()
	b.layout_direction = Control.LAYOUT_DIRECTION_LTR
	b.custom_minimum_size.y = H
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	var g: Game = App.game
	var c: Dictionary = g.s["cup"]
	var rounds: Array = c.get("log", []) + [c["line"]]
	for r: int in 5:
		var n: int = 16 >> r
		var l: Array = []
		for i: int in n:
			l.append(int(rounds[r][i]) if r < rounds.size() and rounds.size() == int(c["round"]) + 1 else -1)
		b._who.append(l)
	for r: int in 4:
		var n: int = 16 >> r
		var row: Array = []
		for i: int in n:
			var left: bool = i < n / 2
			var k: int = i if left else i - n / 2
			row.append(Vector2(AT[r] if left else 1.0 - AT[r], (k + 0.5) * H / (n / 2)))
			var h: Control
			var id: int = b._who[r][i]
			if id >= 0:
				h = LeaguePage.badge(g.party(id), int(CREST[r]))
				if r < int(c["round"]) and not id in b._who[r + 1]:
					h.modulate = Color(0.45, 0.42, 0.40)
				h = UI.tap(h, func() -> void: call.call(id))
			else:
				h = Panel.new()
				h.mouse_filter = Control.MOUSE_FILTER_IGNORE
				h.add_theme_stylebox_override("panel", UI.box(Color(0.05, 0.03, 0.02, 0.75), 10, Color(1.0, 0.8, 0.5, 0.25), 0, 2))
			h.size = Vector2(CREST[r], CREST[r])
			b.add_child(h)
			b._nodes.append([h, row.back(), CREST[r]])
		b._spots.append(row)
	var cup: TextureRect = UI.cup(int(g.s["league"]), 150)
	cup.size = Vector2(150, 150)
	b.add_child(cup)
	b._nodes.append([cup, Vector2(0.5, H * 0.24), 150.0])
	var win: int = b._who[4][0]
	if win >= 0:
		var ch: Control = LeaguePage.badge(g.party(win), 110)
		ch.size = Vector2(110, 110)
		b.add_child(ch)
		b._nodes.append([ch, Vector2(0.5, H * 0.76), 110.0])
	b.resized.connect(b._lay)
	return b


func _lay() -> void:
	for q: Array in _nodes:
		(q[0] as Control).position = Vector2(q[1].x * size.x, q[1].y) - Vector2.ONE * q[2] / 2.0
	queue_redraw()


func _p(r: int, i: int) -> Vector2:
	return Vector2(_spots[r][i].x * size.x, _spots[r][i].y)


func _draw() -> void:
	for gold: bool in [false, true]:          # the ways of the winners lie on top
		for r: int in 3:
			for i: int in 16 >> r:
				var on: bool = _who[r][i] >= 0 and _who[r + 1][i / 2] == _who[r][i]
				if on != gold:
					continue
				var a: Vector2 = _p(r, i)
				var z: Vector2 = _p(r + 1, i / 2)
				var x: float = (a.x + z.x) / 2.0
				var mine: bool = on and _who[r][i] == 0
				draw_polyline([a, Vector2(x, a.y), Vector2(x, z.y), z], UI.GOLD if mine else Color("b98a45") if on else Color(1.0, 0.85, 0.6, 0.20), 5.0 if mine else 3.0, true)
	draw_line(_p(3, 0), _p(3, 1), UI.GOLD if _who[4][0] >= 0 else Color(1.0, 0.85, 0.6, 0.20), 3.0, true)
	for r: int in 4:                          # light behind the own crest
		for i: int in 16 >> r:
			if _who[r][i] == 0:
				draw_circle(_p(r, i), CREST[r] * 0.68, Color(1.0, 0.74, 0.25, 0.38), true, -1.0, true)
				draw_circle(_p(r, i), CREST[r] * 0.68, UI.GOLD, false, 2.5, true)
