extends SceneTree
## A simple free player (never spends gems) plays seasons. -- <players> <seasons> <seed>

static var BOUTS: Dictionary = {}
static var BETS: Dictionary = {}          ## condition: [taken, won]
static var LAST: Array = []
static var PAID: Dictionary = {}          ## coins from missions, by season


func _init() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var n: int = int(a[0])
	var seasons: int = int(a[1])
	var t0: int = Time.get_ticks_msec()
	var per: Array = []
	for z: int in seasons:
		per.append([0, 0, 0, 0, 0, 0, 0])
	var deaths: int = 0
	var real: Array = []      # day of the first real weapon
	var broke: int = 0
	var cups: int = 0
	for p: int in n:
		var g: Game = Game.start("x", 0, 0, int(a[2]) + p)
		for d: int in seasons * Game.DAYS:
			play(g)
			Night.end_day(g)
			if real.size() <= p and g.s["glads"].any(func(x: Dictionary) -> bool: return x["gear"].has("weapon") and not Items.is_pit(x["gear"]["weapon"])):
				real.append(d + 1)
			broke += 1 if int(g.s["coins"]) == 0 else 0
			if d % Game.DAYS == Game.DAYS - 1:
				var e: Dictionary = g.s["season_end"]
				var r: Array = per[d / Game.DAYS]
				r[0] += int(e["rank"]); r[1] += int(e["old"]); r[2] += int(g.s["coins"]); r[3] += g.s["glads"].size(); r[4] += int(e["new"]); r[5] += Renown.level(g); r[6] += Venue.mine(g)
		cups += int(g.s.get("cups", 0))
		deaths += g.s["hall"].filter(func(h: Dictionary) -> bool: return h["why"] == "dead").size()
	for z: int in seasons:
		print("season %d: rank %.1f league %.1f -> %.1f coins %d team %.1f" % [z + 1, per[z][0] / float(n), per[z][1] / float(n), per[z][4] / float(n), per[z][2] / n, per[z][3] / float(n)])
	print("level ", per[seasons - 1][5] / float(n), " arena ", per[seasons - 1][6] / float(n))
	print("first real weapon, day: ", real)
	print("missions paid ", PAID, "  bets ", BETS)
	print("cups won ", cups, "  bouts ", BOUTS)
	print("deaths/season %.2f  broke days %d  %.1fs" % [deaths / float(n * seasons), broke, (Time.get_ticks_msec() - t0) / 1000.0])
	quit()


static func play(g: Game) -> void:
	if not LAST.is_empty():
		BETS[LAST[0]][1] += int(g.s.get("stat", {}).get("patron", 0)) - int(LAST[1])
		LAST = []
	for k: int in 6:
		for x: Dictionary in Quest.open(g):
			if not Quest.claim(g, x["n"]).is_empty():
				PAID[g.s["season"]] = PAID.get(g.s["season"], 0) + int(x["coins"])
	if not g.s["event"].is_empty():
		Event.choose(g, g.rng.range_int(0, 1))
	for x: Dictionary in g.s["glads"].duplicate():
		if Roster.promise_due(g, x):
			Roster.free_glad(g, x)
	while g.s["glads"].size() < mini(6, g.capacity()) and not g.s["market"].is_empty():
		var bi: int = -1
		for i: int in g.s["market"].size():
			if Trade.afford(g, g.s["market"][i]) and Trade.need(g, g.s["market"][i]["g"]) == 0 and (bi < 0 or Glad.power(g.s["market"][i]["g"]) > Glad.power(g.s["market"][bi]["g"])):
				bi = i
		if bi < 0 or Trade.buy(g, bi) != "":
			break
	var worst: Dictionary = g.s["glads"][0]
	for x: Dictionary in g.s["glads"]:
		if Glad.power(x) < Glad.power(worst):
			worst = x
	if g.s["glads"].size() >= 6 and int(worst.get("sale", 0)) == 0:
		Trade.list_for_sale(g, worst, Glad.value(worst))
	if Kit.repair_cost(g) < int(g.s["coins"]) / 3:
		Kit.repair_all(g)
	for id: int in g.sent():
		Kit.auto_equip(g, g.glad(id))
	for it: Dictionary in g.s["shop"].duplicate():
		var holes: Array = g.sent().filter(func(id: int) -> bool: return Items.power(g.glad(id)["gear"].get(Items.slot(it), {"pow": 0})) * int(DB.item_def(g.glad(id)["gear"][Items.slot(it)]["type"]).get("dmg", 100)) < Items.power(it) * int(DB.item_def(it["type"]).get("dmg", 100)) * 9 / 10 if g.glad(id)["gear"].has(Items.slot(it)) else true)
		if not holes.is_empty() and Items.price(it) < int(g.s["coins"]) * (90 if Items.slot(it) == "weapon" else 45) / 100:
			Kit.buy_item(g, it["id"])
			g.fix_lineup()
			for id: int in g.sent():
				Kit.auto_equip(g, g.glad(id))
	for it: Dictionary in g.s["items"].duplicate():
		if g.s["items"].size() > 6:
			Kit.sell_item(g, it["id"])
	if Doctor.left(g) == 0 and int(g.s["coins"]) > 250:
		for i: int in [2, 1, 0]:
			if Doctor.hire(g, i) == "":
				break
	if int(g.s["coins"]) > 500:
		Works.build(g, ["yard", "arena", "infirmary", "smithy", "kitchen"][int(g.s["day"]) % 5])
	var i: int = 0
	for x: Dictionary in g.s["glads"]:
		x["train"] = Glad.STATS[(i + int(g.s["day"])) % 4] if int(x["energy"]) > 45 else "rest"
		i += 1
	g.auto_lineup()
	var bet: Dictionary = Patron.now(g)
	if not bet.is_empty() and OS.get_environment("BET") != "no":
		bet["on"] = true
		if bet["id"] == "young":
			g.place(g.s["lineup"].size() - 1, int(bet["who"]))
		elif bet["id"] == "few":
			g.place(g.s["lineup"].size() - 1, 0)
		Patron.lay_down(g)
		BETS[bet["id"]] = BETS.get(bet["id"], [0, 0])
		BETS[bet["id"]][0] += 1
		LAST = [bet["id"], int(g.s.get("stat", {}).get("patron", 0))]
	bout(g)


## The best bout the bench can risk; stops after a group when somebody is badly hurt.
static func bout(g: Game) -> void:
	var l: Array = Bout.ready(g).filter(func(x: Dictionary) -> bool: return int(x["energy"]) > 70 and x["injury"].is_empty())
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Glad.power(a) > Glad.power(b))
	var defs: Array = Bout.list().filter(func(d: Dictionary) -> bool: return Bout.open(g, d) and d["id"] != "own" and Bout.cost(g, d) * 3 < int(g.s["coins"]))
	if l.size() < 2 or defs.is_empty() or Bout.done_today(g):
		return
	var d: Dictionary = defs[int(g.s["day"]) % defs.size()]
	var b: Battle = Bout.battle(g, d, l.slice(0, int(d["max"])))
	b.open()
	while b.winner < 0:
		b.step()
		if b.round_over and b.winner < 0:
			var hp: float = 0.0
			for u: Battle.Unit in b.alive(0):
				hp += u.hp / u.max_hp
			if b.wave_won() and hp < 1.1:
				b.order(0, "yield")
			else:
				b.next_round()
	var dead: Array = Field.verdict(g, b)
	var r: Dictionary = Bout.apply(g, d, b, dead)
	var k: Array = BOUTS.get(d["id"], [0, 0, 0, 0])
	BOUTS[d["id"]] = [k[0] + 1, k[1] + int(r["win"]), k[2] + int(r["cleared"]), k[3] + dead.size()]
