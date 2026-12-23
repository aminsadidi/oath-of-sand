extends SceneTree
## Share of new schools that win each day of their first two seasons (same careful free player as season_sim). -- <players> <seed>

func _init() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var sim: GDScript = load("res://tools/season_sim.gd")
	var w: PackedInt32Array = []
	w.resize(20)
	for p: int in int(a[0]):
		var g: Game = Game.start("x", 0, 0, int(a[1]) + p)
		for d: int in 20:
			var before: int = g.s["teams"][0]["w"]
			var se: int = g.s["season"]
			sim.call("play", g)
			g.end_day()
			if int(g.s["season"]) == se and int(g.s["teams"][0]["w"]) > before:
				w[d] += 1
	print(Array(w).map(func(v: int) -> int: return v * 100 / int(a[0])))
	quit()
