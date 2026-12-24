extends GdUnitTestSuite
## The senator's bet and the black market.


func _bet(id: String) -> Game:
	var g: Game = Game.start("الف", 0, 0, 5)
	g.s["coins"] = 500
	g.s["patron"] = {"day": g.s["day"], "id": id, "on": true, "who": g.s["glads"][5]["id"], "prize": 100, "fine": 80, "laid": []}
	return g


func test_forbidden_gear_is_laid_down_and_given_back() -> void:
	var g: Game = _bet("off")
	var x: Dictionary = g.glad(g.sent()[0])
	var it: Dictionary = Items.make(g.rng, g._id(), 1, "parma")
	x["gear"] = {"off": it}
	assert_str(Patron.wrong(g, Patron.now(g))).is_not_empty()
	Patron.lay_down(g)
	assert_str(Patron.wrong(g, Patron.now(g))).is_empty()
	var b: Battle = Field.make_battle(g, g.my_pair())
	b.run_all()
	Patron.judge(g, b, g.my_pair().find(0))
	assert_bool(Patron.now(g)["kept"]).is_true()
	Patron.settle(g, true)
	assert_int(int(g.s["coins"])).is_equal(600)
	assert_bool(x["gear"].has("off")).is_true()


func test_a_broken_word_or_a_lost_fight_costs() -> void:
	for win: bool in [true, false]:
		var g: Game = _bet("few")
		g.s["patron"]["kept"] = not win
		assert_str(Patron.settle(g, win)).is_not_empty()
		assert_int(int(g.s["coins"])).is_equal(420)
		assert_str(Patron.settle(g, win)).is_empty()           # only once
	var h: Game = _bet("clean")
	h.s["patron"]["on"] = false
	assert_str(Patron.settle(h, false)).is_empty()
	assert_int(int(h.s["coins"])).is_equal(500)


func test_offers_have_no_pattern_and_the_market_opens_once_a_season() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	var bets: Array = []
	var nights: Dictionary = {}
	for d: int in Game.DAYS * 3:
		if not Patron.now(g).is_empty():
			bets.append(int(g.s["day"]))
		if not Shady.now(g).is_empty():
			nights[g.s["season"]] = nights.get(g.s["season"], 0) + 1
		Night.end_day(g)
	assert_int(bets.size()).is_between(2, 20)
	assert_array(nights.values()).is_equal([1, 1, 1])


func test_more_than_half_is_false_and_the_first_fight_shows_it() -> void:
	var fake: int = 0
	var right: int = 0
	var all: int = 0
	for sd: int in 60:
		var g: Game = Game.start("الف", 0, 0, 900 + sd)
		g.s["sday"] = Shady.day_of(g)
		Shady.morning(g)
		for o: Dictionary in Shady.now(g)["l"]:
			all += 1
			fake += int(o["it"].has("fake"))
			right += int(o["it"].has("fake") == o["word"])
			assert_int(int(o["it"]["tier"])).is_equal(g.tier())
	assert_int(fake * 100 / all).is_between(46, 64)
	assert_int(right * 100 / all).is_between(61, 79)
	var it: Dictionary = {"id": 1, "type": "gladius", "tier": 1, "rar": 2, "mat": "x", "maker": "x", "pow": 100, "perks": ["a"], "fake": true}
	assert_str(Shady.reveal(it, "الف")).is_not_empty()
	assert_int(int(it["pow"])).is_less(50)
	assert_str(Shady.reveal(it, "الف")).is_empty()


func test_the_nameless_man_sells_two_at_most() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	g.s["coins"] = 99999
	g.s["sday"] = Shady.day_of(g)
	Shady.morning(g)
	assert_str(Shady.buy(g, 0)).is_empty()
	assert_str(Shady.buy(g, 0)).is_not_empty()
	assert_str(Shady.buy(g, 1)).is_empty()
	assert_str(Shady.buy(g, 2)).is_not_empty()
