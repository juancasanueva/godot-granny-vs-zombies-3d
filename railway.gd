extends "res://shapes.gd"

const Fade = preload("res://foreground_fade.gd")

# Each line runs east/west. Its x coordinate marks the pedestrian tunnel.
const LINES = [Vector2(8,-9), Vector2(-8,-47)]
const SPEED = 25.0
const SPACING = 8.15
const CARS = 4
const WARNING = 3.0
const DEPTH = 3.0
var train: Node3D
var bridges := []
var walls := []
var surface: ShaderMaterial
var signals := []
var line := 0
var warning := 0.0
var next := 4.0
var pending := false
var limit: float

func build(map,scenery):
	limit = map.extent.x+18.0
	for i in LINES.size():
		_track(map,i)
	train = group(map.street)
	train.name = "NightExpress"
	for i in CARS:
		var car = scenery.train_car(train,i == 0)
		car.position.x = -SPACING*i
		shade(car,Vector3.UP*0.02,6.7,2.1)
	reset()

func reset():
	train.hide()
	line = 0
	warning = 0
	next = 4.0
	pending = false
	for signal_row in signals:
		signal_row.hide()

func depth(p: Vector2) -> float:
	for crossing in LINES:
		var d = (p-crossing).abs()
		if d.x < 2 and d.y < 6:
			return DEPTH*(1-smoothstep(1.65,2.0,d.x))*(1-smoothstep(2.0,6.0,d.y))
	return 0.0

func _track(map,i):
	var crossing = LINES[i]
	var bridge = group(map.street,Vector3(crossing.x,0,crossing.y))
	bridges.append(bridge)
	var row = group(map.street,Vector3(0,0.28,crossing.y))
	signals.append(row)
	# Split deck lets the camera cut away the roof above a submerged player.
	for side in [-1,1]:
		var edge = side*limit
		var inner = crossing.x+side*2
		var span = absf(edge-inner)
		_deck(group(map.street,Vector3((edge+inner)/2,0,crossing.y)),span)
		var x = crossing.x+side*1.88
		map._block(Vector2(x,crossing.y),Vector2(0.35,5.58))
		var wall = group(map.street,Vector3(x,0,crossing.y))
		walls.append(wall)
		box(wall,Vector3(0,-1.45,0),Vector3(0.25,3.21,11.8),"434559")
		for end in [-1,1]:
			box(wall,Vector3(0,0.47,end*3.82),Vector3(0.15,0.1,3.86),"eea639")
			for z in [2,3.8,5.7]:
				tube(wall,Vector3(0,0.24,end*z),0.065,0.065,0.52,"293146")
			box(wall,Vector3(-side*0.15,-0.74,end*2.35),Vector3(0.08,0.12,1.05),"+6df6ea")
		for xmark in range(-60,61,4):
			if absf(xmark-crossing.x) < 3:
				continue
			for turn in [-1,1]:
				var arrow = box(row,Vector3(xmark,0,side*1.65+turn*0.11),Vector3(0.44,0.04,0.11),"+ff4925")
				arrow.rotation.y = turn*(0.62 if i==0 else -0.62)
	_deck(bridge,4.0)
	for end in [-1,1]:
		var portal = group(bridge,Vector3(0,-0.2,end*1.94))
		box(portal,Vector3.ZERO,Vector3(4.0,0.37,0.14),"293348")
		box(portal,Vector3(0,0,end*0.08),Vector3(3.55,0.08,0.045),"+56ffe9")
		light(bridge,Vector3(0,-0.43,end*2.4),"60efe9",1.94,4.25)

func _deck(root,span):
	box(root,Vector3(0,0.045,0),Vector3(span,0.2,3.9),"302e40")
	for side in [-1,1]:
		box(root,Vector3(0,0.18,side*0.94),Vector3(span,0.14,0.16),"a3a6b0")
		box(root,Vector3(0,0.16,side*1.87),Vector3(span,0.045,0.13),"ffbc3d")
	# Group sleepers into one draw call on each stretch of line.
	var sleepers = MultiMesh.new()
	sleepers.transform_format = MultiMesh.TRANSFORM_3D
	sleepers.mesh = meshes.box
	sleepers.instance_count = roundi(span/0.8)
	for i in sleepers.instance_count:
		var at = Vector3((i+0.5)*span/sleepers.instance_count-span/2,0.155,0)
		sleepers.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(0.32,0.07,2.8)),at))
	var ties = MultiMeshInstance3D.new()
	ties.multimesh = sleepers
	ties.material_override = material("6c4b46")
	root.add_child(ties)

func sight_lines(hero: Vector3,camera: Vector3):
	var cut = clampf(-hero.y*2.35,0,6)
	surface.set_shader_parameter("cutaway",Vector3(hero.x,hero.z,cut))
	for i in LINES.size():
		var delta = Vector2(hero.x,hero.z)-LINES[i]
		bridges[i].visible = not (absf(delta.x)<2.1 and absf(delta.y)<4.4 and hero.y < -0.3)
		walls[2*i+1].visible = absf(delta.x)>2.1 or absf(delta.y)>6 or hero.y > -0.3
	if train.visible:
		for car in train.get_children():
			var half = Vector3(4.3,1.85,1.7)
			var bounds = AABB(car.global_position+Vector3.UP*1.65-half,half*2)
			var blocked = bounds.intersects_segment(hero+Vector3.UP,camera) != null
			Fade.apply(car,0.78 if blocked else 0.0)

func call_train(game):
	if train.visible or warning > 0:
		pending = true
		return
	line = 0 if game.hero.position.z > (LINES[0].y+LINES[1].y)/2 else 1
	_signal(game)

func _signal(game):
	warning = WARNING
	pending = false
	game.mix.station_warning()
	signals[line].show()

func step(game,dt):
	if not train.visible and warning <= 0:
		next -= dt
		if next <= 0:
			_signal(game)
		return
	var direction = 1 if line == 0 else -1
	if warning > 0:
		if warning > 1 and warning-dt <= 1:
			game.mix.train_horn()
		warning -= dt
		if warning > 0:
			signals[line].visible = not game.settings.values.flashes or fmod(warning,0.66)<0.48
			return
		dt = -warning
		warning = 0
		signals[line].hide()
		train.position = Vector3(-direction*limit,0.246,LINES[line].y)
		train.rotation.y = 0 if direction == 1 else PI
		train.show()
		game.mix.train_pass()

	var tail = train.position.x*direction-SPACING*(CARS-1)-4
	train.position.x += direction*SPEED*dt
	var front = train.position.x*direction+4
	# Sweep the entire train including its previous position, even on a slow frame.
	for enemy in game.enemies.duplicate():
		if enemy.rising > 0 or enemy.kind in game.BOSSES or enemy.hp <= 0:
			continue
		var at = enemy.node.position
		if absf(at.z-train.position.z)>1.45 or at.y < -1:
			continue
		if at.x*direction >= tail and at.x*direction <= front:
			game.damage(enemy,Vector3.RIGHT*direction,enemy.hp*2,1)
	if front > limit+SPACING*(CARS-1)+8:
		train.hide()
		next = 8.0
		line = 1-line
		if pending:
			call_train(game)
