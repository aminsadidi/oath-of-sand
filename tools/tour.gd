extends Control
## Plays the real screens and saves pictures. godot --path . res://tools/tour.tscn -- <out folder> <seed> <days to skip>

var _out: String
var _m: Main


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var a: PackedStringArray = OS.get_cmdline_user_args()
	_out = a[0]
	seed(int(a[1]))
	_run.call_deferred(int(a[1]), int(a[2]))


func _shot(n: String) -> void:
	await get_tree().create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_out, n])


func _run(sd: int, days: int) -> void:
	if FileAccess.file_exists(App.SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(App.SAVE))
	_m = Main.new()
	add_child(_m)
	await _shot("0_intro")
	App.game = Game.start("لودوس شیر", 1, 0, sd)
	var g: Game = App.game
	var sim: GDScript = load("res://tools/season_sim.gd")
	for d: int in days:
		sim.call("play", g)
		g.end_day()
		g.s["season_end"] = {}
	_m.enter()
	await _shot("1_home")
	for t: String in ["team", "market", "league", "school"]:
		_m.go(t)
		await _shot("2_" + t)
	_m.sub["market"] = 2
	_m.go("market")
	await _shot("3_people")
	TeamPage.open(_m, g.glad(g.s["lineup"][0]))
	await _shot("4_glad")
	var box: ScrollContainer = _m._pops[0].find_children("*", "ScrollContainer", true, false)[0]
	box.scroll_vertical = 900
	await _shot("5_glad_more")
	_m.close()
	_m.go("home")
	HomePage._tactics(_m, g.my_pair())
	await _shot("6_tactics")
	_m.close()
	HomePage._open(_m, g.my_pair(), false)
	var s: BattleScreen = _m.get_child(_m.get_child_count() - 1)
	await get_tree().create_timer(1.9).timeout
	s.arena.speed = 8.0
	var t0: int = Time.get_ticks_msec()
	while not s._sheet and s.b.winner < 0 and Time.get_ticks_msec() - t0 < 15000:
		await get_tree().process_frame
	await _shot("7_orders")
	if s._sheet:
		s._sheet.find_children("*", "Button", true, false)[0].pressed.emit()
	print("orders used ", s.b.used_orders[s.me].keys(), " round ", s.b.round_no)
	if days > 0:
		for u: Battle.Unit in s.b.alive(s.me):      # force the vote of the crowd
			u.hp = 1.0
			u.g["traits"] = ["oath"]
	s.arena.skip()
	await get_tree().create_timer(3.2).timeout
	await _shot("8_after")
	if g.s["played"].is_empty():
		_m._pops.back().find_children("*", "Button", true, false).back().pressed.emit()
		await _shot("9_result")
	while not _m._pops.is_empty():
		_m.close()
	HomePage._end(_m)
	await _shot("a_night")
	while not _m._pops.is_empty():
		_m.close()
	print("day ", g.s["day"], " coins ", g.s["coins"], " team ", g.s["glads"].size())
	var ok: bool = App.has_save()
	App.save()
	var before: String = var_to_str(g.to_save())
	App.game = null
	print("save ", ok, " same after load ", App.load_save() and var_to_str(App.game.to_save()) == before)
	get_tree().quit()
