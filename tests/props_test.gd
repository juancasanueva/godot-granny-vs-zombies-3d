extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func bump(game, prop):
	var origin = prop.root.position
	game.hero.position = origin+Vector3.RIGHT*1.14
	var left = Vector2(-game.RIGHT.x,-game.NEAR.x)
	for i in 12:
		game.step(1./60,Vector2.ZERO,false,true,left)
	check(prop.root.position.x<origin.x-0.18, "Walking into the prop moves it")
	if prop.ball:
		check(prop.height>0.1, "Football leaves the grass when kicked")
	var linear = prop.root.position
	var rotation = prop.model.basis
	game.mode = "pause"
	game.step(0.5,Vector2.ZERO,false,false)
	check(prop.root.position==linear and prop.model.basis==rotation, "Pause freezes moving props")
	game.mode = "play"
	for i in 240:
		game.step(1./60,Vector2.ZERO,false,true)
	check(prop.speed.is_zero_approx() and prop.height==0., "Prop settles")
	check(prop.root.position.is_equal_approx(game.district.constrain(prop.root.position)+Vector3.UP*game.ground(prop.root.position)), "Stays on playable ground")
	return origin

func check_bins(game, props):
	if not "bins" in props or props.bins.is_empty():
		check(false, "Each district needs reachable movable rubbish bins")
		return
	var map = game.district
	for bin in props.bins:
		check(map.constrain(bin.home).distance_to(bin.home*Vector3(1,0,1))<0.01, "Bin starts on playable ground")
	var bin = props.bins[0]
	var home = bin.home
	game.hero.position = home+Vector3.RIGHT*1.35
	for i in 12:
		game.step(1./60,Vector2.ZERO,false,true,Vector2(-game.RIGHT.x,-game.NEAR.x))
	check(bin.root.position.x<home.x-0.18 and bin.lid.visible, "Bin rolls before spilling")
	for i in 19:
		game.step(1./60,Vector2.ZERO,false,true)
	check(not bin.lid.visible and bin.debris.size()>=5,"Lid comes off and rubbish spills out")
	if bin.debris.is_empty():
		return
	var bag = bin.debris[1].node
	var airborne = bag.position
	check(airborne.y>0.6,"Rubbish flies out above the ground")
	game.mode = "pause"
	game.step(0.5,Vector2.ZERO,false,false)
	check(bag.position==airborne,"Pause freezes airborne rubbish")
	game.mode = "play"
	for i in 110:
		game.step(1./60,Vector2.ZERO,false,true)
	check(absf(bin.model.basis.y.y)<0.05 and bin.speed.is_zero_approx(),"Bin settles on its side")
	check(bag.position.y<airborne.y and bag.position.distance_to(bin.root.position)>0.75,"Rubbish lands away from the can")
	var count = bin.debris.size()
	var fallen = bin.root.position
	game.explode(8,fallen+Vector3.RIGHT,Vector3.LEFT)
	for i in 36:
		game.step(1./60,Vector2.ZERO,false,true)
	check(bin.root.position.x<fallen.x and bin.debris.size()==count and bag==bin.debris[1].node,"Empty bins slide without spilling twice")
	game.start()
	check(bin.root.position==home and bin.model.basis.y.y==1 and bin.lid.visible,"Restart restores full upright bins")
	check(not is_instance_valid(bag) and bin.debris.is_empty(),"Restart clears rubbish")
	var curb = props.bins[1]
	game.explode(8,curb.home+Vector3.FORWARD,Vector3.BACK)
	for i in 100:
		game.step(1./60,Vector2.ZERO,false,true)
	check(not curb.lid.visible,"An explosion can topple a full bin")
	for piece in curb.debris:
		check(piece.node.position.distance_to(curb.root.position)>0.85,"Rubbish clears the bin even along the boundary")

func check_carts(game, props):
	if not "carts" in props or props.carts.is_empty():
		check(false, "Missing movable shopping carts")
		return
	var map = game.district
	for block in map.blocks:
		if block.kind=="lot":
			check(props.carts.any(func(c): return block.rect.has_point(Vector2(c.home.x,c.home.z))), "Shopping carts near the parking bays")
	for cart in props.carts:
		var foot = Vector2(cart.home.x,cart.home.z)
		check(cart.wheels.size()==4, "Four casters per cart")
		for obstacle in map.obstacles:
			check(not obstacle.grow(0.52).has_point(foot), "Cart starts clear of obstacles at "+str(foot))
		for crate in game.loot.crates:
			check(cart.home.distance_to(crate.node.position)>1.65, "Cart clear of crate at "+str(foot))
	var cart = props.carts[0]
	var pose = cart.root.transform
	game.hero.position = cart.home+Vector3.RIGHT*1.52
	for i in 12:
		game.step(1./60,Vector2.ZERO,false,true,Vector2(-game.RIGHT.x,-game.NEAR.x))
	var pushed = cart.root.position
	check(pushed.x<cart.home.x-0.25, "Walking into the cart pushes it")
	var wheel = cart.wheels[0]
	check(absf(wheel.rotation.x)>0.01, "Cart wheels roll as it moves")
	var spin = wheel.basis
	game.mode = "pause"
	game.step(0.5,Vector2.ZERO,false,false)
	check(cart.root.position==pushed and wheel.basis==spin, "Pause freezes cart and wheels")
	game.mode = "play"
	for i in 180:
		game.step(1./60,Vector2.ZERO,false,true)
	check(cart.root.position.x<pushed.x-1.0 and cart.speed.is_zero_approx(), "Cart coasts and settles")
	check(props.cones[0].root.position.distance_to(props.cones[0].home)>0.3,"Cart knocks cones out of its path")
	check(cart.model.basis.y.y>0.99 and is_equal_approx(cart.root.position.y,game.ground(cart.root.position)), "Cart stays upright on the ground")
	game.explode(8,cart.root.position+Vector3.LEFT,Vector3.RIGHT)
	check(cart.speed.x>0, "Blast pushes a shopping cart away")
	game.start()
	check(cart.root.transform.is_equal_approx(pose) and cart.speed.is_zero_approx() and wheel.basis.is_equal_approx(Basis.IDENTITY), "Restart parks carts and resets wheels")

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.start()
	if not "props" in game.district.traffic:
		push_error("Missing street and park props")
		quit(1)
		return
	for i in 3:
		game.level = i
		game.start()
		game.clear_round()
		game.delay = 45
		var props = game.district.traffic.props
		var parks = game.district.blocks.filter(func(b): return b.kind=="park").size()
		check(props.seats.size()==2*parks and props.balls.size()>=parks, "Each park has swings and a football")
		check(props.signals.size()>=2 and props.cones.size()>=4, "Traffic signals and cones across all districts")
		var map = game.district
		check(props.cones.size()>=16, "Movable cones mark additional lanes")
		check(map.traffic.gates.size()>=10, "Breakaway barriers beyond the starting road")
		var lamps = map.street.find_children("StreetLamp*","MeshInstance3D",false,false)
		check(lamps.size()>=8, "Tall lamps along district roads")
		for lamp in lamps:
			check(lamp.find_children("*","OmniLight3D",false,false).size()==1,"Each fixture lights the street")
		for kind in ["StopSign","NoParking","BendSign","WheelieBin","Hydrant","DropBox"]:
			check(not map.street.find_children(kind+"*","MeshInstance3D",true,false).is_empty(),"Missing "+kind)
		var bases = {"StopSign":0.16,"NoParking":0.16,"BendSign":0.16,"SignalPole":0.16,
			"StreetLamp":0.26,"Lantern":0.3,"LinePole":0.18,"Hydrant":0.23,"DropBox":0.35}
		for kind in bases:
			for fixture in map.street.find_children(kind+"*","MeshInstance3D",false,false):
				var foot = Vector2(fixture.position.x,fixture.position.z)
				for sample in 8:
					var p = foot+Vector2.from_angle(sample*TAU/8)*bases[kind]
					# Cross streets end at the ring, not on the outer verge.
					if map.ring(p)<3.91 and map.elevation(p)<0.123:
						check(false,"%s on the road in district %d at %s" % [kind,i,foot])
						break
		for cone_item in props.cones:
			var p = cone_item.home
			check(map.constrain(p).distance_to(p)<0.15,"Cone starts clear of obstacles at "+str(p))
		for gate in map.traffic.gates:
			for rect in map.obstacles:
				if rect!=gate.rect:
					check(not rect.intersects(gate.rect.grow(0.2)), "Leave room around barrier "+str(gate.node.position))
		var poles = map.street.find_children("LinePole*","MeshInstance3D",false,false)
		var cables = map.street.find_children("PowerSpan*","MeshInstance3D",false,false)
		check(poles.size()>=4 and cables.size()>=3,"Wooden poles with paired wire spans")
		for span in cables:
			for end in [0.0,14.0]:
				var foot = span.transform*Vector3(end,0,0)
				check(poles.any(func(p): return foot.distance_to(p.position)<0.01),"Wire terminates on a pole")
		if not cables.is_empty():
			var wire = cables[0]
			var midpoint = wire.transform*Vector3(7,0,0)
			game.hero.position = midpoint-game.NEAR*6.92
			game.track(1)
			props.step(game,0.,Vector3.ZERO)
			check(wire.transparency>0.6,"Foreground wires fade over Granny")
			game.hero.position = midpoint+game.NEAR*4
			game.track(1)
			props.step(game,0.,Vector3.ZERO)
			check(wire.transparency==0.,"Wires return as Granny passes")
		for block in map.blocks:
			if block.kind != "park":
				continue
			var beds = map.street.find_children("Bloom*","MeshInstance3D",false,false)
			var shrubs = map.street.find_children("Fern*","MeshInstance3D",false,false)
			for plants in [beds,shrubs]:
				check(plants.filter(func(n): return block.rect.has_point(Vector2(n.position.x,n.position.z))).size()>=4,"Flower beds and leafy plants in each park")
		var seat = props.seats[0]
		var light_head = props.signals[0]
		var before = seat.rotation.x
		var color = light_head.lens.position.y
		var cone = props.cones[0]
		var start = bump(game,cone)
		check(absf(cone.model.basis.y.y)<0.48,"Cone tips onto its side")
		check(not is_equal_approx(before,seat.rotation.x), "Seats sway around top bar")
		var ball = props.balls[0]
		var at = bump(game,ball)
		check(color!=light_head.lens.position.y and light_head.current==2, "Red signal switches to green")
		for tick in 36:
			game.step(1./60,Vector2.ZERO,false,true)
		check(light_head.current==1 and props.signals[1].current==0, "Amber before perpendicular traffic gets green")
		check(not ball.model.basis.is_equal_approx(Basis.IDENTITY), "Football rotates as it rolls")
		check_bins(game,props)
		game.start()
		check(cone.root.position==start and cone.model.basis.is_equal_approx(Basis.IDENTITY), "Restart resets cone")
		check(ball.root.position==at and ball.model.basis.is_equal_approx(Basis.IDENTITY), "Restart resets ball")
		game.explode(8,at+Vector3.RIGHT,Vector3.LEFT)
		check(ball.speed.x<0, "Blast sends the football away from the impact")
		game.start()
		game.clear_round()
		game.delay = 45
		check_carts(game,props)
	print("Street and park props: ", "FAILED" if failed else "passed")
	quit(int(failed))
