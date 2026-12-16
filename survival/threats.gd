extends RefCounted

const Cast = preload("res://cast.gd")
const STRIKE_TIME = .38
const ARM_SPAN = 1.12
# The blind patient uses the Walker rig without joining the Play roster.
const BLIND_PATIENT = preload("res://models/cast/blind_zombie.glb")
const MODELS = {"Walker":1, "Runner":2, "Blind Zombie":1, "Watcher":29, "Screamer":15, "Sleeper":16}
const COLORS = {"patrol":"62e4a6","suspicious":"ffe063","investigating":"ff9942","chasing":"ff524d","searching":"ce90ff"}
const SIGNS = {"patrol":"", "suspicious":"?", "investigating":"…", "chasing":"!", "searching":"?!"}
var views := []
var art

func build(parent, cast, s):
	art = cast
	for e in s.enemies:
		var root = art.group(parent)
		root.visible = false
		var mark := Label3D.new()
		mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		mark.no_depth_test = true
		mark.font_size = 70
		mark.outline_size = 16
		mark.outline_modulate = Color("101321")
		mark.pixel_size = 0.009
		mark.position.y = 2.85
		root.add_child(mark)
		var ear := _mesh(root,true)
		ear.position.y = 2.85
		_draw_ear(ear.mesh)
		var meter := _mesh(root,true)
		meter.position.y = 2.39
		var costume = BLIND_PATIENT if e.kind == "Blind Zombie" else null
		views.append({root=root, actor=art.actor(root,MODELS[e.kind],costume), icon=mark, ear=ear,
			meter=meter, cone=_mesh(root,false), refresh=0.0, level=-1, state="",
			origin=Vector3.ZERO, face=e.face, radius=0.0, doors=0})

func _mesh(root, badge:bool) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.mesh = ImmediateMesh.new()
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ink := StandardMaterial3D.new()
	ink.vertex_color_use_as_albedo = true
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	if badge:
		ink.no_depth_test = true
		ink.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	else:
		ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material_override = ink
	root.add_child(mesh)
	return mesh

static func pose(art,actor,enemy,stride,target=null,cover=null):
	var face = enemy.face
	var reach = 0.0
	# Navigation stops turning at close range. Aim the rig without changing AI sight.
	if target!=null:
		var offset = target-enemy.p
		reach = Cast.attack_reach(enemy.phase,offset.length())
		if reach>0 and cover and not cover.clear(enemy.p,target):
			reach = 0.0
		if reach>0 and not offset.is_zero_approx():
			face = offset
	actor.rotation.y = atan2(face.x,face.y)
	art.pose(actor,enemy.phase,stride,0,reach)

func _patrol_pose(v,e,s,town,age):
	var attacking = e.state=="chasing" and s.refuge=="" and s.hidden==""
	pose(art,v.actor,e,1.0 if e.moving else 0.08,s.pos if attacking else null)
	# Patrols can walk almost to Granny's center. Leave room for the arms
	# without moving the actual contact point or pushing the rig through cover.
	var at = e.p
	if attacking and at.distance_to(s.pos)<ARM_SPAN:
		var away = at-s.pos
		var direction = -e.face if away.is_zero_approx() else away.normalized()
		at = town.move(at,direction*(ARM_SPAN-away.length()))
	v.root.position = _world(town,at)
	if e.kind=="Sleeper":
		v.actor.get_node("Body/Chest").rotation.x += 0.92 * clampf((e.wake-s.time)/0.85,0,1) if e.awake else 0.92
	if age>=STRIKE_TIME:
		return
	# Match the peak of Granny's flinch, independent of the walking cycle.
	var body = v.actor.get_node("Body")
	var chest = body.get_node("Chest")
	var windup = 1.-smoothstep(0,.085,age)
	var swing = (1.-windup)*(1.-smoothstep(.085,STRIKE_TIME,age))
	body.position.z += .14*swing-.18*windup
	chest.rotation.y += .48*windup-.45*swing
	chest.rotation.x += .15*swing-.16*windup
	chest.get_node("SleeveR").rotation.x -= 1.1*windup+.2*swing
	chest.get_node("Head/Jaw").rotation.x += .32*swing

func finish_strike(patrol,s,town,elapsed):
	var i = patrol.striker
	if i>=0 and s.hit_at==s.time:
		views[i].root.show()
		_patrol_pose(views[i],s.enemies[i],s,town,elapsed)

func sync(patrol,s,town,dt):
	var doors: int = s.doors.hash()
	for i in s.enemies.size():
		var e = s.enemies[i]
		var v = views[i]
		v.root.visible = s.pos.distance_to(e.p) < 19 and town.patrol_visible(s.pos,e.p)
		if not v.root.visible:
			v.refresh = 0.0
			continue
		s.discovered[e.kind] = true
		_patrol_pose(v,e,s,town,s.time-s.hit_at if i==patrol.striker else INF)
		var tint := Color(COLORS[e.state])
		v.icon.modulate = tint
		var sign: String = SIGNS[e.state]
		if not e.awake:
			sign = "Zz"
		elif s.time < e.wake:
			sign = "!!"
		elif e.kind == "Blind Zombie" and sign == "":
			sign = "×"
		v.icon.text = sign
		v.ear.visible = s.time - e.heard < 1.15
		v.ear.position.x = 0.0 if sign == "" else 0.58
		v.meter.visible = e.awareness > 0
		var level := ceili(e.awareness*32)
		if v.meter.visible and (v.level != level or v.state != e.state):
			_draw_bar(v.meter.mesh,tint,level / 32.0)
		v.level = level
		var radius: float = patrol.reach(s,e)
		v.cone.visible = radius > 0
		v.refresh -= dt
		var changed: bool = v.state != e.state or v.radius != radius or v.doors != doors
		if v.cone.visible and (v.refresh <= 0 or changed or v.face.dot(e.face) < 0.996):
			var angle := deg_to_rad(patrol.TYPES[e.kind].angle)
			_cone(v.cone.mesh,town,e,radius,angle,tint)
			v.origin = v.root.position
			v.face = e.face
			v.radius = radius
			v.doors = doors
			v.refresh = 0.075
		# Don't drag cached geometry through a wall between mesh updates.
		v.cone.position = v.origin - v.root.position
		v.state = e.state

func _world(town, p:Vector2) -> Vector3:
	return Vector3(p.x,town.height(p),p.y)

func _cone(mesh,town,e,radius,angle,tint):
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := _world(town,e.p)
	var last: Vector2 = town.ray(e.p,e.p+e.face.rotated(-angle)*radius)
	for i in range(1,33):
		var next: Vector2 = town.ray(e.p,e.p+e.face.rotated(lerpf(-angle,angle,i/32.0))*radius)
		_sector(mesh,town,e.p,at,last,next,radius,tint,4)
		last = next
	mesh.surface_end()

# Refine discontinuities at occluder edges instead of bridging across a hidden corner.
func _sector(mesh,town,p,at,a,b,radius,tint,depth):
	if depth > 0 and absf(p.distance_to(a)-p.distance_to(b)) > 0.6:
		var axis: Vector2 = p.direction_to(a) + p.direction_to(b)
		var mid = town.ray(p,p+axis.normalized()*radius)
		_sector(mesh,town,p,at,a,mid,radius,tint,depth-1)
		_sector(mesh,town,p,at,mid,b,radius,tint,depth-1)
		return
	var lift := Vector3.UP*0.065
	var left = _world(town,a)-at
	var right = _world(town,b)-at
	mesh.surface_set_color(Color(tint,0.3))
	mesh.surface_add_vertex(lift)
	mesh.surface_set_color(Color(tint,0.16))
	mesh.surface_add_vertex(lift+left*0.985)
	mesh.surface_add_vertex(lift+right*0.985)
	mesh.surface_set_color(Color(tint,0.67))
	for corner in [left*0.985,right*0.985,right,right,left,left*0.985]:
		mesh.surface_add_vertex(lift+corner)

func _stroke(mesh,a:Vector2,b:Vector2,width):
	var edge = (b-a).orthogonal().normalized()*width
	for p in [a-edge,a+edge,b+edge,b+edge,b-edge,a-edge]:
		mesh.surface_add_vertex(Vector3(p.x,p.y,0))

func _draw_bar(mesh,tint,level):
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	mesh.surface_set_color(Color("0a1221"))
	_stroke(mesh,Vector2(-0.7,0),Vector2(0.7,0),0.105)
	mesh.surface_set_color(tint)
	_stroke(mesh,Vector2(-0.66,0),Vector2(lerpf(-0.66,0.66,level),0),0.06)
	mesh.surface_end()

func _draw_ear(mesh):
	# A vector glyph avoids depending on platform emoji fonts.
	var points = [Vector2(-0.17,0.04),Vector2(-0.14,0.17),Vector2(-0.04,0.23),
		Vector2(0.1,0.22),Vector2(0.18,0.12),Vector2(0.17,0.01),Vector2(0.07,-0.1),
		Vector2(0.03,-0.21),Vector2(-0.07,-0.24),Vector2(-0.13,-0.18)]
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for width in [0.062,0.034]:
		mesh.surface_set_color(Color("0a1221") if width > 0.05 else Color("fff3c9"))
		for i in range(1,points.size()):
			_stroke(mesh,points[i-1],points[i],width)
		_stroke(mesh,Vector2(0.06,0.08),Vector2(-0.02,0.07),width)
		_stroke(mesh,Vector2(-0.02,0.07),Vector2(-0.04,-0.05),width)
	mesh.surface_end()
