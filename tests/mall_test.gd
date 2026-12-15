extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var district = preload("res://district.gd").new()
	if district.LEVELS.size() <= 7 or district.LEVELS[7].title != "Midnight Mall":
		push_error("Missing Midnight Mall")
		quit(1)
		return
	district.build_level(root,7)
	var mall = district.mall
	check(district.paving_materials[0].get_shader_parameter("mall"),"Tiled mall concourse")
	var parking = district.stops[0]
	check(district.elevation(parking) < -3 and district.route(Vector2.ZERO,parking).size() > 1,
		"Walk to the underground garage")
	check(district.street.find_child("Diner*",true,false) and district.route(parking,district.stops[2]).size() > 1,
		"Reach the food court from parking")
	for side in [-1,1]:
		var rider = Vector3(-25 if side < 0 else -34,0,parking.y + side*1.6)
		var prev = district.elevation(Vector2(rider.x,rider.z))
		for tick in 50:
			rider = district.constrain(mall.carry(rider,0.1))
			var height = district.elevation(Vector2(rider.x,rider.z))
			check((height-prev)*side >= -0.001 and absf(height-prev)<0.12,"Smooth escalator ride")
			prev = height
		check(prev < -3 if side < 0 else prev > 0,"Belt reaches the opposite floor")
	var steps = mall.parking.belts[0]
	var before = steps.position
	var dips = 0
	for tick in 99:
		mall.step(tick*0.1,true)
		if not mall.signs[0].label.visible:
			dips += 1
	check(before != steps.position,"Escalator treads move")
	check(dips > 0 and dips < 20,"Neon flickers occasionally")
	for tick in 99:
		mall.step(tick*0.1,false)
		check(mall.signs.all(func(s): return s.label.visible),"Reduced flashes keeps signs steady")
	district.set_power(false)
	mall.step(0.5,false)
	check(mall.signs.all(func(s): return not s.label.visible and (not s.bulb or not s.bulb.visible)),
		"Blackout overrides steady neon")
	district.set_power(true)
	check(mall.signs.all(func(s): return s.label.visible),"Neon restored")
	print("Midnight Mall: ", "FAILED" if failed else "passed")
	quit(int(failed))
