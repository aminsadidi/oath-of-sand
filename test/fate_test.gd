extends GdUnitTestSuite
## Weather, goals, honours and the sworn rival.


func test_sky_is_known_ahead_and_fair() -> void:
	var g: Game = Game.start("الف", 0, 0, 4)
	assert_str(Fate.sky(g)).is_equal("clear")
	var seen: Dictionary = {}
	for d: int in 40:
		var ahead: String = Fate.sky(g, 1)
		g.s["day"] += 1
		assert_str(Fate.sky(g)).is_equal(ahead)
		seen[ahead] = true
	assert_int(seen.size()).is_equal(4)


func test_every_sky_has_an_end() -> void:
	for k: String in Fate.SKY:
		for sd: int in 6:
			var g: Game = Game.start("الف", 0, 0, 300 + sd)
			var b: Battle = Battle.new(g.side_team(0), g.side_team(9), sd, {"size": g.size_today(), "sky": k})
			b.run_all()
			assert_bool(b.winner in [0, 1]).is_true()


func test_goals_pay_once() -> void:
	var g: Game = Game.start("الف", 0, 0, 4)
	assert_int(Fate.goals(g).size()).is_equal(3)
	assert_bool(Fate.claim_goal(g, "win").is_empty()).is_true()
	for k: String in ["win", "buy", "wear"]:
		Fate.mark(g, k)
	var c: int = g.s["coins"]
	var gems: int = g.s["gems"]
	for k: String in ["win", "buy", "wear"]:
		assert_bool(Fate.claim_goal(g, k).is_empty()).is_false()
		assert_bool(Fate.claim_goal(g, k).is_empty()).is_true()
	assert_int(g.s["coins"]).is_greater(c)
	assert_int(g.s["gems"]).is_equal(gems + 3)
	g.end_day()
	assert_int(int(g.s["did"].get("win", 0))).is_equal(0)


func test_honours_go_up_in_steps() -> void:
	var g: Game = Game.start("الف", 0, 0, 4)
	assert_int(Fate.claim_honour(g, "wins")).is_equal(0)
	Fate.mark(g, "wins", 10)
	assert_int(Fate.claim_honour(g, "wins")).is_equal(3)
	assert_int(Fate.claim_honour(g, "wins")).is_equal(6)
	assert_int(Fate.claim_honour(g, "wins")).is_equal(0)


func test_rival_follows_us_everywhere() -> void:
	var g: Game = Game.start("الف", 0, 0, 9)
	var letters: int = 0
	var met: int = 0
	for season: int in 4:
		g.s["league"] = [5, 4, 2, 5][season]
		for d: int in Game.DAYS:
			assert_int(range(1, 10).filter(func(i: int) -> bool: return Fate.is_rival(g, i)).size()).is_equal(1)
			letters += 0 if Fate.letter(g).is_empty() else 1
			g.end_day()
		met += 1
	var r: Dictionary = Fate.rival(g)
	assert_int(int(r["won"]) + int(r["lost"])).is_equal(met)
	assert_int(letters).is_greater_equal(met)


func test_water_twice_only() -> void:
	var g: Game = Game.start("الف", 0, 0, 4)
	var b: Battle = g.make_battle(g.my_pair())
	b.open()
	assert_bool(b.give_water(0)).is_true()
	assert_bool(b.step().any(func(e: Dictionary) -> bool: return e["t"] == "water")).is_true()
	assert_bool(b.give_water(0)).is_true()
	assert_bool(b.give_water(0)).is_false()
