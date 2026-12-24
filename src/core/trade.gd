class_name Trade
extends RefCounted
## The gladiator market: offers that stay for some days, schools that buy from it, and a price range learned from real deals.

const FEE: int = 10                ## percent the market keeps from every sale
const OFFERS: int = 6
const GEM_MOST: int = 3              ## so many of them at most want diamonds; the rest always sells for coins
const GEM_PCT: Array[int] = [0, 0, 20, 60, 75]   ## chance by talent that a man is sold for diamonds
const KEEP: int = 60               ## remembered deals


## Highest base strength a school of this level may buy in this league.
static func cap(g: Game, lv: int = 0) -> int:
	return Bots.mid(g, int(g.s["league"])) + 1 + (lv if lv > 0 else Renown.level(g)) / 2


## School level needed for him: 0 = allowed now, 99 = only in a higher league.
static func need(g: Game, x: Dictionary) -> int:
	var o: int = Glad.overall(x)
	if o <= cap(g):
		return 0
	for lv: int in range(Renown.level(g) + 1, Renown.SCHOOL.size() + 1):
		if o <= cap(g, lv):
			return lv
	return 99


## Every man has one price: this many diamonds, or 0 when he is sold for coins.
static func gems(g: Game, o: Dictionary) -> int:
	return Exchange.direct(g, int(o["price"]), true) if o.get("dear", false) else 0


## Is there enough of the right money for him?
static func afford(g: Game, o: Dictionary) -> bool:
	return gems(g, o) <= int(g.s["gems"]) if gems(g, o) > 0 else int(o["price"]) <= int(g.s["coins"])


static func note(g: Game, x: Dictionary, price: int) -> void:
	var l: Array = g.s.get("deals", [])
	l.push_front({"o": Glad.overall(x), "r": price * 100 / Glad.value(x), "d": int(g.s["day"])})
	if l.size() > KEEP:
		l.resize(KEEP)
	g.s["deals"] = l


## What people like him went for: {"low", "mid", "high", "n"}. Without enough deals the usual worth counts.
static func guide(g: Game, x: Dictionary) -> Dictionary:
	var v: int = Glad.value(x)
	var o: int = Glad.overall(x)
	var l: Array = g.s.get("deals", []).filter(func(d: Dictionary) -> bool: return absi(int(d["o"]) - o) <= 6)
	if l.size() < 4:
		return {"low": v * 88 / 100, "mid": v, "high": v * 114 / 100, "n": 0}
	var r: Array = l.map(func(d: Dictionary) -> int: return int(d["r"]))
	r.sort()
	var mid: int = clampi(int(r[r.size() / 2]), 75, 140)
	return {"low": v * clampi(int(r[r.size() / 4]), 65, mid - 4) / 100, "mid": v * mid / 100, "high": v * clampi(int(r[r.size() * 3 / 4]), mid + 4, 160) / 100, "n": l.size()}


## Chance for tonight, in percent. Without a school that can pay only passing merchants are left.
static func chance(g: Game, x: Dictionary, price: int) -> int:
	var c: int = clampi(185 - price * 100 / maxi(1, int(guide(g, x)["mid"])), 3, 90)
	return c if not _payers(g, x, price).is_empty() else maxi(2, c / 2)


static func _payers(g: Game, x: Dictionary, price: int) -> Array:
	return g.s["teams"].slice(1).filter(func(t: Dictionary) -> bool:
		var b: Dictionary = Bots.find(g, int(t["id"]))
		return not b.is_empty() and int(b["coins"]) >= price and not t["glads"].any(func(o: Dictionary) -> bool: return o["face"] == x["face"]))


## He joins the school in place of its weakest. The one who leaves is gone from the league.
static func _join(g: Game, t: Dictionary, x: Dictionary) -> void:
	x.erase("sale")
	x["camp"] = 0
	x["train"] = "rest"
	g._arm(x)
	t["glads"].sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Glad.power(a) > Glad.power(b))
	if Grudge.is_foe(g, t["glads"].back()):
		t["glads"].push_front(t["glads"].pop_back())
	t["glads"].pop_back()
	t["glads"].append(x)


static func sales(g: Game) -> void:
	for x: Dictionary in g.s["glads"].duplicate():
		var price: int = int(x.get("sale", 0))
		if price <= 0 or g.s["glads"].size() <= 3:
			continue
		var who: Array = _payers(g, x, price)
		if not g.pct(chance(g, x, price)):
			g.log_day("coin", "کسی برای %s پیشنهاد نداد." % x["name"])
			continue
		var net: int = price * (100 - FEE) / 100
		note(g, x, price)
		g._remove(x, "sold")
		Books.note(g, "other")
		g.s["coins"] = int(g.s["coins"]) + net
		Books.note(g, "sale")
		if who.is_empty():
			x.erase("sale")
			g.log_day("coin", "بازرگانی از شهر دیگر %s را خرید: %d سکه (بعد از %d٪ کارمزد)." % [x["name"], net, FEE])
			g.news("%s با یک بازرگان از شهر رفت." % Glad.full_name(x))
			continue
		var t: Dictionary = Items.pick(g.rng, who)
		x["former"] = Game.ME
		_join(g, t, x)
		var b: Dictionary = Bots.find(g, int(t["id"]))
		b["coins"] = int(b["coins"]) - price
		Bots.note(g, b, "%s را از «%s» خرید." % [x["name"], g.s["school"]])
		g.log_day("coin", "%s به «%s» فروخته شد: %d سکه (بعد از %d٪ کارمزد)." % [x["name"], t["name"], net, FEE])
		g.news("%s حالا برای «%s» می‌جنگد." % [Glad.full_name(x), t["name"]])


## Other schools look through the same offers as the player, and are sometimes faster.
static func night(g: Game) -> void:
	for o: Dictionary in g.s["market"].duplicate():
		if int(o.get("since", 0)) >= int(g.s["day"]) or not g.pct(22):
			continue
		var x: Dictionary = o["g"]
		var who: Array = _payers(g, x, int(o["price"])).filter(func(t: Dictionary) -> bool:
			return t["glads"].any(func(y: Dictionary) -> bool: return Glad.overall(y) < Glad.overall(x)) and Glad.overall(x) <= Bots.mid(g, int(g.s["league"])) + 8)
		if who.is_empty():
			continue
		var t: Dictionary = Items.pick(g.rng, who)
		var b: Dictionary = Bots.find(g, int(t["id"]))
		b["coins"] = int(b["coins"]) - int(o["price"])
		note(g, x, int(o["price"]))
		g.s["market"].erase(o)
		_join(g, t, x)
		Bots.note(g, b, "%s را از بازار خرید." % x["name"])
		g.news("«%s» %s را از بازار خرید: %d سکه." % [t["name"], x["name"], o["price"]])


## Old offers go after some days, new ones come. One of them is a man to dream of.
static func stock(g: Game) -> void:
	if int(g.s.get("market_lg", 0)) != int(g.s["league"]):
		g.s["market"] = []
		g.s["market_lg"] = int(g.s["league"])
	g.s["market"] = g.s["market"].filter(func(o: Dictionary) -> bool: return int(o.get("until", 0)) > int(g.s["day"]))
	while g.s["market"].size() < OFFERS:
		var x: Dictionary = Glad.make(g.rng, g._id(), g.tier(), 0, g.half())
		if not g.s["market"].any(func(o: Dictionary) -> bool: return need(g, o["g"]) > 0) and g.pct(50):
			for st: String in Glad.STATS:
				x[st] = mini(99, int(x[st]) + 6)
			x["talent"] = maxi(4, int(x["talent"]))
		g._own_face(x, g.s["glads"] + g.s["market"].map(func(o: Dictionary) -> Dictionary: return o["g"]))
		g._own_name(x)
		var from: Dictionary = Items.pick(g.rng, g.s["teams"].slice(1))
		x["former"] = from["id"]
		var gd: Dictionary = guide(g, x)
		var dear: bool = g.s["market"].filter(func(o: Dictionary) -> bool: return o.get("dear", false)).size() < GEM_MOST and g.pct(GEM_PCT[clampi(int(x["talent"]) - 1, 0, 4)])
		g.s["market"].append({"dear": dear, "g": x, "price": g.rng.range_int(int(gd["low"]) * 95 / 100, int(gd["high"]) * 106 / 100), "from": from["name"], "scouted": false, "since": int(g.s["day"]), "until": int(g.s["day"]) + g.rng.range_int(2, 4)})
