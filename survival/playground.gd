extends RefCounted

const BALLS = {
	"Park": Vector2(3.55,-29.22),
	"School": Vector2(-23.1,-19.85),
	"Granny's house": Vector2(3.25,-6.32),
	"Shopping mall": Vector2(20.1,-46.8),
}
const SWINGS = Vector2(5.65,-33.5)
const BENCH = Vector2(-4.65,-33.55)
# X, heading, Z. Keep the middle of each storefront clear for its doors.
const CARTS = [
	Vector3(-2.8,1.35,-17.5), Vector3(2.65,-1.23,-17.45), # Park Market
	Vector3(-2.4,.78,-44.7), Vector3(2.85,1.43,-44.8), # Pharmacy
	Vector3(22.14,1.5,-44.87), Vector3(24.05,1.32,-45.42), Vector3(28.6,-.46,-45.25), # Mall
	Vector3(23.1,-1.35,8.35), Vector3(28.46,1.14,7.99), # Gas station
	Vector3(-6.86,.52,-15.24), Vector3(10.95,-.31,-22.25),
	Vector3(6.9,-1.02,-40.9), Vector3(19.45,.68,-40.2),
]
var play = preload("res://props.gd").new()
var footballs := []
var drops := []
var previous: Vector2

static func layout(town):
	town._prop("SwingFrame",SWINGS,Vector2(4.14,2.28))
	town._prop("Bench",BENCH,Vector2(2.15,.85))

func build(view,town):
	for pose in CARTS:
		play._cart(view,Vector2(pose.x,pose.z),pose.y)
	play.reset()
	for id in BALLS:
		var at = BALLS[id]
		view.street = view._districts[id]
		var ball = view._place("Football",at.x,at.y,.32)
		var shadow = view.shade(view.street,view._at(at,.014),.78,.65)
		footballs.append({mesh=ball,shadow=shadow,p=at,velocity=Vector2.ZERO,lift=0.0,h=0.0})

func swings(view,base,prop):
	var frame = view._place("SwingFrame",SWINGS.x,SWINGS.y)
	view._cut(frame,prop.rect,3.14,true)
	view.shade(base,Vector3.UP*.016,2.65,1.56)
	for side in [-1,1]:
		var seat = view._place("SwingSeat",SWINGS.x+side*.85,SWINGS.y,2.95)
		play.seats.append(seat)
		view.shade(base,Vector3(side*.85,.024,0),.9,.51)
		view._cut(seat,prop.rect,2.95,true)

func bench(view,base):
	for side in [-1,1]:
		view.box(base,Vector3(side*.78,.24,0),Vector3(.12,.48,.7),"292734")
	for i in 3:
		view.box(base,Vector3(0,.52,.22*(i-1)),Vector3(2.1,.12,.19),"bc6c40")
		view.box(base,Vector3(0,.66+.19*i,-.32),Vector3(2.1,.16,.085),"935031")
	view.shade(base,Vector3.UP*.01,2.3,1.22)

func basin(view,base):
	# The Willow Park fountain, with a second lip and animated droplets.
	var basin = view.group(base)
	basin.name = "Basin"
	view.tube(basin,Vector3.UP*.24,1.52,1.58,.48,"808594")
	view.tube(basin,Vector3.UP*.49,1.39,1.39,.04,"+268da1")
	view.hoop(basin,Vector3.UP*.5,1.49,.105,"c4c0ac")
	view.hoop(basin,Vector3.UP*.16,1.54,.065,"535775")
	view.tube(basin,Vector3.UP*.9,.37,.19,.88,"a6abb4")
	view.tube(basin,Vector3.UP*1.32,.26,.8,.31,"c4c0ac")
	view.tube(basin,Vector3.UP*1.49,.73,.73,.05,"+5adafa")
	view.hoop(basin,Vector3.UP*1.48,.76,.06,"e2c89b")
	var jets = view.group(basin)
	jets.name = "Jets"
	for i in 8:
		var dir = Vector3.RIGHT.rotated(Vector3.UP,i*PI/4)
		view.ball(jets,dir*.80+Vector3.UP,Vector3(.072,1.01,.072),"+57c9dc")
		view.hoop(jets,dir*.80+Vector3.UP*.52,.14,.018,"+a9f6fc")
		drops.append(view.ball(jets,dir*.8,Vector3(.11,.18,.11),"+9df7ff"))
	view.light(basin,Vector3.UP*1.93,"59dbff",2.4,5.6)

func sync(town,s,dt):
	play._animate(s.time)
	for i in drops.size():
		drops[i].position.y = 1.48-.94*pow(fmod(s.time*1.35+i*.37,1.0),2)
	var move = s.pos-previous
	previous = s.pos
	if dt>0:
		_carts(town,s.pos,move,minf(dt,.1))
		_cones(town,s.pos,move,minf(dt,.1))
	for ball in footballs:
		var offset = ball.p-s.pos
		if dt>0 and move.length_squared()<1 and move.dot(offset)>0 and offset.length_squared()<.69:
			if ball.velocity.length()<2:
				ball.velocity = offset.normalized()*6.7
				ball.lift = 2.8
		if not ball.velocity.is_zero_approx() or ball.lift!=0 or ball.h>0:
			_roll(town,ball,minf(dt,.1))

func _cones(town,pos,move,dt):
	for cone in play.cones:
		var at = Vector2(cone.root.position.x,cone.root.position.z)
		var gap = at-pos
		if move.length_squared()<1 and move.dot(gap)>0 and gap.length_squared()<.69 and cone.speed.length_squared()<22:
			play._kick(cone,Vector3(gap.x,0,gap.y).normalized(),5.15)
		if cone.speed.is_zero_approx() and (cone.tilt==0 or cone.tilt>=1.88):
			continue
		var delta = Vector2(cone.speed.x,cone.speed.z)*dt
		var next = town.move(at,delta)
		var normal = next-(at+delta)
		if normal.length_squared()>.000001:
			cone.speed = cone.speed.bounce(Vector3(normal.x,0,normal.y).normalized())*.49
		cone.speed = cone.speed.move_toward(Vector3.ZERO,dt*8.5)
		cone.root.position = Vector3(next.x,town.height(next)+town._view.elevation(next),next.y)
		cone.tilt = minf(1.88,cone.tilt+dt*6.7)
		cone.model.basis = Basis(cone.axis,cone.tilt)
		cone.model.position.y = .345*sin(cone.tilt)

func _carts(town,pos,move,dt):
	for cart in play.carts:
		var root = cart.root
		var at = Vector2(root.position.x,root.position.z)
		var gap = at-pos
		var axis = Vector2(root.basis.z.x,root.basis.z.z)
		var reach = 1.01+.32*absf(gap.normalized().dot(axis))
		var pushing = move.length_squared()<1 and move.dot(gap)>0 and gap.length()<reach
		if pushing and cart.speed.length_squared()<22:
			play._kick(cart,Vector3(gap.x,0,gap.y).normalized(),5.15)
		if cart.speed.is_zero_approx():
			continue
		var delta = Vector2(cart.speed.x,cart.speed.z)*dt
		# Sweep the basket and handle against Survival's walls and street props.
		# The carts themselves stay out of the patrol navigation grid.
		for end in [-.5,0,.5]:
			var start = at+axis*end
			delta = town.move(start,delta)-start
		var travel = Vector3(delta.x,0,delta.y)
		for other in play.carts:
			if other.root==root:
				continue
			var apart = other.root.position-root.position
			apart.y = 0
			if apart.dot(travel)>0 and (apart-travel).length()<1.55:
				other.speed += cart.speed*.75
				travel = Vector3.ZERO
				break
		if travel.is_zero_approx():
			cart.speed = Vector3.ZERO
			continue
		root.position += travel
		var p = Vector2(root.position.x,root.position.z)
		root.position.y = town.height(p)+town._view.elevation(p)
		play._roll_cart(cart,travel,dt)
		cart.speed = cart.speed.move_toward(Vector3.ZERO,dt*3.75)

func _roll(town,state,dt):
	var ball = state.mesh
	var delta = state.velocity*dt
	var at = town.move(state.p,delta)
	var travel = at-state.p
	if not travel.is_equal_approx(delta) and (travel-delta).length_squared()>.000001:
		state.velocity = state.velocity.bounce((travel-delta).normalized())*.49
	state.velocity = state.velocity.move_toward(Vector2.ZERO,3.25*dt)
	if travel.length_squared()>.000001:
		var axis = Vector3(travel.y,0,-travel.x).normalized()
		ball.basis = (Basis(axis,travel.length()/.32)*ball.basis).orthonormalized()
	state.p = at
	if state.lift!=0 or state.h>0:
		state.lift -= 12.5*dt
		state.h = maxf(0,state.h+state.lift*dt)
		if state.h==0:
			state.lift = -state.lift*.48 if state.lift<-.75 else 0.0
	ball.position = Vector3(at.x,town.height(at)+state.h+.32,at.y)
	state.shadow.position = Vector3(at.x,town.height(at)+.014,at.y)
