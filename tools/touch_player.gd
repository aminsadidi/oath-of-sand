extends Node
## Plays the real game from the first launch with real touches on the screen, through real days (the clock is made up), shuts the game
## and comes back. Reports buttons that do not answer, texts that do not fit, raw texts, missing pictures and broken rules.
## godot --path . res://tools/touch_player.tscn -- <seed> <seconds> [picture folder]

const RULES: GDScript = preload("res://tools/rules.gd")


class Bridge extends RefCounted:     ## a phone that lets everything happen
	func bells(_a: Object, l: String) -> void: assert(JSON.parse_string(l) is Array)
	func here(_a: Object, _is: bool) -> void: pass
	func may(_a: Object) -> bool: return randf() < 0.5
	func ask(_a: Object) -> void: pass
	func send(_a: Object, _path: String, _kind: String, _head: String, _text: String) -> bool: return randf() < 0.8


var _m: Main
var _seen: Dictionary = {}           ## what was touched, how often
var _said: Dictionary = {}
var _n: int = 0
var _start: int = 0
var _acts: int = 0                   ## touches since the last jump of the clock
var _dir: String = ""
var _nodes: Array = []
var _last: String = "  "
var _at: Vector2
var _drags: int = 0
var _done: String = ""
var _fast: int = 30                  ## touches a day


func _ready() -> void:
	get_tree().root.min_size = Vector2i.ZERO
	var a: PackedStringArray = OS.get_cmdline_user_args()
	seed(int(a[0]))
	_dir = a[2] if a.size() > 2 else ""
	App.wipe()
	App.device.bridge = Bridge.new()
	App.sound = int(a[0]) % 2 == 0
	_fast = [12, 30, 60][int(a[0]) % 3]
	Clock.at = 20000 * Clock.DAY - Clock.EAST + (7 + int(a[0]) % 14) * 3600
	var c: Timer = Timer.new()
	c.timeout.connect(func() -> void: Clock.at += 1)
	add_child(c)
	c.start(1.0)
	if DisplayServer.get_name() == "headless":        # no window: the size comes from the call
		var z: PackedStringArray = a[3].split("x")
		get_window().size = Vector2i(int(z[0]), int(z[1]))
	_start = Time.get_ticks_msec()
	var old: int = int(a[4]) if a.size() > 4 else 0
	if old > 0:                          # a school with a past: many days, much money, everything unlocked bit by bit
		var g0: Game = Game.start("مدرسه‌ی کهنه", 3, 2, int(a[0]))
		App.game = g0
		for k: int in old:
			for pr: Array in g0.today().duplicate():
				if not g0.is_played(pr):
					Field.play_pair(g0, pr)
			Night.end_day(g0)
			if k % 40 == 0:
				await get_tree().process_frame
		g0.s["coins"] = 60000
		g0.s["gems"] = 900
		Clock.begin(g0)
		App.save()
		App.game = null
	await _boot()
	while Time.get_ticks_msec() - _start < int(a[1]) * 1000:
		await _step()
	var g: Game = App.game
	print("END drags %d, touches %d, different %d, day %d, season %d, league %d, nodes %s, orphans %d" % [_drags, _n, _seen.size(), g.s["day"] if g else 0, g.s["season"] if g else 0, g.s["league"] if g else 0, _nodes, Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
	for i: int in Node.get_orphan_node_ids():
		var o: Node = instance_from_id(i)
		if o is Control and o.get_parent() == null:
			var tx: Array = o.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
			print("STRAY %s «%s» %s" % [o.get_class(), o.text if o is Button else "", str(tx).left(80)])
	get_tree().quit()


func _boot() -> void:
	_m = load("res://src/ui/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(_m)     # where the phone has it
	await _wait(0.8)


func _wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


func _tell(kind: String, what: String) -> void:
	var k: String = kind + what
	_said[k] = int(_said.get(k, 0)) + 1
	if int(_said[k]) == 1:
		print(kind, " ", what)
		if _dir != "":
			get_viewport().get_texture().get_image().save_png("%s/%s_%03d.png" % [_dir, kind, _said.size()])


func _layer() -> Control:
	for c: Node in _m.get_children():
		if c is BattleScreen and not c.is_queued_for_deletion():
			return c._sheet if is_instance_valid(c._sheet) and not c._sheet.is_queued_for_deletion() else c
	return _m._pops.back() if not _m._pops.is_empty() else _m._frame


func _step() -> void:
	await get_tree().process_frame
	if _m.has_meta("night"):
		await _wait(0.1)
		return
	var top: Control = _layer()
	var fight: bool = top is BattleScreen or not _m._frame.visible
	Engine.time_scale = 3.0 if fight else 1.0
	var key: String = "%s %s %d" % [_m.tab, top.get_instance_id(), _n / 6]
	if key != _last:                       # something new on the screen: let it settle, then look at it
		if key.get_slice(" ", 1) != _last.get_slice(" ", 1) or key.get_slice(" ", 0) != _last.get_slice(" ", 0):
			await _wait(0.45)
		_last = key
		if not is_instance_valid(top):
			return
		_look(top)
	if not fight and App.game and _m._pops.is_empty():
		if _acts > _fast or randf() < 0.01:
			await _later()
			return
	if randf() < 0.05:
		if App.game:                      # before the first school it would leave the game
			_m.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
		await _wait(0.1)
		return
	if randf() < 0.02:
		get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_PAUSED)
		Clock.at += randi_range(5, 4000)
		get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_RESUMED)
		await _wait(1.1)
		return
	if fight and randf() < 0.006 or not fight and App.game and randf() < 0.012:
		await _die()
		return
	if not fight and randf() < 0.12:
		await _drag(top)
		return
	var l: Array = _things(top)
	if fight and randf() < 0.75:
		await _wait(0.15)
		return
	if l.is_empty():
		await _wait(0.2)
		return
	# what was touched least comes first; the pop-up is left now and then so that nothing holds us for ever
	l.shuffle()
	l.sort_custom(func(x: Control, y: Control) -> bool: return int(_seen.get(_name(x), 0)) < int(_seen.get(_name(y), 0)))
	var it: Control = l[0] if randf() < 0.7 else l.pick_random()
	if it is LineEdit:
		it.text = ["لودوس نور", "یک نام خیلی خیلی دراز", "آ ب"].pick_random()
	if OS.has_environment("TRACE"):
		print("T %d ms fps %d pops %d layer %s touch %s rect %s" % [Time.get_ticks_msec() - _start, Engine.get_frames_per_second(), _m._pops.size(), top.get_class(), _name(it), it.get_global_rect()])
	await _touch(it, top)


func _things(top: Control) -> Array:
	var l: Array = []
	for c: Node in top.find_children("*", "Control", true, false):
		var k: Control = c
		if not k.is_visible_in_tree() or k.is_queued_for_deletion() or k.modulate.a < 0.05:
			continue
		if k is BaseButton and not k.disabled or k.has_meta("tap") or k is LineEdit:
			if k.has_meta("tap") or k is LineEdit or k.pressed.get_connections().size() > 0:
				if not (k is Button and (k.text == "خروج از بازی" or k.text.begins_with("پاک کن"))):
					l.append(k)
	return l


func _name(c: Control) -> String:
	if not is_instance_valid(c):
		return "?"
	var t: String = c.text if c is Button else ""
	if t == "":
		for x: Node in c.find_children("*", "Label", true, false):
			if (x as Label).text != "":
				t = x.text
				break
	var r: RegEx = RegEx.create_from_string("[۰-۹]+")
	return "%s:%s:%s" % [_m.tab, c.get_class(), r.sub(t, "#", true).left(40)]


func _touch(c: Control, top: Control, again: bool = false) -> void:
	var sc: Node = c.get_parent()
	while sc and not (sc is ScrollContainer):
		sc = sc.get_parent()
	if sc:
		(sc as ScrollContainer).ensure_control_visible(c)
		await get_tree().process_frame
		await get_tree().process_frame
	if not is_instance_valid(c) or not c.is_visible_in_tree():
		return
	var r: Rect2 = c.get_global_rect()
	var full: Vector2 = r.size
	if sc:
		r = r.intersection((sc as Control).get_global_rect())
	var w: Vector2 = get_viewport().get_visible_rect().size
	var who: String = _name(c)
	_seen[who] = int(_seen.get(who, 0)) + 1
	if r.size.x < 8 or r.size.y < 8 or not Rect2(Vector2.ZERO, w).has_point(r.get_center()):
		_tell("OFFSCREEN", "%s at %s of %s" % [who, r, w])
		return
	if minf(full.x, full.y) < 44 and not (c is LineEdit):
		_tell("SMALL", "%s %s" % [who, r.size])
	_done = who
	var hit: Array = [false]
	var on: Callable = func(_x: Variant = null) -> void: hit[0] = true
	if c is BaseButton:
		c.pressed.connect(on)
	else:
		c.gui_input.connect(on)
	_finger(r.get_center(), true)
	await get_tree().process_frame
	await get_tree().process_frame
	_finger(r.get_center(), false)
	await get_tree().process_frame
	await get_tree().process_frame
	if randf() < 0.15:
		_finger(r.get_center(), true)
		_finger(r.get_center(), false)
		await get_tree().process_frame
		for ww: String in (RULES.broken(App.game) if App.game else PackedStringArray()):
			if ww != "rival with less than five people":        # the dead are replaced at night
				_tell("RULE", ww + " after touching twice " + who)
	_n += 1
	_acts += 1
	if is_instance_valid(c) and not c.is_queued_for_deletion() and not _m.has_meta("night") and not hit[0] and is_instance_valid(top) and _layer() == top:
		if not again:                    # something passed over it, perhaps; a dead button stays dead
			await _wait(0.6)
			if is_instance_valid(c) and is_instance_valid(top) and _layer() == top:
				await _touch(c, top, true)
			return
		var by: Control = get_viewport().gui_get_hovered_control()
		_tell("DEAD", "%s rect %s under %s" % [who, r, (str(by.get_class()) + " " + str(by.get_path()).right(70)) if by else "nothing"])
	await get_tree().process_frame


func _finger(at: Vector2, down: bool) -> void:
	_at = get_viewport().get_final_transform() * at
	var e: InputEventScreenTouch = InputEventScreenTouch.new()
	e.pressed = down
	e.position = _at
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## Drags a list upwards, wherever the finger happens to fall.
func _drag(top: Control) -> void:
	var l: Array = top.find_children("*", "ScrollContainer", true, false).filter(func(s: ScrollContainer) -> bool:
		return s.is_visible_in_tree() and s.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED and s.get_v_scroll_bar().max_value > s.size.y + 260.0)
	if l.is_empty():
		return
	var s: ScrollContainer = l.back()
	s.scroll_vertical = 0
	await get_tree().process_frame
	var a: Rect2 = s.get_global_rect()
	var at: Vector2 = Vector2(randf_range(a.position.x + 30, a.end.x - 30), randf_range(a.position.y + a.size.y * 0.5, a.end.y - 20))
	var pops: int = _m._pops.size()
	_finger(at, true)
	await get_tree().process_frame
	var under: Control = get_viewport().gui_get_hovered_control()
	var who: String = ("%s %s" % [under.get_class(), _name(under)]) if under else "nothing"
	for k: int in 8:
		var e: InputEventScreenDrag = InputEventScreenDrag.new()
		at.y -= 26.0
		e.position = get_viewport().get_final_transform() * at
		e.relative = e.position - _at
		_at = e.position
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await get_tree().process_frame
	var moved: int = s.scroll_vertical if is_instance_valid(s) else 999
	_finger(at, false)
	_drags += 1
	await _wait(0.1)
	if moved < 60:
		_tell("NOSCROLL", "finger on %s" % who)
	if _m._pops.size() != pops:
		_tell("DRAGTAP", "a drag opened or closed something: " + who)


## Time passes: the hour of the fight, the next morning, some days away, or the phone kills the game.
func _later() -> void:
	_acts = 0
	var g: Game = App.game
	for w: String in RULES.broken(g):
		_tell("RULE", w)
	_nodes.append(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
	if Clock.phase(g) == "wait":
		Clock.at += maxi(0, Clock.left(g, g.my_pair()) - 1) + (400 if randf() < 0.2 else 0)
	elif Clock.phase(g) != "free" or randf() < 0.3:
		Clock.at += Clock.night(g) + randi_range(1, 60000) + (Clock.DAY * randi_range(1, 4) if randf() < 0.12 else 0)
	else:                                  # the first day: go and fight
		if Field.can_field(g):
			FightFlow.open(_m, g.my_pair(), false)
		else:
			Clock.at += Clock.night(g) + 60
	await _wait(1.5)


## The phone kills the game without a word. What the player saw must still be there.
func _die() -> void:
	var g: Game = App.game
	var was: Dictionary = bytes_to_var(var_to_bytes(g.to_save()))
	if _m.has_meta("night"):
		return
	_m.free()
	App.game = null
	await get_tree().process_frame
	if not App.load_save():
		_tell("RULE", "the save did not come back")
		return
	var now: Dictionary = bytes_to_var(var_to_bytes(App.game.to_save()))
	for k: Variant in was:
		if var_to_bytes(was[k]) != var_to_bytes(now.get(k)):
			if was[k] is Dictionary and now.get(k) is Dictionary:
				for q: Variant in was[k]:
					if var_to_bytes(was[k][q]) != var_to_bytes(now[k].get(q)):
						if q != "cheer" and k != "books":
							_tell("LOST", "%s.%s after %s" % [k, q, _done])
			else:
				_tell("LOST", "%s after %s" % [k, _done])
	await _boot()


# ------------------------------------------------------------------ what a careful eye would see

func _look(top: Control) -> void:
	var w: Vector2 = get_viewport().get_visible_rect().size
	for c: Node in top.find_children("*", "Control", true, false):
		var k: Control = c
		if not k.is_visible_in_tree() or k.modulate.a < 0.05:
			continue
		if k is Label or k is Button:
			var t: String = k.text
			if t == "":
				continue
			for bad: String in ["%", "{", "}", "null", "Null", "<", "[", "]", "()"]:
				if t.contains(bad) and t != "OATH OF SAND":
					_tell("RAW", "«%s» in %s" % [t.left(80), _m.tab])
			for ch: String in t:
				var u: int = ch.unicode_at(0)
				if App.game and App.game.s.has("world") and App.game.s["world"]["bots"].any(func(b: Dictionary) -> bool: return t.contains(str(b.get("owner", "~")))):
					break                   # nicknames of owners may be Latin
				if _m.tab != "" and (t.contains("CC") or t.contains("OFL") or t.contains("MIT") or t.contains("sketchfab") or t.contains("Delapouite")):
					break
				if (u >= 48 and u <= 57) or (u >= 65 and u <= 90 and t != "OATH OF SAND") or (u >= 97 and u <= 122):
					_tell("LATIN", "«%s» in %s" % [t.left(80), _m.tab])
					break
		if k is Label and k.text != "":
			var f: Font = k.get_theme_font("font")
			var need: float = f.get_string_size(k.text, HORIZONTAL_ALIGNMENT_LEFT, -1, k.get_theme_font_size("font_size")).x
			if k.autowrap_mode == TextServer.AUTOWRAP_OFF and k.clip_text and need > k.size.x + 2 and k.size.x > 4:
				_tell("CUT", "«%s» %d of %d in %s" % [k.text.left(60), k.size.x, need, _m.tab])
			var r: Rect2 = k.get_global_rect()
			if k.autowrap_mode == TextServer.AUTOWRAP_OFF and need < r.size.x:
				r = r.grow_individual((need - r.size.x) / 2, 0, (need - r.size.x) / 2, 0) if k.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else r
			if (r.position.x < -3 or r.end.x > w.x + 3) and k.get_global_transform().get_scale().x == 1.0 and not (top is BattleScreen):
				_tell("OUT", "«%s» x %d..%d of %d in %s" % [k.text.left(60), r.position.x, r.end.x, w.x, _m.tab])
		if k is TextureRect and k.texture == null and k.size.x > 8:
			_tell("NOPIC", str(k.get_path()).right(90))
