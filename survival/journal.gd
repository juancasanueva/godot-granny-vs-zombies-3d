extends RefCounted

# A checkpoint belongs to its run, never to the career profile. The suspension
# holds two independent snapshots, including any items still out on the ground.
const VERSION = 1
var prefix: String
var profile := {"extractions":0,"best":0.0,"longest":0.0,"last":"","badges":{},
	"kinds":{},"outfits":{"Nightfall":true},"outfit":"Nightfall"}

func _init(path := "user://ravenwood"):
	prefix = path
	var stored = _read(".profile")
	if _matches(stored,profile):
		profile = stored

func _matches(value,example: Dictionary) -> bool:
	if not value is Dictionary:
		return false
	for key in example:
		if not value.has(key) or typeof(value[key]) != typeof(example[key]):
			return false
	return true

func _read(suffix: String) -> Dictionary:
	var path = prefix+suffix
	if not FileAccess.file_exists(path):
		return {}
	var file = FileAccess.open(path,FileAccess.READ)
	if not file or file.get_length()<40 or file.get_length()>8388608:
		return {}
	if file.get_32()!=VERSION:
		return {}
	var digest = file.get_buffer(32)
	var bytes = file.get_buffer(file.get_length()-36)
	if _hash(bytes)!=digest:
		return {}
	# No object deserialization: snapshots consist of data, not scene nodes.
	var value = bytes_to_var(bytes)
	return value if value is Dictionary else {}

func _hash(bytes):
	var context = HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(bytes)
	return context.finish()

func _write(suffix: String, data: Dictionary) -> bool:
	var file = FileAccess.open(prefix+suffix+".tmp",FileAccess.WRITE)
	if not file:
		return false
	var bytes = var_to_bytes(data)
	file.store_32(VERSION)
	file.store_buffer(_hash(bytes))
	file.store_buffer(bytes)
	file.close()
	# Don't replace the previous save on a short write.
	if _read(suffix+".tmp")!=data:
		return false
	return DirAccess.rename_absolute(prefix+suffix+".tmp",prefix+suffix)==OK

func _live(run) -> bool:
	return _matches(run,{run_seed=0,hard=false,pos=Vector2.ZERO,health=0.0,time=0.0,
		enemies=[],sounds=[],doors={},bag={},countdown=0.0,won=false,stash={},loot={},drops={}}) \
		and run.pos.is_finite() and run.health>0 and not run.won

func _valid(run,checkpoint) -> bool:
	if not _live(run) or not checkpoint is Dictionary:
		return false
	if run.hard:
		return checkpoint.is_empty()
	return _live(checkpoint) and not checkpoint.hard and checkpoint.run_seed==run.run_seed

func suspend(run,checkpoint) -> bool:
	return _valid(run,checkpoint) and _write(".run",{current=run,checkpoint=checkpoint})

func read_run() -> Dictionary:
	var saved = _read(".run")
	if not _valid(saved.get("current"),saved.get("checkpoint")):
		return {}
	return saved

func consume() -> bool:
	return not read_run().is_empty() and DirAccess.remove_absolute(prefix+".run")==OK

func cycle_outfit() -> bool:
	var names = profile.outfits.keys()
	if names.size()<2:
		return true
	var changed = profile.duplicate(true)
	changed.outfit = names[(names.find(profile.outfit)+1)%names.size()]
	if not _write(".profile",changed):
		return false
	profile = changed
	return true

func record(run) -> bool:
	var result = profile.duplicate(true)
	result.kinds.merge(run.discovered)
	result.longest = maxf(result.longest,run.distance)
	var identity = str(run.run_seed)+":"+str(run.time)
	if run.won and result.last!=identity:
		result.last = identity
		result.extractions += 1
		result.best = minf(result.best,run.time) if result.best else run.time
		result.badges["Last flight"] = true
		result.outfits["Rescue red"] = true
		if run.detected == 0:
			result.badges["Ghost"] = true
		if run.hard:
			result.badges["No second chances"] = true
		if run.stories.size()>=3:
			result.badges["Good neighbor"] = true
	if not _write(".profile",result):
		return false
	profile = result
	return true
