extends SceneTree
## Balance check. godot --headless --path . -s tools/battle_sim.gd -- <tier> <fights> <seed>
const ORD: Dictionary = {"target": "near", "style": "bal", "yield": 15, "row": "front"}


func _init() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var tier: int = int(a[0]) if a.size() > 0 else 1
	var n: int = int(a[1]) if a.size() > 1 else 400
	var rng: Pcg32 = Pcg32.new(int(a[2]) if a.size() > 2 else 7)
	var cls: Dictionary = {}
	var tr: Dictionary = {}
	var ab: Dictionary = {}
	var ticks: int = 0
	var down: int = 0
	var dead: int = 0
	var judged: int = 0
	var strong: Array[int] = [0, 0]
	var t0: int = Time.get_ticks_msec()
	for f: int in n:
		var t: Array = []
		var pw: Array[int] = [0, 0]
		for s: int in 2:
			var gl: Array = []
			for i: int in 3:
				var g: Dictionary = Glad.make(rng, f * 10 + s * 3 + i, tier, 2)
				gl.append(g)
				pw[s] += Glad.power(g)
			t.append({"id": s + 1, "name": "", "glads": gl, "orders": [ORD, ORD, ORD], "bonds": {}})
		var b: Battle = Battle.new(t[0], t[1], f)
		b.run_all()
		ticks += b.tick
		judged += 1 if b.round_over else 0
		if absi(pw[0] - pw[1]) * 100 > 15 * mini(pw[0], pw[1]):
			strong[1] += 1
			strong[0] += 1 if (pw[0] > pw[1]) == (b.winner == 0) else 0
		for u: Battle.Unit in b.units:
			var w: int = 1 if u.side == b.winner else 0
			down += 1 if u.out == "down" else 0
			dead += b.death_chance(u)
			for p: Array in [[cls, [u.g["cls"]]], [tr, u.g["traits"]], [ab, u.g["abil"]]]:
				for k: String in p[1]:
					var e: Array = p[0].get(k, [0, 0])
					p[0][k] = [e[0] + w, e[1] + 1]
	print("tier %d fights %d: %.0f s avg, judged %d%%, down %.2f, deaths %.2f per fight, 15%%+ stronger wins %d%% of %d, %.1f ms/fight" % [tier, n, ticks / 10.0 / n, judged * 100 / n, down / float(n), dead / 100.0 / n, strong[0] * 100 / maxi(1, strong[1]), strong[1], (Time.get_ticks_msec() - t0) / float(n)])
	for p: Array in [["class", cls], ["trait", tr], ["ability", ab]]:
		var l: Array = []
		for k: String in p[1]:
			l.append([p[1][k][0] * 100 / p[1][k][1], k])
		l.sort()
		var out: String = ""
		for x: Array in l:
			out += "%s %d  " % [x[1], x[0]]
		print(p[0], ": ", out)
	quit()
