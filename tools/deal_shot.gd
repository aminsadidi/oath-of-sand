extends Control
## Pictures of the senator's bet and the black market. -- <out folder>

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_run.call_deferred()


func _shot(n: String) -> void:
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [OS.get_cmdline_user_args()[0], n])


func _run() -> void:
	App.sound = false
	var g: Game = Game.start("لودوس شیر", 1, 0, 9)
	App.game = g
	g.s["coins"] = 600
	g.s["event"] = {"id": "doctor", "star": 0, "rand": 0, "rand2": 0}
	g.s["sday"] = Shady.day_of(g)
	Shady.morning(g)
	g.glad(g.sent()[0])["gear"]["off"] = Items.make(g.rng, g._id(), 1, "parma")
	g.s["patron"] = {"day": g.s["day"], "id": "off", "on": false, "who": g.sent()[0], "prize": 120, "fine": 80, "laid": []}
	var m: Main = Main.new()
	add_child(m)
	m.enter()
	await _shot("d1_home")
	DealPage.patron(m)
	await _shot("d2_bet")
	m.close_all()
	Patron.now(g)["on"] = true
	HomePage._tactics(m, g.my_pair())
	await _shot("d3_team")
	m.close_all()
	Shady.ask(g, 0)
	Shady.ask(g, 1)
	DealPage.shady(m)
	await _shot("d4_shady")
	get_tree().quit()
