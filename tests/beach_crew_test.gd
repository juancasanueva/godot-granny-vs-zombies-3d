extends SceneTree

const SURFER = 26
const LIFEGUARD = 27
const CAPTAIN = 28
const BOSSES = [CAPTAIN]
const GOLDEN = 12
const CONTACT_RANGE = {SURFER: 0.9}
const STREET_YAW = 0.0
const COSTUMES = {
	SURFER: ["surfer", "Surfboard"],
	LIFEGUARD: ["lifeguard", "Chest/RescueFloat"],
	CAPTAIN: ["captain", "Chest/Head/SkipperCap"],
}

var art = preload("res://cast.gd").new()
var mix = preload("res://game_audio.gd").new()
var crew
var hero := Node3D.new()
var enemies := []
var effects = self
var shield := 0.0
var strikes := []
var failed := false

func check(ok, rule):
	if not ok:
		failed = true
		push_error(rule)

func sound(_cue): pass
func spray(_pos, _tint, _count): pass
func call_wave(_at): pass
func alert(_at, _yaw): pass
func ground(_point): return 0.0
func open_lane(_start, end): return end.z < 6.0
func strike_granny(kind, _direction): strikes.append(kind)

func _initialize():
	call_deferred("run")

func put(kind, pos):
	var e = {kind=kind,node=art.actor(root,kind),phase=0.0,rising=0.0,hit=0.0,chill=0.0,
		rally=0.0,repath=0.0}
	e.node.position = pos
	crew.setup(self,e)
	enemies.append(e)
	return e

func tick(e, frames):
	for frame in frames:
		crew.step(self,e,hero.position-e.node.position,1.0/60)

func run():
	root.add_child(hero)
	for kind in COSTUMES:
		var label = COSTUMES[kind][0]
		check(kind < art.CAST.size(), "Missing actor: "+label)
		check(kind <= mix.VOICES.size() and mix.VOICES[kind-1].get_length() > 0.5,
			"Missing voice: "+label)
	check(ResourceLoader.exists("res://beach_crew.gd"), "Missing surf, whistle and wave behavior")
	if failed:
		quit(1)
		return
	crew = load("res://beach_crew.gd").new()
	for kind in COSTUMES:
		var actor = put(kind,Vector3.ZERO).node
		var body = actor.get_node("Body")
		var detail = body.get_node_or_null(COSTUMES[kind][1])
		check(body.scene_file_path == "res://models/cast/%s.glb" % COSTUMES[kind][0],
			"Beach cast slot")
		check(detail and detail.mesh.surface_get_material(0).vertex_color_use_as_albedo,
			"Painted costume: "+COSTUMES[kind][0])
		art.pose(actor,PI/2,1,0,1)
		check(body.get_node("Chest/Head/Jaw").rotation.x > 0.1, "Animated jaw")
	var surfer = enemies[0]
	var guard = enemies[1]
	var captain = enemies[2]
	hero.position = Vector3(0,0,5)
	tick(surfer,1)
	check(surfer.node.position == Vector3.ZERO, "Surfer crouches before launching")
	hero.position.x = 2
	tick(surfer,80)
	check(surfer.node.position.x == 0 and surfer.node.position.z > 5 and surfer.node.position.z < 6
		and strikes.is_empty(), "Locked glide misses a sidestep and stops before a blocked lane")
	tick(guard,50)
	check(surfer.rally > 0 and captain.rally == 0 and enemies.size() == 3,
		"Lifeguard rallies nearby allies but not bosses, without spawning")
	tick(captain,1)
	check(captain.mark.visible and strikes.is_empty(), "Captain warns before the wave")
	hero.position.x += 3
	tick(captain,85)
	check(not captain.mark.visible and strikes.is_empty(), "Leaving the warning evades the wave")
	tick(captain,330)
	check(strikes == [CAPTAIN], "A second wave hits once if Granny stays put")
	print("Beach crew: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
