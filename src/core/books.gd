class_name Books
extends RefCounted
## The account book: where the money of a season came from and went to, the balance of every day,
## and what the city expects from the school this season.

const KINDS: Dictionary = {
	"fight": "نبردها", "mission": "مأموریت‌ها", "gift": "جایزه و هدیه", "sale": "فروش", "food": "غذا", "train": "تمرین",
	"buy": "خرید", "build": "ساخت و تعمیر", "staff": "درمان و کادر", "swap": "صرافی", "other": "متفرقه",
}
const KEEP: int = 40


static func adopt(g: Game) -> void:
	if not g.s.has("books"):
		g.s["books"] = {"now": {}, "last": {}, "days": [[int(g.s["day"]), int(g.s["coins"])]], "seen": int(g.s["coins"])}
	if not g.s.has("aim"):
		g.s["aim"] = {}
		_aim(g)


## Everything that changed since the last note is of this kind. Call before (with "other") and after a payment.
static func note(g: Game, kind: String) -> void:
	var b: Dictionary = g.s["books"]
	var by: int = int(g.s["coins"]) - int(b["seen"])
	if by != 0:
		b["now"][kind] = int(b["now"].get(kind, 0)) + by
		b["seen"] = int(g.s["coins"])


static func close_day(g: Game) -> void:
	note(g, "other")
	var d: Array = g.s["books"]["days"]
	d.append([int(g.s["day"]), int(g.s["coins"])])
	if d.size() > KEEP:
		d.pop_front()


static func new_season(g: Game) -> void:
	note(g, "other")
	g.s["books"]["last"] = g.s["books"]["now"]
	g.s["books"]["now"] = {}
	_aim(g)


## [[name, amount]...], income first.
static func lines(d: Dictionary) -> Array:
	var l: Array = []
	for k: String in KINDS:
		if int(d.get(k, 0)) != 0:
			l.append([KINDS[k], int(d[k])])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	return l


# ------------------------------------------------------------------ what the city wants

static func _aim(g: Game) -> void:
	var r: Pcg32 = Fate._dice(g, int(g.s["season"]), 97)
	var e: Dictionary = g.s.get("season_end", {})
	var rank: int = int(e.get("rank", 6))
	var up: bool = not e.is_empty() and int(e["new"]) < int(e["old"])
	var kind: String = "wins" if int(g.s["season"]) == 1 else Items.pick(r, ["wins", "rank", "cup"])
	var need: int = 3
	if int(g.s["season"]) > 1:
		match kind:
			"wins": need = 4 if up else clampi(int(e.get("w", 4)) + 1, 4, 7)
			"rank": need = 6 if up else clampi(rank - 1, 2, 6)
			"cup": need = 8 if up or r.range_int(0, 1) == 0 else 4
	var hard: int = {"wins": need - 3, "rank": 6 - need, "cup": 3 if need == 4 else 1}[kind]
	g.s["aim"] = {"kind": kind, "need": need, "coins": 150 + hard * 45, "gems": 3 + hard, "fine": 0 if int(g.s["season"]) == 1 else 60}


static func aim_text(a: Dictionary) -> String:
	return {"wins": "در لیگ دست‌کم %d برد بیاور", "rank": "در لیگ جایگاه %d یا بهتر بگیر", "cup": "در جام جزو %d تای اول باش"}[a["kind"]] % int(a["need"])


## [have, need, reached]
static func aim_state(g: Game) -> Array:
	var a: Dictionary = g.s["aim"]
	match str(a["kind"]):
		"wins":
			return [int(g.s["teams"][0]["w"]), int(a["need"]), int(g.s["teams"][0]["w"]) >= int(a["need"])]
		"rank":
			return [g.rank_of(Game.ME), int(a["need"]), g.rank_of(Game.ME) <= int(a["need"])]
	var p: int = int(g.s["cup"].get("place", 0))
	if p == 0:
		p = Cup.span(g, 0)[1]
	return [p, int(a["need"]), p <= int(a["need"])]


## At the end of a season, before the tables are cleared.
static func judge(g: Game) -> Dictionary:
	var a: Dictionary = g.s["aim"]
	var ok: bool = aim_state(g)[2]
	var out: Dictionary = {
		"text": aim_text(a),
		"ok": ok,
		"coins": g.money(int(a["coins"])) if ok else -mini(int(g.s["coins"]), g.money(int(a["fine"]))),
		"gems": int(a["gems"]) if ok else 0,
	}
	note(g, "other")
	g.s["coins"] = int(g.s["coins"]) + int(out["coins"])
	g.s["gems"] = int(g.s["gems"]) + int(out["gems"])
	note(g, "gift")
	if not ok and int(a["fine"]) > 0:
		g.s["fame"] = maxi(0, int(g.s["fame"]) - 5)
	return out
