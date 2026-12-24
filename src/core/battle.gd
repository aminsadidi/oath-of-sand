class_name Battle
extends RefCounted
## One fight of 1 to 5 people a side, or against waves of animals or fighters, advanced 0.1 second at a time with step(). Same seed and same inputs give the same fight.
## Whoever shows the fight reads `units` and the events returned by step(); the rules never wait for the screen.

const W: float = 160.0
const H: float = 96.0
const ROUND_TICKS: int = 260
const CROWDED: float = 0.22            ## how much each comrade already hitting the same man gets in the way
const BEHIND: float = 1.15             ## a blow at somebody who is busy with another man
const ROUNDS: int = 3
const MAX_CROWD: int = 10
## Spectators may throw apples, for either side: a gift, or a trick to make a fighter turn away.
const APPLE_FLY: int = 9             ## ticks in the air
const APPLE_HEAD: int = 20           ## percent that it hits the head of the one it was meant for
const APPLE_EAT: int = 12            ## ticks of eating: no guard, no dodging
const APPLE_HEAL: float = 0.24
const APPLE_OPEN: float = 1.7         ## blows are this much heavier on someone who turned away for an apple
const APPLE_PRICE: Array[int] = [2, 3, 5, 8, 12]      ## gems; each one in the same fight costs more
const ORDER_KINDS: Array[String] = ["shout", "focus", "tactic", "yield"]


class Unit:
	var i: int
	var side: int
	var slot: int
	var g: Dictionary
	var d: Dictionary
	var ord: Dictionary
	var x: float
	var y: float
	var hp: float
	var max_hp: float
	var st: float
	var cd: float = 0.0
	var ab: Dictionary = {}
	var out: String = ""  ## "" fighting, "down", "yield"
	var by: int = -1
	var stun: int = 0
	var net: int = 0
	var disarm: int = 0
	var wall: int = 0
	var scare: int = 0
	var bleed: float = 0.0
	var breath: float = 0.55  ## stamina that comes back every tick
	var fake: int = 0
	var used: Dictionary = {}
	var target: int = -1
	var mult: float = 1.0
	var block_add: float = 0.0
	var brother: int = -1
	var duo_cd: int = 90
	var dealt: float = 0.0
	var saves: int = 0
	var shun: Array = []
	var eat: int = 0         ## ticks left of eating an apple
	var flair: int = 0       ## how well the showpiece came off
	var turned: bool = false ## on the way to an apple, back to the enemy
	var t: Dictionary = {}   ## what the tactic of the side gives: dmg, speed, cost, block, dodge, back, drain, reply
	var edge: float = 1.0    ## the tactic against the other tactic
	# numbers from d, g and ord that are asked for every tick; see settle()
	var full: float
	var reach: float
	var haste: float         ## how much of the wait for the next blow passes in a tick
	var pace: float
	var armor: float
	var dmg: float
	var style: String
	var want: String         ## whom he goes for
	var waits: Dictionary = {}   ## ability -> ticks between two uses


	func settle() -> void:
		full = float(d["stamina"])
		reach = float(d["reach"])
		haste = float(d["speed"]) / 100.0
		pace = 0.75 + float(g["agi"]) / 130.0
		armor = float(d["armor"])
		dmg = float(d["dmg"])
		style = ord.get("style", "bal")
		want = ord.get("target", "near") if int(g["loyalty"]) >= 15 else "near"
		for a: String in ab:
			var wait: int = int(DB.c()["abilities"][a]["cd"])
			if wait > 0:
				waits[a] = wait


var rng: Pcg32
var teams: Array
var units: Array[Unit] = []
var _up: Array = [[] as Array[Unit], [] as Array[Unit]]     ## see alive()
var tick: int = 0
var round_no: int = 1
var round_over: bool = false
var winner: int = -1
var wooden: bool = false             ## wooden swords: nobody dies
var size: int = 3                    ## people a side this fight was announced for
var short: Array[bool] = [false, false]  ## came with fewer people than announced: no bonus for being alone
var waves: Array = []                ## later groups of side 1; each comes when the one before is beaten
var wave: int = 1
var cleared: int = 0
var last_round: int = ROUNDS
var _until: int = ROUND_TICKS
var cheer: Array[float] = [0.0, 0.0]
var used_orders: Array = [{}, {}]
var focus: Array[int] = [-1, -1]
var apples: Array = []               ## {for, x, y, fly}
var thrown: int = 0
var _ev: Array = []
var _hour: int = 19
var waters: int = 0
var _late: Array = []
var tac: Array[String] = ["", ""]    ## tactic of each side now, see Tactic
var tac_first: Array[String] = ["", ""]
var know: Array[int] = [0, 0]        ## how well each side knows its tactics, 0..5
var flow: Array[float] = []          ## who was ahead, every second: 1 = only side 0 has strength left, -1 = only side 1
var tally: Array = [{}, {}]          ## hits, blocks, dodges... of each side, for the talk afterwards
var opts: Dictionary
var fallen: Array = []               ## [[tick, unit]] in the order they left
var sky: String = "clear"            ## weather, see Fate.SKY
var crits: Array[int] = [0, 0]
var showed: Array[bool] = [false, false]
var _piece: Dictionary = {}          ## a showpiece waiting for its moment
const SHOW_CHEER: float = 32.0       ## the crowd must be at least this loud
const SHOW: Dictionary = {"murmillo": "دیوار آهنین", "thraex": "داس ماه", "hoplomachus": "نیزه‌ی آفتاب", "secutor": "شکار سایه", "retiarius": "توفان نپتون"}


## team: {id, name, glads:[1..5], orders:[same], smithy, bonds:{}, shame, tac, know}. opts: hour, size, waves:[[glads]], wooden
func _init(a: Dictionary, b: Dictionary, seed_value: int, o: Dictionary = {}) -> void:
	opts = o
	rng = Pcg32.new(seed_value)
	teams = [a, b]
	wooden = opts.get("wooden", false)
	size = opts.get("size", maxi(a["glads"].size(), b["glads"].size()))
	waves = opts.get("waves", [])
	last_round = ROUNDS + waves.size() * 2
	_hour = opts.get("hour", 19)
	sky = opts.get("sky", "clear")
	for side: int in 2:
		var gl: Array = teams[side]["glads"]
		short[side] = waves.is_empty() and gl.size() < size
		for s: int in gl.size():
			units.append(_unit(side, s, gl.size(), gl[s], teams[side]["orders"][s]))
		var pop: int = 0
		for g: Dictionary in gl:
			pop += int(g["pop"])
		cheer[side] = maxf(0.0, minf(45.0, 10.0 + pop * 3.0 / maxi(3, size) / 6.0) - float(teams[side].get("shame", 0)) + float(teams[side].get("roar", 0)))
	for u: Unit in units:
		_team_mods(u)
	for side: int in 2:
		tac[side] = teams[side].get("tac", "")
		know[side] = int(teams[side].get("know", 0))
	_floor()
	tac_first = tac.duplicate()
	_plan()


## Bad luck adds up, but nobody ever hits for nothing.
func _floor() -> void:
	for u: Unit in units:
		u.mult = clampf(u.mult, 0.35, 1.8)


## What the two tactics mean for everybody on the sand. A school that knows its tactic gets more out of it.
func _plan() -> void:
	for u: Unit in units:
		u.t = Tactic.ALL.get(tac[u.side], {})
		var v: int = Tactic.versus(tac[u.side], tac[1 - u.side])
		u.edge = 1.0 + know[u.side] * 0.006 if tac[u.side] != "" else 1.0
		if v > 0:
			u.edge *= Tactic.EDGE[tac[u.side]]
		elif v < 0:
			u.edge *= 1.0 / Tactic.EDGE[tac[1 - u.side]]


func _count(side: int, what: String, v: float = 1.0) -> void:
	tally[side][what] = float(tally[side].get(what, 0.0)) + v


## Share of its strength a side still has on the sand.
func strength(side: int) -> float:
	var have: float = 0.0
	var all: float = 0.0
	for u: Unit in units:
		if u.side == side:
			all += u.max_hp
			have += u.hp if u.out == "" else 0.0
	return have / maxf(1.0, all)


func _unit(side: int, slot: int, count: int, g: Dictionary, ord: Dictionary) -> Unit:
	var u: Unit = Unit.new()
	u.i = units.size()
	u.side = side
	u.slot = slot
	u.g = g
	u.d = Glad.derive(g, int(teams[side].get("smithy", 0)))
	u.ord = ord
	var front: float = 26.0 if ord.get("row", "front") == "front" else 10.0
	u.x = front if side == 0 else W - front
	u.y = H / 2.0 + (slot - (count - 1) / 2.0) * minf(30.0, 76.0 / maxi(1, count - 1))
	u.max_hp = u.d["hp"]
	u.hp = u.max_hp
	u.st = float(u.d["stamina"]) * (0.6 + 0.4 * float(g["energy"]) / 100.0)
	u.cd = rng.range_int(2, 12)
	if not g.has("beast"):
		match sky:
			"heat":
				u.breath = 0.46 - minf(0.12, float(u.d["armor"]) / 2500.0)
			"rain":
				if not g["gear"].has("feet"):
					u.d["dodge"] = 0.0
			"dust":
				u.d["dodge"] = float(u.d["dodge"]) + 5.0
				if not g["gear"].has("helmet"):
					u.d["precise"] = float(u.d["precise"]) - 5.0
	for a: String in g["abil"]:
		u.ab[a] = rng.range_int(20, 90)
	u.mult = 1.0 + (float(g["morale"]) - 60.0) / 500.0 - maxf(0.0, 50.0 - float(g["energy"])) / 250.0
	if Glad.has(g, "night"):
		u.mult += 0.12 if _hour >= 19 else -0.08
	if Glad.has(g, "omen"):
		u.mult += 0.10 * int(g["omen"])
	u.mult += float(g.get("peak", 0)) / 100.0
	if g.get("weak", false):
		u.mult -= 0.45
	u.settle()
	return u


func _team_mods(u: Unit) -> void:
	var foes: Array[Unit] = _side(1 - u.side).filter(func(f: Unit) -> bool: return f.out == "")
	if foes.is_empty() or u.g.has("beast"):
		return
	var mine: int = Glad.power(u.g)
	for f: Unit in foes:
		if Glad.has(f.g, "muscle"):
			u.mult -= 0.03
		if int(f.g.get("former", 0)) != 0 and int(f.g["former"]) == int(teams[u.side].get("id", 0)):
			if Glad.has(u.g, "soft"):
				u.shun.append(f.i)
	if Glad.has(u.g, "soft") and int(u.g.get("former", 0)) != 0 and int(u.g["former"]) == int(teams[1 - u.side].get("id", 0)):
		for f: Unit in foes:
			u.shun.append(f.i)
	if u.shun.size() >= foes.size():
		u.shun.clear()
		u.mult -= 0.15
	if Glad.has(u.g, "proud") and Glad.power(foes[u.slot % foes.size()].g) > mine:
		u.mult += 0.10
	if Glad.has(u.g, "grudge") and int(teams[1 - u.side].get("id", 0)) in u.g["lost_to"]:
		u.mult += 0.15
	for m: Unit in _side(u.side):
		if m == u:
			continue
		if Glad.has(m.g, "leader"):
			u.mult += 0.05
		var b: int = int(teams[u.side].get("bonds", {}).get(bond_key(u.g["id"], m.g["id"]), 0))
		if b >= 80:
			u.brother = m.i
		if b >= 50:
			u.block_add += 4.0
		elif b <= -60:
			u.mult -= 0.05


static func bond_key(a: int, b: int) -> String:
	return "%d|%d" % [mini(a, b), maxi(a, b)]


func _side(s: int) -> Array[Unit]:
	var r: Array[Unit] = []
	for u: Unit in units:
		if u.side == s:
			r.append(u)
	return r


## Read only: the list is kept until somebody falls. Take a duplicate() to change it.
func alive(s: int) -> Array[Unit]:
	if _up[s].is_empty():
		var r: Array[Unit] = []
		for u: Unit in units:
			if u.side == s and u.out == "":
				r.append(u)
		_up[s] = r
	return _up[s]


func _e(type: String, a: int, b: int = -1, v: int = 0) -> void:
	_ev.append({"k": tick, "t": type, "a": a, "b": b, "v": v})


## Opening moves (tricks and poems). Call once before the first step.
func open() -> Array:
	_ev = []
	for u: Unit in units:
		if Glad.has(u.g, "poet"):
			var liked: bool = rng.range_int(0, 1) == 1
			cheer[u.side] = clampf(cheer[u.side] + (20.0 if liked else -12.0), 0.0, 100.0)
			_e("poem", u.i, -1, 1 if liked else 0)
		if Glad.has(u.g, "trick"):
			var f: Array[Unit] = _side(1 - u.side)
			var t: Unit = f[rng.range_int(0, f.size() - 1)]
			t.stun = maxi(t.stun, 18)
			cheer[u.side] = maxf(0.0, cheer[u.side] - 6.0)
			_e("trick", u.i, t.i)
	return _ev


## True when the group in the arena is beaten and another one waits behind the gate.
func wave_won() -> bool:
	return winner < 0 and round_over and not waves.is_empty() and alive(1).is_empty()


func next_round() -> void:
	round_no += 1
	round_over = false
	_until = tick + ROUND_TICKS
	if wave_won_next():
		var gl: Array = waves.pop_front()
		wave += 1
		teams[1]["glads"] = teams[1]["glads"] + gl
		for s: int in gl.size():
			var n: Unit = _unit(1, s, gl.size(), gl[s], {"target": ["near", "weak"][s % 2], "style": "aggr", "yield": 15, "row": "back"})
			units.append(n)
			_up[n.side] = [] as Array[Unit]
			_team_mods(n)
			_floor()
			n.t = Tactic.ALL.get(tac[1], {})
			_ev.append({"k": tick, "t": "enter", "a": n.i, "b": -1, "v": wave})
	for u: Unit in units:
		if u.out == "":
			u.st = minf(float(u.d["stamina"]), u.st + float(u.d["stamina"]) * 0.35)
			u.bleed = 0.0


func wave_won_next() -> bool:
	return not waves.is_empty() and alive(1).is_empty()


## The owner's orders between rounds. Each kind works once per fight.
func order(side: int, kind: String, arg: int = -1) -> bool:
	if used_orders[side].has(kind) or winner >= 0 or alive(side).is_empty():
		return false
	match kind:
		"shout":
			var u: Unit = units[arg]
			if u.side != side or u.out != "":
				return false
			u.st = float(u.d["stamina"])
			u.hp = minf(u.max_hp, u.hp + u.max_hp * 0.08)
			_e("shout", arg)
		"focus":
			if units[arg].side == side or units[arg].out != "":
				return false
			focus[side] = arg
		"tactic":
			if arg < 0 or arg >= Tactic.RING.size() or tac[side] == "" or tac[side] == Tactic.RING[arg]:
				return false
			tac[side] = Tactic.RING[arg]
			know[side] = int(teams[side].get("knows", {}).get(tac[side], maxi(0, know[side] - 1)))
			_plan()
			_e("tactic", alive(side)[0].i, -1, arg)
		"yield":
			for u: Unit in alive(side):
				if not _never_yields(u):
					_leave(u, "yield", -1)
			_check_end()
		_:
			return false
	used_orders[side][kind] = true
	return true


## Spectators push the meter; it falls back over time, so cheering has to go on.
func add_cheer(side: int, amount: float) -> void:
	cheer[side] = clampf(cheer[side] + amount, 0.0, 100.0)


## Skins of water from the stands, for a whole side: free, but earned by cheering and only twice a fight.
func give_water(side: int) -> bool:
	if waters >= 2 or winner >= 0 or round_over:
		return false
	waters += 1
	for u: Unit in alive(side):
		u.st = minf(float(u.d["stamina"]), u.st + 18.0)
	_late.append({"k": tick, "t": "water", "a": side, "b": -1, "v": 0})
	return true


## Whoever could do a showpiece right now: he stands before an enemy and the crowd is loud. -1 = nobody.
func show_ready(side: int) -> int:
	if showed[side] or cheer[side] < SHOW_CHEER or winner >= 0 or round_over:
		return -1
	var best: int = -1
	for u: Unit in alive(side):
		if u.stun > 0 or u.net > 0 or u.fake > 0 or u.eat > 0 or u.turned or u.disarm > 0 or not SHOW.has(u.g["cls"]):
			continue
		var t: Unit = _nearest(u, alive(1 - side))
		if t and t.fake == 0 and _dist(u, t) <= float(u.d["reach"]) + 3.0 and (best < 0 or u.hp / u.max_hp > units[best].hp / units[best].max_hp):
			best = u.i
	return best


## Once a fight. grade 2: in the very moment, 1: nearly, 0: a stumble in front of everybody.
func showpiece(i: int, grade: int) -> bool:
	var u: Unit = units[i]
	if u.out != "" or showed[u.side] or winner >= 0 or round_over:
		return false
	showed[u.side] = true
	_piece = {"i": i, "q": clampi(grade, 0, 2)}
	return true


func _show_off() -> void:
	var u: Unit = units[_piece["i"]]
	var q: int = _piece["q"]
	_piece = {}
	var foes: Array[Unit] = alive(1 - u.side)
	if u.out != "" or foes.is_empty():
		return
	if q == 0:
		u.stun = maxi(u.stun, 9)
		cheer[u.side] = maxf(0.0, cheer[u.side] - 12.0)
		_e("show_miss", u.i)
		return
	var t: Unit = _nearest(u, foes)
	u.flair = q
	_e("show", u.i, t.i, q)
	add_cheer(u.side, 22.0 if q == 2 else 8.0)
	if q == 2:
		match str(u.g["cls"]):
			"murmillo": u.wall = maxi(u.wall, 30)
			"thraex": t.bleed += t.max_hp * 0.05
			"hoplomachus", "secutor": t.stun = maxi(t.stun, 10)
			"retiarius": t.net = maxi(t.net, 14)
	_strike(u, t, 1.7 if q == 2 else 1.15, true)


func apple_price() -> int:
	return APPLE_PRICE[thrown] if thrown < APPLE_PRICE.size() else -1


## Throws an apple to a fighter. "" = thrown. The fighter leaves the fight to fetch it, whether that is wise or not.
func throw_apple(to: int) -> String:
	if winner >= 0 or round_over:
		return "الان نمی‌شود."
	if units[to].g.has("beast"):
		return "حیوان‌ها سیب نمی‌خورند!"
	if thrown >= APPLE_PRICE.size():
		return "نگهبان‌ها دیگر نمی‌گذارند چیزی پرت کنی."
	var u: Unit = units[to]
	if u.out != "" or u.fake > 0:
		return "او دیگر نمی‌جنگد."
	if u.eat > 0 or apples.any(func(a: Dictionary) -> bool: return a["for"] == to):
		return "یک سیب همین حالا برایش افتاده."
	thrown += 1
	var far: float = float(rng.range_int(11, 20))
	var way: float = float(rng.range_int(0, 628)) / 100.0
	apples.append({"for": to, "x": clampf(u.x + cos(way) * far, 6.0, W - 6.0), "y": clampf(u.y + sin(way) * far, 7.0, H - 7.0), "fly": APPLE_FLY})
	return ""


func _apples() -> void:
	for a: Dictionary in apples.duplicate():
		var u: Unit = units[a["for"]]
		if u.out != "":
			apples.erase(a)
			_e("apple_gone", u.i)
			continue
		if int(a["fly"]) <= 0:
			continue
		a["fly"] = int(a["fly"]) - 1
		if int(a["fly"]) == 0:
			if rng.range_int(1, 100) <= APPLE_HEAD:
				a["x"] = clampf(u.x + 5.0, 6.0, W - 6.0)      # bounces off and lies next to him
				a["y"] = u.y
				u.stun = maxi(u.stun, 10)
				u.hp = maxf(1.0, u.hp - u.max_hp * 0.02)
				_e("apple_head", u.i, -1, int(u.max_hp * 0.02))
			else:
				_e("apple_land", u.i)


## True while the fighter cares about the apple more than about the fight.
func _fetch(u: Unit) -> bool:
	u.turned = false
	if u.eat > 0:
		u.eat -= 1
		if u.eat == 0:
			u.hp = minf(u.max_hp, u.hp + u.max_hp * APPLE_HEAL)
			u.st = minf(float(u.d["stamina"]), u.st + 20.0)
			_e("apple_eaten", u.i, -1, int(u.max_hp * APPLE_HEAL))
		return true
	for a: Dictionary in apples:
		if a["for"] == u.i and int(a["fly"]) == 0:
			var l: float = sqrt((a["x"] - u.x) * (a["x"] - u.x) + (a["y"] - u.y) * (a["y"] - u.y))
			if l <= 3.0:
				apples.erase(a)
				u.eat = APPLE_EAT
				_e("apple_take", u.i)
			elif u.net == 0:
				u.turned = true
				_move(u, a["x"], a["y"], minf(l, 0.85 + float(u.g["agi"]) / 130.0))
			return true
	return false


func _never_yields(u: Unit) -> bool:
	return u.g.has("beast") or Glad.has(u.g, "oath") or Glad.has(u.g, "blood") or int(u.g["loyalty"]) < 15


func step() -> Array:
	_ev = []
	if round_over or winner >= 0:
		return _ev
	tick += 1
	if tick % 10 == 0:
		flow.append(strength(0) - strength(1))
	_ev.append_array(_late)      # what happened between two steps
	_late.clear()
	for s: int in 2:
		cheer[s] = maxf(0.0, cheer[s] - 0.06)
	_apples()
	if not _piece.is_empty():
		_show_off()
		if winner >= 0:
			return _ev
	var start: int = tick % units.size()
	for n: int in units.size():
		var u: Unit = units[(start + n) % units.size()]
		if u.out == "" and winner < 0 and not round_over:
			_act(u)
	if winner < 0 and not round_over and tick >= _until:
		round_over = true
		if round_no >= last_round:
			_judge()
	return _ev


func _act(u: Unit) -> void:
	_wear_off(u)
	if u.bleed > 0.0:
		var b: float = minf(u.bleed, u.max_hp * 0.004)
		u.bleed -= b
		_hurt(u, b, null)
		if u.out != "":
			return
	if u.fake > 0:
		_lie_still(u)
		return
	if u.stun > 0:
		return
	u.st = minf(u.full, u.st + u.breath)
	if u.st < 15.0 and u.ab.has("second_wind") and not u.used.has("second_wind"):
		u.used["second_wind"] = true
		u.st = u.full
		u.hp = minf(u.max_hp, u.hp + u.max_hp * 0.12)
		_e("second_wind", u.i)
	if _fetch(u):
		return
	var t: Unit = _pick_target(u)
	if not t:
		return
	u.target = t.i
	var dist: float = _dist(u, t)
	if not u.waits.is_empty():
		_abilities(u, t, dist)
	if u.out != "" or t.out != "" or winner >= 0:
		return
	if dist > u.reach:
		_approach(u, t, dist)
	elif u.cd <= 0.0 and u.disarm == 0 and not _swing(u, t):
		return
	if u.net == 0:
		_make_room(u)


## One tick less of everything that passes.
func _wear_off(u: Unit) -> void:
	u.cd -= u.haste
	u.duo_cd -= 1
	u.stun = maxi(0, u.stun - 1)
	u.net = maxi(0, u.net - 1)
	u.disarm = maxi(0, u.disarm - 1)
	u.wall = maxi(0, u.wall - 1)
	u.scare = maxi(0, u.scare - 1)


## Playing dead: when the time is up he stands behind the nearest enemy.
func _lie_still(u: Unit) -> void:
	u.fake -= 1
	if u.fake > 0:
		return
	var near: Unit = _pick_target(u)
	if near:
		u.x = near.x + (6.0 if near.side == 1 else -6.0)
		u.y = clampf(near.y + 5.0, 4.0, H - 4.0)
		_e("rise", u.i, near.i)
		_strike(u, near, 1.7, true)


func _approach(u: Unit, t: Unit, dist: float) -> void:
	if u.net > 0:
		return
	var sp: float = u.pace * (0.7 if u.st < 12.0 else 1.0) * float(u.t.get("speed", 1.0))
	if u.style == "def" and tick < 90:
		sp *= 0.7
	_move(u, t.x, t.y, minf(sp, dist - u.reach + 0.5))


## An ordinary blow, together with a sworn brother when he is there. False = out of breath.
func _swing(u: Unit, t: Unit) -> bool:
	var cost: float = 7.0 + float(u.d["cd"]) * 0.25 + (2.0 if Glad.has(u.g, "showman") else 0.0) + (1.5 if u.style == "aggr" else 0.0)
	cost *= float(u.t.get("cost", 1.0))
	if u.st < cost:
		_count(u.side, "winded")
		return false
	u.st -= cost
	u.cd = float(u.d["cd"]) * (1.06 if u.style == "def" else 1.0)
	if u.brother < 0 or u.duo_cd > 0 or units[u.brother].out != "" or units[u.brother].fake > 0:
		_strike(u, t, 1.0, false)
		return true
	u.duo_cd = 130
	_e("duo", u.i, u.brother)
	_strike(u, t, 1.35, true)
	if t.out == "":
		_strike(units[u.brother], t, 0.9, true)
	return true


## Nobody stands inside another.
func _make_room(u: Unit) -> void:
	for o: Unit in units:
		if absf(o.x - u.x) < 7.0 and o != u and o.out == "" and _dist(o, u) < 7.0:
			_move(u, u.x + (u.x - o.x) + 0.1 * (u.i - o.i), u.y + (u.y - o.y) + 0.2 * (u.i - o.i), 0.5)


func _abilities(u: Unit, t: Unit, dist: float) -> void:
	for a: String in u.waits:
		var cd: int = u.waits[a]
		u.ab[a] = int(u.ab[a]) - 1
		if int(u.ab[a]) > 0:
			continue
		var ok: bool = true
		match a:
			"net_trap":
				ok = int(u.d["net"]) > 0 and dist < 45.0
				if ok:
					if int(t.d["antinet"]) > 0:
						_e("net_fail", u.i, t.i)
					else:
						t.net = 32
						t.stun = maxi(t.stun, 14)
						_e("net_trap", u.i, t.i)
			"shield_wall":
				ok = dist < 45.0
				if ok:
					u.wall = 40
					var m: Unit = _nearest(u, alive(u.side))
					if m:
						m.wall = 40
					_e("shield_wall", u.i)
			"charge":
				ok = dist > 24.0 and dist < 90.0 and u.net == 0
				if ok:
					_move(u, t.x, t.y, dist - 9.0)
					_e("charge", u.i, t.i)
					_strike(u, t, 1.45, false)
			"deep_cut":
				ok = dist <= float(u.d["reach"]) and u.disarm == 0
				if ok:
					t.bleed += float(u.d["dmg"]) * 1.1
					_e("deep_cut", u.i, t.i)
			"war_cry":
				ok = dist < 40.0
				if ok:
					for f: Unit in alive(1 - u.side):
						if _dist(u, f) < 45.0:
							f.scare = 40
					_e("war_cry", u.i)
			"disarm":
				ok = dist < 22.0
				if ok:
					t.disarm = 30
					_e("disarm", u.i, t.i)
			"whirl":
				ok = dist < 24.0 and u.disarm == 0
				if ok:
					_e("whirl", u.i)
					for f: Unit in alive(1 - u.side):
						if f.fake == 0 and _dist(u, f) < 28.0 and winner < 0:
							_strike(u, f, 0.85, true)
		u.ab[a] = cd if ok else 5


## One blow. `sure` = cannot be guarded, dodged or blocked.
func _strike(u: Unit, t: Unit, power: float, sure: bool) -> void:
	if t.out != "" or t.fake > 0:
		return
	if not sure:
		t = _guard_of(t)
		if _dodged(u, t) or _blocked(u, t):
			return
	var dmg: float = float(u.d["dmg"]) * power * u.mult * float(rng.range_int(82, 118)) / 100.0 * _school_edge(u, t)
	dmg *= _place_edge(u, t)
	dmg *= _state_edge(u, t)
	var crit: bool = rng.range_int(1, 100) <= int(u.d["crit"])
	if crit:
		dmg *= 1.75
		crits[u.side] += 1
	dmg *= 300.0 / (300.0 + t.armor * (100.0 - minf(80.0, float(u.d["pierce"]))) / 100.0)
	_land(u, t, dmg, crit)


## A devoted friend close by sometimes steps in between. Returns who is hit in the end.
func _guard_of(t: Unit) -> Unit:
	for m: Unit in alive(t.side):
		if m != t and Glad.has(m.g, "devoted") and m.stun == 0 and m.fake == 0 and _dist(m, t) < 24.0 and rng.range_int(1, 100) <= 22:
			_e("guard", m.i, t.i)
			m.saves += 1
			return m
	return t


func _dodged(u: Unit, t: Unit) -> bool:
	var dodge: float = float(t.d["dodge"]) - float(u.d["precise"]) + float(t.t.get("dodge", 0.0))
	if t.net > 0 or t.stun > 0 or t.eat > 0 or t.turned:
		dodge = 0.0
	if rng.range_int(1, 1000) > int(clampf(dodge, 0.0, 45.0) * 10.0):
		return false
	_e("dodge", t.i, u.i)
	_count(t.side, "dodge")
	_reply(t, u)
	return true


func _blocked(u: Unit, t: Unit) -> bool:
	var block: float = float(t.d["block"]) + float(t.t.get("block", 0.0)) + t.block_add + (25.0 if t.wall > 0 else 0.0)
	match t.style:
		"def": block += 6.0
		"aggr": block -= 3.0
	if Glad.has(t.g, "calm") and t.hp < t.max_hp * 0.3:
		block += 15.0
	if t.stun > 0 or t.eat > 0 or t.turned:
		block *= 0.3
	if rng.range_int(1, 1000) > int(clampf(block, 0.0, 70.0) * 10.0):
		return false
	t.st = maxf(0.0, t.st - 2.0)
	_e("block", t.i, u.i)
	_count(t.side, "block")
	if t.ab.has("riposte") and rng.range_int(1, 100) <= 40 and _dist(t, u) <= t.reach + 6.0:
		_e("riposte", t.i, u.i)
		_strike(t, u, 0.7, true)
	else:
		_reply(t, u)
	return true


## Kind of fighter against kind of fighter, the order he has, and the tactic.
func _school_edge(u: Unit, t: Unit) -> float:
	var k: float = 1.0
	if not u.g.has("beast") and not t.g.has("beast"):
		var classes: Dictionary = DB.c()["classes"]
		if classes[u.g["cls"]]["beats"] == t.g["cls"]:
			k = 1.14
		elif classes[t.g["cls"]]["beats"] == u.g["cls"]:
			k = 0.92
	match u.style:
		"aggr": k *= 1.09
		"def": k *= 0.95
	return k * u.edge * float(u.t.get("dmg", 1.0))


## Three around one get in each other's way; a blow from behind hurts more.
func _place_edge(u: Unit, t: Unit) -> float:
	var others: int = 0
	for m: Unit in alive(u.side):
		if m != u and m.target == t.i and m.fake == 0 and _dist(m, t) <= m.reach + 2.0:
			others += 1
	if others > 0:
		return 1.0 / (1.0 + CROWDED * others)
	if t.target != u.i and t.target >= 0:
		return BEHIND * float(u.t.get("back", 1.0))
	return 1.0


## Nature, fear, the crowd, an apple in the hand, an old account.
func _state_edge(u: Unit, t: Unit) -> float:
	var k: float = 1.0
	if Glad.has(u.g, "loner") and alive(u.side).size() == 1 and size > 1 and not short[u.side]:
		k *= 1.3
	if Glad.has(t.g, "muscle"):
		k *= 0.92
	if u.scare > 0:
		k *= 0.8
	k *= 1.0 + cheer[u.side] / 100.0 * MAX_CROWD / 100.0 * (2.0 if u.ab.has("roar") else 1.0)
	if t.eat > 0 or t.turned:
		k *= APPLE_OPEN
	if str(t.g["nick"]).begins_with("قاتل ") and int(teams[u.side]["id"]) == Game.ME:
		k *= 1.07                        # everybody remembers whose killer that is
	return k


## The blow went through: bleeding, stun, breath, a lost apple, the crowd.
func _land(u: Unit, t: Unit, dmg: float, crit: bool) -> void:
	var what: String = "crit" if crit else "hit"
	if int(u.d["bleed"]) > 0:
		t.bleed += dmg * float(u.d["bleed"]) / 100.0
	if int(u.d["stun"]) > 0 and rng.range_int(1, 100) <= int(u.d["stun"]):
		t.stun = maxi(t.stun, 12)
		_e("stun", u.i, t.i)
	u.dealt += minf(dmg, t.hp)
	_count(u.side, what)
	t.st = maxf(0.0, t.st - float(u.t.get("drain", 0.0)))
	_e(what, u.i, t.i, int(maxf(1.0, dmg)))
	if t.eat > 0 and rng.range_int(1, 100) <= (100 if crit else 60):
		t.eat = 0
		_e("apple_lost", t.i, u.i)
	if crit:
		add_cheer(u.side, 3.0)
	_hurt(t, dmg, u)


## Those who fight for the counter answer at once, now and then.
func _reply(u: Unit, t: Unit) -> void:
	var c: int = int(u.t.get("reply", 0))
	if c > 0 and u.stun == 0 and u.disarm == 0 and u.fake == 0 and rng.range_int(1, 100) <= c and _dist(u, t) <= float(u.d["reach"]) + 6.0:
		_e("riposte", u.i, t.i)
		_strike(u, t, 0.6, true)


func _hurt(t: Unit, dmg: float, by: Unit) -> void:
	t.hp -= dmg
	if by:
		t.by = by.i
	if t.hp <= 0.0 and t.ab.has("last_breath") and not t.used.has("last_breath"):
		t.used["last_breath"] = true
		t.hp = 1.0
		t.bleed = 0.0
		t.st = float(t.d["stamina"])
		add_cheer(t.side, 12.0)
		_e("last_breath", t.i)
		return
	if t.hp <= 0.0:
		t.hp = 0.0
		_leave(t, "down", t.by)
		return
	if t.ab.has("play_dead") and not t.used.has("play_dead") and t.hp < t.max_hp * 0.35 and alive(t.side).size() > 1:
		t.used["play_dead"] = true
		t.fake = 30
		t.bleed = 0.0
		_e("play_dead", t.i)
		return
	var lim: float = float(t.ord.get("yield", 15)) / 100.0
	if Glad.has(t.g, "coward"):
		lim = maxf(lim, 0.35)
	if lim > 0.0 and t.hp < t.max_hp * lim and not _never_yields(t):
		_leave(t, "yield", t.by)


func _leave(u: Unit, how: String, by: int) -> void:
	u.out = how
	_up[u.side] = [] as Array[Unit]
	u.by = by
	fallen.append([tick, u.i])
	_e(how, u.i, by)
	_check_end()


func _check_end() -> void:
	if winner < 0 and not round_over and alive(1).is_empty() and not alive(0).is_empty():
		cleared += 1
		if not waves.is_empty():
			round_over = true
			_e("wave_won", alive(0)[0].i, -1, cleared)
			return
	for s: int in 2:
		if alive(s).is_empty() and winner < 0:
			winner = 1 - s
			_e("end", winner)


func _judge() -> void:
	var share: Array[float] = [0.0, 0.0]
	for u: Unit in units:
		if u.out == "":
			share[u.side] += u.hp / u.max_hp
	winner = 0 if share[0] > share[1] or (share[0] == share[1] and rng.range_int(0, 1) == 0) else 1
	_e("judge", winner)
	_e("end", winner)


func _pick_target(u: Unit) -> Unit:
	var foes: Array[Unit] = alive(1 - u.side)
	var best: Unit = _best_of(foes, u, u.shun)
	return best if best or u.shun.is_empty() else _best_of(foes, u, [])


## The enemy this fighter goes for, leaving out whom he will not touch.
func _best_of(foes: Array[Unit], u: Unit, shun: Array) -> Unit:
	var marked: int = focus[u.side] if int(u.g["loyalty"]) >= 15 else -1
	var friend: Unit = null
	if u.want == "guard":
		var ours: Array[Unit] = _side(u.side)
		friend = ours[int(u.ord.get("mark", 0)) % ours.size()]
		if friend == u or friend.out != "":
			friend = null
	var best: Unit = null
	var best_v: float = 1e9
	for f: Unit in foes:
		if f.fake > 0 or f.i in shun:
			continue
		if f.i == marked:
			return f
		var v: float = sqrt((u.x - f.x) * (u.x - f.x) + (u.y - f.y) * (u.y - f.y))
		match u.want:
			"near": pass
			"weak": v = v * 0.4 + f.hp / f.max_hp * 60.0 + f.armor * 0.08
			"strong": v = v * 0.4 - f.dmg * 1.5
			"mark": v = v * 0.3 + (0.0 if f.slot == int(u.ord.get("mark", u.slot)) else 80.0)
			"guard": v = _dist(friend, f) if friend else v
		if f.i == u.target:
			v -= 8.0
		if v < best_v:
			best_v = v
			best = f
	return best


func _nearest(u: Unit, list: Array[Unit]) -> Unit:
	var best: Unit = null
	for m: Unit in list:
		if m != u and (not best or _dist(u, m) < _dist(u, best)):
			best = m
	return best


func _dist(a: Unit, b: Unit) -> float:
	return sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y))


func _move(u: Unit, tx: float, ty: float, amount: float) -> void:
	var dx: float = tx - u.x
	var dy: float = ty - u.y
	var l: float = sqrt(dx * dx + dy * dy)
	if l < 0.01:
		return
	u.x = clampf(u.x + dx / l * amount, 5.0, W - 5.0)
	u.y = clampf(u.y + dy / l * amount, 6.0, H - 6.0)


## Chance (percent) that a beaten fighter dies. Yielding always saves a life.
func death_chance(u: Unit, mercy: int = 0) -> int:
	if wooden or u.out != "down" or u.g.has("beast"):
		return 0
	if u.by >= 0 and Glad.has(units[u.by].g, "noble"):
		return 0
	var c: int = 40 if u.side != winner else 22
	c -= int(u.d["survive"]) / 2 + mini(12, int(u.g["pop"]) / 6) + mercy
	if u.by >= 0 and Glad.has(units[u.by].g, "blood"):
		c += 8
	return clampi(c, 2, 45)


## Runs to the end without a viewer; the computer gives sensible orders between rounds.
func run_all() -> void:
	open()
	while winner < 0:
		step()
		if round_over and winner < 0:
			for s: int in 2:
				auto_orders(s)
			if winner < 0:
				next_round()


func auto_orders(s: int) -> void:
	if int(teams[s].get("id", 0)) != Game.ME and tac[s] != "" and Tactic.versus(tac[s], tac[1 - s]) < 0 and rng.range_int(1, 100) <= 15 + know[s] * 12:
		order(s, "tactic", Tactic.RING.find(Tactic.beaten_by(tac[1 - s])))
	var tired: Unit = null
	for u: Unit in alive(s):
		if not tired or u.st < tired.st:
			tired = u
	if tired and tired.st < 45.0:
		order(s, "shout", tired.i)


func result() -> Dictionary:
	var r: Dictionary = {"winner": winner, "ticks": tick, "units": []}
	for u: Unit in units:
		r["units"].append({
			"id": u.g["id"], "side": u.side, "out": u.out, "by": units[u.by].g["id"] if u.by >= 0 else -1,
			"hp": int(100.0 * u.hp / u.max_hp), "dealt": int(u.dealt), "saves": u.saves, "st": int(u.st),
			"death": death_chance(u),
		})
	return r
