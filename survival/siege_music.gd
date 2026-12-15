extends "res://survival/soundscape.gd"

# Two sample-aligned stems: a bowed ostinato and a horn response with timpani.
# Keep both running so an approaching rescue can bring in the second mid-bar.
static var stems := []
var strings: AudioStreamPlayer
var brass: AudioStreamPlayer
var strike: AudioStreamPlayer

func begin(game, fresh: bool):
	if stems.is_empty():
		_compose()
	var buses = game.settings.audio.buses
	strings = _voice(stems[0],buses.music,-7)
	brass = _voice(stems[1],buses.music,-30)
	strings.play()
	brass.play()
	if game.weather.thunder:
		strike = _voice(game.weather.thunder.stream,buses.ambience,0)
		if fresh and not game.muted:
			strike.play()
	pause_audio(false,game.muted)

func swell(seconds: float):
	var rise := 1.0-smoothstep(0,90,seconds)
	strings.volume_db = -7+rise*3
	brass.volume_db = -30+rise*21+5*(1.0-smoothstep(0,15,seconds))

func stop():
	for player in get_children():
		player.stop()

func _compose():
	var low := PackedFloat32Array()
	var high := PackedFloat32Array()
	low.resize(int(6.4*RATE))
	high.resize(low.size())
	for bar in 4:
		var start := 1.6*bar
		var root: float = [73.416,58.27,49.,55.][bar]
		_note(low,start,1.9,root,.24)
		_note(low,start,1.9,root*1.501,.13)
		for i in 8:
			var hz: float = root*[2,3,4,3,2,4,3,4][i]
			_bow(low,start+i*.2,.19,hz,.21 if i%2==0 else .13)
			if i in [0,3,6]:
				_note(low,start+i*.2,.43,root,.35,true)
			if i in [0,3,5,7]:
				_note(high,start+i*.2,.44,root*.8,.48,true)
		var call: float = [440.,349.23,293.66,329.63][bar]
		_bow(high,start,.54,call*.5,.34)
		_bow(high,start+.6,.27,call*.5,.23)
		_bow(high,start+.9,.84,call,.26)
		_bow(high,start+.9,.84,root*4,.18)
	stems = [_loop(low),_loop(high)]

func _bow(samples: PackedFloat32Array, start: float, length: float, hz: float, gain: float):
	var offset := int(start*RATE)
	var count := int(length*RATE)
	for i in count:
		var t := float(i)/count
		var phase := TAU*hz*length*t+.08*sin(31*length*t)
		var chord := .5*sin(phase)+.35*sin(phase*1.006)+.24*sin(phase*2)+.18*sin(phase*3)
		var envelope := minf(1,10*t)*(1-smoothstep(.55,1,t))
		samples[(i+offset)%samples.size()] += gain*chord*envelope
