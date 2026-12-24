class_name Cup
extends RefCounted
## The knock-out cup of a league: 16 schools and free fighters, one fighter each, somebody new every round if you like.
## Losers go on in the lower half of their block, so every school has a fight on every cup day and ends with a place 1..16.
## Entrants 0..9 are the league teams, 10..15 the free fighters in s["cup"]["lone"].

const NAMES: Array[String] = ["یک‌هشتم نهایی", "یک‌چهارم نهایی", "نیمه‌نهایی", "فینال"]
const COINS: Array[int] = [500, 260, 160, 120, 80, 80, 70, 70, 50, 50, 40, 40, 30, 30, 30, 30]
const GEMS: Array[int] = [30, 15, 8, 6, 3, 3, 3, 3, 0, 0, 0, 0, 0, 0, 0, 0]


static func draw(g: Game) -> void:
	var lone: Array = []
	var first: bool = int(g.s["season"]) == 1
	for i: int in 6:
		var x: Dictionary = Glad.make(g.rng, g._id(), g.tier(), 0 if first else 1 + i % 2, g.half())
		g._own_name(x)
		g._own_face(x, g.s["glads"] + lone.map(func(o: Dictionary) -> Dictionary: return o["glads"][0]))
		if first:
			for st: String in Glad.STATS:
				x[st] = maxi(6, int(x[st]) - 5)
		lone.append({"id": g._id(), "name": "%s، جنگجوی آزاد" % x["name"], "glads": [x]})
	var line: Array = range(16)
	g.rng.shuffle(line)
	if first:                                        # a new school meets a free fighter first
		var me: int = line.find(0)
		var o: int = me + 1 if me % 2 == 0 else me - 1
		if int(line[o]) < 10:
			var j: int = line.find(10)
			line[j] = line[o]
			line[o] = 10
	g.s["cup"] = {"line": line, "round": 0, "lone": lone, "place": 0, "log": []}


static func pairs(g: Game) -> Array:
	var l: Array = g.s["cup"]["line"]
	var r: Array = []
	for i: int in 8:
		r.append([l[i * 2], l[i * 2 + 1]])
	return r


## First and last place still possible for an entrant.
static func span(g: Game, idx: int) -> Array[int]:
	var size: int = 16 >> mini(4, int(g.s["cup"]["round"]))
	var block: int = (g.s["cup"]["line"] as Array).find(idx) / size
	return [block * size + 1, block * size + size]


static func title(g: Game, idx: int = 0) -> String:
	var p: Array[int] = span(g, idx)
	var r: int = mini(3, int(g.s["cup"]["round"]))
	if p[0] == 1:
		return NAMES[r]
	return "رده‌بندی، جایگاه %d تا %d" % [p[0], p[1]] if p[1] - p[0] > 1 else "نبرد برای جایگاه %d" % p[0]


## After all fights of a cup day: winners to the upper half of their block, losers to the lower one.
static func advance(g: Game) -> void:
	var c: Dictionary = g.s["cup"]
	var size: int = 16 >> int(c["round"])
	var l: Array = c["line"]
	var next: Array = []
	for b: int in 16 / size:
		var up: Array = []
		var down: Array = []
		for i: int in size / 2:
			var pair: Array = [l[b * size + i * 2], l[b * size + i * 2 + 1]]
			var w: int = 0
			for r: Dictionary in g.s["played"]:
				if r["pair"] == pair:
					w = r["winner"]
			up.append(pair[w])
			down.append(pair[1 - w])
		next.append_array(up + down)
	c.get_or_add("log", []).append(l)
	c["line"] = next
	c["round"] = int(c["round"]) + 1
	if int(c["round"]) == 4:
		_prize(g)


static func _prize(g: Game) -> void:
	var place: int = (g.s["cup"]["line"] as Array).find(0) + 1
	g.s["cup"]["place"] = place
	var coins: int = g.money(COINS[place - 1]) * (2 if Edict.is_on(g, "emperor") else 1)
	Books.note(g, "other")
	g.s["coins"] = int(g.s["coins"]) + coins
	Books.note(g, "fight")
	g.s["gems"] = int(g.s["gems"]) + GEMS[place - 1]
	g.log_day("trophy", "جام تمام شد؛ جایگاه تو: %d از ۱۶. جایزه: %d سکه%s" % [place, coins, " و %d الماس" % GEMS[place - 1] if GEMS[place - 1] > 0 else ""])
	g.news("جام «%s» به «%s» رسید." % [DB.c()["leagues"][int(g.s["league"]) - 1]["place"], g.party(g.s["cup"]["line"][0])["name"]])
	var champ: Dictionary = Bots.find(g, int(g.party(g.s["cup"]["line"][0])["id"]))
	if not champ.is_empty():
		champ["cups"] += 1
		Bots.note(g, champ, "جام را بالای سر برد!")
	if place == 1:
		g.s["cups"] = int(g.s.get("cups", 0)) + 1
		g.s["fame"] = int(g.s["fame"]) + 15
		var it: Dictionary = Items.make(g.rng, g._id(), g.tier(), "", 2, g.half())
		g.s["items"].append(it)
		g.log_day("star", "جایزه‌ی قهرمان جام: %s" % Items.name(it))
		g.s["cup_won"] = {"item": Items.name(it), "league": g.s["league"]}
		Season.trophy(g, "cup")
