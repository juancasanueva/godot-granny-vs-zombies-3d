extends RefCounted

const DOG = 1
const CAT = 2
const DRONE = 3
const MEDIC = 4
const ATTACK_RANGE = {DOG:4.5, DRONE:9.0}
const INTERVAL = [0.0,1.5,0.0,1.8,6.0]
const POWER = [[],[2,3,4],[5,7,9],[1,2,3],[4,6,8]]

var model: Node3D
var _art
var _kind := 0
var _power := 0
var _clock := 0.0
var _cooldown := 0.0
var _action := 0.0
var _route := {}
var _beam: Node3D

static func stats(kind: int, tier: int) -> String:
	if kind == 0:
		return ""
	var amount = POWER[kind][tier-1]
	match kind:
		CAT:
			return "Fetch cash within %d m" % amount
		MEDIC:
			return "+%d HP every %ds" % [amount,INTERVAL[kind]]
	return "%d damage every %.1fs" % [amount,INTERVAL[kind]]

func clear():
	if is_instance_valid(_beam):
		_beam.hide()
		_beam.queue_free()
	_beam = null
	if is_instance_valid(model):
		model.hide()
		model.queue_free()
	model = null
	_route.clear()
	_art = null

func begin(game, kind: int, tier: int, tint: Color, art):
	clear()
	if kind == 0:
		return
	_kind = kind
	_power = POWER[kind][tier-1]
	_art = art
	_clock = 0.0
	_action = 0.0
	_cooldown = INTERVAL[kind] if kind == MEDIC else 0.0
	model = art.build(game,kind,tint)
	model.position = _beside(game)
	model.position.y = game.ground(model.position)
	model.rotation.y = game.hero.rotation.y
	_route = {node=model, repath=0.0, waypoint=Vector2.ZERO}
	if kind == DRONE:
		_beam = game.art.box(game,Vector3.ZERO,Vector3.ONE,"+7cfff6")
		_beam.hide()

func _beside(game) -> Vector3:
	var here = game.hero.position
	for side in [-1,1]:
		var spot = here+game.RIGHT*side*1.22+game.NEAR*0.28
		if game.open_lane(here,spot):
			return spot
	return here

func _move(game, goal: Vector3, stop: float, dt: float) -> bool:
	var delta := goal-model.position
	delta.y = 0
	var distance := delta.length()-stop
	if distance < 0.02:
		return false
	var direction := delta.normalized()
	if not game.open_lane(model.position,goal):
		direction = game.district.chase(_route,goal,dt)
	else:
		_route.repath = 0.0
	var speed = 12.0 if model.position.distance_to(game.hero.position) > 5.0 else 8.5
	var next = game.district.constrain(model.position+direction*minf(distance,speed*dt))
	next.y = game.ground(next)
	model.position = next
	model.rotation.y = lerp_angle(model.rotation.y,atan2(direction.x,direction.z),minf(1,dt*16))
	return true

func step(game, dt: float):
	if not is_instance_valid(model) or game.mode != "play" or game.health <= 0 or dt <= 0:
		return
	_clock += dt
	_cooldown = maxf(0.0,_cooldown-dt)
	_action = maxf(0.0,_action-dt*3.5)
	# Pets chase their targets. The drone needs sight from where it finishes moving.
	var target = _target(game) if _kind in [DOG,CAT] else null
	var moving: bool
	if target:
		moving = _move(game,target.node.position,0.75 if _kind == DOG else 0.2,dt)
	else:
		moving = _move(game,_beside(game),0.0,dt)
	if _beam and _action < 0.55:
		_beam.hide()
	if is_zero_approx(_cooldown):
		if _kind == DRONE:
			target = _target(game)
		if _kind == MEDIC:
			_heal(game)
		elif target:
			_assist(game,target)
	_art.animate(model,_clock,moving,_action)

func _target(game):
	var radius = _power if _kind == CAT else ATTACK_RANGE[_kind]
	var candidates = game.loot.items if _kind == CAT else game.enemies
	var nearest = null
	var best = radius*radius
	for candidate in candidates:
		if _kind == CAT:
			if not game.loot.landed_cash(candidate):
				continue
		elif candidate.rising > 0 or candidate.hp <= 0:
			continue
		var at = candidate.node.position
		var distance = game.hero.position.distance_squared_to(at)
		if distance <= best and game.open_lane(model.position,at):
			nearest = candidate
			best = distance
	return nearest

func _assist(game, target):
	var delta: Vector3 = target.node.position-model.position
	if _kind == CAT:
		if delta.length() < 0.5 and game.loot.fetch_cash(game,target):
			_action = 1.0
		return
	if _kind == DOG and delta.length() > 1.05:
		return
	delta.y = 0
	if not delta.is_zero_approx():
		model.rotation.y = atan2(delta.x,delta.z)
	if _kind == DRONE:
		_trace(target.node.position)
	_action = 1.0
	_cooldown = INTERVAL[_kind]
	# Damage sprays draw from the wave stream. Keep those rolls local to this hit.
	var state = game.rng.state
	game.damage(target,delta.normalized(),_power,1)
	game.rng.state = state

func _trace(at: Vector3):
	var start := model.position+Vector3.UP*1.55
	var end := at+Vector3.UP*0.95
	_beam.position = (start+end)*0.5
	_beam.scale = Vector3(0.055,0.055,start.distance_to(end))
	var vertical := absf((end-start).normalized().y) > 0.99
	_beam.look_at(end,Vector3.RIGHT if vertical else Vector3.UP)
	_beam.show()

func _heal(game):
	_cooldown = INTERVAL[MEDIC]
	if game.health >= game.max_health:
		return
	var healed = mini(game.max_health-game.health,_power)
	game.health += healed
	_action = 1.0
	game.effects.heal(game.hero.position,game.STREET_YAW,true)
	game.sound("Medkit")
	game.loot.receipts.append({text="+%d HP" % healed, color=Color("49ffad"), age=0.0})
