class_name Items
extends RefCounted
## Weapons and armour. An item is a plain Dictionary so it can be saved and sent to a server.

const TIER_POWER: Array[int] = [100, 145, 200, 265, 340]
## A real weapon is the big dream of every league: days of prize money. Armour pieces are the small steps before it.
## Gear of the upper league of a grade: stronger and dearer by this much.
const HALF: int = 116
const HALF_PRICE: int = 135
const WEAPON_PRICE: Array[int] = [150, 390, 690, 1150, 1850]
const ARMOR_PRICE: Array[int] = [75, 145, 245, 400, 640]
## Career wins a gladiator needs before they may carry a weapon of this rarity. Cannot be bought.
const WORTHY: Array[int] = [0, 2, 6, 12]
const PIT: Array[String] = ["wraps", "stick", "cudgel", "stone_hammer", "nail_club", "board"]
const RARITY_W: Array = [[700, 220, 70, 10], [610, 270, 104, 16], [510, 325, 143, 22], [420, 370, 180, 30], [330, 390, 243, 37]]


## tier: 1..5. Shops only sell the tier of the player's league.
static func make(rng: Pcg32, id: int, tier: int, type: String = "", min_rarity: int = 0, half: bool = false) -> Dictionary:
	var c: Dictionary = DB.c()
	if type == "":
		type = pick(rng, c["items"].keys().filter(func(t: String) -> bool: return not (t in PIT)))
	var rarity: int = maxi(min_rarity, weighted(rng, RARITY_W[tier - 1]))
	var weapon: bool = c["items"][type]["slot"] == "weapon"
	var pool: Array = []
	for p: String in c["perks"]:
		var slot: String = c["perks"][p]["slot"]
		if slot == "any" or (slot == "weapon") == weapon:
			pool.append(p)
	rng.shuffle(pool)
	var it: Dictionary = {
		"id": id, "type": type, "tier": tier, "rar": rarity,
		"mat": pick(rng, (c["materials"][tier - 1] as Array).slice(2) if half else (c["materials"][tier - 1] as Array).slice(0, 2)), "maker": pick(rng, c["makers"][tier - 1]),
		"pow": TIER_POWER[tier - 1] * int(c["rarities"][rarity]["mult"]) * rng.range_int(94, 106) / 10000,
		"perks": pool.slice(0, int(c["rarities"][rarity]["perks"])),
	}
	if half:
		it["half"] = true
		it["pow"] = int(it["pow"]) * HALF / 100
	return it


## Home-made things of the poorest league: no tiers, no perks, and they break.
static func make_pit(rng: Pcg32, id: int, type: String = "") -> Dictionary:
	if type == "":
		type = pick(rng, PIT)
	return {"id": id, "type": type, "tier": 1, "rar": 0, "mat": pick(rng, DB.c()["pit_materials"]), "maker": "دست‌ساز", "pow": rng.range_int(94, 106), "perks": []}


static func is_pit(it: Dictionary) -> bool:
	return it["type"] in PIT


## 0..100. Things that were never used have no "dur" yet.
static func dur(it: Dictionary) -> int:
	return int(it.get("dur", 100))


## Strength of the item in its present state.
static func power(it: Dictionary) -> int:
	var w: int = dur(it)
	return int(it["pow"]) * (100 if w >= 40 else 60 + w) / 100


static func repair_cost(it: Dictionary) -> int:
	return 0 if is_pit(it) else ceili(price(it) * (100 - dur(it)) / 350.0)


static func name(it: Dictionary) -> String:
	return "%s %s" % [DB.item_def(it["type"])["name"], it["mat"]]


static func slot(it: Dictionary) -> String:
	return DB.item_def(it["type"])["slot"]


static func price(it: Dictionary) -> int:
	var d: Dictionary = DB.item_def(it["type"])
	if d.has("pit"):
		return d["pit"]
	var base: int = WEAPON_PRICE[it["tier"] - 1] if d["slot"] == "weapon" else ARMOR_PRICE[it["tier"] - 1] * (45 + int(d.get("armor", 0))) / 80
	return base * (HALF_PRICE if it.get("half", false) else 100) / 100 * int(DB.c()["rarities"][it["rar"]]["price"]) / 100


static func weighted(rng: Pcg32, weights: Array) -> int:
	var total: int = 0
	for w: int in weights:
		total += w
	var r: int = rng.range_int(0, total - 1)
	for i: int in weights.size():
		r -= weights[i]
		if r < 0:
			return i
	return 0


static func pick(rng: Pcg32, arr: Array) -> Variant:
	return arr[rng.range_int(0, arr.size() - 1)]
