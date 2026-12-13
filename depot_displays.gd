extends RefCounted

const Missions = preload("res://missions.gd")
const Career = preload("res://career.gd")
const WOOD = "673c38"
const BRASS = "df9d49"
const GOLD = "ffbf32"
const RIM = "+ffe69c"

var highlights: Array[MeshInstance3D] = []
var cups: Array[Node3D] = []
var locks: Array[Node3D] = []

func select_mission(index: int, mission, career, endless_active: bool, second := false) -> bool:
	if endless_active or index < 0 or index >= mission.TITLES.size():
		return false
	if second:
		if index == mission.OFF or mission.choice in [index,mission.OFF]:
			return false
		mission.extra = mission.OFF if index == mission.extra else index
	else:
		if index == mission.OFF:
			mission.extra = mission.OFF
		elif index == mission.extra:
			mission.extra = mission.choice
		mission.choice = index
	refresh(mission,career,endless_active)
	return true

func refresh(mission, career, endless_active: bool):
	for i in highlights.size():
		highlights[i].visible = not endless_active and (mission.choice == i or (i == mission.extra and i != mission.OFF))
	for i in cups.size():
		var badge = career.BADGES[i]
		cups[i].visible = career.value(badge) >= badge.goal
		locks[i].visible = not cups[i].visible

func build_board(parent, art):
	highlights.clear()
	art.shade(parent,Vector3.UP*0.012,2.4,0.94)
	art.box(parent,Vector3(0,1.52,-0.05),Vector3(2.2,1.55,0.14),"bf7948")
	for side in [-1,1]:
		var x = side*1.1
		art.box(parent,Vector3(x,0.07,0),Vector3(0.23,0.14,0.88),"342238")
		art.box(parent,Vector3(x,1.2,0),Vector3(0.16,2.35,0.24),WOOD)
		art.box(parent,Vector3(x,0.3,0),Vector3(0.18,0.08,0.26),BRASS)
		for y in [0.74,2.3]:
			art.ball(parent,Vector3(x,y,0.17),Vector3(0.08,0.08,0.06),BRASS)
	for y in [0.74,2.3]:
		art.box(parent,Vector3(0,y,0),Vector3(2.41,0.14,0.31),WOOD)
		art.box(parent,Vector3(0,y+0.048,0.158),Vector3(2.36,0.025,0.012),"ae6740")
	art.box(parent,Vector3(0,2.44,0.1),Vector3(1.48,0.15,0.48),"225367")
	art.box(parent,Vector3(0,2.37,0.28),Vector3(1.34,0.07,0.15),"+fff4cc")
	art.light(parent,Vector3(0,2.13,0.47),"ffd395",1.3,2.3)
	for i in Missions.TITLES.size():
		var x = (i-1.5)*0.5 if i<4 else (i-5)*0.57
		var note = art.group(parent,Vector3(x,1.86 if i<4 else 1.18,0.04))
		note.scale.x = 0.78
		note.rotation.z = sin(i*4.0+1)*0.075
		var mark = art.box(note,Vector3.ZERO,Vector3(0.58,0.6,0.025),Missions.GLOW)
		mark.name = "Selected%d" % i
		mark.hide()
		highlights.append(mark)
		art.box(note,Vector3(0,0,0.02),Vector3(0.49,0.51,0.025),"ffe9b6" if i%2 else "fff5d7")
		art.ball(note,Vector3(0,0.21,0.064),Vector3.ONE*0.083,"d83049")
		for line in 2:
			art.box(note,Vector3(-line*0.05,-0.115-line*0.058,0.037),Vector3(0.36-line*0.1,0.023,0.009),"745455")
		_stamp(art,art.group(note,Vector3(0,0.055,0.045)),i)

func _stamp(art, stamp, index):
	match index:
		Missions.RESCUE:
			art.ball(stamp,Vector3.UP*0.052,Vector3(0.116,0.116,0.02),"276b81")
			art.ball(stamp,Vector3.DOWN*0.065,Vector3(0.23,0.097,0.02),"276b81")
		Missions.DEFEND:
			art.box(stamp,Vector3.DOWN*0.028,Vector3(0.24,0.15,0.018),"725283")
			for x in [-0.09,0,0.09]:
				art.box(stamp,Vector3(x,0.076,0),Vector3(0.06,0.06,0.018),"725283")
		Missions.SUPPLIES:
			art.box(stamp,Vector3.ZERO,Vector3(0.24,0.077,0.018),"d83049")
			art.box(stamp,Vector3.ZERO,Vector3(0.077,0.24,0.02),"d83049")
		Missions.POWER:
			for side in [-1,1]:
				art.box(stamp,Vector3(side*0.028,side*0.053,0),Vector3(0.072,0.17,0.02),"ca650c").rotation.z = -0.65
			art.box(stamp,Vector3.ZERO,Vector3(0.137,0.06,0.018),"ca650c")
		Missions.EXTRACTION:
			art.hoop(stamp,Vector3.ZERO,0.113,0.016,"237261").rotation.x = PI/2
			art.box(stamp,Vector3.ZERO,Vector3(0.13,0.035,0.017),"237261")
			for side in [-1,1]:
				art.box(stamp,Vector3(side*0.049,0,0),Vector3(0.034,0.136,0.019),"237261")
		Missions.ESCORT:
			for x in [-0.078,0.078]:
				art.ball(stamp,Vector3(x,0.061,0),Vector3(0.096,0.096,0.02),"277788")
				art.box(stamp,Vector3(x,-0.052,0),Vector3(0.12,0.11,0.02),"277788")
		Missions.OFF:
			for side in [-1,1]:
				art.box(stamp,Vector3.ZERO,Vector3(0.06,0.27,0.018),"624555").rotation.z = side*PI/4

func build_cabinet(parent, art):
	cups.clear()
	locks.clear()
	art.shade(parent,Vector3.UP*0.012,2.44,0.96)
	art.box(parent,Vector3(0,1.27,-0.34),Vector3(2.25,2.38,0.1),"182035")
	art.box(parent,Vector3(0,0.16,0),Vector3(2.4,0.32,0.87),"392238")
	art.box(parent,Vector3(0,2.46,0),Vector3(2.4,0.18,0.89),"392238")
	for side in [-1,1]:
		art.box(parent,Vector3(side*1.1,1.33,0),Vector3(0.14,2.21,0.78),WOOD)
		art.box(parent,Vector3(side*1.1,1.33,0.4),Vector3(0.065,2.21,0.053),BRASS)
	for y in [0.08,0.32,1.36,2.4]:
		art.box(parent,Vector3(0,y,0),Vector3(2.42,0.08,0.92),BRASS)
	for y in [0.36,1.4]:
		art.box(parent,Vector3(0,y+0.976,0.34),Vector3(2.02,0.045,0.086),RIM)
		art.light(parent,Vector3(0,y+0.69,0.41),"ffdb96",1.15,1.82)
	for i in Career.BADGES.size():
		var slot = art.group(parent,Vector3((i%4-1.5)*0.51,1.4-floorf(i/4.0)*1.04,0.04))
		art.box(slot,Vector3(0,0.48,-0.302),Vector3(0.474,0.92,0.058),"343056")
		art.box(slot,Vector3.UP*0.065,Vector3(0.36,0.13,0.34),"492c42")
		art.box(slot,Vector3(0,0.065,0.177),Vector3(0.235,0.058,0.024),BRASS)
		var lock = art.group(slot,Vector3.UP*0.38)
		lock.name = "Lock%d" % i
		art.hoop(lock,Vector3.UP*0.078,0.073,0.022,"8b92ae").rotation.x = PI/2
		art.box(lock,Vector3.ZERO,Vector3(0.24,0.18,0.085),"737692")
		art.ball(lock,Vector3(0,0,0.045),Vector3(0.05,0.085,0.02),"302846")
		locks.append(lock)
		var cup = art.group(slot,Vector3.UP*0.13)
		cup.name = "Cup%d" % i
		_cup(art,cup)
		cup.hide()
		cups.append(cup)

func _cup(art, cup):
	art.tube(cup,Vector3.UP*0.05,0.15,0.052,0.1,BRASS)
	art.tube(cup,Vector3.UP*0.17,0.045,0.036,0.16,GOLD)
	art.ball(cup,Vector3.UP*0.23,Vector3(0.14,0.11,0.14),RIM)
	art.tube(cup,Vector3.UP*0.4,0.056,0.146,0.29,GOLD)
	art.hoop(cup,Vector3.UP*0.55,0.147,0.02,RIM)
	art.tube(cup,Vector3.UP*0.551,0.13,0.13,0.012,"9f5718")
	for side in [-1,1]:
		var handle = art.hoop(cup,Vector3(side*0.143,0.425,0),0.078,0.019,GOLD)
		handle.rotation.x = PI/2
		handle.scale.z = 1.31
