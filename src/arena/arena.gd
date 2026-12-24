class_name Arena
extends Node3D
## Shows a Battle live: 3D fighters, crowd, camera and effects. The rules run in Battle; this only reads it.
## Blows are shown a moment after the rules decide them, so the swing has time to land.

signal logged(text: String)          ## commentary line
signal hp_changed
signal round_ended
signal fight_over

const S: float = 0.090               ## metres per battle unit
const TICK: float = 0.1
const LAND: float = 0.30             ## swing start -> blow lands
const SPEAR: Array[String] = ["hasta", "trident"]

static var _shaders: Dictionary = {}       ## code -> Shader
static var _ground: NoiseTexture2D
var b: Battle
var me: int = 0                      ## side shown at the bottom
var speed: float = 1.0
var paused: bool = true
var actors: Array[Actor] = []
var hp: Array[float] = []            ## what the bars show (delayed like the blows)
var cam: Camera3D
var _acc: float = 0.0
var _later: Array = []               ## [[time, Callable]]
var _time: float = 0.0
var _shake: float = 0.0
var _look: Vector3 = Vector3.ZERO
var _dist: float = 13.0
var _crowd: MultiMeshInstance3D
var _mood: String = "clear"
var _spot: int = 0
var _slow: float = 0.0               ## seconds left of slow motion
var _star: Actor                     ## who the camera is on meanwhile
var far: bool = false                ## the wide picture all the time
var _duel: Array = []                ## the two the camera follows closely for a moment
var _duel_t: float = 0.0
var _next_cut: float = 5.0
var _stop: float = 0.0               ## the picture stands still for a blink when a heavy blow lands
var _stains: Array[MeshInstance3D] = []
var _hold: Actor                     ## the camera stays on this one (the vote of the crowd)
var tones: Array[Color] = [Color.TRANSPARENT, Color.TRANSPARENT]   ## colour of each side's clothes
var _joy: float = 0.0
var _done: bool = false
var _fruit: Dictionary = {}          ## unit index -> apple on screen
var _dust: Array[CPUParticles3D] = []


class Actor:
	var f: Fighter
	var u: Battle.Unit
	var busy: float = 0.0            ## seconds left of a one-time move
	var pos: Vector3
	var last: Vector3
	var state: String = ""
	var out: bool = false
	var ring: MeshInstance3D
	var wide: float = 1.0            ## how much room the body needs


func setup(battle: Battle, my_side: int, league: int) -> void:
	b = battle
	me = my_side
	_mood = b.sky if b.sky != "clear" else "night" if b._hour >= 21 else "clear"
	Stage.light(self, Vector3(-42, -38, 0), 1.0, _mood)
	_build_place(league)
	for u: Battle.Unit in b.units:
		_enter(u)
	cam = Camera3D.new()
	cam.fov = 52
	add_child(cam)
	cam.current = true
	for i: int in 6:
		_dust.append(_make_dust())
	_aim(1.0)
	if _mood in ["rain", "dust"]:
		_weather()


func _enter(u: Battle.Unit) -> Actor:
	var a: Actor = Actor.new()
	a.u = u
	a.f = Beast.of(u.g["beast"]) if u.g.has("beast") else Fighter.make(Look.of(u.g), u.g["gear"], tones[u.side])
	add_child(a.f)
	a.pos = _where(u)
	a.last = a.pos
	a.f.position = a.pos
	a.f.rotation.y = 0.0 if u.side != me else PI
	a.wide = 1.35 if a.f is Beast else 1.0
	a.ring = _ring(Color(0.95, 0.72, 0.25) if u.side == me else Color(0.75, 0.12, 0.10))
	a.ring.scale *= Vector3(a.wide, 1, a.wide)
	a.f.add_child(a.ring)
	actors.append(a)
	hp.append(1.0)
	_loop(a, "idle")
	a.f.anim.seek(randf(), true)
	return a


## The next group runs in through the gate; the beaten one sinks into the sand.
func bring_wave() -> void:
	for a: Actor in actors:
		if a.u.side == 1 and a.out:
			var tw: Tween = create_tween()
			tw.tween_property(a.f, "position:y", -1.3, 1.1)
			tw.tween_callback(a.f.hide)
	while actors.size() < b.units.size():
		var a: Actor = _enter(b.units[actors.size()])
		a.pos += Vector3(0, 0, -3.5 if a.pos.z < 0.0 else 3.5)
		a.f.position = a.pos
		if a.f is Beast:
			_once(a, "roar", 1.0)
	_joy = 1.5


func begin() -> void:
	if actors.any(func(a: Actor) -> bool: return a.f is Beast):
		_growl(-3.0)
	else:
		App.sfx("horn", -5.0)
	_show(b.open())
	paused = false


func _where(u: Battle.Unit) -> Vector3:
	var k: float = 1.0 if me == 0 else -1.0
	return Vector3((u.y - Battle.H / 2.0) * S * k, 0.0, (Battle.W / 2.0 - u.x) * S * k)


func _process(delta: float) -> void:
	if not b:
		return
	_slow = maxf(0.0, _slow - delta)
	_stop = maxf(0.0, _stop - delta)
	var d: float = delta * speed * (0.22 if _slow > 0.0 else 1.0) * (0.04 if _stop > 0.0 else 1.0)
	_direct(delta)
	_time += d
	_joy = maxf(0.0, _joy - delta * 0.6)
	_wave_crowd()
	App.crowd(0.12 + minf(_joy, 1.0) * 0.7 + maxf(b.cheer[0], b.cheer[1]) * 0.003)
	if not paused and b.winner < 0 and not b.round_over:
		_acc = minf(_acc + d, 0.5)
		while _acc >= TICK and b.winner < 0 and not b.round_over:
			_acc -= TICK
			_show(b.step())
		if b.round_over and b.winner < 0:
			paused = true
			_after(0.7, func() -> void: round_ended.emit())
	var due: Array = _later.filter(func(l: Array) -> bool: return l[0] <= _time)
	if not due.is_empty():
		_later = _later.filter(func(l: Array) -> bool: return l[0] > _time)
		for l: Array in due:
			(l[1] as Callable).call()
	for a: Actor in actors:
		_move(a, d)
	_apples(d)
	_aim(1.0 - exp(-delta * 2.2))
	if b.winner >= 0 and not _done and _later.is_empty():
		_done = true
		_finish()


func _growl(db: float) -> void:
	for a: Actor in actors:
		if a.f is Beast and not a.out:
			App.sfx((a.f as Beast).kind, db, randf_range(0.92, 1.08))
			return


## Apples fly in from the stands, lie on the sand and end up in a hand.
func _apples(d: float) -> void:
	for x: Dictionary in b.apples:
		var i: int = x["for"]
		var k: float = 1.0 if me == 0 else -1.0
		var land: Vector3 = Vector3((float(x["y"]) - Battle.H / 2.0) * S * k, 0.10, (Battle.W / 2.0 - float(x["x"])) * S * k)
		if not _fruit.has(i):
			var m: MeshInstance3D = _add(_apple_mesh(), _mat(Color(0.78, 0.07, 0.05), 0.35))
			m.set_meta("from", Vector3((-1.0 if land.x < 0.0 else 1.0) * 7.6, 2.6, land.z - 1.5))
			m.set_meta("t", 0.0)
			m.position = m.get_meta("from")
			_fruit[i] = m
		var n: MeshInstance3D = _fruit[i]
		var t: float = minf(1.0, float(n.get_meta("t")) + d / (Battle.APPLE_FLY * TICK))
		n.set_meta("t", t)
		n.position = (n.get_meta("from") as Vector3).lerp(land, t) + Vector3(0, sin(t * PI) * 2.4, 0)
		n.rotation += Vector3(7, 4, 0) * d * (1.0 - t)
	for i: int in _fruit.keys():
		var a: Actor = actors[i]
		if a.u.eat > 0:
			_fruit[i].position = a.pos + a.f.basis.z * 0.30 + Vector3(0, 1.52, 0)
		elif not b.apples.any(func(x: Dictionary) -> bool: return x["for"] == i):
			_fruit[i].queue_free()
			_fruit.erase(i)


func _apple_mesh() -> Mesh:
	var s: SphereMesh = SphereMesh.new()
	s.radius = 0.13
	s.height = 0.24
	s.radial_segments = 12
	s.rings = 6
	return s


func _after(t: float, c: Callable) -> void:
	_later.append([_time + t, c])


func _move(a: Actor, d: float) -> void:
	a.busy -= d
	a.f.anim.speed_scale = speed * (0.22 if _slow > 0.0 else 1.0) * (0.04 if _stop > 0.0 else 1.0)
	if a.out:
		return
	var goal: Vector3 = _where(a.u)
	for o: Actor in actors:
		var gap: Vector3 = goal - o.pos
		var room: float = (a.wide + o.wide) / 2.0 * (1.15 if a.f is Beast or o.f is Beast else 1.0)
		if o != a and not o.out and gap.length() < room:
			goal += (gap.normalized() if gap.length() > 0.01 else Vector3.RIGHT) * (room - gap.length()) * 0.6
	a.pos = a.pos.lerp(goal, 1.0 - exp(-d * 9.0))
	var v: float = (a.pos - a.last).length() / maxf(d, 0.0001)
	a.last = a.pos
	a.f.position = a.pos
	var to: Vector3 = Vector3.ZERO
	if a.u.target >= 0 and b.winner < 0:
		to = actors[a.u.target].pos - a.pos
	if a.u.turned and _fruit.has(a.u.i):
		to = (_fruit[a.u.i] as Node3D).position - a.pos
	if to.length() > 0.05:
		a.f.rotation.y = lerp_angle(a.f.rotation.y, atan2(to.x, to.z), 1.0 - exp(-d * 10.0))
	if a.busy <= 0.0 and not _done:
		_loop(a, "run" if v > 1.1 else "walk" if v > 0.35 else "idle")


func _loop(a: Actor, state: String) -> void:
	var clip: String = state
	if state == "idle":
		clip = "idle_shield" if a.f.has_shield else "fists" if a.f.unarmed else "idle"
	clip = a.f.clip(clip)
	if a.state == clip and a.f.anim.is_playing():
		return
	a.state = clip
	var an: Animation = a.f.anim.get_animation(clip)
	an.loop_mode = Animation.LOOP_LINEAR if clip != "fists" else Animation.LOOP_PINGPONG
	a.f.play(clip, 1.0, 0.18)


func _once(a: Actor, clip: String, sec: float, blend: float = 0.08) -> void:
	clip = a.f.clip(clip)
	if a.out or not a.f.anim.has_animation(clip):
		return
	a.state = clip
	a.busy = sec
	var an: Animation = a.f.anim.get_animation(clip)
	an.loop_mode = Animation.LOOP_NONE
	a.f.play(clip, an.length / sec, blend)


func _swing(a: Actor) -> void:
	var w: String = a.f.weapon
	if a.f is Beast:
		if randf() < 0.35:
			_growl(-9.0)
	elif not a.f.unarmed:
		_after(LAND - 0.14, func() -> void: App.any("swish", 3, -15.0))
	if a.f.unarmed:
		_once(a, ["jab", "cross", "hook"].pick_random(), 0.62)
	elif w in SPEAR:
		_once(a, ["cut_c", "cross"].pick_random(), 0.72)
	elif w in ["axe", "mace", "stone_hammer", "nail_club", "cudgel"]:
		_once(a, ["slash", "cut_b"].pick_random(), 0.82)
	else:
		_once(a, ["cut_a", "cut_b", "cut_c", "slash"].pick_random(), 0.68)


func _show(events: Array) -> void:
	for e: Dictionary in events:
		_event(e)


func _event(e: Dictionary) -> void:
	var a: Actor = actors[e["a"]] if int(e["a"]) >= 0 and e["t"] not in ["water", "judge", "end", "enter"] else null
	var t: Actor = actors[e["b"]] if int(e["b"]) >= 0 else null
	match str(e["t"]):
		"hit", "crit":
			var crit: bool = e["t"] == "crit"
			var share: float = clampf(t.u.hp / t.u.max_hp, 0.0, 1.0)
			if a.busy <= 0.15 or a.state in ["run", "walk"]:
				_swing(a)
			_after(LAND, func() -> void:
				hp[t.u.i] = share
				hp_changed.emit()
				if t.busy <= 0.2:
					_once(t, "knock" if crit else ["hit", "hit_head"].pick_random(), 0.75 if crit else 0.42)
				_number(t, str(e["v"]), Color(1.0, 0.72, 0.18) if crit else Color(1, 0.95, 0.88), 1.5 if crit else 1.0)
				_puff(t.pos + Vector3(0, 1.1, 0), crit)
				App.any("hit", 4, -4.0 if crit else -9.0)
				if crit:
					_stop = 0.07
					_stain(t.pos, 0.55)
					_cut(a, t, 1.6)
					App.any("clash" if not a.f.unarmed and not (a.f is Beast) else "shield", 3, -9.0)
					App.sfx("cheer", -10.0, randf_range(0.95, 1.08))
					App.buzz(35)
					_shake = 0.16
					_joy = 1.0)
		"block", "dodge":
			if t.busy <= 0.15 or t.state in ["run", "walk"]:
				_swing(t)
			var blk: bool = e["t"] == "block"
			_after(LAND - 0.12, func() -> void:
				_once(a, ("shield" if a.f.has_shield else "block") if blk else "roll" if randf() < 0.25 else "hit", 0.5)
				_number(a, "دفاع" if blk else "جاخالی", Color(0.72, 0.82, 0.95) if blk else Color(0.75, 0.95, 0.7), 0.75)
				if blk:
					if a.f.has_shield:
						App.any("shield", 3, -6.0)
					elif not a.f.unarmed and t and not t.f.unarmed:
						App.any("clash", 4, -9.0)
					else:
						App.any("hit", 4, -15.0))
		"down", "yield":
			var low: float = 0.0 if e["t"] == "down" else clampf(a.u.hp / a.u.max_hp, 0.0, 1.0)
			var how: String = e["t"]
			_after(LAND + 0.05, func() -> void:
				hp[a.u.i] = low
				hp_changed.emit()
				_once(a, "die" if how == "down" else "yield", 1.4 if how == "down" else 2.0)
				a.out = true
				a.ring.visible = false
				_puff(a.pos, true)
				if how == "down" and not a.f is Beast:
					_stain(a.pos, 1.15)
				_joy = 1.0
				if how == "yield":
					_after(0.9, func() -> void: a.f.anim.pause())
				App.any("hit", 4, -3.0)
				App.sfx("cheer" if how == "down" else "boo", -5.0, randf_range(0.92, 1.05)))
			if b.winner >= 0:                    # the blow that ends it all: slow and close
				_after(LAND - 0.10, func() -> void:
					_slow = 1.5
					_star = a
					App.buzz(80))
		"apple_head":
			_once(a, "hit_head", 0.8)
			_number(a, "تق!", Color(1.0, 0.45, 0.35), 1.2)
			hp[a.u.i] = clampf(a.u.hp / a.u.max_hp, 0.0, 1.0)
			hp_changed.emit()
			_joy = 1.0
			App.sfx("card_slam_2", -4.0, 1.4)
		"apple_take":
			_once(a, "block", Battle.APPLE_EAT * TICK)
			App.sfx("select", -8.0, 1.3)
		"apple_eaten":
			hp[a.u.i] = clampf(a.u.hp / a.u.max_hp, 0.0, 1.0)
			hp_changed.emit()
			_number(a, "+%d" % e["v"], Color(0.62, 0.95, 0.45), 1.3)
			App.sfx("power_up", -6.0, 1.2)
		"apple_lost":
			_number(a, "سیبش افتاد!", Color(1.0, 0.6, 0.4), 0.9)
			_joy = 1.0
		"play_dead":
			_once(a, "die", 1.2)
			a.busy = 3.0
		"rise":
			_once(a, "getup", 0.5)
		"show":
			var best: bool = int(e["v"]) == 2
			_once(a, "cut_c", 0.8)
			_number(a, Battle.SHOW[a.u.g["cls"]], Color(1.0, 0.82, 0.3), 1.7 if best else 1.2)
			_puff(a.pos, true)
			_joy = 2.0
			App.sfx("power_up", -4.0, 0.9)
			if best:
				_slow = 0.9
				_star = a
				_shake = 0.22
				App.buzz(70)
		"show_miss":
			_once(a, "knock", 0.9)
			_number(a, "لغزید!", Color(1.0, 0.5, 0.4), 1.1)
			App.sfx("boo", -4.0)
		"charge", "duo":
			_puff(a.pos, true)
			_swing(a)
			if t and e["t"] == "duo":
				_swing(t)
		"whirl":
			_once(a, "cut_c", 0.8)
			_puff(a.pos, true)
		"net_trap", "net_fail":
			_once(a, "throw", 0.8)
		"war_cry", "last_breath", "second_wind", "shout", "tactic":
			_once(a, "proud", 0.9)
			_joy = 1.0
			App.sfx("power_up", -8.0, 0.8)
		"shield_wall":
			_once(a, "shield", 0.8)
		"poem", "trick":
			_once(a, "cheer", 1.2)
			App.sfx("boo", -9.0)
	var line: String = Talk.line(e, b)
	if line != "":
		_after(0.0 if e["t"] in ["poem", "trick"] else LAND, func() -> void: logged.emit(line))


func _finish() -> void:
	for a: Actor in actors:
		if a.u.out == "":
			var c: String = a.f.clip(["cheer", "dance", "proud"][a.u.slot % 3])
			a.f.anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR
			a.busy = 99.0
			a.f.play(c, 1.0, 0.3)
	_joy = 3.0
	App.sfx("cheer", -3.0)
	await get_tree().create_timer(1.6).timeout
	fight_over.emit()


## The vote of the crowd: everybody looks at the one on the sand.
func hold(i: int) -> void:
	paused = true
	speed = 1.0
	_hold = actors[i]
	_joy = 1.2


## Thumb up: he stands up again. Thumb down: he stays.
func fate(i: int, dead: bool) -> void:
	var a: Actor = actors[i]
	_joy = 3.0 if not dead else 0.0
	if dead:
		_shake = 0.25
		_puff(a.pos, true)
	else:
		var c: String = a.f.clip("getup")
		if a.f.anim.has_animation(c):
			a.f.anim.get_animation(c).loop_mode = Animation.LOOP_NONE
			a.f.play(c, 1.0, 0.15)


## Straight to the end (the skip button).
func skip() -> void:
	if b.winner >= 0 or b.round_over:
		return
	while b.winner < 0:
		b.step()
		if b.wave_won():                                  # the owner decides whether to go on
			break
		if b.round_over and b.winner < 0:
			b.auto_orders(me)
			b.auto_orders(1 - me)
			if b.winner < 0:
				b.next_round()
	_later.clear()
	for a: Actor in actors:
		hp[a.u.i] = clampf(a.u.hp / a.u.max_hp, 0.0, 1.0)
		if a.u.out != "" and not a.out:
			_once(a, "die" if a.u.out == "down" else "yield", 0.8)
			a.out = true
			a.ring.visible = false
	hp_changed.emit()
	if b.wave_won():
		paused = true
		round_ended.emit()


# ------------------------------------------------------------------ camera, effects, place

## Every few seconds the picture goes close to the hottest pair, like on television, and back again.
func _direct(delta: float) -> void:
	_duel_t = maxf(0.0, _duel_t - delta)
	if _duel_t <= 0.0:
		_duel = []
		_next_cut -= delta
	if far or paused or _next_cut > 0.0 or b.winner >= 0:
		return
	_next_cut = randf_range(3.5, 6.0)
	var best: Actor = null
	var low: float = 9.0
	for a: Actor in actors:
		if a.out or a.u.target < 0 or actors[a.u.target].out or a.pos.distance_to(actors[a.u.target].pos) > 2.6:
			continue
		var v: float = a.u.hp / a.u.max_hp + actors[a.u.target].u.hp / actors[a.u.target].u.max_hp
		if v < low:
			low = v
			best = a
	if best:
		_cut(best, actors[best.u.target], 2.6)


func _cut(a: Actor, t: Actor, sec: float) -> void:
	if not far and a and t and _duel_t < sec:
		_duel = [a, t]
		_duel_t = sec


## Dark marks that stay on the sand until the end.
func _stain(at: Vector3, r: float) -> void:
	var m: MeshInstance3D
	if _stains.size() < 14:
		var q: PlaneMesh = PlaneMesh.new()
		q.size = Vector2(1, 1)
		m = _add(q, _shader("shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never; instance uniform float seed = 0.0; float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1)) + seed) * 43758.5); } float n(vec2 p) { vec2 i = floor(p); vec2 f = smoothstep(0.0, 1.0, fract(p)); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); } void fragment() { vec2 q = UV - 0.5; float a = atan(q.y, q.x); float d = length(q) * 2.0 + n(vec2(a * 3.0, seed)) * 0.35 + n(UV * 14.0) * 0.18; ALBEDO = vec3(0.16, 0.035, 0.02); ALPHA = smoothstep(0.95, 0.55, d) * 0.55; }"))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		m = _stains.pop_front()
	_stains.append(m)
	m.position = Vector3(at.x + randf_range(-0.3, 0.3), 0.012 + 0.0008 * (_stains.size() % 14), at.z + randf_range(-0.3, 0.3))
	m.rotation.y = randf() * TAU
	m.scale = Vector3(r, 1, r) * randf_range(0.8, 1.2)


func _aim(k: float) -> void:
	var lo: Vector3 = Vector3(99, 0, 99)
	var hi: Vector3 = -lo
	for a: Actor in actors:
		if a.u.out == "" or b.winner >= 0:
			lo = lo.min(a.pos)
			hi = hi.max(a.pos)
	var mid: Vector3 = (lo + hi) / 2.0
	var want: float = 3.9 if _slow > 0.0 else clampf(maxf((hi.x - lo.x) * 1.55, (hi.z - lo.z) * 0.85) + 4.4, 6.2, 17.5)
	if _slow <= 0.0:                    # nobody may stand outside the picture, the near row least of all
		var view: Vector2 = cam.get_viewport().get_visible_rect().size
		var side: float = tan(deg_to_rad(cam.fov / 2.0)) * (view.x / maxf(1.0, view.y) if cam.keep_aspect == Camera3D.KEEP_HEIGHT else 1.0)
		for a: Actor in actors:
			if a.u.out == "" or b.winner >= 0:
				var r: Vector3 = a.pos - mid
				want = clampf(maxf(want, (absf(r.x) + 0.55) / side + r.z * 0.78), 6.2, 21.0)
		if not _duel.is_empty():
			# close, but not so close that the others fall out of the picture
			mid = mid.lerp(((_duel[0] as Actor).pos + (_duel[1] as Actor).pos) / 2.0, 0.62)
			want = lerpf(want, 5.0 + (_duel[0] as Actor).pos.distance_to((_duel[1] as Actor).pos) * 0.5, 0.55)
	if _hold:                           # a little lower, the sheet covers the bottom of the screen
		mid = _hold.pos + Vector3(0, -0.5, 1.15)
		want = 6.3
	elif _slow > 0.0 and _star:
		mid = _star.pos
		k = minf(1.0, k * 3.0)
	_look = _look.lerp(mid + Vector3(0, 0.7, 0.3 + (0.0 if _hold else _dist * 0.055)), k)      # the lower panel must not cover our own men
	_dist = lerpf(_dist, want, k)
	_shake = maxf(0.0, _shake - 0.012)
	cam.position = _look + Vector3(0, 0.62, 0.78) * _dist + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _shake
	cam.look_at(_look)


func _ring(c: Color) -> MeshInstance3D:
	var m: MeshInstance3D = MeshInstance3D.new()
	var t: TorusMesh = TorusMesh.new()
	t.inner_radius = 0.40
	t.outer_radius = 0.46
	t.rings = 24
	t.ring_segments = 4
	m.mesh = t
	m.scale.y = 0.15
	m.position.y = 0.02
	var s: StandardMaterial3D = StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.albedo_color = c
	m.material_override = s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


func _number(a: Actor, text: String, c: Color, k: float) -> void:
	var l: Label3D = Label3D.new()
	l.text = Fa.digits(text)
	l.font = UI.TITLE
	l.font_size = 64
	l.outline_size = 18
	l.outline_modulate = Color(0.12, 0.05, 0.03)
	l.modulate = c
	l.pixel_size = 0.0062 * k
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	# each new one takes the next of four places round the head, so that they stay readable
	_spot = (_spot + 1) % 4
	l.position = a.pos + Vector3([-0.42, 0.42, -0.1, 0.12][_spot], 1.9 + 0.3 * (_spot / 2), 0)
	add_child(l)
	var tw: Tween = create_tween().set_parallel()
	tw.tween_property(l, "position:y", l.position.y + 0.9, 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.5)
	tw.tween_property(l, "outline_modulate:a", 0.0, 0.35).set_delay(0.5)
	tw.chain().tween_callback(l.queue_free)


## Rain or flying sand in front of the camera.
func _weather() -> void:
	var rain: bool = _mood == "rain"
	var p: CPUParticles3D = CPUParticles3D.new()
	p.amount = 170 if rain else 90
	p.lifetime = 0.55 if rain else 1.5
	p.preprocess = 1.5
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(3.4, 2.6, 1.6)
	p.position = Vector3(0.4, 2.2, -4.6) if rain else Vector3(-3.0, 0, -4.6)
	p.direction = Vector3(-0.12, -1, 0) if rain else Vector3(1, 0.05, 0.1)
	p.spread = 2 if rain else 12
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 10.0 if rain else 3.5
	p.initial_velocity_max = 13.0 if rain else 7.0
	p.particle_flag_align_y = true
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.4
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(0.012, 0.42) if rain else Vector2(0.02, 0.16)
	var m: StandardMaterial3D = _mat(Color(0.75, 0.85, 1.0, 0.34) if rain else Color(0.92, 0.70, 0.42, 0.5))
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = true
	q.material = m
	p.mesh = q
	p.local_coords = true
	cam.add_child(p)


func _make_dust() -> CPUParticles3D:
	var p: CPUParticles3D = CPUParticles3D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 14
	p.lifetime = 0.7
	p.direction = Vector3.UP
	p.spread = 80
	p.initial_velocity_min = 0.6
	p.initial_velocity_max = 2.0
	p.gravity = Vector3(0, -1.5, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.5
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(0.22, 0.22)
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	var g: GradientTexture2D = GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(0.5, 0.0)
	g.width = 32
	g.height = 32
	g.gradient = Gradient.new()
	g.gradient.colors = PackedColorArray([Color(1, 1, 1, 0.75), Color(1, 1, 1, 0)])
	m.albedo_texture = g
	q.material = m
	p.mesh = q
	var fade: Gradient = Gradient.new()
	fade.colors = PackedColorArray([Color(0.92, 0.76, 0.52, 0.85), Color(0.85, 0.68, 0.45, 0)])
	p.color_ramp = fade
	add_child(p)
	return p


func _puff(at: Vector3, big: bool) -> void:
	var p: CPUParticles3D = _dust.pop_front()
	_dust.append(p)
	p.position = at
	p.initial_velocity_max = 2.8 if big else 1.4
	p.restart()


func _mat(c: Color, rough: float = 0.95) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m


func _add(mesh: Mesh, mat: Material, at: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var m: MeshInstance3D = MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.position = at
	add_child(m)
	return m


const STONE: String = "shader_type spatial; render_mode cull_disabled;
uniform vec3 base : source_color; uniform float brick = 1.0; uniform float high = 1.0; uniform float shade = 1.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
void fragment() {
	vec2 q = UV; vec3 c;
	if (brick > 0.5) {                     // rows of stone blocks
		q *= vec2(1.15, 2.7); float row = floor(q.y); q.x += 0.5 * mod(row, 2.0);
		vec2 id = floor(q); vec2 f = fract(q);
		float gap = smoothstep(0.0, 0.05, min(f.x, 1.0 - f.x) * 0.9) * smoothstep(0.0, 0.10, min(f.y, 1.0 - f.y));
		c = base * (0.80 + 0.32 * h(id)) * mix(0.42, 1.0, gap) * (0.92 + 0.16 * f.y);
	} else {                               // upright planks
		float n = floor(UV.x * 4.0); float f = fract(UV.x * 4.0);
		float grain = sin((UV.x * 90.0 + sin(UV.y * 5.0 + n * 9.0) * 1.6)) * 0.5 + 0.5;
		c = base * (0.72 + 0.42 * h(vec2(n, 3.0))) * (0.86 + 0.18 * grain) * mix(0.35, 1.0, smoothstep(0.0, 0.07, min(f, 1.0 - f)));
	}
	float y = clamp(UV.y / high, 0.0, 1.0);
	c *= mix(vec3(0.55, 0.44, 0.36), vec3(1.0), smoothstep(0.0, 0.55, y));      // sand and dirt at the foot
	c += base * 0.35 * smoothstep(0.93, 0.99, y);                               // worn light edge
	ALBEDO = c * shade; ROUGHNESS = 0.95; SPECULAR = 0.15;
}"
const SAND: String = "shader_type spatial;
uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap; uniform float wet = 0.0; uniform vec3 tone = vec3(1.0);
varying vec3 at;
void vertex() { at = VERTEX; }
void fragment() {
	vec2 p = at.xz;
	vec3 a = texture(grain, p * 0.21).rgb; vec3 b = texture(grain, p.yx * 0.047 + 0.3).rgb; vec3 d = texture(grain, p * 0.83 + 0.1).rgb;
	vec3 c = a * 0.42 + b * 0.36 + d * 0.26;
	float r = length(p / vec2(0.8, 1.0));
	float rake = sin(r * 21.0 + b.r * 22.0) * 0.5 + 0.5;                         // raked rings, half worn away
	c *= 1.0 - 0.10 * rake * smoothstep(3.0, 8.0, r);
	c *= mix(1.0, 0.42, smoothstep(7.6, 9.7, r));                                // shade under the wall
	c = mix(c, c * vec3(0.66, 0.60, 0.60), smoothstep(-0.4, 0.6, p.x * 0.55 - p.y * 0.35 - 3.6 + b.r * 1.2) * 0.75);   // shadow of the stands
	c *= 1.0 + 0.16 * smoothstep(5.0, 0.0, r);
	float pool = wet * smoothstep(0.40, 0.33, b.r);
	c = mix(c, c * 0.62, wet) * tone; c = mix(c, vec3(0.20, 0.21, 0.23), pool * 0.7);
	ALBEDO = c; ROUGHNESS = mix(1.0 - wet * 0.25, 0.12, pool); SPECULAR = 0.35 * wet;
}"
const PEOPLE: String = "shader_type spatial; render_mode cull_disabled, unshaded, depth_draw_opaque;
uniform sampler2D who : source_color, filter_linear_mipmap;
uniform float joy = 0.0;
varying vec3 dim;
void vertex() {
	float seed = INSTANCE_CUSTOM.y; float beat = sin(TIME * (5.0 + seed * 2.0) + seed * 40.0);
	float up = step(1.0 - joy * 1.15, fract(seed * 7.13 + floor(TIME * 0.8 + seed * 5.0) * 0.37)) ;
	vec3 right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec3 o = MODEL_MATRIX[3].xyz; float k = length(MODEL_MATRIX[1].xyz);
	vec3 w = o + right * VERTEX.x * k * (INSTANCE_CUSTOM.z > 0.5 ? -1.0 : 1.0) + vec3(0.0, 1.0, 0.0) * (VERTEX.y * k + abs(beat) * (0.02 + joy * 0.20 * up));
	w += right * beat * 0.035 * UV.y * -1.0;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
	UV = vec2((UV.x + INSTANCE_CUSTOM.x) / 8.0, (UV.y + (up > 0.5 ? 0.0 : 1.0)) * 0.5);
	dim = COLOR.rgb;
}
void fragment() {
	vec4 c = texture(who, UV);
	if (c.a < 0.5) discard;
	ALBEDO = c.rgb * dim;
}"


func _shader(code: String, p: Dictionary = {}) -> ShaderMaterial:
	if not _shaders.has(code):               # the same words are the same program: built once, used in every fight
		var s: Shader = Shader.new()
		s.code = code
		_shaders[code] = s
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = _shaders[code]
	for k: String in p:
		m.set_shader_parameter(k, p[k])
	return m


## Round tier: a flat ring step of the stands (drawn from inside). UV runs in metres.
func _tier(r0: float, r1: float, y0: float, y1: float, mat: Material) -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in 64:
		var a0: float = TAU * i / 64.0
		var a1: float = TAU * (i + 1) / 64.0
		var d0: Vector3 = Vector3(cos(a0) * 0.80, 0, sin(a0))
		var d1: Vector3 = Vector3(cos(a1) * 0.80, 0, sin(a1))
		var u0: float = a0 * r0 * 0.9
		var u1: float = a1 * r0 * 0.9
		var q: Array = [d0 * r0 + Vector3(0, y0, 0), d1 * r0 + Vector3(0, y0, 0), d1 * r0 + Vector3(0, y1, 0), d0 * r0 + Vector3(0, y1, 0)]
		var p: Array = [d0 * r0 + Vector3(0, y1, 0), d1 * r0 + Vector3(0, y1, 0), d1 * r1 + Vector3(0, y1, 0), d0 * r1 + Vector3(0, y1, 0)]
		var h: float = y1 - y0
		for f: Array in [
			[q, -(d0 + d1).normalized(), [Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, h), Vector2(u0, h)]],
			[p, Vector3.UP, [Vector2(u0, h * 0.7), Vector2(u1, h * 0.7), Vector2(u1, h * 0.7), Vector2(u0, h * 0.7)]],
		]:
			for k: int in ([0, 2, 1, 0, 3, 2] if f[1] == Vector3.UP else [0, 1, 2, 0, 2, 3]):
				st.set_normal(f[1])
				st.set_uv(f[2][k])
				st.add_vertex(f[0][k])
	var m: MeshInstance3D = _add(st.commit(), mat)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The painted ground, the same for every arena. Costly to reckon, so it is kept.
static func _sand() -> NoiseTexture2D:
	if _ground:
		return _ground
	var n: FastNoiseLite = FastNoiseLite.new()
	n.seed = 4
	n.frequency = 0.03
	n.fractal_octaves = 5
	var tex: NoiseTexture2D = NoiseTexture2D.new()
	tex.noise = n
	tex.seamless = true
	tex.generate_mipmaps = true
	tex.width = 512
	tex.height = 512
	var g: Gradient = Gradient.new()
	g.colors = PackedColorArray([Color(0.38, 0.29, 0.20), Color(0.43, 0.335, 0.235), Color(0.48, 0.385, 0.28)])
	g.offsets = PackedFloat32Array([0.25, 0.5, 0.8])
	tex.color_ramp = g
	_ground = tex
	return tex


## 0 village pit of planks .. 4 the Colosseum: higher walls, more steps, marble, more people.
func _build_place(league: int) -> void:
	var rich: int = 5 - ceili(league / 2.0)
	var upper: bool = league % 2 == 1               # the better league of the two that share a kind of arena
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(40, 40)
	_add(plane, _shader(SAND, {
		"grain": _sand(),
		"wet": 1.0 if _mood == "rain" else 0.0,
		"tone": {"night": Vector3(0.80, 0.84, 0.86), "heat": Vector3(1.10, 1.04, 0.95), "dust": Vector3(0.86, 0.90, 0.98)}.get(_mood, Vector3.ONE),
	}))
	var wall: Color = [Color(0.40, 0.26, 0.15), Color(0.50, 0.36, 0.23), Color(0.60, 0.44, 0.31), Color(0.70, 0.58, 0.44), Color(0.82, 0.74, 0.62)][rich]
	if upper:
		wall = wall.lerp(Color(0.86, 0.78, 0.66), 0.22)
	var r: float = 9.6
	var brick: float = 0.0 if rich == 0 else 1.0
	var top: float = 1.25 + rich * 0.18
	_tier(r, r + 0.35, 0.0, top, _shader(STONE, {"base": wall, "brick": brick, "high": top}))
	if rich >= 2:                                        # painted red band with a gold line, as in the great arenas
		_tier(r - 0.02, r, top * 0.62, top * 0.80, _mat2(Color(0.42, 0.07, 0.05)))
		_tier(r - 0.03, r, top * 0.80, top * 0.83, _mat2(Color(0.80, 0.56, 0.20)))
	var steps: int = 3 + rich + int(upper)
	var y: float = top + 0.05
	for i: int in steps:
		_tier(r + 0.35 + i * 0.95, r + 1.35 + i * 0.95, y + i * 0.5 - 0.5, y + i * 0.5, _shader(STONE, {"base": wall, "brick": brick, "high": 0.5, "shade": 0.62 - 0.04 * i}))
	_tier(
		r + 0.35 + steps * 0.95,
		r + 1.2 + steps * 0.95,
		y + steps * 0.5 - 0.6,
		y + steps * 0.5 + 2.2,
		_shader(STONE, {"base": wall, "brick": brick, "high": 2.8, "shade": 0.45})
	)
	for k: int in 2:                                     # a gate for each side
		_gate(Vector3(0, 0, (r - 0.02) * (1 if k == 0 else -1)), top, wall, k == 0)
	if rich <= 1:                                        # wooden posts
		for i: int in 30:
			var a: float = TAU * (i + 0.5) / 30.0
			if absf(cos(a)) < 0.2:
				continue
			var c: CylinderMesh = CylinderMesh.new()
			c.top_radius = 0.07
			c.bottom_radius = 0.09
			c.height = top + 0.35
			c.radial_segments = 7
			_add(c, _mat(wall.darkened(0.25)), Vector3(cos(a) * 0.8 * (r - 0.05), top * 0.5 + 0.1, sin(a) * (r - 0.05)))
	var flag: ShaderMaterial = _shader("shader_type spatial; render_mode cull_disabled; uniform vec3 cloth : source_color;
void vertex() { float k = 1.0 - UV.y; VERTEX.z += sin(TIME * 2.3 + MODEL_MATRIX[3].x * 3.0 + UV.y * 5.0) * 0.05 * UV.y; }
void fragment() { vec2 q = abs(UV - 0.5) * 2.0; float cut = step(0.86 + 0.14 * q.x, UV.y); if (cut > 0.5) discard;
	float edge = step(0.80, q.x) * step(q.x, 0.90) + step(0.03, UV.y) * step(UV.y, 0.07);
	vec2 c = (UV - vec2(0.5, 0.42)) * vec2(1.0, 1.75); float sun = step(length(c), 0.17) + step(length(c), 0.30 + 0.05 * sin(atan(c.y, c.x) * 8.0)) * step(0.22, length(c));
	ALBEDO = mix(cloth, vec3(0.80, 0.54, 0.16), clamp(edge + sun, 0.0, 1.0)) * (0.85 + 0.2 * sin(UV.x * 9.0 + TIME * 2.0)); ROUGHNESS = 0.9; }", {"cloth": Color(0.45, 0.05, 0.04)})
	for i: int in 10 + rich * 2:                         # banners
		var a: float = TAU * (i + 0.5) / (10 + rich * 2)
		if absf(cos(a)) < 0.2:                           # the gates stand there
			continue
		var q: QuadMesh = QuadMesh.new()
		q.size = Vector2(0.72, 1.35)
		var o: MeshInstance3D = _add(q, flag, Vector3(cos(a) * 0.8 * (r - 0.06), top - 0.42, sin(a) * (r - 0.06)))
		o.scale = Vector3.ONE * (0.75 + rich * 0.10)
		o.look_at_from_position(o.position, Vector3(o.position.x * 2, o.position.y, o.position.z * 2))
	for i: int in 8:                                     # fire bowls on the wall
		var a: float = TAU * i / 8.0 + 0.2
		_fire(Vector3(cos(a) * 0.8 * (r + 0.15), top + 0.18, sin(a) * (r + 0.15)))
	_build_crowd(r, y, steps, rich)


func _mat2(c: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = _mat(c)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _gate(at: Vector3, top: float, wall: Color, _near: bool) -> void:
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(2.9, top + 0.5)
	var m: MeshInstance3D = _add(q, _shader("shader_type spatial; render_mode cull_disabled; uniform vec3 stone : source_color; uniform float tall;
void fragment() { vec2 p = vec2((UV.x - 0.5) * 2.9, (1.0 - UV.y) * tall); float ar = tall - 1.42; vec2 c = vec2(p.x, max(p.y - ar, 0.0)); float d = length(c);
	if (d > 1.40) discard;
	vec3 o; if (d > 1.02) { float s = fract(atan(c.y, abs(p.x)) * 4.0); o = stone * 1.12 * mix(0.45, 1.0, smoothstep(0.0, 0.12, min(s, 1.0 - s))) * (0.75 + 0.35 * smoothstep(1.02, 1.1, d)); }
	else { vec2 g = abs(fract(p * vec2(3.4, 3.0)) - 0.5); float bar = max(smoothstep(0.34, 0.40, g.x), smoothstep(0.38, 0.44, g.y)); o = mix(vec3(0.012, 0.008, 0.006), vec3(0.15, 0.12, 0.10), bar) * (0.6 + 0.5 * p.y); }
	ALBEDO = o; ROUGHNESS = 0.8; }", {"stone": wall.lightened(0.06), "tall": top + 0.5}), at + Vector3(0, (top + 0.5) / 2.0, 0))
	m.position.z *= 0.992


func _fire(at: Vector3) -> void:
	var c: CylinderMesh = CylinderMesh.new()
	c.top_radius = 0.20
	c.bottom_radius = 0.07
	c.height = 0.26
	c.radial_segments = 10
	_add(c, _mat(Color(0.16, 0.10, 0.06), 0.5), at)
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(0.75, 1.0)
	var f: MeshInstance3D = _add(q, _shader("shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
void vertex() { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], vec4(0.0, 1.0, 0.0, 0.0), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); vec4 h = fract(sin(vec4(dot(i, vec2(12.9, 78.2)), dot(i + vec2(1.0, 0.0), vec2(12.9, 78.2)), dot(i + vec2(0.0, 1.0), vec2(12.9, 78.2)), dot(i + vec2(1.0), vec2(12.9, 78.2)))) * 43758.5); return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y); }
void fragment() { vec2 p = vec2(UV.x - 0.5, 1.0 - UV.y); float w = n(vec2(p.x * 6.0, p.y * 4.0 - TIME * 3.2) + NODE_POSITION_WORLD.xz) - 0.5; float d = abs(p.x + w * 0.28 * p.y) / (0.20 * (1.05 - p.y)) + p.y * 0.75 - w * 0.5; float f = smoothstep(1.05, 0.25, d) * smoothstep(0.0, 0.08, p.y);
	float glow = exp(-dot((p - vec2(0.0, 0.28)) * vec2(1.6, 1.4), (p - vec2(0.0, 0.28)) * vec2(1.6, 1.4)) * 14.0) * 0.22;
	ALBEDO = mix(vec3(1.0, 0.22, 0.03), vec3(1.0, 0.85, 0.35), f) * (f + glow); }"), at + Vector3(0, 0.55, 0))
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The stands: photographs of our own people on small cards that turn to the camera, wave and jump in the shader.
func _build_crowd(r: float, y: float, steps: int, rich: int) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	var at: Array[Transform3D] = []
	var kind: Array[Color] = []
	var dim: Array[Color] = []
	for i: int in steps:
		var rr: float = r + 0.80 + i * 0.95
		var n: int = int(rr * 8.4)
		for k: int in n:
			if rng.randf() > 0.55 + rich * 0.11:
				continue
			var a: float = TAU * (k + rng.randf() * 0.45) / n
			if sin(a) > 0.35:                            # behind the camera, never seen
				continue
			at.append(Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.80, 0.94)), Vector3(cos(a) * 0.8 * rr, y + i * 0.5 - 0.28, sin(a) * rr)))
			kind.append(Color(rng.randi() % 8, rng.randf(), rng.randf(), 0))
			dim.append(({"night": Color(0.50, 0.55, 0.72), "rain": Color(0.72, 0.80, 0.88)}.get(_mood, Color.WHITE) as Color) * (rng.randf_range(0.62, 0.82) - 0.05 * i))
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	var q: QuadMesh = QuadMesh.new()
	q.size = Vector2(1.34, 2.42)
	q.center_offset = Vector3(0, 1.1, 0)
	mm.mesh = q
	mm.instance_count = at.size()
	for i: int in at.size():
		mm.set_instance_transform(i, at[i])
		mm.set_instance_custom_data(i, kind[i])
		mm.set_instance_color(i, dim[i])
	_crowd = MultiMeshInstance3D.new()
	_crowd.multimesh = mm
	_crowd.material_override = _shader(PEOPLE, {"who": load("res://assets/arena/crowd.webp")})
	_crowd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_crowd)


func _wave_crowd() -> void:
	if _crowd:
		(_crowd.material_override as ShaderMaterial).set_shader_parameter("joy", 0.08 + minf(_joy, 1.0) * 0.8)
