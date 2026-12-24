extends Control
## Pictures of every screen of a school in its second season, for looking the whole interface over.
## -- <out folder> <group 0..3>

var _out: String
var _m: Main


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_out = OS.get_cmdline_user_args()[0]
	_run.call_deferred(int(OS.get_cmdline_user_args()[1]))


func _shot(n: String, wait: float = 0.7) -> void:
	App.game.s.erase("gifted") if App.game else null
	await get_tree().create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_out, n])


## The page or the sheet on top, scrolled down by one screen after the other.
func _long(n: String, screens: int = 3) -> void:
	await _shot(n)
	var sc: ScrollContainer = _m._scroll
	if not _m._pops.is_empty():
		sc = _m._pops.back().find_children("*", "ScrollContainer", true, false)[0]
	for i: int in range(1, screens):
		var was: int = sc.scroll_vertical
		sc.scroll_vertical = int(sc.size.y * 0.9) * i
		await get_tree().process_frame
		if sc.scroll_vertical == was:
			break
		await _shot("%s_%d" % [n, i + 1], 0.35)


func _tab(id: String, k: int, n: String, screens: int = 2) -> void:
	_m.close_all()
	_m.sub[id] = k
	_m.go(id)
	await _long(n, screens)


func _school() -> Game:
	var g: Game = Game.start("لودوس شیر", 1, 0, 9)
	for d: int in 17:
		g.s["coins"] = int(g.s["coins"]) + 60
		for x: Dictionary in Quest.open(g):
			Quest.claim(g, x["n"])
		for i: int in g.s["shop"].size():
			if i < g.s["shop"].size() and Items.price(g.s["shop"][i]) < int(g.s["coins"]) - 60:
				Kit.buy_item(g, g.s["shop"][i]["id"])
		for x: Dictionary in g.s["glads"]:
			Kit.auto_equip(g, x)
			x["train"] = "str" if int(x["energy"]) > 60 else "rest"
		if d == 5:
			Works.build(g, "arena")
			Works.build(g, "yard")
		if not g.s["event"].is_empty():
			Event.choose(g, 0)
		g.auto_lineup()
		Night.end_day(g)
	for k: String in ["season_end", "event"]:
		g.s[k] = {}
	for k: String in ["opening", "lv_new", "cup_won"]:
		g.s.erase(k)
	g.s["coins"] = 1240
	g.s["fame"] = maxi(150, int(g.s["fame"]))
	g.s["bag"] = {"scroll": 2, "vial": 3}
	Renown.check(g)
	g.s.erase("lv_new")
	return g


func _run(k: int) -> void:
	App.sound = false
	App.tunes = false
	if k == 0:
		_m = Main.new()
		add_child(_m)
		await _shot("00_intro", 1.5)
		_m.queue_free()
	App.game = _school()
	Clock.at = 20000 * Clock.DAY - Clock.EAST + 9 * 3600
	App.game.s["real"] = 20000
	var g: Game = App.game
	_m = Main.new()
	add_child(_m)
	match k:
		0:
			await _shot("01_home", 2.0)
			g.s["event"] = {"id": "bribe", "star": g.s["glads"][0]["id"], "rand": g.s["glads"][1]["id"], "rand2": g.s["glads"][2]["id"]}
			_m.go("home")
			HomePage._event(_m)
			await _long("02_event")
			g.s["event"] = {}
			_m.close_all()
			HomePage._goals(_m)
			await _shot("03_goals")
			_m.close_all()
			HomePage._bouts(_m)
			await _long("04_bouts", 2)
			_m.close_all()
			HomePage._prepare(_m, Bout.list()[1])
			await _shot("05_prepare")
			_m.close_all()
			_m.settings()
			await _shot("09_settings")
			_m.close_all()
			HomePage._city(_m)
			await _shot("06_paper")
			_m.close_all()
			GemPage.open(_m)
			await _long("08_gems", 2)
			_m.close_all()
			GemPage.open(_m, "", 1)
			await _shot("08_purse")
			_m.close_all()
			GemPage.open(_m, "", 2)
			await _shot("08_changer")
			_m.close_all()
			_m._levels()
			await _shot("07_levels")
			_m.close_all()
			RoadPage.open(_m)
			await _long("08_road", 2)
			RoadPage.store(_m, ["road", "coach_10", "vial_10"], "")
			await _shot("09_store")
		1:
			await _tab("team", 0, "10_team", 2)
			for x: Dictionary in g.s["glads"]:
				Gift.give(g.rng, x)
			_m.go("team")
			await _shot("10_team")
			TeamPage.open(_m, g.s["glads"][0])
			await _long("11_man", 2)
			for i: int in 3:
				var seg: Array = _m._pops.back().find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text in ["تمرین", "اخلاق", "تصمیم"])
				seg[i].pressed.emit()
				await _long("11_man_%s" % "abc"[i], 2)
			_m.close_all()
			GiftView.reveal(_m, g.s["glads"][0], "hercules", Callable())
			await _shot("18_gift", 2.2)
			_m.close_all()
			TeamPage._choose(_m, g.s["glads"][0], "weapon", func() -> void: pass)
			await _shot("12_choose")
			_m.close()
			TeamPage._sell(_m, g.s["glads"][0], func() -> void: pass)
			await _shot("13_sell")
			await _tab("market", 0, "14_shop", 2)
			MarketPage._look(_m, g.s["shop"][0])
			await _shot("15_look")
			await _tab("market", 1, "16_store")
			g.s["market"][0]["dear"] = true
			await _tab("market", 2, "17_people")
		2:
			await _tab("league", 0, "20_table")
			await _tab("league", 1, "21_cup")
			await _tab("league", 2, "22_plan")
			await _tab("league", 3, "23_rome")
			LeaguePage._team(_m, g.s["teams"][3])
			await _long("24_rival", 2)
			await _tab("school", 0, "25_arena")
			await _tab("school", 1, "26_build", 3)
			await _tab("school", 2, "27_staff")
			await _tab("school", 3, "28_hall")
			await _tab("school", 4, "29_books")
		3:
			var pair: Array = g.my_pair()
			TacticPage.open(_m, pair)
			await _long("30_plan", 2)
			_m.close_all()
			HomePage._open(_m, pair, false)
			await _shot("31_vs", 1.4)
			var s: BattleScreen = _m.get_child(_m.get_child_count() - 1)
			await _shot("32_fight", 5.0)
			await _shot("33_fight", 6.0)
			s.queue_free()
			_m._frame.visible = true
			var b: Battle = Field.make_battle(g, pair)
			var kept: Dictionary = Coach.keep(b)
			b.run_all()
			g.s.erase("live")
			var out: Dictionary = Field.apply_battle(g, pair, b, [])
			HomePage._result(_m, b, pair.find(0), [], out, false, kept)
			await _long("34_result", 2)
			CoachPage.open(_m, kept, b, pair.find(0))
			await _long("35_coach", 3)
			_m.close_all()
			_m.go("home")
			await _shot("36_home_after")
			Night.end_day(g)
			HomePage._end(_m)
			await _shot("37_night", 3.0)
	get_tree().quit()
