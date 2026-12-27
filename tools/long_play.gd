extends Node
## Months in the real shell: every day the nights, news and pages as the player sees them, a manager who acts, and the game shut
## and opened again. Looks for what only shows after weeks: things that pile up, a save that grows, days that get slower, broken rules.
## godot --headless --path . res://tools/long_play.tscn -- <seed> <seasons> [WxH]

const RULES: GDScript = preload("res://tools/rules.gd")
const SIM: GDScript = preload("res://tools/season_sim.gd")
const TABS: Array[String] = ["team", "market", "league", "school", "home"]
var _m: Main
var _bad: int = 0
var _night: Array[int] = []          ## milliseconds
var _page: int = 0
var _rows: Array[Dictionary] = []


func _ready() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	seed(int(a[0]))
	get_tree().root.min_size = Vector2i.ZERO
	if DisplayServer.get_name() == "headless":
		var z: PackedStringArray = (a[2] if a.size() > 2 else "720x1280").split("x")
		get_window().size = Vector2i(int(z[0]), int(z[1]))
	App.sound = false
	App.tunes = false
	App.wipe()
	Clock.at = 20000 * Clock.DAY - Clock.EAST + 8 * 3600
	App.game = Game.start("مدرسه‌ی ماندگار", 3, 2, int(a[0]))
	Clock.begin(App.game)
	await _open()
	for day: int in int(a[1]) * Game.DAYS:
		await _day(day)
		if day % Game.DAYS == Game.DAYS - 1:
			await _measure()
	_judge()
	get_tree().quit(1 if _bad else 0)


func _open() -> void:
	_m = load("res://src/ui/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(_m)
	for k: int in 3:
		await get_tree().process_frame


func _day(day: int) -> void:
	var g: Game = App.game
	SIM.play(g)
	for t: String in TABS:
		var t0: int = Time.get_ticks_msec()
		_m.go(t)
		await get_tree().process_frame
		_page = maxi(_page, Time.get_ticks_msec() - t0)
	var x: Dictionary = g.s["glads"].pick_random() if not g.s["glads"].is_empty() else {}
	if not x.is_empty():
		TeamPage.open(_m, x)
		await get_tree().process_frame
		_m.close_all()
	Clock.at = int(g.s["real"]) * Clock.DAY - Clock.EAST + 23 * 3600 + 1800          # too late for every hour
	if Clock.phase(g) == "free":
		Field.play_pair(g, g.my_pair())
	await _settle()
	if Clock.phase(g) != "done":
		_fault("day %d: the fight was not fought (%s)" % [day, Clock.phase(g)])
	Clock.at += 3 * 3600                 # after midnight
	if day % 17 == 16:
		Clock.at += 3 * Clock.DAY        # a few days without the game
	var t1: int = Time.get_ticks_msec()
	DayFlow.beat(_m)
	while _m.has_meta("night"):
		await get_tree().process_frame
	_night.append(Time.get_ticks_msec() - t1)
	await _settle()
	if int(g.s["real"]) != Clock.today():
		_fault("day %d: the calendar stands still" % day)
	for w: String in RULES.broken(g):
		if w != "rival with less than five people":
			_fault("day %d: %s" % [day, w])
	if day % 5 == 4:
		await _again()


## Closes one message after another, as many as come.
func _settle() -> void:
	for k: int in 60:
		DayFlow.beat(_m)
		await get_tree().create_timer(0.02).timeout
		if _m._pops.is_empty():
			if k > 2:
				return
		elif not _m._pops.back().get_meta("locked"):
			_m.close()
	_fault("the messages never end")


## Shut and opened: the same school down to the last number.
func _again() -> void:
	App.save()
	var before: String = JSON.stringify(App.game.to_save())
	_m.free()
	App.game = null
	if not App.load_save():
		_fault("the save cannot be read")
		return
	if JSON.stringify(App.game.to_save()) != before:
		_fault("the save came back changed")
	await _open()


func _measure() -> void:
	await get_tree().create_timer(1.2).timeout
	App.save()
	_night.sort()
	var r: Dictionary = {
		"season": int(App.game.s["season"]) - 1, "league": App.game.s["league"], "coins": App.game.s["coins"], "people": App.game.s["glads"].size(),
		"night_ms": _night[_night.size() / 2], "night_max": _night.back(), "page_max": _page, "nodes": get_tree().get_node_count(),
		"orphans": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), "objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"mb": OS.get_static_memory_usage() / 1000000, "save_kb": FileAccess.get_file_as_bytes(App.SAVE).size() / 1000, "parcel_kb": Backup.pack({"game": App.game.to_save()}).size() / 1000,
	}
	_rows.append(r)
	print(JSON.stringify(r))
	_night.clear()
	_page = 0


## The first season is still filling up; from then on nothing may keep growing. (The nights do a little: five against five in the
## first league take three times as long as the short fights of the last one.)
func _judge() -> void:
	if _rows.size() < 4:
		return
	var a: Dictionary = _rows[_rows.size() / 2 - 1]
	var b: Dictionary = _rows.back()
	for q: Array in [["nodes", 1.5], ["objects", 1.4], ["mb", 1.5], ["save_kb", 1.6], ["night_ms", 3.5]]:
		if float(b[q[0]]) > float(a[q[0]]) * float(q[1]) + 20.0:
			_fault("%s grows: %s in season %s, %s in season %s" % [q[0], a[q[0]], a["season"], b[q[0]], b["season"]])
	if int(b["orphans"]) > int(a["orphans"]) + 5:
		_fault("orphans grow: %s, %s" % [a["orphans"], b["orphans"]])
	print("FAULTS ", _bad)


func _fault(t: String) -> void:
	_bad += 1
	print("BAD ", t)
