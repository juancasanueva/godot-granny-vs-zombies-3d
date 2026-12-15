extends RefCounted

const Actions = preload("res://survival/actions.gd")
const PARTS = {
	"survivor":["RescueCase","StrandedSurvivor"], "cat":["TravelBasket","Mittens"],
	"diary":["WritersDesk","OpenDiary"], "origin":["LabCabinet","OutbreakFiles"],
}
const INK := Color("10162b")
const GOLD := Color("ffd16b")

var badges := {}

func fixture(view,base,prop):
	# The lower piece still blocks the original footprint after the encounter.
	var stand = view._house_piece(base,PARTS[prop.id][0])
	var item = view._house_piece(base,PARTS[prop.id][1])
	for piece in [stand,item]:
		view._cut(piece,prop.rect,piece.get_aabb().end.y,true)
	view._stories[prop.id] = item
	view.shade(base,Vector3.UP*.031,1.9,1.31)
	view.light(item,Vector3(.58,1.98,.92),"ffda9e",1.82,3.8)

func markers(stories):
	# The forest and industrial kits register their own pickups in this same set.
	var pin := _pin()
	var ids := Actions.STORIES.keys()
	for id in stories:
		var badge := Label3D.new()
		badge.name = "StoryMarker"
		badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		badge.no_depth_test = true
		badge.font_size = 64
		badge.pixel_size = .008
		badge.outline_size = 4
		badge.outline_modulate = INK
		badge.modulate = INK
		badge.text = str(ids.find(id)+1)
		badge.position.y = 3.05
		stories[id].get_parent().add_child(badge)
		var back := MeshInstance3D.new()
		back.mesh = pin
		back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		badge.add_child(back)
		badges[id] = badge

func _pin() -> ImmediateMesh:
	var ink := StandardMaterial3D.new()
	ink.vertex_color_use_as_albedo = true
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	ink.no_depth_test = true
	ink.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.render_priority = -2
	var pin := ImmediateMesh.new()
	pin.surface_begin(Mesh.PRIMITIVE_TRIANGLES,ink)
	for rim in [true,false]:
		var radius := .404 if rim else .35
		pin.surface_set_color(INK if rim else GOLD)
		for p in [Vector3(-.25,-.2,0),Vector3(0,-.64,0),Vector3(.25,-.2,0)]:
			pin.surface_add_vertex(p*(1.0 if rim else .82))
		for i in 32:
			pin.surface_add_vertex(Vector3.ZERO)
			for j in [i,i+1]:
				pin.surface_add_vertex(Vector3.RIGHT.rotated(Vector3.BACK,TAU*j/32.)*radius)
	pin.surface_end()
	return pin

func sync(stories,s,player: Vector3,camera: Vector3):
	var view := Vector2(camera.x-player.x,camera.z-player.z)
	var right := view.normalized().orthogonal()
	for id in stories:
		var badge: Label3D = badges[id]
		badge.visible = not s.get("stories",{}).has(id)
		stories[id].visible = badge.visible
		if not badge.visible:
			continue
		badge.position = Vector3.UP*(3.05+.084*sin(s.time*2.7))
		# Nudge a foreground badge off Granny's silhouette rather than obscuring her.
		var delta: Vector3 = badge.get_parent().position+badge.position-player
		var offset := Vector2(delta.x,delta.z)
		var t := offset.dot(view)/maxf(view.length_squared(),.001)
		var across := offset.dot(right)
		var height := delta.y-t*(camera.y-player.y)
		if absf(across)<1.08 and height>-.54 and height<2.66:
			var shift := right*((1.08 if across>=0 else -1.08)-across)
			badge.position += Vector3(shift.x,0,shift.y)
