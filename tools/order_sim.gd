extends SceneTree
## Does an order matter? Mirror match: the same three on both sides, side 0 gets one order. -- <tier> <fights> <key> <value> [style of the others]
const B: Dictionary = {"target": "near", "style": "bal", "yield": 15, "row": "front"}


func _init() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var n: int = int(a[1])
	var foe: Dictionary = B.merged({"style": a[4]} if a.size() > 4 else {}, true)
	for o: Dictionary in [{a[2]: int(a[3]) if a[3].is_valid_int() else a[3]}]:
		var rng: Pcg32 = Pcg32.new(5)
		var w: int = 0
		var down: int = 0
		for f: int in n:
			var gl: Array = []
			for i: int in 3:
				gl.append(Glad.make(rng, f * 10 + i, int(a[0]), 2))
			var other: Array = gl.duplicate(true)
			for i: int in 3:
				other[i]["id"] = f * 10 + 5 + i
			var mine: Dictionary = B.merged(o, true)
			var me: int = f % 2
			var t: Array = [{"id": 1, "name": "", "glads": gl, "orders": [mine, mine, mine], "bonds": {}}, {"id": 2, "name": "", "glads": other, "orders": [foe, foe, foe], "bonds": {}}]
			if me == 1:
				t.reverse()
			var b: Battle = Battle.new(t[0], t[1], f)
			b.run_all()
			w += int(b.winner == me)
			down += b.units.filter(func(u: Battle.Unit) -> bool: return u.side == me and u.out == "down").size()
		print("tier %s %s vs %s: wins %d%%, own men down %.2f" % [a[0], o, foe["style"], w * 100 / n, down / float(n)])
	quit()
