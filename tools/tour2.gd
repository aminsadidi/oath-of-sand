extends Control
## Pictures of the contest screens: lines-up of five, cup, bouts, a wave fight. -- <out folder>

var _out: String
var _m: Main


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_out = OS.get_cmdline_user_args()[0]
	_run.call_deferred()


func _shot(n: String, wait: float = 0.35) -> void:
	await get_tree().create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_out, n])


func _run() -> void:
	App.sound = false
	var g: Game = Game.start("لودوس شیر", 1, 0, 9)
	App.game = g
	g.s["fame"] = 160
	g.s["sizes"][0] = 5
	g.auto_lineup()
	_m = Main.new()
	add_child(_m)
	_m.enter()
	await _shot("1_home5")
	TacticPage.open(_m, g.my_pair())
	g.place(2, 0)
	await _shot("2_tactics5")
	_m.close()
	HomePage._quit(_m)
	await _shot("3_quit")
	_m.close()
	HomePage._open(_m, g.my_pair(), false)
	await _shot("4_vs", 1.2)
	await _shot("4_fight5", 3.0)
	var s: BattleScreen = _m.get_child(_m.get_child_count() - 1)
	s.queue_free()
	_m._frame.visible = true
	g.s["glads"].map(func(x: Dictionary) -> void: x["str"] = 60; x["end"] = 60)
	g.s["sday"] = 3
	g.auto_lineup()
	_m.go("home")
	_m._scroll.scroll_vertical = 500
	await _shot("5_home_cup")
	_m.sub["league"] = 1
	_m.go("league")
	await _shot("6_cup")
	_m.sub["league"] = 2
	_m.go("league")
	await _shot("7_plan")
	_m.go("home")
	HomePage._prepare(_m, Bout.list()[5])
	await _shot("8_prepare")
	_m.close()
	var b: Battle = Bout.battle(g, Bout.list()[5], Bout.ready(g).slice(0, 4))
	HomePage._play(_m, b, 0, false, {}, func(_x: Array) -> Callable: return func() -> void: pass)
	await _shot("9_lion", 4.6)
	s = _m.get_child(_m.get_child_count() - 1)
	for u: Battle.Unit in b.alive(1):
		u.hp = 1.0
	s.arena.speed = 6.0
	while not s._sheet and b.winner < 0:
		await get_tree().process_frame
	await _shot("a_gate")
	if s._sheet:
		s._next()
		s.arena.speed = 1.0
		await _shot("b_wave2", 2.4)
	s.queue_free()
	_m._frame.visible = true
	g.s["league"] = 8
	g.s["coins"] = 5000
	g.s["shop"] = []
	for k: int in 6:
		g.s["shop"].append(Items.make(g.rng, 9000 + k, 4, "", k % 4))
	_m.go("market")
	await _shot("c_market")
	MarketPage._look(_m, g.s["shop"][3])
	await _shot("d_look")
	_m.close()
	_m.go("team")
	await _shot("e_team")
	_m.go("home")
	HomePage._bouts(_m)
	await _shot("f_bouts")
	_m.close()
	g.s["stat"] = {"wins": 12, "downs": 30, "beasts": 3}
	g.s["stat"]["buy"] = 1
	HomePage._goals(_m)
	await _shot("g_goals")
	_m.close()
	HomePage._letter(_m, {"text": Fate.TAUNT[0], "mood": "taunt"})
	await _shot("h_letter")
	_m.close()
	g.s["event"] = {"id": "sick", "star": g.s["glads"][0]["id"], "rand": g.s["glads"][1]["id"], "rand2": g.s["glads"][2]["id"]}
	HomePage._event(_m)
	await _shot("i_event")
	_m.close()
	while g.s["season_end"].is_empty():
		g.s["event"] = {}
		Night.end_day(g)
	HomePage._season(_m, g.s["season_end"])
	await _shot("j_season")
	_m.close()
	HomePage._cup_won(_m, {"item": "سیکا فولادی", "league": 8}, _m.refresh)
	await _shot("k_cup")
	_m.close()
	Season.trophy(g, "cup")
	Season.trophy(g, "league")
	_m.sub["school"] = 2
	_m.go("school")
	await _shot("l_hall")
	print("wave ", b.wave, " cleared ", b.cleared, " units ", b.units.size(), " shop ", g.s["shop"].size())
	get_tree().quit()
