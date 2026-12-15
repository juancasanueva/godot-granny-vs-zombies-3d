extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	var town = preload("res://survival/town.gd").new()
	town.generate(413)
	var world := Node3D.new()
	town.build(world,preload("res://cast.gd").new())
	var carts = world.find_children("ShoppingCart","MeshInstance3D",true,false)
	if carts.is_empty():
		push_error("Missing shopping carts on Ravenwood streets")
		world.free()
		quit(1)
		return
	var sites = {"shop":0,"mall":0,"downtown":0,"gas":0}
	var street := 0
	var market
	for model in carts:
		var cart = model.get_parent()
		var p = Vector2(cart.position.x,cart.position.z)
		check(model.get_child_count()==4,"Four cart casters")
		for id in sites:
			var door = town.sites[id+"_south"].center
			var distance = p.distance_to(door)
			check(distance>1.8,"Clear entrance at "+id)
			if distance<5.4:
				sites[id] += 1
				if id=="shop" and p.x>0:
					market = cart
		if p.distance_to(town.zones[town.zone(p)])>10 and cart.position.y<-.02:
			street += 1
	for id in sites:
		check(sites[id]>=2,"Parked carts near "+id)
	check(street>=2,"Loose carts out on the streets")
	for seed_value in 24:
		town.generate(seed_value)
		for model in carts:
			var cart = model.get_parent()
			for end in [-.5,0,.5]:
				var p = cart.position+cart.basis.z*end
				check(town.walkable(Vector2(p.x,p.z)),"Cart clear of seeded obstacles at "+str(p))
	if market:
		_push(town,market)
	world.free()
	print("Survival shopping carts: ","FAILED" if failed else "OK")
	quit(int(failed))

func _push(town,cart):
	var start = cart.position
	var wheel = cart.get_node("ShoppingCart").get_child(0).get_child(0)
	var s = {pos=Vector2(start.x-1.6,start.z),doors=town.initial_doors,lights={},loot={},
		outage=false,time=0.0,storm={intensity=0.0}}
	var camera := Vector3(12,12,12)
	town.sync(s,camera)
	for i in 6:
		s.pos.x += .15
		town.sync(s,camera,.04)
	check(cart.position.x>start.x+.25 and wheel.basis!=Basis.IDENTITY,"Push and roll on casters")
	var moved = cart.transform
	var spin = wheel.basis
	town.sync(s,camera,0)
	check(cart.transform==moved and wheel.basis==spin,"Zero delta freezes carts")
	for i in 50:
		town.sync(s,camera,.04)
	check(cart.position.x>moved.origin.x+1,"Cart coasts down the pavement")
	var parked = cart.transform
	town.sync(s,camera,.04)
	check(cart.transform==parked,"Cart comes to rest")
