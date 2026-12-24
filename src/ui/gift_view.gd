class_name GiftView
extends RefCounted
## How abilities look: a cut stone in the colour of its worth with a raised sign; an empty place is a dark socket.

const TONE: Array[Color] = [Color("9c3324"), Color("7d6a50"), Color("2b77a8"), Color("7f45b8"), Color("d8921f")]
const INK: Array[Color] = [Color("ff9a80"), Color("d9c6a2"), Color("8fd0f2"), Color("d3a6ff"), Color("ffcf5c")]
const SHEET: Texture2D = preload("res://assets/ui/gifts.webp")
const CELL: int = 88
const ORDER: Array[String] = [
	"net_trap", "shield_wall", "riposte", "last_breath", "play_dead", "roar", "charge", "deep_cut", "war_cry", "second_wind",
	"disarm", "whirl", "hard_skin", "quick_feet", "lungs", "neck", "sharp_eye", "steady", "wrist", "heavy", "wall", "ram", "stride",
	"root", "spike", "sickle", "wave", "reach", "pupil", "darling", "rage", "castle", "dance", "butcher", "hunter", "shadow", "ox",
	"mars", "hercules", "mercury", "medusa", "immortal", "k_murmillo", "k_thraex", "k_hoplomachus", "k_secutor", "k_retiarius",
	"wound", "slow", "breath", "knee", "grip", "blind", "guard", "lazy", "unlucky", "glass", "cog",
]
const STONE: String = "shader_type canvas_item;
uniform vec4 tone : source_color; uniform float full = 1.0;
float oct(vec2 p) { p = abs(p); return max(max(p.x, p.y), (p.x + p.y) * 0.735); }
void fragment() {
	vec2 q = UV * 2.0 - 1.0; float d = oct(q);
	float a = smoothstep(1.0, 0.97, d);
	float side = dot(normalize(q + 0.0001), vec2(-0.5, -0.85));
	vec3 rim = mix(vec3(0.33, 0.19, 0.07), vec3(1.0, 0.83, 0.47), clamp(0.5 + side * 0.55, 0.0, 1.0));
	vec3 stone = tone.rgb * (1.18 - 0.85 * UV.y) + 0.16 * smoothstep(0.75, 0.0, length(q - vec2(-0.25, -0.55)));
	stone *= 0.72 + 0.28 * smoothstep(0.84, 0.70, d);
	vec3 hole = vec3(0.09, 0.058, 0.04) + 0.05 * smoothstep(0.2, 0.9, q.y);
	if (full < 0.5) { rim = mix(vec3(0.34, 0.23, 0.13), vec3(0.72, 0.53, 0.32), clamp(0.5 - side * 0.5, 0.0, 1.0)); }
	vec3 c = mix(mix(hole, stone, full), rim, smoothstep(0.83, 0.86, d));
	COLOR = vec4(c * (1.0 - 0.5 * smoothstep(0.94, 1.0, d)), a);
}"


## id "" = an empty place
static func stone(id: String, size: int) -> Control:
	var c: ColorRect = ColorRect.new()
	c.custom_minimum_size = Vector2(size, size)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.material = Fx.mat(STONE, {"tone": TONE[Gift.rank(id)] if id != "" else Color.BLACK, "full": 1.0 if id != "" else 0.0})
	if id == "":
		return c
	var t: TextureRect = mark(id)
	t.modulate = Color("fff3d6")
	c.add_child(UI.full(t))
	var k: float = size * 0.19
	t.offset_left = k
	t.offset_top = k
	t.offset_right = -k
	t.offset_bottom = -k
	return c


static func mark(id: String) -> TextureRect:
	var a: AtlasTexture = AtlasTexture.new()
	a.atlas = SHEET
	var i: int = maxi(0, ORDER.find(id))
	a.region = Rect2(i % 8 * CELL, i / 8 * CELL, CELL, CELL)
	var t: TextureRect = TextureRect.new()
	t.texture = a
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## All places in one row, for cards.
static func strip(x: Dictionary, size: int = 40, gap: int = 3) -> Control:
	var r: HBoxContainer = UI.row(gap)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for id: String in Gift.list(x):
		r.add_child(stone(id, size))
	for i: int in Gift.room(x):
		r.add_child(stone("", size))
	return r


## The full list with words. A tap on a stone is not needed: everything is said beside it.
static func board(x: Dictionary) -> Control:
	var v: VBoxContainer = UI.col(8)
	var h: HBoxContainer = UI.row(8)
	h.add_child(UI.grow(UI.label("قابلیت‌ها", 25, UI.GOLD, UI.TITLE)))
	h.add_child(UI.label("%d از %d جا پر است" % [Gift.used(x), Gift.places(x)], 19, UI.MUTED))
	v.add_child(h)
	var gr: GridContainer = GridContainer.new()
	gr.columns = 2
	gr.add_theme_constant_override("h_separation", 8)
	gr.add_theme_constant_override("v_separation", 8)
	for id: String in Gift.list(x):
		var p: PanelContainer = UI.plate("panel_dim", 10)
		var r: HBoxContainer = UI.row(10)
		r.add_child(stone(id, 74))
		var c: VBoxContainer = UI.grow(UI.col(-3))
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		c.add_child(UI.label(Gift.name(id), 22, INK[Gift.rank(id)], UI.BOLD))
		c.add_child(UI.wrap(Gift.text(id), 18, UI.SAND))
		r.add_child(c)
		p.add_child(r)
		gr.add_child(UI.grow(p))
	for i: int in Gift.room(x):
		var p: PanelContainer = UI.plate("panel_dim", 10)
		var r: HBoxContainer = UI.row(10)
		r.add_child(stone("", 74))
		var l: Label = UI.wrap("جای خالی", 20, UI.MUTED)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(l)
		p.add_child(r)
		gr.add_child(UI.grow(p))
	v.add_child(gr)
	v.add_child(UI.wrap(
		"با هر سطح تازه شاید یکی برسد. انتخابی در کار نیست: می‌تواند موهبت باشد یا نقص، و برای همیشه می‌ماند.",
		18,
		UI.MUTED
	) if Gift.room(x) > 0 else UI.wrap("جایی نمانده. همین است که هست.", 18, UI.MUTED))
	return v


## The stone turns over: what luck has brought.
static func reveal(m: Main, x: Dictionary, id: String, then: Callable) -> void:
	var rank: int = Gift.rank(id)
	var box: VBoxContainer = m.pop("قابلیت تازه", then)
	var who: HBoxContainer = UI.row(14)
	who.alignment = BoxContainer.ALIGNMENT_CENTER
	who.add_child(UI.portrait(x, 96, UI.GOLD))
	who.add_child(UI.bright(x["name"], 32, UI.SAND, UI.TITLE))
	box.add_child(who)
	var h: Control = Control.new()
	h.custom_minimum_size.y = 320
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(h)
	var light: ColorRect = Fx.rays(Color(TONE[rank].lightened(0.25), 0.9), 0)
	h.add_child(light)
	light.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	light.offset_left = -230
	light.offset_right = 230
	light.offset_top = -230
	light.offset_bottom = 230
	light.modulate.a = 0.0
	var s: Array = [stone("", 210), stone(id, 210)]
	for c: Control in s:
		h.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		c.offset_left = -105
		c.offset_right = 105
		c.offset_top = -105
		c.offset_bottom = 105
		c.pivot_offset = Vector2(105, 105)
	s[1].visible = false
	var words: VBoxContainer = UI.col(4)
	words.modulate.a = 0.0
	for q: Array in [
		[Gift.RANKS[rank], 22, INK[rank], UI.BOLD],
		[Gift.name(id), 42, UI.SAND, UI.TITLE],
		[Gift.text(id), 24, UI.SAND, UI.BOLD],
		["ارزش او %s%d٪" % ["+" if Gift.WORTH[rank] > 0 else "−", absi(Gift.WORTH[rank])], 21, Color("a8dc78") if rank > 0 else Color("ff9a80"), UI.BOLD],
	]:
		var l: Label = UI.bright(q[0], q[1], q[2], q[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_child(l)
	box.add_child(words)
	box.add_child(UI.button("همین است که هست" if rank == 0 else "عالی", m.close, "dark" if rank == 0 else "gold", 28))
	var tw: Tween = h.create_tween()
	for i: int in 5:                                  # it turns faster than the eye, then stops
		tw.tween_property(s[0], "scale:x", 0.05, 0.09)
		tw.tween_property(s[0], "scale:x", 1.0, 0.09)
	tw.tween_property(s[0], "scale:x", 0.05, 0.12)
	tw.tween_callback(func() -> void:
		s[0].visible = false
		s[1].visible = true
		s[1].scale = Vector2(0.05, 1.15)
		App.sfx("power_down" if rank == 0 else "power_up", -3.0, 0.8 if rank == 0 else 0.9 + rank * 0.08)
		App.buzz(30 + rank * 30)
		if rank >= 3:
			Fx.burst(m, h.global_position + h.size / 2.0, 50 + rank * 15))
	tw.tween_property(s[1], "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(light, "modulate:a", 1.0 if rank > 0 else 0.35, 0.4)
	tw.parallel().tween_property(words, "modulate:a", 1.0, 0.35)


## Shows everything that came since the last look, one after the other.
static func news(m: Main, then: Callable = Callable()) -> bool:
	var g: Game = App.game
	var l: Array = g.s.get("gifted", [])
	while not l.is_empty():
		var q: Array = l.pop_front()
		var x: Dictionary = g.glad(int(q[0]))
		if x.is_empty():
			continue
		reveal(m, x, q[1], func() -> void:
			if not news(m, then) and then.is_valid():
				then.call())
		return true
	return false
