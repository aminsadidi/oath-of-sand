class_name Quest
extends RefCounted
## Missions. Three are open at a time; a claimed one is gone and the next takes its place.
## The first ones take minutes, later ones days and weeks. The prize never shrinks: it grows with the work, only slower.

const OPEN: int = 3
const KIND: int = 11              ## the first so many also count what was done before they appeared
const DEEDS: Array[String] = ["wins", "bout", "cheer", "cupw", "downs", "beasts", "crits"]

## what is counted, how much, coins, gems, text, page that helps, icon
const CHAIN: Array = [
	["buy", 1, 40, 0, "از فروشنده یک وسیله بخر", "market", "shop"],
	["wear", 1, 40, 0, "وسیله را تن یک گلادیاتور کن", "team", "shield"],
	["train", 1, 40, 0, "برای یک نفر تمرین بگذار", "team", "dummy"],
	["fights", 1, 60, 0, "به اولین نبردت برو", "home", "sword"],
	["built", 1, 70, 3, "یک ساختمان را ارتقا بده", "school", "hammer"],
	["gear", 3, 80, 0, "سه وسیله تن یک نفر کن", "team", "shield"],
	["wins", 1, 80, 3, "یک نبرد ببر", "home", "laurel"],
	["hire", 1, 90, 0, "یک گلادیاتور تازه بخر", "market", "team"],
	["real", 1, 100, 5, "یک سلاح واقعی دست یک نفر بده", "market", "sword"],
	["lv", 2, 100, 0, "مدرسه را به سطح ۲ برسان", "home", "star"],
	["bout", 2, 100, 0, "دو نبرد تمرینی برو", "home", "target"],
	["wins", 3, 110, 3, "۳ نبرد دیگر ببر", "home", "laurel"],
	["doctor", 1, 110, 0, "با یک پزشک قرارداد ببند", "school", "medicine"],
	["cheer", 30, 120, 0, "۳۰ بار مردم را به شور بیاور", "home", "shout"],
	["cupw", 2, 120, 3, "۲ نبرد جام را ببر", "home", "trophy"],
	["lv", 3, 130, 5, "مدرسه را به سطح ۳ برسان", "home", "star"],
	["bout", 5, 130, 0, "۵ نبرد تمرینی برو", "home", "target"],
	["downs", 20, 140, 0, "۲۰ حریف را زمین بزن", "home", "skull"],
	["arena", 2, 150, 5, "ورزشگاهت را به میدان چوبی برسان", "school", "league"],
	["gear", 6, 160, 3, "شش وسیله تن یک نفر کن", "team", "shield"],
	["wins", 6, 170, 5, "۶ نبرد ببر", "home", "laurel"],
	["beasts", 8, 180, 0, "۸ درنده را شکست بده", "home", "target"],
	["built", 6, 190, 0, "روی هم ۶ سطح ساختمان بساز", "school", "hammer"],
	["lv", 5, 200, 5, "مدرسه را به سطح ۵ برسان", "home", "star"],
	["crits", 45, 210, 0, "۴۵ ضربه‌ی مرگبار بزن", "home", "sword"],
	["up", 1, 230, 10, "به لیگ بالاتر برو", "league", "flag"],
	["cupw", 4, 240, 3, "۴ نبرد جام را ببر", "home", "trophy"],
	["bout", 10, 250, 0, "۱۰ نبرد تمرینی برو", "home", "target"],
	["wins", 9, 260, 5, "۹ نبرد ببر", "home", "laurel"],
]

## The endless ones: counted from the moment they are handed out. first need, more each round, coins
const ENDLESS: Array = [
	["wins", 10, 3, 260, "%d نبرد ببر", "home", "laurel"],
	["downs", 35, 10, 250, "%d حریف را زمین بزن", "home", "skull"],
	["bout", 12, 3, 250, "%d نبرد تمرینی برو", "home", "target"],
	["crits", 60, 15, 250, "%d ضربه‌ی مرگبار بزن", "home", "sword"],
	["clean", 6, 2, 280, "%d نبرد را بدون زمین‌خوردن ببر", "home", "shield"],
	["cheer", 140, 40, 250, "%d بار مردم را به شور بیاور", "home", "shout"],
	["beasts", 16, 5, 270, "%d درنده را شکست بده", "home", "target"],
	["cupw", 6, 2, 280, "%d نبرد جام را ببر", "home", "trophy"],
]
const ROUNDS: int = 6             ## after so many rounds the need stops growing


static func begin(g: Game) -> void:
	g.s["quest"] = {"next": 0, "claimed": 0, "on": []}
	_fill(g)


## A school from before there were missions: what it has long done is not paid again.
static func adopt(g: Game) -> void:
	g.s["quest"] = {"next": 0, "claimed": 1, "on": []}
	while int(g.s["quest"]["next"]) < CHAIN.size() and (int(g.s["quest"]["next"]) < KIND or count(g, CHAIN[g.s["quest"]["next"]][0]) >= int(CHAIN[g.s["quest"]["next"]][1])):
		g.s["quest"]["next"] = int(g.s["quest"]["next"]) + 1
	_fill(g)


static func _fill(g: Game) -> void:
	while g.s["quest"]["on"].size() < OPEN:
		g.s["quest"]["on"].append(_hand(g))


static func _hand(g: Game) -> Dictionary:
	var n: int = g.s["quest"]["next"]
	g.s["quest"]["next"] = n + 1
	if n < CHAIN.size():
		return {"n": n, "need": CHAIN[n][1], "base": count(g, CHAIN[n][0]) if n >= KIND and CHAIN[n][0] in DEEDS else 0}
	var k: int = n - CHAIN.size()
	var e: Array = ENDLESS[k % ENDLESS.size()]
	return {"n": n, "need": int(e[1]) + int(e[2]) * mini(k / ENDLESS.size(), ROUNDS), "base": count(g, e[0])}


## How much of a thing the school has or has done.
static func count(g: Game, what: String) -> int:
	var men: Array = g.s["glads"]
	match what:
		"train": return men.filter(func(x: Dictionary) -> bool: return x["train"] != "rest" or int(x["camp"]) > 0).size()
		"gear": return men.reduce(func(n: int, x: Dictionary) -> int: return maxi(n, x["gear"].size()), 0)
		"real": return men.filter(func(x: Dictionary) -> bool: return x["gear"].has("weapon") and not Items.is_pit(x["gear"]["weapon"])).size()
		"built":
			var n: int = 0 if g.s["work"].is_empty() or g.s["work"]["id"] == "arena" else 1
			for id: String in g.s["build"]:
				n += int(g.s["build"][id]) if id != "arena" else 0
			return n
		"doctor": return 0 if Doctor.now(g).is_empty() else 1
		"arena": return Venue.mine(g)
		"lv": return Renown.level(g)
		"up": return Fate.count(g, "league")
	return int(g.s.get("stat", {}).get(what, 0))


## The open missions: [{n, text, icon, page, have, need, coins, gems, ready}]
static func open(g: Game) -> Array:
	return g.s["quest"]["on"].map(func(q: Dictionary) -> Dictionary:
		var n: int = q["n"]
		var first: bool = n < CHAIN.size()
		var d: Array = CHAIN[n] if first else ENDLESS[(n - CHAIN.size()) % ENDLESS.size()]
		var have: int = clampi(count(g, d[0]) - int(q["base"]), 0, int(q["need"]))
		return {"n": n, "text": d[4] if first else d[4] % int(q["need"]), "icon": d[6], "page": d[5], "have": have, "need": int(q["need"]),
			"coins": g.money(int(d[2]) if first else int(d[3]) * (100 + 15 * mini((n - CHAIN.size()) / ENDLESS.size(), ROUNDS)) / 100), "gems": int(d[3]) if first else 3, "ready": have >= int(q["need"])})


## Pays a finished mission; the next one stands in its place at once.
static func claim(g: Game, n: int) -> Dictionary:
	var l: Array = open(g)
	for i: int in l.size():
		if l[i]["n"] == n and l[i]["ready"]:
			Books.note(g, "other")
			g.s["coins"] = int(g.s["coins"]) + int(l[i]["coins"])
			Books.note(g, "mission")
			Road.walk(g, Road.MISSION)
			g.s["gems"] = int(g.s["gems"]) + int(l[i]["gems"])
			g.s["quest"]["claimed"] = int(g.s["quest"]["claimed"]) + 1
			g.s["quest"]["on"][i] = _hand(g)
			Fate.mark(g, "goals")
			return l[i]
	return {}


## The very first steps are over: letters and events may come.
static func begun(g: Game) -> bool:
	return int(g.s["quest"]["claimed"]) > 0
