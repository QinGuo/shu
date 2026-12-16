extends Node
## The sound changes with the camera-independent foot point.

const BEDS := {
	"lake": preload("res://assets/audio/chengdu_walk/river.ogg"),
	"oar": preload("res://assets/audio/hangzhou_lake/oar.ogg"),
	"market": preload("res://assets/audio/chengdu_walk/market.ogg"),
	"porcelain": preload("res://assets/audio/chengdu_walk/stall.ogg"),
}

var _players: Dictionary = {}
var _gains := {"lake": 0.0, "oar": 0.0, "market": 0.0, "porcelain": 0.0}
var _available := false


func _ready() -> void:
	for id: String in BEDS:
		var player := AudioStreamPlayer.new()
		var bed := BEDS[id].duplicate() as AudioStreamOggVorbis
		bed.loop = true
		player.stream = bed
		player.volume_db = -70.0
		add_child(player)
		_players[id] = player
	if not OS.has_feature("web") and DisplayServer.get_name() != "headless":
		unlock()


func unlock() -> void:
	_available = true


func blend(delta: float, present: bool, x: float, profile: Dictionary, attentive: bool) -> void:
	if not _available:
		return
	var lane := smoothstep(float(profile.crossfade[0]), float(profile.crossfade[1]), x) if present else 0.0
	if profile.get("water_at_right", false):
		lane = 1.0 - lane
	var gain := (1.0 if attentive else 0.45) if present else 0.0
	var bowl := clampf(1.0 - absf(x - float(profile.tea_x)) / 475.0, 0.0, 1.0) if present else 0.0
	var targets := {"lake": 0.19 * (1.0 - lane), "oar": 0.27 * (1.0 - lane),
		"market": 0.19 * lane, "porcelain": 0.25 * lane * bowl}
	for id: String in _players:
		var player: AudioStreamPlayer = _players[id]
		var current := move_toward(float(_gains[id]), float(targets[id]) * gain, delta * 0.43)
		_gains[id] = current
		player.volume_db = linear_to_db(maxf(current, 0.0003))
		if current > 0.001 and not player.playing:
			player.play()
		elif current <= 0.001 and player.playing:
			player.stop()
