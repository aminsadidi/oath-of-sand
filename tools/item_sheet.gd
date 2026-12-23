extends Control
## Every item in every tier on one picture. godot --path . res://tools/item_sheet.tscn -- <file> <first> <count>


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var c: ColorRect = ColorRect.new()
	c.color = Color("2a1a12")
	add_child(UI.full(c))
	var g: GridContainer = GridContainer.new()
	g.columns = 5
	add_child(g)
	var l: Array = DB.c()["items"].map(func(d: Dictionary) -> String: return d["id"]) if DB.c()["items"] is Array else DB.c()["items"].keys()
	for id: String in l.slice(int(a[1]), int(a[1]) + int(a[2])):
		for t: int in range(1, 6):
			g.add_child(UI.item_pic({"type": id, "tier": t, "rar": mini(t - 1, 3)}, 138))
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a[0])
	get_tree().quit()
