class_name Venue
extends RefCounted
## Where a fight takes place: the own arena, the one of the other school, or the central arena of the cup.
## The first team of a league pair is at home. Levels 1..5 are also the five looks of the 3D arena.

const NAMES: Array[String] = ["گودال خاکی", "میدان چوبی", "میدان آجری", "آمفی‌تئاتر سنگی", "آمفی‌تئاتر مرمری"]
const SEATS: Array[int] = [400, 1200, 4000, 12000, 35000]
const TICKETS: Array[int] = [45, 110, 190, 290, 420]     ## a full house, before the league counts
const COST: Array[int] = [400, 1300, 3600, 8500]
const NEED: Array[int] = [3, 5, 7, 9]                    ## school level for the next step


static func mine(g: Game) -> int:
	return 1 + int(g.s["build"]["arena"])


## The arena of another school: what its league can pay, a little better or worse, always the same.
static func of_team(g: Game, t: Dictionary) -> int:
	var b: Dictionary = Bots.find(g, int(t["id"]))
	var lg: int = int(b.get("lg", g.s["league"]))
	return clampi(6 - ceili(lg / 2.0) + [-1, 0, 0, 1][int(t["id"]) % 4], 1, 5)


## The cup moves to a greater arena with every round; only the way to the final goes up.
static func of_cup(g: Game, idx: int = 0) -> int:
	var up: int = mini(3, int(g.s["cup"]["round"])) if Cup.span(g, idx)[0] == 1 else 0
	return clampi(maxi(1, g.tier() - 1) + up, 1, 5)


## {"level", "name", "side": 1 at home / -1 away / 0 neutral (seen by the player), "team": who owns it or {}}
static func of(g: Game, pair: Array, day: int = 0) -> Dictionary:
	if g.is_cup(day):
		var lv: int = of_cup(g, pair[0] if not pair.is_empty() else 0)
		return {"level": lv, "name": "میدان مرکزی %s" % DB.c()["leagues"][int(g.s["league"]) - 1]["place"], "side": 0, "team": {}}
	if int(pair[0]) == 0:
		return {"level": mine(g), "name": NAMES[mine(g) - 1], "side": 1, "team": g.s["teams"][0]}
	var t: Dictionary = g.s["teams"][pair[0]]
	return {"level": of_team(g, t), "name": "میدان «%s»" % t["name"], "side": -1 if 0 in pair else 0, "team": t}


## How full the own arena gets, in percent.
static func fill(g: Game, pair: Array) -> int:
	var p: int = 34 + Renown.level(g) * 3 + (10 - g.rank_of(Game.ME)) * 2 + g.size_today() * 2
	var star: int = 0
	for id: int in g.sent():
		star = maxi(star, Renown.of(g.glad(id)))
	p += star * 2
	if pair.size() == 2 and Fate.is_rival(g, pair[1 - pair.find(0)]):
		p += 15
	if Fate.sky(g) == "rain":
		p -= 15
	return clampi(p, 20, 100)


static func people(g: Game, pair: Array) -> int:
	return SEATS[mine(g) - 1] * fill(g, pair) / 100


## Money at the gate of today's fight: all of it at home, a share in the cup, nothing on the road.
static func gate(g: Game, pair: Array) -> int:
	var v: Dictionary = of(g, pair)
	if v["side"] == 1:
		return g.money(TICKETS[mine(g) - 1]) * fill(g, pair) / 100
	return g.money(8 * int(v["level"])) if g.is_cup() else 0


## The home crowd is on the side of its school from the first moment.
static func roar(level: int) -> int:
	return 4 + level * 2


## The league number whose arena looks like this level.
static func look(level: int) -> int:
	return 2 * (6 - level)


static func home_days(g: Game) -> Array:
	var l: Array = []
	for d: int in range(int(g.s["sday"]), Game.DAYS + 1):
		if not g.is_cup(d):
			for p: Array in g.s["fixtures"][g.round_of(d)]:
				if int(p[0]) == 0:
					l.append(d)
	return l
