class_name BattleScreen
extends Control
## The live fight: 3D arena on top of which sit hp cards, commentary, orders and the crowd meter.

signal closed(result: Dictionary)

var b: Battle
var me: int = 0
var watch: bool = false              ## someone else's fight: cheer only
var arena: Arena
var _bars: Dictionary = {}            ## unit index -> bar / card
var _cards: Dictionary = {}
var _foes: HBoxContainer
var _talk: Label
var _clock: Label
var _cheer: Array[ProgressBar] = []
var _sheet: Control
var _dock: HBoxContainer
var _cheer_cd: float = 0.0
var _apple: Button
var _aiming: bool = false
var _stranger: int = -1              ## tick at which somebody else in the stands throws an apple


static func open(battle: Battle, my_side: int, league: int, watching: bool = false) -> BattleScreen:
	var s: BattleScreen = BattleScreen.new()
	s.b = battle
	s.me = my_side
	s.watch = watching
	s.set_meta("league", league)
	return s


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var holder: SubViewportContainer = SubViewportContainer.new()
	holder.stretch = true
	add_child(UI.full(holder))
	var vp: SubViewport = SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_2X
	holder.add_child(vp)
	arena = Arena.new()
	vp.add_child(arena)
	arena.setup(b, me, int(get_meta("league")))
	arena.hp_changed.connect(_hp)
	arena.logged.connect(_say)
	arena.round_ended.connect(_orders)
	arena.fight_over.connect(func() -> void: closed.emit(b.result()))
	if randf() < 0.2:
		_stranger = randi_range(80, 400)
	_top()
	_bottom()
	_intro()


func _shade(top: bool, h: float) -> void:
	var t: TextureRect = TextureRect.new()
	var g: GradientTexture2D = GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.colors = PackedColorArray([Color(0.07, 0.04, 0.03, 0.92), Color(0.07, 0.04, 0.03, 0.0)])
	g.fill_from = Vector2(0, 0 if top else 1)
	g.fill_to = Vector2(0, 1 if top else 0)
	t.texture = g
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(t)
	t.set_anchors_and_offsets_preset(PRESET_TOP_WIDE if top else PRESET_BOTTOM_WIDE)
	if top:
		t.offset_bottom = h
	else:
		t.offset_top = -h


func _team_row(side: int) -> HBoxContainer:
	var r: HBoxContainer = UI.row(8)
	_fill(r, side)
	return r


## Cards for the units that have none yet. With four or five people the picture goes above the name.
func _fill(r: HBoxContainer, side: int) -> void:
	var l: Array = b.units.filter(func(u: Battle.Unit) -> bool: return u.side == side and u.out == "" and not _cards.has(u.i))
	var many: bool = l.size() > 3
	for u: Battle.Unit in l:
		var mine: bool = side == me
		var p: PanelContainer = UI.panel(Color(0.11, 0.07, 0.05, 0.86), 8, UI.GOLD.darkened(0.35) if mine else UI.RED.darkened(0.2))
		UI.grow(p)
		var h: BoxContainer = UI.col(4) if many else UI.row(8)
		var pic: Control = UI.portrait(u.g, 58 if many else 64)
		pic.size_flags_horizontal = SIZE_SHRINK_CENTER if many else SIZE_FILL
		h.add_child(pic)
		var c: VBoxContainer = UI.col(4)
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		UI.grow(c)
		var n: Label = UI.label(u.g["name"], 18 if many else 21, UI.SAND, UI.BOLD)
		n.clip_text = true
		if many:
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(n)
		var hb: ProgressBar = UI.bar(1.0, UI.GREEN if mine else Color("d1492e"), 14)
		c.add_child(hb)
		h.add_child(c)
		p.add_child(h)
		var i: int = u.i
		r.add_child(UI.tap(p, func() -> void: _throw_to(i)))
		_bars[i] = hb
		_cards[i] = p


func _top() -> void:
	_shade(true, 250)
	var c: VBoxContainer = UI.col(10)
	var h: HBoxContainer = UI.row(10)
	var foe: Label = UI.label(b.teams[1 - me]["name"], 30, UI.SAND, UI.TITLE)
	UI.grow(foe)
	h.add_child(foe)
	_clock = UI.label("", 24, UI.GOLD, UI.BOLD)
	h.add_child(_clock)
	c.add_child(h)
	var first: HBoxContainer = _team_row(0)
	var second: HBoxContainer = _team_row(1)
	set_meta("mine", first if me == 0 else second)
	_foes = second if me == 0 else first
	c.add_child(_foes)
	var m: MarginContainer = UI.margin(c, 16, 20)
	add_child(m)
	m.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)


func _bottom() -> void:
	_shade(false, 470)
	var c: VBoxContainer = UI.col(12)
	_talk = UI.wrap("", 25, UI.SAND, UI.BOLD)
	_talk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_talk.custom_minimum_size.y = 76
	_talk.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	c.add_child(_talk)
	var cr: HBoxContainer = UI.row(10)
	cr.add_child(UI.label("شور مردم", 20, UI.MUTED))
	for s: int in [me, 1 - me]:
		var p: ProgressBar = UI.bar(0.1, UI.GOLD if s == me else UI.RED, 12)
		p.fill_mode = ProgressBar.FILL_END_TO_BEGIN if s == me else ProgressBar.FILL_BEGIN_TO_END
		UI.grow(p)
		cr.add_child(p)
		_cheer.append(p)
	c.add_child(cr)
	c.add_child(get_meta("mine"))
	_dock = UI.row(12)
	var sp: Button = UI.button("سرعت ×1", func() -> void: pass, "dark", 24)
	sp.pressed.connect(func() -> void:
		arena.speed = 2.0 if arena.speed < 2.0 else 1.0
		sp.text = Fa.digits("سرعت ×%d" % int(arena.speed)))
	var ch: Button = UI.button("تشویق!", _cheer_now, "gold", 28, "shout")
	ch.set_meta("cheer", true)
	_dock.add_child(UI.grow(sp))
	_dock.add_child(UI.grow(ch))
	if watch:
		_apple = UI.button("", _aim_apple, "red", 22, "gem")
		_dock.add_child(UI.grow(_apple))
		_label_apple()
	_dock.add_child(UI.grow(UI.button("برو آخرش", arena.skip, "dark", 24)))
	c.add_child(_dock)
	var m: MarginContainer = UI.margin(c, 16, 24)
	add_child(m)
	m.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	m.grow_vertical = GROW_DIRECTION_BEGIN


func _cheer_now() -> void:
	if _cheer_cd > 0.0 or b.winner >= 0:
		return
	_cheer_cd = 1.2
	b.add_cheer(me, 5.0)
	arena._joy = maxf(arena._joy, 0.8)


# ------------------------------------------------------------------ apples

func _label_apple() -> void:
	var c: int = b.apple_price()
	_apple.text = "سیب تمام" if c < 0 else Fa.digits("سیب: %d" % c)
	_apple.disabled = c < 0


func _aim_apple() -> void:
	_aiming = not _aiming
	for i: int in _cards:
		_cards[i].self_modulate = Color(1.7, 1.4, 0.8) if _aiming and not arena.actors[i].out else Color.WHITE
	_say("روی کارت کسی بزن که سیب برایش می‌رود." if _aiming else "")


func _throw_to(i: int) -> void:
	if not _aiming:
		return
	_aim_apple()
	var cost: int = b.apple_price()
	if int(App.game.s["gems"]) < cost:
		_say("الماس کافی نداری.")
		App.sfx("error", -8.0)
		return
	var no: String = b.throw_apple(i)
	if no != "":
		_say(no)
		App.sfx("error", -8.0)
		return
	App.game.pay_gems(cost)
	App.save()
	App.sfx("card_place", -5.0, 0.7)
	_say("سیب به طرف %s پرت شد!" % b.units[i].g["name"])
	_label_apple()


func _process(delta: float) -> void:
	_cheer_cd -= delta
	if _stranger > 0 and b.tick >= _stranger and not b.round_over and b.winner < 0:
		_stranger = -1
		var l: Array[Battle.Unit] = b.alive(randi() % 2)
		if not l.is_empty() and b.throw_apple(l.pick_random().i) == "":
			_say("یکی از تماشاگران سیبی پرت کرد!")
			if _apple:
				_label_apple()
	var left: int = maxi(0, b._until - b.tick) / 10
	_clock.text = Fa.digits(("دسته‌ی %d   %d ثانیه" % [b.wave, left]) if b.last_round > Battle.ROUNDS else ("راند %d   %d ثانیه" % [b.round_no, left]))
	for i: int in 2:
		var s: int = me if i == 0 else 1 - me
		_cheer[i].value = lerpf(_cheer[i].value, b.cheer[s] / 100.0, 0.1)


func _hp() -> void:
	for i: int in _bars:
		if absf(_bars[i].value - arena.hp[i]) > 0.001:
			create_tween().tween_property(_bars[i], "value", arena.hp[i], 0.25)
		if arena.actors[i].out:
			_cards[i].modulate = Color(0.55, 0.5, 0.48, 0.8)


func _say(t: String) -> void:
	_talk.text = Fa.digits(t)
	_talk.modulate.a = 0.0
	create_tween().tween_property(_talk, "modulate:a", 1.0, 0.15)


func _intro() -> void:
	var l: Label = UI.label("%s\nدر برابر\n%s" % [b.teams[me]["name"], b.teams[1 - me]["name"]], 58, UI.GOLD, UI.TITLE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 16)
	l.add_theme_color_override("font_outline_color", UI.BG)
	add_child(UI.full(l))
	App.sfx("match_found", -4.0)
	var tw: Tween = create_tween()
	tw.tween_interval(1.5)
	tw.tween_property(l, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func() -> void:
		l.queue_free()
		arena.begin())


# ------------------------------------------------------------------ orders between rounds

func _orders() -> void:
	b._ev = []
	b.auto_orders(1 - me)
	if watch:
		await get_tree().create_timer(1.2 / arena.speed).timeout
		_next()
		return
	var won: bool = b.wave_won()
	_sheet = Control.new()
	add_child(UI.full(_sheet))
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	_sheet.add_child(UI.full(dim))
	var p: PanelContainer = UI.panel(UI.PANEL, 22)
	var c: VBoxContainer = UI.col(12)
	c.add_child(UI.label("دسته‌ی %d از پا افتاد!" % b.wave if won else "پایان راند %d" % b.round_no, 40, UI.GOLD, UI.TITLE))
	if won:
		var names: Dictionary = {}
		for x: Dictionary in b.waves[0]:
			var k: String = x["name"] if x.has("beast") else "گلادیاتور"
			names[k] = int(names.get(k, 0)) + 1
		var tx: PackedStringArray = []
		for k: String in names:
			tx.append("%d %s" % [names[k], k])
		c.add_child(UI.wrap("پشت دروازه: %s. اگر همین‌جا تمامش کنی، جایزه‌ی %d از %d دسته را می‌گیری." % ["، ".join(tx), b.cleared, b.cleared + b.waves.size()], 24, UI.SAND, UI.BOLD))
	c.add_child(UI.wrap("یک دستور بده. از هر دستور در کل مبارزه فقط یک بار می‌شود استفاده کرد.", 22, UI.MUTED))
	if not b.used_orders[me].has("shout"):
		c.add_child(UI.label("فریاد بزن: نفس کامل و کمی جان", 24, UI.SAND, UI.BOLD))
		c.add_child(_who(me, "shout"))
	if not won and not b.used_orders[me].has("focus"):
		c.add_child(UI.label("همه به یک نفر حمله کنند", 24, UI.SAND, UI.BOLD))
		c.add_child(_who(1 - me, "focus"))
	var r: HBoxContainer = UI.row(12)
	r.add_child(UI.grow(UI.button("دروازه را باز کنید!" if won else "ادامه بدهند", _next, "gold")))
	r.add_child(UI.grow(UI.button("بس است؛ برگردید" if won else "تسلیم؛ جانشان مهم‌تر است", func() -> void:
		b.order(me, "yield")
		_next(), "red", 21)))
	c.add_child(r)
	p.add_child(c)
	_sheet.add_child(p)
	p.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE, PRESET_MODE_MINSIZE, 16)
	p.grow_vertical = GROW_DIRECTION_BEGIN
	p.minimum_size_changed.connect(func() -> void: p.set_deferred("offset_top", p.offset_bottom - p.get_combined_minimum_size().y))


func _who(side: int, kind: String) -> Control:
	var r: HFlowContainer = UI.flow(8)
	for u: Battle.Unit in b.alive(side):
		var i: int = u.i
		r.add_child(UI.grow(UI.button(u.g["name"], func() -> void:
			if b.order(me, kind, i):
				if kind == "shout":
					arena.hp[i] = b.units[i].hp / b.units[i].max_hp
					_hp()
				_say("دستورت به میدان رسید.")
			_next(), "dark", 22)))
	return r


func _next() -> void:
	if _sheet:
		_sheet.queue_free()
		_sheet = null
	arena._show(b._ev)
	if b.winner < 0:
		var fresh: bool = b.wave_won()
		b.next_round()
		if fresh:
			UI.clear(_foes)
			for u: Battle.Unit in b.units:
				if u.side == 1 - me and u.out != "":
					_bars.erase(u.i)
					_cards.erase(u.i)
			_fill(_foes, 1 - me)
			arena.bring_wave()
			_say(["دروازه باز شد!", "زمین می‌لرزد... دارند می‌آیند!"].pick_random())
	arena.paused = false
