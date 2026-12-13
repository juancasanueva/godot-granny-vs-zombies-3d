extends RefCounted

# The primary contract owns one optional slot. Both use the same rules.
enum { RESCUE, DEFEND, SUPPLIES, POWER, EXTRACTION, ESCORT, OFF }
const TITLES = ["Rescue crew","Hold the fort","Medical run","Lights on","Extraction","Safe passage","No mission"]
const PAY = [150,300,200,125,175,225,0]
const BONUSES = ["+25 HP","Ammo pack","Full heal","Ammo for all","+500 points","+50 XP",""]
const HINTS = ["Rescue 5 survivors • 10s each","Defend the building for 1 minute",
	"Collect 10 medical bags","Repair 5 units • 1 per blackout","Reach the helipad in 22s",
	"Escort a survivor to the helipad","Play without objectives"]
const HOLD = [10.0,60.0,0.0,1.5,0.0,0.0]
const RADII = [2.2,5.0,1.55,2.4,2.7,2.7]
const GLOW = "+36eacf"
const SECOND_GLOW = "+ffbf47"
const Crew = preload("res://survivors.gd")

var choice := RESCUE
var extra := OFF
var secondary
var glow := GLOW
var crew := Crew.new()
var daily := preload("res://daily_challenge.gd").new()
var day := 0
var daily_paid := false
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

func contracts():
	return [self,secondary] if secondary else [self]

func ongoing():
	return active or (secondary != null and secondary.active)

func any_completed():
	return completed or (secondary != null and secondary.completed)

func overtime():
	# Five outages can take almost three minutes on a slow weather cycle.
	for task in contracts():
		if task.active and task.choice == POWER:
			return 200.0
	return 120.0

func banner_count():
	var count = 0
	for task in contracts():
		if task.active or task.notice > 0:
			count += 1
	return count

func clear_marker():
	if marker:
		marker.hide()
		marker.queue_free()
		marker = null
		beacon = null

func clear():
	if secondary:
		secondary.clear()
		secondary = null
	crew.clear()
	daily_paid = false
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
	day = daily.today()
	_start(game)
	if extra != OFF and extra != choice:
		secondary = get_script().new()
		secondary.choice = extra
		secondary.day = day
		secondary.glow = SECOND_GLOW
		secondary._start(game,points)

func _start(game,reserved := []):
	var map = game.district
	var east = map.extent.x
	var middle = -map.extent.y
	var north = middle*2
	var avenue = map.avenues[0]
	match choice:
		RESCUE:
			points.assign([
				Vector3(-10,0,-1), Vector3(avenue,0,middle*0.75),
				Vector3(-12,0,north), Vector3(11-east,0,north), Vector3(-east,0,middle+5),
			])
		DEFEND:
			points.append(Vector3(10,0,north-4.1))
		SUPPLIES:
			# Follow the outer road around the district, clear of the rounded corners.
			points.assign([
				Vector3(12.5,0,0), Vector3(east-13,0,0),
				Vector3(east,0,middle+2.5), Vector3(east,0,middle-7),
				Vector3(east-13,0,north), Vector3(4,0,north),
				Vector3(-12,0,north), Vector3(11-east,0,north),
				Vector3(-east,0,middle-5), Vector3(-east,0,middle+5),
			])
		POWER:
			points.assign([
				Vector3(-10,0,-2.9), Vector3(-east,0,middle+5),
				Vector3(-12,0,north), Vector3(14,0,north), Vector3(east,0,middle+2.5),
			])
		EXTRACTION:
			points.append(Vector3(17 if map.road_layout == 2 else 10,0,north))
			time_left = 22.0
		ESCORT:
			points.assign([Vector3(-12.5,0,0),Vector3(east,0,middle-2)])
	for i in points.size():
		if not reserved.is_empty():
			points[i] = _separate(map,points[i],reserved)
		points[i].y = game.ground(points[i])
	active = true
	_place(game)

func _separate(map,origin,reserved):
	# Several routes use the same street corner. Move only the second marker.
	if not reserved.any(func(p): return origin.distance_to(p)<3.0):
		return origin
	for direction in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
		var spot = origin+direction*3.6
		var at = Vector2(spot.x,spot.z)
		if reserved.any(func(p): return spot.distance_to(p)<3.0):
			continue
		if points.any(func(p): return spot.distance_to(p)<3.0):
			continue
		if map.obstacles.any(func(rect): return rect.grow(0.7).has_point(at)):
			continue
		if map.constrain(spot).is_equal_approx(spot) and not map.route(Vector2.ZERO,at).is_empty():
			return spot
	return origin

func step(game, dt):
	for task in contracts():
		task._advance(game,dt)

func _advance(game,dt):
	if active and choice == ESCORT and index == 1:
		# Let the escort reach the ring even when Granny stands on its edge.
		var escort = crew.members[0]
		if game.hero.position.distance_to(points[1]) <= RADII[ESCORT]:
			escort.offset = points[1]-game.hero.position
		else:
			escort.offset = game.NEAR*Crew.SLOTS[5].y
	crew.step(game,dt)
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
	if choice == ESCORT and index == 1:
		var gap = crew.members[0].position - points[index]
		if Vector2(gap.x,gap.z).length() > RADII[ESCORT]:
			return
	progress += dt
	if progress + 0.00001 < HOLD[choice]:
		return
	if choice == POWER:
		# End just this outage. The weather controller switches all fixtures back on.
		game.weather.outage_end = game.weather.elapsed
	elif choice == RESCUE:
		crew.recruit(game,points[index],index)
	elif choice == ESCORT:
		if index == 0:
			crew.recruit(game,points[index],5)
		else:
			crew.release(crew.members[0])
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
	match choice:
		RESCUE: game.health = mini(game.max_health,game.health+25)
		DEFEND: game.armory.refill(game.armory.current())
		SUPPLIES: game.health = game.max_health
		POWER:
			for id in game.armory.owned:
				game.armory.refill(id)
		EXTRACTION: game.score += 500
	game.career.mission_done(game,50 if choice == ESCORT else 0)
	daily_paid = daily.claim(game,choice,day,OFF)
	game.jam = 0.0
	game.sound("Cash")

func detail(game):
	match choice:
		RESCUE: return "%d/%d safe  •  Stay %ds" % [index,points.size(),ceili(HOLD[choice]-progress)]
		DEFEND: return "Hold ring  •  %d / %ds" % [floori(progress),HOLD[choice]]
		SUPPLIES: return "Medical bags  •  %d / %d" % [index,points.size()]
		POWER:
			var hint = "Repair now!" if game.weather.power_cut else "Wait for outage"
			return "%d/%d  •  %s" % [index,points.size(),hint]
		EXTRACTION: return "Reach pad   •   %ds" % ceili(time_left)
		ESCORT:
			if index == 0:
				return "Find the survivor"
			return "Wait for survivor" if game.hero.position.distance_to(points[1]) <= RADII[ESCORT] else "Lead to helipad"
	return ""

func _place(game):
	var art = game.art
	marker = art.group(game,points[index])
	marker.name = "MissionTarget"
	var radius = RADII[choice]
	# Lift the outline above both road and curb at the edge of a zone.
	art.hoop(marker,Vector3.UP*(0.16-marker.position.y),radius,0.04,glow)
	beacon = art.group(marker,Vector3.UP*2.45)
	beacon.rotation.y = game.STREET_YAW
	for side in [-1,1]:
		var bar = art.box(beacon,Vector3(side*0.134,0,0),Vector3(0.39,0.11,0.12),glow)
		bar.rotation.z = side*0.68
	var prop = art.group(marker)
	prop.rotation.y = game.STREET_YAW
	if choice == ESCORT and index == 0:
		_survivor(art,prop,5)
		return
	match choice:
		RESCUE:
			_survivor(art,prop,index)
		DEFEND:
			prop.position.z = -1.75
			art.tube(prop,Vector3.UP,0.055,0.055,2,"34304e")
			art.box(prop,Vector3(0.55,1.64,0),Vector3(1.05,0.7,0.08),"184c60")
			_cross(art,prop,Vector3(0.55,1.64,0.05),glow)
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
			art.box(prop,Vector3(0.3,0.66,0.42),Vector3(0.27,0.36,0.06),glow)
			art.tube(prop,Vector3(0.36,1.24,0),0.11,0.11,0.39,"34304e")
		EXTRACTION, ESCORT:
			for side in [-1,1]:
				art.box(prop,Vector3(side*0.65,0.05,0),Vector3(0.33,0.05,2.52),glow)
			art.box(prop,Vector3.UP*0.05,Vector3(1.3,0.05,0.36),glow)

func _cross(art, parent, at, tint):
	art.box(parent,at,Vector3(0.51,0.15,0.05),tint)
	art.box(parent,at,Vector3(0.15,0.51,0.06),tint)

func _survivor(art, parent, variant):
	var skin = Crew.SKINS[variant]
	var shirt = Crew.SHIRTS[variant]
	art.ball(parent,Vector3.UP*0.78,Vector3(0.82,1,0.64),shirt)
	art.ball(parent,Vector3.UP*1.41,Vector3(0.9,0.89,0.88),skin)
	art.ball(parent,Vector3.UP*1.71,Vector3(0.97,0.55,0.95),"ffc336")
	art.tube(parent,Vector3.UP*1.63,0.55,0.55,0.09,"ffad2e")
	for side in [-1,1]:
		art.ball(parent,Vector3(side*0.16,1.4,0.404),Vector3(0.09,0.15,0.08),"211731")
		art.ball(parent,Vector3(side*0.48,1.08,0),Vector3(0.23,0.39,0.26),skin)
		var plank = art.box(parent,Vector3(0,0.48,0.38+side*0.05),Vector3(1.43,0.2,0.09),"aa623e")
		plank.rotation.z = side*0.44
