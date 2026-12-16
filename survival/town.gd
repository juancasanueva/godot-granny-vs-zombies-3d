extends "res://survival/layout.gd"

const RADIUS := 0.34
const MOVE_STEP := 0.22
const BUCKET := 6.0
const SHOVE := 2.0
const SHOVE_SPEED := 4.5
const CELL := 0.5
const NEIGHBORS := [
	Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT,
	Vector2i(-1,-1), Vector2i(-1,1), Vector2i(1,-1), Vector2i(1,1),
]
var _grid := AStarGrid2D.new()
var _buckets := {}
var _building_buckets := {}
var _doors := {}
var _view
var cars := {}
var car_hit
var _contact := Rect2()

func generate(seed_value: int):
	_grid.region = Rect2i(Vector2i(bounds.position / CELL), Vector2i(bounds.size / CELL))
	_grid.cell_size = Vector2.ONE * CELL
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	for seed_offset in 4:
		_layout(seed_value + seed_offset if seed_offset < 3 else 0)
		var unlocked := initial_doors.duplicate()
		for id in unlocked:
			if unlocked[id] == 0:
				unlocked[id] = 1
		_buckets.clear()
		apply(unlocked)
		if _valid():
			apply(initial_doors)
			cars.clear()
			_contact = Rect2()
			for prop in props:
				if prop.kind=="alarm":
					cars[sites[prop.id].p] = prop.rect
			return
	push_error("Ravenwood fallback layout is unreachable")

func _valid() -> bool:
	var from := start
	for site in sites.values():
		if not walkable(site.p):
			return false
		if site.kind in ["container","safe","power","tower","police","stairs","beacon","board"]:
			if path(from,site.p).is_empty():
				return false
			from = site.p
	for p in spawns:
		if not walkable(p):
			return false
	return true

# Physical rectangles block sight. Only the motion and navigation queries add
# body clearance. Rebuild both indices together so even shared edge cells agree.
func apply(doors: Dictionary):
	if doors == _doors and not _buckets.is_empty():
		return
	_doors = doors.duplicate()
	_buckets.clear()
	_building_buckets.clear()
	_grid.fill_solid_region(_grid.region, false)
	for rect in solids:
		_index(rect)
	for prop in props:
		if prop.kind in ["Wall","Sealed","safe","RedBarn","CemeteryCrypt"]:
			_bucket(_building_buckets,prop.rect)
	for id in initial_doors:
		if doors.get(id,0) != 1:
			_index(sites[id].rect)
			_bucket(_building_buckets,sites[id].rect)

# Keep Granny's free pushes separate from the timed, sideways zombie shove.
# Both are offsets from the original layout, never references to scene nodes.
func restore_roadblocks(s):
	for home in roadblocks:
		_shift(s,home)
	apply(s.doors)

func _shift(s,home):
	var gate = roadblocks[home]
	var area: Rect2 = gate.home
	area.position += s.get("pushed_gates",{}).get(home,Vector2.ZERO)
	area.position += gate.axis*s.get("roadblocks",{}).get(home,0.0)
	if gate.rect!=area:
		gate.rect = area
		solids[gate.slot] = area
		_buckets.clear()

func _occupied(s,area: Rect2) -> bool:
	var padded = area.grow(RADIUS)
	if padded.has_point(s.pos):
		return true
	for actor in s.enemies:
		if padded.has_point(actor.p):
			return true
	return false

func _can_shift(s,gate,delta: Vector2) -> bool:
	var target: Rect2 = gate.rect
	target.position += delta
	var swept = target.merge(gate.rect)
	if not bounds.encloses(target) or _occupied(s,swept):
		return false
	# Don't let a gate slide up a curb into an entrance or across the pavement.
	for center in zones.values():
		if swept.intersects(Rect2(center-Vector2.ONE*9.5,Vector2.ONE*19)):
			return false
	for solid in solids:
		if solid!=gate.rect and swept.intersects(solid):
			return false
	return true

func _push_gate(s,next: Vector2,step: Vector2) -> Vector2:
	for home in roadblocks:
		var gate = roadblocks[home]
		var contact: Rect2 = gate.rect.grow(RADIUS)
		if not contact.has_point(next):
			continue
		if absf(s.get("roadblocks",{}).get(home,SHOVE))<SHOVE:
			break
		# As in Play, press the nearest face and keep tangential movement.
		var offset = next-contact.get_center()
		var margin = contact.size*.5-offset.abs()
		var push = Vector2(step.x,0) if margin.x<margin.y else Vector2(0,step.y)
		var shift = push*.74
		if push.dot(offset)>=0 or not _can_shift(s,gate,shift):
			break
		if not s.has("pushed_gates"):
			s.pushed_gates = {}
		s.pushed_gates[home] = s.pushed_gates.get(home,Vector2.ZERO)+shift
		_shift(s,home)
		_refresh_routes(s)
		return next-push+shift
	return next

func shove(s,home,hit,dt) -> bool:
	var gate = roadblocks[home]
	if s.get("roadblocks",{}).has(home):
		return false
	var side = -1 if (hit-gate.rect.get_center()).dot(gate.axis)>0 else 1
	if not _can_shift(s,gate,gate.axis*side*SHOVE):
		return false
	if not s.has("roadblocks"):
		s.roadblocks = {}
	s.roadblocks[home] = side*minf(SHOVE_SPEED*dt,SHOVE)
	_shift(s,home)
	_refresh_routes(s)
	return true

func _refresh_routes(s):
	apply(s.doors)
	# A later bend may now cross the gate even if the next waypoint is safe.
	for actor in s.enemies:
		var from = actor.p
		for waypoint in actor.route:
			if not passable(from,waypoint):
				actor.route.clear()
				actor.retry = 0.0
				break
			from = waypoint

func slide_roadblocks(s,dt):
	var changed = false
	for home in s.roadblocks:
		var offset: float = s.roadblocks[home]
		if absf(offset)>=SHOVE or not roadblocks.has(home):
			continue
		var gate = roadblocks[home]
		var next = move_toward(offset,signf(offset)*SHOVE,SHOVE_SPEED*dt)
		if not _can_shift(s,gate,gate.axis*(next-offset)):
			continue
		s.roadblocks[home] = next
		_shift(s,home)
		changed = true
	if changed:
		_refresh_routes(s)

func _index(rect: Rect2):
	var padded := rect.grow(RADIUS)
	var first := Vector2i((padded.position / CELL).ceil())
	var last := Vector2i((padded.end / CELL).floor())
	_grid.fill_solid_region(Rect2i(first, last-first+Vector2i.ONE), true)
	_bucket(_buckets,rect,RADIUS)

func _bucket(buckets: Dictionary, rect: Rect2, padding := 0.0):
	var padded := rect.grow(padding)
	for x in range(floori(padded.position.x/BUCKET), floori(padded.end.x/BUCKET)+1):
		for z in range(floori(padded.position.y/BUCKET), floori(padded.end.y/BUCKET)+1):
			var key := Vector2i(x,z)
			if not buckets.has(key):
				buckets[key] = []
			buckets[key].append(rect)

func walkable(p: Vector2) -> bool:
	if not bounds.has_point(p):
		return false
	for rect: Rect2 in _buckets.get(Vector2i((p/BUCKET).floor()), []):
		if rect.grow(RADIUS).has_point(p):
			return false
	return true

# Old snapshots may put an actor inside a new street prop. Leave valid
# positions (including hiding places) untouched and try the closest ring first.
func arrival(p: Vector2) -> Vector2:
	if walkable(p):
		return p
	var obstructed = false
	for prop in props:
		if prop.kind.begins_with("Cemetery") or prop.kind.begins_with("Road") or prop.kind in ["Basin","Bench","SwingFrame","RedBarn"]:
			if prop.rect.grow(RADIUS).has_point(p):
				obstructed = true
				break
	if not obstructed:
		return p
	for ring in range(1,9):
		for dir in NEIGHBORS:
			var candidate = p + Vector2(dir).normalized() * (ring*CELL)
			if walkable(candidate):
				return candidate
	return p

func move(p: Vector2, delta: Vector2, player = null) -> Vector2:
	# Substeps are shorter than the thinnest padded obstacle, including on a hitch.
	var steps := maxi(1, ceili(delta.length()/MOVE_STEP))
	var step := delta / steps
	if player!=null:
		car_hit = null
		# A blocked step can stop just short of the body. Rearm only after separation.
		if not _contact.grow(RADIUS+MOVE_STEP).has_point(p):
			_contact = Rect2()
	for i in steps:
		var next := p + step
		if player!=null and not walkable(next):
			next = _push_gate(player,next,step)
		if walkable(next):
			p = next
			continue
		if player!=null and _contact==Rect2():
			for point in cars:
				if cars[point].grow(RADIUS).has_point(next):
					_contact = cars[point]
					car_hit = point
					break
		if walkable(Vector2(next.x,p.y)):
			p.x = next.x
		elif walkable(Vector2(p.x,next.y)):
			p.y = next.y
	return p

func clear(a: Vector2, b: Vector2) -> bool:
	return _fraction(a,b,0) >= 1.0

# Street cover conceals Granny from patrols, not patrols from the player.
func patrol_visible(a: Vector2, b: Vector2) -> bool:
	return _fraction(a,b,0,_building_buckets) >= 1.0

func passable(a: Vector2, b: Vector2) -> bool:
	return _fraction(a,b,RADIUS) >= 1.0

func ray(a: Vector2, b: Vector2) -> Vector2:
	var t := _fraction(a,b,0)
	return b if t >= 1.0 else a.lerp(b,t)

# Slab intersection, clipped to the segment. Restrict hot cone queries to the
# handful of spatial buckets intersecting their bounding boxes.
func _fraction(a: Vector2, b: Vector2, padding: float, buckets: Dictionary = _buckets) -> float:
	var lo := Vector2i((a.min(b)/BUCKET).floor())
	var hi := Vector2i((a.max(b)/BUCKET).floor())
	var delta := b-a
	var inv := Vector2(1.0/delta.x if delta.x else 0.0, 1.0/delta.y if delta.y else 0.0)
	var nearest := 1.0
	for x in range(lo.x,hi.x+1):
		for y in range(lo.y,hi.y+1):
			for rect: Rect2 in buckets.get(Vector2i(x,y), []):
				var u := rect.position - a - Vector2.ONE * padding
				var v := rect.end - a + Vector2.ONE * padding
				if not delta.x and (u.x > 0 or v.x < 0):
					continue
				if not delta.y and (u.y > 0 or v.y < 0):
					continue
				u *= inv
				v *= inv
				var near := u.min(v)
				var far := u.max(v)
				var enter := maxf(0,maxf(near.x,near.y))
				if enter <= minf(far.x if delta.x else 1.0, far.y if delta.y else 1.0):
					nearest = minf(nearest, enter)
	return nearest

func _cell(p: Vector2) -> Vector2i:
	var cell := Vector2i((p/CELL).round())
	if _grid.is_in_boundsv(cell) and not _grid.is_point_solid(cell) and passable(p,Vector2(cell)*CELL):
		return cell
	for neighbor in NEIGHBORS:
		var candidate: Vector2i = cell + neighbor
		if _grid.is_in_boundsv(candidate) and not _grid.is_point_solid(candidate):
			if passable(p,Vector2(candidate)*CELL):
				return candidate
	return _grid.region.end

func path(a: Vector2, b: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	if not walkable(a) or not walkable(b):
		return points
	if passable(a,b):
		points.append(b)
		return points
	var first := _cell(a)
	var last := _cell(b)
	if not _grid.is_in_boundsv(first) or not _grid.is_in_boundsv(last):
		return points
	var route := _grid.get_point_path(first,last)
	if route.is_empty():
		return points
	# Keep bends, not every half-metre sample. Preserve clearance at corners.
	if route[0] != a:
		points.append(route[0])
	for i in range(1,route.size()):
		if i+1 == route.size() or route[i]-route[i-1] != route[i+1]-route[i]:
			points.append(route[i])
	if points.is_empty() or points[-1] != b:
		points.append(b)
	return points

func build(parent: Node3D, art):
	_view = preload("res://survival/scenery.gd").new()
	_view.populate(self, parent, art)

func sync(s: Dictionary, camera: Vector3, dt := 0.0):
	apply(s.doors)
	_view.sync(self, s, camera, dt)

func wet_paving(time: float, intensity: float):
	if _view:
		_view.wet_paving(time,intensity)
