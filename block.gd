extends "res://shapes.gd"

const Fade = preload("res://foreground_fade.gd")

const KIT := preload("res://models/block/neighborhood.glb")
const COTTAGES := ["CottageBlue", "CottageOak", "CottageRed"]
const LOT := 8.86
const FACADE := -8.73

var street: Node3D
var models := {}
var streetlights := []
var unlit_glass := StandardMaterial3D.new()
var foliage := preload("res://foliage.gd").new()
var paving_materials: Array[ShaderMaterial] = []


func build(parent):
	street = group(parent)
	street.name = "Neighborhood"
	_load_models()
	_lighting()
	_road()
	for i in range(-3, 4):
		_yard(i * LOT - 5.46, posmod(i + 2, 3))
	for i in range(-2, 3):
		_parking(i * 10.1 - 0.6, i % 2 == 0)


func _load_models():
	foliage.setup(street)
	unlit_glass.albedo_color = Color("566077")
	# One Blender mesh per reusable assembly, not one node per board or leaf.
	var kit := KIT.instantiate()
	for part: MeshInstance3D in kit.find_children("*", "MeshInstance3D", true, false):
		models[part.name] = part.mesh
		# The importer preserves COLOR_0 but may leave its material switch off.
		var paint: StandardMaterial3D = part.mesh.surface_get_material(0)
		paint.vertex_color_use_as_albedo = true
	kit.free()


func _place(model: String, x: float, z: float, y := 0.0, angle := 0.0) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.name = model
	piece.mesh = models[model]
	foliage.dress(piece, model)
	piece.position = Vector3(x, y, z)
	piece.rotation.y = angle
	street.add_child(piece, true)
	return piece


func _lighting():
	var world := WorldEnvironment.new()
	var env := Environment.new()
	world.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("191831")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bac7ff")
	env.ambient_light_energy = 0.12
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.68
	env.glow_enabled = true
	env.glow_intensity = 0.51
	env.glow_bloom = 0.004
	env.ssao_enabled = true
	env.ssao_radius = 0.82
	env.ssao_intensity = 2.6
	street.add_child(world)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-51, 52, 0)
	moon.light_color = Color("d1ddff")
	moon.light_energy = 0.41
	moon.shadow_enabled = true
	moon.shadow_blur = 2.5
	moon.directional_shadow_max_distance = 51
	street.add_child(moon)


func paving_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://asphalt.gdshader")
	paving_materials.append(material)
	return material


func wet_paving(time: float, intensity: float):
	for mat in paving_materials:
		mat.set_shader_parameter("downpour",intensity)
		mat.set_shader_parameter("rain_time",time)


func _road():
	box(street, Vector3(0, -0.22, 0), Vector3(94, 0.38, 56), "26471d")
	var road = box(street, Vector3(0, -0.10, 0), Vector3(84, 0.20, 7.36), "303144")
	road.material_override = paving_material()
	for i in range(-4, 5):
		_place("Grate", 7.7 * i + 2.47, 1.65 if i % 2 else -1.53)
		for side in [-1, 1]:
			_place("Pavement", 10.024 * i, side * 4.7, 0, PI if side > 0 else 0.0)
	for side in [-1, 1]:
		_place("Barrier", side * 16.65, 0.0)


func wire_lamp(mesh: MeshInstance3D, bulb: OmniLight3D):
	for surface in mesh.mesh.get_surface_count():
		if mesh.get_active_material(surface).emission_enabled:
			streetlights.append({mesh=mesh, light=bulb, surface=surface})
			return


func set_power(powered: bool):
	for fixture in streetlights:
		fixture.light.visible = powered
		# The mesh is shared across scenes; darken only this instance's glass.
		Fade.set_glass(fixture.mesh,fixture.surface,null if powered else unlit_glass)


func _wire_porch(house: MeshInstance3D, bulb: OmniLight3D):
	# CottageOak has an emissive window before the porch glass.
	var glass = house.mesh.surface_find_by_name("Lantern")
	streetlights.append({mesh=house, light=bulb, surface=glass})


func _yard(x: float, variety: int):
	var door := x + (-1.57 if variety == 0 else 1.57)
	var house := _place(COTTAGES[variety], x, FACADE)
	_place("Walk", door, FACADE + 1.48)
	shade(street, Vector3(x, -0.023, FACADE), 5.2, 1.97)
	_wire_porch(house, light(street, Vector3(door - 0.95, 1.92, FACADE + 0.66), "ff9e4c", 1.76, 2.67))
	for i in 3:
		var tree := _place("Fir", x - 3.1 + i * 3.0, -14.89, 0, i)
		tree.scale *= 1.28 + i * 0.13
	_place("Fir", x + 4.45, -9.83, 0, variety).scale *= 0.94
	_place("Pickets", x + 4.33, -7.45)
	for s in [-1, 1]:
		var edge: float = x + s * LOT * 0.5
		var inner: float = door + s * 0.77
		var tuft := _place("Grass", (edge + inner) * 0.5, -6.66, -0.034)
		tuft.scale = Vector3(absf(edge - inner) / 3.47, 1.0, 1.82)
		if variety != 1:
			_place("Hedge", door + s * 1.09, -6.31)
			shade(street, Vector3(door + s * 1.09, -0.022, -6.31), 0.79, 1.66)
	var lamp_x := x - 3.58 if variety == 0 else x - 1.49
	var lantern := _place("Lantern", lamp_x, -5.57)
	shade(street, Vector3(lamp_x, -0.021, -5.57), 0.64, 0.45)
	var lamp = light(street, Vector3(lamp_x, 3.63, -5.14), "ffce8b", 4.25, 8.31)
	lamp.omni_attenuation = 1.64
	wire_lamp(lantern, lamp)
	match variety:
		0:
			_place("DropBox", x + 0.58, -5.73, 0, 0.37)
		1:
			_place("Mower", x - 0.27, -6.73, 0.0, -0.27)
			_place("Hydrant", x + 3.34, -5.54)
		2:
			_place("Postbox", x + 3.25, -5.75, 0, -0.36)


func _parking(x: float, is_van: bool):
	# A recessed parking strip keeps even the high van clear of the near lane.
	box(street, Vector3(x, -0.12, 8.48), Vector3(10.08, 0.25, 3.02), "4a4952")
	shade(street, Vector3(x, 0.014, 8.48), 3.31, 1.59)
	_place("Van" if is_van else "Coupe", x, 8.48, 0.0, PI if is_van else 0.0)
	for i in range(-1, 2):
		_place("Grass", x + i * 3.37, 6.19, -0.038)
	_place("Hedge", x + 3.52, 7.85, 0.00, PI / 2)
	_place("Pickets", x, 10.4)
