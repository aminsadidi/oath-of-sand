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


func test_missions_three_at_a_time() -> void:
	var g: Game = Game.start("الف", 0, 0, 4)
	var l: Array = Quest.open(g)
	assert_int(l.size()).is_equal(3)
	assert_bool(Quest.claim(g, l[0]["n"]).is_empty()).is_true()          # nothing done yet
	Fate.mark(g, "buy")
	var c: int = g.s["coins"]
	var paid: int = Quest.claim(g, l[0]["n"])["coins"]
	assert_int(int(g.s["coins"])).is_equal(c + paid)
	assert_bool(Quest.claim(g, l[0]["n"]).is_empty()).is_true()          # paid once, then gone
	var n: Array = Quest.open(g).map(func(x: Dictionary) -> int: return x["n"])
	assert_array(n).is_equal([3, 1, 2])


func test_prizes_never_shrink() -> void:
	var last: int = 0
	for c: Array in Quest.CHAIN:
		assert_int(c[2]).is_greater_equal(last)
		last = c[2]
	for e: Array in Quest.ENDLESS:
		assert_int(e[3]).is_greater_equal(250)


func test_missions_never_end_and_get_harder() -> void:
	var g: Game = Game.start("الف", 0, 0, 4)
	g.s["quest"] = {"next": Quest.CHAIN.size(), "claimed": 9, "on": []}
	Quest._fill(g)
	var first: Dictionary = Quest.open(g)[0]
	assert_int(first["have"]).is_equal(0)
	var last: int = 0
	for i: int in 200:
		for e: Array in Quest.ENDLESS:
			Fate.mark(g, e[0], 60)
		for x: Dictionary in Quest.open(g):
			Quest.claim(g, x["n"])
			if (int(x["n"]) - Quest.CHAIN.size()) % Quest.ENDLESS.size() == 0:
				assert_int(x["need"]).is_greater_equal(last)
				last = x["need"]
		assert_int(Quest.open(g).size()).is_equal(3)
	assert_int(last).is_greater(int(first["need"]))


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
		g.s["league"] = [10, 7, 3, 10][season]
		for d: int in Game.DAYS:
			assert_int(range(1, 10).filter(func(i: int) -> bool: return Fate.is_rival(g, i)).size()).is_equal(1)
			letters += 0 if Fate.letter(g).is_empty() else 1
			Night.end_day(g)
		met += 1
	var r: Dictionary = Fate.rival(g)
	assert_int(int(r["won"]) + int(r["lost"])).is_equal(met)
	assert_int(letters).is_greater_equal(met)


func test_water_twice_only() -> void:
	var g: Game = Game.start("الف", 0, 0, 4)
	var b: Battle = Field.make_battle(g, g.my_pair())
	b.open()
	assert_bool(b.give_water(0)).is_true()
	assert_bool(b.step().any(func(e: Dictionary) -> bool: return e["t"] == "water")).is_true()
	assert_bool(b.give_water(0)).is_true()
	assert_bool(b.give_water(0)).is_false()


func test_every_event_and_choice() -> void:
	var fresh: Array = range(4).map(func(sd: int) -> PackedByteArray: return var_to_bytes(Game.start("الف", 0, 0, 700 + sd).to_save()))
	var ids: Array = DB.events().map(func(e: Dictionary) -> String: return e["id"])
	for e: Dictionary in DB.events():
		for i: int in e["choices"].size():
			for sd: int in 4:
				var g: Game = Game.from_save(bytes_to_var(fresh[sd]))
				g.s["coins"] = 5000
				g.s["league"] = 10 - sd * 3
				g.s["event"] = {"id": e["id"], "star": g.s["glads"][0]["id"], "rand": g.s["glads"][1]["id"], "rand2": g.s["glads"][2]["id"]}
				assert_bool(Event.text(g, e["text"]).contains("{")).is_false()
				assert_bool(Event.text(g, e["choices"][i]["t"]).contains("{")).is_false()
				var lines: Array = Event.choose(g, i)
				assert_int(lines.size()).is_greater(0)
				assert_bool(str(lines[0]).contains("{")).is_false()
				for x: Dictionary in g.s.get("soon", []):
					assert_bool(x["id"] in ids).is_true()


func test_every_choice_hurts() -> void:
	for e: Dictionary in DB.events():
		var free: int = 0
		for c: Dictionary in e["choices"]:
			assert_bool(_hurts(c["fx"])).override_failure_message("%s: %s costs nothing" % [e["id"], c["t"]]).is_true()
			free += 0 if c["fx"].any(func(f: Array) -> bool: return f[0] == "coins" and int(f[1]) < 0) else 1
		assert_int(free).override_failure_message("%s: a poor school cannot answer" % e["id"]).is_greater(0)


func _hurts(fx: Array) -> bool:
	return fx.any(func(f: Array) -> bool:
		if f[0] == "chance":
			return _hurts(f[2]) or _hurts(f[3])
		if str(f[0]).begins_with("hurt") or str(f[0]).get_slice("_", 0) in ["deal", "tithe", "take", "leave", "sell", "worse", "out", "later"]:
			return true
		return (f[1] is float or f[1] is int) and int(f[1]) < 0)


func test_events_have_no_rhythm() -> void:
	var gaps: Dictionary = {}
	var days: int = 0
	var came: int = 0
	for sd: int in 4:
		var g: Game = Game.start("الف", 0, 0, 40 + sd)
		var last: int = 0
		for d: int in 200:
			g.s["event"] = {}
			g.s["day"] += 1
			Story.morning(g)
			if not g.s["event"].is_empty():
				came += 1
				var gap: int = int(g.s["day"]) - last
				if last > 0:
					gaps[gap] = int(gaps.get(gap, 0)) + 1
				last = int(g.s["day"])
			days += 1
	print("days between events: ", gaps)
	assert_bool(gaps.has(1)).is_false()
	assert_int(gaps.size()).is_greater(6)
	assert_int(days / came).is_between(3, 9)


func test_the_sore_spot_is_found() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	g.s["season"] = 2
	g.s["coins"] = 5
	for x: Dictionary in g.s["glads"]:
		x["morale"] = 20
	var now: Dictionary = Story.situation(g)
	assert_bool(now["broke"] and now["low"]).is_true()
	assert_bool(now["rich"]).is_false()
	var hits: int = 0
	var n: int = 0
	for i: int in 400:
		g.s["event"] = {}
		g.s["calm"] = 0
		g.s["past_events"] = []
		Story.morning(g)
		if not g.s["event"].is_empty():
			n += 1
			hits += 1 if Story.tag(Event.def(g)) != "" else 0
	assert_int(hits * 100 / n).is_between(62, 88)


func test_a_sold_fight_must_be_lost() -> void:
	for win: bool in [true, false]:
		var g: Game = Game.start("الف", 0, 0, 5)
		var ids: Array = g.s["glads"].map(func(x: Dictionary) -> int: return x["id"])
		g.s["event"] = {"id": "bribe", "star": ids[0], "rand": ids[1], "rand2": ids[2]}
		var before: int = g.s["coins"]
		Event.choose(g, 0)
		var paid: int = int(g.s["coins"]) - before
		assert_int(paid).is_greater(100)
		Event.settle_deal(g, win)
		assert_int(int(g.s["coins"]) - before).is_equal(maxi(-before, -paid) if win else paid)
		assert_bool(g.s["deal"].is_empty()).is_true()


func test_five_leagues_become_ten() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	g.s["v"] = 2
	g.s["league"] = 4
	g.s["best_league"] = 3
	g.s["been"] = [1, 2]
	var n: Game = Game.from_save(bytes_to_var(var_to_bytes(g.to_save())))
	assert_int(int(n.s["league"])).is_equal(8)
	assert_int(int(n.s["best_league"])).is_equal(6)
	assert_int(n.tier()).is_equal(2)
	assert_array(n.s["been"]).is_equal([10, 8])


func test_stories_go_on() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	var ids: Array = [g.s["glads"][0]["id"], g.s["glads"][1]["id"], g.s["glads"][2]["id"]]
	g.s["event"] = {"id": "debt", "star": ids[0], "rand": ids[1], "rand2": ids[2]}
	Event.choose(g, 1)
	var day: int = int(g.s["soon"][0]["day"])
	assert_int(day - int(g.s["day"])).is_between(3, 8)
	var seen: bool = false
	for d: int in 16:
		if str(g.s["event"].get("id", "")) == "debt2":
			seen = true
			assert_int(int(g.s["day"])).is_greater_equal(day)
			assert_int(g.s["event"]["rand"]).is_equal(ids[1])
		Night.end_day(g)
	assert_bool(seen or ids.any(func(i: int) -> bool: return g.glad(i).is_empty())).is_true()


func test_saves_from_before_still_play() -> void:
	var g: Game = Game.start("الف", 0, 0, 15)
	for d: int in 5:
		Night.end_day(g)
	var old: Dictionary = bytes_to_var(var_to_bytes(g.to_save()))
	var s: Dictionary = old["s"] if old.has("s") else old
	for k: String in ["seed", "quest", "stat", "ach", "rival", "soon", "past_events", "best_league"]:
		s.erase(k)
	var n: Game = Game.from_save(old)
	assert_int(Quest.open(n).size()).is_equal(3)
	assert_int(Fate.honours(n).size()).is_equal(Fate.HONOURS.size())
	Fate.letter(n)
	for d: int in Game.DAYS:
		Night.end_day(n)
	assert_int(int(n.s["season"])).is_equal(2)
	assert_bool(Fate.rival(n).is_empty()).is_false()
