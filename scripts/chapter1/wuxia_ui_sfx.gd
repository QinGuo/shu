extends Node
class_name WuxiaUiSfx

## Procedural 16-bit PCM Wuxia UI & Action Foley SFX Bus (24 kHz WAV cached in memory).
## Zero external assets, zero AudioWorklet dependency, headless-safe, native WebAudio compatible.

const MIX_RATE := 24000
const POOL_SIZE := 4
const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
const CUES: Array[String] = [
	"page_turn",
	"seal_stamp",
	"type_tick",
	"anvil_clang",
	"water_splash",
	"reel_click",
	"combo_gong",
	"counter_clang",
	"emote_sparkle",
	"emote_heart",
	"emote_exclaim",
	"emote_anger",
	"emote_sweat",
	"emote_qi",
	"scroll_unroll",
	"wood_sword_clack",
	"style_awaken",
	"grad_gong",
	"lantern_chime",
	"stone_step",
	"tea_pour",
]

static var _wav_cache: Dictionary = {}


static func ensure_cached() -> Dictionary:
	if _wav_cache.size() >= CUES.size():
		return _wav_cache
	_wav_cache["page_turn"] = _synth_cue("page_turn", 0.110, 0.58)
	_wav_cache["seal_stamp"] = _synth_cue("seal_stamp", 0.130, 0.78)
	_wav_cache["type_tick"] = _synth_cue("type_tick", 0.032, 0.42)
	_wav_cache["anvil_clang"] = _synth_cue("anvil_clang", 0.310, 0.92)
	_wav_cache["water_splash"] = _synth_cue("water_splash", 0.240, 0.72)
	_wav_cache["reel_click"] = _synth_cue("reel_click", 0.045, 0.62)
	_wav_cache["combo_gong"] = _synth_cue("combo_gong", 0.520, 0.88)
	_wav_cache["counter_clang"] = _synth_cue("counter_clang", 0.270, 0.90)
	_wav_cache["emote_sparkle"] = _synth_cue("emote_sparkle", 0.260, 0.70)
	_wav_cache["emote_heart"] = _synth_cue("emote_heart", 0.280, 0.68)
	_wav_cache["emote_exclaim"] = _synth_cue("emote_exclaim", 0.150, 0.76)
	_wav_cache["emote_anger"] = _synth_cue("emote_anger", 0.200, 0.80)
	_wav_cache["emote_sweat"] = _synth_cue("emote_sweat", 0.220, 0.66)
	_wav_cache["emote_qi"] = _synth_cue("emote_qi", 0.300, 0.78)
	_wav_cache["scroll_unroll"] = _synth_cue("scroll_unroll", 0.220, 0.60)
	_wav_cache["wood_sword_clack"] = _synth_cue("wood_sword_clack", 0.180, 0.85)
	_wav_cache["style_awaken"] = _synth_cue("style_awaken", 0.420, 0.78)
	_wav_cache["grad_gong"] = _synth_cue("grad_gong", 0.680, 0.88)
	_wav_cache["lantern_chime"] = _synth_cue("lantern_chime", 0.280, 0.68)
	_wav_cache["stone_step"] = _synth_cue("stone_step", 0.055, 0.42)
	_wav_cache["tea_pour"] = _synth_cue("tea_pour", 0.360, 0.56)
	return _wav_cache


static func play_for_emote(host: Node, emote_id: String, volume_db := -7.5) -> void:
	var cue := ""
	match emote_id:
		"sparkle", "music":
			cue = "emote_sparkle"
		"heart":
			cue = "emote_heart"
		"exclaim", "question":
			cue = "emote_exclaim"
		"anger":
			cue = "emote_anger"
		"sweat", "zzz", "dots":
			cue = "emote_sweat"
		"qi":
			cue = "emote_qi"
	if not cue.is_empty():
		play(host, cue, volume_db, 0.06)


static func play(host: Node, cue_id: String, volume_db := -5.0, pitch_jitter := 0.05) -> void:
	if host == null or not host.is_inside_tree() or DisplayServer.get_name() == "headless" or SettingsStore.is_sfx_muted():
		return
	var tree := host.get_tree()
	if tree == null or tree.root == null:
		return
	ensure_cached()
	if not _wav_cache.has(cue_id):
		return
	var bus := tree.root.get_node_or_null("WuxiaUiSfxBus")
	if bus == null:
		bus = Node.new()
		bus.name = "WuxiaUiSfxBus"
		var players: Array[AudioStreamPlayer] = []
		for i: int in POOL_SIZE:
			var p := AudioStreamPlayer.new()
			p.name = "SfxP_%d" % i
			bus.add_child(p)
			players.append(p)
		bus.set_meta("players", players)
		bus.set_meta("cursor", 0)
		tree.root.add_child(bus)
	var plist: Array = bus.get_meta("players", [])
	if plist.is_empty():
		return
	var cur := int(bus.get_meta("cursor", 0))
	bus.set_meta("cursor", cur + 1)
	var player := plist[cur % plist.size()] as AudioStreamPlayer
	if player == null:
		return
	player.stream = _wav_cache[cue_id] as AudioStreamWAV
	player.volume_db = volume_db + SettingsStore.sfx_db_offset()
	player.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	player.play()


static func _synth_cue(kind: String, duration: float, peak: float) -> AudioStreamWAV:
	var frames := int(round(float(MIX_RATE) * duration))
	var samples := PackedFloat32Array()
	samples.resize(frames)
	var rng := RandomNumberGenerator.new()
	rng.seed = kind.hash()
	var low := 0.0
	var mid := 0.0
	var max_abs := 0.0001

	for i: int in frames:
		var t := float(i) / float(MIX_RATE)
		var ph := t / maxf(0.001, duration)
		var wn := rng.randf_range(-1.0, 1.0)
		low += 0.08 * (wn - low)
		mid += 0.34 * (wn - mid)
		var s := 0.0
		match kind:
			"page_turn":
				var env := sin(PI * ph) * exp(-ph * 2.2)
				s = (mid - low * 0.65) * env * 1.15
			"seal_stamp":
				var thump := sin(TAU * lerpf(190.0, 72.0, minf(1.0, ph * 2.4)) * t) * exp(-ph * 6.0)
				var click := sin(TAU * 760.0 * t) * exp(-ph * 22.0) * 0.35
				s = thump + click + low * exp(-ph * 9.0) * 0.25
			"type_tick":
				var tick_env := exp(-ph * 18.0)
				s = (sin(TAU * 920.0 * t) * 0.55 + (mid - low) * 0.45) * tick_env
			"anvil_clang":
				var env := exp(-ph * 4.5)
				var modes := (
					sin(TAU * 1120.0 * t) * 0.55
					+ sin(TAU * 1685.0 * t) * 0.42
					+ sin(TAU * 2540.0 * t) * 0.30
					+ sin(TAU * 3610.0 * t) * 0.18
				)
				s = modes * env + mid * exp(-ph * 20.0) * 0.45
			"water_splash":
				var env := sin(PI * clampf(ph * 1.1, 0.0, 1.0)) * exp(-ph * 3.0)
				var drop := sin(TAU * lerpf(420.0, 880.0, ph) * t) * exp(-ph * 8.0) * 0.35
				s = (mid - low * 0.4) * env * 1.1 + drop
			"reel_click":
				var env := exp(-ph * 14.0)
				s = (sin(TAU * 1480.0 * t) * 0.5 + sin(TAU * 540.0 * t) * 0.4) * env
			"combo_gong":
				var atk := minf(1.0, ph * 16.0)
				var env := atk * exp(-ph * 3.2)
				var gong := (
					sin(TAU * 146.8 * t) * 0.55
					+ sin(TAU * 220.2 * t) * 0.36
					+ sin(TAU * 330.0 * t) * 0.24
					+ sin(TAU * 488.0 * t) * 0.14
				)
				s = gong * env + low * exp(-ph * 7.0) * 0.30
			"counter_clang":
				var env := exp(-ph * 5.2)
				s = (sin(TAU * 1340.0 * t) * 0.60 + sin(TAU * 2120.0 * t) * 0.42 + sin(TAU * 3290.0 * t) * 0.24) * env + wn * exp(-ph * 22.0) * 0.35
			"emote_sparkle":
				var seg := 0 if ph < 0.33 else (1 if ph < 0.66 else 2)
				var f_arr := [1046.5, 1318.5, 1568.0]
				var freq := float(f_arr[seg])
				var lph := fmod(ph * 3.0, 1.0)
				s = (sin(TAU * freq * t) * 0.7 + sin(TAU * freq * 2.0 * t) * 0.25) * exp(-lph * 5.5)
			"emote_heart":
				var freq_h := 587.3 if ph < 0.42 else 880.0
				var env_h := exp(-fmod(ph * 2.1, 1.0) * 4.5) * (1.0 - ph * 0.25)
				s = (sin(TAU * freq_h * t) * 0.72 + sin(TAU * freq_h * 1.5 * t) * 0.22) * env_h
			"emote_exclaim":
				var freq_e := lerpf(520.0, 1180.0, minf(1.0, ph * 1.6))
				s = sin(TAU * freq_e * t) * exp(-ph * 9.0) + mid * exp(-ph * 24.0) * 0.45
			"emote_anger":
				var th := sin(TAU * lerpf(150.0, 68.0, ph) * t) * exp(-ph * 7.0)
				var buzz := sin(TAU * 290.0 * t) * sin(TAU * 42.0 * t) * exp(-ph * 8.0) * 0.45
				s = th + buzz
			"emote_sweat":
				var freq_s := lerpf(860.0, 320.0, ph)
				s = (sin(TAU * freq_s * t) * 0.7 + mid * 0.2) * exp(-ph * 6.0)
			"emote_qi":
				var env_q := sin(PI * minf(1.0, ph * 1.1)) * exp(-ph * 3.8)
				var ring := sin(TAU * 1244.5 * t) * 0.45 + sin(TAU * 1864.7 * t) * 0.30
				s = (ring + (mid - low) * 0.40) * env_q
			"scroll_unroll":
				var sw_env := sin(PI * ph) * exp(-ph * 1.6)
				var roller_tap := sin(TAU * 310.0 * t) * exp(-maxf(0.0, ph - 0.72) * 32.0) * (1.0 if ph > 0.72 else 0.0) * 0.55
				s = (mid - low * 0.5) * sw_env * 1.05 + roller_tap
			"wood_sword_clack":
				var hit1 := exp(-ph * 26.0) * (sin(TAU * 680.0 * t) * 0.65 + sin(TAU * 1190.0 * t) * 0.35 + mid * 0.45)
				var ph2 := maxf(0.0, ph - 0.42)
				var hit2 := (exp(-ph2 * 28.0) * (sin(TAU * 760.0 * t) * 0.68 + sin(TAU * 1340.0 * t) * 0.36 + mid * 0.40)) if ph > 0.42 else 0.0
				s = hit1 * 0.85 + hit2
			"style_awaken":
				var arp := [587.3, 740.0, 880.0, 1174.7]
				var st_i := mini(3, int(ph * 4.0))
				var sf := float(arp[st_i])
				var sph := fmod(ph * 4.0, 1.0)
				var s_env := exp(-sph * 3.8) * (0.65 + 0.35 * (1.0 - ph))
				s = (sin(TAU * sf * t) * 0.70 + sin(TAU * sf * 2.0 * t) * 0.25 + sin(TAU * 1760.0 * t) * 0.12) * s_env
			"grad_gong":
				var g_atk := minf(1.0, ph * 14.0)
				var g_env := g_atk * exp(-ph * 2.6)
				var g_tone := (
					sin(TAU * 130.8 * t) * 0.58
					+ sin(TAU * 196.0 * t) * 0.36
					+ sin(TAU * 293.7 * t) * 0.25
					+ sin(TAU * 440.0 * t) * 0.15
				)
				var seal_thump := sin(TAU * 115.0 * t) * exp(-maxf(0.0, ph - 0.55) * 18.0) * (0.45 if ph > 0.55 else 0.0)
				s = g_tone * g_env + seal_thump
			"lantern_chime":
				var lc_env := exp(-ph * 4.8)
				s = (sin(TAU * 987.8 * t) * 0.58 + sin(TAU * 1480.0 * t) * 0.34 + sin(TAU * 2217.5 * t) * 0.18) * lc_env
			"stone_step":
				var st_env := exp(-ph * 22.0)
				s = (sin(TAU * lerpf(155.0, 65.0, ph) * t) * 0.62 + (mid - low) * 0.38) * st_env
			"tea_pour":
				var tp_env := sin(PI * minf(1.0, ph * 1.15)) * exp(-ph * 1.6)
				var gurgle := sin(TAU * (520.0 + sin(TAU * 11.0 * t) * 140.0) * t) * 0.28
				s = ((mid - low * 0.5) * 0.85 + gurgle) * tp_env
		samples[i] = s
		max_abs = maxf(max_abs, absf(s))

	var pcm := PackedByteArray()
	pcm.resize(frames * 2)
	var norm := (peak * 32767.0) / max_abs
	for i: int in frames:
		var v := clampi(int(round(samples[i] * norm)), -32767, 32767)
		pcm.encode_s16(i * 2, v)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = pcm
	return wav
