extends Control
## -- <kind> <out> <secs> <still times>: the real battle screen with armed teams, for pictures and films
var t: float = 0.0
var film: bool = false
var n_film: int = 0
var stills: Array = []
var s: BattleScreen
var a: PackedStringArray


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	a = OS.get_cmdline_user_args()
	if a.size() > 3 and a[3] == "all": film = true
	elif a.size() > 3: stills = Array(a[3].split_floats(","))
	seed(5)
	App.sound = false
	var g: Game = Game.start("لودوس شیر", 1, 0, 9)
	App.game = g
	g.s["fame"] = 240
	var C: GDScript = load("res://tools/cine.gd")
	var h: Node = C.new()
	for i: int in g.s["glads"].size(): h.dress(g, g.s["glads"][i], i, 4 if i % 2 == 0 else 3)
	var b: Battle
	if a[0] in ["wolves", "bear", "lions"]:
		b = Bout.battle(g, Bout.list().filter(func(d: Dictionary) -> bool: return d["id"] == a[0])[0], g.s["glads"].slice(0, 3))
	else:
		g.s["sizes"][0] = int(a[0])
		g.auto_lineup()
		b = Field.make_battle(g, g.my_pair())
		var k: int = 0
		for u: Battle.Unit in b.units:
			if u.side == 1:
				h.dress(g, u.g, k + 1, 3)
				k += 1
	b.sky = "clear"
	b._hour = 12
	h.free()
	s = BattleScreen.open(b, 0, 1, false)
	add_child(s)
	var holder: SubViewportContainer = s.get_child(0)
	var vp: SubViewport = holder.get_child(0)
	holder.stretch = true
	holder.set_anchors_preset(PRESET_TOP_LEFT)
	holder.scale = Vector2.ONE * (720.0 / 1080.0)
	holder.size = Vector2(1080, 1920)
	for c: Node in vp.get_children():
		if c is Timer: c.queue_free()
	vp.msaa_3d = Viewport.MSAA_4X


func _process(d: float) -> void:
	t += d
	(s.get_child(0) as Control).position = Vector2.ZERO    # right-to-left parents push it aside
	if not stills.is_empty() and t >= stills[0]:
		var n: float = stills.pop_front()
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s_%s_%s.png" % [a[1], a[0], str(n)])
	if film:
		n_film += 1
		var k: int = n_film
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s_%04d.jpg" % [a[1], k], 0.95)
	if t >= float(a[2]): OS.kill(OS.get_process_id())
