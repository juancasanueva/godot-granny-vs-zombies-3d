extends SceneTree

const NAMES := ["clown", "screamer", "burrower", "medic", "mime"]
const SIGNATURES := ["PartyHat", "Wail", "Headlamp", "MedicCap", "Beret"]

var failed := false

func check(ok: bool, rule: String):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("exercise")

func exercise():
	var art = load("res://cast.gd").new()
	for i in NAMES.size():
		var kind := 14 + i
		var label: String = NAMES[i]
		if kind >= art.CAST.size():
			check(false, "Missing actor: " + label)
			continue
		var actor: Node3D = art.actor(root, kind)
		var body: Node3D = actor.get_node("Body")
		check(body.scene_file_path == "res://models/cast/%s.glb" % label, "Cast slot: " + label)
		var detail: MeshInstance3D = body.get_node("Chest/Head/" + SIGNATURES[i])
		check(detail != null and detail.mesh.surface_get_material(0).vertex_color_use_as_albedo,
			"Painted signature: " + label)
		var foot: Node3D = body.get_node("Left/BootL")
		var hand: Node3D = body.get_node("Chest/SleeveR/HandR")
		var jaw: Node3D = body.get_node("Chest/Head/Jaw")
		art.pose(actor, PI / 2, 1, 0, 0)
		var step := foot.global_position.z
		art.pose(actor, 3 * PI / 2, 1, 0, 0)
		check(step - foot.global_position.z > 0.14, "Step through: " + label)
		art.pose(actor, 0, 0, 0, 0)
		var reach := hand.global_position.z
		var bite := jaw.rotation.x
		art.pose(actor, 0, 0, 0, 1)
		check(hand.global_position.z > reach + 0.1 and jaw.rotation.x > bite, "Attack: " + label)
	print("New animated cast: ", "failed" if failed else "passed")
	quit(1 if failed else 0)
