class_name Night
extends RefCounted
## The end of a day and the morning after it.


static func end_day(g: Game) -> void:
	g.s["report"] = []
	if not g.s["event"].is_empty():       # silence is an answer too, and rarely the right one
		var t: String = Event.def(g)["title"]
		g.log_day("news", "%s: تو جوابی ندادی و دیگران تصمیم گرفتند. %s" % [t, "، ".join(Event.choose(g, Event.def(g)["choices"].size() - 1).slice(1))])
	var l: Array[Battle] = Field.open_fights(g)
	if not l.is_empty():
		WorkerThreadPool.wait_for_group_task_completion(Field.reckon(l))
		Field.write_down(g, l)
	for p: Array in g.today():
		if not g.is_played(p):
			var r: Dictionary = Field.play_pair(g, p)
			if 0 in p and not r.is_empty() and not r.get("forfeit", false):
				g.log_day("trophy" if r["win"] else "skull", ("نبرد امروز را بردی: +%d سکه" if r["win"] else "نبرد امروز را باختی: +%d سکه") % r["coins"])
				for n: String in r["notes"]:
					g.log_day("star", n)
	_rest(g)
	Trade.sales(g)
	Trade.night(g)
	if g.is_cup():
		Cup.advance(g)
	if int(g.s["sday"]) >= Game.DAYS:
		Season.close(g)
	else:
		g.s["sday"] += 1
		g.s["played"] = []
	Books.close_day(g)
	g.s["day"] += 1
	Road.morning(g)
	Store.morning(g)
	g.s["best_league"] = mini(int(g.s["league"]), int(g.s.get("best_league", Game.LAST)))
	g.s["gems"] += 2
	if int(g.s.get("gift_day", 0)) == int(g.s["day"]) and g.s["glads"].size() < g.capacity():
		var x: Dictionary = Glad.make(g.rng, g._id(), g.tier(), 0, g.half())
		g._own_face(x, g.s["glads"])
		x["talent"] = 5
		x["age"] = 19
		x["loyalty"] = 85
		g.s["glads"].append(x)
		g.log_day("star", "%s فراموشت نکرده: جوان بااستعدادی به نام %s را با یک نامه فرستاده." % [g.s["gift_from"], x["name"]])
	Renown.check(g)
	_volunteer(g)
	g.auto_lineup()
	morning(g)


static func _rest(g: Game) -> void:
	Doctor.night(g)
	var food: int = food_cost(g)
	if not g.pay(food, "food"):
		g.s["coins"] = 0
		g.log_day("skull", "پول غذا نرسید. همه گرسنه خوابیدند.")
		for x: Dictionary in g.s["glads"]:
			g.change(x, "loyalty", -5)
			g.change(x, "morale", -8)
	else:
		g.log_day("coin", "خرج غذا: -%d سکه" % food)
	if not g.s["work"].is_empty():
		g.s["work"]["days"] -= 1
		if int(g.s["work"]["days"]) <= 0:
			Works._built(g)
	g.s["spent"] = 0
	g.s["idle"] = 0
	for x: Dictionary in g.s["glads"].duplicate():
		_night_of(g, x)
	if int(g.s["spent"]) > 0:
		g.log_day("coin", "خرج تمرین: -%d سکه" % g.s["spent"])
	if int(g.s["idle"]) > 0:
		g.log_day("dummy", "پول تمرین %d نفر نرسید؛ استراحت کردند." % g.s["idle"])
	for t: Dictionary in g.s["teams"].slice(1):
		for x: Dictionary in t["glads"]:
			if not x["injury"].is_empty():
				x["injury"]["days"] = int(x["injury"]["days"]) - 1
				if int(x["injury"]["days"]) <= 0:
					x["injury"] = {}
	Bots.night(g)
	Grudge.night(g)
	Bonds.night(g)


static func _night_of(g: Game, x: Dictionary) -> void:
	var before: int = Glad.overall(x)
	var worked: bool = int(x["camp"]) > 0
	var rest: int = 20 + int(g.s["build"]["kitchen"]) * 3 - (6 if Glad.has(x, "sleepless") else 0)
	if int(x["camp"]) > 0:
		Drill._camp_day(g, x)
		Drill._inherit(g, x)
	elif x["train"] != "rest" and not Form.rests(g, x) and x["injury"].is_empty() and int(x["energy"]) >= 12 and int(x["sulk"]) == 0:
		if g.pay(Drill.train_cost(g), "train"):
			Drill.gain(g, x, x["train"], 100)
			g.change(x, "energy", -12)
			Drill._inherit(g, x)
			worked = true
			g.s["spent"] = int(g.s.get("spent", 0)) + Drill.train_cost(g)
		else:
			rest += 14
			g.s["idle"] = int(g.s.get("idle", 0)) + 1
	else:
		rest += 14
	g.change(x, "energy", rest)
	Form.night(x, worked)
	if Glad.overall(x) > before:
		g.log_day("sword", "%s پیشرفت کرد (قدرت کلی %d)." % [x["name"], Glad.overall(x)], x["id"])
	x["sulk"] = maxi(0, int(x["sulk"]) - 1)
	Renown.night(g, x)
	if not x["injury"].is_empty():
		x["injury"]["days"] -= 2 if Doctor.helps(g) else 1
		if int(x["injury"]["days"]) <= 0:
			x["injury"] = {}
			g.log_day("heart", "%s خوب شد." % x["name"], x["id"])
	x["bench"] += 1
	var loy: int = 0
	if int(x["bench"]) >= 3:
		loy -= 3 if Glad.has(x, "proud") else 1
	if int(x["morale"]) < 35:
		loy -= 1
	for o: Dictionary in g.s["glads"]:
		if o != x and Glad.has(o, "rebel"):
			loy -= 1
			break
	if x["wish"] == "friends" and g.s["glads"].any(func(o: Dictionary) -> bool: return o != x and Bonds.of(g, x["id"], o["id"]) >= 50):
		loy += 1
	g.change(x, "loyalty", loy)
	g.change(x, "morale", 1 if int(x["morale"]) < 60 else -1)
	if Glad.has(x, "gambler") and g.pct(14):
		var v: int = g.money(g.rng.range_int(10, 35)) * (1 if g.pct(50) else -1)
		g.s["coins"] = maxi(0, int(g.s["coins"]) + v)
		g.log_day("coin", ("%s در قمار برد و سهم تو را داد: %+d سکه" if v > 0 else "%s با پول تو قمار کرد: %+d سکه") % [x["name"], v])
	if Glad.has(x, "thief") and g.pct(5):
		var v: int = mini(int(g.s["coins"]), g.money(15))
		g.s["coins"] -= v
		g.log_day("coin", "%d سکه از صندوق کم شده. %s سوت می‌زند." % [v, x["name"]])
	if Roster.promise_due(g, x):
		x["due"] = int(x.get("due", 0)) + 1
		if int(x["due"]) > 2:
			x["due"] = 0
			Roster.break_promise(g, x)
			g.log_day("skull", "قول آزادی %s را فراموش کردی. همه فهمیدند." % x["name"])
	if int(x["loyalty"]) < 8 and g.s["glads"].size() > 3 and g.pct(15):
		Roster.remove(g, x, "escaped")
		g.log_day("skull", "%s شبانه فرار کرد و وسایلش را هم برد." % x["name"])
		g.news("%s از «%s» گریخت." % [x["name"], g.s["school"]])


static func food_cost(g: Game) -> int:
	var n: int = 0
	for x: Dictionary in g.s["glads"]:
		n += 2 if Glad.has(x, "glutton") else 1
	return g.money(4) * n


## A school that lost nearly everybody and cannot pay for new people is not finished: poor men come by themselves.
static func _volunteer(g: Game) -> void:
	if g.s["glads"].size() >= 2:
		return
	if g.s["market"].any(func(o: Dictionary) -> bool: return Trade.gems(g, o) == 0 and int(o["price"]) <= int(g.s["coins"]) and Trade.need(g, o["g"]) == 0):
		return
	var x: Dictionary = Glad.make(g.rng, g._id(), g.tier(), 0, g.half())
	g._own_face(x, g.s["glads"])
	g._own_name(x)
	for st: String in Glad.STATS:
		x[st] = maxi(8, int(x[st]) - 8)
	g.s["glads"].append(x)
	g.log_day("team", "%s بی‌پول و گرسنه در زد: «جای خواب بده، برایت می‌جنگم.» حالا یکی از ماست." % x["name"])


static func morning(g: Game) -> void:
	Kit.stock_shop(g)
	Trade.stock(g)
	g.s["event"] = {}
	Patron.morning(g)
	Shady.morning(g)
	for x: Dictionary in g.s["glads"]:
		x["omen"] = (1 if g.pct(50) else -1) if Glad.has(x, "omen") else 0
	if int(g.s["day"]) > 1 and g.s["glads"].size() >= 2:
		Story.morning(g)
