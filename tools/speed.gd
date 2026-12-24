extends Node
## How long things take, in milliseconds, middle of several tries. Compare on the same machine only.
## godot --headless --path . res://tools/speed.tscn


func _ready() -> void:
	Clock.at = 20000 * Clock.DAY + 14400
	var t0: int = Time.get_ticks_usec()
	var g: Game = Game.start("شیران", 1, 1, 5)
	print("new school          %6.1f" % ((Time.get_ticks_usec() - t0) / 1000.0))
	var day: Array = []
	for k: int in 40:
		day.append(_time(func() -> void: Night.end_day(g)))
	_say("a day of the league", day)
	g.s["coins"] = 50000
	g.s["gems"] = 900
	App.game = g
	_say("save", range(9).map(func(_k: int) -> float: return _time(App.save)))
	_say("load", range(9).map(func(_k: int) -> float: return _time(func() -> void: App.load_save())))
	g = App.game
	for q: String in ["opening", "away", "lv_new"]:
		g.s.erase(q)
	g.s["gifted"] = []
	Clock.begin(g)
	g.s["free_day"] = 0
	t0 = Time.get_ticks_usec()
	var m: Main = load("res://src/ui/main.tscn").instantiate()
	m.sub = {"event": int(g.s["day"]), "letter": int(g.s["day"])}
	get_tree().root.add_child.call_deferred(m)
	await get_tree().process_frame
	print("first screen        %6.1f" % ((Time.get_ticks_usec() - t0) / 1000.0))
	t0 = Time.get_ticks_usec()
	while not App.warm.done() and "cold" not in OS.get_cmdline_user_args():
		await get_tree().process_frame
	print("read ahead          %6.1f" % ((Time.get_ticks_usec() - t0) / 1000.0))
	for page: Array in [["home", 0], ["team", 0], ["market", 0], ["market", 1], ["market", 2], ["league", 0], ["league", 1], ["league", 2], ["school", 0], ["school", 1], ["school", 2]]:
		m.sub[page[0]] = page[1]
		var l: Array = []
		for k: int in 7:
			var a: int = Time.get_ticks_usec()
			m.go(page[0])
			await get_tree().process_frame
			l.append((Time.get_ticks_usec() - a) / 1000.0)
			await get_tree().process_frame
		_say("page %s %d" % page, l, m)
	for p: Array in [["somebody", func() -> void: TeamPage.open(m, g.s["glads"][0])], ["plan", func() -> void: TacticPage.open(m, g.my_pair())], ["shop", func() -> void: GemPage.open(m)], ["road", func() -> void: RoadPage.open(m)]]:
		var l: Array = []
		for k: int in 7:
			var a: int = Time.get_ticks_usec()
			p[1].call()
			await get_tree().process_frame
			l.append((Time.get_ticks_usec() - a) / 1000.0)
			m.close_all()
			await get_tree().process_frame
		_say("window " + p[0], l, m)
	var b: Battle = Field.make_battle(g, g.my_pair())
	var a2: int = Time.get_ticks_usec()
	b.run_all()
	print("a fight reckoned    %6.1f  (%d ticks)" % [(Time.get_ticks_usec() - a2) / 1000.0, b.tick])
	b = Field.make_battle(g, g.my_pair())
	a2 = Time.get_ticks_usec()
	var s: BattleScreen = BattleScreen.open(b, 0, 10)
	m.add_child(s)
	await get_tree().process_frame
	print("the arena opens     %6.1f" % ((Time.get_ticks_usec() - a2) / 1000.0))
	var fr: Array = []
	for k: int in 240:
		a2 = Time.get_ticks_usec()
		await get_tree().process_frame
		fr.append((Time.get_ticks_usec() - a2) / 1000.0)
	_say("arena, one frame", fr)
	print("  slow frames: ", range(fr.size()).filter(func(k: int) -> bool: return fr[k] > 25.0).map(func(k: int) -> String: return "%d:%.0f" % [k, fr[k]]))
	print("memory %d MB" % (OS.get_static_memory_usage() / 1048576))
	get_tree().quit()


func _time(f: Callable) -> float:
	var a: int = Time.get_ticks_usec()
	f.call()
	return (Time.get_ticks_usec() - a) / 1000.0


func _say(what: String, l: Array, m: Main = null) -> void:
	l = l.duplicate()
	l.sort()
	print("%-20s%6.1f  worst %6.1f%s" % [what, l[l.size() / 2], l.back(), "  nodes %d" % m.find_children("*", "", true, false).size() if m else ""])
