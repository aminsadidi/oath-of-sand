extends SceneTree
## What apples do to the result of even fights, and what one fight costs a computer. -- <fights> <seed> <"none" | "gift N" | "trick N">

func _init() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var n: int = int(a[0])
	for mode: String in [a[2]]:
		var won: int = 0
		var t0: int = Time.get_ticks_usec()
		var c: Dictionary = {}
		for i: int in n:
			var r: Pcg32 = Pcg32.new(int(a[1]) + i)
			var t: Array = []
			for s: int in 2:
				var gl: Array = []
				for k: int in 3:
					gl.append(Glad.make(r, s * 3 + k + 1, 2, 1))
				t.append({"id": s + 1, "name": "", "glads": gl, "orders": [Game.DEFAULT_ORDER, Game.DEFAULT_ORDER, Game.DEFAULT_ORDER]})
			var b: Battle = Battle.new(t[0], t[1], int(a[1]) + i)
			b.open()
			var left: int = int(mode.right(1)) if mode != "none" else 0
			while b.winner < 0:
				if left > 0 and b.tick > 60:
					# a clever spectator: feeds a hurt fighter nobody is after, and tempts a healthy rival who has two on him
					var gift: bool = mode.begins_with("gift")
					for u: Battle.Unit in b.alive(0 if gift else 1):
						var on: int = 0
						for f: Battle.Unit in b.alive(1 - u.side):
							on += 1 if f.target == u.i and b._dist(f, u) < 30.0 else 0
						var share: float = u.hp / u.max_hp
						if (gift and share < 0.7 and on == 0 or not gift and on >= 2) and b.throw_apple(u.i) == "":
							left -= 1
							break
				for e: Dictionary in b.step():
					if str(e["t"]).begins_with("apple"):
						c[e["t"]] = int(c.get(e["t"], 0)) + 1
				if b.round_over and b.winner < 0:
					b.next_round()
			won += 1 if b.winner == 0 else 0
		print("%-8s wins %d%%  %.1f ms/fight  %s" % [mode, won * 100 / n, (Time.get_ticks_usec() - t0) / 1000.0 / n, c])
	quit()
