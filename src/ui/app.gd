extends Node
## Owns the running game: save file, sound, current state.

const SAVE: String = "user://save.dat"

var game: Game
var sound: bool = true
var tunes: bool = true
var bell: int = Device.UNASKED       ## the reminder before a fight
var _tune: AudioStreamPlayer
var _tune_id: String = ""
var _crowd: AudioStreamPlayer
var _pool: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}
var _soon: Timer
var _first: int = 0                  ## when the first touch that is not saved yet came
var warm: Warm
var pay: Pay
var device: Device
var _away: bool = false              ## in the back


func _ready() -> void:
	get_tree().node_added.connect(UI.loosen)
	for i: int in 12:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	warm = Warm.new()
	add_child(warm)
	pay = Pay.new()
	add_child(pay)
	device = Device.new()
	add_child(device)


## A finger may be quicker than the screen: what it opens before the first picture after the return would be made without
## the graphics card, and the engine falls. So nothing is touched until the game draws again.
func _process(_delta: float) -> void:
	if not _away and get_tree().root.is_input_disabled():
		get_tree().root.set_disable_input(false)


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


## After a touch the game is written down, but only once the finger rests: a phone that dies keeps the line-up just made.
func mark() -> void:
	if not _soon:
		_soon = Timer.new()
		_soon.one_shot = true
		_soon.wait_time = 0.8
		_soon.timeout.connect(save)
		add_child(_soon)
	if game and (_soon.is_stopped() or Time.get_ticks_msec() - _first < 2000):      # quick fingers do not put it off for ever
		if _soon.is_stopped():
			_first = Time.get_ticks_msec()
		_soon.start()


## Out of the game. On a phone it only steps aside, as phones expect: closing the engine by hand can end in
## "the app has stopped" on older Androids, and this way it is back at once.
func leave() -> void:
	save()
	if Engine.has_singleton("AndroidRuntime"):
		var a: Object = Engine.get_singleton("AndroidRuntime").getActivity()
		if a and a.moveTaskToBack(true):
			return
	get_tree().quit()


func has_save() -> bool:
	return FileAccess.file_exists(SAVE) or FileAccess.file_exists(SAVE + ".old")


## Written to a second file first, so a phone dying in the middle never eats the save. The last good one stays as well.
func save() -> bool:
	if not game:
		return false
	var f: FileAccess = FileAccess.open(SAVE + ".new", FileAccess.WRITE)
	if not f:
		return false
	var ok: bool = f.store_var({"game": game.to_save(), "sound": sound, "tunes": tunes, "bell": bell})
	f.close()
	if not ok:                               # the phone is full: keep what is there
		return false
	var at: Callable = func(end: String) -> String: return ProjectSettings.globalize_path(SAVE + end)
	if FileAccess.file_exists(SAVE):
		DirAccess.rename_absolute(at.call(""), at.call(".old"))
	return DirAccess.rename_absolute(at.call(".new"), at.call("")) == OK


func load_save() -> bool:
	for end: String in ["", ".old"]:
		var d: Dictionary = _read(SAVE + end)
		if not d.is_empty():
			game = Game.from_save(d["game"])
			sound = d.get("sound", true)
			tunes = d.get("tunes", true)
			bell = d.get("bell", Device.UNASKED)
			return true
	return false


func wipe() -> void:
	for end: String in ["", ".old", ".new"]:
		if FileAccess.file_exists(SAVE + end):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + end))


func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if not f or f.get_length() < 9 or f.get_32() + 4 > f.get_length():       # cut short
		return {}
	f.seek(0)
	return Backup.whole(f.get_var())


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		save()
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_away = true
		get_tree().root.set_disable_input(true)
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_away = false
	if device and game and what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_RESUMED]:
		device.here(what == NOTIFICATION_APPLICATION_RESUMED)
