extends RefCounted

const Fade = preload("res://foreground_fade.gd")

const BED_HALF = Vector2(.78,1.31)
const FLAT = Vector3(1,0,1)
const DRAG = {Flamingo=3.0,Surfboard=4.8,IceCart=2.35,Umbrella=5.8,Suitcase=7.6}
const PUSH = {Flamingo=5.3,Surfboard=9.4,IceCart=5.8,Umbrella=3.2,Suitcase=2.5}
var items := []

func build(map):
	var kit = preload("res://models/block/beach_movers.glb").instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		map.models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()
	for block in map.blocks:
		var mid = block.rect.get_center()
		match block.kind:
			"hotel":
				for side in [-1,1]:
					_place(map,"Suitcase",mid+Vector2(6.5*side,1.25),side*.37)
			"beach":
				for side in [-1,1]:
					_place(map,"Umbrella",mid+Vector2(3.47,3.55)*side)
					var bed = _place(map,"Lounger",mid+Vector2(4.48,3.25)*side)
					map.obstacles.append(bed.rect)
				_place(map,"Surfboard",mid+Vector2(-2.2,0),-.54)
	for channel in map.beach.channels:
		_place(map,"Flamingo",channel.get_center()+Vector2(2.6,0),-.73)
	for pos in [Vector2(-34,-4.78),Vector2(-5.4,-34.78),Vector2(3.85,-5.4)]:
		_place(map,"IceCart",pos)
	_place(map,"Surfboard",Vector2(4.13,-.97),.33)
	_place(map,"Flamingo",Vector2(-3.32,1),.76)

func _place(map,kind,at,yaw := 0.0):
	var home = Vector3(at.x,map.elevation(at),at.y)
	var root = map.group(map.street,home)
	var model = MeshInstance3D.new()
	model.name = kind
	model.mesh = map.models[kind]
	root.add_child(model)
	var item = {root=root,model=model,home=home,yaw=yaw,mover=kind,ball=kind=="Flamingo",struck=[]}
	if kind=="IceCart":
		item.wheels = []
		for x in [-.45,.45]:
			for z in [-.51,.51]:
				var fork = map.group(model,Vector3(x,.164,z))
				var wheel = MeshInstance3D.new()
				wheel.mesh = map.models.ScoopWheel
				fork.add_child(wheel)
				item.wheels.append(wheel)
	var size = model.get_aabb().size
	map.shade(root,Vector3.UP*.029,size.x*1.35,size.z*1.18)
	_restore(item)
	items.append(item)
	return item

func _restore(item):
	item.root.show()
	item.root.transform = Transform3D(Basis(Vector3.UP,item.yaw),item.home)
	item.model.transform = Transform3D.IDENTITY
	Fade.apply(item.model,0.)
	item.speed = Vector3.ZERO
	item.height = 0.
	item.lift = 0.
	item.tilt = 0.
	item.spin = 0.
	item.current = -1.
	item.floating = false
	item.struck.clear()
	if item.mover=="Lounger":
		item.hp = 2
		item.rect = Rect2(_xz(item.home)-BED_HALF,2*BED_HALF)
	for wheel in item.get("wheels",[]):
		wheel.basis = Basis.IDENTITY
		wheel.get_parent().basis = Basis.IDENTITY

func reset(map):
	# A moved barrier may now occupy another one's home.
	for item in items:
		if item.mover=="Lounger" and item.root.visible:
			map.remove_block(item.rect)
	for item in items:
		_restore(item)
		if item.mover=="Lounger":
			map.add_block(item.rect)

func _xz(pos):
	return Vector2(pos.x,pos.z)

func _push_bed(game,item,motion):
	var next = _xz(game.hero.position+motion)
	if not item.rect.has_point(next):
		return
	var offset = next-item.rect.get_center()
	var margin = BED_HALF-offset.abs()
	var push = Vector2(motion.x,0) if margin.x<margin.y else Vector2(0,motion.z)
	if push.dot(offset)>=0:
		return
	var target = Rect2(item.rect.position+push.limit_length(.24)*.74,item.rect.size)
	var map = game.district
	var at = target.get_center()
	# Reserve a grid cell around solids so a moved lounger cannot seal a passage.
	if map.ring(at)>2.8 or target.has_point(_xz(game.hero.position)):
		return
	for rect in map.obstacles:
		if rect!=item.rect and target.grow(.72).intersects(rect):
			return
	for channel in map.beach.channels:
		if target.grow(.9).intersects(channel):
			return
	for stop in map.stops:
		if target.grow(1.).has_point(stop):
			return
	for crate in game.loot.crates:
		if target.grow(.91).has_point(_xz(crate.node.position)):
			return
	for enemy in game.enemies:
		if target.has_point(_xz(enemy.node.position)):
			return
	for mission in game.mission.contracts():
		for actor in mission.crew.members:
			if target.has_point(_xz(actor.position)):
				return
	if is_instance_valid(game.sidekick.model) and target.has_point(_xz(game.sidekick.model.position)):
		return
	map.remove_block(item.rect)
	item.rect = target
	map.add_block(target)
	item.root.position = Vector3(at.x,map.elevation(at),at.y)
	for enemy in game.enemies:
		enemy.repath = 0.

func first_hit(start,end,closest):
	var distance = start.distance_squared_to(closest.point) if closest else INF
	for item in items:
		if not item.root.visible or item.tilt>0 or item.mover not in ["Lounger","Umbrella","Suitcase"]:
			continue
		# Extend low props to the game's fixed aim height, not across the whole canopy.
		var half = Vector3(.42,.7,.98) if item.mover=="Lounger" else Vector3(.32,.7,.32)
		var bounds = AABB(item.root.position+Vector3.UP*half.y-half,half*2)
		var point = bounds.intersects_segment(start,end)
		if point!=null and start.distance_squared_to(point)<distance:
			distance = start.distance_squared_to(point)
			closest = {gate=item,point=point}
	return closest

func hit(game,item,amount):
	if not item.root.visible:
		return
	if item.mover!="Lounger":
		_kick(game,item,(item.root.position-game.hero.position)*FLAT)
		return
	item.hp -= amount
	game.spray(item.root.position+Vector3.UP*.45,"+3cffee",8)
	if item.hp>0:
		game.sound("bounce")
		return
	game.sound("clear")
	game.district.remove_block(item.rect)
	item.root.hide()
	for enemy in game.enemies:
		enemy.repath = 0.

func blast(game,center,radius):
	for item in items:
		var delta = (item.root.position-center)*FLAT
		if delta.length()<radius+.5:
			if item.mover=="Lounger":
				hit(game,item,2)
			else:
				_kick(game,item,delta)

func _kick(game,item,away):
	var dir = Vector3.RIGHT if away.is_zero_approx() else away.normalized()
	if item.mover=="Suitcase":
		if item.tilt>0:
			return
		var pos = item.root.position
		var side = dir.cross(Vector3.UP)
		game.loot._spawn(game,pos,pos+dir*1.3+side*.78,"Cash",10)
		game.loot._spawn(game,pos,pos+dir*1.3-side*.78,"Medkit",25)
	if item.mover=="Umbrella" or item.mover=="Suitcase":
		item.root.rotation.y = 0.
		item.tilt = maxf(item.tilt,.01)
	item.struck.clear()
	game.district.traffic.props._kick(item,dir,PUSH[item.mover])

func step(game,dt,motion):
	dt = minf(dt,.1)
	var next = game.hero.position+motion
	for item in items:
		if not item.root.visible:
			continue
		if item.mover=="Lounger":
			_push_bed(game,item,motion)
			continue
		var away = (item.root.position-next)*FLAT
		if item.mover in ["Umbrella","IceCart"]:
			Fade.apply(item.model,.78*(1.-smoothstep(1.1,2.4,away.length())))
		if item.ball or item.mover=="Surfboard":
			if _current(game,item,dt):
				continue
		if away.length_squared()<.91 and away.dot(motion)>0 and item.speed.length_squared()<4:
			_kick(game,item,away)
		if item.speed.is_zero_approx() and item.lift==0 and item.tilt==0:
			continue
		_advance(game,item,dt)

func _current(game,item,dt):
	var beach = game.district.beach
	var pos = item.root.position
	if beach.high:
		for channel in beach.channels:
			if not channel.has_point(_xz(pos+item.speed*dt)) and not channel.has_point(_xz(pos)):
				continue
			# Floating props ride the water instead of using the actors' dry-land projection.
			var water = channel.grow(-.68)
			var wave = beach.elapsed*3.1+pos.z
			pos.x += item.current*dt*.94
			if pos.x<water.position.x or pos.x>water.end.x:
				item.current = 1. if pos.x<water.position.x else -1.
			pos.x = clampf(pos.x,water.position.x,water.end.x)
			pos.z = clampf(pos.z+dt*.22*sin(wave),water.position.y,water.end.y)
			pos.y = .215+.039*cos(wave)
			item.root.position = pos
			item.model.position.y = 0.
			item.model.rotation.z = .085*sin(wave)
			item.height = 0.
			item.lift = 0.
			item.speed = Vector3.ZERO
			item.floating = true
			return true
	if item.floating:
		item.floating = false
		item.root.position.y = game.ground(pos)
		item.model.rotation.z = 0.
	return false

func _advance(game,item,dt):
	var old = item.root.position
	var kind = item.mover
	var wind = kind=="Umbrella" and game.weather.intensity>.67
	if wind:
		item.speed = item.speed.move_toward(Vector3(2.5,0,3.3),9.*dt)
	var target = old+item.speed*dt
	var pos = game.district.constrain(target)
	var normal = (pos-target)*FLAT
	if normal.length_squared()>.000001:
		item.speed = item.speed.bounce(normal.normalized())*.56
	pos.y = game.ground(pos)
	item.root.position = pos
	var travel = (pos-old)*FLAT
	if kind=="IceCart" or kind=="Surfboard":
		if kind=="IceCart":
			# Convert the curb drop to wheel speed; climbing costs the same energy.
			var energy = item.speed.length_squared()+48.*(old.y-pos.y)
			item.speed = item.speed.normalized()*sqrt(maxf(0.,energy))
			game.district.traffic.props._roll_cart(item,travel,dt)
		elif not travel.is_zero_approx():
			item.root.rotation.y = atan2(-travel.x,-travel.z)
		if item.speed.length_squared()>4:
			for enemy in game.enemies:
				var id = enemy.node.get_instance_id()
				if enemy.rising<=0 and id not in item.struck and pos.distance_squared_to(enemy.node.position)<1.02:
					item.struck.append(id)
					game.stun_enemy(enemy,1.3,true)
	elif kind=="Flamingo":
		item.lift -= 12.*dt
		item.height += item.lift*dt
		if item.height<=0:
			item.height = 0.
			item.lift = -item.lift*.62 if item.lift<-.65 else 0.
		item.model.position.y = item.height
		item.model.rotation.z = item.height*.58
		item.root.rotation.y += travel.length()*.45
	elif kind=="Umbrella":
		item.tilt = move_toward(item.tilt,1.3 if wind else .89,dt*4.3)
		item.spin += travel.length()/1.34
		item.model.basis = Basis(item.axis,item.tilt)*Basis(Vector3.UP,item.spin)
		# Keep the rim grounded and the hub above its moving shadow.
		item.model.position = -item.axis.cross(Vector3.UP)*1.6*sin(item.tilt)
		item.model.position.y = maxf(0,1.34*sin(item.tilt)-1.6*cos(item.tilt))
	else:
		item.tilt = minf(PI/2,item.tilt+dt*5.5)
		item.model.basis = Basis(item.axis,item.tilt)
		item.model.position.y = (.22*absf(item.axis.x)+.34*absf(item.axis.z))*sin(item.tilt)
	if not wind:
		item.speed = item.speed.move_toward(Vector3.ZERO,dt*DRAG[kind])
