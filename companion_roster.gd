extends RefCounted

# Index 0 is solo; keep IDs stable across saves.
const NAMES = ["Solo", "Dog", "Cat", "Drone", "Medic"]
const TINTS = [Color("ff525f"), Color("ffbf30"), Color("58eda0"), Color("44caff"), Color("b580ff"), Color("ff79c7")]
const COST = [0,150,300]
var active := 0
var tiers := [1,1,1,1,1]
var colors := [0,0,0,0,0]

func restore(file: ConfigFile):
	var selected = file.get_value("companions","active",0)
	active = selected if selected is int and selected > 0 and selected < NAMES.size() else 0
	for id in range(1,NAMES.size()):
		var tier = file.get_value("companions","tier%d" % id,1)
		var color = file.get_value("companions","color%d" % id,0)
		tiers[id] = tier if tier is int and tier in [2,3] else 1
		colors[id] = color if color is int and color >= 0 and color < TINTS.size() else 0

func store(file: ConfigFile):
	if active:
		file.set_value("companions","active",active)
	for id in range(1,NAMES.size()):
		if tiers[id] > 1:
			file.set_value("companions","tier%d" % id,tiers[id])
		if colors[id]:
			file.set_value("companions","color%d" % id,colors[id])

func tint(id):
	return TINTS[colors[id]]

func buy(shop,id):
	var tier = tiers[id]
	if tier >= COST.size() or shop.cash < COST[tier]:
		return false
	shop.cash -= COST[tier]
	tiers[id] += 1
	shop.save()
	return true
