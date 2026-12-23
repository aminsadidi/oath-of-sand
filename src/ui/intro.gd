class_name Intro
extends RefCounted
## First launch: name, emblem and colour of the school.


static func build(m: Main) -> void:
	var pick: Dictionary = {"e": 0, "c": 0}
	UI.clear(m._frame)
	m.yard.visible = true
	m.yard.show_guests()
	m._shade.modulate.a = 0.8
	var all: VBoxContainer = UI.col(0)
	all.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m._frame.add_child(UI.margin(all, 14, 14))
	all.get_parent().size_flags_vertical = Control.SIZE_EXPAND_FILL
	var gap: Control = Control.new()
	gap.custom_minimum_size.y = 26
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
	var em: GridContainer = GridContainer.new()
	em.columns = 6
	em.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	em.add_theme_constant_override("h_separation", 12)
	em.add_theme_constant_override("v_separation", 10)
	var cl: HBoxContainer = UI.row(12)
	cl.alignment = BoxContainer.ALIGNMENT_CENTER
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(em)
		UI.clear(cl)
		for i: int in Main.EMBLEMS:
			var x: Control = Main.crest(i, pick["c"], 92)
			x.modulate.a = 1.0 if i == pick["e"] else 0.4
			em.add_child(UI.tap(x, func() -> void:
				pick["e"] = i
				draw[0].call()))
		for i: int in Main.COLORS.size():
			var k: PanelContainer = PanelContainer.new()
			k.custom_minimum_size = Vector2(66, 66)
			k.add_theme_stylebox_override("panel", Plate.of("fill", 0, UI.SAND if i == pick["c"] else Color("4a3626"), Main.COLORS[i].lightened(0.2)))
			cl.add_child(UI.tap(k, func() -> void:
				pick["c"] = i
				draw[0].call()))
	draw[0].call()
	c.add_child(em)
	c.add_child(cl)
	c.add_child(UI.button("سوگند می‌خورم", func() -> void:
		var t: String = name.text.strip_edges()
		if t.length() < 2:
			m.toast("یک نام برای مدرسه‌ات بنویس.", true)
			return
		App.game = Game.start(t, pick["e"], pick["c"], randi())
		m.enter(), "gold", 34))
