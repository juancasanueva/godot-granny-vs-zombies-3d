extends Node3D

# Effects advance on the simulation clock so pause and replay also stop particles.
var art
var flash: OmniLight3D
var cloud := GradientTexture2D.new()
var debris := []
var rng := RandomNumberGenerator.new()
var fragments = preload("res://fragments.gd").new()
var pulse := 0.0
var droplet := SphereMesh.new()
var fire_cloud := QuadMesh.new()

func setup(factory):
	art = factory
	name = "StreetFX"
	rng.seed = 1985
	droplet.radial_segments = 9
	droplet.rings = 4
	var fire_material := ShaderMaterial.new()
	fire_material.shader = preload("res://blast.gdshader")
	fire_cloud.material = fire_material
	flash = art.light(self, Vector3.ZERO, "ffb747", 0.0, 4.65)
	flash.name = "Flash"
	cloud.gradient = Gradient.new()
	cloud.gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.42), Color(1,1,1,0)])
	cloud.gradient.offsets = PackedFloat32Array([0.0,0.35,1.0])
	cloud.fill = GradientTexture2D.FILL_RADIAL
	cloud.fill_from = Vector2(0.5,0.5)
	cloud.fill_to = Vector2(0.5,1.0)

func clear():
	for piece in debris:
		piece.node.free()
	debris.clear()
	flash.light_energy = 0
	pulse = 0

func _add(node, kind, life, velocity := Vector3.ZERO):
	debris.append({node=node, kind=kind, life=life, length=life, velocity=velocity, size=node.scale})

func _puff(pos, tint, diameter, velocity, life):
	var sprite := Sprite3D.new()
	sprite.texture = cloud
	sprite.pixel_size = diameter/64
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.shaded = false
	sprite.modulate = tint
	sprite.position = pos
	add_child(sprite)
	_add(sprite, "puff", life, velocity)

func shoot(pos, direction):
	pulse = 0.106
	flash.position = pos
	var bloom = art.group(self,pos)
	bloom.name = "Flare"
	bloom.rotation.y = atan2(direction.x,direction.z)
	art.ball(bloom, Vector3(0,0,0.115), Vector3(0.275,0.29,0.59), "+fffac0")
	for i in 7:
		var ray = art.group(bloom)
		ray.rotation.z = i*TAU/7.0+rng.randf_range(-0.15,0.15)
		var spike = art.tube(ray,Vector3(0,0.132,0.201),0.077,0, rng.randf_range(0.36,0.85),"+ffbe47",5)
		spike.rotation.x = rng.randf_range(0.2,1.4)
	_add(bloom,"glint",0.086)
	_puff(pos,Color(1.0,0.67,0.19,0.51),1.64,Vector3.ZERO,0.139)
	for i in 3:
		_puff(pos+direction*i*0.15,Color(0.80,0.78,0.72,0.29),rng.randf_range(0.4,0.66),
			Vector3(rng.randf_range(-0.55,0.1),0.8,0)+direction*(0.66+i*0.33),0.53)
	# A tumbling gold pellet bounces off the pavement.
	var chip = art.tube(self,pos-direction*0.58,0.039,0.04,0.144,"e49e32",7)
	_add(chip,"chip",1.33,direction.cross(Vector3.UP)*2.1+Vector3.UP*2.33)

func melon(parent):
	var fruit = art.group(parent)
	art.ball(fruit,Vector3.ZERO,Vector3.ONE*0.49,"129746")
	for i in 6:
		var stripe = art.ball(fruit,Vector3.ZERO,Vector3(0.52,0.5,0.12),"9be83c")
		stripe.rotation.y = PI*i/6.0
	art.hoop(fruit,Vector3.ZERO,0.25,0.024,"+ff5267")
	art.ball(fruit,Vector3(0.08,0.26,0),Vector3(0.27,0.08,0.12),"65c737").rotation.z = 0.45
	return fruit

func fizz(parent, direction):
	var soda = art.group(parent)
	soda.rotation.y = atan2(direction.x,direction.z)
	art.ball(soda,Vector3.ZERO,Vector3(0.34,0.34,0.67),"+33cbff")
	art.ball(soda,Vector3(0,0,0.22),Vector3(0.31,0.31,0.35),"f51564")
	art.hoop(soda,Vector3(0,0,-0.12),0.17,0.037,"+ffb130").rotation.x = PI/2
	art.ball(soda,Vector3(0,0,-0.48),Vector3(0.19,0.19,0.68),"+ff8b21")
	return soda

func fizz_trail(pos, direction):
	_puff(pos,Color(0.65,0.89,1.0,0.63),0.48,Vector3.UP*0.68,0.43)
	_puff(pos-direction*0.19,Color(1.0,0.63,0.21,0.94),0.34,-direction,0.17)

func soda_burst(pos, radius, tint):
	detonate(pos,radius*0.77)
	var ripple = art.hoop(self,pos+Vector3.UP*0.17,radius/3.0,0.026,"+"+tint)
	_add(ripple,"ring",0.34)
	for i in 12:
		var ray = Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12.0)
		var bubble = art.ball(self,pos+ray*0.43+Vector3.UP*0.58,Vector3.ONE*(0.14+0.085*(i%3)),"+"+tint)
		_add(bubble,"bubble",0.44,ray*radius*2.35+Vector3.UP*(2+i%4))

func wave(pos):
	detonate(pos, 2.45)
	var ring = art.hoop(self,pos+Vector3.UP*0.12,1.0,0.016,"+ff993e")
	_add(ring,"ring",0.36)
	_puff(pos+Vector3.UP,Color(1,0.71,0.22,0.67),2.43,Vector3.UP,0.36)

func uproot(pos):
	landing(pos)
	var ring = art.hoop(self,pos+Vector3.UP*0.16,0.86,0.026,"+c3ed45")
	_add(ring,"ring",0.48)
	for i in 22:
		var ray = Vector3.RIGHT.rotated(Vector3.UP,TAU*i/22)
		var tint = "+ffbf25" if i%2 else "91de32"
		var leaf = art.ball(self,pos+ray*0.83+Vector3.UP*0.2,Vector3(0.13,0.36,0.065),tint)
		leaf.rotation = Vector3(i*1.6,i*0.4,i*1.1)
		_add(leaf,"bubble",0.76,ray*(1.9+i%3)+Vector3.UP*(2.5+i%4))

func slime_target(parent, radius: float):
	var mark = art.group(parent)
	mark.top_level = true
	mark.hide()
	art.hoop(mark,Vector3.ZERO,radius,0.038,"+c3ff30")
	var glob = art.ball(mark,Vector3.ZERO,Vector3.ONE*0.43,"+adf21f")
	glob.name = "Glob"
	art.ball(glob,Vector3(-0.2,0.27,0.21),Vector3.ONE*0.48,"+eaff9b")
	art.ball(glob,Vector3(0.13,-0.28,-0.24),Vector3.ONE*0.52,"79ae12")
	return mark

func slime_splash(pos: Vector3):
	_puff(pos,Color("b1ef45"),1.8,Vector3.UP*0.75,0.51)
	for i in 12:
		var ray = Vector3.RIGHT.rotated(Vector3.UP,TAU*i/12)
		var drop = art.ball(self,pos,Vector3.ONE*(0.1+0.039*(i%4)),"+98db16")
		_add(drop,"bubble",0.48,ray*2.35+Vector3.UP*(2+i%3))

func music_note(pos: Vector3, toward_camera: Vector3):
	var note = art.group(self,pos)
	note.rotation.y = atan2(toward_camera.x,toward_camera.z)
	note.rotation.z = -0.22
	art.ball(note,Vector3.ZERO,Vector3(0.23,0.17,0.13),"+ff45c9")
	art.box(note,Vector3(0.077,0.17,0),Vector3(0.064,0.36,0.064),"+ff45c9")
	art.box(note,Vector3(0.139,0.31,0),Vector3(0.17,0.09,0.066),"+ff45c9")
	_add(note,"bubble",0.65,Vector3.UP*3.65)

func fault_line(parent, direction: Vector3, span: float, width: float):
	var mark = art.group(parent)
	mark.top_level = true
	mark.global_position = parent.global_position
	mark.global_position.y = 0.17
	mark.rotation.y = atan2(direction.x,direction.z)
	mark.set_meta("span",span)
	for side in [-1,1]:
		art.box(mark,Vector3(side*width/2,0,span/2),Vector3(0.046,0.022,span),"+ff5417")
	art.box(mark,Vector3(0,0,span),Vector3(width,0.024,0.05),"+ffb11a")
	for i in floori(span):
		var fissure = art.box(mark,Vector3(0,0,i+0.5),Vector3(0.085,0.023,1.08),"+ff521b")
		fissure.rotation.y = 0.39 if i%2 else -0.39
	art.box(mark,Vector3(0,0.02,0),Vector3(0.13,0.026,1),"+ffc947").name = "Countdown"
	return mark

func split_asphalt(mark, span):
	get_parent().district.marks.fracture(mark.global_transform,span)
	for i in floori(span):
		var pos = mark.to_global(Vector3(rng.randf_range(-0.2,0.2),0,i+0.5))
		var slab = art.box(self,pos,Vector3(0.37,0.18,0.52),"675970" if i%2 else "443d54")
		var velocity = Vector3.UP*rng.randf_range(2.4,5.2)+mark.basis.x*rng.randf_range(-1.6,1.6)
		_add(slab,"chip",0.85,velocity)
		_puff(pos,Color("ff942d"),0.54,Vector3.UP*2,0.32)

func haunting(parent, pos: Vector3, radius: float):
	# Parent owns cleanup, but its rotation and size must not move the target.
	var circle = art.group(parent)
	circle.top_level = true
	circle.global_transform = Transform3D(Basis.IDENTITY,pos)
	art.hoop(circle,Vector3.ZERO,radius,0.048,"+cc54ff")
	art.hoop(circle,Vector3.UP*0.01,radius,0.026,"+64fbe7").name = "Countdown"
	for i in 12:
		var ray = Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12)
		var rune = art.box(circle,ray*(radius-0.18),Vector3(0.17,0.038,0.17),"+e780ff")
		rune.rotation.y = i*TAU/12 + PI/4
	return circle

func apparitions(pos: Vector3, toward_camera: Vector3):
	for i in 3:
		var ray = toward_camera.rotated(Vector3.UP,TAU*i/3)
		var ghost = art.group(self,pos+ray*0.85)
		ghost.rotation.y = atan2(toward_camera.x,toward_camera.z)
		art.ball(ghost,Vector3.ZERO,Vector3(0.59,0.71,0.51),"+99fff0")
		art.tube(ghost,Vector3(0,-0.38,0),0.025,0.28,0.61,"+7ac9f5")
		for side in [-1,1]:
			art.ball(ghost,Vector3(side*0.114,0.105,0.218),Vector3(0.085,0.16,0.071),"321741")
		art.ball(ghost,Vector3(0,-0.067,0.248),Vector3(0.095,0.13,0.062),"321741")
		_add(ghost,"bubble",0.76,Vector3.UP*(5.6+i*0.7)+ray*0.48)
		_puff(ghost.position,Color("be59f2"),1.8,Vector3.UP*1.6,0.68)

func skid(pos: Vector3, direction: Vector3):
	_puff(pos+Vector3.UP*0.16,Color("d1b798"),0.55,-direction*1.9+Vector3.UP*0.35,0.36)

func landing(pos: Vector3):
	for i in 9:
		var out = Vector3.RIGHT.rotated(Vector3.UP,TAU*i/9.0)
		_puff(pos + out*0.42 + Vector3.UP*0.16,Color("d1b798"),0.55,out*1.9+Vector3.UP*0.35,0.36)

func breach(pos: Vector3, size_factor: float):
	var hole = art.group(self, pos + Vector3.UP * 0.024)
	hole.name = "Breach"
	hole.scale *= size_factor
	art.tube(hole, Vector3.ZERO, 0.79, 0.76, 0.025, "17131c", 11)
	var palette = ["716f77", "89858a", "646572"] if pos.y < 0.05 else ["afb0b9", "898991", "cbbeaf"]
	for i in 9:
		var angle = TAU * i / 9.0
		var outward = Vector3(sin(angle), 0, cos(angle))
		var rock = art.tube(hole, outward * 0.65, 0.26, 0.21, 0.19, palette[i % 3], 5)
		rock.scale.z *= rng.randf_range(1.03, 1.43)
		rock.rotation = Vector3(rng.randf_range(0.33, 0.68), angle, rng.randf_range(-0.2, 0.2))
		var chip = art.box(self, pos + outward * 0.29, Vector3(0.15, 0.12, 0.21), palette[i % 3])
		var velocity = outward * rng.randf_range(1.1, 2.45) + Vector3.UP * rng.randf_range(2.4, 4.5)
		_add(chip, "chip", rng.randf_range(0.87, 1.41), velocity)
		if i % 2 == 0:
			_puff(pos + outward * 0.36, Color(0.72,0.68,0.61,0.51), 1.24, outward + Vector3.UP * 0.66, 0.9)
	_add(hole, "breach", 2.1)

# One small mesh batch per impact. Once the drops land, the same instances
# become puddles and need no further simulation until they fade.
func _batch(count: int, pos: Vector3, label: String, mesh: Mesh) -> MultiMeshInstance3D:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = count
	var node := MultiMeshInstance3D.new()
	node.name = label
	node.multimesh = batch
	node.position = pos
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

func _height(pos: Vector3) -> float:
	return get_parent().ground(pos)+0.025

func impact(pos: Vector3, direction: Vector3, fatal: bool):
	var stains := 38 if fatal else 16
	var flecks := 48 if fatal else 32
	var spray = _batch(stains + flecks, pos, "Splatter" if fatal else "BloodSpray", droplet)
	spray.material_override = art.material("cc091b" if fatal else "f20d25")
	spray.material_override.roughness = 0.85
	spray.material_override.metallic_specular = 0.04
	var paths := []
	var side := direction.cross(Vector3.UP)
	for i in stains:
		var speed = rng.randf_range(1.0, 4.8 if fatal else 3.3)
		var velocity = direction * speed + side * rng.randf_range(-1.9,1.9)
		velocity.y = rng.randf_range(0.35, 4.65 if fatal else 3.18)
		var width = rng.randf_range(0.06, 0.23 if fatal else 0.16)
		var origin = Vector3.UP * rng.randf_range(0.93,1.42) + side * rng.randf_range(-0.2,0.2)
		if i % 4 == 3:
			velocity *= -0.63
		if fatal and i >= stains - 7:
			# A larger, irregular pool under a fallen zombie.
			origin = Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * rng.randf_range(0.08,0.47)
			width = rng.randf_range(0.24,0.44)
		paths.append({start=origin, v=velocity, width=width, landed=false})
	# A wider, faster fan clears the silhouette even when a crowd overlaps.
	for i in flecks:
		var angle = rng.randf_range(-1.35,1.35) + (PI if i % 4 == 0 else 0.0)
		var velocity = direction.rotated(Vector3.UP,angle) * rng.randf_range(2.4,6.1)
		velocity.y = rng.randf_range(-0.6,6.4 if fatal else 5.2)
		var origin = Vector3.UP*rng.randf_range(1.0,1.65) + side*rng.randf_range(-0.3,0.3)
		paths.append({start=origin, v=velocity, width=rng.randf_range(0.048,0.115), landed=false})
	_add(spray, "blood", 10.0 if fatal else 6.4)
	debris.back().paths = paths
	debris.back().stains = stains
	debris.back().contacts = []
	_blood_step(debris.back(), 0.0)
	_puff(pos + Vector3.UP * 1.21, Color(0.76,0.022,0.075,0.55), 1.54 if fatal else 0.93,
		direction * 1.8 + Vector3.UP * 0.58, 0.35)

func _blood_step(bit, age: float):
	if bit.paths.is_empty():
		return
	# Retire the fine spray together, leaving only the original pavement marks.
	var fine_scale = 1.0-smoothstep(0.18,0.52,age)
	if fine_scale <= 0.0 and bit.paths.size() > bit.stains:
		bit.paths.resize(bit.stains)
		bit.node.multimesh.visible_instance_count = bit.stains
	var moving = bit.paths.size() > bit.stains
	for i in bit.paths.size():
		var drop = bit.paths[i]
		if drop.landed:
			continue
		var point: Vector3 = drop.start + drop.v * age - Vector3.UP * (8.5 * age * age)
		var floor_y = _height(point + bit.node.position) - bit.node.position.y
		var width: float = drop.width
		if i >= bit.stains:
			width = maxf(0.001,width*fine_scale*smoothstep(floor_y,floor_y+0.24,point.y))
		var basis: Basis
		if point.y <= floor_y:
			drop.landed = true
			point.y = floor_y + (i % 5) * 0.001
			basis = Basis(Vector3.UP, atan2(drop.v.x,drop.v.z)) * Basis.from_scale(Vector3(width*1.4,0.009,width*2.45))
			if i < bit.stains:
				_record_stain(bit,point+bit.node.position,basis)
		else:
			moving = true
			var speed: Vector3 = drop.v - Vector3.UP * (17.0 * age)
			var stretch = 1.0 + minf(3.5, speed.length()*0.73)
			basis = Basis(Quaternion(Vector3.UP,speed.normalized())) * Basis.from_scale(Vector3(width,width*stretch,width))
		bit.node.multimesh.set_instance_transform(i, Transform3D(basis,point))
	if not moving:
		bit.paths.clear()

# Keep the landed ellipse even after the flight paths retire. Expand by
# half a boot width so the edge of a sole can catch a stain.
func _record_stain(bit, pos: Vector3, basis: Basis):
	var center = Vector2(pos.x,pos.z)
	var x = Vector2(basis.x.x,basis.x.z)
	var z = Vector2(basis.z.x,basis.z.z)
	var patch = Transform2D(x*0.5+x.normalized()*0.12,z*0.5+z.normalized()*0.12,center)
	bit.contacts.append(patch.affine_inverse())
	var reach = Vector2.ONE*patch.y.length()
	var bounds = Rect2(center-reach,reach*2)
	bit.bounds = bounds if bit.contacts.size() == 1 else bit.bounds.merge(bounds)

func blood_at(pos: Vector3) -> bool:
	var foot := Vector2(pos.x,pos.z)
	for bit in debris:
		if bit.kind != "blood" or bit.contacts.is_empty() or not bit.bounds.has_point(foot):
			continue
		for contact in bit.contacts:
			if (contact*foot).length_squared() <= 1.0:
				return true
	return false

func detonate(pos: Vector3, radius: float):
	if get_parent().district:
		get_parent().district.marks.burn(pos,radius)
	var blast = art.group(self, pos + Vector3.UP*0.19)
	blast.name = "Blast"
	var light = art.light(blast, Vector3.UP*1.13, "ff982f", 15.0, radius*2.5)
	light.name = "Light"
	_add(blast, "blast", 0.78)
	_puff(blast.position + Vector3.UP*0.52, Color(1,0.69,0.20,0.91), radius*2.29, Vector3.UP, 0.34)
	# Outward flame tongues leave an open center around Granny.
	for i in 17:
		var axis = Vector3.RIGHT.rotated(Vector3.UP, TAU*i/17.0)
		var ray = axis * rng.randf_range(0.54,1.04)
		ray.y = rng.randf_range(0.04,0.33) if i%3 else rng.randf_range(0.43,0.95)
		var flame = art.group(self, blast.position + axis*0.41)
		flame.quaternion = Quaternion(Vector3.UP, ray.normalized())
		var length = radius * rng.randf_range(0.47,0.95)
		var shell = art.tube(flame,Vector3.ZERO,0.123,0.004,length,"+fa4912",7)
		var core = art.tube(flame,Vector3(0.01,0.02,0.045),0.099,0.008,length*0.88,"+ffde66",7)
		shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add(flame,"flame",rng.randf_range(0.16,0.31), ray*radius)
		if i%2 == 0:
			var plume := MeshInstance3D.new()
			plume.mesh = fire_cloud
			plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			plume.position = blast.position + axis*radius*0.29 + Vector3.UP*0.23
			plume.scale *= radius*rng.randf_range(0.68,1.05)
			add_child(plume)
			plume.set_instance_shader_parameter("seed",rng.randf_range(0,20))
			_add(plume,"plume",rng.randf_range(0.72,1.03),axis*radius*0.5)
	var scorch = art.shade(self,pos+Vector3.UP*0.019,radius,radius*0.89)
	_add(scorch,"stain",4.0)
	var embers = _batch(56, blast.position, "Embers", droplet)
	embers.material_override = art.material("+ff9c29")
	var sparks := []
	for i in embers.multimesh.instance_count:
		var v = Vector3.RIGHT.rotated(Vector3.UP,i*2.4)*radius*rng.randf_range(0.44,1.38)
		v.y = rng.randf_range(0.4,4.6)
		sparks.append(v)
	_add(embers,"embers",0.86)
	debris.back().sparks = sparks
	fragments.burst(self,blast.position,radius)

func _ember_step(bit, t: float):
	var age: float = t * bit.length
	for i in bit.sparks.size():
		var v: Vector3 = bit.sparks[i]
		var point = v * (1.0 - exp(-age*4.2))
		point.y = maxf(0.0,v.y*age-6.1*age*age)
		var width = 0.066 * (1.0 - t) * (1.0 + 0.38*sin(i*3.1+t*23.0))
		var stretch = 1.0 + 9.0 * exp(-age*9.0)
		var basis = Basis(Quaternion(Vector3.UP,v.normalized())) * Basis.from_scale(Vector3(width,width*stretch,width))
		bit.node.multimesh.set_instance_transform(i,Transform3D(basis,point))

func call_wave(at):
	for i in 3:
		var ring = art.hoop(self,at+Vector3.UP*(1.7-i*0.57),0.52+i*0.45,0.023,"+ff679f")
		_add(ring,"ring",0.48+i*0.12)

func alert(at,yaw):
	var mark = art.group(self,at+Vector3.UP*2.7)
	mark.rotation.y = yaw
	art.box(mark,Vector3.UP*0.23,Vector3(0.12,0.34,0.09),"+ff6398")
	art.ball(mark,Vector3.DOWN*0.08,Vector3.ONE*0.15,"+fff09e")
	_add(mark,"signal",0.85)

func heal(at,yaw,source := false):
	if source:
		_add(art.hoop(self,at+Vector3.UP*0.17,0.99,0.024,"+49ffbd"),"ring",0.6)
	var cross = art.group(self,at+Vector3.UP*2.48)
	cross.rotation.y = yaw
	for shape in [Vector3(0.53,0.17,0.10),Vector3(0.17,0.53,0.10)]:
		art.box(cross,Vector3.ZERO,shape,"+49ffad")
	_add(cross,"signal",0.86)

func dig_warning(at,duration):
	var mark = art.group(self,at+Vector3.UP*0.12)
	art.hoop(mark,Vector3.ZERO,0.92,0.035,"+ffbb49")
	for i in 8:
		var angle = TAU*i/8
		var dot = Vector3(sin(angle),0,cos(angle))*0.67
		art.box(mark,dot,Vector3(0.07,0.06,0.19),"+ff9137").rotation.y = angle
	_add(mark,"dig",duration)

func fall(actor, direction):
	actor.reparent(self)
	_add(actor,"fall",1.75)
	debris.back().pose = preload("res://death_pose.gd").new(actor,direction,art.DOG)

func step(dt):
	pulse = maxf(0,pulse-dt)
	flash.light_energy = 6.7 * pow(pulse/0.106,1.8)
	for i in range(debris.size()-1,-1,-1):
		var bit = debris[i]
		var node = bit.node
		bit.life -= dt
		if bit.life <= 0:
			node.free()
			debris.remove_at(i)
			continue
		var t = 1.0-bit.life/bit.length
		match bit.kind:
			"signal":
				node.position.y += dt*0.66
				node.scale = bit.size*minf(1,bit.life*4.5)
			"dig":
				node.scale = bit.size*(1.0-0.42*t)
				node.rotation.y = t*PI
			"blood":
				_blood_step(bit,bit.length-bit.life)
				if bit.life < 1:
					node.transparency = 1.0 - bit.life
			"blast":
				node.get_node("Light").light_energy = 15.0 * pow(maxf(0,1.0-t*2.7),2)
			"plume":
				node.set_instance_shader_parameter("age",t)
				node.scale = bit.size * (0.25 + 0.85*smoothstep(0,0.26,t) + t*0.28)
				node.position += (bit.velocity*5.0*exp(-6*t)+Vector3.UP*1.05)*dt
			"flame":
				var expansion = 1.0 - pow(1.0-t,3)
				node.position += bit.velocity * (2.1 * (1.0-t) * dt / bit.length)
				node.scale = bit.size * (1.0 - t*t) * Vector3(1.0+expansion,0.2+expansion,1.0+expansion)
			"embers":
				_ember_step(bit,t)
			"fragments":
				fragments.step(self,bit,dt)
			"breach":
				var lift = smoothstep(0.0, 0.18, bit.length - bit.life)
				var settle = smoothstep(0.0, 0.65, bit.life)
				node.scale = bit.size * Vector3(0.7 + 0.3*lift, lift, 0.7 + 0.3*lift) * settle
			"glint":
				node.scale = bit.size*(1-t*t)
			"puff":
				node.position += bit.velocity*dt
				node.modulate.a *= exp(-dt*3.1/bit.length)
				node.scale = bit.size*(1+1.6*t)
			"ring":
				node.scale = Vector3(1+3.6*t,1-t,1+3.6*t)
			"bubble":
				node.position += bit.velocity*dt
				bit.velocity.y -= 9.0*dt
				node.scale = bit.size*(1.0-t*t)
			"stain":
				node.scale = bit.size*minf(1,bit.life*1.9)
			"fall":
				bit.pose.step(bit.length-bit.life,bit.life)
				node.position.y = get_parent().ground(node.position)
			"chip":
				node.position += bit.velocity*dt
				bit.velocity.y -= dt*13
				node.rotation += Vector3(5,2,7)*dt
				var floor_y = _height(node.position)+0.017
				if node.position.y < floor_y:
					node.position.y = floor_y
					bit.velocity *= Vector3(0.61,-0.36,0.61)
					if absf(bit.velocity.y) < 0.23:
						node.rotation.z = PI/2
						bit.velocity = Vector3.ZERO
				node.scale = bit.size*minf(1,bit.life*4.0)
