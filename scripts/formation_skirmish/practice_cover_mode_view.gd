extends "res://scripts/formation_skirmish/first_town_handoff_mode_view.gd"

const PRACTICE_CARDS := [
	["OpenDuelPractice", "剑坪试招", "辨剑距，试进身与守位", preload("res://assets/art/practice_cover/sword-court.webp")],
	["OpenFormationSkirmish", "木人演阵", "一人破栅，一人绕行", preload("res://assets/art/practice_cover/pine-courtyard.webp")],
	["OpenBridgePractice", "石桥演练", "截住拦路客，护药过桥", preload("res://assets/art/practice_cover/stone-bridge.webp")],
	["OpenTrialPractice", "竹径守篓", "试剑式，比较迎敌与守篓", preload("res://assets/art/practice_cover/bamboo-path.webp")],
]
const BATTLEFIELD_HINTS := {
	"OpenDuelPractice": "试剑距、守势与击退",
	"OpenFormationSkirmish": "分头破栅，避开冲阵",
	"OpenBridgePractice": "截住来路，护药过桥",
	"OpenTrialPractice": "绕过山石，守住药篓",
}

@export var use_battlefield_cover := false
@export var wrap_receipt_actions := false


func _build_phase_panel() -> PanelContainer:
	var panel := super._build_phase_panel()
	if not wrap_receipt_actions:
		return panel
	var finish := panel.find_child("ResultContinueButton", true, false) as Button
	if finish == null:
		return panel
	finish.focus_mode = Control.FOCUS_ALL
	var row := finish.get_parent() as HBoxContainer
	if row == null or row.get_child_count() < 2:
		return panel
	var body := row.get_parent()
	var flow := HFlowContainer.new()
	flow.name = "ReceiptActions"
	flow.add_theme_constant_override("h_separation", row.get_theme_constant("separation"))
	flow.add_theme_constant_override("v_separation", 6)
	body.add_child(flow)
	body.move_child(flow, row.get_index())
	# Move the original buttons after every receipt extension has supplied its actions.
	for child: Node in row.get_children():
		child.reparent(flow, false)
	body.remove_child(row)
	row.queue_free()
	return panel


func _build_chapter_actions(pack: Dictionary) -> PanelContainer:
	var panel := super._build_chapter_actions(pack)
	if pack.get("id") != CHAPTER_PACK:
		return panel
	panel.custom_minimum_size.x = 504
	var actions := panel.get_child(0) as VBoxContainer
	actions.add_theme_constant_override("separation", 9)
	var chapter_copy := actions.get_child(1) as Label
	chapter_copy.text = "向叶知闲请教，再去后山练剑。\n赶在药铺收簿前下山，可帮苏阿禾验货。"
	chapter_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var space := actions.get_child(2) as Control

	var primary := actions.get_node("PackStartButton_0") as Button
	var resume := actions.get_node_or_null("PackContinueButton_0") as Button
	var chapter_actions := HBoxContainer.new()
	chapter_actions.add_theme_constant_override("separation", 9)
	actions.add_child(chapter_actions)
	actions.move_child(chapter_actions, resume.get_index() if resume != null else primary.get_index())
	if resume != null:
		resume.reparent(chapter_actions, false)
		resume.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	primary.reparent(chapter_actions, false)
	primary.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var duel := actions.find_child("OpenDuelPractice", true, false) as Button
	var practice := duel.get_parent() as GridContainer
	practice.name = "PracticeCoverCards"
	practice.add_theme_constant_override("h_separation", 10)
	practice.add_theme_constant_override("v_separation", 9)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 8)
	var title := _make_label("战场演练", 22, INK, false, "PracticeCoverTitle")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	var scope := _make_label("免费 · 进度独立", 15, TEAL, false)
	scope.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.add_child(scope)
	actions.add_child(heading)
	actions.move_child(heading, practice.get_index())
	actions.move_child(space, heading.get_index() - 1)
	for card: Array in PRACTICE_CARDS:
		var button := practice.get_node(card[0]) as Button
		var image: Texture2D = card[3]
		var hint: String = card[2]
		if use_battlefield_cover:
			image = load("res://assets/art/battlefield_cover/" + image.resource_path.get_file()) as Texture2D
			hint = BATTLEFIELD_HINTS[card[0]]
		_style_practice_card(button, card[1], hint, image)

	var catalog := actions.get_node_or_null("FirstChapterCatalog") as Button
	if catalog != null:
		actions.move_child(catalog, -1)
	return panel


func _style_practice_card(button: Button, title: String, hint: String, thumbnail: Texture2D) -> void:
	button.text = ""
	button.accessibility_name = title
	button.accessibility_description = hint
	button.tooltip_text = hint
	var thumbnail_height := 120 if use_battlefield_cover else 82
	button.custom_minimum_size = Vector2(194, 131 if button.disabled else thumbnail_height + 69)
	button.add_theme_stylebox_override("normal", _panel_style(PAPER_DEEP, BORDER, 6, 1))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#e9dfc9"), TEAL, 6, 1))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#d8c8aa"), TEAL, 6, 1))
	button.add_theme_stylebox_override("focus", _panel_style(Color.TRANSPARENT, TEAL, 6, 2))
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	content.add_theme_constant_override("separation", 2)
	var art := TextureRect.new()
	art.texture = thumbnail
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.custom_minimum_size.y = 62 if button.disabled else thumbnail_height
	content.add_child(art)
	content.add_child(_make_label(title, 20, INK, false))
	content.add_child(_make_label(hint, 15, TEAL, false))
	if button.disabled:
		content.modulate.a = 0.53
