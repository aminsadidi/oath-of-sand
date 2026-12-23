extends Node
## Photographs our own 3D people as spectators: 8 persons, below arms down, above cheering -> assets/arena/crowd.webp
## godot --path . res://tools/crowd_sheet.tscn -- <file>

const W: int = 80
const H: int = 144
const WHO: Array = ["roman_rookie", "gaul_lioness", "syrian_stoic", "nubian_brute", "roman_shadow", "greek_veteran", "german_showman", "thracian_lioness"]


## Lifts the arms: both, one fist, or wide open.
func _raise(f: Fighter, i: int) -> void:
	var sk: Skeleton3D = f.find_children("*", "Skeleton3D", true, false)[0]
	f.anim.stop(true)
	for side: int in 2:
		if i % 4 == 2 and side == 0:
			continue
		var s: String = "_l" if side == 0 else "_r"
		var x: float = 1.0 if side == 0 else -1.0
		for b: Array in [["upperarm", Vector3(x * [0.45, 0.8, 0.25, 0.6][i % 4], 1.0, 0.15)], ["lowerarm", Vector3(x * [0.05, 0.5, -0.1, -0.35][i % 4], 1.0, 0.1)]]:
			var id: int = sk.find_bone(b[0] + s)
			var g: Transform3D = sk.get_bone_global_pose(id)
			var turn: Quaternion = Quaternion(g.basis.y.normalized(), (b[1] as Vector3).normalized())
			var up: Transform3D = sk.get_bone_global_pose(sk.get_bone_parent(id))
			sk.set_bone_pose_rotation(id, (up.basis.orthonormalized().inverse() * Basis(turn) * g.basis.orthonormalized()).get_rotation_quaternion())


func _ready() -> void:
	var v: SubViewport = SubViewport.new()
	v.size = Vector2i(W * 4, H * 4)
	v.transparent_bg = true
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(v)
	var w: Node3D = Node3D.new()
	v.add_child(w)
	Stage.light(w)
	var cam: Camera3D = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.42
	cam.position = Vector3(0, 2.1, 4)
	w.add_child(cam)
	cam.look_at(Vector3(0, 1.08, 0))
	var out: Image = Image.create(W * 8, H * 2, false, Image.FORMAT_RGBA8)
	var looks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/looks.json"))
	for i: int in 8:
		var l: Dictionary = looks[WHO[i]]
		var f: Fighter = Fighter.make(l, {"body": {"type": "tunic", "tier": [2, 1, 3, 1, 4, 2, 3, 1][i]}, "feet": {"type": "sandals", "tier": 1}})
		w.add_child(f)
		for k: int in 2:
			var clip: String = "idle_free"
			f.play(clip)
			f.anim.seek(f.anim.get_animation(clip).length * (0.3), true)
			f.anim.pause()
			if k == 1:
				_raise(f, i)
			for n: int in 3:
				await RenderingServer.frame_post_draw
			var im: Image = v.get_texture().get_image()
			im.convert(Image.FORMAT_RGBA8)
			im.resize(W, H, Image.INTERPOLATE_LANCZOS)
			out.blit_rect(im, Rect2i(0, 0, W, H), Vector2i(i * W, (1 - k) * H))
		f.queue_free()
		await get_tree().process_frame
	out.fix_alpha_edges()
	out.save_webp(OS.get_cmdline_user_args()[0], true, 0.85)
	out.save_png("user://crowd.png")
	get_tree().quit()
