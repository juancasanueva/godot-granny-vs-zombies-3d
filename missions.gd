extends RefCounted

# One optional contract per run. Mission progress never gates the wave counter.
enum { RESCUE, DEFEND, SUPPLIES, POWER, EXTRACTION, OFF }
const TITLES = ["Rescue crew","Hold the fort","Medical run","Lights on","Extraction","No mission"]
const PAY = [150,300,200,125,175,0]
const HINTS = ["Stay with each survivor for 2s","Defend the building for 60s",
	"Collect 3 medical bags","Repair during a blackout","Reach the helipad in 22s","Play without an objective"]
const HOLD = [2.0,60.0,0.0,1.5,0.0]
const RADII = [2.2,5.0,1.55,2.4,2.7]
const GLOW = "+36eacf"

var choice := RESCUE
var active := false
var completed := false
var points: Array[Vector3] = []
var index := 0
var progress := 0.0
var time_left := 0.0
var notice := 0.0
var marker: Node3D
var beacon: Node3D

func reward():
	return PAY[choice]

func clear_marker():
	if marker:
		marker.hide()
		marker.queue_free()
		marker = null
		beacon = null

func clear():
	clear_marker()
	active = false
	completed = false
	points.clear()
	index = 0
	progress = 0.0
	time_left = 0.0
	notice = 0.0

func begin(game):
	if game.endless.active or choice == OFF:
		return
	var map = game.district
	var north = -map.extent.y*2
	var avenue = map.avenues[0]
	match choice:
		RESCUE:
			points.assign([Vector3(-9,0,-1),Vector3(avenue,0,-map.extent.y*0.75)])
		DEFEND:
			points.append(Vector3(10,0,north-4.1))
		SUPPLIES:
			points.assign([Vector3(10,0,0),Vector3(avenue,0,-map.extent.y*0.65),Vector3(-10,0,north)])
		POWER:
			points.append(Vector3(-10,0,-2.9))
		EXTRACTION:
			points.append(Vector3(17 if map.road_layout == 2 else 10,0,north))
			time_left = 22.0
	for i in points.size():
		points[i].y = game.ground(points[i])
	active = true
	_place(game)

func step(game, dt):
	notice = maxf(0,notice-dt)
	if not active:
		return
	var offset = game.hero.position - points[index]
	var inside = Vector2(offset.x,offset.z).length() <= RADII[choice]
	beacon.position.y = 2.45 + sin(game.clock*4)*0.13
	if choice == EXTRACTION:
		time_left = maxf(0,time_left-dt)
		if time_left < 0.00001:
			active = false
			notice = 4
			clear_marker()
			return
	if not inside or (choice == POWER and not game.weather.power_cut):
		if choice != DEFEND:
			progress = 0
		return
	progress += dt
	if progress + 0.00001 < HOLD[choice]:
		return
	if choice == POWER:
		# End just this outage. The weather controller switches all fixtures back on.
		game.weather.outage_end = game.weather.elapsed
	clear_marker()
	index += 1
	progress = 0
	if index < points.size():
		game.sound("ready")
		_place(game)
		return
	active = false
	completed = true
	notice = 4
	game.armory.cash += reward()
	game.career.mission_done(game)
	game.jam = 0.0
	game.sound("Cash")

func detail(game):
	match choice:
		RESCUE: return "Stay 2s   •   %d / 2 safe" % index
		DEFEND: return "Hold ring   •   %d / 60s" % floori(progress)
		SUPPLIES: return "Medical bags   •   %d / 3" % index
		POWER: return "Stay close to repair!" if game.weather.power_cut else "Wait for a blackout"
		EXTRACTION: return "Reach pad   •   %ds" % ceili(time_left)
	return ""

func _place(game):
	var art = game.art
	marker = art.group(game,points[index])
	marker.name = "MissionTarget"
	var radius = RADII[choice]
	# Lift the outline above both road and curb at the edge of a zone.
	art.hoop(marker,Vector3.UP*(0.16-marker.position.y),radius,0.04,GLOW)
	beacon = art.group(marker,Vector3.UP*2.45)
	beacon.rotation.y = game.STREET_YAW
	for side in [-1,1]:
		var bar = art.box(beacon,Vector3(side*0.134,0,0),Vector3(0.39,0.11,0.12),GLOW)
		bar.rotation.z = side*0.68
	var prop = art.group(marker)
	prop.rotation.y = game.STREET_YAW
	match choice:
		RESCUE:
			_survivor(art,prop)
		DEFEND:
			prop.position.z = -1.75
			art.tube(prop,Vector3.UP,0.055,0.055,2,"34304e")
			art.box(prop,Vector3(0.55,1.64,0),Vector3(1.05,0.7,0.08),"184c60")
			_cross(art,prop,Vector3(0.55,1.64,0.05),GLOW)
		SUPPLIES:
			art.box(prop,Vector3.UP*0.48,Vector3(1.1,0.82,0.57),"d43355")
			art.box(prop,Vector3.UP*0.9,Vector3(0.5,0.19,0.14),"271d36")
			_cross(art,prop,Vector3(0,0.48,0.3),"+fff5d4")
			_cross(art,prop,Vector3(0,0.48,-0.3),"+fff5d4")
		POWER:
			art.box(prop,Vector3.UP*0.56,Vector3(1.35,1.02,0.8),"e99a2a")
			for side in [-1,1]:
				art.box(prop,Vector3(side*0.61,0.56,0),Vector3(0.14,1.15,0.91),"36324c")
			for i in 4:
				art.box(prop,Vector3(-0.2,0.33+i*0.16,0.411),Vector3(0.5,0.08,0.04),"382639")
			art.box(prop,Vector3(0.3,0.66,0.42),Vector3(0.27,0.36,0.06),GLOW)
			art.tube(prop,Vector3(0.36,1.24,0),0.11,0.11,0.39,"34304e")
		EXTRACTION:
			for side in [-1,1]:
				art.box(prop,Vector3(side*0.65,0.05,0),Vector3(0.33,0.05,2.52),GLOW)
			art.box(prop,Vector3.UP*0.05,Vector3(1.3,0.05,0.36),GLOW)

func _cross(art, parent, at, tint):
	art.box(parent,at,Vector3(0.51,0.15,0.05),tint)
	art.box(parent,at,Vector3(0.15,0.51,0.06),tint)

func _survivor(art, parent):
	var skin = "ffc68a" if index == 0 else "b86a48"
	art.ball(parent,Vector3.UP*0.78,Vector3(0.82,1,0.64),"387ca6" if index == 0 else "a453b9")
	art.ball(parent,Vector3.UP*1.41,Vector3(0.9,0.89,0.88),skin)
	art.ball(parent,Vector3.UP*1.71,Vector3(0.97,0.55,0.95),"ffc336")
	art.tube(parent,Vector3.UP*1.63,0.55,0.55,0.09,"ffad2e")
	for side in [-1,1]:
		art.ball(parent,Vector3(side*0.16,1.4,0.404),Vector3(0.09,0.15,0.08),"211731")
		art.ball(parent,Vector3(side*0.48,1.08,0),Vector3(0.23,0.39,0.26),skin)
		var plank = art.box(parent,Vector3(0,0.48,0.38+side*0.05),Vector3(1.43,0.2,0.09),"aa623e")
		plank.rotation.z = side*0.44
