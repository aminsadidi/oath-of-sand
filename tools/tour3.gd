extends Control
## Pictures of the arena, staff, levels, market and sale screens. -- <out folder>

var _out: String
var _m: Main


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_out = OS.get_cmdline_user_args()[0]
	_run.call_deferred()


func _shot(n: String, wait: float = 0.7) -> void:
	await get_tree().create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_out, n])


func _run() -> void:
	App.sound = false
	var g: Game = Game.start("لودوس شیر", 1, 0, 9)
	App.game = g
	for d: int in 9:
		g.s["event"] = {}
		Night.end_day(g)
	g.s["fame"] = 70
	Renown.check(g)
	g.s.erase("lv_new")
	g.s["event"] = {}
	g.s["coins"] = 900
	Fate.mark(g, "buy")
	g.s["build"]["yard"] = 2
	Doctor.hurt(g, g.s["glads"][1], 4)
	_m = Main.new()
	add_child(_m)
	_m.enter()
	await _shot("1_home")
	for i: int in 4:
		_m.sub["school"] = i
		_m.go("school")
		await _shot("2_school%d" % i)
	SchoolPage._doctors(_m)
	await _shot("3_doctors")
	_m.close_all()
	Doctor.hire(g, 0)
	Works.build(g, "arena")
	_m.sub["school"] = 2
	_m.go("school")
	await _shot("3_staff")
	_m.sub["school"] = 0
	_m.go("school")
	await _shot("3_arena")
	_m._scroll.scroll_vertical = 900
	await _shot("3_arena_b")
	for i: int in 3:
		_m.sub["market"] = i
		_m.go("market")
		await _shot("4_market%d" % i)
	_m.go("team")
	await _shot("5_team")
	TeamPage.open(_m, g.s["glads"][0])
	await _shot("5_glad")
	TeamPage._sell(_m, g.s["glads"][0], _m.refresh)
	await _shot("5_sell")
	_m.close_all()
	for i: int in 4:
		_m.sub["league"] = i
		_m.go("league")
		await _shot("6_league%d" % i)
	_m._levels()
	await _shot("7_levels")
	_m.close_all()
	_m.go("home")
	HomePage._level_up(_m, 5)
	await _shot("7_up")
	_m.close_all()
	HomePage._goals(_m)
	await _shot("8_goals")
	_m.close_all()
	HomePage._bouts(_m)
	await _shot("8_bouts")
	_m.close_all()
	HomePage._open(_m, g.my_pair(), false)
	await _shot("9_vs", 1.2)
	get_tree().quit()
