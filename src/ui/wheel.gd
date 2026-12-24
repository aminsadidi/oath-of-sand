class_name Wheel
extends Control
## The ring of the five tactics: an arrow runs from each one to the one it beats. Tap a coin to choose it.

signal picked(id: String)

const R: Vector2 = Vector2(232, 148)
var chosen: String = "":
	set(v):
		chosen = v
		_dress()
var foe: String = ""                  ## what the rival usually brings, "" = unknown
var _coins: Dictionary = {}
var _names: Dictionary = {}


static func make(now: String, rival: String, call: Callable) -> Wheel:
	var w: Wheel = Wheel.new()
	w.layout_direction = LAYOUT_DIRECTION_LTR
	w.custom_minimum_size = Vector2(0, 452)
	w.foe = rival
	for id: String in Tactic.RING:
		var h: Control = Control.new()
		h.size = Vector2(112, 112)
		h.pivot_offset = Vector2(56, 56)
		var t: TextureRect = UI.icon(Tactic.icon(id), 112)
		t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		h.add_child(UI.full(t))
		w.add_child(h)
		w._coins[id] = h
		var l: Label = UI.bright(Tactic.name(id), 23)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size = Vector2(170, 32)
		w.add_child(l)
		w._names[id] = l
		UI.tap(h, func() -> void: w.picked.emit(id))
	w.picked.connect(call)
	w.resized.connect(w._dress)
	w.chosen = now
	return w


func _at(id: String) -> Vector2:
	var a: float = -PI / 2.0 + TAU * Tactic.RING.find(id) / 5.0
	return Vector2(size.x / 2.0, 206.0) + Vector2(cos(a) * R.x, sin(a) * R.y)


func _dress() -> void:
	for id: String in _coins:
		var on: bool = id == chosen
		var c: Control = _coins[id]
		c.position = _at(id) - Vector2(56, 56)
		c.scale = Vector2.ONE * (1.16 if on else 0.9)
		c.modulate = Color.WHITE if on or Tactic.versus(chosen, id) != 0 else Color(0.72, 0.68, 0.66)
		var l: Label = _names[id]
		l.position = _at(id) + Vector2(-85, 60 if id == foe or on else 46)
		l.add_theme_color_override("font_color", UI.GOLD if on else UI.SAND)
	queue_redraw()


func _draw() -> void:
	var mid: Vector2 = Vector2(size.x / 2.0, 206.0)
	for id: String in Tactic.RING:
		var to: String = Tactic.beats(id)
		var c: Color = Color(0.62, 0.48, 0.34, 0.55)
		var w: float = 5.0
		if id == chosen:
			c = Color("7fc04a")
			w = 9.0
		elif to == chosen:
			c = Color("d8503a")
			w = 9.0
		var a: float = -PI / 2.0 + TAU * Tactic.RING.find(id) / 5.0
		var pts: PackedVector2Array = []
		for i: int in 13:
			var b: float = a + TAU / 5.0 * lerpf(0.30, 0.70, i / 12.0)
			pts.append(mid + Vector2(cos(b) * R.x, sin(b) * R.y))
		draw_polyline(pts, Color(0, 0, 0, 0.5), w + 5.0, true)
		draw_polyline(pts, c, w, true)
		var d: Vector2 = (pts[12] - pts[11]).normalized()
		var n: Vector2 = Vector2(-d.y, d.x)
		var tip: Vector2 = pts[12] + d * 17.0
		draw_colored_polygon(PackedVector2Array([tip, pts[12] + n * (w + 6.0), pts[12] - n * (w + 6.0)]), Color(c, 1.0) if w > 6.0 else c)
	if chosen != "":
		draw_circle(_at(chosen), 73.0, Color(1.0, 0.76, 0.28, 0.30), true, -1.0, true)
	if foe != "":                    # the rival's usual one wears a red ring
		draw_arc(_at(foe), 62.0 if foe != chosen else 78.0, 0.0, TAU, 48, Color("e0523a"), 5.0, true)
