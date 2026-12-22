extends RefCounted

const OUTFITS = [
	{title="Classic", tint="ad4b9d", hint="Always available"},
	{title="Sunflower", tint="ffb72c", hint="Defeat 10 zombies"},
	{title="Night Shift", tint="25e6db", hint="Reach level 2"},
	{title="District Queen", tint="ff346b", hint="Win a district"},
]

const SILHOUETTE = preload("res://silhouette.tres")

var equipped := 0
var save_error := false
var _path := ""
var _art = preload("res://shapes.gd").new()

func unlocked(index: int, career) -> bool:
	match index:
		0: return true
		1: return career.stats.kills >= 10
		2: return career.level() >= 2
		3: return career.stats.wins >= 1
	return false

func open(path: String, career, hero):
	_path = ""
	equipped = 0
	save_error = false
	if not path.is_empty():
		var file := ConfigFile.new()
		var result := file.load(path)
		if result == OK:
			var choice = file.get_value("wardrobe","equipped",-1)
			save_error = choice is not int or choice < 0 or choice >= OUTFITS.size()
			if not save_error and unlocked(choice,career):
				equipped = choice
		else:
			save_error = result != ERR_FILE_NOT_FOUND
		if not save_error:
			_path = path
	preview(equipped,hero)

func equip(index: int, career, hero) -> bool:
	if not unlocked(index,career):
		return false
	equipped = index
	preview(index,hero)
	if not _path.is_empty():
		var file := ConfigFile.new()
		file.set_value("wardrobe","equipped",index)
		save_error = file.save(_path) != OK
	return true

func preview(index: int, hero):
	if index < 0 or index >= OUTFITS.size():
		return
	var chest = hero.get_node("Body/Chest")
	var head = chest.get_node("Head")
	var previous = head.get_node_or_null("Headwear")
	if previous:
		previous.free()
	var dye: ShaderMaterial
	if index != 0:
		dye = ShaderMaterial.new()
		dye.shader = preload("res://outfit.gdshader")
		dye.set_shader_parameter("cloth",Color(OUTFITS[index].tint))
		var hat = _art.group(head)
		hat.name = "Headwear"
		match index:
			1: _sunhat(hat)
			2: _headphones(hat)
			3: _crown(hat)
		for part in hat.find_children("*","MeshInstance3D",true,false):
			part.material_overlay = SILHOUETTE
	chest.material_override = dye
	chest.get_node("Grip").material_override = dye

func _sunhat(hat):
	hat.position = Vector3(0,0.61,-0.13)
	hat.rotation.z = -0.09
	_art.tube(hat,Vector3.ZERO,0.72,0.71,0.055,"ffd657",32)
	_art.tube(hat,Vector3(0,0.18,0),0.49,0.41,0.37,"ffb72c",32)
	_art.tube(hat,Vector3(0,0.09,0),0.49,0.47,0.11,"007978",32)
	for i in 8:
		var a := i*TAU/8
		_art.ball(hat,Vector3(0.25+cos(a)*0.1,0.16+sin(a)*0.1,0.41),Vector3(0.13,0.13,0.07),"fff7c1")
	_art.ball(hat,Vector3(0.25,0.16,0.45),Vector3(0.16,0.16,0.1),"a54c19")

func _headphones(hat):
	for i in 12:
		var a := (i+0.5)*PI/12
		var band = _art.box(hat,Vector3(cos(a)*0.53,0.19+sin(a)*0.6,0.06),Vector3(0.075,0.179,0.14),"231841")
		band.rotation.z = a
	for side in [-1,1]:
		var ear = _art.group(hat,Vector3(side*0.52,0.16,0.06))
		ear.rotation.z = -side*PI/2
		_art.tube(ear,Vector3.ZERO,0.22,0.22,0.21,"22163b")
		_art.tube(ear,Vector3(0,0.11,0),0.18,0.16,0.07,"08afb3")
		_art.hoop(ear,Vector3(0,0.15,0),0.13,0.023,"+25e6db")

func _crown(hat):
	hat.position = Vector3(0,0.68,-0.21)
	_art.tube(hat,Vector3.ZERO,0.38,0.41,0.17,"ffb72c")
	_art.hoop(hat,Vector3(0,-0.08,0),0.38,0.032,"ffe897")
	for i in 8:
		var a := i*TAU/8
		var point = _art.group(hat,Vector3(sin(a)*0.34,0,cos(a)*0.34))
		point.rotation.y = a
		_art.tube(point,Vector3(0,0.17,0),0.15,0.01,0.27,"ffda4b",4)
		_art.ball(point,Vector3(0,0.3,0),Vector3.ONE*0.09,"+ffde75")
		_art.ball(point,Vector3(0,0,0.06),Vector3(0.105,0.13,0.08),"ff346b")

func build(parent,art):
	art.box(parent,Vector3(0,1.3,-0.4),Vector3(2.28,2.38,0.1),"321931")
	for side in [-1,1]:
		art.box(parent,Vector3(side*1.12,1.3,0),Vector3(0.15,2.38,0.89),"702344")
		art.box(parent,Vector3(side*1.12,1.3,0.45),Vector3(0.036,2.22,0.03),"+ffad66")
	art.box(parent,Vector3(0,0.17,0),Vector3(2.42,0.34,0.95),"9a3755")
	art.box(parent,Vector3(0,2.45,0),Vector3(2.42,0.23,0.95),"cc4260")
	art.box(parent,Vector3(0,2.33,0.34),Vector3(2.12,0.05,0.09),"+ffdb89")
	art.tube(parent,Vector3(0,2.14,0),0.032,0.032,2.14,"ffd374").rotation.z = PI/2
	for i in range(1,OUTFITS.size()):
		var dress = art.group(parent,Vector3((i-2)*0.68,0,0))
		var tint = OUTFITS[i].tint
		art.hoop(dress,Vector3(0,2.08,0),0.1,0.016,"ffd374").rotation.z = PI/2
		for side in [-1,1]:
			var hanger = art.box(dress,Vector3(side*0.12,1.92,0),Vector3(0.31,0.044,0.05),"ffd374")
			hanger.rotation.z = -side*0.49
			var sleeve = art.box(dress,Vector3(side*0.235,1.69,0),Vector3(0.14,0.3,0.19),tint)
			sleeve.rotation.z = side*0.26
		art.box(dress,Vector3(0,1.54,0),Vector3(0.38,0.57,0.25),tint)
		art.tube(dress,Vector3(0,0.96,0),0.326,0.197,0.69,tint,12).scale.z = 0.62
		art.box(dress,Vector3(0,1.29,0),Vector3(0.4,0.09,0.29),"fff2d6")
		art.ball(dress,Vector3(0,1.29,0.148),Vector3(0.11,0.11,0.07),"ffbb45")
		for side in [-1,1]:
			var collar = art.box(dress,Vector3(side*0.059,1.77,0.13),Vector3(0.156,0.075,0.03),"fff2d6")
			collar.rotation.z = side*0.61
