extends Node
## Owns the running game: save file, sound, current state.

const SAVE: String = "user://save.json"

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
