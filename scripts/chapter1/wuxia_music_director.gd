extends Node
class_name WuxiaMusicDirector

## Real-Time Polyphonic Procedural Guofeng Music Director (`清音清音竹笛战鼓动态曲声`):
## Zero external MP3 asset bloat — synthesizes warm Chinese instruments at 22050Hz stereo:
##   - Guqin (`清音`): Damped warm harmonic pluck + subtle `吟猱` pitch-glide vibrato
##   - Xiao / Dizi (`竹笛 / 竹笛`): Breathy fundamental + soft overtones + expressive vibrato
##   - Pipa (`急音`): Crisp wooden-body pentatonic arpeggios
##   - Zhendagu (`阵鼓`): Deep resonant membrane sub-thump + wooden rim click for battles
##
## Automatically crossfades across 6 game contexts:
##   1. `title_cloud_peaks`     (Title Screen)
##   2. `sect_tingyu_zen`       (Tingyu Corridor / Mountain Gate / Back Mountain)
##   3. `shanxia_market_breeze` (Shanxia River-Street Town)
##   4. `two_cups_elegy`        (《两盏茶》 Memory Quest)
##   5. `sword_skirmish`        (Standard Tactical Battles)
##   6. `wentian_boss_storm`    (Climax Multi-Phase Boss Battle)

signal music_toggled(enabled: bool)
signal suite_changed(suite_id: String)

const MIX_RATE := 16000.0
const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
const AudioStreamLoader := preload("res://scripts/chapter1/wuxia_audio_stream_loader.gd")

# D-Pentatonic / A-Minor-Pentatonic scale frequencies (Hz) across 3 octaves:
# D3, E3, F#3, A3, B3 | D4, E4, F#4, A4, B4 | D5, E5, F#5, A5, B5
const SCALE_HZ: Array[float] = [
	146.83, 164.81, 185.00, 220.00, 246.94,
	293.66, 329.63, 369.99, 440.00, 493.88,
	587.33, 659.25, 739.99, 880.00, 987.77,
]

const SUITES := {
	"title_cloud_peaks": {
		"step_sec": 0.62,
		"guqin": [0, -1, 3, -1, 4, -1, 5, -1, 3, -1, 2, -1, 0, -1, -1, -1],
		"xiao":  [-1, -1, 8, 9, 10, -1, 8, -1, 7, 8, 5, -1, -1, -1, -1, -1],
		"pipa":  [-1, 5, -1, 7, -1, 8, -1, 9, -1, 8, -1, 7, -1, 5, -1, -1],
		"drum":  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
		"gain":  0.22,
	},
	"sect_tingyu_zen": {
		"step_sec": 0.56,
		"guqin": [0, -1, -1, 2, 3, -1, -1, 5, 4, -1, 3, -1, 2, -1, 0, -1],
		"xiao":  [-1, -1, 5, -1, 7, 8, -1, -1, 9, -1, 8, 7, 5, -1, -1, -1],
		"pipa":  [-1, -1, -1, -1, -1, 8, -1, -1, -1, -1, -1, 7, -1, -1, -1, -1],
		"drum":  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
		"gain":  0.20,
	},
	"shanxia_market_breeze": {
		"step_sec": 0.30,
		"guqin": [0, -1, 3, -1, 2, -1, 4, -1, 0, -1, 3, -1, 4, -1, 5, -1],
		"xiao":  [10, -1, 9, 8, 10, -1, 12, -1, 11, 10, 8, -1, 9, 10, 8, -1],
		"pipa":  [5, 7, 8, 5, 7, 8, 9, 7, 8, 9, 10, 8, 7, 8, 5, -1],
		"drum":  [1, 0, 0, 2, 0, 0, 2, 0, 1, 0, 0, 2, 0, 2, 0, 0],
		"gain":  0.22,
	},
	"two_cups_elegy": {
		"step_sec": 0.74,
		"guqin": [3, -1, -1, 0, 2, -1, -1, -1, 4, -1, 3, -1, 0, -1, -1, -1],
		"xiao":  [-1, -1, 8, -1, 7, -1, 5, -1, -1, -1, 7, 5, 3, -1, -1, -1],
		"pipa":  [-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1],
		"drum":  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
		"gain":  0.19,
	},
	"sword_skirmish": {
		"step_sec": 0.22,
		"guqin": [0, -1, 0, -1, 3, -1, 2, -1, 0, -1, 4, -1, 3, -1, 2, -1],
		"xiao":  [8, -1, 10, 11, 12, -1, 10, -1, 11, 10, 8, 7, 8, -1, 10, -1],
		"pipa":  [5, 8, 10, 8, 7, 10, 12, 10, 8, 10, 11, 9, 8, 7, 5, 8],
		"drum":  [1, 0, 2, 0, 1, 2, 0, 2, 1, 0, 2, 2, 1, 0, 2, 1],
		"gain":  0.24,
	},
	"wentian_boss_storm": {
		"step_sec": 0.175,
		"guqin": [0, 0, 3, -1, 4, 4, 2, -1, 0, 0, 5, -1, 4, 3, 2, 0],
		"xiao":  [10, -1, 12, 13, 14, -1, 12, 10, 13, -1, 12, 10, 11, 12, 10, -1],
		"pipa":  [8, 10, 12, 13, 12, 10, 8, 10, 9, 11, 13, 14, 13, 12, 10, 8],
		"drum":  [1, 2, 1, 2, 1, 0, 2, 2, 1, 2, 1, 2, 1, 1, 2, 2],
		"gain":  0.26,
	},
	"chengdu_jinjiang_breeze": {
		"step_sec": 0.25,
		"guqin": [0, -1, 3, -1, 5, -1, 3, -1, 2, -1, 4, -1, 5, -1, 3, -1],
		"xiao":  [8, -1, 10, 12, 10, -1, 9, 8, 7, -1, 8, 10, 12, -1, 10, -1],
		"pipa":  [5, 8, 10, 8, 9, 10, 12, 10, 8, 7, 5, 7, 8, 10, 9, 8],
		"drum":  [1, 0, 2, 0, 0, 2, 0, 1, 1, 0, 2, 0, 2, 0, 1, 0],
		"gain":  0.23,
	},
	"hangzhou_westlake_rain": {
		"step_sec": 0.34,
		"guqin": [3, -1, -1, 5, 4, -1, 2, -1, 0, -1, 3, -1, 4, -1, 2, -1],
		"xiao":  [10, -1, 12, 11, 10, -1, 8, 7, 8, -1, 10, 9, 8, -1, 5, -1],
		"pipa":  [-1, 7, 8, -1, 10, 8, 7, -1, 5, 7, 8, -1, 9, 8, 7, -1],
		"drum":  [0, 0, 2, 0, 0, 0, 2, 0, 1, 0, 0, 2, 0, 0, 2, 0],
		"gain":  0.22,
	},
	"cangyuan_altar_duel": {
		"step_sec": 0.165,
		"guqin": [0, 3, 0, 5, 4, 2, 0, 3, 0, 5, 4, 3, 2, 4, 3, 0],
		"xiao":  [12, -1, 14, 13, 12, 10, 13, -1, 14, 12, 11, 10, 12, 13, 14, -1],
		"pipa":  [10, 12, 13, 14, 13, 12, 10, 12, 9, 11, 12, 14, 13, 12, 10, 8],
		"drum":  [1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 2, 1, 1, 2, 2, 2],
		"gain":  0.26,
	},
	"rain_pavilion_clash": {
		"step_sec": 0.24,
		"guqin": [2, -1, 5, -1, 4, -1, 2, -1, 0, -1, 3, -1, 4, -1, 2, -1],
		"xiao":  [10, 12, 10, -1, 9, 8, 7, -1, 8, 10, 12, -1, 10, 9, 8, -1],
		"pipa":  [7, 8, 10, 8, 7, 5, 7, 8, 9, 8, 7, 5, 7, 8, 5, -1],
		"drum":  [1, 0, 0, 2, 1, 0, 2, 0, 1, 0, 2, 0, 1, 0, 2, 2],
		"gain":  0.23,
	},
	"qingcheng_bell_duel": {
		"step_sec": 0.21,
		"guqin": [0, -1, 2, -1, 3, -1, 0, -1, 4, -1, 3, -1, 2, -1, 0, -1],
		"xiao":  [10, -1, 9, 8, 10, -1, 12, 10, 13, -1, 12, 10, 8, -1, 7, -1],
		"pipa":  [5, 7, 8, 10, 8, 7, 5, 7, 8, 10, 12, 10, 8, 7, 5, 7],
		"drum":  [1, 0, 2, 2, 1, 0, 2, 0, 1, 2, 1, 0, 1, 2, 2, 0],
		"gain":  0.24,
	},
	"autumn_drum_march": {
		"step_sec": 0.20,
		"guqin": [0, 3, 5, -1, 3, 4, 2, -1, 0, 3, 5, -1, 4, 2, 0, -1],
		"xiao":  [8, 10, 12, -1, 13, 12, 10, -1, 12, 13, 14, -1, 12, 10, 8, -1],
		"pipa":  [5, 8, 10, 12, 10, 8, 7, 8, 10, 12, 13, 12, 10, 8, 7, 5],
		"drum":  [1, 2, 1, 2, 1, 2, 2, 0, 1, 2, 1, 2, 1, 1, 2, 2],
		"gain":  0.25,
	},
	"ch3_grandmaster_showdown": {
		"step_sec": 0.16,
		"guqin": [0, 4, 5, 3, 2, 5, 4, 0, 3, 5, 7, 5, 4, 3, 2, 0],
		"xiao":  [12, -1, 14, 13, 12, 14, 10, -1, 13, 14, 12, 10, 12, 13, 14, -1],
		"pipa":  [8, 10, 12, 14, 12, 10, 12, 13, 10, 12, 14, 13, 12, 10, 9, 8],
		"drum":  [1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 2, 1, 1, 2, 1, 2],
		"gain":  0.26,
	},
	"shushan_festival_night": {
		"step_sec": 0.42,
		"guqin": [0, -1, 3, -1, 5, -1, 4, -1, 3, -1, 2, -1, 0, -1, -1, -1],
		"xiao":  [10, -1, 12, -1, 10, 9, 8, -1, 7, 8, 10, -1, 8, -1, 5, -1],
		"pipa":  [-1, 5, -1, 7, -1, 8, -1, 10, -1, 8, -1, 7, -1, 5, -1, -1],
		"drum":  [0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0],
		"gain":  0.21,
	},
	"shushan_spring_blossom": {
		"step_sec": 0.44,
		"guqin": [0, -1, 3, -1, 4, -1, 5, -1, 4, -1, 3, -1, 2, -1, 0, -1],
		"xiao":  [-1, 8, 10, -1, 12, -1, 10, 9, 8, -1, 10, 8, 7, -1, 5, -1],
		"pipa":  [5, 7, 8, -1, 9, 10, 8, -1, 7, 8, 10, 8, 7, 5, 7, -1],
		"drum":  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
		"gain":  0.21,
	},
	"shushan_summer_breeze": {
		"step_sec": 0.34,
		"guqin": [0, -1, 2, -1, 3, -1, 5, -1, 3, -1, 4, -1, 5, -1, 2, -1],
		"xiao":  [10, 12, 13, -1, 12, 10, 8, -1, 10, 12, 14, -1, 12, 10, 8, -1],
		"pipa":  [5, 8, 9, 10, 8, 9, 10, 12, 8, 10, 11, 10, 8, 7, 5, 8],
		"drum":  [0, 0, 2, 0, 0, 0, 2, 0, 0, 0, 2, 0, 1, 0, 2, 0],
		"gain":  0.22,
	},
	"shushan_autumn_maple": {
		"step_sec": 0.54,
		"guqin": [3, -1, -1, 2, 0, -1, 4, -1, 3, -1, 2, -1, 0, -1, -1, -1],
		"xiao":  [-1, 8, 7, -1, 5, -1, 8, 9, 10, -1, 8, 7, 5, -1, 3, -1],
		"pipa":  [-1, 5, -1, 7, -1, 8, -1, 7, -1, 5, -1, 7, -1, 5, -1, -1],
		"drum":  [0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0],
		"gain":  0.20,
	},
	"shushan_winter_frost": {
		"step_sec": 0.66,
		"guqin": [0, -1, -1, 5, -1, -1, 3, -1, 4, -1, -1, 2, -1, -1, 0, -1],
		"xiao":  [-1, -1, 10, -1, -1, 12, -1, -1, 10, -1, 8, -1, -1, 7, -1, -1],
		"pipa":  [-1, -1, -1, 8, -1, -1, -1, 7, -1, -1, -1, 5, -1, -1, -1, -1],
		"drum":  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
		"gain":  0.19,
	},
	"tianheng_villains_duel": {
		"step_sec": 0.16,
		"guqin": [0, 3, 2, 5, 4, 2, 3, 0, 2, 4, 7, 5, 3, 2, 1, 0],
		"xiao":  [12, 10, 12, -1, 14, 13, 12, -1, 10, 12, 14, 12, 10, 8, 7, -1],
		"pipa":  [5, 8, 10, 8, 12, 10, 8, 7, 8, 10, 13, 12, 10, 8, 7, 5],
		"drum":  [1, 2, 1, 2, 2, 1, 2, 1, 1, 2, 2, 1, 1, 2, 2, 2],
		"gain":  0.26,
	},
	"north_pass_anthem": {
		"step_sec": 0.19,
		"guqin": [0, 5, 7, 5, 3, 5, 7, 10, 7, 5, 4, 5, 7, 5, 3, 0],
		"xiao":  [7, 10, 12, -1, 14, 12, 10, -1, 12, 14, 15, 14, 12, 10, 8, 7],
		"pipa":  [5, 7, 8, 10, 12, 10, 8, 10, 8, 10, 12, 14, 12, 10, 8, 7],
		"drum":  [1, 1, 2, 1, 1, 2, 2, 1, 1, 2, 2, 2, 1, 2, 1, 2],
		"gain":  0.26,
	},
}

static func suite_for_season(season_id: String) -> String:
	match season_id:
		"blossom":
			return "shushan_spring_blossom"
		"firefly":
			return "shushan_summer_breeze"
		"maple":
			return "shushan_autumn_maple"
		"frost":
			return "shushan_winter_frost"
		_:
			return "sect_tingyu_zen"

var music_enabled: bool = true
var external_muted: bool = false
var current_suite: String = "title_cloud_peaks"
var master_volume: float = 0.72

var _player: AudioStreamPlayer
var _layer_player: AudioStreamPlayer
var _fade_tween: Tween
var _layer_fade_tween: Tween
var _suite_wav_cache: Dictionary = {}
var _user_gesture_unlocked: bool = false
var _headless_mode: bool = false
var _intensity_layer: float = 0.0
var _active_music_backend: String = "synth_fallback"
var _active_stream_track_id: String = ""
var _active_layer_track_id: String = ""
var _stream_request_seq: int = 0

var _step_index: int = 0
var _step_clock: float = 0.0
var _voices: Array[Dictionary] = []
var _delay_buf_l := PackedFloat32Array()
var _delay_buf_r := PackedFloat32Array()
var _delay_pos: int = 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 20261204
	_headless_mode = DisplayServer.get_name() == "headless"
	var delay_len := int(MIX_RATE * 0.27)
	_delay_buf_l.resize(delay_len)
	_delay_buf_r.resize(delay_len)
	_delay_buf_l.fill(0.0)
	_delay_buf_r.fill(0.0)

	if not _headless_mode:
		_player = AudioStreamPlayer.new()
		_player.name = "GuofengMusicStreamPlayer"
		_player.volume_db = -4.0 + SettingsStore.music_db_offset()
		add_child(_player)
		_layer_player = AudioStreamPlayer.new()
		_layer_player.name = "GuofengMusicIntensityLayerPlayer"
		_layer_player.volume_db = -80.0
		add_child(_layer_player)
		AudioStreamLoader.prefetch_manifest(self)


func get_active_music_backend() -> String:
	return _active_music_backend


func get_intensity_layer() -> float:
	return _intensity_layer


func set_intensity_layer(level: float) -> void:
	var clamped := clampf(level, 0.0, 1.0)
	if absf(clamped - _intensity_layer) < 0.01:
		return
	_intensity_layer = clamped
	if _headless_mode or _layer_player == null:
		return
	_sync_intensity_layer_audio()


func _sync_intensity_layer_audio() -> void:
	if _layer_player == null or _headless_mode:
		return
	if not music_enabled or external_muted or SettingsStore.is_music_muted() or not _user_gesture_unlocked or _intensity_layer <= 0.02:
		if _layer_fade_tween != null and _layer_fade_tween.is_valid():
			_layer_fade_tween.kill()
		if _layer_player.playing:
			if is_inside_tree():
				_layer_fade_tween = create_tween()
				_layer_fade_tween.tween_property(_layer_player, "volume_db", -50.0, 0.35).set_trans(Tween.TRANS_SINE)
				_layer_fade_tween.tween_callback(func() -> void:
					if is_instance_valid(_layer_player) and _intensity_layer <= 0.02:
						_layer_player.stop()
				)
			else:
				_layer_player.stop()
		return
	var spec := AudioStreamLoader.suite_stem_spec(current_suite)
	var layer_id := str(spec.get("layer", ""))
	if layer_id.is_empty():
		if _layer_player.playing:
			_layer_player.stop()
		return
	var seq := _stream_request_seq
	var base_db := -4.0 + SettingsStore.music_db_offset()
	var target_layer_db := base_db + linear_to_db(clampf(_intensity_layer, 0.05, 1.0)) - 1.5
	AudioStreamLoader.fetch_music_track(self, layer_id, func(tid: String, st: AudioStreamOggVorbis) -> void:
		if seq != _stream_request_seq or not is_instance_valid(_layer_player) or _intensity_layer <= 0.02:
			return
		if not music_enabled or external_muted or SettingsStore.is_music_muted():
			return
		var need_start := (_layer_player.stream != st) or (not _layer_player.playing)
		if _layer_player.stream != st:
			_layer_player.stream = st
			_active_layer_track_id = tid
		if need_start:
			var sync_pos := 0.0
			if _player != null and _player.playing and _active_music_backend == "stream_ogg":
				var dur := st.get_length()
				if dur > 0.5:
					sync_pos = fmod(_player.get_playback_position(), dur)
			_layer_player.volume_db = -36.0
			_layer_player.play(sync_pos)
		if _layer_fade_tween != null and _layer_fade_tween.is_valid():
			_layer_fade_tween.kill()
		if is_inside_tree():
			_layer_fade_tween = create_tween()
			_layer_fade_tween.tween_property(_layer_player, "volume_db", target_layer_db, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		else:
			_layer_player.volume_db = target_layer_db
	)


func apply_volume_linear(vol: float) -> void:
	if _player == null or _headless_mode:
		return
	if vol <= 0.01 or not music_enabled or external_muted:
		_player.volume_db = -80.0
		if _player.playing:
			_player.stop()
		if _layer_player != null and _layer_player.playing:
			_layer_player.stop()
	else:
		_player.volume_db = -4.0 + linear_to_db(clampf(vol, 0.01, 1.0))
		if _user_gesture_unlocked and not _player.playing:
			_play_active_suite()
		_sync_intensity_layer_audio()


func _input(event: InputEvent) -> void:
	if _headless_mode or _user_gesture_unlocked:
		return
	if (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed) or (event is InputEventKey and (event as InputEventKey).pressed) or (event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed):
		_user_gesture_unlocked = true
		if music_enabled and not external_muted:
			_play_active_suite()


func set_suite(suite_id: String) -> void:
	if not SUITES.has(suite_id) or suite_id == current_suite:
		return
	current_suite = suite_id
	_intensity_layer = 0.0
	_step_index = 0
	_step_clock = 0.0
	if _layer_player != null and _layer_player.playing:
		_layer_player.stop()
	if not _headless_mode and _user_gesture_unlocked and music_enabled and not external_muted:
		_play_active_suite()
	suite_changed.emit(current_suite)


func set_external_mute(muted: bool) -> void:
	if external_muted == muted:
		return
	external_muted = muted
	if _player != null:
		if music_enabled and not external_muted and _user_gesture_unlocked:
			_play_active_suite()
		else:
			_player.stop()
			if _layer_player != null and _layer_player.playing:
				_layer_player.stop()


func toggle_music() -> bool:
	_user_gesture_unlocked = true
	set_music_enabled(not music_enabled)
	return music_enabled


func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	if _player != null:
		if music_enabled and not external_muted and _user_gesture_unlocked:
			_play_active_suite()
		else:
			_player.stop()
			if _layer_player != null and _layer_player.playing:
				_layer_player.stop()
	music_toggled.emit(music_enabled)


func music_button_label() -> String:
	return "清音：开" if music_enabled else "清音：关"


func _play_active_suite() -> void:
	if _player == null or _headless_mode:
		return
	if SettingsStore.is_music_muted():
		if _player.playing:
			_player.stop()
		if _layer_player != null and _layer_player.playing:
			_layer_player.stop()
		return
	var target_db := -4.0 + SettingsStore.music_db_offset()
	_stream_request_seq += 1
	var req_seq := _stream_request_seq
	var spec := AudioStreamLoader.suite_stem_spec(current_suite)
	var base_track := str(spec.get("base", ""))
	if not base_track.is_empty():
		var played_sync := [false]
		AudioStreamLoader.fetch_music_track(self, base_track, func(tid: String, st: AudioStreamOggVorbis) -> void:
			if req_seq != _stream_request_seq or not is_instance_valid(_player):
				return
			if not music_enabled or external_muted or SettingsStore.is_music_muted():
				return
			played_sync[0] = true
			_active_music_backend = "stream_ogg"
			var changed := (_player.stream != st)
			if changed:
				_player.stream = st
				_active_stream_track_id = tid
			if not _player.playing:
				_player.volume_db = -24.0 if changed else target_db
				_player.play()
			if changed and is_inside_tree():
				if _fade_tween != null and _fade_tween.is_valid():
					_fade_tween.kill()
				_player.volume_db = -24.0
				_fade_tween = create_tween()
				_fade_tween.tween_property(_player, "volume_db", target_db, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			else:
				_player.volume_db = target_db
			if _intensity_layer > 0.02:
				_sync_intensity_layer_audio()
		)
		if played_sync[0]:
			return
	elif OS.has_feature("web") and not AudioStreamLoader.is_manifest_loaded():
		var cap_suite := current_suite
		AudioStreamLoader.prefetch_manifest(self, func() -> void:
			if is_instance_valid(self) and current_suite == cap_suite and req_seq == _stream_request_seq:
				if music_enabled and not external_muted and _user_gesture_unlocked:
					_play_active_suite()
		)

	# Seamless immediate fallback to procedural Guofeng wav until streamed Ogg finishes loading
	_active_music_backend = "synth_fallback"
	var wav := _get_or_build_suite_wav(current_suite)
	var stream_changed := (_player.stream != wav)
	if stream_changed:
		_player.stream = wav
	if not _player.playing:
		_player.volume_db = -24.0 if stream_changed else target_db
		_player.play()
	if stream_changed and is_inside_tree():
		if _fade_tween != null and _fade_tween.is_valid():
			_fade_tween.kill()
		_player.volume_db = -24.0
		_fade_tween = create_tween()
		_fade_tween.tween_property(_player, "volume_db", target_db, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		_player.volume_db = target_db


func _get_or_build_suite_wav(suite_id: String) -> AudioStreamWAV:
	if _suite_wav_cache.has(suite_id):
		return _suite_wav_cache[suite_id] as AudioStreamWAV
	var saved_suite := current_suite
	current_suite = suite_id
	_step_index = 0
	_step_clock = 0.0
	_voices.clear()
	_delay_buf_l.fill(0.0)
	_delay_buf_r.fill(0.0)
	_delay_pos = 0

	var suite: Dictionary = SUITES.get(suite_id, SUITES["title_cloud_peaks"])
	var step_sec := float(suite.get("step_sec", 0.5))
	var loop_frames := maxi(1024, int(round(16.0 * step_sec * MIX_RATE)))
	# Pre-warm 4 steps so Guqin & mountain-valley echo tails wrap seamlessly across the loop point
	var warmup_frames := int(round(4.0 * step_sec * MIX_RATE))
	_step_index = 12
	synthesize_frames(warmup_frames)
	_step_index = 0
	var frames := synthesize_frames(loop_frames)
	current_suite = saved_suite

	# Short 32ms cross-fade at loop boundary for click-free seamless looping
	var fade_n := mini(int(MIX_RATE * 0.032), loop_frames / 8)
	for fi in fade_n:
		var a := float(fi) / float(maxi(1, fade_n))
		var head := frames[fi]
		var tail := frames[loop_frames - fade_n + fi]
		frames[fi] = tail.lerp(head, a)

	var pcm := PackedByteArray()
	pcm.resize(loop_frames * 4)
	for i in loop_frames:
		var v := frames[i]
		var sl := clampi(int(round(v.x * 32767.0)), -32768, 32767)
		var sr := clampi(int(round(v.y * 32767.0)), -32768, 32767)
		pcm.encode_s16(i * 4, sl)
		pcm.encode_s16(i * 4 + 2, sr)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.stereo = true
	wav.mix_rate = int(MIX_RATE)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = loop_frames
	wav.data = pcm
	_suite_wav_cache[suite_id] = wav
	return wav


func synthesize_frames(frame_count: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(frame_count)
	var suite: Dictionary = SUITES.get(current_suite, SUITES["title_cloud_peaks"])
	var step_sec := float(suite.get("step_sec", 0.5))
	var suite_gain := float(suite.get("gain", 0.22)) * master_volume
	var inv_rate := 1.0 / MIX_RATE
	var delay_len := _delay_buf_l.size()

	for i in frame_count:
		_step_clock -= inv_rate
		if _step_clock <= 0.0:
			_trigger_sequencer_step(suite)
			_step_clock += step_sec

		var sample_l := 0.0
		var sample_r := 0.0
		var v_idx := _voices.size() - 1
		while v_idx >= 0:
			var v: Dictionary = _voices[v_idx]
			var age := float(v["age"]) + inv_rate
			var dur := float(v["dur"])
			if age >= dur:
				_voices.remove_at(v_idx)
				v_idx -= 1
				continue
			v["age"] = age
			var kind := str(v["kind"])
			var sig := 0.0
			if kind == "guqin":
				var f := float(v["freq"]) * (1.0 + sin(age * 5.2) * 0.0045 * clampf(age * 2.0, 0.0, 1.0))
				var ph := float(v["phase"]) + TAU * f * inv_rate
				v["phase"] = ph
				var env := (1.0 - exp(-age * 160.0)) * exp(-age * 2.4)
				sig = (sin(ph) * 0.68 + sin(ph * 2.0) * 0.24 * exp(-age * 4.5) + sin(ph * 3.0) * 0.08 * exp(-age * 8.0)) * env
			elif kind == "xiao":
				var vib := 1.0 + sin(age * 29.0) * 0.006 * smoothstep(0.08, 0.30, age)
				var fx := float(v["freq"]) * vib
				var phx := float(v["phase"]) + TAU * fx * inv_rate
				v["phase"] = phx
				var atk := smoothstep(0.0, 0.09, age)
				var rel := smoothstep(dur, dur - 0.12, age)
				var chiff := (_rng.randf() * 2.0 - 1.0) * 0.09 * exp(-age * 18.0)
				sig = (sin(phx) * 0.72 + sin(phx * 2.0) * 0.18 + chiff) * atk * rel * 0.68
			elif kind == "pipa":
				var fp := float(v["freq"])
				var php := float(v["phase"]) + TAU * fp * inv_rate
				v["phase"] = php
				var envp := (1.0 - exp(-age * 380.0)) * exp(-age * 7.8)
				sig = (sin(php) * 0.52 + sin(php * 2.0) * 0.30 + sin(php * 4.0) * 0.18 * exp(-age * 16.0)) * envp * 0.78
			elif kind == "drum_heavy":
				var fd := lerpf(52.0, 138.0, exp(-age * 28.0))
				var phd := float(v["phase"]) + TAU * fd * inv_rate
				v["phase"] = phd
				sig = (sin(phd) * exp(-age * 9.5) * 0.95 + (_rng.randf() * 2.0 - 1.0) * exp(-age * 48.0) * 0.25)
			elif kind == "drum_rim":
				var fr := 540.0
				var phr := float(v["phase"]) + TAU * fr * inv_rate
				v["phase"] = phr
				sig = (sin(phr) * 0.55 + sin(phr * 1.62) * 0.45) * exp(-age * 42.0) * 0.48

			var pan := float(v["pan"])
			sample_l += sig * (0.5 - pan * 0.35)
			sample_r += sig * (0.5 + pan * 0.35)
			v_idx -= 1

		# Mountain-valley warm stereo echo
		var dl := _delay_buf_l[_delay_pos]
		var dr := _delay_buf_r[_delay_pos]
		var out_l := clampf((sample_l + dl * 0.26) * suite_gain, -0.92, 0.92)
		var out_r := clampf((sample_r + dr * 0.26) * suite_gain, -0.92, 0.92)
		_delay_buf_l[_delay_pos] = sample_r + dr * 0.22
		_delay_buf_r[_delay_pos] = sample_l + dl * 0.22
		_delay_pos = (_delay_pos + 1) % delay_len
		out[i] = Vector2(out_l, out_r)
	return out


func _trigger_sequencer_step(suite: Dictionary) -> void:
	var g_arr: Array = suite["guqin"]
	var x_arr: Array = suite["xiao"]
	var p_arr: Array = suite["pipa"]
	var d_arr: Array = suite["drum"]
	var idx := _step_index % g_arr.size()
	_step_index += 1

	var g_note := int(g_arr[idx])
	if g_note >= 0 and g_note < SCALE_HZ.size():
		_spawn_voice("guqin", SCALE_HZ[g_note] * 0.5, 1.85, -0.25)
	var x_note := int(x_arr[idx])
	if x_note >= 0 and x_note < SCALE_HZ.size():
		_spawn_voice("xiao", SCALE_HZ[x_note], float(suite["step_sec"]) * 1.9, 0.22)
	var p_note := int(p_arr[idx])
	if p_note >= 0 and p_note < SCALE_HZ.size():
		_spawn_voice("pipa", SCALE_HZ[p_note], 0.55, 0.32)
	var d_hit := int(d_arr[idx])
	if d_hit == 1:
		_spawn_voice("drum_heavy", 68.0, 0.42, 0.0)
	elif d_hit == 2:
		_spawn_voice("drum_rim", 540.0, 0.14, -0.15)


func _spawn_voice(kind: String, freq: float, dur: float, pan: float) -> void:
	if _voices.size() >= 18:
		_voices.pop_front()
	_voices.append({
		"kind": kind,
		"freq": freq,
		"dur": dur,
		"age": 0.0,
		"phase": 0.0,
		"pan": pan,
	})
