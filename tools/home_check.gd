extends Node
## Nothing on the home screen may lie under something else, on any day, on any phone.
## godot --headless --path . res://tools/home_check.tscn -- <WxH> <days> [picture folder]


func _ready() -> void:
	var bad: int = 0
	var a: PackedStringArray = OS.get_cmdline_user_args()
	Clock.at = 20000 * Clock.DAY + 14400
	for z: Vector2i in [Vector2i(int(a[0].split("x")[0]), int(a[0].split("x")[1]))]:
		get_window().size = z if a.size() < 3 else z / 2
		var g: Game = Game.start("شیران", 1, 1, 5)
		App.game = g
		var worst: int = 0
		for k: int in int(a[1]):
			for p: Array in g.today().duplicate():
				Field.play_pair(g, p)
			Night.end_day(g)
			g.s["real"] = Clock.today()
			g.s["free_day"] = 0
			g.s["bought"] = {}
			g.s["season"] = 1
			for q: String in ["opening", "away", "lv_new"]:
				g.s.erase(q)
			g.s["gifted"] = []
			var m: Main = load("res://src/ui/main.tscn").instantiate()
			m.sub = {"event": int(g.s["day"]), "letter": int(g.s["day"])}
			get_tree().root.add_child.call_deferred(m)
			for f: int in 8:
				await get_tree().process_frame
			var board: Control = m.hub.get_child(3)
			var n: int = 0
			for i: int in [1, 2]:
				for c: Control in m.hub.get_child(i).get_children():
					n += 1
					if c.get_global_rect().intersects(board.get_global_rect()) or c.get_global_rect().intersects((m.hub.get_child(0) as Control).get_global_rect()):
						bad += 1
						if bad < 9:
							print("COVERED %s day %d: %s, board %s" % [z, g.s["day"], c.get_global_rect(), board.get_global_rect()])
			if n > worst:
				worst = n
				if a.size() > 2:
					await get_tree().create_timer(0.6).timeout
					get_viewport().get_texture().get_image().save_png("%s/hub_%d_%d.png" % [a[2], z.x, z.y])
			m.free()
	print("home: %s" % ("all fine" if bad == 0 else "%d covered" % bad))
	get_tree().quit()
