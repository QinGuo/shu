extends PanelContainer
class_name Chapter1BuildOverlay

## 2D 宋韵宣纸水墨「剑心 · 行囊」交互画卷面板：
## - 左侧：动态气韵流转的 2D 水墨周天经脉图（6 大穴位点击贯通 / 洗点重置）
## - 右侧：随身名剑（4 把）、信物（3 件）、行囊药散（3 种战场即时灵药）、战前剑匣配招（7 选 4）
## - 底部：实时计算的 3D 战场综合加成总览条

signal build_changed(message: String)
signal bond_drama_requested(comp_id: String, scene_id: String)
signal closed

const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const VisualWidgets := preload("res://scripts/chapter1/wuxia_visual_widgets.gd")
const CityPackStreamer := preload("res://scripts/chapter1/city_pack_streamer.gd")

const UI_TEX_PREFIX := "res://assets/art/xiake_ui/"
static var _meridian_bg_tex: Texture2D = null


static func _get_meridian_bg() -> Texture2D:
	if _meridian_bg_tex != null:
		return _meridian_bg_tex
	var p := "res://assets/art/" + "xiake_ui/" + "meridian_swordsman_bg.webp"
	if ResourceLoader.exists(p):
		_meridian_bg_tex = load(p) as Texture2D
	return _meridian_bg_tex
const TEX_NODE_LOCKED := preload("res://assets/art/xiake_ui/meridian_node_locked.png")
const TEX_NODE_AVAIL := preload("res://assets/art/xiake_ui/meridian_node_available.png")
const TEX_NODE_LIT := preload("res://assets/art/xiake_ui/meridian_node_lit.png")
const TEX_NODE_SEL := preload("res://assets/art/xiake_ui/meridian_node_selected.png")
const TEX_CARD_NORMAL := preload("res://assets/art/xiake_ui/meridian_card_normal.png")
const TEX_CARD_ACTIVE := preload("res://assets/art/xiake_ui/meridian_card_active.png")
const TEX_SEAL_ACTIVE := preload("res://assets/art/xiake_ui/meridian_seal_active.png")
const TEX_SEAL_LOCKED := preload("res://assets/art/xiake_ui/meridian_seal_locked.png")
const TEX_SLOT_NORMAL := preload("res://assets/art/xiake_ui/build_slot_normal.png")
const TEX_SLOT_EQUIPPED := preload("res://assets/art/xiake_ui/build_slot_equipped.png")
const TEX_SLOT_LOCKED := preload("res://assets/art/xiake_ui/build_slot_locked.png")
const TEX_SET_CREST := preload("res://assets/art/xiake_ui/build_set_crest.webp")
const TEX_ICON_SWORD_PINE := preload("res://assets/art/xiake_ui/build_icon_sword_pine.webp")
const TEX_ICON_SWORD_HANXI := preload("res://assets/art/xiake_ui/build_icon_sword_hanxi.webp")
const TEX_ICON_SWORD_BAILIAN := preload("res://assets/art/xiake_ui/build_icon_sword_bailian.webp")
const TEX_ICON_SWORD_FERRY := preload("res://assets/art/xiake_ui/build_icon_sword_ferry.webp")
const TEX_ICON_ARMOR_TINGYU := preload("res://assets/art/xiake_ui/build_icon_armor_tingyu.webp")
const TEX_ICON_CHARM_BAMBOO := preload("res://assets/art/xiake_ui/build_icon_charm_bamboo.webp")

const INK := Color("#1e2521")
const MUTED := Color("#546058")
const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const PAPER_CARD := Color(0.98, 0.96, 0.92, 0.80)
const PAPER_LOCKED := Color(0.93, 0.92, 0.89, 0.58)
const BORDER := Color(0.62, 0.68, 0.63, 0.64)
const GOLD := Color("#c49746")
const JADE := Color("#1d5a48")
const JADE_LIGHT := Color("#2a755f")
const CRIMSON := Color("#943023")

var _session: RefCounted
var _free_practice: bool = false
var _selected_meridian_id: String = "qihai"
var _active_tab: String = "equip"
var _feedback_text: String = "点击左侧穴位贯通周天，或在右侧切换名剑、护甲、信物与精炼套装。"

var _insight_lbl: Label
var _chart: _MeridianInkChart
var _meridian_detail_lbl: Label
var _meridian_action_btn: Button
var _tab_buttons: Dictionary = {}
var _right_content: VBoxContainer
var _equip_pane: VBoxContainer
var _martial_pane: VBoxContainer
var _persona_pane: VBoxContainer
var _summary_lbl: Label
var _feedback_lbl: Label
var _outer_card: PanelContainer
var _left_panel: PanelContainer


func _init() -> void:
	name = "Chapter1BuildOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1365
	var backdrop := StyleBoxFlat.new()
	backdrop.bg_color = Color(0.16, 0.19, 0.17, 0.36)
	add_theme_stylebox_override("panel", backdrop)


func open_with_context(session_ref: RefCounted, free_practice: bool, theme_res: Theme = null) -> void:
	_session = session_ref
	_free_practice = free_practice or (_session == null)
	if theme_res != null:
		theme = theme_res
	_rebuild_layout()


func _state_dict() -> Dictionary:
	if _free_practice or _session == null or not _session.has_method("snapshot"):
		return {}
	return _session.call("snapshot") as Dictionary


func _mutable_flags() -> Dictionary:
	if _free_practice or _session == null:
		return Chapter1BuildSystem.get_sandbox_flags()
	var st_val: Variant = _session.get("state")
	if st_val is Dictionary:
		var st: Dictionary = st_val
		if st.get("flags") is Dictionary:
			return st["flags"] as Dictionary
	return Chapter1BuildSystem.get_sandbox_flags()


func _bump_session_revision_safely() -> void:
	# Note: Do NOT mutate sequence/receipts; flags inside `state.flags` are saved directly by SaveStore.
	pass


func _rebuild_layout() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var outer_card := PanelContainer.new()
	outer_card.name = "BuildScrollCard"
	outer_card.custom_minimum_size = Vector2(1140.0, 690.0)
	var card_style := _book_card_style(false, false, 20, 48.0)
	outer_card.add_theme_stylebox_override("panel", card_style)
	center.add_child(outer_card)
	_outer_card = outer_card

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 10)
	outer_card.add_child(root_vbox)

	# Top Title Row
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 14)
	root_vbox.add_child(header_row)

	var title_lbl := Label.new()
	title_lbl.text = "剑心 · 行囊（山居养成与实战配装）" if not _free_practice else "剑心 · 行囊（试炼全开 · 自由配装）"
	title_lbl.add_theme_font_size_override("font_size", 26)
	title_lbl.add_theme_color_override("font_color", INK)
	header_row.add_child(title_lbl)

	var mode_tag := Label.new()
	mode_tag.text = "山上习剑、药铺验货与同门见闻可化作实战修为" if not _free_practice else "试炼模式下全名剑、信物、药散与七式剑招已全数开放"
	mode_tag.add_theme_font_size_override("font_size", 16)
	mode_tag.add_theme_color_override("font_color", MUTED)
	mode_tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header_row.add_child(mode_tag)

	var h_spacer := Control.new()
	h_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(h_spacer)

	_insight_lbl = Label.new()
	_insight_lbl.name = "InsightPointsBadge"
	_insight_lbl.add_theme_font_size_override("font_size", 18)
	_insight_lbl.add_theme_color_override("font_color", JADE)
	header_row.add_child(_insight_lbl)

	var reset_btn := Button.new()
	reset_btn.name = "ResetMeridiansButton"
	reset_btn.text = "周天洗点"
	reset_btn.custom_minimum_size = Vector2(92.0, 34.0)
	_style_btn(reset_btn, false)
	reset_btn.pressed.connect(_on_reset_meridians)
	header_row.add_child(reset_btn)

	var close_top := Button.new()
	close_top.name = "CloseBuildOverlayButton"
	close_top.text = "收起画卷 [Esc]"
	close_top.custom_minimum_size = Vector2(124.0, 34.0)
	_style_btn(close_top, true)
	close_top.pressed.connect(func() -> void: closed.emit())
	header_row.add_child(close_top)

	# Main 2-Column Split
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 16)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(split)

	# Left Pane: Hand-Drawn Song Swordsman Meridian Chart + Selected Acupoint Inspector
	var left_panel := PanelContainer.new()
	left_panel.custom_minimum_size = Vector2(390.0, 540.0)
	left_panel.add_theme_stylebox_override("panel", _book_card_style(false, false, 12, 34.0))
	split.add_child(left_panel)
	_left_panel = left_panel

	var left_vbox := VBoxContainer.new()
	left_vbox.add_theme_constant_override("separation", 8)
	left_panel.add_child(left_vbox)

	var chart_title := Label.new()
	chart_title.text = "◆ 周天剑心经脉图（点击穴位点亮）"
	chart_title.add_theme_font_size_override("font_size", 18)
	chart_title.add_theme_color_override("font_color", Color("#18503f"))
	left_vbox.add_child(chart_title)

	_chart = _MeridianInkChart.new()
	_chart.name = "MeridianInkChart"
	_chart.custom_minimum_size = Vector2(360.0, 355.0)
	_chart.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_chart.node_clicked.connect(_on_chart_node_clicked)
	_chart.node_selected.connect(_on_chart_node_selected)
	left_vbox.add_child(_chart)

	var detail_box := PanelContainer.new()
	var d_style := StyleBoxFlat.new()
	d_style.bg_color = Color(0.98, 0.97, 0.94, 0.86)
	d_style.border_color = Color(0.58, 0.68, 0.63, 0.65)
	d_style.set_border_width_all(1)
	d_style.set_corner_radius_all(8)
	d_style.set_content_margin_all(9)
	detail_box.add_theme_stylebox_override("panel", d_style)
	left_vbox.add_child(detail_box)

	var detail_vbox := VBoxContainer.new()
	detail_vbox.add_theme_constant_override("separation", 6)
	detail_box.add_child(detail_vbox)

	_meridian_detail_lbl = Label.new()
	_meridian_detail_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_meridian_detail_lbl.add_theme_font_size_override("font_size", 15)
	_meridian_detail_lbl.add_theme_color_override("font_color", INK)
	detail_vbox.add_child(_meridian_detail_lbl)

	_meridian_action_btn = Button.new()
	_meridian_action_btn.name = "ToggleSelectedMeridianButton"
	_meridian_action_btn.custom_minimum_size.y = 32.0
	_meridian_action_btn.pressed.connect(func() -> void: _on_chart_node_clicked(_selected_meridian_id))
	detail_vbox.add_child(_meridian_action_btn)

	# Right Pane: Tab Bar + Scrollable Swords, Armors, Charms, Tempering, Sets, Martial & Persona
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 8)
	split.add_child(right_col)

	_tab_buttons.clear()
	var tab_bar := HBoxContainer.new()
	tab_bar.name = "BuildTabBar"
	tab_bar.add_theme_constant_override("separation", 6)
	right_col.add_child(tab_bar)
	for tp: Array in [
		["equip", "随身装备"],
		["martial", "剑路武学"],
		["persona", "命格同门"],
		["all", "全卷一览"],
	]:
		var tid := str(tp[0])
		var tb := Button.new()
		tb.name = "BuildTab_" + tid
		tb.text = str(tp[1])
		tb.custom_minimum_size = Vector2(98.0, 30.0)
		tb.add_theme_font_size_override("font_size", 15)
		tb.pressed.connect(func() -> void: _on_select_tab(tid))
		tab_bar.add_child(tb)
		_tab_buttons[tid] = tb

	var right_scroll := ScrollContainer.new()
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_col.add_child(right_scroll)

	_right_content = VBoxContainer.new()
	_right_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_content.add_theme_constant_override("separation", 10)
	right_scroll.add_child(_right_content)

	# Bottom Live Combat Summary Bar
	var bottom_panel := PanelContainer.new()
	bottom_panel.add_theme_stylebox_override("panel", WuxiaUiPolish.scroll_panel_style(Color(0.92, 0.96, 0.93, 0.82), Color(0.54, 0.68, 0.61, 0.65), 8, 1, 9, false))
	root_vbox.add_child(bottom_panel)

	var bottom_vbox := VBoxContainer.new()
	bottom_vbox.add_theme_constant_override("separation", 3)
	bottom_panel.add_child(bottom_vbox)

	_summary_lbl = Label.new()
	_summary_lbl.name = "LiveCombatBuildSummaryLabel"
	_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_lbl.add_theme_font_size_override("font_size", 16)
	_summary_lbl.add_theme_color_override("font_color", JADE)
	bottom_vbox.add_child(_summary_lbl)

	_feedback_lbl = Label.new()
	_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback_lbl.add_theme_font_size_override("font_size", 15)
	_feedback_lbl.add_theme_color_override("font_color", MUTED)
	bottom_vbox.add_child(_feedback_lbl)

	if not resized.is_connected(_apply_responsive_card):
		resized.connect(_apply_responsive_card)
	_apply_responsive_card()
	_refresh_data()


func _apply_responsive_card() -> void:
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2.ZERO
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = size if (size.x > 0.0 and size.y > 0.0) else Vector2.ZERO
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var is_mobile := vp.x < 760.0
	if is_instance_valid(_outer_card):
		_outer_card.custom_minimum_size = Vector2(minf(1140.0, maxf(320.0, vp.x - 16.0)), minf(690.0, maxf(300.0, vp.y - 16.0)))
		var vpad := 14.0 if vp.y < 780.0 else 44.0
		_outer_card.add_theme_stylebox_override("panel", _book_card_style(false, false, 20, vpad))
	if is_instance_valid(_left_panel):
		_left_panel.visible = not is_mobile
		var lw := 305.0 if vp.x < 1180.0 else 390.0
		var lh := minf(540.0, maxf(220.0, vp.y - 250.0))
		_left_panel.custom_minimum_size = Vector2(lw, lh)
		var lpad := 12.0 if vp.y < 780.0 else 30.0
		_left_panel.add_theme_stylebox_override("panel", _book_card_style(false, false, 12, lpad))
	if is_instance_valid(_chart):
		var ch_h := minf(220.0 if vp.y < 780.0 else 340.0, maxf(130.0, vp.y - 380.0))
		_chart.custom_minimum_size = Vector2(280.0 if vp.x < 1180.0 else 360.0, ch_h)
	var col_2 := 1 if vp.x < 720.0 else 2
	var col_3 := 1 if vp.x < 720.0 else 3
	if is_instance_valid(_right_content):
		for gn: String in ["SwordEquipGrid", "ArmorEquipGrid", "CharmEquipGrid"]:
			var g := _right_content.find_child(gn, true, false) as GridContainer
			if g != null:
				g.columns = col_2
		var eg := _right_content.find_child("ElixirEquipGrid", true, false) as GridContainer
		if eg != null:
			eg.columns = col_3


func _refresh_data() -> void:
	var st := _state_dict()
	var fl := _mutable_flags()
	var profile := Chapter1BuildSystem.compute_combat_profile(st, _free_practice)

	var avail := int(profile["insight_available"])
	var total := int(profile["insight_total"])
	_insight_lbl.text = "可用剑心感悟：%d / 总计 %d 点" % [avail, total]

	_chart.sync_state(fl, st, _free_practice, _selected_meridian_id)
	_refresh_meridian_inspector(fl, st)
	_rebuild_right_sections(fl, st, profile)

	_refresh_tab_bar()
	var s_temp := int(profile.get("sword_temper", 0))
	var a_temp := int(profile.get("armor_temper", 0))
	var sw_disp := str(profile["sword_name"]) + ((" +%d" % s_temp) if s_temp > 0 else "")
	var ar_disp := str(profile.get("armor_name", "听雨青衫")) + ((" +%d" % a_temp) if a_temp > 0 else "")
	_summary_lbl.text = "执剑「%s」 · 护甲「%s」 · 套装「%s」" % [
		sw_disp,
		ar_disp,
		str(profile.get("set_summary_text", "未成套")),
	]
	if is_instance_valid(_summary_lbl) and _summary_lbl.get_parent() != null:
		var bvbox := _summary_lbl.get_parent()
		var old_g := bvbox.find_child("BuildVisualStatGauges", true, false)
		if old_g != null:
			bvbox.remove_child(old_g)
			old_g.queue_free()
		var gauges := VisualWidgets.build_combat_gauges(profile)
		bvbox.add_child(gauges)
		bvbox.move_child(gauges, _summary_lbl.get_index() + 1)
	_feedback_lbl.text = _feedback_text


func _refresh_meridian_inspector(flags: Dictionary, state: Dictionary) -> void:
	for m: Dictionary in Chapter1BuildSystem.MERIDIANS:
		if str(m["id"]) != _selected_meridian_id:
			continue
		var lit := bool(flags.get(str(m["flag"]), false))
		var cost := int(m["cost"])
		var prereq := Chapter1BuildSystem.is_meridian_prereq_met(_selected_meridian_id, state, flags, _free_practice)
		_meridian_detail_lbl.text = "【%s】（消耗 %d 点感悟）\n条件：%s\n效果：%s" % [
			str(m["name"]), cost, str(m["req_desc"]), str(m["effect_desc"])
		]
		if lit:
			_meridian_action_btn.text = "已贯通 · 点击收回该穴真气"
			_meridian_action_btn.disabled = false
			_seal_btn_style(_meridian_action_btn, true, false)
		else:
			var avail := Chapter1BuildSystem.compute_insight_total(state, _free_practice) - Chapter1BuildSystem.compute_insight_spent(flags)
			var can_light := prereq and avail >= cost
			_meridian_action_btn.text = ("贯通「%s」（-%d 感悟）" % [str(m["short"]), cost]) if can_light else ("暂不可贯通（%s）" % ("条件未满" if not prereq else "感悟不足"))
			_meridian_action_btn.disabled = not can_light
			_seal_btn_style(_meridian_action_btn, can_light, not can_light)
		break


func _rebuild_right_sections(flags: Dictionary, state: Dictionary, profile: Dictionary) -> void:
	for ch: Node in _right_content.get_children():
		_right_content.remove_child(ch)
		ch.queue_free()

	_equip_pane = VBoxContainer.new()
	_equip_pane.name = "BuildPane_equip"
	_equip_pane.add_theme_constant_override("separation", 10)
	_right_content.add_child(_equip_pane)

	_martial_pane = VBoxContainer.new()
	_martial_pane.name = "BuildPane_martial"
	_martial_pane.add_theme_constant_override("separation", 10)
	_right_content.add_child(_martial_pane)

	_persona_pane = VBoxContainer.new()
	_persona_pane.name = "BuildPane_persona"
	_persona_pane.add_theme_constant_override("separation", 10)
	_right_content.add_child(_persona_pane)

	_build_equip_pane(flags, state, profile)
	_build_martial_pane(flags, state, profile)
	_build_persona_pane(flags, state, profile)
	_apply_tab_visibility()
	_apply_responsive_card()


func _refresh_tab_bar() -> void:
	for tid_v: Variant in _tab_buttons.keys():
		var tid := str(tid_v)
		var tb := _tab_buttons[tid] as Button
		if is_instance_valid(tb):
			_style_btn(tb, tid == _active_tab)


func _apply_tab_visibility() -> void:
	if is_instance_valid(_equip_pane):
		_equip_pane.visible = (_active_tab == "equip" or _active_tab == "all")
	if is_instance_valid(_martial_pane):
		_martial_pane.visible = (_active_tab == "martial" or _active_tab == "all")
	if is_instance_valid(_persona_pane):
		_persona_pane.visible = (_active_tab == "persona" or _active_tab == "all")


func _on_select_tab(tab_id: String) -> void:
	_active_tab = tab_id
	_refresh_tab_bar()
	_apply_tab_visibility()
	WuxiaUiSfx.play(self, "seal_stamp", -9.0)


func _build_equip_pane(flags: Dictionary, state: Dictionary, profile: Dictionary) -> void:
	var silver_now := Chapter1BuildSystem.get_stat(state, "silver", _free_practice)
	var cur_sword := str(profile["sword_id"])
	var cur_armor := str(profile.get("armor_id", Chapter1BuildSystem.active_armor_id(flags)))
	var cur_charm := str(profile["charm_id"])

	var preset_bar := PanelContainer.new()
	preset_bar.name = "BuildPresetBar"
	var pb_style := StyleBoxFlat.new()
	pb_style.bg_color = Color("#ede3cf")
	pb_style.border_color = GOLD
	pb_style.set_border_width_all(1)
	pb_style.set_corner_radius_all(6)
	pb_style.set_content_margin_all(9)
	preset_bar.add_theme_stylebox_override("panel", pb_style)
	_equip_pane.add_child(preset_bar)

	var pb_vb := VBoxContainer.new()
	pb_vb.add_theme_constant_override("separation", 5)
	preset_bar.add_child(pb_vb)
	var pb_hdr := Label.new()
	pb_hdr.text = "◆ 一键流派配装（依已解锁神兵、护甲、信物、剑路、心法与四式自动优选整套）"
	pb_hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pb_hdr.add_theme_font_size_override("font_size", 14)
	pb_hdr.add_theme_color_override("font_color", INK)
	pb_vb.add_child(pb_hdr)

	var pb_flow := HFlowContainer.new()
	pb_flow.add_theme_constant_override("h_separation", 8)
	pb_flow.add_theme_constant_override("v_separation", 5)
	pb_vb.add_child(pb_flow)
	for preset: Dictionary in Chapter1BuildSystem.BUILD_PRESETS:
		var pid := str(preset.get("id", ""))
		var pbtn := Button.new()
		pbtn.name = "PresetBtn_" + pid
		pbtn.text = "一键 · %s" % str(preset.get("name", ""))
		pbtn.tooltip_text = str(preset.get("desc", ""))
		pbtn.custom_minimum_size.y = 28.0
		pbtn.add_theme_font_size_override("font_size", 14)
		_style_btn(pbtn, false)
		pbtn.pressed.connect(func() -> void: _on_apply_build_preset(pid))
		pb_flow.add_child(pbtn)

	_add_section_header(_equip_pane, "◆ 当前随身三宝与槽位精炼（换装保留精炼阶数 · 当前钱文 %d 文）" % silver_now)
	var vp_strip := get_viewport_rect().size if is_inside_tree() else size
	if vp_strip.x <= 0.0:
		vp_strip = Vector2(1440, 900)
	var strip: BoxContainer = VBoxContainer.new() if vp_strip.x < 720.0 else HBoxContainer.new()
	strip.name = "EquippedLoadoutStrip"
	strip.add_theme_constant_override("separation", 8)
	_equip_pane.add_child(strip)

	for slot_spec: Array in [
		["sword", "随身兵刃", cur_sword],
		["armor", "护甲道袍", cur_armor],
		["charm", "随身信物", cur_charm],
	]:
		var skind := str(slot_spec[0])
		var stitle := str(slot_spec[1])
		var sitem_id := str(slot_spec[2])
		var imeta := Chapter1BuildSystem.find_equipment_meta(skind, sitem_id)
		var rar := Chapter1BuildSystem.rarity_meta(str(imeta.get("rarity", "common")))
		var set_m := Chapter1BuildSystem.set_meta_by_id(str(imeta.get("set_id", "")))
		var t_lv := Chapter1BuildSystem.get_temper_level(flags, skind)
		var t_meta := Chapter1BuildSystem.temper_slot_meta(skind, t_lv, state, flags, _free_practice)

		var scard := PanelContainer.new()
		scard.name = "EquippedSlot_" + skind
		scard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scard.add_theme_stylebox_override("panel", _book_card_style(true, false, 10, 32.0))
		strip.add_child(scard)

		var sc_row := HBoxContainer.new()
		sc_row.add_theme_constant_override("separation", 10)
		scard.add_child(sc_row)
		sc_row.add_child(_make_framed_icon(skind, sitem_id, true, true, 54.0))

		var svb := VBoxContainer.new()
		svb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		svb.add_theme_constant_override("separation", 4)
		sc_row.add_child(svb)

		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 6)
		svb.add_child(top_r)
		var k_lbl := Label.new()
		k_lbl.text = "%s · [%s]" % [stitle, str(rar.get("label", "凡品"))]
		k_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k_lbl.add_theme_font_size_override("font_size", 14)
		k_lbl.add_theme_color_override("font_color", Color(str(rar.get("color_hex", "#695f53"))))
		top_r.add_child(k_lbl)

		var lv_lbl := Label.new()
		lv_lbl.text = "+%d 阶" % t_lv if t_lv > 0 else "未精炼"
		lv_lbl.add_theme_font_size_override("font_size", 14)
		lv_lbl.add_theme_color_override("font_color", CRIMSON if t_lv >= 3 else (JADE if t_lv > 0 else MUTED))
		top_r.add_child(lv_lbl)

		var name_l := Label.new()
		name_l.text = str(imeta.get("name", "")) + ((" +%d" % t_lv) if t_lv > 0 else "")
		name_l.add_theme_font_size_override("font_size", 18)
		name_l.add_theme_color_override("font_color", INK)
		svb.add_child(name_l)

		var sub_l := Label.new()
		var set_txt := str(set_m.get("name", ""))
		sub_l.text = "%s%s" % [
			("套装：" + set_txt + " · ") if not set_txt.is_empty() else "",
			str(t_meta.get("effect_summary", "未精炼")) if t_lv > 0 else " · ".join(imeta.get("stat_tags", []) as Array)
		]
		sub_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub_l.add_theme_font_size_override("font_size", 13)
		sub_l.add_theme_color_override("font_color", MUTED)
		svb.add_child(sub_l)

		var tbtn := Button.new()
		tbtn.name = "TemperSlotBtn_" + skind
		var max_lv := int(t_meta["max_level"])
		var can_t := bool(t_meta["can_temper"])
		var req_ok := bool(t_meta["req_met"])
		var ncost := int(t_meta["next_cost"])
		if t_lv >= max_lv:
			tbtn.text = "★ 已满阶 +%d" % max_lv
			tbtn.disabled = true
		elif not req_ok:
			tbtn.text = str(t_meta["req_desc"])
			tbtn.disabled = true
		elif _free_practice:
			tbtn.text = "%s +%d（试炼免费）" % [str(t_meta["action_verb"]), t_lv + 1]
			tbtn.disabled = false
		else:
			tbtn.text = "%s +%d（%d文）" % [str(t_meta["action_verb"]), t_lv + 1, ncost]
			tbtn.disabled = not can_t
		tbtn.tooltip_text = str(t_meta["next_effect_desc"])
		tbtn.custom_minimum_size.y = 26.0
		tbtn.add_theme_font_size_override("font_size", 14)
		_style_btn(tbtn, can_t and t_lv < max_lv)
		var sk_cap := skind
		tbtn.pressed.connect(func() -> void: _on_temper_slot(sk_cap))
		svb.add_child(tbtn)

	# Equipment Set Resonance Banner
	var set_banner := PanelContainer.new()
	set_banner.name = "EquipmentSetBanner"
	set_banner.add_theme_stylebox_override("panel", _book_card_style(true, false, 9, 28.0))
	_equip_pane.add_child(set_banner)

	var set_row := HBoxContainer.new()
	set_row.add_theme_constant_override("separation", 8)
	set_banner.add_child(set_row)
	var crest_rect := TextureRect.new()
	crest_rect.texture = TEX_SET_CREST
	crest_rect.custom_minimum_size = Vector2(26, 26)
	crest_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	set_row.add_child(crest_rect)

	var set_vb := VBoxContainer.new()
	set_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	set_vb.add_theme_constant_override("separation", 3)
	set_row.add_child(set_vb)
	var active_sets: Array = profile.get("active_sets", []) as Array
	var active_lines: Array[String] = []
	var hint_lines: Array[String] = []
	for aset_v: Variant in active_sets:
		if not (aset_v is Dictionary):
			continue
		var aset := aset_v as Dictionary
		var sname := str(aset.get("name", ""))
		var cnt := int(aset.get("count", 0))
		var mx := int(aset.get("max_pieces", 3))
		var tier := int(aset.get("active_tier", 0))
		if tier >= 2:
			active_lines.append("★ 套装共鸣「%s (%d/%d)」：%s" % [sname, cnt, mx, str(aset.get("bonuses_text", ""))])
			if cnt < mx:
				hint_lines.append("%s：%s" % [sname, str(aset.get("next_hint", ""))])
		else:
			hint_lines.append("%s (%d/%d)：%s" % [sname, cnt, mx, str(aset.get("next_hint", ""))])
	var set_hdr_lbl := Label.new()
	set_hdr_lbl.text = "\n".join(active_lines) if not active_lines.is_empty() else "◆ 套装共鸣：当前尚未成套（穿戴同流派 2 / 3 件即可开启套装加成）"
	set_hdr_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	set_hdr_lbl.add_theme_font_size_override("font_size", 15)
	set_hdr_lbl.add_theme_color_override("font_color", JADE if not active_lines.is_empty() else INK)
	set_vb.add_child(set_hdr_lbl)
	if not hint_lines.is_empty():
		var hint_lbl := Label.new()
		hint_lbl.text = "配齐提示：" + " ｜ ".join(hint_lines)
		hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint_lbl.add_theme_font_size_override("font_size", 13)
		hint_lbl.add_theme_color_override("font_color", MUTED)
		set_vb.add_child(hint_lbl)

	# Section 1: Swords (7 items, 2 columns)
	_add_section_header(_equip_pane, "一、随身名剑（%d 柄 · 执持一把入阵）" % Chapter1BuildSystem.SWORDS.size())
	var sword_grid := GridContainer.new()
	sword_grid.name = "SwordEquipGrid"
	sword_grid.columns = 2
	sword_grid.add_theme_constant_override("h_separation", 8)
	sword_grid.add_theme_constant_override("v_separation", 8)
	_equip_pane.add_child(sword_grid)

	for sw: Dictionary in Chapter1BuildSystem.SWORDS:
		var sid := str(sw["id"])
		var unlocked := Chapter1BuildSystem.is_sword_unlocked(sid, state, _free_practice)
		var active := (sid == cur_sword)
		sword_grid.add_child(_make_equip_card("sword", sw, active, unlocked, "EquipSword_" + sid, flags, state, func() -> void: _on_equip_sword(sid)))

	var insc_bar := PanelContainer.new()
	insc_bar.name = "SwordInscriptionBar"
	var ib_style := StyleBoxFlat.new()
	ib_style.bg_color = Color("#efe6d3")
	ib_style.border_color = GOLD
	ib_style.set_border_width_all(1)
	ib_style.set_corner_radius_all(6)
	ib_style.set_content_margin_all(8)
	insc_bar.add_theme_stylebox_override("panel", ib_style)
	_equip_pane.add_child(insc_bar)
	var ib_vb := VBoxContainer.new()
	ib_vb.add_theme_constant_override("separation", 5)
	insc_bar.add_child(ib_vb)
	var active_insc := Chapter1BuildSystem.active_inscription_id(flags)
	var active_insc_meta := Chapter1BuildSystem.inscription_meta(active_insc)
	var ib_lbl := Label.new()
	ib_lbl.text = "◆ 名剑炼锋剑印（成都/杭州铺面炼锋后可随时切换）" + (" ｜ 当前：%s（%s）" % [str(active_insc_meta.get("name", "")), str(active_insc_meta.get("effect_desc", ""))] if not active_insc_meta.is_empty() else " ｜ 当前：未佩剑印")
	ib_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ib_lbl.add_theme_font_size_override("font_size", 14)
	ib_lbl.add_theme_color_override("font_color", CRIMSON if not active_insc_meta.is_empty() else INK)
	ib_vb.add_child(ib_lbl)
	var ib_flow := HFlowContainer.new()
	ib_flow.add_theme_constant_override("h_separation", 6)
	ib_flow.add_theme_constant_override("v_separation", 4)
	ib_vb.add_child(ib_flow)
	for insc: Dictionary in Chapter1BuildSystem.WEAPON_INSCRIPTIONS:
		var iid := str(insc.get("id", ""))
		var i_unlocked := Chapter1BuildSystem.is_inscription_unlocked(iid, flags, _free_practice)
		var i_active := (active_insc == iid and i_unlocked)
		var ib := Button.new()
		ib.name = "EquipInsc_" + iid
		ib.text = ("★ " + str(insc.get("name", ""))) if i_active else (str(insc.get("name", "")) if i_unlocked else "%s（%s）" % [str(insc.get("name", "")), str(insc.get("city_name", ""))])
		ib.disabled = not i_unlocked
		ib.tooltip_text = str(insc.get("effect_desc", ""))
		ib.custom_minimum_size.y = 26
		ib.add_theme_font_size_override("font_size", 14)
		_style_btn(ib, i_active)
		ib.pressed.connect(func() -> void:
			_on_equip_inscription("" if i_active else iid)
		)
		ib_flow.add_child(ib)

	# Section 2: Armors (7 items, 2 columns)
	_add_section_header(_equip_pane, "二、护甲道袍（%d 件 · 披甲一件入阵）" % Chapter1BuildSystem.ARMORS.size())
	var armor_grid := GridContainer.new()
	armor_grid.name = "ArmorEquipGrid"
	armor_grid.columns = 2
	armor_grid.add_theme_constant_override("h_separation", 8)
	armor_grid.add_theme_constant_override("v_separation", 8)
	_equip_pane.add_child(armor_grid)

	for ar: Dictionary in Chapter1BuildSystem.ARMORS:
		var aid := str(ar["id"])
		var unlocked_a := Chapter1BuildSystem.is_armor_unlocked(aid, state, _free_practice)
		var active_a := (aid == cur_armor)
		armor_grid.add_child(_make_equip_card("armor", ar, active_a, unlocked_a, "EquipArmor_" + aid, flags, state, func() -> void: _on_equip_armor(aid)))

	# Section 3: Charms (7 items, 2 columns)
	_add_section_header(_equip_pane, "三、随身信物（%d 件 · 携带一件入阵）" % Chapter1BuildSystem.CHARMS.size())
	var charm_grid := GridContainer.new()
	charm_grid.name = "CharmEquipGrid"
	charm_grid.columns = 2
	charm_grid.add_theme_constant_override("h_separation", 8)
	charm_grid.add_theme_constant_override("v_separation", 8)
	_equip_pane.add_child(charm_grid)

	for chm: Dictionary in Chapter1BuildSystem.CHARMS:
		var cid := str(chm["id"])
		var unlocked_c := Chapter1BuildSystem.is_charm_unlocked(cid, state, _free_practice)
		var active_c := (cid == cur_charm)
		charm_grid.add_child(_make_equip_card("charm", chm, active_c, unlocked_c, "EquipCharm_" + cid, flags, state, func() -> void: _on_equip_charm(cid)))

	# Section 4: Elixirs (3 columns)
	_add_section_header(_equip_pane, "四、行囊药散（每战自动补满行囊 · 手操战棋按 [7][8][9] 即时服药）")
	var elixir_grid := GridContainer.new()
	elixir_grid.name = "ElixirEquipGrid"
	elixir_grid.columns = 3
	elixir_grid.add_theme_constant_override("h_separation", 8)
	elixir_grid.add_theme_constant_override("v_separation", 8)
	_equip_pane.add_child(elixir_grid)

	var charges: Dictionary = profile["elixirs"]
	for el: Dictionary in Chapter1BuildSystem.ELIXIRS:
		var eid := str(el["id"])
		var cnt := int(charges.get(eid, 0))
		var badge := "每战携 ×%d 份" % cnt if cnt > 0 else "尚未调配（0份）"
		var card := _make_item_card(
			"[%s] %s" % [str(el["hk"]), str(el["name"])],
			str(el["effect_desc"]),
			str(el["unlock_desc"]),
			badge,
			cnt > 0,
			cnt > 0,
			"ElixirInfo_" + eid,
			Callable(),
			true
		)
		elixir_grid.add_child(card)

	# Section 5: Shushan Artisan Workshop (kept in equip pane)
	var is_craft_half := (Chapter1BuildSystem.active_talent_id(flags) == "talent_qiaoshou")
	_add_section_header(_equip_pane, "五、山门工坊 · 打造与好菜（随身钱文 %d 文%s）" % [silver_now, " · 巧手匠心半价！" if is_craft_half else ""])
	var craft_grid := GridContainer.new()
	craft_grid.name = "WorkshopCraftGrid"
	craft_grid.columns = 2
	craft_grid.add_theme_constant_override("h_separation", 8)
	craft_grid.add_theme_constant_override("v_separation", 8)
	_equip_pane.add_child(craft_grid)

	for rec: Dictionary in Chapter1BuildSystem.WORKSHOP_RECIPES:
		var rid := str(rec["id"])
		var crafted := bool(flags.get(str(rec["flag"]), false))
		var art_ok := _free_practice or bool(flags.get(str(rec.get("req_art", "")), false))
		var r_cost := int(rec.get("silver", 50))
		if is_craft_half:
			r_cost = maxi(10, r_cost / 2)
		var can_craft := (not crafted) and art_ok and (_free_practice or silver_now >= r_cost)
		var c_btn_txt := "★ 已持有" if crafted else ("打造(%d文)" % r_cost if art_ok else "缺：" + str(rec["req_name"]))
		var wcard := _make_item_card(
			str(rec["name"]),
			str(rec["desc"]),
			"前置：%s · 造价 %d 文" % [str(rec["req_name"]), r_cost],
			c_btn_txt,
			crafted,
			can_craft,
			"CraftRecipeBtn_" + rid,
			func() -> void: _on_craft_recipe(rid)
		)
		craft_grid.add_child(wcard)


func _build_martial_pane(flags: Dictionary, state: Dictionary, profile: Dictionary) -> void:
	# Sword Styles
	_add_section_header(_martial_pane, "一、剑法套路（三选一 · 养成参透后可随时换路入阵）")
	var style_grid := GridContainer.new()
	style_grid.name = "SwordStyleGrid"
	style_grid.columns = 3
	style_grid.add_theme_constant_override("h_separation", 8)
	style_grid.add_theme_constant_override("v_separation", 8)
	_martial_pane.add_child(style_grid)

	var cur_style := str(profile.get("style_id", "style_songfeng"))
	var sig_lock_hint := str(profile.get("signature_locked_hint", ""))
	for st_d: Dictionary in Chapter1BuildSystem.SWORD_STYLES:
		var st_id := str(st_d["id"])
		var unlocked_s := Chapter1BuildSystem.is_style_unlocked(st_id, state, _free_practice)
		var active_s := (st_id == cur_style)
		var st_origin := ("已参透 · " + str(st_d["unlock_desc"])) if unlocked_s else ("参悟途径：" + str(st_d["unlock_desc"]))
		if st_id == "style_songfeng" and not sig_lock_hint.is_empty():
			st_origin += " ｜ " + sig_lock_hint
		var role_prefix := str(st_d.get("tactical_role", ""))
		var st_eff_txt := (role_prefix + "\n" + str(st_d["effect_desc"])) if not role_prefix.is_empty() else str(st_d["effect_desc"])
		var scard := _make_item_card(
			"%s（%s）" % [str(st_d["name"]), str(st_d["archetype"])],
			st_eff_txt,
			st_origin,
			"★ 运剑中" if active_s else ("换路" if unlocked_s else "未通"),
			active_s,
			unlocked_s,
			"StyleBtn_" + st_id,
			func() -> void: _on_select_style(st_id)
		)
		style_grid.add_child(scard)

	# Gongti Heart-Method
	_add_section_header(_martial_pane, "二、运转功体（四选一 · 疾风连斩 / 寒霜反击 / 苍玄化元）")
	var gongti_grid := GridContainer.new()
	gongti_grid.columns = 2
	gongti_grid.add_theme_constant_override("h_separation", 8)
	gongti_grid.add_theme_constant_override("v_separation", 8)
	_martial_pane.add_child(gongti_grid)

	var cur_gongti := str(profile.get("gongti_id", "gongti_qingsong"))
	for gt: Dictionary in Chapter1BuildSystem.GONGTIS:
		var gid := str(gt["id"])
		var unlocked_g := Chapter1BuildSystem.is_gongti_unlocked(gid, state, _free_practice)
		var active_g := (gid == cur_gongti)
		var gcard := _make_item_card(
			str(gt["name"]),
			str(gt["effect_desc"]),
			"已参透 · " + str(gt["unlock_desc"]) if unlocked_g else "参悟途径：" + str(gt["unlock_desc"]),
			"★ 运转中" if active_g else ("运功" if unlocked_g else "未通"),
			active_g,
			unlocked_g,
			"GongtiBtn_" + gid,
			func() -> void: _on_select_gongti(gid)
		)
		gongti_grid.add_child(gcard)

	# 4-Slot Martial Loadout
	var eq_ids: Array = profile["equipped_skill_ids"]
	var unlocked_cnt := int(profile.get("unlocked_skill_count", 1))
	var total_cnt := int(profile.get("total_skill_count", Chapter1BuildSystem.MARTIAL_SLOTS.size()))
	var m_realm := str(profile.get("martial_realm", "初涉剑途"))
	_add_section_header(_martial_pane, "三、战前剑匣配招（已习得 %d / %d 式 · 已入匣 %d / %d 式 · 境界【%s】· 外加 [1]基础剑式）" % [unlocked_cnt, total_cnt, eq_ids.size(), Chapter1BuildSystem.MAX_EQUIPPED_SKILLS, m_realm])
	var next_hint_lbl := Label.new()
	next_hint_lbl.name = "MartialProgressHintLabel"
	var hint_txt := str(profile.get("next_skill_hint", ""))
	if not _free_practice:
		var cross_tips: Array[String] = []
		if Chapter1BuildSystem.is_martial_slot_unlocked("blade_wave", state, _free_practice) and not ("blade_wave" in eq_ids):
			cross_tips.append("★ 新获西川跨派刀法《断水斩浪刀》可点选入匣")
		if Chapter1BuildSystem.is_martial_slot_unlocked("fan_ink", state, _free_practice) and not ("fan_ink" in eq_ids):
			cross_tips.append("★ 新获江南跨派扇法《墨竹点穴扇》可点选入匣")
		if not cross_tips.is_empty():
			hint_txt = (" ｜ ".join(cross_tips)) + ("\n" + hint_txt if not hint_txt.is_empty() else "")
	next_hint_lbl.text = hint_txt
	next_hint_lbl.add_theme_font_size_override("font_size", 14)
	next_hint_lbl.add_theme_color_override("font_color", CRIMSON if not _free_practice else JADE)
	next_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_martial_pane.add_child(next_hint_lbl)
	var skill_grid := GridContainer.new()
	skill_grid.columns = 2
	skill_grid.add_theme_constant_override("h_separation", 8)
	skill_grid.add_theme_constant_override("v_separation", 8)
	_martial_pane.add_child(skill_grid)

	for sk: Dictionary in Chapter1BuildSystem.MARTIAL_SLOTS:
		var skid := str(sk["id"])
		var unlocked := Chapter1BuildSystem.is_martial_slot_unlocked(skid, state, _free_practice)
		var in_box := skid in eq_ids
		var school_tag := str(sk.get("school", "剑法"))
		var mastery := Chapter1BuildSystem.skill_mastery_info(state, skid, _free_practice)
		var card := _make_item_card(
			"[%s] %s 【%s】" % [school_tag, str(sk["label"]), str(mastery["label"])],
			str(sk["desc"]),
			str(sk["unlock_desc"]),
			"★ 已入匣（点击卸下）" if in_box else ("装入剑匣" if unlocked else "未习得"),
			in_box,
			unlocked,
			"ToggleSkillSlot_" + skid,
			func() -> void: _on_toggle_skill(skid)
		)
		skill_grid.add_child(card)

	_add_section_header(_martial_pane, "四、天书绝招（战中破阵绝学 · 随历练逐步参透）")
	var tianshu_grid := GridContainer.new()
	tianshu_grid.name = "TianshuArtsGrid"
	tianshu_grid.columns = 3
	tianshu_grid.add_theme_constant_override("h_separation", 8)
	tianshu_grid.add_theme_constant_override("v_separation", 8)
	_martial_pane.add_child(tianshu_grid)
	for ts: Dictionary in Chapter1BuildSystem.TIANSHU_ARTS:
		var tsid := str(ts["id"])
		var ts_unlocked := Chapter1BuildSystem.is_tianshu_unlocked(tsid, state, _free_practice)
		var ts_card := _make_item_card(
			"天书 · %s" % str(ts["label"]),
			str(ts["desc"]),
			"已参透 · " + str(ts["unlock_desc"]) if ts_unlocked else "参悟途径：" + str(ts["unlock_desc"]),
			"★ 战中可用" if ts_unlocked else "未参透",
			ts_unlocked,
			ts_unlocked,
			"TianshuInfo_" + tsid,
			Callable(),
			true
		)
		tianshu_grid.add_child(ts_card)


func _build_persona_pane(flags: Dictionary, state: Dictionary, profile: Dictionary) -> void:
	var t_hdr := HBoxContainer.new()
	t_hdr.add_theme_constant_override("separation", 8)
	_persona_pane.add_child(t_hdr)
	var t_lbl := Label.new()
	t_lbl.text = "一、侠客命格（六选一 · 随时切换或摇签改换）"
	t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_lbl.add_theme_font_size_override("font_size", 17)
	t_lbl.add_theme_color_override("font_color", INK)
	t_hdr.add_child(t_lbl)
	var roll_btn := Button.new()
	roll_btn.name = "RollTalentButton"
	roll_btn.text = "摇签改命"
	roll_btn.custom_minimum_size = Vector2(96.0, 26.0)
	roll_btn.add_theme_font_size_override("font_size", 14)
	_style_btn(roll_btn, true)
	roll_btn.pressed.connect(_on_roll_talent)
	t_hdr.add_child(roll_btn)

	var talent_grid := GridContainer.new()
	talent_grid.name = "TalentChoiceGrid"
	talent_grid.columns = 3
	talent_grid.add_theme_constant_override("h_separation", 8)
	talent_grid.add_theme_constant_override("v_separation", 8)
	_persona_pane.add_child(talent_grid)

	var cur_talent := str(profile.get("talent_id", Chapter1BuildSystem.active_talent_id(flags)))
	for tl: Dictionary in Chapter1BuildSystem.TALENTS:
		var tid := str(tl["id"])
		var active_t := (tid == cur_talent)
		var tcard := _make_item_card(
			"%s（%s）" % [str(tl["name"]), str(tl["tag"])],
			str(tl["desc"]),
			"已选命格，立即生效" if active_t else "点击改换此先天命格",
			"★ 命格" if active_t else "选定",
			active_t,
			true,
			"TalentBtn_" + tid,
			func() -> void: _on_select_talent(tid)
		)
		talent_grid.add_child(tcard)

	_add_section_header(_persona_pane, "二、同门助战与专属传兵（情义破境解锁合击与传兵，战前可随时换人）")
	var comp_grid := GridContainer.new()
	comp_grid.columns = 3
	comp_grid.add_theme_constant_override("h_separation", 8)
	comp_grid.add_theme_constant_override("v_separation", 8)
	_persona_pane.add_child(comp_grid)

	var cur_comp := str(profile.get("companion_id", "tinglan"))
	var cflags := _mutable_flags()
	for cmp: Dictionary in Chapter1BuildSystem.all_companions_for(state, _free_practice):
		var cid := str(cmp["id"])
		var unlocked := Chapter1BuildSystem.is_companion_unlocked(cid, state, _free_practice)
		var active := (cid == cur_comp)
		var cgrowth := Chapter1BuildSystem.compute_companion_growth(cid, state, cflags, _free_practice)
		var c_hp_total := int(cmp["hp"]) + int(cgrowth.get("hp_bonus", 0))
		var c_pow_bonus := int(cgrowth.get("power_bonus", 0))
		var card := _make_item_card(
			"%s · 【%s】" % [str(cmp["unit_name"]), str(cgrowth.get("tier_label", "初入同门"))],
			"%s\n战力：气血 %d（+%d）· 攻击 +%d" % [str(cmp["effect_desc"]), c_hp_total, int(cgrowth.get("hp_bonus", 0)), c_pow_bonus],
			"已解锁 · " + str(cmp["unlock_desc"]) if unlocked else "结识途径：" + str(cmp["unlock_desc"]),
			"★ 已上阵" if active else ("携战" if unlocked else "未得"),
			active,
			unlocked,
			"SelectCompanion_" + cid,
			func() -> void: _on_select_companion(cid)
		)
		comp_grid.add_child(card)
		var cvb := card.get_child(0) as VBoxContainer if card.get_child_count() > 0 else null
		if cvb != null:
			var aff := int(cgrowth.get("affinity", 20))
			var aff_lbl := Label.new()
			aff_lbl.name = "AffinityLabel_" + cid
			var combo_def: Dictionary = Chapter1BuildSystem.COMBO_SKILLS.get(cid, {})
			aff_lbl.text = "情义 %d/100%s" % [aff, ("  ·  合击「%s」已通" % str(combo_def.get("label", "")).replace("★", "")) if aff >= 60 else "  ·  40启传兵 / 60解合击 / 80破境"]
			aff_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			aff_lbl.add_theme_font_size_override("font_size", 13)
			aff_lbl.add_theme_color_override("font_color", CRIMSON if aff >= 60 else MUTED)
			cvb.add_child(aff_lbl)
			var crel: Dictionary = cgrowth.get("relic", {}) as Dictionary
			if not crel.is_empty():
				var crel_ok := bool(cgrowth.get("relic_unlocked", false))
				var rbox := PanelContainer.new()
				rbox.name = "CompanionRelicBox_" + cid
				var rst := StyleBoxFlat.new()
				rst.bg_color = Color("#e8f3ec") if crel_ok else Color("#ebe3d3")
				rst.border_color = JADE if crel_ok else Color("#c2b49a")
				rst.set_border_width_all(1)
				rst.set_corner_radius_all(4)
				rst.set_content_margin_all(6)
				rbox.add_theme_stylebox_override("panel", rst)
				var rvb := VBoxContainer.new()
				rvb.add_theme_constant_override("separation", 2)
				rbox.add_child(rvb)
				var r_title := Label.new()
				r_title.text = "%s 专属传兵 · %s [%s]" % [("★" if crel_ok else "◇"), str(crel.get("name", "")), ("已佩" if crel_ok else "未启")]
				r_title.add_theme_font_size_override("font_size", 14)
				r_title.add_theme_color_override("font_color", JADE if crel_ok else INK)
				rvb.add_child(r_title)
				var r_eff := Label.new()
				r_eff.text = str(crel.get("effect_desc", "")) if crel_ok else ("解锁：%s\n%s" % [str(crel.get("unlock_desc", "")), str(crel.get("effect_desc", ""))])
				r_eff.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				r_eff.add_theme_font_size_override("font_size", 13)
				r_eff.add_theme_color_override("font_color", INK if crel_ok else MUTED)
				rvb.add_child(r_eff)
				cvb.add_child(rbox)
			var given := bool(cflags.get("gift_%s_given" % cid, false))
			var has_gift := Chapter1BuildSystem.owned_gifts(cflags).size() > 0
			var gb := Button.new()
			gb.name = "GiveGift_" + cid
			gb.text = "已收礼" if given else "赠礼"
			gb.disabled = given or not has_gift
			gb.tooltip_text = "城中行商可买竹叶青、雨前龙井、松烟墨；赠所好可得情义 +30，其余 +10。每位同门限收一次。"
			gb.custom_minimum_size = Vector2(72.0, 26.0)
			gb.add_theme_font_size_override("font_size", 14)
			_style_btn(gb, false)
			gb.pressed.connect(func() -> void: _on_give_gift(cid))
			cvb.add_child(gb)
			if cid in ["chuxi", "hongying"] and unlocked:
				var w_cur := Chapter1BuildSystem.active_heroine_weapon(cid, cflags)
				var wb := Button.new()
				wb.name = "ToggleHeroineWeapon_" + cid
				if cid == "chuxi":
					wb.text = "兵刃：碧荷油纸伞 ⇄ 折扇" if w_cur == "umbrella" else "兵刃：清风折扇 ⇄ 油纸伞"
					wb.tooltip_text = "切换林楚汐战中主用兵刃：清风折扇（控场击退/回气）或碧荷油纸伞（点刺断招/护盾）。战中亦随时可按 [E] 切换！"
				else:
					wb.text = "兵刃：纯双刀变式 ⇄ 枪刀" if w_cur == "blades" else "兵刃：双刀×长枪 ⇄ 纯双刀"
					wb.tooltip_text = "切换祝红缨战中兵刃流派：双刀×红缨长枪（复合破防）或纯双刀变式（近战高爆）。战中亦随时可按 [E] 切换！"
				wb.custom_minimum_size = Vector2(140.0, 26.0)
				wb.add_theme_font_size_override("font_size", 13)
				_style_btn(wb, true)
				wb.pressed.connect(func() -> void:
					var wres := Chapter1BuildSystem.toggle_heroine_weapon(_mutable_flags(), cid)
					_feedback_text = str(wres.get("message", ""))
					_bump_session_revision_safely()
					_refresh_data()
					if bool(wres.get("ok", false)):
						WuxiaUiSfx.play(self, "scroll_flip", -4.5)
						build_changed.emit(_feedback_text)
				)
				cvb.add_child(wb)
			var oath_meta: Dictionary = Chapter1BuildSystem.BOND_OATH_SCENES.get(cid, {}) as Dictionary
			if not oath_meta.is_empty():
				var oath_done := bool(cflags.get(str(oath_meta.get("flag", "")), false))
				var can_oath := aff >= 60 or _free_practice
				var ob := Button.new()
				ob.name = "BondOathBtn_" + cid
				ob.text = ("★ 重温情义演剧（二阶已觉醒）" if oath_done else "★ 情义演剧 · 觉醒二阶合击") if can_oath else "情义60启专属演剧"
				ob.disabled = not can_oath
				ob.tooltip_text = str(oath_meta.get("awaken_desc", ""))
				ob.custom_minimum_size.y = 28
				ob.add_theme_font_size_override("font_size", 14)
				_style_btn(ob, can_oath and not oath_done)
				var oath_scene := str(oath_meta.get("scene_id", ""))
				ob.pressed.connect(func() -> void: bond_drama_requested.emit(cid, oath_scene))
				cvb.add_child(ob)


func _make_equip_card(slot_kind: String, meta: Dictionary, is_active: bool, is_unlocked: bool, btn_name: String, flags: Dictionary, state: Dictionary, cb: Callable) -> PanelContainer:
	var item_id := str(meta["id"])
	var rar := Chapter1BuildSystem.rarity_meta(str(meta.get("rarity", "common")))
	var set_m := Chapter1BuildSystem.set_meta_by_id(str(meta.get("set_id", "")))
	var set_lbl := str(set_m.get("name", ""))
	var verb_done := "★ 已执剑" if slot_kind == "sword" else ("★ 已披甲" if slot_kind == "armor" else "★ 已携带")
	var verb_do := "执此剑" if slot_kind == "sword" else ("披甲" if slot_kind == "armor" else "携带")
	var btn_txt := verb_done if is_active else (verb_do if is_unlocked else "未得")

	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", _book_card_style(is_active, not is_unlocked, 9, 28.0))

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	p.add_child(vb)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	vb.add_child(top)

	top.add_child(_make_framed_icon(slot_kind, item_id, is_active, is_unlocked, 46.0))

	var rtag := Label.new()
	rtag.text = "[%s]" % str(rar.get("label", "凡品"))
	rtag.add_theme_font_size_override("font_size", 14)
	rtag.add_theme_color_override("font_color", Color(str(rar.get("color_hex", "#695f53"))))
	top.add_child(rtag)

	var t_lbl := Label.new()
	t_lbl.text = str(meta["name"])
	t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_lbl.add_theme_font_size_override("font_size", 17)
	t_lbl.add_theme_color_override("font_color", JADE if is_active else INK)
	top.add_child(t_lbl)

	var b := Button.new()
	b.name = btn_name
	b.text = btn_txt
	b.disabled = not is_unlocked
	b.custom_minimum_size = Vector2(82.0, 28.0)
	b.add_theme_font_size_override("font_size", 14)
	if is_active or not is_unlocked:
		_seal_btn_style(b, is_active, not is_unlocked)
	else:
		_style_btn(b, false)
	if cb.is_valid():
		b.pressed.connect(cb)
	top.add_child(b)

	var tags_arr: Array = meta.get("stat_tags", []) as Array
	var tag_line := Label.new()
	tag_line.text = "%s%s" % [
		("【%s套】" % set_lbl) if not set_lbl.is_empty() else "",
		" · ".join(tags_arr)
	]
	tag_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tag_line.add_theme_font_size_override("font_size", 13)
	tag_line.add_theme_color_override("font_color", JADE if is_unlocked else MUTED)
	vb.add_child(tag_line)

	var eff := Label.new()
	eff.text = str(meta["effect_desc"])
	eff.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	eff.add_theme_font_size_override("font_size", 14)
	eff.add_theme_color_override("font_color", INK if is_unlocked else MUTED)
	vb.add_child(eff)

	var r_pas := Chapter1BuildSystem.relic_passive_for(item_id)
	if not r_pas.is_empty():
		var rp_lbl := Label.new()
		rp_lbl.text = "★ 战中特技「%s」：%s" % [str(r_pas.get("name", "")), str(r_pas.get("desc", ""))]
		rp_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rp_lbl.add_theme_font_size_override("font_size", 13)
		rp_lbl.add_theme_color_override("font_color", Color("#7c3812") if is_unlocked else MUTED)
		vb.add_child(rp_lbl)

	if is_unlocked and not is_active:
		var deltas := Chapter1BuildSystem.compare_equipment_deltas(slot_kind, item_id, flags, state, _free_practice)
		var diff_row := HFlowContainer.new()
		diff_row.name = "EquipDiffRow"
		diff_row.add_theme_constant_override("h_separation", 4)
		diff_row.add_theme_constant_override("v_separation", 3)
		vb.add_child(diff_row)
		if deltas.is_empty():
			var eq_lbl := Label.new()
			eq_lbl.text = "数值持平（特技不同）"
			eq_lbl.add_theme_font_size_override("font_size", 13)
			eq_lbl.add_theme_color_override("font_color", MUTED)
			diff_row.add_child(eq_lbl)
		else:
			for d: Dictionary in deltas:
				var pos := bool(d.get("positive", true))
				var dp := PanelContainer.new()
				var ds := StyleBoxFlat.new()
				ds.bg_color = Color("#dff0e8") if pos else Color("#f7e3e0")
				ds.border_color = Color("#79b09a") if pos else Color("#cf8882")
				ds.set_border_width_all(1)
				ds.set_corner_radius_all(4)
				ds.content_margin_left = 5
				ds.content_margin_right = 5
				ds.content_margin_top = 1
				ds.content_margin_bottom = 1
				dp.add_theme_stylebox_override("panel", ds)
				var dl := Label.new()
				dl.text = str(d.get("text", ""))
				dl.add_theme_font_size_override("font_size", 13)
				dl.add_theme_color_override("font_color", Color("#1a5c44") if pos else Color("#8f2522"))
				dp.add_child(dl)
				diff_row.add_child(dp)

	if bool(meta.get("story_only", false)) and not is_unlocked:
		var st_only := Label.new()
		st_only.text = "◆ 故事与偶遇专属（非市集可买）"
		st_only.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		st_only.add_theme_font_size_override("font_size", 13)
		st_only.add_theme_color_override("font_color", CRIMSON)
		vb.add_child(st_only)

	var orig := Label.new()
	orig.text = ("已解锁 · " if is_unlocked else "获取途径：") + str(meta["unlock_desc"])
	orig.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	orig.add_theme_font_size_override("font_size", 13)
	orig.add_theme_color_override("font_color", MUTED)
	vb.add_child(orig)

	if is_unlocked and cb.is_valid():
		p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		p.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb := ev as InputEventMouseButton
				if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
					p.accept_event()
					cb.call()
		)

	return p


func _add_section_header(parent: VBoxContainer, text: String) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 17)
	lbl.add_theme_color_override("font_color", INK)
	parent.add_child(lbl)


func _make_item_card(title_txt: String, effect_txt: String, origin_txt: String, btn_txt: String, is_active: bool, is_unlocked: bool, btn_name: String, cb: Callable, passive_badge := false) -> PanelContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", _book_card_style(is_active, not is_unlocked, 9, 28.0))

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	p.add_child(vb)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	vb.add_child(top)

	var t_lbl := Label.new()
	t_lbl.text = title_txt
	t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_lbl.add_theme_font_size_override("font_size", 17)
	t_lbl.add_theme_color_override("font_color", JADE if is_active else INK)
	top.add_child(t_lbl)

	if passive_badge:
		var tag := Label.new()
		tag.text = btn_txt
		tag.add_theme_font_size_override("font_size", 14)
		tag.add_theme_color_override("font_color", JADE if is_active else MUTED)
		top.add_child(tag)
	else:
		var b := Button.new()
		b.name = btn_name
		b.text = btn_txt
		b.disabled = not is_unlocked
		b.custom_minimum_size = Vector2(92.0, 28.0)
		b.add_theme_font_size_override("font_size", 14)
		if is_active or not is_unlocked:
			_seal_btn_style(b, is_active, not is_unlocked)
		else:
			_style_btn(b, false)
		if cb.is_valid():
			b.pressed.connect(cb)
		top.add_child(b)

	var eff := Label.new()
	eff.text = effect_txt
	eff.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	eff.add_theme_font_size_override("font_size", 15)
	eff.add_theme_color_override("font_color", INK if is_unlocked else MUTED)
	vb.add_child(eff)

	var orig := Label.new()
	orig.text = origin_txt
	orig.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	orig.add_theme_font_size_override("font_size", 13)
	orig.add_theme_color_override("font_color", MUTED)
	vb.add_child(orig)

	if is_unlocked and not passive_badge and cb.is_valid():
		p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		p.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb := ev as InputEventMouseButton
				if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
					p.accept_event()
					cb.call()
		)

	return p


func _on_chart_node_selected(mid: String) -> void:
	_selected_meridian_id = mid
	_refresh_data()


func _on_chart_node_clicked(mid: String) -> void:
	_selected_meridian_id = mid
	var res := Chapter1BuildSystem.toggle_meridian(_mutable_flags(), _state_dict(), mid, _free_practice)
	_feedback_text = str(res.get("message", ""))
	_bump_session_revision_safely()
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "style_awaken", -5.5)
		build_changed.emit(_feedback_text)


func _on_reset_meridians() -> void:
	Chapter1BuildSystem.reset_meridians(_mutable_flags())
	_feedback_text = "已收回全部周天穴位真气，感悟点已全数返还。"
	_refresh_data()
	build_changed.emit(_feedback_text)


func _on_apply_build_preset(preset_id: String) -> void:
	var res := Chapter1BuildSystem.apply_build_preset(preset_id, _mutable_flags(), _state_dict(), _free_practice)
	_feedback_text = str(res.get("message", ""))
	_bump_session_revision_safely()
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "style_awaken", -5.5)
		build_changed.emit(_feedback_text)


func _on_equip_sword(sword_id: String) -> void:
	var res := Chapter1BuildSystem.equip_sword(_mutable_flags(), _state_dict(), sword_id, _free_practice)
	_feedback_text = str(res.get("message", ""))
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "seal_stamp", -5.0)
		build_changed.emit(_feedback_text)


func _on_equip_armor(armor_id: String) -> void:
	var res := Chapter1BuildSystem.equip_armor(_mutable_flags(), _state_dict(), armor_id, _free_practice)
	_feedback_text = str(res.get("message", ""))
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "seal_stamp", -5.0)
		build_changed.emit(_feedback_text)


func _on_equip_charm(charm_id: String) -> void:
	var res := Chapter1BuildSystem.equip_charm(_mutable_flags(), _state_dict(), charm_id, _free_practice)
	_feedback_text = str(res.get("message", ""))
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "seal_stamp", -5.0)
		build_changed.emit(_feedback_text)


func _on_temper_slot(slot_kind: String) -> void:
	var st: Dictionary = {} if (_free_practice or _session == null) else (_session.get("state") as Dictionary)
	var res := Chapter1BuildSystem.temper_equipment_slot(_mutable_flags(), slot_kind, _free_practice, st)
	_feedback_text = str(res.get("message", ""))
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "style_awaken", -5.5)
		build_changed.emit(_feedback_text)


func _on_give_gift(comp_id: String) -> void:
	var st: Dictionary = {} if (_free_practice or _session == null) else (_session.get("state") as Dictionary)
	var res := Chapter1BuildSystem.give_gift(st, comp_id, _free_practice or _session == null)
	_feedback_text = str(res.get("message", ""))
	_rebuild_layout()
	if bool(res.get("ok", false)):
		build_changed.emit(_feedback_text)


func _on_select_talent(talent_id: String) -> void:
	var res := Chapter1BuildSystem.select_talent(_mutable_flags(), talent_id)
	_feedback_text = str(res.get("message", ""))
	_bump_session_revision_safely()
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "style_awaken", -5.5)
		build_changed.emit(_feedback_text)


func _on_roll_talent() -> void:
	var res := Chapter1BuildSystem.roll_random_talent(_mutable_flags())
	_feedback_text = str(res.get("message", ""))
	_bump_session_revision_safely()
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "seal_stamp", -5.0)
		build_changed.emit(_feedback_text)


func _on_craft_recipe(recipe_id: String) -> void:
	var st: Dictionary = {} if (_free_practice or _session == null) else (_session.get("state") as Dictionary)
	var res := Chapter1BuildSystem.craft_workshop_recipe(st, recipe_id, _free_practice or _session == null)
	_feedback_text = str(res.get("message", ""))
	_bump_session_revision_safely()
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "seal_stamp", -5.0)
		build_changed.emit(_feedback_text)


func _on_select_style(style_id: String) -> void:
	var res := Chapter1BuildSystem.select_style(_mutable_flags(), _state_dict(), style_id, _free_practice)
	_feedback_text = str(res.get("message", ""))
	_bump_session_revision_safely()
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "style_awaken", -5.5)
		build_changed.emit(_feedback_text)


func _on_select_gongti(gid: String) -> void:
	var res := Chapter1BuildSystem.select_gongti(_mutable_flags(), _state_dict(), gid, _free_practice)
	_feedback_text = str(res.get("message", ""))
	_bump_session_revision_safely()
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "style_awaken", -5.5)
		build_changed.emit(_feedback_text)


func _on_equip_inscription(insc_id: String) -> void:
	var res := Chapter1BuildSystem.equip_inscription(insc_id, _state_dict(), _free_practice)
	_feedback_text = str(res.get("message", ""))
	_bump_session_revision_safely()
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "seal_stamp", -5.0)
		build_changed.emit(_feedback_text)


func _on_select_companion(comp_id: String) -> void:
	var res := Chapter1BuildSystem.select_companion(_mutable_flags(), _state_dict(), comp_id, _free_practice)
	_feedback_text = str(res.get("message", ""))
	_refresh_data()
	if bool(res.get("ok", false)):
		WuxiaUiSfx.play(self, "style_awaken", -5.5)
		build_changed.emit(_feedback_text)


func _on_toggle_skill(slot_id: String) -> void:
	var res := Chapter1BuildSystem.toggle_martial_slot(_mutable_flags(), _state_dict(), slot_id, _free_practice)
	_feedback_text = str(res.get("message", ""))
	_refresh_data()
	if bool(res.get("ok", false)):
		build_changed.emit(_feedback_text)


func _book_card_style(active: bool, locked := false, pad := 10, margin_px := 24.0) -> StyleBoxTexture:
	var st := StyleBoxTexture.new()
	st.texture = TEX_CARD_ACTIVE if active else TEX_CARD_NORMAL
	st.texture_margin_left = margin_px
	st.texture_margin_top = margin_px
	st.texture_margin_right = margin_px
	st.texture_margin_bottom = margin_px
	st.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	st.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	st.content_margin_left = pad + 11
	st.content_margin_right = pad + 11
	st.content_margin_top = pad + 4
	st.content_margin_bottom = pad + 4
	st.modulate_color = Color(0.95, 0.93, 0.89, 0.72) if locked else Color.WHITE
	return st


func _seal_btn_style(btn: Button, active: bool, locked := false) -> void:
	var st := StyleBoxTexture.new()
	st.texture = TEX_SEAL_ACTIVE if active else TEX_SEAL_LOCKED
	st.texture_margin_left = 20.0
	st.texture_margin_right = 20.0
	st.texture_margin_top = 12.0
	st.texture_margin_bottom = 12.0
	st.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	st.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	st.content_margin_left = 12.0
	st.content_margin_right = 12.0
	st.content_margin_top = 4.0
	st.content_margin_bottom = 4.0
	st.modulate_color = Color(0.94, 0.92, 0.88, 0.78) if locked else Color.WHITE
	btn.add_theme_stylebox_override("normal", st)
	var h := st.duplicate() as StyleBoxTexture
	h.modulate_color = Color(1.03, 1.03, 1.0, 1.0) if not locked else st.modulate_color
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_stylebox_override("disabled", st)
	var fg := Color("#164a39") if active else Color("#616862")
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", fg)
	btn.add_theme_color_override("font_pressed_color", fg)
	btn.add_theme_color_override("font_disabled_color", fg)


func _equip_icon_for(slot_kind: String, item_id: String) -> Texture2D:
	match item_id:
		"sword_pine_wood":
			return TEX_ICON_SWORD_PINE
		"sword_stream_steel", "sword_autumn_star":
			return TEX_ICON_SWORD_HANXI
		"sword_forged_bronze", "sword_jinjiang_wave", "sword_wentian_old":
			return TEX_ICON_SWORD_BAILIAN
		"sword_ferry_iron", "sword_xihu_plum":
			return TEX_ICON_SWORD_FERRY
		_:
			if slot_kind == "armor":
				return TEX_ICON_ARMOR_TINGYU
			if slot_kind == "charm":
				return TEX_ICON_CHARM_BAMBOO
			return TEX_ICON_SWORD_BAILIAN


func _make_framed_icon(slot_kind: String, item_id: String, is_active: bool, is_unlocked: bool, box_sz := 48.0) -> Control:
	var wrap := Control.new()
	wrap.custom_minimum_size = Vector2(box_sz, box_sz)
	wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := TextureRect.new()
	bg.texture = TEX_SLOT_EQUIPPED if is_active else (TEX_SLOT_NORMAL if is_unlocked else TEX_SLOT_LOCKED)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(bg)
	if is_unlocked:
		var icon := TextureRect.new()
		icon.texture = _equip_icon_for(slot_kind, item_id)
		icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var inset := clampf(box_sz * 0.14, 5.0, 9.0)
		icon.offset_left = inset
		icon.offset_top = inset
		icon.offset_right = -inset
		icon.offset_bottom = -inset
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrap.add_child(icon)
	return wrap


func _style_btn(btn: Button, primary: bool) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.86, 0.94, 0.90, 0.88) if primary else Color(0.97, 0.95, 0.91, 0.82)
	s.border_color = Color(0.38, 0.59, 0.51, 0.76) if primary else Color(0.58, 0.66, 0.62, 0.62)
	s.set_border_width_all(1)
	s.set_corner_radius_all(8)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	btn.add_theme_stylebox_override("normal", s)
	var h := s.duplicate() as StyleBoxFlat
	h.bg_color = Color(0.80, 0.91, 0.86, 0.95) if primary else Color(0.91, 0.96, 0.93, 0.90)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	var fg := Color("#143d30") if primary else INK
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", fg)
	btn.add_theme_color_override("font_pressed_color", fg)


func _style_dark_btn(btn: Button, bg: Color, border: Color, fg := Color("#1e2521")) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(8)
	s.set_content_margin_all(6)
	btn.add_theme_stylebox_override("normal", s)
	var h := s.duplicate() as StyleBoxFlat
	h.bg_color = bg.darkened(0.04)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("disabled", s)
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", fg)
	btn.add_theme_color_override("font_disabled_color", fg)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode in [KEY_ESCAPE, KEY_K]:
			accept_event()
			closed.emit()
		elif ke.keycode == KEY_1:
			accept_event()
			_on_select_companion("tinglan")
		elif ke.keycode == KEY_2:
			accept_event()
			_on_select_companion("xiaotang")
		elif ke.keycode == KEY_3:
			accept_event()
			_on_select_companion("yunzhou")
		elif ke.keycode in [KEY_TAB, KEY_E, KEY_Q]:
			var tabs := ["equip", "martial", "persona", "all"]
			var cur_i := tabs.find(_active_tab)
			var step_d := -1 if (ke.keycode == KEY_Q or (ke.keycode == KEY_TAB and ke.shift_pressed)) else 1
			var nxt_tab := str(tabs[posmod(maxi(0, cur_i) + step_d, tabs.size())])
			accept_event()
			_on_select_tab(nxt_tab)


class _MeridianInkChart extends Control:
	signal node_clicked(meridian_id: String)
	signal node_selected(meridian_id: String)

	const ART_UV_MAP := {
		"tianchong": Vector2(0.4994, 0.1326),
		"zhongting": Vector2(0.4996, 0.4956),
		"qihai": Vector2(0.5556, 0.5772),
		"shenmen": Vector2(0.2219, 0.7055),
		"lingtai": Vector2(0.7763, 0.7073),
		"guanyuan": Vector2(0.2715, 0.8225),
	}
	const LABEL_OFFSETS := {
		"tianchong": Vector2(18.0, 4.0),
		"zhongting": Vector2(18.0, 4.0),
		"qihai": Vector2(18.0, 5.0),
		"shenmen": Vector2(-14.0, -24.0),
		"lingtai": Vector2(-8.0, -24.0),
		"guanyuan": Vector2(18.0, 5.0),
	}

	var _flags: Dictionary = {}
	var _state: Dictionary = {}
	var _free_practice: bool = false
	var _selected_id: String = "qihai"
	var _hovered_id: String = ""
	var _time: float = 0.0
	var _meridian_bg_wait := false

	func sync_state(flags: Dictionary, state: Dictionary, free_p: bool, sel_id: String) -> void:
		_flags = flags
		_state = state
		_free_practice = free_p
		_selected_id = sel_id
		queue_redraw()

	func _process(delta: float) -> void:
		if is_visible_in_tree():
			_time += delta
			queue_redraw()

	func _art_rect() -> Rect2:
		var side := maxf(80.0, minf(size.x - 10.0, size.y - 10.0))
		return Rect2((size - Vector2(side, side)) * 0.5, Vector2(side, side))

	func _node_pos_for(m: Dictionary) -> Vector2:
		var ar := _art_rect()
		var uv: Vector2 = ART_UV_MAP.get(str(m.get("id", "")), m["chart_uv"] as Vector2)
		return ar.position + Vector2(uv.x * ar.size.x, uv.y * ar.size.y)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var mm := event as InputEventMouseMotion
			var hit := _pick_node(mm.position)
			if hit != _hovered_id:
				_hovered_id = hit
				if not hit.is_empty():
					node_selected.emit(hit)
				queue_redraw()
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				var hit := _pick_node(mb.position)
				if not hit.is_empty():
					node_clicked.emit(hit)
					accept_event()

	func _pick_node(pt: Vector2) -> String:
		for m: Dictionary in Chapter1BuildSystem.MERIDIANS:
			var p := _node_pos_for(m)
			if p.distance_to(pt) <= 28.0:
				return str(m["id"])
		return ""

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		draw_rect(rect, Color(0.97, 0.95, 0.91, 0.94), true)
		draw_rect(rect.grow(-3.0), Color(0.68, 0.63, 0.48, 0.40), false, 1.2)

		var ar := _art_rect()
		var mbg := Chapter1BuildOverlay._get_meridian_bg()
		if mbg != null:
			draw_texture_rect(mbg, ar, false)
		elif OS.has_feature("web") and not _meridian_bg_wait:
			_meridian_bg_wait = true
			CityPackStreamer.ensure_sword_arts_loaded(self, Callable(self, "queue_redraw"))
		var unit := clampf(ar.size.x / 350.0, 0.72, 1.25)

		# Subtle flowing Qi motes along lit meridian connections
		var by_id: Dictionary = {}
		for m: Dictionary in Chapter1BuildSystem.MERIDIANS:
			by_id[str(m["id"])] = m
		for m: Dictionary in Chapter1BuildSystem.MERIDIANS:
			var p_from := _node_pos_for(m)
			var from_lit := bool(_flags.get(str(m["flag"]), false))
			var links: Array = m.get("links", [])
			for target_id_v: Variant in links:
				var tid := str(target_id_v)
				if not by_id.has(tid):
					continue
				var m_to: Dictionary = by_id[tid]
				var p_to := _node_pos_for(m_to)
				var to_lit := bool(_flags.get(str(m_to["flag"]), false))
				var both_lit := from_lit and to_lit
				if from_lit or to_lit:
					var lcol := Color(0.76, 0.58, 0.20, 0.56) if both_lit else Color(0.22, 0.52, 0.42, 0.34)
					draw_line(p_from, p_to, lcol, (2.2 if both_lit else 1.4) * unit, true)
					var t_mote := fmod(_time * 0.65 + float(tid.hash() % 100) * 0.01, 1.0)
					var mote_pt := p_from.lerp(p_to, t_mote)
					draw_circle(mote_pt, (3.6 if both_lit else 2.6) * unit, Color("#c9982c"))

		var font_use: Font = get_theme_default_font()
		for m: Dictionary in Chapter1BuildSystem.MERIDIANS:
			var mid := str(m["id"])
			var p := _node_pos_for(m)
			var lit := bool(_flags.get(str(m["flag"]), false))
			var sel := (mid == _selected_id or mid == _hovered_id)
			var prereq := Chapter1BuildSystem.is_meridian_prereq_met(mid, _state, _flags, _free_practice)
			var pulse := 1.0 + sin(_time * 3.6 + p.x * 0.05) * 0.10

			if lit:
				draw_circle(p, 20.0 * unit * pulse, Color(0.88, 0.70, 0.28, 0.24))
				var sz_lit := 34.0 * unit
				draw_texture_rect(TEX_NODE_LIT, Rect2(p - Vector2(sz_lit, sz_lit) * 0.5, Vector2(sz_lit, sz_lit)), false)
			elif prereq:
				var sz_av := 30.0 * unit
				draw_texture_rect(TEX_NODE_AVAIL, Rect2(p - Vector2(sz_av, sz_av) * 0.5, Vector2(sz_av, sz_av)), false)
			else:
				var sz_lk := 26.0 * unit
				draw_texture_rect(TEX_NODE_LOCKED, Rect2(p - Vector2(sz_lk, sz_lk) * 0.5, Vector2(sz_lk, sz_lk)), false)

			if sel:
				var sz_sel := 42.0 * unit * (1.0 + sin(_time * 4.2) * 0.03)
				draw_texture_rect(TEX_NODE_SEL, Rect2(p - Vector2(sz_sel, sz_sel) * 0.5, Vector2(sz_sel, sz_sel)), false)

			if font_use != null:
				var lbl := str(m["short"])
				var tsz := font_use.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
				var loff: Vector2 = LABEL_OFFSETS.get(mid, Vector2(16.0, 5.0))
				var pos_t := p + Vector2(loff.x * unit, loff.y)
				if loff.x < 0.0:
					pos_t.x -= tsz.x * 0.5
				var pill := Rect2(pos_t.x - 5.0, pos_t.y - tsz.y + 1.0, tsz.x + 10.0, tsz.y + 4.0)
				draw_rect(pill, Color(0.97, 0.95, 0.91, 0.88), true)
				draw_rect(pill, Color(0.54, 0.64, 0.58, 0.45), false, 1.0)
				draw_string(font_use, pos_t, lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#144233") if lit else Color("#3c4841"))
