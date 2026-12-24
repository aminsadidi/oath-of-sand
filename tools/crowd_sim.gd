extends SceneTree
## The heavy test: many schools with owners of six kinds play for years; every day the whole save is checked.
## -- <first seed> <players> <seasons> <seconds at most>     prints "S {json}" for every season and "BAD ..." for every broken rule

const RULES: GDScript = preload("res://tools/rules.gd")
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
			g.s["coins"] = int(g.s["coins"]) + g.money(int(kind) * 9)
		elif kind.begins_with("use"):
			g.s["gems"] = int(g.s["gems"]) + int(kind)
		for d: int in Game.DAYS:
			_day(g, kind, r, row)
			var pair: Array = g.my_pair()
			if not g.is_played(pair) and Field.can_field(g):
				var me: int = pair.find(0)
				var b: Battle = Field.make_battle(g, pair)
				var pw: Array = [0.0, 0.0]
				for u: Battle.Unit in b.units:
					pw[u.side] += Glad.power(u.g)
				row["gap"] += pw[me] / maxf(1.0, pw[1 - me])
				b.run_all()
				Field.apply_battle(g, pair, b, Field.verdict(g, b))
				var v: Array = row["vs"][Tactic.versus(b.tac_first[me], b.tac_first[1 - me]) + 1]
				v[1] += 1
				v[0] += int(b.winner == me)
				row["wins"] += int(b.winner == me)
				row["fights"] += 1
				if kind.right(1).is_valid_int():
					_camps(g)
				row["tac"][b.tac_first[1 - me]] = int(row["tac"].get(b.tac_first[1 - me], 0)) + 1
			Night.end_day(g)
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
			"books": g.s["books"]["last"], "kb": raw.size() / 1024, "save": hash(raw), "ms": (Time.get_ticks_msec() - t0) / Game.DAYS, "scroll": g.s["bag"]["scroll"], "vial": g.s["bag"]["vial"], "arena": Venue.mine(g),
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
		Event.choose(g, r.range_int(0, Event.def(g)["choices"].size() - 1))
	if kind == "chaos":
		_chaos(g, r)
		return
	for x: Dictionary in g.s["glads"].duplicate():
		if Roster.promise_due(g, x):
			Roster.free_glad(g, x)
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
			if Gift.room(x) > 0 and Roster.vow_cost(g, x) * 3 < int(g.s["gems"]):
				Roster.vow(g, x)
	if kind == "payer":
		for id: int in g.sent():
			if int(g.glad(id)["energy"]) < 60:
				Road.drink(g, g.glad(id))
		for x: Dictionary in g.s["glads"]:
			if not x["injury"].is_empty() and Doctor.heal_cost(g, x) * 3 < int(g.s["gems"]):
				Doctor.heal_now(g, x)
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
			var o: Dictionary = g.s["market"][i]
			if Trade.afford(g, o) and Trade.need(g, o["g"]) == 0 and (best < 0 or Glad.power(o["g"]) > Glad.power(g.s["market"][best]["g"])):
				best = i
		if best < 0 or Trade.buy(g, best) != "":
			return


func _use(g: Game) -> void:
	var keep: int = 40
	for x: Dictionary in g.s["glads"]:
		if not x["injury"].is_empty() and Doctor.heal_cost(g, x) + keep < int(g.s["gems"]):
			Doctor.heal_now(g, x)
	if not g.s["work"].is_empty() and int(g.s["work"]["days"]) * int(Game.COST["build"]) + keep < int(g.s["gems"]):
		Works.finish_build(g)
	for x: Dictionary in g.s["glads"]:
		if Gift.room(x) > 0 and int(g.s["sday"]) >= 10 and Roster.vow_cost(g, x) + keep < int(g.s["gems"]):          # luck comes last
			Roster.vow(g, x)
	var n: int = 0
	while n < 6 and int(g.s["gems"]) > keep + 60 and int(g.s["coins"]) > g.money(300):
		n += 1
		if n % 3 == 0:
			Trade.refresh(g)
			_hire(g)
		else:
			Kit.refresh_shop(g)
			_shop(g)


## After the fight the rested ones train hard, and diamonds end it the same evening.
func _camps(g: Game) -> void:
	var l: Array = g.s["glads"].filter(func(x: Dictionary) -> bool: return int(x["energy"]) >= 65 and x["injury"].is_empty())
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Glad.power(a) > Glad.power(b))
	for x: Dictionary in l.slice(0, 5):
		if int(g.s["gems"]) < 40 or int(g.s["coins"]) < g.money(150) or Glad.overall(x) >= Glad.potential(x):
			continue
		if Drill.start_camp(g, x, Glad.STATS[int(g.s["day"]) % 4]) == "":
			Drill.finish_camp(g, x)


func _shop(g: Game) -> void:
	if g.s["glads"].size() >= 6:
		var worst: Dictionary = g.s["glads"][0]
		for x: Dictionary in g.s["glads"]:
			if Glad.power(x) < Glad.power(worst):
				worst = x
		if int(worst.get("sale", 0)) == 0:
			Trade.list_for_sale(g, worst, Glad.value(worst))
	if Kit.repair_cost(g) < int(g.s["coins"]) / 3:
		Kit.repair_all(g)
	for id: int in g.sent():
		Kit.auto_equip(g, g.glad(id))
	for it: Dictionary in g.s["shop"].duplicate():
		var hole: bool = g.sent().any(func(id: int) -> bool:
			var gear: Dictionary = g.glad(id)["gear"]
			return not gear.has(Items.slot(it)) or Items.power(gear[Items.slot(it)]) * int(DB.item_def(gear[Items.slot(it)]["type"]).get("dmg", 100)) < Items.power(it) * int(DB.item_def(it["type"]).get("dmg", 100)) * 9 / 10)
		if hole and Items.price(it) < int(g.s["coins"]) * (90 if Items.slot(it) == "weapon" else 45) / 100:
			Kit.buy_item(g, it["id"])
			for id: int in g.sent():
				Kit.auto_equip(g, g.glad(id))
		elif hole and _rich and Exchange.direct(g, Items.price(it)) + 20 <= int(g.s["gems"]):
			Kit.buy_item(g, it["id"], true)
			for id: int in g.sent():
				Kit.auto_equip(g, g.glad(id))
	for it: Dictionary in g.s["items"].duplicate():
		if g.s["items"].size() > 6:
			Kit.sell_item(g, it["id"])
	if Doctor.left(g) == 0 and int(g.s["coins"]) > g.money(250):
		for i: int in [2, 1, 0]:
			if Doctor.hire(g, i) == "":
				break
	if int(g.s["coins"]) > g.money(400):
		Works.build(g, ["yard", "arena", "infirmary", "smithy", "kitchen", "barracks"][int(g.s["day"]) % 6])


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
	Bout.apply(g, d, b, Field.verdict(g, b))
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
			0: Trade.buy(g, r.range_int(0, maxi(0, g.s["market"].size() - 1))) if not g.s["market"].is_empty() else null
			1: Kit.buy_item(g, Items.pick(r, g.s["shop"])["id"]) if not g.s["shop"].is_empty() else null
			2: Kit.sell_item(g, Items.pick(r, g.s["items"])["id"]) if not g.s["items"].is_empty() else null
			3: Kit.equip(g, x, Items.pick(r, g.s["items"])["id"]) if not g.s["items"].is_empty() else null
			4: Kit.unequip(g, x, Items.pick(r, Glad.SLOTS))
			5: Kit.auto_equip(g, x)
			6: Drill.start_camp(g, x, Items.pick(r, Glad.STATS))
			7: Drill.finish_camp(g, x)
			8: Doctor.heal_now(g, x)
			9: Roster.give_bonus(g, x)
			10: Roster.promise_freedom(g, x)
			11: Roster.break_promise(g, x)
			12: Roster.free_glad(g, x) if Roster.promise_due(g, x) else null
			13: Roster.make_trainer(g, x) if Roster.can_be_trainer(g, x) == "" else null
			14: Trade.list_for_sale(g, x, Glad.value(x) * r.range_int(40, 160) / 100)
			15: Works.build(g, Items.pick(r, g.s["build"].keys()))
			16: Works.finish_build(g)
			17: Kit.repair_all(g)
			18: g.s["tac"] = Items.pick(r, Tactic.RING)
			19: g.place(r.range_int(0, maxi(0, g.s["lineup"].size() - 1)), Items.pick(r, [0, x["id"]]))
			20: Doctor.hire(g, r.range_int(0, 2))
			21: Road.drink(g, x)
			22: _bout(g, true)
			23: x["train"] = Items.pick(r, Glad.STATS + ["rest"])
			24: x["taper"] = r.range_int(0, 1) == 1
			25: Field.give_up(g) if r.range_int(1, 12) == 1 else null
			26:
				if not Shady.now(g).is_empty():
					Shady.buy(g, r.range_int(0, 3))
			27:
				var bet: Dictionary = Patron.now(g)
				if not bet.is_empty():
					bet["on"] = true


# ------------------------------------------------------------------ rules that must hold every single day

func _check(g: Game, sd: int) -> void:
	for w: String in RULES.broken(g):
		_say(w, sd, g)
