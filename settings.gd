extends RefCounted

signal ground_indicators_changed(enabled: bool)
signal silhouette_changed(enabled: bool)

const AUDIO = ["master","music","effects","voices","ambience"]
const ACCESS = ["shake","flashes","captions","ground_indicators","silhouette","reticle","vibration"]
const DEFAULTS = {
	"master":100, "music":100, "effects":100, "voices":100, "ambience":100,
	"quality":2, "shake":true, "flashes":true, "captions":true,
	"ground_indicators":false, "silhouette":false, "reticle":false, "vibration":true
}

var values := DEFAULTS.duplicate()
var bindings = preload("res://bindings.gd").new()
var audio = preload("res://audio_levels.gd").new()
var video = preload("res://video_settings.gd").new()
var save_path := ""
var save_error := false

func setup(game):
	audio.setup(game)
	video.setup(game)
	load_file("" if DisplayServer.get_name() == "headless" else "user://settings.cfg")

func load_file(path: String):
	save_path = path
	save_error = false
	var file := ConfigFile.new()
	if not path.is_empty():
		var error = file.load(path)
		save_error = error != OK and error != ERR_FILE_NOT_FOUND
	values = DEFAULTS.duplicate()
	for id in values:
		var value = file.get_value("options",id,DEFAULTS[id])
		if typeof(value) != typeof(DEFAULTS[id]):
			continue
		if value is int and (value < 0 or value > (2 if id == "quality" else 100)):
			continue
		values[id] = value
	var mapping = file.get_value("controls","keys",{})
	var physical_mute = file.get_value("controls","physical_mute",false)
	bindings.restore(mapping if mapping is Dictionary else {}, physical_mute is bool and physical_mute)
	apply()

func save():
	if save_path.is_empty():
		return
	var file := ConfigFile.new()
	for id in values:
		file.set_value("options",id,values[id])
	file.set_value("controls","keys",bindings.keys)
	if bindings.physical_mute and bindings.keys.mute == KEY_M:
		file.set_value("controls","physical_mute",true)
	save_error = file.save(save_path) != OK

func reset():
	values = DEFAULTS.duplicate()
	bindings.reset()
	apply()

func apply():
	audio.apply(values)
	video.apply(values.quality,values.flashes)
	apply_ground_indicators()
	apply_silhouette()

func apply_ground_indicators():
	ground_indicators_changed.emit(values.ground_indicators)

func apply_silhouette():
	silhouette_changed.emit(values.silhouette)
