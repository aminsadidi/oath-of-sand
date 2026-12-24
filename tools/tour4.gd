extends Control
## Pictures of the tactics, the coach, the road, the books and the paths. -- <out folder>

var _out: String
var _m: Main


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_out = OS.get_cmdline_user_args()[0]
	_run.call_deferred()


func _shot(n: String, wait: float = 0.6) -> void:
	await get_tree().create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_out, n])


## Scrolls the top sheet.
func _down(px: int) -> void:
	for s: Node in _m._pops.back().find_children("*", "ScrollContainer", true, false):
		(s as ScrollContainer).scroll_vertical = px


func _run() -> void:
	App.sound = false
	var g: Game = Game.start("لودوس شیر", 1, 0, 9)
	App.game = g
	for d: int in 15:
		g.s["event"] = {}
		if not g.is_played(g.my_pair()) and Field.can_field(g):
			Field.play_pair(g, g.my_pair())
		Night.end_day(g)
	g.s.erase("lv_new")
	g.s["event"] = {}
	g.s["coins"] = 900
	g.s["quest"]["claimed"] = 2
	g.s["edict"] = "blood"
	g.s["glads"][0]["wins"] = 6
	Road.walk(g, 150)
	g.s["bag"]["scroll"] = 2
	_m = Main.new()
	add_child(_m)
	g.s.erase("opening")
	_m.enter()
	await _shot("1_home")
	HomePage._opening(_m)
	await _shot("2_opening")
	_m.close_all()
	RoadPage.open(_m)
	await _shot("3_road")
	RoadPage.store(_m, ["road"], "")
	await _shot("3_store")
	_m.close_all()
	TeamPage.open(_m, g.s["glads"][0])
	await _shot("4_path")
	_down(1000)
	await _shot("4_form")
	_m.close_all()
	_m.sub["school"] = 4
	_m.go("school")
	await _shot("5_books")
	_m.go("home")
	TacticPage.open(_m, g.my_pair())
	await _shot("6_tactic")
	_down(700)
	await _shot("6_tactic_b")
	_m.close_all()
	var pair: Array = g.my_pair()
	var b: Battle = Field.make_battle(g, pair)
	var k: Dictionary = Coach.keep(b)
	b.run_all()
	var out: Dictionary = Field.apply_battle(g, pair, b, [])
	HomePage._result(_m, b, pair.find(0), [], out, false, k)
	await _shot("7_result")
	CoachPage.open(_m, k, b, pair.find(0))
	await _shot("8_coach")
	_down(900)
	await _shot("8_coach_b", 6.0)
	_m.close_all()
	Night.end_day(g)
	g.s["event"] = {}
	_m._frame.visible = false
	var b2: Battle = Field.make_battle(g, g.my_pair())
	var s: BattleScreen = BattleScreen.open(b2, g.my_pair().find(0), int(g.s["league"]), false, {"level": 1, "name": "گودال شن"})
	add_child(s)
	await _shot("9_intro", 1.2)
	for i: int in 5:
		await _shot("9_fight%d" % i, 2.6)
	get_tree().quit()
