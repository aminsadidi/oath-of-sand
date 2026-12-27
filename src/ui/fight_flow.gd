class_name FightFlow
extends RefCounted
## From the gate to the result: opens a fight, lets the crowd vote, buries the dead, shows what came of it.


static func open(m: Main, pair: Array, watching: bool) -> void:
	if m.has_meta("night") or not m._frame.visible:      # one fight at a time
		return
	var g: Game = App.game
	if not watching and not Field.can_field(g):
		m.toast("هیچ‌کس سرپا نیست که بجنگد.")
		return
	if not watching:
		g.s["live"] = {"pair": pair.duplicate()}
		App.save()
	var b: Battle = Field.make_battle(g, pair)
	var kept: Dictionary = {} if watching else Coach.keep(b)
	var me: int = maxi(0, pair.find(0))
	var v: Dictionary = Venue.of(g, pair)
	v["note"] = "%d تماشاگر، خانه‌ی خودت" % Venue.people(g, pair) if v["side"] == 1 else "مهمان هستی؛ مردم طرف آن‌ها هستند" if v["side"] == -1 else ""
	v["timed"] = not watching and not Clock.is_free(g)
	play(m, b, me, watching, v, func(dead: Array) -> Callable:
		if not watching:
			g.s.erase("live")
		var out: Dictionary = Field.apply_battle(g, pair, b, dead)
		return func() -> void:
			if watching:
				m.refresh()
				m.toast("«%s» برنده شد." % b.teams[b.winner]["name"])
			else:
				result(m, b, me, dead, out, false, kept))


## Shows a fight and lets the crowd vote. done(dead) writes the result and returns what to show afterwards.
static func play(m: Main, b: Battle, me: int, watching: bool, place: Dictionary, done: Callable) -> void:
	m._frame.visible = false
	var g: Game = App.game
	var s: BattleScreen = BattleScreen.open(b, me, int(g.s["league"]), watching, place)
	s.closed.connect(func(_r: Dictionary) -> void:
		var fallen: Array = [] if watching else b.units.filter(func(u: Battle.Unit) -> bool: return int(b.teams[u.side]["id"]) == Game.ME and Field.death_risk(g, b, u) > 0)
		var mercy: Dictionary = {} if fallen.is_empty() else await s.vote(g, fallen)
		var dead: Array = Field.verdict(g, b, mercy)
		var lost: Array = fallen.filter(func(u: Battle.Unit) -> bool: return u.i in dead).map(func(u: Battle.Unit) -> Dictionary: return memory(g, u.g))
		var after: Callable = done.call(dead)
		App.save()                          # written before anybody sees it: fate cannot be switched off
		if not fallen.is_empty():
			await s.reveal(fallen, dead)
		m._frame.visible = true
		s.queue_free()
		farewell(m, lost, after))
	m.add_child(s)


## What is said at the pyre; taken before the bonds are gone.
static func memory(g: Game, x: Dictionary) -> Dictionary:
	var friend: String = ""
	var most: int = 49
	for o: Dictionary in g.s["glads"]:
		if o != x and Bonds.of(g, x["id"], o["id"]) > most:
			most = Bonds.of(g, x["id"], o["id"])
			friend = o["name"]
	return {"g": x.duplicate(true), "friend": friend}


static func farewell(m: Main, lost: Array, after: Callable) -> void:
	if lost.is_empty():
		after.call()
		return
	var g: Game = App.game
	var x: Dictionary = lost[0]["g"]
	var box: VBoxContainer = m.pop("وداع", func() -> void: farewell(m, lost.slice(1), after))
	var pt: Control = UI.portrait(x, 250, UI.GOLD)
	pt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pt.modulate = Color(0.86, 0.78, 0.72)
	box.add_child(pt)
	var words: Array = ["«بگو ایستاده مردم.»", "«شن گرم بود...»", "«سهم نانم را بدهید به بچه‌ها.»", "«صدایشان را شنیدی؟ اسمم را می‌گفتند.»"]
	for k: Array in [
		["joker", "«حداقل دیگر آشپزی سرآشپز را نمی‌خورم.»"], ["poet", "«شعرم نیمه‌کاره ماند. تو تمامش کن.»"],
		["proud", "«هیچ‌کس نگفت التماس کردم. یادت باشد.»"], ["coward", "«دیدی؟ این بار فرار نکردم.»"],
		["glutton", "«شام چی بود امشب؟»"], ["devoted", "«پشت سرم... همه سالم‌اند؟»"],
	]:
		if Glad.has(x, k[0]):
			words = [k[1]]
	var lines: Array = [
		[Glad.full_name(x), 38, UI.GOLD, UI.TITLE],
		["%d ساله، %s" % [x["age"], DB.c()["classes"][x["cls"]]["name"]], 21, UI.MUTED, UI.TEXT],
		[words[int(x["id"]) % words.size()], 27, UI.SAND, UI.BOLD],
	]
	if Grudge.now(g).get("vid", -1) == x["id"]:
		lines.append([
			"کار %s بود، از «%s». این اسم یادمان می‌ماند." % [Grudge.now(g)["name"], Bots.find(g, int(Grudge.now(g)["team"])).get("name", "؟")],
			23,
			Color("ff8a68"),
			UI.BOLD,
		])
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


static func result(m: Main, b: Battle, me: int, dead: Array, out: Dictionary, own: bool, kept: Dictionary = {}) -> void:
	App.save()
	var win: bool = out["win"]
	App.sfx("win" if win or own else "lose", -4.0)
	var title: String = "تمرین تمام شد" if own else "پیروزی!" if win else "شکست"
	if out.has("cleared") and not own and not win and int(out["cleared"]) > 0:
		title = "برگشتند، با دست پر"
	var box: VBoxContainer = m.pop(title, func() -> void:
		m.refresh()
		if m.tab == "home":
			DayFlow.surprise(m))
	box.add_child(NightView.emblem("dummy" if own else "laurel" if win else "skull", win or own))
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
		box.add_child(NightView.hero("بهترین میدان", best.g, "از «%s»، ضربه %d" % [b.teams[best.side]["name"], int(best.dealt)]))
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
				nc.add_child(line())
		np.add_child(nc)
		box.add_child(np)
	var star: Dictionary = HeroCard.star(b, me, dead) if win and not own and not out.has("cleared") else {}
	if not star.is_empty() and App.device.bridge:
		box.add_child(UI.button("کارت قهرمان برای دوستان", func() -> void: HeroCard.open(m, star, b, me), "dark", 24, "laurel"))
	box.add_child(UI.button("برگشت به مدرسه", m.close, "gold"))


static func line() -> Control:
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
			for q: Array in [
				[str(up[me]), 58, UI.GOLD if up[me] > up[1 - me] else UI.SAND],
				[":", 44, UI.MUTED],
				[str(up[1 - me]), 58, UI.GOLD if up[me] < up[1 - me] else UI.SAND],
			]:
				s.add_child(UI.bright(q[0], q[1], q[2], UI.TITLE))
			var v: VBoxContainer = UI.col(-8)
			v.add_child(s)
			var l: Label = UI.label("سرپا", 18, UI.MUTED)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.add_child(l)
			r.add_child(v)
	return r
