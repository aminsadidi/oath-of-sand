class_name Intro
extends RefCounted
## First launch: name, emblem and colour of the school.


static func build(m: Main) -> void:
	var pick: Dictionary = {"e": 0, "c": 0}
	UI.clear(m._frame)
	var c: VBoxContainer = UI.col(18)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var logo: TextureRect = TextureRect.new()
	logo.texture = load("res://assets/art/brand/icon.webp")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size.y = 250
	c.add_child(logo)
	for t: Array in [["سوگند شن", 70, UI.GOLD, UI.TITLE], ["یک مدرسه‌ی ورشکسته، شش تازه‌کار دست‌خالی و یک رؤیا: کولوسئوم روم.", 25, UI.SAND, UI.TEXT], ["نام مدرسه‌ات", 26, UI.MUTED, UI.BOLD]]:
		var l: Label = UI.wrap(t[0], t[1], t[2], t[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
	var name: LineEdit = LineEdit.new()
	name.max_length = 18
	name.placeholder_text = "مثلاً لودوس شیر"
	name.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name.custom_minimum_size.y = 84
	name.add_theme_font_size_override("font_size", 32)
	name.add_theme_color_override("font_color", UI.SAND)
	name.add_theme_stylebox_override("normal", UI.box(UI.PANEL, 14, UI.LINE))
	name.add_theme_stylebox_override("focus", UI.box(UI.PANEL, 14, UI.GOLD))
	c.add_child(name)
	var em: HBoxContainer = UI.row(12)
	var cl: HBoxContainer = UI.row(12)
	em.alignment = BoxContainer.ALIGNMENT_CENTER
	cl.alignment = BoxContainer.ALIGNMENT_CENTER
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(em)
		UI.clear(cl)
		for i: int in 6:
			var x: Control = Main.crest(i, pick["c"], 96)
			x.modulate.a = 1.0 if i == pick["e"] else 0.4
			em.add_child(UI.tap(x, func() -> void:
				pick["e"] = i
				draw[0].call()))
			var k: PanelContainer = PanelContainer.new()
			k.custom_minimum_size = Vector2(66, 66)
			k.add_theme_stylebox_override("panel", UI.box(Main.COLORS[i], 33, UI.SAND if i == pick["c"] else UI.BG, 0, 5))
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
	var mg: Control = UI.margin(c, 34, 30)
	mg.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m._frame.add_child(mg)
