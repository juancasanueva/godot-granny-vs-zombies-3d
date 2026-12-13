extends RefCounted

const MODEL = preload("res://models/block/oil_barrel.glb")
const RADIUS = 3.6
const POWER = 4
const HALF = Vector2(0.84,0.84)
var drums := []

func reset(map):
	for drum in drums:
		map.remove_block(drum.rect)
		drum.node.free()
	drums.clear()
	var w = map.extent.x
	var north = map.center.y*2
	var sites = [Vector2(-3.76,-0.55), Vector2(13.5 if map.index==0 else 10,-2.35), Vector2(-w-1.6,-10),
		Vector2(-11.8,north+2.35), Vector2(w-1.8,north+9)]
	if map.station:
		sites = [Vector2(-5.4,0.5),Vector2(12,-2.35),Vector2(-w-1.6,-17),
			Vector2(-11.8,north+2.35),Vector2(w-1.8,north+18)]
	for at in sites:
		var node = MODEL.instantiate()
		node.name = "OilBarrel"
		node.position = Vector3(at.x,map.elevation(at),at.y)
		for part in node.get_children():
			part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
		map.street.add_child(node,true)
		map.shade(node,Vector3.UP*0.018,1.42,1.31)
		var rect = Rect2(at-HALF,HALF*2)
		map.add_block(rect)
		drums.append({node=node, rect=rect})

# Trace to the nearest roadblock first; a barrel behind it can't absorb the shot.
func projectile_hit(start, end, closest):
	var distance = start.distance_squared_to(closest.point) if closest else INF
	for drum in drums:
		var bounds = AABB(drum.node.position-Vector3(0.5,0,0.5),Vector3(1,1.3,1))
		var point = bounds.intersects_segment(start,end)
		if point != null and start.distance_squared_to(point)<distance:
			distance = start.distance_squared_to(point)
			closest = {drum=drum,point=point}
	return closest

func ignite_nearby(game, center, radius):
	for drum in drums.duplicate():
		if center.distance_to(drum.node.position)<radius:
			detonate(game,drum)

func detonate(game, drum):
	# Remove before propagating the blast so a chain can never hit a drum twice.
	if not drums.has(drum):
		return
	drums.erase(drum)
	game.district.remove_block(drum.rect)
	var center = drum.node.position
	var lid = drum.node.get_node("Lid")
	lid.reparent(game.effects)
	game.effects._add(lid,"chip",1.48,Vector3(-1.6,5.8,1.2))
	drum.node.hide()
	drum.node.queue_free()
	game.effects.detonate(center, RADIUS)
	game.sound("boom")
	game.shake = maxf(game.shake,0.24)
	game.district.traffic.blast(game,center,RADIUS)
	for enemy in game.enemies.duplicate():
		var delta = enemy.node.position-center
		delta.y = 0
		if enemy.rising>0 or delta.length_squared()>=RADIUS*RADIUS:
			continue
		var outward = game.aim if delta.is_zero_approx() else delta.normalized()
		game.damage(enemy,outward,POWER,1,true)
