extends RefCounted

# Time stamps, plans and evidence live in the run; no live nodes or shared RNG state.
const TYPES = {
	"Walker":       {reach=9.5, angle=48, ear=1.0, speed=2.85, alert=15},
	"Runner":       {reach=9.5, angle=48, ear=1.0, speed=5.1, alert=10},
	"Blind Zombie": {reach=0.0, angle=0, ear=2.0, speed=3.55, alert=15},
	"Watcher":      {reach=14.0, angle=62, ear=0.55, speed=2.65, alert=20},
	"Screamer":     {reach=9.5, angle=48, ear=1.0, speed=2.85, alert=40},
	"Sleeper":      {reach=6.0, angle=38, ear=2.0, speed=3.8, alert=10},
}
const ROSTER = ["Walker","Runner","Walker","Blind Zombie","Walker","Watcher","Walker","Screamer","Sleeper"]
const CONTACT = 0.88
const SEARCH_SECONDS = 12.0
const RUSH_SPEED = 1.45
var visuals
var hit_direction := Vector2.ZERO
var striker := -1

func setup(s, town):
	if not s.enemies.is_empty():
		return
	s.hit_at = -10.0
	s.scream = -10.0
	var rng := RandomNumberGenerator.new()
	rng.seed = s.run_seed
	var positions: Array = town.spawns.duplicate()
	# Keep the introductory Walker and hospital sentries. Thin the middle streets.
	var count := 22 if s.hard else 14
	while positions.size() > count:
		positions.remove_at(rng.randi_range(1,positions.size()-3))
	for i in positions.size():
		var p: Vector2 = positions[i]
		var face := Vector2.RIGHT.rotated(rng.randf_range(-PI,PI)) if i else p.direction_to(s.pos)
		var kind = ROSTER[i % ROSTER.size()]
		s.enemies.append({p=p, home=p, face=face, kind=kind, state="patrol", awareness=0.0,
			awake=kind != "Sleeper", wake=-10.0, heard=-10.0, seen=-10.0, sight=false,
			confirmed=false, counted=false, passed=false, hide="", goal=p, route=PackedVector2Array(),
			turn=rng.randf_range(2,5), expires=0.0, retry=0.0, bash=0.0, door="",
			phase=rng.randf_range(0,TAU), moving=false})

func active(s) -> bool:
	for e in s.enemies:
		if e.confirmed or e.state == "chasing":
			return true
	return false

func reach(s, e) -> float:
	var radius: float = TYPES[e.kind].reach if e.awake else 3.0
	return radius * (0.65 if s.dark and not s.lit else 1.0)

func step(s, town, dt):
	hit_direction = Vector2.ZERO
	if dt <= 0:
		return
	if s.has("roadblocks"):
		town.slide_roadblocks(s,dt)
	var alerts := []
	for e in s.enemies:
		if e.state == "patrol" and not e.passed and e.p.distance_to(s.pos) > 24 and s.sounds.is_empty():
			continue
		_update(s,town,e,dt,alerts)
	s.sounds.clear()
	# Fan out once after all witnesses have made their own visual decisions.
	for sound in alerts:
		for e in s.enemies:
			if not e.confirmed and not e.sight:
				_listen(s,town,e,sound)

func _rushing(town,e) -> bool:
	# Only an alarm starts pursuit on the hearing tick. A bottle can land here too.
	return e.state=="investigating" and e.turn==e.heard and town.cars.has(e.goal)

func _listen(s, town, e, sound):
	var alarm: bool = sound.kind=="alarm"
	if not alarm and _rushing(town,e):
		return
	var hearing: float = TYPES[e.kind].ear
	var radius: float = sound.radius * (minf(hearing,1.0) if sound.kind == "growl" else hearing)
	var distance: float = e.p.distance_to(sound.p)
	if distance > radius:
		return
	if distance > radius*0.42:
		var source: Vector2 = sound.p
		if alarm and town.cars.has(source):
			# Test walls to the nearest side, not through the vehicle itself.
			var body: Rect2 = town.cars[source].grow(.01)
			source = e.p.max(body.position).min(body.end)
		if not town.clear(e.p,source):
			return
	_wake(s,e)
	if alarm:
		e.turn = s.time
	elif e.state not in ["suspicious","investigating"]:
		e.turn = s.time + 0.33
	e.state = "suspicious" if s.time < e.turn else "investigating"
	e.heard = s.time
	e.expires = s.time + SEARCH_SECONDS
	if alarm:
		e.expires += distance / (TYPES[e.kind].speed * RUSH_SPEED)
	_target(e,sound.p)

func _wake(s, e):
	if not e.awake:
		e.awake = true
		e.wake = s.time + 0.85

func _target(e, point):
	if e.goal != point:
		e.route.clear()
		e.retry = 0.0
		e.goal = point

func _confirm(s, e, alerts):
	if not e.confirmed:
		e.confirmed = true
		s.detected += 1
		s.growl = s.time
		if e.kind == "Screamer":
			s.scream = s.time
		alerts.append({p=e.p, radius=TYPES[e.kind].alert, kind="growl"})
	e.awareness = 1.0
	e.expires = s.time + SEARCH_SECONDS
	_target(e,s.pos)
	e.state = "chasing" if s.hidden == "" else "searching"
	e.hide = s.hidden

func _update(s, town, e, dt, alerts):
	var offset: Vector2 = s.pos - e.p
	var distance := offset.length()
	var radius := reach(s,e)
	var clear_line: bool = s.refuge == "" and distance <= maxf(radius,CONTACT) and town.clear(e.p,s.pos)
	var contact: bool = clear_line and distance <= CONTACT
	if clear_line and distance < 5 and not e.counted:
		e.passed = true
	var in_view: bool = clear_line and radius > 0 and e.face.dot(offset.normalized()) >= cos(deg_to_rad(TYPES[e.kind].angle))
	# Only a witness can mark a hideout, and must physically reach it to flush Granny out.
	# Hiding extinguishes the flashlight. Don't erase the sighting on that tick.
	var witnessed: bool = e.sight and s.hidden != "" and town.clear(e.p,s.pos)
	var inspecting: bool = e.hide != "" and e.hide == s.hidden and e.goal.distance_to(s.pos) < CONTACT
	if contact and (witnessed or inspecting):
		s.hidden = ""
	e.sight = in_view and s.hidden == ""
	var spotted: bool = e.sight or witnessed or (contact and s.hidden == "")
	if e.hide == "" and (not spotted or not e.confirmed):
		for sound in s.sounds:
			if not spotted or sound.kind=="alarm":
				_listen(s,town,e,sound)
	if spotted:
		_wake(s,e)
		e.seen = s.time
		var rate := 0.30 if s.crouch else (1.3 if s.running else 0.74)
		rate *= (1.38 if s.lit else 1.0) * (1.25 if s.hard else 1.0)
		e.awareness += dt * rate * (1.72 - distance / maxf(radius,1))
		if e.confirmed or witnessed or contact or e.awareness >= 1:
			_confirm(s,e,alerts)
			if contact and s.hidden == "" and s.health>0 and s.time >= s.hit_at + 1.6:
				s.health = maxf(0,s.health - 21)
				s.hit_at = s.time
				striker = s.enemies.find(e)
				hit_direction = e.face if offset.is_zero_approx() else offset.normalized()
		elif not _rushing(town,e):
			e.state = "suspicious"
			e.expires = s.time
			e.face = offset.normalized()
			e.turn = s.time + 0.45
			e.moving = false
			return
	else:
		if e.state == "chasing":
			e.state = "searching"
		if s.time > e.seen + 0.45:
			e.awareness = maxf(0,e.awareness - dt * 0.6)
		if e.state == "suspicious" and s.time >= e.turn and e.heard > e.seen:
			e.state = "investigating"
		if e.state != "patrol" and s.time >= e.expires and e.awareness == 0:
			if e.confirmed:
				_avoid(s,e)
			e.confirmed = false
			e.hide = ""
			e.door = ""
			e.bash = 0.0
			e.state = "patrol"
			e.turn = s.time + 1.0
			_target(e,e.p)
		if e.passed and e.state == "patrol" and distance > 10:
			_avoid(s,e)
	e.moving = false
	if not e.awake or e.wake > s.time:
		return
	_move(s,town,e,dt)
	var pace := RUSH_SPEED if _rushing(town,e) else 1.0
	e.phase += dt * (7.5*pace if e.moving else 2.3)

func _avoid(s,e):
	e.passed = false
	if not e.counted:
		e.counted = true
		s.avoided += 1

func _move(s,town,e,dt):
	if e.state == "suspicious":
		if e.goal != e.p and e.heard > e.seen:
			e.face = e.p.direction_to(e.goal)
		return
	if e.p.distance_to(e.goal) < 0.32:
		if e.state == "chasing":
			return
		if e.state == "patrol":
			if s.time < e.turn:
				return
			e.turn = s.time + 5.0
			e.face = e.face.rotated(2.2)
			_target(e,town.move(e.home,e.face*3.2))
		else:
			if _rushing(town,e):
				e.expires = s.time + SEARCH_SECONDS
			e.state = "searching"
			e.hide = ""
			e.face = e.face.rotated(dt * 1.5)
			if s.time < e.turn:
				return
			e.turn = s.time + 2.6
			_target(e,town.move(e.goal,e.face.rotated(1.15)*2.1))
	var speed: float = TYPES[e.kind].speed
	if _rushing(town,e):
		speed *= RUSH_SPEED
	elif e.state != "chasing":
		speed *= 0.42 if e.state == "patrol" else 0.73
	var next: Vector2 = e.goal
	if town.passable(e.p,e.goal):
		e.route.clear()
	else:
		if (e.confirmed or e.state=="investigating") and _roadblock(s,town,e,dt,speed):
			return
		if e.confirmed and _door(s,town,e,dt):
			return
		if e.route.is_empty() and s.time >= e.retry:
			e.route = town.path(e.p,e.goal)
			e.retry = s.time + 0.75
			if e.route.is_empty() and e.state == "patrol":
				_target(e,e.p)
		if e.route.is_empty():
			e.face = e.face.rotated(dt)
			return
		next = e.route[0]
		if e.p.distance_to(next) < 0.15:
			e.route.remove_at(0)
	if next == e.p:
		return
	e.face = e.p.direction_to(next)
	var moved: Vector2 = town.move(e.p, e.face * minf(speed*dt,e.p.distance_to(next)))
	e.moving = moved != e.p
	e.p = moved

func _roadblock(s,town,e,dt,speed) -> bool:
	# A* otherwise immediately chooses a detour. Only approach a nearby
	# gate if it is the first thing between the zombie and its actual goal.
	var hit: Vector2 = town.ray(e.p,e.goal)
	var distance = e.p.distance_to(hit)
	if distance>4.0 or hit==e.goal:
		return false
	for home in town.roadblocks:
		var gate = town.roadblocks[home]
		if not gate.rect.grow(.01).has_point(hit):
			continue
		if s.get("roadblocks",{}).has(home):
			return false
		e.face = e.p.direction_to(hit)
		if distance<=1.04:
			if not town.shove(s,home,hit,dt):
				return false
			# Wait for the gap instead of immediately planning around the moving end.
			e.route.clear()
			e.retry = s.time+town.SHOVE/town.SHOVE_SPEED
			return true
		var next = town.move(e.p,e.face*minf(speed*dt,distance-.85))
		if next==e.p:
			return false
		e.p = next
		e.moving = true
		return true
	return false

func _door(s,town,e,dt) -> bool:
	var hit: Vector2 = town.ray(e.p,e.goal)
	if e.door != "" and not town.sites[e.door].rect.grow(0.08).has_point(hit):
		e.door = ""
		e.bash = 0.0
	if e.door == "":
		for id in town.sites:
			var site = town.sites[id]
			if site.kind == "door" and s.doors.get(id,0) != 1 and site.rect.grow(0.08).has_point(hit):
				e.door = id
				break
	if e.door == "" or s.doors.get(e.door,0) == 1:
		return false
	var center: Vector2 = town.sites[e.door].center
	e.face = e.p.direction_to(center)
	if e.p.distance_to(center) > 1.45:
		e.p = town.move(e.p,e.face*TYPES[e.kind].speed*dt)
		e.moving = true
	else:
		e.bash += dt
		if e.bash >= [1.6,0.0,3.0,4.0][s.doors.get(e.door,0)]:
			s.doors[e.door] = 1
			e.door = ""
			e.bash = 0.0
			town.apply(s.doors)
	return true

func build(parent,art,s):
	striker = -1
	visuals = preload("res://survival/threats.gd").new()
	visuals.build(parent,art,s)

func sync(s,town,dt):
	visuals.sync(self,s,town,dt)
