class_name UI
extends RefCounted
## Colours, fonts and small building blocks shared by every screen.

const TITLE: Font = preload("res://assets/fonts/lalezar/Lalezar-Regular.ttf")
const BOLD: Font = preload("res://assets/fonts/vazirmatn/Vazirmatn-Bold.ttf")
const TEXT: Font = preload("res://assets/fonts/vazirmatn/Vazirmatn-Medium.ttf")
const BG: Color = Color("1b120d")
const PANEL: Color = Color("2b1d15")
const PANEL_2: Color = Color("3a281c")
const LINE: Color = Color("5c412c")
const GOLD: Color = Color("e8b54a")
const SAND: Color = Color("f1e2c6")
const MUTED: Color = Color("b89f80")
const RED: Color = Color("b3261a")
const GREEN: Color = Color("7fb24a")
const BLUE: Color = Color("6aa7c9")
const RARITY: Array[Color] = [Color("6b5a48"), Color("6aa7c9"), Color("b678e0"), Color("f0b13c")]


static func box(c: Color, radius: int = 14, border: Color = Color.TRANSPARENT, pad: int = 14, w: int = 2) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(pad)
	if border.a > 0.0:
		s.border_color = border
		s.set_border_width_all(w)
	return s


static func panel(c: Color = PANEL, pad: int = 16, border: Color = LINE) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(c, 16, border, pad))
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	return p


static func label(t: String, size: int = 24, c: Color = SAND, font: Font = TEXT) -> Label:
	var l: Label = Label.new()
	l.text = Fa.digits(t)
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func wrap(t: String, size: int = 24, c: Color = SAND, font: Font = TEXT) -> Label:
	var l: Label = label(t, size, c, font)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


## kind: "gold" main action, "dark" ordinary, "red" dangerous
static func button(t: String, call: Callable, kind: String = "dark", size: int = 26, icon: String = "") -> Button:
	var b: Button = Button.new()
	b.text = Fa.digits(t)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = 76
	b.add_theme_font_override("font", BOLD)
	b.add_theme_font_size_override("font_size", size)
	var c: Color = {"gold": GOLD, "red": RED, "dark": PANEL_2}[kind]
	var ink: Color = Color("2a1607") if kind == "gold" else SAND
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		var s: StyleBoxFlat = box(c.darkened(0.18) if st == "pressed" else c, 14, c.lightened(0.22), 12)
		s.border_width_bottom = 2 if st == "pressed" else 5
		s.border_color = c.darkened(0.35) if kind != "dark" else LINE
		if st == "disabled":
			s.bg_color = Color("2a211b")
			s.border_color = Color("3b2f26")
		b.add_theme_stylebox_override(st, s)
	for k: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, ink)
	b.add_theme_color_override("font_disabled_color", Color("80705f"))
	if icon != "":
		b.icon = load("res://assets/icons/%s.svg" % icon)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", int(size * 1.35))
	b.pressed.connect(func() -> void:
		App.sfx("button", -6.0)
		call.call())
	return b


static func icon(id: String, size: int = 32) -> TextureRect:
	var t: TextureRect = TextureRect.new()
	t.texture = load("res://assets/icons/%s.svg" % id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(size, size)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func bar(value: float, c: Color, h: int = 14) -> ProgressBar:
	var p: ProgressBar = ProgressBar.new()
	p.max_value = 1.0
	p.step = 0.001
	p.value = value
	p.show_percentage = false
	p.custom_minimum_size.y = h
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("background", box(Color("140c08"), h / 2, Color.TRANSPARENT, 0))
	p.add_theme_stylebox_override("fill", box(c, h / 2, Color.TRANSPARENT, 0))
	return p


static func row(gap: int = 12) -> HBoxContainer:
	var r: HBoxContainer = HBoxContainer.new()
	r.add_theme_constant_override("separation", gap)
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	return r


static func col(gap: int = 12) -> VBoxContainer:
	var r: VBoxContainer = VBoxContainer.new()
	r.add_theme_constant_override("separation", gap)
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	return r


static func margin(c: Control, x: int = 20, y: int = 16) -> MarginContainer:
	var m: MarginContainer = MarginContainer.new()
	for k: String in ["left", "right"]:
		m.add_theme_constant_override("margin_" + k, x)
	for k: String in ["top", "bottom"]:
		m.add_theme_constant_override("margin_" + k, y)
	m.mouse_filter = Control.MOUSE_FILTER_PASS
	m.add_child(c)
	return m


static func grow(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


static func full(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


## The portrait made by the image agent, or a dark placeholder with the first letter until it arrives.
static func portrait(g: Dictionary, size: int) -> Control:
	var p: PanelContainer = PanelContainer.new()
	p.custom_minimum_size = Vector2(size, size)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", box(Color("33231a"), maxi(8, size / 9), Color.TRANSPARENT, 0))
	var path: String = "res://assets/art/faces/%s.webp" % g["face"]
	if ResourceLoader.exists(path):
		var t: TextureRect = TextureRect.new()
		t.texture = load(path)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.flip_h = bool(g.get("flip", false))
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(t)
	else:
		var l: Label = label(str(g["name"]).left(1), int(size * 0.5), LINE, TITLE)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p.add_child(l)
	return p


static func item_pic(it: Dictionary, size: int) -> Control:
	var p: PanelContainer = PanelContainer.new()
	p.custom_minimum_size = Vector2(size, size)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", box(Color("20150f"), 12, RARITY[int(it["rar"])], 5))
	for path: String in ["%s_t%d.webp" % [it["type"], it["tier"]], "%s.webp" % it["type"], "%s_t1.webp" % it["type"], "%s.svg" % it["type"]]:
		if ResourceLoader.exists("res://assets/art/items/" + path):
			var t: TextureRect = TextureRect.new()
			t.texture = load("res://assets/art/items/" + path)
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			p.add_child(t)
			return p
	var l: Label = label(str(DB.item_def(it["type"])["name"]), maxi(13, size / 6), MUTED, BOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(l)
	return p


static func money(coins: int, icon_id: String = "coin", size: int = 24) -> HBoxContainer:
	var r: HBoxContainer = row(6)
	r.add_child(label(str(coins), size, SAND, BOLD))
	r.add_child(icon(icon_id, int(size * 1.2)))
	return r


static func chip(t: String, c: Color = PANEL_2, ink: Color = SAND, size: int = 19) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	var s: StyleBoxFlat = box(c, 10, Color.TRANSPARENT, 6)
	s.content_margin_left = 12
	s.content_margin_right = 12
	p.add_theme_stylebox_override("panel", s)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(label(t, size, ink, BOLD))
	return p


static func flow(gap: int = 8) -> HFlowContainer:
	var f: HFlowContainer = HFlowContainer.new()
	f.add_theme_constant_override("h_separation", gap)
	f.add_theme_constant_override("v_separation", gap)
	f.mouse_filter = Control.MOUSE_FILTER_PASS
	return f


static func clear(c: Node) -> void:
	for n: Node in c.get_children():
		c.remove_child(n)
		n.queue_free()


## A panel that works as one big button.
static func tap(p: Control, call: Callable) -> Control:
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.set_meta("tap", call)
	var at: Array = [Vector2.ZERO]
	p.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				at[0] = e.global_position
			elif e.global_position.distance_to(at[0]) < 16.0:
				App.sfx("tab", -8.0)
				call.call())
	return p
