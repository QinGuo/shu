extends Node
## One mix for the release session. Rendered screens and walkers may be replaced.
const STREET := "chengdu_southgate"
const Districts := preload("res://addons/cultivation_mode/shu_chengdu_districts.gd")
const COURT := "dye_court"
const BRIDGE := Vector2(580, 1695)
const GATE := Vector2(756, 1375)
const SILENT := 0.0005
const MIN_FOOT_GAP := 0.175

const BEDS := {
	"river": preload("res://assets/audio/ink_practice/stream.ogg"),
	"market": preload("res://assets/audio/ink_practice/lane.ogg"),
	"eaves": preload("res://assets/audio/ink_practice/eaves.ogg"),
	"rain": preload("res://assets/audio/ink_practice/rain_far.ogg"),
}
const STONE_LEFT := preload("res://assets/audio/ink_practice/step_l.wav")
const STONE_RIGHT := preload("res://assets/audio/ink_practice/step_r.wav")
const RIVER_PHRASE := preload("res://assets/audio/ink_practice/dizi_bridge.wav")
const LANE_PHRASE := preload("res://assets/audio/ink_practice/dizi_lane.wav")
const JOURNAL := preload("res://assets/audio/ink_practice/paper.wav")
const SEAL := preload("res://assets/audio/ink_practice/wood.wav")
const GONG := preload("res://assets/audio/chengdu_walk/shadow_gong.wav")
const DAWN_BELL := preload("res://assets/audio/chengdu_walk/boat_bell.ogg")
const BOWLS := preload("res://assets/audio/street_opera/bowls.wav")
const DISTRICT_SOUND := {"wood": SEAL, "paper": JOURNAL, "bowls": BOWLS}
const KNOCK_BEATS := [0.0, 0.30, 0.86]

var _beds: Dictionary = {}
var _levels: Dictionary = {}
var _foley: AudioStreamPlayer
var _cue: AudioStreamPlayer
var _music: AudioStreamPlayer
var _walker: Control
var _listener := BRIDGE
var _scene := ""
var _run_id := ""
var _event_id := ""
var _event_node := ""
var _sealed := false
var _event_key := ""
var _dialogue := false
var _modal := false
var _rain := false
var _enabled := true
var _activated := false
var _duck := 1.0
var _dawn_slot := -1
var _dawn := false
var _bell_wait := 0.8
var _foot_wait := 0.0
var _phrase_wait := 10.0
var _phrase_index := 0
var _play_counts: Dictionary = {}
var _knock_index := -1
var _knock_age := 0.0
var _knock_heavy := 2


func _ready() -> void:
	_activated = not OS.has_feature("web")
	for id: String in BEDS:
		var player := _new_player(id)
		var stream := BEDS[id].duplicate() as AudioStreamOggVorbis
		stream.loop = true
		player.stream = stream
		_beds[id] = player
		_levels[id] = 0.0
	_foley = _new_player("Stone")
	_cue = _new_player("Cue")
	_music = _new_player("Music")
	get_window().window_input.connect(_input)


func _input(event: InputEvent) -> void:
	if _activated:
		return
	if (
		(event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
		or (event is InputEventKey and event.pressed and not event.echo)
		or (event is InputEventScreenTouch and event.pressed)
		or (event is InputEventJoypadButton and event.pressed)
	):
		_activated = true


func _new_player(id: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = id
	player.volume_db = linear_to_db(SILENT)
	add_child(player)
	return player


func set_enabled(enabled: bool) -> void:
	_enabled = enabled
	if not enabled:
		_knock_index = -1
		for id: String in _beds:
			_beds[id].stop()
			_levels[id] = 0.0
		for player: AudioStreamPlayer in [_foley, _music, _cue]:
			player.stop()


func bind_walker(walker: Control) -> void:
	_walker = walker
	_dawn_slot = walker.session.pack.rules.clock.slots.find("卯时")
	_listener = walker.player_position


func sync_state(state: Dictionary, menu_open: bool, extra_dialogue := false) -> void:
	var scene := str(state.get("scene", ""))
	var run_id := str(state.get("run_id", ""))
	var same_run := run_id == _run_id and not run_id.is_empty()
	if scene != _scene:
		_knock_index = -1
		_foley.stop()
		_foot_wait = 0.0
		_cue.stop()
		if scene == STREET and not is_instance_valid(_walker):
			_listener = BRIDGE
	if not same_run:
		_music.stop()
		_phrase_wait = 10.0
		_phrase_index = 0
	var dawn := scene == STREET and _dawn_slot >= 0 and int(state.get("slot", -1)) == _dawn_slot
	if dawn != _dawn or not same_run:
		_music.stop()
		_bell_wait = 0.8
	_dawn = dawn
	_scene = scene
	_run_id = run_id

	var flags: Dictionary = state.get("flags", {})
	var event: Dictionary = state.get("event", {})
	var next_event := str(event.get("id", ""))
	var phase := str(state.get("phase", ""))
	_dialogue = phase == "event" or extra_dialogue
	_modal = menu_open
	if _dialogue or _modal or not same_run:
		_knock_index = -1
	elif phase == "ready" and (_event_id == Districts.life_event(scene) or _event_id in ["beat_note_start", "beat_note_bridge"]):
		_play_district_choice(scene, state.get("last_result", {}))
	_rain = bool(flags.get("opera_prepared", false)) and not bool(flags.get("opera_returned", false))

	# The city view may acknowledge the terminal receipt within the same render.
	# A restored checkpoint has no preceding live seal line.
	var sealed := bool(flags.get("seal_shared", false)) or bool(flags.get("seal_carry", false))
	if (
		same_run and sealed and not _sealed and phase in ["ready", "result"]
		and _event_id in ["street_herb_apprentice_talk", "street_herb_apprentice_revisit"]
		and _event_node in ["shared", "carry"]
	):
		_play_one(_cue, SEAL, 0.50, "seal")
	_sealed = sealed
	_event_id = next_event
	_event_node = str(event.get("node", ""))

	if next_event.is_empty():
		_event_key = ""
		return
	var beat := "%s/%s" % [next_event, _event_node]
	var key := "%s/%d/%s" % [run_id, int(state.get("revision", -1)), beat]
	if key == _event_key:
		return
	_event_key = key
	if is_opera_scene() and not _modal and beat == "bench_visit/names":
		_play_one(_cue, BOWLS, 0.45, "stack")


func play_sparring(cue: String) -> void:
	match cue:
		"sleeve":
			_play_one(_foley, preload("res://assets/audio/ink_practice/sleeve.wav"), 0.54, cue)
		"stone":
			_play_one(_foley, STONE_RIGHT, 0.52, cue)
		"blade":
			_play_one(_cue, preload("res://assets/audio/ink_practice/blade.wav"), 0.52, cue)
		"break":
			_play_one(_cue, SEAL, 0.68, cue)


func play_journal() -> void:
	_play_one(_cue, JOURNAL, 0.32, "journal")


func play_shadow_gong() -> void:
	_play_one(_cue, GONG, 0.43, "gong")


func foot_planted(left: bool, walker: Control) -> void:
	if walker != _walker or not Districts.contains(_scene) or _dialogue or _modal:
		return
	if _foot_wait > 0.0 or not _activated or not _enabled:
		return
	# A fast succession of real support changes still leaves room for each heel transient.
	_foot_wait = MIN_FOOT_GAP
	_foley.pitch_scale = [0.96, 1.03, 1.0][int(_play_counts.get("foot", 0)) % 3]
	_play_one(_foley, STONE_LEFT if left else STONE_RIGHT, 0.1275 if left else 0.12, "foot")


func _play_one(player: AudioStreamPlayer, stream: AudioStream, gain: float, id: String) -> void:
	if not _activated or not _enabled:
		return
	player.stop()
	player.stream = stream
	player.volume_db = linear_to_db(gain)
	player.play()
	_play_counts[id] = int(_play_counts.get(id, 0)) + 1


func _play_district_choice(scene: String, receipt: Dictionary) -> void:
	var action := str(receipt.get("action_id", ""))
	if action in ["beat_note_learn", "beat_note_public", "beat_note_pocket"]:
		_knock_index = 0
		_knock_age = 0.0
		_knock_heavy = 2
		return
	if not action.begins_with(Districts.life_event(scene) + "_"):
		return
	var profile := Districts.life_at(scene)
	if profile.get("effect") == "clapper":
		_knock_index = 0
		_knock_age = 0.0
		_knock_heavy = 0 if receipt.get("option_id", "") == "turn" else 2
	elif DISTRICT_SOUND.has(profile.get("cue", "")):
		_play_one(_cue, DISTRICT_SOUND[profile.cue], 0.27, "district_work")


func is_opera_scene() -> bool:
	return _scene in [STREET, COURT, "wanli_bridge_pass"]


func _process(delta: float) -> void:
	if not _enabled or not _activated:
		return
	_foot_wait = maxf(_foot_wait - delta, 0.0)
	if _knock_index >= 0:
		_knock_age += delta
		if _knock_age >= float(KNOCK_BEATS[_knock_index]):
			_play_one(_cue, SEAL, 0.42 if _knock_index == _knock_heavy else 0.18, "district_knock")
			_knock_index += 1
			if _knock_index == KNOCK_BEATS.size():
				_knock_index = -1
	var in_city := is_opera_scene() or Districts.contains(_scene)
	if _scene == STREET and is_instance_valid(_walker):
		_listener = _walker.player_position

	var attention := 0.27 if _dialogue else (0.78 if _modal else 1.0)
	_duck = lerpf(_duck, attention, 1.0 - exp(-(15.0 if attention < _duck else 4.5) * delta))
	var targets := _bed_targets()
	var settled := true
	for id: String in _beds:
		var player: AudioStreamPlayer = _beds[id]
		var level := lerpf(float(_levels[id]), float(targets.get(id, 0.0)), 1.0 - exp(-(1.15 if id in ["rain", "eaves"] else 5.5) * delta))
		_levels[id] = level
		var gain := level * _duck
		player.volume_db = linear_to_db(maxf(SILENT, gain))
		if in_city:
			if not player.playing:
				player.play()
		elif level <= SILENT and player.playing:
			player.stop()
		settled = settled and level <= SILENT
	if not in_city and settled:
		_walker = null

	if _dawn and not _dialogue and not _modal:
		_bell_wait -= delta
		if _bell_wait <= 0.0:
			_play_one(_music, DAWN_BELL, 0.083, "dawn_bell")
			_bell_wait = 48.0
	elif _scene == STREET and not _dialogue and not _modal:
		_phrase_wait -= delta
		if _phrase_wait <= 0.0:
			var phrase := RIVER_PHRASE if _phrase_index % 2 == 0 else LANE_PHRASE
			_play_one(_music, phrase, 0.125, "music")
			_phrase_index += 1
			_phrase_wait = 34.0 if _phrase_index % 2 == 1 else 43.0
	if _music.playing:
		var music_gain := _duck * _duck * (0.083 if _dawn else 0.125)
		if not in_city:
			var tail := db_to_linear(_music.volume_db) * exp(-7.0 * delta)
			if tail <= SILENT:
				_music.stop()
			music_gain = tail
		_music.volume_db = linear_to_db(maxf(SILENT, music_gain))


func _bed_targets() -> Dictionary:
	if _scene == "wanli_bridge_pass":
		return {"river": 0.21}
	if _scene == COURT:
		return {"eaves": 0.26 if _rain else 0.0, "market": 0.025, "rain": 0.20 if _rain else 0.0}
	if _scene != STREET:
		return Districts.layout().districts.get(_scene, {}).get("sound", {})
	var shelter := 1.0 - 0.67 * _near(GATE, 42.0, 220.0)
	var river := _near(BRIDGE, 115.0, 760.0) * shelter
	var street := 1.0 - smoothstep(1210.0, 1760.0, _listener.y)
	return {
		"river": (0.065 + 0.23 * river) if _dawn else 0.32 * river,
		"market": 0.0 if _dawn else (0.012 + 0.17 * street) * shelter,
		"eaves": 0.094 * street if _rain else 0.0,
		"rain": 0.166 * shelter if _rain else 0.0,
	}


func _near(source: Vector2, full_distance: float, outer_distance: float) -> float:
	return 1.0 - smoothstep(full_distance, outer_distance, _listener.distance_to(source))


func audit() -> Dictionary:
	var bed_ids: Array[String] = []
	for id: String in _beds:
		if _beds[id].playing:
			bed_ids.append(id)
	return {
		"activated": _activated, "enabled": _enabled, "scene": _scene,
		"listener": _listener, "dialogue": _dialogue, "duck": _duck,
		"levels": _levels.duplicate(), "playing_beds": bed_ids,
		"playing_cue": _cue.playing, "playing_music": _music.playing,
		"counts": _play_counts.duplicate(),
	}
