class_name Form
extends RefCounted
## Getting a man to his peak on the right day: nights of training build him up, one night of rest turns that into a
## peak that lasts for the next day only. x: fit 0..100, peak 0..PEAK percent, taper = rests by himself before a cup day.

const UP: int = 13
const NEED: int = 60                  ## less than this gives no peak
const COST: int = 45
const PEAK: int = 8


static func fit(x: Dictionary) -> int:
	return int(x.get("fit", 0))


static func peak(x: Dictionary) -> int:
	return int(x.get("peak", 0))


## What a night of rest would give tomorrow.
static func promise(x: Dictionary) -> int:
	return 0 if fit(x) < NEED else 4 + (fit(x) - NEED) * (PEAK - 4) / (100 - NEED)


static func night(x: Dictionary, trained: bool) -> void:
	x["peak"] = 0
	if trained:
		x["fit"] = mini(100, fit(x) + UP)
	elif x["injury"].is_empty() and promise(x) > 0:
		x["peak"] = promise(x)
		x["fit"] = fit(x) - COST
	else:
		x["fit"] = maxi(0, fit(x) - 6)


## The night before a cup day he rests when his owner wants him at his best there.
static func rests(g: Game, x: Dictionary) -> bool:
	var next: int = int(g.s["sday"]) + 1
	return bool(x.get("taper", false)) and next <= Game.DAYS and g.is_cup(next) and fit(x) >= NEED


## Days until the next cup fight, 0 = none this season.
static func to_cup(g: Game) -> int:
	for d: int in range(int(g.s["sday"]) + 1, Game.DAYS + 1):
		if g.is_cup(d):
			return d - int(g.s["sday"])
	return 0
