class_name Items
extends RefCounted
## Weapons and armour. An item is a plain Dictionary so it can be saved and sent to a server.

const TIER_POWER: Array[int] = [100, 145, 200, 265, 340]
const TIER_PRICE: Array[int] = [45, 110, 240, 480, 900]
const RARITY_W: Array = [[700, 220, 70, 10], [610, 270, 104, 16], [510, 325, 143, 22], [420, 370, 180, 30], [330, 390, 243, 37]]


## tier: 1..5. Shops only sell the tier of the player's league.
static func make(rng: Pcg32, id: int, tier: int, type: String = "", min_rarity: int = 0) -> Dictionary:
	var c: Dictionary = DB.c()
	if type == "":
		type = pick(rng, c["items"].keys())
	var rarity: int = maxi(min_rarity, weighted(rng, RARITY_W[tier - 1]))
	var weapon: bool = c["items"][type]["slot"] == "weapon"
	var pool: Array = []
	for p: String in c["perks"]:
		var slot: String = c["perks"][p]["slot"]
		if slot == "any" or (slot == "weapon") == weapon:
			pool.append(p)
	rng.shuffle(pool)
	return {
		"id": id, "type": type, "tier": tier, "rar": rarity,
		"mat": pick(rng, c["materials"][tier - 1]), "maker": pick(rng, c["makers"][tier - 1]),
		"pow": TIER_POWER[tier - 1] * int(c["rarities"][rarity]["mult"]) * rng.range_int(94, 106) / 10000,
		"perks": pool.slice(0, int(c["rarities"][rarity]["perks"])),
	}


static func name(it: Dictionary) -> String:
	return "%s %s" % [DB.item_def(it["type"])["name"], it["mat"]]


static func slot(it: Dictionary) -> String:
	return DB.item_def(it["type"])["slot"]


static func price(it: Dictionary) -> int:
	var d: Dictionary = DB.item_def(it["type"])
	var size: int = 100 if d["slot"] == "weapon" else 45 + int(d.get("armor", 0)) * 2 / 3
	return TIER_PRICE[it["tier"] - 1] * int(DB.c()["rarities"][it["rar"]]["price"]) * size / 10000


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
