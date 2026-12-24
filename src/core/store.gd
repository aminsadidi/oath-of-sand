class_name Store
extends RefCounted
## Everything that costs real money, in one place. The shop of the platform (Myket) is not connected yet:
## while LIVE is false a purchase takes no money and the screen says so. Set LIVE only together with the real payment.

const LIVE: bool = false
const PRODUCTS: Dictionary = {
	"road": {"name": "راه طلایی", "toman": 99000, "text": "جایزه‌ی دوم همه‌ی ۲۰ پله‌ی این ماه، پله‌های گذشته هم حساب است."},
	"coach_10": {"name": "۱۰ تحلیل مربی", "toman": 29000, "text": "هر طومار یک نبرد را باز می‌کند. تاریخ مصرف ندارد."},
	"coach_40": {"name": "۴۰ تحلیل مربی", "toman": 79000, "text": "برای کسی که هر نبرد را مرور می‌کند."},
	"vial_10": {"name": "۱۰ شیشه‌ی نیرو", "toman": 35000, "text": "هر شیشه %d انرژی به یک نفر، روزی یک بار." % Road.DRINK},
}


static func can(g: Game, id: String) -> bool:
	return PRODUCTS.has(id) and not (id == "road" and bool(g.s["road"]["gold"]))


## Hands over a product that was paid for.
static func deliver(g: Game, id: String) -> bool:
	if not can(g, id):
		return false
	match id:
		"road": g.s["road"]["gold"] = true
		"coach_10": Road.give(g, "scroll", 10)
		"coach_40": Road.give(g, "scroll", 40)
		"vial_10": Road.give(g, "vial", 10)
	return true
