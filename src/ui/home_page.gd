class_name HomePage
extends RefCounted
## Today: guide, event, own fight, other fights to watch, end of the day.

const STYLES: Array = [["def", "محتاط"], ["bal", "متعادل"], ["aggr", "بی‌پروا"]]
const TARGETS: Array = [["near", "نزدیک‌ترین"], ["weak", "ضعیف‌ترین"], ["strong", "قوی‌ترین"]]
const YIELDS: Array = [[0, "تا آخر"], [15, "نزدیک مرگ"], [35, "زودتر"]]
const ROWS: Array = [["front", "جلو"], ["back", "عقب"]]


## The home screen: medals on both sides of the living yard, the board of today's fight below.
static func build(m: Main, hub: Control) -> void:
	var g: Game = App.game
	var top: VBoxContainer = UI.col(8)
	hub.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 14
	top.offset_right = -14
	top.offset_top = 6
	_missions(m, top)
	var cols: Array = [VFlowContainer.new(), VFlowContainer.new()]          # medals on both edges, the yard between them stays free
	for i: int in 2:
		hub.add_child(cols[i])
		cols[i].mouse_filter = Control.MOUSE_FILTER_IGNORE
		cols[i].set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		cols[i].offset_top = 188
		cols[i].layout_direction = Control.LAYOUT_DIRECTION_LTR if i == 0 else Control.LAYOUT_DIRECTION_RTL
		cols[i].add_theme_constant_override("v_separation", 12)
		cols[i].add_theme_constant_override("h_separation", 14)
		cols[i].offset_left = 16                       # counted from its own side
		cols[i].offset_right = 210
	var right: Container = cols[0]
	var left: Container = cols[1]
	var side: Callable = func(to: Container, icon: String, call: Callable, note: String, badge: String = "") -> void: to.add_child(Main.medal(icon, 76, call, note, badge))
	if not g.s["event"].is_empty():
		side.call(right, "news", func() -> void: _event(m), "نامه", "!")
	side.call(right, "laurel", func() -> void: RoadPage.open(m), "راه افتخار", str(Road.waiting(g)) if Road.waiting(g) > 0 else "")
	side.call(right, "target", func() -> void: _bouts(m), "تمرینی", "" if Bout.done_today(g) or Bout.ready(g).is_empty() or not Bout.list().any(func(d: Dictionary) -> bool: return Bout.open(g, d) and Bout.cost(g, d) <= int(g.s["coins"])) else "۱")
	var bet: Dictionary = Patron.now(g)
	if not bet.is_empty() and not g.is_played(g.my_pair()):
		side.call(left, "coins", func() -> void: DealPage.patron(m), "حامی", "" if bet["on"] else "!")
	if not Shady.now(g).is_empty():
		side.call(left, "moon", func() -> void: DealPage.shady(m), "بازار سیاه", "!")
	side.call(left, "eye", func() -> void: _city(m), "شهر")
	if Store.can(g, "start") and int(g.s["day"]) > 1:
		side.call(left, "chest", func() -> void: GemPage.open(m), "بسته‌ی نو")
	var board: PanelContainer = UI.plate("sheet", 24)
	hub.add_child(board)
	board.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	board.offset_left = 10
	board.offset_right = -10
	board.offset_bottom = -14
	board.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_fight(m, board)
	var room: Callable = func() -> void:                # what has no room above the board starts a second column
		for c: Control in cols:
			c.offset_bottom = maxf(188.0 + 104.0, board.position.y - 6.0)
	board.item_rect_changed.connect(room)
	room.call()
	_fold(m, board)


## A short phone on a day with much to say: names and numbers are enough, the faces make room for the medals.
static func _fold(m: Main, board: Control) -> void:
	await m.get_tree().process_frame
	await m.get_tree().process_frame
	if not is_instance_valid(board) or not board.has_meta("faces") or board.position.y >= 188.0 + 116.0:
		return
	for f: Control in board.get_meta("faces"):
		f.visible = false
	await m.get_tree().process_frame
	if is_instance_valid(board):
		board.offset_top = board.offset_bottom          # it grows upwards again, as far as it must


static func surprise(m: Main) -> void:
	var g: Game = App.game
	if not g.s.get("gifted", []).is_empty():
		m.get_tree().create_timer(0.35).timeout.connect(func() -> void:
			if m.tab == "home" and m._pops.is_empty() and m._frame.visible:
				if not GiftView.news(m, func() -> void: surprise(m)):
					surprise(m))
		return
	if g.s.has("away"):
		var aw: Dictionary = g.s["away"]
		g.s.erase("away")
		_away(m, aw)
		return
	if g.s.has("lv_new"):
		var lv: int = g.s["lv_new"]
		g.s.erase("lv_new")
		m.get_tree().create_timer(0.4).timeout.connect(func() -> void:
			if m.tab == "home" and m._pops.is_empty() and m._frame.visible:
				_level_up(m, lv))
		return
	if g.s.has("opening") and Quest.begun(g):
		g.s.erase("opening")
		m.get_tree().create_timer(0.4).timeout.connect(func() -> void:
			if m.tab == "home" and m._pops.is_empty() and m._frame.visible:
				_opening(m))
		return
	var lt: Dictionary = Fate.letter(g)
	if not lt.is_empty() and m.sub.get("letter", 0) != int(g.s["day"]) and Quest.begun(g):
		m.sub["letter"] = int(g.s["day"])
		m.get_tree().create_timer(0.5).timeout.connect(func() -> void:
			if m.tab == "home" and m._pops.is_empty() and m._frame.visible:
				_letter(m, lt))
		return
	if g.s["event"].is_empty() or m.sub.get("event", 0) == int(g.s["day"]) or not Quest.begun(g):
		return
	m.sub["event"] = int(g.s["day"])
	m.get_tree().create_timer(0.5).timeout.connect(func() -> void:
		if m.tab == "home" and m._pops.is_empty() and not App.game.s["event"].is_empty() and m._frame.visible:
			_event(m))


## The school became more famous: a coin of the new level and what is open now.
static func _level_up(m: Main, lv: int) -> void:
	var g: Game = App.game
	App.sfx("win", -6.0)
	var box: VBoxContainer = m.pop("سطح تازه!", func() -> void: surprise(m))
	var h: Control = _emblem("laurel", true)
	box.add_child(h)
	var coin: Control = Card.level(lv, 96)
	h.add_child(coin)
	coin.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	coin.offset_left = -48
	coin.offset_right = 48
	coin.offset_top = -48
	coin.offset_bottom = 48
	Fx.burst(m, Vector2(m.size.x / 2.0, m.size.y * 0.35), 90)
	var t: Label = Fx.title("مدرسه‌ی %s" % Renown.TITLES[lv - 1], 44)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	for o: Array in Renown.opens(lv):
		var p: PanelContainer = UI.plate("panel", 12)
		var r: HBoxContainer = UI.row(12)
		r.add_child(UI.icon(o[0], 48))
		r.add_child(UI.wrap(o[1], 23, UI.SAND, UI.BOLD))
		p.add_child(r)
		box.add_child(p)
	box.add_child(UI.button("عالی: +%d سکه، ۵ الماس" % Renown.present(g), m.close, "gold", 28))


## The first morning of a season: the order from Rome, if there is one, and what the city wants.
static func _opening(m: Main) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop("فصل %d" % g.s["season"], func() -> void: surprise(m))
	var e: String = Edict.now(g)
	if e != "":
		App.sfx("horn", -8.0)
		var p: PanelContainer = UI.plate("panel_red", 18)
		var c: VBoxContainer = UI.col(8)
		c.add_child(_emblem(Edict.icon(e), true))
		var t: Label = Fx.title(Edict.ALL[e]["name"], 44)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(t)
		var w: Label = UI.wrap(Edict.ALL[e]["text"], 24, UI.SAND, UI.BOLD)
		w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(w)
		p.add_child(c)
		box.add_child(p)
	box.add_child(BooksPage.aim(g))
	box.add_child(UI.button("شروع کنیم", m.close, "gold", 30))


## A few words from the sworn rival.
static func _letter(m: Main, lt: Dictionary) -> void:
	var g: Game = App.game
	var r: Dictionary = Fate.rival(g)
	var c: VBoxContainer = m.pop("پیغام %s" % r["owner"], func() -> void: surprise(m))
	var h: HBoxContainer = UI.row(18)
	h.add_child(UI.portrait({"face": "@rival", "name": r["owner"]}, 210, UI.RED.lightened(0.2)))
	var t: VBoxContainer = UI.col(8)
	UI.grow(t)
	t.add_child(UI.wrap("«%s»" % lt["text"], 27, UI.SAND, UI.BOLD))
	t.add_child(UI.wrap("صاحب «%s»" % r["name"], 20, UI.MUTED))
	h.add_child(t)
	c.add_child(h)
	var l: Label = UI.bright("رودررو: تو %d، او %d" % [r["won"], r["lost"]], 24, UI.GOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(l)
	c.add_child(UI.button("توی میدان جوابت را می‌دهم" if lt["mood"] == "taunt" else "بعداً می‌بینمت", m.close, "red", 27))


## The three open missions.
static func _goals(m: Main) -> void:
	var box: VBoxContainer = m.pop("مأموریت‌ها", m.refresh)
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		var g: Game = App.game
		UI.clear(box)
		for x: Dictionary in Quest.open(g):
			var p: Control = _goal(x["text"], x["have"], x["need"], str(x["coins"]), "coin", false, func() -> void:
				_claim(m, x["n"])
				draw[0].call(), "+%d الماس" % x["gems"] if int(x["gems"]) > 0 else "", x["icon"], func() -> void:
				m.close_all()
				if x["page"] != "home":
					m.go(x["page"]))
			box.add_child(p)
		box.add_child(UI.wrap("جایزه را که بگیری، مأموریت بعدی جایش می‌آید.", 20, UI.MUTED))
	draw[0].call()


static func _claim(m: Main, n: int) -> void:
	var r: Dictionary = Quest.claim(App.game, n)
	if r.is_empty():
		return
	App.sfx("coins")
	m.reward("coin")
	if int(r["gems"]) > 0:
		App.sfx("gem")
		m.reward("gem")
	App.save()
	m._top()


## Lasting honours, shown in the hall of memory.
static func honours(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var l: Array = Fate.honours(g)
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _near(a) > _near(b))
	for x: Dictionary in l:
		box.add_child(_goal("%s  %s" % [x["name"], "★".repeat(int(x["step"]))], int(x["have"]), int(x["need"]), str(x["gems"]), "gem", x["full"], func() -> void:
			Fate.claim_honour(g, x["id"])
			App.sfx("gem")
			m.reward("gem")
			App.save()
			m.refresh(), x["text"]))


static func _near(x: Dictionary) -> float:
	return -1.0 if x["full"] else minf(1.0, float(x["have"]) / float(x["need"]))


static func _goal(text: String, have: int, need: int, prize: String, icon: String, done: bool, call: Callable, note: String = "", pic: String = "", way: Callable = Callable()) -> Control:
	var ready: bool = have >= need and not done
	var p: PanelContainer = UI.plate("panel_gold" if ready else "panel_dim" if done else "panel", 14)
	var r: HBoxContainer = UI.row(12)
	if pic != "":
		r.add_child(UI.icon(pic, 62))
	var c: VBoxContainer = UI.col(5)
	UI.grow(c)
	c.add_child(UI.wrap(text, 24, UI.MUTED if done else UI.SAND, UI.BOLD))
	var b: HBoxContainer = UI.row(8)
	b.add_child(UI.grow(UI.bar(float(have) / float(need), UI.GREEN if have >= need else UI.GOLD, 16)))
	b.add_child(UI.label("%d / %d" % [mini(have, need), need], 19, UI.MUTED, UI.BOLD))
	c.add_child(b)
	if note != "":
		c.add_child(UI.label(note, 18, UI.MUTED))
	r.add_child(c)
	if done:
		r.add_child(UI.icon("laurel", 62))
	else:
		var bt: Button = UI.button(prize, call, "gold", 25, icon)
		bt.custom_minimum_size = Vector2(134, 66)
		bt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if way.is_valid() and not ready:          # not done yet: what it pays, and the way there
			var v: VBoxContainer = UI.col(4)
			v.alignment = BoxContainer.ALIGNMENT_CENTER
			var w: HBoxContainer = UI.row(6)
			w.alignment = BoxContainer.ALIGNMENT_CENTER
			w.add_child(UI.label(prize, 22, UI.GOLD, UI.BOLD))
			w.add_child(UI.icon(icon, 30))
			v.add_child(w)
			bt = UI.button("برو", way, "dark", 22)
			bt.custom_minimum_size = Vector2(134, 58)
			v.add_child(bt)
			r.add_child(v)
			p.add_child(r)
			return p
		bt.disabled = not ready
		if ready:
			Fx.pulse(bt)
		r.add_child(bt)
	p.add_child(r)
	return p


const SKY_ICON: Dictionary = {"clear": "sun", "heat": "sun", "rain": "rain", "dust": "dust"}


## What the sky does to the fight; tomorrow's too, so that one can prepare.
static func _sky(g: Game, ahead: int = 0) -> Control:
	var id: String = Fate.sky(g, ahead)
	var night: bool = ahead == 0 and id == "clear" and not g.my_pair().is_empty() and g.hour_of(g.my_pair()) >= 21
	var r: HBoxContainer = UI.row(8)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_child(UI.icon("moon" if night else SKY_ICON[id], 40))
	r.add_child(UI.grow(UI.wrap("نبرد شبانه زیر نور مشعل" if night else "%s%s: %s" % ["فردا " if ahead > 0 else "", Fate.SKY[id][0], Fate.SKY[id][1]], 20, Color("d3b78e") if id == "clear" else UI.GOLD, UI.BOLD)))
	return r


## Once a second: nights that passed, the hour of the fight, the last warning.
static func beat(m: Main) -> void:
	var g: Game = App.game
	if not g or not g.s.has("real") or m.has_meta("night") or not m._frame.visible or (not m._pops.is_empty() and m._pops.back().get_meta("locked")):
		return
	if Clock.behind(g) > 0:
		m.close_all()
		_end(m)
		return
	match Clock.phase(g):
		"wait":
			if Clock.left(g, g.my_pair()) <= 60 and int(m.get_meta("called", 0)) != int(g.s["day"]):
				m.set_meta("called", int(g.s["day"]))
				m.toast("یک دقیقه تا نبرد! همین‌جا بمان.")
		"open":
			m.close_all()
			if Field.can_field(g):
				_open(m, g.my_pair(), false)
			else:
				_alone(m)
		"missed":
			_alone(m)


## Nobody was here at the hour: they fought with the orders they had.
static func _alone(m: Main) -> void:
	var g: Game = App.game
	var pair: Array = g.my_pair()
	var out: Dictionary = Field.play_pair(g, pair)
	out["foe"] = g.party(pair[1 - pair.find(0)])["name"]
	g.s["away"] = {"win": out["win"], "coins": out["coins"], "notes": out["notes"], "foe": out["foe"], "forfeit": out.get("forfeit", false)}
	App.save()
	if m._pops.is_empty():
		m.refresh()
		if m.tab == "home":
			surprise(m)


static func _away(m: Main, a: Dictionary) -> void:
	var box: VBoxContainer = m.pop("بدون تو جنگیدند", func() -> void:
		m.refresh()
		surprise(m))
	box.add_child(_emblem("laurel" if a["win"] else "skull", a["win"]))
	box.add_child(UI.wrap("کسی سرپا نبود و «%s» بی‌جنگ برد." % a["foe"] if a["forfeit"] else ("«%s» را شکست دادند." if a["win"] else "به «%s» باختند.") % a["foe"], 27, UI.GOLD if a["win"] else UI.SAND, UI.BOLD))
	if int(a["coins"]) > 0:
		box.add_child(UI.money(int(a["coins"]), "coin", 32))
	for n: String in a["notes"]:
		box.add_child(UI.wrap(n, 21, UI.SAND))
	box.add_child(UI.button("فهمیدم", m.close, "gold"))


## A line that counts down by itself.
static func _count(say: String, sec: Callable, size: int = 30) -> Label:
	var l: Label = UI.bright("", size, UI.GOLD, UI.TITLE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var show: Callable = func() -> void: l.text = Fa.digits(say % Clock.text(sec.call()))
	show.call()
	var t: Timer = Timer.new()
	t.autostart = true
	t.timeout.connect(show)
	l.add_child(t)
	return l


## The town: what is fought today and what people talk about.
static func _city(m: Main) -> void:
	if _rest(App.game).is_empty():
		_paper(m, m.pop("شهر"))
		return
	var box: VBoxContainer = m.pop("شهر")
	var body: VBoxContainer = UI.col(12)
	var draw: Array = [Callable()]
	draw[0] = func(on: int) -> void:
		UI.clear(box)
		box.add_child(Main.segments([["نبردهای امروز", "eye"], ["روزنامه", "flag"]], on, func(i: int) -> void: draw[0].call(i)))
		body = UI.col(12)
		box.add_child(body)
		if on == 0:
			_others(m, body)
		else:
			_paper(m, body)
	draw[0].call(0)


static func _paper(_m: Main, box: VBoxContainer) -> void:
	var h: HBoxContainer = UI.row(14)
	h.add_child(UI.portrait({"face": "@announcer", "name": "ج"}, 120, UI.GOLD))
	var hi: Array = ["«بشنوید و به همسایه بگویید!»", "«همه‌اش راست است. تقریباً.»", "«امروز خون کم بود، حرف زیاد!»", "«گوش تیز کنید، دو بار نمی‌گویم!»"]
	h.add_child(UI.grow(UI.wrap(hi[int(App.game.s["day"]) % hi.size()], 25, UI.SAND, UI.BOLD)))
	box.add_child(h)
	var last: int = -1
	for n: Dictionary in App.game.s["news"].slice(0, 30):
		if int(n["day"]) != last:
			last = int(n["day"])
			box.add_child(Main.title("روز %d" % last))
		box.add_child(UI.wrap(n["t"], 22, UI.SAND))


## The three open missions as small cards over the yard. A finished one glows; one tap takes the prize.
static func _missions(m: Main, box: VBoxContainer) -> void:
	var r: HBoxContainer = UI.row(8)
	for x: Dictionary in Quest.open(App.game):
		var p: PanelContainer = UI.plate("panel_gold" if x["ready"] else "panel", 10)
		p.custom_minimum_size = Vector2(0, 150)
		var c: VBoxContainer = UI.col(3)
		var h: HBoxContainer = UI.row(4)
		h.add_child(UI.icon(x["icon"], 38))
		var gap: Control = UI.grow(Control.new())
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(gap)
		h.add_child(UI.label(str(x["coins"]), 22, UI.GOLD, UI.BOLD))
		h.add_child(UI.icon("coin", 28))
		c.add_child(h)
		var t: Label = UI.wrap(x["text"], 19, UI.SAND, UI.BOLD)
		t.size_flags_vertical = Control.SIZE_EXPAND_FILL
		t.max_lines_visible = 2
		c.add_child(t)
		if x["ready"]:
			var ok: Label = UI.bright("جایزه را بگیر", 20, UI.GOLD)
			ok.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(ok)
			Fx.pulse(ok, 1.06)
		else:
			var b: HBoxContainer = UI.row(6)
			b.add_child(UI.grow(UI.bar(float(x["have"]) / float(x["need"]), UI.GOLD, 12)))
			b.add_child(UI.label("%d/%d" % [x["have"], x["need"]], 17, UI.MUTED, UI.BOLD))
			c.add_child(b)
		p.add_child(c)
		r.add_child(UI.tap(UI.grow(p), func() -> void:
			if x["ready"]:
				_claim(m, x["n"])
				m.refresh()
			else:
				_goals(m)))
	for q: Node in r.get_children():
		(q as Control).size_flags_stretch_ratio = 1.0
	box.add_child(r)


## Who comes to the door with which letter.
const GUESTS: Dictionary = {
	"senator": ["", ["bribe", "fix_title", "judge", "games", "night_show", "emperor"]],
	"physician": ["پزشک", ["doctor", "fever", "sick", "crack", "herbs2", "poison"]],
	"scout": ["خبرچین", ["spy", "spy2", "plot"]],
	"trainer": ["استاد", ["oldmaster", "strike"]],
	"merchant": ["فروشنده", ["merchantdebt", "buyer"]],
}


static func _event(m: Main) -> void:
	var g: Game = App.game
	if g.s["event"].is_empty():
		return
	var e: Dictionary = Event.def(g)
	var c: VBoxContainer = m.pop(e["title"], m.refresh)
	var pic: String = "res://assets/art/events/%s.webp" % e.get("art", "")
	if ResourceLoader.exists(pic):
		var h: Control = Control.new()
		h.custom_minimum_size.y = 330
		var t: TextureRect = TextureRect.new()
		t.texture = load(pic)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		h.add_child(UI.full(t))
		h.add_child(UI.full(UI.edging("frame", UI.GOLD)))
		c.add_child(h)
	else:                                  # no painting yet: the people it is about
		var who: HBoxContainer = UI.row(18)
		who.alignment = BoxContainer.ALIGNMENT_CENTER
		var all: String = JSON.stringify(e)
		for k: String in ["star", "rand", "rand2"]:
			var x: Dictionary = g.glad(g.s["event"][k])
			if all.contains("{%s}" % k) and not x.is_empty():
				who.add_child(_who(UI.portrait(x, 170), x["name"]))
		if all.contains("{rival}"):
			who.add_child(_who(UI.portrait({"face": "@rival", "name": ""}, 170, UI.RED.lightened(0.2)), Fate.rival(g)["owner"]))
		for k: String in GUESTS:
			if e["id"] in GUESTS[k][1] and who.get_child_count() < 3:
				who.add_child(_who(UI.portrait({"face": "@" + k, "name": "؟"}, 170, UI.GOLD), GUESTS[k][0]))
		if who.get_child_count() > 0:
			c.add_child(who)
	c.add_child(UI.wrap(Event.text(g, e["text"]), 25))
	var why: String = Story.stake(g, e)
	if why != "":
		var wp: PanelContainer = UI.plate("panel_red", 12)
		var wr: HBoxContainer = UI.row(10)
		wr.add_child(UI.icon("eye", 36))
		var wl: Label = UI.wrap(why, 22, UI.SAND, UI.BOLD)
		wl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		wr.add_child(wl)
		wp.add_child(wr)
		c.add_child(wp)
	for i: int in e["choices"].size():
		var cost: int = Event.cost(g, i)
		var b: Button = UI.button(Event.text(g, e["choices"][i]["t"]), func() -> void:
			var lines: Array = Event.choose(g, i)
			App.save()
			m.close_all()
			var d: VBoxContainer = m.pop(e["title"], m.refresh)
			for k: int in lines.size():
				d.add_child(UI.wrap(lines[k], 25 if k == 0 else 22, UI.SAND if k == 0 else UI.GOLD))
			d.add_child(UI.button("ادامه", m.close, "gold")), "dark", 25)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.disabled = cost > int(g.s["coins"]) or Event.too_late(g, i)
		var cell: VBoxContainer = UI.col(4)
		cell.add_child(b)
		var f: HFlowContainer = HFlowContainer.new()
		f.alignment = FlowContainer.ALIGNMENT_CENTER
		f.add_theme_constant_override("h_separation", 8)
		f.add_theme_constant_override("v_separation", 4)
		for t: Array in Story.price_tags(g, i):
			f.add_child(UI.chip(t[0], UI.PANEL_2, UI.GREEN.lightened(0.35) if t[1] else UI.RED.lightened(0.45), 19))
		if b.disabled:
			f.add_child(UI.chip("سکه‌ات نمی‌رسد" if cost > int(g.s["coins"]) else "نبرد امروز تمام شده", UI.PANEL_2, UI.MUTED, 19))
		cell.add_child(f)
		c.add_child(cell)


## A letter that waits for an answer comes before the fight and before the night.
static func _answered(m: Main) -> bool:
	if App.game.s["event"].is_empty() or not Quest.begun(App.game):
		return true
	_event(m)
	m.toast("اول جواب این را بده.", true)
	return false


static func _who(face: Control, name: String) -> Control:
	var v: VBoxContainer = UI.col(4)
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(face)
	var l: Label = UI.label(name, 20, UI.GOLD, UI.BOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	return v


static func versus(n: int) -> String:
	return "تک‌به‌تک" if n == 1 else "%d به %d" % [n, n]


static func _fight(m: Main, p: PanelContainer) -> void:
	var g: Game = App.game
	var pair: Array = g.my_pair()
	var c: VBoxContainer = UI.col(12)
	p.add_child(c)
	var foe: Dictionary = g.party(pair[1 - pair.find(0)])
	c.add_child(Main.title("جام: %s" % Cup.title(g) if g.is_cup() else "نبرد لیگ", "%s، ساعت %d" % [versus(g.size_today()), g.hour_of(pair)]))
	if g.is_played(pair):
		var r: Dictionary = g.s["played"].filter(func(x: Dictionary) -> bool: return x["pair"] == pair)[0]
		var won: bool = pair[r["winner"]] == 0
		var t: String = "امروز انصراف دادی. تا سه روز مردم هو می‌کنند." if r.get("quit", false) else ("«%s» را شکست دادی!" if won else "به «%s» باختی. فردا روز دیگری است.") % foe["name"]
		var h: HBoxContainer = UI.row(14)
		h.add_child(UI.icon("laurel" if won else "skull", 84))
		h.add_child(UI.wrap(t, 27, UI.GOLD if won else UI.SAND, UI.BOLD))
		c.add_child(h)
		if Fate.sky(g, 1) != "clear":
			c.add_child(_sky(g, 1))
		c.add_child(_count("روز بعد: %s", func() -> int: return Clock.night(g), 27))
		return
	if Fate.is_rival(g, pair[1 - pair.find(0)]):
		c.add_child(UI.bright("رقیب قسم‌خورده‌ات، %s، تماشا می‌کند" % Fate.rival(g)["owner"], 22, Color("ff8a68")))
	var where: Control = _venue(g, pair)
	if Edict.now(g) != "":
		where.add_child(UI.bright(Edict.ALL[Edict.now(g)]["name"], 21, Color("ffb46a")))
		where.move_child(where.get_child(-1), 2)
	c.add_child(where)
	if Fate.sky(g) != "clear" or g.hour_of(pair) >= 21:
		c.add_child(_sky(g))
	var killer: Dictionary = Grudge.among(g, g.side_team(pair[1 - pair.find(0)]))
	if not killer.is_empty():
		c.add_child(_grudge(g, killer))
	var r: HBoxContainer = UI.row(4)
	r.add_child(_side(g.side_team(0), "" if g.is_cup() else "جایگاه %d" % g.rank_of(Game.ME), true))
	var vs: Control = Main.medal("sword", 74, Callable())
	vs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vs.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.add_child(vs)
	r.add_child(_side(g.side_team(pair[1 - pair.find(0)]), "" if g.is_cup() else "جایگاه %d" % g.rank_of(int(foe["id"])), false))
	c.add_child(r)
	p.set_meta("faces", [r.get_child(0).get_meta("faces"), r.get_child(2).get_meta("faces")])
	var last: HBoxContainer = UI.row(10)
	if Field.can_field(g):
		var free: bool = Clock.is_free(g)
		if free:
			c.add_child(UI.wrap("نبرد امروز هر وقت آماده بودی شروع می‌شود. از فردا هر نبرد ساعت خودش را دارد.", 21, UI.MUTED))
		else:
			c.add_child(_count("%s تا نبرد", func() -> int: return Clock.left(g, pair), 34))
		var go: Button = UI.button("برو به میدان" if free else "ترکیب و نقشه را بچین", func() -> void:
			if _answered(m):
				TacticPage.open(m, pair), "gold", 36, "sword")
		if int(g.s.get("deal", {}).get("day", 0)) == int(g.s["day"]):
			c.add_child(UI.wrap("قرار گذاشته‌ای که امروز ببازی. اگر ببری، دو برابر پس می‌گیرند.", 21, UI.RED.lightened(0.45), UI.BOLD))
		go.custom_minimum_size.y = 96
		last.add_child(UI.grow(go))
	else:
		c.add_child(UI.wrap("هیچ‌کس سرپا نیست که بجنگد.", 23, UI.RED.lightened(0.3)))
	var out: Button = UI.button("انصراف", func() -> void: _quit(m), "dark", 21)
	out.custom_minimum_size = Vector2(128, 96 if Field.can_field(g) else 62)
	last.add_child(out if Field.can_field(g) else UI.grow(out))
	c.add_child(last)


## He who killed one of ours stands against us today.
static func _grudge(g: Game, x: Dictionary) -> Control:
	var p: PanelContainer = UI.plate("panel_red", 12)
	var r: HBoxContainer = UI.row(12)
	r.add_child(UI.portrait(x, 84, Color("ff5a3c")))
	var c: VBoxContainer = UI.col(0)
	UI.grow(c)
	c.add_child(UI.bright("%s امروز در میدان است" % x["name"], 24, Color("ffd9c8")))
	c.add_child(UI.wrap("قاتل %s. بچه‌ها ساکت‌اند." % Grudge.now(g)["victim"], 20, UI.SAND))
	r.add_child(c)
	var d: Control = UI.portrait(Grudge.now(g)["face"], 84)
	d.modulate = Color(0.62, 0.56, 0.54)
	r.add_child(d)
	p.add_child(r)
	return p


static func _quit(m: Main) -> void:
	var g: Game = App.game
	var last: String = "\nاین سومین انصراف فصل است: آخر فصل حتماً سقوط می‌کنی!" if int(g.s.get("quits", 0)) == 2 else "\nسه انصراف در یک فصل یعنی سقوط."
	m.ask("به میدان نروی؟", "کسی زخمی نمی‌شود، ولی این باخت حساب می‌شود و:\n• شهرت مدرسه ۱۴ تا می‌افتد\n• روحیه‌ی همه ۱۴ و وفاداری همه ۷ تا کم می‌شود\n• محبوبیت همه ۴ تا کم می‌شود\n• %d سکه جریمه می‌دهی\n• تا سه روز مردم هو می‌کنند%s" % [Field.quit_fine(g), last], "انصراف می‌دهم", func() -> void:
		Field.give_up(g)
		App.save()
		m.refresh(), "red")


## Where today's fight is, and what the gate brings.
static func _venue(g: Game, pair: Array) -> Control:
	var v: Dictionary = Venue.of(g, pair)
	var r: HBoxContainer = UI.row(8)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_child(UI.chip(["مهمان", "مرکزی", "خانه"][int(v["side"]) + 1], UI.GOLD if v["side"] == 1 else UI.PANEL_2, Color("2a1607") if v["side"] == 1 else UI.SAND, 19))
	var n: Label = UI.label(v["name"], 21, UI.SAND, UI.BOLD)
	n.clip_text = true
	r.add_child(UI.grow(n))
	var gate: int = Venue.gate(g, pair)
	if gate > 0:
		r.add_child(UI.label("بلیت +%d" % gate, 21, UI.GOLD, UI.BOLD))
		r.add_child(UI.icon("coin", 32))
	return r


static func _side(t: Dictionary, note: String, mine: bool) -> Control:
	var c: VBoxContainer = UI.col(4)
	UI.grow(c)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	var n: Label = UI.bright(t["name"], 24, UI.GOLD if mine else UI.SAND)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.clip_text = true
	var n2: int = t["glads"].size()
	if int(t["id"]) == Game.ME or not Bots.find(App.game, int(t["id"])).is_empty():
		var top: HBoxContainer = UI.row(6)
		top.add_child(Crest.make(Crest.mine() if mine else Crest.of(t["name"]), 58))
		top.add_child(UI.grow(n))
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		c.add_child(top)
	else:
		c.add_child(n)
	var f: HFlowContainer = UI.flow(4)
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	var pw: int = 0
	for g: Dictionary in t["glads"]:
		f.add_child(UI.portrait(g, 168 if n2 == 1 else 124 if n2 == 2 else 86 if n2 == 3 else 66 if n2 == 4 else 52, UI.GOLD if mine else Color("c4452f")))
		pw += Glad.power(g)
	c.add_child(f)
	c.set_meta("faces", f)
	var l: Label = UI.bright(("%s   قدرت %d" % [note, pw / maxi(1, n2)]).strip_edges(), 19, Color("d3b78e"), UI.BOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(l)
	return c


static func _rest(g: Game) -> Array:
	return g.today().filter(func(p: Array) -> bool: return not (0 in p))


static func _others(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	for p: Array in _rest(g):
		var pn: PanelContainer = UI.panel(UI.PANEL, 14)
		var c: VBoxContainer = UI.col(8)
		var r: HBoxContainer = UI.row(8)
		for k: int in 2:
			var t: Dictionary = g.party(p[k])
			var n: Label = UI.wrap(t["name"], 23, UI.SAND, UI.BOLD)
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if k == 0 else HORIZONTAL_ALIGNMENT_LEFT
			if k == 0:
				r.add_child(LeaguePage.badge(t, 62))
			r.add_child(n)
			if k == 1:
				r.add_child(LeaguePage.badge(t, 62))
			else:
				r.add_child(UI.bright("×", 30, Color("ff6a4a"), UI.TITLE))
		c.add_child(r)
		if g.is_played(p):
			var w: Dictionary = g.s["played"].filter(func(x: Dictionary) -> bool: return x["pair"] == p)[0]
			var l: Label = UI.label("برد با %s" % g.party(p[w["winner"]])["name"], 20, UI.GOLD, UI.BOLD)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(l)
		elif Clock.left(g, p) > 0:
			var hr: Label = UI.label("ساعت %d" % g.hour_of(p), 20, UI.MUTED, UI.BOLD)
			hr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(hr)
		else:
			var bt: Button = UI.button("تماشا", func() -> void:
				m.close_all()
				_open(m, p, true), "dark", 21, "eye")
			bt.custom_minimum_size.y = 60
			c.add_child(bt)
		pn.add_child(c)
		box.add_child(pn)


# ------------------------------------------------------------------ before the fight

static func _cycle(o: Dictionary, key: String, list: Array, name: String, redraw: Callable, mixed: bool = false) -> Control:
	var at: int = 0
	for i: int in list.size():
		if o[key] == list[i][0]:
			at = i
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", Plate.of("dark", 9))
	var c: VBoxContainer = UI.col(0)
	for t: Array in [[name, 16, UI.MUTED, UI.TEXT], ["متفاوت" if mixed else list[at][1], 20, UI.GOLD, UI.BOLD]]:
		var l: Label = UI.label(t[0], t[1], t[2], t[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
	p.add_child(c)
	return UI.tap(p, func() -> void:
		o[key] = list[(at + 1) % list.size()][0]
		redraw.call())


static func _swap(m: Main, i: int, redraw: Callable) -> void:
	var g: Game = App.game
	var b: VBoxContainer = m.pop("چه کسی بجنگد؟", redraw)
	if g.size_today() > 1 and int(g.s["lineup"][i]) != 0:
		b.add_child(UI.button("کسی را نفرست؛ جا خالی بماند", func() -> void:
			var no: String = g.place(i, 0)
			if no != "":
				m.toast(no, true)
			else:
				m.close(), "dark", 22))
	for x: Dictionary in g.s["glads"]:
		if x["id"] in g.s["lineup"] or not g.can_fight(x):
			continue
		b.add_child(UI.tap(TeamPage.card(x), func() -> void:
			g.place(i, x["id"])
			m.close()))
	if b.get_child_count() == 0:
		b.add_child(UI.wrap("نیمکت خالی است؛ کس دیگری نمی‌تواند بجنگد.", 23, UI.MUTED))


# ------------------------------------------------------------------ training bouts

const BOUT_FACE: Dictionary = {"wolves": "beast_wolf", "bear": "beast_bear", "lions": "beast_lion", "hunt": "beast_lion", "rookies": "gaul_rookie", "pros": "nubian_brute"}


static func _bouts(m: Main) -> void:
	var g: Game = App.game
	if Clock.phase(g) == "wait" and Clock.left(g, g.my_pair()) < 300:
		m.toast("نبرد اصلی نزدیک است. تمرین بماند برای بعدش.", true)
		return
	var box: VBoxContainer = m.pop("نبرد تمرینی")
	box.add_child(UI.wrap("تمرین امروز انجام شد. فردا دوباره." if Bout.done_today(g) else "روزی یک بار. با هر سطح شهرت یک نبرد تازه باز می‌شود. زخم و مرگ واقعی است.", 22, UI.MUTED))
	for d: Dictionary in Bout.list():
		var on: bool = Bout.open(g, d)
		var p: PanelContainer = UI.plate("panel" if on else "panel_dim", 14)
		var r: HBoxContainer = UI.row(14)
		var pic: Control
		if d["id"] == "own" or not BOUT_FACE.has(d["id"]):
			pic = Main.medal("dummy", 128, Callable())
		else:
			pic = UI.portrait({"face": BOUT_FACE[d["id"]], "name": d["name"]}, 128, UI.RED.lightened(0.2) if on else Color("6b5a48"))
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if not on:
			pic.modulate = Color(0.35, 0.32, 0.3)
		r.add_child(pic)
		var c: VBoxContainer = UI.col(3)
		UI.grow(c)
		c.add_child(UI.label(d["name"], 27, UI.SAND if on else UI.MUTED, UI.BOLD))
		c.add_child(UI.wrap(d["desc"], 20, UI.MUTED))
		if on:
			c.add_child(UI.wrap(d["note"], 20, UI.GOLD, UI.BOLD))
			if not Bout.done_today(g):
				var b: Button = UI.button("آماده شو: %d" % Bout.cost(g, d), func() -> void:
					m.close_all()
					_prepare(m, d), "green", 23, "coin")
				b.custom_minimum_size.y = 62
				b.disabled = Bout.cost(g, d) > int(g.s["coins"])
				c.add_child(b)
		else:
			var f: HBoxContainer = UI.row(8)
			f.add_child(UI.icon("lock", 30))
			f.add_child(UI.grow(UI.bar(float(Renown.top(g)) / float(Renown.SCHOOL[int(d["level"]) - 1]), UI.GOLD, 16)))
			f.add_child(UI.label("سطح %d مدرسه" % d["level"], 19, UI.SAND, UI.BOLD))
			c.add_child(f)
		r.add_child(c)
		p.add_child(r)
		box.add_child(p)


static func _prepare(m: Main, d: Dictionary) -> void:
	var g: Game = App.game
	var own: bool = d["id"] == "own"
	var picked: Array = [[], []]
	var wooden: Array = [false]
	var box: VBoxContainer = m.pop(d["name"], m.refresh)
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(box)
		if own:
			box.add_child(UI.wrap("برای هر طرف یک یا دو نفر انتخاب کن. هر بار که روی کسی بزنی، طرفش عوض می‌شود.", 22, UI.MUTED))
			var w: Button = UI.button("شمشیر چوبی: کسی نمی‌میرد، نصف تمرین" if wooden[0] else "سلاح واقعی: خطر مرگ دارد، تمرین کامل", func() -> void:
				wooden[0] = not wooden[0]
				draw[0].call(), "dark", 21, "shield" if wooden[0] else "sword")
			box.add_child(w)
		else:
			var f: HFlowContainer = UI.flow(8)
			for w: Array in Bout.enemies(g, d):
				var n: Dictionary = {}
				for x: Dictionary in w:
					n[x["name"] if x.has("beast") else "گلادیاتور"] = int(n.get(x["name"] if x.has("beast") else "گلادیاتور", 0)) + 1
				for k: String in n:
					f.add_child(UI.chip("%d %s" % [n[k], k], UI.PANEL_2, UI.SAND, 20))
			box.add_child(f)
			box.add_child(UI.wrap("تا %d نفر بفرست. بعد از هر دسته می‌پرسند بس است یا ادامه. زخم، خستگی و مرگ مثل نبرد واقعی است." % d["max"], 22, UI.MUTED))
		var free: Array = Bout.ready(g)
		if free.size() < (2 if own else 1):
			box.add_child(UI.wrap("کسی نمانده: ترکیب امروز، خسته‌ها و کسانی که امروز جنگیده‌اند نمی‌توانند بیایند.", 23, UI.RED.lightened(0.3)))
		for x: Dictionary in free:
			var at: int = 0 if x in picked[0] else 1 if x in picked[1] else -1
			var card: PanelContainer = TeamPage.card(x)
			card.add_theme_stylebox_override("panel", Plate.of("panel_gold" if at == 0 else "panel_red" if at == 1 else "panel", 12))
			box.add_child(UI.tap(card, func() -> void:
				var next: int = at + 1
				picked[0].erase(x)
				picked[1].erase(x)
				while next < (2 if own else 1) and picked[next].size() >= int(d["max"]):
					next += 1
				if next < (2 if own else 1):
					picked[next].append(x)
				draw[0].call()))
		var go: Button = UI.button("دروازه را باز کنید", func() -> void:
			m.close()
			_bout(m, d, picked[0], picked[1], wooden[0]), "gold", 30, "sword")
		go.disabled = picked[0].is_empty() or own and picked[1].is_empty()
		box.add_child(go)
	draw[0].call()


# ------------------------------------------------------------------ the fight and after

static func _bout(m: Main, d: Dictionary, a: Array, z: Array, wooden: bool) -> void:
	if m.has_meta("night"):
		return
	var g: Game = App.game
	var ids: Callable = func(l: Array) -> Array: return l.map(func(x: Dictionary) -> int: return int(x["id"]))
	g.s["live"] = {"bout": d["id"], "a": ids.call(a), "z": ids.call(z), "wooden": wooden}
	App.save()
	var b: Battle = Bout.battle(g, d, a, z, wooden)
	_play(m, b, 0, false, {"level": Venue.mine(g), "name": Venue.NAMES[Venue.mine(g) - 1], "note": "نبرد تمرینی در خانه"}, func(dead: Array) -> Callable:
		g.s.erase("live")
		var out: Dictionary = Bout.apply(g, d, b, dead)
		return func() -> void: _result(m, b, 0, dead, out, d["id"] == "own"))


## The game was shut in the middle of a fight (a call, an empty battery, a clever owner):
## the gate opens again for the same people.
static func resume(m: Main) -> void:
	var g: Game = App.game
	var l: Dictionary = g.s["live"]
	var again: Callable
	if l.has("pair"):
		var pair: Array = l["pair"]
		if g.my_pair() != pair or g.is_played(pair) or not Field.can_field(g):
			g.s.erase("live")
			return
		again = func() -> void: _open(m, pair, false)
	else:
		var who: Callable = func(ids: Array) -> Array: return ids.map(func(id: int) -> Dictionary: return g.glad(id)).filter(func(x: Dictionary) -> bool: return not x.is_empty())
		var ds: Array = Bout.list().filter(func(d: Dictionary) -> bool: return d["id"] == l["bout"])
		var a: Array = who.call(l["a"])
		var z: Array = who.call(l["z"])
		if ds.is_empty() or Bout.done_today(g) or a.is_empty() or l["bout"] == "own" and z.is_empty():
			g.s.erase("live")
			return
		again = func() -> void: _bout(m, ds[0], a, z, l["wooden"])
	var box: VBoxContainer = m.pop("نبرد نیمه‌کاره", Callable(), false)
	box.add_child(_emblem("sword", true))
	box.add_child(UI.wrap("بازی وسط نبرد بسته شد. مردم هنوز روی سکوها نشسته‌اند و همان بچه‌ها پشت دروازه‌اند. نبرد از اول شروع می‌شود.", 24))
	box.add_child(UI.button("دروازه را باز کنید", func() -> void:
		m.close()
		again.call(), "gold", 30, "sword"))


static func _open(m: Main, pair: Array, watching: bool) -> void:
	if m.has_meta("night"):
		return
	var g: Game = App.game
	if not watching:
		g.s["live"] = {"pair": pair.duplicate()}
		App.save()
	var b: Battle = Field.make_battle(g, pair)
	var kept: Dictionary = {} if watching else Coach.keep(b)
	var me: int = maxi(0, pair.find(0))
	var v: Dictionary = Venue.of(g, pair)
	v["note"] = "%d تماشاگر، خانه‌ی خودت" % Venue.people(g, pair) if v["side"] == 1 else "مهمان هستی؛ مردم طرف آن‌ها هستند" if v["side"] == -1 else ""
	v["timed"] = not watching and not Clock.is_free(g)
	_play(m, b, me, watching, v, func(dead: Array) -> Callable:
		if not watching:
			g.s.erase("live")
		var out: Dictionary = Field.apply_battle(g, pair, b, dead)
		return func() -> void:
			if watching:
				m.refresh()
				m.toast("«%s» برنده شد." % b.teams[b.winner]["name"])
			else:
				_result(m, b, me, dead, out, false, kept))


## Shows a fight and lets the crowd vote. done(dead) writes the result and returns what to show afterwards.
static func _play(m: Main, b: Battle, me: int, watching: bool, place: Dictionary, done: Callable) -> void:
	m._frame.visible = false
	var g: Game = App.game
	var s: BattleScreen = BattleScreen.open(b, me, int(g.s["league"]), watching, place)
	s.closed.connect(func(_r: Dictionary) -> void:
		var fallen: Array = [] if watching else b.units.filter(func(u: Battle.Unit) -> bool: return int(b.teams[u.side]["id"]) == Game.ME and Field.death_risk(g, b, u) > 0)
		var mercy: Dictionary = {} if fallen.is_empty() else await s.vote(g, fallen)
		var dead: Array = Field.verdict(g, b, mercy)
		var lost: Array = fallen.filter(func(u: Battle.Unit) -> bool: return u.i in dead).map(func(u: Battle.Unit) -> Dictionary: return _memory(g, u.g))
		var after: Callable = done.call(dead)
		App.save()                          # written before anybody sees it: fate cannot be switched off
		if not fallen.is_empty():
			await s.reveal(fallen, dead)
		m._frame.visible = true
		s.queue_free()
		_farewell(m, lost, after))
	m.add_child(s)


## What is said at the pyre; taken before the bonds are gone.
static func _memory(g: Game, x: Dictionary) -> Dictionary:
	var friend: String = ""
	var most: int = 49
	for o: Dictionary in g.s["glads"]:
		if o != x and Bonds.of(g, x["id"], o["id"]) > most:
			most = Bonds.of(g, x["id"], o["id"])
			friend = o["name"]
	return {"g": x.duplicate(true), "friend": friend}


static func _farewell(m: Main, lost: Array, after: Callable) -> void:
	if lost.is_empty():
		after.call()
		return
	var g: Game = App.game
	var x: Dictionary = lost[0]["g"]
	var box: VBoxContainer = m.pop("وداع", func() -> void: _farewell(m, lost.slice(1), after))
	var pt: Control = UI.portrait(x, 250, UI.GOLD)
	pt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pt.modulate = Color(0.86, 0.78, 0.72)
	box.add_child(pt)
	var words: Array = ["«بگو ایستاده مردم.»", "«شن گرم بود...»", "«سهم نانم را بدهید به بچه‌ها.»", "«صدایشان را شنیدی؟ اسمم را می‌گفتند.»"]
	for k: Array in [["joker", "«حداقل دیگر آشپزی سرآشپز را نمی‌خورم.»"], ["poet", "«شعرم نیمه‌کاره ماند. تو تمامش کن.»"], ["proud", "«هیچ‌کس نگفت التماس کردم. یادت باشد.»"], ["coward", "«دیدی؟ این بار فرار نکردم.»"], ["glutton", "«شام چی بود امشب؟»"], ["devoted", "«پشت سرم... همه سالم‌اند؟»"]]:
		if Glad.has(x, k[0]):
			words = [k[1]]
	var lines: Array = [[Glad.full_name(x), 38, UI.GOLD, UI.TITLE], ["%d ساله، %s" % [x["age"], DB.c()["classes"][x["cls"]]["name"]], 21, UI.MUTED, UI.TEXT], [words[int(x["id"]) % words.size()], 27, UI.SAND, UI.BOLD]]
	if Grudge.now(g).get("vid", -1) == x["id"]:
		lines.append(["کار %s بود، از «%s». این اسم یادمان می‌ماند." % [Grudge.now(g)["name"], Bots.find(g, int(Grudge.now(g)["team"])).get("name", "؟")], 23, Color("ff8a68"), UI.BOLD])
	if lost[0]["friend"] != "":
		lines.append(["%s کنارش نشسته و از جایش بلند نمی‌شود." % lost[0]["friend"], 21, UI.SAND, UI.TEXT])
	for q: Array in lines:
		var l: Label = UI.wrap(q[0], q[1], q[2], q[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(l)
	var f: HFlowContainer = UI.flow(8)
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	for t: String in ["%d برد" % x["wins"], "%d حریف زمین‌خورده" % x["kills"], "%d جای زخم" % x["scars"]]:
		f.add_child(UI.chip(t, UI.PANEL_2, UI.SAND, 21))
	box.add_child(f)
	var cost: int = Roster.funeral_cost(g)
	var big: Button = UI.button("آتش بزرگ و سکوت همه‌ی مدرسه: %d" % cost, func() -> void:
		Roster.funeral(g, x)
		App.save()
		App.sfx("horn", -8.0, 0.8)
		m.close()
		m.toast("شعله تا صبح روشن ماند. بچه‌ها دیدند که فراموششان نمی‌کنی."), "gold", 24, "coin")
	big.disabled = int(g.s["coins"]) < cost
	box.add_child(big)
	box.add_child(UI.button("وداع ساده", m.close, "dark", 24))


static func _result(m: Main, b: Battle, me: int, dead: Array, out: Dictionary, own: bool, kept: Dictionary = {}) -> void:
	App.save()
	var win: bool = out["win"]
	App.sfx("win" if win or own else "lose", -4.0)
	var title: String = "تمرین تمام شد" if own else "پیروزی!" if win else "شکست"
	if out.has("cleared") and not own and not win and int(out["cleared"]) > 0:
		title = "برگشتند، با دست پر"
	var box: VBoxContainer = m.pop(title, func() -> void:
		m.refresh()
		if m.tab == "home":
			surprise(m))
	box.add_child(_emblem("dummy" if own else "laurel" if win else "skull", win or own))
	if win and not own:
		Fx.burst(m, Vector2(m.size.x / 2.0, m.size.y * 0.42), 90)
	if int(out["coins"]) > 0 or out.has("gems"):
		var mr: HBoxContainer = UI.row(24)
		mr.alignment = BoxContainer.ALIGNMENT_CENTER
		mr.add_child(UI.money(int(out["coins"]), "coin", 34))
		if out.has("gems"):
			mr.add_child(UI.money(int(out["gems"]), "gem", 34))
		box.add_child(mr)
	if not own and not out.has("cleared"):
		box.add_child(_score(b, me))
	if not kept.is_empty():
		var tr: HBoxContainer = UI.row(12)
		tr.alignment = BoxContainer.ALIGNMENT_CENTER
		tr.add_child(UI.icon(Tactic.icon(b.tac_first[me]), 72))
		var tv: int = Tactic.versus(b.tac_first[me], b.tac_first[1 - me])
		tr.add_child(UI.bright(["تاکتیک آن‌ها بهتر بود", "تاکتیک‌ها برابر بود", "تاکتیک تو بهتر بود"][tv + 1], 23, [Color("ff9a80"), UI.SAND, Color("a8dc78")][tv + 1]))
		tr.add_child(UI.icon(Tactic.icon(b.tac_first[1 - me]), 72))
		box.add_child(tr)
		box.add_child(CoachPage.button(m, kept, b, me))
	if out.has("cleared") and not own:
		box.add_child(UI.wrap("%d دسته از %d دسته از پا افتاد." % [out["cleared"], out["total"]], 24, UI.SAND, UI.BOLD))
	var best: Battle.Unit = null
	for u: Battle.Unit in b.units:
		if not u.g.has("beast") and (not best or u.dealt + (120.0 if u.side == b.winner else 0.0) > best.dealt + (120.0 if best.side == b.winner else 0.0)):
			best = u
	if best and b.units.size() > 2:
		box.add_child(_hero("بهترین میدان", best.g, "از «%s»، ضربه %d" % [b.teams[best.side]["name"], int(best.dealt)]))
	for u: Battle.Unit in b.units:
		if int(b.teams[u.side]["id"]) != Game.ME:
			continue
		var gone: bool = u.i in dead
		var p: PanelContainer = UI.panel(UI.PANEL_2, 12)
		var r: HBoxContainer = UI.row(12)
		var pt: Control = UI.portrait(u.g, 84)
		if gone:
			pt.modulate = Color(0.35, 0.3, 0.3)
		r.add_child(pt)
		var c: VBoxContainer = UI.col(2)
		UI.grow(c)
		c.add_child(UI.label(Glad.full_name(u.g), 25, UI.SAND, UI.BOLD))
		var how: String = "روی شن ماند. یادش گرامی." if gone else "مردم بخشیدندش." if u.i in dead or u.out == "down" else "تسلیم شد." if u.out == "yield" else "سرپا ماند."
		c.add_child(UI.wrap(how, 21, UI.RED.lightened(0.3) if gone else UI.MUTED))
		r.add_child(c)
		r.add_child(UI.label("ضربه %d" % int(u.dealt), 21, UI.GOLD, UI.BOLD))
		p.add_child(r)
		box.add_child(p)
	if not out["notes"].is_empty():
		var np: PanelContainer = UI.plate("panel", 14)
		var nc: VBoxContainer = UI.col(8)
		for n: String in out["notes"]:
			nc.add_child(UI.wrap(n, 21, UI.SAND))
			if n != out["notes"].back():
				nc.add_child(_line())
		np.add_child(nc)
		box.add_child(np)
	box.add_child(UI.button("برگشت به مدرسه", m.close, "gold"))


static func _line() -> Control:
	var c: ColorRect = ColorRect.new()
	c.color = Color(1.0, 0.85, 0.6, 0.10)
	c.custom_minimum_size.y = 2
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


## Both schools and how many of each were still standing.
static func _score(b: Battle, me: int) -> Control:
	var r: HBoxContainer = UI.row(10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	var up: Array[int] = [0, 0]
	for u: Battle.Unit in b.units:
		up[u.side] += int(u.out == "")
	for side: int in [me, 1 - me]:
		var c: VBoxContainer = UI.grow(UI.col(2))
		var id: int = int(b.teams[side]["id"])
		var cr: Control = Crest.make(Crest.mine() if side == me else Crest.of(str(b.teams[side]["name"])), 84)
		cr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		c.add_child(cr)
		var n: Label = UI.bright(b.teams[side]["name"], 21, UI.GOLD if id == Game.ME else UI.SAND)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n.clip_text = true
		c.add_child(n)
		r.add_child(c)
		if side == me:
			var s: HBoxContainer = UI.row(14)
			for q: Array in [[str(up[me]), 58, UI.GOLD if up[me] > up[1 - me] else UI.SAND], [":", 44, UI.MUTED], [str(up[1 - me]), 58, UI.GOLD if up[me] < up[1 - me] else UI.SAND]]:
				s.add_child(UI.bright(q[0], q[1], q[2], UI.TITLE))
			var v: VBoxContainer = UI.col(-8)
			v.add_child(s)
			var l: Label = UI.label("سرپا", 18, UI.MUTED)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(l)
			r.add_child(v)
	return r


static func _end(m: Main) -> void:
	var g: Game = App.game
	if m.has_meta("night") or not m._frame.visible:
		return
	m.set_meta("night", true)
	var dark: ColorRect = ColorRect.new()            # night falls while the others fight, one bout a frame
	dark.color = Color(0.03, 0.02, 0.05, 0.0)
	dark.mouse_filter = Control.MOUSE_FILTER_STOP
	m.add_child(UI.full(dark))
	m.create_tween().tween_property(dark, "color:a", 0.75, 0.25)
	var nights: int = maxi(1, Clock.behind(g))
	for k: int in nights:
		for p: Array in g.today().duplicate():
			if not (0 in p) and not g.is_played(p):
				await m.get_tree().process_frame
				Field.play_pair(g, p)
		await m.get_tree().process_frame
		Night.end_day(g)
		g.s["real"] = int(g.s.get("real", Clock.today())) + 1
	dark.queue_free()
	m.remove_meta("night")
	g.s.erase("away")
	App.save()
	var after: Callable = func() -> void: m.go("home")
	if not g.s["season_end"].is_empty():
		var e: Dictionary = g.s["season_end"]
		g.s["season_end"] = {}
		after = func() -> void: _season(m, e)
	if g.s.has("cup_won"):
		var w: Dictionary = g.s["cup_won"]
		g.s.erase("cup_won")
		var then: Callable = after
		after = func() -> void: _cup_won(m, w, then)
	var box: VBoxContainer = m.pop("شب روز %d" % (int(g.s["day"]) - 1), after)
	if nights > 1:
		box.add_child(UI.wrap("%d روز نبودی. مدرسه بدون تو چرخید و هر روز جنگید." % nights, 24, UI.GOLD, UI.BOLD))
	_night(g, box)
	if g.s["season_end"].is_empty() and int(g.s["sday"]) > 1:
		box.add_child(_tomorrow(g))
	box.add_child(UI.button("صبح شد", m.close, "gold"))


## The day in three heaps: the purse, the people (one card each), the school.
static func _night(g: Game, box: VBoxContainer) -> void:
	var days: Array = g.s["books"]["days"]
	var by: int = int(days.back()[1]) - int(days[-2][1]) if days.size() > 1 else 0
	var purse: Array = []
	var school: Array = []
	var people: Dictionary = {}
	for r: Dictionary in g.s["report"]:
		var x: Dictionary = g.glad(int(r.get("who", 0)))
		if not x.is_empty():
			people[int(x["id"])] = people.get(int(x["id"]), []) + [r]
		elif r["i"] == "coin":
			purse.append(r)
		else:
			school.append(r)
	var p: PanelContainer = UI.plate("panel_gold", 16)
	var c: VBoxContainer = UI.col(6)
	var h: HBoxContainer = UI.row(12)
	h.add_child(UI.icon("moon", 76))
	var v: VBoxContainer = UI.grow(UI.col(-4))
	v.add_child(UI.label("خزانه، نسبت به دیشب", 20, Color("d3b78e")))
	v.add_child(UI.bright("%s%d سکه" % ["+" if by > 0 else "−" if by < 0 else "", absi(by)], 36, Color("a8dc78") if by >= 0 else Color("ff9a80"), UI.TITLE))
	h.add_child(v)
	c.add_child(h)
	for r: Dictionary in purse:
		c.add_child(UI.wrap(r["t"], 20, Color("e8d3a8")))
	p.add_child(c)
	box.add_child(p)
	if not school.is_empty():
		box.add_child(Main.title("مدرسه"))
		var sp: PanelContainer = UI.plate("panel", 14)
		var sc: VBoxContainer = UI.col(8)
		for r: Dictionary in school:
			var q: HBoxContainer = UI.row(12)
			q.add_child(UI.icon(r["i"], 40))
			var l: Label = UI.wrap(r["t"], 21)
			l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			q.add_child(l)
			sc.add_child(q)
			if r != school.back():
				sc.add_child(_line())
		sp.add_child(sc)
		box.add_child(sp)
	if not people.is_empty():
		box.add_child(Main.title("آدم‌ها"))
	for id: int in people:
		var bad: bool = people[id].any(func(r: Dictionary) -> bool: return r["i"] == "skull")
		var pp: PanelContainer = UI.plate("panel", 10, Color("c4452f") if bad else Color.TRANSPARENT)
		var q: HBoxContainer = UI.row(12)
		q.add_child(UI.portrait(g.glad(id), 74))
		var l: VBoxContainer = UI.grow(UI.col(2))
		l.alignment = BoxContainer.ALIGNMENT_CENTER
		for r: Dictionary in people[id]:
			var w: HBoxContainer = UI.row(8)
			w.add_child(UI.wrap(r["t"], 21))
			w.add_child(UI.icon(r["i"], 30))
			l.add_child(w)
		q.add_child(l)
		pp.add_child(q)
		box.add_child(pp)


## What waits in the morning: the rival, the sky, and who is in no shape for it.
static func _tomorrow(g: Game) -> Control:
	var pair: Array = g.my_pair()
	var p: PanelContainer = UI.plate("panel_red", 14)
	var c: VBoxContainer = UI.col(8)
	p.add_child(c)
	c.add_child(UI.label("فردا", 21, UI.GOLD, UI.BOLD))
	if not pair.is_empty():
		var foe: Dictionary = g.party(pair[1 - pair.find(0)])
		var h: HBoxContainer = UI.row(14)
		h.add_child(LeaguePage.badge(foe, 92))
		var v: VBoxContainer = UI.col(0)
		UI.grow(v)
		v.add_child(UI.wrap(foe["name"], 26, UI.SAND, UI.BOLD))
		v.add_child(UI.label("جام حذفی، تک‌به‌تک" if g.is_cup() else "نبرد لیگ، %d به %d" % [g.size_today(), g.size_today()], 20, UI.MUTED))
		h.add_child(v)
		c.add_child(h)
	if Fate.sky(g) != "clear":
		c.add_child(_sky(g))
	var tired: Array = g.s["glads"].filter(func(x: Dictionary) -> bool: return int(x["energy"]) < 35 and x["injury"].is_empty()).map(func(x: Dictionary) -> String: return x["name"])
	var hurt: Array = g.s["glads"].filter(func(x: Dictionary) -> bool: return not x["injury"].is_empty()).map(func(x: Dictionary) -> String: return "%s (%d روز)" % [x["name"], x["injury"]["days"]])
	for q: Array in [["خسته: ", tired, "bolt"], ["زخمی: ", hurt, "medicine"]]:
		if not q[1].is_empty():
			var r: HBoxContainer = UI.row(10)
			r.add_child(UI.icon(q[2], 34))
			r.add_child(UI.wrap(q[0] + "، ".join(q[1]), 21, UI.SAND))
			c.add_child(r)
	return p


## A big picture with turning rays behind it.
static func _emblem(icon: String, good: bool, league: int = 0) -> Control:
	var h: Control = Control.new()
	h.custom_minimum_size.y = 220
	var ray: ColorRect = Fx.rays(Color(1.0, 0.75, 0.25, 0.9) if good else Color(0.8, 0.12, 0.06, 0.7), 0)
	var ic: TextureRect = UI.cup(league, 0) if league > 0 else UI.icon(icon, 0)
	for x: Array in [[ray, 190], [ic, 88]]:
		h.add_child(x[0])
		x[0].set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		x[0].offset_left = -x[1]
		x[0].offset_right = x[1]
		x[0].offset_top = -x[1]
		x[0].offset_bottom = x[1]
	Fx.pulse(ic, 1.05, 0.9)
	return h


static func _cup_won(m: Main, w: Dictionary, then: Callable) -> void:
	App.sfx("win", -3.0)
	App.sfx("cheer", -6.0)
	var box: VBoxContainer = m.pop("جام مال ماست!", then)
	box.add_child(_emblem("trophy", true, int(w["league"])))
	Fx.burst(m, Vector2(m.size.x / 2.0, m.size.y * 0.4), 140)
	var t: Label = Fx.title("قهرمان جام %s" % DB.c()["leagues"][int(w["league"]) - 1]["place"], 42)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	for q: Array in [["مردم نام مدرسه‌ات را تا دم دروازه‌ی شهر فریاد زدند.", UI.SAND], ["جایزه: %s" % w["item"], UI.GOLD], ["۱۵+ شهرت", UI.GOLD]]:
		var l: Label = UI.wrap(q[0], 24, q[1], UI.BOLD)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(l)
	box.add_child(UI.button("بگذارش روی تاقچه", m.close, "gold", 28))


## The season is over: what it brought, who carried it, who stayed on the sand.
static func _season(m: Main, e: Dictionary) -> void:
	var g: Game = App.game
	var up: int = int(e["old"]) - int(e["new"])
	var good: bool = int(e["rank"]) <= 3 or up > 0
	App.sfx("win" if int(e["rank"]) <= 5 else "lose", -4.0)
	var box: VBoxContainer = m.pop("پایان فصل %d" % e["season"], func() -> void: m.go("home"))
	box.add_child(_emblem("trophy" if int(e["rank"]) == 1 else "laurel" if good else "skull" if up < 0 else "league", good or up == 0, int(e["old"]) if int(e["rank"]) == 1 else 0))
	if good:
		Fx.burst(m, Vector2(m.size.x / 2.0, m.size.y * 0.3), 120)
	var t: Label = Fx.title("قهرمان لیگ!" if int(e["rank"]) == 1 else "جایگاه %d از ۱۰" % e["rank"], 46)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	var ln: String = DB.c()["leagues"][int(e["new"]) - 1]["name"]
	var w: Label = UI.wrap("به %s صعود کردی! حریف‌ها قوی‌ترند، جایزه‌ها هم بزرگ‌ترند." % ln if up > 0 else "به %s سقوط کردی. دوباره می‌سازیمش." % ln if up < 0 else "در %s ماندی." % ln, 25, UI.GREEN if up > 0 else UI.SAND, UI.BOLD)
	w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(w)
	var r: HBoxContainer = UI.row(24)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_child(UI.money(int(e["coins"]), "coin", 34))
	r.add_child(UI.money(int(e["gems"]), "gem", 34))
	box.add_child(r)
	if e.has("aim"):
		var ap: PanelContainer = UI.plate("panel_gold" if e["aim"]["ok"] else "panel_red", 14)
		var ar: HBoxContainer = UI.row(12)
		ar.add_child(UI.icon("laurel" if e["aim"]["ok"] else "news", 60))
		var av: VBoxContainer = UI.grow(UI.col(0))
		av.add_child(UI.wrap("خواسته‌ی شهر: %s" % e["aim"]["text"], 21, UI.SAND, UI.BOLD))
		av.add_child(UI.wrap("انجام شد! %+d سکه، +%d الماس" % [e["aim"]["coins"], e["aim"]["gems"]] if e["aim"]["ok"] else "نشد. %s" % ("%d سکه جریمه و کمی از شهرتت." % -int(e["aim"]["coins"]) if int(e["aim"]["coins"]) < 0 else "این بار بخشیدند."), 20, UI.SAND))
		ar.add_child(av)
		ap.add_child(ar)
		box.add_child(ap)
	if e.has("top"):
		var f: HFlowContainer = UI.flow(8)
		f.alignment = FlowContainer.ALIGNMENT_CENTER
		for x: String in ["%d برد، %d باخت" % [e["w"], e["l"]], "جام: جایگاه %d" % e["cup"], "رودررو با %s: %d به %d" % [Fate.rival(g)["owner"], Fate.rival(g)["won"], Fate.rival(g)["lost"]]]:
			f.add_child(UI.chip(x))
		box.add_child(f)
		var tb: PanelContainer = UI.plate("panel", 12)
		var tc: VBoxContainer = UI.col(6)
		for i: int in e["top"].size():
			var x: Dictionary = e["top"][i]
			var h: HBoxContainer = UI.row(12)
			h.add_child(UI.bright(str(i + 1), 28, [UI.GOLD, Color("c9c9cf"), Color("c98a52")][i], UI.TITLE))
			h.add_child(LeaguePage.badge(x, 58))
			h.add_child(UI.grow(UI.label(x["name"], 23, UI.GOLD if int(x["id"]) == Game.ME else UI.SAND, UI.BOLD)))
			h.add_child(UI.label("%d امتیاز" % x["pts"], 20, UI.MUTED))
			tc.add_child(h)
		tb.add_child(tc)
		box.add_child(tb)
		var star: Dictionary = g.glad(int(e["star"].get("id", 0)))
		if not star.is_empty() and int(e["star"]["wins"]) > 0:
			box.add_child(_hero("مرد فصل" if not star["woman"] else "زن فصل", star, "%d برد در این فصل" % e["star"]["wins"]))
		if not e["fell"].is_empty():
			box.add_child(UI.wrap("روی شن ماندند: %s" % "، ".join(e["fell"]), 21, UI.MUTED))
	box.add_child(UI.button("فصل تازه", m.close, "gold", 30))


static func _hero(head: String, g: Dictionary, note: String) -> Control:
	var bp: PanelContainer = UI.plate("panel_gold", 12)
	var br: HBoxContainer = UI.row(14)
	br.add_child(UI.portrait(g, 104, UI.GOLD))
	var bc: VBoxContainer = UI.col(0)
	UI.grow(bc)
	bc.add_child(UI.bright(head, 21, UI.GOLD))
	bc.add_child(UI.bright(g["name"], 31, UI.SAND, UI.TITLE))
	bc.add_child(UI.label(note, 20, Color("e8c98c"), UI.BOLD))
	br.add_child(bc)
	br.add_child(UI.icon("star", 66))
	bp.add_child(br)
	return bp

