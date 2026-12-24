extends Control
## Showpiece and grudge. -- <out dir>

var _out: String

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_out = OS.get_cmdline_user_args()[0]
	_run.call_deferred()


func _shot(n: String, wait: float) -> void:
	await get_tree().create_timer(wait).timeout
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [_out, n])


func _run() -> void:
	App.sound = false
	App.game = Game.start("لودوس شیر", 7, 2, 33)
	var g: Game = App.game
	var pair: Array = g.my_pair()
	var me: int = pair.find(0)
	var x: Dictionary = g.side_team(pair[1 - me])["glads"][0]
	var v: Dictionary = g.s["glads"][4]
	x["nick"] = "قاتل %s" % v["name"]
	g.s["grudge"] = {"id": x["id"], "name": x["name"], "victim": v["name"], "vid": v["id"], "team": pair[1 - me], "day": 1, "met": 0, "face": v.duplicate(true)}
	var m: Main = Main.new()
	add_child(m)
	await _shot("grudge", 0.8)
	HomePage._city(m)
	await _shot("paper", 0.6)
	m.close_all()
	HomePage._letter(m, {"text": Fate.TAUNT[1], "mood": "taunt"})
	await _shot("letter", 0.6)
	m.close_all()
	g.s["event"] = {"id": "doctor", "star": g.s["glads"][0]["id"], "rand": g.s["glads"][1]["id"], "rand2": g.s["glads"][2]["id"]}
	HomePage._event(m)
	await _shot("event", 0.6)
	g.s["event"] = {}
	m.close_all()
	TacticPage.open(m, pair)
	await _shot("scout", 0.6)
	m.close_all()
	m.go("school")
	await _shot("school", 0.8)
	m._frame.visible = false
	var b: Battle = Field.make_battle(g, pair)
	var s: BattleScreen = BattleScreen.open(b, me, 10)
	m.add_child(s)
	b.cheer[me] = 70.0
	for i: int in 400:
		await get_tree().create_timer(0.05).timeout
		b.add_cheer(me, 1.0)
		if b.show_ready(me) >= 0 and b.tick > 5:
			break
	await _shot("dock", 0.05)
	s._show.pressed.emit()
	var t: Timing = null
	while not t:
		b.add_cheer(me, 1.0)
		await get_tree().process_frame
		t = s.get_child(s.get_child_count() - 1) as Timing
	t.swift = 60.0
	t._t = 40.0
	await _shot("ring", 0.3)
	t._t = 60.0
	t.queue_redraw()
	t._end(Timing.grade(t._radius() - Timing.GOAL))
	await _shot("hit", 0.75)
	get_tree().quit()
