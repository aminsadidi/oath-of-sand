class_name Plate
extends StyleBox
## Draws one piece of the interface kit (assets/ui/kit.webp, made by tools/factory/frames.py) as a stretchable frame.
## The atlas is twice as fine as the interface, so it stays sharp on phones. Shadows may reach outside the control.

const FINE: float = 0.5
const KIT: Texture2D = preload("res://assets/ui/kit.webp")
const GRAIN: Texture2D = preload("res://assets/ui/grain.webp")
const GRAINY: Dictionary = {
	"panel": 0.2, "panel_gold": 0.2, "panel_red": 0.24, "panel_dim": 0.2, "sheet": 0.22, "strip": 0.18, "tile": 0.15, "gold": 0.14,
	"dark": 0.15, "red": 0.15,
}

static var mood: Color = Color.TRANSPARENT    ## the part of the game we are in colours its panels a little
static var _meta: Dictionary = {}

var id: String
var tint: Color = Color.WHITE
var rim: Color = Color.TRANSPARENT          ## colour of the metal edge, for tiles and marked panels
var wash: Color = Color.TRANSPARENT         ## colour poured over the leather, lighter at the top
var flip: bool = false                      ## upside down, for the top bar


static func of(name: String, pad: float = 14.0, rim_color: Color = Color.TRANSPARENT, tinted: Color = Color.WHITE) -> Plate:
	var p: Plate = Plate.new()
	p.id = name
	p.rim = rim_color
	p.tint = tinted
	p.set_content_margin_all(pad)
	return p


static func meta() -> Dictionary:
	if _meta.is_empty():
		_meta = JSON.parse_string(FileAccess.get_file_as_string("res://assets/ui/kit.json"))
	return _meta


func _get_draw_rect(rect: Rect2) -> Rect2:
	return rect.grow(12)


func _draw(ci: RID, rect: Rect2) -> void:
	if id == "tile":
		_piece(ci, rect, "tile_in", tint)
	else:
		_piece(ci, rect, id, tint)
	if GRAINY.has(id) and rect.size.x > 30 and rect.size.y > 30:
		RenderingServer.canvas_item_add_texture_rect(ci, rect.grow_individual(-6, -6, -6, -8), GRAIN.get_rid(), true, Color(1, 1, 1, GRAINY[id]))
	if wash.a > 0.0 and rect.size.x > 40 and rect.size.y > 40:
		var q: Rect2 = rect.grow_individual(-5, -5, -5, -7)
		var k: float = 11.0
		var pts: PackedVector2Array = [
			q.position + Vector2(k, 0), Vector2(q.end.x - k, q.position.y), Vector2(q.end.x, q.position.y + k),
			Vector2(q.end.x, q.end.y - k), q.end - Vector2(k, 0), Vector2(q.position.x + k, q.end.y),
			Vector2(q.position.x, q.end.y - k), q.position + Vector2(0, k),
		]
		var up: Color = Color(wash.lightened(0.06), wash.a * 0.92)
		var low: Color = Color(wash.darkened(0.62), wash.a * 0.92)
		RenderingServer.canvas_item_add_polygon(ci, pts, [up, up, up, low, low, low, low, up])
	if rim.a > 0.0:
		_piece(ci, rect, "tile_rim", rim)


func _piece(ci: RID, rect: Rect2, name: String, c: Color) -> void:
	var k: Dictionary = meta()[name]
	var at: Vector2 = Vector2(k["at"][0], k["at"][1])
	var src: Vector2 = Vector2(k["at"][2], k["at"][3])
	var m: Vector2 = Vector2(k["m"][0], k["m"][1])
	var r: Rect2 = rect.grow(float(k["pad"]) * FINE)
	var f: float = minf(FINE, minf(r.size.x / (2.0 * m.x), r.size.y / (2.0 * m.y)))
	var xs: Array[float] = [r.position.x, r.position.x + m.x * f, r.end.x - m.x * f, r.end.x]
	var ys: Array[float] = [r.position.y, r.position.y + m.y * f, r.end.y - m.y * f, r.end.y]
	var us: Array[float] = [0.0, m.x, src.x - m.x, src.x]
	var vs: Array[float] = [0.0, m.y, src.y - m.y, src.y]
	for j: int in 3:
		for i: int in 3:
			var to: Rect2 = Rect2(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j])
			if to.size.x <= 0.01 or to.size.y <= 0.01:
				continue
			var v: int = 2 - j if flip else j
			var from: Rect2 = Rect2(at.x + us[i], at.y + vs[v], us[i + 1] - us[i], vs[v + 1] - vs[v])
			if flip:
				to.size.y = -to.size.y
			RenderingServer.canvas_item_add_texture_rect_region(ci, to, KIT.get_rid(), from, c)
