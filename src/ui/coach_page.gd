class_name CoachPage
extends RefCounted
## The coach's review of a fight.


## The button under a result: how many reviews are left, or the way to more.
static func button(m: Main, k: Dictionary, b: Battle, me: int) -> Button:
	var g: Game = App.game
	var n: int = int(g.s["bag"]["scroll"])
	var bt: Button = UI.button("چرا %s؟ تحلیل مربی (%d)" % ["بردی" if b.winner == me else "باختی", n], Callable(), "green", 25, "scroll")
	var me_id: int = bt.get_instance_id()
	bt.pressed.connect(func() -> void:
		if b.has_meta("read"):
			open(m, k, b, me)
		elif Coach.open(g):
			b.set_meta("read", true)
			App.save()
			bt.text = Fa.digits("دوباره دیدن تحلیل")
			open(m, k, b, me)
		else:
			RoadPage.store(m, ["coach_10", "coach_40"], "طومار تحلیل نداری. در مسیر رایگان راه افتخار ماهی تا سه تا هست.", func() -> void:
				var again: Button = instance_from_id(me_id)       # the sheet with the button may be closed by now
				if again:
					again.text = Fa.digits("چرا %s؟ تحلیل مربی (%d)" % ["بردی" if b.winner == me else "باختی", g.s["bag"]["scroll"]])))
	return bt


static func open(m: Main, k: Dictionary, b: Battle, me: int) -> void:
	var box: VBoxContainer = m.pop("تحلیل مربی")
	var won: bool = b.winner == me
	var h: HBoxContainer = UI.row(16)
	h.add_child(UI.portrait({"face": "@trainer", "name": "م"}, 150, UI.GOLD))
	var tl: Label = UI.wrap("", 25, UI.SAND, UI.BOLD)
	h.add_child(UI.grow(tl))
	box.add_child(h)
	tl.text = "«خوب جنگیدیم. حالا بگذار بگویم چرا.»" if won else "«بنشین. می‌گویم کجا از دستمان رفت.»"
	if b.flow.size() > 2:
		var p: PanelContainer = UI.plate("panel", 14)
		var c: VBoxContainer = UI.col(4)
		c.add_child(UI.label("چه کسی جلو بود", 24, UI.GOLD, UI.TITLE))
		c.add_child(UI.label("بالای خط تو جلویی، پایین خط آن‌ها", 18, UI.MUTED))
		var s: float = 1.0 if me == 0 else -1.0
		var v: Array = [0.0] + b.flow.map(func(x: float) -> float: return x * s)
		var turn: Array = Coach.turn(b, me)
		c.add_child(Chart.line(v, 210, true, func(i: int) -> String: return "ثانیه‌ی %d: %s" % [i, "برابر" if absf(v[i]) < 0.02 else "%d٪ %s" % [roundi(absf(v[i]) * 100.0), "تو جلو" if v[i] > 0.0 else "آن‌ها جلو"]], [[turn[0], "نقطه‌ی چرخش"]] if not turn.is_empty() else []))
		p.add_child(c)
		box.add_child(p)
	for x: Dictionary in Coach.reasons(k, b, me):
		var p: PanelContainer = UI.plate("panel", 12)
		(p.get_theme_stylebox("panel") as Plate).wash = Card.GREEN if x["good"] else Card.WINE
		var r: HBoxContainer = UI.row(14)
		r.add_child(UI.icon(x["icon"], 66))
		var v: VBoxContainer = UI.grow(UI.col(0))
		v.add_child(UI.bright(("+ " if x["good"] else "− ") + x["head"], 25, Color.WHITE, UI.TITLE))
		v.add_child(UI.wrap(x["text"], 20, Color("eadbc0")))
		r.add_child(v)
		p.add_child(r)
		box.add_child(p)
	_compare(box, b, me)
	_again(m, box, k, b, me)


static func _compare(box: VBoxContainer, b: Battle, me: int) -> void:
	var p: PanelContainer = UI.plate("panel", 14)
	var c: VBoxContainer = UI.col(6)
	c.add_child(UI.label("عددهای نبرد", 24, UI.GOLD, UI.TITLE))
	var hd: HBoxContainer = UI.row(8)
	for q: Array in [["تو", UI.GOLD], ["", UI.SAND], ["آن‌ها", Color("ff9a80")]]:
		var l: Label = UI.label(q[0], 20, q[1], UI.BOLD)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hd.add_child(UI.grow(l))
	c.add_child(hd)
	var t: Array = b.tally
	var dealt: Callable = func(s: int) -> int:
		var v: float = 0.0
		for u: Battle.Unit in b.units:
			v += u.dealt if u.side == s else 0.0
		return int(v)
	for k: Array in [["ضربه‌ی نشسته", func(s: int) -> int: return int(t[s].get("hit", 0)) + int(t[s].get("crit", 0))], ["ضربه‌ی سنگین", func(s: int) -> int: return int(t[s].get("crit", 0))], ["آسیب", dealt],
		["دفاع", func(s: int) -> int: return int(t[s].get("block", 0))], ["جاخالی", func(s: int) -> int: return int(t[s].get("dodge", 0))]]:
		var r: HBoxContainer = UI.row(8)
		var a: int = k[1].call(me)
		var z: int = k[1].call(1 - me)
		for q: Array in [[str(a), UI.GOLD if a > z else UI.SAND], [k[0], UI.MUTED], [str(z), Color("ff9a80") if z > a else UI.SAND]]:
			var l: Label = UI.label(q[0], 22, q[1], UI.BOLD)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			r.add_child(UI.grow(l))
		c.add_child(r)
	p.add_child(c)
	box.add_child(p)


## The same people fight again and again with each tactic, one bout a frame.
static func _again(m: Main, box: VBoxContainer, k: Dictionary, b: Battle, me: int) -> void:
	var p: PanelContainer = UI.plate("panel_gold", 14)
	var c: VBoxContainer = UI.col(8)
	c.add_child(UI.label("اگر تاکتیک دیگری می‌آوردی", 24, UI.GOLD, UI.TITLE))
	c.add_child(UI.wrap("همین آدم‌ها با هر تاکتیک %d بار در ذهن من جنگیدند؛ آن‌ها با «%s»." % [Coach.TRIES, Tactic.name(b.tac_first[1 - me])], 19, UI.SAND))
	var bars: Dictionary = {}
	for id: String in Tactic.RING:
		var r: HBoxContainer = UI.row(10)
		r.add_child(UI.icon(Tactic.icon(id), 44))
		var n: Label = UI.label(Tactic.name(id), 20, UI.SAND, UI.BOLD)
		n.custom_minimum_size.x = 116
		r.add_child(n)
		var br: ProgressBar = UI.bar(0.0, Color("c28c28"), 16)
		r.add_child(UI.grow(br))
		var l: Label = UI.label("...", 21, UI.SAND, UI.BOLD)
		l.custom_minimum_size.x = 62
		r.add_child(l)
		c.add_child(r)
		bars[id] = [br, l]
	p.add_child(c)
	box.add_child(p)
	var say: Label = UI.wrap("مربی دارد فکر می‌کند...", 23, UI.SAND, UI.BOLD)
	box.add_child(say)
	box.add_child(UI.button("فهمیدم", m.close, "gold", 28))
	var odds: Dictionary = b.get_meta("odds", {})
	var wins: Array = [0]
	var tree: SceneTree = m.get_tree()           # the screen may be gone before the thought is finished
	for id: String in Tactic.RING:
		if not odds.has(id):
			wins[0] = 0                          # thought out beside the screen, so that nothing stutters
			var task: int = WorkerThreadPool.add_task(func() -> void:
				for i: int in Coach.TRIES:
					wins[0] += int(Coach.again(k, me, id, i)))
			while not WorkerThreadPool.is_task_completed(task):
				await tree.process_frame
				if is_instance_valid(say):
					bars[id][0].value = float(wins[0]) / Coach.TRIES
			WorkerThreadPool.wait_for_task_completion(task)
			odds[id] = int(wins[0]) * 100 / Coach.TRIES
			b.set_meta("odds", odds)
			if not is_instance_valid(say):
				return
		bars[id][0].value = odds[id] / 100.0
		bars[id][1].text = Fa.digits("%d٪" % odds[id])
	b.set_meta("odds", odds)
	say.text = Fa.digits(Coach.advice(k, b, me, odds))
