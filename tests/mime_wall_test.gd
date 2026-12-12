extends SceneTree

class Art extends "res://shapes.gd":
	var casting := false

	func pose(_actor, _phase, _stride, _recoil, attack):
		casting = attack > 0

var art := Art.new()
var hero := Node3D.new()
var cues := []
var failed := false

func ground(_point):
	return 0.1

func open_lane(_start, _end):
	return true

func sound(cue):
	cues.append(cue)

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func _initialize():
	call_deferred("run")

func run():
	root.add_child(hero)
	var mime = {node=art.group(root), phase=0.0, hit=0.0}
	var wall = preload("res://mime_wall.gd").new()
	check(not wall.step(self,mime,0.1), "No wall at point blank")
	hero.position = Vector3(3,0,4)
	check(wall.step(self,mime,0.1) and art.casting and not wall.active, "Warn before blocking")
	check(wall.constrain(hero.position,Vector3.ZERO) == Vector3.ZERO, "Free passage during tell")
	wall.step(self,mime,0.5)
	check(wall.active and not cues.is_empty(), "The cast activates with feedback")
	var center = wall.center
	var normal = wall.normal
	var along = Vector3.UP.cross(normal)
	check(normal.is_equal_approx(hero.position.normalized()) and is_equal_approx(center.y,ground(center)),
		"The wall faces Granny and follows street elevation")
	mime.node.position += Vector3.RIGHT
	wall.step(self,mime,0.5)
	check(not wall.outline.visible and wall.outline.global_position.is_equal_approx(center),
		"The outline vanishes and stays behind when the Mime walks")
	var target = center-normal + along*0.7
	var slide = wall.constrain(hero.position,target)
	check((slide-center).dot(normal)>0 and is_equal_approx((slide-center).dot(along),0.7),
		"Crossing stops on Granny's side but preserves lateral travel")
	check(wall.outline.visible, "Bumping the invisible wall reveals it")
	check((wall.constrain(center-normal,center+normal)-center).dot(normal)<0, "Both sides block")
	var corner = center+normal+along*3.0
	check((wall.constrain(corner,center-normal)-center).dot(normal)>0,
		"A diagonal crossing just inside the end cannot tunnel through")
	check(wall.constrain(center,center+normal) == center+normal, "Free exit if caught at activation")
	var end = center+along*3.0
	check(wall.constrain(end+normal,end-normal) == end-normal, "Granny can round the ends")
	wall.step(self,mime,0.5)
	check(not wall.outline.visible, "Bump feedback is temporary")
	wall.step(self,mime,3.0)
	check(not wall.active and wall.constrain(hero.position,target) == target, "Wall expires")
	check(not wall.step(self,mime,0.1), "Cooldown prevents immediate recasting")
	for i in 60:
		wall.step(self,mime,0.1)
		if wall.active:
			break
	check(wall.active, "Can cast again")
	wall.clear()
	check(not wall.active and wall.constrain(hero.position,target) == target, "Defeat frees passage")
	await process_frame
	check(mime.node.get_child_count() == 0, "Defeat removes all wall effects")
	print("Mime wall: ", "FAILED" if failed else "passed")
	quit(1 if failed else 0)
