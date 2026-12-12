extends RefCounted

# One texel grid for the whole run, including parking overlays. The surface
# shader supplies the fine grain, so marks need no nodes or per-frame aging.
const DENSITY := 12
var image: Image
var texture: ImageTexture
var origin: Vector2
var dirty := false
var used := false

func setup(center: Vector2, half_size: Vector2):
	origin = center - half_size
	var size := Vector2i((half_size * (2 * DENSITY)).ceil())
	image = Image.create_empty(size.x,size.y,false,Image.FORMAT_R8)
	image.fill(Color.BLACK)
	texture = ImageTexture.create_from_image(image)

func bind_surface(material: ShaderMaterial):
	material.set_shader_parameter("damage_mask",texture)
	var scale := Vector2.ONE * DENSITY / Vector2(image.get_size())
	material.set_shader_parameter("mask_uv",Vector4(origin.x,origin.y,scale.x,scale.y))

func pixel(pos: Vector3) -> Vector2i:
	return Vector2i(((Vector2(pos.x,pos.z)-origin)*DENSITY).floor())

func burn(pos: Vector3, radius: float):
	var center := pixel(pos)
	var reach := ceili(radius * DENSITY)
	var bounds := Rect2i(Vector2i.ZERO,image.get_size())
	var area := Rect2i(center,Vector2i.ONE).grow(reach).intersection(bounds)
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var d := Vector2i(x,y).distance_squared_to(center)
			var soot := 1.0 - smoothstep(0.0, float(reach*reach), d)
			if soot > image.get_pixel(x,y).r:
				image.set_pixel(x,y,Color(soot,0,0))
	dirty = true

func fracture(line: Transform3D, span: float):
	var bounds := Rect2i(Vector2i.ZERO,image.get_size())
	for i in ceili(span * DENSITY * 2):
		var along := float(i) / (DENSITY * 2)
		var zigzag := sin(along*PI*3.0)*0.109 + sin(along*PI*7.0)*0.042
		var point := pixel(line * Vector3(zigzag,0,along))
		var area := Rect2i(point,Vector2i(2,2)).intersection(bounds)
		if area.has_area():
			image.fill_rect(area,Color.WHITE)
	dirty = true

func flush():
	# Chain reactions and multi-lane slams share a single texture upload.
	if dirty:
		texture.update(image)
		dirty = false
		used = true

func clear():
	if used or dirty:
		image.fill(Color.BLACK)
		texture.update(image)
		dirty = false
		used = false
