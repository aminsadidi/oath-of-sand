extends Control
## Backup, reminder and the card of a hero. -- <out dir>


class Bridge extends RefCounted:
	func bells(_a: Object, _l: String) -> void: pass
	func here(_a: Object, _is: bool) -> void: pass
	func may(_a: Object) -> bool: return false
	func ask(_a: Object) -> void: pass
	func send(_a: Object, path: String, kind: String, head: String, text: String) -> bool:
		print(path, " ", kind, " ", head, " ", text)
		return true


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_run.call_deferred()


func _shot(n: String, wait: float) -> void:
	await get_tree().create_timer(wait).timeout
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [OS.get_cmdline_user_args()[0], n])
	for b: Button in find_children("*", "Button", true, false):      # where the robot of tools/phone_play.py has to touch
		if b.is_visible_in_tree() and b.text != "":
			print(n, " ", b.text, " ", b.get_global_rect().get_center())


func _run() -> void:
	App.sound = false
	App.device.bridge = Bridge.new()
	App.device.picker = true
	App.wipe()
	var first: Main = Main.new()
	add_child(first)
	await _shot("intro", 1.0)
	first.free()
	App.game = Game.start("لودوس شیر", 7, 2, 33)
	var g: Game = App.game
	Clock.begin(g)
	var m: Main = Main.new()
	add_child(m)
	DayFlow._offer_bell(m)
	App.bell = Device.UNASKED
	g.s["free_day"] = 0
	Clock.at = Clock.today() * Clock.DAY - Clock.EAST + 3600 * 9
	DayFlow._offer_bell(m)
	await _shot("offer", 1.0)
	m.close()
	App.bell = Device.ON
	m.settings()
	await _shot("settings_muted", 0.8)
	m.close_all()
	App.bell = Device.OFF
	m.settings()
	await _shot("settings", 0.8)
	m.close_all()
	SafePage.open(m)
	await _shot("safe", 0.8)
	m.close_all()
	var names: Array = ["", "پنجه‌ی آهنین روم که هیچ‌وقت از هیچ شیری نترسید و همیشه برگشت", "قاتل شیرها"]
	for k: int in 3:
		var pair: Array = g.my_pair()
		var me: int = pair.find(0)
		var b: Battle = Field.make_battle(g, pair)
		b.run_all()
		var x: Dictionary = HeroCard.star(b, me, [])
		x["nick"] = names[k]
		if k == 1:
			x["name"] = "ماکسیمیلیانوس کوینتیلیانوس"
			g.s["school"] = "WWWWWWWWWWWWWWWWWW"
		HeroCard.open(m, x, b, me)
		await _shot("card_%d" % k, 0.8)
		var v: SubViewport = m._pops.back().find_children("*", "SubViewport", true, false)[0]
		HeroCard._send(m, v, x)
		m.close_all()
		g.s["league"] = [7, 1, 1][k]
		Night.end_day(g)
	for rnd: int in 12:                # the page after a won first fight, scrolled down as the robot does it
		App.game = Game.start("Sparta", 7, 2, rnd)
		Clock.begin(App.game)
		var pr: Array = App.game.my_pair()
		var f: Battle = Field.make_battle(App.game, pr)
		f.run_all()
		if f.winner != pr.find(0):
			continue
		FightFlow.result(m, f, pr.find(0), [], Field.apply_battle(App.game, pr, f, []), false, Coach.keep(f))
		await get_tree().create_timer(0.5).timeout
		var sc: ScrollContainer = m._pops.back().find_children("*", "ScrollContainer", true, false)[0]
		sc.scroll_vertical = 9999
		await _shot("result_%d" % rnd, 0.4)
		m.close_all()
	get_tree().quit()
