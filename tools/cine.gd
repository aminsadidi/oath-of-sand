extends Node3D
## Films for the shop page, made by .github/workflows/film.yml. -- <shot> <out prefix or "-"> <seconds> [still times,... or all]   Cinematic pictures of the real arena, fighters and animals.
var ar: Arena
var shot: String
var t: float = 0.0
var cam: Camera3D
var at: Vector3 = Vector3(0, 1, 0)
var from: Vector3 = Vector3(0, 1.5, 6)
var att: CameraAttributesPractical
var stills: Array = []
var out: String
var len_s: float
const wide: Dictionary = {"crane": 42.0, "lionface1": 34.0}
var t0: int
var film: bool = false          ## every picture is kept
var n_film: int = 0
var begin: float = 0.0        ## nothing is drawn before this second
const CLS: Array = ["murmillo", "thraex", "hoplomachus", "secutor", "retiarius"]


func dress(g: Game, x: Dictionary, k: int, tier: int, bare: bool = false) -> void:
	var r: Pcg32 = Pcg32.new(k + 3)
	var c: Dictionary = DB.c()["classes"][CLS[k % 5]]
	x["cls"] = CLS[k % 5]
	x["gear"] = {}
	var l: Array = [c["weapons"][0], c["off"], "" if bare else c["helmet"], "cuirass" if k % 5 in [0, 3] else ("tunic" if k % 5 == 2 else ""), "manica", "greaves", "sandals"]
	for ty: String in l:
		if ty != "":
			x["gear"][DB.item_def(ty)["slot"]] = Items.make(r, 100 + k, tier, ty)
	for s: String in ["str", "agi", "end", "skl"]:
		x[s] = 60


func _ready() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	shot = a[0]; out = a[1]; len_s = float(a[2])
	if a.size() > 3 and a[3] == "all": film = true
	elif a.size() > 3: stills = Array(a[3].split_floats(","))
	seed(11)
	App.sound = false
	var g: Game = Game.start("لودوس شیر", 1, 0, 9)
	App.game = g
	g.s["fame"] = 240
	var poor: bool = "poor" in shot
	for i: int in g.s["glads"].size():
		if poor: continue
		dress(g, g.s["glads"][i], i, 4 if i % 2 == 0 else 3, shot in ["line", "heroes"])
	var b: Battle
	if "lion" in shot or "wolf" in shot or "bear" in shot or "wave" in shot:
		var bo: Dictionary = Bout.list().filter(func(d: Dictionary) -> bool: return d["id"] == ("wolves" if "wolf" in shot else "bear" if "bear" in shot else "lions"))[0]
		b = Bout.battle(g, bo, g.s["glads"].slice(0, 1 if shot.ends_with("1") else 3))
	else:
		g.s["sizes"][0] = 5 if "five" in shot or shot == "line" else 3
		g.auto_lineup()
		var pair: Array = g.my_pair()
		b = Field.make_battle(g, pair)
		var n: int = 0
		for u: Battle.Unit in b.units:
			if u.side == 1:
				dress(g, u.g, n + 1, 3)
				n += 1
	b.sky = "clear"
	b._hour = 21 if "night" in shot else 12
	ar = Arena.new()
	add_child(ar)
	ar.tones = [Color("8c1d18"), Color("1d3f6e")]
	ar.setup(b, 0, 1 if not poor else 5)
	for x: Arena.Actor in ar.actors: x.ring.visible = false
	cam = Camera3D.new()
	add_child(cam)
	cam.fov = 42
	cam.current = true
	look()
	if shot.begins_with("f_"):
		ar.begin()
		ar.far = true
	else:
		ar.set_process(false)
	pose()
	process_priority = 100
	t0 = Time.get_ticks_msec()
	Engine.time_scale = maxf(0.1, float(OS.get_environment("SLOW"))) if OS.has_environment("SLOW") else 1.0
	begin = float(OS.get_environment("START"))
	var v: Viewport = get_viewport()
	v.msaa_3d = Viewport.MSAA_4X
	ar.visible = begin <= 0.0


func look() -> void:
	var we: Environment
	for n: Node in ar.get_children():
		if n is WorldEnvironment: we = n.environment
		if n is DirectionalLight3D and n.shadow_enabled:
			n.rotation_degrees = Vector3(-34, 148, 0) if not "night" in shot else Vector3(-40, 150, 0)
			n.light_energy = 1.9 if not "night" in shot else 0.8
			n.light_color = Color(1.0, 0.84, 0.66) if not "night" in shot else Color(0.6, 0.72, 1.0)
			n.light_angular_distance = 1.2
			n.shadow_blur = 1.4
			n.light_volumetric_fog_energy = 1.6
			n.directional_shadow_max_distance = 32
		elif n is DirectionalLight3D:
			n.rotation_degrees = Vector3(-22, -28, 0)
			n.light_energy = 0.75
			n.light_color = Color(1.0, 0.88, 0.76)
			n.light_volumetric_fog_energy = 0.0
	we.ssao_enabled = true
	we.ssao_radius = 0.8
	we.ssao_intensity = 2.6
	we.glow_enabled = true
	we.glow_intensity = 0.45
	we.glow_bloom = 0.04
	we.glow_hdr_threshold = 1.0
	we.tonemap_mode = Environment.TONE_MAPPER_ACES
	we.tonemap_exposure = 0.82
	we.volumetric_fog_enabled = true
	we.volumetric_fog_density = 0.007
	we.volumetric_fog_albedo = Color(1.0, 0.92, 0.82)
	we.volumetric_fog_anisotropy = 0.55
	we.volumetric_fog_length = 40
	we.adjustment_enabled = true
	we.adjustment_contrast = 1.10
	we.adjustment_saturation = 1.0
	att = CameraAttributesPractical.new()
	att.dof_blur_far_enabled = true
	att.dof_blur_far_distance = 9.0
	att.dof_blur_far_transition = 7.0
	att.dof_blur_amount = 0.07
	cam.attributes = att


func put(i: int, p: Vector3, ry: float, clip: String, sp: float = 1.0, seek: float = 0.0) -> void:
	var x: Arena.Actor = ar.actors[i]
	x.pos = p
	x.f.position = p
	x.f.rotation.y = ry
	x.f.play(clip, sp, 0.0)
	x.f.anim.seek(seek, true)


func pose() -> void:
	match shot:
		"lion1":
			put(0, Vector3(0.80, 0, 1.0), PI + 0.55, "fists", 0.6)
			put(1, Vector3(-0.75, 0, -1.9), 0.42, "roar", 0.8)
		"lionface1":
			put(0, Vector3(5.0, 0, 9), PI, "idle")
			put(1, Vector3(0, 0, -2.2), 0.25, "roar", 0.7)
		"line":
			for i: int in 5: put(i, Vector3((i - 2) * 1.15, 0, absf(i - 2) * -0.55), (i - 2) * 0.10, ["proud", "idle", "proud", "idle", "proud"][i], 0.6, 0.2 + i * 0.25)
			for i: int in range(5, ar.actors.size()): ar.actors[i].f.visible = false


func _process(d: float) -> void:
	t += d
	if t > begin - 0.15: ar.visible = true
	if not ar.is_processing():
		ar._time += d
		ar._joy = 0.8
		ar._wave_crowd()
	match shot:
		"lion1":
			var k: float = smoothstep(0.0, len_s, t)
			from = Vector3(0.1 + 0.3 * k, 0.62 + 0.2 * k, 5.6 - 0.9 * k); at = Vector3(0.12, 1.06, -1.0)
			cam.fov = 40
		"lionface1":
			var k: float = smoothstep(0.0, len_s, t)
			from = Vector3(0.55 - 0.2 * k, 0.45, 2.3 - 0.75 * k); at = Vector3(0.05, 0.85, -0.6)
			cam.fov = 40
			att.dof_blur_far_distance = 4.0
		"line":
			var k: float = smoothstep(0.0, len_s, t)
			from = Vector3(-1.2 + 2.4 * k, 0.5, 9.6 - 1.2 * k); at = Vector3(0, 1.05, 0)
			cam.fov = 44
		"crane":
			var k: float = smoothstep(0.0, len_s, t)
			from = Vector3(0, 1.2 + 6.5 * (1.0 - k), 11.5 - 3.5 * k); at = Vector3(0, 1.6 + 1.6 * (1.0 - k), -4)
			cam.fov = 58
			att.dof_blur_far_enabled = false
		_:
			follow(d)
	if get_viewport().get_visible_rect().size.x > get_viewport().get_visible_rect().size.y: cam.fov = wide.get(shot, 32.0)
	cam.position = from + Vector3(sin(t * 1.7), sin(t * 2.3 + 1.0), 0) * 0.012
	cam.look_at(at)
	if not stills.is_empty() and t >= stills[0]:
		var n: float = stills.pop_front()
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s_%s_%s.png" % [out, shot, str(n)])
	if film and t >= begin:
		n_film += 1
		var k: int = n_film
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s_%04d.jpg" % [out, k], 0.95)
	if t >= len_s:
		await RenderingServer.frame_post_draw
		print("done ", Engine.get_frames_drawn(), " ", Time.get_ticks_msec() - t0)
		OS.kill(OS.get_process_id())


var ang: float = 0.9
var duo: Array = []
var hold: float = 0.0


func follow(d: float) -> void:
	hold -= d
	if duo.is_empty() or hold <= 0.0 or duo.any(func(x: Arena.Actor) -> bool: return x.out):
		var best: float = 99.0
		for x: Arena.Actor in ar.actors:
			for y: Arena.Actor in ar.actors:
				if x.u.side == 0 and y.u.side == 1 and not x.out and not y.out and x.pos.distance_to(y.pos) < best:
					best = x.pos.distance_to(y.pos); duo = [x, y]
		hold = 2.4
	if duo.is_empty(): return
	var a: Vector3 = duo[0].pos
	var b: Vector3 = duo[1].pos
	var mid: Vector3 = (a + b) / 2.0 + Vector3(0, 0.95, 0)
	var dir: Vector3 = (b - a).normalized()
	ang += d * 0.10
	var side: Vector3 = dir.rotated(Vector3.UP, PI * 0.5 + 0.55 * sin(ang * 2.0))
	if shot.ends_with("b"): side = dir.rotated(Vector3.UP, -PI * 0.5 + 0.5 * cos(ang * 2.6))
	var r: float = clampf(a.distance_to(b) * 0.95 + 2.3, 3.0, 7.0)
	var want: Vector3 = mid + side * r + Vector3(0, 0.12 + r * 0.06, 0)
	var k: float = 1.0 if t < 0.1 else 1.0 - exp(-d * 2.6)
	from = from.lerp(want, k)
	at = at.lerp(mid, 1.0 if t < 0.1 else 1.0 - exp(-d * 5.0))
	att.dof_blur_far_distance = from.distance_to(mid) + 2.0
	att.dof_blur_far_transition = 5.0
	cam.fov = 44
