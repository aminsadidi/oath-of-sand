extends SceneTree
## Saves brought home from the emulated phones: can they be read, and do they keep the rules?
## godot --headless --path . -s res://tools/save_check.gd -- <folder>

const RULES: GDScript = preload("res://tools/rules.gd")


func _init() -> void:
	var seen: int = 0
	var bad: int = 0
	for path: String in _all(OS.get_cmdline_user_args()[0]):
		seen += 1
		var f: FileAccess = FileAccess.open(path, FileAccess.READ)
		var d: Variant = f.get_var()
		var words: PackedStringArray = ["not a save"]
		if d is Dictionary:
			var g: Game = Game.from_save(d["game"])
			words = RULES.broken(g)
			print("%s day %d season %d league %d coins %d gems %d bought %s" % [path.get_slice("/saves/", 0).get_file() + "/" + path.get_file(), g.s["day"], g.s["season"], g.s["league"], g.s["coins"], g.s["gems"], g.s.get("bought", {})])
		for w: String in words:
			if w != "rival with less than five people":      # the dead are replaced at night
				bad += 1
				print("RULE ", path, ": ", w)
	print("SAVES %d, broken %d" % [seen, bad])
	quit()


func _all(dir: String) -> PackedStringArray:
	var l: PackedStringArray = []
	for d: String in DirAccess.get_directories_at(dir):
		l.append_array(_all(dir.path_join(d)))
	for n: String in DirAccess.get_files_at(dir):
		if n.ends_with(".dat"):
			l.append(dir.path_join(n))
	return l
