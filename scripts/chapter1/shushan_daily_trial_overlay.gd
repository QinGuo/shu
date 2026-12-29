extends PanelContainer
class_name ShushanDailyTrialOverlay

## 每日蜀山试剑帖弹窗：
##   - 展示当日种子编号、轮换名景战场、地形玄机、每日词条与敌我编组
##   - 展示当日最佳等第/积分、连胜天数，以及可一键复制的战报帖摘要

signal launch_daily_requested(date_key: String)
signal closed

const ScenicStage := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")

const PAPER := Color("#f5eee0")
const PAPER_CARD := Color("#ebe1cc")
const PAPER_DONE := Color("#dfece4")
const INK := Color("#2e2923")
const MUTED := Color("#6b6256")
const JADE := Color("#2d6355")
const CRIMSON := Color("#8a392c")
const GOLD := Color("#b88e42")

var _spec: Dictionary = {}
var _progress: Dictionary = {}
var _last_share_text: String = ""
var _win: PanelContainer
var _last_narrow: bool = false


func _init() -> void:
	name = "ShushanDailyTrialOverlay"
	z_as_relative = false
	z_index = 1355
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	if not resized.is_connected(_sync_responsive_size):
		resized.connect(_sync_responsive_size)


func _viewport_bounds() -> Vector2:
	if is_inside_tree():
		var vr := get_viewport_rect().size
		if vr.x > 0.0 and vr.y > 0.0:
			return vr
	return size if (size.x > 0.0 and size.y > 0.0) else Vector2(1440.0, 900.0)


func _sync_responsive_size() -> void:
	var vp := _viewport_bounds()
	var narrow := vp.x < 720.0
	if narrow != _last_narrow and not _spec.is_empty():
		_rebuild()
		return
	if is_instance_valid(_win):
		_win.custom_minimum_size = Vector2(
			minf(920.0, maxf(320.0, vp.x - 16.0)),
			minf(620.0, maxf(340.0, vp.y - 16.0))
		)


func present(spec: Dictionary, progress: Dictionary, theme_res: Theme = null, last_share_text: String = "") -> void:
	_spec = spec.duplicate(true)
	_progress = progress.duplicate(true)
	_last_share_text = last_share_text
	if theme_res != null:
		theme = theme_res
	_rebuild()


func _style_box(bg: Color, border: Color, bw := 1, rad := 8, pad := 12) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(bw)
	st.set_corner_radius_all(rad)
	st.content_margin_left = pad
	st.content_margin_right = pad
	st.content_margin_top = pad
	st.content_margin_bottom = pad
	return st


func _lbl(txt: String, size: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = txt
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


func _btn(txt: String, node_name: String, cb: Callable, primary := false) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = txt
	b.custom_minimum_size = Vector2(0, 40)
	b.add_theme_font_size_override("font_size", 16)
	if primary:
		b.add_theme_stylebox_override("normal", _style_box(CRIMSON, GOLD, 2, 7, 10))
		b.add_theme_color_override("font_color", Color("#fff6de"))
	else:
		b.add_theme_stylebox_override("normal", _style_box(Color("#dfd3ba"), GOLD, 1, 7, 10))
		b.add_theme_color_override("font_color", INK)
	b.pressed.connect(cb)
	return b


func _rebuild() -> void:
	for c: Node in get_children():
		remove_child(c)
		c.queue_free()

	add_theme_stylebox_override("panel", _style_box(Color(0.05, 0.05, 0.04, 0.72), Color(0, 0, 0, 0), 0, 0, 0))

	var vp := _viewport_bounds()
	_last_narrow = (vp.x > 0.0 and vp.x < 720.0)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var win := PanelContainer.new()
	win.name = "DailyTrialWindow"
	_win = win
	if vp.x > 0.0 and vp.y > 0.0:
		win.custom_minimum_size = Vector2(minf(920.0, maxf(320.0, vp.x - 16.0)), minf(620.0, maxf(340.0, vp.y - 16.0)))
	else:
		win.custom_minimum_size = Vector2(920, 620)
	win.add_theme_stylebox_override("panel", _style_box(PAPER, GOLD, 2, 12, 16 if _last_narrow else 20))
	center.add_child(win)

	var outer_root := VBoxContainer.new()
	outer_root.add_theme_constant_override("separation", 10)
	win.add_child(outer_root)

	var dkey := str(_spec.get("date_key", ""))
	var t_code := str(_spec.get("trial_code", ""))
	var stage_id := str(_spec.get("stage_id", "stage_pine_cliff"))
	var stage_name := str(_spec.get("stage_name", "蜀山试剑台"))
	var mod: Dictionary = _spec.get("modifier", {}) as Dictionary
	var terrain := ScenicStage.STAGE_TERRAIN_MECHANICS.get(stage_id, {}) as Dictionary

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	outer_root.add_child(hdr)
	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.add_theme_constant_override("separation", 2)
	var h_lbl := _lbl("每日蜀山试剑帖 · 同种定榜", 20 if _last_narrow else 25, INK, true)
	h_lbl.name = "DailyTrialHeaderTitle"
	title_v.add_child(h_lbl)
	var d_badge := _lbl("试剑日期：%s ｜ 剑帖签号：%s ｜ 连破 %d 天 · 累计 %d 胜日" % [
		dkey,
		t_code,
		int(_progress.get("streak", 0)),
		int(_progress.get("cleared_days", 0)),
	], 12 if _last_narrow else 13, JADE, true)
	d_badge.name = "DailyTrialDateBadge"
	title_v.add_child(d_badge)
	hdr.add_child(title_v)
	hdr.add_child(_btn("合上 [Esc]", "CloseDailyTrialButton", func() -> void: closed.emit(), false))

	var body_scroll := ScrollContainer.new()
	body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer_root.add_child(body_scroll)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 10)
	body_scroll.add_child(root)

	var info_grid: BoxContainer = VBoxContainer.new() if _last_narrow else HBoxContainer.new()
	info_grid.add_theme_constant_override("separation", 10)
	root.add_child(info_grid)

	var st_card := PanelContainer.new()
	st_card.name = "DailyTrialStageCard"
	st_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_card.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 8, 12))
	info_grid.add_child(st_card)
	var st_v := VBoxContainer.new()
	st_v.add_theme_constant_override("separation", 4)
	st_card.add_child(st_v)
	st_v.add_child(_lbl("【今日名景战场】" + stage_name, 18, INK))
	st_v.add_child(_lbl("时辰天时：%s · %s ｜ 限 %d 回合决胜" % [
		str(_spec.get("hour", "申时")),
		str(_spec.get("weather_tag", "晴风清和")),
		int(_spec.get("round_limit", 4)),
	], 13, MUTED))
	if not terrain.is_empty():
		st_v.add_child(_lbl("地形玄机「%s」：%s" % [str(terrain.get("title", "")), str(terrain.get("short_rule", ""))], 15, JADE, true))

	var mod_card := PanelContainer.new()
	mod_card.name = "DailyTrialModifierCard"
	mod_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mod_card.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, CRIMSON, 1, 8, 12))
	info_grid.add_child(mod_card)
	var mod_v := VBoxContainer.new()
	mod_v.add_theme_constant_override("separation", 4)
	mod_card.add_child(mod_v)
	mod_v.add_child(_lbl("【今日试剑词条】" + str(mod.get("title", "流风回气")), 18, CRIMSON))
	mod_v.add_child(_lbl(str(mod.get("desc", "")), 15, INK, true))
	mod_v.add_child(_lbl("同行同门：%s ｜ 首破赏银：%d 钱文" % [
		str(_spec.get("companion_name", "沈听岚")),
		int(_spec.get("reward_silver", 110)),
	], 13, JADE))

	var squad_card := PanelContainer.new()
	squad_card.name = "DailyTrialEnemyPreview"
	squad_card.add_theme_stylebox_override("panel", _style_box(Color("#efe5d0"), Color("#b2955e"), 1, 8, 12))
	root.add_child(squad_card)
	var sq_v := VBoxContainer.new()
	sq_v.add_theme_constant_override("separation", 4)
	squad_card.add_child(sq_v)
	sq_v.add_child(_lbl("【今日守阵敌众】" + str(_spec.get("squad_title", "试剑守阵")), 17, INK))
	for eu: Variant in (_spec.get("enemies", []) as Array):
		if not (eu is Dictionary):
			continue
		var ed := eu as Dictionary
		var sh_n := int(ed.get("shield", 0))
		var ch_txt := " · 蓄势待破" if bool(ed.get("charging", false)) else ""
		sq_v.add_child(_lbl("· %s｜气血 %d｜剑罡护盾 %d%s" % [
			str(ed.get("name", "守卫")),
			int(ed.get("hp", 16)),
			sh_n,
			ch_txt,
		], 13, MUTED))

	var best_map: Dictionary = _progress.get("best_scores", {}) as Dictionary
	var today_rec: Dictionary = best_map.get(dkey, {}) as Dictionary
	var has_rec := not today_rec.is_empty()
	var share_txt := _last_share_text.strip_edges()
	if share_txt.is_empty() and has_rec:
		share_txt = str(today_rec.get("share_text", ""))

	var rec_card := PanelContainer.new()
	rec_card.name = "DailyTrialRecordBox"
	rec_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rec_card.add_theme_stylebox_override("panel", _style_box(PAPER_DONE if bool(today_rec.get("won", false)) else PAPER_CARD, JADE if bool(today_rec.get("won", false)) else GOLD, 1, 8, 12))
	root.add_child(rec_card)
	var rec_v := VBoxContainer.new()
	rec_v.add_theme_constant_override("separation", 6)
	rec_card.add_child(rec_v)
	if has_rec:
		rec_v.add_child(_lbl("今日最高战果：%s（%d 分 · %d 回合）" % [
			str(today_rec.get("grade", "甲")),
			int(today_rec.get("score", 0)),
			int(today_rec.get("rounds_used", 1)),
		], 16, JADE if bool(today_rec.get("won", false)) else CRIMSON))
	else:
		rec_v.add_child(_lbl("今日尚未登榜：胜出可计「速度 + 余血 + 侧背/破招/地利」总计试剑积分！", 16, MUTED, true))

	var preview_txt := share_txt if not share_txt.is_empty() else "【每日蜀山试剑帖 %s｜待试剑】%s · 词条「%s」" % [
		dkey,
		stage_name,
		str(mod.get("title", "")),
	]
	var share_lbl := _lbl(preview_txt, 15, INK, true)
	share_lbl.name = "DailyTrialSharePreview"
	rec_v.add_child(share_lbl)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 10)
	root.add_child(foot)

	var copy_btn := _btn("复制今日战报帖", "DailyTrialCopyShareBtn", func() -> void:
		DisplayServer.clipboard_set(preview_txt)
		share_lbl.text = "★ 已复制至剪贴板！\n" + preview_txt
	, false)
	copy_btn.custom_minimum_size = Vector2(168, 44)
	foot.add_child(copy_btn)

	var go_btn := _btn("再试今日试剑" if bool(today_rec.get("won", false)) else "开帖迎战", "DailyTrialLaunchBtn", func() -> void:
		launch_daily_requested.emit(dkey)
	, true)
	go_btn.custom_minimum_size = Vector2(168, 44)
	foot.add_child(go_btn)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		accept_event()
		closed.emit()
