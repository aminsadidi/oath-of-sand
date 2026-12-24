class_name Yard
extends Control
## The living courtyard of the school: the painted ludus with the real 3D gladiators training on it. Tap one to open his page.

signal picked(x: Dictionary)

const EYE: Vector3 = Vector3(0, 3.9, 0)
const TILT: float = -19.0
const SPOTS: Array = [
	[Vector3(-0.86, 0, -8.7), 90.0], [Vector3(0.86, 0, -8.7), -90.0], [Vector3(1.9, 0, -12.4), 20.0],
	[Vector3(-2.15, 0, -11.2), 60.0], [Vector3(-0.9, 0, -13.6), 10.0], [Vector3(2.0, 0, -10.0), -25.0],
]

var _box: Control
var _bg: TextureRect
var _view: SubViewport
var _cam: Camera3D
var _world: Node3D
var _men: Array = []                 ## [Fighter, gladiator, spot]
var _sign: String = ""
var guests: Array = []              ## people to show while there is no school yet
var _clock: float = 0.0
var _turn: int = 0


func _init() -> void:
	clip_contents = true
	mouse_filter = MOUSE_FILTER_STOP


func _ready() -> void:
	_box = Control.new()
	_box.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_box)
	_bg = TextureRect.new()
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_SCALE
	_bg.mouse_filter = MOUSE_FILTER_IGNORE
	_box.add_child(UI.full(_bg))
	var c: SubViewportContainer = SubViewportContainer.new()
	c.stretch = true
	c.mouse_filter = MOUSE_FILTER_IGNORE
	_box.add_child(UI.full(c))
	_view = SubViewport.new()
	_view.own_world_3d = true
	_view.transparent_bg = true
	_view.msaa_3d = Viewport.MSAA_2X
	c.add_child(_view)
	Fx.ease_load(_view)
	_world = Node3D.new()
	_view.add_child(_world)
	Stage.light(_world, Vector3(-34, 58, 0), 0.62)
	_cam = Camera3D.new()
	_cam.fov = 60
	_cam.position = EYE
	_cam.rotation_degrees.x = TILT
	_world.add_child(_cam)
	resized.connect(_fit)
	_fit()


## The picture covers the whole place; the 3D view lies exactly on it, so feet stay on the painted ground.
func _fit() -> void:
	var k: float = maxf(size.x / 720.0, size.y / 1280.0) * 1.07
	_box.size = Vector2(720, 1280) * k
	_box.position = Vector2((size.x - _box.size.x) / 2.0, -_box.size.y * 0.125)


func show_guests() -> void:
	_bg.texture = load("res://assets/art/places/ludus_1.webp")
	var r: Pcg32 = Pcg32.new(77)
	for i: int in 5:
		guests.append(Glad.make(r, i + 1, 3, 5))
	_people(guests)


func show_school(g: Game) -> void:
	var lv: int = 0
	for b: String in g.s["build"]:
		lv += int(g.s["build"][b])
	var n: int = 3 if lv >= 22 else 2 if lv >= 12 else 1
	while n > 1 and not ResourceLoader.exists("res://assets/art/places/ludus_%d.webp" % n):
		n -= 1
	_bg.texture = load("res://assets/art/places/ludus_%d.webp" % n)
	_people(g.s["glads"].filter(func(x: Dictionary) -> bool: return x["injury"].is_empty()))


func _people(l: Array) -> void:
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Glad.power(a) > Glad.power(b))
	l = l.slice(0, 6)
	var sg: String = ""
	for x: Dictionary in l:
		sg += "%d:" % x["id"]
		for s: String in x["gear"]:
			sg += str(x["gear"][s]["id"]) + ","
	if sg == _sign:
		return
	_sign = sg
	for m: Array in _men:
		m[0].queue_free()
	_men.clear()
	for i: int in l.size():
		var f: Fighter = Fighter.make(Look.of(l[i]), l[i]["gear"], Main.COLORS[int(App.game.s["color"])] if App.game else Color.TRANSPARENT)
		_world.add_child(f)
		f.position = SPOTS[i][0]
		f.rotation_degrees.y = SPOTS[i][1]
		_shade(f)
		_men.append([f, l[i], i])
		_do(f, "idle_free", randf_range(0.85, 1.1))
	_clock = 0.4


## Long soft evening shadow on the painted ground.
func _shade(f: Fighter) -> void:
	var m: MeshInstance3D = MeshInstance3D.new()
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(0.95, 2.5)
	q.orientation = PlaneMesh.FACE_Y
	m.mesh = q
	var s: ShaderMaterial = Fx.mat("shader_type spatial; render_mode unshaded, depth_draw_never;
void fragment() { vec2 q = (UV - vec2(0.5, 0.5)) * vec2(2.0, 2.0); float r = length(q * vec2(1.0, 1.0)); ALBEDO = vec3(0.12, 0.05, 0.02); ALPHA = 0.62 * smoothstep(1.0, 0.15, r); }")
	m.material_override = s
	f.add_child(m)
	m.top_level = true
	m.position = f.position + Vector3(-0.62, 0.02, 0.62)
	m.rotation_degrees.y = -45


func _do(f: Fighter, clip: String, speed: float = 1.0) -> void:
	var a: Animation = f.anim.get_animation(clip)
	if clip.begins_with("idle") or clip == "fists":
		a.loop_mode = Animation.LOOP_LINEAR
	f.play(clip, speed, 0.18)


func _process(delta: float) -> void:
	if not is_visible_in_tree() or _men.is_empty():
		return
	for m: Array in _men:
		var f: Fighter = m[0]
		if not f.anim.is_playing():
			_do(f, "fists" if m[2] < 2 and f.unarmed else "idle_shield" if m[2] < 2 and f.has_shield else "idle_free")
	_clock -= delta
	if _clock > 0.0:
		return
	_turn += 1
	_clock = randf_range(0.75, 1.3)
	# the two in the middle trade blows, the others drill, rest and laugh
	if _men.size() > 1:
		var a: Fighter = _men[_turn % 2][0]
		var b: Fighter = _men[1 - _turn % 2][0]
		_do(a, ["jab", "cross", "hook"].pick_random() if a.unarmed else ["cut_a", "cut_b", "cut_c", "slash"].pick_random(), 1.1)
		var tw: Tween = b.create_tween()       # dies with him
		tw.tween_interval(0.28)
		tw.tween_callback(func() -> void:
			_do(b, "block" if b.has_shield or not b.unarmed else ["hit", "hit_head"].pick_random()))
	if _men.size() > 2 and _turn % 2 == 0:
		var c: Fighter = _men[2][0]
		_do(c, ["jab", "cross", "hook"].pick_random() if c.unarmed else ["cut_a", "cut_b"].pick_random())
	if _men.size() > 3 and _turn % 5 == 0:
		_do(_men[randi_range(3, _men.size() - 1)][0], ["cheer", "proud", "arms", "slash", "jab"].pick_random())


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var best: Array = []
		var d0: float = 95.0
		for m: Array in _men:
			var at: Vector2 = spot(m[0])
			var d: float = at.distance_to(e.position)
			if d < d0:
				d0 = d
				best = m
		if not best.is_empty():
			App.sfx("tab", -8.0)
			_do(best[0], "proud")
			picked.emit(best[1])


func spot(f: Fighter) -> Vector2:
	return _cam.unproject_position(f.position + Vector3(0, 1.0, 0)) * (_box.size / Vector2(_view.size)) + _box.position
