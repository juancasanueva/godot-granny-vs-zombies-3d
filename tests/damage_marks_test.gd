extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.armory.save_path = ""
	game.endless.save_path = ""
	game.start()
	game.clear_round()
	var map = game.district
	if not "marks" in map:
		push_error("No district damage after debris expires")
		quit(1)
		return
	var marks = map.marks
	var surfaces := 0
	for node in map.street.get_children():
		if not node is MeshInstance3D:
			continue
		var mat = node.material_override
		if mat is ShaderMaterial and mat.shader == preload("res://asphalt.gdshader"):
			check(mat.get_shader_parameter("damage_mask") == marks.texture, "Shared district mask")
			surfaces += 1
	check(surfaces == 2, "Both the street and parking lot display the damage")
	var drum = map.traffic.oil.drums.front()
	var pos = drum.node.position
	map.traffic.oil.detonate(game,drum)
	game.effects.step(12.0)
	game.remaining = 0
	game.step(0.02,Vector2.ZERO,false,false)
	check(game.wave == 2 and not map.traffic.oil.drums.has(drum), "Destroyed prop stays gone between waves")
	check(marks.image.get_pixelv(marks.pixel(pos)).r > 0.9 and not marks.dirty,
		"Scorch outlasts the explosion and reaches the material")
	var before = marks.image.get_size()
	var seam = game.effects.fault_line(game.hero,Vector3.LEFT,5.0,1.0)
	game.effects.split_asphalt(seam,5)
	seam.free()
	game.effects.step(12.0)
	check(marks.image.get_pixelv(marks.pixel(Vector3.LEFT*3)).r > 0.6, "Fault remains after the slam")
	for i in 200:
		marks.burn(Vector3(0,0,-1),1.0)
	check(marks.image.get_size() == before and marks.image.get_pixelv(marks.pixel(pos)).r > 0.9,
		"Endless damage has fixed storage without evicting older scars")
	game.start()
	check(marks.image.get_pixelv(marks.pixel(pos)).r == 0.0,
		"Restart cleans the street")
	check(marks.image.get_pixelv(marks.pixel(Vector3.LEFT*3)).r == 0.0, "Restart cleans fissures")
	game.queue_free()
	await process_frame
	print("Persistent street damage: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
