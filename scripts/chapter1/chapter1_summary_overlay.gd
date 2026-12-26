extends PanelContainer

## Objective, non-graded "蜀山三日 · 首章小结" retrospective scroll overlay.
## Answers: "这三天，我把江砚秋养成了什么样？遇见了谁？留下了什么江湖见闻？"

signal continue_roaming
signal start_new_journey
signal start_ng_plus
signal enter_chapter2
signal enter_ending_gallery
signal open_jianxin_poster

const NgPlus := preload("res://scripts/chapter1/chapter1_ngplus.gd")

const INK := Color("#1e2521")
const MUTED := Color("#546058")
const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const PAPER_DEEP := Color(0.95, 0.93, 0.88, 0.84)
const BORDER := Color(0.60, 0.67, 0.63, 0.62)
const TEAL := Color("#1d5a48")

var _card: PanelContainer


func _init() -> void:
	name = "ThreeDaySummaryOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 45
	var backdrop := StyleBoxFlat.new()
	backdrop.bg_color = Color(0.16, 0.19, 0.17, 0.36)
	add_theme_stylebox_override("panel", backdrop)


func present(summary: Dictionary) -> void:
	for child: Node in get_children():
		child.queue_free()

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.name = "SummaryCard"
	_card = card
	card.custom_minimum_size = Vector2(860, 560)
	if not resized.is_connected(_apply_responsive_card):
		resized.connect(_apply_responsive_card)
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER
	style.border_color = BORDER
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 30
	style.content_margin_right = 30
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	card.add_theme_stylebox_override("panel", style)
	center.add_child(card)

	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	card.add_child(body)

	var heading := Label.new()
	heading.text = "蜀山三日 · 首章小结"
	heading.add_theme_font_size_override("font_size", 30)
	heading.add_theme_color_override("font_color", INK)
	body.add_child(heading)

	var sub := Label.new()
	sub.text = "行至第 %d 日 · 没有好坏之分，只记下你走过的蜀山与集镇。" % int(summary.get("day", 3))
	sub.add_theme_font_size_override("font_size", 18)
	sub.add_theme_color_override("font_color", MUTED)
	body.add_child(sub)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	# 1. Growth & Actions
	var stats: Dictionary = summary.get("stats", {})
	var swords: Array = summary.get("learned_swords", [])
	var sword_str := "、".join(swords) if not swords.is_empty() else "尚未修习新剑式"
	_add_section(content, "三日修行与行止", [
		"修为 %d · 剑术 %d · 理解 %d · 余下精力 %d" % [
			int(stats.get("cultivation", 0)),
			int(stats.get("sword", 0)),
			int(stats.get("understanding", 0)),
			int(stats.get("energy", 0)),
		],
		"练剑 %d 次（%s） · 次日晨课：%s" % [int(summary.get("total_sword", 0)), sword_str, str(summary.get("morning_lesson", "未学"))],
		"山门闲逛与偶遇 %d 次 · 下山入镇 %d 次 · 歇息调养 %d 次" % [
			int(summary.get("gate_strolls", 0)),
			int(summary.get("town_trips", 0)),
			int(summary.get("rests", 0)),
		],
	])

	# 2. Mountain Encounters & Companions
	_add_section(content, "山中所遇与同门", summary.get("encounters", []))

	# 3. Town Affairs & Consequences
	_add_section(content, "山下集镇与江湖见闻", summary.get("town_outcomes", []))
	var ending: Dictionary = summary.get("ending", {})
	if not ending.is_empty():
		_add_section(content, "江湖情义 · " + str(ending.get("title", "")), [str(ending.get("line", ""))])
	var ch2 := NgPlus.chapter2_epilogue(summary)
	_add_section(content, str(ch2.get("title", "第二章预告 · 出蜀入江湖")), ch2.get("routes", []))

	# Footer actions (2-row responsive split so 5 buttons never overflow 1024px viewports)
	var footer := VBoxContainer.new()
	footer.name = "SummaryFooterBox"
	footer.add_theme_constant_override("separation", 8)
	body.add_child(footer)

	var primary_row := HBoxContainer.new()
	primary_row.add_theme_constant_override("separation", 10)
	footer.add_child(primary_row)

	var secondary_row := HBoxContainer.new()
	secondary_row.add_theme_constant_override("separation", 10)
	footer.add_child(secondary_row)

	var ch2_btn := Button.new()
	ch2_btn.name = "SummaryEnterChapter2"
	ch2_btn.text = "◆ 出蜀入江湖（第二章）"
	ch2_btn.custom_minimum_size = Vector2(0, 42)
	ch2_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch2_btn.pressed.connect(func() -> void: enter_chapter2.emit())
	_style_button(ch2_btn, true)
	primary_row.add_child(ch2_btn)

	var end_btn := Button.new()
	end_btn.name = "SummaryEnterEndingGallery"
	end_btn.text = "★ 下山茶话与结局画卷"
	end_btn.custom_minimum_size = Vector2(0, 42)
	end_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	end_btn.pressed.connect(func() -> void: enter_ending_gallery.emit())
	_style_button(end_btn, true)
	primary_row.add_child(end_btn)

	var ng_btn := Button.new()
	ng_btn.name = "SummaryStartNgPlus"
	ng_btn.text = "★ 传承开启二周目"
	ng_btn.custom_minimum_size = Vector2(0, 42)
	ng_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ng_btn.pressed.connect(func() -> void: start_ng_plus.emit())
	_style_button(ng_btn, true)
	primary_row.add_child(ng_btn)

	var stay_btn := Button.new()
	stay_btn.name = "SummaryContinueRoaming"
	stay_btn.text = "留在山中继续漫游"
	stay_btn.custom_minimum_size = Vector2(0, 38)
	stay_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stay_btn.pressed.connect(func() -> void: continue_roaming.emit())
	_style_button(stay_btn, true)
	secondary_row.add_child(stay_btn)

	var poster_btn := Button.new()
	poster_btn.name = "SummaryOpenJianxinPoster"
	poster_btn.text = "★ 剑心判词签"
	poster_btn.custom_minimum_size = Vector2(0, 38)
	poster_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	poster_btn.pressed.connect(func() -> void: open_jianxin_poster.emit())
	_style_button(poster_btn, false)
	secondary_row.add_child(poster_btn)

	var restart_btn := Button.new()
	restart_btn.name = "SummaryRestartChapter"
	restart_btn.text = "重开首章（尝试另一条路线）"
	restart_btn.custom_minimum_size = Vector2(0, 38)
	restart_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	restart_btn.pressed.connect(func() -> void: start_new_journey.emit())
	_style_button(restart_btn, false)
	secondary_row.add_child(restart_btn)

	call_deferred("_apply_responsive_card")


func _apply_responsive_card() -> void:
	if not is_instance_valid(_card):
		return
	var vp := size if (size.x > 0.0 and size.y > 0.0) else (get_viewport_rect().size if is_inside_tree() else Vector2.ZERO)
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	_card.custom_minimum_size = Vector2(minf(860.0, vp.x - 40.0), minf(600.0, vp.y - 40.0))


func _add_section(parent: VBoxContainer, title: String, lines: Array) -> void:
	var box := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = PAPER_DEEP
	s.border_color = BORDER
	s.set_border_width_all(1)
	s.set_corner_radius_all(6)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	box.add_theme_stylebox_override("panel", s)
	parent.add_child(box)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	box.add_child(col)

	var h := Label.new()
	h.text = title
	h.add_theme_font_size_override("font_size", 19)
	h.add_theme_color_override("font_color", TEAL)
	col.add_child(h)

	for line: Variant in lines:
		var lbl := Label.new()
		lbl.text = "· " + str(line)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 18)
		lbl.add_theme_color_override("font_color", INK)
		col.add_child(lbl)


func _style_button(button: Button, primary: bool) -> void:
	button.focus_mode = Control.FOCUS_ALL
	var bg := TEAL if primary else PAPER_DEEP
	var fg := PAPER if primary else INK
	for st: String in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg.darkened(0.08) if st == "hover" else (bg.darkened(0.15) if st == "pressed" else bg)
		sb.border_color = TEAL if primary else BORDER
		sb.set_border_width_all(2 if st == "focus" else 1)
		sb.set_corner_radius_all(5)
		button.add_theme_stylebox_override(st, sb)
	for color_key: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(color_key, fg)
