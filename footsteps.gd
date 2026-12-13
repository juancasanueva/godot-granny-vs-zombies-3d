extends RefCounted

const MAX_WALKERS = 6
const MAX_PRINTS = 40
const SPRAY_TIME = 0.36

var layer: Node3D
var walkers := {}
var prints := []
var plane := PlaneMesh.new()
var surface := ShaderMaterial.new()

func _init():
	plane.size = Vector2(1.32,1.32)
	surface.shader = preload("res://footprint.gdshader")

func clear():
	walkers.clear()
	prints.clear()
	if layer:
		layer.free()
		layer = null

func step(game, dt: float):
	for i in range(prints.size()-1,-1,-1):
		var mark = prints[i]
		mark.age += dt
		if mark.age >= mark.lifetime:
			mark.node.free()
			prints.remove_at(i)
			continue
		mark.node.set_instance_shader_parameter("age",mark.age)
		if mark.spray:
			if mark.age >= SPRAY_TIME:
				mark.spray.free()
				mark.spray = null
			else:
				_arc(mark)

	# Rebuild the short list so despawned or offscreen walkers leave no state.
	var active := {}
	_walk(game,game.hero,dt,active)
	for enemy in game.enemies:
		if active.size() >= MAX_WALKERS+1:
			break
		if enemy.rising > 0 or enemy.hit > 0 or enemy.kind == game.DOG or enemy.kind in game.BOSSES:
			continue
		if enemy.node.position.distance_squared_to(game.hero.position) < 64.0:
			_walk(game,enemy.node,dt,active)
	walkers = active

func _walk(game, actor: Node3D, dt: float, active: Dictionary):
	var pos := actor.position
	var hero = actor == game.hero
	var stride = 1.18 if hero else 0.72
	var key := actor.get_instance_id()
	var gait = walkers.get(key)
	if not gait:
		active[key] = {last=pos, remaining=stride*0.45, side=1.0, blood=0.0}
		return
	var travel: Vector3 = pos-gait.last
	travel.y = 0
	var distance := travel.length()
	# Discard warps and knockback rather than drawing a trail through walls.
	if distance > dt*11.0+0.001:
		return
	active[key] = gait
	gait.last = pos
	gait.blood = maxf(0.0,gait.blood-dt*0.12)
	if distance < 0.0001:
		return
	gait.remaining -= distance
	if gait.remaining > 0.0:
		return
	# Don't replay missed strides after a long frame.
	gait.remaining = stride-fmod(-gait.remaining,stride)
	var heading := travel/distance
	var size = clampf(actor.scale.x,0.65,1.18)
	var contact = pos + Vector3.UP.cross(heading)*gait.side*0.185*size
	contact.y = game.ground(contact)+0.026
	var yaw = atan2(heading.x,heading.z)+gait.side*0.09
	if not hero and game.effects.blood_at(contact):
		gait.blood = 1.0
	_plant(game,contact,yaw,size,hero,gait.blood)
	gait.blood = maxf(0.0,gait.blood-0.18)
	gait.side *= -1.0

func _plant(game, pos: Vector3, yaw: float, size: float, hero: bool, blood: float):
	if not layer:
		layer = game.art.group(game)
		layer.name = "WetSteps"
	if prints.size() >= MAX_PRINTS:
		prints.pop_front().node.free()
	var wet = lerpf(0.58,1.0,game.weather.intensity)
	# Raised pavement and turf hold less standing water than the road.
	wet *= 1.0-0.58*smoothstep(0.03,0.15,pos.y)
	var stamp = game.art.put(layer,plane,pos,Vector3.ONE*size,"ffffff")
	stamp.material_override = surface
	stamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stamp.rotation.y = yaw
	var lifetime = 2.45 if hero else 1.55
	if blood > 0.0:
		stamp.position.y += 0.01
		lifetime += 1.9*blood
		stamp.set_instance_shader_parameter("blood",blood)
	stamp.set_instance_shader_parameter("lifetime",lifetime)
	stamp.set_instance_shader_parameter("water",wet)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = game.effects.droplet
	batch.instance_count = 2+roundi(wet*(10 if hero else 5))
	var spray := MultiMeshInstance3D.new()
	spray.name = "Splash"
	spray.multimesh = batch
	spray.material_override = game.art.material("+89cbf4")
	spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stamp.add_child(spray)
	var mark = {node=stamp, age=0.0, lifetime=lifetime, spray=spray, water=wet, blood=blood}
	prints.append(mark)
	_arc(mark)

# A low fan around the boot. The ellipsoids turn with the tangent of each arc.
func _arc(mark):
	var batch = mark.spray.multimesh
	for i in batch.instance_count:
		var axis = Vector3.BACK.rotated(Vector3.UP,i*2.4+mark.node.position.x)
		var duration = SPRAY_TIME*(0.68+0.08*(i%5))
		var t = minf(1.0,mark.age/duration)
		var reach = (0.25+0.07*(i%4))*mark.water
		var height = (0.16+0.07*(i%3))*mark.water
		var pos = axis*(0.12+reach*t) + Vector3.UP*height*4*t*(1.0-t)
		var tangent = axis*reach + Vector3.UP*height*4*(1.0-2.0*t)
		var width = (0.036+0.009*(i%3))*(1.0-smoothstep(0.68,1.0,t))
		var shape = Vector3(width,width*(1.0+tangent.length()*1.7),width)
		var basis = Basis(Quaternion(Vector3.UP,tangent.normalized()))*Basis.from_scale(shape)
		batch.set_instance_transform(i,Transform3D(basis,pos))
