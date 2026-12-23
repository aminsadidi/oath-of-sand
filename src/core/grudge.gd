class_name Grudge
extends RefCounted
## One of ours stayed on the sand. The man who did it has a name and a face, he grows stronger,
## follows us from league to league, and the school does not forget until he falls to our own hands.


static func now(g: Game) -> Dictionary:
	return g.s.get("grudge", {})


static func is_foe(g: Game, x: Dictionary) -> bool:
	return not now(g).is_empty() and int(x["id"]) == int(now(g)["id"])


## The killer inside the given team, or {}.
static func among(g: Game, t: Dictionary) -> Dictionary:
	for x: Dictionary in t["glads"]:
		if is_foe(g, x):
			return x
	return {}


## Called after a league fight of ours, once the dead are carried away. Returns the lines for the report.
static func after(g: Game, b: Battle, me: int, dead: Array, team: Dictionary) -> Array:
	var out: Array = []
	var f: Dictionary = now(g)
	if not f.is_empty():
		for u: Battle.Unit in b.units:
			if u.side != me and is_foe(g, u.g):
				if u.out == "down":
					out.append(_even(g, u))
				else:
					f["met"] = int(f["met"]) + 1
					for x: Dictionary in g.s["glads"]:
						g.change(x, "morale", -3)
					out.append("%s از کنار نیمکت ما رد شد و آرام گفت: «%s». هیچ‌کس جواب نداد." % [f["name"], f["victim"]])
	if now(g).is_empty() and team.has("w"):
		for i: int in dead:
			var u: Battle.Unit = b.units[i]
			if u.side != me or u.by < 0:
				continue
			var k: Battle.Unit = b.units[u.by]
			if k.side == me or k.i in dead or k.g.has("beast"):
				continue
			k.g["nick"] = "قاتل %s" % u.g["name"]
			for st: String in Glad.STATS:
				k.g[st] = mini(100, int(k.g[st]) + 2)
			g.s["grudge"] = {"id": k.g["id"], "name": k.g["name"], "victim": u.g["name"], "vid": u.g["id"], "team": team["id"], "day": g.s["day"], "met": 0,
				"face": {"id": u.g["id"], "nation": u.g["nation"], "face": u.g["face"], "flip": u.g["flip"], "woman": u.g["woman"], "scars": u.g["scars"]}}
			out.append("%s خون %s را از تیغش پاک کرد و لبخند زد. بچه‌ها صورتش را به خاطر سپردند." % [k.g["name"], u.g["name"]])
			g.news("مردم حالا %s را «%s» صدا می‌زنند." % [k.g["name"], k.g["nick"]])
			break
	return out


static func _even(g: Game, u: Battle.Unit) -> String:
	var f: Dictionary = now(g)
	for x: Dictionary in g.s["glads"]:
		g.change(x, "morale", 10)
		g.change(x, "loyalty", 3)
	g.s["fame"] = int(g.s["fame"]) + 8
	for h: Dictionary in g.s["hall"]:
		if h["name"].begins_with(f["victim"]) and h["why"] == "dead":
			h["even"] = f["name"]
			break
	Fate.mark(g, "even")
	g.news("%s روی شن افتاد. «%s» حسابش را با او صاف کرد." % [f["name"], g.s["school"]])
	g.s.erase("grudge")
	if u.g["nick"] == "قاتل %s" % f["victim"]:
		u.g["nick"] = ""
	return "حساب صاف شد! %s به دست ما افتاد. امشب به یاد %s شمع روشن است." % [f["name"], f["victim"]]


## Somebody else got him first.
static func lost(g: Game, x: Dictionary) -> void:
	if is_foe(g, x):
		g.news("%s، قاتل %s، به دست کس دیگری مرد. در مدرسه کسی خوشحال نشد." % [x["name"], now(g)["victim"]])
		g.s.erase("grudge")


## Hate keeps him training.
static func night(g: Game) -> void:
	if now(g).is_empty():
		return
	for t: Dictionary in g.s["teams"].slice(1):
		var x: Dictionary = among(g, t)
		if not x.is_empty() and Glad.overall(x) < Bots.mid(g, int(g.s["league"])) + 9 and g.pct(40):
			var st: String = Bots.best_training(x)
			x[st] = mini(100, int(x[st]) + 1)


## A new season: if his school is elsewhere, one of our neighbours buys him.
static func season(g: Game, teams: Array) -> void:
	var f: Dictionary = now(g)
	if f.is_empty() or teams.any(func(t: Dictionary) -> bool: return not among(g, t).is_empty()):
		return
	for b: Dictionary in g.s["world"]["bots"]:
		if not b.has("glads"):
			continue
		var x: Dictionary = among(g, {"glads": b["glads"]})
		if x.is_empty():
			continue
		b["glads"].erase(x)
		var t: Dictionary = teams[2]
		t["glads"].sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return Glad.power(p) > Glad.power(q))
		t["glads"].pop_back()
		t["glads"].append(x)
		x["injury"] = {}
		x["energy"] = 100
		Bots._level_to(x, maxi(Glad.overall(x), Bots.mid(g, int(g.s["league"])) + 2))
		if int(x["gear"].get("weapon", {}).get("tier", 0)) != g.tier():
			x["gear"] = {}
			Glad._basic_gear(g.rng, x, g.tier(), 2, g.half())
		f["team"] = t["id"]
		Bots.note(g, Bots.find(g, int(t["id"])), "%s را خرید." % x["name"])
		g.news("«%s» %s را خرید؛ همان که %s را کشت. باز هم روبه‌رویت می‌ایستد." % [t["name"], x["name"], f["victim"]])
		return
	g.s.erase("grudge")
