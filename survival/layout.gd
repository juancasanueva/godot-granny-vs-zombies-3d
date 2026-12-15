extends RefCounted

# XZ metres, north towards -Z. Doors are keyed by room, not generation order.
const ZONES := {
	"Granny's house": Vector2.ZERO, "Park": Vector2(0,-26),
	"Farmland": Vector2(-26,0), "Gas station": Vector2(26,0),
	"School": Vector2(-26,-26), "Police station": Vector2(26,-26),
	"Industrial area": Vector2(-26,-52), "Downtown": Vector2(0,-52),
	"Shopping mall": Vector2(26,-52), "Cemetery": Vector2(-26,-78),
	"Forest": Vector2(26,-78), "Hospital": Vector2(0,-78),
}
const EXTRA_PATROL_ZONES := [
	"School", "Police station", "Industrial area", "Downtown", "Shopping mall", "Hospital",
]
const ROOF := Rect2(-9,-88,18,12)
const STAIRS := Rect2(-1.5,-76,3,4.5)
const RISE := 3.6
const WALL := 0.26
const CANAL_Z := -65.0
const CHANNEL := 2.5
# Ordered west to east: bridge centre and clear deck width, excluding rails.
const CROSSINGS := {-26: 3.8, -13: 2.4, 0: 5.2, 13: 2.4, 26: 3.8}
const PUDDLE_SIZE := Vector2(1.55,0.88)
const PUDDLES := [
	Vector2(0,-8), Vector2(-14,6), Vector2(13,-18), Vector2(-13,-34),
	Vector2(13,-46), Vector2(-26,-44), Vector2(-16,-80), Vector2(16,-70),
]

var bounds := Rect2(-39,-91,78,104)
var start := Vector2.ZERO
var zones := ZONES.duplicate()
var sites := {}
var rooms := {}
var buildings := {}
var initial_doors := {}
var spawns: Array[Vector2] = []
var props := []
var roadblocks := {}
var solids: Array[Rect2] = []
var rng := RandomNumberGenerator.new()

func zone(p: Vector2) -> String:
	for name in zones:
		if Rect2(zones[name]-Vector2(13,13), Vector2(26,26)).has_point(p):
			return name
	return ""

func room(p: Vector2) -> String:
	for id in rooms:
		if rooms[id].has_point(p):
			return id
	return ""

func inside(p: Vector2) -> bool:
	return room(p) != ""

func in_puddle(p: Vector2) -> bool:
	for center in PUDDLES:
		if ((p-center)/PUDDLE_SIZE).length_squared() <= 1.0:
			return true
	return false

func height(p: Vector2) -> float:
	if ROOF.has_point(p):
		return RISE
	if STAIRS.has_point(p):
		return RISE * (STAIRS.end.y-p.y) / STAIRS.size.y
	return 0.0

func _layout(seed_value: int):
	rng.seed = seed_value
	for collection in [sites, rooms, buildings, initial_doors, spawns, props, solids, roadblocks]:
		collection.clear()
	_house("home", start, "Granny's house", "43898a", "Pantry")
	_house("shop", Vector2(0,-23), "Park Market", "ac474a", "Groceries")
	_site("farm", "container", Vector2(-26,0), "Apple crate")
	_house("gas", zones["Gas station"], "Fuel", "ba5c3a", "Cooler")
	_house("school", zones.School, "School", "927341", "Lockers")
	_house("police_cache", zones["Police station"], "Police", "365e99", "Evidence locker")
	_site("police", "police", Vector2(23,-25), "Emergency radio")
	_site("tower_cache", "container", Vector2(-29,-54), "Toolbox")
	_site("power", "power", Vector2(-30,-49), "Generator")
	_site("tower", "tower", Vector2(-23,-53), "Tower console")
	_prop("Mast", Vector2(-26,-54), Vector2(2,2))
	_prop("Digger", Vector2(-22,-58), Vector2(4.7,2.4))
	_prop("FuelSign", Vector2(20,5), Vector2(1.55,0.8))
	_house("downtown", zones.Downtown, "Pharmacy", "2e837b", "Medicine cabinet")
	_house("mall", zones["Shopping mall"], "Midnight Mall", "824d89", "Department store")
	_site("cemetery", "container", Vector2(-26,-76), "Groundskeeper's chest")
	_site("forest", "container", Vector2(26,-78), "Camping gear")
	_hospital()
	_streets()
	_waterfront()
	_story("survivor", "Stranded survivor", Vector2(-30,-20), Vector2(-26,-32))
	_story("cat", "Missing cat", Vector2(-21,4), Vector2(2.5,-32))
	_story("restore", "Substation", Vector2(-30,-58), Vector2(-21,-47))
	_story("diary", "Survivor diary", Vector2(-29,-72), Vector2(-20,-79))
	_story("cache", "Supply cache", Vector2(21,-72), Vector2(31,-83))
	_story("origin", "Outbreak files", Vector2(4,-59), Vector2(22,-59))

func _story(id: String, title: String, a: Vector2, b: Vector2):
	_site(id, "story", a if rng.randf() < 0.5 else b, title)

func _house(id: String, p: Vector2, title: String, tint: String, stock: String):
	var rect := Rect2(p - Vector2(5,4), Vector2(10,8))
	rooms[id] = rect
	buildings[id] = {area=rect, title=title, tint=tint}
	_site(id, "container", p + Vector2(-1,-1.7), stock)
	_site(id+"_hide", "hide", p + Vector2(-3.8,-2.7), "Wardrobe")
	_site(id+"_light", "light", p + Vector2(3.9,2.7), "Lights")
	for side in [-1,1]:
		_wall(p + Vector2(5*side,0), Vector2(WALL,8), id)
		_wall(p + Vector2(3,4*side), Vector2(4,WALL), id)
	_wall(p + Vector2(1.7,-2), Vector2(WALL,4), id)
	_wall(p + Vector2(-3,-4), Vector2(4,WALL), id)
	for x in [-4.5,-1.5]:
		_wall(p + Vector2(x,4), Vector2(1,WALL), id)
	_opening(id+"_north", p + Vector2(0,-4), 1, 0)
	_opening(id+"_south", p + Vector2(0,4), -1, 2 if id != "home" and rng.randf() < 0.5 else 0)
	_opening(id+"_window", p + Vector2(-3,4), -1, 0, "window")
	if id == "home":
		_prop("Television", p + Vector2(3.5,-3.3), Vector2(1.7,0.7))
		_site("home_bed", "hide", p + Vector2(3.6,0.3), "Under the bed", "Bed")
	else:
		_prop("Shelf", p + Vector2(3.6,-2), Vector2(1.8,1))
		if id in ["shop","mall","school"]:
			_prop("Shelf", p + Vector2(-2,1.3), Vector2(2,1))

func _hospital():
	# One continuous footprint: lobby, enclosed stairwell, then elevated helipad.
	# There is no overlapping ground path beneath the deck.
	rooms.hospital = Rect2(-7.5,-76,15,7)
	_site("hospital", "container", Vector2(4,-74), "First aid cabinet")
	_site("stairs", "stairs", Vector2(0,-71), "Roof access")
	_site("beacon", "beacon", Vector2(-5,-81), "Rescue beacon")
	_site("board", "board", Vector2(1,-81), "Helipad")
	var wing := (ROOF.size.x-STAIRS.size.x)*.5
	_wall(Vector2(0,ROOF.position.y),Vector2(ROOF.size.x,WALL),"deck")
	for side in [-1,1]:
		_wall(Vector2(ROOF.end.x*side,ROOF.get_center().y),Vector2(WALL,ROOF.size.y),"deck")
		_wall(Vector2(7.5*side,-72.5), Vector2(WALL,7), "hospital")
		_wall(Vector2((STAIRS.end.x+wing*.5)*side,ROOF.end.y),Vector2(wing,WALL),"foundation")
		_wall(Vector2(1.5*side,-73.75), Vector2(WALL,4.5), "stairwell")
		_prop("Vent", Vector2(-3,-81 + side*3), Vector2(2.5,1.25))
	_prop("Vent", Vector2(5.5,-80), Vector2(1.5,3))
	_prop("Vent", Vector2(-5.85,-82.55), Vector2(2.1,1.05))
	_wall(Vector2(-6.5,-69), Vector2(2,WALL), "hospital")
	_wall(Vector2(-2.25,-69), Vector2(2.5,WALL), "hospital")
	_wall(Vector2(4.25,-69), Vector2(6.5,WALL), "hospital")
	_opening("hospital_main", Vector2(0,-69), -1, 1)
	_opening("hospital_side", Vector2(-4.5,-69), -1, 0)

func _streets():
	_site("bush", "hide", Vector2(-4,-7), "Hedge")
	_site("park", "fountain", Vector2(0,-32), "Water fountain", "Basin")
	_site("well", "fountain", Vector2(-23,2), "Farm well")
	_prop("RedBarn", zones.Farmland + Vector2(0,-6.22), Vector2(4.1,2.8))
	for x in [-1,1]:
		for z in [-1,0,1]:
			_prop("Grave", Vector2(-26+x*3,-78+z*3), Vector2(1.1,0.7))
			_prop("Fir", Vector2(26+x*(3+z),-78+z*4), Vector2(1.6,1.6))
		_prop("HayStack" if x<0 else "OrchardTractor", zones.Farmland + Vector2(x*4,-3), Vector2(3.6,1.6))
		_prop("Pump", Vector2(26+x*3,6), Vector2(1,1))
		_prop("Fir", Vector2(5*x,-31), Vector2(1.6,1.6))
	var options := ["School", "Park", "Gas station", "Shopping mall", "Downtown", "Cemetery", "Forest"]
	for id in 4:
		var at: Vector2 = zones[options.pop_at(rng.randi_range(0,options.size()-1))]
		_site("safe_%d" % id, "safe", at + Vector2(7,5), "Safe house")
	for district in zones:
		var pos: Vector2 = zones[district]
		_prop("Lantern", pos + Vector2(-8,-8), Vector2(0.35,0.35))
		if district not in ["Hospital", "Gas station"]:
			_prop("Fir", pos + Vector2(-7,6), Vector2(1.6,1.6))
		if district not in ["Cemetery","Hospital","Forest"]:
			var parking := pos + Vector2(rng.randf_range(-6,6), -12)
			# The northern road ends at the towpath. Park beside, not across, the decks.
			if pos.y == -52:
				var offset := remap(parking.x-pos.x,-6,6,3.8,5.0)
				parking = pos + Vector2(offset if pos.x>0 else -offset, -8.5)
			_site("car_%s" % district, "alarm", parking, "Car alarm")
		if district != "Granny's house" and rng.randf() < 0.5:
			_prop("Barrier", pos + Vector2(12,1), Vector2(1,4))
		for edge in [-1,1]:
			spawns.append(pos + Vector2(10*edge, rng.randf_range(-6,6)))
			var lane = pos.y + 10*edge
			if district=="Hospital" and edge<0:
				lane = ROOF.position.y-1.0
			spawns.append(Vector2(pos.x+rng.randf_range(-6,6),lane))
	spawns.sort_custom(func(a,b): return a.distance_squared_to(start) < b.distance_squared_to(start))
	preload("res://survival/playground.gd").layout(self)
	preload("res://survival/cemetery.gd").new().layout(self)
	preload("res://survival/roads.gd").new().layout(self)
	# Reserve the first and last slots for the introductory Walker and hospital guards.
	spawns.push_front(Vector2(2,-8))
	spawns.append_array([Vector2(3,-67), Vector2(-8.5,-72)])

func patrol_spawns(hard: bool) -> Array:
	var chosen := [spawns.front(), spawns[-2], spawns[-1]]
	var streets := {}
	for district in zones:
		streets[district] = []
	for p in spawns:
		streets[zone(p)].append(p)
	for district in streets:
		var candidates: Array = streets[district]
		var remaining := 2 if hard else 1
		if district in EXTRA_PATROL_ZONES:
			remaining += 1
		for p in chosen:
			if p in candidates:
				candidates.erase(p)
				remaining -= 1
		# Prefer open gaps, counting neighbors across district boundaries too.
		for i in remaining:
			var best: Vector2
			var widest := -1.0
			for p in candidates:
				var gap := INF
				for other in chosen:
					gap = minf(gap, p.distance_squared_to(other))
				if gap > widest:
					widest = gap
					best = p
			chosen.append(best)
			candidates.erase(best)
	# Keep the roster ordered along the route from Granny's house.
	return spawns.filter(func(p): return p in chosen)

func _waterfront():
	var bank := bounds.position.x
	for x in CROSSINGS:
		var half_width: float = CROSSINGS[x] / 2
		_channel(bank,x-half_width)
		bank = x+half_width
	_channel(bank,bounds.end.x)
	for side in [-1,1]:
		for z in [-87,-69,-43,-17,9]:
			_prop("Sealed",Vector2(side*36.4,z),Vector2(4.0,3.3))
		_prop("Sealed",Vector2(side*12,-87),Vector2(4.2,3.3))
	var alleys := [Vector2(-7,-20),Vector2(19,-29),Vector2(-19,-53),Vector2(33,-56)]
	for i in alleys.size():
		_site("dumpster_%d" % i,"hide",alleys[i],"Dumpster","Dumpster")

func _channel(west: float, east: float):
	_prop("Canal",Vector2((west+east)/2,CANAL_Z),Vector2(east-west,CHANNEL))

func _opening(id: String, center: Vector2, side: int, state: int, kind := "door"):
	var rect := Rect2(center-Vector2(1,WALL/2), Vector2(2,WALL))
	sites[id] = {kind=kind, p=center+Vector2(0,0.6*side), title=kind.capitalize(), rect=rect, center=center}
	initial_doors[id] = state

func _site(id: String, kind: String, center: Vector2, title: String, model := ""):
	var size := Vector2(1.3,0.8)
	if model == "":
		model = kind
	match model:
		"safe": size = Vector2(3,3)
		"Basin": size = Vector2(3.2,3.2)
		"alarm": size = Vector2(4.8,2)
		"hide": size = Vector2(1.55,1)
		"Bed": size = Vector2(1.75,2.5)
		"Dumpster": size = Vector2(1.9,1.15)
		"light": size = Vector2(0.4,0.4)
		"stairs","board": size = Vector2.ZERO
	var p := center
	if size != Vector2.ZERO:
		_prop(model, center, size, id)
		p.y += size.y * 0.5 + 0.6
	sites[id] = {kind=kind, p=p, title=title, center=center}

func _wall(center: Vector2, size: Vector2, id: String):
	_prop("Wall", center, size, id)

func _prop(kind: String, center: Vector2, size: Vector2, id := "", solid := true):
	var rect := Rect2(center-size*0.5,size)
	if solid:
		solids.append(rect)
	props.append({kind=kind, rect=rect, id=id})
