class_name Timing
extends Control
## A ring closes around the fighter; a tap when it lies on the golden one makes the showpiece.

signal done(grade: int)

const GOAL: float = 150.0
const START: float = 340.0

var face: Dictionary = {}
var title: String = ""
var swift: float = 0.9               ## seconds until the ring meets the golden one
var _t: float = -0.45                ## a breath to look first
var _over: bool = false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.04, 0.02, 0.01, 0.55)
	dim.mouse_filter = MOUSE_FILTER_IGNORE
	dim.show_behind_parent = true
	add_child(UI.full(dim))
	var p: Control = UI.portrait(face, 170, UI.GOLD)
	p.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(p)
	p.set_anchors_and_offsets_preset(PRESET_CENTER)
	for q: Array in [[Fx.title(title, 60), -330.0], [UI.bright("وقتی دو حلقه یکی شد، بزن!", 28, UI.SAND), 250.0]]:
		var l: Label = q[0]
		l.mouse_filter = MOUSE_FILTER_IGNORE
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(l)
		l.set_anchors_and_offsets_preset(PRESET_HCENTER_WIDE)
		l.offset_top = q[1]
		l.offset_bottom = q[1] + 90.0
	App.sfx("horn", -10.0, 1.2)


func _radius() -> float:
	return START - (START - GOAL) * maxf(0.0, _t) / swift


func _process(delta: float) -> void:
	if _over:
		return
	_t += delta
	queue_redraw()
	if _radius() < GOAL * 0.62:
		_end(0)


func _draw() -> void:
	var c: Vector2 = size / 2.0
	draw_arc(c, GOAL, 0.0, TAU, 96, Color(0.1, 0.05, 0.02, 0.8), 30.0, true)
	draw_arc(c, GOAL, 0.0, TAU, 96, Color("ffc94f"), 18.0, true)
	draw_arc(c, GOAL + 5.0, 0.0, TAU, 96, Color(1, 0.95, 0.75, 0.8), 3.0, true)
	var r: float = _radius()
	var near: float = 1.0 - clampf(absf(r - GOAL) / 60.0, 0.0, 1.0)
	draw_arc(c, r, 0.0, TAU, 96, Color("e0452e").lerp(Color.WHITE, near), 9.0 + near * 5.0, true)


static func grade(off: float) -> int:
	return 2 if absf(off) <= 15.0 else 1 if absf(off) <= 42.0 else 0


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and not _over and _t > 0.0:
		_end(grade(_radius() - GOAL))


func _end(q: int) -> void:
	_over = true
	done.emit(q)
	var l: Label = Fx.title(["لغزید!", "خوب!", "بی‌نقص!"][q], 84)
	l.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(l)
	l.set_anchors_and_offsets_preset(PRESET_HCENTER_WIDE)
	l.offset_top = 90.0
	mouse_filter = MOUSE_FILTER_IGNORE
	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.45).set_delay(0.3)
	tw.tween_callback(queue_free)
