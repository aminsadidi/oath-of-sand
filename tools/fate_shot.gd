extends Control
## Pictures of a gladiator who is not forgiven, down to the farewell. -- <out dir>

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var out: String = OS.get_cmdline_user_args()[0]
	App.sound = false
	App.game = Game.start("لودوس شیر", 7, 2, 21)
	var g: Game = App.game
	g.s["event"] = {}
	var m: Main = Main.new()
	add_child(m)
	await get_tree().create_timer(0.6).timeout
	var b: Battle = Field.make_battle(g, g.my_pair())
	var me: int = maxi(0, g.my_pair().find(0))
	var s: BattleScreen = BattleScreen.open(b, me, 5)
	m._frame.visible = false
	m.add_child(s)
	await get_tree().create_timer(2.6).timeout
	for u: Battle.Unit in b.units:
		if u.side == me:
			u.hp = 1.0
			u.g["traits"] = ["oath"]
	s.arena.skip()
	await s.closed
	var l: Array = b.units.filter(func(u: Battle.Unit) -> bool: return u.side == me and u.out == "down").slice(0, 1)
	print("fallen ", l.size())
	var x: Dictionary = l[0].g
	for o: Dictionary in g.s["glads"]:
		if o != x:
			Bonds.add(g, x, o, 90)
			break
	s.reveal(l, l.map(func(u: Battle.Unit) -> int: return u.i))
	for t: Array in [[0.45, "f1"], [2.0, "f2"]]:
		await get_tree().create_timer(t[0]).timeout
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, t[1]])
	await get_tree().create_timer(2.0).timeout
	s.queue_free()
	m._frame.visible = true
	FightFlow.farewell(m, [FightFlow.memory(g, x)], m.refresh)
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png(out + "/f3.png")
	get_tree().quit()
