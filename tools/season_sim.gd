extends SceneTree
## A simple free player (never spends gems) plays seasons. -- <players> <seasons> <seed>


func _init() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var n: int = int(a[0])
	var seasons: int = int(a[1])
	var t0: int = Time.get_ticks_msec()
	var per: Array = []
	for z: int in seasons:
		per.append([0, 0, 0, 0, 0])
	var deaths: int = 0
	var broke: int = 0
	for p: int in n:
		var g: Game = Game.start("x", 0, 0, int(a[2]) + p)
		for d: int in seasons * 10:
			_play(g)
			g.end_day()
			broke += 1 if int(g.s["coins"]) == 0 else 0
			if d % 10 == 9:
				var e: Dictionary = g.s["season_end"]
				var r: Array = per[d / 10]
				r[0] += int(e["rank"]); r[1] += int(e["old"]); r[2] += int(g.s["coins"]); r[3] += g.s["glads"].size(); r[4] += int(e["new"])
		deaths += g.s["hall"].filter(func(h: Dictionary) -> bool: return h["why"] == "dead").size()
	for z: int in seasons:
		print("season %d: rank %.1f league %.1f -> %.1f coins %d team %.1f" % [z + 1, per[z][0] / float(n), per[z][1] / float(n), per[z][4] / float(n), per[z][2] / n, per[z][3] / float(n)])
	print("deaths/season %.2f  broke days %d  %.1fs" % [deaths / float(n * seasons), broke, (Time.get_ticks_msec() - t0) / 1000.0])
	quit()


func _play(g: Game) -> void:
	if not g.s["event"].is_empty():
		g.choose_event(g.rng.range_int(0, 1))
	for x: Dictionary in g.s["glads"].duplicate():
		if g.promise_due(x):
			g.free_glad(x)
	while g.s["glads"].size() < mini(6, g.capacity()) and not g.s["market"].is_empty():
		var bi: int = -1
		for i: int in g.s["market"].size():
			if int(g.s["market"][i]["price"]) <= int(g.s["coins"]) and (bi < 0 or Glad.power(g.s["market"][i]["g"]) > Glad.power(g.s["market"][bi]["g"])):
				bi = i
		if bi < 0 or g.buy_glad(bi) != "":
			break
	var worst: Dictionary = g.s["glads"][0]
	for x: Dictionary in g.s["glads"]:
		if Glad.power(x) < Glad.power(worst):
			worst = x
	if g.s["glads"].size() >= 6 and int(worst.get("sale", 0)) == 0:
		g.list_for_sale(worst, Glad.value(worst))
	for it: Dictionary in g.s["shop"].duplicate():
		if Items.price(it) < int(g.s["coins"]) * 45 / 100:
			g.buy_item(it["id"])
			g.fix_lineup()
			for id: int in g.s["lineup"]:
				g.auto_equip(g.glad(id))
	for it: Dictionary in g.s["items"].duplicate():
		if g.s["items"].size() > 6:
			g.sell_item(it["id"])
	if int(g.s["coins"]) > 500:
		g.build(["yard", "stands", "infirmary", "smithy", "kitchen"][int(g.s["day"]) % 5])
	var i: int = 0
	for x: Dictionary in g.s["glads"]:
		x["train"] = Glad.STATS[(i + int(g.s["day"])) % 4] if int(x["energy"]) > 45 else "rest"
		i += 1
	if not g.my_pair().is_empty():
		g.auto_lineup()
