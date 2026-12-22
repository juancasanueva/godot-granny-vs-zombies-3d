extends RefCounted

# Synthesized firing sounds, one per gun. The chainsaw has its own motor loop.
const MIX_RATE = 22050
# Seconds, peak level.
const CLIPS = {
	1: [0.13,0.34],
	2: [0.2,0.36],
	3: [0.19,0.32],
	4: [0.075,0.27],
	5: [0.3,0.46],
	6: [0.17,0.27],
	8: [0.32,0.48],
	9: [0.5,0.44],
}

static func cue(id: int) -> String:
	return "shot%d" % id

static func setup(game):
	for id in CLIPS:
		var player := AudioStreamPlayer.new()
		player.stream = varied(clip(id))
		player.max_polyphony = 4
		game.add_child(player)
		game.sounds[cue(id)] = player

# Each playback gets its own pitch, so overlapping shots don't bend one another.
static func varied(sound: AudioStream) -> AudioStreamRandomizer:
	var stream := AudioStreamRandomizer.new()
	stream.add_stream(-1,sound)
	stream.random_pitch = 1.07
	stream.random_volume_offset_db = 1.0
	return stream

static func clip(id: int) -> AudioStreamWAV:
	var length := int(MIX_RATE*CLIPS[id][0])
	var noise := RandomNumberGenerator.new()
	noise.seed = 410+id
	var wave := PackedFloat32Array()
	wave.resize(length)
	var phase := 0.0
	var low := 0.0
	var lower := 0.0
	var peak := 0.0
	for i in length:
		var t := float(i)/MIX_RATE
		var white := noise.randf_range(-1.0,1.0)
		var value := 0.0
		match id:
			1: # Preserver: a jar lid popping.
				phase += _turn(190.0+900.0*exp(-t*38.0))
				value = sin(phase)*exp(-t*24.0) + 0.45*white*exp(-t*240.0)
			2: # Sherbet: a cold glass chime with a puff of frost.
				low = lerpf(low,white,0.35)
				value = (sin(TAU*1760.0*t)+0.6*sin(TAU*2637.0*t)+0.35*sin(TAU*3951.0*t))*exp(-t*17.0)
				value += 0.9*(white-low)*exp(-t*42.0)
			3: # Honeycomb: three quick buzzing plucks, one per shot.
				for pluck in 3:
					var u := t-pluck*0.028
					if u > 0.0:
						var turn: float = TAU*[392.0,494.0,587.0][pluck]*u
						value += (sin(turn)+0.5*sin(turn*2.0)+0.33*sin(turn*3.0))*exp(-u*30.0)*minf(u*900.0,1.0)
			4: # Blueberry Blitz: a tiny blip that leaves room for the next one.
				phase += _turn(520.0+700.0*exp(-t*55.0))
				value = (sin(phase)+0.25*sin(phase*3.0))*exp(-t*40.0)
			5: # Pepper Pop: a saturated thump with a crackling edge.
				phase += _turn(58.0+260.0*exp(-t*20.0))
				low = lerpf(low,white,0.3)
				value = tanh(2.4*sin(phase))*exp(-t*11.0) + 1.5*low*exp(-t*18.0)
			6: # Lime Zest: a sharp falling zing.
				phase += _turn(420.0+2600.0*exp(-t*20.0))
				value = (sin(phase)+0.3*sin(phase*2.0))*exp(-t*17.0)
			8: # Melon Bomb: a hollow launch tube.
				phase += _turn(92.0+210.0*exp(-t*13.0))
				low = lerpf(low,white,0.12)
				value = (sin(phase)+0.5*sin(phase*2.01)+0.22*sin(phase*3.02))*exp(-t*10.0) + 2.4*low*exp(-t*26.0)
			9: # Fizz Rocket: a rising whoosh of soda over the motor.
				var rise := t/CLIPS[id][0] as float
				phase += _turn(110.0+280.0*rise)
				low = lerpf(low,white,0.12+0.5*rise)
				lower = lerpf(lower,low,0.05)
				value = (2.2*(low-lower) + 0.55*tanh(2.0*sin(phase)))*minf(t*28.0,1.0)*exp(-t*4.5)
		# A short fade at both ends keeps the speaker from clicking.
		value *= minf(t*900.0,1.0)*minf((length-1-i)/(length*0.2),1.0)
		wave[i] = value
		peak = maxf(peak,absf(value))
	var data := PackedByteArray()
	data.resize(length*2)
	for i in length:
		data.encode_s16(i*2,int(wave[i]/peak*CLIPS[id][1]*32767.0))
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = MIX_RATE
	sound.data = data
	return sound

static func _turn(frequency: float) -> float:
	return TAU*frequency/MIX_RATE
