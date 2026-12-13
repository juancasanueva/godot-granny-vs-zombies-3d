extends RefCounted

const CROUCH = 0.48
const BREAKER_TIME = 1.15
const BREAKER_RADIUS = 1.85

func setup(game, e):
	if e.kind == game.SURFER:
		e.merge({windup=0.0,cooldown=0.0,glide=0.0,foam=0.0,heading=Vector3.ZERO})
	elif e.kind == game.LIFEGUARD:
		e.cooldown = 0.0
	elif e.kind == game.CAPTAIN:
		var mark = game.art.hoop(e.node,Vector3.ZERO,BREAKER_RADIUS,0.06,"+20e6ff")
		mark.top_level = true
		mark.hide()
		var crest = game.art.hoop(mark,Vector3.UP*0.02,BREAKER_RADIUS,0.047,"+dcffff")
		e.merge({windup=0.0,cooldown=0.0,mark=mark,crest=crest})

func step(game, e, delta: Vector3, dt: float) -> bool:
	if e.kind == game.SURFER:
		return surf(game,e,delta,dt)
	if e.kind == game.LIFEGUARD:
		whistle(game,e,delta,dt)
	if e.kind == game.CAPTAIN:
		return breaker(game,e,delta,dt)
	return false

func surf(game, e, delta, dt):
	e.cooldown = maxf(0,e.cooldown-dt)
	if e.glide <= 0:
		if e.cooldown > 0 or e.hit > 0 or delta.length() < 3 or delta.length() > 7:
			return false
		if not game.open_lane(e.node.position,game.hero.position):
			return false
		e.heading = delta.normalized()
		e.node.rotation.y = atan2(e.heading.x,e.heading.z)
		e.windup = CROUCH
		e.glide = delta.length()+1.8
	e.phase += dt*8
	if e.windup > 0:
		e.windup = maxf(0,e.windup-dt)
		game.art.surf(e.node,e.phase,1.0-e.windup/CROUCH)
		if e.windup == 0:
			game.sound("whoosh")
		return true
	var distance = minf(e.glide,dt*(3.6 if e.chill > 0 else 8.5))
	var target = e.node.position+e.heading*distance
	if game.open_lane(e.node.position,target):
		e.node.position = target
		e.node.position.y = game.ground(target)
		e.glide -= distance
		game.art.surf(e.node,e.phase,1.0)
		e.foam -= dt
		if e.foam <= 0:
			game.spray(e.node.position-e.heading*0.64,"+93ffff",2)
			e.foam = 0.085
		if (delta-e.heading*distance).length() < game.CONTACT_RANGE[e.kind] and game.shield <= 0:
			game.strike_granny(e.kind,e.heading)
	else:
		e.glide = 0.0
	if e.glide <= 0:
		e.cooldown = 3.2
		e.repath = 0.0
	return true

func whistle(game, e, delta, dt):
	e.cooldown = maxf(0,e.cooldown-dt)
	if e.cooldown > 0 or delta.length() > 8 or e.hit > 0:
		return
	var rallied = false
	for ally in game.enemies:
		if ally.node == e.node or ally.rising > 0 or ally.kind in game.BOSSES or ally.kind == game.GOLDEN:
			continue
		if e.node.position.distance_squared_to(ally.node.position) > 36:
			continue
		rallied = true
		ally.rally = maxf(ally.rally,2.4)
		game.effects.alert(ally.node.position,game.STREET_YAW)
	if rallied:
		game.mix.growl(e.kind,delta.length(),true)
		game.effects.call_wave(e.node.position)
	e.cooldown = 6.0 if rallied else 0.5

func breaker(game, e, delta, dt):
	e.cooldown = maxf(0,e.cooldown-dt)
	if e.cooldown > 0:
		return false
	if not e.mark.visible:
		if delta.length() < 2 or delta.length() > 9 or not game.open_lane(e.node.position,game.hero.position):
			return false
		e.node.rotation.y = atan2(delta.x,delta.z)
		e.mark.global_transform = Transform3D(Basis.IDENTITY,game.hero.position+Vector3.UP*0.14)
		e.mark.show()
		game.sound("bell")
	e.windup += dt
	var progress = minf(1.0,e.windup/BREAKER_TIME)
	e.crest.scale = Vector3.ONE*progress
	game.art.pose(e.node,e.phase,0,0,0)
	game.art.unearth(e.node,progress)
	if progress == 1:
		var center = e.mark.global_position
		var miss = game.hero.position-center
		if Vector2(miss.x,miss.z).length() <= BREAKER_RADIUS and game.shield <= 0:
			game.strike_granny(e.kind,delta.normalized())
		for i in 12:
			var edge = Vector3.RIGHT.rotated(Vector3.UP,TAU*i/12)*BREAKER_RADIUS
			game.spray(center+edge,"+49dfff" if i%2 else "+dfffff",3)
		game.sound("whoosh")
		e.mark.hide()
		e.windup = 0.0
		e.cooldown = 4.0
	return true
