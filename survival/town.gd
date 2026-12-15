extends "res://survival/layout.gd"

const RADIUS := 0.34
const BUCKET := 6.0
const CELL := 0.5
const NEIGHBORS := [
	Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT,
	Vector2i(-1,-1), Vector2i(-1,1), Vector2i(1,-1), Vector2i(1,1),
]
var _grid := AStarGrid2D.new()
var _buckets := {}
var _doors := {}
var _view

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
	_grid.fill_solid_region(_grid.region, false)
	for rect in solids:
		_index(rect)
	for id in initial_doors:
		if doors.get(id,0) != 1:
			_index(sites[id].rect)

func _index(rect: Rect2):
	var padded := rect.grow(RADIUS)
	var first := Vector2i((padded.position / CELL).ceil())
	var last := Vector2i((padded.end / CELL).floor())
	_grid.fill_solid_region(Rect2i(first, last-first+Vector2i.ONE), true)
	for x in range(floori(padded.position.x/BUCKET), floori(padded.end.x/BUCKET)+1):
		for z in range(floori(padded.position.y/BUCKET), floori(padded.end.y/BUCKET)+1):
			var key := Vector2i(x,z)
			if not _buckets.has(key):
				_buckets[key] = []
			_buckets[key].append(rect)

func walkable(p: Vector2) -> bool:
	if not bounds.has_point(p):
		return false
	for rect: Rect2 in _buckets.get(Vector2i((p/BUCKET).floor()), []):
		if rect.grow(RADIUS).has_point(p):
			return false
	return true

func move(p: Vector2, delta: Vector2) -> Vector2:
	# Substeps are shorter than the thinnest padded obstacle, including on a hitch.
	var steps := maxi(1, ceili(delta.length()/0.22))
	var step := delta / steps
	for i in steps:
		var next := p + step
		if walkable(next):
			p = next
		elif walkable(Vector2(next.x,p.y)):
			p.x = next.x
		elif walkable(Vector2(p.x,next.y)):
			p.y = next.y
	return p

func clear(a: Vector2, b: Vector2) -> bool:
	return _fraction(a,b,0) >= 1.0

func passable(a: Vector2, b: Vector2) -> bool:
	return _fraction(a,b,RADIUS) >= 1.0

func ray(a: Vector2, b: Vector2) -> Vector2:
	var t := _fraction(a,b,0)
	return b if t >= 1.0 else a.lerp(b,t)

# Slab intersection, clipped to the segment. Restrict hot cone queries to the
# handful of spatial buckets intersecting their bounding boxes.
func _fraction(a: Vector2, b: Vector2, padding: float) -> float:
	var lo := Vector2i((a.min(b)/BUCKET).floor())
	var hi := Vector2i((a.max(b)/BUCKET).floor())
	var delta := b-a
	var inv := Vector2(1.0/delta.x if delta.x else 0.0, 1.0/delta.y if delta.y else 0.0)
	var nearest := 1.0
	for x in range(lo.x,hi.x+1):
		for y in range(lo.y,hi.y+1):
			for rect: Rect2 in _buckets.get(Vector2i(x,y), []):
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

func sync(s: Dictionary, camera: Vector3):
	apply(s.doors)
	_view.sync(self, s, camera)

func wet_paving(time: float, intensity: float):
	if _view:
		_view.wet_paving(time,intensity)
