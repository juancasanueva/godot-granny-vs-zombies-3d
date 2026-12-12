extends Node3D

const DRUM = preload("res://models/block/fire_barrel.glb")
const FIRE = preload("res://barrel_fire.gdshader")

var flame := MeshInstance3D.new()
var light: OmniLight3D
var phase: float

func _init(art, at: Vector3):
	name = "FireBarrel"
	position = at
	phase = at.x*0.73+at.z*0.31
	var drum = DRUM.instantiate()
	drum.get_node("SteelDrum").mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	add_child(drum)
	art.shade(self,Vector3.UP*0.018,1.33,1.23)
	var sheet := QuadMesh.new()
	sheet.size = Vector2(2.2,2.85)
	var paint := ShaderMaterial.new()
	paint.shader = FIRE
	flame.name = "Flame"
	flame.mesh = sheet
	flame.material_override = paint
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flame.position.y = 1.94
	add_child(flame)
	light = art.light(self,Vector3.UP*1.53,"ff7826",4.2,4.35)
	light.name = "Firelight"
	animate(0.)

func animate(seconds: float):
	var t = seconds+phase
	flame.set_instance_shader_parameter("burn_time",t)
	light.light_energy = 4.2+0.69*sin(t*8.6)+0.49*sin(t*16.1)+0.26*sin(t*23.9)
