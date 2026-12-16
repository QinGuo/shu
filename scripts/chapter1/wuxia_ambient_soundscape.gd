extends Node
class_name WuxiaAmbientSoundscape

## 纯程序化宋画场景环境音景层（16kHz 16-bit PCM 无缝循环 WAV，零外部音频资源）：
## - rain_eaves     听雨回廊 / 细雨庭院（细雨沙沙 + 零星檐滴清响）
## - pine_wind      后山松崖 / 问天剑坛（松涛山风起伏）
## - bamboo_breeze  墨竹棋亭 / 百草药圃（竹风沙沙 + 稀疏竹敲）
## - water_lake     杭州西湖 / 万里桥头（水波拍岸 + 微澜清响）
## - market_lantern 山脚茶市 / 青城山门（柔和暖风 + 远庭炉烟低吟）

const MIX_RATE := 16000
const LOOP_SEC := 2.8
const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")

const BEDS := {
	"rain_eaves": {"label": "听雨滴檐", "gain_db": -13.5},
	"pine_wind": {"label": "山风松涛", "gain_db": -14.5},
	"bamboo_breeze": {"label": "竹影清风", "gain_db": -15.0},
	"water_lake": {"label": "江湖水澜", "gain_db": -14.0},
	"market_lantern": {"label": "檐下茶烟", "gain_db": -15.5},
	"spring_birds": {"label": "春风鸟鸣", "gain_db": -14.5},
	"summer_cicada": {"label": "盛夏溪泉", "gain_db": -15.0},
	"autumn_leaves": {"label": "秋风松涛", "gain_db": -14.5},
	"winter_hearth": {"label": "冬夜炉火", "gain_db": -15.0},
}

static func bed_for_season(season_id: String) -> String:
	match season_id:
		"blossom":
			return "spring_birds"
		"firefly":
			return "summer_cicada"
		"maple":
			return "autumn_leaves"
		"frost":
			return "winter_hearth"
		_:
			return "rain_eaves"

static var _wav_cache: Dictionary = {}

var current_bed: String = ""
var current_tod: String = "morning"
var external_muted: bool = false
var _headless_mode: bool = false
var _player_a: AudioStreamPlayer
var _player_b: AudioStreamPlayer
var _active_slot: int = 0
var _blend: float = 1.0
var _vol_linear: float = 0.75


func _ready() -> void:
	_headless_mode = (DisplayServer.get_name() == "headless")
	_vol_linear = float(SettingsStore.get_val("ambient_volume", 0.75))
	_player_a = AudioStreamPlayer.new()
	_player_a.name = "AmbientA"
	_player_b = AudioStreamPlayer.new()
	_player_b.name = "AmbientB"
	add_child(_player_a)
	add_child(_player_b)


static func _match_bed_keywords(txt: String, tod_hint: String = "") -> String:
	if "corridor" in txt or "tingyu" in txt or "rain" in txt:
		return "rain_eaves"
	if "hangzhou" in txt or "westlake" in txt or "wanli" in txt or "chengdu" in txt:
		return "water_lake"
	if "bamboo" in txt or "herb" in txt:
		return "bamboo_breeze"
	if "market" in txt or "town" in txt or "qingcheng" in txt or "autumn" in txt or "festival" in txt:
		return "market_lantern"
	if tod_hint == "night" and "tea" in txt:
		return "rain_eaves"
	return ""


static func bed_for_context(scene_id: String, stage_or_tod: String = "morning") -> String:
	var sid := scene_id.strip_edges().to_lower()
	var st_tod := stage_or_tod.strip_edges().to_lower()
	if st_tod.begins_with("stage_"):
		var by_stage := _match_bed_keywords(st_tod, "")
		if not by_stage.is_empty():
			return by_stage
	var by_scene := _match_bed_keywords(sid, st_tod)
	if not by_scene.is_empty():
		return by_scene
	if not st_tod.is_empty():
		var by_other := _match_bed_keywords(st_tod, st_tod)
		if not by_other.is_empty():
			return by_other
	return "pine_wind"


static func synthesize_bed(bed_id: String) -> AudioStreamWAV:
	var key := bed_id if BEDS.has(bed_id) else "pine_wind"
	if _wav_cache.has(key):
		return _wav_cache[key] as AudioStreamWAV
	var frames := int(round(float(MIX_RATE) * LOOP_SEC))
	var samples := PackedFloat32Array()
	samples.resize(frames)
	var rng := RandomNumberGenerator.new()
	rng.seed = ("amb|" + key).hash()
	var lp1 := 0.0
	var lp2 := 0.0
	var drop_env := 0.0
	var drop_freq := 680.0
	var drop_phase := 0.0
	var bamboo_env := 0.0
	var bamboo_phase := 0.0
	var max_abs := 0.001

	for i: int in frames:
		var t := float(i) / float(MIX_RATE)
		var lfo := 0.65 + 0.35 * sin(TAU * t / LOOP_SEC)
		var wn := rng.randf_range(-1.0, 1.0)
		lp1 += 0.045 * (wn - lp1)
		lp2 += 0.16 * (wn - lp2)
		var s := 0.0
		match key:
			"rain_eaves":
				if i % 9600 == 2400 or i % 9600 == 6900:
					drop_env = 0.85
					drop_freq = 540.0 + float((i / 9600) % 3) * 140.0
				drop_env *= 0.9968
				drop_phase += TAU * drop_freq / float(MIX_RATE)
				s = (lp2 * 0.52 + (wn - lp1) * 0.14) * lfo + sin(drop_phase) * drop_env * 0.22
			"pine_wind":
				var gust := 0.50 + 0.50 * sin(TAU * t / LOOP_SEC - 0.6)
				var hiss := (lp2 - lp1 * 0.45) * gust
				s = lp1 * 0.72 * lfo + hiss * 0.45
			"bamboo_breeze":
				if i == 11200 or i == 31400:
					bamboo_env = 0.75
				bamboo_env *= 0.9955
				bamboo_phase += TAU * 392.0 / float(MIX_RATE)
				var wind_soft := (lp2 - lp1 * 0.5) * 0.45 * lfo + lp1 * 0.35
				s = wind_soft + (sin(bamboo_phase) * 0.7 + sin(bamboo_phase * 2.1) * 0.3) * bamboo_env * 0.24
			"water_lake":
				var wave := 0.45 + 0.55 * pow(0.5 + 0.5 * sin(TAU * (t * 2.0) / LOOP_SEC), 1.6)
				s = (lp1 * 0.68 + lp2 * 0.32) * wave
			"spring_birds":
				if i == 7200 or i == 10400 or i == 29600:
					drop_env = 0.80
					drop_freq = 1480.0 if i < 20000 else 1760.0
				drop_env *= 0.9955
				drop_phase += TAU * (drop_freq + sin(t * 26.0) * 180.0) / float(MIX_RATE)
				s = lp1 * 0.44 * lfo + sin(drop_phase) * drop_env * 0.24
			"summer_cicada":
				var brook := (lp1 * 0.52 + (lp2 - lp1 * 0.5) * 0.34) * (0.65 + 0.35 * sin(TAU * (t * 2.0) / LOOP_SEC))
				var cicada := sin(TAU * 3600.0 * t) * (0.04 + 0.04 * sin(TAU * 9.0 * t)) * lfo
				s = brook + cicada
			"autumn_leaves":
				var swell := 0.42 + 0.58 * sin(TAU * t / LOOP_SEC)
				s = lp1 * 0.56 * swell + (lp2 - lp1 * 0.6) * 0.38 * swell
			"winter_hearth":
				if i % 11200 == 3100:
					drop_env = 0.72
				drop_env *= 0.992
				var crackle := (wn - lp2) * drop_env * 0.38
				s = lp1 * 0.48 * lfo + crackle
			_:
				var hum := sin(TAU * 110.0 * t) * 0.06 + sin(TAU * 165.0 * t) * 0.04
				s = lp1 * 0.55 * lfo + lp2 * 0.18 + hum
		samples[i] = s
		var a := absf(s)
		if a > max_abs:
			max_abs = a

	# Crossfade loop seam cleanly (256 samples) and encode 16-bit PCM WAV
	var seam := mini(256, frames / 8)
	for j: int in seam:
		var w_fade := float(j) / float(seam)
		var tail_idx := frames - seam + j
		var blended := lerpf(samples[tail_idx], samples[j], w_fade)
		samples[j] = blended
		samples[tail_idx] = blended

	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	var scale := 0.38 / maxf(0.001, max_abs)
	for k: int in frames:
		var pcm := clampi(int(round(samples[k] * scale * 32767.0)), -32767, 32767)
		bytes.encode_s16(k * 2, pcm)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = frames
	wav.data = bytes
	_wav_cache[key] = wav
	return wav


func set_ambience(bed_id: String, tod_id: String = "morning") -> void:
	var key := bed_id if BEDS.has(bed_id) else "pine_wind"
	current_tod = tod_id
	if key == current_bed:
		_apply_volumes()
		return
	current_bed = key
	if _headless_mode or not is_inside_tree():
		return
	var stream := synthesize_bed(key)
	var next_slot := 1 - _active_slot
	var next_p := _player_b if next_slot == 1 else _player_a
	if next_p != null:
		next_p.stream = stream
		next_p.volume_db = -80.0
		next_p.play()
	_active_slot = next_slot
	_blend = 0.0


func apply_volume_linear(vol: float) -> void:
	_vol_linear = clampf(vol, 0.0, 1.0)
	_apply_volumes()


func set_bed(bed_id: String, tod_id: String = "morning") -> void:
	set_ambience(bed_id, tod_id)


func current_bed_id() -> String:
	return current_bed


func is_playing_active() -> bool:
	return (not _headless_mode) and ((_player_a != null and _player_a.playing) or (_player_b != null and _player_b.playing))


func set_external_mute(muted: bool) -> void:
	if external_muted == muted:
		return
	external_muted = muted
	_apply_volumes()


func _process(delta: float) -> void:
	if _headless_mode or current_bed.is_empty():
		return
	if _blend < 1.0:
		_blend = minf(1.0, _blend + delta * 1.25)
		_apply_volumes()
		if _blend >= 1.0:
			var old_p := _player_a if _active_slot == 1 else _player_b
			if old_p != null and old_p.playing:
				old_p.stop()


func _apply_volumes() -> void:
	if _headless_mode or _player_a == null or _player_b == null:
		return
	var meta: Dictionary = BEDS.get(current_bed, {"gain_db": -14.0}) as Dictionary
	var base_db := float(meta.get("gain_db", -14.0))
	var tod_boost := 1.2 if current_tod in ["dusk", "night"] else 0.0
	var user_db := -80.0 if (_vol_linear <= 0.01 or external_muted) else linear_to_db(_vol_linear)
	var target_db := clampf(base_db + tod_boost + user_db, -80.0, -4.0)
	var active_p := _player_b if _active_slot == 1 else _player_a
	var old_p := _player_a if _active_slot == 1 else _player_b
	active_p.volume_db = lerpf(-80.0, target_db, _blend) if user_db > -79.0 else -80.0
	if old_p.playing:
		old_p.volume_db = lerpf(target_db, -80.0, _blend) if user_db > -79.0 else -80.0
