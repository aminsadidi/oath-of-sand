extends GdUnitTestSuite
## The other schools: they keep their number, their names and a past that adds up, and they get wiser towards Rome.


func _whole(g: Game) -> void:
	var bots: Array = g.s["world"]["bots"]
	assert_int(bots.size()).is_equal(99)
	var names: Dictionary = {}
	var owners: Dictionary = {}
	for b: Dictionary in bots:
		names[b["name"]] = true
		owners[b["owner"]] = true
		assert_int(int(b["titles"])).is_less_equal(int(b["w"]))
		if b["hist"].size() > 1:
			assert_int(absi(int(b["hist"][0][1]) - int(b["hist"][1][1]))).is_less_equal(1 if int(b["id"]) != int(Fate.rival(g)["team"]) else 9)
	assert_int(names.size()).is_equal(99)
	assert_int(owners.size()).is_equal(99)
	assert_bool(names.has(g.s["school"])).is_false()
	for lg: int in range(1, 11):
		assert_int(Bots._of(g, lg).size()).is_equal(9 if lg == int(g.s["league"]) else 10)
	for t: Dictionary in g.s["teams"].slice(1):
		assert_int(int(Bots.find(g, int(t["id"]))["lg"])).is_equal(int(g.s["league"]))
		assert_int(t["glads"].size()).is_equal(6)


func test_world_stays_whole() -> void:
	var g: Game = Game.start("الف", 0, 0, 8)
	_whole(g)
	for season: int in 3:
		for d: int in Game.DAYS:
			Night.end_day(g)
		_whole(g)
	assert_int(g.s["hist"].size()).is_equal(3)
	assert_bool(g.s["world"]["bots"].any(func(b: Dictionary) -> bool: return b["log"].size() > 3)).is_true()


func test_tables_grow_and_end_as_told() -> void:
	var g: Game = Game.start("الف", 0, 0, 8)
	var a: Array = Bots.standings(g, 4, 5)
	assert_array(Bots.standings(g, 4, 5)).is_equal(a)
	assert_int(int(a[0]["w"]) + int(a[0]["l"])).is_equal(5)
	assert_int(int(Bots.standings(g, 4, 9)[0]["w"]) + int(Bots.standings(g, 4, 9)[0]["l"])).is_equal(9)


## The same tired team in the hands of a village owner and of a master of Rome.
func test_wiser_towards_rome() -> void:
	assert_int(Bots.wit(1)).is_greater(Bots.wit(10) + 50)
	var g: Game = Game.start("الف", 0, 0, 8)
	var t: Dictionary = g.s["teams"][3]
	var b: Dictionary = Bots.find(g, int(t["id"]))
	b["gift"] = 0
	var good: Dictionary = {}
	for lg: int in [10, 1]:
		b["lg"] = lg
		good[lg] = 0
		for d: int in 60:
			g.s["day"] = 100 + d
			for i: int in 6:
				t["glads"][i]["energy"] = 5 if (i + d) % 3 == 0 else 100
				t["glads"][i]["pop"] = 40 if i == 0 else 0
			for x: Dictionary in Bots.lineup(g, t, 3, false)["glads"]:
				good[lg] += 1 if int(x["energy"]) == 100 else 0
	assert_int(good[1]).is_greater(good[10])


func test_old_saves_get_neighbours_with_a_past() -> void:
	var g: Game = Game.start("الف", 0, 0, 8)
	for d: int in 4:
		Night.end_day(g)
	var names: Array = g.s["teams"].map(func(t: Dictionary) -> String: return t["name"])
	g.s.erase("world")
	g.s["v"] = 3
	var n: Game = Game.from_save(bytes_to_var(var_to_bytes(g.to_save())))
	assert_array(n.s["teams"].map(func(t: Dictionary) -> String: return t["name"])).is_equal(names)
	assert_str(Bots.find(n, int(Fate.rival(n)["team"]))["owner"]).is_equal(Fate.rival(n)["owner"])
	for d: int in Game.DAYS:
		Night.end_day(n)
	_whole(n)
