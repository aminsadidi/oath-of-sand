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
	var pair: Array = g.my_pair()
	var b: Battle = g.make_battle(pair)
	var s: BattleScreen = BattleScreen.open(b, pair.find(0), league)
	add_child(s)
	var t0: int = Time.get_ticks_msec()
	var frames: int = 0
	for t: float in at:
		while (Time.get_ticks_msec() - t0) / 1000.0 < t:
			await get_tree().process_frame
			frames += 1
		get_tree().root.get_texture().get_image().save_png("%s_%s.png" % [out, str(int(t))])
	print("fps ", frames * 1000.0 / (Time.get_ticks_msec() - t0), " tick ", b.tick, " round ", b.round_no, " winner ", b.winner)
	get_tree().quit()
