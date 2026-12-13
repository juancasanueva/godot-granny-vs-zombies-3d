extends MeshInstance3D

# This camera looks down, so put the discharge above the far rooftops in the
# upper part of its frustum. The strike stays in world space as Granny moves.
var camera: Camera3D
var rng := RandomNumberGenerator.new()
var paint := ShaderMaterial.new()

func setup(view: Camera3D):
	camera = view
	name = "SkyBolt"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	paint.shader = preload("res://sky_bolt.gdshader")
	material_override = paint
	hide()

func illuminate(charge: float):
	visible = charge > 0.0
	if visible:
		paint.set_shader_parameter("charge",charge)

func strike(distant: bool, title_view: bool):
	var screen = camera.get_viewport().get_visible_rect().size
	var depth = camera.position.y * (2.12 if distant else 1.85)
	var side = -1.0 if distant else 1.0
	if title_view:
		# The close-up cast fills the right side of the title shot.
		side = -1.0
		depth = camera.position.y * 1.43
	var x = 0.5 + side*rng.randf_range(0.19,0.30)
	if title_view:
		x = rng.randf_range(0.08,0.18)
	var top = camera.project_position(Vector2(screen.x*x,0),depth)
	var span = top.distance_to(camera.project_position(Vector2(screen.x*x,screen.y),depth))
	global_transform = Transform3D(camera.global_basis.scaled(Vector3.ONE*span),top)

	var arc = ImmediateMesh.new()
	arc.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var length = rng.randf_range(0.22,0.29) if distant else rng.randf_range(0.29,0.37)
	var tail = Vector2(-side*length*0.26,-length)
	var trunk = _branch(arc,Vector2(0,0.07),tail,0.023,5)
	for i in [6,10,14,19,23]:
		var start = trunk[i]
		var along = Vector2(side*rng.randf_range(0.04,0.14),-rng.randf_range(0.05,0.14))
		var fork = _branch(arc,start,start+along,0.011,4)
		_branch(arc,fork[6],fork[6]+Vector2(-along.x*0.38,along.y*0.54),0.006,3)
		side = -side
	arc.surface_end()
	mesh = arc

func _branch(arc, start: Vector2, end: Vector2, width: float, splits: int):
	# Fractal displacement makes long angular kinks and finer electric filaments.
	var points = PackedVector2Array([start,end])
	for pass_index in splits:
		for i in range(points.size()-1,0,-1):
			var a = points[i-1]
			var b = points[i]
			points.insert(i,(a+b)*0.5+(b-a).orthogonal()*rng.randf_range(-0.34,0.34))
	var last = points.size()-1
	# Both sides share a cross section at each bend for a continuous tapered core.
	var left: Vector2
	var right: Vector2
	for i in points.size():
		var axis = points[mini(i+1,last)]-points[maxi(i-1,0)]
		var taper = 1.0-float(i)/last
		var edge = axis.normalized().orthogonal()*width*sqrt(taper)
		var a = points[i]-edge
		var b = points[i]+edge
		if i > 0:
			_vertex(arc,left,-1,taper)
			_vertex(arc,right,1,taper)
			_vertex(arc,a,-1,taper)
			_vertex(arc,right,1,taper)
			_vertex(arc,b,1,taper)
			_vertex(arc,a,-1,taper)
		left = a
		right = b
	return points

func _vertex(arc, p, across, power):
	arc.surface_set_uv(Vector2(across,power))
	arc.surface_add_vertex(Vector3(p.x,p.y,0))
