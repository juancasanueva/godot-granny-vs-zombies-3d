extends SceneTree

var failed := false

class Weather:
	var moon := DirectionalLight3D.new()
	var lightning := DirectionalLight3D.new()
	var flashes := true

	func set_flashes(enabled: bool):
		flashes = enabled

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	check_export()
	check_video()
	print("iOS export: ", "FAILED" if failed else "OK")
	quit(int(failed))

func check_export():
	var preset := ConfigFile.new()
	if preset.load("res://export_presets.cfg") != OK:
		check(false,"Missing iOS export preset")
	else:
		var options := "preset.0.options"
		check(preset.get_value("preset.0","include_filter",null) == "","Explicit empty include filter")
		check(preset.get_value("preset.0","exclude_filter",null) == "tests/*","Exclude test scripts")
		check(preset.get_value("preset.0","platform","") == "iOS","Export for iOS")
		check(preset.get_value(options,"application/export_project_only",false),"Export the Xcode project only")
		check(preset.get_value(options,"application/targeted_device_family",-1) == 2,"Target iPhone and iPad")
		check(preset.get_value(options,"application/app_store_team_id","") == "Z3S5JK8E38","Development team")
		check(preset.get_value(options,"application/bundle_identifier","") ==
			"com.github.juancasanueva.grannyvszombies3d.ios","iOS bundle identifier")
	check(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc",false),
		"Import mobile texture formats")
	check(ProjectSettings.get_setting("display/window/handheld/orientation.ios",-1) ==
		DisplayServer.SCREEN_SENSOR_LANDSCAPE,"Both landscape orientations on iOS")
	check(ProjectSettings.get_setting("rendering/renderer/rendering_method.ios","") == "mobile",
		"Mobile renderer on iOS hardware")
	check(ProjectSettings.get_setting("rendering/renderer/rendering_method") == "forward_plus",
		"Desktop still defaults to Forward+")

func check_video():
	var video = preload("res://video_settings.gd").new()
	var weather := Weather.new()
	var env := Environment.new()
	video.viewport = root
	video.environment = env
	video.weather = weather
	video.apply(video.HIGH)
	check(root.msaa_3d == Viewport.MSAA_4X and env.ssao_enabled and env.ssr_enabled and
		env.glow_enabled and weather.moon.shadow_enabled,"Desktop High keeps its effects")
	video.set("ios",true)
	video.apply(video.HIGH,false)
	check(root.msaa_3d == Viewport.MSAA_DISABLED and not env.ssao_enabled and not env.ssr_enabled and
		not env.glow_enabled,"iOS avoids expensive effects even with saved High settings")
	check(not weather.moon.shadow_enabled and not weather.lightning.shadow_enabled,"No iOS shadow passes")
	check(not weather.flashes,"iOS respects flash preferences")
	weather.moon.free()
	weather.lightning.free()
