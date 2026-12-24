class_name Patron
extends RefCounted
## Now and then a senator bets on us, with a nasty condition. Win and keep it: money and fame. Anything else: he takes money back.

## id: name, what he says, coins, smallest fight it is asked in
const TERMS: Dictionary = {
	"off": ["بدون سپر", "هیچ‌کدام از آدم‌هایت سپر نداشته باشد. پشت تخته قایم‌شدن که تماشا ندارد.", 120, 1],
	"helmet": ["صورت‌های باز", "هیچ‌کس کلاهخود نپوشد. مهمان‌هایم می‌خواهند ترس را در چشمشان ببینند.", 110, 1],
	"body": ["سینه‌ی برهنه", "هیچ‌کس لباس و زره نپوشد. می‌خواهم ببینم چه کسی واقعاً شجاع است.", 140, 1],
	"clean": ["همه سرپا", "ببر، بدون این‌که حتی یکی از آدم‌هایت زمین بخورد یا تسلیم شود.", 130, 2],
	"few": ["یک نفر کمتر", "یک نفر کمتر بفرست. نبرد برابر حوصله‌ام را سر می‌برد.", 280, 3],
	"young": ["تازه‌کار", "{who} را بفرست. می‌خواهم ببینم ضعیف‌ترین آدمت چه می‌کند.", 150, 2],
}
const SLOTS: Array[String] = ["off", "helmet", "body"]
const FINE: int = 80
const CHANCE: int = 24                ## percent a day


static func now(g: Game) -> Dictionary:
	var p: Dictionary = g.s.get("patron", {})
	return p if not p.is_empty() and int(p["day"]) == int(g.s["day"]) else {}


## A net is no shield.
static func _has(x: Dictionary, slot: String) -> bool:
	return x["gear"].has(slot) and x["gear"][slot]["type"] != "net"


static func name(p: Dictionary) -> String:
	return TERMS[p["id"]][0]


static func text(g: Game, p: Dictionary) -> String:
	return str(TERMS[p["id"]][1]).replace("{who}", str(g.glad(int(p["who"])).get("name", "؟")))


## Every morning, from its own dice: no pattern to be learned.
static func morning(g: Game) -> void:
	g.s["patron"] = {}
	var d: Pcg32 = Fate._dice(g, int(g.s["day"]), 61)
	if int(g.s["day"]) < 5 or d.range_int(1, 100) > CHANCE:
		return
	var team: Array = g.sent().map(func(id: int) -> Dictionary: return g.glad(id))
	if team.is_empty():
		return
	var fit: Array = g.s["glads"].filter(func(x: Dictionary) -> bool: return g.can_fight(x))
	fit.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Glad.power(a) < Glad.power(b))
	var l: Array = TERMS.keys().filter(func(id: String) -> bool:
		if g.size_today() < int(TERMS[id][3]):
			return false
		if id in SLOTS:                     # only what hurts is asked for
			return team.any(func(x: Dictionary) -> bool: return _has(x, id))
		if id == "few":
			return team.size() == g.size_today()
		return id != "young" or not (fit[0]["id"] in g.sent()))
	if l.is_empty():
		return
	var id: String = Items.pick(d, l)
	g.s["patron"] = {"day": g.s["day"], "id": id, "on": false, "who": fit[0]["id"], "prize": g.money(int(TERMS[id][2])), "fine": g.money(FINE), "laid": []}


## Empty when the people chosen now keep the condition, else what is wrong.
static func wrong(g: Game, p: Dictionary) -> String:
	var ids: Array = g.sent()
	match p["id"]:
		"few":
			return "" if ids.size() < g.size_today() else "باید یک جا را خالی بگذاری."
		"young":
			return "" if int(p["who"]) in ids else "%s هنوز در ترکیب نیست." % g.glad(int(p["who"])).get("name", "او")
		"clean":
			return ""
	var l: Array = ids.filter(func(id: int) -> bool: return _has(g.glad(id), p["id"])).map(func(id: int) -> String: return g.glad(id)["name"])
	return "" if l.is_empty() else "%s هنوز %s دارد." % ["، ".join(l), DB.c()["slots"][p["id"]]]


## Puts the forbidden things into the store room; after the fight everybody gets his own back.
static func lay_down(g: Game) -> void:
	var p: Dictionary = now(g)
	if p.is_empty() or not (p["id"] in SLOTS):
		return
	for id: int in g.sent():
		var x: Dictionary = g.glad(id)
		if _has(x, p["id"]):
			Kit.unequip(g, x, p["id"])
			p["laid"].append([id, g.s["items"].back()["id"]])


## Called when today's fight is over, before gear wears down. Kept is judged by what they really wore.
static func judge(g: Game, b: Battle, me: int) -> void:
	var p: Dictionary = now(g)
	if p.is_empty() or not p["on"]:
		return
	var mine: Array = b.units.filter(func(u: Battle.Unit) -> bool: return u.side == me)
	var ok: bool = true
	match p["id"]:
		"few": ok = mine.size() < g.size_today()
		"young": ok = mine.any(func(u: Battle.Unit) -> bool: return int(u.g["id"]) == int(p["who"]))
		"clean": ok = mine.all(func(u: Battle.Unit) -> bool: return u.out == "")
		_: ok = not mine.any(func(u: Battle.Unit) -> bool: return _has(u.g, p["id"]))
	p["kept"] = ok


## After the fight or after giving up. Returns the line for the result, "" when there was no bet.
static func settle(g: Game, win: bool) -> String:
	var p: Dictionary = now(g)
	if p.is_empty():
		return ""
	g.s["patron"] = {}
	for q: Array in p["laid"]:
		var x: Dictionary = g.glad(q[0])
		if not x.is_empty() and not x["gear"].has(p["id"]) and g.s["items"].any(func(it: Dictionary) -> bool: return int(it["id"]) == int(q[1])):
			Kit.equip(g, x, q[1])
	if not p["on"]:
		return ""
	if win and p.get("kept", false):
		g.s["coins"] = int(g.s["coins"]) + int(p["prize"])
		g.s["fame"] = int(g.s["fame"]) + 4
		Fate.mark(g, "patron")
		return "شرط سناتور را بردی: +%d سکه و شهرت." % p["prize"]
	var v: int = mini(int(g.s["coins"]), int(p["fine"]))
	g.s["coins"] = int(g.s["coins"]) - v
	g.s["fame"] = maxi(0, int(g.s["fame"]) - 3)
	return ("بردی، ولی شرط سناتور را نگه نداشتی: -%d سکه." if win else "شرط سناتور را باختی: -%d سکه و کمی شهرت.") % v
