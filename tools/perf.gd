extends Node
func _ready() -> void:
	App.game = Game.start("لودوس شیر", 0, 0, 5)
	App.game.s["sizes"][0] = 5
	App.game.auto_lineup()
	var b: Battle = Field.make_battle(App.game, App.game.my_pair())
	add_child(BattleScreen.open(b, 0, 3, false))
	for i: int in 60:
		await get_tree().process_frame
	print("draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " prims ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), " vram MB ", Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1e6, " tex ", Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1e6, " ram ", Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6, " script ms ", Performance.get_monitor(Performance.TIME_PROCESS) * 1000)
	get_tree().quit()
