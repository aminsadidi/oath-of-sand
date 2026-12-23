class_name Fate
extends RefCounted
## What a day brings besides the fight itself: the sky over the arena, three goals, lasting honours and the sworn rival.
## Everything is drawn from the date, never from the game's own dice, so it can be told a day ahead.

const SKY: Dictionary = {
	"clear": ["هوای صاف", "همه چیز عادی است.", 46],
	"heat": ["آفتاب سوزان", "نفس‌ها دیر تازه می‌شود. زره سنگین بیشتر خسته می‌کند.", 18],
	"rain": ["باران", "زمین لیز است. کسی که کفش ندارد نمی‌تواند جاخالی بدهد.", 18],
	"dust": ["باد شن", "ضربه‌ها کمتر می‌نشیند. کسی که کلاهخود ندارد درست نمی‌بیند.", 18],
}

const GOALS: Array = [
	["win", "نبرد امروز را ببر", 1, 40], ["downs", "دو حریف را زمین بزن", 2, 35], ["clean", "نبرد را بدون زمین‌خوردن تمام کن", 1, 45],
	["bout", "یک نبرد تمرینی برو", 1, 30], ["buy", "یک وسیله از فروشنده بخر", 1, 20], ["wear", "یک وسیله تن کسی کن", 1, 15],
	["sell", "یک وسیله‌ی اضافه بفروش", 1, 20], ["cheer", "ده بار مردم را به تشویق بیاور", 10, 25], ["bonus", "به کسی پاداش بده", 1, 25], ["crits", "سه ضربه‌ی مرگبار بزن", 3, 35],
]

## id, name, what is counted, steps, gems for each step
const HONOURS: Array = [
	["wins", "فاتح", "نبرد برده", [1, 10, 40, 120], [3, 6, 12, 25]],
	["downs", "شکارچی مردان", "حریف زمین‌خورده", [10, 50, 200], [4, 8, 16]],
	["crits", "دست سنگین", "ضربه‌ی مرگبار", [20, 100, 400], [4, 8, 16]],
	["beasts", "رام‌کننده‌ی درندگان", "درنده‌ی کشته‌شده", [1, 10, 40], [5, 10, 20]],
	["cups", "صاحب جام", "جام", [1, 3, 8], [10, 20, 40]],
	["titles", "قهرمان لیگ", "قهرمانی لیگ", [1, 3, 6], [10, 20, 40]],
	["fame", "نامی بر دیوارها", "بیشترین شهرت", [50, 200, 600], [5, 10, 25]],
	["freed", "آزادی‌بخش", "گلادیاتور آزادشده", [1, 4, 10], [6, 12, 25]],
	["rival", "زبان رقیب بسته شد", "برد در برابر رقیب", [1, 5, 15], [5, 10, 20]],
	["league", "به سوی کولوسئوم", "لیگ بالارفته", [1, 2, 3, 4], [10, 15, 25, 50]],
	["days", "صاحب مدرسه", "روز سرپا ماندن", [7, 30, 100], [4, 8, 20]],
	["goals", "وظیفه‌شناس", "هدف روزانه", [5, 30, 100], [4, 8, 20]],
]

const OWNERS: Array = ["دروسوس", "کوئینتوس", "فاوستوس", "لنتولوس", "سرتوریوس", "مارکلوس"]
const TAUNT: Array = [
	"فردا نوبت من است. به بچه‌هایت بگو خوب بخوابند؛ شاید آخرین شبشان باشد.",
	"شنیده‌ام هنوز با چوب می‌جنگید. فردا یادتان می‌دهم آهن چه مزه‌ای دارد.",
	"تماشاگرها فردا برای من می‌آیند. تو فقط بخشی از نمایشی.",
	"صندلی کنارم را خالی گذاشته‌ام تا گریه‌ات را از نزدیک ببینم.",
	"یک گور تازه دیدم. اسم رویش نبود. گفتم شاید به کارت بیاید.",
]
const SORE: Array = [
	"داور کور بود! این تمام نشده.", "شانس آوردی. شانس هر روز نمی‌آید.", "بخند. دفعه‌ی بعد من می‌خندم.", "امشب شرابم تلخ است. تقاصش را پس می‌دهی.",
]
const GLOAT: Array = [
	"همین؟ من برای همین از خواب بیدار شدم؟", "کمک خواستی خبرم کن؛ یک جاروکش لازم دارم.", "مردم اسم مرا صدا می‌زدند. اسم تو چه بود راستی؟", "برایت خرما فرستادم. برای سوگواری خوب است.",
]


static func _dice(g: Game, day: int, salt: int) -> Pcg32:
	return Pcg32.new(int(g.s.get("seed", 7)) * 131 + day * 7919 + salt)


# ------------------------------------------------------------------ sky

static func sky(g: Game, ahead: int = 0) -> String:
	var d: int = int(g.s["day"]) + ahead
	if d <= 2:                       # the first days are kind
		return "clear"
	return SKY.keys()[Items.weighted(_dice(g, d, 11), SKY.values().map(func(x: Array) -> int: return x[2]))]


# ------------------------------------------------------------------ counters

## Something worth counting happened: for today's goals and for the honours.
static func mark(g: Game, what: String, n: int = 1) -> void:
	for k: String in ["did", "stat"]:
		if not g.s.has(k):
			g.s[k] = {}
		g.s[k][what] = int(g.s[k].get(what, 0)) + n


static func goals(g: Game) -> Array:
	var l: Array = GOALS.duplicate()
	_dice(g, int(g.s["day"]), 29).shuffle(l)
	if int(g.s["day"]) <= 2:
		l = GOALS.filter(func(x: Array) -> bool: return x[0] in ["win", "buy", "wear"])
	return l.slice(0, 3).map(func(x: Array) -> Dictionary:
		return {"id": x[0], "text": x[1], "need": x[2], "have": mini(int(g.s.get("did", {}).get(x[0], 0)), x[2]), "coins": g.money(x[3]), "got": x[0] in g.s.get("paid", [])})


static func claim_goal(g: Game, id: String) -> Dictionary:
	for x: Dictionary in goals(g):
		if x["id"] == id and int(x["have"]) >= int(x["need"]) and not x["got"]:
			if not g.s.has("paid"):
				g.s["paid"] = []
			g.s["paid"].append(id)
			g.s["coins"] = int(g.s["coins"]) + int(x["coins"])
			mark(g, "goals")
			var gems: int = 3 if g.s["paid"].size() == 3 else 0
			g.s["gems"] = int(g.s["gems"]) + gems
			return {"coins": x["coins"], "gems": gems}
	return {}


static func count(g: Game, id: String) -> int:
	match id:
		"titles", "cups": return int(g.s.get(id, 0))
		"fame": return maxi(int(g.s["fame"]), int(g.s.get("top_fame", 0)))
		"league": return 5 - mini(int(g.s["league"]), int(g.s.get("best_league", 5)))
		"days": return int(g.s["day"]) - 1
	return int(g.s.get("stat", {}).get(id, 0))


static func honours(g: Game) -> Array:
	return HONOURS.map(func(x: Array) -> Dictionary:
		var step: int = int(g.s.get("ach", {}).get(x[0], 0))
		var full: bool = step >= x[3].size()
		return {"id": x[0], "name": x[1], "text": x[2], "step": step, "steps": x[3].size(), "full": full, "need": x[3][mini(step, x[3].size() - 1)], "have": count(g, x[0]), "gems": x[4][mini(step, x[4].size() - 1)]})


static func claim_honour(g: Game, id: String) -> int:
	for x: Dictionary in honours(g):
		if x["id"] == id and not x["full"] and int(x["have"]) >= int(x["need"]):
			if not g.s.has("ach"):
				g.s["ach"] = {}
			g.s["ach"][id] = int(x["step"]) + 1
			g.s["gems"] = int(g.s["gems"]) + int(x["gems"])
			return x["gems"]
	return 0


## How many rewards lie waiting.
static func waiting(g: Game) -> int:
	return goals(g).filter(func(x: Dictionary) -> bool: return int(x["have"]) >= int(x["need"]) and not x["got"]).size() + honours(g).filter(func(x: Dictionary) -> bool: return not x["full"] and int(x["have"]) >= int(x["need"])).size()


## After one of our own fights.
static func fought(g: Game, b: Battle, me: int, official: bool) -> void:
	var won: bool = b.winner == me
	var downs: int = b.units.filter(func(u: Battle.Unit) -> bool: return u.side != me and u.out != "").size()
	mark(g, "downs", downs)
	mark(g, "beasts", b.units.filter(func(u: Battle.Unit) -> bool: return u.side != me and u.out == "down" and u.g.has("beast")).size())
	mark(g, "crits", b.crits[me])
	if official and won:
		mark(g, "wins")
		mark(g, "win")
		if b.units.all(func(u: Battle.Unit) -> bool: return u.side != me or u.out == ""):
			mark(g, "clean")


# ------------------------------------------------------------------ the sworn rival

## The owner of one other school. He follows us from league to league, writes letters and must be shut up in the arena.
static func rival(g: Game) -> Dictionary:
	return g.s.get("rival", {})


static func is_rival(g: Game, idx: int) -> bool:
	return not rival(g).is_empty() and idx < 10 and int(g.s["teams"][idx]["id"]) == int(rival(g)["team"])


## Called with every new fixture list. In the first season he is met in the middle of it.
static func keep_rival(g: Game) -> void:
	var t: Array = g.s["teams"]
	if rival(g).is_empty():
		var i: int = 5
		g.s["rival"] = {"team": t[i]["id"], "name": t[i]["name"], "owner": OWNERS[_dice(g, 1, 5).range_int(0, OWNERS.size() - 1)], "face": "roman_cunning", "won": 0, "lost": 0}
		return
	var r: Dictionary = rival(g)
	if t.any(func(x: Dictionary) -> bool: return int(x["id"]) == int(r["team"])):
		return
	for x: Dictionary in t:                       # his school bought its way into our league
		if x["name"] == r["name"]:
			r["team"] = x["id"]
			return
	t[9]["id"] = r["team"]
	t[9]["name"] = r["name"]
	g.news("%s هم به لیگ ما آمد. می‌گوید بدون تو حوصله‌اش سر می‌رود." % r["owner"])


## A letter from him this morning, or nothing.
static func letter(g: Game) -> Dictionary:
	var r: Dictionary = rival(g)
	if r.is_empty():
		return {}
	var d: Pcg32 = _dice(g, int(g.s["day"]), 43)
	var last: String = r.get("last", "")
	if last != "" and int(r.get("day", 0)) == int(g.s["day"]) - 1:
		return {"text": Items.pick(d, SORE if last == "won" else GLOAT), "mood": last}
	if int(g.s["sday"]) < Game.DAYS:
		var next: int = int(g.s["sday"]) + 1
		if not g.is_cup(next) and g.s["fixtures"][g.round_of(next)].any(func(p: Array) -> bool: return 0 in p and is_rival(g, p[1 - p.find(0)])):
			return {"text": Items.pick(d, TAUNT), "mood": "taunt"}
	return {}


## Returns the extra coins for beating him.
static func rival_result(g: Game, won: bool) -> int:
	var r: Dictionary = rival(g)
	r["won" if won else "lost"] = int(r["won" if won else "lost"]) + 1
	r["last"] = "won" if won else "lost"
	r["day"] = int(g.s["day"])
	if not won:
		return 0
	mark(g, "rival")
	g.s["fame"] = int(g.s["fame"]) + 6
	return g.money(60)
