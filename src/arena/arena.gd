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
var _crowd_at: Array[Transform3D] = []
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
	Stage.light(self)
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


func _enter(u: Battle.Unit) -> Actor:
	var a: Actor = Actor.new()
	a.u = u
	a.f = Beast.of(u.g["beast"]) if u.g.has("beast") else Fighter.make(Look.of(u.g), u.g["gear"])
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
	_show(b.open())
	paused = false


func _where(u: Battle.Unit) -> Vector3:
	var k: float = 1.0 if me == 0 else -1.0
	return Vector3((u.y - Battle.H / 2.0) * S * k, 0.0, (Battle.W / 2.0 - u.x) * S * k)


func _process(delta: float) -> void:
	if not b:
		return
	var d: float = delta * speed
	_time += d
	_joy = maxf(0.0, _joy - delta * 0.6)
	_wave_crowd()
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
	a.f.anim.speed_scale = speed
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
				App.sfx("card_slam" if crit else "card_place", -4.0 if crit else -9.0, randf_range(0.85, 1.2))
				if crit:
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
					App.sfx("select", -8.0, randf_range(0.6, 0.8)))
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
				_joy = 1.0
				if how == "yield":
					_after(0.9, func() -> void: a.f.anim.pause())
				App.sfx("destroy" if how == "down" else "power_down", -6.0, 0.8))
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
		"war_cry", "last_breath", "second_wind", "shout":
			_once(a, "proud", 0.9)
			_joy = 1.0
			App.sfx("power_up", -8.0, 0.8)
		"shield_wall":
			_once(a, "shield", 0.8)
		"poem", "trick":
			_once(a, "cheer", 1.2)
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
	await get_tree().create_timer(1.6).timeout
	fight_over.emit()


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

func _aim(k: float) -> void:
	var lo: Vector3 = Vector3(99, 0, 99)
	var hi: Vector3 = -lo
	for a: Actor in actors:
		if a.u.out == "" or b.winner >= 0:
			lo = lo.min(a.pos)
			hi = hi.max(a.pos)
	var mid: Vector3 = (lo + hi) / 2.0
	var want: float = clampf(maxf((hi.x - lo.x) * 1.55, (hi.z - lo.z) * 0.85) + 5.4, 7.4, 17.5)
	_look = _look.lerp(mid + Vector3(0, 0.7, 0.3), k)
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
	l.position = a.pos + Vector3(randf_range(-0.25, 0.25), 2.0, 0)
	add_child(l)
	var tw: Tween = create_tween().set_parallel()
	tw.tween_property(l, "position:y", 2.9, 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.5)
	tw.tween_property(l, "outline_modulate:a", 0.0, 0.35).set_delay(0.5)
	tw.chain().tween_callback(l.queue_free)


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


## Round tier: a flat ring step of the stands (drawn from inside).
func _tier(r0: float, r1: float, y0: float, y1: float, mat: Material) -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in 48:
		var a0: float = TAU * i / 48.0
		var a1: float = TAU * (i + 1) / 48.0
		var d0: Vector3 = Vector3(cos(a0) * 0.80, 0, sin(a0))
		var d1: Vector3 = Vector3(cos(a1) * 0.80, 0, sin(a1))
		var q: Array = [d0 * r0 + Vector3(0, y0, 0), d1 * r0 + Vector3(0, y0, 0), d1 * r0 + Vector3(0, y1, 0), d0 * r0 + Vector3(0, y1, 0)]
		var p: Array = [d0 * r0 + Vector3(0, y1, 0), d1 * r0 + Vector3(0, y1, 0), d1 * r1 + Vector3(0, y1, 0), d0 * r1 + Vector3(0, y1, 0)]
		for f: Array in [[q, -(d0 + d1).normalized()], [p, Vector3.UP]]:
			for k: int in ([0, 2, 1, 0, 3, 2] if f[1] == Vector3.UP else [0, 1, 2, 0, 2, 3]):
				st.set_normal(f[1])
				st.add_vertex(f[0][k])
	(mat as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	var m: MeshInstance3D = _add(st.commit(), mat)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_place(league: int) -> void:
	var rich: int = 5 - league                          # 0 village pit .. 4 Colosseum
	var sand: StandardMaterial3D = _mat(Color.WHITE, 1.0)
	var n: FastNoiseLite = FastNoiseLite.new()
	n.seed = 4
	n.frequency = 0.03
	n.fractal_octaves = 5
	var tex: NoiseTexture2D = NoiseTexture2D.new()
	tex.noise = n
	tex.seamless = true
	tex.width = 512
	tex.height = 512
	var g: Gradient = Gradient.new()
	g.colors = PackedColorArray([Color(0.40, 0.29, 0.19), Color(0.47, 0.35, 0.235), Color(0.53, 0.405, 0.275)])
	g.offsets = PackedFloat32Array([0.2, 0.5, 0.85])
	tex.color_ramp = g
	sand.albedo_texture = tex
	sand.uv1_scale = Vector3(6, 6, 6)
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(40, 40)
	_add(plane, sand)
	var wall: Color = [Color(0.36, 0.24, 0.14), Color(0.44, 0.30, 0.18), Color(0.58, 0.47, 0.36), Color(0.66, 0.55, 0.43), Color(0.78, 0.70, 0.60)][rich]
	var r: float = 9.6
	_tier(r, r + 0.35, 0.0, 1.0 + rich * 0.18, _mat(wall))
	var steps: int = 2 + rich
	var y: float = 0.9 + rich * 0.15
	for i: int in steps:
		_tier(r + 0.35 + i * 0.95, r + 1.35 + i * 0.95, y + i * 0.5 - 0.5, y + i * 0.5, _mat(wall.darkened(0.18 + 0.05 * (i % 2))))
	_tier(r + 0.35 + steps * 0.95, r + 1.2 + steps * 0.95, y + steps * 0.5 - 0.6, y + steps * 0.5 + 1.8, _mat(wall.darkened(0.42)))
	if rich <= 1:                                        # wooden posts
		for i: int in 30:
			var a: float = TAU * i / 30.0
			var c: CylinderMesh = CylinderMesh.new()
			c.top_radius = 0.07
			c.bottom_radius = 0.09
			c.height = 1.5
			c.radial_segments = 6
			_add(c, _mat(wall.darkened(0.25)), Vector3(cos(a) * 0.8 * (r - 0.05), 0.7, sin(a) * (r - 0.05)))
	for i: int in 10 + rich * 2:                         # banners
		var a: float = TAU * (i + 0.5) / (10 + rich * 2)
		var q: QuadMesh = QuadMesh.new()
		q.size = Vector2(0.62, 1.15)
		var m: StandardMaterial3D = _mat(Color(0.52, 0.08, 0.06) if i % 2 == 0 else Color(0.72, 0.50, 0.18))
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var o: MeshInstance3D = _add(q, m, Vector3(cos(a) * 0.8 * (r - 0.04), 0.62 + rich * 0.12, sin(a) * (r - 0.04)))
		o.scale = Vector3.ONE * (0.75 + rich * 0.12)
		o.look_at_from_position(o.position, Vector3(o.position.x * 2, o.position.y, o.position.z * 2))
	_build_crowd(r, y, steps, rich)


func _build_crowd(r: float, y: float, steps: int, rich: int) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 11
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _person()
	var cols: Array[Color] = [Color(0.62, 0.16, 0.12), Color(0.80, 0.72, 0.58), Color(0.50, 0.36, 0.22), Color(0.30, 0.33, 0.42), Color(0.72, 0.52, 0.22), Color(0.40, 0.42, 0.26), Color(0.86, 0.80, 0.70)]
	var tint: Array[Color] = []
	for i: int in steps:
		var rr: float = r + 0.85 + i * 0.95
		var n: int = int(rr * 7.0)
		for k: int in n:
			if rng.randf() > 0.45 + rich * 0.12:
				continue
			var a: float = TAU * (k + rng.randf() * 0.5) / n
			var p: Vector3 = Vector3(cos(a) * 0.8 * rr, y + i * 0.5, sin(a) * rr)
			_crowd_at.append(Transform3D(Basis(Vector3.UP, atan2(-p.x, -p.z)).scaled(Vector3.ONE * rng.randf_range(0.85, 1.1)), p))
			tint.append(cols[rng.randi() % cols.size()].darkened(rng.randf() * 0.3))
	mm.instance_count = _crowd_at.size()
	for i: int in _crowd_at.size():
		mm.set_instance_transform(i, _crowd_at[i])
		mm.set_instance_color(i, tint[i])
	_crowd = MultiMeshInstance3D.new()
	_crowd.multimesh = mm
	_crowd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_crowd)


## One simple spectator: robe in the instance colour, skin-coloured head.
func _person() -> ArrayMesh:
	var out: ArrayMesh = ArrayMesh.new()
	var robe: CylinderMesh = CylinderMesh.new()
	robe.top_radius = 0.13
	robe.bottom_radius = 0.24
	robe.height = 0.8
	robe.radial_segments = 7
	robe.rings = 0
	var head: SphereMesh = SphereMesh.new()
	head.radius = 0.13
	head.height = 0.27
	head.radial_segments = 7
	head.rings = 4
	for p: Array in [[robe, 0.4, true, Color.WHITE], [head, 0.93, false, Color(0.72, 0.50, 0.36)]]:
		var arr: Array = (p[0] as PrimitiveMesh).get_mesh_arrays()
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		for i: int in v.size():
			v[i].y += p[1]
		arr[Mesh.ARRAY_VERTEX] = v
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var m: StandardMaterial3D = _mat(p[3])
		m.vertex_color_use_as_albedo = p[2]
		out.surface_set_material(out.get_surface_count() - 1, m)
	return out


func _wave_crowd() -> void:
	if not _crowd or Engine.get_process_frames() % 2 == 1:
		return
	var h: float = 0.02 + minf(_joy, 1.0) * 0.28
	var mm: MultiMesh = _crowd.multimesh
	for i: int in _crowd_at.size():
		var t: Transform3D = _crowd_at[i]
		t.origin.y += absf(sin(_time * 5.0 + i * 1.7)) * h * (0.4 + (i * 37 % 10) / 12.0)
		mm.set_instance_transform(i, t)
