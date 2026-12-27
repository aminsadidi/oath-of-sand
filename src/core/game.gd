class_name Game
extends RefCounted
## All rules outside the arena. The whole save is the `s` Dictionary; nothing here touches the screen.
## Player's team id is 1 and sits at index 0 of the league.

const ME: int = 1
const HOURS: Array[int] = [12, 17, 19, 21, 23]
## A season: l = league fight, c = cup fight. There is exactly one official fight every day.
const CAL: Array[String] = ["l", "l", "c", "l", "l", "c", "l", "l", "c", "l", "l", "c", "l"]
const DAYS: int = 13
const FORM: int = 5                  ## of the save, see from_save
const MAX_SIDE: int = 5
## One entry for each of the ten leagues, the poorest first.
const MONEY: Array[int] = [100, 132, 170, 216, 270, 338, 420, 525, 650, 800]
const LAST: int = 10
const POOR: String = "الماس کافی نیست."      ## the shell opens the diamond stall when it hears this
const COST: Dictionary = {"camp": 8, "heal": 3, "shop": 5, "people": 10, "build": 6}
const WEAPONS: Array[String] = ["gladius", "spatha", "sica", "hasta", "trident", "axe", "mace", "pugio"]
const WEAR: Array[String] = [
	"net", "scutum", "scutum", "parma", "parma", "helmet_murmillo", "helmet_thraex", "helmet_open", "cuirass", "tunic", "tunic",
	"manica", "bracer", "gloves", "greaves", "trousers", "sandals",
]
const DEFAULT_ORDER: Dictionary = {"target": "near", "style": "bal", "yield": 15, "row": "front", "mark": 0}

var s: Dictionary = {}
var rng: Pcg32 = Pcg32.new(1)


static func start(school: String, emblem: int, color: int, seed_value: int) -> Game:
	var g: Game = Game.new()
	g.rng = Pcg32.new(seed_value)
	g.s = {
		"v": FORM, "school": school, "emblem": emblem, "color": color, "day": 1, "season": 1, "sday": 1, "league": LAST,
		"coins": 120, "gems": 40, "fame": 0, "glads": [], "items": [], "shop": [], "market": [], "bonds": {},
		"build": {"yard": 0, "infirmary": 0, "barracks": 0, "kitchen": 0, "smithy": 0, "arena": 0}, "work": {},
		"trainers": [], "camp_slots": 1, "teams": [], "fixtures": [], "lineup": [], "orders": [], "played": [],
		"news": [], "hall": [], "event": {}, "report": [], "season_end": {}, "next": 10, "titles": 0, "lv": 1, "doctor": {}, "deals": [], "seed": seed_value & 0xffffff,
	}
	for i: int in 6:
		var n: Dictionary = Glad.make(g.rng, g._id(), 1, 0)
		if i < 3:
			n["talent"] = maxi(2, int(n["talent"]))
		g._own_face(n, g.s["glads"])
		g._own_name(n)
		g.s["glads"].append(n)
	g.s["items"].append(Items.make_pit(g.rng, g._id(), "stick"))
	Season.begin(g)
	g.auto_lineup()
	Night.morning(g)
	Quest.begin(g)
	g._adopt()
	g.news("مدرسه‌ی «%s» درهایش را باز کرد. شش تازه‌کار با دست خالی، یک تکه چوب و کلی رؤیا." % school)
	return g


static func from_save(d: Dictionary) -> Game:
	var g: Game = Game.new()
	g.s = d
	g.rng = Pcg32.new(1)
	g.rng.state = d["rng"][0]
	g.rng.inc = d["rng"][1]
	if int(d["v"]) < 2:                 # older saves: same school, new calendar
		d["v"] = 2
		d["league"] = int(d["league"]) * 2
		Season.begin(g)
		d["league"] = int(d["league"]) / 2
		g.auto_lineup()
	if int(d["v"]) < 3:                 # five leagues became ten: everybody stays on the same level
		d["v"] = 3
		d["league"] = int(d["league"]) * 2
		d["best_league"] = int(d.get("best_league", int(d["league"]) / 2)) * 2
		d["been"] = d.get("been", []).map(func(t: int) -> int: return 12 - 2 * t)
		for x: Dictionary in d.get("shelf", []) + ([d["cup_won"]] if not d.get("cup_won", {}).is_empty() else []):
			x["league"] = int(x["league"]) * 2
		if not d["season_end"].is_empty():
			d["season_end"]["old"] = int(d["season_end"]["old"]) * 2
			d["season_end"]["new"] = int(d["season_end"]["new"]) * 2
	if int(d["v"]) < 4:                 # the other schools got owners and a past
		d["v"] = 4
		Bots.adopt(g)
	if int(d["v"]) < 5:                 # the stands became an arena of one's own
		d["v"] = 5
		d["build"]["arena"] = mini(4, int(d["build"].get("stands", 0)))
		d["build"].erase("stands")
		if d["work"].get("id", "") == "stands":
			d["work"] = {} if int(d["build"]["arena"]) >= 4 else {"id": "arena", "days": d["work"]["days"]}
		d["doctor"] = {}
		d["deals"] = []
		d["market"] = []
		d["lv"] = Renown.level(g)
		Trade.stock(g)
	if not d.get("event", {}).is_empty() and Event.def(g).is_empty():      # a letter that no longer exists
		d["event"] = {}
	if Fate.rival(g).is_empty():
		Fate.keep_rival(g)
	if not d.has("quest"):
		Quest.adopt(g)
	g._adopt()
	return g


## Parts that came later than the save.
func _adopt() -> void:
	Tactic.adopt(self)
	Road.adopt(self)
	Books.adopt(self)


func to_save() -> Dictionary:
	s["rng"] = [rng.state, rng.inc]
	return s


func _id() -> int:
	s["next"] = int(s["next"]) + 1
	return s["next"]


## Ten leagues, five grades of gear: two leagues share a grade, the upper one gets its better half.
func tier() -> int:
	return 6 - ceili(int(s["league"]) / 2.0)


func half() -> bool:
	return int(s["league"]) % 2 == 1


func money(base: int) -> int:
	return base * MONEY[LAST - int(s["league"])] / 100


func news(t: String) -> void:
	s["news"].push_front({"day": s["day"], "t": t})
	if s["news"].size() > 60:
		s["news"].resize(60)


func log_day(icon: String, t: String, who: int = 0) -> void:
	s["report"].append({"i": icon, "t": t, "who": who})


func pct(chance: int) -> bool:
	return rng.range_int(1, 100) <= chance


func pay(cost: int, kind: String = "other") -> bool:
	if int(s["coins"]) < cost:
		return false
	Books.note(self, "other")
	s["coins"] = int(s["coins"]) - cost
	Books.note(self, kind)
	return true


func pay_gems(cost: int) -> bool:
	if int(s["gems"]) < cost:
		return false
	s["gems"] = int(s["gems"]) - cost
	return true


func glad(id: int) -> Dictionary:
	for g: Dictionary in s["glads"]:
		if int(g["id"]) == id:
			return g
	return {}


func capacity() -> int:
	return 7 + int(s["build"]["barracks"])


func change(g: Dictionary, key: String, by: int) -> void:
	var low: int = 50 if key == "morale" and Glad.has(g, "cat") else 0
	g[key] = clampi(int(g[key]) + by, low, 100)


func busy(g: Dictionary) -> String:
	if int(g["camp"]) > 0:
		return "در تمرین فشرده"
	if int(g.get("away", 0)) > int(s["day"]):
		return "بیرون از مدرسه"
	return ""


func can_fight(g: Dictionary) -> bool:
	return busy(g) == "" and int(g["energy"]) >= 15 and int(g.get("fought", 0)) != int(s["day"])


func auto_lineup() -> void:
	while s["orders"].size() < MAX_SIDE:
		s["orders"].append(DEFAULT_ORDER.duplicate())
	s["lineup"] = []
	fix_lineup()


func _fit(g: Dictionary) -> int:
	return Glad.power(g, int(s["build"]["smithy"])) * (60 + int(g["energy"]) * 4 / 10) / 100


## Makes the line-up as long as today's fight. People who cannot fight are replaced; 0 = a place left empty on purpose.
func fix_lineup() -> void:
	var n: int = size_today()
	var keep: Array = []
	for id: int in s["lineup"].slice(0, n):
		if id == 0:
			keep.append(0)
		elif not (id in keep) and not glad(id).is_empty() and can_fight(glad(id)):
			keep.append(id)
	var rest: Array = s["glads"].filter(func(g: Dictionary) -> bool: return can_fight(g) and not (g["id"] in keep))
	rest.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _fit(a) > _fit(b))
	while keep.size() < n and not rest.is_empty():
		keep.append(rest.pop_front()["id"])
	if keep.all(func(id: int) -> bool: return id == 0) and not rest.is_empty():
		keep = [rest[0]["id"]] + keep.slice(1)
	s["lineup"] = keep


## Sent people only (without the empty places).
func sent() -> Array:
	return s["lineup"].filter(func(id: int) -> bool: return id != 0)


## Puts somebody (or nobody: 0) on a place. The last fighter cannot be taken out; that is what giving up is for.
func place(i: int, id: int) -> String:
	if id == 0 and sent().size() <= 1:
		return "دست‌کم یک نفر باید برود؛ وگرنه انصراف بده."
	if i < s["lineup"].size():
		s["lineup"][i] = id
	return ""


## Nobody the player meets has the name of one of the player's own people (while the nation has another name).
func _own_name(g: Dictionary, among: Array = s["glads"]) -> void:
	var used: Array = among.filter(func(o: Dictionary) -> bool: return o != g).map(func(o: Dictionary) -> String: return o["name"])
	if g["name"] in used:
		var free: Array = (DB.c()["nations"][g["nation"]]["f" if g["woman"] else "m"] as Array).filter(func(n: String) -> bool: return not (n in used))
		if not free.is_empty():
			g["name"] = Items.pick(rng, free)


## Two people in one school never share the same portrait while there is another one for them.
func _own_face(g: Dictionary, among: Array) -> void:
	var used: Array = among.map(func(o: Dictionary) -> String: return o["face"])
	if not (g["face"] in used) and Glad.painted(g["face"]):
		return
	var free: Array = (["lioness", "shadow"] if g["woman"] else ["brute", "swift", "cunning", "stoic", "fury", "showman", "veteran" if int(g["age"]) >= 28 else "rookie"])
	free = free.reduce(func(l: Array, f: String) -> Array: return l + Glad.portraits(g["nation"] + "_" + f), [])
	free = free.filter(func(f: String) -> bool: return not (f in used))
	if free.is_empty():
		g["flip"] = 1
	else:
		g["face"] = Items.pick(rng, free)


func is_cup(day: int = 0) -> bool:
	return CAL[(day if day > 0 else int(s["sday"])) - 1] == "c"


## Which league round a calendar day is (0-based), counted without the cup days.
func round_of(day: int) -> int:
	return CAL.slice(0, day - 1).count("l")


## People a side in the fight of a day.
func size_of(day: int) -> int:
	return 1 if is_cup(day) else int(s["sizes"][round_of(day)])


func size_today() -> int:
	return size_of(int(s["sday"]))


func today() -> Array:
	return pairs_of(int(s["sday"]))


## Who meets whom on a day of this season; for the cup only until its next round.
func pairs_of(day: int) -> Array:
	return Cup.pairs(self) if is_cup(day) else s["fixtures"][round_of(day)]


## League team or free cup fighter.
func party(idx: int) -> Dictionary:
	return s["teams"][idx] if idx < 10 else s["cup"]["lone"][idx - 10]


func my_pair() -> Array:
	for p: Array in today():
		if 0 in p:
			return p
	return []


func hour_of(pair: Array) -> int:
	return hour(today().find(pair), int(s["sday"]))


## The hour of the fight number <at> of a day.
static func hour(at: int, day: int) -> int:
	return HOURS[(at + day * 2) % 5]


func is_played(pair: Array) -> bool:
	return s["played"].any(func(r: Dictionary) -> bool: return r["pair"] == pair)


func table() -> Array:
	var t: Array = s["teams"].duplicate()
	t.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["pts"] != b["pts"]:
			return a["pts"] > b["pts"]
		if a["diff"] != b["diff"]:
			return a["diff"] > b["diff"]
		return int(a["id"]) < int(b["id"]))
	return t


func rank_of(team_id: int) -> int:
	var t: Array = table()
	for i: int in t.size():
		if int(t[i]["id"]) == team_id:
			return i + 1
	return 0


func side_team(idx: int) -> Dictionary:
	if idx == 0:
		fix_lineup()
		var gl: Array = []
		var od: Array = []
		for i: int in s["lineup"].size():
			if int(s["lineup"][i]) != 0:
				gl.append(glad(s["lineup"][i]))
				od.append(s["orders"][i])
		var knows: Dictionary = {}
		for id: String in Tactic.RING:
			knows[id] = Tactic.level(self, id)
		return {
			"id": ME,
			"name": s["school"],
			"glads": gl,
			"orders": od,
			"smithy": s["build"]["smithy"],
			"bonds": s["bonds"],
			"tac": s["tac"],
			"know": Tactic.level(self, s["tac"]),
			"knows": knows,
			"shame": 15 if int(s["day"]) <= int(s.get("shame", 0)) else 0,
		}
	var t: Dictionary = party(idx)
	var plan: Dictionary = Bots.lineup(self, t, size_today(), 0 in my_pair() and idx in my_pair())
	return {
		"id": t["id"], "name": t["name"], "glads": plan["glads"], "orders": plan["orders"],
		"smithy": Bots.FORGE[LAST - int(s["league"])], "bonds": {}, "tac": plan["tac"], "know": plan["know"],
	}
