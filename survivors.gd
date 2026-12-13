extends RefCounted

const SKINS = ["ffc68a","b86a48","e59e71","8d513c","f5b790","ffc68a"]
const SHIRTS = ["387ca6","a453b9","259b79","dc5948","e8ac36","2cabb6"]
# Screen-space rows keep the crew out of Granny's way as she turns to aim.
# The front center belongs to the escort, even when both contracts are active.
const SLOTS = [
	Vector2(-1.3,-1.3), Vector2(1.3,-1.3), Vector2(0,-2.6),
	Vector2(-1.3,-2.6), Vector2(1.3,-2.6), Vector2(0,-1.3),
]

class Follower extends Node3D:
	var offset: Vector3
	var route := {node=self, repath=0.0, waypoint=Vector2.ZERO}
	var body: Node3D
	var legs: Array[Node3D] = []
	var arms: Array[Node3D] = []
	var stride := 0.0

var members: Array[Node3D] = []

func recruit(game, origin: Vector3, variant: int) -> Node3D:
	var actor := Follower.new()
	game.add_child(actor)
	actor.position = origin
	actor.position.y = game.ground(origin)
	actor.rotation.y = game.STREET_YAW
	actor.offset = game.RIGHT*SLOTS[variant].x + game.NEAR*SLOTS[variant].y
	_build(game.art,actor,variant)
	members.append(actor)
	return actor

func release(actor: Node3D):
	if actor in members:
		members.erase(actor)
		_retire(actor)

func clear():
	for actor in members:
		_retire(actor)
	members.clear()

func _retire(actor):
	if is_instance_valid(actor):
		actor.hide()
		actor.queue_free()

func step(game, dt: float):
	if dt <= 0 or game.mode != "play" or game.health <= 0 or not is_instance_valid(game.hero):
		return
	for i in range(members.size()-1,-1,-1):
		var actor = members[i]
		if not is_instance_valid(actor) or actor.is_queued_for_deletion():
			members.remove_at(i)
			continue
		_advance(game,actor,dt)

func _goal(game, offset: Vector3) -> Vector3:
	var here: Vector3 = game.hero.position
	if game.open_lane(here,here+offset):
		return here+offset
	if game.open_lane(here,here-offset):
		return here-offset
	return here

func _advance(game, actor: Follower, dt: float):
	var goal := _goal(game,actor.offset)
	var delta := goal-actor.position
	delta.y = 0
	var distance := delta.length()
	if distance < 0.02:
		_animate(actor,0.0)
		return
	var direction := delta.normalized()
	if game.open_lane(actor.position,goal):
		actor.route.repath = 0.0
	else:
		direction = game.district.chase(actor.route,goal,dt)
		# Don't overshoot a corner on a long frame.
		distance = Vector2(actor.position.x,actor.position.z).distance_to(actor.route.waypoint)
	var speed := 10.0 if distance > 5.0 else 7.5
	var next: Vector3 = game.district.constrain(actor.position+direction*minf(distance,speed*dt))
	next.y = game.ground(next)
	_animate(actor,actor.position.distance_to(next))
	actor.position = next
	actor.rotation.y = lerp_angle(actor.rotation.y,atan2(direction.x,direction.z),minf(1,dt*16))

func _animate(actor: Follower, traveled: float):
	actor.stride += traveled*2.7
	var swing := sin(actor.stride) if traveled > 0 else 0.0
	actor.body.position.y = absf(swing)*0.05
	for i in 2:
		actor.legs[i].rotation.x = swing*0.68
		actor.arms[i].rotation.x = -swing*0.55
		swing = -swing

func _build(art, actor: Follower, variant: int):
	var skin = SKINS[variant]
	var shirt = SHIRTS[variant]
	art.shade(actor,Vector3.UP*0.025,0.62,0.48)
	var body: Node3D = art.group(actor)
	actor.body = body
	art.ball(body,Vector3.UP*0.78,Vector3(0.82,1,0.64),shirt)
	art.ball(body,Vector3.UP*1.41,Vector3(0.9,0.89,0.88),skin)
	art.ball(body,Vector3.UP*1.71,Vector3(0.97,0.55,0.95),"ffc336")
	art.tube(body,Vector3.UP*1.63,0.55,0.55,0.09,"ffad2e")
	for side in [-1,1]:
		art.ball(body,Vector3(side*0.16,1.4,0.404),Vector3(0.09,0.15,0.08),"211731")
		var arm = art.group(body,Vector3(side*0.41,1.0,0))
		actor.arms.append(arm)
		art.ball(arm,Vector3.DOWN*0.1,Vector3(0.25,0.34,0.26),shirt)
		art.ball(arm,Vector3.DOWN*0.31,Vector3(0.23,0.29,0.26),skin)
		var leg = art.group(body,Vector3(side*0.16,0.46,0))
		actor.legs.append(leg)
		art.ball(leg,Vector3.DOWN*0.18,Vector3(0.27,0.45,0.27),"353053")
		art.ball(leg,Vector3(0,-0.36,0.06),Vector3(0.29,0.2,0.4),"241c34")
