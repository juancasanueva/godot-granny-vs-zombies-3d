extends "res://shapes.gd"

const DROP = 3.2
const FLOOR = .124-DROP
const SPEED = 2.
const RUN = 9.
const STEPS = 20
var center: Vector2
var belts: Array[MultiMeshInstance3D] = []
var surface: ShaderMaterial

# A central pit, a service ramp to the west and two opposing moving belts
# to the east. The same profile deforms the floor in asphalt.gdshader.
func depth(p: Vector2) -> float:
	var d = p-center
	if d.x < -16 or d.x > 15 or absf(d.y) > 7.5:
		return 0.
	var span = 7.5 if d.x >= -9 and d.x <= 6 else 3.2
	if absf(d.y) > span:
		return 0.
	return DROP*minf(1.,minf((d.x+16.)/7.,(15.-d.x)/RUN))

func build(map,mall,mid):
	center = mid
	for side in [-1,1]:
		_wall(map,mall,Vector2(-1.5,side*7.5),15,0.)
		_wall(map,mall,Vector2(-9,side*5.35),4.3,PI/2)
		_wall(map,mall,Vector2(6,side*5.35),4.3,PI/2)
		_wall(map,mall,Vector2(-12.5,side*3.2),7,0.)
		_wall(map,mall,Vector2(10.5,side*3.2),9,0.)
		_belt(map,side)
		# Deck beams keep the car park readable from above.
		var beam = map._place("Girder",mid.x-1.5+side*5.5,mid.y,.32)
		mall.watch(beam,beam.transform*beam.get_aabb())
		light(beam,Vector3.DOWN*.64,"99c6ff",2.84,7.44)
	_rail(map,mall,0.)
	for i in 5:
		var x = mid.x-8+i*3.32
		box(map.street,Vector3(x,FLOOR+.014,mid.y+4.8),Vector3(.1,.015,4.76),"efe8aa")
		if i == 1 or i == 4:
			continue
		var p = Vector2(x+1.66,mid.y+4.87)
		var car = map._place("Van" if i==0 else "Coupe",p.x,p.y,FLOOR,PI/2)
		map.traffic.vehicles.register(car)
		map._block(p,Vector2(1.43,2.64))
		shade(map.street,car.position+Vector3.UP*.021,1.99,3.54)
		mall.watch(car,car.transform*car.get_aabb())
	var sign = group(map.street,Vector3(mid.x-1.5,-1.13,mid.y-7.31))
	mall.neon(sign,Vector3.ZERO,"P1   /   PARKING",1.24,"83fff5")
	var gate = group(map.street,Vector3(mid.x+14.7,3.08,mid.y))
	gate.rotation.y = PI/2
	box(gate,Vector3.ZERO,Vector3(6.54,1.1,.19),"242644")
	mall.neon(gate,Vector3(0,0,.12),"P1   PARKING",.76,"83fff5")
	mall.watch(gate,gate.transform*AABB(Vector3(-3.3,-.56,-.1),Vector3(6.6,1.12,.2)))
	step(0.)

func _wall(map,mall,offset,width,yaw):
	var p = center+offset
	var wall = map._place("GarageWall",p.x,p.y,FLOOR,yaw)
	wall.scale.x = width
	map._block(p,Vector2(.54,width/2+.24) if yaw else Vector2(width/2+.24,.54))
	mall.watch(wall,wall.transform*wall.get_aabb())
	if offset.x == 10.5:
		_rail(map,mall,offset.y)

func _rail(map,mall,z):
	var at = center+Vector2(10.5,z)
	var rail = group(map.street,Vector3(at.x,FLOOR+DROP*.5,at.y))
	rail.rotation.z = atan2(DROP,RUN)
	var length = Vector2(RUN,DROP).length()
	box(rail,Vector3.UP*.41,Vector3(length,.94,.18),"377e91")
	box(rail,Vector3.UP*.88,Vector3(length,.13,.25),"172036")
	box(rail,Vector3.UP*.73,Vector3(length,.045,.19),"+77e8e4")
	if z == 0:
		map._block(at,Vector2(4.62,.42))
	mall.watch(rail,rail.transform*AABB(Vector3(-length*.5,0,-.12),Vector3(length,.95,.24)))

func _belt(map,side):
	var assembly := MultiMeshInstance3D.new()
	var belt := MultiMesh.new()
	belt.transform_format = MultiMesh.TRANSFORM_3D
	belt.mesh = map.models.Tread
	belt.instance_count = STEPS
	assembly.multimesh = belt
	assembly.position = Vector3(center.x+6,FLOOR,center.y+side*1.6)
	map.street.add_child(assembly)
	for i in STEPS:
		var x = i*RUN/STEPS
		var at = Vector3(x,DROP*x/RUN-.073,0)
		belt.set_instance_transform(i,Transform3D(Basis.IDENTITY,at))
	belts.append(assembly)
	for end in [0,1]:
		var at = assembly.position+Vector3((RUN+1.4)*end-.7,DROP*end+.02,0)
		for s in [-1,1]:
			var arrow = box(map.street,at+Vector3(0,0,s*.24),Vector3(.18,.028,.75),"+62ffe5" if side>0 else "+ffd051")
			arrow.rotation.y = -side*s*.82

func step(time):
	for i in belts.size():
		var offset = fposmod((2*i-1)*time*SPEED,RUN/STEPS)
		# Loop one pitch of travel; all identical treads share a single draw.
		belts[i].position.x = center.x+6+offset
		belts[i].position.y = FLOOR+DROP*offset/RUN

func carry(pos: Vector3,dt: float) -> Vector3:
	var d = Vector2(pos.x,pos.z)-center
	if d.x >= 6 and d.x <= 15 and absf(d.y) < 3.2 and absf(d.y) > .3:
		pos.x += signf(d.y)*minf(dt*SPEED,RUN+.5)
	return pos

func sight_lines(hero: Vector3):
	surface.set_shader_parameter("cutaway",Vector3(hero.x,hero.z,clampf(-hero.y*2.35,0,6)))
