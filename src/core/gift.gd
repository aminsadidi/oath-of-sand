class_name Gift
extends RefCounted
## Abilities. Nobody chooses them: they come by luck, good or bad, stay for ever, and fill a number of places
## that every gladiator is born with. x["abil"] = fighting tricks, x["gifts"] = what is in his body and head.

const RANKS: Array[String] = ["نقص", "ساده", "کمیاب", "حماسی", "افسانه‌ای"]
const WORTH: Array[int] = [-10, 6, 14, 30, 60]          ## percent on his price
const PLACE: int = 4                                     ## percent for a place that is still empty
const LUCK: int = 55                                     ## chance of one with every new level
const TRICKS: int = 3
## Weights of flaw, plain, rare, epic, legendary by talent 1..5.
const ODDS: Array = [[34, 48, 15, 3, 0], [30, 44, 20, 5, 1], [26, 38, 25, 9, 2], [22, 31, 28, 15, 4], [18, 24, 29, 20, 9]]
const TRICK_RANK: Dictionary = {
	"play_dead": 1, "roar": 1, "charge": 1, "deep_cut": 1, "net_trap": 2, "shield_wall": 2, "riposte": 2, "war_cry": 2,
	"second_wind": 2, "last_breath": 3, "disarm": 3, "whirl": 3,
}
## id: [name, what it does, rank, numbers, only for this class]
const ALL: Dictionary = {
	"hard_skin": ["پوست کلفت", "زره +۱۲", 1, {"armor": 12}],
	"quick_feet": ["پای سبک", "جاخالی +۳٪", 1, {"dodge": 3}],
	"lungs": ["شش قوی", "نفس +۱۸", 1, {"stamina": 18}],
	"neck": ["گردن کلفت", "جان +۴٪", 1, {"hp": 4}],
	"sharp_eye": ["چشم تیز", "ضربه‌ی سنگین +۳٪", 1, {"crit": 3}],
	"steady": ["دست مطمئن", "حریف ۵٪ کمتر جاخالی می‌دهد", 1, {"precise": 5}],
	"wrist": ["مچ فرز", "سرعت ضربه +۵", 1, {"speed": 5}],
	"heavy": ["دست سنگین", "ضربه +۴٪", 1, {"dmg": 4}],
	"wall": ["سپر زنده", "دفاع +۶٪", 2, {"block": 6}],
	"ram": ["کوبه", "۶٪ شانس گیج کردن حریف", 2, {"stun": 6}],
	"stride": ["گام سنگین", "ضربه +۷٪", 2, {"dmg": 7}],
	"root": ["ریشه در شن", "جان +۸٪", 2, {"hp": 8}],
	"spike": ["نوک فولادی", "۱۵٪ از زره حریف رد می‌شود", 2, {"pierce": 15}],
	"sickle": ["داس تیز", "زخم‌ها ۱۲٪ بیشتر خون می‌ریزند", 2, {"bleed": 12}],
	"wave": ["پای موج", "جاخالی +۶٪", 2, {"dodge": 6}],
	"reach": ["دست بلند", "از دورتر می‌زند", 2, {"reach": 3}],
	"pupil": ["شاگرد زرنگ", "از هر تمرین ۱۵٪ بیشتر یاد می‌گیرد", 2, {"learn": 15}],
	"darling": ["عزیز سکوها", "محبوبیتش ۴۰٪ تندتر رشد می‌کند", 2, {"pop": 40}],
	"rage": ["خشم کهنه", "ضربه +۸٪، ضربه‌ی سنگین +۵٪", 3, {"dmg": 8, "crit": 5}],
	"castle": ["قلعه", "زره +۳۵، دفاع +۴٪", 3, {"armor": 35, "block": 4}],
	"dance": ["رقص مرگ", "جاخالی +۶٪، ضربه‌ی سنگین +۵٪", 3, {"dodge": 6, "crit": 5}],
	"butcher": ["قصاب", "ضربه +۶٪، خون‌ریزی +۱۴٪", 3, {"dmg": 6, "bleed": 14}],
	"hunter": ["شکارچی", "ضربه +۶٪، سرعت ضربه +۸", 3, {"dmg": 6, "speed": 8}],
	"shadow": ["سایه", "جاخالی +۱۰٪", 3, {"dodge": 10}],
	"ox": ["نفس گاو", "جان +۱۰٪، نفس +۲۵", 3, {"hp": 10, "stamina": 25}],
	"k_murmillo": ["کوبه‌ی مورمیلو", "۸٪ شانس گیج کردن، دفاع +۵٪", 3, {"stun": 8, "block": 5}, "murmillo"],
	"k_thraex": ["تیغ تراکس", "ضربه‌ی سنگین +۷٪، سرعت ضربه +۸", 3, {"crit": 7, "speed": 8}, "thraex"],
	"k_hoplomachus": ["نیزه‌ی خورشید", "ضربه +۸٪، از دورتر می‌زند", 3, {"dmg": 8, "reach": 3}, "hoplomachus"],
	"k_secutor": ["تعقیب", "تور به او نمی‌گیرد، ضربه +۶٪، سرعت +۶", 3, {"antinet": 1, "dmg": 6, "speed": 6}, "secutor"],
	"k_retiarius": ["خشم نپتون", "ضربه +۸٪، ۵٪ شانس گیج کردن", 3, {"dmg": 8, "stun": 5}, "retiarius"],
	"mars": ["دست مارس", "ضربه +۱۴٪، ضربه‌ی سنگین +۸٪", 4, {"dmg": 14, "crit": 8}],
	"hercules": ["خون هرکول", "جان +۱۸٪، زره +۲۵", 4, {"hp": 18, "armor": 25}],
	"mercury": ["پای مرکوری", "جاخالی +۱۰٪، سرعت ضربه +۱۲", 4, {"dodge": 10, "speed": 12}],
	"medusa": ["نگاه مدوسا", "۱۰٪ شانس گیج کردن، حریف ۱۰٪ کمتر جاخالی می‌دهد", 4, {"stun": 10, "precise": 10}],
	"immortal": ["نامیرا", "جان +۱۰٪، دفاع +۵٪، سخت‌تر می‌میرد", 4, {"hp": 10, "block": 5, "survive": 25}],
	"wound": ["زخم کهنه", "جان −۷٪", 0, {"hp": -7}],
	"slow": ["دست کند", "سرعت ضربه −۷", 0, {"speed": -7}],
	"breath": ["تنگی نفس", "نفس −۲۲", 0, {"stamina": -22}],
	"knee": ["زانوی خشک", "جاخالی −۴٪", 0, {"dodge": -4}],
	"grip": ["مشت لرزان", "ضربه −۶٪", 0, {"dmg": -6}],
	"blind": ["چشم تار", "ضربه‌ی سنگین −۴٪، بیشتر خطا می‌زند", 0, {"crit": -4, "precise": -4}],
	"guard": ["گارد باز", "دفاع −۵٪", 0, {"block": -5}],
	"lazy": ["تنبل", "از هر تمرین ۲۰٪ کمتر یاد می‌گیرد", 0, {"learn": -20}],
	"unlucky": ["بدقدم", "محبوبیتش ۳۰٪ کندتر رشد می‌کند", 0, {"pop": -30}],
	"glass": ["استخوان شکننده", "زره −۲۰", 0, {"armor": -20}],
}


## Places he was born with, 2..7: more talent, more places.
static func places(x: Dictionary) -> int:
	if x.has("beast"):
		return 0
	if not x.has("places"):                    # from an older save
		x["places"] = maxi(used(x), int(x["talent"]) + 1 + int(int(x["id"]) % 4 == 0))
	return x["places"]


static func gifts(x: Dictionary) -> Array:
	if x.has("path"):                          # older saves: what he had chosen becomes gifts of the same worth
		var l: Array = x.get("gifts", [])
		var of: Array = ALL.keys().filter(func(id: String) -> bool: return ALL[id][2] == 2 and not (id in l))
		for i: int in x["path"].size():
			l.append(of[(int(x["id"]) + i * 3 + int(x["path"][i])) % of.size()])
			of.erase(l.back())
		x["gifts"] = l
		x.erase("path")
	return x.get("gifts", [])


static func used(x: Dictionary) -> int:
	return x["abil"].size() + gifts(x).size()


static func room(x: Dictionary) -> int:
	return maxi(0, places(x) - used(x))


static func rank(id: String) -> int:
	return ALL[id][2] if ALL.has(id) else TRICK_RANK.get(id, 1)


static func name(id: String) -> String:
	return ALL[id][0] if ALL.has(id) else DB.c()["abilities"][id]["name"]


static func text(id: String) -> String:
	return ALL[id][1] if ALL.has(id) else DB.c()["abilities"][id]["desc"]


## Everything he has, the best first.
static func list(x: Dictionary) -> Array:
	var l: Array = x["abil"] + gifts(x)
	l.sort_custom(func(a: String, b: String) -> bool: return rank(a) > rank(b) if rank(a) != rank(b) else a < b)
	return l


static func sum(x: Dictionary, key: String) -> int:
	var n: int = 0
	for id: String in gifts(x):
		n += int(ALL[id][3].get(key, 0))
	return n


## One more by luck. Returns its id, "" when there is no place.
static func give(rng: Pcg32, x: Dictionary, least: int = 0) -> String:
	if room(x) <= 0:
		return ""
	var odds: Array = ODDS[clampi(int(x["talent"]), 1, 5) - 1].duplicate()
	for i: int in least:
		odds[i] = 0
	var r: int = Items.weighted(rng, odds)
	var pool: Array = []
	while pool.is_empty() and r <= 4:
		for id: String in ALL:
			if ALL[id][2] == r and not (id in gifts(x)) and (ALL[id].size() < 5 or ALL[id][4] == x["cls"]):
				pool.append(id)
		if x["abil"].size() < TRICKS:
			for id: String in TRICK_RANK:
				if TRICK_RANK[id] == r and not (id in x["abil"]) and (id != "net_trap" or x["cls"] == "retiarius"):
					pool.append(id)
		r += 1
	if pool.is_empty():
		return ""
	var got: String = Items.pick(rng, pool)
	if ALL.has(got):
		x["gifts"] = gifts(x) + [got]
	else:
		x["abil"].append(got)
	return got


## A new gladiator: places by talent and luck, the first abilities by the league he comes from.
static func birth(rng: Pcg32, x: Dictionary, tier: int) -> void:
	x["gifts"] = []
	x["places"] = int(x["talent"]) + 1 + int(rng.range_int(1, 100) <= 25)
	var n: int = 1 + int(int(x["talent"]) == 5) + int(int(x["talent"]) >= 4 and rng.range_int(1, 100) <= 50)
	for i: int in tier - 1:
		n += int(rng.range_int(1, 100) <= 45)
	for i: int in n:
		give(rng, x)
	x["grown"] = Renown.of(x)


## Every new level of fame may bring one. Returns what came.
static func grow(rng: Pcg32, x: Dictionary) -> Array:
	var out: Array = []
	if x.has("beast"):
		return out
	if not x.has("grown"):
		x["grown"] = Renown.of(x)
	while int(x["grown"]) < Renown.of(x):
		x["grown"] = int(x["grown"]) + 1
		if rng.range_int(1, 100) <= LUCK:
			var id: String = give(rng, x)
			if id != "":
				out.append(id)
	return out


## Percent of his plain price: every ability and every empty place counts.
static func factor(x: Dictionary) -> int:
	var n: int = 100 + room(x) * PLACE
	for id: String in list(x):
		n += WORTH[rank(id)]
	return clampi(n, 45, 420)
