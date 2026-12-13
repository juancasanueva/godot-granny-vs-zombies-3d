extends RefCounted

# Mobile and Compatibility store GeometryInstance3D.transparency but ignore it
# when drawing. Keep it as the sight-line state and the native Forward+ path.
static var native := RenderingServer.get_current_rendering_method() == "forward_plus"
const SURFACES = &"_foreground_surfaces"
const PAINT = &"_foreground_paint"

static func apply(part: GeometryInstance3D, fade: float):
	if part.transparency == fade or (fade > 0. and is_equal_approx(part.transparency,fade)):
		return
	part.transparency = fade
	if native:
		return
	if part is Label3D:
		part.modulate.a = 1.0-fade
		part.outline_modulate.a = 1.0-fade
	elif part is MeshInstance3D:
		_mesh(part,fade)

static func translucent(source: BaseMaterial3D, fade: float) -> BaseMaterial3D:
	var copy = source.duplicate() if source else StandardMaterial3D.new()
	copy.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	copy.albedo_color.a *= 1.0-fade
	return copy

# GLB meshes are shared. Keep overrides local and reuse each copy as the
# camera moves, including smooth fades on lamp posts, wires and beach props.
static func _mesh(part: MeshInstance3D, fade: float):
	if not part.has_meta(SURFACES):
		var initial = []
		for i in part.mesh.get_surface_count():
			var source = part.get_active_material(i)
			initial.append({original=part.get_surface_override_material(i),
				copy=translucent(source,0.),alpha=source.albedo_color.a if source else 1.0})
		part.set_meta(SURFACES,initial)
	var slots = part.get_meta(SURFACES)
	for i in slots.size():
		var slot = slots[i]
		if fade == 0.:
			part.set_surface_override_material(i,slot.original)
		else:
			slot.copy.albedo_color.a = slot.alpha*(1.0-fade)
			if part.get_surface_override_material(i) != slot.copy:
				part.set_surface_override_material(i,slot.copy)

# A blackout replaces the glass even while a building is in front of Granny.
static func set_glass(part: MeshInstance3D, surface: int, glass: Material):
	if part.has_meta(SURFACES):
		var slots = part.get_meta(SURFACES)
		var slot = slots[surface]
		if slot.original == glass:
			return
		var source = glass if glass else part.mesh.surface_get_material(surface)
		slot.original = glass
		slot.alpha = source.albedo_color.a
		slot.copy = translucent(source,part.transparency)
		if part.transparency > 0.:
			glass = slot.copy
	part.set_surface_override_material(surface,glass)

# Fairground solids and MultiMesh bulbs share whole-object paints. They only
# have one blocked opacity, so one variant per paint keeps them batched.
var variants := {}

func attraction(part: GeometryInstance3D, blocked: bool):
	var fade = 0.87 if blocked else 0.
	if native or not part.material_override:
		apply(part,fade)
		return
	part.transparency = fade
	if blocked:
		var paint = part.material_override
		part.set_meta(PAINT,paint)
		if not variants.has(paint):
			variants[paint] = translucent(paint,fade)
		part.material_override = variants[paint]
	elif part.has_meta(PAINT):
		part.material_override = part.get_meta(PAINT)
		part.remove_meta(PAINT)

func sync_bulb(paint: BaseMaterial3D):
	if variants.has(paint):
		variants[paint].emission_enabled = paint.emission_enabled
		variants[paint].emission_energy_multiplier = paint.emission_energy_multiplier
