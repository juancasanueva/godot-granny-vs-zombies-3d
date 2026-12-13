extends SceneTree

const COSTUMES := {
	21: ["firefighter", "Head/FireHelmet"],
	22: ["spider", "Head/Mandibles"],
	23: ["magician", "Head/TopHat"],
	24: ["thief", "LootSack"],
	25: ["necromancer", "SleeveR/HandR/SkullStaff"],
}
const DEATH = preload("res://death_pose.gd")

var failed := false

func check(ok: bool, rule: String):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("exercise")

func exercise():
	var art = load("res://cast.gd").new()
	for kind in COSTUMES:
		var label: String = COSTUMES[kind][0]
		if kind >= art.CAST.size():
			check(false, "Missing actor: " + label)
			continue
		var actor: Node3D = art.actor(root, kind)
		var body: Node3D = actor.get_node("Body")
		check(body.scene_file_path == "res://models/cast/%s.glb" % label, "Cast slot: " + label)
		var detail: MeshInstance3D = body.get_node_or_null("Chest/" + COSTUMES[kind][1])
		check(detail != null and detail.mesh.surface_get_material(0).vertex_color_use_as_albedo,
			"Painted costume: " + label)
		var foot: Node3D = body.get_node("Left/BootL")
		var jaw: Node3D = body.get_node("Chest/Head/Jaw")
		art.pose(actor, PI / 2, 1, 0, 0)
		var step := foot.global_position.z
		art.pose(actor, 3 * PI / 2, 1, 0, 0)
		check(absf(step - foot.global_position.z) > 0.12, "Stride: " + label)
		if kind == 22:
			check_crawl(art, actor)
		art.pose(actor, 0, 0, 0, 0)
		var reach := jaw.global_position.z
		var bite := jaw.rotation.x
		art.pose(actor, 0, 0, 0, 1)
		check(jaw.global_position.z > reach + 0.1 and jaw.rotation.x > bite, "Attack: " + label)
		var fall = DEATH.new(actor, Vector3.FORWARD, art.DOG)
		fall.step(0.9, 0.2)
		check(jaw.transparency > 0 and absf(body.rotation.x) > 1, "Fall and fade: " + label)
	print("Night cast: ", "failed" if failed else "passed")
	quit(1 if failed else 0)

func check_crawl(art, spider: Node3D):
	var chest = spider.get_node("Body/Chest")
	var head = chest.get_node("Head")
	var near_leg = chest.get_node("MiddleL")
	var far_leg = chest.get_node("MiddleR")
	var first := Vector3.ZERO
	for phase in [0.0, PI / 2, PI]:
		art.pose(spider, phase, 1, 0, 0)
		check(head.global_position.y < 0.65, "Spider stays low throughout its stride")
		check(near_leg.rotation.y * far_leg.rotation.y >= 0,
			"Mirrored legs move in opposite directions")
		if phase == 0:
			first = near_leg.rotation
	check(first.distance_to(near_leg.rotation) > 0.15, "Spider lifts its middle legs in turn")
