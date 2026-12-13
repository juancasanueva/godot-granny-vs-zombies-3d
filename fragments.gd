extends RefCounted

const MAX_BURSTS = 6
const PALETTE = ["8e8596","b9dbe3","ed9965"]
const LIFETIME = 3.4

# Cheap, flat-shaded silhouettes: broken asphalt, metal flake and splinter.
var meshes = [
	_shard([Vector2(-0.54,-0.13),Vector2(-0.21,-0.48),Vector2(0.39,-0.23),
		Vector2(0.51,0.12),Vector2(0.26,0.35),Vector2(-0.32,0.49)],0.72),
	_shard([Vector2(-0.41,-0.56),Vector2(0.46,-0.17),Vector2(0.12,0.06),
		Vector2(0.18,0.57),Vector2(-0.18,0.34)],0.17),
	_shard([Vector2(-0.2,-0.65),Vector2(0.2,-0.31),Vector2(0.08,0.27),
		Vector2(-0.11,0.59)],0.31)
]

func _shard(rim, thickness: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var peak = Vector3(-0.05,thickness*0.62,0.05)
	var base = Vector3(0.02,-thickness*0.38,-0.05)
	for i in rim.size():
		var a = Vector3(rim[i-1].x,0,rim[i-1].y)
		var b = Vector3(rim[i].x,0,rim[i].y)
		for p in [peak,a,b,base,b,a]:
			surface.add_vertex(p)
	surface.generate_normals()
	return surface.commit()

func burst(fx, center: Vector3, radius: float):
	var batches := 0
	for bit in fx.debris:
		if bit.kind == "fragments":
			batches += 1
	if batches >= MAX_BURSTS*meshes.size():
		return
	var rng = fx.rng
	var count := clampi(roundi(4+radius*2.7),7,14)
	for style in meshes.size():
		var node = fx._batch(count,center,"Fragments",meshes[style])
		node.material_override = fx.art.material(PALETTE[style])
		fx._add(node,"fragments",LIFETIME)
		var bit = fx.debris.back()
		bit.shards = []
		bit.settled = false
		var depth = -meshes[style].get_aabb().position.y
		for i in count:
			var yaw = (i+rng.randf())*TAU/count
			var ray = Vector3.RIGHT.rotated(Vector3.UP,yaw)
			var speed = minf(6.7,(1.0+radius)*rng.randf_range(0.72,1.93))
			var velocity = ray*speed + Vector3.UP*rng.randf_range(2.6,6.8)
			var size = rng.randf_range(0.12,0.34) * (1.33 if style == 0 else 1.0)
			var shape = Vector3(rng.randf_range(0.53,1.04),1,rng.randf_range(0.86,1.31))*size
			var spin = Vector3(rng.randf_range(-15,15),rng.randf_range(-8,8),rng.randf_range(-13,13))
			bit.shards.append({point=ray*0.28,velocity=velocity,shape=shape,
				angles=Vector3(0,yaw,0),spin=spin,rest=size*depth})
		step(fx,bit,0.0)

func step(fx, bit, dt: float):
	var fade = smoothstep(0.0,0.65,bit.life)
	if bit.settled and fade == 1.0:
		return
	bit.settled = true
	for i in bit.shards.size():
		var shard = bit.shards[i]
		# Don't skip the rebound on a long frame.
		var remaining = dt
		while remaining > 0.0 and shard.velocity != Vector3.ZERO:
			var interval = minf(remaining,1.0/30)
			_fly(fx,bit.node.position,shard,interval)
			remaining -= interval
		if shard.velocity != Vector3.ZERO:
			bit.settled = false
		var basis = Basis.from_euler(shard.angles)*Basis.from_scale(shard.shape*fade)
		bit.node.multimesh.set_instance_transform(i,Transform3D(basis,shard.point))

func _fly(fx, center: Vector3, shard, dt: float):
	shard.point += shard.velocity*dt-Vector3.UP*(8.5*dt*dt)
	shard.angles += shard.spin*dt
	shard.velocity.y -= 17.0*dt
	if shard.velocity.y >= 0:
		return
	var floor_y = fx._height(center+shard.point)-center.y+shard.rest
	if shard.point.y <= floor_y:
		shard.point.y = floor_y
		shard.velocity *= Vector3(0.53,-0.36,0.53)
		shard.spin *= 0.57
		if shard.velocity.y < 0.8:
			shard.velocity = Vector3.ZERO
			shard.angles = Vector3.UP*shard.angles.y
