extends SceneTree

var failed := false

func _initialize():
	call_deferred("run")

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func run():
	var path := "user://test_wardrobe_%d.cfg" % OS.get_process_id()
	var career = preload("res://career.gd").new()
	var art = preload("res://cast.gd").new()
	var hero = art.actor(root,0)
	var chest = hero.get_node("Body/Chest")
	var head = chest.get_node("Head")
	var grip = chest.get_node("Grip")
	var prop = art.equip(hero,3)
	var wardrobe = preload("res://wardrobe.gd").new()
	wardrobe.open(path,career,hero)
	check(wardrobe.equipped == 0 and wardrobe.unlocked(0,career),"Start in the classic outfit")
	wardrobe.preview(1,hero)
	check(head.has_node("Headwear") and chest.material_override is ShaderMaterial,"Try on a locked outfit")
	check(not wardrobe.equip(1,career,hero) and wardrobe.equipped == 0,"Reject locked outfits")
	check(not FileAccess.file_exists(path),"Neither previews nor rejected choices persist")

	career.stats.kills = 10
	check(wardrobe.equip(1,career,hero) and wardrobe.equipped == 1,"Ten kills unlock Sunflower")
	check(not wardrobe.unlocked(2,career) and not wardrobe.unlocked(3,career),"Later rewards stay locked")
	career.stats.xp = career.LEVEL_XP
	check(wardrobe.unlocked(2,career) and not wardrobe.unlocked(3,career),"Level two unlocks Night Shift")
	career.stats.wins = 1
	check(wardrobe.unlocked(3,career),"Win a district to unlock District Queen")
	for i in range(1,wardrobe.OUTFITS.size()):
		wardrobe.preview(i,hero)
		art.pose(hero,1,1,0,0)
		check(head.get_node("Headwear").get_child_count() > 0,"Headwear follows the animated head")
		check(grip.material_override == chest.material_override and prop.visible,"Match sleeves and preserve gear")
		check(chest.material_override.get_shader_parameter("cloth") == Color(wardrobe.OUTFITS[i].tint),"Match the swatch")
	check(wardrobe.equipped == 1,"Trying on other looks keeps the equipped outfit")
	var restored = wardrobe.get_script().new()
	restored.open(path,career,hero)
	check(restored.equipped == 1 and head.has_node("Headwear"),"Restore the equipped outfit, not the preview")
	check(restored.equip(0,career,hero) and not head.has_node("Headwear"),"Take off accessories")
	check(chest.material_override == null and grip.material_override == null,"Recover the original Blender paint")

	var file := ConfigFile.new()
	file.set_value("wardrobe","equipped",-1)
	file.save(path)
	var before := FileAccess.get_sha256(path)
	restored.open(path,career,hero)
	check(restored.save_error and restored.equipped == 0,"Fall back to classic for invalid saves")
	restored.equip(2,career,hero)
	check(FileAccess.get_sha256(path) == before,"Never overwrite a rejected save")
	DirAccess.remove_absolute(path)
	print("Wardrobe checks: ", "failed" if failed else "passed")
	quit(1 if failed else 0)
