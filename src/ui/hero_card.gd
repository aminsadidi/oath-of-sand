class_name HeroCard
extends RefCounted
## A picture of the man of the fight to send to friends: his face, his name, the emblem of the school and how it ended.
## It is laid out like a page of the game (WIDE units) and drawn once, half as large again.

const WIDE: Vector2i = Vector2i(720, 900)
const SHARP: float = 1.5
const FILE: String = "user://hero.jpg"


## The own fighter who did most and is still there; {} if nobody is left to be proud of.
static func star(b: Battle, me: int, dead: Array) -> Dictionary:
	var best: Battle.Unit = null
	for u: Battle.Unit in b.units:
		if u.side == me and not u.i in dead and not u.g.has("beast") and (not best or u.dealt > best.dealt):
			best = u
	return best.g if best else {}


static func open(m: Main, x: Dictionary, b: Battle, me: int) -> void:
	var v: SubViewport = SubViewport.new()
	v.size = Vector2i(Vector2(WIDE) * SHARP)
	v.size_2d_override = WIDE
	v.size_2d_override_stretch = true
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	var all: Control = _card(x, b, me)
	v.add_child(all)
	var box: VBoxContainer = m.pop("کارت قهرمان")
	box.add_child(v)
	var t: TextureRect = TextureRect.new()
	t.texture = v.get_texture()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.custom_minimum_size.y = minf(760.0, m.size.y - 420.0)
	box.add_child(t)
	box.add_child(UI.button("فرستادن برای دوستان", func() -> void: _send(m, v, x), "gold", 28, "scroll"))


static func _send(m: Main, v: SubViewport, x: Dictionary) -> void:
	var i: Image = v.get_texture().get_image()
	if not i or i.save_jpg(FILE, 0.92) != OK or not App.device.send(FILE, "image/jpeg", "کارت قهرمان", _words(x)):
		m.toast("کارت فرستاده نشد. شاید حافظه‌ی گوشی پر است.", true)


## The address of the game only once it stands in the store.
static func _words(x: Dictionary) -> String:
	var t: String = "%s، قهرمان مدرسه‌ی «%s» در بازی سوگند شن" % [Glad.full_name(x), App.game.s["school"]]
	return t + "\nhttps://myket.ir/app/" + Store.PACKAGE if Store.live() else t


static func _card(x: Dictionary, b: Battle, me: int) -> Control:
	var h: Control = Control.new()
	h.size = Vector2(WIDE)
	h.layout_direction = Control.LAYOUT_DIRECTION_LTR         # or every place would be mirrored
	var bg: TextureRect = TextureRect.new()
	bg.texture = load("res://assets/art/places/arena_%d.webp" % (6 - App.game.tier()))
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.55, 0.42, 0.36)
	h.add_child(UI.full(bg))
	var fd: TextureRect = Fx.fade()
	h.add_child(UI.full(fd))
	fd.anchor_top = 0.3
	_at(h, Fx.rays(Color(1.0, 0.75, 0.25, 0.9), 0), Rect2(0, -50, 720, 720))
	_at(h, Fx.title("پیروز میدان", 72), Rect2(0, 18, 720, 110))
	_at(h, UI.portrait(x, 400, UI.GOLD), Rect2(160, 140, 400, 400))
	_at(h, Crest.make(Crest.mine(), 170), Rect2(466, 420, 170, 170))
	_at(h, _line(Fx.title(x["name"], _fitting(x["name"], UI.TITLE, 84, 640))), Rect2(0, 540, 720, 120))
	var c: String = DB.c()["classes"][x["cls"]]["name"]
	var under: String = "%s، %s" % [c, x["nick"]] if str(x.get("nick", "")) != "" else c
	_at(h, _line(UI.bright(under, _fitting(under, UI.BOLD, 28, 640), UI.SAND)), Rect2(0, 652, 720, 44))
	var up: Array[int] = [0, 0]
	for u: Battle.Unit in b.units:
		up[u.side] += int(u.out == "")
	var p: PanelContainer = UI.plate("panel_gold", 12)
	p.layout_direction = Control.LAYOUT_DIRECTION_RTL
	var r: HBoxContainer = UI.row(16)
	r.add_child(_side(b, me, UI.GOLD))
	r.add_child(UI.bright("%d - %d" % [up[me], up[1 - me]], 44, UI.GOLD, UI.TITLE))
	r.add_child(_side(b, 1 - me, UI.SAND))
	p.add_child(r)
	_at(h, p, Rect2(40, 708, 640, 84))
	_at(h, _line(UI.bright("%d برد، %d حریف زمین‌خورده" % [x["wins"], x["kills"]], 23, Color("e8c98c"))), Rect2(0, 798, 720, 36))
	_at(h, _line(UI.bright("سوگند شن  ·  OATH OF SAND", 24, UI.GOLD, UI.TITLE)), Rect2(0, 842, 720, 44))
	h.add_child(UI.full(UI.edging("frame", UI.GOLD)))
	return h


static func _side(b: Battle, side: int, c: Color) -> Control:
	var t: String = b.teams[side]["name"]
	var l: Label = _line(UI.bright(t, _fitting(t, UI.BOLD, 27, 225), c))
	l.clip_text = true
	return UI.grow(l)


## The size at which a text still stays inside the frame.
static func _fitting(t: String, f: Font, size: int, room: float) -> int:
	return mini(size, int(size * room / maxf(1.0, f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)))


static func _line(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


static func _at(h: Control, c: Control, r: Rect2) -> void:
	h.add_child(c)
	c.set_anchors_preset(Control.PRESET_TOP_LEFT)
	c.offset_left = r.position.x             # not position: outside the tree it still thinks from right to left
	c.offset_top = r.position.y
	c.offset_right = r.end.x
	c.offset_bottom = r.end.y
