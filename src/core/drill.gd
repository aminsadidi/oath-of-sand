class_name Drill
extends RefCounted
## Daily training, training camps and what a trainer passes on.


## Oil, sand and wooden swords for one gladiator and one night.
static func train_cost(g: Game) -> int:
	return g.money(3)


static func camps(g: Game) -> int:
	return g.s["glads"].filter(func(x: Dictionary) -> bool: return int(x["camp"]) > 0).size()


static func camp_risk(g: Game, x: Dictionary) -> int:
	return 12 + (12 if int(x["energy"]) < 50 else 0)


static func start_camp(g: Game, x: Dictionary, stat: String) -> String:
	if camps(g) >= int(g.s["camp_slots"]):
		return "جای تمرین فشرده پر است."
	if int(x["camp"]) > 0 or g.busy(x) != "" or not x["injury"].is_empty():
		return "الان نمی‌تواند تمرین فشرده برود."
	if _plays_today(g, x):
		return "امروز در ترکیب نبرد است. اول از ترکیب بیرونش بیاور یا بعد از نبرد بفرستش."
	if not g.pay(g.money(20), "train"):
		return "سکه کافی نیست."
	x["camp"] = 2
	x["drill"] = stat                  # the nightly training may change meanwhile, the camp does not
	x["train"] = stat
	g.s["lineup"].erase(x["id"])
	return ""


static func _plays_today(g: Game, x: Dictionary) -> bool:
	return x["id"] in g.s["lineup"] and not g.my_pair().is_empty() and not g.is_played(g.my_pair())


static func finish_camp(g: Game, x: Dictionary) -> String:
	if int(x["camp"]) <= 0:
		return ""
	if not g.pay_gems(Game.COST["camp"]):
		return Game.POOR
	while int(x["camp"]) > 0:
		_camp_day(g, x)
	return ""


static func _camp_day(g: Game, x: Dictionary) -> void:
	x["camp"] = int(x["camp"]) - 1
	gain(g, x, str(x.get("drill", x["train"])) if str(x.get("drill", x["train"])) in Glad.STATS else "str", 300)
	g.change(x, "energy", -14)
	if int(x["camp"]) == 0:
		if g.pct(camp_risk(g, x)):
			Doctor.hurt(g, x, 2 + g.rng.range_int(0, 2))
			g.log_day("skull", "%s در تمرین فشرده مصدوم شد (%s)." % [x["name"], DB.c()["injuries"][x["injury"]["part"]]["name"]])
		else:
			g.log_day("sword", "%s از تمرین فشرده برگشت؛ قوی‌تر از همیشه." % x["name"])
		x["train"] = "rest"


## percent = size of one training day compared with a normal one.
static func gain(g: Game, x: Dictionary, stat: String, percent: int) -> void:
	var v: int = (62 + int(x["talent"]) * 17) * percent / 100
	v = v * (100 + int(g.s["build"]["yard"]) * 10) / 100
	var t: Dictionary = _trainer_for(g, x, stat)
	if not t.is_empty():
		v = v * 150 / 100
	if Glad.has(x, "sleepless"):
		v = v * 125 / 100
	v = v * (100 + Gift.sum(x, "learn")) / 100
	if g.s["glads"].any(func(o: Dictionary) -> bool: return o != x and Glad.has(o, "teacher")):
		v = v * 108 / 100
	if int(x["age"]) >= 32:
		v = v * 60 / 100
	if Glad.overall(x) >= Glad.potential(x):
		v = v / 5
	x["xp"][stat] = int(x["xp"].get(stat, 0)) + v
	while int(x["xp"][stat]) >= 100:
		x["xp"][stat] = int(x["xp"][stat]) - 100
		x[stat] = mini(99, int(x[stat]) + 1)


## A trainer only helps up to his own level.
static func _trainer_for(g: Game, x: Dictionary, stat: String) -> Dictionary:
	for t: Dictionary in g.s["trainers"]:
		if int(t[stat]) > int(x[stat]):
			return t
	return {}


## Each training day: 4% for something good and 4% for something bad. Both stay for ever.
static func _inherit(g: Game, x: Dictionary) -> void:
	if g.s["trainers"].is_empty():
		return
	var t: Dictionary = Items.pick(g.rng, g.s["trainers"])
	var r: int = g.rng.range_int(1, 100)
	if r > 8:
		return
	var pool: Array = []
	for id: String in t["traits"]:
		var good: bool = DB.trait_def(id)["kind"] == "good"
		if good == (r <= 4) and not (id in x["traits"]) and x["traits"].size() < 4:
			pool.append(["trait", id])
	if r <= 4 and x["abil"].size() < Gift.TRICKS and Gift.room(x) > 0:
		for id: String in t["abil"]:
			if not (id in x["abil"]) and (id != "net_trap" or x["cls"] == "retiarius"):
				pool.append(["abil", id])
	if pool.is_empty():
		return
	var p: Array = Items.pick(g.rng, pool)
	if p[0] == "abil":
		x["abil"].append(p[1])
		g.log_day("star", "%s فن «%s» را از %s یاد گرفت!" % [x["name"], DB.c()["abilities"][p[1]]["name"], t["name"]])
	else:
		x["traits"].append(p[1])
		x["seen"].append(p[1])
		Kit.drop_refused(g, x)
		g.log_day("star" if r <= 4 else "skull", "%s مثل مربی‌اش %s «%s» شده." % [x["name"], t["name"], DB.trait_def(p[1])["name"]])
