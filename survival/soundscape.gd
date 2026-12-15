extends Node

# The night bed and the score keep their own transport through the opening
# broadcast. Nothing here issues sound events to the patrol simulation.
var music: AudioStreamPlayer
var wind: AudioStreamPlayer
var rotor: AudioStreamPlayer
var growl: AudioStreamPlayer
var scream: AudioStreamPlayer
var pulse: AudioStreamPlayer
var radio: AudioStreamPlayer
var alarm: AudioStreamPlayer
var siren: AudioStreamPlayer
var pressure := 0.0
var quiet := false

func _voice(clip, bus, volume: float, pitch := 1.0) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = clip
	player.bus = bus
	player.volume_db = volume
	player.pitch_scale = pitch
	add_child(player)
	return player

func setup(game):
	var buses = game.settings.audio.buses
	music = _voice(_nocturne(),buses.music,-7)
	wind = _voice(game.mix.NIGHT,buses.ambience,-16,.62)
	rotor = _voice(game.mix.ROTOR,buses.ambience,-32)
	growl = _voice(game.mix.VOICES[0],buses.voices,-6,.82)
	scream = _voice(game.mix.VOICES[14],buses.voices,-5,1.12)
	pulse = _voice(_heartbeat(),buses.music,-80)
	radio = _voice(_signal(true),buses.effects,-12)
	alarm = _voice(_signal(false),buses.effects,-8)
	siren = _voice(_siren(),buses.effects,-8)
	for layer in [music,wind,pulse]:
		layer.play()
	pause_audio(false,game.muted)

func reset_audio():
	for cue in [growl,scream,rotor,radio,alarm,siren]:
		cue.stop()
	pressure = 0.0
	pulse.volume_db = -80
	wind.volume_db = -16

func pause_audio(paused: bool, muted: bool):
	quiet = muted or paused
	for player in get_children():
		player.stream_paused = quiet

func audio(r, dt: float):
	var s = r.s
	if dt == 0:
		reset_audio()
	if quiet:
		return
	if dt > 0:
		if s.scream == s.time:
			scream.play()
		elif s.growl == s.time:
			growl.play()
		if s.hit_at == s.time:
			r.game.sound("hurt")
		_diversions(s)
	var closing: bool = s.countdown >= 0
	if closing:
		var distance: float = s.pos.distance_to(r.town.sites.board.p)
		var approach := 1.0-smoothstep(0.0,90.0,s.countdown)
		rotor.volume_db = lerpf(-36,-12,approach)-minf(32,distance*.68)
		rotor.pitch_scale = lerpf(.76,1.05,approach)
		if not rotor.playing:
			rotor.play()
	elif rotor.playing:
		rotor.stop()
	var urgency := 0.35 if closing else 0.0
	for e in s.enemies:
		urgency = maxf(urgency,1.0 if e.confirmed else e.awareness*.65)
	pressure = move_toward(pressure,urgency,dt*(1.9 if urgency>pressure else .4))
	pulse.volume_linear = pressure*.42
	pulse.pitch_scale = .82+pressure*.65
	wind.volume_linear = .14+.04*sin(s.time*.53)-.08*pressure

func _diversions(s):
	for cue in s.rings:
		if cue.time != s.time or cue.get("kind","") not in ["Radio","Alarm clock","alarm"]:
			continue
		var distance: float = cue.p.distance_to(s.pos)
		if distance <= cue.radius:
			var voice = {"Radio":radio,"Alarm clock":alarm,"alarm":siren}[cue.kind]
			voice.volume_db = -6.0-distance*1.35
			voice.play()
	if radio.playing:
		for pile in s.drops.values():
			if pile.playing and pile.items[0]=="Radio":
				return
		radio.stop()

# An original eight-bar music-box phrase over slow, detuned open fifths.
# Notes wrap into the next repeat so the echoes aren't cut at the loop point.
const RATE := 11025
static var theme: AudioStreamWAV

func _nocturne() -> AudioStreamWAV:
	if theme:
		return theme
	var samples := PackedFloat32Array()
	samples.resize(24*RATE)
	var notes := [587.33,440.,349.23,329.63,523.25,392.,293.66,277.18]
	for bar in 8:
		var bass: float = [73.416,58.27,65.406,55.0][bar%4]
		var start := 3.0*bar
		_note(samples,start,4.5,bass,.22)
		_note(samples,start+.1,4.0,bass*1.502,.1)
		_note(samples,start,2.1,notes[bar],.17,true)
		_note(samples,start+.56,2.1,notes[bar],.05,true)
		if bar%2 == 0:
			_note(samples,start+1.875,1.8,notes[bar+1]*.5,.18,true)
	theme = _loop(samples)
	return theme

func _note(samples: PackedFloat32Array, start: float, duration: float, hz: float, level: float, bell := false):
	var offset := int(start*RATE)
	var count := int(duration*RATE)
	for i in count:
		var t := float(i)/count
		var phase := TAU*hz*duration*t
		var value := sin(phase)
		if bell:
			value += .24*sin(phase*2.013)*exp(-9*t)
			value *= minf(1,90*t)*exp(-5*t)*(1-t)
		else:
			value *= sin(PI*t)
		samples[(i+offset)%samples.size()] += level*value

func _heartbeat():
	var samples := PackedFloat32Array()
	samples.resize(int(.8*RATE))
	_note(samples,0,.2,82,.6,true)
	_note(samples,.17,.24,69,.45,true)
	return _loop(samples)

func _signal(distress: bool):
	var samples := PackedFloat32Array()
	samples.resize(2*RATE)
	if distress:
		var t := 0.0
		for duration in [.1,.1,.1,.26,.26,.26,.1,.1,.1]:
			_note(samples,t,duration,702,.34)
			t += duration+.05
	else:
		for i in 7:
			_note(samples,i*.13,.5,1190 if i%2 else 1480,.56,true)
	var clip = _loop(samples)
	clip.loop_mode = AudioStreamWAV.LOOP_DISABLED
	return clip

func _siren():
	var samples := PackedFloat32Array()
	samples.resize(3*RATE)
	for i in samples.size():
		var t := fmod(float(i)/RATE,.5)
		var phase := TAU*(650*t + 710*t*t)
		var envelope := minf(1,80*t)*(1-smoothstep(.35,.44,t))
		samples[i] = envelope*(.42*sin(phase)+.12*sin(2*phase))
	var clip = _loop(samples)
	clip.loop_mode = AudioStreamWAV.LOOP_DISABLED
	return clip

func _loop(samples: PackedFloat32Array) -> AudioStreamWAV:
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	var data := PackedByteArray()
	data.resize(samples.size()*2)
	for i in samples.size():
		data.encode_s16(i*2,clampi(int(samples[i]*32000),-32768,32767))
	clip.data = data
	clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
	clip.loop_end = samples.size()
	return clip
