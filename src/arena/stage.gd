class_name Stage
extends RefCounted
## Light and sky shared by the arena and the dressing room.


static func light(w: Node3D, sun_from: Vector3 = Vector3(-42, -38, 0), power: float = 1.0, mood: String = "clear") -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = sun_from
	sun.light_color = Color(1.0, 0.94, 0.86)
	sun.light_energy = 0.72 * power
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40
	w.add_child(sun)
	var back: DirectionalLight3D = DirectionalLight3D.new()
	back.rotation_degrees = Vector3(-25, 145, 0)
	back.light_color = Color(0.95, 0.76, 0.58)
	back.light_energy = 0.28
	w.add_child(back)
	var e: Environment = Environment.new()
	var sky: Sky = Sky.new()
	var m: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	m.sky_top_color = Color(0.35, 0.42, 0.55)
	m.sky_horizon_color = Color(0.84, 0.76, 0.66)
	m.ground_horizon_color = Color(0.62, 0.50, 0.40)
	m.ground_bottom_color = Color(0.32, 0.20, 0.12)
	sky.sky_material = m
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	e.sky = sky
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.16, 0.115, 0.09)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.36 * power
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we: WorldEnvironment = WorldEnvironment.new()
	we.environment = e
	w.add_child(we)
	match mood:
		"night":
			sun.light_color = Color(0.74, 0.86, 1.0)
			sun.light_energy *= 0.62
			back.light_color = Color(1.0, 0.55, 0.22)
			back.light_energy = 0.7
			m.sky_horizon_color = Color(0.30, 0.34, 0.48)
			e.ambient_light_energy *= 1.0
			e.background_color = Color(0.03, 0.035, 0.06)
		"rain":
			sun.light_color = Color(0.80, 0.88, 1.0)
			sun.light_energy *= 0.62
			back.light_energy *= 0.5
			m.sky_horizon_color = Color(0.58, 0.64, 0.72)
			e.ambient_light_energy *= 1.25
			e.background_color = Color(0.10, 0.115, 0.13)
		"heat":
			sun.light_color = Color(1.0, 0.90, 0.70)
			sun.light_energy *= 1.22
		"dust":
			sun.light_color = Color(1.0, 0.86, 0.66)
			sun.light_energy *= 0.85
			e.fog_enabled = true
			e.fog_light_color = Color(0.52, 0.40, 0.27)
			e.fog_density = 0.007
			e.background_color = Color(0.42, 0.28, 0.16)
