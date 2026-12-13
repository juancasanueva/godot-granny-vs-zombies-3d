extends RefCounted

var items := []
var puddles := []
var driftwood := []
var falling := []
var ebb := 0

func build(map):
	var kit = preload("res://models/block/beach_breakers.glb").instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		map.models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()

	for at in [Vector2(-46,-15),Vector2(0,-52)]:
		_place(map,"Lifeguard",at,Vector2(1.48,1.37),4)
	for at in [Vector2(-29.45,-11.65),Vector2(5,-51)]:
		_place(map,"IceStand",at,Vector2(1.42,1.02),2)
	for at in [Vector2(-5.55,-6.05),Vector2(-39,-20),Vector2(2,-48)]:
		_place(map,"Cooler",at,Vector2(.59,.43))
	for block in map.blocks:
		if block.kind == "beach":
			# The flood channels run down streets. Keep the castles on the dunes.
			var mid = block.rect.get_center()
			var spots = [Vector2(-7.5,4),Vector2(7.5,4)]
			if mid.x < 0:
				spots = [Vector2(-5.7,3.8),Vector2(3,-4.5),Vector2(12.9,-1)]
			for offset in spots:
				_place(map,"Sandcastle",mid+offset,Vector2.ONE*.78)
			continue
		if block.kind != "restaurant":
			continue
		for side in [-1,1]:
			var table = block.rect.get_center()+Vector2(2.7*side,4.8)
			_place(map,"PatioTable",table,Vector2(.66,.55))
			for end in [-1,1]:
				var seat = _place(map,"PatioChair",table+Vector2(1.13*end,0),Vector2.ONE*.37)
				seat.node.rotation.y = -end*1.41
	# Only the walkable palms are interactive; the outer grove is a backdrop.
	for prop in map.beach.foreground:
		if prop.node is MeshInstance3D and prop.node.mesh == map.models.Palm:
			var p = prop.node.position
			var nut = _place(map,"Coconut",Vector2(p.x,p.z),Vector2.ONE*.43)
			nut.home = prop.node.transform*Vector3(.51,4.06,.22)
			nut.node.position = nut.home
	for rect in map.beach.channels:
		_place(map,"Treasure",rect.get_center()+Vector2.UP*3.3,Vector2(.68,.48))

func _place(map,kind,at,half,hp := 1):
	var node = map._place(kind,at.x,at.y,map.elevation(at))
	var rect = Rect2(at-half,half*2)
	# Tiny targets still need to intersect the level firing plane. A coconut
	# is dislodged by hitting its trunk, not by aiming up into the canopy.
	var height = maxf(node.get_aabb().size.y,1.45)
	var bounds = AABB(node.position-Vector3(half.x,0,half.y),Vector3(rect.size.x,height,rect.size.y))
	var solid = kind in ["Lifeguard","IceStand"]
	if kind != "Coconut":
		map.shade(node,Vector3.UP*.027,half.x*2.4,half.y*2.3)
	if solid:
		map.obstacles.append(rect)
		map.beach._watch(node,bounds)
		map.beach.foreground.back().parts.append(node)
	node.visible = kind != "Treasure"
	var item = {breaker=true,kind=kind,node=node,rect=rect,bounds=bounds,solid=solid,hp=hp,max_hp=hp}
	items.append(item)
	return item

func reset(map):
	for item in items:
		if item.solid and item.hp == 0:
			map.add_block(item.rect)
		item.hp = item.max_hp
		item.node.visible = item.kind != "Treasure"
		if item.kind == "Coconut":
			item.node.position = item.home
	for drop in falling:
		if drop.kind == "Lifeguard":
			drop.node.free()
	for spill in puddles:
		spill.node.free()
	for board in driftwood:
		board.free()
	puddles.clear()
	driftwood.clear()
	falling.clear()
	ebb = 0

func first_hit(start,end,closest):
	var distance = start.distance_squared_to(closest.point) if closest else INF
	for item in items:
		if item.hp <= 0 or not item.node.visible:
			continue
		var point = item.bounds.intersects_segment(start,end)
		if point != null and start.distance_squared_to(point) < distance:
			distance = start.distance_squared_to(point)
			closest = {gate=item,point=point}
	return closest

func blast(game,center,radius):
	var p = Vector2(center.x,center.z)
	for item in items:
		if p.distance_to(p.clamp(item.rect.position,item.rect.end)) <= radius:
			hit(game,item,item.hp)

func hit(game,item,amount):
	if item.hp <= 0 or not item.node.visible:
		return
	var map = game.district
	var p = item.node.position
	item.hp = maxi(0,item.hp-amount)
	if item.hp > 0:
		game.spray(p+Vector3.UP,"+ffc345",7)
		game.sound("clang")
		return
	if item.solid:
		map.remove_block(item.rect)
	item.node.hide()
	match item.kind:
		"Sandcastle":
			game.effects.landing(p)
		"Treasure","Cooler":
			var chest = item.kind == "Treasure"
			var kind = "Medkit" if not chest and p.x < 0 else "Cash"
			game.loot._spawn(game,p,p,kind,55 if chest else 25)
			game.spray(p+Vector3.UP*.55,"+ffbc35" if chest else "+76eedf",9)
			game.sound("bell")
		"Coconut":
			item.node.show()
			falling.append({kind=item.kind,node=item.node,start=p,age=0.})
			game.sound("whoosh")
		"IceStand":
			var spill = map._place("Sorbet",p.x,p.z,p.y+.026)
			puddles.append({node=spill,age=0.})
			for i in 12:
				var color = ["+ff5198","+98e7ff","+76eedf"][i%3]
				var scoop = game.art.ball(game.effects,p+Vector3.UP,Vector3.ONE*.26,color)
				var out = Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12.)
				game.effects._add(scoop,"chip",1.3,out*3+Vector3.UP*(2+i%4))
			game.sound("splat")
		"PatioTable","PatioChair","Lifeguard":
			_break_wood(game,item)

func _break_wood(game,item):
	var map = game.district
	var p = item.node.position
	var tower = item.kind == "Lifeguard"
	if tower:
		var wreck = map._place(item.kind,p.x,p.z,p.y)
		falling.append({kind=item.kind,node=wreck,start=p,age=0.})
		game.shake = maxf(game.shake,.19)
	for i in (4 if tower else 1):
		var board = map._place("Driftwood",p.x+.28*i,p.z-.37*i,p.y+.022)
		board.rotation.y = p.z+i*1.37
		driftwood.append(board)
	for i in (14 if tower else 6):
		var chip = game.art.box(game.effects,p+Vector3.UP,Vector3(.44,.07,.12),"bf6943")
		var out = Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
		game.effects._add(chip,"chip",1.2,out*2+Vector3.UP*(2+i%4))
	game.sound("rumble" if tower else "pop")

func tide(game,high):
	var map = game.district
	for item in items:
		if high and item.kind == "Sandcastle":
			item.node.hide()
			item.hp = 0
		if item.kind == "Treasure":
			item.node.visible = not high and item.hp > 0
	if high:
		return
	# Each ebb strands wreckage on a dry bank. Limit the sea's contribution;
	# the rest comes from the finite supply of destructible wooden props.
	var channels = map.beach.channels
	if ebb < 3:
		for rect in channels:
			driftwood.append(map._place("Driftwood",0,0))
	ebb += 1
	for i in driftwood.size():
		var rect = channels[i%channels.size()]
		var row = i/channels.size()
		# Keep the middle of the far bank free for the chest.
		var offset = Vector2(-4.+2.*row,3.12) if row < 5 else Vector2(-4.+2.5*(row-5),-3.12)
		var at = rect.get_center()+offset
		driftwood[i].position = Vector3(at.x,map.elevation(at)+.02,at.y)
		driftwood[i].rotation.y = i*1.6

func step(game,dt,motion):
	var start = game.hero.position
	var finish = start+motion
	for item in items:
		if not item.node.visible or item.kind not in ["Treasure","Sandcastle","PatioTable","PatioChair"]:
			continue
		var nearest = Geometry3D.get_closest_point_to_segment(item.node.position,start,finish)
		if nearest.distance_to(item.node.position) < item.rect.size.x*.5+.15:
			hit(game,item,1)
	_fall(game,dt)
	_melt(game,dt)

func _fall(game,dt):
	for i in range(falling.size()-1,-1,-1):
		var drop = falling[i]
		drop.age += dt
		var t = minf(drop.age/.6,1.)
		var tower = drop.kind == "Lifeguard"
		if tower:
			drop.node.rotation.z = .76*t*t
			drop.node.scale.y = 1.-.98*t*t
		else:
			drop.node.position.y = lerpf(drop.start.y,.32,t*t)
		if t < 1.:
			continue
		var p = drop.node.position
		game.effects.landing(p)
		if tower:
			drop.node.free()
		else:
			drop.node.hide()
			game.sound("bounce")
			for enemy in game.enemies:
				if enemy.node.position.distance_to(p) < 2.7:
					game.stun_enemy(enemy,2.)
		falling.remove_at(i)

func _melt(game,dt):
	for i in range(puddles.size()-1,-1,-1):
		var spill = puddles[i]
		spill.age += dt
		if spill.age >= 9.:
			spill.node.free()
			puddles.remove_at(i)
			continue
		var radius = smoothstep(0,.27,spill.age)*(1.-smoothstep(7.,9.,spill.age))
		spill.node.scale = Vector3.ONE*maxf(radius,.01)
		for enemy in game.enemies:
			if enemy.node.position.distance_to(spill.node.position) < 2.*radius:
				enemy.chill = maxf(enemy.chill,.55)
