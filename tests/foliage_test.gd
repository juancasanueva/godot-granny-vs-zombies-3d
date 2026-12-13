extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func check_wind(game):
	var district = game.district
	var paints := []
	for kind in ["Grass", "Hedge", "Fern"]:
		var plants = district.street.find_children(kind+"*", "MeshInstance3D", false, false)
		check(plants.size() > 1, "Missing " + kind)
		if plants.size() < 2:
			continue
		var paint = plants[0].material_override
		check(paint is ShaderMaterial and paint == plants[1].material_override,
			kind + " shares a wind shader across the district")
		if not paint is ShaderMaterial:
			continue
		check(plants[0].mesh.surface_get_material(0) is StandardMaterial3D,
			"Imported paint stays intact")
		check(paint.get_shader_parameter("height") > 0.1, "Wind profile follows the mesh height")
		check(not paints.has(paint), "Each plant has its own bend profile")
		paints.append(paint)
	var title = game.neighborhood.street.get_node("Grass").material_override
	check(title is ShaderMaterial and not paints.has(title), "Title has its own wind")
	var root_pose = district.street.get_node("Hedge").transform
	game.step(0.1, Vector2.ZERO, false, false)
	var calm = []
	for paint in paints:
		calm.append(paint.get_shader_parameter("strength"))
	game.weather.elapsed = 3.0
	game.step(0.1, Vector2.ZERO, false, false)
	for i in paints.size():
		check(calm[i] != null and calm[i] > 0 and paints[i].get_shader_parameter("strength") > calm[i],
			"The downpour strengthens an existing breeze")
	check(district.street.get_node("Hedge").transform == root_pose, "Hedge stays planted")

func check_leaves(game):
	var street = game.district.street
	var leaves = street.get_node_or_null("AutumnLeaves")
	check(leaves is MultiMeshInstance3D and leaves.is_visible_in_tree(), "Missing falling leaves")
	if not leaves or not "foliage" in game.district:
		return
	var wind = game.district.foliage
	var count = leaves.multimesh.instance_count
	check(count == wind.positions.size() and count > 0, "One batch covers every leaf")
	if count != wind.positions.size():
		return
	var before = wind.positions.duplicate()
	game.step(0.1, Vector2.ZERO, false, false)
	var falling = 0
	for i in count:
		var p = wind.positions[i]
		if p.y < before[i].y and p.x != before[i].x:
			falling += 1
	check(falling > count / 2, "Leaves drift across the street as they fall")
	game.mode = "pause"
	var still = wind.positions.duplicate()
	var paint = street.get_node("Grass").material_override
	var phase = paint.get_shader_parameter("phase")
	game.step(1.0, Vector2.ZERO, false, false)
	check(still == wind.positions and paint.get_shader_parameter("phase") == phase,
		"Pause freezes leaves and sway")
	game.mode = "play"
	game.hero.position = Vector3(31, 0, -25)
	for tick in 100:
		game.step(0.1, Vector2.ZERO, false, false)
	for p in wind.positions:
		check(p.y >= 0 and p.distance_to(game.hero.position) < 22, "Fall stays around the hero")
	check(leaves.multimesh.instance_count == count, "Long falls reuse the same batch")
	game.start()
	check(not leaves.visible, "Restart clears airborne leaves")
	game.level = 1
	game.start()
	check(not is_instance_valid(leaves), "Leaves belong to their street")

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game._physics_process(0.1)
	var title_leaves = game.neighborhood.street.get_node_or_null("AutumnLeaves")
	check(title_leaves and title_leaves.is_visible_in_tree(), "Title gets autumn leaves")
	game.start()
	check(not title_leaves or not title_leaves.is_visible_in_tree(), "No title leaves during play")
	game.clear_round()
	game.delay = 45
	check_wind(game)
	check_leaves(game)
	game.queue_free()
	await process_frame
	print("Wind and falling leaves: ", "FAILED" if failed else "OK")
	quit(int(failed))
