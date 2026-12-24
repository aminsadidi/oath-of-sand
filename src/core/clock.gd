class_name Clock
extends RefCounted
## The real clock. One real day (Tehran, +3:30) is one day of the game with exactly one official fight at a fixed hour.
## Owner here at that hour: he leads the fight live. Not here: the men fight alone, with the orders he left.
## The engine knows nothing about it. `skew` is where the time of the server goes once there is one; until then the phone is believed.

const EAST: int = 12600
const GATE: int = 180                ## seconds the gate waits for the owner
const DAY: int = 86400

static var at: int = 0               ## a made-up time for tests and pictures
static var skew: int = 0


static func now() -> int:
	return at if at > 0 else int(Time.get_unix_time_from_system()) + skew


static func today() -> int:
	return (now() + EAST) / DAY


## On entering: a new school (or a save from before the clock) starts today and may fight its first fight whenever it is ready.
## True if the date had to be put right.
static func begin(g: Game) -> bool:
	if not g.s.has("real") or int(g.s["real"]) > today() + 1:      # the second: the phone's date was wrong and is right again
		g.s["real"] = today()
		g.s["free_day"] = int(g.s["day"])
		return true
	return false


## How many nights have to be made up for. A school left for more than a season slept meanwhile.
static func behind(g: Game) -> int:
	var n: int = today() - int(g.s.get("real", today()))
	if n > Game.DAYS:
		g.s["real"] = today() - Game.DAYS
		n = Game.DAYS
	return maxi(0, n)


static func is_free(g: Game) -> bool:
	return int(g.s.get("free_day", 0)) == int(g.s["day"])


## Seconds until this fight; negative once it has begun.
static func left(g: Game, pair: Array) -> int:
	return int(g.s.get("real", today())) * DAY - EAST + g.hour_of(pair) * 3600 - now()


## Seconds until the next day.
static func night(g: Game) -> int:
	return maxi(0, (int(g.s.get("real", today())) + 1) * DAY - EAST - now())


## Of the own fight: done, free (whenever he likes), wait, open (now!) or missed.
static func phase(g: Game) -> String:
	var pair: Array = g.my_pair()
	if pair.is_empty() or g.is_played(pair):
		return "done"
	if is_free(g):
		return "free"
	var t: int = left(g, pair)
	return "wait" if t > 0 else "open" if t > -GATE else "missed"


static func text(sec: int) -> String:
	sec = maxi(0, sec)
	return "%02d:%02d:%02d" % [sec / 3600, sec / 60 % 60, sec % 60]
