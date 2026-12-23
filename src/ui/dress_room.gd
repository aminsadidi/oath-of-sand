class_name DressRoom
extends SubViewportContainer
## Turning 3D figure of one gladiator. The same figure fights in the arena, so what you dress is what you see there.

var fighter: Fighter
var _turn: float = 0.35


static func make(x: Dictionary) -> DressRoom:
	var d: DressRoom = DressRoom.new()
	d.stretch = true
	d.custom_minimum_size = Vector2(300, 400)
	d.mouse_filter = Control.MOUSE_FILTER_STOP
	var v: SubViewport = SubViewport.new()
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_4X
	d.add_child(v)
	var w: Node3D = Node3D.new()
	v.add_child(w)
	Stage.light(w, Vector3(-42, -38, 0), 0.8)
	d.fighter = Fighter.make(Look.of(x), x["gear"], Main.COLORS[int(App.game.s["color"])] if App.game else Color.TRANSPARENT)
	w.add_child(d.fighter)
	var clip: String = "idle_free"
	d.fighter.anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	d.fighter.play(clip)
	var disc: MeshInstance3D = MeshInstance3D.new()
	var c: CylinderMesh = CylinderMesh.new()
	c.top_radius = 0.62
	c.bottom_radius = 0.70
	c.height = 0.10
	disc.mesh = c
	disc.position.y = -0.05
	var mt: StandardMaterial3D = StandardMaterial3D.new()
	mt.albedo_color = Color(0.32, 0.23, 0.15)
	disc.material_override = mt
	w.add_child(disc)
	var cam: Camera3D = Camera3D.new()
	cam.fov = 30
	cam.position = Vector3(0, 1.25, 4.3)
	w.add_child(cam)
	cam.rotation_degrees.x = -4.5
	cam.current = true
	var q: MeshInstance3D = MeshInstance3D.new()          # a blurred corner of the school behind him
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(5.4, 9.6)
	q.mesh = qm
	q.position = Vector3(0, 1.1, -3.0)
	var bk: ShaderMaterial = ShaderMaterial.new()
	bk.shader = Shader.new()
	bk.shader.code = "shader_type spatial; render_mode unshaded; uniform sampler2D pic : source_color, filter_linear;
void fragment() { vec2 q = (UV - vec2(0.5, 0.46)) * vec2(1.7, 2.1); float l = exp(-dot(q, q) * 3.0); ALBEDO = texture(pic, UV).rgb * mix(vec3(0.10, 0.07, 0.06), vec3(0.85, 0.66, 0.50), l); }"
	bk.set_shader_parameter("pic", Fx.blurred("res://assets/art/places/ludus_1.webp"))
	q.material_override = bk
	w.add_child(q)
	d.add_child(UI.full(UI.edging("frame", UI.GOLD)))
	return d


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_turn += e.relative.x * 0.012
		accept_event()


func _process(delta: float) -> void:
	fighter.rotation.y = lerp_angle(fighter.rotation.y, _turn, 1.0 - exp(-delta * 12.0))
