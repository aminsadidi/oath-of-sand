class_name Store
extends RefCounted
## Everything that costs real money, in one place. Paid through Myket (src/ui/pay.gd). Without KEY this is a test version:
## a purchase takes no money and the screen says so.
## Diamonds buy time and luck; coins buy what stands on the stall of the own league today, nothing better.

const KEY: String = ""               ## the public payment key of the game from Myket's panel for developers; no secret
const PACKAGE: String = "ir.oathofsand.game"
const TOMAN_PER_GEM: int = 480       ## for something paid that cannot be handed over any more
const CARD_DAYS: int = 30
const CARD_GEMS: int = 7
const START_DAYS: int = 10           ## how long the parcel for new schools is offered
const PRODUCTS: Dictionary = {
	"road": {"name": "راه طلایی", "toman": 99000, "text": "جایزه‌ی دوم همه‌ی ۲۰ پله‌ی این ماه، پله‌های گذشته هم حساب است."},
	"coach_10": {"name": "۱۰ تحلیل مربی", "toman": 29000, "text": "هر طومار یک نبرد را باز می‌کند. تاریخ مصرف ندارد."},
	"coach_40": {"name": "۴۰ تحلیل مربی", "toman": 79000, "text": "برای کسی که هر نبرد را مرور می‌کند."},
	"vial_10": {"name": "۱۰ شیشه‌ی نیرو", "toman": 35000, "text": "هر شیشه %d انرژی به یک نفر، روزی یک بار." % Road.DRINK},
	"start": {"name": "بسته‌ی مدرسه‌ی نو", "toman": 49000, "gems": 150, "text": "۱۵۰ الماس، ۵ شیشه‌ی نیرو و ۵ تحلیل مربی. فقط یک بار."},
	"card": {"name": "سهم روزانه", "toman": 79000, "gems": 50, "text": "۵۰ الماس همین حالا و %d روز، هر روز %d الماس." % [CARD_DAYS, CARD_GEMS]},
	"coins_1": {"name": "کیسه‌ی سکه", "toman": 29000, "coins": 450},
	"coins_2": {"name": "صندوق سکه", "toman": 79000, "coins": 1350},
	"coins_3": {"name": "گاری سکه", "toman": 169000, "coins": 3150},
	"gems_1": {"name": "مشت الماس", "toman": 29000, "gems": 50},
	"gems_2": {"name": "کیسه‌ی الماس", "toman": 79000, "gems": 150},
	"gems_3": {"name": "صندوق الماس", "toman": 169000, "gems": 350},
	"gems_4": {"name": "خزانه‌ی معبد", "toman": 349000, "gems": 800},
	"gems_5": {"name": "گنج سزار", "toman": 699000, "gems": 1800},
}
const PACKS: Array[String] = ["gems_1", "gems_2", "gems_3", "gems_4", "gems_5"]
const PURSES: Array[String] = ["coins_1", "coins_2", "coins_3"]


static func times(g: Game, id: String) -> int:
	return int(g.s.get("bought", {}).get(id, 0))


static func can(g: Game, id: String) -> bool:
	match id:
		"road": return not bool(g.s["road"]["gold"])
		"start": return times(g, id) == 0 and int(g.s["day"]) <= START_DAYS
	return PRODUCTS.has(id)


## Diamonds a product brings right now: the first of each pack counts double.
static func gems(g: Game, id: String) -> int:
	return int(PRODUCTS[id].get("gems", 0)) * (2 if id in PACKS and times(g, id) == 0 else 1)


## Coins a purse brings, in the money of the league.
static func coins(g: Game, id: String) -> int:
	return g.money(int(PRODUCTS[id].get("coins", 0))) * (2 if id in PURSES and times(g, id) == 0 else 1)


## Days the daily share still runs.
static func card(g: Game) -> int:
	return maxi(0, int(g.s.get("card", 0)) - int(g.s["day"]))


## Hands over a product that was paid for.
static func deliver(g: Game, id: String) -> bool:
	if not can(g, id):
		return false
	g.s["gems"] = int(g.s["gems"]) + gems(g, id)
	Books.note(g, "other")
	g.s["coins"] = int(g.s["coins"]) + coins(g, id)
	Books.note(g, "gift")
	match id:
		"road": Road.gild(g)
		"coach_10": Road.give(g, "scroll", 10)
		"coach_40": Road.give(g, "scroll", 40)
		"vial_10": Road.give(g, "vial", 10)
		"start":
			Road.give(g, "scroll", 5)
			Road.give(g, "vial", 5)
		"card": g.s["card"] = int(g.s["day"]) + card(g) + CARD_DAYS       # a second one is added behind the first
	g.s.get_or_add("bought", {})[id] = times(g, id) + 1
	return true


static func live() -> bool:
	return KEY != ""


## Hands over a purchase of the store once. False: this one was handed over before. The save remembers the last ones,
## because the store repeats a purchase until it hears that the goods arrived.
static func settle(g: Game, id: String, token: String) -> bool:
	var had: Array = g.s.get_or_add("paid", [])
	if token in had:
		return false
	if not deliver(g, id):               # bought twice, or paid on the last day and arrived a day later: the worth in diamonds
		g.s["gems"] = int(g.s["gems"]) + ceili(float(PRODUCTS[id]["toman"]) / TOMAN_PER_GEM)
		Books.note(g, "other")
	had.append(token)
	if had.size() > 60:
		had.pop_front()
	return true


static func morning(g: Game) -> void:
	if int(g.s.get("card", 0)) >= int(g.s["day"]):
		g.s["gems"] = int(g.s["gems"]) + CARD_GEMS
		g.log_day("gem", "سهم روزانه رسید: +%d الماس." % CARD_GEMS)
