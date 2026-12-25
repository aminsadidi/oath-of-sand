extends Node
## Shuts the game in the middle of a fight, breaks the save, presses back: godot --path . res://tools/resume_check.tscn

var _m: Main
var _bad: int = 0


func _ready() -> void:
	App.sound = false
	App.wipe()
	App.game = Game.start("آزمایش", 0, 0, 77)
	App.game.s["event"] = {}
	App.save()
	await _boot()
	_is("fresh start has no open fight", _m._pops.is_empty())
	_m.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	_m.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	_is("back at home asks, also when one press comes twice", _m._pops.size() == 1)
	await _wait(0.4)
	_m.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	_is("back closes the question", _m._pops.is_empty())
	await _wait(0.4)
	var pair: Array = App.game.my_pair()
	FightFlow.open(_m, pair, false)
	await _wait(2.5)
	_m.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	_is("back does not leave a fight", not _m._frame.visible)
	await _kill()
	_is("the fight waits", _m._pops.size() == 1 and App.game.s.has("live"))
	_m.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	_is("and cannot be waved away", _m._pops.size() == 1)
	_m.close()
	FightFlow.open(_m, App.game.my_pair(), false)
	await _wait(1.0)
	var s: BattleScreen = _m.get_children().filter(func(c: Node) -> bool: return c is BattleScreen)[0]
	for u: Battle.Unit in s.b.units:         # somebody of ours ends on the sand, so the crowd votes
		if u.side == s.me:
			u.hp = 1.0
			u.g["traits"] = ["oath"]
	s.b.run_all()
	s.closed.emit(s.b.result())
	await _wait(0.5)
	_m.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	_is("the vote cannot be skipped", not App.game.is_played(pair) and not _m._frame.visible)
	for i: int in 6:
		if not App.game.is_played(pair):
			(s.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.is_visible_in_tree()).back() as Button).pressed.emit()
			await _wait(0.2)
	_is("the result is written before the thumbs turn", App.game.is_played(pair) and not App.game.s.has("live"))
	await _kill()
	_is("and stays written", App.game.is_played(pair) and _m._pops.is_empty())
	var f: FileAccess = FileAccess.open(App.SAVE, FileAccess.READ_WRITE)
	var half: PackedByteArray = f.get_buffer(f.get_length() / 2)
	f.close()
	f = FileAccess.open(App.SAVE, FileAccess.WRITE)
	f.store_buffer(half)
	f.close()
	App.game = null
	_is("half a save falls back on the older one", App.load_save() and App.game.s["school"] == "آزمایش")
	print("resume: ", "all fine" if _bad == 0 else "%d BROKEN" % _bad)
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
