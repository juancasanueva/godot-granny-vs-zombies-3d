extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	run.call_deferred()

func run():
	if not ResourceLoader.exists("res://furnishings.gd"):
		push_error("Missing searchable furniture")
		quit(1)
		return
	var g = load("res://street.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.muted = true
	var map = load("res://district.gd").new()
	g.district = map
	map.extent = Vector2(35,17)
	map.center = Vector2(0,-17)
	map.street = map.group(g)
	var at = Vector2(0,-8)
	var room = load("res://furnishings.gd").new()
	room.build(map,map.group(map.street,Vector3(0,0.124,-8)),at,4.5)
	map._build_grid()
	var count = map.obstacles.size()
	check(not room.nearby(Vector3(3.2,0,-15.4)),"Can't search through a back wall")
	for unit in room.units:
		g.hero.position = unit.node.global_position+Vector3.BACK*1.35
		var action = room.nearby(g.hero.position)
		check(action == unit,"Approach "+unit.title)
		room.use(g,action)
		room.use(g,action)
		room.step(g,0.5,Vector3.ZERO)
		check(unit.open and absf(unit.door.rotation.y)>1.0,"Container visibly opens")
	check(g.loot.items.size() == 3 and g.loot.defeats == 0,"Search once per container; no kill drops")
	check(g.loot.items.map(func(item):return item.kind) == ["Medkit","Ammo","Cash"],"Physical provisions")
	var stool = room.stool.position
	g.hero.position = room.stool.global_position+Vector3.FORWARD*0.84
	room.step(g,0.1,Vector3.BACK*0.3)
	check(room.stool.position.z>stool.z and map.obstacles.has(room.seat_rect),"Push moves seat and collision")
	var stash = room.secret.get_center()
	var cell = map._cell_projection(stash)
	check(map.grid.is_point_solid(cell) and not room.cache.visible,"Concealed room blocks entry")
	g.hero.position = room.shelf.global_position+Vector3.BACK*1.19
	var reveal = room.nearby(g.hero.position)
	check(reveal == room.bookcase,"Find the false bookcase")
	room.use(g,reveal)
	room.step(g,0.25,Vector3.ZERO)
	check(map.grid.is_point_solid(cell),"Shelf must finish moving")
	room.step(g,1.0,Vector3.ZERO)
	check(not map.grid.is_point_solid(cell) and room.cache.visible,"Open passage reveals the stash")
	check(g.loot.items.size() == 3,"No remote reward")
	g.hero.position = Vector3(stash.x,0.124,stash.y)
	for i in 2:
		room.step(g,0.1,Vector3.ZERO)
	check(g.loot.items.size() == 6 and g.loot.items[3].value >= 150,"One rare cache per visit")
	room.reset(map)
	room.reset(map)
	check(map.grid.is_point_solid(cell) and not room.cache.visible and not room.claimed,"Replay conceals and refills room")
	check(map.obstacles.size() == count and room.stool.position == stool,"Replay restores obstacles exactly once")
	check(room.units.all(func(unit):return not unit.open and unit.door.rotation.y == 0),"Replay restocks furniture")
	g.free()
	await create_timer(0.2).timeout
	quit(int(failed))
