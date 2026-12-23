class_name Main
extends Control
## The shell: background, top bar, page, bottom tabs, pop-ups. Each page is a script with build(main, box).

const TABS: Array = [["home", "خانه", "home"], ["team", "تیم", "team"], ["market", "بازار", "shop"], ["league", "لیگ", "league"], ["school", "مدرسه", "hall"]]
const COLORS: Array[Color] = [Color("a3261c"), Color("d29a2e"), Color("2f6f8f"), Color("4f7a35"), Color("6d3f8c"), Color("d8cbb2")]
const PLACE: Dictionary = {"home": "places/school", "team": "places/barracks", "market": "places/market", "league": "places/arena_1", "school": "places/school"}

var tab: String = "home"
var sub: Dictionary = {}             ## page id -> chosen inner tab
var _bg: TextureRect
var _bar: MarginContainer
var _scroll: ScrollContainer
var _page: VBoxContainer
var _nav: HBoxContainer
var _frame: VBoxContainer
var _pops: Array[Control] = []
var _toast: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	layout_direction = LAYOUT_DIRECTION_RTL
	var c: ColorRect = ColorRect.new()
	c.color = UI.BG
	add_child(UI.full(c))
	_bg = TextureRect.new()
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg.modulate = Color(1, 1, 1, 0.28)
	_bg.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(UI.full(_bg))
	_frame = UI.col(0)
	add_child(UI.full(_frame))
	if App.game or App.load_save():
		enter()
	else:
		Intro.build(self)


func enter() -> void:
	UI.clear(_frame)
	_bar = MarginContainer.new()
	_frame.add_child(_bar)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_frame.add_child(_scroll)
	_page = UI.col(14)
	UI.grow(_page)
	var m: Control = UI.margin(_page, 18, 14)
	UI.grow(m)
	_scroll.add_child(m)
	var np: PanelContainer = PanelContainer.new()
	var st: StyleBoxFlat = UI.box(Color("150d09"), 0, UI.LINE, 8)
	st.border_width_bottom = 0
	st.border_width_left = 0
	st.border_width_right = 0
	np.add_theme_stylebox_override("panel", st)
	_nav = UI.row(4)
	np.add_child(_nav)
	_frame.add_child(np)
	go(tab)


func go(id: String) -> void:
	tab = id
	_scroll.scroll_vertical = 0
	refresh()
	_page.modulate.a = 0.0
	create_tween().tween_property(_page, "modulate:a", 1.0, 0.16)


func refresh() -> void:
	var g: Game = App.game
	UI.clear(_page)
	_top()
	UI.clear(_nav)
	for t: Array in TABS:
		_nav.add_child(_tab_button(t))
	var bg: String = "res://assets/art/%s.webp" % PLACE[tab]
	_bg.texture = load(bg) if ResourceLoader.exists(bg) else null
	match tab:
		"home": HomePage.build(self, _page)
		"team": TeamPage.build(self, _page)
		"market": MarketPage.build(self, _page)
		"league": LeaguePage.build(self, _page)
		"school": SchoolPage.build(self, _page)
	if g:
		App.save()


func _tab_button(t: Array) -> Control:
	var on: bool = t[0] == tab
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.box(UI.PANEL_2 if on else Color.TRANSPARENT, 14, Color.TRANSPARENT, 8))
	p.custom_minimum_size.y = 92
	var c: VBoxContainer = UI.col(2)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	var ic: TextureRect = UI.icon(t[2], 38)
	ic.size_flags_horizontal = SIZE_SHRINK_CENTER
	ic.modulate = Color.WHITE if on else Color(0.72, 0.66, 0.6)
	c.add_child(ic)
	var l: Label = UI.label(t[1], 20, UI.GOLD if on else UI.MUTED, UI.BOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(l)
	p.add_child(c)
	UI.grow(p)
	return UI.tap(p, func() -> void: go(t[0]))


func _top() -> void:
	UI.clear(_bar)
	var s: Dictionary = App.game.s
	var p: PanelContainer = PanelContainer.new()
	var st: StyleBoxFlat = UI.box(Color("150d09e6"), 0, UI.LINE, 14)
	st.border_width_top = 0
	st.border_width_left = 0
	st.border_width_right = 0
	st.content_margin_top = 18
	p.add_theme_stylebox_override("panel", st)
	var r: HBoxContainer = UI.row(12)
	r.add_child(crest(int(s["emblem"]), int(s["color"]), 60))
	var c: VBoxContainer = UI.col(0)
	UI.grow(c)
	var n: Label = UI.label(s["school"], 28, UI.SAND, UI.TITLE)
	n.clip_text = true
	c.add_child(n)
	c.add_child(UI.label("%s، روز %d از ۱۳" % [DB.c()["leagues"][int(s["league"]) - 1]["name"], int(s["sday"])], 19, UI.MUTED))
	r.add_child(c)
	for k: Array in [["coins", "coin"], ["gems", "gem"]]:
		var b: PanelContainer = PanelContainer.new()
		b.add_theme_stylebox_override("panel", UI.box(UI.PANEL, 12, Color.TRANSPARENT, 9))
		b.size_flags_vertical = SIZE_SHRINK_CENTER
		b.add_child(UI.money(int(s[k[0]]), k[1], 23))
		r.add_child(b)
	p.add_child(r)
	UI.grow(p)
	_bar.add_child(p)


static func crest(emblem: int, color: int, size: int) -> Control:
	var p: PanelContainer = PanelContainer.new()
	p.custom_minimum_size = Vector2(size, size)
	p.size_flags_vertical = SIZE_SHRINK_CENTER
	p.mouse_filter = MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UI.box(COLORS[color], size / 5, COLORS[color].lightened(0.3), size / 9))
	var t: TextureRect = TextureRect.new()
	t.texture = load("res://assets/art/brand/emblem_%d.svg" % emblem)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.modulate = Color("2a1607") if color in [1, 5] else UI.SAND
	t.mouse_filter = MOUSE_FILTER_IGNORE
	p.add_child(t)
	return p


# ------------------------------------------------------------------ pop-ups

## Opens a sheet and returns the box to fill. `closed` runs when the player leaves it.
func pop(title: String, closed: Callable = Callable(), can_close: bool = true) -> VBoxContainer:
	var o: Control = Control.new()
	add_child(UI.full(o))
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.01, 0.72)
	o.add_child(UI.full(dim))
	var p: PanelContainer = UI.panel(UI.PANEL, 20)
	o.add_child(p)
	p.anchor_left = 0.0
	p.anchor_right = 1.0
	p.anchor_top = 0.5
	p.anchor_bottom = 0.5
	p.offset_left = 18
	p.offset_right = -18
	p.grow_vertical = GROW_DIRECTION_BOTH
	var c: VBoxContainer = UI.col(14)
	p.add_child(c)
	var h: HBoxContainer = UI.row(10)
	var tl: Label = UI.wrap(title, 36, UI.GOLD, UI.TITLE)
	h.add_child(tl)
	o.set_meta("closed", closed)
	if can_close:
		var x: Button = UI.button("بستن", close, "dark", 21)
		x.custom_minimum_size = Vector2(100, 58)
		h.add_child(x)
	c.add_child(h)
	var sc: ScrollContainer = ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	c.add_child(sc)
	var box: VBoxContainer = UI.col(12)
	UI.grow(box)
	sc.add_child(box)
	var fit: Callable = func() -> void: sc.custom_minimum_size.y = minf(box.get_combined_minimum_size().y, size.y - 230.0)
	box.minimum_size_changed.connect(fit)
	fit.call_deferred()
	_pops.append(o)
	o.modulate.a = 0.0
	create_tween().tween_property(o, "modulate:a", 1.0, 0.14)
	return box


func close() -> void:
	if _pops.is_empty():
		return
	var o: Control = _pops.pop_back()
	var f: Callable = o.get_meta("closed")
	o.queue_free()
	if f.is_valid():
		f.call()


func close_all() -> void:
	for o: Control in _pops:
		o.queue_free()
	_pops.clear()


func ask(title: String, text: String, yes: String, call: Callable, kind: String = "gold") -> void:
	var b: VBoxContainer = pop(title)
	b.add_child(UI.wrap(text, 24))
	b.add_child(UI.button(yes, func() -> void:
		close()
		call.call(), kind))


func toast(t: String, bad: bool = false) -> void:
	if is_instance_valid(_toast):
		_toast.queue_free()
	App.sfx("error" if bad else "reward", -10.0)
	_toast = UI.panel(Color("4a1a14") if bad else Color("33401f"), 18, UI.RED if bad else UI.GREEN)
	_toast.mouse_filter = MOUSE_FILTER_IGNORE
	var l: Label = UI.wrap(t, 24, UI.SAND, UI.BOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_child(l)
	add_child(_toast)
	_toast.set_anchors_and_offsets_preset(PRESET_TOP_WIDE, PRESET_MODE_MINSIZE, 24)
	_toast.offset_top = 120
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
		if not _pops.is_empty():
			close()
		elif App.game and tab != "home":
			go("home")


static func title(t: String, note: String = "") -> Control:
	var r: HBoxContainer = UI.row(10)
	r.add_child(UI.grow(UI.label(t, 32, UI.GOLD, UI.TITLE)))
	if note != "":
		r.add_child(UI.label(note, 21, UI.MUTED))
	return r


## Inner tabs of a page.
func tabs(page: String, names: Array, box: VBoxContainer) -> int:
	var on: int = sub.get(page, 0)
	var r: HBoxContainer = UI.row(8)
	for i: int in names.size():
		var b: Button = UI.button(names[i], func() -> void:
			sub[page] = i
			go(page), "gold" if i == on else "dark", 23)
		b.custom_minimum_size.y = 62
		r.add_child(UI.grow(b))
	box.add_child(r)
	return on
