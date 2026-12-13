extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	var features = ProjectSettings.get_setting("application/config/features")
	check("4.8" in features and "Forward Plus" in features,"Use Godot 4.8 with desktop Forward+")
	var presets := ConfigFile.new()
	if presets.load("res://export_presets.cfg") != OK:
		push_error("Missing export presets")
		quit(1)
		return
	var targets = {"macOS":"arm64","Linux":"x86_64","Windows Desktop":"x86_64"}
	for section in presets.get_sections():
		if section.ends_with(".options"):
			continue
		var platform = presets.get_value(section,"platform","")
		if not targets.has(platform):
			continue
		check(presets.get_value(section,"name","") == platform,"CLI export name: "+platform)
		check(presets.get_value(section+".options","binary_format/architecture","") == targets[platform],
			"Desktop architecture: "+platform)
		check(presets.get_value(section,"export_filter","") == "all_resources" and
			presets.get_value(section,"include_filter",null) == "" and
			presets.get_value(section,"exclude_filter","") == "tests/*","Desktop resource filters: "+platform)
		targets.erase(platform)
	check(targets.is_empty(),"Missing desktop exports: "+str(targets.keys()))
	print("Desktop exports: ", "FAILED" if failed else "OK")
	quit(int(failed))
