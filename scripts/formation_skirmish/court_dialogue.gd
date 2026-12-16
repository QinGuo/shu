extends Control

const SPEAKER_BUSTS := {
	"jiang_smile": "res://assets/art/chapter1_cast/busts/jiang_smile.webp",
	"jiang_fierce": "res://assets/art/chapter1_cast/busts/jiang_fierce.webp",
	"jiang_worried": "res://assets/art/chapter1_cast/busts/jiang_worried.webp",
	"tinglan_smile": "res://assets/art/chapter1_cast/busts/tinglan_smile.webp",
	"tinglan_fierce": "res://assets/art/chapter1_cast/busts/tinglan_fierce.webp",
	"tinglan_worried": "res://assets/art/chapter1_cast/busts/tinglan_worried.webp",
	"xiaotang_smile": "res://assets/art/chapter1_cast/busts/xiaotang_smile.webp",
	"xiaotang_fierce": "res://assets/art/chapter1_cast/busts/xiaotang_fierce.webp",
	"xiaotang_worried": "res://assets/art/chapter1_cast/busts/xiaotang_worried.webp",
	"yunzhou_smile": "res://assets/art/chapter1_cast/busts/yunzhou_smile.webp",
	"yunzhou_fierce": "res://assets/art/chapter1_cast/busts/yunzhou_fierce.webp",
	"yunzhou_worried": "res://assets/art/chapter1_cast/busts/yunzhou_worried.webp",
}

var speaker := ""
var illustration: Texture2D
var in_foreground := false
var _line: Label
var _row: HBoxContainer
var _name_label: Label
var _portrait_rect: TextureRect


func _speaker_bust_texture(spk_name: String, line_txt: String) -> Texture2D:
	var s := spk_name.strip_edges()
	var cid := "tinglan"
	if "江" in s or "砚秋" in s:
		cid = "jiang"
	elif "小棠" in s or "唐" in s:
		cid = "xiaotang"
	elif "云舟" in s or "顾" in s:
		cid = "yunzhou"
	var mood := "smile"
	if "小心" in line_txt or "危" in line_txt or "伤" in line_txt or "退" in line_txt:
		mood = "worried"
	elif "！" in line_txt or "剑" in line_txt or "破" in line_txt or "招" in line_txt or "阵" in line_txt:
		mood = "fierce"
	var p := str(SPEAKER_BUSTS.get("%s_%s" % [cid, mood], SPEAKER_BUSTS["tinglan_smile"]))
	if ResourceLoader.exists(p):
		return load(p) as Texture2D
	return null


## Swap the speaking companion (name + portrait) after the dialogue was built.
func set_speaker(new_speaker: String, new_portrait: Texture2D = null) -> void:
	speaker = new_speaker
	if is_instance_valid(_name_label):
		_name_label.text = new_speaker
	if new_portrait != null:
		illustration = new_portrait
		if is_instance_valid(_portrait_rect):
			_portrait_rect.texture = new_portrait
	elif is_instance_valid(_portrait_rect):
		var line_txt := _line.text if is_instance_valid(_line) else ""
		var bust_tex := _speaker_bust_texture(new_speaker, line_txt)
		if bust_tex != null:
			_portrait_rect.texture = bust_tex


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
	paper.bg_color = Color(0.97, 0.95, 0.91, 0.86)
	paper.border_color = Color(0.54, 0.66, 0.60, 0.72)
	paper.set_border_width_all(1)
	paper.border_width_left = 3
	paper.set_corner_radius_all(10)
	paper.content_margin_left = 111 if illustrated else 9
	paper.content_margin_right = 14
	paper.content_margin_top = 7
	paper.content_margin_bottom = 7
	paper.shadow_color = Color(0.10, 0.14, 0.12, 0.14)
	paper.shadow_size = 3
	if foreground:
		paper.bg_color = Color.TRANSPARENT
		paper.border_color = Color(0.54, 0.66, 0.60, 0.65)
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
		portrait.texture = _speaker_bust_texture(speaker, "")
		portrait.custom_minimum_size = Vector2(94, 94)
		_row.add_child(portrait)

	var words := VBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 4)
	_row.add_child(words)
	var name_label := _label(speaker, 19, Color("#18503f"))
	name_label.name = "CourtSpeakerName"
	_name_label = name_label
	_portrait_rect = portrait
	words.add_child(name_label)
	_line = _label("", 21, Color("#1e2521"))
	_line.name = "CourtSpeechLine"
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(_line)


func add_action(action: Button) -> void:
	action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_row.add_child(action)


func _add_foreground_shade() -> void:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.47, 1.0])
	fade.colors = PackedColorArray([Color(0.96, 0.94, 0.90, 0.0), Color(0.96, 0.94, 0.90, 0.72), Color(0.96, 0.94, 0.90, 0.92)])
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
	if illustration == null and is_instance_valid(_portrait_rect):
		var bust_tex := _speaker_bust_texture(speaker, line)
		if bust_tex != null:
			_portrait_rect.texture = bust_tex


func _label(text: String, point_size: int, ink: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", ink)
	label.add_theme_font_size_override("font_size", point_size)
	return label
