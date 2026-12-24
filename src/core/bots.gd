class_name Bots
extends RefCounted
## The other schools of the empire. 99 of them live in the ten leagues for good: they have an owner, money, a past.
## The nine around the player are played in full every day (line-up, training, shopping, healing); the rest are
## reckoned from their level, and get their people when they meet the player.
## How well they decide depends on the league: in the sand pit they follow the heart, in Rome they rarely err.

const PAST: int = 16               # seasons that were played before the player came
const KEEP: int = 8               # schools outside our league whose gladiators are remembered

const FIRST: Array[String] = [
	"آرش", "کیان", "سینا", "نیما", "پارسا", "مانی", "سامان", "بهراد", "رادین", "کاوه", "سهراب", "شایان", "پویا", "آرمین", "هومن",
	"فرزاد", "مهران", "بابک", "داریوش", "امیر", "رضا", "علی", "مهدی", "حسین", "میلاد", "سارا", "نگار", "ترانه", "هستی", "نازنین",
	"یاسمن", "الناز", "مریم", "پریسا", "رها", "غزل", "شقایق", "آیدا",
]
const LATIN: Array[String] = [
	"arash", "kian", "sina", "nima", "parsa", "mani", "saman", "radin", "kaveh", "sohrab", "pouya", "armin", "hooman", "babak",
	"amir", "reza", "mehdi", "milad", "sara", "negar", "hasti", "maryam", "raha", "aida", "maximus", "leo", "wolf", "ragnar", "zeus",
	"kratos",
]
const NICK: Array[String] = [
	"شاه شن", "تنها گرگ", "پیرمرد میدان", "بی‌اعصاب", "دکتر شمشیر", "عمو سزار", "خان دایی", "آخرین سوار", "پلنگ شب", "سردار",
	"کاپیتان", "داش آکل", "رئیس", "مرد آهنی", "بچه‌ی جنوب", "شب‌زنده‌دار", "دزیره", "ملکه‌ی شن", "نفر اول", "استاد", "آقای صفر",
	"حاج گلادیاتور", "یک نفر", "سایه", "طوفان", "کله‌شق", "اسپارتاکوس", "بیخیال",
]
const BEASTS: Array[String] = [
	"گرگ‌های", "عقاب‌های", "شیرهای", "مارهای", "کلاغ‌های", "سایه‌های", "تیغ‌های", "نیزه‌های", "سپرهای", "غول‌های", "پسران", "شاخ‌های",
	"دیوارهای", "مردان", "خاندان",
]
const PLACES: Array[String] = [
	"تیبر", "کاپوآ", "نولا", "راونا", "وزوو", "کارتاژ", "دلتا", "راین", "البرز", "شمال", "جنوب", "شرق", "کویر", "زاگرس", "سرخ",
	"سیاه", "طلایی", "بی‌نام", "اوستیا", "آپولو", "مارس", "شب", "توفان", "سیسیل", "اسپارت", "تراکیا",
]
const WORDS: Array[String] = [
	"لودوس آریا", "لودوس ماگنوس", "لودوس پرسیا", "تیم آرش", "ققنوس", "آتش زیر خاکستر", "آخرین سنگر", "بی‌رحم‌ها", "خط شکن",
	"قلعه‌ی سرخ", "شن و خون", "برادران", "یاغی‌ها", "تاج‌داران", "زنجیرشکن‌ها", "ارواح شن", "پنجه‌های هادس", "Invictus", "Legio X",
	"Red Sand", "NO MERCY", "Titan", "Black Wolf", "خانه‌ی آهن", "کله‌خراب‌ها", "پادشاهی ما", "مدرسه‌ی بابام", "تیم رویایی", "فاتحان",
	"سرزمین مردان", "نبرد آخر", "افسانه‌ها", "شیردل", "سیمرغ", "رستم", "هفت‌خوان", "تندر", "زره‌پوش‌ها", "گارد امپراتور", "دست خالی",
]
const MOTTO: Array[String] = [
	"آرام می‌روم، ولی می‌رسم.", "پول برای سلاح است، نه برای صندوق.", "هر که می‌آید خوش آمد. هر که می‌بازد هم.", "فقط جام.",
	"سه بار سقوط کردم، چهار بار برگشتم.", "بچه‌ها اول، سکه بعد.", "نه تاکتیک، نه فکر؛ فقط ضربه.", "صبر کن تا فصل بعد.",
	"هر روز یک قدم.", "من نمی‌فروشم، اصرار نکنید.", "شن دروغ نمی‌گوید.", "به خاطر پدربزرگم.", "تازه‌کارم، رحم کنید.",
	"کولوسئوم، منتظر باش.", "", "", "", "", "", "", "",
]


## 0..100: how good the decisions of a school are. The league sets it, the owner bends it a little.
static func wit(lg: int, b: Dictionary = {}) -> int:
	return clampi(16 + (Game.LAST - lg) * 8 + int(b.get("gift", 0)) / 2, 5, 97)


## Usual level (mean attribute) of a league.
static func mid(g: Game, lg: int) -> int:
	return Glad.base(6 - ceili(lg / 2.0), lg % 2 == 1) + mini(6, Game.LAST - lg) + (mini(15, int(g.s.get("reign", 0)) * 3) if lg == 1 else 0)


static func find(g: Game, id: int) -> Dictionary:
	for b: Dictionary in g.s.get("world", {}).get("bots", []):
		if int(b["id"]) == id:
			return b
	return {}


static func note(g: Game, b: Dictionary, t: String) -> void:
	if b.is_empty():
		return
	b["log"].push_front({"day": int(g.s["day"]), "t": t})
	if b["log"].size() > 7:
		b["log"].resize(7)


# ------------------------------------------------------------------ the world

static func _newcomer(g: Game, r: Pcg32, used: Dictionary, lg: int, ws: int) -> Dictionary:
	var name: String = ""
	while name == "" or used.has(name):
		name = Items.pick(r, WORDS) if r.range_int(1, 100) <= 30 else "لودوس %s" % Items.pick(r, FIRST) if r.range_int(1, 100) <= 12 else "%s %s" % [Items.pick(r, BEASTS), Items.pick(r, PLACES)]
	used[name] = true
	var owner: String = ""
	while owner == "" or used.has(owner):
		var k: int = r.range_int(1, 100)
		if name.begins_with("لودوس ") and name.trim_prefix("لودوس ") in FIRST:
			owner = name.trim_prefix("لودوس ") + ("" if k <= 50 else str(r.range_int(1, 99)))
		elif k <= 34:
			owner = Items.pick(r, FIRST) + ("" if r.range_int(1, 100) <= 40 else str(r.range_int(1, 99)))
		elif k <= 72:
			owner = Items.pick(r, LATIN) + Items.pick(r, [
				"", "", ".m", "_r", ".sh", "_k", "_gh", ".x", "_pro", "_ludus", "jan", "_king", "_a", ".z", "xx",
				"_boy" if r.range_int(1, 100) <= 50 else "_iran",
			])
		else:
			owner = Items.pick(r, NICK) + ("" if r.range_int(1, 100) <= 70 else " " + str(r.range_int(2, 20)))
	used[owner] = true
	var gift: int = (r.range_int(-24, 24) + r.range_int(-24, 24)) / 2
	return {"id": g._id(), "name": name, "owner": owner, "motto": Items.pick(r, MOTTO), "gift": gift, "lg": lg, "lv": mid(g, lg) - 3 + gift / 6 + r.range_int(-2, 2), "since": ws,
		"hist": [], "w": 0, "l": 0, "titles": 0, "cups": 0, "top": lg, "met": [0, 0], "coins": 0, "log": []}


static func _names(g: Game) -> Dictionary:
	var used: Dictionary = {g.s["school"]: true}
	for b: Dictionary in g.s["world"]["bots"]:
		used[b["name"]] = true
		used[b["owner"]] = true
	return used


## A hundred schools play the seasons before ours; then one closes its doors and we move in.
static func create(g: Game) -> void:
	var r: Pcg32 = Pcg32.new(int(g.s.get("seed", 1)), 91)
	g.s["world"] = {"ws": 1, "home": int(g.s["league"]), "bots": []}
	var used: Dictionary = {g.s["school"]: true}
	for lg: int in range(1, Game.LAST + 1):
		for i: int in 10:
			var b: Dictionary = _newcomer(g, r, used, lg, 1)
			b["since"] = 1 - r.range_int(0, 14)
			var n: int = (1 - int(b["since"])) * 9
			b["w"] = n * r.range_int(38, 62) / 100
			b["l"] = n - int(b["w"])
			b["titles"] = n / 9 * r.range_int(0, 14) / 100
			g.s["world"]["bots"].append(b)
	for i: int in PAST:
		var orders: Dictionary = {}
		for lg: int in range(1, Game.LAST + 1):
			orders[lg] = standings(g, lg, 9)
		_close(g, r, orders, 0)
	for b: Dictionary in g.s["world"]["bots"]:
		b["met"] = [0, 0]
	var out: Dictionary = _of(g, Game.LAST).back()
	g.s["world"]["bots"].erase(out)
	_level_up(g, int(g.s["league"]))


## Schools of a league, the strongest first.
static func _of(g: Game, lg: int) -> Array:
	var l: Array = g.s["world"]["bots"].filter(func(b: Dictionary) -> bool: return int(b["lg"]) == lg)
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["lv"]) > int(b["lv"]) if int(a["lv"]) != int(b["lv"]) else int(a["id"]) < int(b["id"]))
	return l


## Table of a league we do not play in, after some rounds. Always the same for the same season, so it grows day by day.
static func standings(g: Game, lg: int, rounds: int) -> Array:
	var l: Array = _of(g, lg)
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["id"]) < int(b["id"]))
	var r: Pcg32 = Pcg32.new(int(g.s.get("seed", 1)) * 131 + int(g.s["world"]["ws"]) * 17 + lg, 77)
	var t: Array = l.map(func(b: Dictionary) -> Dictionary: return {"id": b["id"], "name": b["name"], "w": 0, "l": 0, "pts": 0, "lv": b["lv"]})
	if t.size() % 2 == 1:
		t.append({"id": 0, "name": "", "w": 0, "l": 0, "pts": -99, "lv": -99})
	var ring: Array = range(1, t.size())
	for d: int in rounds:
		var o: Array = [0] + ring
		for i: int in o.size() / 2:
			var a: Dictionary = t[o[i]]
			var b: Dictionary = t[o[o.size() - 1 - i]]
			var a_wins: bool = r.range_int(1, 100) <= clampi(50 + (int(a["lv"]) - int(b["lv"])) * 5, 10, 90)
			(a if a_wins else b)["w"] += 1
			(a if a_wins else b)["pts"] += 3
			(b if a_wins else a)["l"] += 1
		ring.push_front(ring.pop_back())
	t = t.filter(func(x: Dictionary) -> bool: return int(x["id"]) != 0)
	t.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["pts"]) > int(b["pts"]) if int(a["pts"]) != int(b["pts"]) else int(a["lv"]) * 1000 - int(a["id"]) % 1000 > int(b["lv"]) * 1000 - int(b["id"]) % 1000)
	return t


## The end of a season everywhere. orders: league -> table rows. The player moves by the game's own rules.
static func _close(g: Game, r: Pcg32, orders: Dictionary, home: int) -> void:
	var w: Dictionary = g.s["world"]
	for lg: int in orders:
		var t: Array = orders[lg]
		var cup: int = r.range_int(0, mini(3, t.size() - 1))
		for i: int in t.size():
			var b: Dictionary = find(g, int(t[i]["id"]))
			if b.is_empty():
				continue
			b["hist"].push_front([w["ws"], lg, i + 1])
			if b["hist"].size() > 8:
				b["hist"].resize(8)
			b["w"] += int(t[i]["w"])
			b["l"] += int(t[i]["l"])
			if i == 0:
				b["titles"] += 1
			if i == cup and lg != home:
				b["cups"] += 1
			if i < 2 and lg > 1:
				b["lg"] = lg - 1
			elif i >= t.size() - 2 and lg < Game.LAST:
				b["lg"] = lg + 1
			b["top"] = mini(int(b["top"]), int(b["lg"]))
	w["ws"] += 1
	for b: Dictionary in w["bots"]:
		b["gift"] = clampi(int(b["gift"]) + r.range_int(-4, 4), -30, 30)
		var cap: int = mid(g, int(b["lg"])) + 3 + int(b["gift"]) / 4
		b["lv"] = int(b["lv"]) + (mini(cap - int(b["lv"]), r.range_int(1, 4) + wit(int(b["lg"]), b) / 25) if cap > int(b["lv"]) else -mini(int(b["lv"]) - cap, r.range_int(1, 4)))
	var used: Dictionary = _names(g)
	for b: Dictionary in _of(g, Game.LAST).slice(-3):           # some lose heart and leave; somebody new tries his luck
		if b["hist"].size() >= 3 and int(b["id"]) != int(g.s.get("rival", {}).get("team", 0)) and r.range_int(1, 100) <= 40:
			w["bots"][w["bots"].find(b)] = _newcomer(g, r, used, Game.LAST, w["ws"])


## Every league has ten schools, ours included.
static func _level_up(g: Game, home: int) -> void:
	for lg: int in range(1, Game.LAST):
		var need: int = 9 if lg == home else 10
		var l: Array = _of(g, lg)
		while l.size() > need:
			l.pop_back()["lg"] = lg + 1
		var below: int = lg + 1
		while l.size() < need and below <= Game.LAST:
			var from: Array = _of(g, below)
			if from.is_empty():
				below += 1
				continue
			from[0]["lg"] = lg
			l.append(from[0])
	g.s["world"]["home"] = home


static func season_over(g: Game, table: Array, was: int) -> void:
	var w: Dictionary = g.s["world"]
	for t: Dictionary in g.s["teams"].slice(1):
		var b: Dictionary = find(g, int(t["id"]))
		if not b.is_empty():
			b["glads"] = t["glads"]
			b["left"] = w["ws"]
			b["lv"] = _level(t["glads"])
	var orders: Dictionary = {was: table}
	for lg: int in range(1, Game.LAST + 1):
		if lg != was:
			orders[lg] = standings(g, lg, 9)
			if lg == was - 1 or lg == 1:
				g.news("قهرمان «%s»: «%s»." % [DB.c()["leagues"][lg - 1]["name"], orders[lg][0]["name"]])
	var me: int = 0
	for i: int in table.size():
		if int(table[i]["id"]) == Game.ME:
			me = i + 1
	if not g.s.has("hist"):
		g.s["hist"] = []
	g.s["hist"].push_front([w["ws"], was, me])
	g.s["hist"] = g.s["hist"].slice(0, 8)
	_close(g, g.rng, orders, was)


static func _level(gl: Array) -> int:
	var l: Array = gl.map(func(x: Dictionary) -> int: return Glad.overall(x))
	l.sort()
	l = l.slice(-5)
	return l.reduce(func(a: int, x: int) -> int: return a + x, 0) / maxi(1, l.size())


# ------------------------------------------------------------------ people of a school

## The nine schools of our league for a new season, the strongest first (the calendar meets the last one first).
static func neighbours(g: Game) -> Array:
	var home: int = int(g.s["league"])
	var rival: Dictionary = find(g, int(g.s.get("rival", {}).get("team", 0)))
	_level_up(g, home)
	if not rival.is_empty() and int(rival["lg"]) != home:          # he buys his way in wherever we are
		var other: Dictionary = _of(g, home)[4]
		other["lg"] = int(rival["lg"])
		rival["lg"] = home
		rival["lv"] = mid(g, home) + 1
		g.news("%s هم به لیگ ما آمد. می‌گوید بدون تو حوصله‌اش سر می‌رود." % g.s["rival"]["owner"])
	var l: Array = _of(g, home)
	var out: Array = []
	for i: int in l.size():
		var b: Dictionary = l[i]
		var t: Dictionary = Season._team(g, b["id"], b["name"], squad(g, b, 9 - i))
		b.erase("glads")
		b["coins"] = maxi(int(b["coins"]) / 2, g.money(60 + wit(home, b) * 4))
		out.append(t)
	Grudge.season(g, out)
	var kept: Array = g.s["world"]["bots"].filter(func(b: Dictionary) -> bool: return b.has("glads"))
	kept.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["left"]) > int(b["left"]))
	for b: Dictionary in kept.slice(KEEP):
		b.erase("glads")
	return out


## Points of the rivals over the usual level, from the sand pit up to Rome: a slope, no wall. Measured with tools/crowd_sim.gd.
const SLOPE: Array[int] = [-1, 1, 3, 8, 8, 10, 11, 13, 15, 16]
## Level of their smithies, the same way: near Rome the attributes are at their end, the steel is not.
const FORGE: Array[int] = [0, 0, 0, 1, 1, 2, 3, 4, 5, 7]


static func squad(g: Game, b: Dictionary, late: int) -> Array:
	var gl: Array = b.get("glads", [])
	var first: bool = int(g.s["season"]) == 1
	var ws: int = int(g.s["world"]["ws"])
	var level: int = Glad.TIER_STAT[0] - maxi(0, 6 - late) + clampi((int(b["lv"]) - 25) / 2, -2, 2) if first else int(b["lv"]) - 1 - wit(int(b["lg"]), b) / 30 + SLOPE[Game.LAST - int(g.s["league"])]
	if gl.is_empty():
		for i: int in 6:
			gl.append(recruit(g, gl, late / 4 if first else 1 + late / 4))
		for x: Dictionary in gl:
			_past(g, x, mini(4, ws - int(b["since"])))
	else:
		var away: int = maxi(1, ws - int(b["left"]))
		for x: Dictionary in gl:
			x["age"] = int(x["age"]) + away
			x["injury"] = {}
			x["energy"] = 100
		for x: Dictionary in gl.duplicate():
			if int(x["age"]) >= 35 and not Grudge.is_foe(g, x):
				gl.erase(x)
				gl.append(recruit(g, gl, 2))
				note(g, b, "%s بازنشسته شد." % x["name"])
		for x: Dictionary in gl:
			var wp: Dictionary = x["gear"].get("weapon", {})
			if int(wp.get("tier", 0)) < g.tier() and g.pct(40 + wit(int(b["lg"]), b) / 2):
				x["gear"] = {}
				Glad._basic_gear(g.rng, x, g.tier(), 2, g.half())
	var by: int = level - _level(gl)
	for x: Dictionary in gl:
		for st: String in Glad.STATS:
			x[st] = clampi(int(x[st]) + by, 6, 100)
	return gl


static func recruit(g: Game, among: Array, geared: int) -> Dictionary:
	var used: Array = among.map(func(o: Dictionary) -> String: return o["face"])
	var n: Dictionary = {}
	for i: int in 8:                                             # no two of a team look alike
		n = Glad.make(g.rng, g._id(), g.tier(), geared, g.half())
		g._own_name(n)
		g._own_name(n, among)
		g._own_face(n, among)
		if not (n["face"] in used) and Glad.painted(n["face"]):
			break
	return n


## Fights a gladiator had before we met him.
static func _past(g: Game, x: Dictionary, seasons: int) -> void:
	var n: int = g.rng.range_int(0, seasons * 7)
	x["wins"] = n * g.rng.range_int(35, 65) / 100
	x["losses"] = n - int(x["wins"])
	x["kills"] = int(x["wins"]) * g.rng.range_int(20, 60) / 100
	x["scars"] = g.rng.range_int(0, n / 8)
	x["pop"] = mini(60, int(x["pop"]) + int(x["wins"]))
	if int(x["wins"]) >= 9:
		x["nick"] = "%s %s" % [Items.pick(g.rng, DB.c()["nicknames"]), DB.c()["leagues"][int(g.s["league"]) - 1]["place"]]


# ------------------------------------------------------------------ the day of a school

static func _dice(g: Game, id: int, salt: int) -> Pcg32:
	return Pcg32.new(int(g.s.get("seed", 1)) * 31 + int(g.s["day"]) * 1009 + id * 7 + salt, 63)


## Who fights today and how. A simple owner sends his favourites, tired or not; a clever one counts everything
## and answers the way the player fought last time.
static func lineup(g: Game, t: Dictionary, size: int, against_me: bool) -> Dictionary:
	var b: Dictionary = find(g, int(t["id"]))
	var w: int = wit(int(b.get("lg", g.s["league"])), b)
	var d: Pcg32 = _dice(g, int(t["id"]), 3)
	var worth: Dictionary = {}
	for x: Dictionary in t["glads"]:
		var v: int = Glad.power(x) * (100 if x["injury"].is_empty() else 70)
		if d.range_int(1, 100) <= w:                             # sees that a tired man fights badly
			v = v * (100 - maxi(0, 50 - int(x["energy"])) * 2 / 5) / 100
		else:                                                    # goes by the noise of the crowd
			v = v * (92 + d.range_int(0, 16)) / 100 + int(x["pop"]) * 10
		if against_me and Grudge.is_foe(g, x) and x["injury"].is_empty():
			v += 100000000                                       # he wants to be there
		worth[int(x["id"])] = v
	var l: Array = t["glads"].duplicate()
	l.sort_custom(func(a: Dictionary, c: Dictionary) -> bool: return worth[int(a["id"])] > worth[int(c["id"])] if worth[int(a["id"])] != worth[int(c["id"])] else int(a["id"]) < int(c["id"]))
	l = l.slice(0, size)
	var out: Array = []
	for i: int in l.size():
		var far: bool = l[i]["cls"] in ["retiarius", "hoplomachus"]
		var style: String = ["bal", "aggr", "def"][(int(t["id"]) / 3 + i) % 3]
		if d.range_int(1, 100) > w:
			style = Items.pick(d, ["aggr", "aggr", "bal", "def"])
		var smart: bool = d.range_int(1, 100) <= w + 15
		out.append({
			"target": "near" if smart else Items.pick(d, ["near", "weak", "strong"]),
			"style": style,
			"yield": 15 if smart else Items.pick(d, [0, 15]),
			"row": ("back" if far else "front") if smart else Items.pick(d, ["front", "back"]),
		})
	if not out.is_empty() and out.all(func(o: Dictionary) -> bool: return o["row"] == "back"):
		out[0]["row"] = "front"
	var tac: String = Tactic.choose(g, int(t["id"]), w, against_me)
	return {"glads": l, "orders": out, "tac": tac, "know": Tactic.skill(g, int(t["id"]), int(b.get("lg", g.s["league"])), tac)}


## After an official fight: prize money and what he remembers.
static func fought(g: Game, t: Dictionary, won: bool, foe: String) -> void:
	var b: Dictionary = find(g, int(t["id"]))
	if b.is_empty():
		return
	b["coins"] = int(b["coins"]) + g.money(135 if won else 70)
	note(g, b, ("«%s» را برد." if won else "به «%s» باخت.") % foe)


static func night(g: Game) -> void:
	for t: Dictionary in g.s["teams"].slice(1):
		var b: Dictionary = find(g, int(t["id"]))
		if b.is_empty():
			continue
		var w: int = wit(int(b["lg"]), b)
		b["coins"] = maxi(0, int(b["coins"]) - g.money(4) * t["glads"].size())
		_train(g, t, b, w)
		_trade(g, t, b, w)
		if g.pct(38):
			_shop(g, t, b, w)


## A good trainer picks what helps this fighter most and lets the weary rest.
static func _train(g: Game, t: Dictionary, b: Dictionary, w: int) -> void:
	var cap: int = maxi(mid(g, int(b["lg"])) - 2, int(b["lv"])) + 2
	for x: Dictionary in t["glads"]:
		Gift.grow(g.rng, x)
		var tired: bool = int(x["energy"]) < 55
		if not x["injury"].is_empty() or (tired and g.pct(w + 20)):
			g.change(x, "energy", 32)
			if not x["injury"].is_empty() and g.pct(w / 3):
				x["injury"]["days"] = int(x["injury"]["days"]) - 1
				if int(x["injury"]["days"]) <= 0:
					x["injury"] = {}
			continue
		g.change(x, "energy", 11 + w / 12)
		if Glad.overall(x) >= cap or not g.pct(35 + w / 2):
			continue
		var st: String = best_training(x) if g.pct(w) else Items.pick(g.rng, Glad.STATS)
		x[st] = mini(100, int(x[st]) + 1 + int(g.pct(w)))


static func best_training(x: Dictionary) -> String:
	var best: String = "str"
	var top: int = -1
	for st: String in Glad.STATS:
		x[st] = int(x[st]) + 6
		var p: int = Glad.power(x)
		x[st] = int(x[st]) - 6
		if p > top:
			top = p
			best = st
	return best


## Looks at what the merchant has. The simple owner buys what shines, the clever one what the team lacks.
static func _shop(g: Game, t: Dictionary, b: Dictionary, w: int) -> void:
	var best: Array = []
	for k: int in 1 + w / 30:
		var it: Dictionary = Items.make(g.rng, 0, g.tier(), Items.pick(g.rng, Game.WEAPONS if g.pct(25) else Game.WEAR), 0, g.half())
		if g.tier() == 1 and not g.half() and g.pct(60):
			it = Items.make_pit(g.rng, 0)
		var cost: int = Items.price(it)
		if cost > int(b["coins"]) * (55 + w / 3) / 100:
			continue
		var slot: String = Items.slot(it)
		for x: Dictionary in t["glads"]:
			if Glad.refuse_reason(x, it) != "" or Glad.unworthy(x, it) != "":
				continue
			var old: Variant = x["gear"].get(slot)
			var was: int = Glad.power(x)
			x["gear"][slot] = it
			var gain: int = Glad.power(x) - was
			if old == null:
				x["gear"].erase(slot)
			else:
				x["gear"][slot] = old
			if gain > 0 and (best.is_empty() or (gain > int(best[0]) if g.pct(w) else g.pct(35))):
				best = [gain, x, it, cost]
	if best.is_empty():
		return
	best[1]["gear"][Items.slot(best[2])] = best[2]
	b["coins"] = int(b["coins"]) - int(best[3])
	note(g, b, "برای %s %s خرید." % [best[1]["name"], Items.name(best[2])])
	if int(best[2]["rar"]) >= 2:
		g.news("«%s» یک %s خرید. بازار پر از حرفش است." % [b["name"], Items.name(best[2])])


## The weakest or oldest goes, a better one comes. The simple owner hangs on to his people for too long.
static func _trade(g: Game, t: Dictionary, b: Dictionary, w: int) -> void:
	while t["glads"].size() < 6:
		var n: Dictionary = recruit(g, t["glads"], 1)
		_level_to(n, mid(g, int(b["lg"])) - 3)
		t["glads"].append(n)
		b["coins"] = maxi(0, int(b["coins"]) - Glad.value(n))
		note(g, b, "%s را به تیم آورد." % n["name"])
	if not g.pct(2 + w / 14):
		return
	var worst: Dictionary = t["glads"][0]
	for x: Dictionary in t["glads"]:
		if Grudge.is_foe(g, x):
			continue
		if Glad.overall(x) - maxi(0, int(x["age"]) - 29) * 2 < Glad.overall(worst) - maxi(0, int(worst["age"]) - 29) * 2:
			worst = x
	var n: Dictionary = recruit(g, t["glads"], 1)
	_level_to(n, mid(g, int(b["lg"])) + g.rng.range_int(-3, 2))
	var cost: int = Glad.value(n) - Glad.value(worst) * 8 / 10
	if cost > int(b["coins"]) * 7 / 10 or (Glad.overall(n) <= Glad.overall(worst) and g.pct(w)):
		return
	for slot: String in worst["gear"]:                            # the gear stays with the school
		var it: Dictionary = worst["gear"][slot]
		if Glad.refuse_reason(n, it) == "" and Glad.unworthy(n, it) == "" and Items.power(it) >= Items.power(n["gear"].get(slot, {"pow": 0})):
			n["gear"][slot] = it
	if Grudge.is_foe(g, worst):
		return
	t["glads"].erase(worst)
	t["glads"].append(n)
	Trade.note(g, n, Glad.value(n) * g.rng.range_int(84, 122) / 100)
	b["coins"] = maxi(0, int(b["coins"]) - cost)
	note(g, b, "%s را فروخت و %s را خرید." % [worst["name"], n["name"]])


static func _level_to(x: Dictionary, level: int) -> void:
	var by: int = level - Glad.overall(x)
	for st: String in Glad.STATS:
		x[st] = clampi(int(x[st]) + by, 6, 100)


# ------------------------------------------------------------------ old saves

## The schools of a running season step into the new world with their names and people.
static func adopt(g: Game) -> void:
	create(g)
	var l: Array = _of(g, int(g.s["league"]))
	for i: int in 9:
		var t: Dictionary = g.s["teams"][i + 1]
		l[i]["id"] = t["id"]
		l[i]["name"] = t["name"]
		l[i]["coins"] = g.money(200)
		if int(t["id"]) == int(g.s.get("rival", {}).get("team", 0)):
			l[i]["owner"] = g.s["rival"]["owner"]
