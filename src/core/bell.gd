class_name Bell
extends RefCounted
## When the phone should remind the owner of a fight. Only for the next days: who stays away longer is left in peace.

const EARLY: int = 1800              ## seconds before the fight
const LATE: int = 300                ## if half an hour is already gone
const AHEAD: int = 3                 ## days
const NOON: int = 12                 ## no fight is earlier


## [{at, fight, head, text}] in seconds of the world's clock; "%s" in the text is the number of minutes left when it rings.
static func plan(g: Game) -> Array[Dictionary]:
	var l: Array[Dictionary] = []
	if not g.s.has("real"):
		return l
	for n: int in AHEAD:
		var day: int = int(g.s["sday"]) + n
		if day > Game.DAYS:          # nobody knows yet who comes; the new season itself is news enough
			_add(l, g, n, NOON, "فصل تازه", "فصل تازه شروع شد و نبرد اولش همین امروز است.")
			break
		if n == 0 and Clock.phase(g) in ["done", "free"]:
			continue
		var pairs: Array = g.pairs_of(day)
		for i: int in pairs.size():
			if 0 in pairs[i]:
				var foe: Dictionary = g.party(pairs[i][1 - pairs[i].find(0)])
				_add(l, g, n, Game.hour(i, day), "جام حذفی" if g.is_cup(day) else "نبرد لیگ", "%s دقیقه تا نبرد با «" + str(foe["name"]) + "».")
	return l


static func _add(l: Array[Dictionary], g: Game, n: int, hour: int, head: String, text: String) -> void:
	var fight: int = (int(g.s["real"]) + n) * Clock.DAY - Clock.EAST + hour * 3600
	for before: int in [EARLY, LATE]:
		if fight - before > Clock.now() + 60:
			l.append({"at": fight - before, "fight": fight, "head": head, "text": text})
			return
