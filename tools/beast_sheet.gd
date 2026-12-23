extends Node3D
## Pictures of all animals in all motions, next to a man. -- <out.png> [one animal, seen close]

func _ready() -> void:
	Stage.light(self)
	var g: MeshInstance3D = MeshInstance3D.new()
	g.mesh = PlaneMesh.new()
	(g.mesh as PlaneMesh).size = Vector2(60, 60)
	var gm: StandardMaterial3D = StandardMaterial3D.new()
	gm.albedo_color = Color(0.5, 0.38, 0.25)
	g.material_override = gm
	add_child(g)
	var c: Camera3D = Camera3D.new()
	add_child(c)
	c.fov = 44
	c.position = Vector3(0, 7.0, 10.5)
	c.look_at(Vector3(0, 0.2, 0.4))
	if OS.get_cmdline_user_args().size() > 1:
		c.position = Vector3(0, 3.2, 7.0)
		c.look_at(Vector3(0, 0.5, -0.4))
		var i: int = 0
		for p: Array in [["idle", 0.1], ["run", 0.2], ["bite", 0.45], ["swipe", 0.4], ["roar", 0.5], ["die", 1.0]]:
			var b: Beast = Beast.of(OS.get_cmdline_user_args()[1])
			add_child(b)
			b.position = Vector3((i % 3 - 1) * 3.0, 0, -2.6 if i < 3 else 1.0)
			b.rotation.y = 0.9
			b.anim.play(p[0])
			b.anim.seek(b.anim.get_animation(p[0]).length * float(p[1]), true)
			b.anim.pause()
			i += 1
		await get_tree().create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
		get_tree().quit()
		return
	var y: int = 0
	for k: String in ["wolf", "bear", "lion"]:
		var x: int = 0
		for p: Array in [["idle", 0.1], ["run", 0.2], ["bite", 0.45], ["swipe", 0.4], ["roar", 0.5], ["die", 1.0]]:
			var b: Beast = Beast.of(k)
			add_child(b)
			b.position = Vector3(-5.6 + x * 2.4, 0, -3.8 + y * 3.5)
			b.rotation.y = 0.9
			var an: Animation = b.anim.get_animation(p[0])
			b.anim.play(p[0])
			b.anim.seek(an.length * float(p[1]), true)
			b.anim.pause()
			x += 1
		y += 1
	var r: Pcg32 = Pcg32.new(4)
	var m: Fighter = Fighter.make(Look.of(Glad.make(r, 1, 2, 2)), {})
	add_child(m)
	m.position = Vector3(-3.6, 0, 1.6)
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()
