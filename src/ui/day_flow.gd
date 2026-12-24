class_name DayFlow
extends RefCounted
## What happens by itself: the clock beats, the hour of the fight comes, night falls, and news open one after another.

## Microseconds a frame for reckoning the fights of the others: one night passes smoothly, a long absence quickly.
const BUDGET: int = 9000
const BUDGET_LATE: int = 45000


## Once a second: nights that passed, the hour of the fight, the last warning.
static func beat(m: Main) -> void:
	var g: Game = App.game
	if not g or not g.s.has("real") or m.has_meta("night") or not m._frame.visible or (not m._pops.is_empty() and m._pops.back().get_meta("locked")):
		return
	if Clock.behind(g) > 0:
		m.close_all()
		end(m)
		return
	match Clock.phase(g):
		"wait":
			if Clock.left(g, g.my_pair()) <= 60 and int(m.get_meta("called", 0)) != int(g.s["day"]):
				m.set_meta("called", int(g.s["day"]))
				m.toast("یک دقیقه تا نبرد! همین‌جا بمان.")
		"open":
			m.close_all()
			if Field.can_field(g):
				FightFlow.open(m, g.my_pair(), false)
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
	box.add_child(NightView.emblem("laurel" if a["win"] else "skull", a["win"]))
	box.add_child(UI.wrap("کسی سرپا نبود و «%s» بی‌جنگ برد." % a["foe"] if a["forfeit"] else ("«%s» را شکست دادند." if a["win"] else "به «%s» باختند.") % a["foe"], 27, UI.GOLD if a["win"] else UI.SAND, UI.BOLD))
	if int(a["coins"]) > 0:
		box.add_child(UI.money(int(a["coins"]), "coin", 32))
	for n: String in a["notes"]:
		box.add_child(UI.wrap(n, 21, UI.SAND))
	box.add_child(UI.button("فهمیدم", m.close, "gold"))


static func end(m: Main) -> void:
	var g: Game = App.game
	if m.has_meta("night") or not m._frame.visible:
		return
	m.set_meta("night", true)
	var dark: ColorRect = ColorRect.new()            # night falls while the others fight, a little every frame
	dark.color = Color(0.03, 0.02, 0.05, 0.0)
	dark.mouse_filter = Control.MOUSE_FILTER_STOP
	m.add_child(UI.full(dark))
	m.create_tween().tween_property(dark, "color:a", 0.75, 0.25)
	var nights: int = maxi(1, Clock.behind(g))
	var budget: int = BUDGET if nights == 1 else BUDGET_LATE
	var from: int = Time.get_ticks_usec()
	for k: int in nights:
		for p: Array in g.today().duplicate():
			if not (0 in p) and not g.is_played(p):
				var b: Battle = Field.make_battle(g, p)
				b.open()
				while not b.run_on(maxi(1000, budget - (Time.get_ticks_usec() - from))):
					await m.get_tree().process_frame
					from = Time.get_ticks_usec()
				Field.apply_battle(g, p, b, Field.verdict(g, b))
		if Time.get_ticks_usec() - from > budget / 2:
			await m.get_tree().process_frame
			from = Time.get_ticks_usec()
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
		after = func() -> void: NightView.season(m, e)
	if g.s.has("cup_won"):
		var w: Dictionary = g.s["cup_won"]
		g.s.erase("cup_won")
		var then: Callable = after
		after = func() -> void: NightView.cup_won(m, w, then)
	var box: VBoxContainer = m.pop("شب روز %d" % (int(g.s["day"]) - 1), after)
	if nights > 1:
		box.add_child(UI.wrap("%d روز نبودی. مدرسه بدون تو چرخید و هر روز جنگید." % nights, 24, UI.GOLD, UI.BOLD))
	NightView.night(g, box)
	if g.s["season_end"].is_empty() and int(g.s["sday"]) > 1:
		box.add_child(NightView.tomorrow(g))
	box.add_child(UI.button("صبح شد", m.close, "gold"))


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
				level_up(m, lv))
		return
	if g.s.has("opening") and Quest.begun(g):
		g.s.erase("opening")
		m.get_tree().create_timer(0.4).timeout.connect(func() -> void:
			if m.tab == "home" and m._pops.is_empty() and m._frame.visible:
				opening(m))
		return
	var lt: Dictionary = Fate.letter(g)
	if not lt.is_empty() and m.sub.get("letter", 0) != int(g.s["day"]) and Quest.begun(g):
		m.sub["letter"] = int(g.s["day"])
		m.get_tree().create_timer(0.5).timeout.connect(func() -> void:
			if m.tab == "home" and m._pops.is_empty() and m._frame.visible:
				letter(m, lt))
		return
	if g.s["event"].is_empty() or m.sub.get("event", 0) == int(g.s["day"]) or not Quest.begun(g):
		return
	m.sub["event"] = int(g.s["day"])
	m.get_tree().create_timer(0.5).timeout.connect(func() -> void:
		if m.tab == "home" and m._pops.is_empty() and not App.game.s["event"].is_empty() and m._frame.visible:
			HomePage.event(m))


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
		again = func() -> void: FightFlow.open(m, pair, false)
	else:
		var who: Callable = func(ids: Array) -> Array: return ids.map(func(id: int) -> Dictionary: return g.glad(id)).filter(func(x: Dictionary) -> bool: return not x.is_empty())
		var ds: Array = Bout.list().filter(func(d: Dictionary) -> bool: return d["id"] == l["bout"])
		var a: Array = who.call(l["a"])
		var z: Array = who.call(l["z"])
		if ds.is_empty() or Bout.done_today(g) or a.is_empty() or l["bout"] == "own" and z.is_empty():
			g.s.erase("live")
			return
		again = func() -> void: BoutPage.bout(m, ds[0], a, z, l["wooden"])
	var box: VBoxContainer = m.pop("نبرد نیمه‌کاره", Callable(), false)
	box.add_child(NightView.emblem("sword", true))
	box.add_child(UI.wrap("بازی وسط نبرد بسته شد. مردم هنوز روی سکوها نشسته‌اند و همان بچه‌ها پشت دروازه‌اند. نبرد از اول شروع می‌شود.", 24))
	box.add_child(UI.button("دروازه را باز کنید", func() -> void:
		m.close()
		again.call(), "gold", 30, "sword"))


## The first morning of a season: the order from Rome, if there is one, and what the city wants.
static func opening(m: Main) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop("فصل %d" % g.s["season"], func() -> void: surprise(m))
	var e: String = Edict.now(g)
	if e != "":
		App.sfx("horn", -8.0)
		var p: PanelContainer = UI.plate("panel_red", 18)
		var c: VBoxContainer = UI.col(8)
		c.add_child(NightView.emblem(Edict.icon(e), true))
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
static func letter(m: Main, lt: Dictionary) -> void:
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


## The school became more famous: a coin of the new level and what is open now.
static func level_up(m: Main, lv: int) -> void:
	var g: Game = App.game
	App.sfx("win", -6.0)
	var box: VBoxContainer = m.pop("سطح تازه!", func() -> void: surprise(m))
	var h: Control = NightView.emblem("laurel", true)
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
