class_name Device
extends Node
## What the phone does for the game: reminds of a fight, passes a file to other apps, keeps a school outside the game.
## The Java side is tools/android/Phone.java; the window that picks a file comes from the engine.

enum {UNASKED, ON, OFF}
const SEEN: String = "user://seen.dat"        ## what this phone remembers of schools that left, see Backup

var bridge: Object                            ## the Java class; tests put their own in
var picker: bool = DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE)      ## the system has a window that picks files


func _ready() -> void:
	if not bridge and Engine.has_singleton("AndroidRuntime"):
		bridge = JavaClassWrapper.wrap("ir.oathofsand.Phone")


# ------------------------------------------------------------------ the bell

## The player came or went. The bells hang all the time; while he is here they stay silent.
func here(is_here: bool) -> void:
	if bridge:
		bridge.here(_activity(), is_here)
		ring()


## Hangs up the bells of the next days, or takes them all down.
func ring() -> void:
	if bridge:
		bridge.bells(_activity(), JSON.stringify(Bell.plan(App.game) if App.bell == ON and App.game else []))


func set_bell(on: bool) -> void:
	App.bell = ON if on else OFF
	App.save()
	ring()
	if on and bridge:
		bridge.ask(_activity())


## Switched on, but the phone does not let the game ring.
func muted() -> bool:
	return App.bell == ON and bridge != null and not bridge.may(_activity())


## Once, when there is an hour to wait for.
func wants_to_ask() -> bool:
	return bridge != null and App.bell == UNASKED and Clock.phase(App.game) == "wait"


# ------------------------------------------------------------------ files

## done(path) with "" if the player changed his mind.
func pick(title: String, save_as: String, done: Callable) -> void:
	var mode: DisplayServer.FileDialogMode = DisplayServer.FILE_DIALOG_MODE_OPEN_FILE if save_as == "" else DisplayServer.FILE_DIALOG_MODE_SAVE_FILE
	DisplayServer.file_dialog_show(title, "", save_as, false, mode, PackedStringArray(), func(ok: bool, l: PackedStringArray, _i: int) -> void:
		done.call_deferred(l[0] if ok and not l.is_empty() else ""))


## Hands a file of the game to the app the player chooses.
func send(path: String, kind: String, head: String, text: String = "") -> bool:
	return bridge != null and bridge.send(_activity(), ProjectSettings.globalize_path(path), kind, head, text)


# ------------------------------------------------------------------ a school outside the game

func backup_name() -> String:
	return "oath-of-sand-day-%d.sand" % App.game.s["day"]


func write_backup(path: String) -> bool:
	App.save()
	return put(path, Backup.pack({"game": App.game.to_save(), "at": Clock.now()}))


## "" = the school of the file is the one on this phone now.
func read_backup(path: String) -> String:
	var b: PackedByteArray = PackedByteArray()
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f and f.get_length() < Backup.MOST:
		b = f.get_buffer(f.get_length())
	var d: Dictionary = Backup.unpack(b)
	if d.is_empty():
		return "این فایل، پشتیبان سالم سوگند شن نیست."
	var seen: Dictionary = _seen()
	var why: String = Backup.refuse(d["game"], App.game, seen)
	if why != "":
		return why
	if App.game:
		Backup.note(seen, App.game.s)
	Backup.enter(d["game"], seen)
	var old: Game = App.game
	App.game = Game.from_save(d["game"])
	if not App.save():
		App.game = old
		return "حافظه‌ی گوشی پر است. کمی جا باز کن و دوباره امتحان کن."
	put(SEEN, var_to_bytes(seen))
	App.game.s["backed"] = Clock.today()
	return ""


## The school is given up on this phone.
func remember() -> void:
	if App.game:
		var seen: Dictionary = _seen()
		Backup.note(seen, App.game.s)
		put(SEEN, var_to_bytes(seen))


func put(path: String, b: PackedByteArray) -> bool:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if not f:
		return false
	var ok: bool = f.store_buffer(b)
	f.close()
	return ok


func _seen() -> Dictionary:
	if not FileAccess.file_exists(SEEN):
		return {}
	var d: Variant = bytes_to_var(FileAccess.get_file_as_bytes(SEEN))
	return d if d is Dictionary else {}


func _activity() -> Object:
	return Engine.get_singleton("AndroidRuntime").getActivity() if Engine.has_singleton("AndroidRuntime") else null
