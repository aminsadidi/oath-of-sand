class_name BattleScreen
extends Control
## The live fight: 3D arena on top of which sit hp cards, commentary, orders and the crowd meter.

signal closed(result: Dictionary)

const THINK: int = 20                ## seconds to give an order in a live fight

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
var _apple: Knob
var _water: Knob
var _thirst: int = 0                 ## cheers since the last skin of water
var _aiming: bool = false
var _armed: bool = false             ## the showpiece is wanted; it comes as soon as somebody stands right
var _show: Knob                     ## the showpiece, once a fight
var _stranger: int = -1              ## tick at which somebody else in the stands throws an apple


static func open(battle: Battle, my_side: int, league: int, watching: bool = false, place: Dictionary = {}) -> BattleScreen:
	var s: BattleScreen = BattleScreen.new()
	s.b = battle
	s.me = my_side
	s.watch = watching
	s.set_meta("league", league)
	s.set_meta("place", place)
	return s


func _ready() -> void:
	add_to_group("fight")
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var holder: SubViewportContainer = SubViewportContainer.new()
	holder.stretch = true
	add_child(UI.full(holder))
	var vp: SubViewport = SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_2X
	holder.add_child(vp)
	Fx.ease_load(vp)
	arena = Arena.new()
	vp.add_child(arena)
	arena.tones = [LeaguePage.tone(b.teams[0]), LeaguePage.tone(b.teams[1])]
	if arena.tones[0].is_equal_approx(arena.tones[1]):
		arena.tones[1 - me] = Main.COLORS[(Main.COLORS.find(arena.tones[1 - me]) + 2) % Main.COLORS.size()]
	App.music("beasts" if b.units.any(func(u: Battle.Unit) -> bool: return u.g.has("beast")) else "grand" if int(get_meta("league")) <= 4 else "battle")
	arena.setup(b, me, Venue.look(int(get_meta("place")["level"])) if get_meta("place").has("level") else int(get_meta("league")))
	arena.hp_changed.connect(_hp)
	arena.logged.connect(_say)
	arena.round_ended.connect(_orders)
	arena.fight_over.connect(func() -> void: closed.emit(b.result()))
	if randf() < 0.2:
		_stranger = randi_range(80, 400)
	_top()
	_bottom()
	_intro()


func _exit_tree() -> void:
	App.crowd(0.0)
	App.music("home")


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
		var p: PanelContainer = UI.plate("panel_gold" if mine else "panel_red", 8)
		UI.grow(p)
		var h: BoxContainer = UI.col(4) if many else UI.row(8)
		var pic: Control = UI.portrait(u.g, 58 if many else 64)
		pic.size_flags_horizontal = SIZE_SHRINK_CENTER if many else SIZE_FILL
		h.add_child(pic)
		var c: VBoxContainer = UI.col(4)
		c.alignment = BoxContainer.ALIGNMENT_CENTER
		UI.grow(c)
		var n: Label = UI.bright(u.g["name"], 18 if many else 21)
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
	var foe: Label = UI.bright(b.teams[1 - me]["name"], 32, Color("ffb49a"), UI.TITLE)
	UI.grow(foe)
	h.add_child(foe)
	_clock = UI.bright("", 25, UI.GOLD)
	h.add_child(_clock)
	c.add_child(h)
	var first: HBoxContainer = _team_row(0)
	var second: HBoxContainer = _team_row(1)
	set_meta("mine", first if me == 0 else second)
	_foes = second if me == 0 else first
	c.add_child(_foes)
	var m: MarginContainer = UI.margin(c, 16, 20)
	add_child(m)
	m.add_theme_constant_override("margin_top", 20 + int(UI.notch()))
	m.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)


func _bottom() -> void:
	_shade(false, 470)
	var c: VBoxContainer = UI.col(12)
	_talk = UI.wrap("", 26, UI.SAND, UI.BOLD)
	_talk.add_theme_color_override("font_outline_color", Color("1a0d06"))
	_talk.add_theme_constant_override("outline_size", 8)
	_talk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_talk.custom_minimum_size.y = 76
	_talk.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	c.add_child(_talk)
	var cr: HBoxContainer = UI.row(10)
	cr.add_child(UI.icon("shout", 40))
	cr.add_child(UI.bright("شور مردم", 20, Color("d3b78e")))
	for s: int in [me, 1 - me]:
		var p: ProgressBar = UI.bar(0.1, UI.GOLD if s == me else UI.RED, 16)
		p.fill_mode = ProgressBar.FILL_END_TO_BEGIN if s == me else ProgressBar.FILL_BEGIN_TO_END
		UI.grow(p)
		cr.add_child(p)
		_cheer.append(p)
	c.add_child(cr)
	c.add_child(get_meta("mine"))
	_dock = UI.row(0)
	var ch: Knob = Knob.make("shout", "تشویق!", _cheer_now, "gold", 116)
	ch.set_meta("cheer", true)
	var cm: Knob = Knob.make("eye", "دوربین", func() -> void: pass)
	cm.pressed.connect(func() -> void:
		arena.far = not arena.far
		cm.say = "دور" if arena.far else "نزدیک")
	var live: bool = get_meta("place").get("timed", false)      # a live fight runs at the pace of the world
	var row: Array = [cm]
	if not live or watch:
		var sp: Knob = Knob.make("", "سرعت", func() -> void: pass)
		sp.big = "×1"
		sp.pressed.connect(func() -> void:
			arena.speed = 2.0 if arena.speed < 2.0 else 1.0
			sp.big = "×%d" % int(arena.speed))
		row.push_front(sp)
	if watch:
		_water = Knob.make("water", "آب", _pour, "blue")
		_label_water()
		row = [row[0], _water]
		cm.free()
	row.append(ch)
	if not watch and not b.units.any(func(u: Battle.Unit) -> bool: return u.side == me and u.g.has("beast")):
		_show = Knob.make("star", "نمایش", func() -> void: _armed = true, "red")
		_show.disabled = true
		row.append(_show)
	if watch:
		_apple = Knob.make("gem", "", _aim_apple, "red")
		_label_apple()
		row.append(_apple)
	row.append(Knob.make("clock", "بسپار به تیم" if live else "برو آخرش", arena.skip))
	for k: Control in row:
		_dock.add_child(UI.grow(k))
		k.size_flags_vertical = SIZE_SHRINK_END
	c.add_child(_dock)
	var m: MarginContainer = UI.margin(c, 16, 24)
	add_child(m)
	m.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	m.grow_vertical = GROW_DIRECTION_BEGIN


func _cheer_now() -> void:
	if _cheer_cd > 0.0 or b.winner >= 0:
		return
	_cheer_cd = 1.2
	if not watch:
		Fate.mark(App.game, "cheer")
	App.sfx("cheer", -9.0, randf_range(0.95, 1.1))
	b.add_cheer(me, 5.0)
	arena._joy = maxf(arena._joy, 0.8)
	if _water:
		_thirst += 1
		_label_water()


# ------------------------------------------------------------------ water: ten cheers fill a skin for our side

const SKIN: int = 10


func _label_water() -> void:
	_water.disabled = b.waters >= 2 or _thirst < SKIN
	_water.say = "تمام" if b.waters >= 2 else "آب!" if _thirst >= SKIN else Fa.digits("%d/%d" % [_thirst, SKIN])


func _pour() -> void:
	if not b.give_water(me):
		return
	_thirst = 0
	App.sfx("card_place", -6.0, 0.8)
	_label_water()


# ------------------------------------------------------------------ showpiece: one tap in the right moment

func _showpiece() -> void:
	var i: int = b.show_ready(me)
	if i < 0 or arena.paused:
		return
	_armed = false
	arena.paused = true
	var u: Battle.Unit = b.units[i]
	var t: Timing = Timing.new()
	t.face = u.g
	t.title = Battle.SHOW[u.g["cls"]]
	t.swift = 0.95 - 0.045 * (Game.LAST - int(get_meta("league")))
	add_child(UI.full(t))
	t.done.connect(func(q: int) -> void:
		b.showpiece(i, q)
		arena.paused = false
		if q == 2:
			Fate.mark(App.game, "shows"))


# ------------------------------------------------------------------ apples

func _label_apple() -> void:
	var c: int = b.apple_price()
	_apple.say = "سیب تمام" if c < 0 else Fa.digits("سیب: %d" % c)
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
	if _show:
		if _armed:
			_showpiece()
		var can: bool = not _armed and not b.showed[me] and b.cheer[me] >= Battle.SHOW_CHEER and b.winner < 0 and not arena.paused
		if can and _show.disabled:
			App.sfx("select", -8.0, 1.2)
			if int(App.game.s.get("stat", {}).get("shows", 0)) < 2:
				_say("مردم سرپا ایستاده‌اند! حالا دکمه‌ی «نمایش» را بزن.")
		_show.disabled = not can
		if b.showed[me]:
			_show.say = "تمام شد"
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


## The two sides slide in from the edges, crossed by the sword, before the first blow.
func _intro() -> void:
	var o: Control = Control.new()
	o.layout_direction = LAYOUT_DIRECTION_LTR
	o.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(UI.full(o))
	var w: float = size.x if size.x > 0.0 else 720.0
	var mid: float = (size.y if size.y > 0.0 else 1280.0) * 0.5
	var tw: Tween = create_tween().set_parallel()
	if get_meta("place").has("name"):
		tw.tween_property(_whose_sand(o, w, mid), "modulate:a", 1.0, 0.4)
	for k: int in 2:
		var p: PanelContainer = _board(me if k == 0 else 1 - me, k == 0)
		o.add_child(p)
		p.size.x = w - 30.0
		p.position = Vector2(w if k == 0 else -w, mid + 8.0)
		var place: Callable = func() -> void:
			if k == 1:                          # the rival's board grows upward from the middle
				p.position.y = mid - 8.0 - p.size.y
			elif get_meta("place").has("name"):
				o.get_child(0).position.y = minf(mid + p.size.y + 20.0, mid * 2.0 - 120.0)
		p.resized.connect(place)
		place.call()
		tw.tween_property(p, "position:x", 15.0, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var v: Control = Main.medal("sword", 128, Callable())
	v.mouse_filter = MOUSE_FILTER_IGNORE
	o.add_child(v)
	v.position = Vector2(w / 2.0 - 64.0, mid - 64.0)
	v.pivot_offset = Vector2(64, 64)
	v.scale = Vector2.ZERO
	tw.tween_property(v, "scale", Vector2.ONE, 0.35).set_delay(0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	App.sfx("match_found", -4.0)
	var out: Tween = create_tween()
	out.tween_interval(2.2)
	out.tween_property(o, "modulate:a", 0.0, 0.25)
	out.tween_callback(func() -> void:
		o.queue_free()
		arena.begin())


## The name of the place, faint at first. Returns the plate.
func _whose_sand(o: Control, w: float, mid: float) -> Control:
	var place: Dictionary = get_meta("place")
	var p: PanelContainer = UI.plate("panel_dim", 14)
	var c: VBoxContainer = UI.col(-2)
	for q: Array in [[place["name"], 30, Color("ffe3a0"), UI.TITLE], [place.get("note", ""), 20, UI.SAND, UI.BOLD]]:
		if q[0] != "":
			var l: Label = UI.bright(q[0], q[1], q[2], q[3])
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(l)
	p.add_child(c)
	o.add_child(p)
	p.size.x = w - 150.0
	p.position = Vector2(75.0, mid + 470.0)
	p.modulate.a = 0.0
	return p


## One school before the fight: name, faces, a word of the rival, the tactic.
func _board(side: int, mine: bool) -> PanelContainer:
	var p: PanelContainer = UI.plate("panel_gold" if mine else "panel_red", 22)
	var c: VBoxContainer = UI.col(10)
	var gap: Control = Control.new()          # room for the sword in the middle
	gap.custom_minimum_size.y = 34
	if mine:
		c.add_child(gap)
	var id: int = int(b.teams[side]["id"])
	var hr: HBoxContainer = UI.row(14)
	hr.alignment = BoxContainer.ALIGNMENT_CENTER
	hr.layout_direction = LAYOUT_DIRECTION_RTL
	if App.game and (id == Game.ME or not Bots.find(App.game, id).is_empty()):
		hr.add_child(Crest.make(Crest.mine() if id == Game.ME else Crest.of(b.teams[side]["name"]), 96))
	hr.add_child(Fx.title(b.teams[side]["name"], 50))
	c.add_child(hr)
	var f: HBoxContainer = UI.row(8)
	f.alignment = BoxContainer.ALIGNMENT_CENTER
	var l: Array = b.units.filter(func(u: Battle.Unit) -> bool: return u.side == side)
	for u: Battle.Unit in l:
		f.add_child(UI.portrait(u.g, 150 if l.size() < 4 else 112, UI.GOLD if mine else UI.RED.lightened(0.3)))
	c.add_child(f)
	if not mine and not watch and App.game and int(b.teams[side]["id"]) == int(Fate.rival(App.game).get("team", -9)):
		var ta: Label = UI.bright(
			"%s: «%s»" % [Fate.rival(App.game)["owner"], ["امروز تمامش می‌کنم.", "نگاه کن و یاد بگیر.", "کاش سپر بزرگ‌تری می‌خریدی."].pick_random()],
			24,
			Color("ffb49a")
		)
		ta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var rv: Control = UI.portrait({"face": "@rival", "name": ""}, 96, UI.RED.lightened(0.3))
		var rr: HBoxContainer = UI.row(12)
		rr.alignment = BoxContainer.ALIGNMENT_CENTER
		rr.add_child(rv)
		rr.add_child(ta)
		c.add_child(rr)
	if b.tac[side] != "":                    # the secret is out
		var tr: HBoxContainer = UI.row(10)
		tr.alignment = BoxContainer.ALIGNMENT_CENTER
		tr.layout_direction = LAYOUT_DIRECTION_RTL
		tr.add_child(UI.icon(Tactic.icon(b.tac[side]), 64))
		var v2: int = Tactic.versus(b.tac[side], b.tac[1 - side])
		tr.add_child(UI.bright(Tactic.name(b.tac[side]) + ("، دست بالا" if v2 > 0 else ""), 29, Color("b9ea86") if v2 > 0 else UI.SAND, UI.TITLE))
		c.add_child(tr)
	if not mine:
		c.add_child(gap)
	p.add_child(c)
	return p


# ------------------------------------------------------------------ orders between rounds

func _orders() -> void:
	b._ev = []
	b.auto_orders(1 - me)
	if watch:
		await get_tree().create_timer(1.2 / arena.speed).timeout
		_go_on()
		return
	var won: bool = b.wave_won()
	_sheet = Control.new()
	add_child(UI.full(_sheet))
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	_sheet.add_child(UI.full(dim))
	var p: PanelContainer = UI.plate("sheet", 28)
	var c: VBoxContainer = UI.col(12)
	c.add_child(UI.bright("دسته‌ی %d از پا افتاد!" % b.wave if won else "پایان راند %d" % b.round_no, 40, UI.GOLD, UI.TITLE))
	if won:
		c.add_child(_behind_the_gate())
	c.add_child(UI.wrap("یک دستور بده. از هر دستور در کل مبارزه فقط یک بار می‌شود استفاده کرد.", 22, UI.MUTED))
	if not b.used_orders[me].has("shout"):
		c.add_child(UI.label("فریاد بزن: نفس کامل و کمی جان", 24, UI.SAND, UI.BOLD))
		c.add_child(_who(me, "shout"))
	if not won and not b.used_orders[me].has("focus"):
		c.add_child(UI.label("همه به یک نفر حمله کنند", 24, UI.SAND, UI.BOLD))
		c.add_child(_who(1 - me, "focus"))
	if not won and b.tac[me] != "" and b.tac[1 - me] != "" and not b.used_orders[me].has("tactic"):
		c.add_child(UI.label("نقشه را عوض کن؛ آن‌ها «%s» هستند" % Tactic.name(b.tac[1 - me]), 24, UI.SAND, UI.BOLD))
		c.add_child(_other_plans())
	var r: HBoxContainer = UI.row(12)
	var on: Button = UI.button("دروازه را باز کنید!" if won else "ادامه بدهند", _next, "gold")
	r.add_child(UI.grow(on))
	if get_meta("place").get("timed", false):
		_hurry(on)
	r.add_child(UI.grow(UI.button("بس است؛ برگردید" if won else "تسلیم؛ جانشان مهم‌تر است", func() -> void:
		b.order(me, "yield")
		_next(), "red", 21)))
	c.add_child(r)
	p.add_child(c)
	_sheet.add_child(p)
	p.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE, PRESET_MODE_MINSIZE, 16)
	p.grow_vertical = GROW_DIRECTION_BEGIN
	p.minimum_size_changed.connect(func() -> void: p.set_deferred("offset_top", p.offset_bottom - p.get_combined_minimum_size().y))


## Who comes next, and what is won by stopping here.
func _behind_the_gate() -> Label:
	var names: Dictionary = {}
	for x: Dictionary in b.waves[0]:
		var k: String = x["name"] if x.has("beast") else "گلادیاتور"
		names[k] = int(names.get(k, 0)) + 1
	var tx: PackedStringArray = []
	for k: String in names:
		tx.append("%d %s" % [names[k], k])
	return UI.wrap("پشت دروازه: %s. اگر همین‌جا تمامش کنی، جایزه‌ی %d از %d دسته را می‌گیری." % ["، ".join(tx), b.cleared, b.cleared + b.waves.size()], 24, UI.SAND, UI.BOLD)


## The ring of tactics as a row; one touch changes the plan of the fight.
func _other_plans() -> HBoxContainer:
	var tr: HBoxContainer = UI.row(8)
	for i: int in Tactic.RING.size():
		var id: String = Tactic.RING[i]
		var vs: int = Tactic.versus(id, b.tac[1 - me])
		var tp: PanelContainer = UI.plate("panel_gold" if vs > 0 else "panel_red" if vs < 0 else "panel", 6)
		var tv: VBoxContainer = UI.col(0)
		var ti: TextureRect = UI.icon(Tactic.icon(id), 64)
		ti.size_flags_horizontal = SIZE_SHRINK_CENTER
		tv.add_child(ti)
		var tl: Label = UI.label("حالا" if id == b.tac[me] else Tactic.name(id), 17, UI.SAND, UI.BOLD)
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tv.add_child(tl)
		tp.add_child(tv)
		if id == b.tac[me]:
			tp.modulate = Color(0.6, 0.56, 0.54)
			tr.add_child(UI.grow(tp))
		else:
			tr.add_child(UI.grow(UI.tap(tp, func() -> void:
				if b.order(me, "tactic", i):
					_say("نقشه عوض شد: %s" % Tactic.name(id))
				_next())))
	return tr


## The crowd does not wait for ever: the seconds run on the button.
func _hurry(on: Button) -> void:
	var t: Timer = Timer.new()
	t.set_meta("n", THINK)
	t.autostart = true
	on.text = Fa.digits("ادامه بدهند (%d)" % THINK)
	t.timeout.connect(func() -> void:
		t.set_meta("n", int(t.get_meta("n")) - 1)
		on.text = Fa.digits("ادامه بدهند (%d)" % t.get_meta("n"))
		if int(t.get_meta("n")) <= 0:
			t.stop()
			_next())
	_sheet.add_child(t)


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


# ------------------------------------------------------------------ the vote of the crowd

signal _voted

## One after another the fallen lie in the middle of the picture; the owner begs for them. Returns unit index -> mercy.
func vote(g: Game, fallen: Array) -> Dictionary:
	var mercy: Dictionary = {}
	var left: Array = [12]
	for c: Node in get_children():
		if c is MarginContainer or c is TextureRect:
			c.visible = false
	_shade(false, 640)
	App.sfx("horn", -5.0)
	for k: int in fallen.size():
		var u: Battle.Unit = fallen[k]
		arena.hold(u.i)
		var p: PanelContainer = _low_sheet()
		var c: VBoxContainer = p.get_child(0)
		var top: HBoxContainer = UI.row(16)
		top.add_child(UI.portrait(u.g, 120, UI.GOLD))
		var tx: VBoxContainer = UI.col(4)
		UI.grow(tx)
		tx.add_child(UI.bright(Glad.full_name(u.g), 31, UI.GOLD, UI.TITLE))
		tx.add_child(UI.wrap(["مردم سرپا ایستاده‌اند و به دست تو نگاه می‌کنند.", "نفس‌ها حبس است. حرفی بزن!", "روی شن افتاده و چشمش به سکوهاست."][k % 3], 22, UI.SAND))
		top.add_child(tx)
		c.add_child(top)
		var live: TextureRect = _coin("mercy", 128)
		var die: TextureRect = _coin("death", 128)
		var row: HBoxContainer = UI.row(14)
		row.add_child(live)
		var rc: VBoxContainer = UI.col(8)
		rc.alignment = BoxContainer.ALIGNMENT_CENTER
		UI.grow(rc)
		var rl: Label = UI.bright("", 27, UI.RED.lightened(0.4))
		var rb: ProgressBar = UI.bar(0.0, UI.RED, 18)
		var ll: Label = UI.label("", 20, UI.MUTED)
		for x: Control in [rl, rb, ll]:
			rc.add_child(x)
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_child(rc)
		row.add_child(die)
		c.add_child(row)
		var bt: Button = UI.button("ببخشیدش!", func() -> void: pass, "gold", 32, "shout")
		var draw: Callable = func() -> void:
			var risk: int = Field.death_risk(g, b, u, int(mercy.get(u.i, 0)))
			rl.text = Fa.digits("خطر مرگ: %d٪" % risk)
			ll.text = Fa.digits("%d فریاد دیگر داری%s" % [left[0], "، برای %d نفر" % (fallen.size() - k) if fallen.size() - k > 1 else ""])
			var tw: Tween = live.create_tween().set_parallel()
			tw.tween_property(rb, "value", risk / 45.0 * rb.max_value, 0.2)
			var bad: float = clampf(risk / 30.0, 0.0, 1.0)       # the likelier face is the bigger and brighter one
			for f: Array in [[live, 1.0 - bad], [die, bad]]:
				tw.tween_property(f[0], "scale", Vector2.ONE * lerpf(0.78, 1.06, f[1]), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.tween_property(f[0], "modulate", Color.WHITE.darkened(0.55 * (1.0 - f[1])), 0.25)
			bt.disabled = left[0] <= 0 or int(mercy.get(u.i, 0)) >= 10 or risk <= 0
		bt.pressed.connect(func() -> void:
			left[0] -= 1
			mercy[u.i] = int(mercy.get(u.i, 0)) + 1
			arena._joy = minf(2.0, arena._joy + 0.5)
			App.sfx("shout" if ResourceLoader.exists("res://assets/audio/sfx/shout.ogg") else "cheer", -14.0, randf_range(0.95, 1.1))
			App.buzz(20)
			draw.call())
		c.add_child(bt)
		c.add_child(UI.button("بسپارش به مردم", func() -> void: _voted.emit(), "dark", 26))
		draw.call()
		await _voted
		p.queue_free()
	return mercy


## The coin falls. dead: unit indexes.
func reveal(fallen: Array, dead: Array) -> void:
	for u: Battle.Unit in fallen:
		var gone: bool = u.i in dead
		arena.hold(u.i)
		var o: Control = Control.new()
		o.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(UI.full(o))
		var th: TextureRect = _coin("mercy", 300)
		o.add_child(th)
		th.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
		th.offset_left = -150.0
		th.offset_right = 150.0
		th.offset_top = -560.0
		th.offset_bottom = -260.0
		var tw: Tween = th.create_tween()      # the coin of fate is thrown: it turns, slower and slower, and falls on one face
		var rise: Tween = th.create_tween()
		rise.tween_property(th, "position:y", -230.0, 0.75).as_relative().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		rise.tween_property(th, "position:y", 230.0, 0.75).as_relative().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		var half: float = 0.05
		var turns: int = 9 if gone else 10
		for i: int in turns:
			var face: String = "mercy" if i % 2 == 1 else "death"
			tw.tween_property(th, "scale:x", 0.04, half)
			tw.tween_callback(func() -> void:
				th.texture = _face(face)
				if i % 2 == 0:
					App.sfx("timer_tick", -10.0, 1.3))
			tw.tween_property(th, "scale:x", 1.0, half)
			half += 0.0075
		await tw.finished
		arena.fate(u.i, gone)
		App.sfx("power_down" if gone else "cheer", -3.0, 0.7 if gone else 1.0)
		App.buzz(160 if gone else 50)
		var t: Label = Fx.title("%s بخشیده نشد" % u.g["name"] if gone else "%s زنده ماند!" % u.g["name"], 46)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		o.add_child(t)
		t.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
		t.offset_top = -220.0
		t.offset_bottom = -140.0
		if gone:
			var dark: ColorRect = ColorRect.new()
			dark.mouse_filter = MOUSE_FILTER_IGNORE
			dark.color = Color(0.12, 0.0, 0.0, 0.0)
			o.add_child(UI.full(dark))
			o.move_child(dark, 0)
			dark.create_tween().tween_property(dark, "color:a", 0.5, 0.8)
		await get_tree().create_timer(2.3 if gone else 1.7).timeout
		o.queue_free()


func _coin(face: String, size: int) -> TextureRect:
	var t: TextureRect = UI.icon(face, size)
	t.size_flags_vertical = SIZE_SHRINK_CENTER
	t.pivot_offset = Vector2.ONE * size / 2.0
	return t


static func _face(face: String) -> Texture2D:
	return load("res://assets/ui/icons/%s.webp" % face)


func _low_sheet() -> PanelContainer:
	var p: PanelContainer = UI.plate("sheet", 28)
	p.add_child(UI.col(14))
	add_child(p)
	p.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	p.offset_left = 14
	p.offset_right = -14
	p.offset_bottom = -20
	p.grow_vertical = GROW_DIRECTION_BEGIN
	return p


func _next() -> void:
	if not _sheet:                       # two quick touches: one break ends only once
		return
	_sheet.visible = false
	_sheet.queue_free()
	_sheet = null
	_go_on()


func _go_on() -> void:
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
