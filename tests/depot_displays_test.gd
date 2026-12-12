extends SceneTree

var failed := false

func check(ok, rule):
	if not ok:
		push_error(rule)
		failed = true

func _initialize():
	call_deferred("run")

func run():
	var displays = preload("res://depot_displays.gd").new()
	var art = preload("res://shapes.gd").new()
	var mission = preload("res://missions.gd").new()
	var career = preload("res://career.gd").new()
	var board = art.group(root)
	var cabinet = art.group(root)
	displays.build_board(board,art)
	displays.build_cabinet(cabinet,art)
	displays.refresh(mission,career,false)
	var highlights = board.find_children("Selected*","MeshInstance3D",true,false)
	check(highlights.size() == mission.TITLES.size(),"Every contract has a physical highlight")
	for i in mission.TITLES.size():
		check(displays.select_mission(i,mission,career,false) and mission.choice == i,"Select contract %d" % i)
		for mark in highlights:
			check(mark.is_visible_in_tree() == (mark.name == "Selected%d" % i),"Only the chosen note glows")
	mission.choice = mission.RESCUE
	displays.refresh(mission,career,true)
	check(not displays.select_mission(mission.DEFEND,mission,career,true) and mission.choice == mission.RESCUE,
		"Endless disables selection without replacing the saved choice")
	for mark in highlights:
		check(not mark.is_visible_in_tree(),"Endless disables highlights")
	mission.choice = mission.POWER
	displays.refresh(mission,career,false)
	check(board.find_child("Selected%d" % mission.POWER,true,false).is_visible_in_tree(),"Reflect shortcut changes")

	var cups = cabinet.find_children("Cup*","Node3D",true,false)
	check(cups.size() == career.BADGES.size(),"One cup for every career badge")
	for cup in cups:
		check(not cup.is_visible_in_tree(),"Unfinished achievements have no trophy")
	career.stats.kills = 25
	career.stars.fill(3)
	displays.refresh(mission,career,false)
	for i in career.BADGES.size():
		var badge = career.BADGES[i]
		var earned = career.value(badge) >= badge.goal
		var cup = cabinet.find_child("Cup%d" % i,true,false)
		var lock = cabinet.find_child("Lock%d" % i,true,false)
		check(cup.is_visible_in_tree() == earned and lock.is_visible_in_tree() != earned,badge.title)
	board.free()
	cabinet.free()
	print("Depot displays: ", "FAILED" if failed else "OK")
	quit(1 if failed else 0)
