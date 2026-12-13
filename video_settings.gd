extends RefCounted

enum { LOW, MEDIUM, HIGH }

var ios := OS.has_feature("ios")
var viewport: Viewport
var environment: Environment
var weather
var shadow_range: float

func setup(game):
	viewport = game.get_viewport()
	environment = game.get_world_3d().environment
	weather = game.weather
	shadow_range = weather.moon.directional_shadow_max_distance

func apply(quality: int, flashes := true):
	# Keep the prototype on Low without changing the saved preference.
	if ios:
		quality = LOW
	viewport.msaa_3d = [Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][quality]
	environment.ssao_enabled = quality == HIGH
	environment.ssr_enabled = quality == HIGH
	environment.ssr_max_steps = 48
	environment.glow_enabled = quality != LOW
	for light in [weather.moon,weather.lightning]:
		light.shadow_enabled = quality != LOW
		light.directional_shadow_max_distance = shadow_range*0.75 if quality == MEDIUM else shadow_range
	weather.set_flashes(flashes)
