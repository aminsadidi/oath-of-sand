extends Control
## Presses random buttons of the real screens for some seconds and reports broken states. -- <seed> <seconds>

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_run.call_deferred()


func _run() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	seed(int(a[0]))
	App.sound = false
	App.game = Game.start("آزمون", 1, 0, int(a[0]))
	if OS.has_environment("DAYS"):       # a school with a long past
		var sim: GDScript = load("res://tools/season_sim.gd")
		for d: int in int(OS.get_environment("DAYS")):
			var pair: Array = App.game.my_pair()
			sim.call("play", App.game)
			Field.play_pair(App.game, pair)
			Night.end_day(App.game)
		App.save()
		var ms: int = Time.get_ticks_usec()
		App.save()
		print("save: %d KB, %.1f ms" % [FileAccess.get_file_as_bytes(App.SAVE).size() / 1024, (Time.get_ticks_usec() - ms) / 1000.0])
	var m: Main = Main.new()
	add_child(m)
	var t0: int = Time.get_ticks_msec()
	var n: int = 0
	var fights: int = 0
	var last: int = 0                  ## when something could last be pressed
	while Time.get_ticks_msec() - t0 < int(a[1]) * 1000:
		await get_tree().process_frame
		var g: Game = App.game
		if not g:
			App.game = Game.start("آزمون", 1, 0, randi())
			m.close_all()
			m.enter()
			continue
		var s: Array = m.get_children().filter(func(c: Node) -> bool: return c is BattleScreen and not c.is_queued_for_deletion())
		var from: Node = m._pops.back() if not m._pops.is_empty() else m._frame
		if not s.is_empty():
			from = s[0]
			s[0].arena.speed = 8.0
			if randf() < 0.02 and not s[0].arena.paused:
				s[0].arena.skip()
				fights += 1
		elif randf() < 0.12 and m._pops.is_empty():
			m.go(Main.TABS.pick_random()[0])
			continue
		elif randf() < 0.05 and m._pops.is_empty() and s.is_empty():      # time must pass too
			DayFlow.end(m)
			continue
		elif randf() < 0.05 and m._pops.is_empty() and s.is_empty() and Field.can_field(g) and not g.is_played(g.my_pair()):
			FightFlow.open(m, g.my_pair(), false)
			continue
		elif randf() < 0.05 and not m._pops.is_empty() and not m._pops.back().find_children("*", "Button", true, false).is_empty():
			if App.game:
				m._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
			if not m._pops.is_empty() or m._frame.visible:
				continue
		var l: Array = from.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.disabled and b.is_visible_in_tree() and b.text != "شروع دوباره")
		if m._frame == from and m.tab == "team" and randf() < 0.5 and g.s["glads"].size() > 0:
			TeamPage.open(m, g.s["glads"].pick_random())
			continue
		for c: Node in from.find_children("*", "Control", true, false):      # cards that work as buttons
			if c.has_meta("tap") and (c as Control).is_visible_in_tree():
				l.append(c)
		if l.is_empty():
			if Time.get_ticks_msec() - last > 9000:
				print("STUCK in ", from, " ", from.get_class(), " text ", from.find_children("*", "Label", true, false).slice(0, 4).map(func(x: Label) -> String: return x.text), " pops ", m._pops.size())
				get_viewport().get_texture().get_image().save_png("user://stuck.png")
				last = Time.get_ticks_msec()
			continue
		last = Time.get_ticks_msec()
		var what: Node = l.pick_random()
		if what is Button:
			what.pressed.emit()
		else:
			(what.get_meta("tap") as Callable).call()
		n += 1
		if int(g.s["coins"]) < 0 or int(g.s["gems"]) < 0 or g.s["teams"].size() != 10:
			print("BROKEN ", g.s["coins"], " ", g.s["gems"])
	var e: Dictionary = App.game.s if App.game else {}
	print("presses %d, fights skipped %d, day %d season %d league %d, team %d, coins %d" % [n, fights, e["day"], e["season"], e["league"], e["glads"].size(), e["coins"]])
	get_tree().quit()
