class_name Crest
extends RefCounted
## The flag of a school: a shield or banner in two colours, a pattern and a golden sign. Pictures: tools/factory/crests.py

const SIGNS: int = 28
const SHAPES: int = 5
const PATTERNS: int = 12
const LIGHT: Array[int] = [1, 5]
## Patterns that run behind the sign: both colours must carry it.
const DEEP: Array[int] = [7, 8, 9, 10, 11]
const FIT: Array = [[0.56, 0.0], [0.55, 0.0], [0.50, -0.055], [0.47, 0.0], [0.50, 0.035]]

const FIELD: String = "shader_type canvas_item;
uniform vec4 a : source_color; uniform vec4 b : source_color; uniform int pat = 0; uniform float oval = 0.0;
float dist(vec2 p) {
	float r = length(p);
	if (pat == 1 && oval > 0.0) return length(p / vec2(oval, 1.0)) - 0.315;
	if (pat == 1) return max(abs(p.x) - 0.25, abs(p.y) - 0.30);
	if (pat == 2) return -p.y - 0.235;
	if (pat == 3) return abs(p.x) - 0.215;
	if (pat == 4) return p.y - 0.27;
	if (pat == 5) return 0.045 - abs(abs(p.x + p.y) - 0.36);
	if (pat == 6) return p.y - 0.10 - abs(p.x) * -0.55 - 0.14;
	if (pat == 7) return p.x;
	if (pat == 8) return p.x * p.y * 9.0 / (r * 3.0 + 0.2);
	if (pat == 9) return (p.x + p.y) * 0.707;
	if (pat == 10) return sin(atan(p.y, p.x) * 8.0) * r * 0.125;
	if (pat == 11) return 0.052 - abs(mod(p.x + 0.105, 0.21) - 0.105);
	return -1.0;
}
void fragment() {
	vec2 u = vec2(min(UV.x * 0.5, 0.496), UV.y);
	vec4 c = texture(TEXTURE, u);
	float m = texture(TEXTURE, vec2(max(UV.x * 0.5 + 0.5, 0.504), UV.y)).r;
	float d = dist(UV - 0.5);
	float w = fwidth(d) + 0.002;
	vec3 t = mix(a.rgb, b.rgb, smoothstep(-w, w, d));
	float seam = pat == 0 ? 0.0 : 1.0 - smoothstep(0.007, 0.007 + w * 1.5, abs(d));
	t = mix(t, vec3(0.86, 0.60, 0.22), seam * 0.85);
	float l = dot(c.rgb, vec3(0.33));
	vec3 f = t * (0.30 + l * 0.95) + pow(l, 6.0) * 0.10;
	f *= 1.0 - smoothstep(0.22, 0.52, length(UV - vec2(0.44, 0.40))) * 0.38;
	COLOR = vec4(mix(c.rgb * 1.08, f, m), c.a);
}"


## look: {sign, shape, pat, a, b}
static func make(look: Dictionary, size: int) -> Control:
	var h: Control = Control.new()
	h.custom_minimum_size = Vector2(size, size)
	h.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var a: int = int(look["a"])
	var b: Color = Main.COLORS[int(look["b"])]
	if int(look["pat"]) in DEEP and (int(look["b"]) in LIGHT) != (a in LIGHT):
		b = Main.COLORS[a].darkened(0.45)
	elif int(look["b"]) == a:
		b = b.darkened(0.45)
	var shape: int = int(look["shape"])
	var f: TextureRect = _layer(h, load("res://assets/ui/crest/shape_%d.webp" % shape), Rect2(0, 0, 1, 1))
	f.stretch_mode = TextureRect.STRETCH_SCALE
	f.material = Fx.mat(FIELD, {"a": Main.COLORS[a].lightened(0.08), "b": b, "pat": int(look["pat"]), "oval": [1.0, 0.0, 0.0, 0.78, 0.0][shape]})
	var k: float = FIT[shape][0]
	var at: Rect2 = Rect2(0.5 - k / 2.0, 0.5 - k / 2.0 + float(FIT[shape][1]), k, k)
	var sign: Texture2D = load("res://assets/ui/crest/sign_%d.webp" % int(look["sign"]))
	var dark: bool = a in LIGHT
	var sh: TextureRect = _layer(h, sign, Rect2(at.position + Vector2(0.014, 0.024), at.size))
	sh.modulate = Color(0, 0, 0, 0.32 if dark else 0.6)
	_layer(h, sign, at).modulate = Color(0.42, 0.17, 0.13) if dark else Color.WHITE
	return h


static func _layer(h: Control, t: Texture2D, r: Rect2) -> TextureRect:
	var x: TextureRect = TextureRect.new()
	x.texture = t
	x.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	x.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	x.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	x.mouse_filter = Control.MOUSE_FILTER_IGNORE
	x.layout_direction = Control.LAYOUT_DIRECTION_LTR
	x.anchor_left = r.position.x
	x.anchor_top = r.position.y
	x.anchor_right = r.end.x
	x.anchor_bottom = r.end.y
	h.add_child(x)
	return x


static func mine() -> Dictionary:
	var s: Dictionary = App.game.s
	return {"sign": int(s["emblem"]), "a": int(s["color"]), "b": int(s.get("color2", 6)), "shape": int(s.get("shape", 0)), "pat": int(s.get("pat", 1))}


static func keep(look: Dictionary) -> void:
	var s: Dictionary = App.game.s
	s["emblem"] = look["sign"]
	s["color"] = look["a"]
	s["color2"] = look["b"]
	s["shape"] = look["shape"]
	s["pat"] = look["pat"]


## Whoever calls himself a wolf wears a wolf.
const NAMES: Dictionary = {
	"گرگ": [6], "عقاب": [1, 12], "وولکان": [4], "سایه": [25, 19], "شیر": [7], "نیزه": [9], "کلاغ": [25], "توفان": [11],
	"تیغ": [2, 24], "آتش": [4], "ققنوس": [4, 1], "سپر": [10, 13], "مار": [8], "غول": [0, 17, 26], "ارواح": [19], "پنجه": [23, 17],
	"خاندان": [27, 5], "تاج": [27], "شاخ": [0, 21], "دیوار": [5, 10], "پسران": [26, 3], "مردان": [13, 20], "سیمرغ": [12],
	"تندر": [11], "Black Wolf": [6], "رستم": [23], "گارد": [13], "Legio": [1], "NO MERCY": [19], "Invictus": [14],
}


## A team always gets the same flag from its name.
static func of(name: String) -> Dictionary:
	var h: int = absi(name.hash())
	var l: Dictionary = {"sign": h % SIGNS, "shape": (h / 29) % SHAPES, "pat": (h / 151) % PATTERNS, "a": (h / 7) % Main.COLORS.size(), "b": (h / 1931) % Main.COLORS.size()}
	for k: String in NAMES:
		if name.begins_with(k):
			l["sign"] = NAMES[k][(h / 13) % NAMES[k].size()]
	return l


static func luck() -> Dictionary:
	return {"sign": randi() % SIGNS, "shape": randi() % SHAPES, "pat": randi() % PATTERNS, "a": randi() % Main.COLORS.size(), "b": randi() % Main.COLORS.size()}


## Workshop for the own flag. Changes `pick` while the player taps.
static func editor(pick: Dictionary, big: int = 230) -> VBoxContainer:
	var box: VBoxContainer = UI.col(12)
	var top: HBoxContainer = UI.row(18)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	var ca: HBoxContainer = UI.row(7)
	var cb: HBoxContainer = UI.row(7)
	var em: GridContainer = GridContainer.new()
	em.columns = 7
	em.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	em.add_theme_constant_override("h_separation", 8)
	em.add_theme_constant_override("v_separation", 8)
	for x: Control in [top, ca, cb, em]:
		box.add_child(x)
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		for x: Control in [top, ca, cb, em]:
			UI.clear(x)
		var l: VBoxContainer = UI.col(10)
		l.alignment = BoxContainer.ALIGNMENT_CENTER
		for o: Array in [["شکل", "shape", SHAPES], ["طرح", "pat", PATTERNS]]:
			l.add_child(UI.button(o[0], func() -> void:
				pick[o[1]] = (int(pick[o[1]]) + 1) % int(o[2])
				draw[0].call()))
		l.add_child(UI.button("شانسی", func() -> void:
			pick.merge(luck(), true)
			draw[0].call()))
		top.add_child(make(pick, big))
		top.add_child(l)
		for o: Array in [[ca, "a", "رنگ اول"], [cb, "b", "رنگ دوم"]]:
			o[0].alignment = BoxContainer.ALIGNMENT_CENTER
			var t: Label = UI.label(o[2], 20, UI.MUTED)
			t.custom_minimum_size.x = 80
			o[0].add_child(t)
			for i: int in Main.COLORS.size():
				var on: bool = i == int(pick[o[1]])
				var k: PanelContainer = PanelContainer.new()
				k.custom_minimum_size = Vector2(47, 62)
				k.add_theme_stylebox_override("panel", Plate.of("fill", 0, UI.SAND if on else Color("4a3626"), Main.COLORS[i] * 1.45))
				o[0].add_child(UI.tap(k, func() -> void:
					pick[o[1]] = i
					draw[0].call()))
		for i: int in SIGNS:
			var on: bool = i == int(pick["sign"])
			var p: PanelContainer = PanelContainer.new()
			p.custom_minimum_size = Vector2(76, 76 if big > 200 else 66)
			p.add_theme_stylebox_override("panel", Plate.of("tile", 9, UI.GOLD if on else Color("7a5a40")))
			var x: Control = Control.new()
			x.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_layer(x, load("res://assets/ui/crest/sign_%d.webp" % i), Rect2(0, 0, 1, 1)).modulate.a = 1.0 if on else 0.7
			p.add_child(x)
			em.add_child(UI.tap(p, func() -> void:
				pick["sign"] = i
				draw[0].call()))
	draw[0].call()
	return box
