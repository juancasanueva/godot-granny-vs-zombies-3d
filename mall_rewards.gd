extends RefCounted

# Both sides of the concourse have a snack and a drink within reach.
const STANDS = [Vector2(9,-6.5),Vector2(22,-27),Vector2(42,-27),
	Vector2(56,-27),Vector2(21,-37.5),Vector2(6,-37.5)]
var targets := []

func build(map,stores,walls):
	var kit = preload("res://models/block/mall_kiosks.glb").instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		map.models[part.name] = part.mesh
		part.mesh.surface_get_material(0).vertex_color_use_as_albedo = true
	kit.free()
	for store in stores:
		var at = store.gift
		var gift = map._place("MallGift",at.x,at.y,map.elevation(at)+0.04)
		targets.append({node=gift,sign=null,used=false,title="OPEN GIFT • $10",kind="Cash",value=10})
	for side in [-1,1]:
		for i in STANDS.size():
			var p = STANDS[i]*Vector2(side,1)
			var snack = (i%2 == 0) == (side > 0)
			var name = "Popcorn" if snack else "Soda"
			var stand = map._place(name,p.x,p.y,map.elevation(p))
			var sign_label = map.mall.neon(stand,Vector3(0,2.65,.91),name.to_upper(),.55,
				"ffcf54" if snack else "4affef")
			map.mall.watch(stand,stand.transform*stand.get_aabb())
			walls.append(Rect2(p-Vector2(1.95,1.15),Vector2(3.9,2.3)))
			targets.append({node=stand,sign=sign_label,used=false,name=name.to_upper(),
				title="POPCORN • +15 HP" if snack else "SODA • RECHARGE BURST",
				kind="Medkit" if snack else "Jam",value=15 if snack else 0})

func nearby(pos: Vector3) -> Dictionary:
	for t in targets:
		if t.used:
			continue
		var delta = pos-t.node.position
		if t.sign:
			if absf(delta.x)>1.65 or delta.z<1.0 or delta.z>2.65:
				continue
		elif delta.length_squared()>1.5*1.5:
			continue
		return {room=self,action=t,title=t.title}
	return {}

func use(game,t):
	t.used = true
	if t.sign:
		t.sign.text = "SOLD OUT"
	else:
		t.node.hide()
	game.sound("unbox")
	game.loot._spawn(game,t.node.position+Vector3.UP*.8,game.hero.position,t.kind,t.value)

func reset():
	for t in targets:
		t.used = false
		if t.sign:
			t.sign.text = t.name
		else:
			t.node.show()
