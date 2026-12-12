extends RefCounted

var materials := {}
var meshes := {}

func group(parent, at := Vector3.ZERO):
	var n := Node3D.new()
	n.position = at
	parent.add_child(n)
	return n

func material(tint: String):
	if not materials.has(tint):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(tint.trim_prefix("+"))
		m.roughness = 0.78
		if tint.begins_with("+"):
			m.emission_enabled = true
			m.emission = m.albedo_color
			m.emission_energy_multiplier = 1.25
		materials[tint] = m
	return materials[tint]

func put(parent, mesh, at, size, tint):
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.position = at
	n.scale = size
	n.material_override = material(tint)
	parent.add_child(n)
	return n

func ball(parent, at, size, tint):
	if not meshes.has("ball"):
		var mesh := SphereMesh.new()
		mesh.radial_segments = 24
		mesh.rings = 12
		meshes.ball = mesh
	return put(parent, meshes.ball, at, size, tint)

func box(parent, at, size, tint):
	if not meshes.has("box"):
		meshes.box = BoxMesh.new()
	return put(parent, meshes.box, at, size, tint)

func tube(parent, at, bottom, top, height, tint, sides := 20):
	var key := Vector2(top / bottom, sides)
	if not meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.radial_segments = sides
		mesh.rings = 1
		mesh.height = 1
		mesh.bottom_radius = 1
		mesh.top_radius = key.x
		meshes[key] = mesh
	return put(parent, meshes[key], at, Vector3(bottom, height, bottom), tint)

func hoop(parent, at, radius, width, tint):
	var key := Vector2(radius, -width)
	if not meshes.has(key):
		var mesh := TorusMesh.new()
		mesh.inner_radius = radius - width
		mesh.outer_radius = radius + width
		mesh.rings = 32
		mesh.ring_segments = 8
		meshes[key] = mesh
	return put(parent, meshes[key], at, Vector3.ONE, tint)

func light(parent, at, tint, energy, reach):
	var bulb := OmniLight3D.new()
	bulb.position = at
	bulb.light_color = Color(tint)
	bulb.light_energy = energy
	bulb.omni_range = reach
	bulb.omni_attenuation = 1.4
	parent.add_child(bulb)
	return bulb

func shade(parent, at, width, depth):
	if not meshes.has("shade"):
		var gradient := Gradient.new()
		gradient.colors = PackedColorArray([Color(0.018,0.008,0.04,0.76), Color(0.02,0.012,0.05,0.0)])
		var tex := GradientTexture2D.new()
		tex.gradient = gradient
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1, 0.5)
		var m := StandardMaterial3D.new()
		m.albedo_texture = tex
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var plane := PlaneMesh.new()
		plane.material = m
		meshes.shade = plane
	var n = put(parent, meshes.shade, at, Vector3(width, 1, depth), "ffffff")
	n.material_override = null
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
