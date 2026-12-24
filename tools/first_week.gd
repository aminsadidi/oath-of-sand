extends SceneTree
## Share (percent) of new schools that win each day of their first two seasons (same careful free player as season_sim). -- <players> <seed>

func _init() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var sim: GDScript = load("res://tools/season_sim.gd")
	var w: PackedInt32Array = []
	w.resize(Game.DAYS * 2)
	for p: int in int(a[0]):
		var g: Game = Game.start("x", 0, 0, int(a[1]) + p)
		for d: int in Game.DAYS * 2:
			var pair: Array = g.my_pair()
			sim.call("play", g)
			Field.play_pair(g, pair)
			if g.s["played"].any(func(r: Dictionary) -> bool: return r["pair"] == pair and pair[r["winner"]] == 0):
				w[d] += 1
			Night.end_day(g)
	print(Array(w).map(func(v: int) -> int: return v * 100 / int(a[0])))
	quit()
