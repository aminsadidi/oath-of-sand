class_name Game
extends RefCounted
## All rules outside the arena. The whole save is the `s` Dictionary; nothing here touches the screen.
## Player's team id is 1 and sits at index 0 of the league.

const ME: int = 1
const HOURS: Array[int] = [12, 17, 19, 21, 23]
## A season: l = league fight, c = cup fight. There is exactly one official fight every day.
const CAL: Array[String] = ["l", "l", "c", "l", "l", "c", "l", "l", "c", "l", "l", "c", "l"]
const DAYS: int = 13
const MAX_SIDE: int = 5
## One entry for each of the ten leagues, the poorest first.
const MONEY: Array[int] = [100, 132, 170, 216, 270, 338, 420, 525, 650, 800]
const LAST: int = 10
const POOR: String = "الماس کافی نیست."      ## the shell opens the diamond stall when it hears this
const COST: Dictionary = {"camp": 8, "heal": 3, "shop": 5, "people": 10, "build": 6}
const WEAPONS: Array[String] = ["gladius", "spatha", "sica", "hasta", "trident", "axe", "mace", "pugio"]
const WEAR: Array[String] = ["net", "scutum", "scutum", "parma", "parma", "helmet_murmillo", "helmet_thraex", "helmet_open", "cuirass", "tunic", "tunic", "manica", "bracer", "gloves", "greaves", "trousers", "sandals"]
const DEFAULT_ORDER: Dictionary = {"target": "near", "style": "bal", "yield": 15, "row": "front", "mark": 0}

var s: Dictionary = {}
var rng: Pcg32 = Pcg32.new(1)


static func start(school: String, emblem: int, color: int, seed_value: int) -> Game:
	var g: Game = Game.new()
	g.rng = Pcg32.new(seed_value)
	g.s = {
		"v": 5, "school": school, "emblem": emblem, "color": color, "day": 1, "season": 1, "sday": 1, "league": LAST,
		"coins": 120, "gems": 40, "fame": 0, "glads": [], "items": [], "shop": [], "market": [], "bonds": {},
		"build": {"yard": 0, "infirmary": 0, "barracks": 0, "kitchen": 0, "smithy": 0, "arena": 0}, "work": {},
		"trainers": [], "camp_slots": 1, "teams": [], "fixtures": [], "lineup": [], "orders": [], "played": [],
		"news": [], "hall": [], "event": {}, "report": [], "season_end": {}, "next": 10, "titles": 0, "lv": 1, "doctor": {}, "deals": [], "seed": seed_value & 0xffffff,
	}
	for i: int in 6:
		var n: Dictionary = Glad.make(g.rng, g._id(), 1, 0)
		if i < 3:
			n["talent"] = maxi(2, int(n["talent"]))
		g._own_face(n, g.s["glads"])
		g._own_name(n)
		g.s["glads"].append(n)
	g.s["items"].append(Items.make_pit(g.rng, g._id(), "stick"))
	g._new_season()
	g.auto_lineup()
	g._morning()
	Quest.begin(g)
	g._adopt()
	g.news("مدرسه‌ی «%s» درهایش را باز کرد. شش تازه‌کار با دست خالی، یک تکه چوب و کلی رؤیا." % school)
	return g


static func from_save(d: Dictionary) -> Game:
	var g: Game = Game.new()
	g.s = d
	g.rng = Pcg32.new(1)
	g.rng.state = d["rng"][0]
	g.rng.inc = d["rng"][1]
	if int(d["v"]) < 2:                 # older saves: same school, new calendar
		d["v"] = 2
		d["league"] = int(d["league"]) * 2
		g._new_season()
		d["league"] = int(d["league"]) / 2
		g.auto_lineup()
	if int(d["v"]) < 3:                 # five leagues became ten: everybody stays on the same level
		d["v"] = 3
		d["league"] = int(d["league"]) * 2
		d["best_league"] = int(d.get("best_league", int(d["league"]) / 2)) * 2
		d["been"] = d.get("been", []).map(func(t: int) -> int: return 12 - 2 * t)
		for x: Dictionary in d.get("shelf", []) + ([d["cup_won"]] if not d.get("cup_won", {}).is_empty() else []):
			x["league"] = int(x["league"]) * 2
		if not d["season_end"].is_empty():
			d["season_end"]["old"] = int(d["season_end"]["old"]) * 2
			d["season_end"]["new"] = int(d["season_end"]["new"]) * 2
	if int(d["v"]) < 4:                 # the other schools got owners and a past
		d["v"] = 4
		Bots.adopt(g)
	if int(d["v"]) < 5:                 # the stands became an arena of one's own
		d["v"] = 5
		d["build"]["arena"] = mini(4, int(d["build"].get("stands", 0)))
		d["build"].erase("stands")
		if d["work"].get("id", "") == "stands":
			d["work"] = {} if int(d["build"]["arena"]) >= 4 else {"id": "arena", "days": d["work"]["days"]}
		d["doctor"] = {}
		d["deals"] = []
		d["market"] = []
		d["lv"] = Renown.level(g)
		Trade.stock(g)
	if not d.get("event", {}).is_empty() and g.event_def().is_empty():      # a letter that no longer exists
		d["event"] = {}
	if Fate.rival(g).is_empty():
		Fate.keep_rival(g)
	if not d.has("quest"):
		Quest.adopt(g)
	g._adopt()
	return g


## Parts that came later than the save.
func _adopt() -> void:
	Tactic.adopt(self)
	Road.adopt(self)
	Books.adopt(self)


func to_save() -> Dictionary:
	s["rng"] = [rng.state, rng.inc]
	return s


func _id() -> int:
	s["next"] = int(s["next"]) + 1
	return s["next"]


## Ten leagues, five grades of gear: two leagues share a grade, the upper one gets its better half.
func tier() -> int:
	return 6 - ceili(int(s["league"]) / 2.0)


func half() -> bool:
	return int(s["league"]) % 2 == 1


func money(base: int) -> int:
	return base * MONEY[LAST - int(s["league"])] / 100


func news(t: String) -> void:
	s["news"].push_front({"day": s["day"], "t": t})
	if s["news"].size() > 60:
		s["news"].resize(60)


func log_day(icon: String, t: String, who: int = 0) -> void:
	s["report"].append({"i": icon, "t": t, "who": who})


func pct(chance: int) -> bool:
	return rng.range_int(1, 100) <= chance


func pay(cost: int, kind: String = "other") -> bool:
	if int(s["coins"]) < cost:
		return false
	Books.note(self, "other")
	s["coins"] = int(s["coins"]) - cost
	Books.note(self, kind)
	return true


## A vow to Fortuna: one ability by luck, once a season for each man. It may just as well be a flaw.
func vow_cost(x: Dictionary) -> int:
	return 50 + 35 * Gift.used(x)


func vow(x: Dictionary) -> String:
	if Gift.room(x) <= 0:
		return "جای خالی ندارد."
	if int(x.get("vow", 0)) == int(s["season"]):
		return "فورتونا هر فصل فقط یک بار به هر نفر گوش می‌دهد."
	if not pay_gems(vow_cost(x)):
		return POOR
	x["vow"] = int(s["season"])
	var id: String = Gift.give(rng, x)
	if id != "":
		s.get_or_add("gifted", []).append([x["id"], id])
	return ""


func pay_gems(cost: int) -> bool:
	if int(s["gems"]) < cost:
		return false
	s["gems"] = int(s["gems"]) - cost
	return true


# ---------------------------------------------------------------- gladiators

func glad(id: int) -> Dictionary:
	for g: Dictionary in s["glads"]:
		if int(g["id"]) == id:
			return g
	return {}


func capacity() -> int:
	return 7 + int(s["build"]["barracks"])


func change(g: Dictionary, key: String, by: int) -> void:
	var low: int = 50 if key == "morale" and Glad.has(g, "cat") else 0
	g[key] = clampi(int(g[key]) + by, low, 100)


func busy(g: Dictionary) -> String:
	if int(g["camp"]) > 0:
		return "در تمرین فشرده"
	if int(g.get("away", 0)) > int(s["day"]):
		return "بیرون از مدرسه"
	return ""


func can_fight(g: Dictionary) -> bool:
	return busy(g) == "" and int(g["energy"]) >= 15 and int(g.get("fought", 0)) != int(s["day"])


func auto_lineup() -> void:
	while s["orders"].size() < MAX_SIDE:
		s["orders"].append(DEFAULT_ORDER.duplicate())
	s["lineup"] = []
	fix_lineup()


func _fit(g: Dictionary) -> int:
	return Glad.power(g, int(s["build"]["smithy"])) * (60 + int(g["energy"]) * 4 / 10) / 100


## Makes the line-up as long as today's fight. People who cannot fight are replaced; 0 = a place left empty on purpose.
func fix_lineup() -> void:
	var n: int = size_today()
	var keep: Array = []
	for id: int in s["lineup"].slice(0, n):
		if id == 0:
			keep.append(0)
		elif not (id in keep) and not glad(id).is_empty() and can_fight(glad(id)):
			keep.append(id)
	var rest: Array = s["glads"].filter(func(g: Dictionary) -> bool: return can_fight(g) and not (g["id"] in keep))
	rest.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _fit(a) > _fit(b))
	while keep.size() < n and not rest.is_empty():
		keep.append(rest.pop_front()["id"])
	if keep.all(func(id: int) -> bool: return id == 0) and not rest.is_empty():
		keep = [rest[0]["id"]] + keep.slice(1)
	s["lineup"] = keep


## Sent people only (without the empty places).
func sent() -> Array:
	return s["lineup"].filter(func(id: int) -> bool: return id != 0)


## Puts somebody (or nobody: 0) on a place. The last fighter cannot be taken out; that is what giving up is for.
func place(i: int, id: int) -> String:
	if id == 0 and sent().size() <= 1:
		return "دست‌کم یک نفر باید برود؛ وگرنه انصراف بده."
	if i < s["lineup"].size():
		s["lineup"][i] = id
	return ""


func equip(g: Dictionary, item_id: int) -> String:
	var it: Dictionary = {}
	for x: Dictionary in s["items"]:
		if int(x["id"]) == item_id:
			it = x
	if it.is_empty():
		return "این وسیله پیدا نشد."
	var no: String = Glad.refuse_reason(g, it)
	if no == "":
		no = Glad.unworthy(g, it)
	if no != "":
		return no
	var slot: String = Items.slot(it)
	s["items"].erase(it)
	if g["gear"].has(slot):
		_stash(g["gear"][slot])
	g["gear"][slot] = it
	if slot == "weapon":
		if Glad.has(g, "obsessive") and g["habit"] != "" and g["habit"] != it["type"]:
			g["off_habit"] = 2
		if g["habit"] == it["type"]:
			g["off_habit"] = 0
		elif not Glad.has(g, "obsessive"):
			g["habit"] = it["type"]
		for o: Dictionary in s["glads"]:
			if o != g and Glad.has(o, "jealous") and int(o["gear"].get("weapon", {}).get("pow", 0)) < int(it["pow"]) and int(o.get("envy", 0)) != int(s["day"]):
				o["envy"] = s["day"]
				change(o, "loyalty", -4)
	Fate.mark(self, "wear")
	return ""


func unequip(g: Dictionary, slot: String) -> void:
	if g["gear"].has(slot):
		_stash(g["gear"][slot])
		g["gear"].erase(slot)


func _stash(it: Dictionary) -> void:
	if int(it["id"]) == 0:
		it["id"] = _id()
	s["items"].append(it)


func _strip(g: Dictionary) -> void:
	for slot: String in g["gear"].keys():
		unequip(g, slot)


## Best gear from the store room for one gladiator.
func auto_equip(g: Dictionary) -> int:
	var done: int = 0
	for slot: String in Glad.SLOTS:
		var best: Dictionary = {}
		var now: int = Glad.power(g)
		var old: Variant = g["gear"].get(slot)
		for it: Dictionary in s["items"]:
			if Items.slot(it) != slot or Glad.refuse_reason(g, it) != "" or Glad.unworthy(g, it) != "":
				continue
			if slot == "weapon" and Glad.has(g, "obsessive") and g["habit"] != "" and it["type"] != g["habit"] and not Items.is_pit(it):
				continue
			g["gear"][slot] = it
			var p: int = Glad.power(g)
			if p > now:
				now = p
				best = it
		if old == null:
			g["gear"].erase(slot)
		else:
			g["gear"][slot] = old
		if not best.is_empty():
			equip(g, best["id"])
			done += 1
	return done


func bond(a: int, b: int) -> int:
	return int(s["bonds"].get(Battle.bond_key(a, b), 0))


func add_bond(a: Dictionary, b: Dictionary, by: int) -> void:
	var k: String = Battle.bond_key(a["id"], b["id"])
	var old: int = int(s["bonds"].get(k, 0))
	if by > 0 and s["glads"].any(func(g: Dictionary) -> bool: return Glad.has(g, "joker")):
		by *= 2
	var top: int = 15 if Glad.has(a, "loner") or Glad.has(b, "loner") else 100
	var now: int = clampi(old + by, -100, maxi(old, top))
	s["bonds"][k] = now
	if old < 50 and now >= 50:
		log_day("heart", "%s و %s رفیق شدند. کنار هم بهتر دفاع می‌کنند." % [a["name"], b["name"]])
	if old < 80 and now >= 80:
		log_day("heart", "%s و %s حالا برادر هم‌رزم‌اند. روی شن هوای هم را دارند." % [a["name"], b["name"]])
		news("می‌گویند %s و %s با هم سوگند شن خورده‌اند." % [a["name"], b["name"]])
	if old > -60 and now <= -60:
		log_day("skull", "%s و %s دشمن شدند. کنار هم بد می‌جنگند." % [a["name"], b["name"]])


static func bond_name(v: int) -> String:
	if v >= 80: return "برادر هم‌رزم"
	if v >= 50: return "رفیق"
	if v >= 20: return "آشنا"
	if v <= -60: return "دشمن"
	if v <= -30: return "دلخور"
	return "غریبه"


## Leaves the school for any reason. why: dead / freed / sold / escaped / trainer
func _remove(g: Dictionary, why: String) -> void:
	if why != "escaped":
		_strip(g)
	s["glads"].erase(g)
	s["lineup"].erase(g["id"])
	if why in ["dead", "freed", "trainer"]:
		s["hall"].push_front({"why": why, "name": Glad.full_name(g), "nation": g["nation"], "face": g["face"], "flip": g["flip"], "woman": g["woman"], "scars": g["scars"], "wins": g["wins"], "losses": g["losses"], "kills": g["kills"], "day": s["day"], "season": s["season"], "age": g["age"], "marks": g.get("marks", [])})
	for o: Dictionary in s["glads"]:
		var b: int = bond(g["id"], o["id"])
		if b >= 50 and why != "trainer":
			change(o, "morale", {"dead": -30, "sold": -22, "escaped": -10, "freed": 6}[why])
			if why == "sold":
				change(o, "loyalty", -10)
			if why == "dead":
				log_day("skull", "%s بعد از مرگ %s با کسی حرف نمی‌زند." % [o["name"], g["name"]])
		if why == "dead" and Glad.has(g, "leader"):
			change(o, "morale", -20)
	if why != "trainer":
		for k: String in s["bonds"].keys():
			if str(g["id"]) in k.split("|"):
				s["bonds"].erase(k)


func funeral_cost() -> int:
	return money(45)


## A great pyre: it costs, and the ones who stay remember it.
func funeral(g: Dictionary) -> void:
	s["coins"] = int(s["coins"]) - funeral_cost()
	for o: Dictionary in s["glads"]:
		change(o, "morale", 10)
		change(o, "loyalty", 5)
	news("مدرسه‌ی «%s» با %s آن‌طور که باید وداع کرد." % [s["school"], Glad.full_name(g)])


func can_be_trainer(g: Dictionary) -> String:
	if s["trainers"].size() >= 2:
		return "جای مربی پر است (۲ نفر)."
	if int(g["wins"]) < 3:
		return "باید دست‌کم ۳ برد داشته باشد."
	if s["glads"].size() <= 3:
		return "دست‌کم ۳ گلادیاتور باید بمانند."
	return ""


func make_trainer(g: Dictionary) -> bool:
	if can_be_trainer(g) != "":
		return false
	_remove(g, "trainer")
	s["trainers"].append(g)
	news("%s شمشیر را زمین گذاشت و مربی «%s» شد." % [Glad.full_name(g), s["school"]])
	return true


func dismiss_trainer(i: int) -> void:
	news("%s از مدرسه رفت." % s["trainers"][i]["name"])
	s["trainers"].remove_at(i)


func promise_freedom(g: Dictionary) -> void:
	g["promise"] = int(g["wins"]) + 6
	change(g, "loyalty", 25)
	change(g, "morale", 15)


func free_glad(g: Dictionary) -> void:
	var kept: bool = int(g["promise"]) > 0
	_remove(g, "freed")
	for o: Dictionary in s["glads"]:
		change(o, "loyalty", 9 if kept else 5)
		change(o, "morale", 6)
	s["fame"] = int(s["fame"]) + 12
	news("%s شمشیر چوبی را گرفت و آزاد از دروازه بیرون رفت." % Glad.full_name(g))
	if pct(50):
		s["gift_day"] = int(s["day"]) + rng.range_int(4, 9)
		s["gift_from"] = g["name"]
	Fate.mark(self, "freed")


func break_promise(g: Dictionary) -> void:
	g["promise"] = 0
	change(g, "loyalty", -50)
	change(g, "morale", -30)
	for o: Dictionary in s["glads"]:
		if o != g:
			change(o, "loyalty", -14)
	news("قول آزادی %s شکسته شد. خوابگاه ساکت است." % g["name"])


func promise_due(g: Dictionary) -> bool:
	return int(g["promise"]) > 0 and int(g["wins"]) >= int(g["promise"])


func give_bonus(g: Dictionary) -> String:
	if int(s["day"]) - int(g["bonus_day"]) < 3:
		return "تازه پاداش گرفته؛ سه روز صبر کن."
	if not pay(money(30), "staff"):
		return "سکه کافی نیست."
	g["bonus_day"] = s["day"]
	g["sulk"] = 0
	change(g, "loyalty", 12 if g["wish"] == "gold" else 7)
	change(g, "morale", 10)
	Fate.mark(self, "bonus")
	return ""


# ---------------------------------------------------------------- training

func camps() -> int:
	return s["glads"].filter(func(g: Dictionary) -> bool: return int(g["camp"]) > 0).size()


func camp_risk(g: Dictionary) -> int:
	return 12 + (12 if int(g["energy"]) < 50 else 0)


func start_camp(g: Dictionary, stat: String) -> String:
	if camps() >= int(s["camp_slots"]):
		return "جای تمرین فشرده پر است."
	if int(g["camp"]) > 0 or busy(g) != "" or not g["injury"].is_empty():
		return "الان نمی‌تواند تمرین فشرده برود."
	if _plays_today(g):
		return "امروز در ترکیب نبرد است. اول از ترکیب بیرونش بیاور یا بعد از نبرد بفرستش."
	if not pay(money(20), "train"):
		return "سکه کافی نیست."
	g["camp"] = 2
	g["drill"] = stat                  # the nightly training may change meanwhile, the camp does not
	g["train"] = stat
	s["lineup"].erase(g["id"])
	return ""


func _plays_today(g: Dictionary) -> bool:
	return g["id"] in s["lineup"] and not my_pair().is_empty() and not is_played(my_pair())


func finish_camp(g: Dictionary) -> String:
	if int(g["camp"]) <= 0:
		return ""
	if not pay_gems(COST["camp"]):
		return POOR
	while int(g["camp"]) > 0:
		_camp_day(g)
	return ""


func _camp_day(g: Dictionary) -> void:
	g["camp"] = int(g["camp"]) - 1
	_gain(g, str(g.get("drill", g["train"])) if str(g.get("drill", g["train"])) in Glad.STATS else "str", 300)
	change(g, "energy", -14)
	if int(g["camp"]) == 0:
		if pct(camp_risk(g)):
			hurt(g, 2 + rng.range_int(0, 2))
			log_day("skull", "%s در تمرین فشرده مصدوم شد (%s)." % [g["name"], DB.c()["injuries"][g["injury"]["part"]]["name"]])
		else:
			log_day("sword", "%s از تمرین فشرده برگشت؛ قوی‌تر از همیشه." % g["name"])
		g["train"] = "rest"


## percent = size of one training day compared with a normal one.
func _gain(g: Dictionary, stat: String, percent: int) -> void:
	var v: int = (62 + int(g["talent"]) * 17) * percent / 100
	v = v * (100 + int(s["build"]["yard"]) * 10) / 100
	var t: Dictionary = _trainer_for(g, stat)
	if not t.is_empty():
		v = v * 150 / 100
	if Glad.has(g, "sleepless"):
		v = v * 125 / 100
	v = v * (100 + Gift.sum(g, "learn")) / 100
	if s["glads"].any(func(o: Dictionary) -> bool: return o != g and Glad.has(o, "teacher")):
		v = v * 108 / 100
	if int(g["age"]) >= 32:
		v = v * 60 / 100
	if Glad.overall(g) >= Glad.potential(g):
		v = v / 5
	g["xp"][stat] = int(g["xp"].get(stat, 0)) + v
	while int(g["xp"][stat]) >= 100:
		g["xp"][stat] = int(g["xp"][stat]) - 100
		g[stat] = mini(99, int(g[stat]) + 1)


## A trainer only helps up to his own level.
func _trainer_for(g: Dictionary, stat: String) -> Dictionary:
	for t: Dictionary in s["trainers"]:
		if int(t[stat]) > int(g[stat]):
			return t
	return {}


## Each training day: 4% for something good and 4% for something bad. Both stay for ever.
func _inherit(g: Dictionary) -> void:
	if s["trainers"].is_empty():
		return
	var t: Dictionary = Items.pick(rng, s["trainers"])
	var r: int = rng.range_int(1, 100)
	if r > 8:
		return
	var pool: Array = []
	for id: String in t["traits"]:
		var good: bool = DB.trait_def(id)["kind"] == "good"
		if good == (r <= 4) and not (id in g["traits"]) and g["traits"].size() < 4:
			pool.append(["trait", id])
	if r <= 4 and g["abil"].size() < Gift.TRICKS and Gift.room(g) > 0:
		for id: String in t["abil"]:
			if not (id in g["abil"]) and (id != "net_trap" or g["cls"] == "retiarius"):
				pool.append(["abil", id])
	if pool.is_empty():
		return
	var p: Array = Items.pick(rng, pool)
	if p[0] == "abil":
		g["abil"].append(p[1])
		log_day("star", "%s فن «%s» را از %s یاد گرفت!" % [g["name"], DB.c()["abilities"][p[1]]["name"], t["name"]])
	else:
		g["traits"].append(p[1])
		g["seen"].append(p[1])
		_drop_refused(g)
		log_day("star" if r <= 4 else "skull", "%s مثل مربی‌اش %s «%s» شده." % [g["name"], t["name"], DB.trait_def(p[1])["name"]])


func _drop_refused(g: Dictionary) -> void:
	for slot: String in g["gear"].keys():
		if Glad.refuse_reason(g, g["gear"][slot]) != "":
			unequip(g, slot)


# ---------------------------------------------------------------- injuries

func hurt(g: Dictionary, days: int) -> void:
	days = maxi(1, days - int(s["build"]["infirmary"]) / 2)
	g["injury"] = {"part": Items.pick(rng, DB.c()["injuries"].keys()), "days": days}


func heal_cost(g: Dictionary) -> int:
	return int(g["injury"].get("days", 0)) * int(COST["heal"])


func heal_now(g: Dictionary) -> String:
	if not pay_gems(heal_cost(g)):
		return POOR
	g["injury"] = {}
	return ""


# ---------------------------------------------------------------- shop and market

func stock_shop() -> void:
	s["shop"] = []
	var pit: int = 3 if tier() == 1 else 1 if tier() == 2 else 0
	for i: int in pit:
		s["shop"].append(Items.make_pit(rng, _id()))
	for i: int in 6 - pit / 2:      # one real weapon a day, the rest is clothing, armour and shields
		s["shop"].append(Items.make(rng, _id(), tier(), Items.pick(rng, WEAPONS if i == 0 else WEAR), 0, half()))


func refresh_shop() -> String:
	if not pay_gems(COST["shop"]):
		return POOR
	stock_shop()
	return ""


func buy_item(id: int, with_gems: bool = false) -> String:
	for it: Dictionary in s["shop"]:
		if int(it["id"]) == id:
			if with_gems:
				if not pay_gems(Exchange.direct(self, Items.price(it))):
					return POOR
			elif not pay(Items.price(it), "buy"):
				return "سکه کافی نیست."
			s["shop"].erase(it)
			s["items"].append(it)
			Fate.mark(self, "buy")
			return ""
	return "فروخته شده."


func sell_price(it: Dictionary) -> int:
	var v: int = Items.price(it) * (10 + Items.dur(it) / 4) / 100
	if it.has("hot"):                      # everybody knows where such things come from
		return v / 2
	return v * (3 if Edict.is_on(self, "iron") else 2) / 2


## Every fight wears gear down. Home-made things break, real ones only get weak until the smith fixes them.
func _wear(g: Dictionary, notes: Array) -> void:
	for slot: String in g["gear"].keys():
		var it: Dictionary = g["gear"][slot]
		var bad: String = Shady.reveal(it, g["name"])
		if bad != "":
			notes.append(bad)
			continue
		var pit: bool = Items.is_pit(it)
		it["dur"] = maxi(0, Items.dur(it) - rng.range_int(5, 9) - (6 if pit else 0))
		if pit and int(it["dur"]) == 0:
			g["gear"].erase(slot)
			notes.append("%s در دست %s شکست!" % [Items.name(it), g["name"]])


func repair_cost() -> int:
	var n: int = 0
	for g: Dictionary in s["glads"]:
		for slot: String in g["gear"]:
			n += Items.repair_cost(g["gear"][slot])
	return n * (100 - int(s["build"]["smithy"]) * 8) / 100 * (2 if Edict.is_on(self, "iron") else 1)


func repair_all() -> String:
	if not pay(repair_cost(), "build"):
		return "سکه کافی نیست."
	for g: Dictionary in s["glads"]:
		for slot: String in g["gear"]:
			if not Items.is_pit(g["gear"][slot]):
				g["gear"][slot]["dur"] = 100
	return ""


## Nobody the player meets has the name of one of the player's own people (while the nation has another name).
func _own_name(g: Dictionary, among: Array = s["glads"]) -> void:
	var used: Array = among.filter(func(o: Dictionary) -> bool: return o != g).map(func(o: Dictionary) -> String: return o["name"])
	if g["name"] in used:
		var free: Array = (DB.c()["nations"][g["nation"]]["f" if g["woman"] else "m"] as Array).filter(func(n: String) -> bool: return not (n in used))
		if not free.is_empty():
			g["name"] = Items.pick(rng, free)


## Two people in one school never share the same portrait while there is another one for them.
func _own_face(g: Dictionary, among: Array) -> void:
	var used: Array = among.map(func(o: Dictionary) -> String: return o["face"])
	if not (g["face"] in used) and Glad.painted(g["face"]):
		return
	var free: Array = (["lioness", "shadow"] if g["woman"] else ["brute", "swift", "cunning", "stoic", "fury", "showman", "veteran" if int(g["age"]) >= 28 else "rookie"]).map(func(f: String) -> String: return g["nation"] + "_" + f).filter(func(f: String) -> bool: return not (f in used))
	var done: Array = free.filter(func(f: String) -> bool: return Glad.painted(f))
	if not done.is_empty():
		free = done
	if free.is_empty():
		g["flip"] = 1
	else:
		g["face"] = Items.pick(rng, free)


func sell_item(id: int) -> void:
	for it: Dictionary in s["items"]:
		if int(it["id"]) == id:
			Books.note(self, "other")
			s["coins"] = int(s["coins"]) + sell_price(it)
			Books.note(self, "sale")
			s["items"].erase(it)
			Fate.mark(self, "sell")
			return


func stock_market() -> void:
	Trade.stock(self)


## New people in the market, for whoever does not want to wait until tomorrow.
func refresh_market() -> String:
	if not pay_gems(COST["people"]):
		return POOR
	s["market"] = []
	stock_market()
	return ""


func scout(i: int) -> String:
	if not pay(money(12)):
		return "سکه کافی نیست."
	s["market"][i]["scouted"] = true
	s["market"][i]["g"]["seen"] = s["market"][i]["g"]["traits"].duplicate()
	return ""


func buy_glad(i: int) -> String:
	if s["glads"].size() >= capacity():
		return "خوابگاه پر است. ارتقا بده یا یکی را بفروش."
	var g: Dictionary = s["market"][i]["g"]
	var lv: int = Trade.need(self, g)
	if lv > 0:
		return "برای لیگ تو زیادی قوی است." if lv == 99 else "از سطح %d مدرسه می‌توانی بخری‌اش." % lv
	if Trade.gems(self, s["market"][i]) > 0:
		if not pay_gems(Trade.gems(self, s["market"][i])):
			return POOR
	elif not pay(s["market"][i]["price"], "buy"):
		return "سکه کافی نیست."
	Trade.note(self, g, int(s["market"][i]["price"]))
	g["bought"] = s["day"]
	s["market"].remove_at(i)
	s["glads"].append(g)
	Fate.mark(self, "hire")
	news("«%s» %s را خرید." % [s["school"], Glad.full_name(g)])
	return ""


func list_for_sale(g: Dictionary, price: int) -> String:
	if int(s["day"]) - int(g.get("bought", -9)) < 3:
		return "تا سه روز بعد از خرید نمی‌شود فروختش."
	if s["glads"].size() <= 3:
		return "دست‌کم ۳ گلادیاتور باید بمانند."
	g["sale"] = clampi(price, Glad.value(g) / 2, Glad.value(g) * 2)
	return ""


func sale_chance(g: Dictionary, price: int) -> int:
	return Trade.chance(self, g, price)


func _sales() -> void:
	Trade.sales(self)
	Trade.night(self)


func _arm(g: Dictionary) -> void:
	Glad._basic_gear(rng, g, tier(), 2, half())


# ---------------------------------------------------------------- buildings

func build_cost(id: String) -> int:
	if id == "arena":
		return Venue.COST[mini(3, int(s["build"][id]))]
	return [120, 300, 700, 1500, 3200][mini(4, int(s["build"][id]))]


func build_days(id: String) -> int:
	return 1 + int(s["build"][id]) + int(id == "arena")


func build_max(id: String) -> int:
	return 4 if id == "arena" else 5


func build(id: String) -> String:
	if not s["work"].is_empty():
		return "بنّاها سرشان شلوغ است."
	if id == "arena" and int(s["build"][id]) < 4 and Renown.level(self) < Venue.NEED[int(s["build"][id])]:
		return "از سطح %d مدرسه باز می‌شود." % Venue.NEED[int(s["build"][id])]
	if int(s["build"][id]) >= build_max(id):
		return "به آخرین سطح رسیده."
	if not pay(build_cost(id), "build"):
		return "سکه کافی نیست."
	s["work"] = {"id": id, "days": build_days(id)}
	return ""


func finish_build() -> String:
	if s["work"].is_empty():
		return ""
	if not pay_gems(int(s["work"]["days"]) * int(COST["build"])):
		return POOR
	_built()
	return ""


func _built() -> void:
	var id: String = s["work"]["id"]
	s["build"][id] = int(s["build"][id]) + 1
	s["work"] = {}
	if id == "arena":
		log_day("star", "ورزشگاه تازه آماده شد: %s با %d صندلی." % [Venue.NAMES[Venue.mine(self) - 1], Venue.SEATS[Venue.mine(self) - 1]])
		news("«%s» %s تازه‌اش را باز کرد." % [s["school"], Venue.NAMES[Venue.mine(self) - 1]])
		return
	log_day("star", "%s به سطح %d رسید." % [DB.c()["buildings"][id]["name"], s["build"][id]])


# ---------------------------------------------------------------- league

func _new_season() -> void:
	if not s.has("been"):
		s["been"] = []
	if not s.has("world"):
		Bots.create(self)
	s["teams"] = [_team(ME, s["school"], [])] + Bots.neighbours(self)
	if not (int(s["league"]) in s["been"]):
		s["been"].append(int(s["league"]))
	s["sizes"] = [2, 3, 2, 3, 4, 3, 2, 4, 3] if int(s["season"]) == 1 else (DB.c()["leagues"][int(s["league"]) - 1]["sizes"] as Array).map(func(x: float) -> int: return int(x))
	if int(s["season"]) > 1:
		rng.shuffle(s["sizes"])
	s["quits"] = 0
	s["tale"] = {}                     # day of the season -> own fight won
	s["fixtures"] = []
	var ring: Array = range(1, 10)
	for d: int in 9:
		var l: Array = [0] + ring
		var day: Array = []
		for i: int in 5:
			day.append([l[i], l[9 - i]] if d % 2 == 0 else [l[9 - i], l[i]])
		s["fixtures"].append(day)
		ring.push_front(ring.pop_back())
	s["sday"] = 1
	s["played"] = []
	Fate.keep_rival(self)
	Cup.draw(self)


func _team(id: int, name: String, gl: Array) -> Dictionary:
	return {"id": id, "name": name, "glads": gl, "w": 0, "l": 0, "pts": 0, "diff": 0}


func is_cup(day: int = 0) -> bool:
	return CAL[(day if day > 0 else int(s["sday"])) - 1] == "c"


## Which league round a calendar day is (0-based), counted without the cup days.
func round_of(day: int) -> int:
	return CAL.slice(0, day - 1).count("l")


## People a side in the fight of a day.
func size_of(day: int) -> int:
	return 1 if is_cup(day) else int(s["sizes"][round_of(day)])


func size_today() -> int:
	return size_of(int(s["sday"]))


func today() -> Array:
	return Cup.pairs(self) if is_cup() else s["fixtures"][round_of(int(s["sday"]))]


## League team or free cup fighter.
func party(idx: int) -> Dictionary:
	return s["teams"][idx] if idx < 10 else s["cup"]["lone"][idx - 10]


func my_pair() -> Array:
	for p: Array in today():
		if 0 in p:
			return p
	return []


func hour_of(pair: Array) -> int:
	return HOURS[(today().find(pair) + int(s["sday"]) * 2) % 5]


func is_played(pair: Array) -> bool:
	return s["played"].any(func(r: Dictionary) -> bool: return r["pair"] == pair)


func table() -> Array:
	var t: Array = s["teams"].duplicate()
	t.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["pts"] != b["pts"]:
			return a["pts"] > b["pts"]
		if a["diff"] != b["diff"]:
			return a["diff"] > b["diff"]
		return int(a["id"]) < int(b["id"]))
	return t


func rank_of(team_id: int) -> int:
	var t: Array = table()
	for i: int in t.size():
		if int(t[i]["id"]) == team_id:
			return i + 1
	return 0


func side_team(idx: int) -> Dictionary:
	if idx == 0:
		fix_lineup()
		var gl: Array = []
		var od: Array = []
		for i: int in s["lineup"].size():
			if int(s["lineup"][i]) != 0:
				gl.append(glad(s["lineup"][i]))
				od.append(s["orders"][i])
		var knows: Dictionary = {}
		for id: String in Tactic.RING:
			knows[id] = Tactic.level(self, id)
		return {"id": ME, "name": s["school"], "glads": gl, "orders": od, "smithy": s["build"]["smithy"], "bonds": s["bonds"], "tac": s["tac"], "know": Tactic.level(self, s["tac"]), "knows": knows, "shame": 15 if int(s["day"]) <= int(s.get("shame", 0)) else 0}
	var t: Dictionary = party(idx)
	var plan: Dictionary = Bots.lineup(self, t, size_today(), 0 in my_pair() and idx in my_pair())
	return {"id": t["id"], "name": t["name"], "glads": plan["glads"], "orders": plan["orders"], "smithy": Bots.FORGE[LAST - int(s["league"])], "bonds": {}, "tac": plan["tac"], "know": plan["know"]}


## The fight for a pair of today's fixtures. The same pair always gets the same seed.
func make_battle(pair: Array) -> Battle:
	var sd: int = int(s["season"]) * 100003 + int(s["day"]) * 1009 + int(pair[0]) * 31 + int(pair[1])
	var v: Dictionary = Venue.of(self, pair)
	var home: Dictionary = side_team(pair[0])
	home["roar"] = 0 if is_cup() else Venue.roar(int(v["level"]))
	return Battle.new(home, side_team(pair[1]), sd, {"hour": hour_of(pair), "size": size_today(), "sky": Fate.sky(self)})


## Nobody fit to fight means giving up.
func can_field() -> bool:
	fix_lineup()
	return not sent().is_empty()


## What giving up costs, for the warning on the screen.
func quit_fine() -> int:
	return mini(int(s["coins"]), money(60))


## Giving up today's fight: nobody bleeds, but the name of the school does. The third time in a season means relegation.
func give_up() -> void:
	var pair: Array = my_pair()
	if is_played(pair):
		return
	var me: int = pair.find(0)
	if not is_cup():
		var o: Dictionary = s["teams"][pair[1 - me]]
		s["teams"][0]["l"] += 1
		s["teams"][0]["diff"] -= size_today()
		o["w"] += 1
		o["pts"] += 3
		o["diff"] += size_today()
	s["played"].append({"pair": pair, "winner": 1 - me, "dead": [], "quit": true})
	s["coins"] = int(s["coins"]) - quit_fine()
	s["fame"] = maxi(0, int(s["fame"]) - 14)
	s["shame"] = int(s["day"]) + 3
	s["quits"] = int(s.get("quits", 0)) + 1
	_ran(false)
	_settle(false)
	var bet: String = Patron.settle(self, false)
	if bet != "":
		news(bet)
	for g: Dictionary in s["glads"]:
		change(g, "morale", -14)
		change(g, "loyalty", -7)
		change(g, "pop", -4)
	news("«%s» در را باز نکرد و به میدان نیامد. مردم جلوی مدرسه تخم‌مرغ پرت کردند." % s["school"])
	log_day("skull", "از نبرد انصراف دادی: شهرت، روحیه، وفاداری و محبوبیت همه افتاد." + (" این سومین بار است؛ آخر فصل سقوط می‌کنی." if int(s["quits"]) == 3 else ""))


## Chance in percent. The infirmary helps own people, and the crowd is gentle with a school in its first season.
func death_risk(b: Battle, u: Battle.Unit, mercy: int = 0) -> int:
	var c: int = b.death_chance(u, mercy)
	if c > 0 and int(b.teams[u.side]["id"]) == ME:
		c = maxi(0, c - int(s["build"]["infirmary"]) * 2 - Doctor.saves(self))
		if int(s["season"]) == 1:
			c = c / 2
	return Edict.risk(self, c)


## Decides who dies. mercy: unit index -> points the crowd took off the danger (-10..10).
func verdict(b: Battle, mercy: Dictionary = {}) -> Array:
	var dead: Array = []
	for u: Battle.Unit in b.units:
		var c: int = death_risk(b, u, int(mercy.get(u.i, 0)))
		if c > 0 and rng.range_int(1, 100) <= c:
			dead.append(u.i)
	return dead


## Writes a finished league fight into the save. Returns what the player should see.
func apply_battle(pair: Array, b: Battle, dead: Array) -> Dictionary:
	if is_played(pair):
		return {}
	var out: Dictionary = {"win": false, "coins": 0, "notes": []}
	var res: Dictionary = b.result()
	if 0 in pair:
		Books.note(self, "other")
		Patron.judge(self, b, pair.find(0))
	for side: int in 2:
		var t: Dictionary = party(pair[side])
		var won: bool = b.winner == side
		Tactic.remember(self, int(t["id"]), b.tac_first[side], won)
		if not is_cup():
			t["w" if won else "l"] += 1
			t["pts"] += 3 if won else 0
			t["form"] = ([won] + t.get("form", [])).slice(0, 5)
			if pair[side] != 0:
				Bots.fought(self, t, won, party(pair[1 - side])["name"])
		for u: Battle.Unit in b.units:
			if u.side == side:
				if not is_cup():
					t["diff"] += 1 if u.out == "" else -1
				_after_fight(u, b, won, u.i in dead, pair[side] == 0, out["notes"])
	s["played"].append({"pair": pair, "winner": b.winner, "dead": dead.map(func(i: int) -> String: return b.units[i].g["name"])})
	for i: int in dead:
		var u: Battle.Unit = b.units[i]
		var tn: String = b.teams[u.side]["name"]
		news("%s از «%s» روی شن ماند. میدان یک دقیقه ساکت شد." % [Glad.full_name(u.g), tn])
		if pair[u.side] == 0:
			_remove(u.g, "dead")
		else:
			var team: Dictionary = party(pair[u.side])
			team["glads"].erase(u.g)
			if not 0 in pair:
				Grudge.lost(self, u.g)
			Bots.note(self, Bots.find(self, int(team["id"])), "%s را روی شن از دست داد." % u.g["name"])
			if pair[u.side] >= 10:
				team["glads"].append(Glad.make(rng, _id(), tier(), 2, half()))
	if 0 in pair:
		var me: int = pair.find(0)
		out["win"] = b.winner == me
		s.get_or_add("tale", {})[int(s["sday"])] = out["win"]
		_my_result(pair, b, me, out)
		Books.note(self, "fight")
		Road.walk(self, Road.FIGHT + (Road.WIN if out["win"] else 0))
		var better: String = Tactic.drill(self, b.tac_first[me])
		if better != "":
			out["notes"].push_front(better)
		for l: String in Grudge.after(self, b, me, dead, party(pair[1 - me])):
			out["notes"].push_front(l)
	out["res"] = res
	return out


func _after_fight(u: Battle.Unit, b: Battle, won: bool, died: bool, mine: bool, notes: Array, official: bool = true) -> void:
	var g: Dictionary = u.g
	g.erase("weak")
	g["fought"] = s["day"]
	if official:
		g["wins" if won else "losses"] += 1
	for v: Battle.Unit in b.units:
		if v.side != u.side and v.out == "down" and v.by == u.i:
			g["kills"] += 1
	var pop: int = (5 if won else 1) + u.saves * 2 + (2 if u.out == "" else 0) + (-3 if u.out == "yield" else 0) + (3 if Glad.has(g, "noble") else 0)
	if not official:
		pop = mini(0, pop)
	if pop > 0:
		pop = pop * (100 + int(u.d["pop"]) + (100 if Glad.has(g, "fame") else 0) + (50 if Glad.has(g, "showman") else 0)) / 100
	change(g, "pop", pop)
	if died:
		return
	if not mine:
		g["injury"] = {"part": Items.pick(rng, DB.c()["injuries"].keys()), "days": rng.range_int(2, 4)} if u.out == "down" else {}
		change(g, "energy", -24)
		change(g, "morale", 5 if won else -4)
		Gift.grow(rng, g)
		return
	_wear(g, notes)
	for id: String in Gift.grow(rng, g):
		notes.push_front("%s قابلیت تازه‌ای پیدا کرد: %s." % [g["name"], Gift.name(id)])
		s["gifted"] = s.get("gifted", []) + [[g["id"], id]]
	change(g, "energy", -26 - (8 if Glad.has(g, "showman") else 0))
	change(g, "morale", 9 if won else -8)
	change(g, "loyalty", (3 if won else 0) + (2 if won and g["wish"] in ["fame", "glory"] else 0))
	g["bench"] = -1
	g["off_habit"] = maxi(0, int(g["off_habit"]) - 1)
	if official and not won and not (int(b.teams[1 - u.side]["id"]) in g["lost_to"]):
		g["lost_to"].append(b.teams[1 - u.side]["id"])
	if u.flair > 0:
		change(g, "pop", u.flair * 2)
	for id: String in g["traits"]:
		if not (id in g["seen"]) and int(g["wins"]) + int(g["losses"]) >= 2:
			g["seen"].append(id)
			notes.append("راز %s معلوم شد: %s." % [g["name"], DB.trait_def(id)["name"]])
	if u.out == "down" or (u.out == "yield" and pct(35)) or (u.out == "" and u.hp < u.max_hp * 0.25 and pct(25)):
		hurt(g, rng.range_int(2, 5) if u.out == "down" else rng.range_int(1, 3))
		notes.append("%s زخمی شد: %s، %d روز." % [g["name"], DB.c()["injuries"][g["injury"]["part"]]["name"], g["injury"]["days"]])
		if u.out == "down" and pct(25):
			g["scars"] += 1
			change(g, "pop", 4)
			g["agi"] = maxi(5, int(g["agi"]) - 1)
			notes.append("جای زخم تازه‌ای روی %s ماند." % g["name"])
	if g["nick"] == "" and (int(g["wins"]) >= 5 or int(g["pop"]) >= 45):
		g["nick"] = "%s %s" % [Items.pick(rng, DB.c()["nicknames"]), DB.c()["leagues"][int(s["league"]) - 1]["place"]]
		notes.append("مردم به %s لقب «%s» دادند!" % [g["name"], g["nick"]])
		news("نام تازه‌ای روی دیوارها نوشته‌اند: %s." % Glad.full_name(g))
	if official and won and Glad.has(g, "reveler"):
		g["sulk"] = 2
		notes.append("%s جشن می‌خواهد (پاداش بده)، وگرنه دو روز تمرین نمی‌کند." % g["name"])
	if official and won and Glad.has(g, "thief") and pct(25):
		var it: Dictionary = Items.make(rng, _id(), tier(), "", 0, half())
		s["items"].append(it)
		notes.append("%s «پیدا کرده»: %s." % [g["name"], Items.name(it)])


## Wins (+) or defeats (-) in a row.
func _ran(win: bool) -> void:
	var was: int = int(s.get("run", 0))
	s["run"] = (maxi(0, was) + 1) if win else (mini(0, was) - 1)


func _my_result(pair: Array, b: Battle, me: int, out: Dictionary) -> void:
	var win: bool = out["win"]
	var c: int = money(135 if win else 70) * (100 if is_cup() else 80 + size_today() * 10) / 100 + int(s["fame"]) / 2
	c = c * Edict.prize(self) / 100
	var gate: int = Venue.gate(self, pair)
	if gate > 0:
		c += gate
		out["notes"].push_front(("بلیت‌فروشی خانه: %d تماشاگر، +%d سکه" % [Venue.people(self, pair), gate]) if not is_cup() else "سهم تو از بلیت میدان مرکزی: +%d سکه" % gate)
	s["coins"] += c
	s["fame"] = maxi(0, int(s["fame"]) + (6 if win else -1))
	Renown.check(self)
	_ran(win)
	var word: String = _settle(win)
	if word != "":
		out["notes"].push_front(word)
		news(word)
	out["coins"] = c
	var bet: String = Patron.settle(self, win)
	if bet != "":
		out["notes"].push_front(bet)
		news(bet)
	Fate.fought(self, b, me, true)
	if not is_cup() and Fate.is_rival(self, pair[1 - me]):
		var extra: int = Fate.rival_result(self, win)
		s["coins"] += extra
		out["coins"] += extra
		out["notes"].push_front("زبان %s را بستی! +%d سکه و شهرت بیشتر." % [Fate.rival(self)["owner"], extra] if win else "%s از جایگاهش برایت دست تکان داد." % Fate.rival(self)["owner"])
	var trio: Array = []
	for u: Battle.Unit in b.units:
		if u.side == me and not glad(u.g["id"]).is_empty():
			trio.append(u)
	for i: int in trio.size():
		for j: int in range(i + 1, trio.size()):
			var by: int = (6 if win else 1) + 8 * (int(trio[i].saves) + int(trio[j].saves))
			add_bond(trio[i].g, trio[j].g, by)
	var foe: String = party(pair[1 - me])["name"]
	var them: Dictionary = Bots.find(self, int(party(pair[1 - me])["id"]))
	if not them.is_empty():
		them["met"][0 if win else 1] += 1
	news(("«%s» «%s» را شکست داد!" if win else "«%s» به «%s» باخت.") % [s["school"], foe])


func play_pair(pair: Array) -> Dictionary:
	if is_played(pair):
		return {}
	if 0 in pair and not can_field():
		give_up()
		return {"win": false, "coins": 0, "notes": [], "forfeit": true}
	var b: Battle = make_battle(pair)
	b.run_all()
	return apply_battle(pair, b, verdict(b))


# ---------------------------------------------------------------- the day

func _morning() -> void:
	stock_shop()
	stock_market()
	s["event"] = {}
	Patron.morning(self)
	Shady.morning(self)
	for g: Dictionary in s["glads"]:
		g["omen"] = (1 if pct(50) else -1) if Glad.has(g, "omen") else 0
	if int(s["day"]) > 1 and s["glads"].size() >= 2:
		Story.morning(self)


func event_def() -> Dictionary:
	for e: Dictionary in DB.events():
		if e["id"] == s["event"].get("id", ""):
			return e
	return {}


func event_text(t: String) -> String:
	for k: String in ["star", "rand2", "rand"]:
		t = t.replace("{%s}" % k, str(glad(s["event"].get(k, 0)).get("name", "یکی از بچه‌ها")))
	t = t.replace("{rival}", str(Fate.rival(self).get("owner", "رقیب")))
	while t.contains("{$"):
		var i: int = t.find("{$")
		var j: int = t.find("}", i)
		t = t.substr(0, i) + str(money(int(t.substr(i + 2, j - i - 2)))) + t.substr(j + 1)
	return t


## Returns the lines to show after a choice.
func choose_event(i: int) -> Array:
	var c: Dictionary = event_def()["choices"][i]
	var lines: Array = [event_text(c["r"])]
	_effects(c["fx"], lines)
	s["event"] = {}
	return lines


func event_cost(i: int) -> int:
	for f: Array in event_def()["choices"][i]["fx"]:
		if f[0] == "coins" and int(f[1]) < 0:
			return money(-int(f[1]))
	return 0


## A promise to lose can only be sold before the fight.
func too_late(i: int) -> bool:
	return is_played(my_pair()) and event_def()["choices"][i]["fx"].any(func(f: Array) -> bool: return f[0] == "deal")


## The people who paid for a defeat come to see what they got.
func _settle(win: bool) -> String:
	var d: Dictionary = s.get("deal", {})
	s["deal"] = {}
	if d.is_empty() or int(d["day"]) != int(s["day"]):
		return ""
	if not win:
		return "قرارت را نگه داشتی. هیچ‌کس تبریک نگفت."
	var v: int = mini(int(s["coins"]), int(d["pay"]) * 2)
	s["coins"] = int(s["coins"]) - v
	var x: Dictionary = glad(int(d["who"]))
	if not x.is_empty() and x["injury"].is_empty():
		hurt(x, 4)
		return "زیر قرارت زدی و بردی. %d سکه پس گرفتند و شب، %s را در کوچه گیر انداختند." % [v, x["name"]]
	return "زیر قرارت زدی و بردی. %d سکه پس گرفتند." % v


func _effects(fx: Array, lines: Array) -> void:
	var names: Dictionary = {"loyalty": "وفاداری", "morale": "روحیه", "energy": "انرژی", "pop": "محبوبیت"}
	for f: Array in fx:
		var kind: String = f[0]
		match kind:
			"coins":
				var v: int = money(int(f[1]))
				s["coins"] = maxi(0, int(s["coins"]) + v)
				lines.append("%+d سکه" % v)
			"fame":
				s["fame"] = maxi(0, int(s["fame"]) + int(f[1]))
				lines.append("%+d شهرت مدرسه" % int(f[1]))
			"deal":
				if not is_played(my_pair()):
					var v: int = money(int(f[1]))
					s["coins"] = int(s["coins"]) + v
					s["deal"] = {"day": int(s["day"]), "pay": v, "who": s["event"]["star"]}
					lines.append("%+d سکه. امروز باید ببازی." % v)
			"tithe":
				var v: int = int(s["coins"]) * int(f[1]) / 100
				s["coins"] = int(s["coins"]) - v
				lines.append("−%d سکه" % v)
			"pts":
				s["teams"][0]["pts"] = maxi(0, int(s["teams"][0]["pts"]) + int(f[1]))
				lines.append("%+d امتیاز لیگ" % int(f[1]))
			"out_star", "out_rand", "out_rand2":
				var x: Dictionary = glad(s["event"][kind.trim_prefix("out_")])
				if not x.is_empty():
					x["away"] = int(s["day"]) + int(f[1])
					x["train"] = "rest"
					fix_lineup()
					lines.append("%s %d روز در مدرسه نیست" % [x["name"], int(f[1])])
			"take_star":
				var x: Dictionary = glad(s["event"]["star"])
				var w: Dictionary = x.get("gear", {}).get("weapon", {})
				if w.is_empty() or Items.is_pit(w):
					s["coins"] = int(s["coins"]) * 3 / 4
					lines.append("سلاح به‌دردبخوری نبود؛ از صندوق برداشتند")
				else:
					x["gear"].erase("weapon")
					lines.append("%s رفت" % Items.name(w))
			"leave_rand", "sell_star":
				var x: Dictionary = glad(s["event"][kind.get_slice("_", 1)])
				if not x.is_empty() and s["glads"].size() > 3:
					if kind == "sell_star":
						var v: int = Glad.value(x) * 13 / 10
						s["coins"] = int(s["coins"]) + v
						lines.append("%+d سکه" % v)
					_remove(x, "sold")
					fix_lineup()
					lines.append("%s از مدرسه رفت" % x["name"])
			"worse_star", "worse_rand":
				var x: Dictionary = glad(s["event"][kind.trim_prefix("worse_")])
				if not x.is_empty():
					var st: String = Items.pick(rng, Glad.STATS)
					x[st] = maxi(5, int(x[st]) - int(f[1]))
					lines.append("%s: %s −%d" % [x["name"], DB.c()["stats"][st], int(f[1])])
			"chance":
				_effects(f[2] if pct(f[1]) else f[3], lines)
			"item":
				var it: Dictionary = Items.make(rng, _id(), tier(), "", f[1], half())
				s["items"].append(it)
				lines.append("یک وسیله: %s" % Items.name(it))
			"gems":
				s["gems"] = int(s["gems"]) + int(f[1])
				lines.append("%+d الماس" % int(f[1]))
			"later":
				if not s.has("soon"):
					s["soon"] = []
				s["soon"].append({"id": f[1], "day": int(s["day"]) + int(f[2]) + rng.range_int(0, 5), "who": [s["event"]["star"], s["event"]["rand"], s["event"]["rand2"]]})
			"join":
				if s["glads"].size() < capacity():
					var n: Dictionary = Glad.make(rng, _id(), tier(), int(f[1]), half())
					_own_face(n, s["glads"])
					s["glads"].append(n)
					lines.append("%s به مدرسه پیوست" % n["name"])
			"hurt_rand", "hurt_rand2", "hurt_star":
				var x: Dictionary = glad(s["event"][kind.trim_prefix("hurt_")])
				if not x.is_empty() and x["injury"].is_empty():
					hurt(x, f[1])
					lines.append("%s زخمی شد: %d روز" % [x["name"], x["injury"]["days"]])
			"train_star", "train_rand", "train_rand2":
				var x: Dictionary = glad(s["event"][kind.trim_prefix("train_")])
				if not x.is_empty():
					var st: String = Items.pick(rng, Glad.STATS)
					var was: int = x[st]
					_gain(x, st, int(f[1]) * 60)
					lines.append("%s: %s %s" % [x["name"], DB.c()["stats"][st], "+%d" % (int(x[st]) - was) if int(x[st]) > was else "بهتر شد"])
			"bond_pair":
				var a: Dictionary = glad(s["event"]["rand"])
				var b: Dictionary = glad(s["event"]["rand2"])
				if not a.is_empty() and not b.is_empty():
					add_bond(a, b, f[1])
					lines.append("رابطه‌ی %s و %s: %s" % [a["name"], b["name"], bond_name(bond(a["id"], b["id"]))])
			"heal_all":
				for g: Dictionary in s["glads"]:
					if not g["injury"].is_empty():
						g["injury"]["days"] -= int(f[1])
						if int(g["injury"]["days"]) <= 0:
							g["injury"] = {}
				lines.append("زخم‌ها بهتر شدند" if int(f[1]) > 0 else "زخم‌ها بدتر شدند")
			"train_all":
				for g: Dictionary in s["glads"]:
					_gain(g, Items.pick(rng, Glad.STATS), 100)
				lines.append("همه یک تمرین اضافه کردند")
			_:
				var p: PackedStringArray = kind.split("_")
				var who: Array = s["glads"] if p[1] == "all" else [glad(s["event"][p[1]])]
				for g: Dictionary in who:
					if not g.is_empty():
						change(g, p[0], f[1])
				lines.append("%s %s: %+d" % [names[p[0]], "همه" if p[1] == "all" else who[0].get("name", ""), int(f[1])])


## Oil, sand and wooden swords for one gladiator and one night.
func train_cost() -> int:
	return money(3)


func food_cost() -> int:
	var n: int = 0
	for g: Dictionary in s["glads"]:
		n += 2 if Glad.has(g, "glutton") else 1
	return money(4) * n


func end_day() -> void:
	s["report"] = []
	if not s["event"].is_empty():       # silence is an answer too, and rarely the right one
		var t: String = event_def()["title"]
		log_day("news", "%s: تو جوابی ندادی و دیگران تصمیم گرفتند. %s" % [t, "، ".join(choose_event(event_def()["choices"].size() - 1).slice(1))])
	for p: Array in today():
		if not is_played(p):
			var r: Dictionary = play_pair(p)
			if 0 in p and not r.is_empty() and not r.get("forfeit", false):
				log_day("trophy" if r["win"] else "skull", ("نبرد امروز را بردی: +%d سکه" if r["win"] else "نبرد امروز را باختی: +%d سکه") % r["coins"])
				for n: String in r["notes"]:
					log_day("star", n)
	_night()
	_sales()
	if is_cup():
		Cup.advance(self)
	if int(s["sday"]) >= DAYS:
		_end_season()
	else:
		s["sday"] += 1
		s["played"] = []
	Books.close_day(self)
	s["day"] += 1
	Road.morning(self)
	Store.morning(self)
	s["best_league"] = mini(int(s["league"]), int(s.get("best_league", LAST)))
	s["gems"] += 2
	if int(s.get("gift_day", 0)) == int(s["day"]) and s["glads"].size() < capacity():
		var g: Dictionary = Glad.make(rng, _id(), tier(), 0, half())
		_own_face(g, s["glads"])
		g["talent"] = 5
		g["age"] = 19
		g["loyalty"] = 85
		s["glads"].append(g)
		log_day("star", "%s فراموشت نکرده: جوان بااستعدادی به نام %s را با یک نامه فرستاده." % [s["gift_from"], g["name"]])
	Renown.check(self)
	_volunteer()
	auto_lineup()
	_morning()


## A school that lost nearly everybody and cannot pay for new people is not finished: poor men come by themselves.
func _volunteer() -> void:
	if s["glads"].size() >= 2:
		return
	if s["market"].any(func(o: Dictionary) -> bool: return Trade.gems(self, o) == 0 and int(o["price"]) <= int(s["coins"]) and Trade.need(self, o["g"]) == 0):
		return
	var g: Dictionary = Glad.make(rng, _id(), tier(), 0, half())
	_own_face(g, s["glads"])
	_own_name(g)
	for st: String in Glad.STATS:
		g[st] = maxi(8, int(g[st]) - 8)
	s["glads"].append(g)
	log_day("team", "%s بی‌پول و گرسنه در زد: «جای خواب بده، برایت می‌جنگم.» حالا یکی از ماست." % g["name"])


func _night() -> void:
	Doctor.night(self)
	var food: int = food_cost()
	if not pay(food, "food"):
		s["coins"] = 0
		log_day("skull", "پول غذا نرسید. همه گرسنه خوابیدند.")
		for g: Dictionary in s["glads"]:
			change(g, "loyalty", -5)
			change(g, "morale", -8)
	else:
		log_day("coin", "خرج غذا: -%d سکه" % food)
	if not s["work"].is_empty():
		s["work"]["days"] -= 1
		if int(s["work"]["days"]) <= 0:
			_built()
	s["spent"] = 0
	s["idle"] = 0
	for g: Dictionary in s["glads"].duplicate():
		_night_of(g)
	if int(s["spent"]) > 0:
		log_day("coin", "خرج تمرین: -%d سکه" % s["spent"])
	if int(s["idle"]) > 0:
		log_day("dummy", "پول تمرین %d نفر نرسید؛ استراحت کردند." % s["idle"])
	for t: Dictionary in s["teams"].slice(1):
		for g: Dictionary in t["glads"]:
			if not g["injury"].is_empty():
				g["injury"]["days"] = int(g["injury"]["days"]) - 1
				if int(g["injury"]["days"]) <= 0:
					g["injury"] = {}
	Bots.night(self)
	Grudge.night(self)
	_night_bonds()


func _night_of(g: Dictionary) -> void:
	var before: int = Glad.overall(g)
	var worked: bool = int(g["camp"]) > 0
	var rest: int = 20 + int(s["build"]["kitchen"]) * 3 - (6 if Glad.has(g, "sleepless") else 0)
	if int(g["camp"]) > 0:
		_camp_day(g)
		_inherit(g)
	elif g["train"] != "rest" and not Form.rests(self, g) and g["injury"].is_empty() and int(g["energy"]) >= 12 and int(g["sulk"]) == 0:
		if pay(train_cost(), "train"):
			_gain(g, g["train"], 100)
			change(g, "energy", -12)
			_inherit(g)
			worked = true
			s["spent"] = int(s.get("spent", 0)) + train_cost()
		else:
			rest += 14
			s["idle"] = int(s.get("idle", 0)) + 1
	else:
		rest += 14
	change(g, "energy", rest)
	Form.night(g, worked)
	if Glad.overall(g) > before:
		log_day("sword", "%s پیشرفت کرد (قدرت کلی %d)." % [g["name"], Glad.overall(g)], g["id"])
	g["sulk"] = maxi(0, int(g["sulk"]) - 1)
	Renown.night(self, g)
	if not g["injury"].is_empty():
		g["injury"]["days"] -= 2 if Doctor.helps(self) else 1
		if int(g["injury"]["days"]) <= 0:
			g["injury"] = {}
			log_day("heart", "%s خوب شد." % g["name"], g["id"])
	g["bench"] += 1
	var loy: int = 0
	if int(g["bench"]) >= 3:
		loy -= 3 if Glad.has(g, "proud") else 1
	if int(g["morale"]) < 35:
		loy -= 1
	for o: Dictionary in s["glads"]:
		if o != g and Glad.has(o, "rebel"):
			loy -= 1
			break
	if g["wish"] == "friends" and s["glads"].any(func(o: Dictionary) -> bool: return o != g and bond(g["id"], o["id"]) >= 50):
		loy += 1
	change(g, "loyalty", loy)
	change(g, "morale", 1 if int(g["morale"]) < 60 else -1)
	if Glad.has(g, "gambler") and pct(14):
		var v: int = money(rng.range_int(10, 35)) * (1 if pct(50) else -1)
		s["coins"] = maxi(0, int(s["coins"]) + v)
		log_day("coin", ("%s در قمار برد و سهم تو را داد: %+d سکه" if v > 0 else "%s با پول تو قمار کرد: %+d سکه") % [g["name"], v])
	if Glad.has(g, "thief") and pct(5):
		var v: int = mini(int(s["coins"]), money(15))
		s["coins"] -= v
		log_day("coin", "%d سکه از صندوق کم شده. %s سوت می‌زند." % [v, g["name"]])
	if promise_due(g):
		g["due"] = int(g.get("due", 0)) + 1
		if int(g["due"]) > 2:
			g["due"] = 0
			break_promise(g)
			log_day("skull", "قول آزادی %s را فراموش کردی. همه فهمیدند." % g["name"])
	if int(g["loyalty"]) < 8 and s["glads"].size() > 3 and pct(15):
		_remove(g, "escaped")
		log_day("skull", "%s شبانه فرار کرد و وسایلش را هم برد." % g["name"])
		news("%s از «%s» گریخت." % [g["name"], s["school"]])


func _night_bonds() -> void:
	var l: Array = s["glads"]
	for i: int in l.size():
		for j: int in range(i + 1, l.size()):
			var by: int = rng.range_int(-1, 2)
			if l[i]["train"] == l[j]["train"] and l[i]["train"] != "rest":
				by += 2
			if l[i]["nation"] == l[j]["nation"]:
				by += 1
			for t: String in ["proud", "jealous"]:
				if Glad.has(l[i], t) and Glad.has(l[j], t):
					by -= 4
			if by != 0:
				add_bond(l[i], l[j], by)


## A trophy for the shelf in the hall of memory.
func trophy(kind: String, league: int = 0) -> void:
	if not s.has("shelf"):
		s["shelf"] = []
	s["shelf"].push_front({"kind": kind, "league": league if league > 0 else int(s["league"]), "season": s["season"]})


## The fighter with the most wins since the last season: {"id", "wins"}. Also resets the counting for the next one.
func _season_star() -> Dictionary:
	var best: Dictionary = {}
	for g: Dictionary in s["glads"]:
		var n: int = int(g["wins"]) - int(g.get("wins_then", 0))
		if best.is_empty() or n > int(best["wins"]):
			best = {"id": g["id"], "wins": n}
		g["wins_then"] = g["wins"]
	return best


func _end_season() -> void:
	var t: Array = table()
	var me: int = rank_of(ME)
	var gems: int = [40, 25, 15, 10, 8, 6, 5, 5, 3, 3][me - 1]
	var coins: int = money([400, 280, 200, 150, 120, 100, 80, 70, 60, 60][me - 1])
	var aim: Dictionary = Books.judge(self)
	s["gems"] += gems
	s["coins"] += coins
	Books.note(self, "gift")
	var old: int = s["league"]
	s["lg_was"] = old
	if me <= 2 and old > 1 and int(s.get("quits", 0)) < 3:
		s["league"] = old - 1
	if (me >= 9 or int(s.get("quits", 0)) >= 3) and old < LAST:
		s["league"] = old + 1
	if me == 1:
		s["titles"] += 1
		trophy("league", old)
		if old == 1:
			s["reign"] = int(s.get("reign", 0)) + 1
		for g: Dictionary in s["glads"]:
			change(g, "loyalty", 15 if g["wish"] == "glory" else 5)
	s["came_from"] = old
	s["season_end"] = {"aim": aim, "rank": me, "gems": gems, "coins": coins, "old": old, "new": s["league"], "champion": t[0]["name"], "season": s["season"], "w": s["teams"][0]["w"], "l": s["teams"][0]["l"], "cup": s["cup"].get("place", 0),
		"top": t.slice(0, 3).map(func(x: Dictionary) -> Dictionary: return {"id": x["id"], "name": x["name"], "pts": x["pts"], "glads": []}),
		"star": _season_star(), "fell": s["hall"].filter(func(h: Dictionary) -> bool: return h["why"] == "dead" and h["season"] == s["season"]).map(func(h: Dictionary) -> String: return h["name"])}
	news("فصل تمام شد. قهرمان «%s»: «%s»." % [DB.c()["leagues"][old - 1]["name"], t[0]["name"]])
	Bots.season_over(self, t, old)
	for g: Dictionary in s["glads"].duplicate():
		g["age"] += 1
		if int(g["age"]) >= 35:
			for st: String in ["str", "agi", "end"]:
				g[st] = maxi(5, int(g[st]) - 2)
			log_day("star", "%s پیرتر شده و کندتر می‌جنگد. شاید وقت مربی شدن است." % g["name"])
	s["season"] += 1
	_new_season()
	Edict.draw(self)
	Tactic.forget(self)
	Books.new_season(self)
	s["opening"] = s["season"]
