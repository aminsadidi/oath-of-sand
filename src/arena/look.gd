class_name Look
extends RefCounted
## Gladiator data -> what the 3D figure looks like. Follows the portrait, so picture and figure match.

static var _t: Dictionary = {}


static func of(g: Dictionary) -> Dictionary:
	if _t.is_empty():
		_t = JSON.parse_string(FileAccess.get_file_as_string("res://data/looks.json"))
	var l: Dictionary = (_t.get(g["face"], _t["roman_rookie"]) as Dictionary).duplicate()
	if int(g.get("age", 20)) >= 36 and l["hair_color"] != "white":
		l["hair_color"] = "grey"
	return l
