extends Node
## Lives through real days with a made-up clock: godot --path . res://tools/clock_check.tscn

var _m: Main
var _bad: int = 0


func _ready() -> void:
	App.sound = false
	App.wipe()
	Clock.at = 20000 * Clock.DAY - Clock.EAST + 9 * 3600
	App.game = Game.start("آزمایش", 0, 0, 77)
	App.save()
	await _boot()
	var g: Game = App.game
	_is("first day: no hour", Clock.phase(g) == "free")
	Clock.at += Clock.DAY                         # tomorrow, nine o'clock: the first fight was missed
	await _wait(4.0)
	_is("the night came by itself", int(g.s["day"]) == 2 and Clock.phase(g) == "wait")
	_m.close_all()
	g.s["event"] = {}
	Clock.at += Clock.left(g, g.my_pair()) + 4
	await _wait(2.5)
	_is("here at the hour: the fight opens", not _m._frame.visible and not g.is_played(g.my_pair()))
	var s: BattleScreen = _m.get_children().filter(func(c: Node) -> bool: return c is BattleScreen)[0]
	await _wait(3.0)
	s.b.round_over = true                         # a pause for orders
	s._orders()
	var n: int = s.b.round_no
	for t: Node in s._sheet.find_children("*", "Timer", true, false):
		t.set_meta("n", 1)
	for t: Node in s._sheet.get_children():
		if t is Timer:
			t.set_meta("n", 1)
	await _wait(1.5)
	_is("nobody gives an order: it goes on", s._sheet == null and s.b.round_no == n + 1)
	Clock.at += 600
	await _kill()
	g = App.game
	await _wait(1.5)
	_is("shut in the middle and too late back: they fought alone", g.is_played(g.my_pair()) and not g.s.has("live"))
	_is("and somebody tells how it went", _m._pops.size() == 1)
	_m.close_all()
	Clock.at += 5 * Clock.DAY
	await _wait(6.0)
	_is("five days away", int(g.s["day"]) == 7 and Clock.behind(g) == 0 and _m._pops.size() == 1)
	var day: int = g.s["day"]
	_m.close_all()
	Clock.at += 90 * Clock.DAY
	await _wait(9.0)
	_is("three months away: one season passed", int(g.s["day"]) == day + Game.DAYS and int(g.s["season"]) == 2)
	_m.close_all()
	Clock.at -= 40 * Clock.DAY
	await _wait(2.5)
	_is("a date put right while the game is open", Clock.is_free(App.game) and Clock.behind(App.game) == 0)
	Clock.at -= 20 * Clock.DAY
	await _kill()
	_is("a wrong date put right does not lock the school", Clock.is_free(App.game) and Clock.behind(App.game) == 0)
	print("clock: ", "all fine" if _bad == 0 else "%d BROKEN" % _bad)
	App.wipe()
	get_tree().quit(_bad)


func _is(what: String, ok: bool) -> void:
	print("  ok   " if ok else "  BROKEN ", what)
	_bad += 0 if ok else 1


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _boot() -> void:
	_m = load("res://src/ui/main.tscn").instantiate()
	add_child(_m)
	await _wait(1.0)


func _kill() -> void:
	_m.free()
	App.game = null
	await _boot()
