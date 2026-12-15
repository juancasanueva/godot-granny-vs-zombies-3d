extends RefCounted

const Cast = preload("res://cast.gd")
const BAG_LIFT = 0.52
const STOMP_TIME = 1.12
const STOMP_RADIUS = 3.35

func setup(game, e):
	e.cooldown = 0.0
	if e.kind == Cast.SHOPAHOLIC:
		e.merge({windup=0.0,dash=0.0,heading=Vector3.ZERO})
	elif e.kind == Cast.MASCOT:
		# Keep both circles on the actor for cleanup, independent of the jumping body.
		var radius = STOMP_RADIUS/e.node.scale.x
		var mark = game.art.hoop(e.node,Vector3.UP*0.08,radius,0.038,"+ff247c")
		mark.hide()
		var timer = game.art.hoop(mark,Vector3.UP*0.018,radius,0.029,"+ffcf44")
		e.merge({windup=0.0,mark=mark,timer=timer})

func step(game, e, delta: Vector3, dt: float) -> bool:
	match e.kind:
		Cast.SECURITY_GUARD:
			# Use the same ally eligibility, cooldown and feedback as the Lifeguard.
			game.beach_crew.whistle(game,e,delta,dt)
		Cast.SHOPAHOLIC:
			return rush(game,e,delta,dt)
		Cast.MASCOT:
			return stomp(game,e,delta,dt)
	return false

func rush(game, e, delta, dt):
	e.cooldown = maxf(0,e.cooldown-dt)
	if e.dash <= 0:
		if e.cooldown > 0 or e.hit > 0 or delta.length() < 3 or delta.length() > 7:
			return false
		if not game.open_lane(e.node.position,game.hero.position):
			return false
		e.heading = delta.normalized()
		e.node.rotation.y = atan2(delta.x,delta.z)
		e.windup = BAG_LIFT
		e.dash = delta.length()+1.3
		game.sound("bell")
	if e.windup > 0:
		e.windup = maxf(0,e.windup-dt)
		var lift = smoothstep(0,0.75,1-e.windup/BAG_LIFT)
		game.art.pose(e.node,e.phase,0,0,0)
		var chest = e.node.get_node("Body/Chest")
		chest.position.y -= 0.12*lift
		for side in ["L","R"]:
			var arm = chest.get_node("Sleeve"+side)
			arm.rotation.x -= 1.12*lift
			arm.get_node("Hand"+side+"/Bag"+side).rotation.x += 0.87*lift
		if e.windup == 0:
			game.sound("whoosh")
		return true
	var distance = minf(e.dash,dt*(4.0 if e.chill > 0 else 10.0))
	var target = e.node.position + e.heading*distance
	if game.open_lane(e.node.position,target):
		e.node.position = target
		e.node.position.y = game.ground(target)
		e.dash -= distance
		e.phase += distance*2.7
		game.art.pose(e.node,e.phase,1,0,0.8)
		if (delta-e.heading*distance).length() < game.CONTACT_RANGE[e.kind]:
			if game.shield <= 0 and game.open_lane(target,game.hero.position):
				game.strike_granny(e.kind,e.heading)
			e.dash = 0.0
	else:
		e.dash = 0.0
	if e.dash <= 0:
		e.cooldown = 3.2
		e.repath = 0.0
	return true

func stomp(game, e, delta, dt):
	e.cooldown = maxf(0,e.cooldown-dt)
	if e.cooldown > 0:
		return false
	if not e.mark.visible:
		if delta.length() > STOMP_RADIUS or not game.open_lane(e.node.position,game.hero.position):
			return false
		e.node.rotation.y = atan2(delta.x,delta.z)
		e.mark.show()
		game.sound("bell")
	e.windup += dt
	var progress = minf(1.0,e.windup/STOMP_TIME)
	e.timer.scale = Vector3.ONE*maxf(0.01,1-progress)
	game.art.pose(e.node,e.phase,0,0,0)
	game.art.unearth(e.node,progress)
	var air = smoothstep(0.17,0.66,progress) - smoothstep(0.8,1,progress)
	e.node.get_node("Body").position.y += air*0.64
	if progress == 1:
		if game.shield <= 0 and delta.length() <= STOMP_RADIUS and game.open_lane(e.node.position,game.hero.position):
			game.strike_granny(e.kind,delta.normalized())
		for i in 12:
			var edge = Vector3.RIGHT.rotated(Vector3.UP,TAU*i/12)*STOMP_RADIUS
			game.spray(e.node.position+edge,"+ff247c" if i%2 else "+ffcf44",3)
		game.sound("rumble")
		e.mark.hide()
		e.windup = 0.0
		e.cooldown = 3.6
	return true
