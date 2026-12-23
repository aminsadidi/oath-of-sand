extends SceneTree
## Picture of many assembled fighters. godot --path . -s tools/fighter_sheet.gd -- <out.png> <first> <columns> <rows> <tier 0 = poor start>


func _init() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var cols: int = int(a[2])
	var rows: int = int(a[3])
	var v: SubViewport = SubViewport.new()
	v.size = Vector2i(cols * 210, rows * 360)
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var w: Node3D = Node3D.new()
	v.add_child(w)
	Stage.light(w)
	var c: Camera3D = Camera3D.new()
	w.add_child(c)
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	c.size = rows * 2.35
	c.rotation_degrees.x = -12
	c.position = Vector3(0, 0.98, 0) + c.basis.z * 20
	c.current = true
	var looks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/looks.json"))
	var ids: Array = looks.keys()
	var rng: Pcg32 = Pcg32.new(5)
	var t: int = int(a[4])
	for i: int in cols * rows:
		var gear: Dictionary = {}
		var cls: Dictionary = DB.c()["classes"].values()[i % 5]
		if t == 0:
			gear["weapon"] = Items.make_pit(rng, 0, Items.PIT[i % 5])
		else:
			for ty: String in [Items.pick(rng, cls["weapons"]), cls["off"], cls["helmet"] if i % 2 == 0 else "", ["tunic", "cuirass", ""][i % 3], "manica" if i % 2 == 0 else "bracer", "greaves" if i % 4 != 1 else "trousers", "sandals", "gloves"]:
				if ty != "":
					gear[DB.item_def(ty)["slot"]] = Items.make(rng, 0, t, ty)
		var f: Fighter = Fighter.make(looks[ids[(int(a[1]) + i * 7) % ids.size()]], gear)
		w.add_child(f)
		f.position = Vector3((i % cols - (cols - 1) / 2.0) * 1.35, (rows - 1) / 2.0 * 2.35 - (i / cols) * 2.35, 0)
		f.rotation_degrees.y = 25
		f.play(["idle", "idle_shield", "fists", "slash", "block", "proud"][i % 6] if t > 0 else ["fists", "idle", "proud", "arms", "idle_free"][i % 5])
		f.anim.seek(0.35, true)
		f.anim.pause()
	await create_timer(0.4).timeout
	v.get_texture().get_image().save_png(a[0])
	quit()
