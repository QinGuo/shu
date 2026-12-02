extends "res://scripts/formation_skirmish/formation_audio.gd"

const STONE_STEP := preload("res://assets/audio/bridge/stone-step.wav")
const SABER := preload("res://assets/audio/bridge/saber.wav")
const CLUB := preload("res://assets/audio/bridge/club.wav")
const WICKER := preload("res://assets/audio/bridge/wicker.wav")
const SPILL := preload("res://assets/audio/bridge/spill.wav")
const RIVER := preload("res://assets/audio/bridge/river.wav")
const RIVER_LEVEL := -20.5
const RIVER_UNDER_CONTACT := -32.0

var _river: AudioStreamPlayer
var _wicker: AudioStreamPlayer
var _duck_remaining := 0.0
var _user_paused := false
var _reviewing := false


func _ready() -> void:
	super._ready()
	_wicker = AudioStreamPlayer.new()
	_wicker.name = "WickerSound"
	add_child(_wicker)
	_river = AudioStreamPlayer.new()
	_river.name = "RiverSound"
	var current := RIVER.duplicate() as AudioStreamWAV
	current.loop_mode = AudioStreamWAV.LOOP_FORWARD
	current.loop_end = roundi(current.get_length() * current.mix_rate)
	_river.stream = current
	_river.volume_db = RIVER_LEVEL
	add_child(_river)


func set_enabled(value: bool) -> void:
	super.set_enabled(value)
	if enabled and not _river.playing:
		_river.volume_db = RIVER_LEVEL
		_river.play()
		_sync_river_pause()


func stop() -> void:
	super.stop()
	_wicker.stop()
	_duck_remaining = 0.0
	if not enabled:
		_river.stop()


func set_paused(value: bool) -> void:
	super.set_paused(value)
	_user_paused = value
	_wicker.stream_paused = value
	_sync_river_pause()


func set_reviewing(value: bool) -> void:
	if value == _reviewing:
		return
	_reviewing = value
	if _reviewing:
		stop()
	_sync_river_pause()


func _sync_river_pause() -> void:
	_river.stream_paused = _user_paused or _reviewing


func _process(delta: float) -> void:
	if not enabled or _user_paused or _reviewing:
		return
	_duck_remaining = maxf(0.0, _duck_remaining - delta)
	var target := RIVER_UNDER_CONTACT if _duck_remaining > 0.0 else RIVER_LEVEL
	_river.volume_db = move_toward(_river.volume_db, target, delta * (90.0 if _duck_remaining > 0.0 else 24.0))


func footstep(cell: Vector2i) -> void:
	_play_clip(_footfall, STONE_STEP, -15.5, 0.97 if (cell.x + cell.y) % 2 == 0 else 1.06)


func windup(event: Dictionary) -> void:
	match str(event.get("basic_attack", {}).get("effect", "")):
		"line":
			_play_clip(_movement, SABER, -11.5)
		"melee":
			_play_clip(_movement, CLUB, -12.0)
		_:
			super.windup(event)


func contact(attack: Array[Dictionary], units: Array[Dictionary], health: PackedInt32Array) -> void:
	if not enabled:
		return
	_duck_remaining = 0.30
	for hit: Dictionary in attack:
		var target: int = hit.target
		if units[target].id != "basket" or int(hit.damage) <= 0:
			continue
		var clip := SPILL if health[target] <= 0 else WICKER
		if hit.has("cover"):
			super.contact(attack, units, health)
			_play_clip(_wicker, clip, -16.5)
		else:
			_play_clip(_impact, clip, -8.5)
		return
	super.contact(attack, units, health)
