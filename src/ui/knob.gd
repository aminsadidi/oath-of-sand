class_name Knob
extends Button
## Round button for the arena: a coloured coin in a metal ring, a sign on it, a word below.

const COLORS: Dictionary = {"dark": Color("33241a"), "gold": Color("c98a1c"), "red": Color("a32a1c"), "blue": Color("1f5f8c")}

var say: String = "":                ## the word below
	set(v):
		say = v
		if _word:
			_word.text = Fa.digits(v)
var big: String = "":                ## a short text on the coin in place of a sign
	set(v):
		big = v
		if _big:
			_big.text = Fa.digits(v)
var _word: Label
var _big: Label
var _coin: Control


static func make(icon_id: String, word: String, call: Callable, kind: String = "dark", d: int = 88) -> Knob:
	var k: Knob = Knob.new()
	k.focus_mode = Control.FOCUS_NONE
	k.custom_minimum_size = Vector2(d + 14, d + 30)
	k.size_flags_vertical = Control.SIZE_SHRINK_END
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		k.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	k._coin = Control.new()
	k._coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.add_child(k._coin)
	k._coin.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	k._coin.offset_left = -d / 2.0
	k._coin.offset_right = d / 2.0
	k._coin.offset_bottom = d
	k._coin.pivot_offset = Vector2(d, d) / 2.0
	var ring: Panel = Panel.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.add_theme_stylebox_override("panel", Plate.of("medal", 0))
	k._coin.add_child(UI.full(ring))
	var c: Color = COLORS[kind]
	var fill: ColorRect = ColorRect.new()
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.material = Fx.mat("shader_type canvas_item; uniform vec4 c : source_color; void fragment() { vec2 q = UV * 2.0 - 1.0; float l = length(q); vec3 k = c.rgb * (1.25 - 0.75 * UV.y) + 0.22 * smoothstep(0.7, 0.0, length(q - vec2(0.0, -0.75))); k *= mix(1.0, 0.55, smoothstep(0.78, 1.0, l)); COLOR = vec4(k, smoothstep(1.0, 0.96, l)); }", {"c": c})
	k._coin.add_child(UI.full(fill))
	var e: float = d * 0.115
	for q: Array in [["left", e], ["top", e], ["right", -e], ["bottom", -e]]:
		fill.set("offset_" + q[0], q[1])
	if icon_id != "":
		var i: TextureRect = UI.icon(icon_id, 0)
		k._coin.add_child(UI.full(i))
		var g: float = d * 0.23
		for q: Array in [["left", g], ["top", g], ["right", -g], ["bottom", -g]]:
			i.set("offset_" + q[0], q[1])
	k._big = UI.bright("", int(d * 0.34), Color("ffe3a0"), UI.TITLE)
	k._big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	k._big.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	k._coin.add_child(UI.full(k._big))
	k._word = UI.bright("", 20)
	k._word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	k.add_child(k._word)
	k._word.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	k._word.offset_top = -34
	k.say = word
	k.draw.connect(func() -> void: k._coin.modulate = Color(0.45, 0.42, 0.40) if k.disabled else Color.WHITE)
	k.button_down.connect(func() -> void: k._coin.create_tween().tween_property(k._coin, "scale", Vector2(0.88, 0.88), 0.06))
	k.button_up.connect(func() -> void: k._coin.create_tween().tween_property(k._coin, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	k.pressed.connect(func() -> void:
		App.sfx("button", -6.0)
		call.call())
	return k
