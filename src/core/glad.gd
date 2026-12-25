class_name Glad
extends RefCounted
## One gladiator, stored as a plain Dictionary. This file creates them and works out what their numbers mean.

## How many portraits one type may have (docs/art-faces.md).
const PORTRAITS: int = 40
static var _painted: Dictionary = {}     ## type -> its portraits; the folder does not change while the game runs
const STATS: Array[String] = ["str", "agi", "end", "skl"]
const SLOTS: Array[String] = ["weapon", "off", "helmet", "body", "arm", "hand", "legs", "feet"]
const FACE_OF: Array = [
	["fury", ["blood", "rebel", "grudge"]], ["showman", ["fame", "showman", "muscle", "gold"]],
	["cunning", ["trick", "thief", "gambler", "joker"]], ["stoic", ["calm", "noble", "oath", "devoted"]],
]
## Typical attribute value of a decent fighter in league tier 1..5.
const TALENT_PRICE: Array[int] = [-10, 5, 30, 80, 150]      ## percent on top of the worth of his strength
const TIER_STAT: Array[int] = [22, 34, 47, 60, 73]


static func base(tier: int, half: bool) -> int:
	return TIER_STAT[tier - 1] + (6 if half else 0)


static func make(rng: Pcg32, id: int, tier: int, geared: int = 1, half: bool = false) -> Dictionary:
	var c: Dictionary = DB.c()
	var nation: String = Items.pick(rng, c["nations"].keys())
	var woman: bool = rng.range_int(1, 100) <= 18
	var cls: String = Items.pick(rng, c["classes"].keys())
	var age: int = rng.range_int(18, 33)
	var talent: int = Items.weighted(rng, [14, 30, 32, 18, 6]) + 1
	var mid: int = base(tier, half) + (age - 25) * 2 / 3
	var g: Dictionary = {
		"id": id, "nation": nation, "woman": woman, "cls": cls, "age": age, "talent": talent,
		"name": Items.pick(rng, c["nations"][nation]["f" if woman else "m"]), "nick": "",
		"face": "", "flip": 0,
		"xp": {}, "energy": 100, "morale": rng.range_int(55, 75), "loyalty": rng.range_int(45, 65), "pop": rng.range_int(0, 8) + (tier - 1) * 8,
		"traits": [], "seen": [], "abil": [], "gear": {}, "injury": {}, "scars": 0,
		"wins": 0, "losses": 0, "kills": 0, "bench": 0, "wish": Items.pick(rng, c["wishes"].keys()),
		"train": "rest", "camp": 0, "promise": 0, "habit": "", "off_habit": 0, "omen": 0, "sulk": 0, "former": 0, "lost_to": [], "bonus_day": -9,
	}
	for s: String in STATS:
		g[s] = maxi(8, mid + rng.range_int(-6, 6))
	var pool: Array = c["traits"].keys()
	rng.shuffle(pool)
	g["traits"] = pool.slice(0, 2)
	g["seen"] = [g["traits"][0]]
	Gift.birth(rng, g, tier)
	g["face"] = _portrait(g, nation + "_" + _face(rng, g))
	g["marks"] = []
	if geared > 0:
		_basic_gear(rng, g, tier, geared, half)
	return g


static func painted(face: String) -> bool:
	return ResourceLoader.exists("res://assets/art/faces/%s.webp" % face)


## Every painted portrait of a type: <nation>_<type>, then _2, _3... New pictures count as soon as they are in the folder.
static func portraits(type: String) -> Array[String]:
	if _painted.has(type):
		return _painted[type]
	var l: Array[String] = []
	for k: int in range(1, PORTRAITS + 1):
		var face: String = type if k == 1 else "%s_%d" % [type, k]
		if painted(face):
			l.append(face)
	_painted[type] = l
	return l


## The best of the best have faces of their own. No dice here: the same person always gets the same picture.
static func _portrait(g: Dictionary, type: String) -> String:
	var l: Array[String] = []
	if int(g["talent"]) >= 5:
		l = portraits("%s_%s" % [g["nation"], "queen" if g["woman"] else "legend"])
	if l.is_empty():
		l = portraits(type)
	return type if l.is_empty() else l[absi((str(g["name"]) + str(g["id"])).hash()) % l.size()]


## Which portrait fits this character (assets/art/faces/<nation>_<type>).
static func _face(rng: Pcg32, g: Dictionary) -> String:
	if g["woman"]:
		return "lioness" if has(g, "blood") or has(g, "leader") or has(g, "rebel") or rng.range_int(0, 1) == 0 else "shadow"
	for p: Array in FACE_OF:
		if p[1].any(func(t: String) -> bool: return has(g, t)):
			return p[0]
	if int(g["age"]) >= 31:
		return "veteran"
	if int(g["age"]) <= 21:
		return "rookie"
	return pick_best(g)


static func pick_best(g: Dictionary) -> String:
	var best: String = "str"
	for s: String in STATS:
		if int(g[s]) > int(g[best]):
			best = s
	return {"str": "brute", "agi": "swift", "end": "stoic", "skl": "cunning"}[best]


static func _basic_gear(rng: Pcg32, g: Dictionary, tier: int, geared: int, half: bool = false) -> void:
	var cd: Dictionary = DB.c()["classes"][g["cls"]]
	if tier == 1 and not half and rng.range_int(1, 100) > geared * 22 - 12:      # the sand pit: mostly fists, sticks and clubs
		if rng.range_int(1, 100) <= 55 + geared * 10:
			g["gear"]["weapon"] = Items.make_pit(rng, 0, Items.pick(rng, ["wraps", "stick", "stick", "cudgel", "stone_hammer", "nail_club"]))
		if rng.range_int(1, 100) <= geared * 20:
			g["gear"]["off"] = Items.make_pit(rng, 0, "board")
	else:
		g["gear"]["weapon"] = Items.make(rng, 0, tier, Items.pick(rng, cd["weapons"]), 1 if has(g, "gold") else 0, half)
		g["gear"]["off"] = Items.make(rng, 0, tier, cd["off"], 0, half)
	if g["gear"].has("weapon"):
		g["habit"] = g["gear"]["weapon"]["type"]
	if geared >= 2:
		for t: String in [cd["helmet"], "cuirass", "manica", "greaves", "gloves", "sandals"]:
			if t != "" and rng.range_int(1, 100) <= (35 if tier > 1 else 5) + geared * 12:
				var it: Dictionary = Items.make(rng, 0, tier, t, 0, half)
				if refuse_reason(g, it) == "":
					g["gear"][Items.slot(it)] = it


static func has(g: Dictionary, id: String) -> bool:
	return id in g["traits"]


static func full_name(g: Dictionary) -> String:
	return g["name"] if g["nick"] == "" else "%s «%s»" % [g["name"], g["nick"]]


## Why this gladiator will not wear the item ("" = fine).
static func refuse_reason(g: Dictionary, it: Dictionary) -> String:
	var s: String = Items.slot(it)
	if s == "helmet" and has(g, "fame"):
		return "شهرت‌طلب است؛ کلاهخود سرش نمی‌کند."
	if s == "body" and has(g, "muscle"):
		return "پهلوون‌نماست؛ زره سینه نمی‌پوشد."
	if s == "weapon" and int(it["rar"]) == 0 and has(g, "gold") and not Items.is_pit(it):
		return "طلادوست است؛ سلاح معمولی دست نمی‌گیرد."
	if it["type"] == "net" and g["cls"] != "retiarius":
		return "فقط رتیاریوس بلد است تور بیندازد."
	return ""


## Good weapons are earned: the crowd has to know the name first. "" = may carry it.
static func unworthy(g: Dictionary, it: Dictionary) -> String:
	var need: int = Items.WORTHY[it["rar"]] if Items.slot(it) == "weapon" else 0
	return "" if int(g["wins"]) >= need else "برای این سلاح باید %d برد داشته باشد (الان %d)." % [need, g["wins"]]


static func overall(g: Dictionary) -> int:
	return (int(g["str"]) + int(g["agi"]) + int(g["end"]) + int(g["skl"])) / 4


static func potential(g: Dictionary) -> int:
	return 45 + int(g["talent"]) * 11


## An animal for the arena, in the same shape as a gladiator so that every screen can show it.
static func beast(rng: Pcg32, id: int, kind: String, tier: int, half: bool = false) -> Dictionary:
	var d: Dictionary = DB.c()["beasts"][kind]
	var k: int = base(tier, half) * rng.range_int(94, 106) / 100
	return {
		"id": id, "beast": kind, "nation": "", "woman": false, "cls": "", "age": 5, "talent": 1, "name": d["name"], "nick": "", "face": "beast_" + kind, "flip": 0,
		"energy": 100, "morale": 60, "loyalty": 100, "pop": 0, "traits": [], "seen": [], "abil": (d["abil"] as Array).duplicate(), "gear": {}, "injury": {}, "scars": 0,
		"wins": 0, "losses": 0, "kills": 0, "lost_to": [], "former": 0, "omen": 0, "off_habit": 0, "habit": "", "wish": "",
		"str": k * int(d["str"]) / 100, "agi": k * int(d["agi"]) / 100, "end": k * int(d["end"]) / 100, "skl": k * int(d["skl"]) / 100,
	}


static func _beast_numbers(g: Dictionary) -> Dictionary:
	var b: Dictionary = DB.c()["beasts"][g["beast"]]
	return {
		"hp": (230 + int(g["end"]) * 7) * int(b["hp"]) / 100, "dmg": maxi(4, (int(g["str"]) * 6 + 40) * int(b["dmg"]) / 1000), "armor": int(g["end"]) * int(b["armor"]) / 100, "block": 0,
		"dodge": int(b["dodge"]) + int(g["agi"]) / 8, "crit": int(b["crit"]), "speed": 100 + int(g["agi"]) / 4, "stamina": 140 + int(g["end"]), "reach": int(b["reach"]), "cd": int(b["cd"]),
		"pierce": 10, "stun": int(b["stun"]), "bleed": int(b["bleed"]), "precise": 4, "survive": 0, "pop": 0, "antinet": 0, "net": 0,
	}


## Fighting numbers shown on the card and used by the battle. Percent values are 0..100.
static func derive(g: Dictionary, smithy: int = 0) -> Dictionary:
	if g.has("beast"):
		return _beast_numbers(g)
	var c: Dictionary = DB.c()
	var cd: Dictionary = c["classes"][g["cls"]]
	var m: Dictionary = cd["mod"]
	var d: Dictionary = {
		"hp": 230 + int(g["end"]) * 7, "dmg": 0, "armor": 0, "block": 4 + int(g["skl"]) / 7 + int(m.get("block", 0)),
		"dodge": 3 + int(g["agi"]) / 5 + int(m.get("dodge", 0)), "crit": 3 + int(g["skl"]) / 9 + int(m.get("crit", 0)),
		"speed": 100 + int(g["agi"]) / 4 + int(m.get("speed", 0)), "stamina": 80 + int(g["end"]), "reach": 13, "cd": 12,
		"pierce": 0, "stun": 0, "bleed": 0, "precise": int(g["skl"]) / 12, "survive": int(g["end"]) / 5, "pop": 0, "antinet": 0, "net": 0,
	}
	d["hp"] = int(d["hp"]) * (100 + int(m.get("hp", 0)) + (10 if has(g, "glutton") else 0)) / 100
	var weight: int = 0
	var wpn: int = 35
	var mult: int = 100 + int(m.get("dmg", 0))
	for s: String in SLOTS:
		if not g["gear"].has(s):
			continue
		var it: Dictionary = g["gear"][s]
		var def: Dictionary = c["items"][it["type"]]
		var p: int = Items.power(it) * (100 + smithy * 2) / 100
		weight += int(def["weight"])
		if s == "weapon":
			wpn = int(def["dmg"]) * p / 100
			d["reach"] = def["reach"]
			d["cd"] = def["cd"]
			if it["type"] in cd["weapons"]:
				mult += 10
			if it["type"] == c["nations"][g["nation"]]["weapon"]:
				mult += 6
			if has(g, "gold") and int(it["rar"]) >= 2:
				mult += 10
			if has(g, "obsessive"):
				mult += -20 if int(g["off_habit"]) > 0 else 8
		else:
			d["armor"] += int(def.get("armor", 0)) * p / 100
			d["block"] += int(def.get("block", 0)) + (3 if s == "off" and it["type"] == cd["off"] else 0)
			d["net"] += int(def.get("net", 0))
		for k: String in ["pierce", "stun", "crit", "bleed", "dodge"]:
			d[k] += int(def.get(k, 0))
		for perk: String in it["perks"]:
			var pd: Dictionary = c["perks"][perk]
			for k: String in ["bleed", "pierce", "stun", "crit", "speed", "precise", "dodge", "stamina", "pop", "antinet", "block", "survive"]:
				d[k] += int(pd.get(k, 0))
	d["dodge"] = maxi(0, int(d["dodge"]) - maxi(0, weight - int(g["str"]) / 5))
	for k: String in g.get("marks", []):                # trophies of the hunt
		for v: String in c["marks"][k]["gives"]:
			var by: int = c["marks"][k]["gives"][v]
			if v == "dmg":
				mult += by
			elif v == "hp":
				d["hp"] = int(d["hp"]) * (100 + by) / 100
			else:
				d[v] += by
	for id: String in Gift.gifts(g):                   # what luck gave him, good or bad
		var n: Dictionary = Gift.ALL[id][3]
		for v: String in n:
			if v == "dmg":
				mult += n[v]
			elif v == "hp":
				d["hp"] = int(d["hp"]) * (100 + int(n[v])) / 100
			elif d.has(v):
				d[v] += n[v]
	for v: String in ["armor", "block", "dodge", "crit", "precise"]:
		d[v] = maxi(0, int(d[v]))
	for t: Array in [["oath", 8], ["rebel", 10], ["blood", 10]]:
		if has(g, t[0]):
			mult += t[1]
	if has(g, "coward"):
		d["dodge"] += 6
	match str(g["injury"].get("part", "")):
		"arm": mult -= 15
		"leg": d["dodge"] = int(d["dodge"]) / 2
		"rib": d["hp"] = int(d["hp"]) * 80 / 100
		"head": d["block"] = int(d["block"]) * 60 / 100
	if int(d["dodge"]) > 45:                         # nobody is made of air: above 45 only half counts, 60 is the end
		d["dodge"] = mini(60, 45 + (int(d["dodge"]) - 45) / 2)
	d["dmg"] = maxi(4, (wpn + int(g["str"]) * 3) * mult / 1000)
	return d


## One number to compare fighters (cards, matchmaking, prices).
static func power(g: Dictionary, smithy: int = 0) -> int:
	var d: Dictionary = derive(g, smithy)
	var ehp: float = float(d["hp"]) * (100.0 + float(d["armor"])) / 100.0 * 100.0 / (100.0 - minf(70.0, float(d["block"]) * 0.7 + float(d["dodge"])))
	var dps: float = float(d["dmg"]) * float(d["speed"]) / float(d["cd"]) / 10.0 * (100.0 + float(d["crit"])) / 100.0
	return int(sqrt(ehp * dps) * 0.63)


## What he is worth, made of parts so that the player can see why: [text, coins]
static func worth(g: Dictionary) -> Array:
	var o: int = overall(g)
	var l: Array = [
		["قدرت پایه %d" % o, o * o / 5],
		["استعداد %d ستاره" % g["talent"], int(g["talent"]) * 8 + o * o / 5 * TALENT_PRICE[clampi(int(g["talent"]), 1, 5) - 1] / 100],
		["محبوبیت و شهرت", int(g["pop"]) + (Renown.of(g) - 1) * (8 + o / 4)],
	]
	var v: int = 0
	for x: Array in l:
		v += int(x[1])
	var k: int = v * (Gift.factor(g) - 100) / 100
	l.append(["قابلیت‌ها و جای خالی", k])
	var soul: int = 0
	for id: String in g["traits"]:
		if id in g["seen"]:
			soul += {"good": 5, "bad": -5}.get(DB.trait_def(id)["kind"], 0)
	l.append(["اخلاق", (v + k) * soul / 100])
	v += k + (v + k) * soul / 100
	if int(g["age"]) > 28:
		l.append(["سن %d" % g["age"], v * maxi(30, 100 - (int(g["age"]) - 28) * 9) / 100 - v])
	return l.filter(func(x: Array) -> bool: return int(x[1]) != 0)


static func value(g: Dictionary) -> int:
	var v: int = 0
	for x: Array in worth(g):
		v += int(x[1])
	return maxi(25, v)
