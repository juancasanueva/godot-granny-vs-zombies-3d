extends RefCounted

const THEFT = 25
const ESCAPE_TIME = 10.0
const BLINK_DISTANCE = 3.2
const RAISE_RADIUS = 8.0
const MEMORY = 12.0

# Only keep positions and kinds. The actual death rigs are short-lived effects.
var fallen := []
var pending := []

func clear():
	fallen.clear()
	pending.clear()

func setup(game, e):
	if e.kind == game.THIEF:
		e.merge({stolen=-1,escape=ESCAPE_TIME,glint=0.0})
	elif e.kind in [game.MAGICIAN,game.NECROMANCER]:
		var color = "+ba58ff" if e.kind == game.MAGICIAN else "+42ffae"
		var mark = game.art.hoop(e.node,Vector3.ZERO,0.66,0.04,color)
		mark.top_level = true
		mark.hide()
		e.merge({cooldown=0.0,windup=0.0,mark=mark,destination=Vector3.ZERO})

func steal(game, e):
	e.stolen = mini(THEFT, maxi(0,game.armory.cash))
	game.armory.cash -= e.stolen
	if e.stolen > 0:
		notice(game,"THIEF!  -$%d" % e.stolen)
		game.sound("Cash")

func notice(game, text, color := Color("ff626d")):
	game.loot.receipts.append({text=text,color=color,age=0.0})

func defeated(game, e):
	if e.kind in [game.MAGICIAN,game.NECROMANCER]:
		e.mark.hide()
	if e.kind == game.THIEF and e.stolen > 0:
		# Return the actual debit, without applying the cash pickup multiplier.
		game.armory.cash += e.stolen
		notice(game,"RECOVERED  +$%d" % e.stolen,Color("beff61"))
		game.sound("Cash")
	if e.get("revived",false) or e.kind in game.BOSSES:
		return
	if e.kind in [game.CLOWN,game.GOLDEN,game.THIEF,game.NECROMANCER]:
		return
	fallen.append({pos=e.node.position,kind=e.kind,age=0.0})
	if fallen.size() > 16:
		fallen.pop_front()

func age(dt):
	for record in fallen:
		record.age += dt
	while not fallen.is_empty() and fallen.front().age >= MEMORY:
		fallen.pop_front()

func warn(game, e, target: Vector3, duration):
	target.y = game.ground(target)
	e.destination = target
	e.windup = duration
	e.mark.global_position = target+Vector3.UP*0.1
	e.mark.scale = Vector3.ONE
	e.mark.show()
	game.sound("bell")

func casting(game, e, dt):
	e.windup = maxf(0,e.windup-dt)
	e.phase += dt*6
	game.art.pose(e.node,e.phase,0,0,1.0)
	e.mark.scale = Vector3.ONE*(1.0+0.14*sin(e.windup*15))
	e.mark.visible = e.windup > 0
	return e.mark.visible

func blink(game, e, delta: Vector3, dt):
	e.cooldown = maxf(0,e.cooldown-dt)
	if e.windup > 0:
		if casting(game,e,dt):
			return true
		if game.open_lane(e.node.position,e.destination):
			game.spray(e.node.position+Vector3.UP,"+ba58ff",12)
			e.node.position = e.destination
			e.repath = 0.0
			game.spray(e.destination+Vector3.UP,"+ba58ff",15)
		e.cooldown = 3.3
		return true
	if e.cooldown > 0 or delta.length() < 3.0 or e.hit > 0:
		return false
	var target = e.node.position + delta.normalized()*minf(BLINK_DISTANCE,delta.length()-1.3)
	if not game.open_lane(e.node.position,target):
		e.cooldown = 0.35
		return false
	warn(game,e,target,0.5)
	return true

func reanimate(game, e, dt):
	e.cooldown = maxf(0,e.cooldown-dt)
	if e.windup > 0:
		if not casting(game,e,dt):
			pending.append({pos=e.destination,kind=e.summon})
			e.cooldown = 5.0
		return true
	if e.cooldown > 0 or fallen.is_empty():
		return false
	if game.endless.active and game.horde_size() >= game.endless.LIVE_LIMIT:
		return false
	for i in fallen.size():
		var body = fallen[i]
		if body.age < 1.75 or body.pos.distance_to(e.node.position) > RAISE_RADIUS:
			continue
		# Claim the body now so two casters never target the same defeat.
		fallen.remove_at(i)
		e.summon = body.kind
		warn(game,e,body.pos,0.85)
		game.spray(body.pos+Vector3.UP*0.25,"+42ffae",10)
		return true
	return false

func flush(game):
	for body in pending:
		if game.endless.active and game.horde_size() >= game.endless.LIVE_LIMIT:
			break
		game.add_enemy(game.district.constrain(body.pos),body.kind)
		game.enemies.back().revived = true
		game.spray(body.pos+Vector3.UP*0.5,"+42ffae",16)
	pending.clear()
