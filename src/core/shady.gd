class_name Shady
extends RefCounted
## The black market: one unknown day of the season. Rare gear of the own league for less than half, and more than half of it is false.

const FAKE: int = 55                  ## percent of the goods that are false
const PRICE: int = 45                 ## percent of the honest price
const EYE: int = 70                   ## percent that the smith's opinion is right
const LIMIT: int = 2                  ## nobody sells more than this to one buyer
const WARES: int = 4


## Drawn for every season anew; never on the first days of a new school.
static func day_of(g: Game) -> int:
	return Fate._dice(g, int(g.s["season"]) * 1000, 67).range_int(6 if int(g.s["season"]) == 1 else 2, Game.DAYS - 1)


static func now(g: Game) -> Dictionary:
	var x: Dictionary = g.s.get("shady", {})
	return x if not x.is_empty() and int(x["day"]) == int(g.s["day"]) else {}


static func morning(g: Game) -> void:
	g.s["shady"] = {}
	if int(g.s["sday"]) != day_of(g):
		return
	var d: Pcg32 = Fate._dice(g, int(g.s["day"]), 71)
	var l: Array = []
	for i: int in WARES:
		var it: Dictionary = Items.make(d, g._id(), g.tier(), Items.pick(d, Game.WEAPONS if i < 2 else Game.WEAR), 2 if i == 0 else 1, g.half())
		var fake: bool = d.range_int(1, 100) <= FAKE
		if fake:
			it["fake"] = true
		l.append({"it": it, "price": maxi(1, Items.price(it) * PRICE / 100), "asked": false, "word": fake == (d.range_int(1, 100) <= EYE), "sold": false})
	g.s["shady"] = {"day": g.s["day"], "l": l, "n": 0}
	g.news("می‌گویند امشب پشت انبار غله، مردی بی‌نام جنس کمیاب می‌فروشد. فقط همین یک شب.")


static func ask_cost(g: Game) -> int:
	return g.money(15)


## The smith looks at it. "word" is his opinion: true = he takes it for false. He is wrong three times in ten.
static func ask(g: Game, i: int) -> String:
	if not g.pay(ask_cost(g), "buy"):
		return "سکه کافی نیست."
	now(g)["l"][i]["asked"] = true
	return ""


static func buy(g: Game, i: int) -> String:
	var m: Dictionary = now(g)
	if m.is_empty() or m["l"][i]["sold"]:
		return "دیگر این‌جا نیست."
	if int(m["n"]) >= LIMIT:
		return "«بس است. زیاد بخری، نگهبان‌ها بو می‌برند.»"
	if not g.pay(int(m["l"][i]["price"]), "buy"):
		return "سکه کافی نیست."
	m["l"][i]["sold"] = true
	m["n"] = int(m["n"]) + 1
	m["l"][i]["it"]["hot"] = true
	g.s["items"].append(m["l"][i]["it"])
	return ""


## The first fight shows what it is made of. Returns the bad news, or "".
static func reveal(it: Dictionary, who: String) -> String:
	if not it.has("fake"):
		return ""
	it.erase("fake")
	var was: String = Items.name(it)
	it["rar"] = 0
	it["perks"] = []
	it["pow"] = int(it["pow"]) * 40 / 100
	it["dur"] = 30
	return "%s در دست %s تقلبی بود! آب‌طلایش ریخت و زیرش آهن‌پاره بود." % [was, who]
