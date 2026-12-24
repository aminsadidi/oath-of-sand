extends GdUnitTestSuite
## Rules that must never break, whatever the numbers are.


func _play_day(g: Game) -> void:
	if not g.s["event"].is_empty():
		Event.choose(g, 0 if Event.cost(g, 0) <= int(g.s["coins"]) else 1)
	Night.end_day(g)


func test_start_is_poor() -> void:
	var g: Game = Game.start("الف", 0, 0, 3)
	assert_int(g.s["glads"].size()).is_equal(6)
	for x: Dictionary in g.s["glads"]:
		assert_bool(x["gear"].is_empty()).is_true()
	assert_int(g.s["items"].size()).is_equal(1)
	assert_int(g.s["lineup"].size()).is_equal(g.size_today())
	assert_int(g.s["teams"].size()).is_equal(10)


func test_same_seed_same_fight() -> void:
	var a: Game = Game.start("الف", 0, 0, 8)
	var b: Game = Game.start("الف", 0, 0, 8)
	var x: Battle = Field.make_battle(a, a.my_pair())
	var y: Battle = Field.make_battle(b, b.my_pair())
	x.run_all()
	y.run_all()
	assert_str(str(x.result())).is_equal(str(y.result()))


func test_fight_always_ends() -> void:
	for sd: int in 25:
		var g: Game = Game.start("الف", 0, 0, 100 + sd)
		var b: Battle = Field.make_battle(g, g.my_pair())
		b.run_all()
		assert_bool(b.winner in [0, 1]).is_true()
		assert_int(b.tick).is_less_equal(Battle.ROUND_TICKS * Battle.ROUNDS)


func test_shop_sells_only_own_league() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	for league: int in [10, 9, 6, 3, 1]:
		g.s["league"] = league
		Kit.stock_shop(g)
		for it: Dictionary in g.s["shop"]:
			assert_int(it["tier"]).is_equal(6 - ceili(league / 2.0))
			if not Items.is_pit(it):
				assert_bool(it.get("half", false)).is_equal(league % 2 == 1)


func test_buy_wear_and_take_off() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	g.s["coins"] = 5000
	var it: Dictionary = g.s["shop"][0]
	assert_str(Kit.buy_item(g, it["id"])).is_empty()
	assert_int(g.s["coins"]).is_equal(5000 - Items.price(it))
	assert_bool(it in g.s["items"]).is_true()
	var x: Dictionary = g.s["glads"][0]
	x["traits"] = []
	assert_str(Kit.equip(g, x, it["id"])).is_empty()
	assert_bool(it in g.s["items"]).is_false()
	Kit.unequip(g, x, Items.slot(it))
	assert_bool(it in g.s["items"]).is_true()
	assert_bool(x["gear"].is_empty()).is_true()


func test_no_money_no_goods() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	g.s["coins"] = 0
	g.s["gems"] = 0
	assert_str(Kit.buy_item(g, g.s["shop"][0]["id"])).is_not_empty()
	assert_str(Trade.buy(g, 0)).is_not_empty()
	assert_str(Kit.refresh_shop(g)).is_not_empty()
	assert_str(Works.build(g, "yard")).is_not_empty()
	assert_int(g.s["coins"]).is_equal(0)


func test_rare_weapon_must_be_earned() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	var x: Dictionary = g.s["glads"][0]
	x["traits"] = []
	var it: Dictionary = Items.make(g.rng, 999, 1, "gladius", 3)
	g.s["items"].append(it)
	assert_str(Kit.equip(g, x, 999)).is_not_empty()
	x["wins"] = 12
	assert_str(Kit.equip(g, x, 999)).is_empty()


func test_two_seasons_stay_sane_and_save() -> void:
	for sd: int in 3:
		var g: Game = Game.start("الف", 0, 0, 40 + sd)
		for d: int in Game.DAYS * 2:
			_play_day(g)
			assert_int(g.s["coins"]).is_greater_equal(0)
			assert_int(g.s["teams"].size()).is_equal(10)
			assert_bool(int(g.s["league"]) in range(1, 11)).is_true()
			var ids: Dictionary = {}
			for it: Dictionary in g.s["items"]:
				ids[it["id"]] = true
			assert_int(ids.size()).is_equal(g.s["items"].size())
		var copy: Game = Game.from_save(bytes_to_var(var_to_bytes(g.to_save())))
		_play_day(g)
		_play_day(copy)
		assert_str(var_to_str(copy.to_save())).is_equal(var_to_str(g.to_save()))


func test_first_season_is_gentler() -> void:
	var g: Game = Game.start("الف", 0, 0, 12)
	var b: Battle = Field.make_battle(g, g.my_pair())
	b.run_all()
	for u: Battle.Unit in b.units:
		assert_int(Field.death_risk(g, b, u)).is_between(0, 45)
	assert_int(int(g.s["teams"][9]["glads"].size())).is_equal(6)


func test_apple() -> void:
	var g: Game = Game.start("الف", 0, 0, 21)
	var seen: Dictionary = {}
	for i: int in 12:
		var b: Battle = Field.make_battle(g, g.today()[i % 5])
		b.rng = Pcg32.new(i + 1)
		b.open()
		for k: int in 70:
			b.step()
		assert_int(b.apple_price()).is_equal(2)
		assert_str(b.throw_apple(i % b.units.size())).is_empty()
		assert_str(b.throw_apple(i % b.units.size())).is_not_empty()      # one at a time
		assert_int(b.apple_price()).is_equal(3)
		while b.winner < 0:
			for e: Dictionary in b.step():
				seen[e["t"]] = true
			for u: Battle.Unit in b.units:
				assert_float(u.hp).is_between(0.0, u.max_hp)
			if b.round_over and b.winner < 0:
				b.next_round()
		assert_str(b.throw_apple(0)).is_not_empty()          # not after the end
	assert_bool(seen.has("apple_take")).is_true()
	assert_bool(seen.has("apple_eaten")).is_true()


func test_one_official_fight_every_day() -> void:
	var g: Game = Game.start("الف", 0, 0, 31)
	var l: int = 0
	for d: int in Game.DAYS:
		assert_int(g.my_pair().size()).is_equal(2)
		assert_int(g.today().size()).is_equal(8 if g.is_cup() else 5)
		assert_int(g.size_today()).is_between(1, 5)
		l += 0 if g.is_cup() else 1
		_play_day(g)
	assert_int(l).is_equal(9)
	assert_int(g.s["season"]).is_equal(2)


func test_cup_places_everybody() -> void:
	var g: Game = Game.start("الف", 0, 0, 77)
	while g.s["season"] == 1 and int(g.s["cup"]["round"]) < 4:
		if g.is_cup():
			var seen: Dictionary = {}
			for p: Array in g.today():
				seen[p[0]] = true
				seen[p[1]] = true
			assert_int(seen.size()).is_equal(16)
			var b: Battle = Field.make_battle(g, g.my_pair())
			assert_int(b.units.size()).is_equal(2)
		_play_day(g)
	var line: Array = g.s["cup"]["line"].duplicate()
	line.sort()
	assert_array(line).is_equal(range(16))
	assert_int(g.s["cup"]["place"]).is_between(1, 16)


func test_sending_fewer_gives_nothing() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	g.s["sizes"][0] = 4
	g.auto_lineup()
	assert_int(g.sent().size()).is_equal(4)
	for i: int in 3:
		assert_str(g.place(i, 0)).is_empty()
	assert_str(g.place(3, 0)).is_not_empty()
	var b: Battle = Field.make_battle(g, g.my_pair())
	var me: int = g.my_pair().find(0)
	assert_int(b.alive(me).size()).is_equal(1)
	assert_int(b.alive(1 - me).size()).is_equal(4)
	assert_bool(b.short[me]).is_true()


func test_giving_up_hurts() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	g.s["fame"] = 50
	var before: int = g.s["glads"].size()
	var mood: int = g.s["glads"].reduce(func(n: int, x: Dictionary) -> int: return n + int(x["morale"]) + int(x["loyalty"]), 0)
	Field.give_up(g)
	assert_bool(g.is_played(g.my_pair())).is_true()
	assert_int(g.s["glads"].size()).is_equal(before)
	assert_int(g.s["fame"]).is_equal(36)
	assert_int(g.s["glads"].reduce(func(n: int, x: Dictionary) -> int: return n + int(x["morale"]) + int(x["loyalty"]), 0)).is_less(mood - 60)
	g.s["quits"] = 3
	g.s["league"] = 3
	g.s["teams"][0]["pts"] = 99
	while int(g.s["season"]) == 1:
		_play_day(g)
	assert_int(g.s["league"]).is_equal(4)


func test_every_bout() -> void:
	for d: Dictionary in Bout.list():
		var g: Game = Game.start("الف", 0, 0, 60)
		assert_bool(Bout.open(g, d)).is_false()             # nothing is open on the first day
		g.s["fame"] = Renown.SCHOOL[int(d["level"]) - 1]
		assert_bool(Bout.open(g, d)).is_true()
		var free: Array = Bout.ready(g)
		assert_int(free.size()).is_equal(4)
		for x: Dictionary in g.s["glads"]:
			for st: String in Glad.STATS:
				x[st] = 80
		var b: Battle = Bout.battle(g, d, free.slice(0, 2), free.slice(2, 4))
		b.run_all()
		if b.winner == 0 and d["id"] != "own":
			assert_int(b.cleared).is_equal(d["waves"].size())
		var r: Dictionary = Bout.apply(g, d, b, Field.verdict(g, b))
		assert_bool(r.is_empty()).is_false()
		assert_bool(Bout.apply(g, d, b, []).is_empty()).is_true()      # once a day
		assert_int(Bout.ready(g).size()).is_less_equal(2 if d["id"] != "own" else 0)


func test_wooden_swords_kill_nobody() -> void:
	var g: Game = Game.start("الف", 0, 0, 61)
	var l: Array = Bout.ready(g)
	for sd: int in 10:
		var b: Battle = Bout.battle(g, Bout.list()[0], [l[0]], [l[1]], true)
		b.run_all()
		assert_array(Field.verdict(g, b)).is_empty()
