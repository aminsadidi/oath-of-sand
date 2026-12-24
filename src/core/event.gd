class_name Event
extends RefCounted
## Letters that ask for a decision, and what the decision brings.


static func def(g: Game) -> Dictionary:
	for e: Dictionary in DB.events():
		if e["id"] == g.s["event"].get("id", ""):
			return e
	return {}


static func text(g: Game, t: String) -> String:
	for k: String in ["star", "rand2", "rand"]:
		t = t.replace("{%s}" % k, str(g.glad(g.s["event"].get(k, 0)).get("name", "یکی از بچه‌ها")))
	t = t.replace("{rival}", str(Fate.rival(g).get("owner", "رقیب")))
	while t.contains("{$"):
		var i: int = t.find("{$")
		var j: int = t.find("}", i)
		t = t.substr(0, i) + str(g.money(int(t.substr(i + 2, j - i - 2)))) + t.substr(j + 1)
	return t


static func cost(g: Game, i: int) -> int:
	for f: Array in def(g)["choices"][i]["fx"]:
		if f[0] == "coins" and int(f[1]) < 0:
			return g.money(-int(f[1]))
	return 0


## A promise to lose can only be sold before the fight.
static func too_late(g: Game, i: int) -> bool:
	return g.is_played(g.my_pair()) and def(g)["choices"][i]["fx"].any(func(f: Array) -> bool: return f[0] == "deal")


## Returns the lines to show after a choice.
static func choose(g: Game, i: int) -> Array:
	var c: Dictionary = def(g)["choices"][i]
	var lines: Array = [text(g, c["r"])]
	_effects(g, c["fx"], lines)
	g.s["event"] = {}
	return lines


static func _effects(g: Game, fx: Array, lines: Array) -> void:
	var names: Dictionary = {"loyalty": "وفاداری", "morale": "روحیه", "energy": "انرژی", "pop": "محبوبیت"}
	for f: Array in fx:
		var kind: String = f[0]
		match kind:
			"coins":
				var v: int = g.money(int(f[1]))
				g.s["coins"] = maxi(0, int(g.s["coins"]) + v)
				lines.append("%+d سکه" % v)
			"fame":
				g.s["fame"] = maxi(0, int(g.s["fame"]) + int(f[1]))
				lines.append("%+d شهرت مدرسه" % int(f[1]))
			"deal":
				if not g.is_played(g.my_pair()):
					var v: int = g.money(int(f[1]))
					g.s["coins"] = int(g.s["coins"]) + v
					g.s["deal"] = {"day": int(g.s["day"]), "pay": v, "who": g.s["event"]["star"]}
					lines.append("%+d سکه. امروز باید ببازی." % v)
			"tithe":
				var v: int = int(g.s["coins"]) * int(f[1]) / 100
				g.s["coins"] = int(g.s["coins"]) - v
				lines.append("−%d سکه" % v)
			"pts":
				g.s["teams"][0]["pts"] = maxi(0, int(g.s["teams"][0]["pts"]) + int(f[1]))
				lines.append("%+d امتیاز لیگ" % int(f[1]))
			"out_star", "out_rand", "out_rand2":
				var x: Dictionary = g.glad(g.s["event"][kind.trim_prefix("out_")])
				if not x.is_empty():
					x["away"] = int(g.s["day"]) + int(f[1])
					x["train"] = "rest"
					g.fix_lineup()
					lines.append("%s %d روز در مدرسه نیست" % [x["name"], int(f[1])])
			"take_star":
				var x: Dictionary = g.glad(g.s["event"]["star"])
				var w: Dictionary = x.get("gear", {}).get("weapon", {})
				if w.is_empty() or Items.is_pit(w):
					g.s["coins"] = int(g.s["coins"]) * 3 / 4
					lines.append("سلاح به‌دردبخوری نبود؛ از صندوق برداشتند")
				else:
					x["gear"].erase("weapon")
					lines.append("%s رفت" % Items.name(w))
			"leave_rand", "sell_star":
				var x: Dictionary = g.glad(g.s["event"][kind.get_slice("_", 1)])
				if not x.is_empty() and g.s["glads"].size() > 3:
					if kind == "sell_star":
						var v: int = Glad.value(x) * 13 / 10
						g.s["coins"] = int(g.s["coins"]) + v
						lines.append("%+d سکه" % v)
					Roster.remove(g, x, "sold")
					g.fix_lineup()
					lines.append("%s از مدرسه رفت" % x["name"])
			"worse_star", "worse_rand":
				var x: Dictionary = g.glad(g.s["event"][kind.trim_prefix("worse_")])
				if not x.is_empty():
					var st: String = Items.pick(g.rng, Glad.STATS)
					x[st] = maxi(5, int(x[st]) - int(f[1]))
					lines.append("%s: %s −%d" % [x["name"], DB.c()["stats"][st], int(f[1])])
			"chance":
				_effects(g, f[2] if g.pct(f[1]) else f[3], lines)
			"item":
				var it: Dictionary = Items.make(g.rng, g._id(), g.tier(), "", f[1], g.half())
				g.s["items"].append(it)
				lines.append("یک وسیله: %s" % Items.name(it))
			"gems":
				g.s["gems"] = int(g.s["gems"]) + int(f[1])
				lines.append("%+d الماس" % int(f[1]))
			"later":
				if not g.s.has("soon"):
					g.s["soon"] = []
				g.s["soon"].append({
					"id": f[1],
					"day": int(g.s["day"]) + int(f[2]) + g.rng.range_int(0, 5),
					"who": [g.s["event"]["star"], g.s["event"]["rand"], g.s["event"]["rand2"]],
				})
			"join":
				if g.s["glads"].size() < g.capacity():
					var n: Dictionary = Glad.make(g.rng, g._id(), g.tier(), int(f[1]), g.half())
					g._own_face(n, g.s["glads"])
					g.s["glads"].append(n)
					lines.append("%s به مدرسه پیوست" % n["name"])
			"hurt_rand", "hurt_rand2", "hurt_star":
				var x: Dictionary = g.glad(g.s["event"][kind.trim_prefix("hurt_")])
				if not x.is_empty() and x["injury"].is_empty():
					Doctor.hurt(g, x, f[1])
					lines.append("%s زخمی شد: %d روز" % [x["name"], x["injury"]["days"]])
			"train_star", "train_rand", "train_rand2":
				var x: Dictionary = g.glad(g.s["event"][kind.trim_prefix("train_")])
				if not x.is_empty():
					var st: String = Items.pick(g.rng, Glad.STATS)
					var was: int = x[st]
					Drill.gain(g, x, st, int(f[1]) * 60)
					lines.append("%s: %s %s" % [x["name"], DB.c()["stats"][st], "+%d" % (int(x[st]) - was) if int(x[st]) > was else "بهتر شد"])
			"bond_pair":
				var a: Dictionary = g.glad(g.s["event"]["rand"])
				var b: Dictionary = g.glad(g.s["event"]["rand2"])
				if not a.is_empty() and not b.is_empty():
					Bonds.add(g, a, b, f[1])
					lines.append("رابطه‌ی %s و %s: %s" % [a["name"], b["name"], Bonds.title(Bonds.of(g, a["id"], b["id"]))])
			"heal_all":
				for o: Dictionary in g.s["glads"]:
					if not o["injury"].is_empty():
						o["injury"]["days"] -= int(f[1])
						if int(o["injury"]["days"]) <= 0:
							o["injury"] = {}
				lines.append("زخم‌ها بهتر شدند" if int(f[1]) > 0 else "زخم‌ها بدتر شدند")
			"train_all":
				for o: Dictionary in g.s["glads"]:
					Drill.gain(g, o, Items.pick(g.rng, Glad.STATS), 100)
				lines.append("همه یک تمرین اضافه کردند")
			_:
				var p: PackedStringArray = kind.split("_")
				var who: Array = g.s["glads"] if p[1] == "all" else [g.glad(g.s["event"][p[1]])]
				for o: Dictionary in who:
					if not o.is_empty():
						g.change(o, p[0], f[1])
				lines.append("%s %s: %+d" % [names[p[0]], "همه" if p[1] == "all" else who[0].get("name", ""), int(f[1])])


## The people who paid for a defeat come to see what they got.
static func settle_deal(g: Game, win: bool) -> String:
	var d: Dictionary = g.s.get("deal", {})
	g.s["deal"] = {}
	if d.is_empty() or int(d["day"]) != int(g.s["day"]):
		return ""
	if not win:
		return "قرارت را نگه داشتی. هیچ‌کس تبریک نگفت."
	var v: int = mini(int(g.s["coins"]), int(d["pay"]) * 2)
	g.s["coins"] = int(g.s["coins"]) - v
	var x: Dictionary = g.glad(int(d["who"]))
	if not x.is_empty() and x["injury"].is_empty():
		Doctor.hurt(g, x, 4)
		return "زیر قرارت زدی و بردی. %d سکه پس گرفتند و شب، %s را در کوچه گیر انداختند." % [v, x["name"]]
	return "زیر قرارت زدی و بردی. %d سکه پس گرفتند." % v
