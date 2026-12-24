class_name Road
extends RefCounted
## The road of honour (the pass): a month of 30 days, 20 steps, one free prize a step and one more for owners of the golden road.
## Whatever was reached but not collected is handed over when the month ends, so nothing is ever lost.
## No weapons on it: those have to be earned. The coach's reviews come from here (three free ones a month) or from a pack.

const DAYS: int = 30
const STEP: int = 30
const FIGHT: int = 10
const WIN: int = 8
const MISSION: int = 12
const BOUT: int = 6
const LATE: int = 10
const DRINK: int = 40                 ## energy in a vial
## [kind, amount]; coins grow with the league.
const FREE: Array = [["coins", 40], ["vial", 1], ["coins", 50], ["scroll", 1], ["gems", 4], ["coins", 60], ["vial", 1], ["coins", 60], ["gems", 4], ["scroll", 1],
	["coins", 70], ["vial", 1], ["coins", 70], ["gems", 5], ["coins", 80], ["scroll", 1], ["vial", 1], ["coins", 90], ["gems", 6], ["coins", 140]]
const GOLD: Array = [["scroll", 3], ["gems", 8], ["vial", 2], ["coins", 90], ["scroll", 2], ["gems", 10], ["vial", 2], ["coins", 110], ["scroll", 2], ["gems", 14],
	["vial", 2], ["coins", 130], ["scroll", 3], ["gems", 14], ["vial", 3], ["coins", 160], ["scroll", 3], ["gems", 18], ["vial", 3], ["gems", 40]]


static func adopt(g: Game) -> void:
	if not g.s.has("road"):
		g.s["bag"] = {"scroll": 0, "vial": 1}
		_fresh(g)


static func _fresh(g: Game) -> void:
	var on: bool = bool(g.s.get("road", {}).get("next", false))
	g.s["road"] = {"from": int(g.s["day"]), "pts": 0, "gold": on, "got": [[], []]}


## Opens the golden lane. Whoever buys it in the last days of a month gets the next month as well.
static func gild(g: Game) -> void:
	g.s["road"]["gold"] = true
	g.s["road"]["next"] = left(g) <= LATE


static func left(g: Game) -> int:
	return maxi(0, int(g.s["road"]["from"]) + DAYS - int(g.s["day"]))


static func at(g: Game) -> int:
	return mini(FREE.size(), int(g.s["road"]["pts"]) / STEP)


static func walk(g: Game, pts: int) -> void:
	g.s["road"]["pts"] = int(g.s["road"]["pts"]) + pts


static func can(g: Game, lane: int, i: int) -> bool:
	return i >= 0 and i < at(g) and (lane == 0 or bool(g.s["road"]["gold"])) and not (i in g.s["road"]["got"][lane])


static func waiting(g: Game) -> int:
	var n: int = 0
	for lane: int in 2:
		for i: int in at(g):
			n += int(can(g, lane, i))
	return n


static func amount(g: Game, prize: Array) -> int:
	return g.money(int(prize[1])) if prize[0] == "coins" else int(prize[1])


## Hands over one prize: [kind, amount], [] = not yet.
static func take(g: Game, lane: int, i: int) -> Array:
	if not can(g, lane, i):
		return []
	var p: Array = (GOLD if lane == 1 else FREE)[i]
	var n: int = amount(g, p)
	g.s["road"]["got"][lane].append(i)
	give(g, p[0], n)
	return [p[0], n]


static func give(g: Game, kind: String, n: int) -> void:
	match kind:
		"coins":
			Books.note(g, "other")
			g.s["coins"] = int(g.s["coins"]) + n
			Books.note(g, "gift")
		"gems":
			g.s["gems"] = int(g.s["gems"]) + n
		_:
			g.s["bag"][kind] = int(g.s["bag"].get(kind, 0)) + n


## Every morning. A finished month pays what is still lying there and a new one begins.
static func morning(g: Game) -> void:
	if left(g) > 0:
		return
	var n: int = 0
	for lane: int in 2:
		for i: int in at(g):
			n += int(not take(g, lane, i).is_empty())
	_fresh(g)
	g.log_day("laurel", "ماه تازه‌ی «راه افتخار» شروع شد." + (" %d جایزه‌ی مانده را برایت برداشتیم." % n if n > 0 else ""))


# ------------------------------------------------------------------ the vial

static func drink(g: Game, x: Dictionary) -> String:
	if int(g.s["bag"]["vial"]) <= 0:
		return "شیشه‌ی نیرو نداری. در راه افتخار پیدا می‌شود."
	if int(x.get("drank", 0)) == int(g.s["day"]):
		return "امروز یکی خورده. فردا دوباره."
	if int(x["energy"]) >= 95:
		return "سرحال است؛ لازم ندارد."
	g.s["bag"]["vial"] = int(g.s["bag"]["vial"]) - 1
	x["drank"] = int(g.s["day"])
	g.change(x, "energy", DRINK)
	return ""
