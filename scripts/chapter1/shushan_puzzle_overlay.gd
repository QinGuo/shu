extends PanelContainer
class_name ShushanPuzzleOverlay

## 「蜀山残局谱 · 五局定格战棋」选关界面

signal launch_puzzle_requested(puzzle_id: String)
signal closed

const Director := preload("res://scripts/chapter1/shushan_puzzle_director.gd")

const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const PAPER_CARD := Color(0.98, 0.96, 0.92, 0.80)
const PAPER_DONE := Color(0.89, 0.95, 0.91, 0.84)
const INK := Color("#1e2521")
const MUTED := Color("#546058")
const JADE := Color("#1d5a48")
const CRIMSON := Color("#943023")
const GOLD := Color("#c49746")

var _progress: Dictionary = {}
var _frame: PanelContainer


func _init() -> void:
	name = "ShushanPuzzleOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1355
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
	_frame.custom_minimum_size = Vector2(minf(980.0, maxf(320.0, vp.x - 16.0)), minf(700.0, maxf(340.0, vp.y - 16.0)))


func present(progress: Dictionary, theme_res: Theme = null) -> void:
	_progress = progress.duplicate(true)
	if theme_res != null:
		theme = theme_res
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


func _btn(txt: String, nm: String, cb: Callable, primary := false) -> Button:
	var b := Button.new()
	b.name = nm
	b.text = txt
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", 16)
	var bg := JADE if primary else PAPER_CARD
	var br := GOLD if primary else Color("#9e8a66")
	b.add_theme_stylebox_override("normal", _style_box(bg, br, 1, 5, 8))
	b.add_theme_stylebox_override("hover", _style_box(bg.lightened(0.08), GOLD, 2, 5, 8))
	b.add_theme_color_override("font_color", Color("#fff9ea") if primary else INK)
	b.add_theme_color_override("font_hover_color", Color("#fff9ea") if primary else INK)
	b.pressed.connect(cb)
	return b


func _rebuild() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	frame.name = "PuzzleCard"
	_frame = frame
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2.ZERO
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = size if (size.x > 0.0 and size.y > 0.0) else Vector2(1440.0, 900.0)
	var narrow := (vp.x > 0.0 and vp.x < 720.0)
	frame.custom_minimum_size = Vector2(minf(980.0, maxf(320.0, vp.x - 16.0)), minf(700.0, maxf(340.0, vp.y - 16.0)))
	frame.add_theme_stylebox_override("panel", _style_box(PAPER, GOLD, 2, 10, 12 if narrow else 18))
	center.add_child(frame)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	frame.add_child(root)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root.add_child(hdr)
	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.add_theme_constant_override("separation", 2)
	title_v.add_child(_lbl("蜀山残局谱 · 十六局定格战棋", 25, INK))
	var cleared_n := Director.cleared_count(_progress)
	var prog_lbl := _lbl("已破残局 %d / %d 局 ｜ 限回合巧用破蓄碎盾、地形玄机与二阶合击破阵" % [cleared_n, Director.PUZZLES.size()], 15, JADE)
	prog_lbl.name = "PuzzleProgressLabel"
	title_v.add_child(prog_lbl)
	hdr.add_child(title_v)
	hdr.add_child(_btn("合上 [Esc]", "ClosePuzzleOverlayButton", func() -> void: closed.emit(), false))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)

	var cleared_map: Dictionary = _progress.get("cleared", {}) as Dictionary
	for spec: Dictionary in Director.PUZZLES:
		var pid := str(spec.get("id", ""))
		var best_r := int(cleared_map.get(pid, 0))
		var is_done := best_r > 0
		var r_lim := int(spec.get("round_limit", 3))
		var reward := int(spec.get("reward_silver", 80))

		var card := PanelContainer.new()
		card.name = "PuzzleItem_" + pid
		card.add_theme_stylebox_override("panel", _style_box(PAPER_DONE if is_done else PAPER_CARD, JADE if is_done else GOLD, 1, 7, 12))
		list.add_child(card)

		var row: BoxContainer = VBoxContainer.new() if narrow else HBoxContainer.new()
		row.add_theme_constant_override("separation", 10 if narrow else 12)
		card.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 3)
		row.add_child(info)

		var top_line := "%s  ｜  %s  ｜  限 %d 回合" % [str(spec.get("title", "")), str(spec.get("stage_name", "")), r_lim]
		info.add_child(_lbl(top_line, 18, INK))
		info.add_child(_lbl("破局要诀：%s" % str(spec.get("hint", "")), 15, CRIMSON if not is_done else JADE, true))
		var rec_line := ("★ 已破局 · 最快 %d 回合" % best_r) if is_done else ("未破局 · 首破赏 %d 钱文" % reward)
		info.add_child(_lbl(rec_line, 14, MUTED))

		var btn := _btn("再试此局" if is_done else "开启残局", "PuzzleLaunchBtn_" + pid, func() -> void:
			launch_puzzle_requested.emit(pid)
		, not is_done)
		btn.custom_minimum_size = Vector2(126, 44)
		row.add_child(btn)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		accept_event()
		closed.emit()
