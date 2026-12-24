class_name Field
extends RefCounted
## The official fight of a day: who fights, who dies, and what is written into the save afterwards.


## Nobody fit to fight means giving up.
static func can_field(g: Game) -> bool:
	g.fix_lineup()
	return not g.sent().is_empty()


## The fight for a pair of today's fixtures. The same pair always gets the same seed.
static func make_battle(g: Game, pair: Array) -> Battle:
	var sd: int = int(g.s["season"]) * 100003 + int(g.s["day"]) * 1009 + int(pair[0]) * 31 + int(pair[1])
	var v: Dictionary = Venue.of(g, pair)
	var home: Dictionary = g.side_team(pair[0])
	home["roar"] = 0 if g.is_cup() else Venue.roar(int(v["level"]))
	return Battle.new(home, g.side_team(pair[1]), sd, {"hour": g.hour_of(pair), "size": g.size_today(), "sky": Fate.sky(g)})


static func play_pair(g: Game, pair: Array) -> Dictionary:
	if g.is_played(pair):
		return {}
	if 0 in pair and not can_field(g):
		give_up(g)
		return {"win": false, "coins": 0, "notes": [], "forfeit": true}
	var b: Battle = make_battle(g, pair)
	b.run_all()
	return apply_battle(g, pair, b, verdict(g, b))


## The fights of others that are still open today, ready to be reckoned.
static func open_fights(g: Game) -> Array[Battle]:
	var l: Array[Battle] = []
	for p: Array in g.today():
		if not (0 in p) and not g.is_played(p):
			var b: Battle = make_battle(g, p)
			b.set_meta("pair", p)
			l.append(b)
	return l


## Reckons them all at the same time, one on each core: a fight only reads the school and has dice of its own.
## Returns the task to wait for; afterwards write_down() puts the results into the save, always in the same order.
static func reckon(l: Array[Battle]) -> int:
	return WorkerThreadPool.add_group_task(func(i: int) -> void: l[i].run_all(), l.size(), -1, true)


static func write_down(g: Game, l: Array[Battle]) -> void:
	for b: Battle in l:
		apply_battle(g, b.get_meta("pair"), b, verdict(g, b))


## What giving up costs, for the warning on the screen.
static func quit_fine(g: Game) -> int:
	return mini(int(g.s["coins"]), g.money(60))


## Giving up today's fight: nobody bleeds, but the name of the school does. The third time in a season means relegation.
static func give_up(g: Game) -> void:
	var pair: Array = g.my_pair()
	if g.is_played(pair):
		return
	var me: int = pair.find(0)
	if not g.is_cup():
		var o: Dictionary = g.s["teams"][pair[1 - me]]
		g.s["teams"][0]["l"] += 1
		g.s["teams"][0]["diff"] -= g.size_today()
		o["w"] += 1
		o["pts"] += 3
		o["diff"] += g.size_today()
	g.s["played"].append({"pair": pair, "winner": 1 - me, "dead": [], "quit": true})
	g.s["coins"] = int(g.s["coins"]) - quit_fine(g)
	g.s["fame"] = maxi(0, int(g.s["fame"]) - 14)
	g.s["shame"] = int(g.s["day"]) + 3
	g.s["quits"] = int(g.s.get("quits", 0)) + 1
	_ran(g, false)
	Event.settle_deal(g, false)
	var bet: String = Patron.settle(g, false)
	if bet != "":
		g.news(bet)
	for x: Dictionary in g.s["glads"]:
		g.change(x, "morale", -14)
		g.change(x, "loyalty", -7)
		g.change(x, "pop", -4)
	g.news("«%s» در را باز نکرد و به میدان نیامد. مردم جلوی مدرسه تخم‌مرغ پرت کردند." % g.s["school"])
	g.log_day("skull", "از نبرد انصراف دادی: شهرت، روحیه، وفاداری و محبوبیت همه افتاد." + (" این سومین بار است؛ آخر فصل سقوط می‌کنی." if int(g.s["quits"]) == 3 else ""))


## Chance in percent. The infirmary helps own people, and the crowd is gentle with a school in its first season.
static func death_risk(g: Game, b: Battle, u: Battle.Unit, mercy: int = 0) -> int:
	var c: int = b.death_chance(u, mercy)
	if c > 0 and int(b.teams[u.side]["id"]) == Game.ME:
		c = maxi(0, c - int(g.s["build"]["infirmary"]) * 2 - Doctor.saves(g))
		if int(g.s["season"]) == 1:
			c = c / 2
	return Edict.risk(g, c)


## Decides who dies. mercy: unit index -> points the crowd took off the danger (-10..10).
static func verdict(g: Game, b: Battle, mercy: Dictionary = {}) -> Array:
	var dead: Array = []
	for u: Battle.Unit in b.units:
		var c: int = death_risk(g, b, u, int(mercy.get(u.i, 0)))
		if c > 0 and g.rng.range_int(1, 100) <= c:
			dead.append(u.i)
	return dead


## Writes a finished league fight into the save. Returns what the player should see.
static func apply_battle(g: Game, pair: Array, b: Battle, dead: Array) -> Dictionary:
	if g.is_played(pair):
		return {}
	var out: Dictionary = {"win": false, "coins": 0, "notes": []}
	var res: Dictionary = b.result()
	if 0 in pair:
		Books.note(g, "other")
		Patron.judge(g, b, pair.find(0))
	for side: int in 2:
		var t: Dictionary = g.party(pair[side])
		var won: bool = b.winner == side
		Tactic.remember(g, int(t["id"]), b.tac_first[side], won)
		if not g.is_cup():
			t["w" if won else "l"] += 1
			t["pts"] += 3 if won else 0
			t["form"] = ([won] + t.get("form", [])).slice(0, 5)
			if pair[side] != 0:
				Bots.fought(g, t, won, g.party(pair[1 - side])["name"])
		for u: Battle.Unit in b.units:
			if u.side == side:
				if not g.is_cup():
					t["diff"] += 1 if u.out == "" else -1
				_after_fight(g, u, b, won, u.i in dead, pair[side] == 0, out["notes"])
	g.s["played"].append({"pair": pair, "winner": b.winner, "dead": dead.map(func(i: int) -> String: return b.units[i].g["name"])})
	for i: int in dead:
		var u: Battle.Unit = b.units[i]
		var tn: String = b.teams[u.side]["name"]
		g.news("%s از «%s» روی شن ماند. میدان یک دقیقه ساکت شد." % [Glad.full_name(u.g), tn])
		if pair[u.side] == 0:
			Roster.remove(g, u.g, "dead")
		else:
			var team: Dictionary = g.party(pair[u.side])
			team["glads"].erase(u.g)
			if not 0 in pair:
				Grudge.lost(g, u.g)
			Bots.note(g, Bots.find(g, int(team["id"])), "%s را روی شن از دست داد." % u.g["name"])
			if pair[u.side] >= 10:
				team["glads"].append(Glad.make(g.rng, g._id(), g.tier(), 2, g.half()))
	if 0 in pair:
		var me: int = pair.find(0)
		out["win"] = b.winner == me
		g.s.get_or_add("tale", {})[int(g.s["sday"])] = out["win"]
		_my_result(g, pair, b, me, out)
		Books.note(g, "fight")
		Road.walk(g, Road.FIGHT + (Road.WIN if out["win"] else 0))
		var better: String = Tactic.drill(g, b.tac_first[me])
		if better != "":
			out["notes"].push_front(better)
		for l: String in Grudge.after(g, b, me, dead, g.party(pair[1 - me])):
			out["notes"].push_front(l)
	out["res"] = res
	return out


static func _after_fight(g: Game, u: Battle.Unit, b: Battle, won: bool, died: bool, mine: bool, notes: Array, official: bool = true) -> void:
	var x: Dictionary = u.g
	x.erase("weak")
	x["fought"] = g.s["day"]
	if official:
		x["wins" if won else "losses"] += 1
	for v: Battle.Unit in b.units:
		if v.side != u.side and v.out == "down" and v.by == u.i:
			x["kills"] += 1
	var pop: int = (5 if won else 1) + u.saves * 2 + (2 if u.out == "" else 0) + (-3 if u.out == "yield" else 0) + (3 if Glad.has(x, "noble") else 0)
	if not official:
		pop = mini(0, pop)
	if pop > 0:
		pop = pop * (100 + int(u.d["pop"]) + (100 if Glad.has(x, "fame") else 0) + (50 if Glad.has(x, "showman") else 0)) / 100
	g.change(x, "pop", pop)
	if died:
		return
	if not mine:
		x["injury"] = {"part": Items.pick(g.rng, DB.c()["injuries"].keys()), "days": g.rng.range_int(2, 4)} if u.out == "down" else {}
		g.change(x, "energy", -24)
		g.change(x, "morale", 5 if won else -4)
		Gift.grow(g.rng, x)
		return
	Kit.wear(g, x, notes)
	for id: String in Gift.grow(g.rng, x):
		notes.push_front("%s قابلیت تازه‌ای پیدا کرد: %s." % [x["name"], Gift.name(id)])
		g.s["gifted"] = g.s.get("gifted", []) + [[x["id"], id]]
	g.change(x, "energy", -26 - (8 if Glad.has(x, "showman") else 0))
	g.change(x, "morale", 9 if won else -8)
	g.change(x, "loyalty", (3 if won else 0) + (2 if won and x["wish"] in ["fame", "glory"] else 0))
	x["bench"] = -1
	x["off_habit"] = maxi(0, int(x["off_habit"]) - 1)
	if official and not won and not (int(b.teams[1 - u.side]["id"]) in x["lost_to"]):
		x["lost_to"].append(b.teams[1 - u.side]["id"])
	if u.flair > 0:
		g.change(x, "pop", u.flair * 2)
	for id: String in x["traits"]:
		if not (id in x["seen"]) and int(x["wins"]) + int(x["losses"]) >= 2:
			x["seen"].append(id)
			notes.append("راز %s معلوم شد: %s." % [x["name"], DB.trait_def(id)["name"]])
	if u.out == "down" or (u.out == "yield" and g.pct(35)) or (u.out == "" and u.hp < u.max_hp * 0.25 and g.pct(25)):
		Doctor.hurt(g, x, g.rng.range_int(2, 5) if u.out == "down" else g.rng.range_int(1, 3))
		notes.append("%s زخمی شد: %s، %d روز." % [x["name"], DB.c()["injuries"][x["injury"]["part"]]["name"], x["injury"]["days"]])
		if u.out == "down" and g.pct(25):
			x["scars"] += 1
			g.change(x, "pop", 4)
			x["agi"] = maxi(5, int(x["agi"]) - 1)
			notes.append("جای زخم تازه‌ای روی %s ماند." % x["name"])
	if x["nick"] == "" and (int(x["wins"]) >= 5 or int(x["pop"]) >= 45):
		x["nick"] = "%s %s" % [Items.pick(g.rng, DB.c()["nicknames"]), DB.c()["leagues"][int(g.s["league"]) - 1]["place"]]
		notes.append("مردم به %s لقب «%s» دادند!" % [x["name"], x["nick"]])
		g.news("نام تازه‌ای روی دیوارها نوشته‌اند: %s." % Glad.full_name(x))
	if official and won and Glad.has(x, "reveler"):
		x["sulk"] = 2
		notes.append("%s جشن می‌خواهد (پاداش بده)، وگرنه دو روز تمرین نمی‌کند." % x["name"])
	if official and won and Glad.has(x, "thief") and g.pct(25):
		var it: Dictionary = Items.make(g.rng, g._id(), g.tier(), "", 0, g.half())
		g.s["items"].append(it)
		notes.append("%s «پیدا کرده»: %s." % [x["name"], Items.name(it)])


static func _my_result(g: Game, pair: Array, b: Battle, me: int, out: Dictionary) -> void:
	var win: bool = out["win"]
	var c: int = g.money(135 if win else 70) * (100 if g.is_cup() else 80 + g.size_today() * 10) / 100 + int(g.s["fame"]) / 2
	c = c * Edict.prize(g) / 100
	var gate: int = Venue.gate(g, pair)
	if gate > 0:
		c += gate
		out["notes"].push_front(("بلیت‌فروشی خانه: %d تماشاگر، +%d سکه" % [Venue.people(g, pair), gate]) if not g.is_cup() else "سهم تو از بلیت میدان مرکزی: +%d سکه" % gate)
	g.s["coins"] += c
	g.s["fame"] = maxi(0, int(g.s["fame"]) + (6 if win else -1))
	Renown.check(g)
	_ran(g, win)
	var word: String = Event.settle_deal(g, win)
	if word != "":
		out["notes"].push_front(word)
		g.news(word)
	out["coins"] = c
	var bet: String = Patron.settle(g, win)
	if bet != "":
		out["notes"].push_front(bet)
		g.news(bet)
	Fate.fought(g, b, me, true)
	if not g.is_cup() and Fate.is_rival(g, pair[1 - me]):
		var extra: int = Fate.rival_result(g, win)
		g.s["coins"] += extra
		out["coins"] += extra
		out["notes"].push_front("زبان %s را بستی! +%d سکه و شهرت بیشتر." % [Fate.rival(g)["owner"], extra] if win else "%s از جایگاهش برایت دست تکان داد." % Fate.rival(g)["owner"])
	var trio: Array = []
	for u: Battle.Unit in b.units:
		if u.side == me and not g.glad(u.g["id"]).is_empty():
			trio.append(u)
	for i: int in trio.size():
		for j: int in range(i + 1, trio.size()):
			var by: int = (6 if win else 1) + 8 * (int(trio[i].saves) + int(trio[j].saves))
			Bonds.add(g, trio[i].g, trio[j].g, by)
	var foe: String = g.party(pair[1 - me])["name"]
	var them: Dictionary = Bots.find(g, int(g.party(pair[1 - me])["id"]))
	if not them.is_empty():
		them["met"][0 if win else 1] += 1
	g.news(("«%s» «%s» را شکست داد!" if win else "«%s» به «%s» باخت.") % [g.s["school"], foe])


## Wins (+) or defeats (-) in a row.
static func _ran(g: Game, win: bool) -> void:
	var was: int = int(g.s.get("run", 0))
	g.s["run"] = (maxi(0, was) + 1) if win else (mini(0, was) - 1)
