class_name Beast
extends Fighter
## A wolf, bear or lion that the arena moves like a fighter: it answers the same clip names with its own motions.

const CLIP: Dictionary = {
	"jab": "bite", "cross": "bite", "hook": "bite", "slash": "swipe", "cut_a": "bite", "cut_b": "swipe", "cut_c": "swipe", "throw": "roar",
	"hit": "hit", "hit_head": "hit", "knock": "hit", "block": "hit", "shield": "roar", "roll": "hit", "yield": "die", "getup": "roar",
	"proud": "roar", "cheer": "roar", "dance": "roar", "fists": "idle", "idle_shield": "idle",
}
const SIZE: Dictionary = {"wolf": 1.0, "bear": 1.0, "lion": 1.0}

var kind: String


static func of(id: String) -> Beast:
	var b: Beast = Beast.new()
	b.kind = id
	var model: Node3D = scene(id).instantiate()
	model.scale = Vector3.ONE * SIZE[id]
	b.add_child(model)
	b.anim = model.find_children("*", "AnimationPlayer", true, false)[0]
	for m: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		b.parts["body"] = m
		var s: StandardMaterial3D = (m.mesh.surface_get_material(0) as StandardMaterial3D).duplicate()
		s.metallic_specular = 0.25
		s.rim_enabled = true
		s.rim = 0.35
		s.rim_tint = 0.7
		if id == "bear":          # tufts of fur are cut out of flat cards
			s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			s.alpha_scissor_threshold = 0.45
			s.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.material_override = s
	b.unarmed = true
	return b


func clip(n: String) -> String:
	return CLIP.get(n, n)


func wear(_gear: Dictionary) -> void:
	pass
