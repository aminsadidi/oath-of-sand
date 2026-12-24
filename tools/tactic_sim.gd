extends SceneTree
## Every tactic against every other, the same people on both sides. -- <people a side> <fights a pair> <tier> [seed] [tactics, with commas]


func _init() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var n: int = int(a[1])
	var k: int = int(a[0])
	for x: String in Tactic.RING.filter(func(q: String) -> bool: return a.size() < 5 or q in a[4].split(",")):
		var line: String = "%-8s" % x
		var sum: int = 0
		for y: String in Tactic.RING:
			var rng: Pcg32 = Pcg32.new(int(a[3]) if a.size() > 3 else 5)
			var w: int = 0
			for f: int in n:
				var gl: Array = []
				for i: int in k:
					gl.append(Glad.make(rng, f * 20 + i, int(a[2]), 2))
				var other: Array = gl.duplicate(true)
				for i: int in k:
					other[i]["id"] = f * 20 + 10 + i
				var o: Array = gl.map(func(_g: Dictionary) -> Dictionary: return Game.DEFAULT_ORDER.duplicate())
				var t: Array = [{"id": 1, "name": "", "glads": gl, "orders": o, "bonds": {}, "tac": x}, {"id": 1, "name": "", "glads": other, "orders": o, "bonds": {}, "tac": y}]
				if f % 2 == 1:
					t.reverse()
				var b: Battle = Battle.new(t[0], t[1], f)
				b.run_all()
				w += int(b.winner == f % 2)
			sum += w
			line += " %s%3d" % ["+" if Tactic.versus(x, y) > 0 else "-" if Tactic.versus(x, y) < 0 else " ", w * 100 / n]
		print(line, "   mean ", sum * 100 / n / 5)
	quit()
