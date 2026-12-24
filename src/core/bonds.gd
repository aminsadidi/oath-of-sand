class_name Bonds
extends RefCounted
## Friendship and enmity between two people of the school, -100..100.


static func of(g: Game, a: int, b: int) -> int:
	return int(g.s["bonds"].get(Battle.bond_key(a, b), 0))


static func add(g: Game, a: Dictionary, b: Dictionary, by: int) -> void:
	var k: String = Battle.bond_key(a["id"], b["id"])
	var old: int = int(g.s["bonds"].get(k, 0))
	if by > 0 and g.s["glads"].any(func(x: Dictionary) -> bool: return Glad.has(x, "joker")):
		by *= 2
	var top: int = 15 if Glad.has(a, "loner") or Glad.has(b, "loner") else 100
	var now: int = clampi(old + by, -100, maxi(old, top))
	g.s["bonds"][k] = now
	if old < 50 and now >= 50:
		g.log_day("heart", "%s و %s رفیق شدند. کنار هم بهتر دفاع می‌کنند." % [a["name"], b["name"]])
	if old < 80 and now >= 80:
		g.log_day("heart", "%s و %s حالا برادر هم‌رزم‌اند. روی شن هوای هم را دارند." % [a["name"], b["name"]])
		g.news("می‌گویند %s و %s با هم سوگند شن خورده‌اند." % [a["name"], b["name"]])
	if old > -60 and now <= -60:
		g.log_day("skull", "%s و %s دشمن شدند. کنار هم بد می‌جنگند." % [a["name"], b["name"]])


static func title(v: int) -> String:
	if v >= 80: return "برادر هم‌رزم"
	if v >= 50: return "رفیق"
	if v >= 20: return "آشنا"
	if v <= -60: return "دشمن"
	if v <= -30: return "دلخور"
	return "غریبه"


static func night(g: Game) -> void:
	var l: Array = g.s["glads"]
	for i: int in l.size():
		for j: int in range(i + 1, l.size()):
			var by: int = g.rng.range_int(-1, 2)
			if l[i]["train"] == l[j]["train"] and l[i]["train"] != "rest":
				by += 2
			if l[i]["nation"] == l[j]["nation"]:
				by += 1
			for t: String in ["proud", "jealous"]:
				if Glad.has(l[i], t) and Glad.has(l[j], t):
					by -= 4
			if by != 0:
				add(g, l[i], l[j], by)
