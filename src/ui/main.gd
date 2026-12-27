class_name Main
extends Control
## The shell: background, top bar, page, bottom tabs, pop-ups. Each page is a script with build(main, box).

const TABS: Array = [["home", "خانه", "home"], ["team", "تیم", "team"], ["market", "بازار", "shop"], ["league", "لیگ", "league"], ["school", "مدرسه", "dummy"]]
const COLORS: Array[Color] = [
	Color("a3261c"), Color("d29a2e"), Color("2f6f8f"), Color("4f7a35"), Color("6d3f8c"), Color("d8cbb2"), Color("2a2426"),
	Color("6b1a2e"), Color("1f6b62"), Color("b5602a"),
]
const MOOD: Dictionary = {
	"home": Color(0.36, 0.20, 0.10, 0.55), "team": Color(0.44, 0.13, 0.12, 0.62), "market": Color(0.12, 0.30, 0.42, 0.66),
	"league": Color(0.34, 0.25, 0.07, 0.62), "school": Color(0.10, 0.32, 0.27, 0.62),
}
const TWICE: int = 400               ## ms: a second "back" so soon is the same press
const FRAMES: int = 4                ## and so is one within these frames, however long a slow phone needs for them
const PLACE: Dictionary = {"team": "places/barracks", "market": "places/market", "league": "places/arena_1", "school": "places/smithy"}

var tab: String = "home"
var sub: Dictionary = {}             ## page id -> chosen inner tab
var yard: Yard
var hub: Control                     ## the home screen: buttons laid over the living yard
var _bg: TextureRect
var _shade: ColorRect
var _bar: MarginContainer
var _scroll: ScrollContainer
var _page: VBoxContainer
var _nav: HBoxContainer
var _frame: VBoxContainer
var _pops: Array[Control] = []
var _went_back: int = -TWICE
var _back_frame: int = -FRAMES
var _toast: Control
var _seen: Dictionary = {}           ## last shown money, so that the numbers can run
var _money: Dictionary = {}          ## "coins" -> its plate in the top bar


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	layout_direction = LAYOUT_DIRECTION_RTL
	var c: ColorRect = ColorRect.new()
	c.color = UI.BG
	add_child(UI.full(c))
	_bg = TextureRect.new()
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(UI.full(_bg))
	yard = Yard.new()
	yard.layout_direction = LAYOUT_DIRECTION_LTR
	yard.visible = false
	add_child(UI.full(yard))
	yard.picked.connect(func(x: Dictionary) -> void: TeamPage.open(self, x))
	_shade = ColorRect.new()
	_shade.mouse_filter = MOUSE_FILTER_IGNORE
	_shade.material = Fx.mat("shader_type canvas_item; void fragment() { vec2 q = UV - vec2(0.5, 0.42); float v = smoothstep(0.25, 0.85, length(q * vec2(1.0, 1.15))); COLOR = vec4(0.05, 0.025, 0.012, v * 0.85); }")
	add_child(UI.full(_shade))
	add_child(Fx.embers(Vector2(720, 1280)))
	_frame = UI.col(0)
	add_child(UI.full(_frame))
	_frame.offset_top = UI.notch()
	if UI.notch() > 0.0:
		var cap: ColorRect = ColorRect.new()
		cap.color = Color("170d08")
		cap.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(cap)
		cap.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
		cap.offset_bottom = UI.notch()
	var had: bool = App.game != null or App.load_save()
	App.music("home")
	if had:
		App.device.here(true)
		enter()
	else:
		Intro.build(self)


func enter() -> void:
	App.warm.school(App.game)
	UI.clear(_frame)
	_seen.clear()
	_bar = MarginContainer.new()
	_frame.add_child(_bar)
	hub = Control.new()
	hub.size_flags_vertical = SIZE_EXPAND_FILL
	hub.mouse_filter = MOUSE_FILTER_IGNORE
	_frame.add_child(hub)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_frame.add_child(_scroll)
	_page = UI.col(14)
	UI.grow(_page)
	var m: Control = UI.margin(_page, 18, 18)
	UI.grow(m)
	_scroll.add_child(m)
	var np: PanelContainer = PanelContainer.new()
	var st: Plate = Plate.of("strip", 6)
	st.content_margin_top = 12
	np.add_theme_stylebox_override("panel", st)
	_nav = UI.row(2)
	np.add_child(_nav)
	_frame.add_child(np)
	Clock.begin(App.game)
	go(tab)
	if App.game.s.has("live"):
		if App.game.s["live"].has("pair") and not (Clock.is_free(App.game) and Clock.behind(App.game) == 0):
			App.game.s.erase("live")          # the clock decides: join it, or hear how it went
		else:
			DayFlow.resume.call_deferred(self)
	if not has_node("Beat"):
		var t: Timer = Timer.new()
		t.name = "Beat"
		t.timeout.connect(func() -> void: DayFlow.beat(self))
		add_child(t)
		t.start(1.0)


func go(id: String) -> void:
	tab = id
	_scroll.scroll_vertical = 0
	refresh()
	if id != "home":
		Fx.enter(_page.get_children())
	else:
		Fx.enter(hub.get_children())
		DayFlow.surprise(self)


func refresh() -> void:
	var g: Game = App.game
	UI.clear(_page)
	UI.clear(hub)
	_top()
	UI.clear(_nav)
	for t: Array in TABS:
		_nav.add_child(_tab_button(t))
	var home: bool = tab == "home"
	Plate.mood = MOOD[tab]
	yard.guests.clear()
	yard.visible = home
	hub.visible = home
	_scroll.visible = not home
	_shade.modulate.a = 0.35 if home else 1.0
	if home:
		yard.show_school(g)
	else:
		var bg: String = "res://assets/art/%s.webp" % ("places/arena_%d" % (6 - g.tier()) if tab == "league" else PLACE[tab])
		if ResourceLoader.exists(bg):
			_bg.texture = load(bg)
			_bg.modulate = Color(0.42, 0.38, 0.36)
		else:
			_bg.texture = Fx.blurred("res://assets/art/places/ludus_1.webp")
			_bg.modulate = {"team": Color(0.42, 0.30, 0.26), "market": Color(0.46, 0.32, 0.24), "league": Color(0.40, 0.31, 0.22), "school": Color(0.34, 0.31, 0.30)}[tab]
	match tab:
		"home": HomePage.build(self, hub)
		"team": TeamPage.build(self, _page)
		"market": MarketPage.build(self, _page)
		"league": LeaguePage.build(self, _page)
		"school": SchoolPage.build(self, _page)
	if g:
		App.save()


func _tab_button(t: Array) -> Control:
	var on: bool = t[0] == tab
	var p: Control = Control.new()
	p.custom_minimum_size.y = 98
	UI.grow(p)
	if on:
		var glow: ColorRect = Fx.rays(Color(1.0, 0.72, 0.28, 0.75), 0)
		p.add_child(glow)
		glow.set_anchors_and_offsets_preset(PRESET_CENTER)
		glow.offset_left = -86
		glow.offset_right = 86
		glow.offset_top = -112
		glow.offset_bottom = 60
	var ic: TextureRect = UI.icon(t[2], 0)
	p.add_child(ic)
	var h: float = 42.0 if on else 29.0
	ic.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	ic.offset_left = -h
	ic.offset_right = h
	ic.offset_top = -30.0 if on else 6.0
	ic.offset_bottom = ic.offset_top + h * 2.0
	if on:
		ic.pivot_offset = Vector2(h, h)
		ic.scale = Vector2(0.6, 0.6)
		ic.tree_entered.connect(func() -> void: ic.create_tween().tween_property(ic, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	else:
		ic.modulate = Color(0.66, 0.60, 0.56)
	var l: Label = UI.bright(t[1], 23 if on else 19, UI.GOLD if on else UI.MUTED)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	l.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	l.offset_top = -36
	if not on and _waits(t[0]):
		var dot: Panel = Panel.new()
		dot.mouse_filter = MOUSE_FILTER_IGNORE
		dot.add_theme_stylebox_override("panel", UI.box(Color("e8321f"), 11, Color("ffd9c8"), 0, 2))
		p.add_child(dot)
		dot.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
		dot.offset_left = 16
		dot.offset_right = 38
		dot.offset_top = 6
		dot.offset_bottom = 28
	return UI.tap(p, func() -> void: go(t[0]))


## A red dot only when there is something worth doing behind the tab.
func _waits(id: String) -> bool:
	var g: Game = App.game
	match id:
		"team":
			return g.s["glads"].any(func(x: Dictionary) -> bool: return Roster.promise_due(g, x) or (x["gear"].is_empty() and not g.s["items"].is_empty()))
		"school":
			return Fate.waiting(g) > 0 or Doctor.now(g).is_empty() and Doctor.cost(g, 0) <= int(g.s["coins"]) and g.s["glads"].any(func(x: Dictionary) -> bool: return not x["injury"].is_empty())
	return false


func _top() -> void:
	UI.clear(_bar)
	_money.clear()
	var s: Dictionary = App.game.s
	var p: PanelContainer = PanelContainer.new()
	var st: Plate = Plate.of("strip", 14)
	st.flip = true
	st.content_margin_top = 16
	st.content_margin_bottom = 18
	p.add_theme_stylebox_override("panel", st)
	var r: HBoxContainer = UI.row(12)
	var lv: int = Renown.level(App.game)
	var cr: Control = Control.new()
	cr.custom_minimum_size = Vector2(82, 78)
	cr.layout_direction = LAYOUT_DIRECTION_LTR
	cr.add_child(Crest.make(Crest.mine(), 74))
	var coin: Control = Card.level(lv, 42)
	cr.add_child(coin)
	coin.position = Vector2(46, 40)
	r.add_child(UI.tap(cr, func() -> void: _levels()))
	var c: VBoxContainer = UI.col(0)
	UI.grow(c)
	var n: Label = UI.bright(s["school"], 27, UI.SAND, UI.TITLE)
	n.clip_text = true
	c.add_child(n)
	c.add_child(UI.bar(Renown.part(App.game), UI.GOLD, 12))
	var where: Label = UI.label("%s، روز %d از %d" % [DB.c()["leagues"][int(s["league"]) - 1]["name"], int(s["sday"]), Game.DAYS], 18, Color("d3b78e"))
	where.clip_text = true
	c.add_child(where)
	r.add_child(UI.tap(c, func() -> void: _levels()))
	for k: Array in [["coins", "coin"], ["gems", "gem"]]:
		var b: PanelContainer = PanelContainer.new()
		var bs: Plate = Plate.of("chip", 5)
		bs.content_margin_left = 6
		bs.content_margin_right = 14
		b.add_theme_stylebox_override("panel", bs)
		b.size_flags_vertical = SIZE_SHRINK_CENTER
		var q: HBoxContainer = UI.row(4)
		var l: Label = UI.label("", 23, UI.SAND, UI.BOLD)
		q.add_child(l)
		q.add_child(UI.icon(k[1], 34))
		b.add_child(q)
		var plus: Label = UI.bright("+", 28, Color("a8dc78"), UI.TITLE)
		q.add_child(plus)
		q.move_child(plus, 0)
		UI.tap(b, func() -> void: GemPage.open(self, "", 0 if k[0] == "gems" else 1))
		r.add_child(b)
		_money[k[0]] = b
		var now: int = int(s[k[0]])
		var was: int = _seen.get(k[0], now)
		_seen[k[0]] = now
		l.text = Fa.digits(str(now))
		if was != now:
			l.ready.connect(func() -> void:
				Fx.roll(l, was, now)
				Fx.spring.call_deferred(b, false)
				b.scale = Vector2(1.2, 1.2))
	var cog: Control = Main.medal("", 58, settings)
	cog.size_flags_vertical = SIZE_SHRINK_CENTER
	var w: TextureRect = GiftView.mark("cog")
	w.modulate = Color("ffd98a")
	cog.add_child(UI.full(w))
	w.offset_left = 13
	w.offset_top = 13
	w.offset_right = -13
	w.offset_bottom = -13
	r.add_child(cog)
	p.add_child(r)
	UI.grow(p)
	_bar.add_child(p)


## Sound, music, reminder, backup, thanks, new start.
func settings() -> void:
	if not _pops.is_empty():
		return
	var box: VBoxContainer = pop("تنظیمات")
	for q: Array in [["shout", "صدای میدان", "sound"], ["smile", "موسیقی", "tunes"]]:
		box.add_child(_switch(q[0], q[1], App.get(q[2]), func(on: bool) -> void:
			App.set(q[2], on)
			App.music("home")
			App.save()))
	if App.device.bridge:
		box.add_child(_switch("clock", "یادآور نبرد", App.bell == Device.ON, App.device.set_bell))
		if App.device.muted():
			box.add_child(UI.button("گوشی اجازه‌ی اعلان نداده؛ درستش کن", func() -> void:
				close()
				App.device.set_bell(true), "red", 21))
	box.add_child(UI.button("پشتیبان مدرسه", func() -> void: SafePage.open(self), "dark", 24, "chest"))
	box.add_child(UI.button("سازندگان و سپاس", func() -> void: SchoolPage.thanks(self), "dark", 24, "scroll"))
	box.add_child(UI.button("شروع دوباره", func() -> void: ask("مدرسه‌ی تازه", "همه چیز پاک می‌شود و دیگر برنمی‌گردد. مطمئنی؟", "پاک کن و از نو بساز", func() -> void:
		App.device.remember()
		App.game = null
		App.device.ring()
		App.wipe()
		tab = "home"
		sub.clear()
		close_all()
		Intro.build(self), "red"), "dark", 24))
	box.add_child(UI.label("سوگند شن، نسخه‌ی %s" % ProjectSettings.get_setting("application/config/version", ""), 18, UI.MUTED))


func _switch(icon: String, text: String, on: bool, turn: Callable) -> Control:
	var p: PanelContainer = UI.plate("panel", 14)
	var r: HBoxContainer = UI.row(14)
	r.add_child(UI.icon(icon, 50))
	r.add_child(UI.grow(UI.label(text, 26, UI.SAND, UI.BOLD)))
	var b: Button = UI.button("روشن" if on else "خاموش", func() -> void:
		turn.call(not on)
		close()
		settings(), "green" if on else "dark", 24)
	b.custom_minimum_size.x = 170
	r.add_child(b)
	p.add_child(r)
	return p


## The road of fame: what every level of the school opens.
func _levels() -> void:
	if not _pops.is_empty():
		return
	var g: Game = App.game
	var now: int = Renown.level(g)
	var box: VBoxContainer = pop("شهرت مدرسه")
	var hp: PanelContainer = UI.plate("panel_gold", 16)
	var h: HBoxContainer = UI.row(16)
	h.add_child(Card.level(now, 104))
	var c: VBoxContainer = UI.col(6)
	UI.grow(c)
	c.add_child(UI.bright(Renown.TITLES[now - 1], 34, UI.GOLD, UI.TITLE))
	c.add_child(UI.bar(Renown.part(g), UI.GOLD, 20))
	c.add_child(UI.label("شهرت %d%s" % [Renown.top(g), " از %d" % Renown.SCHOOL[now] if now < Renown.SCHOOL.size() else ""], 20, UI.SAND, UI.BOLD))
	h.add_child(c)
	hp.add_child(h)
	box.add_child(hp)
	box.add_child(UI.wrap("برد، جام و نبرد تمرینی کامل شهرت می‌آورد. سطح هیچ‌وقت پایین نمی‌آید. هر سطح: %d سکه و ۵ الماس." % Renown.present(g), 20, UI.MUTED))
	for lv: int in range(maxi(2, now), Renown.SCHOOL.size() + 1):
		var p: PanelContainer = UI.plate("panel" if lv <= now + 1 else "panel_dim", 12)
		var r: HBoxContainer = UI.row(14)
		var k: Control = Card.level(lv, 62)
		if lv > now:
			k.modulate = Color(0.55, 0.5, 0.48)
		r.add_child(k)
		var t: VBoxContainer = UI.col(2)
		UI.grow(t)
		t.add_child(UI.label("%s، شهرت %d" % [Renown.TITLES[lv - 1], Renown.SCHOOL[lv - 1]], 23, UI.GOLD if lv <= now else UI.SAND, UI.BOLD))
		for o: Array in Renown.opens(lv):
			var q: HBoxContainer = UI.row(8)
			q.add_child(UI.icon(o[0], 32))
			q.add_child(UI.wrap(o[1], 20, UI.SAND if lv <= now + 1 else UI.MUTED))
			t.add_child(q)
		r.add_child(t)
		r.add_child(UI.icon("laurel" if lv <= now else "lock", 40))
		p.add_child(r)
		box.add_child(p)


## Coins jump from the finger into the purse.
func reward(kind: String, from: Vector2 = Vector2.INF) -> void:
	var to: Control = _money.get("gems" if kind == "gem" else "coins")
	if to:
		Fx.fly(self, kind, get_viewport().get_mouse_position() if from == Vector2.INF else from, to.global_position + to.size / 2.0)


# ------------------------------------------------------------------ pop-ups

## Opens a sheet and returns the box to fill. `closed` runs when the player leaves it.
func pop(title: String, closed: Callable = Callable(), can_close: bool = true) -> VBoxContainer:
	var o: Control = Control.new()
	add_child(UI.full(o))
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.01, 0.72)
	o.add_child(UI.full(dim))
	if can_close:                             # a tap beside the sheet closes it
		dim.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed and not _pops.is_empty() and _pops.back() == o:
				close())
	var p: PanelContainer = UI.plate("sheet", 30)
	o.add_child(p)
	o.offset_top = UI.notch()
	dim.offset_top = -UI.notch()
	p.anchor_left = 0.0
	p.anchor_right = 1.0
	p.anchor_top = 0.5
	p.anchor_bottom = 0.5
	p.offset_left = 14
	p.offset_right = -14
	p.grow_vertical = GROW_DIRECTION_BOTH
	var pl: Plate = p.get_theme_stylebox("panel")
	pl.content_margin_top = 40
	var c: VBoxContainer = UI.col(14)
	p.add_child(c)
	o.set_meta("closed", closed)
	o.set_meta("locked", not can_close)
	c.add_child(_ribbon(title, can_close))
	var sc: ScrollContainer = ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	c.add_child(sc)
	var box: VBoxContainer = UI.col(12)
	UI.grow(box)
	sc.add_child(box)
	var fit: Callable = func() -> void: sc.custom_minimum_size.y = minf(box.get_combined_minimum_size().y, size.y - 250.0 - UI.notch())
	box.minimum_size_changed.connect(fit)
	fit.call()
	_pops.append(o)
	o.modulate.a = 0.0
	create_tween().tween_property(o, "modulate:a", 1.0, 0.12)
	p.resized.connect(func() -> void: p.pivot_offset = p.size / 2.0)
	p.scale = Vector2(0.86, 0.86)
	p.create_tween().tween_property(p, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return box


## The red ribbon over the upper edge of a sheet, with its name and the cross.
func _ribbon(title: String, can_close: bool) -> Control:
	var head: Control = Control.new()
	head.mouse_filter = MOUSE_FILTER_IGNORE
	head.custom_minimum_size.y = 20
	var rb: PanelContainer = PanelContainer.new()
	rb.mouse_filter = MOUSE_FILTER_IGNORE
	var rs: Plate = Plate.of("ribbon", 4)
	rs.content_margin_left = 46
	rs.content_margin_right = 46
	rs.content_margin_bottom = 8
	rb.add_theme_stylebox_override("panel", rs)
	var tl: Label = UI.bright(title, 34 if title.length() < 22 else 27, Color("ffe3a0"), UI.TITLE)
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rb.add_child(tl)
	head.add_child(rb)
	rb.set_anchors_and_offsets_preset(PRESET_CENTER_TOP, PRESET_MODE_MINSIZE)
	rb.grow_horizontal = GROW_DIRECTION_BOTH
	rb.offset_top = -80
	rb.offset_bottom = 0
	if can_close:
		var x: Control = medal("", 62, close)
		var xl: Label = UI.bright("×", 44, Color("ffd98a"), UI.TITLE)
		xl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		xl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		x.add_child(UI.full(xl))
		head.add_child(x)
		x.set_anchors_and_offsets_preset(PRESET_TOP_LEFT)
		x.offset_left = -26
		x.offset_top = -62
		x.offset_right = 36
		x.offset_bottom = 0
	return head


## Round metal button with a picture; badge = small red mark with a number or sign.
static func medal(icon_id: String, size: int, call: Callable, note: String = "", badge: String = "") -> Control:
	var h: Control = Control.new()
	h.layout_direction = LAYOUT_DIRECTION_LTR
	h.custom_minimum_size = Vector2(size, size + (26 if note != "" else 0))
	var d: Panel = Panel.new()
	var st: Plate = Plate.of("medal", 0)
	d.add_theme_stylebox_override("panel", st)
	d.mouse_filter = MOUSE_FILTER_IGNORE
	d.size = Vector2(size, size)
	h.add_child(d)
	if icon_id != "":
		var ic: TextureRect = UI.icon(icon_id, 0)
		d.add_child(ic)
		ic.anchor_left = 0.17
		ic.anchor_top = 0.17
		ic.anchor_right = 0.83
		ic.anchor_bottom = 0.83
	if note != "":
		var l: Label = UI.bright(note, 20)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		h.add_child(l)
		l.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
		l.offset_top = -34
		l.offset_left = -20
		l.offset_right = 20
	if badge != "":
		var b: PanelContainer = PanelContainer.new()
		b.mouse_filter = MOUSE_FILTER_IGNORE
		b.layout_direction = LAYOUT_DIRECTION_LTR
		var bs: Plate = Plate.of("fill", 0, Color.TRANSPARENT, Color("ff5038"))
		bs.content_margin_left = 10
		bs.content_margin_right = 10
		b.add_theme_stylebox_override("panel", bs)
		b.add_child(UI.bright(badge, 20, Color.WHITE))
		b.position = Vector2(size * 0.62, -6)
		h.add_child(b)
		Fx.pulse(b, 1.18, 0.45)
	if call.is_valid():
		UI.tap(h, call)
	return h


func close() -> void:
	if _pops.is_empty():
		return
	var o: Control = _pops.pop_back()
	var f: Callable = o.get_meta("closed")
	_drop(o)
	if f.is_valid():
		f.call()


func close_all() -> void:
	for o: Control in _pops:
		_drop(o)
	_pops.clear()


## A sheet lives on until the end of the frame; a second quick touch must not reach it any more.
func _drop(o: Control) -> void:
	o.hide()
	o.queue_free()


func ask(title: String, text: String, yes: String, call: Callable, kind: String = "gold") -> void:
	var b: VBoxContainer = pop(title)
	b.add_child(UI.wrap(text, 24))
	b.add_child(UI.button(yes, func() -> void:
		close()
		call.call(), kind))


func toast(t: String, bad: bool = false) -> void:
	if bad and t == Game.POOR:
		App.sfx("error", -10.0)
		GemPage.open(self, "برای این کار الماس کم داری.")
		return
	if is_instance_valid(_toast):
		_toast.queue_free()
	App.sfx("error" if bad else "reward", -10.0)
	_toast = UI.plate("panel_red" if bad else "panel_gold", 18)
	_toast.mouse_filter = MOUSE_FILTER_IGNORE
	var l: Label = UI.wrap(t, 24, UI.SAND, UI.BOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_child(l)
	add_child(_toast)
	_toast.set_anchors_and_offsets_preset(PRESET_TOP_WIDE, PRESET_MODE_MINSIZE, 24)
	_toast.offset_top = 120 + UI.notch()
	_toast.offset_bottom = _toast.offset_top          # as tall as its words and no taller
	_toast.pivot_offset = Vector2(size.x / 2.0, 30)
	_toast.scale = Vector2(0.7, 0.7)
	_toast.create_tween().tween_property(_toast, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var tw: Tween = _toast.create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.3)
	tw.tween_callback(_toast.queue_free)


## Runs a rule that answers "" when it worked and a reason when it did not.
func did(answer: String, good: String = "") -> bool:
	if answer != "":
		toast(answer, true)
		return false
	if good != "":
		toast(good)
	refresh()
	return true


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		var now: int = Time.get_ticks_msec()
		var frame: int = Engine.get_process_frames()
		var twice: bool = now - _went_back < TWICE or frame - _back_frame < FRAMES      # Android 16 reports one press two times
		print("back after %d ms, %d frames%s" % [now - _went_back, frame - _back_frame, ", the same press" if twice else ""])
		if twice:
			return
		_went_back = now
		_back_frame = frame
		if has_meta("night"):
			return
		if not _frame.visible:              # a fight is on: the sand has no back door
			toast("نبرد نیمه‌کاره نمی‌ماند.", true)
		elif not _pops.is_empty():
			if not _pops.back().get_meta("locked"):
				close()
		elif App.game and tab != "home":
			go("home")
		elif not App.game:
			App.leave()
		else:
			ask("می‌روی؟", "همه‌چیز ذخیره شده. بچه‌ها منتظرت می‌مانند.", "خروج از بازی", func() -> void:
				App.leave(), "dark")


static func title(t: String, note: String = "") -> Control:
	var r: HBoxContainer = UI.row(10)
	r.add_child(UI.bright(t, 33, UI.GOLD, UI.TITLE))
	var line: ColorRect = ColorRect.new()          # fading gold thread
	line.custom_minimum_size.y = 3
	line.size_flags_vertical = SIZE_SHRINK_CENTER
	line.mouse_filter = MOUSE_FILTER_IGNORE
	line.material = Fx.mat("shader_type canvas_item; void fragment() { COLOR = vec4(0.91, 0.66, 0.28, UV.x * 0.8 * (1.0 - abs(UV.y - 0.5) * 1.2)); }")
	r.add_child(UI.grow(line))
	if note != "":
		r.add_child(UI.bright(note, 21, Color("d3b78e"), UI.BOLD))
	return r


## Inner tabs of a page: a dark strip, the open one on gold. names: [text, icon]
func tabs(page: String, names: Array, box: VBoxContainer) -> int:
	var on: int = sub.get(page, 0)
	box.add_child(segments(names, on, func(i: int) -> void:
		sub[page] = i
		go(page)))
	return on


static func segments(names: Array, on: int, pick: Callable) -> Control:
	var p: PanelContainer = UI.plate("panel_dim", 7)
	var r: HBoxContainer = UI.row(4)
	p.add_child(r)
	for i: int in names.size():
		var b: Button = UI.button(names[i][0], func() -> void: pick.call(i), "gold" if i == on else "dark", 20, names[i][1])
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.add_theme_constant_override("icon_max_width", 40)
		b.add_theme_constant_override("h_separation", 0)
		b.custom_minimum_size.y = 104
		if i != on:
			for st: String in ["normal", "hover"]:
				b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
			b.add_theme_color_override("font_color", UI.MUTED)
			for k: String in ["icon_normal_color", "icon_hover_color"]:
				b.add_theme_color_override(k, Color(0.72, 0.66, 0.60))
		r.add_child(UI.grow(b))
	return p
