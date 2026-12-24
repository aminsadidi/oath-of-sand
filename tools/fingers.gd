extends Node
## Blind fingers on the whole screen, as fast as the machine can (--fixed-fps): touches, drags, two fingers, "back", away and back,
## days that pass, now and then a new start from the save. Every error of the engine or of a script is told with the way that led to it.
## godot --headless --fixed-fps 20 --path . res://tools/fingers.tscn -- <seed> <seconds> <WxH> [a save.dat to begin with]

class Ear extends Logger:
	var told: Dictionary = {}
	var way: Array = []                  ## the last things that were done

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _n: bool, kind: int, traces: Array[ScriptBacktrace]) -> void:
		if kind == ERROR_TYPE_WARNING or "audio" in file.to_lower():
			return
		var t: String = "%s %s | %s:%d %s" % [code, rationale, file, line, function]
		for b: ScriptBacktrace in traces:
			t += "\n" + b.format(4)
		told[t] = int(told.get(t, 0)) + 1
		if told[t] == 1:
			print("FAULT ", t, "\n        after ", " ".join(way))

var _m: Main
var _size: Vector2
var _n: int = 0
var _ear: Ear = Ear.new()


func _ready() -> void:
	OS.add_logger(_ear)
	var a: PackedStringArray = OS.get_cmdline_user_args()
	seed(int(a[0]))
	var z: PackedStringArray = a[2].split("x")
	get_tree().root.min_size = Vector2i.ZERO
	get_window().size = Vector2i(int(z[0]), int(z[1]))
	App.wipe()
	App.sound = false
	if a.size() > 3:
		DirAccess.copy_absolute(a[3], ProjectSettings.globalize_path(App.SAVE))
	Clock.at = 20000 * Clock.DAY - Clock.EAST + 12 * 3600
	await _boot()
	if a.size() > 3:
		Clock.at = int(App.game.s["real"]) * Clock.DAY - Clock.EAST + 22 * 3600
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(a[1]) * 1000:
		await _step()
	var g: Game = App.game
	print("END touches %d, day %d, season %d, orphans %d" % [_n, g.s["day"] if g else 0, g.s["season"] if g else 0, Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
	await _frames(30)
	var left: Dictionary = {}
	for i: int in Node.get_orphan_node_ids():
		var o: Node = instance_from_id(i)
		if o and (o is Button or o is BoxContainer) and not o.get_parent() and not o.is_queued_for_deletion():
			var of: String = "%s %s" % [o.get_class(), (o.text if o is Button else "") + str(o.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)).left(90)]
			left[of] = int(left.get(of, 0)) + 1
	print("LEFT ", left)
	get_tree().quit()


func _boot() -> void:
	_m = load("res://src/ui/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(_m)
	await _frames(12)
	if not App.game:
		App.game = Game.start("Sparta", 3, 2, randi())
		App.save()
		_m.enter()
		await _frames(12)


func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().process_frame


func _step() -> void:
	_size = get_window().get_visible_rect().size
	var p: Vector2 = Vector2(randf() * _size.x, randf() * _size.y)
	var r: float = randf()
	_ear.way = (_ear.way + [("touch" if r < 0.8 else "drag" if r < 0.93 else "two" if r < 0.95 else "back" if r < 0.965 else "away" if r < 0.975 else "clock" if r < 0.985 else "KILLED" if r < 0.987 else "-") + str(_m._pops.size())]).slice(-14)
	if r < 0.80:
		await _touch(p, p + Vector2(randf_range(-9, 9), randf_range(-9, 9)), 1)
	elif r < 0.93:
		await _touch(p, Vector2(randf() * _size.x, randf() * _size.y), randi_range(2, 7))
	elif r < 0.95:                                        # two fingers at once
		_finger(1, p, true)
		await _touch(Vector2(randf() * _size.x, randf() * _size.y), p, 2)
		_finger(1, p, false)
	elif r < 0.965 and App.game and _m._frame:
		_m.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	elif r < 0.975:
		get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_PAUSED)
		get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_RESUMED)
	elif r < 0.985:
		Clock.at += [40, 600, 5 * 3600, 26 * 3600, 8 * Clock.DAY].pick_random()
	elif r < 0.987:                                       # killed and opened again
		App.save()
		_m.queue_free()
		await _frames(2)
		App.game = null
		await _boot()
	await _frames(randi_range(0, 4))
	Clock.at += 1


func _touch(from: Vector2, to: Vector2, frames: int) -> void:
	_n += 1
	_finger(0, from, true)
	for i: int in frames:
		var d: InputEventScreenDrag = InputEventScreenDrag.new()
		d.position = get_window().get_final_transform() * from.lerp(to, (i + 1.0) / frames)
		d.relative = (to - from) / frames
		Input.parse_input_event(d)
		if frames > 1 or randf() < 0.5:
			await get_tree().process_frame
	_finger(0, to, false)


func _finger(i: int, p: Vector2, down: bool) -> void:
	var e: InputEventScreenTouch = InputEventScreenTouch.new()
	e.index = i
	e.position = get_window().get_final_transform() * p
	e.pressed = down
	Input.parse_input_event(e)
