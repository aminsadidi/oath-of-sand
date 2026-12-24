extends SceneTree
## The heavy test: many schools with owners of six kinds play for years; every day the whole save is checked.
## -- <first seed> <players> <seasons> <seconds at most>     prints "S {json}" for every season and "BAD ..." for every broken rule

const KINDS: Array[String] = ["clever", "routine", "lazy", "reckless", "payer", "chaos"]
var _bad: Dictionary = {}
var _rich: bool = false              ## spends diamonds on things and men too
var _kinds: Array = KINDS


func _init() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	if a.size() > 4:                       # e.g. "use0,use600,swap600,purse600": how diamonds are spent and how many a season
		_kinds = a[4].split(",")
	var end: int = Time.get_ticks_msec() + int(a[3]) * 1000
	for p: int in int(a[1]):
		if Time.get_ticks_msec() > end:
			break
		_life(int(a[0]) + p, int(a[2]), end)
	print("DONE ", int(a[0]))
	quit()


func _life(seed_value: int, seasons: int, end: int) -> void:
	var kind: String = _kinds[seed_value % _kinds.size()]
	var g: Game = Game.start("مدرسه %d" % seed_value, seed_value % 5, seed_value % 7, seed_value * 7907)
	var r: Pcg32 = Pcg32.new(seed_value * 31 + 5)
	for z: int in seasons:
		var t0: int = Time.get_ticks_msec()
		if t0 > end:
			return
		var row: Dictionary = {"seed": seed_value, "kind": kind, "season": z + 1, "lg": g.s["league"], "edict": Edict.now(g), "wins": 0, "fights": 0, "vs": [[0, 0], [0, 0], [0, 0]], "broke": 0, "missions": 0, "bouts": 0, "tac": {}, "gap": 0.0}
		var hall: int = g.s["hall"].size()
		if kind.begins_with("swap"):
			g.s["gems"] = int(g.s["gems"]) + int(kind)
			Exchange.to_coins(g, int(kind))
		elif kind.begins_with("purse"):       # the same money spent on coins at once
			g.s["coins"] = int(g.s["coins"]) + g.money(int(kind) * 11)
		elif kind.begins_with("use"):
			g.s["gems"] = int(g.s["gems"]) + int(kind)
		for d: int in Game.DAYS:
			_day(g, kind, r, row)
			var pair: Array = g.my_pair()
			if not g.is_played(pair) and g.can_field():
				var me: int = pair.find(0)
				var b: Battle = g.make_battle(pair)
				var pw: Array = [0.0, 0.0]
				for u: Battle.Unit in b.units:
					pw[u.side] += Glad.power(u.g)
				row["gap"] += pw[me] / maxf(1.0, pw[1 - me])
				b.run_all()
				g.apply_battle(pair, b, g.verdict(b))
				var v: Array = row["vs"][Tactic.versus(b.tac_first[me], b.tac_first[1 - me]) + 1]
				v[1] += 1
				v[0] += int(b.winner == me)
				row["wins"] += int(b.winner == me)
				row["fights"] += 1
				if kind.right(1).is_valid_int():
					_camps(g)
				row["tac"][b.tac_first[1 - me]] = int(row["tac"].get(b.tac_first[1 - me], 0)) + 1
			g.end_day()
			row["broke"] += int(int(g.s["coins"]) <= 0)
			_check(g, seed_value)
		var raw: PackedByteArray = var_to_bytes(g.to_save())
		var twin: Game = Game.from_save(bytes_to_var(raw))
		if var_to_bytes(twin.to_save()) != raw:
			_say("save differs after loading", seed_value, g)
		g = twin                                   # play on from the loaded one, as after a restart
		var e: Dictionary = g.s["season_end"]
		g.s["season_end"] = {}
		g.s.erase("cup_won")
		row.merge({"rank": e["rank"], "new": e["new"], "aim": e["aim"]["ok"], "cup": e["cup"], "coins": g.s["coins"], "gems": g.s["gems"], "fame": g.s["fame"], "team": g.s["glads"].size(), "dead": g.s["hall"].slice(0, maxi(0, g.s["hall"].size() - hall)).filter(func(h: Dictionary) -> bool: return h["why"] == "dead").size(),
			"books": g.s["books"]["last"], "kb": raw.size() / 1024, "ms": (Time.get_ticks_msec() - t0) / Game.DAYS, "scroll": g.s["bag"]["scroll"], "vial": g.s["bag"]["vial"], "arena": Venue.mine(g),
			"power": g.s["glads"].map(func(x: Dictionary) -> int: return Glad.power(x)).max() if not g.s["glads"].is_empty() else 0, "mem": OS.get_static_memory_usage() / 1048576})
		print("S ", JSON.stringify(row))


func _say(what: String, seed_value: int, g: Game) -> void:
	_bad[what] = int(_bad.get(what, 0)) + 1
	if int(_bad[what]) <= 3:
		print("BAD ", what, " | seed ", seed_value, " season ", g.s["season"], " day ", g.s["sday"])


# ------------------------------------------------------------------ how they play

func _day(g: Game, kind: String, r: Pcg32, row: Dictionary) -> void:
	_rich = kind.right(1).is_valid_int()
	for k: int in 4:
		for x: Dictionary in Quest.open(g):
			row["missions"] += int(not Quest.claim(g, x["n"]).is_empty())
	if kind == "payer" and not g.s["road"]["gold"]:
		Store.deliver(g, "road")
	for lane: int in 2:
		for i: int in Road.at(g):
			Road.take(g, lane, i)
	if not g.s["event"].is_empty() and kind != "lazy":
		g.choose_event(r.range_int(0, g.event_def()["choices"].size() - 1))
	if kind == "chaos":
		_chaos(g, r)
		return
	for x: Dictionary in g.s["glads"].duplicate():
		if g.promise_due(x):
			g.free_glad(x)
	_hire(g)
	if kind == "lazy":
		g.auto_lineup()
		return
	_shop(g)
	if kind.begins_with("use") or kind.begins_with("swap") or kind.begins_with("purse") or kind.begins_with("turn"):
		_use(g)
	if kind.begins_with("turn") and int(g.s["coins"]) > g.money(900):       # spare coins become diamonds
		Exchange.to_gems(g, Exchange.most(g) / 4)
	var tired: int = 20 if kind == "reckless" else 45
	var n: int = 0
	for x: Dictionary in g.s["glads"]:
		x["train"] = Glad.STATS[(n + int(g.s["day"])) % 4] if int(x["energy"]) > tired else "rest"
		x["taper"] = kind == "clever"
		n += 1
	if kind in ["payer", "clever"]:
		for x: Dictionary in g.s["glads"]:
			if Gift.room(x) > 0 and g.vow_cost(x) * 3 < int(g.s["gems"]):
				g.vow(x)
	if kind == "payer":
		for id: int in g.sent():
			if int(g.glad(id)["energy"]) < 60:
				Road.drink(g, g.glad(id))
		for x: Dictionary in g.s["glads"]:
			if not x["injury"].is_empty() and g.heal_cost(x) * 3 < int(g.s["gems"]):
				g.heal_now(x)
	g.auto_lineup()
	var pair: Array = g.my_pair()
	if kind in ["clever", "payer"] or kind.right(1).is_valid_int():              # answers the habit of the rival, as the scout advises
		g.s["tac"] = Tactic.beaten_by(Tactic.usual(Tactic.past(g, int(g.party(pair[1 - pair.find(0)])["id"]))))
	elif kind == "routine":
		g.s["tac"] = "wall"
	else:
		g.s["tac"] = "rush"
	var was: int = Bout.ready(g).size()
	if was > (0 if kind == "reckless" else 1):
		row["bouts"] += _bout(g, kind == "reckless")


func _hire(g: Game) -> void:
	while g.s["glads"].size() < mini(6, g.capacity()):
		var best: int = -1
		for i: int in g.s["market"].size():
			if int(g.s["market"][i]["price"]) <= int(g.s["coins"]) and Trade.need(g, g.s["market"][i]["g"]) == 0 and (best < 0 or Glad.power(g.s["market"][i]["g"]) > Glad.power(g.s["market"][best]["g"])):
				best = i
		if best < 0 and _rich:
			for i: int in g.s["market"].size():
				if Exchange.direct(g, g.s["market"][i]["price"], true) + 20 <= int(g.s["gems"]) and Trade.need(g, g.s["market"][i]["g"]) == 0 and (best < 0 or Glad.power(g.s["market"][i]["g"]) > Glad.power(g.s["market"][best]["g"])):
					best = i
			if best < 0 or g.buy_glad(best, true) != "":
				return
			continue
		if best < 0 or g.buy_glad(best) != "":
			return


## Diamonds for what they are meant for: healing, building, camps, fresh goods and people.
func _use(g: Game) -> void:
	var keep: int = 40
	for x: Dictionary in g.s["glads"]:
		if not x["injury"].is_empty() and g.heal_cost(x) + keep < int(g.s["gems"]):
			g.heal_now(x)
	if not g.s["work"].is_empty() and int(g.s["work"]["days"]) * int(Game.COST["build"]) + keep < int(g.s["gems"]):
		g.finish_build()
	for x: Dictionary in g.s["glads"]:
		if Gift.room(x) > 0 and g.vow_cost(x) + keep < int(g.s["gems"]):
			g.vow(x)
	var n: int = 0
	while n < 6 and int(g.s["gems"]) > keep + 60 and int(g.s["coins"]) > g.money(300):
		n += 1
		if n % 3 == 0:
			g.refresh_market()
			_hire(g)
		else:
			g.refresh_shop()
			_shop(g)


## After the fight the rested ones train hard, and diamonds end it the same evening.
func _camps(g: Game) -> void:
	var l: Array = g.s["glads"].filter(func(x: Dictionary) -> bool: return int(x["energy"]) >= 65 and x["injury"].is_empty())
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Glad.power(a) > Glad.power(b))
	for x: Dictionary in l.slice(0, 5):
		if int(g.s["gems"]) < 40 or int(g.s["coins"]) < g.money(150) or Glad.overall(x) >= Glad.potential(x):
			continue
		if g.start_camp(x, Glad.STATS[int(g.s["day"]) % 4]) == "":
			g.finish_camp(x)


func _shop(g: Game) -> void:
	if g.s["glads"].size() >= 6:
		var worst: Dictionary = g.s["glads"][0]
		for x: Dictionary in g.s["glads"]:
			if Glad.power(x) < Glad.power(worst):
				worst = x
		if int(worst.get("sale", 0)) == 0:
			g.list_for_sale(worst, Glad.value(worst))
	if g.repair_cost() < int(g.s["coins"]) / 3:
		g.repair_all()
	for id: int in g.sent():
		g.auto_equip(g.glad(id))
	for it: Dictionary in g.s["shop"].duplicate():
		var hole: bool = g.sent().any(func(id: int) -> bool:
			var gear: Dictionary = g.glad(id)["gear"]
			return not gear.has(Items.slot(it)) or Items.power(gear[Items.slot(it)]) * int(DB.item_def(gear[Items.slot(it)]["type"]).get("dmg", 100)) < Items.power(it) * int(DB.item_def(it["type"]).get("dmg", 100)) * 9 / 10)
		if hole and Items.price(it) < int(g.s["coins"]) * (90 if Items.slot(it) == "weapon" else 45) / 100:
			g.buy_item(it["id"])
			for id: int in g.sent():
				g.auto_equip(g.glad(id))
		elif hole and _rich and Exchange.direct(g, Items.price(it)) + 20 <= int(g.s["gems"]):
			g.buy_item(it["id"], true)
			for id: int in g.sent():
				g.auto_equip(g.glad(id))
	for it: Dictionary in g.s["items"].duplicate():
		if g.s["items"].size() > 6:
			g.sell_item(it["id"])
	if Doctor.left(g) == 0 and int(g.s["coins"]) > g.money(250):
		for i: int in [2, 1, 0]:
			if Doctor.hire(g, i) == "":
				break
	if int(g.s["coins"]) > g.money(400):
		g.build(["yard", "arena", "infirmary", "smithy", "kitchen", "barracks"][int(g.s["day"]) % 6])


func _bout(g: Game, wild: bool) -> int:
	var l: Array = Bout.ready(g).filter(func(x: Dictionary) -> bool: return wild or int(x["energy"]) > 70 and x["injury"].is_empty())
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Glad.power(a) > Glad.power(b))
	var defs: Array = Bout.list().filter(func(d: Dictionary) -> bool: return Bout.open(g, d) and d["id"] != "own" and Bout.cost(g, d) * (1 if wild else 3) < int(g.s["coins"]))
	if l.is_empty() or defs.is_empty() or Bout.done_today(g):
		return 0
	var d: Dictionary = defs[int(g.s["day"]) % defs.size()]
	var b: Battle = Bout.battle(g, d, l.slice(0, int(d["max"])))
	b.open()
	while b.winner < 0:
		b.step()
		if b.round_over and b.winner < 0:
			var hp: float = 0.0
			for u: Battle.Unit in b.alive(0):
				hp += u.hp / u.max_hp
			if b.wave_won() and hp < 1.1 and not wild:
				b.order(0, "yield")
			else:
				b.next_round()
	Bout.apply(g, d, b, g.verdict(b))
	return 1


## Presses everything in any order with any argument.
func _chaos(g: Game, r: Pcg32) -> void:
	for n: int in r.range_int(3, 25):
		if g.s["glads"].is_empty():
			_hire(g)
			if g.s["glads"].is_empty():
				return
		var x: Dictionary = Items.pick(r, g.s["glads"])
		match r.range_int(0, 27):
			0: g.buy_glad(r.range_int(0, maxi(0, g.s["market"].size() - 1))) if not g.s["market"].is_empty() else null
			1: g.buy_item(Items.pick(r, g.s["shop"])["id"]) if not g.s["shop"].is_empty() else null
			2: g.sell_item(Items.pick(r, g.s["items"])["id"]) if not g.s["items"].is_empty() else null
			3: g.equip(x, Items.pick(r, g.s["items"])["id"]) if not g.s["items"].is_empty() else null
			4: g.unequip(x, Items.pick(r, Glad.SLOTS))
			5: g.auto_equip(x)
			6: g.start_camp(x, Items.pick(r, Glad.STATS))
			7: g.finish_camp(x)
			8: g.heal_now(x)
			9: g.give_bonus(x)
			10: g.promise_freedom(x)
			11: g.break_promise(x)
			12: g.free_glad(x) if g.promise_due(x) else null
			13: g.make_trainer(x) if g.can_be_trainer(x) == "" else null
			14: g.list_for_sale(x, Glad.value(x) * r.range_int(40, 160) / 100)
			15: g.build(Items.pick(r, g.s["build"].keys()))
			16: g.finish_build()
			17: g.repair_all()
			18: g.s["tac"] = Items.pick(r, Tactic.RING)
			19: g.place(r.range_int(0, maxi(0, g.s["lineup"].size() - 1)), Items.pick(r, [0, x["id"]]))
			20: Doctor.hire(g, r.range_int(0, 2))
			21: Road.drink(g, x)
			22: _bout(g, true)
			23: x["train"] = Items.pick(r, Glad.STATS + ["rest"])
			24: x["taper"] = r.range_int(0, 1) == 1
			25: g.give_up() if r.range_int(1, 12) == 1 else null
			26:
				if not Shady.now(g).is_empty():
					Shady.buy(g, r.range_int(0, 3))
			27:
				var bet: Dictionary = Patron.now(g)
				if not bet.is_empty():
					bet["on"] = true


# ------------------------------------------------------------------ rules that must hold every single day

func _check(g: Game, sd: int) -> void:
	var s: Dictionary = g.s
	var ids: Dictionary = {}
	for k: String in ["coins", "gems", "fame"]:
		if int(s[k]) < 0:
			_say(k + " below zero", sd, g)
	for k: String in ["scroll", "vial"]:
		if int(s["bag"][k]) < 0:
			_say(k + " below zero", sd, g)
	if s["glads"].size() > g.capacity() + 1:
		_say("too many people", sd, g)
	for x: Dictionary in s["glads"]:
		if ids.has(x["id"]):
			_say("same id twice", sd, g)
		ids[x["id"]] = true
		for k: String in ["energy", "morale", "loyalty", "pop"] + Glad.STATS:
			if int(x[k]) < 0 or int(x[k]) > 100:
				_say(k + " out of 0..100", sd, g)
		for slot: String in x["gear"]:
			var it: Dictionary = x["gear"][slot]
			if Items.slot(it) != slot:
				_say("thing in the wrong slot", sd, g)
			if int(it["id"]) != 0 and ids.has("i%s" % it["id"]):
				_say("thing exists twice", sd, g)
			ids["i%s" % it["id"]] = true
		var d: Dictionary = Glad.derive(x)
		if int(d["hp"]) <= 0 or int(d["dmg"]) <= 0 or int(d["speed"]) <= 0 or int(d["dodge"]) > 70:
			_say("strange numbers", sd, g)
		if Gift.used(x) > Gift.places(x) or Gift.places(x) > 7:
			_say("too many abilities", sd, g)
	for it: Dictionary in s["items"]:
		if ids.has("i%s" % it["id"]):
			_say("thing exists twice", sd, g)
		ids["i%s" % it["id"]] = true
	for id: int in s["lineup"]:
		if id != 0 and g.glad(id).is_empty():
			_say("ghost in the line-up", sd, g)
	if s["teams"].size() != 10:
		_say("not ten teams", sd, g)
	for t: Dictionary in s["teams"].slice(1):
		if t["glads"].size() < 5:
			_say("rival with less than five people", sd, g)
	if g.my_pair().is_empty():
		_say("no fight today", sd, g)
	if Quest.open(g).size() != 3:
		_say("not three missions", sd, g)
	if int(s["league"]) < 1 or int(s["league"]) > Game.LAST:
		_say("league out of range", sd, g)
	for k: String in s["bonds"]:
		if absi(int(s["bonds"][k])) > 100:
			_say("bond out of range", sd, g)
	var sum: int = 0
	Books.note(g, "other")
	for k: String in s["books"]["now"]:
		sum += int(s["books"]["now"][k])
		if not Books.KINDS.has(k):
			_say("unknown kind in the books", sd, g)
