extends RefCounted

const KIT = preload("res://models/loot/pickups.glb")
const TINT = {"Cash":"6aff83", "Medkit":"ff4559", "Jam":"d985ff", "Ammo":"38dbff"}
const LIFETIME = 20.0
const LAND_TIME = 0.38
const EMPTY_CHANCE = 0.30
const OPEN_RANGE = 2.0

var meshes := {}
var items := []
var crates := []
var receipts := []
var defeats := 0
var rng := RandomNumberGenerator.new()

func _init():
	var kit = KIT.instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		var paint: StandardMaterial3D = part.mesh.surface_get_material(0)
		paint.vertex_color_use_as_albedo = true
		paint.vertex_color_is_srgb = false
		meshes[String(part.name)] = part.mesh
	kit.free()

func clear():
	for crate in crates:
		crate.node.queue_free()
	crates.clear()
	for item in items:
		item.node.queue_free()
	items.clear()
	receipts.clear()
	defeats = 0

func _model(parent, kind):
	var model := MeshInstance3D.new()
	model.mesh = meshes[kind]
	parent.add_child(model)
	return model

func place_crates(game):
	var half = game.district.extent
	var spots = [Vector3(1.55,0,-5.15), Vector3(-half.x+4.8,0,-half.y),
		Vector3(half.x-12,0,-half.y*2+4.75)]
	for spot in spots:
		var root = game.art.group(game,spot+Vector3.UP*game.ground(spot))
		root.rotation.y = 0.16
		game.art.shade(root,Vector3.UP*0.018,2.4,1.65)
		_model(root,"SupplyBox")
		var lid = _model(root,"SupplyLid")
		lid.position = Vector3(0,0.795,-0.52)
		var seam = game.art.box(root,Vector3.UP*0.77,Vector3(1.6,0.052,1.03),"+ffbd29")
		var light = game.art.light(root,Vector3(0,1.28,0.56),"ffb22e",1.3,2.7)
		crates.append({node=root, lid=lid, light=light, seam=seam, opened=false, age=0.0})

func nearby_crate(at: Vector3, include_opening := false):
	for crate in crates:
		if crate.opened and (not include_opening or crate.age >= 0.55):
			continue
		if at.distance_squared_to(crate.node.position) <= OPEN_RANGE*OPEN_RANGE:
			return crate
	return null

func open_nearby(game) -> bool:
	var crate = nearby_crate(game.hero.position,true)
	if not crate:
		return false
	# A second tap during the lid animation shouldn't spend Jam Burst.
	if crate.opened:
		return true
	crate.opened = true
	crate.age = 0.0
	game.sound("unbox")
	var origin = crate.node.position+Vector3.UP*0.42
	# Scatter onto the adjacent lane, including the west and north curbs.
	var inward = Vector3.BACK
	if origin.x < -game.district.extent.x+6:
		inward = Vector3.LEFT
	elif origin.z < -game.district.extent.y:
		inward = Vector3.FORWARD
	var lateral = inward.cross(Vector3.UP)
	var landing = origin+inward*2.1
	_spawn(game,origin,landing,"Cash",50)
	_spawn(game,origin,landing+lateral*1.35,"Medkit",25)
	_spawn(game,origin,landing-lateral*1.35,"Jam",0)
	_spawn(game,origin,landing+inward*1.32,"Ammo",0)
	return true

func _animate_crate(crate, dt):
	crate.age += dt
	if not crate.opened:
		crate.light.light_energy = 1.18+0.38*sin(crate.age*3.6)
		return
	var t = crate.age
	crate.lid.rotation.x = -1.96*smoothstep(0.0,0.26,t)+0.19*smoothstep(0.26,0.42,t)
	crate.light.light_energy = 5.0*(1.0-smoothstep(0.1,0.78,t))
	crate.seam.visible = t < 0.62

func drop(game, origin: Vector3, value: int, guaranteed := false):
	defeats += 1
	# Roll once for the whole bundle, independently of wave and effect randomness.
	if rng.randf() < EMPTY_CHANCE and not guaranteed:
		return
	_spawn(game,origin,origin,"Cash",value)
	var side = -1 if origin.x > 0 else 1
	if defeats % 4 == 0:
		_spawn(game,origin,origin+Vector3.RIGHT*side*1.35,"Medkit",25)
	elif defeats % 8 == 6:
		_spawn(game,origin,origin+Vector3.RIGHT*side*1.35,"Jam",0)
	if defeats % 3 == 0:
		var inward = Vector3.FORWARD if origin.z > 0 else Vector3.BACK
		_spawn(game,origin,origin+inward*1.35,"Ammo",0)

func _spawn(game, origin, target, kind, value):
	target = game.district.constrain(target)
	target.y = game.ground(target)
	var root = game.art.group(game,target)
	game.art.shade(root,Vector3.UP*0.032,0.82,0.64)
	var ring = game.art.hoop(root,Vector3.UP*0.045,0.45,0.016,"+"+TINT[kind])
	ring.visible = game.settings.values.ground_indicators
	var model = _model(root,kind)
	var item = {node=root, model=model, ring=ring, kind=kind, value=value,
		age=0.0, offset=origin-target, phase=defeats*2.4}
	items.append(item)
	_animate(item)

func _animate(item):
	var t = item.age
	var flight = minf(t/LAND_TIME,1.0)
	var bounce = maxf(0,sin(PI*clampf((t-LAND_TIME)/0.19,0,1)))
	var height = 0.63 + 0.09*sin(t*3.8+item.phase) + 0.86*sin(PI*flight) + 0.19*bounce
	item.model.position = Vector3.UP*height + item.offset*(1.0-flight)
	var tilt = 0.42 if item.kind == "Cash" else -0.22
	item.model.rotation = Vector3(tilt,0.52+sin(t*2.3+item.phase)*0.52+TAU*flight,0.08*sin(t*3.0))
	item.node.scale = Vector3.ONE*maxf(0.01,1.0-smoothstep(LIFETIME-1.0,LIFETIME,t))

func _collect(game, item) -> bool:
	var text: String
	match item.kind:
		"Ammo":
			var id = game.armory.current()
			var amount = game.armory.refill(id)
			if amount == 0:
				return false
			text = ("+%d FUEL" if game.armory.GEAR[id].has("reach") else "+%d AMMO") % amount
		"Cash":
			var payout = roundi(item.value*(1.0+game.armory.perk_value("cash")/100.0))
			game.armory.cash += payout
			text = "+$%d" % payout
		"Medkit":
			if game.health >= game.max_health:
				return false
			var healed = mini(game.max_health-game.health,item.value)
			game.health += healed
			text = "+%d HP" % healed
		"Jam":
			if game.jam <= 0:
				return false
			game.jam = 0.0
			text = "BURST READY!"
	game.sound(item.kind)
	receipts.append({text=text, color=Color(TINT[item.kind]), age=0.0})
	return true

func step(game, dt):
	for crate in crates:
		if not crate.opened or crate.age < 0.8:
			_animate_crate(crate,dt)
	for note in receipts:
		note.age += dt
	while not receipts.is_empty() and receipts.front().age >= 0.85:
		receipts.pop_front()
	var reach = game.armory.perk_value("magnet") + game.stations.vending.magnet_bonus()
	for i in range(items.size()-1,-1,-1):
		var item = items[i]
		item.age += dt
		var close = item.node.position.distance_squared_to(game.hero.position) <= reach*reach
		if item.age >= LIFETIME or (item.age >= LAND_TIME and close and _collect(game,item)):
			item.node.queue_free()
			items.remove_at(i)
		else:
			_animate(item)

func landed_cash(item) -> bool:
	return item.kind == "Cash" and item.age >= LAND_TIME and item.age < LIFETIME

func fetch_cash(game, item) -> bool:
	if not landed_cash(item) or not items.has(item) or not _collect(game,item):
		return false
	items.erase(item)
	item.node.queue_free()
	return true

func cash_left() -> bool:
	for item in items:
		if item.kind == "Cash":
			return true
	return false
