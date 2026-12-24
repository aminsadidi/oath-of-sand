class_name Story
extends RefCounted
## Which hard choice comes to the door, and when. It looks for the sore spot of the player:
## whoever fights for the title is asked to lose, whoever is poor is offered bad money.
## The days have no pattern: a quiet time of unknown length, then pure luck.

const LUCK: int = 34              # chance of a day once the quiet time is over
const SORE: int = 75              # how often it is about the present trouble, if there is any


static func situation(g: Game) -> Dictionary:
	var s: Dictionary = g.s
	var gl: Array = s["glads"]
	var n: int = maxi(1, gl.size())
	var avg: Callable = func(k: String) -> int: return gl.reduce(func(a: int, x: Dictionary) -> int: return a + int(x[k]), 0) / n
	var rank: int = g.rank_of(Game.ME)
	var late: bool = int(s["sday"]) >= 6
	var run: int = int(s.get("run", 0))
	var cup: bool = g.is_cup()
	var c: Dictionary = {}
	c["match"] = not cup
	c["cup"] = cup and (s["cup"]["line"] as Array).find(0) < (16 >> int(s["cup"]["round"]))
	c["title"] = late and rank <= 3
	c["last"] = int(s["sday"]) >= 10 and rank <= 3
	c["danger"] = late and rank >= 8
	c["streak"] = run >= 3
	c["slump"] = run <= -2
	c["low"] = avg.call("morale") < 48
	c["high"] = avg.call("morale") > 78
	c["disloyal"] = avg.call("loyalty") < 45
	c["weary"] = avg.call("energy") < 58
	c["broke"] = int(s["coins"]) < g.money(60)
	c["rich"] = int(s["coins"]) > g.money(550)
	c["hurt"] = gl.filter(func(x: Dictionary) -> bool: return not x["injury"].is_empty()).size() >= 2
	c["star"] = gl.any(func(x: Dictionary) -> bool: return int(x["pop"]) >= 35)
	c["armed"] = not armed(g).is_empty()
	c["friends"] = not friends(g).is_empty()
	c["promise"] = gl.any(func(x: Dictionary) -> bool: return int(x["promise"]) > 0)
	c["crowded"] = gl.size() >= 5
	c["few"] = gl.size() <= 4
	c["fresh"] = int(s["season"]) > 1 and int(s["sday"]) <= 4 and int(s.get("came_from", s["league"])) != int(s["league"])
	return c


## The one with the most precious real weapon.
static func armed(g: Game) -> Dictionary:
	var best: Dictionary = {}
	for x: Dictionary in g.s["glads"]:
		var w: Dictionary = x["gear"].get("weapon", {})
		if not w.is_empty() and not Items.is_pit(w) and (best.is_empty() or Items.price(w) > Items.price(best["gear"]["weapon"])):
			best = x
	return best


static func friends(g: Game) -> Array:
	var gl: Array = g.s["glads"]
	for i: int in gl.size():
		for j: int in range(i + 1, gl.size()):
			if Bonds.of(g, gl[i]["id"], gl[j]["id"]) >= 50:
				return [gl[i], gl[j]]
	return []


## Called every morning.
static func morning(g: Game) -> void:
	var s: Dictionary = g.s
	if int(s.get("calm", 0)) > 0:
		s["calm"] = int(s["calm"]) - 1
		return
	var soon: Array = s.get("soon", [])
	for x: Dictionary in soon.duplicate():
		if int(x["day"]) <= int(s["day"]):
			soon.erase(x)
			if x["who"].all(func(id: int) -> bool: return not g.glad(id).is_empty()):
				_open(g, x["id"], x["who"])
				return
	if not g.pct(LUCK):
		return
	var now: Dictionary = situation(g)
	var past: Array = s.get("past_events", [])
	var sore: Array = []
	var any: Array = []
	for e: Dictionary in DB.events():
		if int(e["w"]) > 0 and not (e["id"] in past) and fits(g, e, now):
			(sore if tag(e) != "" else any).append(e)
	var l: Array = sore if not sore.is_empty() and (any.is_empty() or g.pct(SORE)) else any
	if l.is_empty():
		return
	var e: Dictionary = l[Items.weighted(g.rng, l.map(func(x: Dictionary) -> int: return x["w"]))]
	past.append(e["id"])
	s["past_events"] = past.slice(-24)
	_open(g, e["id"], cast(g, e))


static func fits(g: Game, e: Dictionary, now: Dictionary) -> bool:
	return int(g.s["fame"]) >= int(e.get("fame", 0)) and int(g.s["league"]) <= int(e.get("league", 10)) and (not e.has("room") or g.s["glads"].size() < g.capacity()) and e.get("need", []).all(func(k: String) -> bool: return now[k])


## The trouble an event is about; "" for one that can happen to anybody.
static func tag(e: Dictionary) -> String:
	for k: String in e.get("need", []):
		if not (k in ["match", "crowded"]):
			return k
	return ""


## star, rand, rand2: the people it happens to.
static func cast(g: Game, e: Dictionary) -> Array:
	var need: Array = e.get("need", [])
	var l: Array = g.s["glads"].duplicate()
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["pop"]) > int(b["pop"]))
	var star: Dictionary = l[0]
	if "armed" in need:
		star = armed(g)
	if "promise" in need:
		star = l.filter(func(x: Dictionary) -> bool: return int(x["promise"]) > 0)[0]
	l.erase(star)
	g.rng.shuffle(l)
	if l.size() < 2:
		l.append(star)
	if "friends" in need:
		l = friends(g)
	return [star["id"], l[0]["id"], l[1]["id"]]


static func _open(g: Game, id: String, who: Array) -> void:
	g.s["event"] = {"id": id, "star": who[0], "rand": who[1], "rand2": who[2]}
	g.s["calm"] = g.rng.range_int(1, 5)


## Why it hurts just now, in one line.
static func stake(g: Game, e: Dictionary) -> String:
	var s: Dictionary = g.s
	var left: int = Game.CAL.slice(int(s["sday"]) - 1).count("l")
	var avg: Callable = func(k: String) -> int: return s["glads"].reduce(func(a: int, x: Dictionary) -> int: return a + int(x[k]), 0) / maxi(1, s["glads"].size())
	match tag(e):
		"title", "last": return "رتبه‌ی %d هستی و فقط %d نبرد لیگ مانده." % [g.rank_of(Game.ME), left]
		"danger": return "رتبه‌ی %d هستی؛ دو تیم آخر سقوط می‌کنند." % g.rank_of(Game.ME)
		"streak": return "%d برد پشت سر هم داری." % int(s["run"])
		"slump": return "%d باخت پشت سر هم." % -int(s["run"])
		"low", "high": return "روحیه‌ی تیم: %d از ۱۰۰." % avg.call("morale")
		"disloyal": return "وفاداری تیم: %d از ۱۰۰." % avg.call("loyalty")
		"weary": return "انرژی تیم: %d از ۱۰۰." % avg.call("energy")
		"broke", "rich": return "%d سکه در صندوق داری." % int(s["coins"])
		"hurt": return "%d زخمی داری." % s["glads"].filter(func(x: Dictionary) -> bool: return not x["injury"].is_empty()).size()
		"few": return "فقط %d گلادیاتور داری." % s["glads"].size()
		"cup": return "امروز نبرد جام است: %s." % Cup.title(g)
	return ""


## What a choice surely does, for its button: [text, good].
static func price_tags(g: Game, i: int) -> Array:
	var ev: Dictionary = g.s["event"]
	var l: Array = []
	var stat: Dictionary = {"loyalty": "وفاداری", "morale": "روحیه", "energy": "انرژی", "pop": "محبوبیت"}
	for f: Array in Event.def(g)["choices"][i]["fx"]:
		var p: PackedStringArray = str(f[0]).split("_")
		var who: String = "" if p.size() < 2 or p[1] in ["all", "pair"] else str(g.glad(ev.get(p[1], 0)).get("name", ""))
		var v: int = int(f[1]) if f.size() > 1 and not (f[1] is String) else 0
		match p[0]:
			"coins": l.append(["%+d سکه" % g.money(v), v > 0])
			"deal": l.append(["+%d سکه، اگر امروز ببازی" % g.money(v), true])
			"tithe": l.append(["−%d سکه" % (int(g.s["coins"]) * v / 100), false])
			"fame": l.append(["%+d شهرت" % v, v > 0])
			"pts": l.append(["%+d امتیاز لیگ" % v, v > 0])
			"chance": l.append(["نتیجه‌اش معلوم نیست" if l.is_empty() else "و یک خطر", false])
			"hurt": l.append(["%s زخمی می‌شود" % who, false])
			"out": l.append(["%s %d روز نیست" % [who, v], false])
			"take": l.append(["سلاح %s از دست می‌رود" % who, false])
			"leave", "sell": l.append(["%s می‌رود" % who, false])
			"worse": l.append(["%s ضعیف‌تر می‌شود" % who, false])
			"item": l.append(["یک وسیله", true])
			"join": l.append(["یک نفر تازه", true])
			"train": l.append(["تمرین %s" % (who if who != "" else "همه"), true])
			"heal": l.append(["زخم‌ها بهتر" if v > 0 else "زخم‌ها بدتر", v > 0])
			"bond": l.append(["%+d رفاقت" % v, v > 0])
			"loyalty", "morale", "energy", "pop": l.append(["%+d %s %s" % [v, stat[p[0]], "همه" if p[1] == "all" else who], v > 0])
	return l
