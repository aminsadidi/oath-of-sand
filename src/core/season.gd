class_name Season
extends RefCounted
## Thirteen days: fixtures and cup at the start; prizes, promotion and relegation at the end.


static func begin(g: Game) -> void:
	if not g.s.has("been"):
		g.s["been"] = []
	if not g.s.has("world"):
		Bots.create(g)
	g.s["teams"] = [_team(g, Game.ME, g.s["school"], [])] + Bots.neighbours(g)
	if not (int(g.s["league"]) in g.s["been"]):
		g.s["been"].append(int(g.s["league"]))
	g.s["sizes"] = [2, 3, 2, 3, 4, 3, 2, 4, 3] if int(g.s["season"]) == 1 else (DB.c()["leagues"][int(g.s["league"]) - 1]["sizes"] as Array).map(func(x: float) -> int: return int(x))
	if int(g.s["season"]) > 1:
		g.rng.shuffle(g.s["sizes"])
	g.s["quits"] = 0
	g.s["tale"] = {}                     # day of the season -> own fight won
	g.s["fixtures"] = []
	var ring: Array = range(1, 10)
	for d: int in 9:
		var l: Array = [0] + ring
		var day: Array = []
		for i: int in 5:
			day.append([l[i], l[9 - i]] if d % 2 == 0 else [l[9 - i], l[i]])
		g.s["fixtures"].append(day)
		ring.push_front(ring.pop_back())
	g.s["sday"] = 1
	g.s["played"] = []
	Fate.keep_rival(g)
	Cup.draw(g)


static func _team(g: Game, id: int, name: String, gl: Array) -> Dictionary:
	return {"id": id, "name": name, "glads": gl, "w": 0, "l": 0, "pts": 0, "diff": 0}


static func close(g: Game) -> void:
	var t: Array = g.table()
	var me: int = g.rank_of(Game.ME)
	var gems: int = [40, 25, 15, 10, 8, 6, 5, 5, 3, 3][me - 1]
	var coins: int = g.money([400, 280, 200, 150, 120, 100, 80, 70, 60, 60][me - 1])
	var aim: Dictionary = Books.judge(g)
	g.s["gems"] += gems
	g.s["coins"] += coins
	Books.note(g, "gift")
	var old: int = g.s["league"]
	g.s["lg_was"] = old
	if me <= 2 and old > 1 and int(g.s.get("quits", 0)) < 3:
		g.s["league"] = old - 1
	if (me >= 9 or int(g.s.get("quits", 0)) >= 3) and old < Game.LAST:
		g.s["league"] = old + 1
	if me == 1:
		g.s["titles"] += 1
		trophy(g, "league", old)
		if old == 1:
			g.s["reign"] = int(g.s.get("reign", 0)) + 1
		for o: Dictionary in g.s["glads"]:
			g.change(o, "loyalty", 15 if o["wish"] == "glory" else 5)
	g.s["came_from"] = old
	g.s["season_end"] = {"aim": aim, "rank": me, "gems": gems, "coins": coins, "old": old, "new": g.s["league"], "champion": t[0]["name"], "season": g.s["season"], "w": g.s["teams"][0]["w"], "l": g.s["teams"][0]["l"], "cup": g.s["cup"].get("place", 0),
		"top": t.slice(0, 3).map(func(x: Dictionary) -> Dictionary: return {"id": x["id"], "name": x["name"], "pts": x["pts"], "glads": []}),
		"star": _star(g), "fell": g.s["hall"].filter(func(h: Dictionary) -> bool: return h["why"] == "dead" and h["season"] == g.s["season"]).map(func(h: Dictionary) -> String: return h["name"])}
	g.news("فصل تمام شد. قهرمان «%s»: «%s»." % [DB.c()["leagues"][old - 1]["name"], t[0]["name"]])
	Bots.season_over(g, t, old)
	for o: Dictionary in g.s["glads"].duplicate():
		o["age"] += 1
		if int(o["age"]) >= 35:
			for st: String in ["str", "agi", "end"]:
				o[st] = maxi(5, int(o[st]) - 2)
			g.log_day("star", "%s پیرتر شده و کندتر می‌جنگد. شاید وقت مربی شدن است." % o["name"])
	g.s["season"] += 1
	begin(g)
	Edict.draw(g)
	Tactic.forget(g)
	Books.new_season(g)
	g.s["opening"] = g.s["season"]


## The fighter with the most wins since the last season: {"id", "wins"}. Also resets the counting for the next one.
static func _star(g: Game) -> Dictionary:
	var best: Dictionary = {}
	for x: Dictionary in g.s["glads"]:
		var n: int = int(x["wins"]) - int(x.get("wins_then", 0))
		if best.is_empty() or n > int(best["wins"]):
			best = {"id": x["id"], "wins": n}
		x["wins_then"] = x["wins"]
	return best


## A trophy for the shelf in the hall of memory.
static func trophy(g: Game, kind: String, league: int = 0) -> void:
	if not g.s.has("shelf"):
		g.s["shelf"] = []
	g.s["shelf"].push_front({"kind": kind, "league": league if league > 0 else int(g.s["league"]), "season": g.s["season"]})
