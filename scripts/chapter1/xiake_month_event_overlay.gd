extends PanelContainer
class_name XiakeMonthEventOverlay

## 《侠客风云传》风「蜀山一月 · 上中下旬 旬历大事剧场 + 3×3 月历总览 + 练功画架结算」

signal event_resolved(res: Dictionary)
signal closed

const MonthDirector := preload("res://scripts/chapter1/xiake_month_director.gd")
const StrollEncounters := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
const XiakeCharacterActor := preload("res://scripts/chapter1/xiake_character_actor.gd")
const SeasonalWeather := preload("res://scripts/chapter1/xiake_seasonal_weather.gd")
const ScenicLivingLayer := preload("res://scripts/chapter1/xiake_scenic_living_layer.gd")
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const EndingGalleryScript := preload("res://scripts/chapter1/xiake_ending_gallery.gd")
const CityPackStreamerCls := preload("res://scripts/chapter1/city_pack_streamer.gd")
const StoryTheatreCls := preload("res://scripts/chapter1/chapter1_story_theatre_overlay.gd")

const TEX_LU := preload("res://assets/art/chapter1_cast/enemy_lu_chenzhou.webp")
const TEX_XIE := preload("res://assets/art/chapter1_cast/enemy_xie_qingqiu.webp")
const TEX_EASEL_SWORD := preload("res://assets/art/xiake_easel/easel_sword_practice.webp")
const TEX_EASEL_DAO := preload("res://assets/art/xiake_easel/easel_meditate_dao.webp")
const TEX_EASEL_TEA := preload("res://assets/art/xiake_easel/easel_stroll_tea.webp")
const TEX_UI_ROLLER := preload("res://assets/art/xiake_ui/ui_roller_end.webp")
const CG_STORY_BAISHI := "res://assets/art/ending_cgs/cg_story_baishi.webp"
const CG_STORY_QIUTAI := "res://assets/art/ending_cgs/cg_story_qiutai.webp"

const INK := Color("#2a221b")
const MUTED := Color("#665a4b")
const PAPER := Color("#f6eedc")
const JADE := Color("#2d6355")
const CINNABAR := Color("#9a3529")
const GOLD := Color("#c69a47")
const GOLD_BRIGHT := Color("#ffe082")

var _session: RefCounted
var _event_id: String = ""
var _spec: Dictionary = {}
var _resolved: Dictionary = {}
var _pre_stats: Dictionary = {}
var _actor_map: Dictionary = {}
var _actor_x_map: Dictionary = {}

var _choice_box: VBoxContainer
var _reply_box: VBoxContainer
var _reply_lbl: Label
var _continue_btn: Button
var _prompt_hdr_lbl: Label
var _speech_bubble: _EventCloudBubble
var _bubble_avatar_frame: PanelContainer
var _bubble_avatar_rect: TextureRect
var _bubble_mood_pill: PanelContainer
var _bubble_mood_lbl: Label
var _bubble_speaker_lbl: Label
var _bubble_text_lbl: Label
var _open_speaker_cid: String = "jiang"
var _stats_scroll: _EventStatsScrollBar
var _dlg_box: PanelContainer
var _living_cg_mat: ShaderMaterial
var _shade_mat: ShaderMaterial
var _living_t: float = 0.0


func _process(delta: float) -> void:
	if not visible:
		return
	_living_t += delta
	if _living_cg_mat != null:
		_living_cg_mat.set_shader_parameter("u_time", _living_t)


static func _bind_responsive_card(ov: Control, card: Control, max_w: float, max_h: float) -> void:
	var apply_fn := func() -> void:
		if not is_instance_valid(ov) or not is_instance_valid(card):
			return
		var vp := (ov.get_viewport_rect().size if ov.is_inside_tree() else Vector2.ZERO)
		if vp.x <= 0.0 or vp.y <= 0.0:
			vp = ov.size if (ov.size.x > 0.0 and ov.size.y > 0.0) else Vector2.ZERO
		if vp.x <= 0.0 or vp.y <= 0.0:
			return
		card.custom_minimum_size = Vector2(minf(max_w, maxf(320.0, vp.x - 20.0)), minf(max_h, maxf(300.0, vp.y - 16.0)))
	ov.resized.connect(apply_fn)
	ov.call_deferred("emit_signal", "resized")


func _init() -> void:
	name = "XiakeMonthEventOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 52


static func _panel_style(bg: Color, border: Color, rad := 8, bw := 2, pad := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(rad)
	s.set_content_margin_all(pad)
	return s


static func _lbl(txt: String, fs: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func open_event(session: RefCounted, event_id: String, theme_res: Theme = null) -> void:
	_session = session
	_event_id = event_id
	_resolved = {}
	if theme_res != null:
		theme = theme_res
	for ch: Node in get_children():
		ch.queue_free()

	var state: Dictionary = _session.get("state") as Dictionary if _session != null else {}
	_pre_stats = (state.get("stats", {}) as Dictionary).duplicate(true)
	_actor_map.clear()
	_actor_x_map.clear()
	_spec = MonthDirector.build_event_spec(event_id, state)
	if _spec.is_empty():
		call_deferred("_emit_close")
		return

	add_theme_stylebox_override("panel", _panel_style(Color(0.06, 0.05, 0.04, 0.94), GOLD, 0, 0, 0))

	var root_ctrl := Control.new()
	root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root_ctrl)

	var cg_path := str(_spec.get("cg_path", ""))
	var has_story_cg := false
	var bg_tex: Texture2D = null
	if not cg_path.is_empty() and ResourceLoader.exists(cg_path):
		bg_tex = load(cg_path) as Texture2D
		has_story_cg = bg_tex != null
	if bg_tex == null:
		bg_tex = StrollEncounters.scene_texture(str(_spec.get("scene_id", "stroll_corridor")))
	var me_hint := "%s %s %s" % [cg_path, str(_spec.get("scene_id", "")), str(_spec.get("title", ""))]
	_living_cg_mat = StoryTheatreCls.create_living_cg_material(me_hint)
	if bg_tex != null:
		var bg_rect := TextureRect.new()
		bg_rect.name = "MonthEventBgRect"
		bg_rect.texture = bg_tex
		bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg_rect.scale = Vector2.ONE
		bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bg_rect.material = _living_cg_mat
		root_ctrl.add_child(bg_rect)

	_shade_mat = StoryTheatreCls.create_ink_vignette_material(has_story_cg, Color(0.95, 0.84, 0.60))
	var shade := ColorRect.new()
	shade.name = "MonthEventInkVignette"
	shade.color = Color.WHITE
	shade.material = _shade_mat
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(shade)

	var ev_living := ScenicLivingLayer.new()
	ev_living.name = "MonthEventScenicLivingLayer"
	ev_living.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ev_living.configure(str(_spec.get("scene_id", "stroll_corridor")), SeasonalWeather.season_for_state(state), str(_spec.get("tod_id", "morning")), 220.0)
	root_ctrl.add_child(ev_living)

	var ev_weather := SeasonalWeather.new()
	ev_weather.name = "MonthEventWeatherLayer"
	ev_weather.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ev_weather.configure(SeasonalWeather.season_for_state(state), 0.90, false)
	root_ctrl.add_child(ev_weather)

	# Top Calendar Ribbon
	var top_bar := PanelContainer.new()
	top_bar.anchor_left = 0.0
	top_bar.anchor_right = 1.0
	top_bar.offset_left = 36
	top_bar.offset_right = -36
	top_bar.offset_top = 18
	top_bar.offset_bottom = 70
	top_bar.add_theme_stylebox_override("panel", _panel_style(Color(0.11, 0.09, 0.07, 0.92), GOLD_BRIGHT, 8, 2, 10))
	root_ctrl.add_child(top_bar)
	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 12)
	top_bar.add_child(th)
	var seal_p := PanelContainer.new()
	var is_yr := MonthDirector.is_year_mode(state)
	seal_p.add_theme_stylebox_override("panel", _panel_style(CINNABAR, GOLD_BRIGHT, 6, 1, 5))
	seal_p.add_child(_lbl("年历大事" if is_yr else "旬历大事", 15, Color("#fff8e4")))
	th.add_child(seal_p)
	var title_l := _lbl("%s  ·  %s" % [str(_spec.get("badge", "")), str(_spec.get("title", ""))], 19, GOLD_BRIGHT)
	title_l.name = "MonthEventTitleLabel"
	title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(title_l)
	var t_num := MonthDirector.current_turn(state)
	var max_num := MonthDirector.max_turns(state)
	th.add_child(_lbl("第 %d / %d %s" % [t_num, max_num, ("月" if MonthDirector.is_year_mode(state) else "旬回")], 16, Color("#f2e5c6")))

	# Pointed Rounded Cloud Speech Bubble right below top ribbon
	var speaker_txt := str(_spec.get("speaker", "蜀山师长"))
	var speaker_cid := XiakeCharacterActor.normalize_char_id("", speaker_txt)
	if speaker_cid.is_empty():
		speaker_cid = "jiang"
	_open_speaker_cid = speaker_cid

	var ev_scene_id := str(_spec.get("scene_id", "stroll_corridor"))
	var ev_title := str(_spec.get("title", ""))
	var ev_tod := str(_spec.get("tod_id", ""))
	if ev_tod.is_empty():
		if "夜" in ev_title or "灯" in ev_title or "晚" in ev_title:
			ev_tod = "night"
		elif "暮" in ev_title or "夕" in ev_title or "秋" in ev_title:
			ev_tod = "dusk"
		else:
			ev_tod = "morning"
	var ev_weather_id := str(_spec.get("weather_id", ""))
	if ev_weather_id.is_empty():
		var t_turn := MonthDirector.current_turn(state)
		var t_meta := MonthDirector.turn_meta_for_state(state, t_turn)
		if t_meta.has("weather_id"):
			ev_weather_id = str(t_meta["weather_id"])
		else:
			var xun_idx := int(t_meta.get("xun_idx", 0))
			ev_weather_id = "rain" if xun_idx == 0 else ("maple" if xun_idx == 1 else "frost")

	# Character Standees Stage (depth-of-field backdrop + knee-up close-ups behind bottom speech scroll)
	var stage_layer := Control.new()
	stage_layer.anchor_left = 0.0
	stage_layer.anchor_right = 1.0
	stage_layer.anchor_top = 0.0
	stage_layer.anchor_bottom = 1.0
	stage_layer.offset_top = 56
	stage_layer.offset_bottom = -296
	stage_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(stage_layer)

	var tail_x := 0.50
	if not has_story_cg:
		var dof_bg := XiakeCharacterActor.create_theater_dof_backdrop(ev_scene_id, ev_tod, ev_weather_id)
		stage_layer.add_child(dof_bg)

		for act_v: Variant in (_spec.get("actors", []) as Array):
			if act_v is Dictionary:
				var ad := act_v as Dictionary
				var aid := str(ad.get("id", "jiang"))
				var norm_aid := "mentor" if aid == "ye" else XiakeCharacterActor.normalize_char_id(aid)
				var x_frac := clampf(float(ad.get("x", 0.5)), 0.14, 0.86)
				var actor := XiakeCharacterActor.new()
				var fb_tex: Texture2D = TEX_LU if aid == "lu" else (TEX_XIE if aid == "xie" else null)
				actor.configure(norm_aid, fb_tex, int(ad.get("facing", 1)) >= 0)
				actor.set_framing_mode("bust_closeup")
				actor.set_environment_lighting(ev_scene_id, ev_tod, ev_weather_id)
				var is_sp := (norm_aid == speaker_cid)
				actor.set_speaking(is_sp)
				actor.set_expression(str(ad.get("expr", "neutral")), "sparkle" if is_sp else "none", false, false)
				actor.anchor_left = x_frac
				actor.anchor_right = x_frac
				actor.anchor_top = 0.02
				actor.anchor_bottom = 1.0
				actor.offset_left = -165
				actor.offset_right = 165
				stage_layer.add_child(actor)
				_actor_map[norm_aid] = actor
				_actor_x_map[norm_aid] = x_frac
				if is_sp:
					tail_x = x_frac

	# Smooth gradient ground mist feather so lower hems & robes blend smoothly into dialog frame
	var mist_prof := XiakeCharacterActor.environment_profile(ev_scene_id, ev_tod, ev_weather_id)
	var mist_col := mist_prof.get("mist_color", Color(0.82, 0.85, 0.88)) as Color
	var mist_strip := XiakeCharacterActor.create_smooth_mist_veil(mist_col, 0.16 if has_story_cg else 0.30, "MonthEventGroundMist")
	mist_strip.anchor_left = 0.0
	mist_strip.anchor_right = 1.0
	mist_strip.anchor_top = 1.0
	mist_strip.anchor_bottom = 1.0
	mist_strip.offset_top = -92
	mist_strip.offset_bottom = 0
	stage_layer.add_child(mist_strip)

	if not cg_path.is_empty() and not has_story_cg:
		var bg_rect_ref := root_ctrl.get_node_or_null("MonthEventBgRect") as TextureRect
		CityPackStreamerCls.ensure_sword_arts_loaded(self, func() -> void:
			if is_instance_valid(self) and is_instance_valid(bg_rect_ref) and ResourceLoader.exists(cg_path):
				var cg_tex := load(cg_path) as Texture2D
				if cg_tex != null:
					bg_rect_ref.texture = cg_tex
					if _shade_mat != null:
						_shade_mat.set_shader_parameter("is_cg", 1.0)
					if is_instance_valid(stage_layer):
						stage_layer.visible = false
					if is_instance_valid(mist_strip):
						mist_strip.modulate.a = 0.53
		)

	# Bottom-docked Song-paper Speech Strip pointing upward toward active speaker
	_speech_bubble = _EventCloudBubble.new()
	_speech_bubble.name = "MonthEventSpeechBubble"
	_speech_bubble.tail_x_frac = tail_x
	_speech_bubble.anchor_left = 0.0
	_speech_bubble.anchor_right = 1.0
	_speech_bubble.anchor_top = 1.0
	_speech_bubble.anchor_bottom = 1.0
	_speech_bubble.offset_left = 68
	_speech_bubble.offset_right = -68
	_speech_bubble.offset_top = -298
	_speech_bubble.offset_bottom = -218
	_speech_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(_speech_bubble)

	var bub_m := MarginContainer.new()
	bub_m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bub_m.add_theme_constant_override("margin_left", 28)
	bub_m.add_theme_constant_override("margin_right", 44)
	bub_m.add_theme_constant_override("margin_top", 18)
	bub_m.add_theme_constant_override("margin_bottom", 6)
	_speech_bubble.add_child(bub_m)

	var bub_row := HBoxContainer.new()
	bub_row.add_theme_constant_override("separation", 10)
	bub_m.add_child(bub_row)

	_bubble_avatar_frame = PanelContainer.new()
	_bubble_avatar_frame.name = "MonthEventSpeakerAvatarFrame"
	_bubble_avatar_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bubble_avatar_frame.add_theme_stylebox_override("panel", _panel_style(Color("#faf2e2"), GOLD, 6, 1, 2))
	_bubble_avatar_rect = TextureRect.new()
	_bubble_avatar_rect.name = "MonthEventSpeakerAvatar"
	_bubble_avatar_rect.custom_minimum_size = Vector2(42, 42)
	_bubble_avatar_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bubble_avatar_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_bubble_avatar_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bubble_avatar_frame.add_child(_bubble_avatar_rect)
	bub_row.add_child(_bubble_avatar_frame)

	var bub_v := VBoxContainer.new()
	bub_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bub_v.add_theme_constant_override("separation", 2)
	bub_row.add_child(bub_v)
	var bub_hdr := HBoxContainer.new()
	bub_hdr.add_theme_constant_override("separation", 6)
	bub_v.add_child(bub_hdr)
	_bubble_speaker_lbl = _lbl("【%s】" % speaker_txt, 16, CINNABAR)
	bub_hdr.add_child(_bubble_speaker_lbl)
	_bubble_mood_pill = PanelContainer.new()
	_bubble_mood_pill.name = "MonthEventSpeakerMoodPill"
	_bubble_mood_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bubble_mood_pill.add_theme_stylebox_override("panel", _panel_style(Color("#e6f2ec"), JADE, 6, 1, 3))
	_bubble_mood_lbl = _lbl("微笑", 13, JADE)
	_bubble_mood_lbl.name = "MonthEventSpeakerMoodLabel"
	_bubble_mood_pill.add_child(_bubble_mood_lbl)
	bub_hdr.add_child(_bubble_mood_pill)
	_bubble_text_lbl = _lbl(str(_spec.get("line", "")), 16, INK, true)
	bub_v.add_child(_bubble_text_lbl)
	var open_expr := "neutral"
	for av_o: Variant in (_spec.get("actors", []) as Array):
		if av_o is Dictionary:
			var ad_o := av_o as Dictionary
			var aid_o := str(ad_o.get("id", "jiang"))
			var nid_o := "mentor" if aid_o == "ye" else XiakeCharacterActor.normalize_char_id(aid_o)
			if nid_o == speaker_cid:
				open_expr = str(ad_o.get("expr", "neutral"))
				break
	_update_month_bubble_avatar(speaker_cid, open_expr)

	# Compact Song-Paper Choice Dock cleanly above live bottom stats scroll
	var dlg_box := PanelContainer.new()
	dlg_box.name = "MonthEventDialogPanel"
	_dlg_box = dlg_box
	dlg_box.anchor_left = 0.0
	dlg_box.anchor_right = 1.0
	dlg_box.anchor_top = 1.0
	dlg_box.anchor_bottom = 1.0
	dlg_box.offset_left = 68
	dlg_box.offset_right = -68
	dlg_box.offset_top = -216
	dlg_box.offset_bottom = -84
	dlg_box.add_theme_stylebox_override("panel", _panel_style(Color(0.97, 0.94, 0.86, 0.95), GOLD, 8, 2, 8))
	root_ctrl.add_child(dlg_box)

	if not resized.is_connected(_apply_event_responsive):
		resized.connect(_apply_event_responsive)
	_apply_event_responsive()

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 3)
	dlg_box.add_child(dv)

	_prompt_hdr_lbl = _lbl("◆ 年历定志（记入蜀山年历 · 即刻映入下方墨笔属性卷轴）" if is_yr else "◆ 旬历定志（记入霜秋月 · 即刻映入下方墨笔属性卷轴）", 14, MUTED)
	dv.add_child(_prompt_hdr_lbl)

	_choice_box = VBoxContainer.new()
	_choice_box.name = "MonthEventChoiceList"
	_choice_box.add_theme_constant_override("separation", 3)
	dv.add_child(_choice_box)

	var choices: Array = _spec.get("choices", []) as Array
	for ci in choices.size():
		var cd := choices[ci] as Dictionary
		var cb := Button.new()
		cb.name = "EventChoiceBtn_%d" % ci
		cb.text = "%d. %s" % [ci + 1, str(cd.get("label", "决定"))]
		cb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		cb.custom_minimum_size.y = 29
		cb.add_theme_font_size_override("font_size", 15)
		cb.add_theme_stylebox_override("normal", _panel_style(Color("#ece1c8"), GOLD, 6, 1, 6))
		cb.add_theme_stylebox_override("hover", _panel_style(JADE, GOLD_BRIGHT, 6, 2, 6))
		cb.add_theme_color_override("font_color", INK)
		cb.add_theme_color_override("font_hover_color", Color("#fff8e4"))
		cb.pressed.connect(func() -> void: _on_choice_picked(ci))
		_choice_box.add_child(cb)

	_reply_box = VBoxContainer.new()
	_reply_box.name = "MonthEventReplyBox"
	_reply_box.visible = false
	_reply_box.add_theme_constant_override("separation", 6)
	dv.add_child(_reply_box)
	_reply_lbl = _lbl("", 16, JADE, true)
	_reply_lbl.name = "MonthEventReplyLabel"
	_reply_box.add_child(_reply_lbl)
	_continue_btn = Button.new()
	_continue_btn.name = "MonthEventContinueBtn"
	_continue_btn.text = "记入年历 · 继续修习" if is_yr else "记入旬历 · 继续修习"
	_continue_btn.custom_minimum_size = Vector2(240, 38)
	_continue_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	_continue_btn.add_theme_font_size_override("font_size", 16)
	_continue_btn.add_theme_stylebox_override("normal", _panel_style(JADE, GOLD_BRIGHT, 6, 2, 8))
	_continue_btn.add_theme_stylebox_override("hover", _panel_style(JADE.lightened(0.08), GOLD_BRIGHT, 6, 2, 8))
	_continue_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	_continue_btn.pressed.connect(_on_continue_pressed)
	_reply_box.add_child(_continue_btn)

	# Bottom Live Vertical Ink-Stroke Stats Scroll (matches screenshot #2)
	_stats_scroll = _EventStatsScrollBar.new()
	_stats_scroll.name = "MonthEventStatsScroll"
	_stats_scroll.anchor_left = 0.0
	_stats_scroll.anchor_right = 1.0
	_stats_scroll.anchor_top = 1.0
	_stats_scroll.anchor_bottom = 1.0
	_stats_scroll.offset_top = -82
	_stats_scroll.offset_bottom = 0
	root_ctrl.add_child(_stats_scroll)
	_refresh_bottom_stats_scroll(false)


func _apply_event_responsive() -> void:
	var vp_w := size.x if size.x > 0.0 else (get_viewport_rect().size.x if is_inside_tree() else 0.0)
	if vp_w <= 0.0:
		return
	var narrow := vp_w < 1160.0
	if is_instance_valid(_speech_bubble):
		_speech_bubble.offset_left = 36 if narrow else 68
		_speech_bubble.offset_right = -36 if narrow else -68
	if is_instance_valid(_dlg_box):
		_dlg_box.offset_left = 36 if narrow else 68
		_dlg_box.offset_right = -36 if narrow else -68


func _update_month_bubble_avatar(cid: String, expr_id: String) -> void:
	var norm_id := XiakeCharacterActor.normalize_char_id(cid)
	var btex := XiakeCharacterActor.get_bust_expression_texture(norm_id, expr_id)
	if is_instance_valid(_bubble_avatar_rect) and is_instance_valid(_bubble_avatar_frame):
		_bubble_avatar_rect.texture = btex
		_bubble_avatar_frame.visible = (btex != null)
	if is_instance_valid(_bubble_mood_pill) and is_instance_valid(_bubble_mood_lbl):
		var e := expr_id.strip_edges().to_lower()
		var mk := "fierce" if e in ["serious", "angry", "determined", "fierce"] else ("worried" if e in ["sweat", "tired", "shy", "surprised", "surprise", "question", "sad", "worried"] else "smile")
		var m_lbl := "正色" if mk == "fierce" else ("微惊" if mk == "worried" else "微笑")
		var m_bg := Color("#f9e8e3") if mk == "fierce" else (Color("#f8f0df") if mk == "worried" else Color("#e6f2ec"))
		var m_col := CINNABAR if mk == "fierce" else (Color("#825517") if mk == "worried" else JADE)
		_bubble_mood_pill.add_theme_stylebox_override("panel", _panel_style(m_bg, m_col, 6, 1, 3))
		_bubble_mood_lbl.text = m_lbl
		_bubble_mood_lbl.add_theme_color_override("font_color", m_col)
		_bubble_mood_pill.visible = (btex != null)


func _refresh_bottom_stats_scroll(animate_deltas: bool) -> void:
	if not is_instance_valid(_stats_scroll) or _session == null:
		return
	var state: Dictionary = _session.get("state") as Dictionary
	var stats: Dictionary = state.get("stats", {}) as Dictionary
	_stats_scroll.populate(stats, _pre_stats if animate_deltas else {}, MonthDirector.current_turn(state), state)


func pick_choice_for_test(choice_idx: int) -> Dictionary:
	_on_choice_picked(choice_idx)
	return _resolved


func _on_choice_picked(choice_idx: int) -> void:
	WuxiaUiSfx.play(self, "seal_stamp", -5.0)
	_resolved = MonthDirector.apply_event_choice(_session, _event_id, choice_idx)
	var reply_txt := str(_resolved.get("reply", "已记入霜秋月历。"))
	if is_instance_valid(_choice_box):
		_choice_box.visible = false
	if is_instance_valid(_prompt_hdr_lbl):
		_prompt_hdr_lbl.text = "◆ 已定志记历 · 下方墨笔属性已实时涨落"
	if is_instance_valid(_reply_box):
		_reply_box.visible = true
	if is_instance_valid(_reply_lbl):
		_reply_lbl.text = reply_txt
	if is_instance_valid(_bubble_text_lbl):
		_bubble_text_lbl.text = reply_txt
	if is_instance_valid(_speech_bubble):
		var r_cid := XiakeCharacterActor.normalize_char_id("", reply_txt)
		if _actor_map.has(r_cid):
			_speech_bubble.tail_x_frac = float(_actor_x_map.get(r_cid, _speech_bubble.tail_x_frac))
			for aid_k: Variant in _actor_map.keys():
				var act := _actor_map[aid_k] as XiakeCharacterActor
				if is_instance_valid(act):
					var is_r := (str(aid_k) == r_cid)
					act.set_speaking(is_r)
					if is_r:
						act.trigger_burst("happy", "sparkle", false)
		_update_month_bubble_avatar(r_cid if _actor_map.has(r_cid) else _open_speaker_cid, "happy")
		_speech_bubble.queue_redraw()
	_refresh_bottom_stats_scroll(true)
	if is_instance_valid(_continue_btn):
		var fu := str(_resolved.get("follow_up", ""))
		var is_yr_done := _session != null and MonthDirector.is_year_mode(_session.get("state") as Dictionary)
		_continue_btn.text = "★ 即刻启程" if not fu.is_empty() else ("记入年历 · 继续修习" if is_yr_done else "记入旬历 · 继续修习")


func _on_continue_pressed() -> void:
	WuxiaUiSfx.play(self, "page_turn", -6.0)
	var out := _resolved.duplicate(true)
	closed.emit()
	if not out.is_empty():
		event_resolved.emit(out)


func _emit_close() -> void:
	closed.emit()


static func build_almanac_overlay(
	state: Dictionary,
	theme_res: Theme,
	on_close: Callable,
	on_advance: Callable,
	on_open_ending: Callable
) -> PanelContainer:
	var ov := PanelContainer.new()
	ov.name = "MonthAlmanacOverlay"
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	ov.z_index = 50
	if theme_res != null:
		ov.theme = theme_res
	ov.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.05, 0.04, 0.80), GOLD, 0, 0, 0))

	var box := PanelContainer.new()
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 0.5
	box.anchor_bottom = 0.5
	box.offset_left = -520
	box.offset_right = 520
	box.offset_top = -310
	box.offset_bottom = 310
	box.add_theme_stylebox_override("panel", _panel_style(PAPER, GOLD, 10, 2, 16))
	ov.add_child(box)

	var apply_alm_resp := func() -> void:
		if not is_instance_valid(ov) or not is_instance_valid(box):
			return
		var vp := (ov.get_viewport_rect().size if ov.is_inside_tree() else Vector2.ZERO)
		if vp.x <= 0.0 or vp.y <= 0.0:
			vp = ov.size if (ov.size.x > 0.0 and ov.size.y > 0.0) else Vector2.ZERO
		if vp.x <= 0.0 or vp.y <= 0.0:
			return
		var hw := minf(520.0, (vp.x - 40.0) * 0.5)
		var hh := minf(310.0, (vp.y - 40.0) * 0.5)
		box.offset_left = -hw
		box.offset_right = hw
		box.offset_top = -hh
		box.offset_bottom = hh
	ov.resized.connect(apply_alm_resp)
	ov.call_deferred("emit_signal", "resized")

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	box.add_child(vb)

	var cur_turn := MonthDirector.current_turn(state)
	var is_year := MonthDirector.is_year_mode(state)
	var max_t := MonthDirector.max_turns(state)
	var stats: Dictionary = state.get("stats", {}) as Dictionary
	var m_info := MonthDirector.mood_multiplier_info(int(stats.get("mood", 60)))
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vb.add_child(hdr)
	var h_title := _lbl("◆ 蜀山一年养成 · 四季十二月（春·夏·秋·冬 历览）" if is_year else "◆ 蜀山一月养成 · 霜秋月（上·中·下旬 九旬历览）", 20, INK)
	h_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(h_title)
	var m_pill := PanelContainer.new()
	m_pill.add_theme_stylebox_override("panel", _panel_style(m_info["color"] as Color, GOLD_BRIGHT, 6, 1, 5))
	m_pill.add_child(_lbl("心境：%s（修习 %s）" % [str(m_info["tag"]), str(m_info["pct"])], 14, Color("#fff8e4")))
	hdr.add_child(m_pill)
	var xbtn := Button.new()
	xbtn.name = "CloseMonthAlmanacBtn"
	xbtn.text = "合上 [Esc]"
	xbtn.custom_minimum_size = Vector2(98, 32)
	xbtn.pressed.connect(on_close)
	hdr.add_child(xbtn)

	vb.add_child(_lbl(
		"《蜀山一年养成》四季十二月日程：春立志、夏涉江湖、秋登大比、冬赴问天。每推进一月恢复满精力 100、心情 +10 并刷新茶市机缘。" if is_year
		else "《侠客风云传》式三旬九回日程：上旬夯基、中旬小比试锋、下旬双城深谈与问天大考。每推进一旬回恢复满精力 100、心情 +10 并刷新茶市机缘。",
		12, MUTED, true
	))

	# 4-Column Four-Season Grid (春/夏/秋/冬) OR 3-Column Almanac Grid (上旬 | 中旬 | 下旬)
	var cols := HBoxContainer.new()
	cols.name = "MonthAlmanacColumns"
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 8 if is_year else 12)
	vb.add_child(cols)

	var xun_titles: Array = ["春 · 初试松风", "夏 · 江湖初鸣", "秋 · 问剑群侠", "冬 · 霜雪问天"] if is_year else ["上旬 · 初入山门", "中旬 · 群侠试锋", "下旬 · 江湖将行"]
	var xun_cols: Array = [JADE, Color("#8b4a1e"), CINNABAR, Color("#243f54")] if is_year else [JADE, Color("#8b4a1e"), CINNABAR]
	for x_i in range(xun_titles.size()):
		var col_p := PanelContainer.new()
		col_p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col_p.add_theme_stylebox_override("panel", _panel_style(Color("#eee4cc"), xun_cols[x_i] as Color, 8, 2, 8 if is_year else 10))
		cols.add_child(col_p)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 6 if is_year else 8)
		col_p.add_child(cv)
		var chdr := PanelContainer.new()
		chdr.add_theme_stylebox_override("panel", _panel_style(xun_cols[x_i] as Color, GOLD_BRIGHT, 5, 1, 5 if is_year else 6))
		chdr.add_child(_lbl(str(xun_titles[x_i]), 13 if is_year else 14, Color("#fff8e4")))
		cv.add_child(chdr)

		for sub_i in range(3):
			var t_num := x_i * 3 + sub_i + 1
			var tm := MonthDirector.turn_meta_for_state(state, t_num)
			var done := t_num < cur_turn
			var is_cur := t_num == cur_turn
			var cell := PanelContainer.new()
			cell.name = "AlmanacTurnCell_%d" % t_num
			cell.size_flags_vertical = Control.SIZE_EXPAND_FILL
			var bg := Color("#e1eadf") if done else (Color("#fff4d2") if is_cur else Color("#f7f1e3"))
			var brd := GOLD_BRIGHT if is_cur else (JADE if done else Color("#c2ab80"))
			cell.add_theme_stylebox_override("panel", _panel_style(bg, brd, 6, 2 if is_cur else 1, 6 if is_year else 8))
			cv.add_child(cell)
			var cell_v := VBoxContainer.new()
			cell_v.add_theme_constant_override("separation", 3 if is_year else 4)
			cell.add_child(cell_v)
			var tag_s := ("★ 今月" if is_year else "★ 今旬") if is_cur else ("✓ 已历" if done else "· 将至")
			cell_v.add_child(_lbl("%d/%d %s [%s]" % [t_num, max_t, str(tm["full_label"]), tag_s], 12 if is_year else 13, CINNABAR if is_cur else (JADE if done else INK)))
			cell_v.add_child(_lbl(str(tm["event_title"]), 11 if is_year else 12, INK, true))
			cell_v.add_child(_lbl(str(tm["theme_hint"]), 10 if is_year else 11, MUTED, true))

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 10)
	vb.add_child(foot)

	var end_b := Button.new()
	end_b.name = "AlmanacEndingGalleryBtn"
	end_b.text = "★ 岁终辞山 · 结局画卷" if is_year else "★ 下山前夜 · 结局画卷"
	end_b.custom_minimum_size = Vector2(210, 38)
	end_b.add_theme_stylebox_override("normal", _panel_style(Color("#6b441b"), GOLD_BRIGHT, 6, 2, 8))
	end_b.add_theme_color_override("font_color", Color("#fff8e4"))
	end_b.pressed.connect(on_open_ending)
	foot.add_child(end_b)

	var adv_b := Button.new()
	adv_b.name = "AlmanacAdvanceTurnBtn"
	if is_year:
		adv_b.text = "进入下一月（回满精力 100）▶" if cur_turn < max_t else "岁终大考 · 结业结算 ▶"
	else:
		adv_b.text = "进入下一旬回（回满精力 100）▶" if cur_turn < max_t else "月终大考 · 结业结算 ▶"
	adv_b.custom_minimum_size = Vector2(270, 38)
	adv_b.add_theme_stylebox_override("normal", _panel_style(JADE, GOLD_BRIGHT, 6, 2, 8))
	adv_b.add_theme_color_override("font_color", Color("#fff8e4"))
	adv_b.pressed.connect(on_advance)
	foot.add_child(adv_b)

	return ov


static func build_drill_result_overlay(drill_res: Dictionary, theme_res: Theme, on_close: Callable) -> PanelContainer:
	var ov := PanelContainer.new()
	ov.name = "MonthDrillResultOverlay"
	ov.anchor_left = 0.5
	ov.anchor_right = 0.5
	ov.anchor_top = 0.5
	ov.anchor_bottom = 0.5
	var new_skills: Array = drill_res.get("unlocked_skills", []) as Array
	ov.offset_left = -260
	ov.offset_right = 260
	ov.offset_top = -225 if not new_skills.is_empty() else -195
	ov.offset_bottom = 215 if not new_skills.is_empty() else 175
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	ov.z_index = 49
	if theme_res != null:
		ov.theme = theme_res
	ov.add_theme_stylebox_override("panel", _panel_style(PAPER, GOLD_BRIGHT, 10, 2, 14))

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	ov.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	var t_l := _lbl("◆ %s" % str(drill_res.get("label", "蜀山修习")), 19, CINNABAR)
	t_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(t_l)
	hdr.add_child(_lbl(str(drill_res.get("mood_tag", "")), 14, JADE))

	var easel_kind := str(drill_res.get("easel", "sword"))
	var easel_tex: Texture2D = TEX_EASEL_SWORD
	if easel_kind == "dao":
		easel_tex = TEX_EASEL_DAO
	elif easel_kind == "tea":
		easel_tex = TEX_EASEL_TEA
	var tr := TextureRect.new()
	tr.texture = easel_tex
	tr.custom_minimum_size = Vector2(0, 196)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vb.add_child(tr)

	var dl := _lbl(str(drill_res.get("deltas_text", "")), 16, INK, true)
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(dl)

	var new_st := str(drill_res.get("unlocked_style", ""))
	if not new_st.is_empty():
		var st_p := PanelContainer.new()
		st_p.name = "DrillUnlockedStyleBadge"
		st_p.add_theme_stylebox_override("panel", _panel_style(Color("#362612"), GOLD_BRIGHT, 6, 1, 6))
		var st_l := _lbl("★ 参透新剑路「%s」（可于「习武」或「剑心」切换入阵）" % new_st, 14, GOLD_BRIGHT, true)
		st_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		st_p.add_child(st_l)
		vb.add_child(st_p)

	if not new_skills.is_empty():
		var sk_lines: Array[String] = []
		for ns_v: Variant in new_skills:
			if ns_v is Dictionary:
				var ns := ns_v as Dictionary
				var lbl_ns := str(ns.get("label", ""))
				var kind_ns := str(ns.get("kind", "skill"))
				if kind_ns == "skill":
					var eq_note := "已自动装入剑匣" if bool(ns.get("auto_equipped", false)) else "剑匣已满，可于「剑心」调换"
					sk_lines.append("★ 习得新武学：「%s」（%s）" % [lbl_ns, eq_note])
				else:
					sk_lines.append("★ 参透绝招/天书：「%s」" % lbl_ns)
		if not sk_lines.is_empty():
			var sk_p := PanelContainer.new()
			sk_p.name = "DrillUnlockedSkillBadge"
			sk_p.add_theme_stylebox_override("panel", _panel_style(Color("#3a1b16"), GOLD_BRIGHT, 6, 1, 7))
			var sk_l := _lbl("\n".join(sk_lines), 14, GOLD_BRIGHT, true)
			sk_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sk_p.add_child(sk_l)
			vb.add_child(sk_p)

	var cb := Button.new()
	cb.name = "CloseDrillResultBtn"
	cb.text = "收剑归位"
	cb.custom_minimum_size = Vector2(140, 34)
	cb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cb.add_theme_stylebox_override("normal", _panel_style(JADE, GOLD_BRIGHT, 6, 1, 6))
	cb.add_theme_color_override("font_color", Color("#fff8e4"))
	cb.pressed.connect(on_close)
	vb.add_child(cb)

	return ov


static func build_graduation_overlay(
	state: Dictionary,
	theme_res: Theme,
	on_open_gallery: Callable,
	on_restart_month: Callable,
	on_close: Callable,
	on_open_legacy: Callable = Callable(),
	legacy_info: Dictionary = {},
	on_open_ch2: Callable = Callable()
) -> PanelContainer:
	var grad := MonthDirector.compute_month_graduation(state)
	var ev_data: Dictionary = grad.get("endings_eval", {}) as Dictionary
	var primary: Dictionary = ev_data.get("primary", {}) as Dictionary

	var ov := PanelContainer.new()
	ov.name = "MonthGraduationOverlay"
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	ov.z_as_relative = false
	ov.z_index = 1350
	if theme_res != null:
		ov.theme = theme_res
	ov.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.05, 0.04, 0.86), GOLD, 0, 0, 0))

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.add_child(center)

	var box := PanelContainer.new()
	box.name = "MonthGraduationCard"
	box.custom_minimum_size = Vector2(1020, 680)
	box.add_theme_stylebox_override("panel", _panel_style(PAPER, GOLD_BRIGHT, 12, 2, 16))
	center.add_child(box)
	_bind_responsive_card(ov, box, 1020.0, 680.0)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	box.add_child(vb)

	# Header Ribbon with Crimson Stamp & Overall Grade
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	vb.add_child(hdr)

	var seal_p := PanelContainer.new()
	seal_p.add_theme_stylebox_override("panel", _panel_style(CINNABAR, GOLD_BRIGHT, 6, 2, 6))
	seal_p.add_child(_lbl("结业总评", 16, Color("#fff8e4")))
	hdr.add_child(seal_p)

	var hdr_mid := VBoxContainer.new()
	hdr_mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_mid.add_theme_constant_override("separation", 2)
	hdr.add_child(hdr_mid)
	var is_yr_grad := bool(grad.get("is_year_mode", false))
	hdr_mid.add_child(_lbl("◆ 蜀山一年 · 四季十二月岁终结业总评" if is_yr_grad else "◆ 蜀山霜秋月 · 一月养成结业考评卷轴", 22, INK))
	hdr_mid.add_child(_lbl("总评称号：%s" % str(grad.get("overall_title", "")), 16, CINNABAR))

	var grade_box := PanelContainer.new()
	grade_box.add_theme_stylebox_override("panel", _panel_style(Color("#2a1d14"), GOLD_BRIGHT, 8, 2, 8))
	var g_row := HBoxContainer.new()
	g_row.add_theme_constant_override("separation", 10)
	grade_box.add_child(g_row)
	var g_lbl := _lbl(str(grad.get("overall_grade", "甲")), 24, GOLD_BRIGHT)
	g_lbl.name = "GradOverallGradeLabel"
	g_row.add_child(g_lbl)
	g_row.add_child(_lbl("总评 %d / 100" % int(grad.get("total_score", 0)), 16, Color("#fff4d4")))
	hdr.add_child(grade_box)

	# Profile Strip: Title + Sword Style + Dual-City Relics
	var relic_arr: Array = grad.get("relics", []) as Array
	var relic_txt := "双城手礼：" + ("、".join(relic_arr) if not relic_arr.is_empty() else "未赴双城")
	var strip := PanelContainer.new()
	strip.add_theme_stylebox_override("panel", _panel_style(Color("#ece1c9"), Color("#b2955e"), 7, 1, 8))
	var strip_l := _lbl(
		"蜀山名号：%s  ｜  当前剑路：%s（%s）  ｜  %s" % [
			str(grad.get("hero_title", "初入蜀山")),
			str(grad.get("style_name", "松风正剑")),
			str(grad.get("style_archetype", "稳守反击")),
			relic_txt,
		],
		13,
		INK,
		true
	)
	strip.add_child(strip_l)
	vb.add_child(strip)

	# 4-Column Evaluation Dimension Grid (武学 / 六艺 / 情义 / 侠名)
	var dim_row := HBoxContainer.new()
	dim_row.name = "GradDimensionsGrid"
	dim_row.add_theme_constant_override("separation", 10)
	dim_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(dim_row)

	for d_v: Variant in (grad.get("dimensions", []) as Array):
		if not (d_v is Dictionary):
			continue
		var dd := d_v as Dictionary
		var d_id := str(dd.get("id", ""))
		var d_col: Color = dd.get("color", JADE) as Color
		var d_score := int(dd.get("score", 0))
		var card := PanelContainer.new()
		card.name = "GradDimCard_" + d_id
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _panel_style(Color("#fdf8ec"), d_col, 8, 2, 10))
		dim_row.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 6)
		card.add_child(cv)

		var ch := HBoxContainer.new()
		cv.add_child(ch)
		var dn := _lbl(str(dd.get("name", "")), 20, INK)
		dn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ch.add_child(dn)
		var gp := PanelContainer.new()
		gp.add_theme_stylebox_override("panel", _panel_style(d_col, GOLD_BRIGHT, 6, 1, 4))
		gp.add_child(_lbl(str(dd.get("grade", "良")), 16, Color("#fff8e4")))
		ch.add_child(gp)

		var pb := ProgressBar.new()
		pb.custom_minimum_size = Vector2(0, 14)
		pb.max_value = 100
		pb.value = d_score
		pb.show_percentage = false
		var pbg := StyleBoxFlat.new()
		pbg.bg_color = Color("#dfd3ba")
		pbg.set_corner_radius_all(4)
		var pfg := StyleBoxFlat.new()
		pfg.bg_color = d_col
		pfg.set_corner_radius_all(4)
		pb.add_theme_stylebox_override("background", pbg)
		pb.add_theme_stylebox_override("fill", pfg)
		cv.add_child(pb)

		cv.add_child(_lbl("评分 %d / 100" % d_score, 15, d_col))
		cv.add_child(_lbl(str(dd.get("detail", "")), 14, MUTED, true))

	if is_yr_grad:
		var chron: Dictionary = grad.get("year_chronicle", {}) as Dictionary
		if not chron.is_empty():
			var ch_card := PanelContainer.new()
			ch_card.name = "GradYearChronicleCard"
			ch_card.add_theme_stylebox_override("panel", _panel_style(Color("#f4ebd7"), GOLD, 8, 1, 9))
			vb.add_child(ch_card)
			var ch_v := VBoxContainer.new()
			ch_v.add_theme_constant_override("separation", 4)
			ch_card.add_child(ch_v)
			ch_v.add_child(_lbl("◆ 蜀山一年大事记  ｜  %s" % str(chron.get("highlights", "")), 14, CINNABAR, true))
			var c_row := HBoxContainer.new()
			c_row.add_theme_constant_override("separation", 8)
			ch_v.add_child(c_row)
			for cp_v: Variant in (chron.get("companions", []) as Array):
				if not (cp_v is Dictionary):
					continue
				var cp_d := cp_v as Dictionary
				var cp_p := PanelContainer.new()
				cp_p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				cp_p.add_theme_stylebox_override("panel", _panel_style(Color("#fbf5e7"), Color("#b89c66"), 6, 1, 6))
				cp_p.add_child(_lbl("%s（心事%d/4 · 情义%d）\n%s" % [
					str(cp_d.get("name", "")),
					int(cp_d.get("bonds_done", 0)),
					int(cp_d.get("affinity", 20)),
					str(cp_d.get("quote", "")),
				], 11, INK, true))
				c_row.add_child(cp_p)

	# Highlighted Primary Unlocked Ending Card
	var end_card := PanelContainer.new()
	end_card.name = "GradPrimaryEndingCard"
	end_card.add_theme_stylebox_override("panel", _panel_style(Color("#241b14"), GOLD_BRIGHT, 9, 2, 12))
	vb.add_child(end_card)
	var ev_box := VBoxContainer.new()
	ev_box.add_theme_constant_override("separation", 4)
	end_card.add_child(ev_box)
	var e_hdr := HBoxContainer.new()
	e_hdr.add_theme_constant_override("separation", 8)
	ev_box.add_child(e_hdr)
	var e_seal := PanelContainer.new()
	e_seal.add_theme_stylebox_override("panel", _panel_style(CINNABAR, GOLD_BRIGHT, 5, 1, 4))
	e_seal.add_child(_lbl(str(primary.get("seal", "出蜀")), 15, Color("#fff8e4")))
	e_hdr.add_child(e_seal)
	var e_title := _lbl("已定格主线结局：%s" % str(primary.get("title", "青衫出蜀 · 初入江湖")), 18, GOLD_BRIGHT)
	e_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	e_hdr.add_child(e_title)
	e_hdr.add_child(_lbl("本月累计解锁 %d / 8 重结局" % int(ev_data.get("unlocked_count", 1)), 15, Color("#bfe2d2")))
	ev_box.add_child(_lbl("%s  %s" % [str(primary.get("poem", "")), str(primary.get("epilogue", ""))], 15, Color("#f2e8d4"), true))

	if not legacy_info.is_empty():
		var leg_strip := PanelContainer.new()
		leg_strip.name = "GradLegacyRecordedStrip"
		leg_strip.add_theme_stylebox_override("panel", _panel_style(Color("#e8efe6"), JADE, 7, 1, 8))
		var u_ends: Array = legacy_info.get("unlocked_endings", []) as Array
		leg_strip.add_child(_lbl(
			"★ 本月功业已记入「蜀山功业录」（累计结业 %d 局 · 已收集 %d / 8 结局 · 下周目可继承起步钱文/感悟/剑路）" % [
				int(legacy_info.get("month_clears", 1)),
				u_ends.size(),
			],
			12,
			JADE,
			true
		))
		vb.add_child(leg_strip)

	# Footer Actions
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 10)
	vb.add_child(foot)

	var stay_b := Button.new()
	stay_b.name = "GradCloseBtn"
	stay_b.text = "留山续游"
	stay_b.custom_minimum_size = Vector2(116, 40)
	stay_b.add_theme_stylebox_override("normal", _panel_style(Color("#dfd3b8"), Color("#8e7952"), 6, 1, 8))
	stay_b.add_theme_color_override("font_color", INK)
	stay_b.pressed.connect(on_close)
	foot.add_child(stay_b)

	if on_open_legacy.is_valid():
		var leg_b := Button.new()
		leg_b.name = "GradOpenLegacyBtn"
		leg_b.text = "◆ 蜀山功业录"
		leg_b.custom_minimum_size = Vector2(142, 40)
		leg_b.add_theme_stylebox_override("normal", _panel_style(Color("#3a2b1c"), GOLD_BRIGHT, 6, 2, 8))
		leg_b.add_theme_color_override("font_color", Color("#fff8e4"))
		leg_b.pressed.connect(on_open_legacy)
		foot.add_child(leg_b)

	var restart_b := Button.new()
	restart_b.name = "GradRestartMonthBtn"
	restart_b.text = "再启一年风云（二周目）" if is_yr_grad else "再启霜秋月（二周目）"
	restart_b.custom_minimum_size = Vector2(196, 40)
	restart_b.add_theme_stylebox_override("normal", _panel_style(Color("#5c3a1a"), GOLD, 6, 2, 8))
	restart_b.add_theme_color_override("font_color", Color("#fff8e4"))
	restart_b.pressed.connect(on_restart_month)
	foot.add_child(restart_b)

	var gal_b := Button.new()
	gal_b.name = "GradOpenEndingGalleryBtn"
	gal_b.text = "★ 展开下山前夜与八大结局画卷 ▶"
	gal_b.custom_minimum_size = Vector2(280, 40)
	gal_b.add_theme_stylebox_override("normal", _panel_style(JADE, GOLD_BRIGHT, 6, 2, 8))
	gal_b.add_theme_color_override("font_color", Color("#fff8e4"))
	gal_b.pressed.connect(on_open_gallery)
	foot.add_child(gal_b)

	if on_open_ch2.is_valid():
		var ch2_b := Button.new()
		ch2_b.name = "GradDepartCh2Btn"
		ch2_b.text = "★ 携修为赴第二章《出蜀入江湖》 ▶"
		ch2_b.custom_minimum_size = Vector2(290, 40)
		ch2_b.add_theme_stylebox_override("normal", _panel_style(Color("#275647"), GOLD_BRIGHT, 6, 2, 8))
		ch2_b.add_theme_color_override("font_color", Color("#fff8e4"))
		ch2_b.pressed.connect(on_open_ch2)
		foot.add_child(ch2_b)

	return ov


static func build_legacy_hall_overlay(
	legacy: Dictionary,
	theme_res: Theme,
	on_close: Callable,
	on_start_month: Callable,
	on_toggle_master: Callable
) -> PanelContainer:
	var ov := PanelContainer.new()
	ov.name = "MonthLegacyHallOverlay"
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	ov.z_as_relative = false
	ov.z_index = 1350
	if theme_res != null:
		ov.theme = theme_res
	ov.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.05, 0.04, 0.86), GOLD, 0, 0, 0))

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.add_child(center)

	var box := PanelContainer.new()
	box.name = "MonthLegacyHallCard"
	box.custom_minimum_size = Vector2(880, 580)
	box.add_theme_stylebox_override("panel", _panel_style(PAPER, GOLD_BRIGHT, 12, 2, 18))
	center.add_child(box)
	_bind_responsive_card(ov, box, 880.0, 580.0)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	box.add_child(vb)

	var m_clears := int(legacy.get("month_clears", 0))
	var m_master_clears := int(legacy.get("month_master_clears", 0))
	var best_score := int(legacy.get("month_best_score", 0))
	var best_grade := str(legacy.get("month_best_grade", ""))
	var u_endings: Array = legacy.get("unlocked_endings", []) as Array

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vb.add_child(hdr)

	var seal_txt := "宗师" if m_master_clears > 0 else ("传承" if m_clears > 0 else "初卷")
	var seal_p := PanelContainer.new()
	seal_p.add_theme_stylebox_override("panel", _panel_style(CINNABAR if m_master_clears > 0 else JADE, GOLD_BRIGHT, 6, 2, 6))
	seal_p.add_child(_lbl(seal_txt, 17, Color("#fff8e4")))
	hdr.add_child(seal_p)

	var hdr_col := VBoxContainer.new()
	hdr_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_col)
	hdr_col.add_child(_lbl("◆ 蜀山功业录 · 跨周目剑心传承", 20, INK))
	var sub_txt := "尚未完成首局一月养成，结业后将自动收录历次总评与剑路传承。"
	if m_clears > 0:
		sub_txt = "累计结业 %d 局（宗师胜出 %d 局） · 历史最高总评 %d 分（%s） · 已收结局 %d / 8" % [
			m_clears,
			m_master_clears,
			best_score,
			(best_grade if not best_grade.is_empty() else "良"),
			u_endings.size(),
		]
	hdr_col.add_child(_lbl(sub_txt, 14, MUTED))

	# Carryover Perks & Master Mode Toggle Strip
	var master_pref := bool(legacy.get("master_mode_pref", false))
	var carry_sil := clampi(int(legacy.get("carry_silver", 0)), 60, 220) + (60 if (bool(legacy.get("month_duo_won", false)) or bool(legacy.get("month_wentian_won", false))) else 0)
	var inherited_styles: Array[String] = []
	if bool(legacy.get("month_tingyu_unlocked", false)):
		inherited_styles.append("听雨快剑")
	if bool(legacy.get("month_cangya_unlocked", false)):
		inherited_styles.append("苍崖重剑")
	var style_inherit_txt := "、".join(inherited_styles) if not inherited_styles.is_empty() else "松风正剑"

	var perk_strip := PanelContainer.new()
	perk_strip.name = "LegacyPerksStrip"
	perk_strip.add_theme_stylebox_override("panel", _panel_style(Color("#ece1c9"), Color("#b2955e"), 8, 1, 10))
	vb.add_child(perk_strip)
	var pk_row := HBoxContainer.new()
	pk_row.add_theme_constant_override("separation", 10)
	perk_strip.add_child(pk_row)
	var pk_msg := "下周目起步继承：钱文 +%d 文 · 周天感悟 +1 · 继承剑路「%s」" % [carry_sil, style_inherit_txt]
	if m_clears <= 0 and int(legacy.get("clears", 0)) <= 0:
		pk_msg = "完成一局「蜀山一月养成」即可开启二周目传承（钱文/感悟/剑路）。现在也可提前开关宗师试剑！"
	var pk_lbl := _lbl(pk_msg, 15, INK, true)
	pk_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pk_row.add_child(pk_lbl)

	var master_btn := Button.new()
	master_btn.name = "LegacyMasterModeToggleBtn"
	master_btn.text = "★ 宗师试剑：已开启" if master_pref else "宗师试剑：未开启"
	master_btn.tooltip_text = "开启后新开一月养成：敌方气血 +35%、攻击 +1；演武胜出赏银 +50% 且月终侠名额外 +10。"
	master_btn.custom_minimum_size = Vector2(182, 36)
	master_btn.add_theme_stylebox_override("normal", _panel_style(CINNABAR if master_pref else Color("#4c3219"), GOLD_BRIGHT, 6, 2, 6))
	master_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	master_btn.pressed.connect(on_toggle_master)
	pk_row.add_child(master_btn)

	# 2-Column Body: Endings Collection + Past Runs / Milestones
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(body)

	var end_panel := PanelContainer.new()
	end_panel.name = "LegacyEndingsPanel"
	end_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	end_panel.add_theme_stylebox_override("panel", _panel_style(Color("#fdf8ec"), Color("#b2955e"), 8, 1, 10))
	body.add_child(end_panel)
	var ev := VBoxContainer.new()
	ev.add_theme_constant_override("separation", 6)
	end_panel.add_child(ev)
	ev.add_child(_lbl("◆ 八大江湖结局收集（%d / 8）" % u_endings.size(), 16, INK))
	var e_grid := GridContainer.new()
	e_grid.columns = 2
	e_grid.add_theme_constant_override("h_separation", 6)
	e_grid.add_theme_constant_override("v_separation", 6)
	ev.add_child(e_grid)
	for ed: Dictionary in EndingGalleryScript.ENDING_DEFS:
		var eid := str(ed.get("id", ""))
		var got := eid in u_endings
		var ec := PanelContainer.new()
		ec.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ec.add_theme_stylebox_override("panel", _panel_style(Color("#e4efe8") if got else Color("#efe7d6"), JADE if got else Color("#b8aa8f"), 6, 1, 6))
		var e_row := HBoxContainer.new()
		e_row.add_theme_constant_override("separation", 6)
		ec.add_child(e_row)
		var tag_p := PanelContainer.new()
		tag_p.add_theme_stylebox_override("panel", _panel_style(JADE if got else Color("#8f8474"), GOLD, 4, 1, 3))
		tag_p.add_child(_lbl(str(ed.get("seal", "")), 13, Color("#fff8e4")))
		e_row.add_child(tag_p)
		var et_l := _lbl(("%s · %s" % [str(ed.get("title", "")).split(" · ")[0], "★已录" if got else "未录"]), 14, INK if got else MUTED)
		et_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		e_row.add_child(et_l)
		e_grid.add_child(ec)

	var hist_panel := PanelContainer.new()
	hist_panel.name = "LegacyHistoryPanel"
	hist_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hist_panel.add_theme_stylebox_override("panel", _panel_style(Color("#fdf8ec"), Color("#b2955e"), 8, 1, 10))
	body.add_child(hist_panel)
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 6)
	hist_panel.add_child(hv)
	hv.add_child(_lbl("◆ 里程碑与历次霜秋考评纪录", 16, INK))

	var ms_row := HFlowContainer.new()
	ms_row.add_theme_constant_override("h_separation", 6)
	ms_row.add_theme_constant_override("v_separation", 4)
	hv.add_child(ms_row)
	for ms_item: Array in [
		["听雨传承", bool(legacy.get("month_tingyu_unlocked", false))],
		["苍崖传承", bool(legacy.get("month_cangya_unlocked", false))],
		["双璧破锋", bool(legacy.get("month_duo_won", false))],
		["问天剑传", bool(legacy.get("month_wentian_won", false))],
	]:
		var ms_p := PanelContainer.new()
		var ms_on := bool(ms_item[1])
		ms_p.add_theme_stylebox_override("panel", _panel_style(JADE if ms_on else Color("#dfd5c1"), GOLD if ms_on else Color("#a7987c"), 5, 1, 4))
		ms_p.add_child(_lbl(("★ " if ms_on else "") + str(ms_item[0]), 13, Color("#fff8e4") if ms_on else MUTED))
		ms_row.add_child(ms_p)

	var runs: Array = legacy.get("legacy_runs", []) as Array
	if runs.is_empty():
		hv.add_child(_lbl("暂无结业纪录。通完一次九回霜秋月即可在此留下历次评定榜单。", 14, MUTED, true))
	else:
		var idx_r := 1
		for r_v: Variant in runs:
			if not (r_v is Dictionary):
				continue
			var rd := r_v as Dictionary
			var r_card := PanelContainer.new()
			r_card.add_theme_stylebox_override("panel", _panel_style(Color("#f4ead6"), Color("#c3ab7b"), 6, 1, 6))
			var m_tag := " [宗师]" if bool(rd.get("master_mode", false)) else ""
			r_card.add_child(_lbl(
				"#%d  %d分(%s)%s · %s · %s" % [
					idx_r,
					int(rd.get("score", 0)),
					str(rd.get("grade", "平")),
					m_tag,
					str(rd.get("style_name", "松风正剑")),
					str(rd.get("primary_ending", "青衫出蜀")).split(" · ")[0],
				],
				12,
				INK
			))
			hv.add_child(r_card)
			idx_r += 1
			if idx_r > 5:
				break

	# Footer
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 10)
	vb.add_child(foot)

	var close_b := Button.new()
	close_b.name = "CloseLegacyHallBtn"
	close_b.text = "合上功业录"
	close_b.custom_minimum_size = Vector2(138, 38)
	close_b.add_theme_stylebox_override("normal", _panel_style(Color("#dfd3b8"), Color("#8e7952"), 6, 1, 8))
	close_b.add_theme_color_override("font_color", INK)
	close_b.pressed.connect(on_close)
	foot.add_child(close_b)

	var start_b := Button.new()
	start_b.name = "LegacyStartMonthBtn"
	start_b.text = "★ 携剑心传承再启霜秋月 ▶" if (m_clears > 0 or int(legacy.get("clears", 0)) > 0) else "★ 开启首次霜秋月养成 ▶"
	start_b.custom_minimum_size = Vector2(246, 38)
	start_b.add_theme_stylebox_override("normal", _panel_style(JADE, GOLD_BRIGHT, 6, 2, 8))
	start_b.add_theme_color_override("font_color", Color("#fff8e4"))
	start_b.pressed.connect(on_start_month)
	foot.add_child(start_b)

	return ov


static func build_battle_report_overlay(report: Dictionary, theme_res: Theme, on_close: Callable, on_build: Callable = Callable(), on_rematch: Callable = Callable()) -> PanelContainer:
	var ov := PanelContainer.new()
	ov.name = "MonthBattleReportOverlay"
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	ov.z_index = 51
	if theme_res != null:
		ov.theme = theme_res
	ov.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.05, 0.04, 0.78), GOLD, 0, 0, 0))

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.add_child(center)

	var box := PanelContainer.new()
	box.name = "MonthBattleReportCard"
	box.custom_minimum_size = Vector2(580, 360)
	box.add_theme_stylebox_override("panel", _panel_style(PAPER, GOLD_BRIGHT, 12, 2, 18))
	center.add_child(box)
	_bind_responsive_card(ov, box, 580.0, 360.0)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	box.add_child(vb)

	var won := bool(report.get("won", true))
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vb.add_child(hdr)

	var seal_p := PanelContainer.new()
	seal_p.add_theme_stylebox_override("panel", _panel_style(JADE if won else CINNABAR, GOLD_BRIGHT, 6, 2, 6))
	seal_p.add_child(_lbl("大胜" if won else "切磋", 17, Color("#fff8e4")))
	hdr.add_child(seal_p)

	var t_col := VBoxContainer.new()
	t_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(t_col)
	t_col.add_child(_lbl(str(report.get("battle_title", "蜀山演武战报")), 20, INK))
	t_col.add_child(_lbl("月历战后简报 · 剑心进境已同步回写", 14, MUTED))

	var acc_col := Color(str(report.get("style_accent_hex", "#66e2b4")))
	var st_badge := PanelContainer.new()
	st_badge.add_theme_stylebox_override("panel", _panel_style(Color("#241b14"), acc_col, 7, 2, 7))
	st_badge.add_child(_lbl("%s · %s" % [str(report.get("style_name", "松风正剑")), str(report.get("style_archetype", "稳守反击"))], 15, acc_col))
	hdr.add_child(st_badge)

	var stat_row := HBoxContainer.new()
	stat_row.add_theme_constant_override("separation", 10)
	vb.add_child(stat_row)
	var cells := [
		["累计剑伤", "%d 伤" % int(report.get("total_damage", 0)), CINNABAR],
		["剑路绝招", "%d 触发 / %d 绝招" % [int(report.get("style_triggers", 0)), int(report.get("sig_casts", 0))], JADE],
		["破招回合", "%d 破招 / %d 回合" % [int(report.get("charge_breaks", 0)), int(report.get("rounds", 1))], Color("#8b5a1e")],
	]
	for cs: Array in cells:
		var cp := PanelContainer.new()
		cp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cp.add_theme_stylebox_override("panel", _panel_style(Color("#fdf8ec"), cs[2] as Color, 8, 2, 10))
		stat_row.add_child(cp)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 4)
		cp.add_child(cv)
		cv.add_child(_lbl(str(cs[0]), 14, MUTED))
		cv.add_child(_lbl(str(cs[1]), 18, cs[2] as Color))

	var rew_p := PanelContainer.new()
	rew_p.add_theme_stylebox_override("panel", _panel_style(Color("#ece1c9"), Color("#b2955e"), 8, 1, 10))
	rew_p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var rew_v := VBoxContainer.new()
	rew_v.add_theme_constant_override("separation", 5)
	rew_p.add_child(rew_v)
	var rew_l := _lbl(str(report.get("reward_text", "战后已记入山门功课。")), 15, INK, true)
	rew_v.add_child(rew_l)
	var hl_arr: Array = report.get("highlights", []) as Array
	var hl_box := VBoxContainer.new()
	hl_box.name = "BattleReportHighlightsBox"
	hl_box.add_theme_constant_override("separation", 2)
	var hl_hdr := "【本战高光录】 侧背 %d · 合击 %d · 地利 %d" % [
		int(report.get("flank_hits", 0)),
		int(report.get("combo_casts", 0)),
		int(report.get("terrain_procs", 0)),
	]
	hl_box.add_child(_lbl(hl_hdr, 14, JADE, true))
	if hl_arr.is_empty():
		hl_box.add_child(_lbl("· 稳扎稳打收剑归鞘，步法沉凝。", 14, MUTED, true))
	else:
		for hl_item: Variant in hl_arr:
			hl_box.add_child(_lbl("· " + str(hl_item), 14, INK, true))
	rew_v.add_child(hl_box)
	vb.add_child(rew_p)

	var foot := HBoxContainer.new()
	foot.name = "BattleReportActionsRow"
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 10)
	vb.add_child(foot)

	var share_txt := str(report.get("share_text", "")).strip_edges()
	if not share_txt.is_empty():
		var sb := Button.new()
		sb.name = "BattleReportCopyShareBtn"
		sb.text = "复制战报帖"
		sb.custom_minimum_size = Vector2(126, 38)
		sb.add_theme_stylebox_override("normal", _panel_style(Color("#364538"), GOLD_BRIGHT, 6, 2, 8))
		sb.add_theme_color_override("font_color", Color("#fff8e4"))
		sb.pressed.connect(func() -> void:
			DisplayServer.clipboard_set(share_txt)
			rew_l.text = "★ 试剑战报帖已写入剪贴板！\n" + share_txt
		)
		foot.add_child(sb)

	if on_build.is_valid():
		var bb := Button.new()
		bb.name = "BattleReportOpenBuildBtn"
		bb.text = "调配剑心 [K]"
		bb.custom_minimum_size = Vector2(146, 38)
		bb.add_theme_stylebox_override("normal", _panel_style(Color("#4c3219"), GOLD_BRIGHT, 6, 2, 8))
		bb.add_theme_color_override("font_color", Color("#fff8e4"))
		bb.pressed.connect(on_build)
		foot.add_child(bb)

	if on_rematch.is_valid():
		var rb := Button.new()
		rb.name = "BattleReportRematchBtn"
		rb.text = "再战一场"
		rb.custom_minimum_size = Vector2(132, 38)
		rb.add_theme_stylebox_override("normal", _panel_style(CINNABAR, GOLD_BRIGHT, 6, 2, 8))
		rb.add_theme_color_override("font_color", Color("#fff8e4"))
		rb.pressed.connect(on_rematch)
		foot.add_child(rb)

	var cb := Button.new()
	cb.name = "CloseBattleReportBtn"
	cb.text = "收剑归院"
	cb.custom_minimum_size = Vector2(148, 38)
	cb.add_theme_stylebox_override("normal", _panel_style(JADE, GOLD_BRIGHT, 6, 2, 8))
	cb.add_theme_color_override("font_color", Color("#fff8e4"))
	cb.pressed.connect(on_close)
	foot.add_child(cb)

	return ov


class _EventCloudBubble extends Control:
	var tail_x_frac: float = 0.50
	var _t: float = 0.0

	func _process(d_sec: float) -> void:
		if not is_visible_in_tree():
			return
		_t += d_sec
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var top_y := 14.0
		var h := size.y - top_y - 2.0
		if w < 80.0 or h < 40.0:
			return
		var sh_st := StyleBoxFlat.new()
		sh_st.bg_color = Color(0.06, 0.05, 0.03, 0.28)
		sh_st.set_corner_radius_all(12)
		draw_style_box(sh_st, Rect2(8.0, top_y + 3.0, w - 12.0, h))
		var bub_st := StyleBoxFlat.new()
		bub_st.bg_color = Color("#fdfaf2")
		bub_st.border_color = Color("#241c16")
		bub_st.set_border_width_all(2)
		bub_st.set_corner_radius_all(10)
		draw_style_box(bub_st, Rect2(8.0, top_y, w - 16.0, h))
		draw_rect(Rect2(13.0, top_y + 5.0, w - 26.0, h - 10.0), Color(0.78, 0.60, 0.28, 0.40), false, 1.0)
		# Dark wood scroll-rod endcaps
		draw_rect(Rect2(1.0, top_y + 6.0, 9.0, h - 12.0), Color("#4a321d"))
		draw_rect(Rect2(1.0, top_y + 6.0, 9.0, h - 12.0), Color("#d7b56d"), false, 1.2)
		draw_rect(Rect2(w - 10.0, top_y + 6.0, 9.0, h - 12.0), Color("#4a321d"))
		draw_rect(Rect2(w - 10.0, top_y + 6.0, 9.0, h - 12.0), Color("#d7b56d"), false, 1.2)

		# Aim upward pointer cleanly toward active standing speaker above
		var tx := clampf(w * tail_x_frac, 72.0, w - 72.0)
		var poly := PackedVector2Array([
			Vector2(tx - 14.0, top_y + 2.0),
			Vector2(tx + 14.0, top_y + 2.0),
			Vector2(tx, 1.0),
		])
		draw_colored_polygon(poly, Color("#fdfaf2"))
		draw_line(poly[0], poly[2], Color("#241c16"), 2.2, true)
		draw_line(poly[1], poly[2], Color("#241c16"), 2.2, true)

		var dy := sin(_t * 5.0) * 2.4
		var dc := Vector2(w - 28.0, top_y + h - 16.0 + dy)
		var dpts := PackedVector2Array([
			dc + Vector2(0, -6.0), dc + Vector2(5.0, 0), dc + Vector2(0, 6.0), dc + Vector2(-5.0, 0),
		])
		draw_colored_polygon(dpts, Color("#4ea8c8"))
		draw_polyline(dpts + PackedVector2Array([dpts[0]]), Color("#22566b"), 1.3, true)


class _EventInkCol extends Control:
	var label_txt := ""
	var value: int = 0
	var max_value: int = 100
	var bar_color := Color("#2a221b")
	var delta: int = 0
	var _anim_t: float = 0.0

	func _process(d_sec: float) -> void:
		if not is_visible_in_tree():
			return
		if _anim_t < 1.0:
			_anim_t = minf(1.0, _anim_t + d_sec * 2.0)
			queue_redraw()

	func _draw() -> void:
		var font := get_theme_default_font()
		var chars := label_txt.split("\n")
		for ci in chars.size():
			draw_string(font, Vector2(4.0, roundf(14.0 + ci * 13.0)), chars[ci], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#1e1711"))
		var bar_top := 13.0 + chars.size() * 13.0
		var bar_h := maxf(16.0, size.y - bar_top - 4.0)
		var bx := 7.0
		draw_rect(Rect2(bx, bar_top, 6.0, bar_h), Color(0.74, 0.68, 0.54, 0.45))
		var ease_t := 1.0 - pow(1.0 - _anim_t, 2.0)
		var start_v := float(value - delta) if delta != 0 else float(value)
		var cur_v := lerpf(start_v, float(value), ease_t)
		var fill := clampf(cur_v / float(maxi(1, max_value)), 0.05, 1.0)
		var fh := bar_h * fill
		var col := Color("#b83328") if delta > 0 else bar_color
		draw_rect(Rect2(bx, bar_top + bar_h - fh, 6.0, fh), col)
		if delta != 0:
			var ds := ("+%d" % delta) if delta > 0 else ("%d" % delta)
			draw_string(font, Vector2(0.0, roundf(size.y - 1.0)), ds, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#b83328") if delta > 0 else Color("#354860"))


class _EventStatsScrollBar extends Control:
	var _inner: HBoxContainer

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_inner = HBoxContainer.new()
		_inner.alignment = BoxContainer.ALIGNMENT_CENTER
		_inner.add_theme_constant_override("separation", 14)
		_inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_inner.offset_left = 48
		_inner.offset_right = -48
		_inner.offset_top = 10
		_inner.offset_bottom = -6
		add_child(_inner)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_rect(Rect2(0, 0, w, h), Color("#21150e"))
		draw_rect(Rect2(0, 0, w, 6.0), Color("#3b2619"))
		draw_line(Vector2(0, 1.5), Vector2(w, 1.5), Color("#c2964c"), 2.0)
		var paper_r := Rect2(36, 7, w - 72, h - 11)
		draw_rect(paper_r, Color("#f6eedb"))
		draw_rect(paper_r, Color("#a38552"), false, 1.4)
		var r_tex := TEX_UI_ROLLER
		if r_tex != null:
			var rsz := r_tex.get_size()
			var rh := h - 2.0
			var rw := rh * (rsz.x / maxf(1.0, rsz.y))
			draw_texture_rect(r_tex, Rect2(8.0, 1.0, rw, rh), false)
			draw_set_transform(Vector2(w - 8.0, 1.0), 0.0, Vector2(-1.0, 1.0))
			draw_texture_rect(r_tex, Rect2(0.0, 0.0, rw, rh), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func populate(stats: Dictionary, pre_stats: Dictionary, turn_num: int, state: Dictionary = {}) -> void:
		for ch: Node in _inner.get_children():
			ch.queue_free()
		var t_lbl := Label.new()
		if MonthDirector.is_year_mode(state):
			var tm := MonthDirector.turn_meta_for_state(state, turn_num)
			t_lbl.text = "%s·%s\n第%d/12月" % [str(tm.get("xun_name", "正月")), str(tm.get("sub_name", "立春")), mini(12, turn_num)]
		else:
			var tm := MonthDirector.turn_meta(turn_num)
			t_lbl.text = "%s\n第%d/9回" % [str(tm["xun_name"]) + str(tm["sub_name"]), mini(9, turn_num)]
		t_lbl.add_theme_font_size_override("font_size", 14)
		t_lbl.add_theme_color_override("font_color", Color("#2a221b"))
		t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_inner.add_child(t_lbl)

		var groups := [
			["属\n性", [
				["精\n力", "energy", Color("#2e6f63"), 100],
				["心\n情", "mood", Color("#b86634"), 100],
				["修\n为", "cultivation", Color("#9a4a24"), 30],
				["理\n解", "understanding", Color("#5e4d82"), 30],
				["剑\n术", "sword", Color("#8a392c"), 30],
			]],
			["同\n门", [
				["听\n岚", "affinity_tinglan", Color("#2d6355"), 100],
				["小\n棠", "affinity_xiaotang", Color("#a2543d"), 100],
				["云\n舟", "affinity_yunzhou", Color("#475b7a"), 100],
			]],
		]
		for grp: Array in groups:
			var vsep := ColorRect.new()
			vsep.color = Color(0.45, 0.36, 0.24, 0.35)
			vsep.custom_minimum_size = Vector2(1.5, 64)
			vsep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			_inner.add_child(vsep)
			var gl := Label.new()
			gl.text = str(grp[0])
			gl.add_theme_font_size_override("font_size", 13)
			gl.add_theme_color_override("font_color", Color("#9a3529"))
			_inner.add_child(gl)
			for cspec: Array in (grp[1] as Array):
				var key := str(cspec[1])
				var val := int(stats.get(key, 0))
				var dlt := (val - int(pre_stats.get(key, val))) if not pre_stats.is_empty() else 0
				var col_n := _EventInkCol.new()
				col_n.label_txt = str(cspec[0])
				col_n.value = val
				col_n.max_value = int(cspec[3])
				col_n.bar_color = cspec[2] as Color
				col_n.delta = dlt
				col_n.custom_minimum_size = Vector2(22, 70)
				_inner.add_child(col_n)

		var sil_sep := ColorRect.new()
		sil_sep.color = Color(0.45, 0.36, 0.24, 0.35)
		sil_sep.custom_minimum_size = Vector2(1.5, 64)
		sil_sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_inner.add_child(sil_sep)
		var sil_v := int(stats.get("silver", 0))
		var sil_d := (sil_v - int(pre_stats.get("silver", sil_v))) if not pre_stats.is_empty() else 0
		var s_lbl := Label.new()
		s_lbl.text = "钱文 %d 文" % sil_v + (("（+%d）" % sil_d) if sil_d > 0 else "")
		s_lbl.add_theme_font_size_override("font_size", 15)
		s_lbl.add_theme_color_override("font_color", Color("#9a3529") if sil_d > 0 else Color("#2d6355"))
		_inner.add_child(s_lbl)
