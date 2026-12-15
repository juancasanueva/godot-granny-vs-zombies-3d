extends Node3D

const Fade = preload("res://foreground_fade.gd")
const Depot = preload("res://models/depot/depot.glb")
const ICE = "+83efff"
const GOLD = "+ffbf56"

var score
var art
var costume: Node3D
var bag: Node3D
var slots := 0
var outfit := ""
var beam: SpotLight3D
var torch: Node3D
var marker: Label3D
var rings := []
var drops := {}
var arc: Node3D
var target: MeshInstance3D
var aircraft: Node3D
var rotor: MeshInstance3D
var tail: MeshInstance3D
var cabin: MeshInstance3D
var pad: Vector3
var shadow: MeshInstance3D
var boarding: MeshInstance3D

# This instance stays in the journey; all world dressing belongs to a second
# instance that is freed with the town on every restart.
func setup(game):
	if game.mix.music:
		score = preload("res://survival/soundscape.gd").new()
		add_child(score)
		score.setup(game)

func pause_audio(paused: bool, muted: bool):
	if score:
		score.pause_audio(paused,muted)

func reset_audio():
	if score:
		score.reset_audio()

func audio(r, dt: float):
	if score:
		score.audio(r,dt)

func build(r):
	dress(r.game,r.s.slots,r.journal.profile.outfit)
	torch = art.group(costume,Vector3(-.09,.38,.77))
	art.tube(torch,Vector3.ZERO,.095,.135,.32,"35415c").rotation.x = PI/2
	art.tube(torch,Vector3.BACK*.17,.112,.112,.025,"+fff7c0").rotation.x = PI/2
	beam = SpotLight3D.new()
	add_child(beam)
	beam.light_color = Color("fff1bd")
	beam.light_energy = 7
	beam.spot_range = 10
	beam.spot_angle = 24
	beam.spot_attenuation = .85
	beam.shadow_enabled = true
	marker = Label3D.new()
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	marker.no_depth_test = true
	marker.outline_size = 14
	marker.font_size = 52
	marker.pixel_size = .008
	add_child(marker)
	arc = art.group(self)
	for i in 12:
		art.ball(arc,Vector3.ZERO,Vector3.ONE*.097,ICE)
	target = art.hoop(self,Vector3.ZERO,.42,.045,GOLD)
	pad = r.point(r.town.sites.board.p)
	_airlift()

func dress(game,capacity,style):
	if not costume:
		art = game.art
		costume = art.group(self)
	var hero = game.hero
	costume.visible = hero.visible
	costume.global_transform = hero.get_node("Body/Chest").global_transform
	if slots != capacity or outfit != style:
		_wardrobe(capacity,style)

func sync(r, _dt):
	var s = r.s
	var hero = r.game.hero
	dress(r.game,s.slots,r.journal.profile.outfit)
	torch.visible = s.lit
	beam.visible = hero.visible and s.lit
	if beam.visible:
		# Start beyond the hands so Granny doesn't shadow her own beam.
		# Clamp to the near side of cover when facing directly into a wall.
		var tip: Vector2 = r.town.ray(s.pos,s.pos+s.face*1.14)
		tip = tip.move_toward(s.pos,.1)
		beam.position = Vector3(tip.x,torch.global_position.y,tip.y)
		beam.look_at(beam.position+Vector3(s.face.x,-.27,s.face.y))
	marker.visible = not hero.visible and (s.hidden!="" or s.refuge!="")
	if marker.visible:
		marker.position = hero.position+Vector3.UP*(1.9+.08*sin(s.time*3))
		marker.text = "◆ SAFE" if s.refuge!="" else "◇ HIDDEN"
		marker.modulate = Color("82ffbe" if s.refuge!="" else "95defc")
	_preview(r)
	_street(r)
	_arrival(r)

func _wardrobe(capacity, style):
	slots = capacity
	outfit = style
	if bag:
		bag.hide()
		bag.queue_free()
	bag = art.group(costume)
	bag.name = "Supplies"
	var scarf := "ed3834" if outfit=="Rescue red" else "307794"
	if outfit=="Rescue red":
		var cap = art.group(bag,Vector3(0,1.71,-.07))
		cap.name = "Beret"
		cap.rotation.z = .14
		art.ball(cap,Vector3.ZERO,Vector3(1.11,.47,1.04),"bb222f")
		art.hoop(cap,Vector3.DOWN*.11,.45,.04,scarf)
		art.ball(cap,Vector3(.09,.23,0),Vector3(.12,.09,.12),GOLD)
	art.hoop(bag,Vector3(0,.78,0),.224,.073,scarf).scale.x = 1.36
	art.box(bag,Vector3(.32,.54,-.22),Vector3(.16,.56,.11),scarf).rotation.z = .29
	if slots == 6:
		var purse = art.group(bag,Vector3(-.19,.07,.63))
		art.hoop(purse,Vector3(0,.2,0),.19,.026,"85442e").rotation.x = PI/2
		art.box(purse,Vector3.ZERO,Vector3(.56,.36,.25),"b24b38")
		art.box(purse,Vector3(0,.09,.04),Vector3(.59,.19,.24),"e07d42")
		art.ball(purse,Vector3(0,.025,.17),Vector3(.11,.12,.04),GOLD)
		return
	var tint = {9:"349eb2",12:"e18030",15:"c13e5f"}[slots]
	var pack = art.group(bag,Vector3(0,.32,-.44))
	pack.scale *= slots/30.0+.61
	for side in [-1,1]:
		art.box(pack,Vector3(.25*side,.22,.33),Vector3(.088,.09,.6),"512d32").rotation.x = .18
		art.box(pack,Vector3(.32*side,-.11,0),Vector3(.15,.36,.27),tint)
	art.box(pack,Vector3.ZERO,Vector3(.62,.67,.37),tint)
	art.box(pack,Vector3(0,-.105,-.2),Vector3(.47,.28,.13),"533543")
	art.box(pack,Vector3(0,.04,-.25),Vector3(.5,.04,.05),GOLD)
	if slots >= 12:
		art.tube(pack,Vector3(0,.39,0),.14,.14,.86,"92b485").rotation.z = PI/2
		for side in [-1,1]:
			art.hoop(pack,Vector3(.22*side,.39,0),.14,.021,"573542").rotation.z = PI/2

func _preview(r):
	arc.visible = r.aim_item != ""
	target.visible = arc.visible
	if not arc.visible:
		return
	var end = r.actions.landing(r,r.ui.aim_point(r))
	target.position = r.point(end)+Vector3.UP*.09
	var start: Vector3 = r.game.hero.position+Vector3.UP*1.12
	var height := minf(1.7,start.distance_to(target.position)*.19)
	for i in arc.get_child_count():
		var t := (i+1)/13.0
		arc.get_child(i).position = start.lerp(target.position,t)+Vector3.UP*height*sin(t*PI)

func _street(r):
	var s = r.s
	while rings.size()<s.rings.size():
		var ring = art.hoop(self,Vector3.ZERO,1.0,.012,ICE)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.material_override = Fade.translucent(ring.material_override,0)
		rings.append(ring)
	for i in rings.size():
		var ring = rings[i]
		ring.visible = i<s.rings.size()
		if ring.visible:
			var cue = s.rings[i]
			var t := clampf((s.time-cue.time)/.78,0,1)
			ring.position = r.point(cue.p)+Vector3.UP*.09
			ring.scale = Vector3.ONE*lerpf(.5,minf(6,cue.radius*.47),sqrt(t))
			ring.material_override.albedo_color.a = .84*(1-t)
	for id in drops.keys():
		if not s.drops.has(id):
			drops[id].queue_free()
			drops.erase(id)
	for id in s.drops:
		var pile = s.drops[id]
		if not drops.has(id):
			var item = art.group(self,r.point(pile.p))
			drops[id] = item
			art.hoop(item,Vector3.UP*.052,.38,.02,GOLD)
			art.box(item,Vector3.UP*.19,Vector3(.45,.32,.23),"d88039")
			art.box(item,Vector3.UP*.2,Vector3(.096,.35,.25),"f9da8c")
			if pile.items[0]=="Radio":
				art.tube(item,Vector3(.18,.48,0),.018,.012,.42,ICE)
				art.ball(item,Vector3(.08,.2,.11),Vector3(.21,.21,.08),"32283f")
			elif pile.items[0]=="Alarm clock":
				art.ball(item,Vector3(0,.22,.12),Vector3(.28,.28,.08),"+fff5c3")
		drops[id].scale = Vector3.ONE*(1.13+.13*sin(s.time*7) if pile.playing else 1.0)

func _airlift():
	aircraft = art.group(self)
	var kit = Depot.instantiate()
	for part: MeshInstance3D in kit.find_children("*","MeshInstance3D",true,false):
		if part.name not in [&"Helicopter",&"Rotor",&"TailRotor"]:
			continue
		var piece := MeshInstance3D.new()
		piece.mesh = part.mesh
		piece.name = part.name
		var paint = piece.mesh.surface_get_material(0).duplicate()
		paint.vertex_color_use_as_albedo = true
		piece.set_surface_override_material(0,paint)
		aircraft.add_child(piece)
	kit.free()
	cabin = aircraft.get_node("Helicopter")
	rotor = aircraft.get_node("Rotor")
	tail = aircraft.get_node("TailRotor")
	rotor.position.y = 2.91
	tail.position = Vector3(-4.26,1.86,.45)
	art.light(aircraft,Vector3(-.1,4.2,2.4),"b5e8ff",5,7)
	art.light(aircraft,Vector3(1.5,.9,1.1),"ffd988",2,4)
	shadow = art.shade(self,pad+Vector3.UP*.034,3.3,2.16)
	boarding = art.hoop(self,pad+Vector3.UP*.06,1.55,.04,ICE)

func _spin(time: float):
	rotor.rotation.y = TAU*3.0*time
	tail.rotation.z = TAU*5.0*time

func _arrival(r):
	var s = r.s
	var seconds: float = s.countdown
	aircraft.visible = seconds>=0 and seconds<13
	boarding.visible = seconds==0
	shadow.visible = aircraft.visible and seconds<4
	if not aircraft.visible:
		return
	var approach := smoothstep(0,13,seconds)
	# Offset the cabin to leave the boarding target beside the skids.
	aircraft.position = pad+Vector3(-17*approach,12*approach,-1.5-6*approach)
	aircraft.rotation.y = -.22
	shadow.position.z = aircraft.position.z
	shadow.position.x = aircraft.position.x
	shadow.rotation.y = aircraft.rotation.y
	_spin(s.time)
	var eye := aircraft.to_local(r.game.hero.global_position+Vector3.UP)
	var camera := aircraft.to_local(r.game.camera.global_position)
	var blocked := cabin.get_aabb().intersects_segment(eye,camera) != null
	var fade := .81 if blocked else 0.0
	Fade.apply(cabin,fade)
	Fade.apply(tail,fade)
	Fade.apply(rotor,maxf(.16,fade))
	boarding.scale = Vector3.ONE*(1.0+.04*sin(s.time*5))

func fly(r, flight: float):
	r.game.hero.hide()
	costume.hide()
	beam.hide()
	shadow.hide()
	boarding.hide()
	arc.hide()
	target.hide()
	for ring in rings:
		ring.hide()
	Fade.apply(cabin,0)
	Fade.apply(tail,0)
	Fade.apply(rotor,.16)
	_spin(r.s.time+flight)
	var lift := smoothstep(.1,2.8,flight)
	var bank := smoothstep(.65,2.95,flight)
	var run := maxf(0,flight-1.0)
	var pan := smoothstep(.6,5.0,flight)
	aircraft.position = pad+Vector3(6*sin(PI*pan),lift*10+pan*3,3.4*run*run-1.5)
	aircraft.rotation = Vector3(.21*sin(PI*bank),lerpf(-.22,-1.75,bank),-.1*bank)
	var toward := Vector3.BACK.rotated(Vector3.UP,lerpf(.69,2.5,pan))
	var focus := aircraft.position+Vector3.UP*(1.3-pan)
	r.game.frame_camera(focus,toward,lerpf(24,49,pan),lerpf(7,22,pan),1.25)
	r.game.camera.far = 150
	# Move the scenery streaming origin only. The saved position, time and
	# awareness are frozen at boarding.
	var view = r.s.duplicate()
	view.pos = Vector2(focus.x,focus.z)
	r.town.sync(view,r.game.camera.position)
