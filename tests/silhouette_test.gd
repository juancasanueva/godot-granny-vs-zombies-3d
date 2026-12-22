extends SceneTree

# Granny must stay readable behind zombies. With a real renderer, compare each
# view with and without the reveal pass. Headless runs check the setup only.
const Cast = preload("res://cast.gd")
const Wardrobe = preload("res://wardrobe.gd")
var failed := false
var art = Cast.new()
var stage := Node3D.new()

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

func differs(a, b, x, y) -> bool:
	var c = a.get_pixel(x,y)-b.get_pixel(x,y)
	return absf(c.r)+absf(c.g)+absf(c.b) > 0.06

# Count the pixels that change when only the reveal pass is switched on. Pipelines
# may finish compiling mid-test, so skip any pixel that isn't the same again after.
func revealed(paint) -> int:
	var reveal = paint.next_pass
	var on = await frame()
	paint.next_pass = null
	var off = await frame()
	paint.next_pass = reveal
	var again = await frame()
	var count = 0
	for y in range(0,on.get_height(),2):
		for x in range(0,on.get_width(),2):
			if differs(on,off,x,y) and not differs(on,again,x,y):
				count += 1
	return count

# A new enemy can take a few frames to draw from a cold shader cache.
func shows(paint, least) -> bool:
	for attempt in 20:
		if await revealed(paint) > least:
			return true
	return false

func marked(part) -> bool:
	for node in [part]+part.get_children():
		if node is MeshInstance3D and art.SILHOUETTE in [node.material_overlay,node.material_override]:
			return true
	return false

func run():
	if not "SILHOUETTE" in art:
		push_error("Granny has no silhouette")
		quit(1)
		return
	check(art.SILHOUETTE.next_pass == null,"Off until the player turns it on")
	art.show_silhouette(true)
	root.add_child(stage)
	var hero = art.actor(stage,0)
	var wardrobe = Wardrobe.new()
	for outfit in Wardrobe.OUTFITS.size():
		wardrobe.preview(outfit,hero)
		for part in hero.get_node("Body").find_children("*","MeshInstance3D",true,false):
			if part.name != "Silhouette":
				check(marked(part),"Outfit %d silhouette includes %s" % [outfit,part.name])
	for slot in Cast.PROPS.size():
		var prop = art.equip(hero,slot+1)
		check(prop.material_overlay == null and hero.get_node("Body/Chest/Grip").visible,
			"Leave the upgrade finish on %s alone" % prop.name)
	if DisplayServer.get_name() != "headless":
		await views(hero,wardrobe)
	stage.queue_free()
	await process_frame
	quit(1 if failed else 0)

func views(hero, wardrobe):
	var camera := Camera3D.new()
	stage.add_child(camera)
	camera.position = Vector3(0,3.2,6)
	camera.look_at(Vector3.UP)
	stage.add_child(DirectionalLight3D.new())
	var paint = art.SILHOUETTE
	art.equip(hero,1)
	for outfit in Wardrobe.OUTFITS.size():
		wardrobe.preview(outfit,hero)
		check(await revealed(paint) == 0,"No silhouette in the open with outfit %d" % outfit)
	var brute = art.actor(stage,3)
	brute.position.z = -1.6
	check(await revealed(paint) == 0,"No silhouette in front of a zombie")
	brute.position.z = 1.3
	check(await shows(paint,300),"Show Granny through a zombie")
	brute.visible = false
	var wall = art.box(stage,Vector3(0,1.2,1.3),Vector3(3,2.4,0.2),"777777")
	check(await revealed(paint) == 0,"Scenery does not trigger the silhouette")
	wall.free()
	for kind in range(1,Cast.CAST.size()):
		var zombie = art.actor(stage,kind)
		zombie.position.z = 1.2
		check(await shows(paint,40),"Show Granny through enemy %d" % kind)
		zombie.free()
