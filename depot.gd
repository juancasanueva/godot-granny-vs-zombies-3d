extends Node3D

const KIT := preload("res://models/depot/depot.glb")
const NEIGHBORHOOD := preload("res://models/block/neighborhood.glb")
const WEAPONS := Vector3(-5.4,0,-1.09)
const PERKS := Vector3(-0.7,0,-1.09)
const HELIPAD := Vector3(5.36, 0, -2.85)
const BOARDING := Vector3(4, 0, 1.6)
const HEADING := -0.5

var art := preload("res://shapes.gd").new()
var models := {}
var rotor: MeshInstance3D
var tail: MeshInstance3D
var beacon: OmniLight3D
var pulse: MeshInstance3D
var vendor: MeshInstance3D
var perk_vendor: MeshInstance3D
var barrel = preload("res://fire_barrel.gd").new(art,Vector3(-7.35,0,1.56))


func build():
	for library in [KIT, NEIGHBORHOOD]:
		var kit = library.instantiate()
		for part: MeshInstance3D in kit.find_children("*", "MeshInstance3D", true, false):
			models[part.name] = part.mesh
			var paint: StandardMaterial3D = part.mesh.surface_get_material(0)
			paint.vertex_color_use_as_albedo = true
		kit.free()
	_lot()
	vendor = _shop(WEAPONS,"Booth","Vendor","ffbe70")
	perk_vendor = _shop(PERKS,"PerksBooth","PerksVendor","c398ff")
	_airlift()


func _place(model: String, at: Vector3, angle := 0.0) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.name = model
	piece.mesh = models[model]
	piece.position = at
	piece.rotation.y = angle
	add_child(piece, true)
	return piece


func _lot():
	add_child(barrel)
	var road = art.box(self, Vector3(0, -0.1, 0), Vector3(64, 0.2, 40), "303144")
	var water := ShaderMaterial.new()
	water.shader = preload("res://art/depot/lot.gdshader")
	road.material_override = water
	for i in range(-10, 11):
		_place("Fence", Vector3(i*3, 0, -6.6))
		_place("Fir", Vector3(i*3, 0, -8.7), i).scale *= 1.33 + 0.21*cos(i*4)
		_place("Hedge", Vector3(i*3, 0, -7.5))
		_place("Pavement", Vector3(i*10.024, 0, 7.72), PI)
	for side in [-1, 1]:
		for i in range(-2, 4):
			_place("Fence", Vector3(side*9.68, 0, i*3+0.9), PI/2)
			_place("Fir", Vector3(side*11.39, 0, i*3+0.6), i).scale *= 1.25
		for i in 3:
			_place("Cone", Vector3(side*(7.58-i*.82), 0, 5.67), i*.4)
		_place("Barrier", Vector3(side*4.85, 0, 6.43), PI/2)
		_place("Grate", Vector3(side*2.35, 0, 5.84))
		_place("Lamp", Vector3(-8.96 if side < 0 else 8.15, 0, 0.64), PI if side > 0 else 0.0)
		art.light(self, Vector3(side*7.04, 4, .64), "ffdcb4", 5.0, 8.5)
		_place("Coupe" if side == 1 else "Van", Vector3(side*6.58, 0, 9.42), PI)
	for at in [Vector3(-8.65, 0, -2), Vector3(-8.67, 0, -3.4), Vector3(-8.65, 1.16, -2),
			Vector3(8.48, 0, -1.67), Vector3(8.5, 0, -3.08), Vector3(8.48, 1.16, -1.67),
			Vector3(8.42, 0, 3.78), Vector3(-8.42, 0, 3.0)]:
		_place("Crate", at, sin(at.z*2+at.y)*.29)
		art.shade(self, at+Vector3.UP*.012, 1.28, 1.16)


func _shop(at: Vector3, booth: String, seller: String, tint: String) -> MeshInstance3D:
	_place(booth,at).scale.x = 0.79
	var clerk = _place(seller,at+Vector3(0,0,-0.72),0.16)
	art.shade(self,at+Vector3(0,0.012,-0.81),3.7,2.45)
	for side in [-1,1]:
		art.light(self,at+Vector3(side*1.78,2.12,0.63),tint,2.65,3.8)
		art.light(self,at+Vector3(side*1.78,3.53,0.93),"ffdf96",0.6,2.52)
	art.light(self,at+Vector3(0,1.97,0.82),tint,1.66,4.12)
	return clerk


func _airlift():
	_place("Helicopter", HELIPAD, HEADING)
	rotor = _place("Rotor", HELIPAD + Vector3.UP*2.91)
	tail = _place("TailRotor", HELIPAD + Vector3(-4.26, 1.86, .45).rotated(Vector3.UP, HEADING), HEADING)
	art.shade(self, HELIPAD+Vector3.UP*.013, 3.31, 2.16).rotation.y = HEADING
	art.light(self, HELIPAD + Vector3(-.09, 4.23, 2.32), "afdbff", 5.12, 6.49)
	beacon = art.light(self, HELIPAD + Vector3(1.15, .96, 1.8), "ff3326", 1.0, 2.32)
	var ring = art.hoop(self, BOARDING+Vector3.UP*.025, 1.55, .023, "+4acaff")
	ring.name = "BoardingRing"
	art.light(self, BOARDING+Vector3.UP*.48, "218aff", 1.75, 2.69)
	pulse = art.hoop(self, BOARDING+Vector3.UP*.021, 1.44, .014, "+1278ce")


func animate(time: float):
	barrel.animate(time)
	rotor.rotation.y = time * TAU * 3.0
	tail.rotation.z = time * TAU * 5.0
	beacon.light_energy = .48 + 2.74*pow(maxf(0, sin(time*4.63)), 4)
	pulse.scale = Vector3.ONE*(.988 + .037*sin(time*3.47))
	vendor.rotation.y = .16 + .14*sin(time*1.78)
	perk_vendor.rotation.y = .12 + .22*sin(time*1.5+PI)
