extends RefCounted

# Weather runs on simulation time and never consumes spawn or loot randomness.
var rng := RandomNumberGenerator.new()
var moon: DirectionalLight3D
var lightning: DirectionalLight3D
var sky_bolt := preload("res://sky_bolt.gd").new()
var rain_time := 0.0
var active_strike := 0
var moon_energy: float
var intensity := 0.0
var flash := 0.0
var flashes_enabled := true
var _bolt := 0.0
var elapsed := 0.0
var duration := 0.0
var strike_at := 0.0
var thunder_in := 0.0
var power_cut := false
# Holds the power off between storms until the wave ends or Granny repairs the grid.
var blackout := false
var outage_end := 0.0
var thunder: AudioStreamPlayer
var rain_sound: AudioStreamPlayer

func setup(light: DirectionalLight3D, camera: Camera3D):
	moon = light
	moon_energy = light.light_energy
	lightning = DirectionalLight3D.new()
	lightning.name = "Lightning"
	lightning.visible = false
	lightning.light_color = Color("c6deff")
	lightning.shadow_enabled = true
	lightning.directional_shadow_max_distance = moon.directional_shadow_max_distance
	moon.get_parent().add_child(lightning)
	moon.get_parent().add_child(sky_bolt)
	sky_bolt.setup(camera)
	rng.randomize()

func reset(district):
	rain_time = 0.0
	active_strike = 0
	if district:
		district.wet_paving(0.0,0.0)
	if power_cut:
		district.set_power(true)
	power_cut = false
	blackout = false
	intensity = 0.0
	_bolt = 0.0
	_update_light()
	thunder_in = 0.0
	silence()
	_schedule(rng.randf_range(5.0,8.0))

func _schedule(wait: float):
	elapsed = -wait
	duration = rng.randf_range(15.0,19.0)
	strike_at = rng.randf_range(3.2,4.5)
	outage_end = strike_at + rng.randf_range(4.5,7.0)

func step(dt: float, district, muted: bool, title_view := false):
	elapsed += dt
	rain_time += dt
	intensity = smoothstep(0.0,3.0,elapsed)*smoothstep(0.0,3.5,duration-elapsed)
	district.wet_paving(rain_time,intensity)
	if elapsed <= 0.0:
		_set_outage(blackout,district)
		return
	if rain_sound and not muted:
		if intensity > 0.0:
			rain_sound.volume_db = lerpf(-45.0,-11.0,sqrt(intensity))
			if not rain_sound.playing:
				rain_sound.play()
		else:
			rain_sound.stop()

	# One nearby strike trips the grid. A second, more distant one lights the recovery.
	var age = elapsed - strike_at
	var distant = elapsed - (duration-4.1)
	_bolt = _pulse(age) + 0.55*_pulse(distant)
	# A fixed bearing per bolt keeps its shadows still as the light fades.
	if _bolt > 0.0:
		lightning.rotation_degrees = Vector3(-32,-64,0) if distant < 0 else Vector3(-39,158,0)
		var strike = 1 if distant < 0 else 2
		if active_strike != strike:
			active_strike = strike
			sky_bolt.strike(distant >= 0,title_view)
	else:
		active_strike = 0
	_update_light()
	if age >= 0.0 and age < dt:
		thunder_in = rng.randf_range(0.55,1.05)
	elif distant >= 0.0 and distant < dt:
		thunder_in = rng.randf_range(1.3,1.9)
	if thunder_in > 0.0:
		thunder_in -= dt
		if thunder_in <= 0.0 and thunder and not muted:
			thunder.volume_db = -6.0 if distant >= 0 else 0.0
			thunder.play()

	_set_outage(blackout or (age >= 0.26 and elapsed < outage_end),district)
	if elapsed >= duration:
		_schedule(rng.randf_range(9.0,16.0))

func _set_outage(outage: bool, district):
	if outage != power_cut:
		power_cut = outage
		district.set_power(not outage)

func end_outage():
	outage_end = elapsed
	blackout = false

func set_flashes(enabled: bool):
	flashes_enabled = enabled
	# A paused strike must change immediately without advancing simulation time.
	_update_light()

func _update_light():
	flash = _bolt if flashes_enabled else 0.0
	sky_bolt.illuminate(flash)
	moon.light_energy = moon_energy*(1.0-0.18*intensity) + flash*0.4
	lightning.visible = flash > 0.0
	lightning.light_energy = flash*1.95

func _pulse(age: float):
	# A brief blue-white wash of the actual scenery, not a full-screen overlay.
	return smoothstep(0.0,0.055,age)*(1.0-smoothstep(0.055,0.55,age))

func pause(paused: bool):
	if thunder:
		thunder.stream_paused = paused
		rain_sound.stream_paused = paused

func silence():
	if thunder:
		thunder.stop()
		rain_sound.stop()
		pause(false)

func setup_audio(parent):
	thunder = _voice(parent,false)
	rain_sound = _voice(parent,true)

func _voice(parent, rain: bool):
	var noise := RandomNumberGenerator.new()
	noise.seed = 187 if rain else 927
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = 22050
	var frames = clip.mix_rate * (2 if rain else 3)
	var data := PackedByteArray()
	data.resize(frames*2)
	var low := 0.0
	var mid := 0.0
	for i in frames:
		var t = float(i)/clip.mix_rate
		var white = noise.randf_range(-1.0,1.0)
		mid = lerpf(mid,white,0.34)
		low = lerpf(low,mid,0.029)
		var sample = (mid-low)*0.32
		if not rain:
			# A sharp crack gives way to softer, overlapping rolls of bass.
			var crack = (white*0.28+mid)*exp(-t*15.0)
			var rolls = 0.55 + 0.24*cos(t*8.6) + 0.18*cos(t*14.3)
			var rumble = 3.9*low + 0.16*sin(TAU*(44.0*t-2.5*t*t))
			sample = (crack + rumble*rolls)*minf(1.0,t*150.0)*pow(1.0-t/3.0,1.6)
		data.encode_s16(i*2,clampi(int(sample*26500),-32768,32767))
	clip.data = data
	if rain:
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_end = frames
	var player := AudioStreamPlayer.new()
	player.stream = clip
	parent.add_child(player)
	return player
