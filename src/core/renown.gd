class_name Renown
extends RefCounted
## Levels that grow with fame and never fall: one for the school, one for every gladiator.

const SCHOOL: Array[int] = [0, 12, 32, 60, 95, 140, 200, 275, 370, 490, 640, 830]
const TITLES: Array[String] = ["گمنام", "نوپا", "شناخته", "آبرودار", "پرآوازه", "نام‌دار", "بزرگ", "مشهور", "شکوهمند", "پرافتخار", "افسانه‌ای", "جاودان"]
const MAN: Array[int] = [0, 8, 20, 38, 62, 95, 140, 200, 280, 380]
const RANKS: Array[String] = ["تازه‌وارد", "آشنا", "جنگجو", "نام‌آور", "محبوب شهر", "ستاره", "قهرمان", "بزرگ", "اسطوره", "جاودان"]


static func _step(l: Array[int], v: int) -> int:
	var n: int = 0
	for x: int in l:
		n += 1 if v >= x else 0
	return maxi(1, n)


static func top(g: Game) -> int:
	return maxi(int(g.s["fame"]), int(g.s.get("top_fame", 0)))


static func level(g: Game) -> int:
	return _step(SCHOOL, top(g))


## How far to the next level, 0..1.
static func part(g: Game) -> float:
	var lv: int = level(g)
	return 1.0 if lv >= SCHOOL.size() else float(top(g) - SCHOOL[lv - 1]) / float(SCHOOL[lv] - SCHOOL[lv - 1])


## What a gladiator has done on the sand.
static func fame(x: Dictionary) -> int:
	return int(x.get("wins", 0)) * 4 + int(x.get("losses", 0)) + int(x.get("kills", 0)) * 3 + x.get("marks", []).size() * 8


static func of(x: Dictionary) -> int:
	return _step(MAN, fame(x))


static func title(x: Dictionary) -> String:
	return RANKS[of(x) - 1]


## New level of the school: a small present. Returns the levels that were reached.
static func check(g: Game) -> int:
	g.s["top_fame"] = top(g)
	var n: int = level(g) - int(g.s.get("lv", 1))
	if n <= 0:
		return 0
	for i: int in n:
		g.s["lv"] = int(g.s.get("lv", 1)) + 1
		g.s["coins"] = int(g.s["coins"]) + present(g)
		g.s["gems"] = int(g.s["gems"]) + 5
	g.s["lv_new"] = g.s["lv"]
	g.news("مدرسه‌ی «%s» حالا «%s» است: سطح %d." % [g.s["school"], TITLES[int(g.s["lv"]) - 1], g.s["lv"]])
	return n


static func present(g: Game) -> int:
	return g.money(40)


## What a school level opens: [icon, text]
static func opens(lv: int) -> Array:
	var l: Array = []
	for d: Dictionary in Bout.list():
		if int(d["level"]) == lv:
			l.append(["dummy", "نبرد تمرینی: %s" % d["name"]])
	var a: int = Venue.NEED.find(lv)
	if a >= 0:
		l.append(["league", "ورزشگاه: %s" % Venue.NAMES[a + 1]])
	for i: int in Doctor.LIST.size():
		if int(Doctor.LIST[i]["level"]) == lv:
			l.append(["medicine", "استخدام %s" % Doctor.LIST[i]["name"]])
	if lv > 1:
		l.append(["team", "خرید گلادیاتور تا قدرت پایه‌ی بالاتر"])
	return l


## Every night: a gladiator who became more famous is proud of it.
static func night(g: Game, x: Dictionary) -> void:
	var now: int = of(x)
	if x.has("lvl") and now > int(x["lvl"]):
		g.change(x, "morale", 10)
		g.change(x, "loyalty", 4)
		g.change(x, "pop", 4)
		g.log_day("star", "%s به سطح %d رسید: %s." % [x["name"], now, title(x)], x["id"])
	x["lvl"] = now
