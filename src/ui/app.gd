extends Node
## Owns the running game: save file, sound, current state.

const SAVE: String = "user://save.dat"

var game: Game
var sound: bool = true
var _pool: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}


func _ready() -> void:
	for i: int in 8:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)


func sfx(id: String, db: float = -6.0, pitch: float = 1.0) -> void:
	if not sound:
		return
	if not _cache.has(id):
		_cache[id] = load("res://assets/audio/sfx/%s.ogg" % id)
	var p: AudioStreamPlayer = _pool.pop_front()
	_pool.append(p)
	p.stream = _cache[id]
	p.volume_db = db
	p.pitch_scale = pitch
	p.play()


func has_save() -> bool:
	return FileAccess.file_exists(SAVE)


## Written to a second file first, so a phone dying in the middle never eats the save.
func save() -> void:
	if not game:
		return
	var f: FileAccess = FileAccess.open(SAVE + ".new", FileAccess.WRITE)
	if not f:
		return
	f.store_var({"game": game.to_save(), "sound": sound})
	f.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE + ".new"), ProjectSettings.globalize_path(SAVE))


func load_save() -> bool:
	if not has_save():
		return false
	var f: FileAccess = FileAccess.open(SAVE, FileAccess.READ)
	var d: Variant = f.get_var() if f and f.get_length() > 8 else null
	if not (d is Dictionary) or not (d as Dictionary).has("game"):
		return false
	game = Game.from_save(d["game"])
	sound = d.get("sound", true)
	return true


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		save()
