extends Control
## One local draft; the host owns persistence. Cancel never mutates the host.
signal applied(people: Array)
signal closed
const Motion = preload("res://addons/cultivation_mode/town_npc_motion.gd")
var people: Array = []
var selected := 0
var texture_provider: Callable
var apply_text := "应用到草稿"
var commit: Callable
var playing := true
var elapsed := 0.0
var dirty := false
var roster: ItemList
var mode: OptionButton
var speed: HSlider
var amount: HSlider
var playback: Button
var timeline: HSlider
var status: Label
var views: Array[TextureRect] = []
var _loading := false
var _ui_scale := 1.0
var _discard: ConfirmationDialog

func _ready() -> void:
	name = "NpcMotionEditor"
	_ui_scale = clampf(get_viewport_rect().size.x / 1152.0, 1.0, 1.5)
	theme = _make_motion_theme(theme.default_font)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cover := ColorRect.new()
	cover.color = Color("#e4ddc8")
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cover)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge: String in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_" + edge, 24)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := _label("人物动态", 28)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	header.add_child(_button(apply_text, "ApplyMotion", _apply))
	header.add_child(_button("取消", "CancelMotion", request_close))
	column.add_child(_label("四向待机预览 · 呼吸与轻摆", 17))
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 20)
	column.add_child(body)
	roster = ItemList.new()
	roster.name = "MotionRoster"
	roster.custom_minimum_size.x = 155 * _ui_scale
	for p: Dictionary in people: roster.add_item(str(p.name))
	roster.item_selected.connect(_select)
	body.add_child(roster)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 12)
	body.add_child(right)
	var portraits := HBoxContainer.new()
	portraits.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(portraits)
	for label: String in ["正面", "背面", "左侧", "右侧"]:
		var cell := VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		portraits.add_child(cell)
		var picture := TextureRect.new()
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(80, 120)
		picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cell.add_child(picture)
		views.append(picture)
		var caption := _label(label, 16)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(caption)
	var controls := HBoxContainer.new()
	right.add_child(controls)
	controls.add_child(_label("待机", 17))
	mode = OptionButton.new()
	mode.name = "MotionMode"
	for label: String in ["静止", "呼吸", "轻摆"]: mode.add_item(label)
	mode.item_selected.connect(func(i: int): _change("mode", Motion.MODES[i]))
	controls.add_child(mode)
	playback = _button("暂停", "MotionPlayback", _toggle_playback)
	controls.add_child(playback)
	controls.add_child(_button("从头播放", "MotionRestart", func(): elapsed = 0.0; _present()))
	speed = _slider(right, "速度", "MotionSpeed", 0.5, 2.0, 0.05, "speed")
	amount = _slider(right, "幅度", "MotionAmount", 0.0, 2.0, 0.05, "amount")
	var row := HBoxContainer.new()
	right.add_child(row)
	row.add_child(_label("预览进度", 16))
	timeline = HSlider.new()
	timeline.name = "MotionTimeline"
	timeline.min_value = 0
	timeline.max_value = 1
	timeline.step = 0.01
	timeline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	timeline.value_changed.connect(func(value: float):
		playing = false
		playback.text = "播放"
		elapsed = value * 3.6 / float(Motion.config(people[selected]).speed)
		_present())
	row.add_child(timeline)
	status = _label("调好动态后保存；取消会放弃本次动态修改。", 16)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status)
	_discard = ConfirmationDialog.new()
	_discard.title = "放弃动态修改"
	_discard.dialog_text = "放弃本次尚未保存的动态修改？"
	_discard.ok_button_text = "放弃修改"
	_discard.cancel_button_text = "继续编辑"
	_discard.confirmed.connect(func(): closed.emit())
	add_child(_discard)
	_select(selected)

func _label(text: String, font_size: int) -> Label:
	var result := Label.new()
	result.text = text
	result.add_theme_font_size_override("font_size", roundi(font_size * _ui_scale))
	return result

func _button(text: String, id: String, action: Callable) -> Button:
	var result := Button.new()
	result.name = id
	result.text = text
	result.custom_minimum_size.y = 38
	result.pressed.connect(action)
	return result

func _slider(parent: Node, title: String, id: String, low: float, high: float, step: float, key: String) -> HSlider:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var label := _label(title, 17)
	label.custom_minimum_size.x = 85
	row.add_child(label)
	var result := HSlider.new()
	result.name = id
	result.min_value = low
	result.max_value = high
	result.step = step
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(result)
	var number := _label("", 16)
	number.custom_minimum_size.x = 54
	row.add_child(number)
	result.value_changed.connect(func(value: float):
		number.text = "%.2f" % value
		_change(key, value))
	return result

func _select(index: int) -> void:
	selected = index
	roster.select(index)
	_loading = true
	var settings := Motion.config(people[index])
	mode.select(Motion.MODES.find(settings.mode))
	speed.value = settings.speed
	amount.value = settings.amount
	# Update displayed values even when two characters share the same setting.
	speed.value_changed.emit(speed.value)
	amount.value_changed.emit(amount.value)
	var textures: Array = texture_provider.call(people[index])
	for i: int in range(4):
		views[i].texture = textures[i]
		views[i].material = Motion.material(textures[i])
	_loading = false
	_present()

func _change(key: String, value: Variant) -> void:
	if _loading: return
	var settings := Motion.config(people[selected])
	settings[key] = value
	var error := Motion.validate(settings)
	if not error.is_empty():
		status.text = error
		return
	people[selected].motion = settings
	dirty = true
	status.text = "动态已修改，应用后请保存人物名册。" if apply_text == "应用到草稿" else "动态已修改，保存后在城里生效。"
	_present()

func _process(delta: float) -> void:
	if playing:
		elapsed += minf(delta, 0.05)
		_present()

func _present() -> void:
	if views.is_empty() or views[0].material == null: return
	for picture: TextureRect in views: Motion.present(picture.material, people[selected], elapsed)
	timeline.set_value_no_signal(fposmod(elapsed * float(Motion.config(people[selected]).speed) / 3.6, 1.0))

func _toggle_playback() -> void:
	playing = not playing
	playback.text = "暂停" if playing else "播放"

func request_close() -> void:
	if dirty: _discard.popup_centered()
	else: closed.emit()

func _apply() -> void:
	for person: Dictionary in people:
		var error := Motion.validate(Motion.config(person))
		if not error.is_empty():
			status.text = error
			return
	if commit.is_valid():
		var error: String = commit.call(people.duplicate(true))
		if not error.is_empty():
			status.text = error
			return
	applied.emit(people.duplicate(true))
	closed.emit()

func _make_motion_theme(font: Font) -> Theme:
	var result := Theme.new()
	result.default_font = font
	result.default_font_size = roundi(18 * _ui_scale)
	for type: String in ["Label", "Button", "OptionButton", "ItemList"]:
		for key: String in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color", "font_selected_color"]:
			result.set_color(key, type, Color("#344d45"))
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("#faf5e8")
	paper.border_color = Color("#c3b79a")
	paper.set_border_width_all(1)
	paper.set_corner_radius_all(6)
	paper.content_margin_left = 10
	paper.content_margin_right = 10
	paper.content_margin_top = 6
	paper.content_margin_bottom = 6
	for type: String in ["Button", "OptionButton"]:
		for state: String in ["normal", "focus", "hover", "pressed"]: result.set_stylebox(state, type, paper)
	result.set_stylebox("panel", "ItemList", paper)
	var chosen := paper.duplicate() as StyleBoxFlat
	chosen.bg_color = Color("#d7e3d1")
	result.set_stylebox("selected", "ItemList", chosen)
	return result
