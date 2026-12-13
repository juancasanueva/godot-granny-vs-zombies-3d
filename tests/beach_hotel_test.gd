extends SceneTree

var failed := false

func _initialize():
	run.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.level = game.District.BEACH
	game.start()
	game.clock = 8.0
	var map = game.district
	var hotels = map.street.find_children("Hotel*","MeshInstance3D",false,false)
	check(hotels.size() == 2,"Both beachfront hotels are present")
	for hotel in hotels:
		var letters = hotel.find_children("*","Label3D",false,false)
		check(letters.size() == 5,"Hotel sign is attached")
		for offset in [Vector3(-3,0,-5),Vector3(-7,0,-6),Vector3(1,0,-7)]:
			game.hero.position = map.constrain(hotel.position+offset)
			game.hero.position.y = game.ground(game.hero.position)
			game.track(1.0)
			check(hotel.transparency >= 0.99,"Overlapping hotel floors must not obscure Granny")
			check(letters.all(func(letter): return letter.transparency >= 0.99),"Fade the entire hotel sign")
			for other in hotels:
				if other != hotel:
					check(other.transparency == 0,"Distant hotel stays opaque")
		game.hero.position = hotel.position+Vector3(-5,0,6)
		game.track(1.0)
		check(hotel.transparency == 0 and letters.all(func(letter): return letter.transparency == 0),
			"Restore the hotel and sign when Granny clears the building")
	game.free()
	await create_timer(0.25).timeout
	print("Beach hotel visibility: ", "FAILED" if failed else "OK")
	quit(int(failed))
