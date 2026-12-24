class_name Card
extends RefCounted
## Coloured picture cards: every kind of thing has its own colour, its picture steps out of the frame,
## two numbers say what it gives, and there is one button to press.

const BLUE: Color = Color("1f5f8c")
const GREEN: Color = Color("2f6b2c")
const TEAL: Color = Color("1d6a66")
const BROWN: Color = Color("7a4a22")
const WINE: Color = Color("7d2436")
const VIOLET: Color = Color("543078")
const STEEL: Color = Color("46505c")


## d: pic (path), tall (bool, a portrait that stands on the edge), wash, tag, state, state_on, head, note, bar [have, all], stats [[value, text]...], button
static func asset(d: Dictionary) -> Control:
	var out: MarginContainer = MarginContainer.new()          # room above for the picture that steps out
	out.mouse_filter = Control.MOUSE_FILTER_PASS
	out.add_theme_constant_override("margin_top", 26)
	var p: PanelContainer = UI.plate("panel", 18)
	(p.get_theme_stylebox("panel") as Plate).wash = d["wash"]
	out.add_child(p)
	var r: HBoxContainer = UI.row(16)
	p.add_child(r)
	var right: VBoxContainer = UI.col(8)
	right.custom_minimum_size.x = 268
	r.add_child(right)
	var room: Control = Control.new()
	room.custom_minimum_size.y = 146
	room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(room)
	room.add_child(_glow(d["wash"]))
	var t: TextureRect = TextureRect.new()
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if ResourceLoader.exists(d["pic"]):
		t.texture = load(d["pic"])
	room.add_child(UI.full(t))
	t.offset_top = -42
	if d.get("face", false):          # a person: framed portrait instead of a cut-out building
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.set_anchors_preset(Control.PRESET_CENTER_TOP)
		t.offset_left = -88
		t.offset_right = 88
		t.offset_top = -36
		t.offset_bottom = 140
		t.add_child(UI.full(UI.edging("frame", UI.GOLD)))
	if d.get("dark", false):
		t.modulate = Color(0.45, 0.42, 0.40) if d.get("face", false) else Color(0.10, 0.09, 0.09, 0.85)
	if d.has("stats"):
		right.add_child(stats(d["stats"]))
	var c: VBoxContainer = UI.col(7)
	UI.grow(c)
	r.add_child(c)
	var f: HFlowContainer = UI.flow(6)
	f.add_child(UI.chip(d["tag"], UI.PANEL_2, UI.SAND, 20))
	if d.get("state", "") != "":
		f.add_child(UI.chip(d["state"], UI.GOLD if d.get("state_on", false) else UI.PANEL_2, Color("2a1607") if d.get("state_on", false) else UI.MUTED, 19))
	c.add_child(f)
	var h: Label = UI.bright(d["head"], 34 if str(d["head"]).length() < 14 else 28, Color.WHITE, UI.TITLE)
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.add_child(h)
	if d.get("note", "") != "":
		c.add_child(UI.wrap(d["note"], 20, Color("e4d3b6")))
	if d.has("bar"):
		c.add_child(steps(int(d["bar"][0]), int(d["bar"][1])))
	var gap: Control = Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(gap)
	if d.has("button"):
		(d["button"] as Control).custom_minimum_size.y = 74
		c.add_child(d["button"])
	return out


static func _glow(c: Color) -> Control:
	var g: ColorRect = ColorRect.new()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.material = Fx.mat("shader_type canvas_item; uniform vec4 c : source_color; void fragment() { vec2 q = (UV - vec2(0.5, 0.80)) * vec2(1.0, 2.6); COLOR = vec4(c.rgb, smoothstep(0.55, 0.0, length(q)) * 0.8); }", {"c": c.lightened(0.45)})
	return UI.full(g)


## Small dark boxes with a big number and what it means.
static func stats(l: Array) -> Control:
	var r: HBoxContainer = UI.row(6)
	for x: Array in l:
		var p: PanelContainer = PanelContainer.new()
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var st: StyleBoxFlat = UI.box(Color(0.03, 0.02, 0.02, 0.62), 12, Color(1, 1, 1, 0.09), 6, 1)
		p.add_theme_stylebox_override("panel", st)
		p.size_flags_stretch_ratio = 1.0
		var v: VBoxContainer = UI.col(-4)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		for k: Array in [[UI.label(str(x[0]), 28, UI.GOLD, UI.TITLE)], [UI.wrap(x[1], 17, Color("dcc9a8"))]]:
			(k[0] as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(k[0])
		p.add_child(v)
		r.add_child(UI.grow(p))
	return r


## A bar made of pieces: levels of a building, days of a contract.
static func steps(have: int, all: int) -> Control:
	var r: HBoxContainer = UI.row(4)
	for i: int in all:
		var q: Panel = Panel.new()
		q.custom_minimum_size.y = 13
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		q.add_theme_stylebox_override("panel", UI.box(Color("ffb92e") if i < have else Color(0, 0, 0, 0.45), 4, Color.TRANSPARENT, 0))
		r.add_child(UI.grow(q))
	return r


## A wide picture with text over its dark lower edge.
static func banner(pic: String, head: String, note: String, h: int = 250) -> Control:
	var c: Control = Control.new()
	c.custom_minimum_size.y = h
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	c.clip_contents = true
	var t: TextureRect = TextureRect.new()
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists(pic):
		var a: AtlasTexture = AtlasTexture.new()          # the stands are in the upper part of the tall picture
		a.atlas = load(pic)
		a.region = Rect2(0, 0, a.atlas.get_width(), minf(a.atlas.get_height(), a.atlas.get_width() * h / 670.0 + 60.0))
		t.texture = a
	c.add_child(UI.full(t))
	var fd: TextureRect = Fx.fade()
	c.add_child(fd)
	fd.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fd.anchor_top = 0.35
	fd.offset_top = 0
	var v: VBoxContainer = UI.col(-2)
	v.alignment = BoxContainer.ALIGNMENT_END
	c.add_child(UI.full(v))
	v.offset_left = 20
	v.offset_right = -20
	v.offset_bottom = -16
	v.add_child(UI.bright(head, 38, Color("ffe3a0"), UI.TITLE))
	if note != "":
		var n: Label = UI.bright(note, 21, UI.SAND, UI.BOLD)
		n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(n)
	c.add_child(UI.full(UI.edging("frame", UI.GOLD)))
	return c


## Round gold coin with a level number.
static func level(n: int, size: int = 44) -> Control:
	var c: Control = Main.medal("", size, Callable())
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var l: Label = UI.bright(str(n), int(size * 0.5), Color("ffd98a"), UI.TITLE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	c.add_child(UI.full(l))
	return c
