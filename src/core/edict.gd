class_name Edict
extends RefCounted
## Now and then Rome changes the rules for one season. Nobody knows when; never in the first two.

const CHANCE: int = 45
const ALL: Dictionary = {
	"hunt": {"name": "فصل شکار", "icon": "target", "text": "کشتی‌ها پر از حیوان‌اند. نبرد تمرینی نصف خرج دارد و ۶۰٪ بیشتر جایزه می‌دهد."},
	"emperor": {"name": "بازی‌های امپراتور", "icon": "trophy", "text": "امپراتور خودش جام را تماشا می‌کند: جایزه‌ی جام دو برابر، جایزه‌ی نبردهای لیگ ۱۵٪ کمتر."},
	"wood": {"name": "فصل شمشیر چوبی", "icon": "mercy", "text": "مردم از خون خسته‌اند: در نبردهای لیگ و جام کسی نمی‌میرد، ولی جایزه‌ی نبردها ۲۵٪ کمتر است."},
	"blood": {"name": "فصل خون", "icon": "skull", "text": "مردم خون می‌خواهند: جایزه‌ی نبردها ۳۵٪ بیشتر، ولی خطر مرگ زمین‌خورده‌ها یک و نیم برابر."},
	"iron": {"name": "قحطی آهن", "icon": "anvil", "text": "آهن به لژیون‌ها می‌رود: تعمیر دو برابر خرج دارد، ولی وسایلت را ۵۰٪ گران‌تر می‌خرند."},
}


static func icon(id: String) -> String:
	return ALL[id]["icon"]


static func now(g: Game) -> String:
	return str(g.s.get("edict", ""))


static func is_on(g: Game, id: String) -> bool:
	return now(g) == id


## Called once at the start of a season.
static func draw(g: Game) -> void:
	var was: String = str(g.s.get("edict_last", ""))
	g.s["edict"] = ""
	if int(g.s["season"]) < 3:
		return
	var r: Pcg32 = Fate._dice(g, int(g.s["season"]), 83)
	if r.range_int(1, 100) > CHANCE:
		return
	var l: Array = ALL.keys().filter(func(k: String) -> bool: return k != was)
	g.s["edict"] = Items.pick(r, l)
	g.s["edict_last"] = g.s["edict"]
	g.news("فرمان تازه‌ی رم: %s. %s" % [ALL[g.s["edict"]]["name"], ALL[g.s["edict"]]["text"]])


## Prize money of official fights in percent.
static func prize(g: Game) -> int:
	return int({"emperor": 100 if g.is_cup() else 85, "wood": 75, "blood": 135}.get(now(g), 100))


static func risk(g: Game, c: int) -> int:
	return 0 if is_on(g, "wood") else mini(60, c * 3 / 2) if is_on(g, "blood") else c
