class_name Roster
extends RefCounted
## Who joins the school, who stays and who leaves: vows, trainers, bonuses, freedom, funerals.


## A vow to Fortuna: one ability by luck, once a season for each man. It may just as well be a flaw.
static func vow_cost(g: Game, x: Dictionary) -> int:
	return 50 + 35 * Gift.used(x)


static func vow(g: Game, x: Dictionary) -> String:
	if Gift.room(x) <= 0:
		return "جای خالی ندارد."
	if int(x.get("vow", 0)) == int(g.s["season"]):
		return "فورتونا هر فصل فقط یک بار به هر نفر گوش می‌دهد."
	if not g.pay_gems(vow_cost(g, x)):
		return Game.POOR
	x["vow"] = int(g.s["season"])
	var id: String = Gift.give(g.rng, x)
	if id != "":
		g.s.get_or_add("gifted", []).append([x["id"], id])
	return ""


static func give_bonus(g: Game, x: Dictionary) -> String:
	if int(g.s["day"]) - int(x["bonus_day"]) < 3:
		return "تازه پاداش گرفته؛ سه روز صبر کن."
	if not g.pay(g.money(30), "staff"):
		return "سکه کافی نیست."
	x["bonus_day"] = g.s["day"]
	x["sulk"] = 0
	g.change(x, "loyalty", 12 if x["wish"] == "gold" else 7)
	g.change(x, "morale", 10)
	Fate.mark(g, "bonus")
	return ""


static func can_be_trainer(g: Game, x: Dictionary) -> String:
	if g.s["trainers"].size() >= 2:
		return "جای مربی پر است (۲ نفر)."
	if int(x["wins"]) < 3:
		return "باید دست‌کم ۳ برد داشته باشد."
	if g.s["glads"].size() <= 3:
		return "دست‌کم ۳ گلادیاتور باید بمانند."
	return ""


static func make_trainer(g: Game, x: Dictionary) -> bool:
	if can_be_trainer(g, x) != "":
		return false
	remove(g, x, "trainer")
	g.s["trainers"].append(x)
	g.news("%s شمشیر را زمین گذاشت و مربی «%s» شد." % [Glad.full_name(x), g.s["school"]])
	return true


static func dismiss_trainer(g: Game, i: int) -> void:
	g.news("%s از مدرسه رفت." % g.s["trainers"][i]["name"])
	g.s["trainers"].remove_at(i)


static func promise_freedom(g: Game, x: Dictionary) -> void:
	x["promise"] = int(x["wins"]) + 6
	g.change(x, "loyalty", 25)
	g.change(x, "morale", 15)


static func promise_due(g: Game, x: Dictionary) -> bool:
	return int(x["promise"]) > 0 and int(x["wins"]) >= int(x["promise"])


static func break_promise(g: Game, x: Dictionary) -> void:
	x["promise"] = 0
	g.change(x, "loyalty", -50)
	g.change(x, "morale", -30)
	for o: Dictionary in g.s["glads"]:
		if o != x:
			g.change(o, "loyalty", -14)
	g.news("قول آزادی %s شکسته شد. خوابگاه ساکت است." % x["name"])


static func free_glad(g: Game, x: Dictionary) -> void:
	var kept: bool = int(x["promise"]) > 0
	remove(g, x, "freed")
	for o: Dictionary in g.s["glads"]:
		g.change(o, "loyalty", 9 if kept else 5)
		g.change(o, "morale", 6)
	g.s["fame"] = int(g.s["fame"]) + 12
	g.news("%s شمشیر چوبی را گرفت و آزاد از دروازه بیرون رفت." % Glad.full_name(x))
	if g.pct(50):
		g.s["gift_day"] = int(g.s["day"]) + g.rng.range_int(4, 9)
		g.s["gift_from"] = x["name"]
	Fate.mark(g, "freed")


## Leaves the school for any reason. why: dead / freed / sold / escaped / trainer
static func remove(g: Game, x: Dictionary, why: String) -> void:
	if why != "escaped":
		Kit._strip(g, x)
	g.s["glads"].erase(x)
	g.s["lineup"].erase(x["id"])
	if why in ["dead", "freed", "trainer"]:
		g.s["hall"].push_front({
			"why": why, "name": Glad.full_name(x), "nation": x["nation"], "face": x["face"], "flip": x["flip"],
			"woman": x["woman"], "scars": x["scars"], "wins": x["wins"], "losses": x["losses"], "kills": x["kills"],
			"day": g.s["day"], "season": g.s["season"], "age": x["age"], "marks": x.get("marks", []),
		})
	for o: Dictionary in g.s["glads"]:
		var b: int = Bonds.of(g, x["id"], o["id"])
		if b >= 50 and why != "trainer":
			g.change(o, "morale", {"dead": -30, "sold": -22, "escaped": -10, "freed": 6}[why])
			if why == "sold":
				g.change(o, "loyalty", -10)
			if why == "dead":
				g.log_day("skull", "%s بعد از مرگ %s با کسی حرف نمی‌زند." % [o["name"], x["name"]])
		if why == "dead" and Glad.has(x, "leader"):
			g.change(o, "morale", -20)
	if why != "trainer":
		for k: String in g.s["bonds"].keys():
			if str(x["id"]) in k.split("|"):
				g.s["bonds"].erase(k)


static func funeral_cost(g: Game) -> int:
	return g.money(45)


## A great pyre: it costs, and the ones who stay remember it.
static func funeral(g: Game, x: Dictionary) -> void:
	g.s["coins"] = int(g.s["coins"]) - funeral_cost(g)
	for o: Dictionary in g.s["glads"]:
		g.change(o, "morale", 10)
		g.change(o, "loyalty", 5)
	g.news("مدرسه‌ی «%s» با %s آن‌طور که باید وداع کرد." % [g.s["school"], Glad.full_name(x)])
