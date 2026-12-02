extends Node

const CLIPS := {
	&"step": preload("res://assets/audio/formation/step.wav"),
	&"swing": preload("res://assets/audio/formation/swing.wav"),
	&"thrust": preload("res://assets/audio/formation/thrust.wav"),
	&"arrow": preload("res://assets/audio/formation/arrow.wav"),
	&"contact": preload("res://assets/audio/formation/contact.wav"),
	&"guard": preload("res://assets/audio/formation/guard.wav"),
	&"wood": preload("res://assets/audio/formation/wood.wav"),
	&"break": preload("res://assets/audio/formation/break.wav"),
}

var enabled := true
var _footfall: AudioStreamPlayer
var _movement: AudioStreamPlayer
var _impact: AudioStreamPlayer


func _ready() -> void:
	_footfall = AudioStreamPlayer.new()
	_footfall.name = "FootfallSound"
	add_child(_footfall)
	_movement = AudioStreamPlayer.new()
	_movement.name = "MovementSound"
	add_child(_movement)
	_impact = AudioStreamPlayer.new()
	_impact.name = "ImpactSound"
	add_child(_impact)


func set_enabled(value: bool) -> void:
	enabled = value
	if not enabled:
		stop()


func stop() -> void:
	_footfall.stop()
	_movement.stop()
	_impact.stop()


func set_paused(value: bool) -> void:
	_footfall.stream_paused = value
	_movement.stream_paused = value
	_impact.stream_paused = value


func footstep(cell: Vector2i) -> void:
	_play(_footfall, &"step", -15.0, 0.96 if (cell.x + cell.y) % 2 == 0 else 1.05)


func windup(event: Dictionary) -> void:
	var effect := str(event.get("effect", event.get("basic_attack", {}).get("effect", "")))
	match effect:
		"line", "pierce":
			_play(_movement, &"thrust", -12.0)
		"shot":
			_play(_movement, &"arrow", -12.0)
		"sweep":
			_play(_movement, &"swing", -11.0, 0.84)
		_:
			_play(_movement, &"swing", -13.0)


func contact(attack: Array[Dictionary], units: Array[Dictionary], health: PackedInt32Array) -> void:
	var cue := &""
	for hit: Dictionary in attack:
		var target := units[int(hit.target)]
		if int(hit.get("guarded", 0)) > 0 or hit.has("cover"):
			cue = &"guard"
		if int(hit.damage) <= 0:
			continue
		if target.get("cargo", false) and target.id != "basket" and health[int(hit.target)] == 0:
			_play(_impact, &"break", -9.0)
			return
		if cue == &"guard":
			continue
		if target.get("cargo", false) or str(target.id).ends_with("_dummy"):
			cue = &"wood"
		elif cue == &"":
			cue = &"contact"
	if cue != &"":
		_play(_impact, cue, -11.0)


func shove_stopped(occupied: bool) -> void:
	_play(_footfall, &"wood" if occupied else &"contact", -15.0, 1.26 if occupied else 0.83)


func _play(player: AudioStreamPlayer, cue: StringName, level: float, pitch := 1.0) -> void:
	_play_clip(player, CLIPS[cue], level, pitch)


func _play_clip(player: AudioStreamPlayer, clip: AudioStream, level: float, pitch := 1.0) -> void:
	if not enabled:
		return
	player.stream = clip
	player.volume_db = level
	player.pitch_scale = pitch
	player.play()
