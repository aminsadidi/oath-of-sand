class_name DB
extends RefCounted
## Content tables (data/*.json). Whole numbers are turned back into ints.

static var _content: Dictionary = {}
static var _events: Array = []


static func c() -> Dictionary:
	if _content.is_empty():
		_content = _read("res://data/content.json")
	return _content


static func events() -> Array:
	if _events.is_empty():
		_events = _read("res://data/events.json")
	return _events


static func trait_def(id: String) -> Dictionary:
	return c()["traits"][id]


static func item_def(type: String) -> Dictionary:
	return c()["items"][type]


static func _read(path: String) -> Variant:
	return _ints(JSON.parse_string(FileAccess.get_file_as_string(path)))


static func _ints(v: Variant) -> Variant:
	if v is float and v == floorf(v):
		return int(v)
	if v is Array:
		return (v as Array).map(_ints)
	if v is Dictionary:
		var out: Dictionary = {}
		for k: Variant in v:
			out[k] = _ints(v[k])
		return out
	return v
