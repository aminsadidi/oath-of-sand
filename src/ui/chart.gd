class_name Chart
extends Control
## One line over time on a dark ground. Touch it to read a point. `signed` = above and below a middle line.

const INK: Color = Color("bda58a")
const UP: Color = Color("c28c28")
const DOWN: Color = Color("c9503a")
var vals: Array = []
var names: Callable = Callable()       ## index -> text of the point under the finger
var signed_: bool = false
var marks: Array = []                  ## [[index, text]...]
var _at: int = -1


static func line(v: Array, high: int, both: bool, say: Callable, at: Array = []) -> Chart:
	var c: Chart = Chart.new()
	c.layout_direction = LAYOUT_DIRECTION_LTR
	c.custom_minimum_size.y = high
	c.vals = v
	c.signed_ = both
	c.names = say
	c.marks = at
	c.mouse_filter = MOUSE_FILTER_PASS
	c.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouse and (e is InputEventMouseMotion or (e as InputEventMouseButton).pressed) and v.size() > 1:
			c._at = clampi(roundi((e.position.x - 14.0) / maxf(1.0, c.size.x - 28.0) * (v.size() - 1)), 0, v.size() - 1)
			c.queue_redraw())
	c.mouse_exited.connect(func() -> void:
		c._at = -1
		c.queue_redraw())
	return c


func _p(i: int, lo: float, hi: float) -> Vector2:
	return Vector2(14.0 + (size.x - 28.0) * i / maxf(1.0, vals.size() - 1), lerpf(size.y - 30.0, 34.0, (float(vals[i]) - lo) / maxf(0.001, hi - lo)))


func _text(at: Vector2, t: String, c: Color = INK) -> void:
	t = Fa.digits(t)
	var w: float = UI.BOLD.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
	draw_string(UI.BOLD, Vector2(clampf(at.x - w / 2.0, 4.0, maxf(4.0, size.x - w - 4.0)), at.y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, c)


func _draw() -> void:
	if vals.size() < 2:
		_text(Vector2(size.x / 2.0, size.y / 2.0), "هنوز چیزی برای نشان دادن نیست")
		return
	var lo: float = -1.0 if signed_ else 0.0
	var hi: float = 1.0 if signed_ else maxf(1.0, vals.max())
	var base: float = lerpf(size.y - 30.0, 34.0, (0.0 - lo) / (hi - lo))
	draw_line(Vector2(14, base), Vector2(size.x - 14, base), Color("5b4636"), 1.0)
	for i: int in vals.size() - 1:
		var a: Vector2 = _p(i, lo, hi)
		var b: Vector2 = _p(i + 1, lo, hi)
		var parts: Array = [[a, b]]
		if (a.y - base) * (b.y - base) < 0.0:
			var c: Vector2 = a.lerp(b, (base - a.y) / (b.y - a.y))
			parts = [[a, c], [c, b]]
		for q: Array in parts:
			var col: Color = UP if (q[0].y + q[1].y) / 2.0 <= base else DOWN
			if absf(q[0].y - base) + absf(q[1].y - base) > 1.0:
				var area: PackedVector2Array = PackedVector2Array([q[0], q[1]])
				if absf(q[1].y - base) > 0.5:
					area.append(Vector2(q[1].x, base))
				if absf(q[0].y - base) > 0.5:
					area.append(Vector2(q[0].x, base))
				if area.size() > 2 and q[1].x - q[0].x > 0.5:
					draw_colored_polygon(area, Color(col, 0.14))
			draw_line(q[0], q[1], col, 3.0, true)
	for k: Array in marks:
		var a: Vector2 = _p(clampi(k[0], 0, vals.size() - 1), lo, hi)
		draw_circle(a, 9.0, Color("1d1310"), true, -1.0, true)
		draw_circle(a, 6.5, UP if a.y <= base else DOWN, true, -1.0, true)
		_text(a + Vector2(0, -16 if a.y > 60.0 else 34), k[1], UI.SAND)
	if _at >= 0 and names.is_valid():
		var a: Vector2 = _p(_at, lo, hi)
		draw_line(Vector2(a.x, 28), Vector2(a.x, size.y - 26), Color(1, 1, 1, 0.35), 1.0)
		draw_circle(a, 9.0, Color("1d1310"), true, -1.0, true)
		draw_circle(a, 6.0, Color.WHITE, true, -1.0, true)
		_text(Vector2(a.x, 20), names.call(_at), Color.WHITE)
