extends Node
class_name WuxiaCombatAudio

## Layered Procedural Wuxia Foley & Weapon Acoustics Engine ("三分画面，七分金铁声"):
##  - Synthesizes crisp 16-bit PCM AudioStreamWAV cues in memory (zero external asset bloat,
##    100% plain-HTTP WebGL2 compatible without AudioWorklet).
##  - Distinct acoustic layers:
##      * Bluestone footsteps (dry stone tap vs wet puddle splash in Night Rain) & stone skid scrape
##      * Longsword modal steel ring (长剑清吟), razor blade slash, & heavy staff Doppler whoosh
##      * Crisp blade-on-blade parry clang (金铁招架) vs deep armor-piercing flesh thud (破防入肉)
##      * Backstab critical pierce, bluestone crater boom, wooden crate shatter, thunder & frost chimes
##      * Seamless looping mountain night-rain + eaves droplets for 酉时·夜雨!

const MIX_RATE := 24000
const POOL_SIZE := 8
const CUE_COOLDOWN_MS := 38
const CUE_GAIN_TRIM_DB: Dictionary = {
	"lotus_flute_slash": 1.2,
	"crimson_flame_burst": -0.6,
	"parry_clang": 0.8,
	"perfect_parry_ring": 0.9,
	"opera_mask_gong": -0.4,
	"mask_shatter_chime": 0.8,
	"heavy_iron_bell": -0.5,
	"break_slowmo_boom": 0.5,
	"heroine_combo_duet": 0.6,
}
const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
const AudioStreamLoader := preload("res://scripts/chapter1/wuxia_audio_stream_loader.gd")
const CORE_PREWARM_FOLEY: Array[String] = [
	"step_stone", "sword_ring", "blade_slash", "parry_clang",
	"flesh_hit", "backstab_crit", "shield_break", "cutin_gong",
]

var audio_enabled := true
var wet_rain_mode := false

var _players: Array[AudioStreamPlayer] = []
var _rain_player: AudioStreamPlayer
var _cursor := 0
var _headless := false
var _last_cue_ms: Dictionary = {}

static var _wav_cache: Dictionary = {}


func _ready() -> void:
	_headless = DisplayServer.get_name() == "headless"
	_ensure_synthesized()
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.volume_db = -3.5
		add_child(p)
		_players.append(p)

	_rain_player = AudioStreamPlayer.new()
	_rain_player.stream = _wav_cache.get("rain_loop") as AudioStreamWAV
	_rain_player.volume_db = -14.5
	add_child(_rain_player)
	_sync_rain_loop()
	if not _headless:
		AudioStreamLoader.prewarm_core_foley(self, CORE_PREWARM_FOLEY)


func set_audio_enabled(enabled: bool) -> void:
	audio_enabled = enabled
	if not audio_enabled:
		for p in _players:
			if p.playing:
				p.stop()
	_sync_rain_loop()


func set_wet_rain_mode(is_rain: bool) -> void:
	wet_rain_mode = is_rain
	_sync_rain_loop()


func _sync_rain_loop() -> void:
	if _rain_player == null or _headless:
		return
	if audio_enabled and wet_rain_mode:
		if not _rain_player.playing:
			_rain_player.play()
	else:
		if _rain_player.playing:
			_rain_player.stop()


static func cue_mix_profile(cue_id: String) -> Dictionary:
	_ensure_synthesized()
	var variants := AudioStreamLoader.foley_variant_count(cue_id)
	return {
		"cue_id": cue_id,
		"gain_trim_db": float(CUE_GAIN_TRIM_DB.get(cue_id, 0.0)),
		"cooldown_ms": CUE_COOLDOWN_MS,
		"cached": _wav_cache.has(cue_id),
		"layered_foley_variants": variants,
	}


static func has_layered_foley(cue_id: String) -> bool:
	return AudioStreamLoader.has_foley_cue(cue_id)


func play_cue(cue_id: String, volume_offset_db := 0.0, pitch_jitter := 0.06) -> void:
	if not audio_enabled or _headless or _players.is_empty() or SettingsStore.is_sfx_muted():
		return
	var actual_id := cue_id
	if cue_id == "step_stone" and wet_rain_mode:
		actual_id = "step_wet"
	if not _wav_cache.has(actual_id):
		return
	var now_ms := Time.get_ticks_msec()
	if now_ms - int(_last_cue_ms.get(actual_id, -10000)) < CUE_COOLDOWN_MS:
		return
	_last_cue_ms[actual_id] = now_ms
	var player := _players[_cursor % _players.size()]
	_cursor += 1
	var layered_ogg := AudioStreamLoader.pick_foley_stream(self, actual_id)
	if layered_ogg != null:
		player.stream = layered_ogg
		player.volume_db = -2.2 + volume_offset_db + float(CUE_GAIN_TRIM_DB.get(actual_id, 0.0)) + SettingsStore.sfx_db_offset()
		player.pitch_scale = 1.0 + randf_range(-pitch_jitter * 0.65, pitch_jitter * 0.65)
	else:
		player.stream = _wav_cache[actual_id] as AudioStreamWAV
		player.volume_db = -3.5 + volume_offset_db + float(CUE_GAIN_TRIM_DB.get(actual_id, 0.0)) + SettingsStore.sfx_db_offset()
		player.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	player.play()


static func _ensure_synthesized() -> void:
	if not _wav_cache.is_empty():
		return
	_wav_cache["step_stone"] = _synth_cue("step_stone", 0.095, 0.55)
	_wav_cache["step_wet"] = _synth_cue("step_wet", 0.125, 0.60)
	_wav_cache["skid_stone"] = _synth_cue("skid_stone", 0.210, 0.62)
	_wav_cache["sword_ring"] = _synth_cue("sword_ring", 0.260, 0.64)
	_wav_cache["blade_slash"] = _synth_cue("blade_slash", 0.155, 0.66)
	_wav_cache["staff_whoosh"] = _synth_cue("staff_whoosh", 0.200, 0.72)
	_wav_cache["parry_clang"] = _synth_cue("parry_clang", 0.295, 0.90)
	_wav_cache["flesh_hit"] = _synth_cue("flesh_hit", 0.185, 0.88)
	_wav_cache["backstab_crit"] = _synth_cue("backstab_crit", 0.275, 0.94)
	_wav_cache["stone_boom"] = _synth_cue("stone_boom", 0.380, 0.95)
	_wav_cache["heavy_staff_slam"] = _synth_cue("heavy_staff_slam", 0.350, 0.95)
	_wav_cache["crate_smash"] = _synth_cue("crate_smash", 0.310, 0.84)
	_wav_cache["thunder_crack"] = _synth_cue("thunder_crack", 0.360, 0.88)
	_wav_cache["frost_chime"] = _synth_cue("frost_chime", 0.300, 0.72)
	_wav_cache["shield_break"] = _synth_cue("shield_break", 0.360, 0.94)
	_wav_cache["cutin_gong"] = _synth_cue("cutin_gong", 0.420, 0.90)
	_wav_cache["combo_chime"] = _synth_cue("combo_chime", 0.320, 0.80)
	_wav_cache["terrain_proc"] = _synth_cue("terrain_proc", 0.240, 0.72)
	_wav_cache["settlement_victory"] = _synth_cue("settlement_victory", 0.480, 0.84)
	_wav_cache["break_slowmo_boom"] = _synth_cue("break_slowmo_boom", 0.440, 0.96)
	_wav_cache["dual_boss_horn"] = _synth_cue("dual_boss_horn", 0.580, 0.92)
	_wav_cache["lotus_flute_slash"] = _synth_cue("lotus_flute_slash", 0.300, 0.66)
	_wav_cache["crimson_flame_burst"] = _synth_cue("crimson_flame_burst", 0.320, 0.90)
	_wav_cache["opera_mask_gong"] = _synth_cue("opera_mask_gong", 0.420, 0.82)
	_wav_cache["heavy_iron_bell"] = _synth_cue("heavy_iron_bell", 0.520, 0.95)
	_wav_cache["iron_disarm_clang"] = _synth_cue("iron_disarm_clang", 0.460, 0.92)
	_wav_cache["seal_array_pulse"] = _synth_cue("seal_array_pulse", 0.550, 0.85)
	_wav_cache["heroine_combo_duet"] = _synth_cue("heroine_combo_duet", 0.620, 0.88)
	_wav_cache["mask_shatter_chime"] = _synth_cue("mask_shatter_chime", 0.380, 0.90)
	_wav_cache["perfect_parry_ring"] = _synth_cue("perfect_parry_ring", 0.320, 0.92)
	_wav_cache["rain_loop"] = _synth_rain_loop(1.40)


static func _synth_cue(kind: String, duration: float, peak: float) -> AudioStreamWAV:
	var frames := int(round(float(MIX_RATE) * duration))
	var samples := PackedFloat32Array()
	samples.resize(frames)
	var rng := RandomNumberGenerator.new()
	rng.seed = kind.hash()
	var low := 0.0
	var mid := 0.0
	var max_abs := 0.0001

	for i in frames:
		var t := float(i) / float(MIX_RATE)
		var ph := t / maxf(0.001, duration)
		var wn := rng.randf_range(-1.0, 1.0)
		low += 0.05 * (wn - low)
		mid += 0.26 * (wn - mid)
		var band := mid - low
		var high := wn - mid
		var v := 0.0

		match kind:
			"step_stone":
				v = (0.58 * low + 0.30 * band + 0.22 * sin(TAU * 118.0 * t)) * exp(-44.0 * t)
			"step_wet":
				var tap := (0.45 * low + 0.20 * sin(TAU * 112.0 * t)) * exp(-42.0 * t)
				var splash := (0.52 * high + 0.34 * band) * exp(-24.0 * t) * sin(minf(1.0, t * 28.0) * PI * 0.5)
				v = tap + splash
			"skid_stone":
				var env_s := sin(ph * PI)
				v = (0.62 * band + 0.38 * high) * env_s * (0.75 + 0.25 * sin(TAU * 38.0 * t))
			"sword_ring":
				var whoosh := (0.45 * band + 0.35 * high) * pow(sin(ph * PI), 2.0) * 0.65
				var chime := (
					0.42 * sin(TAU * 1245.0 * t) * exp(-12.0 * t)
					+ 0.28 * sin(TAU * 1982.0 * t) * exp(-16.0 * t)
					+ 0.18 * sin(TAU * 2910.0 * t) * exp(-22.0 * t)
				)
				v = whoosh + chime * 0.72
			"blade_slash":
				var sweep_f := 1650.0 - 4200.0 * t
				v = (0.58 * high + 0.34 * band) * pow(sin(pow(ph, 0.65) * PI), 2.2) + 0.22 * sin(TAU * maxf(220.0, sweep_f) * t) * exp(-26.0 * t)
			"staff_whoosh":
				var rot_f := 96.0 - 38.0 * ph
				v = (0.68 * low + 0.32 * band + 0.38 * sin(TAU * rot_f * t)) * pow(sin(ph * PI), 1.6)
			"parry_clang":
				# Razor-sharp 2ms steel-on-steel transient click + high-Q modal ring + spark hiss!
				var transient := 0.72 * sin(TAU * 3100.0 * t) * exp(-280.0 * t)
				var modes := (
					0.48 * sin(TAU * 1495.0 * t) * exp(-12.5 * t)
					+ 0.38 * sin(TAU * 2320.0 * t) * exp(-16.0 * t)
					+ 0.28 * sin(TAU * 3540.0 * t) * exp(-22.0 * t)
					+ 0.20 * sin(TAU * 4820.0 * t) * exp(-30.0 * t)
				)
				var spark := 0.58 * high * exp(-72.0 * t)
				v = transient + modes + spark
			"flesh_hit":
				# Crisp 3ms armor-snap transient + chest-thumping 52Hz sub-bass drop + cloth tear!
				var snap_click := (0.64 * high + 0.48 * sin(TAU * 920.0 * t)) * exp(-220.0 * t)
				var sub_f := 165.0 * exp(-26.0 * t) + 48.0
				var body := 0.86 * sin(TAU * sub_f * t) * exp(-19.5 * t)
				var cloth := (0.50 * low + 0.38 * band) * exp(-38.0 * t)
				v = snap_click + body + cloth
			"backstab_crit":
				# Armor-shattering metallic rend + deep 44Hz seismic sub-drop!
				var rend_click := (0.78 * high + 0.52 * sin(TAU * 2680.0 * t)) * exp(-165.0 * t)
				var pierce := 0.46 * high * exp(-48.0 * t) + 0.38 * sin(TAU * maxf(280.0, 2350.0 - 4100.0 * t) * t) * exp(-22.0 * t)
				var heavy_sub := 0.92 * sin(TAU * (175.0 * exp(-20.0 * t) + 44.0) * t) * exp(-14.0 * t)
				v = rend_click + pierce + heavy_sub
			"stone_boom":
				var crack_snap := (0.72 * high + 0.55 * band) * exp(-110.0 * t)
				var quake := 0.92 * sin(TAU * (108.0 * exp(-14.0 * t) + 38.0) * t) * exp(-9.5 * t)
				var rumble := 0.68 * low * exp(-8.5 * t) + 0.40 * band * exp(-24.0 * t)
				v = crack_snap + quake + rumble
			"heavy_staff_slam":
				# Hardwood-brass cudgel bone-crunch + bluestone slab shatter!
				var brass_ring := (0.42 * sin(TAU * 840.0 * t) + 0.30 * sin(TAU * 1360.0 * t)) * exp(-28.0 * t)
				var wood_crack := (0.82 * high + 0.60 * band) * exp(-135.0 * t)
				var sub_slam := 0.96 * sin(TAU * (130.0 * exp(-16.0 * t) + 41.0) * t) * exp(-11.0 * t)
				v = brass_ring + wood_crack + sub_slam
			"crate_smash":
				v = (0.55 * sin(TAU * 240.0 * t) + 0.45 * band) * exp(-34.0 * t)
				for tap: Array in [[0.045, 310.0, 0.72], [0.105, 195.0, 0.64], [0.175, 420.0, 0.46]]:
					var dt := t - float(tap[0])
					if dt > 0.0:
						v += float(tap[2]) * (0.5 * sin(TAU * float(tap[1]) * dt) + 0.5 * band) * exp(-38.0 * dt)
			"thunder_crack":
				var snap := 0.75 * high * exp(-48.0 * t) + 0.55 * band * exp(-18.0 * t)
				var roll := 0.70 * low * exp(-6.5 * t) * (0.7 + 0.3 * sin(TAU * 29.0 * t))
				v = snap + roll
			"frost_chime":
				v = (
					0.40 * sin(TAU * 1760.0 * t) * exp(-11.0 * t)
					+ 0.32 * sin(TAU * 2637.0 * t) * exp(-14.0 * t)
					+ 0.25 * sin(TAU * 3520.0 * t) * exp(-18.0 * t)
					+ 0.22 * high * exp(-36.0 * t)
				)
			"shield_break":
				var burst := (0.68 * high + 0.45 * band) * exp(-90.0 * t)
				var bell := (
					0.46 * sin(TAU * 1380.0 * t) * exp(-10.5 * t)
					+ 0.34 * sin(TAU * 2190.0 * t) * exp(-14.0 * t)
					+ 0.24 * sin(TAU * 3420.0 * t) * exp(-19.0 * t)
				)
				var drop := 0.84 * sin(TAU * (152.0 * exp(-18.0 * t) + 52.0) * t) * exp(-12.5 * t)
				v = burst + bell + drop
			"cutin_gong":
				var gong_body := (
					0.65 * sin(TAU * 132.0 * t) * exp(-4.8 * t)
					+ 0.42 * sin(TAU * 214.0 * t) * exp(-6.5 * t)
					+ 0.28 * sin(TAU * 348.0 * t) * exp(-9.2 * t)
					+ 0.16 * sin(TAU * 528.0 * t) * exp(-14.0 * t)
				)
				var silk_sweep := (0.48 * band + 0.32 * high) * pow(sin(clampf(t / 0.18, 0.0, 1.0) * PI), 1.5)
				v = gong_body + silk_sweep * 0.55
			"combo_chime":
				var c1 := sin(TAU * 587.33 * t) * exp(-9.5 * t)
				var c2 := sin(TAU * 880.00 * maxf(0.0, t - 0.045)) * exp(-10.5 * maxf(0.0, t - 0.045)) * (1.0 if t >= 0.045 else 0.0)
				var c3 := sin(TAU * 1174.66 * maxf(0.0, t - 0.090)) * exp(-11.5 * maxf(0.0, t - 0.090)) * (1.0 if t >= 0.090 else 0.0)
				v = 0.45 * c1 + 0.48 * c2 + 0.52 * c3 + 0.18 * high * exp(-42.0 * t)
			"terrain_proc":
				v = (
					0.48 * sin(TAU * 739.99 * t) * exp(-13.0 * t)
					+ 0.36 * sin(TAU * 1108.73 * t) * exp(-16.0 * t)
					+ 0.15 * band * exp(-28.0 * t)
				)
			"settlement_victory":
				var n1 := 0.46 * sin(TAU * 293.66 * t) * exp(-6.5 * t)
				var n2 := 0.44 * sin(TAU * 440.00 * maxf(0.0, t - 0.09)) * exp(-7.2 * maxf(0.0, t - 0.09)) * (1.0 if t >= 0.09 else 0.0)
				var n3 := 0.52 * sin(TAU * 587.33 * maxf(0.0, t - 0.18)) * exp(-6.0 * maxf(0.0, t - 0.18)) * (1.0 if t >= 0.18 else 0.0)
				var seal_thump := 0.48 * sin(TAU * 92.0 * maxf(0.0, t - 0.18)) * exp(-22.0 * maxf(0.0, t - 0.18)) * (1.0 if t >= 0.18 else 0.0)
				v = n1 + n2 + n3 + seal_thump
			"break_slowmo_boom":
				var sub_drop_f := 58.0 * exp(-8.5 * t) + 28.0
				var sub_wave := 0.86 * sin(TAU * sub_drop_f * t) * exp(-5.2 * t)
				var crystal := (
					0.46 * sin(TAU * 1680.0 * t) * exp(-18.0 * t)
					+ 0.34 * sin(TAU * 2640.0 * t) * exp(-22.0 * t)
					+ 0.40 * high * exp(-36.0 * t)
				)
				v = sub_wave + crystal * 0.75
			"dual_boss_horn":
				var horn_swell := sin(minf(1.0, t / 0.14) * PI * 0.5)
				var base_bronze := (
					0.64 * sin(TAU * 110.0 * t) * exp(-3.4 * t)
					+ 0.46 * sin(TAU * 164.81 * t) * exp(-4.1 * t)
					+ 0.34 * sin(TAU * 220.0 * t) * exp(-4.8 * t)
					+ 0.18 * sin(TAU * 329.63 * t) * exp(-6.2 * t)
				) * horn_swell
				var strike_clang := 0.26 * band * exp(-24.0 * t)
				v = base_bronze + strike_clang
			"lotus_flute_slash":
				# Soft umbrella-silk air swish + jade flute fifth overtone (林楚汐).
				var silk := (0.50 * band + 0.22 * high) * pow(sin(ph * PI), 1.8) * 0.70
				var flute_env := sin(minf(1.0, t / 0.03) * PI * 0.5) * exp(-7.5 * t)
				var vib := 1.0 + 0.006 * sin(TAU * 5.5 * t)
				var flute := (0.46 * sin(TAU * 784.0 * vib * t) + 0.24 * sin(TAU * 1176.0 * vib * t) + 0.10 * sin(TAU * 1568.0 * t)) * flute_env
				v = silk + flute
			"crimson_flame_burst":
				# Twin-blade scrape + roaring flame bloom + spear-tip whine (祝红缨).
				var scrape := (0.62 * high + 0.30 * sin(TAU * maxf(400.0, 2300.0 - 5200.0 * t) * t)) * exp(-30.0 * t)
				var bloom := 0.70 * low * sin(minf(1.0, t / 0.05) * PI * 0.5) * exp(-7.0 * t) * (0.8 + 0.2 * sin(TAU * 23.0 * t))
				var thump := 0.66 * sin(TAU * (120.0 * exp(-18.0 * t) + 54.0) * t) * exp(-15.0 * t)
				v = scrape + bloom + thump
			"opera_mask_gong":
				# Sichuan-opera small gong descending glide + clapper crack (莫笑生).
				var glide_f := 980.0 * exp(-2.6 * t) + 420.0
				var gong := (0.55 * sin(TAU * glide_f * t) + 0.24 * sin(TAU * glide_f * 1.52 * t)) * exp(-5.5 * t)
				var clapper := (0.78 * high + 0.40 * sin(TAU * 2400.0 * t)) * exp(-160.0 * t)
				v = gong + clapper
			"heavy_iron_bell":
				# 82 Hz black-iron bell body + ground quake (萧止戈).
				var bell := (
					0.72 * sin(TAU * 82.0 * t) * exp(-3.2 * t)
					+ 0.40 * sin(TAU * 197.0 * t) * exp(-4.4 * t)
					+ 0.22 * sin(TAU * 413.0 * t) * exp(-7.0 * t)
				)
				var quake := (0.66 * low + 0.36 * band) * exp(-11.0 * t)
				var hit := 0.55 * high * exp(-120.0 * t)
				v = bell + quake + hit
			"heroine_combo_duet":
				# Flute + gong unison and a twin weapon clash (双城红颜合击).
				var fl_env := sin(minf(1.0, t / 0.04) * PI * 0.5) * exp(-4.2 * t)
				var fl := (0.36 * sin(TAU * 880.0 * t) + 0.20 * sin(TAU * 1320.0 * t)) * fl_env
				var gg := (0.48 * sin(TAU * 146.8 * t) + 0.30 * sin(TAU * 220.0 * t)) * exp(-3.6 * t)
				var clash_t := maxf(0.0, t - 0.09)
				var clash := (0.52 * sin(TAU * 2140.0 * clash_t) + 0.40 * high) * exp(-38.0 * clash_t) * (1.0 if t >= 0.09 else 0.0)
				v = fl + gg + clash
			"iron_disarm_clang":
				# Dulled heavy iron disarm clatter + deep blunt knockback thud (萧止戈·无锋缴械).
				var blunt := 0.78 * sin(TAU * (138.0 * exp(-15.0 * t) + 52.0) * t) * exp(-12.0 * t)
				var clatter := (0.52 * sin(TAU * 760.0 * t) + 0.36 * sin(TAU * 1190.0 * t)) * exp(-18.0 * t)
				var scrape_i := (0.54 * band + 0.34 * high) * exp(-34.0 * t)
				v = blunt + clatter + scrape_i
			"seal_array_pulse":
				# Deep bronze-bell Qi-suppression hum sweeping downward (萧止戈·归寂封剑压气).
				var sweep_f := 196.0 * exp(-2.2 * t) + 72.0
				var sub_aura := (0.68 * sin(TAU * sweep_f * t) + 0.34 * sin(TAU * sweep_f * 1.498 * t)) * sin(minf(1.0, ph * 2.5) * PI * 0.5) * exp(-3.4 * t)
				var bronze_m := 0.26 * sin(TAU * 392.0 * t) * exp(-7.0 * t)
				v = sub_aura + bronze_m + 0.14 * low * exp(-6.0 * t)
			"mask_shatter_chime":
				# Crisp porcelain crack transient + descending Sichuan-opera gong shimmer (莫笑生·破相碎面).
				var crack := (0.72 * high + 0.52 * sin(TAU * 2950.0 * t) + 0.36 * sin(TAU * 4180.0 * t)) * exp(-72.0 * t)
				var glide_m := 840.0 * exp(-3.1 * t) + 460.0
				var shimmer := (0.48 * sin(TAU * glide_m * t) + 0.24 * sin(TAU * glide_m * 1.51 * t)) * exp(-6.2 * t)
				v = crack + shimmer
			"perfect_parry_ring":
				# Twin-harmonic jade-steel deflect ring + taut blade impact transient.
				var click := 0.58 * high * exp(-140.0 * t)
				var ring := (0.52 * sin(TAU * 1320.0 * t) + 0.38 * sin(TAU * 1980.0 * t) + 0.24 * sin(TAU * 2640.0 * t)) * exp(-8.5 * t)
				v = click + ring

		# Gentle soft-clipping keeps WebGL peak energy punchy and distortion-free.
		v = tanh(v * 1.12)
		# Ultra-fast 0.4ms attack preserves crisp weapon impact transients while eliminating DC click!
		var env := clampf(minf(t / 0.0004, (duration - t) / 0.012), 0.0, 1.0)
		v *= env
		samples[i] = v
		if absf(v) > max_abs:
			max_abs = absf(v)

	var pcm := PackedByteArray()
	pcm.resize(frames * 2)
	var scale := peak * 32767.0 / max_abs
	for i in frames:
		var s16 := clampi(int(round(samples[i] * scale)), -32768, 32767)
		pcm.encode_s16(i * 2, s16)

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = pcm
	return stream


static func _synth_rain_loop(duration: float) -> AudioStreamWAV:
	var frames := int(round(float(MIX_RATE) * duration))
	var samples := PackedFloat32Array()
	samples.resize(frames)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9091
	var lp := 0.0
	var bp := 0.0
	for i in frames:
		var wn := rng.randf_range(-1.0, 1.0)
		lp += 0.08 * (wn - lp)
		bp += 0.34 * (wn - bp)
		var patter := (bp - lp) * 0.55 + (wn - bp) * 0.22
		# Occasional soft eaves droplet plink
		var t := float(i) / float(MIX_RATE)
		var drop_t := fmod(t, 0.35)
		var drip := 0.14 * sin(TAU * (920.0 + 380.0 * drop_t) * drop_t) * exp(-65.0 * drop_t)
		# Smooth crossfade envelope near loop seam
		var seam := minf(1.0, minf(t / 0.04, (duration - t) / 0.04))
		samples[i] = (patter + drip) * seam * 0.38

	var pcm := PackedByteArray()
	pcm.resize(frames * 2)
	for i in frames:
		var s16 := clampi(int(round(samples[i] * 32767.0)), -32768, 32767)
		pcm.encode_s16(i * 2, s16)

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	stream.data = pcm
	return stream
