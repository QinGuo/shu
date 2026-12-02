extends Control

const PORTRAIT := preload("res://assets/art/tinglan/back-mountain.webp")

var speaker := ""
var illustration: Texture2D
var in_foreground := false
var _line: Label
var _row: HBoxContainer


func _ready() -> void:
	var illustrated := illustration != null
	var foreground := in_foreground and illustrated
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = 18
	offset_right = 602 if illustrated else 482
	offset_top = -222 if illustrated else -128
	offset_bottom = -14
	if foreground:
		set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		offset_left = 2
		offset_right = -2
		offset_top = -218
		offset_bottom = -2
		_add_foreground_shade()

	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	if illustrated:
		panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		panel.offset_left = 88
		panel.offset_top = -114
		if foreground:
			panel.offset_left = 196
			panel.offset_right = -25
			panel.offset_top = -91
	else:
		panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("#192925f5")
	paper.border_color = Color("#828a6e")
	paper.set_border_width_all(1)
	paper.border_width_left = 3
	paper.set_corner_radius_all(4)
	paper.content_margin_left = 111 if illustrated else 9
	paper.content_margin_right = 14
	paper.content_margin_top = 7
	paper.content_margin_bottom = 7
	paper.shadow_color = Color("#0a160e99")
	paper.shadow_size = 4
	if foreground:
		paper.bg_color = Color.TRANSPARENT
		paper.border_color = Color("#b69c6ba6")
		paper.set_border_width_all(0)
		paper.border_width_top = 1
		paper.set_corner_radius_all(0)
		paper.content_margin_left = 18
		paper.shadow_size = 0
	panel.add_theme_stylebox_override("panel", paper)

	_row = HBoxContainer.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override("separation", 13)
	panel.add_child(_row)
	var portrait := TextureRect.new()
	portrait.name = "CourtSpeakerPortrait"
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if illustrated:
		portrait.texture = illustration
		add_child(portrait)
		portrait.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		portrait.offset_top = -204
		portrait.offset_right = 190
		if foreground:
			portrait.offset_left = 19
			portrait.offset_top = -217
			portrait.offset_right = 224
	else:
		var bust := AtlasTexture.new()
		bust.atlas = PORTRAIT
		bust.region = Rect2(135, 0, 515, 624)
		bust.filter_clip = true
		portrait.texture = bust
		portrait.custom_minimum_size = Vector2(85, 97)
		_row.add_child(portrait)

	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 4)
	_row.add_child(words)
	var name_label := _label(speaker, 19, Color("#b4dfcc"))
	words.add_child(name_label)
	_line = _label("", 21, Color("#f1e8d2"))
	_line.name = "CourtSpeechLine"
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(_line)


func add_action(action: Button) -> void:
	action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_row.add_child(action)


func _add_foreground_shade() -> void:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.47, 1.0])
	fade.colors = PackedColorArray([Color("#141c1700"), Color("#141c17b3"), Color("#101814fa")])
	var ramp := GradientTexture2D.new()
	ramp.gradient = fade
	ramp.width = 2
	ramp.height = 128
	ramp.fill_to = Vector2(0, 1)
	var shade := TextureRect.new()
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.texture = ramp
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	shade.offset_top = -142


func set_line(line: String) -> void:
	_line.text = line
	visible = not line.is_empty()


func _label(text: String, point_size: int, ink: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", ink)
	label.add_theme_font_size_override("font_size", point_size)
	return label
