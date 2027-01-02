extends PanelContainer
class_name Chapter1StoryTheatreOverlay

## 完整江湖主线交互剧情剧场（复用 XiakeCharacterActor 多表情演剧 + 角色志向抉择）

signal scene_completed(scene_id: String, choice_idx: int)
signal early_ending_reached(ending_id: String, flag_name: String, title: String)
signal closed

const Director := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const ActorCls := preload("res://scripts/chapter1/xiake_character_actor.gd")
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const WuxiaVoiceStreamer := preload("res://scripts/chapter1/wuxia_voice_streamer.gd")
const AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")
const CityPackStreamerCls := preload("res://scripts/chapter1/city_pack_streamer.gd")
const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")

const LIVING_CG_SHADER_CODE := """shader_type canvas_item;
uniform float u_time = 0.0;
uniform float motion_strength : hint_range(0.0, 1.0) = 1.0;
uniform float fire_flicker : hint_range(0.0, 1.0) = 0.0;
uniform float water_shimmer : hint_range(0.0, 1.0) = 0.0;
uniform float cas_sharp : hint_range(0.0, 0.4) = 0.18;

void fragment() {
	vec2 uv = UV;
	if (motion_strength > 0.01) {
		// Gentle breathing zoom + pan so borders never clip
		vec2 drift = vec2(sin(u_time * 0.19) * 0.0055, cos(u_time * 0.13) * 0.0038) * motion_strength;
		uv = (uv - vec2(0.5)) / (1.0 + 0.018 * motion_strength) + vec2(0.5) + drift;
		// Peripheral hair/silk/foliage micro-wave (center faces remain rock-solid!)
		float edge_m = smoothstep(0.24, 0.56, distance(UV, vec2(0.5, 0.42)));
		float hem_m = smoothstep(0.62, 0.96, UV.y);
		float sway_m = max(edge_m * 0.8, hem_m) * motion_strength;
		uv.x += sin(u_time * 1.45 + UV.y * 7.5 + UV.x * 3.8) * 0.0011 * sway_m;
		uv = clamp(uv, vec2(0.001), vec2(0.999));
	}
	vec4 base = texture(TEXTURE, uv);
	vec3 col = base.rgb;
	if (cas_sharp > 0.01) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		vec3 n_avg = (
			texture(TEXTURE, uv + vec2(px.x, 0.0)).rgb +
			texture(TEXTURE, uv - vec2(px.x, 0.0)).rgb +
			texture(TEXTURE, uv + vec2(0.0, px.y)).rgb +
			texture(TEXTURE, uv - vec2(0.0, px.y)).rgb
		) * 0.25;
		col = clamp(col + clamp(col - n_avg, vec3(-0.08), vec3(0.08)) * cas_sharp, vec3(0.0), vec3(1.0));
	}
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	if (fire_flicker > 0.01) {
		float warm_m = step(col.b * 1.28, col.r) * step(col.g * 1.05, col.r) * smoothstep(0.46, 0.82, lum);
		float flk = (sin(u_time * 4.8 + uv.x * 16.0) * 0.6 + sin(u_time * 10.3 - uv.y * 11.0) * 0.4) * 0.11 * fire_flicker;
		col *= (1.0 + warm_m * flk);
	}
	if (water_shimmer > 0.01 && UV.y > 0.48) {
		float cool_m = smoothstep(-0.03, 0.10, col.b - col.r * 0.92) * smoothstep(0.48, 0.66, UV.y);
		float gl = smoothstep(0.68, 0.96, sin(uv.x * 76.0 + u_time * 2.1) * cos(uv.y * 104.0 - u_time * 1.6));
		col += vec3(0.82, 0.94, 0.98) * (gl * 0.12 * cool_m * water_shimmer);
	}
	COLOR = vec4(clamp(col, vec3(0.0), vec3(1.08)), base.a);
}
"""

const THEATRE_INK_VIGNETTE_SHADER_CODE := """shader_type canvas_item;
uniform float is_cg : hint_range(0.0, 1.0) = 0.0;
uniform float focus_side : hint_range(-1.0, 1.0) = 0.0;
uniform vec3 speaker_halo_col = vec3(0.95, 0.82, 0.56);

void fragment() {
	float top_ink = (1.0 - smoothstep(0.0, 0.13, UV.y)) * 0.24;
	float bot_ink = smoothstep(0.58, 0.96, UV.y) * mix(0.44, 0.34, is_cg);
	float mid_base = mix(0.08, 0.03, is_cg);
	float ink_a = clamp(mid_base + top_ink + bot_ink, 0.0, 0.64);
	vec3 ink_col = vec3(0.06, 0.055, 0.05);
	float halo_a = 0.0;
	if (is_cg < 0.5 && abs(focus_side) > 0.05) {
		float spk_x = (focus_side < 0.0) ? 0.23 : 0.77;
		float lst_x = (focus_side < 0.0) ? 0.77 : 0.23;
		float d_lst = distance(UV * vec2(1.15, 1.0), vec2(lst_x * 1.15, 0.46));
		ink_a = clamp(ink_a + (1.0 - smoothstep(0.18, 0.56, d_lst)) * 0.12, 0.0, 0.68);
		float d_spk = distance(UV * vec2(1.15, 1.0), vec2(spk_x * 1.15, 0.44));
		halo_a = exp(-d_spk * d_spk * 6.5) * 0.13;
	}
	vec3 out_col = mix(ink_col, speaker_halo_col, clamp(halo_a / max(0.001, ink_a + halo_a), 0.0, 0.85));
	float out_a = clamp(ink_a + halo_a * 0.55, 0.0, 0.72);
	COLOR = vec4(out_col, out_a);
}
"""

static var _living_cg_shader: Shader = null
static var _ink_vignette_shader: Shader = null


static func create_living_cg_material(scene_hint: String) -> ShaderMaterial:
	if _living_cg_shader == null:
		_living_cg_shader = Shader.new()
		_living_cg_shader.code = LIVING_CG_SHADER_CODE
	var mat := ShaderMaterial.new()
	mat.shader = _living_cg_shader
	var low := scene_hint.to_lower()
	var high_q := int(SettingsStore.graphics_profile().get("shadow_taps", 12)) >= 12
	var lite_q := int(SettingsStore.graphics_profile().get("shadow_taps", 12)) <= 4
	var has_fire := ("fire" in low) or ("night" in low) or ("market" in low) or ("teahouse" in low) or ("lantern" in low) or ("火" in low) or ("灯" in low) or ("茶寮" in low) or ("夜" in low)
	var has_water := ("bridge" in low) or ("river" in low) or ("rain" in low) or ("westlake" in low) or ("hangzhou" in low) or ("sluice" in low) or ("wanli" in low) or ("桥" in low) or ("雨" in low) or ("湖" in low) or ("水" in low)
	mat.set_shader_parameter("motion_strength", 0.0 if lite_q else 1.0)
	mat.set_shader_parameter("fire_flicker", 1.0 if has_fire else 0.0)
	mat.set_shader_parameter("water_shimmer", 1.0 if has_water else 0.0)
	mat.set_shader_parameter("cas_sharp", 0.18 if high_q else 0.0)
	return mat


static func create_ink_vignette_material(is_cg_flag: bool, halo_col: Color) -> ShaderMaterial:
	if _ink_vignette_shader == null:
		_ink_vignette_shader = Shader.new()
		_ink_vignette_shader.code = THEATRE_INK_VIGNETTE_SHADER_CODE
	var mat := ShaderMaterial.new()
	mat.shader = _ink_vignette_shader
	mat.set_shader_parameter("is_cg", 1.0 if is_cg_flag else 0.0)
	mat.set_shader_parameter("focus_side", 0.0)
	mat.set_shader_parameter("speaker_halo_col", Vector3(halo_col.r, halo_col.g, halo_col.b))
	return mat


static func mote_kind_for_hint(scene_hint: String) -> String:
	var low := scene_hint.to_lower()
	if ("fire" in low) or ("火" in low) or ("焚" in low) or ("alchemy" in low):
		return "ember"
	if ("snow" in low) or ("frost" in low) or ("north_pass" in low) or ("雪" in low) or ("霜" in low):
		return "snow"
	if ("rain" in low) or ("teahouse" in low) or ("tingyu" in low) or ("corridor" in low) or ("雨" in low):
		return "rain"
	if ("ginkgo" in low) or ("autumn" in low) or ("maple" in low) or ("银杏" in low) or ("秋" in low) or ("枫" in low):
		return "ginkgo"
	if ("chuxi" in low) or ("westlake" in low) or ("baishi" in low) or ("lotus" in low) or ("拜师" in low) or ("荷" in low):
		return "blossom"
	return "dust"

const PAPER := Color("#f7efe0")
const INK := Color("#2a221b")
const JADE := Color("#2d6355")
const CRIMSON := Color("#8a3529")
const GOLD := Color("#c69a47")
const GOLD_BRIGHT := Color("#ffe082")
const TYPEWRITER_CPS := 42.0

var _scene_id: String = ""
var _scene_def: Dictionary = {}
var _beats: Array = []
var _beat_idx: int = 0
var _hero_actor: Control
var _npc_actor: Control
var _hero_slot: Control
var _npc_slot: Control
var _cur_npc_id: String = ""
var _dlg_scroll: _StoryBottomScroll
var _active_dock_h: float = 168.0
var _showing_choices: bool = false
var _choice_count: int = 0
var _choice_scroll_target_h: float = 0.0
var _dlg_avatar_frame: PanelContainer
var _dlg_avatar_rect: TextureRect
var _avatar_pop_tween: Tween
var _speaker_pill: PanelContainer
var _speaker_lbl: Label
var _speaker_mood_pill: PanelContainer
var _speaker_mood_lbl: Label
var _text_lbl: Label
var _step_lbl: Label
var _action_row: HBoxContainer
var _choices_box: GridContainer
var _choices_scroll: ScrollContainer
var _early_confirm_panel: PanelContainer
var _early_card_panel: PanelContainer
var _bg_rect: TextureRect
var _living_cg_mat: ShaderMaterial
var _shade_mat: ShaderMaterial
var _motes_layer: Control
var _living_t: float = 0.0
var _fx_flash_rect: ColorRect
var _has_story_cg: bool = false
var _ken_burns_t: float = 0.0
var _auto_play: bool = false
var _auto_timer: float = 0.0
var _auto_btn: Button
var _history_btn: Button
var _skip_btn: Button
var _ch_lbl: Label
var _history_panel: PanelContainer
var _history_list: VBoxContainer
var _history_lines: Array[Dictionary] = []
var _top_bar: PanelContainer
var _dlg_margin: MarginContainer
var _typing_full_text: String = ""
var _typing_chars: float = 0.0
var _typing_done: bool = true
var _typing_pause_sec: float = 0.0
var _typing_last_vis: int = 0
var _fx_shake_t: float = 0.0
var _chosen_idx: int = -1
var _in_choice_reaction: bool = false
var _voice_auto_elapsed: float = 0.0

const PUNCT_PAUSE_TABLE: Dictionary = {
	"，": 0.075,
	"、": 0.060,
	"；": 0.115,
	"：": 0.115,
	"。": 0.175,
	"！": 0.210,
	"？": 0.210,
	"…": 0.240,
	"—": 0.145,
}


static func punctuation_pause_for_char(ch: String) -> float:
	return float(PUNCT_PAUSE_TABLE.get(ch, 0.0))


func _init() -> void:
	name = "Chapter1StoryTheatreOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1390
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.16, 0.19, 0.17, 0.56)
	add_theme_stylebox_override("panel", bg)


func open_scene(scene_id: String, theme_res: Theme = null, story_flags: Dictionary = {}) -> void:
	_scene_id = scene_id
	_scene_def = Director.get_story_scene(scene_id, story_flags)
	_beats = (_scene_def.get("beats", []) as Array).duplicate(true)
	_beat_idx = 0
	WuxiaVoiceStreamer.prefetch_manifest(self)
	_chosen_idx = -1
	_in_choice_reaction = false
	if theme_res != null:
		theme = theme_res
	_build_ui()
	_apply_beat(0, false)
	if not _scene_id.is_empty():
		AchDir.record_theatre_activity(_scene_id, false)
	WuxiaUiSfx.play(self, "scroll_unroll", -6.0)


func _pill_style(bg: Color, brd: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = brd
	s.set_border_width_all(2)
	s.set_corner_radius_all(8)
	s.set_content_margin_all(10)
	return s


static func resolve_backdrop_path(requested_path: String) -> String:
	if not requested_path.is_empty() and ResourceLoader.exists(requested_path):
		return requested_path
	var low := requested_path.to_lower()
	if "chengdu" in low or "wanli" in low or "market" in low or "autumn" in low:
		return "res://assets/art/stroll_scenes/stroll_market_street.webp"
	if "hangzhou" in low or "westlake" in low or "tingyu" in low or "bamboo" in low:
		return "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp"
	if "herb" in low:
		return "res://assets/art/stroll_scenes/stroll_herb_valley.webp"
	if "teahouse" in low:
		return "res://assets/art/stroll_scenes/stroll_teahouse_rain.webp"
	if "cangxuan" in low or "tianheng" in low or "wentian" in low or "north_pass" in low or "pine" in low or "qingcheng" in low:
		return "res://assets/art/stroll_scenes/stroll_pine_cliff.webp"
	return "res://assets/art/stroll_scenes/stroll_corridor.webp"


func _build_ui() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_hero_actor = null
	_npc_actor = null
	_hero_slot = null
	_npc_slot = null
	_dlg_scroll = null
	_active_dock_h = 168.0
	_showing_choices = false
	_choice_count = 0
	_choice_scroll_target_h = 0.0
	_dlg_avatar_frame = null
	_dlg_avatar_rect = null
	if _avatar_pop_tween != null and _avatar_pop_tween.is_valid():
		_avatar_pop_tween.kill()
	_avatar_pop_tween = null
	_speaker_pill = null
	_speaker_mood_pill = null
	_speaker_mood_lbl = null
	_bg_rect = null
	_fx_flash_rect = null
	_has_story_cg = false
	_ken_burns_t = 0.0
	_fx_shake_t = 0.0
	_typing_full_text = ""
	_typing_chars = 0.0
	_typing_done = true
	_auto_play = false
	_auto_timer = 0.0
	_auto_btn = null
	_history_btn = null
	_skip_btn = null
	_ch_lbl = null
	_history_panel = null
	_history_list = null
	_history_lines.clear()
	_early_confirm_panel = null
	_early_card_panel = null
	_cur_npc_id = ""

	var stage := Control.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.clip_contents = true
	add_child(stage)

	var opaque_base := ColorRect.new()
	opaque_base.name = "StoryOpaqueBase"
	opaque_base.color = Color("#141917")
	opaque_base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	opaque_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(opaque_base)

	var cg_path := str(_scene_def.get("cg_path", ""))
	var bd_path := str(_scene_def.get("backdrop", "res://assets/art/stroll_scenes/stroll_corridor.webp"))
	var has_story_cg := not cg_path.is_empty() and ResourceLoader.exists(cg_path)
	_has_story_cg = has_story_cg
	var active_bg_path := cg_path if has_story_cg else resolve_backdrop_path(bd_path)
	var scene_hint := "%s %s %s %s" % [active_bg_path, cg_path, str(_scene_def.get("title", "")), str(_scene_def.get("scene_id", ""))]
	_living_cg_mat = create_living_cg_material(scene_hint)
	if ResourceLoader.exists(active_bg_path):
		var bg_rect := TextureRect.new()
		bg_rect.texture = load(active_bg_path) as Texture2D
		bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bg_rect.material = _living_cg_mat
		stage.add_child(bg_rect)
		_bg_rect = bg_rect

	var env_ctx_init := _infer_env_lighting()
	var init_prof := ActorCls.environment_profile(str(env_ctx_init["scene_id"]), str(env_ctx_init["tod_id"]), str(env_ctx_init["weather_id"]))
	var init_halo := init_prof.get("rim_color", Color(0.95, 0.82, 0.56)) as Color
	_shade_mat = create_ink_vignette_material(has_story_cg, init_halo)
	var shade := ColorRect.new()
	shade.name = "StoryInkVignette"
	shade.color = Color.WHITE
	shade.material = _shade_mat
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(shade)

	var motes_l := _StoryLivingMotesLayer.new()
	motes_l.name = "StoryLivingMotesLayer"
	motes_l.mote_kind = mote_kind_for_hint(scene_hint)
	motes_l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	motes_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(motes_l)
	_motes_layer = motes_l
	if not cg_path.is_empty() and not has_story_cg:
		CityPackStreamerCls.ensure_sword_arts_loaded(self, func() -> void:
			if is_instance_valid(self) and is_instance_valid(_bg_rect) and ResourceLoader.exists(cg_path):
				var cg_tex := load(cg_path) as Texture2D
				if cg_tex != null:
					_bg_rect.texture = cg_tex
					_has_story_cg = true
					if _shade_mat != null:
						_shade_mat.set_shader_parameter("is_cg", 1.0)
					if is_instance_valid(_hero_slot):
						_hero_slot.visible = false
					if is_instance_valid(_npc_slot):
						_npc_slot.visible = false
					var mist_n := stage.get_node_or_null("StoryForegroundMist")
					if is_instance_valid(mist_n) and mist_n is CanvasItem:
						(mist_n as CanvasItem).visible = false
		)

	_fx_flash_rect = ColorRect.new()
	_fx_flash_rect.name = "StoryFxFlashRect"
	_fx_flash_rect.color = Color(1.0, 0.98, 0.93, 0.0)
	_fx_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_flash_rect.z_index = 18
	stage.add_child(_fx_flash_rect)

	# Top chapter bar
	var top_bar := PanelContainer.new()
	_top_bar = top_bar
	top_bar.anchor_left = 0.03
	top_bar.anchor_right = 0.97
	top_bar.offset_top = 18
	top_bar.offset_bottom = 66
	top_bar.add_theme_stylebox_override("panel", _pill_style(Color(0.11, 0.14, 0.12, 0.90), GOLD))
	stage.add_child(top_bar)
	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 12)
	top_bar.add_child(trow)

	var ch_lbl := Label.new()
	_ch_lbl = ch_lbl
	ch_lbl.text = "【%s】%s" % [str(_scene_def.get("chapter", "")), str(_scene_def.get("title", ""))]
	ch_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ch_lbl.add_theme_font_size_override("font_size", 20)
	ch_lbl.add_theme_color_override("font_color", GOLD_BRIGHT)
	trow.add_child(ch_lbl)

	_step_lbl = Label.new()
	_step_lbl.add_theme_font_size_override("font_size", 15)
	_step_lbl.add_theme_color_override("font_color", Color("#efe5d0"))
	trow.add_child(_step_lbl)

	_auto_btn = Button.new()
	_auto_btn.name = "StoryAutoPlayButton"
	_auto_btn.text = "自动演剧：关"
	_auto_btn.focus_mode = Control.FOCUS_NONE
	_auto_btn.add_theme_font_size_override("font_size", 15)
	_auto_btn.add_theme_stylebox_override("normal", _pill_style(Color("#25372f"), GOLD))
	_auto_btn.add_theme_color_override("font_color", Color("#fff6da"))
	_auto_btn.pressed.connect(_toggle_auto_play)
	trow.add_child(_auto_btn)

	_history_btn = Button.new()
	_history_btn.name = "StoryHistoryButton"
	_history_btn.text = "对白回看"
	_history_btn.focus_mode = Control.FOCUS_NONE
	_history_btn.add_theme_font_size_override("font_size", 15)
	_history_btn.add_theme_stylebox_override("normal", _pill_style(Color("#2a2c38"), GOLD))
	_history_btn.add_theme_color_override("font_color", Color("#fff6da"))
	_history_btn.pressed.connect(_open_history_panel)
	trow.add_child(_history_btn)

	if bool(_scene_def.get("allow_skip", true)):
		var skip_b := Button.new()
		_skip_btn = skip_b
		skip_b.name = "StorySkipButton"
		skip_b.text = "略过此幕 ▶"
		skip_b.focus_mode = Control.FOCUS_NONE
		skip_b.add_theme_font_size_override("font_size", 15)
		skip_b.add_theme_stylebox_override("normal", _pill_style(Color("#36261d"), GOLD))
		skip_b.add_theme_color_override("font_color", Color("#fff6da"))
		skip_b.pressed.connect(func() -> void: _emit_finish(_chosen_idx if _chosen_idx >= 0 else -1))
		trow.add_child(skip_b)

	# Left Hero Actor & Right NPC Container (standing cleanly above bottom Song-paper scroll)
	var env_ctx := _infer_env_lighting()
	var hero_slot := Control.new()
	_hero_slot = hero_slot
	hero_slot.anchor_left = 0.08
	hero_slot.anchor_right = 0.38
	hero_slot.anchor_top = 0.0
	hero_slot.anchor_bottom = 1.0
	hero_slot.offset_top = 74.0
	hero_slot.offset_bottom = -188.0
	hero_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_slot.visible = not has_story_cg
	stage.add_child(hero_slot)
	var ha: Control = ActorCls.new()
	ha.name = "StoryHeroActor"
	ha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ha.call("configure", "jiang", null, true)
	ha.call("set_environment_lighting", str(env_ctx["scene_id"]), str(env_ctx["tod_id"]), str(env_ctx["weather_id"]))
	ha.call("set_framing_mode", "bust_closeup")
	hero_slot.add_child(ha)
	_hero_actor = ha

	var npc_slot := Control.new()
	_npc_slot = npc_slot
	npc_slot.name = "StoryNpcSlot"
	npc_slot.anchor_left = 0.62
	npc_slot.anchor_right = 0.92
	npc_slot.anchor_top = 0.0
	npc_slot.anchor_bottom = 1.0
	npc_slot.offset_top = 74.0
	npc_slot.offset_bottom = -188.0
	npc_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	npc_slot.visible = not has_story_cg
	stage.add_child(npc_slot)

	# Foreground ankle-level atmospheric mist feather above the bottom Song-paper scroll
	var fg_mist := VBoxContainer.new()
	fg_mist.name = "StoryForegroundMist"
	fg_mist.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fg_mist.add_theme_constant_override("separation", 0)
	fg_mist.anchor_left = 0.0
	fg_mist.anchor_right = 1.0
	fg_mist.anchor_top = 1.0
	fg_mist.anchor_bottom = 1.0
	fg_mist.offset_top = -270.0
	fg_mist.offset_bottom = -184.0
	var story_prof := ActorCls.environment_profile(str(env_ctx["scene_id"]), str(env_ctx["tod_id"]), str(env_ctx["weather_id"]))
	var story_mist := story_prof.get("mist_color", Color(0.84, 0.87, 0.90)) as Color
	for step_a: float in [0.03, 0.08, 0.14, 0.21]:
		var band := ColorRect.new()
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		band.size_flags_vertical = Control.SIZE_EXPAND_FILL
		band.color = Color(story_mist.r, story_mist.g, story_mist.b, step_a)
		fg_mist.add_child(band)
	fg_mist.visible = not has_story_cg
	stage.add_child(fg_mist)

	# Bottom compact Song-paper Scroll cleanly beneath both standing characters
	var dlg := _StoryBottomScroll.new()
	_dlg_scroll = dlg
	dlg.name = "StoryDialogueBox"
	dlg.anchor_left = 0.0
	dlg.anchor_right = 1.0
	dlg.anchor_top = 1.0
	dlg.anchor_bottom = 1.0
	dlg.offset_left = 52.0
	dlg.offset_right = -52.0
	dlg.offset_top = -182.0
	dlg.offset_bottom = -14.0
	dlg.scroll_clicked.connect(_advance_or_finish_typing)
	stage.add_child(dlg)

	var dm := MarginContainer.new()
	_dlg_margin = dm
	dm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dm.mouse_filter = Control.MOUSE_FILTER_PASS
	dm.add_theme_constant_override("margin_left", 28)
	dm.add_theme_constant_override("margin_right", 28)
	dm.add_theme_constant_override("margin_top", 24)
	dm.add_theme_constant_override("margin_bottom", 12)
	dlg.add_child(dm)

	var dvb := VBoxContainer.new()
	dvb.add_theme_constant_override("separation", 6)
	dm.add_child(dvb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	dvb.add_child(hdr)

	_dlg_avatar_frame = PanelContainer.new()
	_dlg_avatar_frame.name = "StorySpeakerAvatarFrame"
	_dlg_avatar_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var av_st := _pill_style(Color("#faf2e2"), GOLD)
	av_st.set_border_width_all(1)
	av_st.set_corner_radius_all(6)
	av_st.set_content_margin_all(2)
	_dlg_avatar_frame.add_theme_stylebox_override("panel", av_st)
	_dlg_avatar_rect = TextureRect.new()
	_dlg_avatar_rect.name = "StoryDialogueSpeakerAvatar"
	_dlg_avatar_rect.custom_minimum_size = Vector2(42, 42)
	_dlg_avatar_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dlg_avatar_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_dlg_avatar_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dlg_avatar_frame.add_child(_dlg_avatar_rect)
	hdr.add_child(_dlg_avatar_frame)

	var sp_pill := PanelContainer.new()
	_speaker_pill = sp_pill
	var sp_st := _pill_style(CRIMSON, GOLD)
	sp_st.set_content_margin_all(5)
	sp_st.content_margin_left = 10
	sp_st.content_margin_right = 10
	sp_pill.add_theme_stylebox_override("panel", sp_st)
	_speaker_lbl = Label.new()
	_speaker_lbl.name = "StorySpeakerLabel"
	_speaker_lbl.add_theme_font_size_override("font_size", 18)
	_speaker_lbl.add_theme_color_override("font_color", Color("#fff8e6"))
	sp_pill.add_child(_speaker_lbl)
	hdr.add_child(sp_pill)

	_speaker_mood_pill = PanelContainer.new()
	_speaker_mood_pill.name = "StorySpeakerMoodPill"
	_speaker_mood_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_speaker_mood_pill.add_theme_stylebox_override("panel", _pill_style(Color("#e8f2ed"), JADE))
	_speaker_mood_lbl = Label.new()
	_speaker_mood_lbl.name = "StorySpeakerMoodLabel"
	_speaker_mood_lbl.add_theme_font_size_override("font_size", 14)
	_speaker_mood_lbl.add_theme_color_override("font_color", JADE)
	_speaker_mood_pill.add_child(_speaker_mood_lbl)
	hdr.add_child(_speaker_mood_pill)

	var txt_scroll := ScrollContainer.new()
	txt_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	txt_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	txt_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	dvb.add_child(txt_scroll)

	_text_lbl = Label.new()
	_text_lbl.name = "StoryBodyLabel"
	_text_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_lbl.add_theme_font_size_override("font_size", 20)
	_text_lbl.add_theme_color_override("font_color", INK)
	txt_scroll.add_child(_text_lbl)

	_choices_scroll = ScrollContainer.new()
	_choices_scroll.name = "StoryChoicesScroll"
	_choices_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choices_scroll.size_flags_vertical = Control.SIZE_SHRINK_END
	_choices_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_choices_scroll.visible = false
	dvb.add_child(_choices_scroll)

	_choices_box = GridContainer.new()
	_choices_box.name = "StoryChoicesBox"
	_choices_box.columns = 2
	_choices_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choices_box.add_theme_constant_override("h_separation", 12)
	_choices_box.add_theme_constant_override("v_separation", 10)
	_choices_scroll.add_child(_choices_box)

	_action_row = HBoxContainer.new()
	_action_row.alignment = BoxContainer.ALIGNMENT_END
	_action_row.add_theme_constant_override("separation", 10)
	dvb.add_child(_action_row)

	# Dialogue History Modal Drawer (non-destructive overlay)
	_history_panel = PanelContainer.new()
	_history_panel.name = "StoryHistoryPanel"
	_history_panel.visible = false
	_history_panel.z_index = 20
	_history_panel.anchor_left = 0.14
	_history_panel.anchor_right = 0.86
	_history_panel.anchor_top = 0.12
	_history_panel.anchor_bottom = 0.82
	_history_panel.add_theme_stylebox_override("panel", _pill_style(Color(0.97, 0.94, 0.88, 0.96), GOLD))
	stage.add_child(_history_panel)
	var hvb := VBoxContainer.new()
	hvb.add_theme_constant_override("separation", 8)
	_history_panel.add_child(hvb)
	var htop := HBoxContainer.new()
	htop.add_theme_constant_override("separation", 8)
	hvb.add_child(htop)
	var htitle := Label.new()
	htitle.text = "前情对白回看"
	htitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	htitle.add_theme_font_size_override("font_size", 20)
	htitle.add_theme_color_override("font_color", CRIMSON)
	htop.add_child(htitle)
	var hclose := Button.new()
	hclose.name = "StoryHistoryCloseBtn"
	hclose.text = "收起回看"
	hclose.add_theme_font_size_override("font_size", 15)
	hclose.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD))
	hclose.add_theme_color_override("font_color", Color("#fff9ea"))
	hclose.pressed.connect(func() -> void:
		if is_instance_valid(_history_panel):
			_history_panel.visible = false
	)
	htop.add_child(hclose)
	var hscroll := ScrollContainer.new()
	hscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hvb.add_child(hscroll)
	_history_list = VBoxContainer.new()
	_history_list.name = "StoryHistoryList"
	_history_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_history_list.add_theme_constant_override("separation", 8)
	hscroll.add_child(_history_list)
	_apply_responsive_layout()


static func _choice_columns_for(choices_count: int, is_narrow_port: bool) -> int:
	if is_narrow_port:
		return 1
	return 1 if choices_count <= 1 else 2


func _choice_pill_style(fill: Color, border: Color) -> StyleBoxFlat:
	var s := _pill_style(fill, border)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s


func _sync_choice_buttons_layout(cols: int, font_px: int, btn_min_h: float, scroll_h: float) -> void:
	if is_instance_valid(_choices_box):
		_choices_box.columns = cols
		for child: Node in _choices_box.get_children():
			if child is Button:
				var cb := child as Button
				cb.add_theme_font_size_override("font_size", font_px)
				cb.custom_minimum_size.y = btn_min_h
	if is_instance_valid(_choices_scroll) and _showing_choices:
		_choices_scroll.custom_minimum_size.y = scroll_h


func _apply_responsive_layout() -> void:
	if not is_instance_valid(_dlg_scroll):
		return
	var vp := size
	if vp.x <= 10.0 or vp.y <= 10.0:
		vp = get_viewport_rect().size if is_inside_tree() else Vector2(1440.0, 900.0)
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var is_compact_land := vp.y > 0.0 and vp.y <= 460.0
	var is_narrow_port := vp.x > 0.0 and vp.x <= 560.0
	if is_compact_land:
		var dh_c := 124.0 if _active_dock_h <= 170.0 else minf(vp.y - 64.0, maxf(180.0, _active_dock_h * 0.72))
		_dlg_scroll.offset_left = 18.0
		_dlg_scroll.offset_right = -18.0
		_dlg_scroll.offset_top = -(dh_c + 8.0)
		_dlg_scroll.offset_bottom = -8.0
		if is_instance_valid(_text_lbl):
			_text_lbl.add_theme_font_size_override("font_size", 16)
		if is_instance_valid(_speaker_lbl):
			_speaker_lbl.add_theme_font_size_override("font_size", 15)
		if is_instance_valid(_top_bar):
			_top_bar.offset_top = 8.0
			_top_bar.offset_bottom = 50.0
		if is_instance_valid(_hero_slot):
			_hero_slot.offset_top = 56.0
			_hero_slot.offset_bottom = -(dh_c + 12.0)
		if is_instance_valid(_npc_slot):
			_npc_slot.offset_top = 56.0
			_npc_slot.offset_bottom = -(dh_c + 12.0)
		if is_instance_valid(_history_panel):
			_history_panel.anchor_left = 0.06
			_history_panel.anchor_right = 0.94
			_history_panel.anchor_top = 0.06
			_history_panel.anchor_bottom = 0.94
		if is_instance_valid(_dlg_avatar_rect):
			_dlg_avatar_rect.custom_minimum_size = Vector2(42, 42)
		if is_instance_valid(_step_lbl):
			_step_lbl.visible = true
		var scroll_c := clampf(_choice_scroll_target_h * 0.65, 96.0, maxf(96.0, dh_c - 104.0))
		_sync_choice_buttons_layout(_choice_columns_for(_choice_count, false), 16, 54.0, scroll_c)
	elif is_narrow_port:
		var dh_n := 210.0 if _active_dock_h <= 170.0 else minf(vp.y * 0.52, maxf(260.0, _active_dock_h))
		_dlg_scroll.offset_left = 14.0
		_dlg_scroll.offset_right = -14.0
		_dlg_scroll.offset_top = -(dh_n + 10.0)
		_dlg_scroll.offset_bottom = -10.0
		if is_instance_valid(_dlg_avatar_rect):
			_dlg_avatar_rect.custom_minimum_size = Vector2(34, 34)
		if is_instance_valid(_dlg_margin):
			_dlg_margin.add_theme_constant_override("margin_left", 14)
			_dlg_margin.add_theme_constant_override("margin_right", 14)
			_dlg_margin.add_theme_constant_override("margin_top", 18)
		if is_instance_valid(_text_lbl):
			_text_lbl.add_theme_font_size_override("font_size", 16)
		if is_instance_valid(_speaker_lbl):
			_speaker_lbl.add_theme_font_size_override("font_size", 15)
		if is_instance_valid(_top_bar):
			_top_bar.offset_top = 10.0
			_top_bar.offset_bottom = 54.0
		if is_instance_valid(_ch_lbl):
			_ch_lbl.add_theme_font_size_override("font_size", 15)
		for tb_m: Button in [_auto_btn, _history_btn, _skip_btn]:
			if is_instance_valid(tb_m):
				tb_m.add_theme_font_size_override("font_size", 13)
		if is_instance_valid(_hero_slot):
			_hero_slot.offset_top = 60.0
			_hero_slot.offset_bottom = -(dh_n + 14.0)
		if is_instance_valid(_npc_slot):
			_npc_slot.offset_top = 60.0
			_npc_slot.offset_bottom = -(dh_n + 14.0)
		if is_instance_valid(_history_panel):
			_history_panel.anchor_left = 0.05
			_history_panel.anchor_right = 0.95
			_history_panel.anchor_top = 0.08
			_history_panel.anchor_bottom = 0.90
		if is_instance_valid(_step_lbl):
			_step_lbl.visible = false
		var scroll_p := clampf(_choice_scroll_target_h, 120.0, maxf(120.0, dh_n - 120.0))
		_sync_choice_buttons_layout(_choice_columns_for(_choice_count, true), 16, 54.0, scroll_p)
	else:
		var dh := maxf(184.0, _active_dock_h)
		_dlg_scroll.offset_left = 52.0
		_dlg_scroll.offset_right = -52.0
		_dlg_scroll.offset_top = -(dh + 14.0)
		_dlg_scroll.offset_bottom = -14.0
		if is_instance_valid(_dlg_margin):
			_dlg_margin.add_theme_constant_override("margin_left", 28)
			_dlg_margin.add_theme_constant_override("margin_right", 28)
			_dlg_margin.add_theme_constant_override("margin_top", 24)
		if is_instance_valid(_text_lbl):
			_text_lbl.add_theme_font_size_override("font_size", 20)
		if is_instance_valid(_speaker_lbl):
			_speaker_lbl.add_theme_font_size_override("font_size", 18)
		if is_instance_valid(_top_bar):
			_top_bar.offset_top = 18.0
			_top_bar.offset_bottom = 66.0
		if is_instance_valid(_ch_lbl):
			_ch_lbl.add_theme_font_size_override("font_size", 20)
		for tb_d: Button in [_auto_btn, _history_btn, _skip_btn]:
			if is_instance_valid(tb_d):
				tb_d.add_theme_font_size_override("font_size", 15)
		if is_instance_valid(_hero_slot):
			_hero_slot.offset_top = 74.0
			_hero_slot.offset_bottom = -(dh + 16.0)
		if is_instance_valid(_npc_slot):
			_npc_slot.offset_top = 74.0
			_npc_slot.offset_bottom = -(dh + 16.0)
		if is_instance_valid(_history_panel):
			_history_panel.anchor_left = 0.14
			_history_panel.anchor_right = 0.86
			_history_panel.anchor_top = 0.12
			_history_panel.anchor_bottom = 0.82
		if is_instance_valid(_dlg_avatar_rect):
			_dlg_avatar_rect.custom_minimum_size = Vector2(42, 42)
		if is_instance_valid(_step_lbl):
			_step_lbl.visible = true
		var btn_h_d := 70.0 if _choice_count >= 3 else 72.0
		_sync_choice_buttons_layout(_choice_columns_for(_choice_count, false), 18, btn_h_d, _choice_scroll_target_h)


func _infer_env_lighting() -> Dictionary:
	var bp := str(_scene_def.get("backdrop", "")).to_lower()
	var sc := str(_scene_def.get("scene_id", "")).to_lower()
	var title := str(_scene_def.get("title", ""))
	var sid := "shushan_courtyard"
	var tod := "morning"
	var weather := ""
	var combined := bp + " " + sc
	if "corridor" in combined or "tingyu" in combined:
		sid = "stroll_corridor"
		weather = "rain"
	elif "pine" in combined or "cliff" in combined or "wentian" in combined or "back_mountain" in combined:
		sid = "stroll_pine_cliff"
	elif "bamboo" in combined:
		sid = "stroll_bamboo_pavilion"
	elif "herb" in combined:
		sid = "stroll_herb_valley"
	elif "hangzhou" in combined or "westlake" in combined:
		sid = "hangzhou"
		weather = "rain"
	elif "market" in combined or "chengdu" in combined or "mountain-gate" in combined or "mountain_gate" in combined:
		sid = "stroll_market_street"

	if "夜" in title or "灯" in title or "晚" in title or "night" in combined:
		tod = "night"
		if "霜" in title or "雪" in title:
			weather = "frost"
	elif "暮" in title or "夕" in title or "秋" in title or "dusk" in combined or "sunset" in combined:
		tod = "dusk"
		if "秋" in title or "枫" in title:
			weather = "maple"
	elif "雨" in title or "rain" in combined:
		weather = "rain"
	return {"scene_id": sid, "tod_id": tod, "weather_id": weather}


func _ensure_npc_actor(npc_id: String) -> void:
	if npc_id == _cur_npc_id and is_instance_valid(_npc_actor):
		return
	var slot := find_child("StoryNpcSlot", true, false)
	if slot == null:
		return
	for ch: Node in slot.get_children():
		slot.remove_child(ch)
		ch.queue_free()
	_cur_npc_id = npc_id
	var env_ctx := _infer_env_lighting()
	var na: Control = ActorCls.new()
	na.name = "StoryNpcActor_" + npc_id
	na.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	na.call("configure", npc_id, null, false)
	na.call("set_environment_lighting", str(env_ctx["scene_id"]), str(env_ctx["tod_id"]), str(env_ctx["weather_id"]))
	na.call("set_framing_mode", "bust_closeup")
	slot.add_child(na)
	_npc_actor = na


func _toggle_auto_play() -> void:
	_auto_play = not _auto_play
	_auto_timer = 0.0
	if is_instance_valid(_auto_btn):
		_auto_btn.text = "自动演剧：开" if _auto_play else "自动演剧：关"
		_auto_btn.add_theme_stylebox_override("normal", _pill_style(JADE if _auto_play else Color("#25372f"), GOLD_BRIGHT if _auto_play else GOLD))
	WuxiaUiSfx.play(self, "ui_tick", -8.0)


func _open_history_panel() -> void:
	if not is_instance_valid(_history_panel) or not is_instance_valid(_history_list):
		return
	for ch: Node in _history_list.get_children():
		ch.queue_free()
	for entry: Dictionary in _history_lines:
		var sp := Label.new()
		sp.text = "【%s】" % str(entry.get("speaker", "旁白"))
		sp.add_theme_font_size_override("font_size", 16)
		sp.add_theme_color_override("font_color", CRIMSON if str(entry.get("speaker", "")) != "江砚秋" else JADE)
		_history_list.add_child(sp)
		var bd := Label.new()
		bd.text = str(entry.get("text", ""))
		bd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bd.add_theme_font_size_override("font_size", 16)
		bd.add_theme_color_override("font_color", INK)
		_history_list.add_child(bd)
	_history_panel.visible = true
	AchDir.record_theatre_activity(_scene_id, true)
	WuxiaUiSfx.play(self, "page_turn", -8.0)


func _process(delta: float) -> void:
	if not visible:
		return
	_living_t += delta
	if _living_cg_mat != null:
		_living_cg_mat.set_shader_parameter("u_time", _living_t)
	if is_instance_valid(_motes_layer):
		_motes_layer.call("step_time", _living_t)
	var v_e := WuxiaVoiceStreamer.sample_voice_energy_on(self)
	if v_e <= 0.001 and not _typing_done:
		v_e = 0.32 * absf(sin(_typing_chars * 1.35))
	if is_instance_valid(_hero_actor):
		var h_spk := bool(_hero_actor.get("is_speaking"))
		_hero_actor.call("set_voice_energy", v_e if h_spk else 0.0)
	if is_instance_valid(_npc_actor):
		var n_spk := bool(_npc_actor.get("is_speaking"))
		_npc_actor.call("set_voice_energy", v_e if n_spk else 0.0)
	if is_instance_valid(_dlg_avatar_frame) and _dlg_avatar_frame.visible and (_avatar_pop_tween == null or not _avatar_pop_tween.is_valid()):
		if _dlg_avatar_frame.size.x > 8.0 and _dlg_avatar_frame.size.y > 8.0:
			_dlg_avatar_frame.pivot_offset = _dlg_avatar_frame.size * 0.5
			var breath := 1.0 + sin(_living_t * 2.1) * 0.008 + v_e * 0.022
			_dlg_avatar_frame.scale = Vector2(breath, breath)
	if is_instance_valid(_bg_rect) and _bg_rect.size.x > 16.0 and _bg_rect.size.y > 16.0:
		_bg_rect.pivot_offset = _bg_rect.size * 0.5
		_bg_rect.scale = Vector2.ONE
	if not _typing_done and is_instance_valid(_text_lbl):
		if _typing_pause_sec > 0.0:
			_typing_pause_sec = maxf(0.0, _typing_pause_sec - delta)
		else:
			_typing_chars += delta * TYPEWRITER_CPS
			var total_chars := _text_lbl.get_total_character_count()
			var vis := mini(total_chars, int(floorf(_typing_chars)))
			if vis > _typing_last_vis and _typing_full_text.length() >= vis:
				var extra_pause := 0.0
				for ci_p: int in range(_typing_last_vis, vis):
					if ci_p >= 0 and ci_p < _typing_full_text.length():
						extra_pause = maxf(extra_pause, punctuation_pause_for_char(_typing_full_text.substr(ci_p, 1)))
				_typing_last_vis = vis
				if extra_pause > 0.0 and vis < total_chars:
					_typing_pause_sec = extra_pause
					_typing_chars = float(vis)
			_text_lbl.visible_characters = vis
			if vis >= total_chars:
				_typing_done = true
				_text_lbl.visible_characters = -1
	if _fx_shake_t > 0.0:
		_fx_shake_t = maxf(0.0, _fx_shake_t - delta)
		var amp := _fx_shake_t * 28.0
		var j := Vector2(sin(_fx_shake_t * 85.0) * amp, cos(_fx_shake_t * 71.0) * amp * 0.55)
		if is_instance_valid(_dlg_margin):
			_dlg_margin.position = j if _fx_shake_t > 0.0 else Vector2.ZERO
		if is_instance_valid(_bg_rect):
			_bg_rect.position = (j * 0.5) if _fx_shake_t > 0.0 else Vector2.ZERO
	if is_instance_valid(_fx_flash_rect) and _fx_flash_rect.color.a > 0.0:
		_fx_flash_rect.color.a = maxf(0.0, _fx_flash_rect.color.a - delta * 2.6)
	if _auto_play and _typing_done and not (is_instance_valid(_history_panel) and _history_panel.visible):
		var is_last := (_beat_idx >= _beats.size() - 1)
		if not is_last:
			_voice_auto_elapsed += delta
			if WuxiaVoiceStreamer.is_busy_on(self) and _voice_auto_elapsed < 22.0:
				_auto_timer = 2.55
			else:
				_auto_timer += delta
			if _auto_timer >= 3.2:
				_auto_timer = 0.0
				_apply_beat(_beat_idx + 1, true)
		else:
			_auto_play = false
			if is_instance_valid(_auto_btn):
				_auto_btn.text = "自动演剧：关"


func _trigger_beat_fx(fx_name: String) -> void:
	match fx_name:
		"shake":
			_fx_shake_t = 0.28
			WuxiaUiSfx.play(self, "stone_step", -4.0)
		"flash":
			if is_instance_valid(_fx_flash_rect):
				_fx_flash_rect.color = Color(1.0, 0.98, 0.92, 0.55)
		"sword_draw":
			_fx_shake_t = 0.22
			if is_instance_valid(_fx_flash_rect):
				_fx_flash_rect.color = Color(0.88, 0.96, 1.0, 0.45)
			WuxiaUiSfx.play(self, "emote_exclaim", -4.0)
		"mask_crack":
			_fx_shake_t = 0.34
			if is_instance_valid(_fx_flash_rect):
				_fx_flash_rect.color = Color(1.0, 0.90, 0.84, 0.50)
			WuxiaUiSfx.play(self, "wood_click", -3.0)


func _finish_typing_now() -> void:
	_typing_done = true
	_typing_pause_sec = 0.0
	if is_instance_valid(_text_lbl):
		_text_lbl.visible_characters = -1


func _advance_or_finish_typing() -> void:
	if is_instance_valid(_history_panel) and _history_panel.visible:
		return
	if not _typing_done:
		_finish_typing_now()
		return
	var choices: Array = _scene_def.get("choices", []) as Array
	if _beat_idx < _beats.size() - 1:
		_apply_beat(_beat_idx + 1, true)
	elif _in_choice_reaction or choices.is_empty():
		_emit_finish(_chosen_idx)


func _on_choice_selected(ci: int) -> void:
	_chosen_idx = ci
	var choices: Array = _scene_def.get("choices", []) as Array
	if ci >= 0 and ci < choices.size():
		var cd: Dictionary = choices[ci] as Dictionary
		if cd.get("early_ending") is Dictionary and not (cd["early_ending"] as Dictionary).is_empty():
			_show_early_ending_confirm(cd["early_ending"] as Dictionary)
			return
		var react_beats: Array = cd.get("react_beats", []) as Array
		if not react_beats.is_empty():
			_in_choice_reaction = true
			_beats = react_beats.duplicate(true)
			_apply_beat(0, true)
			return
	_emit_finish(ci)


func _clear_early_modals() -> void:
	if is_instance_valid(_early_confirm_panel):
		_early_confirm_panel.queue_free()
		_early_confirm_panel = null
	if is_instance_valid(_early_card_panel):
		_early_card_panel.queue_free()
		_early_card_panel = null


func _show_early_ending_confirm(early_def: Dictionary) -> void:
	_clear_early_modals()
	var ov := PanelContainer.new()
	ov.name = "EarlyEndingConfirmPanel"
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	ov.z_index = 40
	ov.add_theme_stylebox_override("panel", _pill_style(Color(0.05, 0.06, 0.05, 0.72), Color(0, 0, 0, 0)))
	add_child(ov)
	_early_confirm_panel = ov

	var ctr := CenterContainer.new()
	ctr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.add_child(ctr)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(540, 0)
	card.add_theme_stylebox_override("panel", _pill_style(PAPER, GOLD))
	ctr.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var h := Label.new()
	h.text = "人生分岔 · 是否就此止步？"
	h.add_theme_font_size_override("font_size", 21)
	h.add_theme_color_override("font_color", CRIMSON)
	vb.add_child(h)

	var q := Label.new()
	q.text = str(early_def.get("confirm_text", "真要做出此番抉择吗？"))
	q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	q.add_theme_font_size_override("font_size", 17)
	q.add_theme_color_override("font_color", INK)
	vb.add_child(q)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	vb.add_child(row)

	var cancel_b := Button.new()
	cancel_b.name = "EarlyEndingCancelBtn"
	cancel_b.text = "再想想，留在此处"
	cancel_b.custom_minimum_size = Vector2(150, 38)
	cancel_b.add_theme_font_size_override("font_size", 15)
	cancel_b.add_theme_stylebox_override("normal", _pill_style(Color("#2d443c"), GOLD))
	cancel_b.add_theme_color_override("font_color", Color("#fff9ea"))
	cancel_b.pressed.connect(_clear_early_modals)
	row.add_child(cancel_b)

	var ok_b := Button.new()
	ok_b.name = "EarlyEndingConfirmBtn"
	ok_b.text = "确定如此抉择"
	ok_b.custom_minimum_size = Vector2(150, 38)
	ok_b.add_theme_font_size_override("font_size", 15)
	ok_b.add_theme_stylebox_override("normal", _pill_style(CRIMSON, GOLD_BRIGHT))
	ok_b.add_theme_color_override("font_color", Color("#fff9ea"))
	var cap_def := early_def.duplicate(true)
	ok_b.pressed.connect(func() -> void: _show_early_ending_card(cap_def))
	row.add_child(ok_b)


func _show_early_ending_card(early_def: Dictionary) -> void:
	_clear_early_modals()
	var eid := str(early_def.get("id", ""))
	var flag_name := str(early_def.get("flag", ""))
	var title_txt := str(early_def.get("title", "早期结局"))
	early_ending_reached.emit(eid, flag_name, title_txt)
	var ep_txt := str(early_def.get("epilogue_text", ""))
	if not ep_txt.is_empty():
		WuxiaVoiceStreamer.play_for_text(self, ep_txt)

	var ov := PanelContainer.new()
	ov.name = "EarlyEndingCardPanel"
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	ov.z_index = 42
	ov.add_theme_stylebox_override("panel", _pill_style(Color(0.06, 0.05, 0.04, 0.86), Color(0, 0, 0, 0)))
	add_child(ov)
	_early_card_panel = ov

	var ctr := CenterContainer.new()
	ctr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.add_child(ctr)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(640, 0)
	card.add_theme_stylebox_override("panel", _pill_style(PAPER, GOLD_BRIGHT))
	ctr.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	vb.add_child(top)
	var t_lbl := Label.new()
	t_lbl.text = title_txt
	t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_lbl.add_theme_font_size_override("font_size", 24)
	t_lbl.add_theme_color_override("font_color", CRIMSON)
	top.add_child(t_lbl)
	var seal := Label.new()
	seal.text = "【印记 · %s】" % str(early_def.get("seal_name", "人生一叹"))
	seal.add_theme_font_size_override("font_size", 15)
	seal.add_theme_color_override("font_color", JADE)
	top.add_child(seal)

	var body := Label.new()
	body.text = str(early_def.get("epilogue_text", ""))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 17)
	body.add_theme_color_override("font_color", INK)
	vb.add_child(body)

	var note := Label.new()
	note.text = "此段结局印记已收入江湖画卷；可随时回溯方才那一念，继续走上蜀山正篇。"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 14)
	note.add_theme_color_override("font_color", Color("#546058"))
	vb.add_child(note)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	vb.add_child(foot)
	var rw_b := Button.new()
	rw_b.name = "EarlyEndingRewindBtn"
	rw_b.text = "回溯至刚才的抉择 · 继续正篇"
	rw_b.custom_minimum_size = Vector2(240, 40)
	rw_b.add_theme_font_size_override("font_size", 16)
	rw_b.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD_BRIGHT))
	rw_b.add_theme_color_override("font_color", Color("#fff9ea"))
	rw_b.pressed.connect(func() -> void:
		_chosen_idx = -1
		_clear_early_modals()
	)
	foot.add_child(rw_b)


func _play_speaker_cue(spk: String, npc_id: String, emote: String) -> void:
	if npc_id == "chuxi" or "楚汐" in spk or npc_id == "xihu_musician" or "琴剑" in spk:
		WuxiaUiSfx.play(self, "emote_sparkle", -9.0)
	elif npc_id == "hongying" or "红缨" in spk or npc_id == "jinjiang_archer" or "射手" in spk:
		WuxiaUiSfx.play(self, "emote_exclaim", -8.0)
	elif npc_id in ["xiaozhige", "xuanxiao", "boss_xuanxiao", "cangyuan", "boss_cangyuan"] or "止戈" in spk or "玄霄" in spk or "苍玄" in spk:
		WuxiaUiSfx.play(self, "stone_step", -6.0)
	elif npc_id == "moxiaosheng" or "笑生" in spk or npc_id in ["su_ahe", "tea_doctor", "uncle_liu", "luo_songnian"]:
		WuxiaUiSfx.play(self, "wood_click", -7.0)
	else:
		WuxiaUiSfx.play_for_emote(self, emote, -8.0)


func _mood_key_for_expr(expr_id: String) -> String:
	var e := expr_id.strip_edges().to_lower()
	if e in ["serious", "angry", "determined", "fierce"]:
		return "fierce"
	if e in ["sweat", "tired", "shy", "surprised", "surprise", "question", "sad", "worried"]:
		return "worried"
	return "smile"


func _refresh_dialogue_bust_avatar(spk: String, npc_id: String, kind: String, hero_expr: String, npc_expr: String, animate_pop: bool) -> void:
	if kind == "narration":
		if is_instance_valid(_dlg_avatar_frame):
			_dlg_avatar_frame.visible = false
		if is_instance_valid(_speaker_mood_pill):
			_speaker_mood_pill.visible = false
		return
	var hero_spk := (spk == "江砚秋" or (kind == "monologue" and spk.is_empty()))
	var sp_cid := "jiang" if hero_spk else ActorCls.normalize_char_id(npc_id, spk)
	var sp_expr := hero_expr if hero_spk else npc_expr
	var av_tex := ActorCls.get_bust_expression_texture(sp_cid, sp_expr)
	if av_tex == null:
		av_tex = ActorCls.get_bust_expression_texture(npc_id, sp_expr)
	if is_instance_valid(_dlg_avatar_rect) and is_instance_valid(_dlg_avatar_frame):
		_dlg_avatar_rect.texture = av_tex
		_dlg_avatar_frame.visible = (av_tex != null)
		if animate_pop and av_tex != null and is_inside_tree():
			if _avatar_pop_tween != null and _avatar_pop_tween.is_valid():
				_avatar_pop_tween.kill()
			_dlg_avatar_frame.pivot_offset = _dlg_avatar_frame.size * 0.5
			_dlg_avatar_frame.scale = Vector2(1.08, 1.08)
			_avatar_pop_tween = create_tween()
			_avatar_pop_tween.tween_property(_dlg_avatar_frame, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_instance_valid(_speaker_mood_pill) and is_instance_valid(_speaker_mood_lbl):
		var mk := _mood_key_for_expr(sp_expr)
		var m_lbl := "正色" if mk == "fierce" else ("微惊" if mk == "worried" else "微笑")
		var m_bg := Color("#f9e8e3") if mk == "fierce" else (Color("#f8f0df") if mk == "worried" else Color("#e6f2ec"))
		var m_col := CRIMSON if mk == "fierce" else (Color("#825517") if mk == "worried" else JADE)
		var m_st := _pill_style(m_bg, m_col)
		m_st.set_border_width_all(1)
		m_st.set_corner_radius_all(6)
		m_st.set_content_margin_all(4)
		m_st.content_margin_left = 8
		m_st.content_margin_right = 8
		_speaker_mood_pill.add_theme_stylebox_override("panel", m_st)
		_speaker_mood_lbl.text = m_lbl
		_speaker_mood_lbl.add_theme_color_override("font_color", m_col)
		_speaker_mood_pill.visible = (av_tex != null)


func _apply_beat(idx: int, play_sfx: bool) -> void:
	if _beats.is_empty():
		_emit_finish(-1)
		return
	_beat_idx = clampi(idx, 0, _beats.size() - 1)
	_auto_timer = 0.0
	_voice_auto_elapsed = 0.0
	var b: Dictionary = _beats[_beat_idx] as Dictionary
	var npc_id := str(b.get("npc_id", "mentor"))
	_ensure_npc_actor(npc_id)

	var spk := str(b.get("speaker", ""))
	var kind := str(b.get("kind", "dialogue"))
	if kind == "narration" and spk.is_empty():
		spk = "【旁白】"
	var body_txt := str(b.get("text", ""))
	var rec_found := false
	for h_it: Dictionary in _history_lines:
		if int(h_it.get("idx", -1)) == _beat_idx and not _in_choice_reaction:
			rec_found = true
			break
	if not rec_found:
		_history_lines.append({"idx": _beat_idx if not _in_choice_reaction else (1000 + _beat_idx), "speaker": spk, "text": body_txt})

	var hero_speaking := (spk == "江砚秋" and kind != "narration")
	var npc_speaking := (kind == "dialogue" and not hero_speaking)
	if _shade_mat != null:
		var f_side := -1.0 if hero_speaking else (1.0 if npc_speaking else 0.0)
		_shade_mat.set_shader_parameter("focus_side", f_side)
	if is_instance_valid(_hero_actor):
		_hero_actor.call("set_speaking", hero_speaking)
		_hero_actor.call("set_expression", str(b.get("hero_expr", "neutral")), "none", play_sfx, false)
		if _hero_actor.size.y > 4.0:
			_hero_actor.pivot_offset = Vector2(_hero_actor.size.x * 0.5, _hero_actor.size.y)
		_hero_actor.scale = Vector2(1.025, 1.025) if hero_speaking else Vector2.ONE
		_hero_actor.modulate = Color.WHITE if hero_speaking else Color(0.95, 0.96, 0.98, 1.0)
	if is_instance_valid(_npc_actor):
		_npc_actor.call("set_speaking", npc_speaking)
		_npc_actor.call("set_expression", str(b.get("npc_expr", "happy")), str(b.get("npc_emote", "sparkle")), play_sfx or _beat_idx == 0, false)
		if _npc_actor.size.y > 4.0:
			_npc_actor.pivot_offset = Vector2(_npc_actor.size.x * 0.5, _npc_actor.size.y)
		_npc_actor.scale = Vector2(1.025, 1.025) if npc_speaking else Vector2.ONE
		_npc_actor.modulate = Color.WHITE if npc_speaking else Color(0.95, 0.96, 0.98, 1.0)

	if is_instance_valid(_speaker_pill):
		var sp_bg := CRIMSON
		if kind == "narration":
			sp_bg = Color("#363d44")
		elif kind == "monologue":
			sp_bg = Color("#2c3c4c")
		var sp_st := _pill_style(sp_bg, GOLD)
		sp_st.set_content_margin_all(5)
		sp_st.content_margin_left = 10
		sp_st.content_margin_right = 10
		_speaker_pill.add_theme_stylebox_override("panel", sp_st)

	if is_instance_valid(_speaker_lbl):
		_speaker_lbl.text = spk
	_refresh_dialogue_bust_avatar(spk, npc_id, kind, str(b.get("hero_expr", "neutral")), str(b.get("npc_expr", "happy")), play_sfx or _beat_idx == 0)
	if is_instance_valid(_text_lbl):
		_typing_full_text = body_txt
		_text_lbl.text = body_txt
		_text_lbl.add_theme_color_override("font_color", Color("#233447") if kind == "monologue" else (Color("#3e362e") if kind == "narration" else INK))
		var tot_chars := _text_lbl.get_total_character_count()
		_typing_chars = 0.0
		_typing_last_vis = 0
		_typing_pause_sec = maxf(0.0, float(b.get("pause_sec", 0.0)))
		if tot_chars > 0:
			_typing_done = false
			_text_lbl.visible_characters = 0
		else:
			_typing_done = true
			_text_lbl.visible_characters = -1
	if is_instance_valid(_step_lbl):
		_step_lbl.text = "%d / %d" % [_beat_idx + 1, _beats.size()]

	var fx_name := str(b.get("fx", ""))
	if not fx_name.is_empty():
		_trigger_beat_fx(fx_name)

	for ch: Node in _choices_box.get_children():
		_choices_box.remove_child(ch)
		ch.queue_free()
	for ch2: Node in _action_row.get_children():
		_action_row.remove_child(ch2)
		ch2.queue_free()

	var is_last := (_beat_idx >= _beats.size() - 1)
	var choices: Array = _scene_def.get("choices", []) as Array
	var showing_choices := is_last and not _in_choice_reaction and not choices.is_empty()
	var five_plus_choices := showing_choices and choices.size() >= 5
	var three_plus_choices := showing_choices and choices.size() >= 3
	var dock_h := (416.0 if five_plus_choices else (352.0 if three_plus_choices else 264.0)) if showing_choices else 168.0
	_active_dock_h = dock_h
	_showing_choices = showing_choices
	_choice_count = choices.size()
	_choice_scroll_target_h = (228.0 if five_plus_choices else (164.0 if three_plus_choices else 88.0)) if showing_choices else 0.0
	if is_instance_valid(_dlg_scroll):
		_dlg_scroll.tail_side = "none" if (kind == "narration" or kind == "monologue") else ("left" if spk == "江砚秋" else "right")
		_dlg_scroll.queue_redraw()

	var voice_fb := str(b.get("voice_clip_id", ""))
	var has_voice := WuxiaVoiceStreamer.has_voice_for_text(body_txt, voice_fb)
	if showing_choices:
		_choices_scroll.visible = true
		_choices_box.visible = true
		_action_row.visible = false
		for ci: int in range(choices.size()):
			var cd: Dictionary = choices[ci] as Dictionary
			var cb := Button.new()
			cb.name = "StoryChoiceBtn_%d" % ci
			cb.text = str(cd.get("label", ""))
			cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cb.alignment = HORIZONTAL_ALIGNMENT_LEFT
			cb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cb.custom_minimum_size.y = 70 if three_plus_choices else 72
			cb.add_theme_font_size_override("font_size", 18)
			cb.add_theme_stylebox_override("normal", _choice_pill_style(JADE if ci == 0 else Color("#243f54"), GOLD_BRIGHT if ci == 0 else GOLD))
			cb.add_theme_stylebox_override("hover", _choice_pill_style(JADE.lightened(0.12), GOLD_BRIGHT))
			cb.add_theme_color_override("font_color", Color("#fffaf0"))
			var cap_i := ci
			cb.pressed.connect(func() -> void: _on_choice_selected(cap_i))
			_choices_box.add_child(cb)
	elif is_last:
		_choices_scroll.visible = false
		_choices_box.visible = false
		_action_row.visible = true
		if has_voice:
			var rv_last := Button.new()
			rv_last.name = "StoryReplayVoiceBtn"
			rv_last.text = "重听对白"
			rv_last.custom_minimum_size = Vector2(96, 34)
			rv_last.add_theme_font_size_override("font_size", 15)
			rv_last.add_theme_stylebox_override("normal", _pill_style(Color("#25372f"), GOLD))
			rv_last.add_theme_stylebox_override("hover", _pill_style(JADE, GOLD_BRIGHT))
			rv_last.add_theme_color_override("font_color", Color("#fff9ea"))
			var cap_txt_l := body_txt
			var cap_fb_l := voice_fb
			rv_last.pressed.connect(func() -> void: WuxiaVoiceStreamer.play_for_text(self, cap_txt_l, cap_fb_l))
			_action_row.add_child(rv_last)
		var fb := Button.new()
		fb.name = "StoryFinishButton"
		fb.text = str(_scene_def.get("finish_label", "启程继续 ▶"))
		fb.custom_minimum_size = Vector2(210, 34)
		fb.add_theme_font_size_override("font_size", 16)
		fb.add_theme_stylebox_override("normal", _pill_style(CRIMSON, GOLD_BRIGHT))
		fb.add_theme_stylebox_override("hover", _pill_style(CRIMSON.lightened(0.12), GOLD_BRIGHT))
		fb.add_theme_color_override("font_color", Color("#fff9ea"))
		fb.pressed.connect(func() -> void: _emit_finish(_chosen_idx))
		_action_row.add_child(fb)
	else:
		_choices_scroll.visible = false
		_choices_box.visible = false
		_action_row.visible = true
		if has_voice:
			var rv := Button.new()
			rv.name = "StoryReplayVoiceBtn"
			rv.text = "重听对白"
			rv.custom_minimum_size = Vector2(96, 34)
			rv.add_theme_font_size_override("font_size", 15)
			rv.add_theme_stylebox_override("normal", _pill_style(Color("#25372f"), GOLD))
			rv.add_theme_stylebox_override("hover", _pill_style(JADE, GOLD_BRIGHT))
			rv.add_theme_color_override("font_color", Color("#fff9ea"))
			var cap_txt := body_txt
			var cap_fb := voice_fb
			rv.pressed.connect(func() -> void: WuxiaVoiceStreamer.play_for_text(self, cap_txt, cap_fb))
			_action_row.add_child(rv)
		var nb := Button.new()
		nb.name = "StoryNextBeatButton"
		nb.text = "下句对白 ▶ [空格]"
		nb.custom_minimum_size = Vector2(168, 34)
		nb.add_theme_font_size_override("font_size", 15)
		nb.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD_BRIGHT))
		nb.add_theme_stylebox_override("hover", _pill_style(JADE.lightened(0.12), GOLD_BRIGHT))
		nb.add_theme_color_override("font_color", Color("#fff9ea"))
		nb.pressed.connect(func() -> void: _apply_beat(_beat_idx + 1, true))
		_action_row.add_child(nb)

	if not has_voice and not showing_choices and OS.has_feature("web") and not WuxiaVoiceStreamer.is_manifest_loaded():
		var self_ref: WeakRef = weakref(self)
		var cap_bidx := _beat_idx
		var cap_async_txt := body_txt
		var cap_async_fb := voice_fb
		WuxiaVoiceStreamer.notify_when_manifest_ready(func() -> void:
			var inst := self_ref.get_ref() as Chapter1StoryTheatreOverlay
			if inst == null or not is_instance_valid(inst) or not inst.is_inside_tree() or not inst.visible:
				return
			if inst._beat_idx != cap_bidx or inst._showing_choices or not is_instance_valid(inst._action_row):
				return
			if inst._action_row.get_node_or_null("StoryReplayVoiceBtn") != null:
				return
			if not WuxiaVoiceStreamer.has_voice_for_text(cap_async_txt, cap_async_fb):
				return
			var rv_async := Button.new()
			rv_async.name = "StoryReplayVoiceBtn"
			rv_async.text = "重听对白"
			rv_async.custom_minimum_size = Vector2(96, 34)
			rv_async.add_theme_font_size_override("font_size", 15)
			rv_async.add_theme_stylebox_override("normal", inst._pill_style(Color("#25372f"), GOLD))
			rv_async.add_theme_stylebox_override("hover", inst._pill_style(JADE, GOLD_BRIGHT))
			rv_async.add_theme_color_override("font_color", Color("#fff9ea"))
			rv_async.pressed.connect(func() -> void: WuxiaVoiceStreamer.play_for_text(inst, cap_async_txt, cap_async_fb))
			inst._action_row.add_child(rv_async)
			inst._action_row.move_child(rv_async, 0)
		)

	_apply_responsive_layout()

	var voiced_now := WuxiaVoiceStreamer.play_for_text(self, body_txt, voice_fb)
	if play_sfx and not voiced_now:
		_play_speaker_cue(spk, npc_id, str(b.get("npc_emote", "sparkle")))


func _exit_tree() -> void:
	WuxiaVoiceStreamer.stop_on(self)


func _emit_finish(choice_idx: int) -> void:
	WuxiaVoiceStreamer.stop_on(self)
	WuxiaUiSfx.play(self, "page_turn", -6.0)
	scene_completed.emit(_scene_id, choice_idx)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not is_inside_tree():
		return
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		var jb := (event as InputEventJoypadButton).button_index
		if jb == JOY_BUTTON_A:
			var choices_j: Array = _scene_def.get("choices", []) as Array
			if not _typing_done or _beat_idx < _beats.size() - 1 or _in_choice_reaction or choices_j.is_empty():
				var vp_j := get_viewport()
				if vp_j != null and vp_j.is_inside_tree():
					vp_j.set_input_as_handled()
				_advance_or_finish_typing()
		elif jb == JOY_BUTTON_B:
			if not _typing_done:
				var vp_jb := get_viewport()
				if vp_jb != null and vp_jb.is_inside_tree():
					vp_jb.set_input_as_handled()
				_finish_typing_now()
			elif bool(_scene_def.get("allow_skip", true)):
				var vp_js := get_viewport()
				if vp_js != null and vp_js.is_inside_tree():
					vp_js.set_input_as_handled()
				_emit_finish(_chosen_idx if _chosen_idx >= 0 else -1)
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var kc := (event as InputEventKey).keycode
	if kc in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		var choices: Array = _scene_def.get("choices", []) as Array
		if not _typing_done or _beat_idx < _beats.size() - 1 or _in_choice_reaction or choices.is_empty():
			var vp := get_viewport()
			if vp != null and vp.is_inside_tree():
				vp.set_input_as_handled()
			_advance_or_finish_typing()
	elif kc == KEY_ESCAPE and bool(_scene_def.get("allow_skip", true)):
		var vp := get_viewport()
		if vp != null and vp.is_inside_tree():
			vp.set_input_as_handled()
		_emit_finish(_chosen_idx if _chosen_idx >= 0 else -1)


class _StoryBottomScroll extends Control:
	signal scroll_clicked
	var tail_side: String = "right"
	var _t: float = 0.0

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			scroll_clicked.emit()
			accept_event()

	func _draw() -> void:
		var w := size.x
		var top_y := 16.0
		var body_h := size.y - top_y - 4.0
		if w < 80.0 or body_h < 40.0:
			return
		var sh_st := StyleBoxFlat.new()
		sh_st.bg_color = Color(0.06, 0.05, 0.03, 0.30)
		sh_st.set_corner_radius_all(10)
		draw_style_box(sh_st, Rect2(8.0, top_y + 4.0, w - 12.0, body_h))
		var bub_st := StyleBoxFlat.new()
		bub_st.bg_color = Color("#fdfaf2")
		bub_st.border_color = Color("#241c16")
		bub_st.set_border_width_all(2)
		bub_st.set_corner_radius_all(10)
		draw_style_box(bub_st, Rect2(8.0, top_y, w - 16.0, body_h))
		draw_rect(Rect2(13.0, top_y + 5.0, w - 26.0, body_h - 10.0), Color(0.78, 0.60, 0.28, 0.42), false, 1.0)
		draw_rect(Rect2(1.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#4a321d"))
		draw_rect(Rect2(1.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#d7b56d"), false, 1.2)
		draw_rect(Rect2(w - 10.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#4a321d"))
		draw_rect(Rect2(w - 10.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#d7b56d"), false, 1.2)
		if tail_side == "left" or tail_side == "right":
			var tx := w * (0.20 if tail_side == "left" else 0.80)
			var poly := PackedVector2Array([
				Vector2(tx - 14.0, top_y + 2.0),
				Vector2(tx + 14.0, top_y + 2.0),
				Vector2(tx, 2.0),
			])
			draw_colored_polygon(poly, Color("#fdfaf2"))
			draw_line(poly[0], poly[2], Color("#241c16"), 2.2, true)
			draw_line(poly[1], poly[2], Color("#241c16"), 2.2, true)
		var dy := sin(_t * 5.0) * 2.4
		var dc := Vector2(w - 28.0, top_y + body_h - 16.0 + dy)
		var dpts := PackedVector2Array([
			dc + Vector2(0, -6.0), dc + Vector2(5.0, 0), dc + Vector2(0, 6.0), dc + Vector2(-5.0, 0),
		])
		draw_colored_polygon(dpts, Color("#4ea8c8"))
		draw_polyline(dpts + PackedVector2Array([dpts[0]]), Color("#22566b"), 1.3, true)


class _StoryLivingMotesLayer extends Control:
	var mote_kind: String = "dust"
	var _t: float = 0.0

	func step_time(t: float) -> void:
		_t = t
		queue_redraw()

	func _draw() -> void:
		var vp := size
		if vp.x < 40.0 or vp.y < 40.0:
			return
		var taps := int(SettingsStore.graphics_profile().get("shadow_taps", 12))
		if taps <= 4:
			return
		match mote_kind:
			"ember":
				for i in 14:
					var px := fposmod(float(i) * 167.0 + sin(_t * 0.9 + float(i)) * 34.0, vp.x)
					var py := vp.y * 0.92 - fposmod(_t * (38.0 + float(i % 4) * 11.0) + float(i) * 63.0, vp.y * 0.88)
					var a := (0.30 + 0.55 * (0.5 + 0.5 * sin(_t * 3.1 + float(i) * 1.9)))
					draw_circle(Vector2(px, py), 4.6, Color(1.0, 0.56, 0.18, a * 0.24))
					draw_circle(Vector2(px, py), 2.0, Color(1.0, 0.88, 0.46, a * 0.78))
			"snow":
				for i in 14:
					var px := fposmod(float(i) * 149.0 + _t * (28.0 + float(i % 3) * 12.0) + sin(_t * 1.2 + float(i)) * 18.0, vp.x + 60.0) - 30.0
					var py := fposmod(_t * (48.0 + float(i % 4) * 18.0) + float(i) * 81.0, vp.y + 40.0) - 20.0
					var r := 1.8 + float(i % 3) * 0.9
					draw_circle(Vector2(px, py), r * 2.0, Color(0.92, 0.96, 1.0, 0.18))
					draw_circle(Vector2(px, py), r, Color(0.96, 0.98, 1.0, 0.62))
			"rain":
				for i in 14:
					var px := fposmod(float(i) * 181.0 - _t * 195.0, vp.x + 120.0) - 60.0
					var py := fposmod(float(i) * 97.0 + _t * 620.0, vp.y + 120.0) - 60.0
					draw_line(Vector2(px, py), Vector2(px - 13.0, py + 42.0), Color(0.84, 0.93, 1.0, 0.26), 1.25, true)
			"ginkgo":
				for i in 14:
					var px := fposmod(float(i) * 173.0 + _t * 36.0 + sin(_t * 1.3 + float(i)) * 24.0, vp.x + 80.0) - 40.0
					var py := fposmod(float(i) * 83.0 + _t * 32.0, vp.y * 0.88)
					var rot := _t * 1.9 + float(i) * 0.8
					var d := Vector2(cos(rot), sin(rot)) * (4.2 + float(i % 3) * 1.2)
					draw_line(Vector2(px, py) - d, Vector2(px, py) + d, Color(0.96, 0.78, 0.28, 0.56), 2.4, true)
			"blossom":
				for i in 14:
					var px := fposmod(float(i) * 157.0 + _t * 24.0 + sin(_t * 1.1 + float(i)) * 22.0, vp.x + 60.0) - 30.0
					var py := fposmod(float(i) * 77.0 + _t * 22.0, vp.y * 0.88)
					var c := Color(0.98, 0.78, 0.84, 0.52) if (i % 2 == 0) else Color(0.76, 0.95, 0.88, 0.42)
					draw_circle(Vector2(px, py), 4.0, Color(c.r, c.g, c.b, c.a * 0.30))
					draw_circle(Vector2(px, py), 2.0, c)
			_:
				for i in 14:
					var px := fposmod(float(i) * 179.0 + sin(_t * 0.45 + float(i) * 1.3) * 28.0, vp.x)
					var py := fposmod(float(i) * 93.0 + cos(_t * 0.38 + float(i)) * 20.0, vp.y * 0.82)
					var a := 0.16 + 0.18 * (0.5 + 0.5 * sin(_t * 1.8 + float(i) * 1.7))
					draw_circle(Vector2(px, py), 4.2, Color(1.0, 0.94, 0.76, a * 0.38))
					draw_circle(Vector2(px, py), 1.8, Color(1.0, 0.96, 0.84, a))
