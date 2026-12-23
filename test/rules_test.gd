extends GdUnitTestSuite
## Rules that must never break, whatever the numbers are.


func _play_day(g: Game) -> void:
	if not g.s["event"].is_empty():
		g.choose_event(0 if g.event_cost(0) <= int(g.s["coins"]) else 1)
	g.end_day()


func test_start_is_poor() -> void:
	var g: Game = Game.start("الف", 0, 0, 3)
	assert_int(g.s["glads"].size()).is_equal(6)
	for x: Dictionary in g.s["glads"]:
		assert_bool(x["gear"].is_empty()).is_true()
	assert_int(g.s["items"].size()).is_equal(1)
	assert_int(g.s["lineup"].size()).is_equal(3)
	assert_int(g.s["teams"].size()).is_equal(10)


func test_same_seed_same_fight() -> void:
	var a: Game = Game.start("الف", 0, 0, 8)
	var b: Game = Game.start("الف", 0, 0, 8)
	var x: Battle = a.make_battle(a.my_pair())
	var y: Battle = b.make_battle(b.my_pair())
	x.run_all()
	y.run_all()
	assert_str(str(x.result())).is_equal(str(y.result()))


func test_fight_always_ends() -> void:
	for sd: int in 25:
		var g: Game = Game.start("الف", 0, 0, 100 + sd)
		var b: Battle = g.make_battle(g.my_pair())
		b.run_all()
		assert_bool(b.winner in [0, 1]).is_true()
		assert_int(b.tick).is_less_equal(Battle.ROUND_TICKS * Battle.ROUNDS)


func test_shop_sells_only_own_league() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	for league: int in [5, 3, 1]:
		g.s["league"] = league
		g.stock_shop()
		for it: Dictionary in g.s["shop"]:
			assert_int(it["tier"]).is_equal(6 - league)


func test_buy_wear_and_take_off() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	g.s["coins"] = 5000
	var it: Dictionary = g.s["shop"][0]
	assert_str(g.buy_item(it["id"])).is_empty()
	assert_int(g.s["coins"]).is_equal(5000 - Items.price(it))
	assert_bool(it in g.s["items"]).is_true()
	var x: Dictionary = g.s["glads"][0]
	x["traits"] = []
	assert_str(g.equip(x, it["id"])).is_empty()
	assert_bool(it in g.s["items"]).is_false()
	g.unequip(x, Items.slot(it))
	assert_bool(it in g.s["items"]).is_true()
	assert_bool(x["gear"].is_empty()).is_true()


func test_no_money_no_goods() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	g.s["coins"] = 0
	g.s["gems"] = 0
	assert_str(g.buy_item(g.s["shop"][0]["id"])).is_not_empty()
	assert_str(g.buy_glad(0)).is_not_empty()
	assert_str(g.refresh_shop()).is_not_empty()
	assert_str(g.build("yard")).is_not_empty()
	assert_int(g.s["coins"]).is_equal(0)


func test_rare_weapon_must_be_earned() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	var x: Dictionary = g.s["glads"][0]
	x["traits"] = []
	var it: Dictionary = Items.make(g.rng, 999, 1, "gladius", 3)
	g.s["items"].append(it)
	assert_str(g.equip(x, 999)).is_not_empty()
	x["wins"] = 12
	assert_str(g.equip(x, 999)).is_empty()


func test_two_seasons_stay_sane_and_save() -> void:
	for sd: int in 3:
		var g: Game = Game.start("الف", 0, 0, 40 + sd)
		for d: int in 20:
			_play_day(g)
			assert_int(g.s["coins"]).is_greater_equal(0)
			assert_int(g.s["teams"].size()).is_equal(10)
			assert_bool(int(g.s["league"]) in [1, 2, 3, 4, 5]).is_true()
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
	var b: Battle = g.make_battle(g.my_pair())
	b.run_all()
	for u: Battle.Unit in b.units:
		assert_int(g.death_risk(b, u)).is_between(0, 45)
	assert_int(int(g.s["teams"][9]["glads"].size())).is_equal(4)


func test_apple() -> void:
	var g: Game = Game.start("الف", 0, 0, 21)
	var seen: Dictionary = {}
	for i: int in 12:
		var b: Battle = g.make_battle(g.today()[i % 5])
		b.rng = Pcg32.new(i + 1)
		b.open()
		for k: int in 70:
			b.step()
		assert_int(b.apple_price()).is_equal(2)
		assert_str(b.throw_apple(i % 6)).is_empty()
		assert_str(b.throw_apple(i % 6)).is_not_empty()      # one at a time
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
