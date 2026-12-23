class_name HomePage
extends RefCounted
## Today: guide, event, own fight, other fights to watch, end of the day.

const STYLES: Array = [["def", "محتاط"], ["bal", "متعادل"], ["aggr", "بی‌پروا"]]
const TARGETS: Array = [["near", "نزدیک‌ترین"], ["weak", "ضعیف‌ترین"], ["strong", "قوی‌ترین"]]
const YIELDS: Array = [[0, "تا آخر"], [15, "نزدیک مرگ"], [35, "زودتر"]]
const ROWS: Array = [["front", "جلو"], ["back", "عقب"]]


static func build(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	_guide(m, box)
	if not g.s["event"].is_empty():
		_event(m, box)
	_fight(m, box)
	_bouts(m, box)
	_others(m, box)
	box.add_child(UI.button("پایان روز", func() -> void:
		if not g.my_pair().is_empty() and not g.is_played(g.my_pair()):
			m.ask("هنوز نجنگیده‌ای", "اگر روز را تمام کنی، تیمت بدون دستورهای تو می‌جنگد.", "باشد، تمامش کن", func() -> void: _end(m))
		else:
			_end(m), "dark", 28, "clock"))
	box.add_child(Main.title("روزنامه‌ی میدان"))
	for n: Dictionary in g.s["news"].slice(0, 5):
		box.add_child(UI.wrap("روز %d: %s" % [n["day"], n["t"]], 21, UI.MUTED))


static func _guide(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var i: int = g.s["tut"]
	if i >= Game.STEPS.size():
		return
	var p: PanelContainer = UI.panel(Color("3d2f14"), 16, UI.GOLD.darkened(0.3))
	var r: HBoxContainer = UI.row(12)
	var c: VBoxContainer = UI.col(2)
	UI.grow(c)
	c.add_child(UI.label("قدم %d از %d" % [i + 1, Game.STEPS.size()], 19, UI.GOLD, UI.BOLD))
	c.add_child(UI.wrap(Game.STEPS[i][0], 24, UI.SAND, UI.BOLD))
	r.add_child(c)
	var b: Button
	if g.step_done():
		b = UI.button("+۲۵ سکه", func() -> void:
			g.claim_step()
			App.sfx("coins")
			m.refresh(), "gold", 23)
	else:
		b = UI.button("برو", func() -> void: m.go(Game.STEPS[i][1]), "dark", 23)
	b.custom_minimum_size = Vector2(140, 64)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.add_child(b)
	p.add_child(r)
	box.add_child(p)


static func _event(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var e: Dictionary = g.event_def()
	var p: PanelContainer = UI.panel(Color("33211a"), 18, UI.RED)
	var c: VBoxContainer = UI.col(12)
	var pic: String = "res://assets/art/events/%s.webp" % e.get("art", "")
	if ResourceLoader.exists(pic):
		var t: TextureRect = TextureRect.new()
		t.texture = load(pic)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.custom_minimum_size.y = 240
		c.add_child(t)
	c.add_child(UI.label(e["title"], 32, UI.GOLD, UI.TITLE))
	c.add_child(UI.wrap(g.event_text(e["text"]), 24))
	for i: int in e["choices"].size():
		var cost: int = g.event_cost(i)
		var t: String = g.event_text(e["choices"][i]["t"]) + (" (%d سکه)" % cost if cost > 0 else "")
		var b: Button = UI.button(t, func() -> void:
			var lines: Array = g.choose_event(i)
			var d: VBoxContainer = m.pop(e["title"], m.refresh)
			for k: int in lines.size():
				d.add_child(UI.wrap(lines[k], 25 if k == 0 else 22, UI.SAND if k == 0 else UI.GOLD))
			d.add_child(UI.button("ادامه", m.close, "gold")), "dark", 24)
		b.disabled = cost > int(g.s["coins"])
		c.add_child(b)
	p.add_child(c)
	box.add_child(p)


static func versus(n: int) -> String:
	return "تک‌به‌تک" if n == 1 else "%d به %d" % [n, n]


static func _fight(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var pair: Array = g.my_pair()
	var p: PanelContainer = UI.panel(UI.PANEL, 18, UI.GOLD.darkened(0.25))
	var c: VBoxContainer = UI.col(14)
	p.add_child(c)
	box.add_child(p)
	var foe: Dictionary = g.party(pair[1 - pair.find(0)])
	c.add_child(Main.title("جام: %s" % Cup.title(g) if g.is_cup() else "نبرد لیگ", "%s، ساعت %d" % [versus(g.size_today()), g.hour_of(pair)]))
	if g.is_played(pair):
		var r: Dictionary = g.s["played"].filter(func(x: Dictionary) -> bool: return x["pair"] == pair)[0]
		var won: bool = pair[r["winner"]] == 0
		var t: String = "امروز انصراف دادی. تا سه روز مردم هو می‌کنند." if r.get("quit", false) else ("«%s» را شکست دادی!" if won else "به «%s» باختی. فردا روز دیگری است.") % foe["name"]
		c.add_child(UI.wrap(t, 26, UI.GREEN if won else UI.MUTED, UI.BOLD))
		return
	var r: HBoxContainer = UI.row(10)
	r.add_child(_side(g.side_team(0), "" if g.is_cup() else "جایگاه %d" % g.rank_of(Game.ME)))
	var vs: Label = UI.label("×", 40, UI.RED, UI.TITLE)
	r.add_child(vs)
	r.add_child(_side(g.side_team(pair[1 - pair.find(0)]), "" if g.is_cup() else "جایگاه %d" % g.rank_of(int(foe["id"]))))
	c.add_child(r)
	if g.is_cup():
		c.add_child(UI.wrap("فقط یک نفر می‌فرستی. برای مرحله‌ی بعد می‌توانی کس دیگری را بفرستی.", 21, UI.MUTED))
	var b: HBoxContainer = UI.row(10)
	if g.can_field():
		var go: Button = UI.button("برو به میدان", func() -> void: _tactics(m, pair), "gold", 32, "sword")
		go.size_flags_stretch_ratio = 2.6
		b.add_child(UI.grow(go))
	else:
		c.add_child(UI.wrap("هیچ‌کس سرپا نیست که بجنگد.", 23, UI.RED.lightened(0.3)))
	b.add_child(UI.grow(UI.button("انصراف", func() -> void: _quit(m), "dark", 22)))
	c.add_child(b)


static func _quit(m: Main) -> void:
	var g: Game = App.game
	var last: String = "\nاین سومین انصراف فصل است: آخر فصل حتماً سقوط می‌کنی!" if int(g.s.get("quits", 0)) == 2 else "\nسه انصراف در یک فصل یعنی سقوط."
	m.ask("به میدان نروی؟", "کسی زخمی نمی‌شود، ولی این باخت حساب می‌شود و:\n• شهرت مدرسه ۱۴ تا می‌افتد\n• روحیه‌ی همه ۱۴ و وفاداری همه ۷ تا کم می‌شود\n• محبوبیت همه ۴ تا کم می‌شود\n• %d سکه جریمه می‌دهی\n• تا سه روز مردم هو می‌کنند%s" % [g.quit_fine(), last], "انصراف می‌دهم", func() -> void:
		g.give_up()
		App.save()
		m.refresh(), "red")


static func _side(t: Dictionary, note: String) -> Control:
	var c: VBoxContainer = UI.col(6)
	UI.grow(c)
	var n: Label = UI.label(t["name"], 24, UI.SAND, UI.BOLD)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.clip_text = true
	c.add_child(n)
	var r: HBoxContainer = UI.row(6)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	var pw: int = 0
	var n2: int = t["glads"].size()
	for g: Dictionary in t["glads"]:
		r.add_child(UI.portrait(g, 150 if n2 == 1 else 118 if n2 == 2 else 88 if n2 == 3 else (296 - n2 * 6) / n2))
		pw += Glad.power(g)
	c.add_child(r)
	var l: Label = UI.label(("%s   قدرت %d" % [note, pw / maxi(1, n2)]).strip_edges(), 19, UI.MUTED)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(l)
	return c


static func _others(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	var l: Array = g.today().filter(func(p: Array) -> bool: return not (0 in p))
	if l.is_empty():
		return
	box.add_child(Main.title("نبردهای دیگر امروز", "تماشا کن"))
	for p: Array in l:
		var pn: PanelContainer = UI.panel(UI.PANEL, 12)
		var r: HBoxContainer = UI.row(10)
		var a: String = g.party(p[0])["name"]
		var b: String = g.party(p[1])["name"]
		var t: Label = UI.wrap("%s × %s" % [a, b], 23, UI.SAND, UI.BOLD)
		r.add_child(t)
		if g.is_played(p):
			var w: Dictionary = g.s["played"].filter(func(x: Dictionary) -> bool: return x["pair"] == p)[0]
			r.add_child(UI.label("برد %s" % (a if w["winner"] == 0 else b), 20, UI.MUTED))
		else:
			var bt: Button = UI.button("تماشا", func() -> void: _open(m, p, true), "dark", 21, "eye")
			bt.custom_minimum_size = Vector2(150, 58)
			r.add_child(bt)
		pn.add_child(r)
		box.add_child(pn)


# ------------------------------------------------------------------ before the fight

static func _tactics(m: Main, pair: Array) -> void:
	var g: Game = App.game
	var box: VBoxContainer = m.pop("ترکیب و دستورها", m.refresh)
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(box)
		g.fix_lineup()
		var few: int = g.size_today() - g.sent().size()
		if few > 0:
			box.add_child(UI.wrap("%d نفر کمتر می‌فرستی. حریف کامل می‌آید و هیچ امتیازی هم به تو نمی‌دهند." % few, 21, UI.RED.lightened(0.3)))
		for i: int in g.s["lineup"].size():
			if int(g.s["lineup"][i]) == 0:
				box.add_child(UI.button("جای خالی؛ یکی را بفرست", func() -> void: _swap(m, i, draw[0]), "dark", 24, "plus"))
				continue
			var x: Dictionary = g.glad(g.s["lineup"][i])
			var p: PanelContainer = UI.panel(UI.PANEL_2, 12)
			var c: VBoxContainer = UI.col(8)
			var h: HBoxContainer = UI.row(10)
			h.add_child(UI.portrait(x, 76))
			var tx: VBoxContainer = UI.col(0)
			UI.grow(tx)
			tx.add_child(UI.label(x["name"], 26, UI.SAND, UI.BOLD))
			tx.add_child(UI.label("%s   قدرت %d   انرژی %d" % [DB.c()["classes"][x["cls"]]["name"], Glad.power(x), x["energy"]], 19, UI.MUTED))
			h.add_child(tx)
			var sw: Button = UI.button("عوضش کن", func() -> void: _swap(m, i, draw[0]), "dark", 20)
			sw.custom_minimum_size = Vector2(130, 58)
			h.add_child(sw)
			c.add_child(h)
			var o: Dictionary = g.s["orders"][i]
			var r: HBoxContainer = UI.row(8)
			for k: Array in [["style", STYLES, "شیوه"], ["target", TARGETS, "هدف"], ["yield", YIELDS, "تسلیم"], ["row", ROWS, "جا"]]:
				r.add_child(UI.grow(_cycle(o, k[0], k[1], k[2], draw[0])))
			c.add_child(r)
			p.add_child(c)
			box.add_child(p)
		box.add_child(UI.button("شروع نبرد", func() -> void:
			m.close()
			_open(m, pair, false), "gold", 32, "sword"))
	draw[0].call()


static func _cycle(o: Dictionary, key: String, list: Array, name: String, redraw: Callable) -> Control:
	var at: int = 0
	for i: int in list.size():
		if o[key] == list[i][0]:
			at = i
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.box(UI.PANEL, 10, UI.LINE, 8))
	var c: VBoxContainer = UI.col(0)
	for t: Array in [[name, 16, UI.MUTED, UI.TEXT], [list[at][1], 20, UI.GOLD, UI.BOLD]]:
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
			g.s["lineup"][i] = x["id"]
			m.close()))
	if b.get_child_count() == 0:
		b.add_child(UI.wrap("نیمکت خالی است؛ کس دیگری نمی‌تواند بجنگد.", 23, UI.MUTED))


# ------------------------------------------------------------------ training bouts

static func _bouts(m: Main, box: VBoxContainer) -> void:
	var g: Game = App.game
	box.add_child(Main.title("نبرد تمرینی", "امروز انجام شد" if Bout.done_today(g) else "روزی یک بار"))
	for d: Dictionary in Bout.list():
		var on: bool = Bout.open(g, d)
		var p: PanelContainer = UI.panel(UI.PANEL if on else UI.PANEL.darkened(0.25), 14)
		var r: HBoxContainer = UI.row(12)
		var c: VBoxContainer = UI.col(3)
		UI.grow(c)
		c.add_child(UI.label(d["name"], 26, UI.SAND if on else UI.MUTED, UI.BOLD))
		c.add_child(UI.wrap(d["desc"] if on else "با %d شهرت باز می‌شود (الان %d)." % [d["fame"], g.s["fame"]], 20, UI.MUTED))
		if on:
			c.add_child(UI.label(d["note"], 20, UI.GOLD))
		r.add_child(c)
		if on and not Bout.done_today(g):
			var b: Button = UI.button("آماده شو", func() -> void: _prepare(m, d), "dark", 21)
			b.custom_minimum_size = Vector2(150, 64)
			b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			r.add_child(b)
		elif not on:
			r.add_child(UI.icon("lock", 34))
		p.add_child(r)
		box.add_child(p)
		if not on:                       # only the next locked one is shown
			break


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
			card.add_theme_stylebox_override("panel", UI.box(UI.PANEL_2 if at >= 0 else UI.PANEL, 16, UI.GOLD if at == 0 else UI.RED if at == 1 else UI.LINE, 12, 4 if at >= 0 else 2))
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
			var b: Battle = Bout.battle(g, d, picked[0], picked[1], wooden[0])
			_play(m, b, 0, false, func(mercy: Dictionary) -> void:
				var dead: Array = g.verdict(b, mercy)
				_result(m, b, 0, dead, Bout.apply(g, d, b, dead), own)), "gold", 30, "sword")
		go.disabled = picked[0].is_empty() or own and picked[1].is_empty()
		box.add_child(go)
	draw[0].call()


# ------------------------------------------------------------------ the fight and after

static func _open(m: Main, pair: Array, watching: bool) -> void:
	var g: Game = App.game
	var b: Battle = g.make_battle(pair)
	var me: int = maxi(0, pair.find(0))
	_play(m, b, me, watching, func(mercy: Dictionary) -> void:
		var dead: Array = g.verdict(b, mercy)
		var out: Dictionary = g.apply_battle(pair, b, dead)
		if watching:
			App.save()
			m.refresh()
			m.toast("«%s» برنده شد." % b.teams[b.winner]["name"])
		else:
			_result(m, b, me, dead, out, false))


## Shows a fight, lets the crowd vote and calls done(mercy).
static func _play(m: Main, b: Battle, me: int, watching: bool, done: Callable) -> void:
	m._frame.visible = false
	var s: BattleScreen = BattleScreen.open(b, me, int(App.game.s["league"]), watching)
	s.closed.connect(func(_r: Dictionary) -> void:
		m._frame.visible = true
		s.queue_free()
		if watching:
			done.call({})
		else:
			_verdict(m, b, me, done))
	m.add_child(s)


## The crowd decides about the fallen. Begging takes a little of the danger away.
static func _verdict(m: Main, b: Battle, me: int, done: Callable) -> void:
	var g: Game = App.game
	var fallen: Array = b.units.filter(func(u: Battle.Unit) -> bool: return int(b.teams[u.side]["id"]) == Game.ME and g.death_risk(b, u) > 0)
	if fallen.is_empty():
		done.call({})
		return
	var mercy: Dictionary = {}
	var left: Array = [12]
	var box: VBoxContainer = m.pop("مردم رأی می‌دهند", Callable(), false)
	var draw: Array = [Callable()]
	draw[0] = func() -> void:
		UI.clear(box)
		box.add_child(UI.wrap("انگشت شست بالا یا پایین؟ از مردم بخواه ببخشندشان. %d بار دیگر می‌توانی فریاد بزنی." % left[0], 23, UI.MUTED))
		for u: Battle.Unit in fallen:
			var risk: int = g.death_risk(b, u, int(mercy.get(u.i, 0)))
			var p: PanelContainer = UI.panel(UI.PANEL_2, 14)
			var r: HBoxContainer = UI.row(12)
			r.add_child(UI.portrait(u.g, 110))
			var c: VBoxContainer = UI.col(6)
			UI.grow(c)
			c.add_child(UI.label(Glad.full_name(u.g), 26, UI.SAND, UI.BOLD))
			c.add_child(UI.label("خطر مرگ: %d٪" % risk, 24, UI.RED.lightened(0.35), UI.BOLD))
			c.add_child(UI.bar(risk / 45.0, UI.RED, 12))
			r.add_child(c)
			var bt: Button = UI.button("ببخشید!", func() -> void:
				left[0] -= 1
				mercy[u.i] = mini(10, int(mercy.get(u.i, 0)) + 1)
				draw[0].call(), "gold", 24)
			bt.custom_minimum_size.x = 150
			bt.disabled = left[0] <= 0 or int(mercy.get(u.i, 0)) >= 10
			r.add_child(bt)
			p.add_child(r)
			box.add_child(p)
		box.add_child(UI.button("سرنوشت معلوم شود", func() -> void:
			m.close()
			done.call(mercy), "dark", 28))
	draw[0].call()


static func _result(m: Main, b: Battle, me: int, dead: Array, out: Dictionary, own: bool) -> void:
	App.save()
	var win: bool = out["win"]
	App.sfx("win" if win or own else "lose", -4.0)
	var title: String = "تمرین تمام شد" if own else "پیروزی!" if win else "شکست"
	if out.has("cleared") and not own and not win and int(out["cleared"]) > 0:
		title = "برگشتند، با دست پر"
	var box: VBoxContainer = m.pop(title, m.refresh)
	if int(out["coins"]) > 0 or out.has("gems"):
		var mr: HBoxContainer = UI.row(24)
		mr.add_child(UI.money(int(out["coins"]), "coin", 34))
		if out.has("gems"):
			mr.add_child(UI.money(int(out["gems"]), "gem", 34))
		box.add_child(mr)
	if out.has("cleared") and not own:
		box.add_child(UI.wrap("%d دسته از %d دسته از پا افتاد." % [out["cleared"], out["total"]], 24, UI.SAND, UI.BOLD))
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
	for n: String in out["notes"]:
		box.add_child(UI.wrap("• " + n, 21, UI.SAND))
	box.add_child(UI.button("برگشت به مدرسه", m.close, "gold"))


static func _end(m: Main) -> void:
	var g: Game = App.game
	g.end_day()
	App.save()
	var after: Callable = func() -> void: m.go("home")
	if not g.s["season_end"].is_empty():
		var e: Dictionary = g.s["season_end"]
		g.s["season_end"] = {}
		after = func() -> void: _season(m, e)
	var box: VBoxContainer = m.pop("شب روز %d" % (int(g.s["day"]) - 1), after)
	for r: Dictionary in g.s["report"]:
		var h: HBoxContainer = UI.row(12)
		h.add_child(UI.icon(r["i"], 30))
		h.add_child(UI.wrap(r["t"], 22))
		box.add_child(h)
	box.add_child(UI.button("صبح شد", m.close, "gold"))


static func _season(m: Main, e: Dictionary) -> void:
	App.sfx("win" if int(e["rank"]) <= 5 else "lose", -4.0)
	var box: VBoxContainer = m.pop("پایان فصل %d" % e["season"], func() -> void: m.go("home"))
	box.add_child(UI.label("جایگاه %d از ۱۰" % e["rank"], 44, UI.SAND, UI.TITLE))
	var up: int = int(e["old"]) - int(e["new"])
	var ln: String = DB.c()["leagues"][int(e["new"]) - 1]["name"]
	box.add_child(UI.wrap("به %s صعود کردی! حریف‌ها قوی‌ترند، جایزه‌ها هم بزرگ‌ترند." % ln if up > 0 else "به %s سقوط کردی. دوباره می‌سازیمش." % ln if up < 0 else "در %s ماندی." % ln, 25, UI.GREEN if up > 0 else UI.MUTED, UI.BOLD))
	box.add_child(UI.wrap("قهرمان: «%s»" % e["champion"], 23))
	var r: HBoxContainer = UI.row(24)
	r.add_child(UI.money(int(e["coins"]), "coin", 30))
	r.add_child(UI.money(int(e["gems"]), "gem", 30))
	box.add_child(r)
	box.add_child(UI.button("فصل تازه", m.close, "gold"))
