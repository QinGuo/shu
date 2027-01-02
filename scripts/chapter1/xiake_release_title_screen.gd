extends Control
class_name XiakeReleaseTitleScreen

## 发行版主标题首页（《蜀道侠客行》）：
##  - 左侧水墨留白品牌与五项精简主菜单（继续 / 新启 / 读档 / 志录 / 设置）
##  - 沉浸式全景蜀山画卷与御风立绘
##  - 「启程引路」两步式新玩家开局引导弹层（选篇 + 难度与 0.5x 倍速预设）
##  - 右下角低打扰「调试模式」入口，一键切入完整调试工作台

const XiakeCharacterActor := preload("res://scripts/chapter1/xiake_character_actor.gd")
const WuxiaSettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
const WuxiaUiPolish := preload("res://scripts/chapter1/wuxia_ui_polish.gd")

const TITLE_BG_MOUNTAINS_PATH := "res://assets/art/xiake_ui/title_bg_mountains.webp"
const TITLE_FG_VERANDA_PATH := "res://assets/art/xiake_ui/title_fg_veranda.webp"
const TITLE_HERO_JIANG_PATH := "res://assets/art/xiake_ui/title_hero_jiang.webp"
const TITLE_LOGO_CALLIGRAPHY_PATH := "res://assets/art/xiake_ui/title_logo_calligraphy.webp"
const TITLE_BTN_NORMAL_PATH := "res://assets/art/xiake_ui/title_btn_normal.png"
const TITLE_BTN_HOVER_PATH := "res://assets/art/xiake_ui/title_btn_hover.png"
const TITLE_BTN_COMPACT_NORMAL_PATH := "res://assets/art/xiake_ui/title_btn_compact_normal.png"
const TITLE_BTN_COMPACT_HOVER_PATH := "res://assets/art/xiake_ui/title_btn_compact_hover.png"

const CREAM_INK := Color("#fff8e6")
const MIST_SUB := Color("#d8e5dc")
const GOLD := Color("#d9b664")
const GOLD_BRIGHT := Color("#ffe392")
const VERMILION := Color("#7a271d")
const VERMILION_HOVER := Color("#963327")
const JADE_DARK := Color(0.08, 0.14, 0.12, 0.88)
const JADE_HOVER := Color(0.13, 0.22, 0.19, 0.96)
const SLATE_MUTED := Color(0.08, 0.11, 0.10, 0.72)

const SUMI_INK := Color("#26201a")
const VERMILION_INK := Color("#7d291c")
const PARCHMENT_BG := Color("#efe8d6")

const DIFF_ORDER := ["story", "normal", "master", "grandmaster"]
const SPEED_OPTIONS := [
	[0.5, "0.5x 慢速"],
	[1.0, "1x 常速"],
	[2.0, "2x 疾速"],
	[3.0, "3x 极速"],
]

var _live_surface: Control
var _ctx: Dictionary = {}
var _compendium_open: bool = false
var _selected_mode: String = "journey"

var _compendium_drawer: Control
var _compendium_btn: Button
var _onboarding_modal: Control
var _confirm_start: Button
var _mode_cards: Dictionary = {}
var _diff_buttons: Dictionary = {}
var _diff_desc_lbl: Label
var _speed_buttons: Array[Dictionary] = []
var _menu_column: Control
var _bg_far_rect: TextureRect
var _parallax_t: float = 0.0
var _seal_taps: int = 0
var _dev_unlocked: bool = false
var _park_btn: Button
var _dbg_btn: Button
var _ver_lbl: Label


static func _load_art_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _init() -> void:
	name = "XiakeReleaseTitleScreen"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 25


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		var jb := (event as InputEventJoypadButton).button_index
		if is_instance_valid(_onboarding_modal) and _onboarding_modal.visible:
			if jb == JOY_BUTTON_B:
				_close_onboarding_modal()
				accept_event()
			elif jb == JOY_BUTTON_A and is_instance_valid(_confirm_start):
				_confirm_start.pressed.emit()
				accept_event()
			return
		if jb == JOY_BUTTON_A:
			var foc := get_viewport().gui_get_focus_owner() if get_viewport() != null else null
			if foc is Button and (foc as Button).is_visible_in_tree():
				(foc as Button).pressed.emit()
				accept_event()
			else:
				var primary := find_child("ReleaseContinueBtn", true, false) as Button
				if primary == null or not primary.visible:
					primary = find_child("ReleaseNewJourneyBtn", true, false) as Button
				if primary != null and primary.visible:
					primary.grab_focus()
					primary.pressed.emit()
					accept_event()
		return
	if is_instance_valid(_onboarding_modal) and _onboarding_modal.visible and event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			_close_onboarding_modal()
			accept_event()


func get_live_surface() -> Control:
	return _live_surface


func _panel_style(bg: Color, border: Color, radius: int = 8, bw: int = 1, pad_h: int = 12, pad_v: int = 8) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(bw)
	st.set_corner_radius_all(radius)
	st.content_margin_left = pad_h
	st.content_margin_right = pad_h
	st.content_margin_top = pad_v
	st.content_margin_bottom = pad_v
	return st


func _scroll_style(tex: Texture2D, pad_l: int = 18, pad_r: int = 18, pad_v: int = 8, tint: Color = Color.WHITE, compact: bool = false) -> StyleBoxTexture:
	var st := StyleBoxTexture.new()
	st.texture = tex
	st.texture_margin_left = 17.0 if compact else 34.0
	st.texture_margin_right = 17.0 if compact else 34.0
	st.texture_margin_top = 10.0 if compact else 16.0
	st.texture_margin_bottom = 10.0 if compact else 16.0
	st.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	st.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	st.modulate_color = tint
	st.content_margin_left = pad_l
	st.content_margin_right = pad_r
	st.content_margin_top = pad_v
	st.content_margin_bottom = pad_v
	return st


func _lbl(text_str: String, font_sz: int, col: Color, wrap: bool = false) -> Label:
	var l := Label.new()
	l.text = text_str
	l.add_theme_font_size_override("font_size", font_sz)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _btn(text_str: String, node_name: String, cb: Callable, bg: Color, hov: Color, border: Color, bw: int = 1, fcol: Color = CREAM_INK, font_sz: int = 15, height_px: int = 44) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = text_str
	b.custom_minimum_size.y = height_px
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", font_sz)
	b.add_theme_stylebox_override("normal", _panel_style(bg, border, 7, bw, 14, 8))
	b.add_theme_stylebox_override("hover", _panel_style(hov, GOLD_BRIGHT, 7, bw, 14, 8))
	b.add_theme_stylebox_override("pressed", _panel_style(hov.darkened(0.12), GOLD_BRIGHT, 7, bw, 14, 8))
	b.add_theme_stylebox_override("focus", _panel_style(hov, GOLD_BRIGHT, 7, maxi(2, bw), 14, 8))
	for cname: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(cname, fcol)
	if cb.is_valid():
		b.pressed.connect(cb)
	return b


func _scroll_btn(text_str: String, node_name: String, cb: Callable, is_primary: bool, font_sz: int = 16, height_px: int = 46, compact: bool = false) -> Button:
	var norm_tex := _load_art_tex(TITLE_BTN_COMPACT_NORMAL_PATH if compact else TITLE_BTN_NORMAL_PATH)
	var hov_tex := _load_art_tex(TITLE_BTN_COMPACT_HOVER_PATH if compact else TITLE_BTN_HOVER_PATH)
	if norm_tex == null:
		norm_tex = _load_art_tex(TITLE_BTN_NORMAL_PATH)
	if hov_tex == null:
		hov_tex = _load_art_tex(TITLE_BTN_HOVER_PATH)
	if norm_tex == null or hov_tex == null:
		var fb_bg := VERMILION if is_primary else JADE_DARK
		var fb_hov := VERMILION_HOVER if is_primary else JADE_HOVER
		var fb_brd := GOLD_BRIGHT if is_primary else Color("#739585")
		return _btn(text_str, node_name, cb, fb_bg, fb_hov, fb_brd, 2 if is_primary else 1, CREAM_INK, font_sz, height_px)

	var b := Button.new()
	b.name = node_name
	b.text = text_str
	b.custom_minimum_size.y = height_px
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", font_sz)

	var pl := 12 if compact else 18
	var pr := 12 if compact else 18
	var pv := 4 if compact else 8
	if is_primary:
		b.add_theme_stylebox_override("normal", _scroll_style(hov_tex, pl, pr, pv, Color.WHITE, compact))
		b.add_theme_stylebox_override("hover", _scroll_style(hov_tex, pl, pr, pv, Color(1.04, 1.01, 0.98, 1.0), compact))
		b.add_theme_stylebox_override("focus", _scroll_style(hov_tex, pl, pr, pv, Color(1.04, 1.01, 0.98, 1.0), compact))
		b.add_theme_stylebox_override("pressed", _scroll_style(hov_tex, pl, pr, pv, Color(0.93, 0.89, 0.85, 1.0), compact))
		for cname: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(cname, VERMILION_INK)
	else:
		b.add_theme_stylebox_override("normal", _scroll_style(norm_tex, pl, pr, pv, Color.WHITE, compact))
		b.add_theme_stylebox_override("hover", _scroll_style(hov_tex, pl, pr, pv, Color.WHITE, compact))
		b.add_theme_stylebox_override("focus", _scroll_style(hov_tex, pl, pr, pv, Color.WHITE, compact))
		b.add_theme_stylebox_override("pressed", _scroll_style(hov_tex, pl, pr, pv, Color(0.94, 0.90, 0.86, 1.0), compact))
		b.add_theme_color_override("font_color", SUMI_INK)
		for hname: String in ["font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(hname, VERMILION_INK)

	if cb.is_valid():
		b.pressed.connect(cb)
	return b


func _invoke(key: String) -> void:
	var cb: Variant = _ctx.get(key, Callable())
	if cb is Callable and (cb as Callable).is_valid():
		(cb as Callable).call()


func setup(ctx: Dictionary) -> void:
	_ctx = ctx
	for ch: Node in get_children():
		ch.queue_free()
	_live_surface = null
	_bg_far_rect = null
	_parallax_t = 0.0
	_seal_taps = 0
	_dev_unlocked = _detect_initial_dev_unlock()
	_park_btn = null
	_dbg_btn = null
	_ver_lbl = null
	_compendium_drawer = null
	_onboarding_modal = null
	_mode_cards.clear()
	_diff_buttons.clear()
	_speed_buttons.clear()

	# 1. Full-Bleed Living Mountain Backdrop & Pixel-Locked Veranda Layers
	var bg_base := ColorRect.new()
	bg_base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_base.color = PARCHMENT_BG
	add_child(bg_base)

	var surf := Control.new()
	surf.name = "ReleaseCoverLiveSurface"
	surf.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	surf.clip_contents = true
	surf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(surf)
	_live_surface = surf

	var mountains_tex := _load_art_tex(TITLE_BG_MOUNTAINS_PATH)
	if mountains_tex == null:
		mountains_tex = ctx.get("cover_tex", null) as Texture2D
	if mountains_tex != null:
		var art := TextureRect.new()
		art.name = "ReleaseCoverArt"
		art.texture = mountains_tex
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.z_index = 1
		surf.add_child(art)
		_bg_far_rect = art

	var veranda_tex := _load_art_tex(TITLE_FG_VERANDA_PATH)
	if veranda_tex != null:
		var veranda_rect := TextureRect.new()
		veranda_rect.name = "ReleaseVerandaFrame"
		veranda_rect.texture = veranda_tex
		veranda_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		veranda_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		veranda_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		veranda_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		veranda_rect.z_index = 3
		surf.add_child(veranda_rect)

	var hero_tex := _load_art_tex(TITLE_HERO_JIANG_PATH)
	if hero_tex != null:
		var hero_rect := TextureRect.new()
		hero_rect.name = "ReleaseCoverHeroActor"
		hero_rect.texture = hero_tex
		hero_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hero_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hero_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		hero_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hero_rect.z_index = 4
		surf.add_child(hero_rect)
	else:
		var hero_actor := XiakeCharacterActor.new()
		hero_actor.name = "ReleaseCoverHeroActor"
		hero_actor.configure("jiang", null, false)
		hero_actor.set_expression("calm", "none", false, false)
		hero_actor.set_speaking(false)
		hero_actor.anchor_left = 0.65
		hero_actor.anchor_right = 0.90
		hero_actor.anchor_top = 0.36
		hero_actor.anchor_bottom = 0.86
		hero_actor.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hero_actor.z_index = 4
		surf.add_child(hero_actor)

	# 2. Warm Song Paper-Mist Left Scrim for crisp calligraphy legibility
	var scrim_grad := Gradient.new()
	scrim_grad.colors = PackedColorArray([
		Color(0.96, 0.93, 0.87, 0.92),
		Color(0.96, 0.93, 0.87, 0.78),
		Color(0.96, 0.93, 0.87, 0.22),
		Color(0.96, 0.93, 0.87, 0.0),
	])
	scrim_grad.offsets = PackedFloat32Array([0.0, 0.22, 0.42, 0.54])
	var scrim_tex := GradientTexture2D.new()
	scrim_tex.gradient = scrim_grad
	scrim_tex.width = 512
	scrim_tex.height = 16
	scrim_tex.fill_from = Vector2(0.0, 0.5)
	scrim_tex.fill_to = Vector2(1.0, 0.5)
	var left_scrim := TextureRect.new()
	left_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	left_scrim.texture = scrim_tex
	left_scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	left_scrim.stretch_mode = TextureRect.STRETCH_SCALE
	left_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_scrim.z_index = 6
	add_child(left_scrim)

	# 3. Left Calligraphy Brand Block & Song-Scroll Menu Column
	var menu_col := VBoxContainer.new()
	menu_col.name = "ReleaseMenuColumn"
	menu_col.anchor_left = 0.048
	menu_col.anchor_right = 0.048
	menu_col.anchor_top = 0.082
	menu_col.anchor_bottom = 0.90
	menu_col.offset_left = 0.0
	menu_col.offset_right = 388.0
	menu_col.add_theme_constant_override("separation", 10)
	menu_col.z_index = 10
	add_child(menu_col)
	_menu_column = menu_col

	var eyebrow_row := HBoxContainer.new()
	eyebrow_row.add_theme_constant_override("separation", 8)
	eyebrow_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	menu_col.add_child(eyebrow_row)
	var seal_btn := Button.new()
	seal_btn.name = "ReleaseShushanSealBtn"
	seal_btn.text = "蜀山"
	seal_btn.focus_mode = Control.FOCUS_NONE
	seal_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	seal_btn.add_theme_font_size_override("font_size", 15)
	seal_btn.add_theme_stylebox_override("normal", _panel_style(Color("#8c2d20"), Color("#c9a25e"), 3, 1, 7, 2))
	seal_btn.add_theme_stylebox_override("hover", _panel_style(Color("#a13526"), GOLD_BRIGHT, 3, 1, 7, 2))
	seal_btn.add_theme_stylebox_override("pressed", _panel_style(Color("#722318"), GOLD_BRIGHT, 3, 1, 7, 2))
	for cname: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		seal_btn.add_theme_color_override(cname, Color("#fff7e4"))
	seal_btn.pressed.connect(_on_shushan_seal_tapped)
	eyebrow_row.add_child(seal_btn)
	eyebrow_row.add_child(_lbl("宋风水墨武侠 · 立体六角战棋", 16, SUMI_INK))

	var logo_tex := _load_art_tex(TITLE_LOGO_CALLIGRAPHY_PATH)
	if logo_tex != null:
		var logo_rect := TextureRect.new()
		logo_rect.name = "ReleaseMainTitle"
		logo_rect.texture = logo_tex
		logo_rect.custom_minimum_size = Vector2(360.0, 128.0)
		logo_rect.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu_col.add_child(logo_rect)
	else:
		var main_title := _lbl("蜀道侠客行", 48, SUMI_INK)
		main_title.name = "ReleaseMainTitle"
		menu_col.add_child(main_title)

	var sub_lbl := _lbl("一柄青锋入山门 · 四季养成 · 双城江湖", 17, SUMI_INK, true)
	sub_lbl.add_theme_color_override("font_outline_color", Color(0.96, 0.93, 0.87, 0.65))
	sub_lbl.add_theme_constant_override("outline_size", 1)
	menu_col.add_child(sub_lbl)

	var eq_title := str(ctx.get("equipped_title", ""))
	if not eq_title.is_empty():
		var tbadge := PanelContainer.new()
		tbadge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		tbadge.add_theme_stylebox_override("panel", _panel_style(Color(0.95, 0.90, 0.80, 0.92), VERMILION_INK, 4, 1, 9, 3))
		tbadge.add_child(_lbl("◆ 江湖称号「%s」" % eq_title, 14, VERMILION_INK))
		menu_col.add_child(tbadge)

	var has_cont := bool(ctx.get("has_continue", false))
	var cont_sum := str(ctx.get("continue_summary", ""))
	var leg_badge := str(ctx.get("legacy_badge", ""))
	var status_txt := ""
	if has_cont:
		status_txt = "◆ 山门灯火尚温 · %s" % (cont_sum if not cont_sum.is_empty() else "可续前程")
	elif not leg_badge.is_empty():
		status_txt = "◆ " + leg_badge
	else:
		status_txt = "◆ 推荐首程：夜雨茶寮 → 蜀山三日 → 问天剑坛 · 支持键鼠 / 触控 / 手柄"
	if not status_txt.is_empty():
		var st_pill := PanelContainer.new()
		st_pill.name = "ReleaseFirstHourRibbon"
		st_pill.add_theme_stylebox_override("panel", _panel_style(Color(0.95, 0.92, 0.85, 0.90), Color("#9a8462"), 5, 1, 10, 5))
		st_pill.add_child(_lbl(status_txt, 14, Color("#3a2d21"), true))
		menu_col.add_child(st_pill)

	var spacer_top := Control.new()
	spacer_top.custom_minimum_size.y = 4
	menu_col.add_child(spacer_top)

	var menu_stack := VBoxContainer.new()
	menu_stack.name = "ReleaseMenuStack"
	menu_stack.add_theme_constant_override("separation", 6)
	menu_col.add_child(menu_stack)

	if has_cont:
		var cont_btn := _scroll_btn("▶  继续江湖", "ReleaseContinueBtn", func() -> void: _invoke("on_continue"), true, 16, 44, false)
		cont_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		menu_stack.add_child(cont_btn)

	var new_h := 44 if has_cont else 48
	var new_btn := _scroll_btn("★  初入蜀山 · 新启江湖", "ReleaseNewJourneyBtn", _open_onboarding_modal, not has_cont, 16, new_h, false)
	new_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	menu_stack.add_child(new_btn)

	var map_btn := _scroll_btn("◆  山河舆图 · 宋境九州", "ReleaseSongMapBtn", func() -> void: _invoke("on_open_world_map"), false, 15, 42, false)
	map_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	map_btn.tooltip_text = "展开手绘×写实宋代山河大地图，缩放游览蜀山、成都、三峡与临安杭州并一键启程"
	menu_stack.add_child(map_btn)

	var load_btn := _scroll_btn("◆  读取存档", "ReleaseLoadSaveBtn", func() -> void: _invoke("on_open_save"), false, 15, 40, false)
	load_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	menu_stack.add_child(load_btn)

	_compendium_btn = _scroll_btn("◆  江湖志录 ▶", "ReleaseCompendiumBtn", _toggle_compendium, false, 15, 40, false)
	_compendium_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	menu_stack.add_child(_compendium_btn)

	var comp_drawer := PanelContainer.new()
	comp_drawer.name = "ReleaseCompendiumDrawer"
	comp_drawer.visible = _compendium_open
	comp_drawer.add_theme_stylebox_override("panel", _panel_style(Color(0.95, 0.92, 0.86, 0.95), Color("#9a8462"), 7, 1, 8, 8))
	var comp_grid := GridContainer.new()
	comp_grid.columns = 2
	comp_grid.add_theme_constant_override("h_separation", 8)
	comp_grid.add_theme_constant_override("v_separation", 8)
	comp_drawer.add_child(comp_grid)
	for sub_spec: Array in [
		["风物志 [J]", "ReleaseSubCodexBtn", "on_open_codex"],
		["人物志 [P]", "ReleaseSubCastBtn", "on_open_cast"],
		["功业碑", "ReleaseSubAchBtn", "on_open_achievements"],
		["江湖画卷", "ReleaseSubEndingsBtn", "on_open_ending_gallery"],
	]:
		var key_cb := str(sub_spec[2])
		var sb := _scroll_btn(str(sub_spec[0]), str(sub_spec[1]), func() -> void: _invoke(key_cb), false, 13, 36, true)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		comp_grid.add_child(sb)
	menu_stack.add_child(comp_drawer)
	_compendium_drawer = comp_drawer

	var set_btn := _scroll_btn("◆  系统设置", "ReleaseSettingsBtn", func() -> void: _invoke("on_open_settings"), false, 15, 40, false)
	set_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	menu_stack.add_child(set_btn)

	# 4. Top-Right Quiet Utility Pills (Fullscreen + Music + Guide)
	var top_bar := HBoxContainer.new()
	top_bar.name = "ReleaseTopUtilityRow"
	top_bar.anchor_left = 1.0
	top_bar.anchor_right = 1.0
	top_bar.anchor_top = 0.0
	top_bar.anchor_bottom = 0.0
	top_bar.offset_left = -388.0
	top_bar.offset_right = -24.0
	top_bar.offset_top = 20.0
	top_bar.offset_bottom = 56.0
	top_bar.alignment = BoxContainer.ALIGNMENT_END
	top_bar.add_theme_constant_override("separation", 8)
	top_bar.z_index = 12
	add_child(top_bar)

	top_bar.add_child(_scroll_btn("全屏畅玩", "ReleaseFullscreenBtn", _on_toggle_fullscreen, false, 13, 34, true))
	var music_txt := str(ctx.get("music_label", "清音：开"))
	top_bar.add_child(_scroll_btn(music_txt, "ReleaseMusicToggleBtn", func() -> void: _invoke("on_toggle_music"), false, 13, 34, true))
	top_bar.add_child(_scroll_btn("新手指南", "ReleaseGuideBtn", func() -> void: _invoke("on_open_guide"), false, 13, 34, true))

	# 5. Bottom Peripheral Chrome: Warm Ink Version Left + Secret-Unlocked Park/Debug Right
	var ver_lbl := _lbl("蜀道侠客行  发行版", 14, Color("#2a2219"))
	ver_lbl.add_theme_color_override("font_outline_color", Color(0.96, 0.93, 0.86, 0.78))
	ver_lbl.add_theme_constant_override("outline_size", 3)
	ver_lbl.anchor_left = 0.048
	ver_lbl.anchor_right = 0.048
	ver_lbl.anchor_top = 1.0
	ver_lbl.anchor_bottom = 1.0
	ver_lbl.offset_top = -36.0
	ver_lbl.offset_bottom = -14.0
	ver_lbl.offset_right = 460.0
	ver_lbl.z_index = 12
	add_child(ver_lbl)
	_ver_lbl = ver_lbl

	var park_btn := _scroll_btn("彩蛋·世纪公园", "EnterCenturyParkButton", func() -> void: _invoke("on_enter_century_park"), false, 12, 30, true)
	park_btn.anchor_left = 1.0
	park_btn.anchor_right = 1.0
	park_btn.anchor_top = 1.0
	park_btn.anchor_bottom = 1.0
	park_btn.offset_left = -228.0
	park_btn.offset_right = -116.0
	park_btn.offset_top = -44.0
	park_btn.offset_bottom = -14.0
	park_btn.tooltip_text = "现代世纪公园彩蛋与全员 20 角色交谈开战调试广场"
	park_btn.visible = _dev_unlocked
	park_btn.z_index = 12
	add_child(park_btn)
	_park_btn = park_btn

	var dbg_btn := _scroll_btn("调试模式", "EnterDebugHomeButton", func() -> void: _invoke("on_enter_debug"), false, 12, 30, true)
	dbg_btn.anchor_left = 1.0
	dbg_btn.anchor_right = 1.0
	dbg_btn.anchor_top = 1.0
	dbg_btn.anchor_bottom = 1.0
	dbg_btn.offset_left = -108.0
	dbg_btn.offset_right = -24.0
	dbg_btn.offset_top = -44.0
	dbg_btn.offset_bottom = -14.0
	dbg_btn.tooltip_text = "切换至完整调试工作台（含全模块直达、十景演武、单关试炼与快速切片）"
	dbg_btn.visible = _dev_unlocked
	dbg_btn.z_index = 12
	add_child(dbg_btn)
	_dbg_btn = dbg_btn

	# 6. Build Onboarding Modal (hidden until user clicks "初入蜀山 · 新启江湖")
	_build_onboarding_modal()

	# 7. Overwrite Confirmation Pass-Through if an active run would be replaced
	var confirm_ctrl := ctx.get("confirm_ctrl", null) as Control
	if confirm_ctrl != null:
		var c_wrap := PanelContainer.new()
		c_wrap.name = "ReleaseConfirmBackdrop"
		c_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c_wrap.mouse_filter = Control.MOUSE_FILTER_STOP
		c_wrap.z_index = 45
		c_wrap.add_theme_stylebox_override("panel", _panel_style(Color(0.04, 0.06, 0.05, 0.72), Color(0.0, 0.0, 0.0, 0.0), 0, 0, 0, 0))
		var center := CenterContainer.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		confirm_ctrl.custom_minimum_size = Vector2(540, 0)
		center.add_child(confirm_ctrl)
		c_wrap.add_child(center)
		add_child(c_wrap)

	if is_inside_tree():
		_play_soft_entrance()


func _play_soft_entrance() -> void:
	if is_instance_valid(_menu_column):
		_menu_column.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_menu_column, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _detect_initial_dev_unlock() -> bool:
	if bool(_ctx.get("dev_unlocked", false)):
		return true
	if OS.has_feature("web"):
		return bool(JavaScriptBridge.eval("try{/[?&](dev|debug)=1/.test(location.search)||sessionStorage.getItem('shu_dev_unlocked')==='1'}catch(e){false}", true))
	return false


func _on_shushan_seal_tapped() -> void:
	_seal_taps += 1
	if _seal_taps >= 5 and not _dev_unlocked:
		unlock_secret_entries()


func unlock_secret_entries() -> void:
	_dev_unlocked = true
	if is_instance_valid(_park_btn):
		_park_btn.visible = true
	if is_instance_valid(_dbg_btn):
		_dbg_btn.visible = true
	if is_instance_valid(_ver_lbl):
		_ver_lbl.text = "蜀道侠客行  发行版  ◆ 秘印已启：右下角已现世纪公园彩蛋"
	if OS.has_feature("web"):
		JavaScriptBridge.eval("try{sessionStorage.setItem('shu_dev_unlocked','1');}catch(e){}", true)


func _on_toggle_fullscreen() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("if(window.__shuToggleFullscreen){window.__shuToggleFullscreen();}", true)
		return
	if DisplayServer.get_name() == "headless":
		return
	var cur := DisplayServer.window_get_mode()
	if cur == DisplayServer.WINDOW_MODE_FULLSCREEN or cur == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _toggle_compendium() -> void:
	_compendium_open = not _compendium_open
	if is_instance_valid(_compendium_drawer):
		_compendium_drawer.visible = _compendium_open
	if is_instance_valid(_compendium_btn):
		_compendium_btn.text = "◆  江湖志录（收起）" if _compendium_open else "◆  江湖志录 ▶"


func _open_onboarding_modal() -> void:
	if is_instance_valid(_onboarding_modal):
		_sync_onboarding_visuals()
		_onboarding_modal.visible = true


func _close_onboarding_modal() -> void:
	if is_instance_valid(_onboarding_modal):
		_onboarding_modal.visible = false


func _build_onboarding_modal() -> void:
	var modal := PanelContainer.new()
	modal.name = "ReleaseOnboardingModal"
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	modal.visible = false
	modal.z_index = 30
	modal.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.07, 0.06, 0.78), Color(0.0, 0.0, 0.0, 0.0), 0, 0, 0, 0))
	add_child(modal)
	_onboarding_modal = modal

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.add_child(center)

	var card := PanelContainer.new()
	card.name = "OnboardingModalCard"
	card.custom_minimum_size = Vector2(780, 0)
	card.add_theme_stylebox_override("panel", WuxiaUiPolish.scroll_panel_style(Color("#f7f1e3"), Color("#b89552"), 10, 2, 22, true))
	center.add_child(card)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 14)
	card.add_child(root_v)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_v.add_child(hdr)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 2)
	hdr.add_child(title_box)
	title_box.add_child(_lbl("启程引路 · 选择你的蜀山之路", 24, Color("#24201b")))
	title_box.add_child(_lbl("初次游玩推荐十章。开局后可在「系统设置」调整难度与速度。", 15, Color("#4b5a52")))
	var cls_b := _btn("返回封面", "CloseOnboardingBtn", _close_onboarding_modal, Color("#e8dec8"), Color("#dfd0b2"), Color("#9a855c"), 1, Color("#2b261f"), 13, 36)
	hdr.add_child(cls_b)

	# Step 1: Select Adventure Path
	root_v.add_child(_lbl("第一步 · 选择篇章", 17, Color("#74281f")))
	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 12)
	root_v.add_child(mode_row)

	for m_spec: Array in [
		[
			"journey",
			"OnboardModeJourneyBtn",
			"完整江湖 · 十章主线",
			"首推",
			"从第零章「溪畔夜雨」起，随师父登蜀山。游双城，过苍玄古坛，再赴天衡绝顶、雁门北关。",
		],
		[
			"year",
			"OnboardModeYearBtn",
			"蜀山一年养成 · 四季十二月",
			"养成",
			"专注四季山门习武、琴棋书画六艺、同门情义切磋、八大支线与多重结局画卷",
		],
	]:
		var mode_id := str(m_spec[0])
		var mbtn := Button.new()
		mbtn.name = str(m_spec[1])
		mbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mbtn.custom_minimum_size = Vector2(340, 108)
		mbtn.focus_mode = Control.FOCUS_ALL
		mbtn.pressed.connect(func() -> void:
			_selected_mode = mode_id
			_sync_onboarding_visuals()
		)
		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 6)
		mbtn.add_child(vb)

		var top_r := HBoxContainer.new()
		top_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(top_r)
		var m_lbl := _lbl(str(m_spec[2]), 18, Color("#231f1a"))
		m_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_r.add_child(m_lbl)
		var pill := PanelContainer.new()
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_theme_stylebox_override("panel", _panel_style(VERMILION if mode_id == "journey" else Color("#255849"), GOLD, 4, 1, 7, 2))
		pill.add_child(_lbl(str(m_spec[3]), 13, CREAM_INK))
		top_r.add_child(pill)

		var d_lbl := _lbl(str(m_spec[4]), 14, Color("#49554d"), true)
		vb.add_child(d_lbl)
		mode_row.add_child(mbtn)
		_mode_cards[mode_id] = {"btn": mbtn, "title": m_lbl, "desc": d_lbl}

	# Step 2: Difficulty & Battle Speed Presets
	root_v.add_child(_lbl("第二步 · 启程手感预设（即时同步至系统设置）", 17, Color("#255849")))
	var preset_panel := PanelContainer.new()
	preset_panel.add_theme_stylebox_override("panel", _panel_style(Color("#eee4ce"), Color("#c3ab7b"), 8, 1, 14, 12))
	root_v.add_child(preset_panel)
	var pre_v := VBoxContainer.new()
	pre_v.add_theme_constant_override("separation", 10)
	preset_panel.add_child(pre_v)

	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 8)
	pre_v.add_child(diff_row)
	var dlbl := _lbl("江湖难度", 16, Color("#24201b"))
	dlbl.custom_minimum_size.x = 76
	diff_row.add_child(dlbl)
	for did: String in DIFF_ORDER:
		var meta := WuxiaSettingsStore.DIFFICULTIES[did] as Dictionary
		var d_key := did
		var diff_cb := func() -> void:
			WuxiaSettingsStore.set_val("difficulty", d_key)
			_invoke("on_settings_changed")
			_sync_onboarding_visuals()
		var db := _btn(str(meta.get("label", did)), "OnboardDiffBtn_" + did, diff_cb, Color("#faf4e6"), Color("#efe3c8"), Color("#b89d68"), 1, Color("#2a241d"), 13, 34)
		db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		diff_row.add_child(db)
		_diff_buttons[did] = db

	_diff_desc_lbl = _lbl("", 14, Color("#74281f"), true)
	pre_v.add_child(_diff_desc_lbl)

	var spd_row := HBoxContainer.new()
	spd_row.add_theme_constant_override("separation", 8)
	pre_v.add_child(spd_row)
	var slbl := _lbl("战斗倍速", 16, Color("#24201b"))
	slbl.custom_minimum_size.x = 76
	spd_row.add_child(slbl)
	for sp_item: Array in SPEED_OPTIONS:
		var spd_val := float(sp_item[0])
		var spd_name := "OnboardSpeedBtn_%s" % str(sp_item[0]).replace(".", "")
		var spd_cb := func() -> void:
			WuxiaSettingsStore.set_val("default_speed", spd_val)
			_invoke("on_settings_changed")
			_sync_onboarding_visuals()
		var sb := _btn(str(sp_item[1]), spd_name, spd_cb, Color("#faf4e6"), Color("#efe3c8"), Color("#b89d68"), 1, Color("#2a241d"), 13, 34)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spd_row.add_child(sb)
		_speed_buttons.append({"val": spd_val, "btn": sb})

	# Step 3: Compact Song-paper Quick Controls Strip (操作速览)
	var quick_card := PanelContainer.new()
	quick_card.name = "OnboardingQuickControlsStrip"
	quick_card.add_theme_stylebox_override("panel", _panel_style(Color("#f8f1e0"), Color("#b89d68"), 1, 8, 12, 7))
	root_v.add_child(quick_card)
	var q_row := HBoxContainer.new()
	q_row.add_theme_constant_override("separation", 10)
	quick_card.add_child(q_row)
	var q_tag := PanelContainer.new()
	q_tag.add_theme_stylebox_override("panel", _panel_style(VERMILION, GOLD_BRIGHT, 1, 5, 8, 2))
	q_tag.add_child(_lbl("操作速览", 14, CREAM_INK))
	q_row.add_child(q_tag)
	var q_desc := _lbl("移动: WASD/点格  ·  招式: 1-6/F绝招  ·  视角: QE  ·  手柄: 十字键/A确认/B撤回/X换招", 14, Color("#3e3124"), true)
	q_desc.name = "OnboardingQuickControlsLabel"
	q_desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q_row.add_child(q_desc)

	# Footer CTA Row
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	root_v.add_child(foot)
	var guide_cb := func() -> void:
		_close_onboarding_modal()
		_invoke("on_open_guide")
	var g_btn := _btn("先看新手指南", "OnboardGuideBtn", guide_cb, Color("#e8dec8"), Color("#dfd0b2"), Color("#8e7952"), 1, Color("#2b261f"), 14, 44)
	foot.add_child(g_btn)

	var pro_cb := func() -> void:
		_close_onboarding_modal()
		_invoke("on_start_journey")
	var pro_btn := _btn("七章速通 · 从拜师到围炉", "OnboardStartPrologueBtn", pro_cb, Color("#255849"), Color("#2f6e5b"), GOLD, 1, CREAM_INK, 14, 44)
	pro_btn.tooltip_text = "跳过序章，从第一章蜀山拜师起步。苍玄古坛之后围炉收卷。"
	foot.add_child(pro_btn)

	var f_sp := Control.new()
	f_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(f_sp)

	var start_cb := func() -> void:
		_close_onboarding_modal()
		if _selected_mode == "year":
			_invoke("on_start_year")
		else:
			_invoke("on_start_prologue")
	_confirm_start = _btn("", "OnboardConfirmStartBtn", start_cb, VERMILION, VERMILION_HOVER, GOLD_BRIGHT, 2, CREAM_INK, 16, 48)
	_confirm_start.custom_minimum_size.x = 260
	foot.add_child(_confirm_start)

	_sync_onboarding_visuals()


func _sync_onboarding_visuals() -> void:
	if is_instance_valid(_confirm_start):
		_confirm_start.text = "开启蜀山一年养成 ▶" if _selected_mode == "year" else "开启十章 · 从溪畔夜雨起 ▶"
	for mid: String in _mode_cards.keys():
		var info := _mode_cards[mid] as Dictionary
		var b := info["btn"] as Button
		var t := info["title"] as Label
		var d := info["desc"] as Label
		var sel := (mid == _selected_mode)
		if sel:
			b.add_theme_stylebox_override("normal", _panel_style(Color("#25483d"), GOLD_BRIGHT, 8, 2, 12, 10))
			b.add_theme_stylebox_override("hover", _panel_style(Color("#2d584b"), GOLD_BRIGHT, 8, 2, 12, 10))
			t.add_theme_color_override("font_color", CREAM_INK)
			d.add_theme_color_override("font_color", MIST_SUB)
		else:
			b.add_theme_stylebox_override("normal", _panel_style(Color("#efe5d0"), Color("#b89c68"), 8, 1, 12, 10))
			b.add_theme_stylebox_override("hover", _panel_style(Color("#f5edd9"), GOLD, 8, 1, 12, 10))
			t.add_theme_color_override("font_color", Color("#231f1a"))
			d.add_theme_color_override("font_color", Color("#565248"))

	var st := WuxiaSettingsStore.load_settings()
	var cur_diff := str(st.get("difficulty", "normal"))
	for did: String in _diff_buttons.keys():
		var db := _diff_buttons[did] as Button
		var active := (did == cur_diff)
		db.add_theme_stylebox_override("normal", _panel_style(Color("#255849") if active else Color("#faf4e6"), GOLD_BRIGHT if active else Color("#b89d68"), 6, 2 if active else 1, 10, 6))
		for c_prop: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			db.add_theme_color_override(c_prop, CREAM_INK if active else Color("#2a241d"))
	if is_instance_valid(_diff_desc_lbl):
		var dm := WuxiaSettingsStore.DIFFICULTIES.get(cur_diff, {}) as Dictionary
		_diff_desc_lbl.text = "当前难度效果：%s" % str(dm.get("desc", ""))

	var cur_spd := float(st.get("default_speed", 0.5))
	for item: Dictionary in _speed_buttons:
		var sb := item["btn"] as Button
		var val := float(item["val"])
		var active_s := absf(cur_spd - val) < 0.1
		sb.add_theme_stylebox_override("normal", _panel_style(Color("#255849") if active_s else Color("#faf4e6"), GOLD_BRIGHT if active_s else Color("#b89d68"), 6, 2 if active_s else 1, 10, 6))
		for c_prop2: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			sb.add_theme_color_override(c_prop2, CREAM_INK if active_s else Color("#2a241d"))
