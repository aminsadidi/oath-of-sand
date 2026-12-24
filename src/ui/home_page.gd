class_name HomePage
extends RefCounted
## The home screen: medals over the living yard, today's fight, and the letter that waits for an answer.

## Who comes to the door with which letter.
const GUESTS: Dictionary = {
	"senator": ["", ["bribe", "fix_title", "judge", "games", "night_show", "emperor"]],
	"physician": ["پزشک", ["doctor", "fever", "sick", "crack", "herbs2", "poison"]],
	"scout": ["خبرچین", ["spy", "spy2", "plot"]],
	"trainer": ["استاد", ["oldmaster", "strike"]],
	"merchant": ["فروشنده", ["merchantdebt", "buyer"]],
}
const FACE: Array[int] = [168, 124, 86, 66, 52]          ## size of a portrait with one to five people a side
const SKY_ICON: Dictionary = {"clear": "sun", "heat": "sun", "rain": "rain", "dust": "dust"}


## The home screen: medals on both sides of the living yard, the board of today's fight below.
static func build(m: Main, hub: Control) -> void:
	var g: Game = App.game
	var top: VBoxContainer = UI.col(8)
	hub.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 14
	top.offset_right = -14
	top.offset_top = 6
	GoalView.missions(m, top)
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
		side.call(right, "news", func() -> void: event(m), "نامه", "!")
	side.call(right, "laurel", func() -> void: RoadPage.open(m), "راه افتخار", str(Road.waiting(g)) if Road.waiting(g) > 0 else "")
	side.call(right, "target", func() -> void: BoutPage.bouts(m), "تمرینی", "" if Bout.done_today(g) or Bout.ready(g).is_empty() or not Bout.list().any(func(d: Dictionary) -> bool: return Bout.open(g, d) and Bout.cost(g, d) <= int(g.s["coins"])) else "۱")
	var bet: Dictionary = Patron.now(g)
	if not bet.is_empty() and not g.is_played(g.my_pair()):
		side.call(left, "coins", func() -> void: DealPage.patron(m), "حامی", "" if bet["on"] else "!")
	if not Shady.now(g).is_empty():
		side.call(left, "moon", func() -> void: DealPage.shady(m), "بازار سیاه", "!")
	side.call(left, "eye", func() -> void: CityPage.city(m), "شهر")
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


## What the sky does to the fight; tomorrow's too, so that one can prepare.
static func sky(g: Game, ahead: int = 0) -> Control:
	var id: String = Fate.sky(g, ahead)
	var night: bool = ahead == 0 and id == "clear" and not g.my_pair().is_empty() and g.hour_of(g.my_pair()) >= 21
	var r: HBoxContainer = UI.row(8)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_child(UI.icon("moon" if night else SKY_ICON[id], 40))
	r.add_child(UI.grow(UI.wrap(
		"نبرد شبانه زیر نور مشعل" if night else "%s%s: %s" % ["فردا " if ahead > 0 else "", Fate.SKY[id][0], Fate.SKY[id][1]],
		20,
		Color("d3b78e") if id == "clear" else UI.GOLD,
		UI.BOLD
	)))
	return r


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


static func event(m: Main) -> void:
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
	event(m)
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
			c.add_child(sky(g, 1))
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
		c.add_child(sky(g))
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
	var out: Button = UI.button("انصراف", func() -> void: quit(m), "dark", 21)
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


static func quit(m: Main) -> void:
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
		f.add_child(UI.portrait(g, FACE[n2 - 1], UI.GOLD if mine else Color("c4452f")))
		pw += Glad.power(g)
	c.add_child(f)
	c.set_meta("faces", f)
	var l: Label = UI.bright(("%s   قدرت %d" % [note, pw / maxi(1, n2)]).strip_edges(), 19, Color("d3b78e"), UI.BOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(l)
	return c
