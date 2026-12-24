class_name Doctor
extends RefCounted
## The physician is hired apart from the infirmary, for one season's length at a time.

const DAYS: int = 13
const LIST: Array = [
	{"name": "شکسته‌بند", "level": 1, "cost": 45, "fast": 35, "save": 1, "desc": "با چوب و پارچه و دعا کار می‌کند."},
	{"name": "پزشک یونانی", "level": 5, "cost": 95, "fast": 65, "save": 2, "desc": "کتاب خوانده و دستش نمی‌لرزد."},
	{"name": "جراح لژیون", "level": 8, "cost": 160, "fast": 100, "save": 4, "desc": "بیست سال زخم جنگ دوخته است."},
]


static func now(g: Game) -> Dictionary:
	var d: Dictionary = g.s.get("doctor", {})
	return {} if d.is_empty() or int(d["until"]) <= int(g.s["day"]) else LIST[int(d["grade"])]


static func left(g: Game) -> int:
	return maxi(0, int(g.s.get("doctor", {}).get("until", 0)) - int(g.s["day"]))


static func cost(g: Game, i: int) -> int:
	return g.money(int(LIST[i]["cost"]))


static func hire(g: Game, i: int) -> String:
	if Renown.level(g) < int(LIST[i]["level"]):
		return "از سطح %d مدرسه می‌آید." % LIST[i]["level"]
	var same: bool = not now(g).is_empty() and int(g.s["doctor"]["grade"]) == i
	if same and left(g) > DAYS:
		return "قراردادش هنوز خیلی وقت دارد."
	if not g.pay(cost(g, i), "staff"):
		return "سکه کافی نیست."
	g.s["doctor"] = {"grade": i, "until": int(g.s["day"]) + DAYS + (left(g) if same else 0)}
	return ""


## One more day of healing, if he manages.
static func helps(g: Game) -> bool:
	var d: Dictionary = now(g)
	return not d.is_empty() and g.pct(int(d["fast"]))


static func saves(g: Game) -> int:
	return int(now(g).get("save", 0))


static func night(g: Game) -> void:
	if left(g) == 1:
		g.log_day("medicine", "قرارداد %s تمام شد." % LIST[int(g.s["doctor"]["grade"])]["name"])


static func hurt(g: Game, x: Dictionary, days: int) -> void:
	days = maxi(1, days - int(g.s["build"]["infirmary"]) / 2)
	x["injury"] = {"part": Items.pick(g.rng, DB.c()["injuries"].keys()), "days": days}


static func heal_cost(g: Game, x: Dictionary) -> int:
	return int(x["injury"].get("days", 0)) * int(Game.COST["heal"])


static func heal_now(g: Game, x: Dictionary) -> String:
	if not g.pay_gems(heal_cost(g, x)):
		return Game.POOR
	x["injury"] = {}
	return ""
