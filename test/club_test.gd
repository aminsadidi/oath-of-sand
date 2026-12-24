extends GdUnitTestSuite
## The own arena, school levels, the physician and the gladiator market.


func test_half_of_the_league_is_at_home() -> void:
	var g: Game = Game.start("الف", 0, 0, 8)
	assert_int(Venue.home_days(g).size()).is_between(4, 5)
	for d: int in Game.DAYS:
		var v: Dictionary = Venue.of(g, g.my_pair())
		var gate: int = Venue.gate(g, g.my_pair())
		assert_int(int(v["side"])).is_equal(0 if g.is_cup() else 1 if g.my_pair()[0] == 0 else -1)
		if v["side"] == 1:
			assert_int(gate).is_greater(0)
		elif v["side"] == -1:
			assert_int(gate).is_equal(0)
		assert_int(int(v["level"])).is_between(1, 5)
		Night.end_day(g)


func test_the_cup_moves_to_greater_arenas() -> void:
	var g: Game = Game.start("الف", 0, 0, 8)
	var was: int = 0
	for r: int in 4:
		g.s["cup"]["round"] = r
		var first: int = g.s["cup"]["line"][0]
		assert_int(Venue.of_cup(g, first)).is_greater_equal(was)
		was = Venue.of_cup(g, first)
	assert_int(was).is_greater(2)


func test_arena_needs_fame_and_brings_more() -> void:
	var g: Game = Game.start("الف", 0, 0, 8)
	g.s["coins"] = 99999
	assert_str(Works.build(g, "arena")).is_not_empty()
	g.s["fame"] = 900
	var pair: Array = [0, 3]
	var was: int = 0
	for i: int in 4:
		assert_int(Venue.TICKETS[Venue.mine(g) - 1]).is_greater(was)
		was = Venue.TICKETS[Venue.mine(g) - 1]
		assert_str(Works.build(g, "arena")).is_empty()
		Works._built(g)
	assert_int(Venue.mine(g)).is_equal(5)
	assert_str(Works.build(g, "arena")).is_not_empty()
	assert_int(Venue.people(g, pair)).is_less_equal(Venue.SEATS[4])


func test_levels_never_fall_and_pay_once() -> void:
	var g: Game = Game.start("الف", 0, 0, 8)
	g.s["fame"] = 40
	assert_int(Renown.check(g)).is_equal(2)
	var coins: int = g.s["coins"]
	g.s["fame"] = 0
	assert_int(Renown.level(g)).is_equal(3)
	assert_int(Renown.check(g)).is_equal(0)
	assert_int(int(g.s["coins"])).is_equal(coins)


func test_physician_heals_faster_until_his_time_is_over() -> void:
	var g: Game = Game.start("الف", 0, 0, 8)
	g.s["coins"] = 9999
	assert_str(Doctor.hire(g, 2)).is_not_empty()
	g.s["fame"] = 400
	assert_str(Doctor.hire(g, 2)).is_empty()
	var x: Dictionary = g.s["glads"][0]
	x["injury"] = {"part": "arm", "days": 6}
	Night._night_of(g, x)
	assert_int(int(x["injury"]["days"])).is_equal(4)
	g.s["day"] = int(g.s["day"]) + Doctor.DAYS
	assert_bool(Doctor.now(g).is_empty()).is_true()


func test_market_limits_guide_and_life() -> void:
	var g: Game = Game.start("الف", 0, 0, 8)
	g.s["coins"] = 99999
	var x: Dictionary = g.s["market"][0]["g"]
	for st: String in Glad.STATS:
		x[st] = 90
	assert_str(Trade.buy(g, 0)).is_not_empty()
	for d: int in 20:
		Night.end_day(g)
		assert_int(g.s["market"].size()).is_equal(Trade.OFFERS)
	assert_int(g.s["deals"].size()).is_greater(3)
	for o: Dictionary in g.s["market"]:
		var gd: Dictionary = Trade.guide(g, o["g"])
		assert_int(gd["low"]).is_less_equal(gd["mid"])
		assert_int(gd["mid"]).is_less_equal(gd["high"])
	var y: Dictionary = g.s["glads"][0]
	var p: int = Trade.guide(g, y)["mid"]
	assert_int(Trade.chance(g, y, p)).is_greater(Trade.chance(g, y, p * 2))


func test_training_costs_and_an_old_save_gets_its_arena() -> void:
	var g: Game = Game.start("الف", 0, 0, 8)
	var d: Dictionary = g.to_save()
	d["v"] = 4
	d["build"].erase("arena")
	d["build"]["stands"] = 2
	d["work"] = {"id": "stands", "days": 1}
	for k: String in ["doctor", "deals", "lv"]:
		d.erase(k)
	var h: Game = Game.from_save(d)
	assert_int(Venue.mine(h)).is_equal(3)
	h.s["coins"] = 1000
	for x: Dictionary in h.s["glads"]:
		x["train"] = "str"
		x["energy"] = 90
	Night._rest(h)
	assert_int(int(h.s["spent"])).is_equal(Drill.train_cost(h) * h.s["glads"].size())
	assert_int(Venue.mine(h)).is_equal(4)
	assert_int(h.s["teams"].size()).is_equal(10)
