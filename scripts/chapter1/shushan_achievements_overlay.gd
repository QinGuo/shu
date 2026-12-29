extends PanelContainer
class_name ShushanAchievementsOverlay

## 宋纸「蜀山功业碑 · 江湖名录」里程碑展示界面

signal title_equipped(title_label: String)
signal ngplus_start_requested
signal secret_trial_requested
signal closed

const Director := preload("res://scripts/chapter1/shushan_achievements_director.gd")
const NgPlus := preload("res://scripts/chapter1/chapter1_ngplus.gd")

const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const PAPER_CARD := Color(0.98, 0.96, 0.92, 0.78)
const PAPER_DONE := Color(0.89, 0.95, 0.91, 0.84)
const INK := Color("#1e2521")
const MUTED := Color("#546058")
const JADE := Color("#1d5a48")
const GOLD := Color("#c49746")

var _eval: Dictionary = {}
var _last_state: Dictionary = {}
var _last_free: bool = true
var _save_path: String = Director.SAVE_PATH
var _legacy_path: String = NgPlus.LEGACY_PATH
var _frame: PanelContainer
var _grid: GridContainer


func _init() -> void:
	name = "ShushanAchievementsOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1350
	var bd := StyleBoxFlat.new()
	bd.bg_color = Color(0.16, 0.19, 0.17, 0.36)
	add_theme_stylebox_override("panel", bd)


func _ready() -> void:
	if not resized.is_connected(_sync_responsive_size):
		resized.connect(_sync_responsive_size)


func _sync_responsive_size() -> void:
	if not is_instance_valid(_frame):
		return
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2.ZERO
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = size if (size.x > 0.0 and size.y > 0.0) else Vector2(1440.0, 900.0)
	_frame.custom_minimum_size = Vector2(minf(980.0, maxf(320.0, vp.x - 24.0)), minf(700.0, maxf(300.0, vp.y - 24.0)))
	if is_instance_valid(_grid):
		_grid.columns = 1 if vp.x < 680.0 else 2


func present(state: Dictionary = {}, free_practice := true, theme_res: Theme = null, save_path := Director.SAVE_PATH, legacy_path := NgPlus.LEGACY_PATH) -> void:
	if theme_res != null:
		theme = theme_res
	_last_state = state
	_last_free = free_practice
	_save_path = save_path
	_legacy_path = legacy_path
	_eval = Director.evaluate_all(state, free_practice, save_path)
	_rebuild()


func _style_box(bg: Color, border: Color, bw := 1, rad := 7, pad := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(rad)
	s.set_content_margin_all(pad)
	return s


func _lbl(txt: String, fs: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _rebuild() -> void:
	for ch: Node in get_children():
		ch.queue_free()

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	_frame = frame
	frame.name = "AchievementCard"
	frame.add_theme_stylebox_override("panel", _style_box(PAPER, Color(0.68, 0.63, 0.50, 0.74), 1, 12, 18))
	center.add_child(frame)
	_sync_responsive_size()

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	frame.add_child(root)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root.add_child(hdr)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_theme_constant_override("separation", 2)
	tv.add_child(_lbl("蜀山功业碑 · 江湖名录", 24, INK))
	var un_n := int(_eval.get("unlocked_count", 0))
	var tot_n := int(_eval.get("total", 10))
	var st_d: Dictionary = _eval.get("stats", {}) as Dictionary
	var eq_title := str(_eval.get("equipped_title", ""))
	var three_star_n := Director.total_three_star_battles(_save_path)
	var plbl := _lbl("已成名录 %d / %d ｜ 累计胜出 %d 场 · 破招 %d 次 · 速胜 %d 次 · 侠道满星 %d 阵" % [
		un_n, tot_n, int(st_d.get("wins", 0)), int(st_d.get("total_breaks", 0)), int(st_d.get("swift_wins", 0)), three_star_n,
	], 13, JADE, true)
	plbl.name = "AchProgressLabel"
	tv.add_child(plbl)
	var eq_lbl := _lbl(
		("当前佩戴称号：「%s」（展示于封面、人物名片与回合横幅）" % eq_title) if not eq_title.is_empty() else "当前佩戴称号：未佩戴（达成成就立碑后可点右下按钮佩戴）",
		12, Color("#8a392c") if not eq_title.is_empty() else MUTED
	)
	eq_lbl.name = "EquippedTitleStatusLabel"
	tv.add_child(eq_lbl)
	hdr.add_child(tv)

	var ng_btn := Button.new()
	ng_btn.name = "AchNgPlusStartBtn"
	ng_btn.text = "★ 传承二周目开新局"
	ng_btn.custom_minimum_size = Vector2(166, 36)
	ng_btn.add_theme_stylebox_override("normal", _style_box(Color(0.97, 0.90, 0.88, 0.86), Color(0.77, 0.41, 0.34, 0.70), 1, 8, 8))
	ng_btn.add_theme_stylebox_override("hover", _style_box(Color(0.98, 0.85, 0.82, 0.94), Color(0.77, 0.41, 0.34, 0.82), 1, 8, 8))
	ng_btn.add_theme_color_override("font_color", Color("#8c2d20"))
	ng_btn.add_theme_color_override("font_hover_color", Color("#6b1e14"))
	ng_btn.pressed.connect(func() -> void: ngplus_start_requested.emit())
	hdr.add_child(ng_btn)

	var sec_btn := Button.new()
	sec_btn.name = "AchSecretTrialBtn"
	sec_btn.text = "◆ 二周目隐境 · 问鼎剑心"
	sec_btn.custom_minimum_size = Vector2(186, 36)
	sec_btn.add_theme_stylebox_override("normal", _style_box(Color(0.86, 0.94, 0.90, 0.88), Color(0.38, 0.59, 0.51, 0.76), 1, 8, 8))
	sec_btn.add_theme_stylebox_override("hover", _style_box(Color(0.80, 0.91, 0.86, 0.95), Color(0.38, 0.59, 0.51, 0.86), 1, 8, 8))
	sec_btn.add_theme_color_override("font_color", Color("#143d30"))
	sec_btn.add_theme_color_override("font_hover_color", Color("#0d2c22"))
	sec_btn.pressed.connect(func() -> void: secret_trial_requested.emit())
	hdr.add_child(sec_btn)

	var close_b := Button.new()
	close_b.name = "CloseAchButton"
	close_b.text = "合上 [Esc]"
	close_b.custom_minimum_size = Vector2(104, 36)
	close_b.add_theme_stylebox_override("normal", _style_box(Color(0.97, 0.95, 0.91, 0.82), Color(0.58, 0.66, 0.62, 0.62), 1, 8, 7))
	close_b.add_theme_stylebox_override("hover", _style_box(Color(0.91, 0.96, 0.93, 0.90), Color(0.40, 0.60, 0.52, 0.74), 1, 8, 7))
	close_b.add_theme_color_override("font_color", INK)
	close_b.add_theme_color_override("font_hover_color", INK)
	close_b.pressed.connect(func() -> void: closed.emit())
	hdr.add_child(close_b)

	var ng_strip := PanelContainer.new()
	ng_strip.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 6, 8))
	root.add_child(ng_strip)
	var ng_prev := NgPlus.build_inheritance_preview(_legacy_path)
	var ng_lbl := _lbl(str(ng_prev.get("summary_line", "")), 14, JADE if bool(ng_prev.get("has_any", false)) else MUTED, true)
	ng_lbl.name = "NgPlusPreviewLabel"
	ng_strip.add_child(ng_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	var grid := GridContainer.new()
	_grid = grid
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)
	_sync_responsive_size()

	for it_v: Variant in (_eval.get("items", []) as Array):
		var it: Dictionary = it_v as Dictionary
		var aid := str(it.get("id", ""))
		var ok := bool(it.get("unlocked", false))
		var is_eq := bool(it.get("equipped", false))
		var card := PanelContainer.new()
		card.name = "AchItem_" + aid
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _style_box(PAPER_DONE if ok else PAPER_CARD, GOLD if is_eq else (JADE if ok else Color("#b6a481")), 2 if is_eq else 1, 7, 12))
		grid.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		card.add_child(cv)
		var top_r := HBoxContainer.new()
		cv.add_child(top_r)
		var tl := _lbl(("★ " if ok else "◇ ") + str(it.get("title", "")), 18, JADE if ok else INK)
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_r.add_child(tl)
		top_r.add_child(_lbl("已佩戴" if is_eq else ("已立碑" if ok else "未达成"), 14, Color("#8a392c") if is_eq else (JADE if ok else MUTED)))
		cv.add_child(_lbl(str(it.get("desc", "")), 15, INK if ok else MUTED, true))
		var foot_r := HBoxContainer.new()
		foot_r.add_theme_constant_override("separation", 8)
		cv.add_child(foot_r)
		var rw_lbl := _lbl(str(it.get("reward", "")), 14, Color("#8a392c") if ok else MUTED)
		rw_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		foot_r.add_child(rw_lbl)
		var prog_txt := str(it.get("progress_text", ""))
		if not ok and not prog_txt.is_empty():
			var pr_lbl := _lbl(prog_txt, 13, JADE)
			pr_lbl.name = "AchProgress_" + aid
			foot_r.add_child(pr_lbl)
		if ok:
			var eq_btn := Button.new()
			eq_btn.name = "EquipTitleBtn_" + aid
			eq_btn.text = "★ 卸下称号" if is_eq else "佩戴此称号"
			eq_btn.custom_minimum_size = Vector2(96, 26)
			eq_btn.add_theme_font_size_override("font_size", 13)
			eq_btn.add_theme_stylebox_override("normal", _style_box(Color(0.97, 0.90, 0.88, 0.86) if is_eq else Color(0.86, 0.94, 0.90, 0.88), Color(0.77, 0.41, 0.34, 0.70) if is_eq else Color(0.38, 0.59, 0.51, 0.76), 1, 6, 4))
			eq_btn.add_theme_stylebox_override("hover", _style_box(Color(0.98, 0.85, 0.82, 0.94) if is_eq else Color(0.80, 0.91, 0.86, 0.95), GOLD, 1, 6, 4))
			var eq_fg := Color("#8c2d20") if is_eq else Color("#143d30")
			eq_btn.add_theme_color_override("font_color", eq_fg)
			eq_btn.add_theme_color_override("font_hover_color", eq_fg)
			eq_btn.pressed.connect(func() -> void:
				var res := Director.equip_title("" if is_eq else aid, _save_path)
				title_equipped.emit(str(res.get("title", "")))
				_eval = Director.evaluate_all(_last_state, _last_free, _save_path)
				_rebuild()
			)
			foot_r.add_child(eq_btn)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		accept_event()
		closed.emit()
