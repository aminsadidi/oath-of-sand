extends GdUnitTestSuite
## The showpiece of a fighter and the grudge against a killer.


func _fight(g: Game) -> Battle:
	var b: Battle = Field.make_battle(g, g.my_pair())
	b.open()
	return b


func test_showpiece_once_and_only_when_loud() -> void:
	var g: Game = Game.start("الف", 0, 0, 4)
	var b: Battle = _fight(g)
	var me: int = g.my_pair().find(0)
	b.cheer[me] = 0.0
	assert_int(b.show_ready(me)).is_equal(-1)
	var i: int = -1
	for n: int in 400:
		b.add_cheer(me, 5.0)
		b.step()
		i = b.show_ready(me)
		if i >= 0:
			break
	assert_int(i).is_greater_equal(0)
	assert_bool(b.showpiece(i, 2)).is_true()
	assert_bool(b.step().any(func(e: Dictionary) -> bool: return e["t"] == "show")).is_true()
	assert_int(b.units[i].flair).is_equal(2)
	assert_bool(b.showpiece(i, 2)).is_false()
	assert_int(b.show_ready(me)).is_equal(-1)
	b.run_all()
	assert_bool(b.winner in [0, 1]).is_true()


func test_ring_grades() -> void:
	assert_int(Timing.grade(3.0)).is_equal(2)
	assert_int(Timing.grade(-30.0)).is_equal(1)
	assert_int(Timing.grade(90.0)).is_equal(0)


## Finds a fight in which one of ours falls, lets him die, and follows the killer.
func test_grudge_follows_and_ends() -> void:
	var g: Game = null
	for sd: int in 150:
		g = Game.start("الف", 0, 0, 40 + sd)
		var b: Battle = Field.make_battle(g, g.my_pair())
		b.run_all()
		var me: int = g.my_pair().find(0)
		var l: Array = b.units.filter(func(u: Battle.Unit) -> bool: return u.side == me and u.out == "down" and u.by >= 0)
		if not l.is_empty():
			Field.apply_battle(g, g.my_pair(), b, [l[0].i])
			break
	var f: Dictionary = Grudge.now(g)
	assert_bool(f.is_empty()).is_false()
	for season: int in 3:
		g.s["league"] = [10, 7, 9][season]
		for d: int in Game.DAYS:
			if Grudge.now(g).is_empty():
				return                                  # somebody got him: also an end
			assert_int(g.s["teams"].slice(1).filter(func(t: Dictionary) -> bool: return not Grudge.among(g, t).is_empty()).size()).is_equal(1)
			Night.end_day(g)
	assert_int(g.s["teams"].slice(1).filter(func(t: Dictionary) -> bool: return t["glads"].size() != 6).size()).is_equal(0)


func test_revenge_counts() -> void:
	var g: Game = Game.start("الف", 0, 0, 4)
	var pair: Array = g.my_pair()
	var me: int = pair.find(0)
	var x: Dictionary = g.side_team(pair[1 - me])["glads"][0]
	x["nick"] = "قاتل ماکسیموس"
	g.s["grudge"] = {"id": x["id"], "name": x["name"], "victim": "ماکسیموس", "vid": 1, "team": 1, "day": 1, "met": 0, "face": {}}
	var b: Battle = Field.make_battle(g, pair)
	b.run_all()
	for u: Battle.Unit in b.units:
		if u.g["id"] == x["id"]:
			u.out = "down"
	var fame: int = g.s["fame"]
	var out: Array = Grudge.after(g, b, me, [], g.party(pair[1 - me]))
	assert_int(out.size()).is_equal(1)
	assert_bool(Grudge.now(g).is_empty()).is_true()
	assert_int(int(g.s["fame"])).is_equal(fame + 8)
	assert_str(x["nick"]).is_equal("")
