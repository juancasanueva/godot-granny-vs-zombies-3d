extends RefCounted

# Ability timers use simulation time, including the warning before each attack.
const CALL_RADIUS = 8.0
const HEAL_RADIUS = 4.5
const DIVE = 0.36
const TUNNEL = 0.72
const MINI_HP = 1

func setup(game, e):
	match e.kind:
		game.CLOWN:
			e.merge({small=false, turn=0.0, swerve=1.0})
		game.SCREAMER:
			e.merge({cooldown=0.0, windup=0.0})
		game.BURROWER:
			e.cooldown = 0.85
		game.MEDIC:
			e.cooldown = 1.0

func weave(game, e, heading, distance, dt):
	e.turn -= dt
	if e.turn <= 0:
		e.turn = game.rng.randf_range(0.23,0.55)
		e.swerve = -signf(e.swerve)*game.rng.randf_range(0.52,1.04)
	# Straighten up in tight lanes and for the last lunge.
	var turn = e.swerve*smoothstep(1.0,2.4,distance)
	var zig = heading.rotated(Vector3.UP,turn)
	var at = e.node.position
	if not game.district.constrain(at+zig*0.62).is_equal_approx((at+zig*0.62)*Vector3(1,0,1)):
		return heading
	return zig

func split(game,e):
	if e.small:
		return
	var at = e.node.position
	for tint in ["+ff538e","+ffbf39","+54edff"]:
		game.spray(at+Vector3.UP*1.6,tint,6)
	for side in [-1,1]:
		var spot = game.district.constrain(at+game.RIGHT*side*0.66)
		miniature(game,spot,side)

func miniature(game,spot,side):
	game.add_enemy(spot,game.CLOWN)
	var little = game.enemies.back()
	little.small = true
	little.hp = MINI_HP
	little.node.scale *= 0.62
	little.swerve = side

func call_due(game,boss):
	# Finish a locked charge and its recovery before starting the second act.
	if boss.dash > 0 or boss.recovery > 0:
		return false
	return boss.calls == 0 or (boss.calls == 1 and boss.hp <= game.LIFE[game.RINGMASTER]/2)

func call_clowns(game,boss,delta,dt):
	boss.node.rotation.y = atan2(delta.x,delta.z)
	boss.windup += dt
	game.art.pose(boss.node,boss.phase,0,0,0)
	game.art.unearth(boss.node,minf(1.0,boss.windup/game.WINDUP))
	if boss.windup < game.WINDUP:
		return 0
	boss.calls += 1
	boss.windup = 0.0
	game.mix.growl(boss.kind,delta.length(),true)
	game.sound("bell")
	for tint in ["+ff3979","+ffd344","+38efd6"]:
		game.spray(boss.node.position+Vector3.UP*2.7,tint,10)
	return boss.calls+1

func scream(game,e,delta,dt):
	e.cooldown = maxf(0,e.cooldown-dt)
	if e.cooldown > 0 or (e.windup == 0 and (e.hit > 0 or delta.length() > CALL_RADIUS)):
		return false
	e.windup += dt
	e.node.rotation.y = atan2(delta.x,delta.z)
	game.art.pose(e.node,e.phase,0,0,0)
	var chest = e.node.get_node("Body/Chest")
	var breath = sin(PI*minf(1.0,e.windup/0.75))
	chest.rotation.x -= breath*0.38
	chest.get_node("Head/Jaw").rotation.x += breath*0.88
	if e.windup < 0.75:
		return true
	e.windup = 0.0
	e.cooldown = 6.5
	game.mix.growl(e.kind,delta.length(),true)
	game.effects.call_wave(e.node.position)
	for ally in game.enemies:
		if ally.node == e.node or ally.rising > 0 or ally.kind in game.BOSSES or ally.kind == game.GOLDEN:
			continue
		if e.node.position.distance_squared_to(ally.node.position) <= CALL_RADIUS*CALL_RADIUS:
			ally.rally = 3.0
			ally.repath = 0.0
			game.effects.alert(ally.node.position,game.STREET_YAW)
	# Draw the next scheduled group in early, never create extra wave slots.
	if game.remaining > 1:
		game.delay = minf(game.delay,0.18)
	return true

func tend(game,e,dt):
	e.cooldown = maxf(0,e.cooldown-dt)
	if e.cooldown > 0 or e.hit > 0:
		return
	var healed = false
	for ally in game.enemies:
		if ally.node == e.node or ally.rising > 0 or ally.hp <= 0:
			continue
		var cap = game.LIFE[ally.kind]
		if ally.kind == game.CLOWN and ally.small:
			cap = MINI_HP
		if ally.hp >= cap or e.node.position.distance_squared_to(ally.node.position) > HEAL_RADIUS*HEAL_RADIUS:
			continue
		ally.hp = minf(cap,ally.hp+1.0)
		game.effects.heal(ally.node.position,game.STREET_YAW)
		healed = true
	e.cooldown = 3.6 if healed else 0.25
	if healed:
		game.effects.heal(e.node.position,game.STREET_YAW,true)

func dive(game,e,delta,dt):
	e.cooldown = maxf(0,e.cooldown-dt)
	if e.cooldown > 0 or e.hit > 0 or delta.length() < 3.6:
		return false
	e.cooldown = 5.0
	# All existing targeting, shots and contact checks skip rising enemies.
	e.rising = game.RISE_TIME + DIVE + TUNNEL
	game.effects.breach(e.node.position,e.node.scale.x)
	game.sound("rumble")
	return true

func tunnel(game,e,dt):
	var old = e.rising - game.RISE_TIME
	var left = maxf(old-dt,0)
	var body = e.node.get_node("Body")
	if old > TUNNEL:
		var t = 1.0-clampf((left-TUNNEL)/DIVE,0,1)
		game.art.pose(e.node,e.phase,0,0,t)
		body.position.y = -game.BURIAL_DEPTH*smoothstep(0,1,t)
		body.rotation.z = sin(t*TAU)*0.25
		if left <= TUNNEL:
			var dir = (e.node.position-game.hero.position)*Vector3(1,0,1)
			dir = game.NEAR if dir.is_zero_approx() else dir.normalized()
			var exit = game.summon_spot(dir.rotated(Vector3.UP,1.1),2.65)
			e.node.position = exit
			e.node.position.y = game.ground(exit)
			e.repath = 0.0
			game.effects.dig_warning(e.node.position,TUNNEL)
	e.rising = game.RISE_TIME + left
