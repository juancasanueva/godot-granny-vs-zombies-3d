extends SceneTree

# With a real renderer, compare the same view with and without its obstruction.
# Run with an isolated user profile and --rendering-method mobile or forward_plus.
var failed := false
const LAYER = 1 << 18

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func frame():
	await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func difference(a,b):
	var total := 0.0
	for y in range(0,a.get_height(),3):
		for x in range(0,a.get_width(),3):
			var c = a.get_pixel(x,y)-b.get_pixel(x,y)
			total += absf(c.r)+absf(c.g)+absf(c.b)
	return total

func check_hotel(map):
	var hotel = map.beach.hotels.front()
	var shell = hotel.node
	var other = map.beach.hotels.back().node
	var fixture = map.streetlights.filter(func(f): return f.mesh == shell).front()
	var surface = fixture.surface
	var glass = shell.mesh.surface_get_material(surface)
	var native = RenderingServer.get_current_rendering_method() == "forward_plus"
	check(other.get_active_material(surface) == glass and glass.albedo_color.a == 1.,
		"Fading a hotel must not affect its neighbor")
	var alpha = 1.0 if native else 1.0-shell.transparency
	for part in hotel.parts:
		if part is Label3D:
			check(is_equal_approx(part.modulate.a,alpha) and is_equal_approx(part.outline_modulate.a,alpha),
				"Fade the hotel sign with its shell")
	map.set_power(false)
	var dark = shell.get_active_material(surface)
	check(not dark.emission_enabled and is_equal_approx(dark.albedo_color.a,alpha),
		"Blackout preserves the active cutaway")
	map.set_power(true)
	check(is_equal_approx(shell.get_active_material(surface).albedo_color.a,alpha),
		"Power restoration preserves the active cutaway")

func exercise(game,parts,behind,clear):
	var map = game.district
	var name = map.LEVELS[game.level].title
	var actors = parts.filter(func(p): return p is GeometryInstance3D)
	var update = func(pos):
		game.hero.position = pos
		game.hero.position.y = game.ground(pos)
		game.track(1.)
		map.traffic.props.step(game,0.,Vector3.ZERO)
	update.call(clear)
	var originals = []
	for p in actors:
		var surfaces = []
		if p is MeshInstance3D:
			for i in p.mesh.get_surface_count():
				surfaces.append(p.get_surface_override_material(i))
		originals.append({paint=p.material_override,surfaces=surfaces})
	update.call(behind)
	check(actors.any(func(p): return p.transparency > 0.6),name+": obstruction detected")
	if map.beach:
		check_hotel(map)
	var rendered = DisplayServer.get_name() != "headless"
	var faded
	var empty
	var view = game.camera.global_transform
	if rendered:
		# Isolate foreground pixels from weather, enemies and Granny's animations.
		game.hud.visible = false
		for p in actors:
			p.layers = LAYER
		game.camera.cull_mask = LAYER
		faded = await frame()
		game.camera.cull_mask = 0
		empty = await frame()
		game.camera.cull_mask = LAYER
	update.call(clear)
	for i in actors.size():
		check(actors[i].transparency == 0. and actors[i].material_override == originals[i].paint,
			name+": restore the foreground")
		for surface in originals[i].surfaces.size():
			check(actors[i].get_surface_override_material(surface) == originals[i].surfaces[surface],
				name+": restore the original surface overrides")
	if rendered:
		game.camera.global_transform = view
		var restored = await frame()
		var solid = difference(restored,empty)
		var residual = difference(faded,empty)
		print(name,": faded=",snappedf(residual,0.1)," opaque=",snappedf(solid,0.1))
		check(solid > 1 and residual < 0.8*solid,name+": foreground visibly fades and returns")

func run():
	if DisplayServer.get_name() != "headless" and not "--touch-preview" in OS.get_cmdline_user_args():
		print("Use -- --touch-preview with an isolated user profile for rendered checks")
		quit()
		return
	print("Renderer: ",RenderingServer.get_current_rendering_method())
	for level in [6,0,1,2,3,4,5]:
		var game = load("res://street.tscn").instantiate()
		root.add_child(game)
		game.set_physics_process(false)
		game.level = level
		game.start()
		game.clock = 8.
		var map = game.district
		if map.beach:
			var hotel = map.beach.hotels.front()
			var at = hotel.node.position
			await exercise(game,hotel.parts,map.constrain(at+Vector3(-3,0,-5)),at+Vector3(-5,0,6))
		elif map.station:
			var booth = map.station.booths.front().node
			await exercise(game,[booth],booth.position-game.NEAR*2.7,booth.position+game.NEAR*4)
		elif map.carnival:
			var house = map.carnival.foreground.filter(func(p): return p.node.name == "HauntedHouse").front()
			var at = house.node.position
			await exercise(game,house.parts,at-game.NEAR*6,at+game.NEAR*6)
		elif map.city:
			var site = map.city.buildings.filter(func(b): return b.mesh.name.begins_with("BuildingSite")).front()
			var at = site.mesh.position
			await exercise(game,[site.mesh],at-game.NEAR*5,at+game.NEAR*6)
		else:
			var wire = map.traffic.props.wires.front()
			var at = wire.transform*Vector3(7,0,0)
			await exercise(game,[wire],at-game.NEAR*6.92,at+game.NEAR*4)
		game.free()
	await create_timer(0.25).timeout
	print("Foreground visibility: ", "FAILED" if failed else "OK")
	quit(int(failed))
