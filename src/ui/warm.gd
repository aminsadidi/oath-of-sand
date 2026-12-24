class_name Warm
extends Node
## Reads pictures and models in the background while the player looks at the first page, so that no page
## and no fight has to wait for the disk. Also lets the phone rest when no finger is on it.

const QUIET: float = 8.0         ## seconds without a finger before the menus run at half speed

var _todo: PackedStringArray = []
var _kept: Dictionary = {}       ## path -> resource; held so that it is not read twice
var _now: String = ""
var _still: float = 0.0


## What this school will need soon: icons, its own people, today's rival, then the arena.
func school(g: Game) -> void:
	for id: String in ResourceLoader.list_directory("res://assets/ui/icons"):
		_want("res://assets/ui/icons/" + id)
	for x: Dictionary in g.s["glads"]:
		_want(UI.face(x))
	for o: Dictionary in g.s["market"]:
		_want(UI.face(o["g"]))
	for i: int in range(1, 6):
		_want("res://assets/art/places/arena_%d.webp" % i)
	for id: String in ["man", "lean", "brute", "woman", "gear"]:
		_want("res://assets/arena/%s.glb" % id)
	_want("res://assets/arena/crowd.webp")


## Nothing left to read.
func done() -> bool:
	return _todo.is_empty() and _now == ""


func _want(path: String) -> void:
	if path != "" and not _kept.has(path) and not path in _todo and ResourceLoader.exists(path):
		_todo.append(path)


func _process(delta: float) -> void:
	_still += delta
	Engine.max_fps = 30 if _still > QUIET and not get_tree().get_first_node_in_group("fight") else 60
	if _now == "":
		if _todo.is_empty():
			return
		_now = _todo[0]
		_todo.remove_at(0)
		if ResourceLoader.load_threaded_request(_now) != OK:
			_now = ""
		return
	if ResourceLoader.load_threaded_get_status(_now) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_kept[_now] = ResourceLoader.load_threaded_get(_now)
		_now = ""


func _input(_e: InputEvent) -> void:
	_still = 0.0
