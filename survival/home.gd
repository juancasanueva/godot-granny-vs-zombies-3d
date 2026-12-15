extends Node3D

# Points on the walkable side of each furnishing, not inside its mesh.
const SPOTS = {
	"wardrobe": Vector3(-6.25,0,-1.05), "normal": Vector3(-3.28,0,-2.62),
	"resume": Vector3(0,0,-1.84), "hard": Vector3(3.28,0,-2.62),
	"profile": Vector3(6.25,0,-1.05),
}
const START = Vector3(0,0,1.8)
var stations := {}
var pads := {}
var clock := 0.0
var walk := 0.0
var display
var lamp
var saved_position := START
var previewing := false

func build(r):
	var art = r.game.art
	var room = preload("res://survival/home_art.gd").new()
	room.furnish(self,art)
	lamp = room.lamp
	display = preload("res://survival/stage.gd").new()
	add_child(display)
	for id in SPOTS:
		var color = {"normal":"+4fffc6","hard":"+ff564d","resume":"+fbbb45"}.get(id,"+8adfff")
		pads[id] = art.hoop(self,SPOTS[id]+Vector3.UP*.045,.65,.032,color)
		pads[id].visible = false

func enter(r):
	show()
	stations = SPOTS.duplicate()
	if not r.has_save:
		stations.erase("resume")
	saved_position = START
	clock = 0.0
	walk = 0.0
	var hero = r.game.hero
	hero.show()
	hero.position = START
	hero.rotation.y = 0
	hero.get_node("Body").scale = Vector3.ONE
	update_room(r,0,Vector3.ZERO)

func nearby(hero) -> String:
	for id in stations:
		if hero.position.distance_to(stations[id]) < 1.52:
			return id
	return ""

func update_room(r,dt,motion):
	var game = r.game
	var hero = game.hero
	clock += dt
	var preview = r.panel=="wardrobe"
	if preview:
		if not previewing:
			saved_position = hero.position
		hero.position = START
		hero.rotation.y = .45*sin(clock*1.6)
		game.frame_camera(START+Vector3.UP*1.16,Vector3.BACK,14,4.7,.83)
	else:
		if previewing:
			hero.position = saved_position
			hero.rotation.y = 0
		var next = hero.position + motion*dt*4.86
		# Keep the front of the rug open, with space for the bed and armchair.
		next = next.clamp(Vector3(-7.3,0,-2.7),Vector3(7.3,0,4.1))
		if absf(next.x)>4.95 and (next.z< -1.5 or next.z>1.0):
			if absf(hero.position.x)>4.95:
				next.z = clampf(next.z,-1.5,1.0)
			else:
				next.x = hero.position.x
		if absf(next.x)<1.45 and next.z< -2.0:
			if absf(hero.position.x)<1.45:
				next.z = -2.0
			else:
				next.x = hero.position.x
		hero.position = next
		game.frame_camera(Vector3(0,1.1,.42),game.LOT_NEAR,32,10.6,1.82)
	previewing = preview
	game.camera.far = maxf(52,game.camera.position.length()+20)
	game.follow.position = hero.position
	walk += dt*(12 if motion.length_squared()>0 else 2.73)
	game.art.pose(hero,walk,1.0 if motion.length_squared()>0 else .1,0,0)
	display.dress(game,6,r.journal.profile.outfit)
	lamp.light_energy = 2.4+.12*sin(clock*3.1)
	var selected = nearby(hero)
	for id in pads:
		var pad = pads[id]
		pad.visible = id in stations and r.panel=="menu"
		pad.scale = Vector3.ONE*(1.15+.09*sin(clock*5) if id==selected else .84)
