class_name Bout
extends RefCounted
## Training bouts: own people, wolves, bears, lions and hired gladiators, wave after wave. One a day, only for people who
## do not fight elsewhere that day. As dangerous and tiring as any fight; each kind teaches something else.


static func list() -> Array:
	return DB.c()["bouts"]


static func open(g: Game, d: Dictionary) -> bool:
	return Renown.level(g) >= int(d["level"])


## Sand, guards, animals: every bout has its price.
static func cost(g: Game, d: Dictionary) -> int:
	return g.money(int(d["cost"])) / (2 if Edict.is_on(g, "hunt") else 1)


static func done_today(g: Game) -> bool:
	return int(g.s.get("bout_day", 0)) == int(g.s["day"])


## People who may go: fit, and not in today's line-up.
static func ready(g: Game) -> Array:
	return g.s["glads"].filter(func(x: Dictionary) -> bool: return g.can_fight(x) and not Drill._plays_today(g, x))


## The groups that will come, the same for the whole day.
static func enemies(g: Game, d: Dictionary) -> Array:
	var r: Pcg32 = Pcg32.new(int(g.s["season"]) * 7919 + int(g.s["day"]) * 131 + int(d["fame"]))
	var out: Array = []
	var id: int = -100
	for w: Array in d["waves"]:
		var l: Array = []
		for k: Variant in w:
			id -= 1
			if k is String:
				l.append(Glad.beast(r, id, k, g.tier(), g.half()))
			else:
				var x: Dictionary = Glad.make(r, id, g.tier(), int(k), g.half())
				g._own_name(x)
				l.append(x)
		out.append(l)
	return out


## who: own fighters. against: only for the bout inside the school.
static func battle(g: Game, d: Dictionary, who: Array, against: Array = [], wooden: bool = false) -> Battle:
	var ord: Array = []
	for i: int in who.size():
		ord.append(g.s["orders"][i])
	var a: Dictionary = {
		"id": Game.ME, "name": g.s["school"], "glads": who, "orders": ord, "smithy": g.s["build"]["smithy"],
		"bonds": g.s["bonds"], "tac": g.s["tac"], "know": Tactic.level(g, g.s["tac"]),
	}
	var sd: int = int(g.s["season"]) * 50021 + int(g.s["day"]) * 733 + int(d["fame"])
	if d["id"] == "own":
		var o: Array = against.map(func(_x: Dictionary) -> Dictionary: return Game.DEFAULT_ORDER.duplicate())
		return Battle.new(a, {
			"id": Game.ME, "name": "حیاط مدرسه", "glads": against, "orders": o, "smithy": g.s["build"]["smithy"],
			"bonds": g.s["bonds"],
		}, sd, {"hour": 12, "wooden": wooden, "size": maxi(who.size(), against.size())})
	var w: Array = enemies(g, d)
	var first: Array = w.pop_front()
	var eo: Array = []
	for i: int in first.size():
		eo.append({"target": ["near", "weak"][i % 2], "style": "aggr", "yield": 15, "row": "front"})
	return Battle.new(a, {"id": -1, "name": d["name"], "glads": first, "orders": eo}, sd, {"hour": 17, "waves": w, "size": int(d["max"]), "sky": Fate.sky(g)})


## Writes the result. The reward grows with every group beaten, also when the school stopped half-way.
static func apply(g: Game, d: Dictionary, b: Battle, dead: Array) -> Dictionary:
	if done_today(g):
		return {}
	g.s["bout_day"] = g.s["day"]
	Books.note(g, "other")
	g.s["coins"] = maxi(0, int(g.s["coins"]) - cost(g, d))
	var own: bool = d["id"] == "own"
	var total: int = maxi(1, (d["waves"] as Array).size())
	var got: int = 1 if own else b.cleared
	var full: bool = not own and got >= total
	var out: Dictionary = {
		"win": b.winner == 0,
		"coins": g.money(int(d["coins"])) * got * (160 if Edict.is_on(g, "hunt") else 100) / 100,
		"notes": ["خرج نبرد: -%d سکه" % cost(g, d)],
		"cleared": got,
		"total": total,
	}
	g.s["coins"] = int(g.s["coins"]) + int(out["coins"])
	Books.note(g, "fight")
	Road.walk(g, Road.BOUT)
	var better: String = "" if own else Tactic.drill(g, b.tac_first[0])
	if better != "":
		out["notes"].append(better)
	var best: Battle.Unit = null
	var here: Array = []
	for u: Battle.Unit in b.units:
		if u.g.has("beast") or (u.side == 1 and not own):
			continue
		here.append(u.g)
		Field._after_fight(g, u, b, b.winner == u.side, u.i in dead, true, out["notes"], false)
		if u.i in dead:
			continue
		var stats: Array = Glad.STATS if d["stat"] == "all" else [d["stat"]]
		for st: String in stats:
			var was: int = u.g[st]
			Drill.gain(g, u.g, st, int(d["xp"]) * got * (50 if b.wooden else 100) / 100 / (1 if own else total))
			if int(u.g[st]) > was:
				out["notes"].append("%s: %s +%d" % [u.g["name"], DB.c()["stats"][st], int(u.g[st]) - was])
		g.change(u.g, "pop", 0 if own else got * 2)
		if u.side == 0 and (not best or u.dealt > best.dealt):
			best = u
	for i: int in here.size():
		for j: int in range(i + 1, here.size()):
			var same: bool = not own or (i < b.teams[0]["glads"].size()) == (j < b.teams[0]["glads"].size())
			Bonds.add(g, here[i], here[j], 7 if same else (5 if g.pct(60) else -6))
	Fate.mark(g, "bout")
	if not own:
		Fate.fought(g, b, 0, false)
	if full:
		_trophy(g, d, best, out)
		Renown.check(g)
	for i: int in dead:
		var x: Dictionary = b.units[i].g
		g.news("%s در «%s» جان داد." % [Glad.full_name(x), d["name"]])
		Roster.remove(g, x, "dead")
	return out


static func _trophy(g: Game, d: Dictionary, best: Battle.Unit, out: Dictionary) -> void:
	g.s["fame"] = int(g.s["fame"]) + (12 if d["id"] == "hunt" else 3)
	var gems: int = {"lions": 3, "hunt": 8}.get(d["id"], 0)
	if gems > 0:
		g.s["gems"] = int(g.s["gems"]) + gems
		out["gems"] = gems
	if d["id"] == "pros" and g.pct(25):
		var it: Dictionary = Items.make(g.rng, g._id(), g.tier(), Items.pick(g.rng, Game.WEAPONS), 0, g.half())
		g.s["items"].append(it)
		out["notes"].append("سلاحشان را گرفتی: %s" % Items.name(it))
	if best and d.has("mark"):
		var have: Array = best.g.get("marks", [])
		var first: bool = not g.s["glads"].any(func(x: Dictionary) -> bool: return d["mark"] in x.get("marks", []))
		if not (d["mark"] in have) and (first or g.pct(35)):
			best.g["marks"] = have + [d["mark"]]
			var m: Dictionary = DB.c()["marks"][d["mark"]]
			out["notes"].append("%s نشان «%s» را به گردن انداخت! (%s)" % [best.g["name"], m["name"], m["desc"]])
			g.news("%s با %s از میدان بیرون آمد." % [Glad.full_name(best.g), m["name"]])
