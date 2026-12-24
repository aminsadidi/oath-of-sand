class_name UI
extends RefCounted
## Colours, fonts and small building blocks shared by every screen.

const TITLE: Font = preload("res://assets/fonts/lalezar/Lalezar-Regular.ttf")
const BOLD: Font = preload("res://assets/fonts/vazirmatn/Vazirmatn-Bold.ttf")
const TEXT: Font = preload("res://assets/fonts/vazirmatn/Vazirmatn-Medium.ttf")
const BG: Color = Color("1b120d")
const PANEL: Color = Color("2b1d15")
const PANEL_2: Color = Color("3a281c")
const SOFT: Array = ["net", "tunic", "trousers", "gloves", "sandals", "bracer", "board"]   ## cloth, leather and wood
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


## Leather plate with a metal edge. The colours choose the kind: gold for what matters now, red for danger, dim for what is locked or over.
static func panel(c: Color = PANEL, pad: int = 16, border: Color = LINE) -> PanelContainer:
	var id: String = "panel"
	var rim: Color = Color.TRANSPARENT
	if border != LINE and border.s > 0.55 and border.h > 0.08 and border.h < 0.16:
		id = "panel_gold"
	elif border != LINE and (border.h < 0.06 or border.h > 0.95):
		id = "panel_red"
	elif border != LINE:
		rim = border.lightened(0.2)
	elif c == Color("3d2f14"):
		id = "panel_gold"
	elif c.v < PANEL.v * 0.9:
		id = "panel_dim"
	return plate(id, pad, rim)


static func plate(id: String, pad: float = 16.0, rim: Color = Color.TRANSPARENT) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	var st: Plate = Plate.of(id, pad, rim)
	if id == "panel" and rim.a == 0.0:
		st.wash = Plate.mood
	p.add_theme_stylebox_override("panel", st)
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	return p


## Nothing smaller than 11 sp on a phone (the screen is 720 units = 360 dp wide); the steps between small sizes stay.
static func readable(size: int) -> int:
	return size if size >= 26 else roundi(lerpf(22.0, 26.0, clampf((size - 16) / 10.0, 0.0, 1.0)))


static func label(t: String, size: int = 24, c: Color = SAND, font: Font = TEXT) -> Label:
	var l: Label = Label.new()
	l.text = Fa.digits(t)
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", readable(size))
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func wrap(t: String, size: int = 24, c: Color = SAND, font: Font = TEXT) -> Label:
	var l: Label = label(t, size, c, font)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


## kind: "gold" the one main action of a screen, "green" buying and upgrading, "dark" ordinary, "red" dangerous
static func button(t: String, call: Callable, kind: String = "dark", size: int = 26, icon: String = "") -> Button:
	var b: Button = Button.new()
	b.text = Fa.digits(t)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = 76
	b.add_theme_font_override("font", BOLD)
	b.add_theme_font_size_override("font_size", readable(size))
	var ink: Color = Color("3a1c05") if kind == "gold" else Color("fffbe8") if kind == "green" else SAND
	var art: String = "gold" if kind == "green" else kind
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var pl: Plate = Plate.of(
			"off" if st == "disabled" else art + "_down" if st.contains("pressed") else art,
			12,
			Color.TRANSPARENT,
			Color(0.44, 0.86, 0.80) if kind == "green" and st != "disabled" else Color.WHITE
		)
		pl.content_margin_top = 12 if st.contains("pressed") else 8
		pl.content_margin_bottom = 10 if st.contains("pressed") else 14
		b.add_theme_stylebox_override(st, pl)
	for k: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, ink)
	b.add_theme_color_override("font_disabled_color", Color("80705f"))
	b.add_theme_color_override("font_shadow_color", Color(1, 0.95, 0.75, 0.45) if kind == "gold" else Color(0, 0, 0, 0.7))
	b.add_theme_constant_override("shadow_offset_y", 1 if kind == "gold" else 2)
	b.add_theme_constant_override("shadow_offset_x", 0)
	if kind == "gold" and size >= 30:
		b.material = Fx.mat(Fx.SHINE)
	if icon != "":
		b.icon = picture(icon)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", int(size * 1.7))
	b.button_down.connect(func() -> void: Fx.spring(b, true))
	b.button_up.connect(func() -> void: Fx.spring(b, false))
	b.pressed.connect(func() -> void:
		App.sfx("button", -6.0)
		if call.is_valid():
			call.call())
	return b


static func picture(id: String) -> Texture2D:
	var p: String = "res://assets/ui/icons/%s.webp" % id
	return load(p if ResourceLoader.exists(p) else "res://assets/icons/%s.svg" % id)


static func icon(id: String, size: int = 32) -> TextureRect:
	var t: TextureRect = TextureRect.new()
	t.texture = picture(id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(size, size)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## The cup of a league: clay at the bottom of the road, gold in Rome.
static func cup(league: int, size: int = 32) -> TextureRect:
	var t: TextureRect = icon("trophy", size)
	var p: String = "res://assets/art/trophies/cup_%d.webp" % clampi((league + 1) / 2, 1, 5)
	if ResourceLoader.exists(p):
		t.texture = load(p)
		t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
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
	p.add_theme_stylebox_override("background", Plate.of("trough", 0))
	p.add_theme_stylebox_override("fill", Plate.of("fill", 0, Color.TRANSPARENT, c.lightened(0.18)))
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


## Height of the camera hole or notch at the top of the screen, in our units.
static func notch() -> float:
	if OS.has_environment("NOTCH"):
		return float(OS.get_environment("NOTCH"))
	if not OS.has_feature("mobile"):
		return 0.0
	var win: Vector2i = DisplayServer.window_get_size()
	var r: Rect2i = DisplayServer.get_display_safe_area()
	var view: Vector2 = (Engine.get_main_loop() as SceneTree).root.get_visible_rect().size
	return clampf(r.position.y * view.y / maxf(1.0, win.y), 0.0, 140.0)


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


static func face(g: Dictionary) -> String:
	if str(g.get("face", "")).begins_with("@"):       # one of the people around the school
		var who: String = "res://assets/art/people/%s.webp" % str(g["face"]).substr(1)
		return who if ResourceLoader.exists(who) else ""
	var path: String = "res://assets/art/faces/%s.webp" % g["face"]
	if ResourceLoader.exists(path):
		return path
	# not painted yet: the closest painted face of the same people, always the same one for the same person
	var kin: PackedStringArray = str(g["face"]).split("_")
	var l: Array = (["lioness", "shadow"] if g.get("woman", false) else ["rookie", "swift", "cunning", "stoic", "veteran", "brute", "showman", "fury"]).filter(func(f: String) -> bool: return ResourceLoader.exists("res://assets/art/faces/%s_%s.webp" % [kin[0], f]))
	return "" if l.is_empty() else "res://assets/art/faces/%s_%s.webp" % [kin[0], l[absi(str(g["name"]).hash()) % l.size()]]


## The painted portrait in a metal frame, or a dark placeholder with the first letter until it arrives.
static func portrait(g: Dictionary, size: int, edge: Color = Color("c98a4a")) -> Control:
	var h: Control = Control.new()
	h.custom_minimum_size = Vector2(size, size)
	h.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var path: String = face(g)
	if path != "":
		var t: TextureRect = TextureRect.new()
		t.texture = load(path)
		if path.contains("/people/"):                 # tall pictures: keep the head
			var top: AtlasTexture = AtlasTexture.new()
			top.atlas = t.texture
			top.region = Rect2(0, t.texture.get_height() * 0.03, t.texture.get_width(), t.texture.get_width())
			t.texture = top
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.flip_h = bool(g.get("flip", false))
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(full(t))
		t.offset_left = 3
		t.offset_top = 3
		t.offset_right = -3
		t.offset_bottom = -3
	else:
		var d: Panel = Panel.new()
		d.add_theme_stylebox_override("panel", Plate.of("tile", 0))
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(full(d))
		var l: Label = label(str(g["name"]).left(1), int(size * 0.5), LINE.lightened(0.15), TITLE)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.add_child(full(l))
	h.add_child(full(edging("frame" if size >= 84 else "tile_rim", edge)))
	return h


## A metal frame with a see-through middle.
static func edging(id: String = "frame", c: Color = Color("c98a4a")) -> Panel:
	var p: Panel = Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", Plate.of(id, 0, Color.TRANSPARENT, c.lightened(0.25)))
	return p


## Painted picture of an item. Tiers that are not painted yet are recoloured from the first one.
static func item_art(it: Dictionary) -> TextureRect:
	var t: TextureRect = TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tier: int = int(it["tier"])
	for k: int in range(tier, 0, -1):          # the best painted tier not above this one
		var path: String = "res://assets/art/items/%s_t%d.webp" % [it["type"], k]
		if ResourceLoader.exists(path):
			t.texture = load(path)
			if k < tier:
				t.material = Fx.mat(Fx.TIER, {"tier": tier, "metal": k == 1 and not DB.item_def(it["type"]).has("dmg") and not (it["type"] in SOFT)})
			return t
	for ext: String in [".webp", ".svg"]:
		if ResourceLoader.exists("res://assets/art/items/" + it["type"] + ext):
			t.texture = load("res://assets/art/items/" + it["type"] + ext)
			return t
	return null


static func item_pic(it: Dictionary, size: int) -> Control:
	var p: PanelContainer = PanelContainer.new()
	p.custom_minimum_size = Vector2(size, size)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rar: int = int(it["rar"])
	p.add_theme_stylebox_override("panel", Plate.of("tile", 7, [Color("8d6b4c"), Color("7cc4ee"), Color("cf8cff"), Color("ffc94d")][rar]))
	if rar > 0:
		p.add_child(Fx.rays(Color(RARITY[rar], 0.55), 0))
	var t: TextureRect = item_art(it)
	if t:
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


static func flow(gap: int = 8) -> HFlowContainer:
	var f: HFlowContainer = HFlowContainer.new()
	f.add_theme_constant_override("h_separation", gap)
	f.add_theme_constant_override("v_separation", gap)
	f.mouse_filter = Control.MOUSE_FILTER_PASS
	return f


static func clear(c: Node) -> void:
	for x: Node in c.get_children():
		c.remove_child(x)
		x.queue_free()


static func chip(t: String, c: Color = PANEL_2, ink: Color = SAND, size: int = 19) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	var s: Plate = Plate.of("chip_gold" if c == GOLD else "chip", 5)
	s.content_margin_left = 13
	s.content_margin_right = 13
	p.add_theme_stylebox_override("panel", s)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(label(t, size, GOLD if c == GOLD else ink, BOLD))         # the gold chip is a gold rim on dark
	return p


## Label with a dark outline, readable on any picture.
static func bright(t: String, size: int = 24, c: Color = SAND, font: Font = BOLD) -> Label:
	var l: Label = label(t, size, c, font)
	l.add_theme_color_override("font_outline_color", Color("1a0d06"))
	l.add_theme_constant_override("outline_size", maxi(6, size / 4))
	return l


static var taken: int = -1           ## frame in which something inside was already pressed


## Inside a list nothing may swallow the finger: a drag that starts on a button or a picture has to move the list,
## and a touch on a picture has to reach the card it lies on.
static func loosen(n: Node) -> void:
	if not (n is Control) or n is ScrollContainer or n is LineEdit or n is Range:
		return
	if n is BaseButton:
		n.pressed.connect(func() -> void:
			taken = Engine.get_process_frames()
			App.mark())
	if (n as Control).mouse_filter != Control.MOUSE_FILTER_STOP:
		return
	var p: Node = n.get_parent()
	while p is Control:
		if p is ScrollContainer or p.has_meta("tap"):
			(n as Control).mouse_filter = Control.MOUSE_FILTER_PASS
			return
		p = p.get_parent()


## A panel that works as one big button.
static func tap(p: Control, call: Callable) -> Control:
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.set_meta("tap", call)
	var at: Array = [Vector2.ZERO]
	p.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			Fx.spring(p, e.pressed)
			if e.pressed:
				at[0] = e.global_position
			elif e.global_position.distance_to(at[0]) < 24.0 and taken != Engine.get_process_frames():
				taken = Engine.get_process_frames()
				App.sfx("tab", -8.0)
				App.mark()
				call.call())
	return p
