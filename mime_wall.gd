extends RefCounted

const TELL = 0.55
const DURATION = 3.2
const HALF_WIDTH = 1.65
const CLEARANCE = 0.32

var active := false
var center := Vector3.ZERO
var normal := Vector3.ZERO
var marker: Node3D
var outline: Node3D
var elapsed := 0.0
var flash := 0.0
var cooldown := 0.0

func step(game, e, dt: float) -> bool:
	if not marker:
		cooldown = maxf(0,cooldown-dt)
		if cooldown > 0 or e.hit > 0:
			return false
		var line: Vector3 = game.hero.position-e.node.position
		line.y = 0
		if line.length() < 2.4 or line.length() > 6.8 or not game.open_lane(e.node.position,game.hero.position):
			return false
		normal = line.normalized()
		center = game.hero.position-normal*minf(1.8,line.length()*0.5)
		center.y = game.ground(center)
		_draw_wall(game,e.node)
		elapsed = 0

	elapsed += dt
	if elapsed < TELL:
		e.node.rotation.y = atan2(normal.x,normal.z)
		outline.scale.y = maxf(0.01,elapsed/TELL)
		game.art.pose(e.node,e.phase,0,0,elapsed/TELL)
		return true
	if elapsed >= TELL+DURATION:
		clear()
		cooldown = 3.0
		return false
	if not active:
		active = true
		outline.scale.y = 1
		flash = 0.3
		game.sound("whoosh")
	else:
		flash -= dt
	outline.visible = flash > 0
	return false

func constrain(from: Vector3, to: Vector3) -> Vector3:
	if not active:
		return to
	var start = (from-center).dot(normal)
	var side = signf(start)
	var finish = (to-center).dot(normal)*side
	# Don't push Granny out if she was already inside when the wall appeared.
	var limit = minf(CLEARANCE,absf(start))
	if finish >= limit:
		return to
	# Test at the wall plane for a crossing, or at the clearance edge for an approach.
	var depth = 0.0 if finish <= 0 else limit
	var contact = from.lerp(to,(absf(start)-depth)/(absf(start)-finish))
	if absf((contact-center).dot(Vector3.UP.cross(normal))) > HALF_WIDTH:
		return to
	flash = 0.24
	outline.show()
	return to+normal*side*(limit-finish)

func clear():
	active = false
	if marker:
		marker.hide()
		marker.queue_free()
		marker = null
		outline = null

func _draw_wall(game, actor):
	var art = game.art
	marker = art.group(actor)
	marker.top_level = true
	marker.global_transform = Transform3D(Basis(Vector3.UP,atan2(normal.x,normal.z)),center)
	outline = art.group(marker)
	for x in [-HALF_WIDTH,HALF_WIDTH]:
		var foot = Vector3(x,0,0)
		foot.y = game.ground(marker.to_global(foot))-center.y+0.07
		art.hoop(marker,foot,0.12,0.022,"+90ecff")
		art.box(outline,Vector3(x,0.96,0),Vector3(0.027,1.8,0.027),"+87dcff")
		for y in [0.06,1.86]:
			var star = Vector3(x,y,0)
			art.ball(outline,star,Vector3(0.1,0.32,0.08),"+fff4dc")
			art.ball(outline,star,Vector3(0.3,0.09,0.08),"+fff4dc")
	for y in [0.06,1.86]:
		art.box(outline,Vector3(0,y,0),Vector3(2*HALF_WIDTH,0.027,0.027),"+87dcff")
