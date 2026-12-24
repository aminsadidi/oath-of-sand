class_name Fighter
extends Node3D
## A 3D gladiator put together from one Dictionary: body, skin, hair, beard, clothes and gear. No hand work per fighter.
## Meshes come from assets/arena/*.glb, which tools/factory builds.

const HAIR: Dictionary = {
	"black": Color(0.035, 0.028, 0.025), "dark": Color(0.11, 0.065, 0.04), "brown": Color(0.23, 0.13, 0.07),
	"red": Color(0.50, 0.17, 0.05), "ginger": Color(0.62, 0.30, 0.10), "blond": Color(0.76, 0.55, 0.27),
	"white": Color(0.72, 0.69, 0.64), "grey": Color(0.36, 0.34, 0.32),
}
## Look of one tier: metal, metal roughness, trim, cloth, leather, wood, shield face, crest
const TIER: Array = [
	[
		Color(0.42, 0.27, 0.18), 0.85, Color(0.36, 0.25, 0.17), Color(0.50, 0.43, 0.32), Color(0.24, 0.16, 0.10),
		Color(0.36, 0.25, 0.16), Color(0.40, 0.29, 0.19), Color(0.30, 0.22, 0.16),
	],
	[
		Color(0.40, 0.39, 0.38), 0.62, Color(0.50, 0.30, 0.17), Color(0.36, 0.22, 0.13), Color(0.28, 0.17, 0.10),
		Color(0.40, 0.26, 0.15), Color(0.52, 0.30, 0.16), Color(0.42, 0.18, 0.10),
	],
	[
		Color(0.66, 0.66, 0.66), 0.40, Color(0.72, 0.48, 0.20), Color(0.38, 0.06, 0.05), Color(0.32, 0.16, 0.08),
		Color(0.34, 0.19, 0.10), Color(0.42, 0.06, 0.05), Color(0.62, 0.07, 0.05),
	],
	[
		Color(0.78, 0.80, 0.84), 0.26, Color(0.80, 0.55, 0.22), Color(0.27, 0.03, 0.05), Color(0.22, 0.10, 0.07),
		Color(0.24, 0.12, 0.07), Color(0.38, 0.03, 0.05), Color(0.72, 0.06, 0.05),
	],
	[
		Color(0.20, 0.20, 0.24), 0.28, Color(1.0, 0.74, 0.26), Color(0.20, 0.05, 0.26), Color(0.12, 0.07, 0.06),
		Color(0.85, 0.78, 0.64), Color(0.10, 0.03, 0.05), Color(0.50, 0.08, 0.42),
	],
]
const SHIELDS: Array[String] = ["scutum", "parma", "board"]
## Item type -> parts of the body model that show it.
const WORN: Dictionary = {
	"cuirass": ["cuirass", "cuirass_trim", "skirt", "loin", "belt"], "tunic": ["tunic", "skirt_long", "loin", "belt"],
	"trousers": ["trousers"], "greaves": ["greaves"], "manica": ["manica"], "bracer": ["bracer"], "gloves": ["gloves"],
	"sandals": ["sandals"], "wraps": ["wraps"],
}

static var _scenes: Dictionary = {}
static var _gear: Dictionary = {}
static var _mats: Dictionary = {}

var anim: AnimationPlayer
var parts: Dictionary = {}
var look: Dictionary = {}
var has_shield: bool = false
var unarmed: bool = true
var weapon: String = ""
var tone: Color = Color.TRANSPARENT     ## colour of his school, on cloth, shield and crest
var _sock: Dictionary = {}


static func make(l: Dictionary, gear: Dictionary, school: Color = Color.TRANSPARENT) -> Fighter:
	var f: Fighter = Fighter.new()
	f.tone = school
	f._build(l, gear)
	return f


static func scene(id: String) -> PackedScene:
	if not _scenes.has(id):
		_scenes[id] = load("res://assets/arena/%s.glb" % id)
	return _scenes[id]


func _build(l: Dictionary, gear: Dictionary) -> void:
	look = l
	var model: Node3D = scene(l["body"]).instantiate()
	add_child(model)
	anim = model.find_children("*", "AnimationPlayer", true, false)[0]
	for m: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		parts[str(m.name)] = m
		m.visible = m.name == "body"
	for n: String in ["hold_r", "hold_l", "shield_l", "helmet"]:
		_sock[n] = model.find_child(n, true, false)
	paint(parts["body"], 0)
	wear(gear)


## Shows the given gear ({slot: item}) and hides everything else. Also used by the dressing screen.
func wear(gear: Dictionary) -> void:
	weapon = gear["weapon"]["type"] if gear.has("weapon") else ""
	unarmed = weapon in ["", "wraps"]
	has_shield = gear.has("off") and gear["off"]["type"] in SHIELDS
	for n: String in parts:
		parts[n].visible = n == "body"
	for n: String in _sock:
		for c: Node in _sock[n].get_children():
			c.queue_free()
	var head: String = gear["helmet"]["type"] if gear.has("helmet") else ""
	if head == "":
		_show("hair_" + str(look["hair"]), 0)
	if head in ["", "helmet_open"]:
		_show("beard_" + str(look["beard"]), 0)
	if not gear.has("body"):
		_show("loin", 0)
		_show("skirt", 0)
		_show("belt", 0)
		if look.get("woman", false):
			_show("tunic", 0)
		elif look.get("strap", false):
			_show("strap", 0)
	for slot: String in gear:
		var it: Dictionary = gear[slot]
		var type: String = it["type"]
		var tier: int = int(it["tier"]) - 1
		for p: String in WORN.get(type, []):
			_show(p, tier)
		if WORN.has(type):
			continue
		var at: String = "helmet" if slot == "helmet" else "hold_r" if slot == "weapon" else "shield_l" if type in SHIELDS else "hold_l"
		var src: MeshInstance3D = _gear_mesh(type)
		var m: MeshInstance3D = src.duplicate()
		m.transform = Transform3D.IDENTITY
		_sock[at].add_child(m)
		paint(m, tier)
	if look.get("woman", false) and gear.has("body") and gear["body"]["type"] == "cuirass":
		_show("tunic", 0)


func _show(n: String, tier: int) -> void:
	if parts.has(n):
		parts[n].visible = true
		paint(parts[n], tier)


static func _gear_mesh(type: String) -> MeshInstance3D:
	if _gear.is_empty():
		var root: Node = scene("gear").instantiate()
		for m: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
			_gear[str(m.name)] = m
	return _gear[type]


func paint(m: MeshInstance3D, tier: int) -> void:
	for i: int in m.mesh.get_surface_count():
		m.set_surface_override_material(i, material(str(m.mesh.surface_get_material(i).resource_name), tier))


func material(slot: String, tier: int) -> Material:
	var key: String = slot + str(tier)
	if slot == "skin":
		key = "skin%s%s" % [look["skin"], look.get("woman", false)]
	elif slot == "hair":
		key = "hair" + str(look["hair_color"])
	elif tone.a > 0.0 and slot in ["cloth", "face", "crest"]:
		key += tone.to_html()
	if _mats.has(key):
		return _mats[key]
	var t: Array = TIER[tier]
	var s: StandardMaterial3D = StandardMaterial3D.new()
	s.roughness = 0.85
	match slot:
		"skin":
			var tex: String = "dark" if look["skin"] in ["dark", "black", "brown"] else "fair"
			s.albedo_texture = load("res://assets/arena/skin_%s_%s.webp" % ["woman" if look.get("woman", false) else "man", tex])
			s.albedo_color = SKIN_TINT[look["skin"]]
			s.roughness = 0.55
			s.rim_enabled = true
			s.rim = 0.25
		"hair":
			s.albedo_color = HAIR[look["hair_color"]]
			s.roughness = 0.7
		"metal":
			s.albedo_color = t[0]
			s.metallic = 0.75 if tier > 0 else 0.3
			s.roughness = t[1]
		"trim":
			s.albedo_color = t[2]
			s.metallic = 0.7 if tier > 0 else 0.2
			s.roughness = t[1]
		"cloth":
			s.albedo_color = t[3]
			s.cull_mode = BaseMaterial3D.CULL_DISABLED
		"leather":
			s.albedo_color = t[4]
			s.roughness = 0.65
		"wood":
			s.albedo_color = t[5]
		"face":
			s.albedo_color = t[6]
			s.roughness = 0.5
		"crest":
			s.albedo_color = t[7]
		"linen":
			s.albedo_color = Color(0.62, 0.55, 0.43)
		"stone":
			s.albedo_color = Color(0.40, 0.39, 0.37)
		"net":
			s.albedo_color = Color(0.45, 0.37, 0.24)
		_:
			s.albedo_color = Color(0.02, 0.015, 0.01)
	if tone.a > 0.0 and slot in ["cloth", "face", "crest"]:          # poor cloth is faded, rich cloth deep
		s.albedo_color = s.albedo_color.lerp(tone.darkened(0.08 * tier), 0.55 + 0.1 * minf(tier, 3))
	_grain(s, slot)
	_mats[key] = s
	return s


## Pattern and bumps of a material, and the soft shade that the factory left in the vertex colours. [picture, repeats, bump, light]
const GRAIN: Dictionary = {
	"hair": ["strand", Vector3(1, 1.6, 1), 0.45, 1.3], "cloth": ["cloth", Vector3(3, 2.2, 1), 0.9, 1.45], "linen": ["cloth", Vector3(6, 6, 1), 0.8, 1.45], "crest": ["strand", Vector3(9, 4, 1), 1.0, 1.7],
	"leather": ["leather", Vector3(4, 4, 1), 0.25, 1.4], "metal": ["metal", Vector3(2.5, 2.5, 1), 0.10, 1.2], "trim": ["metal", Vector3(4, 4, 1), 0.12, 1.2],
	"wood": ["strand", Vector3(5, 1.2, 1), 0.6, 1.6], "face": ["leather", Vector3(2, 2, 1), 0.2, 1.35],
}


func _grain(s: StandardMaterial3D, slot: String) -> void:
	s.vertex_color_use_as_albedo = true
	if not GRAIN.has(slot):
		return
	var g: Array = GRAIN[slot]
	s.albedo_texture = load("res://assets/arena/%s.webp" % g[0])
	s.albedo_color = Color(s.albedo_color.r * g[3], s.albedo_color.g * g[3], s.albedo_color.b * g[3])
	s.uv1_scale = g[1]
	s.normal_enabled = true
	s.normal_texture = load("res://assets/arena/%s_n.webp" % g[0])
	s.normal_scale = g[2]


const SKIN_TINT: Dictionary = {
	"pale": Color(0.88, 0.80, 0.77), "fair": Color(0.86, 0.73, 0.65), "olive": Color(0.74, 0.60, 0.49),
	"tan": Color(0.62, 0.47, 0.36), "brown": Color(1.2, 1.0, 0.85), "dark": Color(0.95, 0.87, 0.80), "black": Color(0.72, 0.68, 0.66),
}


## Animals answer the same names with their own motions.
func clip(n: String) -> String:
	return n


func play(id: String, speed: float = 1.0, blend: float = 0.12) -> void:
	if anim.has_animation(id):
		anim.stop(true)
		anim.play(id, blend, speed)
