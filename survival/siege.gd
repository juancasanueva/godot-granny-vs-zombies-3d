extends RefCounted

signal defeated(mob, direction: Vector2)

const Armory = preload("res://armory.gd")
const GEAR = [4,3,5,6]
const LIMIT = 36
const WAVES = [
	{at=85, count=2, interval=1.65},
	{at=65, count=2, interval=1.30},
	{at=45, count=3, interval=1.25},
	{at=25, count=4, interval=1.10},
	{at=10, count=5, interval=.93},
]
const EDGES = [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]

static func capacity(slot: int) -> int:
	return Armory.PACK[GEAR[slot]]*10

func start(s,town):
	if s.countdown<0 or s.has("siege"):
		return
	s.siege = {crate=town.sites.beacon.p+Vector2.RIGHT*1.9,armed=false,slot=0,
		ammo=[0,0,0,0],kills=0,mobs=[],shots=[],effects=[],fired=-10.0,
		wave=-1,next=0.0,stairs=0,edge=0}

func collect(s) -> bool:
	if not s.has("siege") or s.siege.armed or s.pos.distance_to(s.siege.crate)>1.5:
		return false
	s.siege.armed = true
	for i in GEAR.size():
		s.siege.ammo[i] = capacity(i)
	return true

func ready(s,dt:=0.0) -> bool:
	var z = s.siege
	var interval = Armory.GEAR[GEAR[z.slot]].interval
	return z.armed and z.ammo[z.slot]>0 and s.time+dt>=z.get("ready_at",z.fired+interval)

func step(s,town,dt,fire:bool,auto:=false,muzzle:=Vector3.ZERO) -> Vector2:
	if dt<=0 or not s.has("siege") or s.won or s.health<=0:
		return Vector2.ZERO
	var z = s.siege
	if not z.armed and s.pos.distance_to(z.crate)<=1.15:
		collect(s)
	for i in range(z.effects.size()-1,-1,-1):
		z.effects[i].age += dt
		if z.effects[i].age>=.28:
			z.effects.remove_at(i)
	_spawn(s,town)
	if fire and ready(s) and not s.face.is_zero_approx():
		_fire(s,z,town,auto,muzzle)
	for i in range(z.shots.size()-1,-1,-1):
		if _advance(z,town,z.shots[i],dt):
			z.shots.remove_at(i)
	var hit := Vector2.ZERO
	for m in z.mobs:
		if m.climb<1.0:
			m.climb = minf(1.0,m.climb+dt/(.95 if m.fast else 1.45))
			continue
		m.phase += dt*(10.0 if m.fast else 6.5)
		_chase(s,town,m,dt)
		if s.time>=s.hit_at+1.25 and m.p.distance_to(s.pos)<.86 and town.clear(m.p,s.pos):
			s.hit_at = s.time
			s.health = maxf(0,s.health-12)
			hit = m.face if m.p==s.pos else m.p.direction_to(s.pos)
			if s.health==0:
				break
	return hit

func _spawn(s,town):
	var z = s.siege
	var wave = WAVES.size()-1
	while wave>=0 and s.countdown>WAVES[wave].at+.000001:
		wave -= 1
	# Transition immediately on the countdown boundary, including older saves.
	if wave<0 or (wave==z.wave and s.time<z.next):
		return
	z.wave = wave
	z.next = s.time+WAVES[wave].interval
	for i in WAVES[wave].count:
		if z.mobs.size()>=LIMIT:
			break
		var fast = wave>=2 and (i+z.stairs)%3<wave-1
		var m = {p=Vector2.ZERO,face=Vector2.UP,climb=1.0,fast=fast,
			phase=fmod((z.stairs+z.edge)*2.4,TAU),route=PackedVector2Array(),retry=0.0}
		if wave==0 or i==0:
			var lane = -.65 if z.stairs%2==0 else .65
			m.p = town.STAIRS.end-Vector2(town.STAIRS.size.x*.5+lane,.45)
			z.stairs += 1
		else:
			if not _ledge(town,m,z.edge):
				continue
			z.edge += 1
		z.mobs.append(m)

func _ledge(town,m,index):
	var face = EDGES[index%4]
	var roof = town.ROOF.grow(-.62)
	var along = face.orthogonal()
	var span = absf(along.dot(roof.size))
	var center = roof.get_center()-face*roof.size*.5
	# Rotate around the building, varying the entry point even on repeated laps.
	for attempt in 12:
		var offset = fmod(index*.618+attempt*.31+.17,1.0)-.5
		var p = center+along*(span*offset)
		if face==Vector2.UP and absf(p.x)<town.STAIRS.size.x*.5+.65:
			continue
		if town.walkable(p):
			m.p = p
			m.face = face
			m.climb = 0.0
			return true
	return false

func _chase(s,town,m,dt):
	var target = s.pos
	if town.passable(m.p,target):
		m.route.clear()
		if m.p.distance_to(target)<.63:
			return
	else:
		if s.time>=m.retry:
			m.route = town.path(m.p,target)
			m.retry = s.time+.6
		while not m.route.is_empty() and m.p.distance_to(m.route[0])<.025:
			m.route.remove_at(0)
		if m.route.is_empty():
			return
		target = m.route[0]
	m.face = m.p.direction_to(target)
	var speed = 3.55 if m.fast else 2.0
	m.p = town.move(m.p,(target-m.p).limit_length(speed*dt))

func _fire(s,z,town,auto,muzzle):
	var gear = GEAR[z.slot]
	var item = Armory.GEAR[gear]
	z.fired = s.time
	z.ready_at = s.time+item.interval*(1.3 if auto else 1.0)
	z.ammo[z.slot] -= 1
	for angle in ([0.0,-.22,.22] if item.effect=="Triple" else [0.0]):
		var dir = s.face.rotated(angle)
		var origin = s.pos+dir*.52
		if not town.clear(s.pos,origin):
			origin = s.pos
		var offset = muzzle-Vector3(origin.x,town.RISE+1.07,origin.y) if muzzle!=Vector3.ZERO else Vector3.ZERO
		z.shots.append({p=origin,dir=dir,gear=gear,life=.95,offset=offset,start=s.pos})

func _kill(z,m,direction):
	z.kills += 1
	z.mobs.erase(m)
	defeated.emit(m,direction)

func _advance(z,town,shot,dt) -> bool:
	var item = Armory.GEAR[shot.gear]
	# Sweep from Granny on the first frame, even when the visible shot starts ahead.
	var start = shot.get("start",shot.p)
	shot.erase("start")
	var end = shot.p+shot.dir*(17*dt)
	var stop = town.ray(start,end)
	var target = null
	var distance = start.distance_to(stop)
	# Sweep the whole tick up to cover; only Lime can hit several in one pass.
	for i in range(z.mobs.size()-1,-1,-1):
		var m = z.mobs[i]
		if m.climb<1.0:
			continue
		var delta = m.p-start
		var along = delta.dot(shot.dir)
		var gap = .57*.57-(delta-shot.dir*along).length_squared()
		if gap<0 or along+sqrt(gap)<0 or along-sqrt(gap)>distance or not town.clear(start,m.p):
			continue
		if item.effect=="Pierce":
			_kill(z,m,shot.dir)
		else:
			distance = maxf(0,along-sqrt(gap))
			target = m
	if target==null and stop==end:
		shot.p = end
		shot.life -= dt
		return shot.life<=0
	if target!=null:
		stop = target.p
		_kill(z,target,shot.dir)
	else:
		# Offset to the near side of the solid for splash line-of-sight queries.
		stop -= shot.dir*.01
		z.effects.append({p=stop,age=0.0,gear=shot.gear,kill=false})
	if item.effect=="Splash":
		for i in range(z.mobs.size()-1,-1,-1):
			var m = z.mobs[i]
			if m.climb==1 and stop.distance_to(m.p)<=item.radius and town.clear(stop,m.p):
				_kill(z,m,stop.direction_to(m.p))
	return true
