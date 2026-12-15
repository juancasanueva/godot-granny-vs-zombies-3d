extends SceneTree

var failed := false

func _initialize():
	play.call_deferred()

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func play():
	var game = load("res://street.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game._enter_survival()
	var r = game.survival
	r.journal = r.journal.get_script().new("user://park_test_%s"%Time.get_ticks_usec())
	r.begin(false,413)
	r.act("continue")
	var world = r.world.get_node("Ravenwood")
	var leaves = world.get_node("AutumnLeaves")
	for label in world.find_children("*","Label3D",true,false):
		check(label.rotation.x>-1.5,
			"No area name painted on ground: "+label.text)
	r.step(.05,Vector2.ZERO,false)
	check(not leaves.visible,"No leaves in the living room")
	for district in r.town.zones:
		var path = world.get_node(district).find_child("Sidewalk",true,false)
		check(path is MultiMeshInstance3D and path.multimesh.instance_count>50,"Kerbs and paving at "+district)
	var park = world.get_node("Park")
	var garden = world.get_node("Granny's house")
	var fern = garden.find_child("Fern",true,false)
	for model in ["Fern","BloomSun","BloomRose"]:
		var plant = garden.find_child(model,true,false)
		check(plant and plant.material_override is ShaderMaterial
			and plant.material_override.shader==preload("res://foliage.gdshader"),"Wind-blown "+model)
	var shop = world.get_node("Downtown")
	check(shop.find_child("RoofUnit",true,false) and shop.find_child("Planter",true,false),
		"Street shops have rooftop and planted facade details")
	var swing = park.find_child("SwingSeat",true,false)
	var ball = park.find_child("Football",true,false)
	check(swing and park.find_child("SwingFrame",true,false),"Playground swings")
	check(ball and world.get_node("School").find_child("Football",true,false),"Playground and school balls")
	check(park.find_child("Basin",true,false) and park.find_child("Jets",true,false),"Tiered fountain with water")
	r.s.pos = r.town.sites.park.p
	r.s.thirst = 30.0
	r.step(.05,Vector2.ZERO,false)
	r.act("use")
	check(r.s.thirst==100 and r.s.pos.distance_to(r.town.sites.park.center)>1.5,"Drink from accessible basin rim")
	check(leaves.is_visible_in_tree(),"Outdoor wind carries autumn leaves")
	if not fern or not swing or not ball or not leaves.visible:
		quit(1)
		return
	var angle = swing.rotation.x
	var phase = fern.material_override.get_shader_parameter("phase")
	var wind = r.town._view.foliage
	var before = wind.positions[1]
	r.step(.12,Vector2.ZERO,false)
	var after = wind.positions[1]
	check(before!=after and after.distance_to(game.hero.position)<22,"Leaf batch follows and drifts")
	check(fern.material_override.get_shader_parameter("phase")>phase,"Wind gusts advance")
	check(angle!=swing.rotation.x,"Swinging seats")
	var start = ball.global_position
	r.s.pos = Vector2(start.x-1,start.z)
	for i in 6:
		r.step(.05,Vector2.RIGHT,false)
	check(ball.global_position.x>start.x+.25,"Walk into the ball to kick it")
	r.act("pause")
	angle = swing.rotation.x
	after = wind.positions[1]
	var resting = ball.global_position
	r.step(.45,Vector2.ZERO,false)
	check(swing.rotation.x==angle and after==wind.positions[1]
		and resting==ball.global_position,"Pause stops swings, leaves and balls")
	r.act("continue")
	r.s.pos = r.town.start
	r.step(.02,Vector2.ZERO,false)
	check(not leaves.visible,"Leaves stay outside after returning home")
	# A suspension from before the scenery pass may be inside the new geometry.
	var old_rim = Vector2(0,-31)
	r.s.pos = old_rim
	r.s.enemies[0].p = Vector2(-11.8,-5.4)
	check(r.journal.suspend(r.s,r.checkpoint),"Suspend on the old fountain rim")
	r.act("resume")
	check(r.town.walkable(r.s.pos) and r.s.pos.distance_to(old_rim)<1.5
		and r.town.walkable(r.s.enemies[0].p),"Restore beside new scenery, not inside it")
	r.act("title")
	print("Ravenwood sidewalks, playground and leaves: ","FAILED" if failed else "OK")
	quit(int(failed))
