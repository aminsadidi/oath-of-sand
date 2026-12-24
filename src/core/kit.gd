class_name Kit
extends RefCounted
## Weapons, armour and clothes: the stall of the day, the store room, wearing, wear and repair.


static func stock_shop(g: Game) -> void:
	g.s["shop"] = []
	var pit: int = 3 if g.tier() == 1 else 1 if g.tier() == 2 else 0
	for i: int in pit:
		g.s["shop"].append(Items.make_pit(g.rng, g._id()))
	for i: int in 6 - pit / 2:      # one real weapon a day, the rest is clothing, armour and shields
		g.s["shop"].append(Items.make(g.rng, g._id(), g.tier(), Items.pick(g.rng, Game.WEAPONS if i == 0 else Game.WEAR), 0, g.half()))


static func refresh_shop(g: Game) -> String:
	if not g.pay_gems(Game.COST["shop"]):
		return Game.POOR
	stock_shop(g)
	return ""


static func buy_item(g: Game, id: int, with_gems: bool = false) -> String:
	for it: Dictionary in g.s["shop"]:
		if int(it["id"]) == id:
			if with_gems:
				if not g.pay_gems(Exchange.direct(g, Items.price(it))):
					return Game.POOR
			elif not g.pay(Items.price(it), "buy"):
				return "سکه کافی نیست."
			g.s["shop"].erase(it)
			g.s["items"].append(it)
			Fate.mark(g, "buy")
			return ""
	return "فروخته شده."


static func sell_price(g: Game, it: Dictionary) -> int:
	var v: int = Items.price(it) * (10 + Items.dur(it) / 4) / 100
	if it.has("hot"):                      # everybody knows where such things come from
		return v / 2
	return v * (3 if Edict.is_on(g, "iron") else 2) / 2


static func sell_item(g: Game, id: int) -> void:
	for it: Dictionary in g.s["items"]:
		if int(it["id"]) == id:
			Books.note(g, "other")
			g.s["coins"] = int(g.s["coins"]) + sell_price(g, it)
			Books.note(g, "sale")
			g.s["items"].erase(it)
			Fate.mark(g, "sell")
			return


static func equip(g: Game, man: Dictionary, item_id: int) -> String:
	var it: Dictionary = {}
	for x: Dictionary in g.s["items"]:
		if int(x["id"]) == item_id:
			it = x
	if it.is_empty():
		return "این وسیله پیدا نشد."
	var no: String = Glad.refuse_reason(man, it)
	if no == "":
		no = Glad.unworthy(man, it)
	if no != "":
		return no
	var slot: String = Items.slot(it)
	g.s["items"].erase(it)
	if man["gear"].has(slot):
		_stash(g, man["gear"][slot])
	man["gear"][slot] = it
	if slot == "weapon":
		if Glad.has(man, "obsessive") and man["habit"] != "" and man["habit"] != it["type"]:
			man["off_habit"] = 2
		if man["habit"] == it["type"]:
			man["off_habit"] = 0
		elif not Glad.has(man, "obsessive"):
			man["habit"] = it["type"]
		for o: Dictionary in g.s["glads"]:
			if o != man and Glad.has(o, "jealous") and int(o["gear"].get("weapon", {}).get("pow", 0)) < int(it["pow"]) and int(o.get("envy", 0)) != int(g.s["day"]):
				o["envy"] = g.s["day"]
				g.change(o, "loyalty", -4)
	Fate.mark(g, "wear")
	return ""


static func unequip(g: Game, x: Dictionary, slot: String) -> void:
	if x["gear"].has(slot):
		_stash(g, x["gear"][slot])
		x["gear"].erase(slot)


## Best gear from the store room for one gladiator.
static func auto_equip(g: Game, x: Dictionary) -> int:
	var done: int = 0
	for slot: String in Glad.SLOTS:
		var best: Dictionary = {}
		var now: int = Glad.power(x)
		var old: Variant = x["gear"].get(slot)
		for it: Dictionary in g.s["items"]:
			if Items.slot(it) != slot or Glad.refuse_reason(x, it) != "" or Glad.unworthy(x, it) != "":
				continue
			if slot == "weapon" and Glad.has(x, "obsessive") and x["habit"] != "" and it["type"] != x["habit"] and not Items.is_pit(it):
				continue
			x["gear"][slot] = it
			var p: int = Glad.power(x)
			if p > now:
				now = p
				best = it
		if old == null:
			x["gear"].erase(slot)
		else:
			x["gear"][slot] = old
		if not best.is_empty():
			equip(g, x, best["id"])
			done += 1
	return done


static func drop_refused(g: Game, x: Dictionary) -> void:
	for slot: String in x["gear"].keys():
		if Glad.refuse_reason(x, x["gear"][slot]) != "":
			unequip(g, x, slot)


static func _strip(g: Game, x: Dictionary) -> void:
	for slot: String in x["gear"].keys():
		unequip(g, x, slot)


static func _stash(g: Game, it: Dictionary) -> void:
	if int(it["id"]) == 0:
		it["id"] = g._id()
	g.s["items"].append(it)


## Every fight wears gear down. Home-made things break, real ones only get weak until the smith fixes them.
static func wear(g: Game, x: Dictionary, notes: Array) -> void:
	for slot: String in x["gear"].keys():
		var it: Dictionary = x["gear"][slot]
		var bad: String = Shady.reveal(it, x["name"])
		if bad != "":
			notes.append(bad)
			continue
		var pit: bool = Items.is_pit(it)
		it["dur"] = maxi(0, Items.dur(it) - g.rng.range_int(5, 9) - (6 if pit else 0))
		if pit and int(it["dur"]) == 0:
			x["gear"].erase(slot)
			notes.append("%s در دست %s شکست!" % [Items.name(it), x["name"]])


static func repair_cost(g: Game) -> int:
	var n: int = 0
	for x: Dictionary in g.s["glads"]:
		for slot: String in x["gear"]:
			n += Items.repair_cost(x["gear"][slot])
	return n * (100 - int(g.s["build"]["smithy"]) * 8) / 100 * (2 if Edict.is_on(g, "iron") else 1)


static func repair_all(g: Game) -> String:
	if not g.pay(repair_cost(g), "build"):
		return "سکه کافی نیست."
	for x: Dictionary in g.s["glads"]:
		for slot: String in x["gear"]:
			if not Items.is_pit(x["gear"][slot]):
				x["gear"][slot]["dur"] = 100
	return ""
