class_name Intro
extends RefCounted
## First launch: name, emblem and colour of the school.


static func build(m: Main) -> void:
	var pick: Dictionary = {"sign": 1, "shape": 2, "pat": 1, "a": 0, "b": 6}
	UI.clear(m._frame)
	m.yard.visible = true
	m.yard.show_guests()
	m._shade.modulate.a = 0.8
	var all: VBoxContainer = UI.col(0)
	all.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m._frame.add_child(UI.margin(all, 14, 14))
	all.get_parent().size_flags_vertical = Control.SIZE_EXPAND_FILL
	var gap: Control = Control.new()
	gap.custom_minimum_size.y = 8
	all.add_child(gap)
	var logo: Label = Fx.title("سوگند شن", 104)
	all.add_child(logo)
	Fx.pulse(logo, 1.03, 1.6)
	var sub: Label = UI.bright("OATH OF SAND", 25, Color("e8c98c"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	all.add_child(sub)
	var fill: Control = Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	all.add_child(fill)
	var sheet: PanelContainer = UI.plate("sheet", 30)
	all.add_child(sheet)
	var c: VBoxContainer = UI.col(16)
	sheet.add_child(c)
	var l: Label = UI.wrap("یک مدرسه‌ی ورشکسته، شش تازه‌کار دست‌خالی و یک رؤیا: کولوسئوم روم.", 25, UI.SAND, UI.BOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(l)
	var name: LineEdit = LineEdit.new()
	name.max_length = 18
	name.placeholder_text = "نام مدرسه‌ات را بنویس"
	name.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name.custom_minimum_size.y = 84
	name.add_theme_font_size_override("font_size", 32)
	name.add_theme_color_override("font_color", UI.SAND)
	name.add_theme_stylebox_override("normal", Plate.of("tile", 10, Color("a07a55")))
	name.add_theme_stylebox_override("focus", Plate.of("tile", 10, UI.GOLD))
	c.add_child(name)
	c.add_child(Crest.editor(pick, 190))
	var last: HBoxContainer = UI.row(12)
	c.add_child(last)
	last.add_child(UI.grow(UI.button("سوگند می‌خورم", func() -> void:
		var t: String = name.text.strip_edges()
		if t.length() < 2:
			m.toast("یک نام برای مدرسه‌ات بنویس.", true)
			return
		App.game = Game.start(t, pick["sign"], pick["a"], randi())
		Crest.keep(pick)
		m.enter(), "gold", 34)))
	if App.device.picker:                                     # beside the other: on a small screen there is no line to spare
		last.add_child(UI.button("پشتیبان\nدارم", func() -> void: SafePage.back(m), "dark", 20))
