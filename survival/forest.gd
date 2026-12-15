extends RefCounted

# Preserve both possible supply caches, the east refuge and the bridge approach.
const BRACKEN = [
	Vector2(-5.3,-4.2),Vector2(-3.1,-3.3),Vector2(-4.9,-1.2),Vector2(-2.2,-.8),
	Vector2(-4.8,2.1),Vector2(-3.1,4.7),Vector2(-1.9,6.8),Vector2(-.5,-6.8),
	Vector2(2.8,-5.1),Vector2(3.9,-2.3),Vector2(5.5,.4),Vector2(3.1,3.8),
	Vector2(2.7,6.5),
]
const TREES = ["ForestSpruce","ForestAspen","ForestCedar"]
var origin: Vector2

func build(view,center):
	origin = center
	view._place("ForestTrail",center.x,center.y)
	for i in BRACKEN.size():
		var p = center+BRACKEN[i]
		var fern = view._place("ForestBracken",p.x,p.y,0,i*2.4)
		fern.scale *= .78+.11*(i%4)
		view.foliage.dress(fern,"Fern")

func fixture(view,base,prop):
	if prop.id=="cache":
		var chest = view._house_piece(base,"TrailChest")
		var pack = view._house_piece(base,"TrailPack")
		view._stories[prop.id] = pack
		view._cut(chest,prop.rect,.74,true)
		view._cut(pack,prop.rect,1.48,true)
		return
	if prop.kind=="Fir":
		# Vary the two banks of the trail without touching the layout RNG.
		var bank = roundi(prop.rect.get_center().x-origin.x)
		var species = absi(bank)+(1 if bank>0 else 0)
		var tree = view._house_piece(base,TREES[species%TREES.size()])
		tree.rotation.y = bank*2.4
		tree.scale.y = .93+.04*posmod(bank,5)
		view._facade(tree,base.position,false)
		var roots = view._house_piece(base,"ForestRoots")
		roots.rotation.y = tree.rotation.y
		view.shade(base,Vector3.UP*.026,2.66,2.46)
		return
	var shelter = view._house_piece(base,"CampShelter")
	var gear = view._house_piece(base,"CampGear")
	view._supplies[prop.id] = gear
	for piece in [shelter,gear]:
		view._cut(piece,prop.rect,piece.get_aabb().end.y,true)
	view.shade(base,Vector3.UP*.033,2.04,1.3)
	view.light(base,Vector3(.58,.68,.51),"ffad45",1.24,2.37)
