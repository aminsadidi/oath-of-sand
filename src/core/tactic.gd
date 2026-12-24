class_name Tactic
extends RefCounted
## Five team tactics in a ring: each one beats the next, loses to the one before it and is even with the other two.
## Every school has its habits; what it did in its last fights is known, what it does today is not.

const RING: Array[String] = ["rush", "wear", "wall", "counter", "around"]
## What the better tactic of a pair gains, both ways: it hits harder, the worse one softer. Measured with tools/tactic_sim.gd so that all five are worth the same.
const EDGE: Dictionary = {"rush": 1.064, "wear": 1.02, "wall": 1.045, "counter": 1.035, "around": 1.032}
const LEVELS: Array[int] = [0, 3, 8, 16, 28, 45]      ## fights fought with a tactic -> how well the school knows it
const KEEP: int = 5
const ALL: Dictionary = {
	"rush": {"name": "یورش", "pro": ["ضربه ۸٪ سنگین‌تر", "خیلی تند می‌رسند"], "con": ["زود نفس کم می‌آورند", "دفاع کمتر"],
		"why": "پیش از آن‌که خسته‌شان کنند، کار تمام است", "dmg": 1.08, "speed": 1.3, "cost": 1.14, "block": -3.0},
	"wear": {"name": "فرسایش", "pro": ["نفس‌شان دیر تمام می‌شود", "هر ضربه نفس حریف را می‌گیرد"], "con": ["ضربه ۴٪ سبک‌تر"],
		"why": "سپر سنگین زود خسته می‌شود", "dmg": 0.96, "cost": 0.8, "drain": 3.0},
	"wall": {"name": "دیوار سپر", "pro": ["خیلی بهتر دفاع می‌کنند"], "con": ["کند راه می‌روند", "ضربه ۴٪ سبک‌تر"],
		"why": "دیوار حمله نمی‌کند، پس چیزی نیست که جوابش را بدهند", "dmg": 0.96, "speed": 0.75, "block": 3.5},
	"counter": {"name": "ضدحمله", "pro": ["بعد از هر دفاع، شاید درجا جواب بدهند"], "con": ["ضربه‌ی خودشان ۴٪ سبک‌تر"],
		"why": "هر که دور می‌زند پهلویش باز است", "dmg": 0.96, "reply": 18},
	"around": {"name": "محاصره", "pro": ["از پهلو ضربه‌ی سنگین می‌زنند", "بیشتر جاخالی می‌دهند"], "con": ["دفاع کمتر"],
		"why": "کسی که می‌دود، پشتش خالی می‌ماند", "back": 1.12, "dodge": 4.0, "block": -3.0},
}


static func name(id: String) -> String:
	return ALL[id]["name"] if ALL.has(id) else "بی‌نقشه"


static func icon(id: String) -> String:
	return "t_" + id if ALL.has(id) else "fist"


static func beats(id: String) -> String:
	return RING[(RING.find(id) + 1) % RING.size()]


static func beaten_by(id: String) -> String:
	return RING[(RING.find(id) + RING.size() - 1) % RING.size()]


## 1: a answers b, -1: b answers a, 0: even.
static func versus(a: String, b: String) -> int:
	if not ALL.has(a) or not ALL.has(b):
		return 0
	return 1 if beats(a) == b else -1 if beats(b) == a else 0


# ------------------------------------------------------------------ how well one's own school knows them

static func adopt(g: Game) -> void:
	if not g.s.has("tac"):
		g.s["tac"] = "rush"
		g.s["tac_xp"] = {}
		g.s["tacs"] = {}
		g.s["plans"] = [{}, {}, {}]


static func level(g: Game, id: String) -> int:
	var n: int = 0
	for i: int in range(1, LEVELS.size()):
		n += 1 if int(g.s["tac_xp"].get(id, 0)) >= LEVELS[i] else 0
	return n


## Fights left to the next level, 0 = there is none.
static func left(g: Game, id: String) -> int:
	var lv: int = level(g, id)
	return 0 if lv + 1 >= LEVELS.size() else LEVELS[lv + 1] - int(g.s["tac_xp"].get(id, 0))


## Returns a sentence when the school got better at it.
static func drill(g: Game, id: String) -> String:
	if not ALL.has(id):
		return ""
	var was: int = level(g, id)
	g.s["tac_xp"][id] = int(g.s["tac_xp"].get(id, 0)) + 1
	return "بچه‌ها «%s» را بهتر یاد گرفتند: مهارت %d از ۵." % [name(id), level(g, id)] if level(g, id) > was else ""


# ------------------------------------------------------------------ the others

static func _habit(g: Game, id: int, r: Pcg32) -> String:
	var k: int = r.range_int(1, 100)
	var a: int = (id * 7 + int(g.s.get("seed", 1)) % 11) % RING.size()
	if k <= 48:
		return RING[a]
	if k <= 76:
		return RING[(a + 2 + id % 2) % RING.size()]
	return RING[r.range_int(0, RING.size() - 1)]


## The last fights of a school, the newest first: [[tactic, won], ...]. Schools nobody has watched yet get a past that fits their habits.
static func past(g: Game, id: int) -> Array:
	var l: Array = (g.s["tacs"].get(str(id), []) as Array).duplicate()
	if id == Game.ME:
		return l
	var r: Pcg32 = Pcg32.new(int(g.s.get("seed", 1)) * 17 + id * 101 + int(g.s["season"]) * 13, 71)
	var made: Array = []
	for i: int in KEEP:
		made.append([_habit(g, id, r), r.range_int(0, 1) == 1])
	return (l + made).slice(0, KEEP)


static func remember(g: Game, id: int, tac: String, won: bool) -> void:
	if not ALL.has(tac):
		return
	var l: Array = g.s["tacs"].get(str(id), [])
	l.push_front([tac, won])
	g.s["tacs"][str(id)] = l.slice(0, KEEP)


## Schools that are no longer around are forgotten.
static func forget(g: Game) -> void:
	var here: Dictionary = {str(Game.ME): true}
	for t: Dictionary in g.s["teams"]:
		here[str(t["id"])] = true
	for k: String in g.s["tacs"].keys():
		if not here.has(k):
			g.s["tacs"].erase(k)


## The tactic used most in a past, "" when there is none.
static func usual(l: Array) -> String:
	var n: Dictionary = {}
	var best: String = ""
	for x: Array in l:
		n[x[0]] = int(n.get(x[0], 0)) + 1
		if best == "" or int(n[x[0]]) > int(n[best]):
			best = x[0]
	return best


## What a school does today. The clever ones have watched the player too, and nobody likes to repeat what just failed.
static func choose(g: Game, id: int, wit: int, against_me: bool) -> String:
	var r: Pcg32 = Bots._dice(g, id, 9)
	if against_me:
		var mine: Array = past(g, Game.ME).slice(0, 3)
		if mine.size() == 3 and r.range_int(1, 100) <= wit / 2:
			return beaten_by(usual(mine))
	var t: String = _habit(g, id, r)
	var last: Array = past(g, id)
	if t == last[0][0] and not last[0][1] and r.range_int(1, 100) <= 25 + wit / 2:
		t = _habit(g, id, r)
	return t


static func skill(g: Game, id: int, lg: int, tac: String) -> int:
	return clampi((Game.LAST - lg) / 2 + int(usual(past(g, id)) == tac), 0, 5)
