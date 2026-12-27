class_name Backup
extends RefCounted
## A school in one file that can leave the phone and come back on another one.
## Coming back must not be a way to undo a lost fight or to spend the same diamonds twice; what a phone still
## remembers of a school (`seen`: seed -> day, gems, last return) is enough to see to that without a server.

const HEAD: String = "SAND"
const FORM: int = 1
const WORD: String = "arena sand keeps every footstep"      ## no secret, it only tells a whole file from a torn or altered one
const MOST: int = 32000000                                  ## bytes a school may unfold to
const REST: int = 7                                         ## days between two returns to an older day
const START: int = 37                                       ## head, form and seal


static func pack(d: Dictionary) -> PackedByteArray:
	var body: PackedByteArray = var_to_bytes(d).compress(FileAccess.COMPRESSION_GZIP)
	var b: PackedByteArray = HEAD.to_ascii_buffer()
	b.append(FORM)
	b.append_array(_seal(body))
	b.append_array(body)
	return b


## {} if it is not a whole backup of this game.
static func unpack(b: PackedByteArray) -> Dictionary:
	if b.size() <= START or b.slice(0, 4).get_string_from_ascii() != HEAD or b[4] != FORM:
		return {}
	var body: PackedByteArray = b.slice(START)
	if b.slice(5, START) != _seal(body):
		return {}
	var raw: PackedByteArray = body.decompress_dynamic(MOST, FileAccess.COMPRESSION_GZIP)
	if raw.is_empty():
		return {}
	return whole(bytes_to_var(raw))


## The save itself, or {} if something is missing in it.
static func whole(d: Variant) -> Dictionary:
	if not (d is Dictionary) or not (d.get("game") is Dictionary) or not d["game"].has_all(["rng", "v", "glads", "teams"]):
		return {}
	return d


## Why this school may not come in now; "" = it may. mine: the game on this phone, or null.
static func refuse(s: Dictionary, mine: Game, seen: Dictionary) -> String:
	if int(s["v"]) > Game.FORM:
		return "این پشتیبان از نسخه‌ی تازه‌تر بازی است. اول بازی را به‌روز کن."
	if mine and _id(mine.s) == _id(s) and int(s["day"]) <= int(mine.s["day"]):
		return "همین مدرسه روی این گوشی جلوتر است (روز %d). پشتیبان مال روز %d است." % [mine.s["day"], s["day"]]
	var known: Dictionary = seen.get(_id(s), {})
	if known.has("back") and _older(s, known):
		var wait: int = int(known["back"]) + REST - Clock.today()
		if wait > 0 and wait <= REST:
			return "تازه از پشتیبان این مدرسه استفاده کرده‌ای. %d روز دیگر دوباره می‌شود." % wait
	return ""


## Before a school leaves this phone: what it had.
static func note(seen: Dictionary, s: Dictionary) -> void:
	var k: Dictionary = seen.get(_id(s), {})
	k["day"] = int(s["day"])
	k["gems"] = int(s["gems"])
	seen[_id(s)] = k


## The school comes in: never with more diamonds than it had when this phone last saw it.
static func enter(s: Dictionary, seen: Dictionary) -> void:
	var k: Dictionary = seen.get(_id(s), {})
	if _older(s, k):
		s["gems"] = mini(int(s["gems"]), int(k["gems"]))
		k["back"] = Clock.today()


static func _older(s: Dictionary, known: Dictionary) -> bool:
	return known.has("day") and int(s["day"]) <= int(known["day"])


static func _id(s: Dictionary) -> int:
	return int(s.get("seed", 0))


static func _seal(body: PackedByteArray) -> PackedByteArray:
	var h: HashingContext = HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(WORD.to_utf8_buffer())
	h.update(body)
	return h.finish()
