extends GdUnitTestSuite
## Tactics, paths, form, the account book, the road of honour, the coach.


func test_ring_is_a_circle() -> void:
	for t: String in Tactic.RING:
		assert_int(Tactic.versus(t, Tactic.beats(t))).is_equal(1)
		assert_int(Tactic.versus(Tactic.beats(t), t)).is_equal(-1)
		assert_int(Tactic.versus(t, t)).is_equal(0)
		assert_str(Tactic.beats(Tactic.beaten_by(t))).is_equal(t)


## The page says: each tactic beats the next. The arena must agree.
func test_ring_holds_on_the_sand() -> void:
	for t: String in Tactic.RING:
		var rng: Pcg32 = Pcg32.new(8)
		var won: int = 0
		for f: int in 90:
			var a: Array = [Glad.make(rng, 1, 2, 2), Glad.make(rng, 2, 2, 2)]
			var z: Array = a.duplicate(true)
			z[0]["id"] = 3
			z[1]["id"] = 4
			var o: Array = [Game.DEFAULT_ORDER, Game.DEFAULT_ORDER]
			var b: Battle = Battle.new({"id": 1, "name": "", "glads": a, "orders": o, "bonds": {}, "tac": t}, {"id": 1, "name": "", "glads": z, "orders": o, "bonds": {}, "tac": Tactic.beats(t)}, f)
			b.run_all()
			won += int(b.winner == 0)
		assert_int(won).override_failure_message("%s beats %s only %d of 90" % [t, Tactic.beats(t), won]).is_greater(46)


func test_past_is_stable_and_grows() -> void:
	var g: Game = Game.start("الف", 0, 0, 4)
	var pair: Array = g.my_pair()
	var id: int = int(g.party(pair[1 - pair.find(0)])["id"])
	var was: Array = Tactic.past(g, id)
	assert_int(was.size()).is_equal(Tactic.KEEP)
	assert_array(Tactic.past(g, id)).is_equal(was)
	Field.play_pair(g, pair)
	assert_int((g.s["tacs"][str(id)] as Array).size()).is_equal(1)
	assert_int(Tactic.past(g, Game.ME).size()).is_equal(1)
	assert_int(int(g.s["tac_xp"][g.s["tac"]])).is_equal(1)


func test_tactic_can_change_once() -> void:
	var g: Game = Game.start("الف", 0, 0, 4)
	var b: Battle = Field.make_battle(g, g.my_pair())
	var me: int = g.my_pair().find(0)
	b.open()
	assert_bool(b.order(me, "tactic", 0)).is_false()          # it is the one we have
	assert_bool(b.order(me, "tactic", 2)).is_true()
	assert_str(b.tac[me]).is_equal("wall")
	assert_str(b.tac_first[me]).is_equal("rush")
	assert_bool(b.order(me, "tactic", 3)).is_false()
	b.run_all()
	assert_bool(b.winner in [0, 1]).is_true()


func test_every_gift_changes_something() -> void:
	for id: String in Gift.ALL:
		var x: Dictionary = Glad.make(Pcg32.new(3), 1, 3, 2)
		x["cls"] = "secutor"
		x["str"] = 95
		x["gifts"] = []
		var was: Dictionary = Glad.derive(x)
		var plain: int = Gift.factor(x)
		x["gifts"] = [id]
		assert_bool(Glad.derive(x) != was or Gift.sum(x, "learn") != 0).override_failure_message(id + " gives nothing").is_true()
		assert_bool(Gift.factor(x) < plain if Gift.rank(id) == 0 else Gift.factor(x) > plain).override_failure_message(id + " has no price").is_true()


## Luck decides, places are limited, the gifted have more of them and cost far more.
func test_gifts_come_by_luck_into_limited_places() -> void:
	var r: Pcg32 = Pcg32.new(8)
	var good: Array = [0, 0]
	var price: Array = [0, 0]
	var room: Array = [0, 0]
	for i: int in 300:
		var x: Dictionary = Glad.make(r, i, 2, 0)
		var k: int = 0 if int(x["talent"]) <= 2 else 1 if int(x["talent"]) >= 4 else -1
		x["wins"] = 90
		Gift.grow(r, x)
		assert_int(Gift.used(x)).is_less_equal(Gift.places(x))
		assert_int(Gift.places(x)).is_between(2, 7)
		if k < 0:
			continue
		good[k] += int(Gift.list(x).any(func(id: String) -> bool: return Gift.rank(id) >= 3))
		if price[k] == 0 or k == 1:
			price[k] = maxi(price[k], Glad.value(x))
		room[k] = maxi(room[k], Gift.places(x))
	assert_int(room[1]).is_greater(room[0])
	assert_int(price[1]).is_greater(price[0] * 2)
	var y: Dictionary = Glad.make(r, 999, 1, 0)
	while Gift.give(r, y) != "":
		pass
	assert_int(Gift.room(y)).is_equal(0)


## What an older save had chosen turns into gifts.
func test_old_paths_become_gifts() -> void:
	var x: Dictionary = Glad.make(Pcg32.new(4), 5, 1, 0)
	x.erase("gifts")
	x.erase("places")
	x["path"] = [0, 1]
	assert_int(Gift.gifts(x).size()).is_equal(2)
	assert_bool(x.has("path")).is_false()
	assert_int(Gift.used(x)).is_less_equal(Gift.places(x))


func test_form_peaks_for_one_day() -> void:
	var x: Dictionary = Glad.make(Pcg32.new(3), 1, 1, 0)
	for i: int in 5:
		Form.night(x, true)
	assert_int(Form.promise(x)).is_greater(3)
	Form.night(x, false)
	assert_int(Form.peak(x)).is_greater(3)
	Form.night(x, true)
	assert_int(Form.peak(x)).is_equal(0)


func test_books_add_up() -> void:
	var g: Game = Game.start("الف", 0, 0, 12)
	var first: int = int(g.s["coins"])
	for d: int in Game.DAYS - 1:
		Night.end_day(g)
	var sum: int = 0
	for k: String in g.s["books"]["now"]:
		assert_bool(Books.KINDS.has(k)).is_true()
		sum += int(g.s["books"]["now"][k])
	Books.note(g, "other")
	sum = 0
	for k: String in g.s["books"]["now"]:
		sum += int(g.s["books"]["now"][k])
	assert_int(first + sum).is_equal(int(g.s["coins"]))
	Night.end_day(g)
	assert_bool(g.s["season_end"].has("aim")).is_true()
	assert_bool(g.s["aim"].is_empty()).is_false()


func test_road_pays_once_and_nothing_is_lost() -> void:
	var g: Game = Game.start("الف", 0, 0, 12)
	Road.walk(g, Road.STEP * 4)
	assert_int(Road.at(g)).is_equal(4)
	assert_array(Road.take(g, 1, 0)).is_empty()
	assert_array(Road.take(g, 0, 3)).is_equal(["scroll", 1])
	assert_array(Road.take(g, 0, 3)).is_empty()
	assert_bool(Coach.open(g)).is_true()
	assert_bool(Coach.open(g)).is_false()
	assert_bool(Store.deliver(g, "road")).is_true()
	assert_bool(Store.can(g, "road")).is_false()
	var n: int = Road.waiting(g)
	assert_int(n).is_equal(7)
	g.s["day"] = int(g.s["day"]) + Road.DAYS
	Road.morning(g)
	assert_int(Road.waiting(g)).is_equal(0)
	assert_int(int(g.s["bag"]["scroll"])).is_equal(3)
	assert_bool(g.s["road"]["gold"]).is_false()


func test_coach_names_the_result() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	var pair: Array = g.my_pair()
	var me: int = pair.find(0)
	var b: Battle = Field.make_battle(g, pair)
	var k: Dictionary = Coach.keep(b)
	b.run_all()
	Field.apply_battle(g, pair, b, [])
	var l: Array = Coach.reasons(k, b, me)
	assert_bool(l[0]["good"]).is_equal(b.winner == me)
	var before: String = var_to_str(k)
	for i: int in 3:
		Coach.again(k, me, "wall", i)
	assert_str(var_to_str(k)).is_equal(before)
	assert_str(Coach.advice(k, b, me, {"rush": 50})).is_not_empty()


func test_edicts() -> void:
	var g: Game = Game.start("الف", 0, 0, 5)
	assert_str(Edict.now(g)).is_empty()
	g.s["edict"] = "wood"
	assert_int(Edict.risk(g, 40)).is_equal(0)
	g.s["edict"] = "blood"
	assert_int(Edict.risk(g, 20)).is_equal(30)


## The last ten days of a month: the golden lane goes on into the next month, once.
func test_late_golden_road_counts_twice() -> void:
	var g: Game = Game.start("x", 0, 0, 5)
	while Road.left(g) > Road.LATE:
		Night.end_day(g)
	Road.gild(g)
	assert_bool(g.s["road"]["gold"]).is_true()
	var month: int = g.s["road"].hash()
	for i: int in Road.LATE + 1:
		Night.end_day(g)
	assert_bool(g.s["road"].hash() != month and g.s["road"]["gold"]).is_true()
	for i: int in 32:
		Night.end_day(g)
	assert_bool(g.s["road"]["gold"]).is_false()


## Everybody dead and the purse empty: somebody knocks at the door, so the game can go on.
func test_empty_poor_school_gets_a_volunteer() -> void:
	var g: Game = Game.start("x", 0, 0, 6)
	g.s["glads"].clear()
	g.s["coins"] = 0
	Night.end_day(g)
	assert_int(g.s["glads"].size()).is_greater(0)


## A letter from an older version that no longer exists must not lock the day.
func test_unknown_event_is_dropped() -> void:
	var g: Game = Game.start("x", 0, 0, 7)
	g.s["event"] = {"id": "no_such_letter", "star": 0, "rand": 0, "rand2": 0}
	var h: Game = Game.from_save(g.to_save().duplicate(true))
	assert_bool(h.s["event"].is_empty()).is_true()
	Night.end_day(h)


func test_vow_gives_one_ability_a_season() -> void:
	var g: Game = Game.start("آزمون", 0, 0, 3)
	var x: Dictionary = g.s["glads"][0]
	x["places"] = 6
	x["gifts"] = []
	x["abil"] = []
	g.s["gems"] = 500
	assert_str(Roster.vow(g, x)).is_equal("")
	assert_int(Gift.used(x)).is_equal(1)
	assert_int(int(g.s["gems"])).is_equal(450)
	assert_str(Roster.vow(g, x)).is_not_equal("")
	assert_int(int(g.s["gems"])).is_equal(450)


func test_camp_goes_on_when_the_nightly_training_changes() -> void:
	var g: Game = Game.start("آزمون", 0, 0, 3)
	var x: Dictionary = g.s["glads"][0]
	g.s["lineup"] = []
	g.s["coins"] = 500
	x["camp"] = 2
	x["drill"] = "agi"
	x["train"] = "rest"
	var was: int = int(x["agi"]) * 100 + int(x["xp"].get("agi", 0))
	Drill._camp_day(g, x)
	assert_int(int(x["agi"]) * 100 + int(x["xp"].get("agi", 0))).is_greater(was)


func test_nobody_is_made_of_air() -> void:
	var g: Game = Game.start("آزمون", 0, 0, 3)
	var x: Dictionary = g.s["glads"][0]
	x["agi"] = 100
	x["str"] = 100
	x["abil"] = []
	x["gifts"] = Gift.ALL.keys().filter(func(k: String) -> bool: return Gift.ALL[k][3].get("dodge", 0) > 0)
	assert_int(int(Glad.derive(x)["dodge"])).is_between(20, 60)


func test_one_real_day_is_one_fight() -> void:
	var g: Game = Game.start("آزمون", 0, 0, 3)
	Clock.at = 20000 * Clock.DAY - Clock.EAST + 9 * 3600           # nine in the morning
	Clock.begin(g)
	assert_str(Clock.phase(g)).is_equal("free")
	Night.end_day(g)
	g.s["real"] = int(g.s["real"]) + 1
	assert_int(Clock.behind(g)).is_equal(0)
	assert_str(Clock.phase(g)).is_equal("wait")
	Clock.at = 20001 * Clock.DAY - Clock.EAST + g.hour_of(g.my_pair()) * 3600 + 5
	assert_str(Clock.phase(g)).is_equal("open")
	Clock.at += Clock.GATE
	assert_str(Clock.phase(g)).is_equal("missed")
	Field.play_pair(g, g.my_pair())
	assert_str(Clock.phase(g)).is_equal("done")
	Clock.at = 20002 * Clock.DAY - Clock.EAST - 1
	assert_int(Clock.behind(g)).is_equal(0)
	Clock.at += 1
	assert_int(Clock.behind(g)).is_equal(1)
	Clock.at += 400 * Clock.DAY
	assert_int(Clock.behind(g)).is_equal(Game.DAYS)
	Clock.at = 0


func test_diamond_packs() -> void:
	var g: Game = Game.start("آزمون", 0, 0, 3)
	var had: int = g.s["gems"]
	assert_bool(Store.deliver(g, "gems_1")).is_true()
	assert_bool(Store.deliver(g, "gems_1")).is_true()
	assert_int(int(g.s["gems"]) - had).is_equal(150)                # the first one counts double
	assert_bool(Store.deliver(g, "start")).is_true()
	assert_bool(Store.can(g, "start")).is_false()
	Store.deliver(g, "card")
	Store.deliver(g, "card")
	assert_int(Store.card(g)).is_equal(60)
	had = g.s["gems"]
	for d: int in 62:
		g.s["day"] = int(g.s["day"]) + 1
		Store.morning(g)
	assert_int(int(g.s["gems"]) - had).is_equal(60 * Store.CARD_GEMS)
	var last: float = 1e9
	for id: String in Store.PACKS:                                  # bigger is always cheaper
		var per: float = float(Store.PRODUCTS[id]["toman"]) / int(Store.PRODUCTS[id]["gems"])
		assert_bool(per < last).is_true()
		last = per


func test_the_changer_always_lives_from_it() -> void:
	var g: Game = Game.start("آزمون", 0, 0, 3)
	for lg: int in range(10, 0, -1):
		for was: int in [mini(10, lg + 1), lg, maxi(1, lg - 1)]:
			g.s["league"] = lg
			g.s["lg_was"] = was
			for n: int in [1, 7, 50, 333]:
				assert_int(Exchange.coins_for(g, n)).is_less(Exchange.price_of(g, n))
	g.s["lg_was"] = 10                            # buying before a promotion and selling after it
	g.s["league"] = 10
	var cost: int = Exchange.price_of(g, 100)
	g.s["league"] = 9
	assert_int(Exchange.coins_for(g, 100)).is_less(cost)
	g.s["league"] = 10
	for i: int in 3:                              # the thing itself is always the better buy
		var gems: int = Store.PRODUCTS[Store.PACKS[i]]["gems"]
		var coins: int = Store.PRODUCTS[Store.PURSES[i]]["coins"]
		assert_int(Store.PRODUCTS[Store.PACKS[i]]["toman"]).is_equal(Store.PRODUCTS[Store.PURSES[i]]["toman"])
		assert_int(Exchange.coins_for(g, gems)).is_less(coins)
		assert_int(Exchange.price_of(g, gems)).is_greater(coins)
	for much: int in [75, 150, 390, 1850]:        # and a thing bought directly is cheaper than through him
		for lg: int in [10, 6, 1]:
			g.s["league"] = lg
			g.s["lg_was"] = lg
			assert_int(Exchange.coins_for(g, Exchange.direct(g, g.money(much)))).is_less(g.money(much))
			assert_int(Exchange.coins_for(g, Exchange.direct(g, g.money(much), true))).is_less(g.money(much))
	g.s["league"] = 10
	g.s["lg_was"] = 10
	g.s["gems"] = 100
	g.s["coins"] = 5000
	assert_str(Exchange.to_coins(g, 100)).is_equal("")
	assert_str(Exchange.to_gems(g, Exchange.most(g))).is_equal("")
	assert_int(int(g.s["coins"])).is_between(0, 9)
	assert_str(Exchange.to_coins(g, 99999)).is_equal(Game.POOR)


func test_some_men_cost_diamonds_some_coins() -> void:
	var g: Game = Game.start("آزمون", 0, 0, 3)
	var seen: Array = [0, 0]
	for d: int in 60:
		g.s["market"] = []
		Trade.stock(g)
		var dear: Array = g.s["market"].filter(func(o: Dictionary) -> bool: return Trade.gems(g, o) > 0)
		assert_int(dear.size()).is_less_equal(Trade.GEM_MOST)
		assert_bool(dear.all(func(o: Dictionary) -> bool: return int(o["g"]["talent"]) >= 3)).is_true()
		seen[0] += dear.size()
		seen[1] += g.s["market"].size() - dear.size()
	assert_int(seen[0]).is_greater(20)
	assert_int(seen[1]).is_greater(180)
	var i: int = -1
	while i < 0:
		g.s["market"] = []
		Trade.stock(g)
		for k: int in g.s["market"].size():
			if Trade.gems(g, g.s["market"][k]) > 0 and Trade.need(g, g.s["market"][k]["g"]) == 0:
				i = k
	var cost: int = Trade.gems(g, g.s["market"][i])
	g.s["build"]["barracks"] = 5
	g.s["coins"] = 99999
	g.s["gems"] = cost - 1
	assert_str(Trade.buy(g, i)).is_equal(Game.POOR)
	g.s["gems"] = cost
	assert_str(Trade.buy(g, i)).is_equal("")
	assert_int(int(g.s["gems"])).is_equal(0)
	assert_int(int(g.s["coins"])).is_equal(99999)
