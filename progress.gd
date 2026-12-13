extends RefCounted

# Settings and control bindings are deliberately outside the progress profile.
const FILES = ["armory.cfg","career.cfg","endless.cfg","wardrobe.cfg"]
const STAGING = ".granny-reset-pending"
var folder := ""

func open(game, path: String):
	folder = path
	var dir = DirAccess.open(folder)
	# If the game closed before all four files were staged, undo the move.
	if dir and dir.dir_exists(STAGING) and not dir.is_link(STAGING):
		if not _restore(dir):
			push_warning("Some progress files could not be restored from "+STAGING)
	for id in game.armory.gear_tiers:
		var prop = game.hero.get_node("Body/Chest/Grip").get_node(NodePath(game.art.PROPS[id-1]))
		prop.material_overlay = null
		game.hud.refresh_finish(id,null)
	game.armory = game.armory.get_script().new()
	game.career = game.career.get_script().new()
	game.endless = game.endless.get_script().new()
	game.armory.open(folder.path_join("armory.cfg"))
	game.career.open(folder.path_join("career.cfg"))
	game.endless.open(folder.path_join("endless.cfg"))
	game.stations.wardrobe.open(folder.path_join("wardrobe.cfg"),game.career,game.hero)
	for id in game.armory.gear_tiers:
		game.apply_finish(id)
	game.art.equip(game.hero,game.armory.current())
	game.stations.refresh(game)

func _restore(dir):
	var restored = true
	for file in FILES:
		var staged = STAGING.path_join(file)
		if dir.file_exists(staged):
			if dir.is_link(staged) or dir.file_exists(file) or dir.dir_exists(file) or dir.rename(staged,file) != OK:
				restored = false
	return restored and dir.remove(STAGING) == OK

func reset(game) -> String:
	if game.mode != "title" or folder.is_empty():
		return "Reset unavailable. Return to the title screen."
	var dir = DirAccess.open(folder)
	var discard = ".granny-reset-%d" % OS.get_process_id()
	if not dir or dir.dir_exists(discard) or dir.file_exists(discard) or dir.make_dir(STAGING) != OK:
		return "Could not start reset. Check your save folder."
	# Move first, then commit with one directory rename. Never delete a live save.
	var ready = true
	for file in FILES:
		if dir.is_link(file) or dir.dir_exists(file) or (dir.file_exists(file) and dir.rename(file,STAGING.path_join(file)) != OK):
			ready = false
			break
	if not ready or dir.rename(STAGING,discard) != OK:
		if not _restore(dir):
			return "Reset interrupted. Check the pending files in your save folder."
		return "Could not reset. Your progress is unchanged."

	game.level = 0
	game.mission.choice = game.mission.RESCUE
	game.mission.extra = game.mission.OFF
	game.stations.vending.clear()
	open(game,folder)
	for file in FILES:
		var staged = discard.path_join(file)
		if dir.file_exists(staged):
			dir.remove(staged)
	if dir.remove(discard) != OK:
		return "Progress reset, but old files remain in the save folder."
	return "Progress reset. You have $200 and the Preserver."
