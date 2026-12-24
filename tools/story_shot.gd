extends Control
## Pictures of hard choices and the ladder of leagues. -- <out dir>

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var out: String = OS.get_cmdline_user_args()[0]
	App.sound = false
	App.game = Game.start("لودوس شیر", 7, 2, 21)
	var g: Game = App.game
	g.s["quest"]["claimed"] = 6
	g.s["league"] = 6
	g.s["best_league"] = 5
	g.s["sday"] = 8
	g.s["coins"] = 700
	g.s["teams"][0]["pts"] = 60
	Season.trophy(g, "league", 9)
	var m: Main = Main.new()
	add_child(m)
	m.enter()
	var ids: Array = g.s["glads"].map(func(x: Dictionary) -> int: return x["id"])
	for id: String in ["fix_title", "two_friends", "strike"]:
		g.s["event"] = {"id": id, "star": ids[0], "rand": ids[1], "rand2": ids[2]}
		m.go("home")
		HomePage._event(m)
		await _shot(out, id)
		m.close_all()
	g.s["event"] = {"id": "fix_title", "star": ids[0], "rand": ids[1], "rand2": ids[2]}
	Event.choose(g, 0)
	m.go("home")
	await _shot(out, "deal")
	m.sub["league"] = 3
	m.go("league")
	await _shot(out, "road")
	LeaguePage._elsewhere(m, 1)
	await _shot(out, "rome")
	LeaguePage._team(m, {"id": Bots._of(g, 1)[0]["id"], "name": Bots._of(g, 1)[0]["name"], "glads": []})
	await _shot(out, "account_rome")
	m.close_all()
	App.game = Game.start("لودوس شیر", 7, 2, 33)
	for d: int in 7:
		Night.end_day(App.game)
	m.sub["league"] = 0
	m.go("league")
	await _shot(out, "table")
	LeaguePage._team(m, App.game.s["teams"][3])
	await _shot(out, "account")
	get_tree().quit()


func _shot(out: String, n: String) -> void:
	await get_tree().create_timer(0.9).timeout
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
