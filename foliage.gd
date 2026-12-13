extends RefCounted

# Peak displacement in metres for each plant in the street kits.
const BEND := {"Grass": 0.095, "Hedge": 0.115, "Fern": 0.18}
const WIND := Vector3(0.8, 0, -0.6)
const CROSSWIND := Vector3(0.6, 0, 0.8)
const COLORS := [Color("ffbb39"), Color("d05624"), Color("ed8127"), Color("c23b1e")]
const COUNT := 56
const HEIGHT := 7.0
const WIDTH := 15.0
const DEPTH := 11.0

var paints := {}
var phase := 0.0
var leaves: MultiMeshInstance3D
var positions := PackedVector3Array()
var offsets := PackedVector3Array()

func setup(street: Node3D):
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = _maple()
	batch.instance_count = COUNT
	var rng := RandomNumberGenerator.new()
	rng.seed = 473
	for i in COUNT:
		offsets.append(Vector3(rng.randf_range(-WIDTH, WIDTH), rng.randf_range(0, HEIGHT),
			rng.randf_range(-DEPTH, DEPTH)))
		batch.set_instance_color(i, COLORS[i % COLORS.size()].srgb_to_linear())
	leaves = MultiMeshInstance3D.new()
	leaves.name = "AutumnLeaves"
	leaves.multimesh = batch
	leaves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	leaves.hide()
	street.add_child(leaves)

func dress(piece: MeshInstance3D, model: String):
	if not BEND.has(model):
		return
	if not paints.has(model):
		var paint := ShaderMaterial.new()
		paint.shader = preload("res://foliage.gdshader")
		paint.set_shader_parameter("bend", BEND[model])
		paint.set_shader_parameter("height", piece.get_aabb().end.y)
		paint.set_shader_parameter("roughness", piece.mesh.surface_get_material(0).roughness)
		paint.set_shader_parameter("wind", Vector2(WIND.x, WIND.z))
		paints[model] = paint
	piece.material_override = paints[model]
	piece.extra_cull_margin = BEND[model]

func reset():
	phase = 0.0
	positions.clear()
	leaves.hide()
	_wind(0.0)

func _wind(strength: float):
	for model in paints:
		paints[model].set_shader_parameter("phase", phase)
		paints[model].set_shader_parameter("strength", strength)

func step(dt: float, hero: Vector3, intensity: float):
	if dt <= 0.0:
		return
	var strength := lerpf(0.48, 1.0, intensity)
	phase += dt * (1.45 + 1.3 * intensity)
	_wind(strength)
	if positions.is_empty():
		for offset in offsets:
			positions.append(offset + Vector3(hero.x, 0, hero.z))
		leaves.show()
	for i in COUNT:
		var p := positions[i]
		var flutter := phase * (1.5 + 0.09 * (i % 7)) + offsets[i].x
		var breeze := 1.9 + 0.6 * sin(phase - p.dot(WIND) * 0.83)
		p += WIND * (breeze * strength + 0.65 * cos(flutter)) * dt
		p += CROSSWIND * sin(flutter) * 0.86 * dt
		p.y -= (0.79 + 0.08 * (i % 6) + 0.3 * sin(2 * flutter)) * dt

		# Wrap at the edges, not on camera movement: nearby leaves stay in world space.
		p.x = hero.x + wrapf(p.x - hero.x, -WIDTH, WIDTH)
		p.z = hero.z + wrapf(p.z - hero.z, -DEPTH, DEPTH)
		p.y = wrapf(p.y, 0.0, HEIGHT)
		positions[i] = p
		var edge := minf(WIDTH - absf(p.x - hero.x), DEPTH - absf(p.z - hero.z))
		var size := (0.115 + 0.016 * (i % 5)) * smoothstep(0.0, 1.5, edge)
		size *= smoothstep(0.12, 0.78, minf(p.y, HEIGHT - p.y))
		# Keep the closest leaves out of the lens in the tight title shot.
		size *= 1.0 - smoothstep(4.0, 7.0, (p - hero).dot(CROSSWIND))
		var spin := Basis.from_euler(Vector3(0.72 * sin(flutter), flutter * 0.65, 0.91 * cos(flutter)))
		leaves.multimesh.set_instance_transform(i, Transform3D(spin.scaled(Vector3.ONE * size), p))

# A folded blade with pointed lobes and a narrow stem, seen from either side.
func _maple() -> Mesh:
	var rim := [
		Vector3(0, 0.1, -1), Vector3(0.21, 0, -0.42), Vector3(0.43, 0, -0.56),
		Vector3(0.35, 0, -0.05), Vector3(0.86, 0.16, -0.22), Vector3(0.74, 0.1, 0.1),
		Vector3(0.96, 0.18, 0.15), Vector3(0.55, 0, 0.49), Vector3(0.61, 0, 0.68),
		Vector3(0.055, 0.12, 0.57), Vector3(0.025, 0.16, 1.0)
	]
	for i in range(rim.size() - 1, 0, -1):
		rim.append(rim[i] * Vector3(-1, 1, 1))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rim.size():
		surface.add_vertex(Vector3(0, 0.26, 0.15))
		surface.add_vertex(rim[i - 1])
		surface.add_vertex(rim[i])
	surface.generate_normals()
	var paint := StandardMaterial3D.new()
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.vertex_color_use_as_albedo = true
	paint.roughness = 0.69
	paint.emission_enabled = true
	paint.emission = Color("ff982b")
	paint.emission_energy_multiplier = 0.22
	surface.set_material(paint)
	return surface.commit()
