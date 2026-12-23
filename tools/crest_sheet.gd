extends Control
## All patterns and shapes, many schools, the workshop. -- <out dir>

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var out: String = OS.get_cmdline_user_args()[0]
	App.sound = false
	App.game = Game.start("لودوس شیر", 7, 2, 33)
	var bg: ColorRect = ColorRect.new()
	bg.color = Color("2a1a12")
	add_child(UI.full(bg))
	var f: GridContainer = GridContainer.new()
	f.columns = 6
	add_child(f)
	for i: int in Crest.PATTERNS:
		f.add_child(Crest.make({"sign": i, "shape": i % 5, "pat": i, "a": [0, 2, 3, 4, 6, 7, 8, 9, 0, 2, 3, 4][i], "b": [6, 5, 1, 5, 1, 5, 1, 6, 6, 7, 6, 0][i]}, 114))
	for b: Dictionary in App.game.s["world"]["bots"].slice(0, 48):
		f.add_child(Crest.make(Crest.of(b["name"]), 114))
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png(out + "/crests.png")
	f.queue_free()
	var m: Main = Main.new()
	add_child(m)
	await get_tree().create_timer(0.6).timeout
	m.go("league")
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png(out + "/table.png")
	LeaguePage._flag(m)
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png(out + "/flag.png")
	m.close_all()
	LeaguePage._team(m, App.game.s["teams"][3])
	await get_tree().create_timer(0.8).timeout
	get_viewport().get_texture().get_image().save_png(out + "/account.png")
	m.queue_free()
	App.game = null
	var n: Main = Main.new()
	add_child(n)
	await get_tree().create_timer(0.8).timeout
	get_viewport().get_texture().get_image().save_png(out + "/home.png")
	Intro.build(n)
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png(out + "/intro.png")
	get_tree().quit()
