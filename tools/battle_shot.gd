extends Control
## Plays one fight in the real screen and saves pictures.
## godot --path . res://tools/battle_shot.tscn -- <out prefix> <league 5..1> <seconds,...>

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var a: PackedStringArray = OS.get_cmdline_user_args()
	_run.call_deferred(a[0], int(a[1]), a[2].split_floats(","))


func _run(out: String, league: int, at: PackedFloat64Array) -> void:
	await get_tree().process_frame
	get_tree().root.size = Vector2i(720, 1280)
	var g: Game = Game.start("لودوس شیر", 0, 0, 77)
	if OS.has_environment("DAYS"):            # a school that has already played, with real gear
		var sim: GDScript = load("res://tools/season_sim.gd")
		for d: int in int(OS.get_environment("DAYS")):
			sim.call("play", g)
			Night.end_day(g)
		sim.call("play", g)
	var watching: bool = OS.get_cmdline_user_args().size() > 3
	var pair: Array = g.today()[1] if watching else g.my_pair()
	var b: Battle = Field.make_battle(g, pair)
	if OS.has_environment("SKY"):
		b.sky = OS.get_environment("SKY")
		b._hour = 21 if b.sky == "night" else 12
		b.sky = b.sky.replace("night", "clear")
	var s: BattleScreen = BattleScreen.open(b, maxi(0, pair.find(0)), league, watching)
	add_child(s)
	if watching:
		App.game = g
		g.s["gems"] = 100
	var t0: int = Time.get_ticks_msec()
	var frames: int = 0
	for t: float in at:
		while (Time.get_ticks_msec() - t0) / 1000.0 < t:
			await get_tree().process_frame
			frames += 1
		if watching and b.thrown < 5 and not b.round_over:
			var who: Battle.Unit = b.alive(t as int % 2)[0]
			s._aim_apple()
			s._throw_to(who.i)
			print("apple to ", who.g["name"], " gems ", g.s["gems"], " price ", b.apple_price())
			while who.eat == 0 and who.out == "" and b.apples.size() > 0:
				await get_tree().process_frame
			await get_tree().process_frame
		get_tree().root.get_texture().get_image().save_png("%s_%s.png" % [out, str(int(t))])
	print("fps ", frames * 1000.0 / (Time.get_ticks_msec() - t0), " tick ", b.tick, " round ", b.round_no, " winner ", b.winner)
	get_tree().quit()
