extends Node
## Owns the running game: save file, sound, current state.

const SAVE: String = "user://save.dat"

var game: Game
var sound: bool = true
var tunes: bool = true
var _tune: AudioStreamPlayer
var _tune_id: String = ""
var _crowd: AudioStreamPlayer
var _pool: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}


func _ready() -> void:
	for i: int in 12:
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


## One of several takes of the same sound, a little different every time.
func any(id: String, takes: int, db: float = -8.0) -> void:
	sfx("%s_%d" % [id, randi_range(1, takes)], db + randf_range(-1.5, 1.0), randf_range(0.9, 1.12))


## Changes the music with a soft crossing. "" = silence.
func music(id: String) -> void:
	if not tunes:
		id = ""
	if id == _tune_id:
		return
	_tune_id = id
	if _tune:
		var old: AudioStreamPlayer = _tune
		var t: Tween = create_tween()
		t.tween_property(old, "volume_db", -50.0, 0.9)
		t.tween_callback(old.queue_free)
		_tune = null
	if id == "":
		return
	var st: AudioStreamOggVorbis = load("res://assets/audio/music/%s.ogg" % id)
	st.loop = true
	_tune = AudioStreamPlayer.new()
	_tune.stream = st
	_tune.volume_db = -40.0
	add_child(_tune)
	_tune.play()
	create_tween().tween_property(_tune, "volume_db", -9.0 if id == "home" else -12.0, 1.2)


## The murmur of the stands: 0 = nobody, 1 = the whole arena on its feet.
func crowd(level: float) -> void:
	if level <= 0.0 or not sound:
		if _crowd:
			_crowd.queue_free()
			_crowd = null
		return
	if not _crowd:
		var st: AudioStreamOggVorbis = load("res://assets/audio/sfx/crowd.ogg")
		st.loop = true
		_crowd = AudioStreamPlayer.new()
		_crowd.stream = st
		_crowd.volume_db = -40.0
		add_child(_crowd)
		_crowd.play()
	_crowd.volume_db = lerpf(_crowd.volume_db, lerpf(-19.0, -5.0, clampf(level, 0.0, 1.0)), 0.06)


func buzz(ms: int) -> void:
	if sound:
		Input.vibrate_handheld(ms, 0.5)


func has_save() -> bool:
	return FileAccess.file_exists(SAVE)


## Written to a second file first, so a phone dying in the middle never eats the save.
func save() -> void:
	if not game:
		return
	var f: FileAccess = FileAccess.open(SAVE + ".new", FileAccess.WRITE)
	if not f:
		return
	f.store_var({"game": game.to_save(), "sound": sound, "tunes": tunes})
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
	tunes = d.get("tunes", true)
	return true


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		save()
