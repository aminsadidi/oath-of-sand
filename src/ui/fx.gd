class_name Fx
extends RefCounted
## Light and motion of the interface: shine on gold, rays behind treasures, embers, springs, flying coins, rolling numbers.

const SHINE: String = "shader_type canvas_item;
varying vec2 p;
void vertex() { p = VERTEX; }
void fragment() {
	vec4 c = COLOR;
	float x = p.x + p.y * 0.55 - mod(TIME * 420.0, 2100.0);
	float b = smoothstep(46.0, 0.0, abs(x)) * 0.5 + smoothstep(12.0, 0.0, abs(x - 66.0)) * 0.35;
	b *= smoothstep(0.35, 0.7, max(c.r, c.g));
	COLOR = vec4(c.rgb + vec3(1.0, 0.92, 0.7) * b * c.a, c.a);
}"
const RAYS: String = "shader_type canvas_item;
uniform vec4 tone : source_color = vec4(1.0, 0.75, 0.3, 1.0);
void fragment() {
	vec2 q = UV - 0.5;
	float r = length(q) * 2.0;
	float a = atan(q.y, q.x);
	float s = 0.5 + 0.5 * sin(a * 9.0 + TIME * 0.5);
	s *= 0.55 + 0.45 * sin(a * 14.0 - TIME * 0.33);
	float glow = exp(-r * r * 3.2);
	COLOR = vec4(tone.rgb, tone.a * smoothstep(1.0, 0.25, r) * (glow * 0.75 + s * 0.42 * smoothstep(0.05, 0.4, r)));
}"
## Higher tiers from the best painted picture below them: red-gilt steel, then gold, at last black steel with gold.
## What is wood, leather or cloth is told from metal by its colour, looked at softly so that rust spots do not break the surface.
const TIER: String = "shader_type canvas_item;
uniform int tier = 3;
uniform bool metal = false;
float warm(vec4 c) {
	float hi = max(c.r, max(c.g, c.b));
	return smoothstep(0.20, 0.42, (hi - min(c.g, c.b)) / max(hi, 0.06)) * c.a;
}
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float w = warm(c); float n = c.a;
	for (int i = 0; i < 12; i++) {
		float a = float(i) * 2.4;
		vec4 q = texture(TEXTURE, UV + vec2(cos(a), sin(a)) * (0.010 + 0.0035 * float(i)));
		w += warm(q); n += q.a;
	}
	w = smoothstep(0.30, 0.75, w / max(n, 0.01));
	float l = dot(c.rgb, vec3(0.32, 0.52, 0.16));
	if (metal) { w = smoothstep(0.42, 0.20, l) * 0.55 * float(tier != 4); l = min(l * 1.35, 1.0); }
	vec3 steel = mix(vec3(0.05, 0.05, 0.07), vec3(0.88, 0.92, 0.98), smoothstep(0.04, 0.72, l));
	vec3 gold = mix(vec3(0.15, 0.05, 0.01), vec3(1.0, 0.80, 0.36), smoothstep(0.04, 0.66, l));
	vec3 red = mix(vec3(0.07, 0.01, 0.01), vec3(0.70, 0.13, 0.08), smoothstep(0.04, 0.60, l));
	vec3 black = mix(vec3(0.02, 0.02, 0.03), vec3(0.42, 0.38, 0.56), smoothstep(0.06, 0.80, l));
	vec3 o;
	if (tier <= 2) { o = mix(c.rgb, steel * vec3(0.9, 0.85, 0.8), 0.45 * (1.0 - w)); }
	else if (tier == 3) { o = mix(steel, red, w); }
	else if (tier == 4) { o = mix(mix(gold, steel, metal ? 0.0 : 0.25), red * 0.9, w); }
	else { o = mix(black, gold, w); o += vec3(0.55, 0.20, 0.95) * pow(l, 2.2) * (1.0 - w) * 0.55; }
	COLOR = vec4(o, c.a);
}"
## Molten gold for the big headings.
const MOLTEN: String = "shader_type canvas_item;
uniform float tall = 90.0;
varying vec2 p;
void vertex() { p = VERTEX; }
void fragment() {
	vec4 c = COLOR;
	float y = clamp(p.y / tall, 0.0, 1.0);
	vec3 g = mix(vec3(1.0, 0.95, 0.70), vec3(0.95, 0.66, 0.20), smoothstep(0.25, 0.52, y));
	g = mix(g, vec3(0.62, 0.28, 0.05), smoothstep(0.52, 0.95, y));
	float b = smoothstep(40.0, 0.0, abs(p.x + p.y * 0.5 - mod(TIME * 300.0, 1700.0)));
	float ink = smoothstep(0.35, 0.6, c.r);
	COLOR = vec4(mix(c.rgb, g + b * 0.6, ink), c.a);
}"

static var _mats: Dictionary = {}
static var _blur: Dictionary = {}
static var _soft: GradientTexture2D


static func mat(code: String, p: Dictionary = {}) -> ShaderMaterial:
	var key: String = str(code.hash()) + str(p)
	if not _mats.has(key):
		var s: Shader = Shader.new()
		s.code = code
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = s
		for k: String in p:
			m.set_shader_parameter(k, p[k])
		_mats[key] = m
	return _mats[key]


## Slowly turning light behind something precious.
static func rays(c: Color, size: float) -> ColorRect:
	var r: ColorRect = ColorRect.new()
	r.custom_minimum_size = Vector2(size, size)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.material = mat(RAYS, {"tone": c})
	return r


## A fade from clear to dark, for text on pictures. up = dark at the bottom.
static func fade(up: bool = true) -> TextureRect:
	if not _soft:
		var g: Gradient = Gradient.new()
		g.set_color(0, Color(0.05, 0.03, 0.02, 0))
		g.set_color(1, Color(0.05, 0.03, 0.02, 0.96))
		_soft = GradientTexture2D.new()
		_soft.gradient = g
		_soft.width = 4
		_soft.height = 64
		_soft.fill_to = Vector2(0, 1)
	var t: TextureRect = TextureRect.new()
	t.texture = _soft
	t.flip_v = not up
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Soft copy of a picture: shrunk to almost nothing and stretched again, which costs nothing while drawing.
static func blurred(path: String) -> Texture2D:
	if not _blur.has(path):
		var i: Image = (load(path) as Texture2D).get_image()
		if i.is_compressed():
			i.decompress()
		i.resize(36, 64, Image.INTERPOLATE_LANCZOS)
		_blur[path] = ImageTexture.create_from_image(i)
	return _blur[path]


## Glowing dust that floats up over a whole screen.
static func embers(size: Vector2, n: int = 26) -> CPUParticles2D:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.amount = n
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.position = Vector2(size.x * 0.5, size.y + 10.0)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(size.x * 0.6, 20)
	p.direction = Vector2(0.25, -1)
	p.spread = 16
	p.gravity = Vector2(4, -6)
	p.initial_velocity_min = size.y * 0.05
	p.initial_velocity_max = size.y * 0.16
	p.scale_amount_min = 1.6
	p.scale_amount_max = 4.2
	var g: Gradient = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.15, 0.7, 1.0])
	g.colors = PackedColorArray([Color(1, 0.6, 0.2, 0), Color(1, 0.75, 0.35, 0.75), Color(1, 0.45, 0.15, 0.4), Color(0.8, 0.2, 0.1, 0)])
	p.color_ramp = g
	return p


## Everything that can be pressed sinks and springs back.
static func spring(c: Control, down: bool) -> void:
	if not c.is_inside_tree():
		return
	c.pivot_offset = c.size / 2.0
	var t: Tween = c.create_tween()
	if down:
		t.tween_property(c, "scale", Vector2(0.955, 0.955), 0.06)
	else:
		t.tween_property(c, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Watches a 3D view: when the phone cannot keep up, it draws the 3D part coarser instead of stuttering.
static func ease_load(v: SubViewport) -> void:
	var t: Timer = Timer.new()
	t.wait_time = 2.0
	t.autostart = true
	v.add_child(t)
	var slow: Array = [0]
	t.timeout.connect(func() -> void:
		slow[0] = slow[0] + 1 if Engine.get_frames_per_second() < 40.0 and (v.get_parent() as Control).is_visible_in_tree() else 0
		if slow[0] < 2:
			return
		slow[0] = 0
		if v.msaa_3d != Viewport.MSAA_DISABLED:
			v.msaa_3d = Viewport.MSAA_DISABLED
		elif v.scaling_3d_scale > 0.6:
			v.scaling_3d_scale -= 0.15
		else:
			t.stop())


static func title(t: String, size: int) -> Label:
	var l: Label = UI.bright(t, size, Color.WHITE, UI.TITLE)
	l.add_theme_constant_override("outline_size", size / 5)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.material = mat(MOLTEN, {"tall": size * 1.45})
	return l


## One burst of gold scraps for a victory.
static func burst(on: Control, at: Vector2, n: int = 60) -> void:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.position = at
	p.amount = n
	p.lifetime = 2.4
	p.one_shot = true
	p.explosiveness = 0.92
	p.direction = Vector2(0, -1)
	p.spread = 75
	p.gravity = Vector2(0, 620)
	p.initial_velocity_min = 260
	p.initial_velocity_max = 820
	p.angular_velocity_min = -400
	p.angular_velocity_max = 400
	p.scale_amount_min = 5
	p.scale_amount_max = 13
	var g: Gradient = Gradient.new()
	g.colors = PackedColorArray([Color("fff0b0"), Color("c0281a")])
	p.color_initial_ramp = g
	p.z_index = 40
	on.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


## Things come in one after another.
static func enter(l: Array, from: Vector2 = Vector2(0, 0), gap: float = 0.035) -> void:
	var i: int = 0
	for c: Node in l:
		if not (c is Control) or not (c as Control).visible:
			continue
		var x: Control = c
		x.modulate.a = 0.0
		var t: Tween = x.create_tween()
		t.tween_interval(gap * mini(i, 9))
		t.tween_callback(func() -> void:
			x.pivot_offset = x.size / 2.0 + from
			x.scale = Vector2(0.9, 0.9))
		t.tween_property(x, "modulate:a", 1.0, 0.14)
		t.parallel().tween_property(x, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		i += 1


static func pulse(c: Control, k: float = 1.06, sec: float = 0.7) -> void:
	c.ready.connect(func() -> void:
		var t: Tween = c.create_tween().set_loops()
		t.tween_callback(func() -> void: c.pivot_offset = c.size / 2.0)
		t.tween_property(c, "scale", Vector2(k, k), sec).set_trans(Tween.TRANS_SINE)
		t.tween_property(c, "scale", Vector2.ONE, sec).set_trans(Tween.TRANS_SINE))


## The number runs from the old value to the new one.
static func roll(l: Label, from: int, to: int) -> void:
	if from == to or not l.is_inside_tree():
		l.text = Fa.digits(str(to))
		return
	var t: Tween = l.create_tween()
	t.tween_method(func(v: float) -> void: l.text = Fa.digits(str(roundi(v))), float(from), float(to), 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


## Coins or gems jump out of one place and land in another.
static func fly(on: Control, icon: String, from: Vector2, to: Vector2, n: int = 10) -> void:
	for i: int in n:
		var s: TextureRect = UI.icon(icon, 44)
		s.size = Vector2(44, 44)
		s.pivot_offset = Vector2(22, 22)
		s.position = from - Vector2(22, 22)
		s.z_index = 50
		on.add_child(s)
		var out: Vector2 = from + Vector2.from_angle(randf() * TAU) * randf_range(40, 130) - Vector2(22, 22)
		var t: Tween = s.create_tween()
		t.tween_property(s, "position", out, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_interval(0.03 * i)
		t.tween_property(s, "position", to - Vector2(22, 22), 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(s, "scale", Vector2(0.55, 0.55), 0.42)
		t.tween_callback(s.queue_free)
