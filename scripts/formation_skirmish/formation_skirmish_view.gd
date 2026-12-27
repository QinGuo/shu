extends Control

signal closed
signal battle_audio_toggled(enabled: bool)

const Rules := preload("res://scripts/formation_skirmish/formation_skirmish.gd")
const Stage := preload("res://scripts/formation_skirmish/formation_skirmish_stage.gd")
const Review := preload("res://scripts/formation_skirmish/formation_review.gd")
const CourtDialogue := preload("res://scripts/formation_skirmish/court_dialogue.gd")
const PORTRAIT := preload("res://assets/art/v2/jiang-yanqiu-v2.png")
const LIVE_PORTRAIT_CROPS := [Rect2(316, 304, 720, 720), Rect2(208, 117, 490, 490)]
const TICK_SECONDS := 0.66
const BEAT_REST := 0.15
const PAPER := Color("#e7dcc0")
const MUTE := Color("#a7ad94")
const JADE := Color("#8dc5af")
const LIVE_ATTACK := Color("#edcd87")
const LIVE_HURT := Color("#f3aa88")
const XUAN_INK := Color("#1f2622")
const XUAN_MUTE := Color("#5a645d")
const XUAN_JADE := Color("#134234")
const XUAN_ATTACK := Color("#8a5b14")
const XUAN_HURT := Color("#a83424")

var _battle := Rules.new()
var enable_opening_forecast := false
var enable_deployment_drag := false
var enable_native_deployment_touch := false
var enable_keyboard_deployment := false
var enable_battle_review := false
var enable_review_close_up := false
var enable_review_attack_replay := false
var enable_playback_controls := false
var enable_beat_step := false
var enable_paused_beat_summary := false
var enable_contact_log := false
var show_contact_effects := false
var impact_feedback := false
var animate_companion_guard := false
var compact_battle_ui := false
var thin_battle_frame := false
var focus_battlefield := false
var battlefield_edge_hud := false
var animate_battle_entrance := false
var live_exchange_cues := false
var focus_exchange_nameplates := false
var combine_deployment_previews := false
var staged_exchanges := false
var use_jiang_motion := false
var jiang_battle_model: PackedScene
var show_blade_trails := false
var use_battle_audio := false
var battle_audio_enabled := true
var court_dialogue: Dictionary
var court_speaker := ""
var _court_line: CourtDialogue
var court_illustration: Texture2D
var court_in_foreground := false
var _field: Stage
var _timer: Timer
var _title_label: Label
var _status: Label
var _hint: Label
var _start: Button
var _leave: Button
var _audio_toggle: Button
var _pause_button: Button
var _step_button: Button
var _rate_button: Button
var _playback_rate := 0.5
var _playback_paused := false
var _step_pending := false
var _status_before_pause := ""
var _cards: Array[Button] = []
var _selected := 1
var _deploy_cells: Array[Vector2i] = []
var _first_contact := ""
var _running := false
var _beat_buttons: Array[Button] = []
var _preview_rows: Array[Dictionary] = []
var _preview_beat := 0
var _preview_picker: MenuButton
var _preview_choices: Array[Button] = []
var _deployment_goal: Label
var _phase_controls: HFlowContainer
var _queued_beat: Array[Dictionary] = []
var _battle_footer: VBoxContainer
var _field_setting: PanelContainer
var _field_frame: StyleBoxFlat
var _field_slot: Control
var _edge_shade: TextureRect
var _deployment_groups: Array[Control] = []
var _live_roster: HBoxContainer
var _live_health: Dictionary[int, ProgressBar] = {}
var _live_labels: Dictionary[int, Label] = {}
var _live_cues: Dictionary[int, Label] = {}
var _live_skins: Dictionary[int, StyleBoxFlat] = {}
var _paused_summary: PanelContainer
var _paused_summary_title: Label
var _paused_summary_lines: Array[Label] = []
var _completed_beat: Dictionary = {}
var _review_button: Button
var _review_footer: VBoxContainer
var _review_totals: Label
var _review_actions: ItemList
var _review_close_up: Button
var _review_replay_button: Button
var _review_scroll: ScrollContainer
var _review_tab_bar: HBoxContainer
var _review_previous: Button
var _review_next: Button
var _review_tabs: Array[Button] = []
var _review_rows: Array[Dictionary] = []
var _review_frames: Array[Dictionary] = []
var _review_beat_index := 0
var _mentor_choice := Vector2i(-1, -1)
var _mentor_pick: Button
var _mentor_links: VBoxContainer
var _result_status := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var backing := ColorRect.new()
	backing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backing.color = Color("#ebe7de")
	add_child(backing)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 15 if compact_battle_ui else 19)
	if thin_battle_frame:
		margin.add_theme_constant_override("margin_left", 8)
		margin.add_theme_constant_override("margin_right", 8)
		margin.add_theme_constant_override("margin_top", 10)
		margin.add_theme_constant_override("margin_bottom", 10)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8 if compact_battle_ui else 11)
	margin.add_child(layout)
	if battlefield_edge_hud:
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	layout.add_child(header)
	_title_label = _label(_title(), 32, XUAN_INK)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title_label)
	_status = _label("", 23, XUAN_JADE)
	_status.name = "SkirmishStatus"
	header.add_child(_status)
	if enable_playback_controls:
		_pause_button = _button("暂停", "BattlePauseToggle", _toggle_playback_pause)
		_pause_button.custom_minimum_size.x = 116
		_pause_button.toggle_mode = true
		_pause_button.hide()
		header.add_child(_pause_button)
		if enable_beat_step and staged_exchanges:
			_step_button = _button("单拍", "BattleStepBeat", _step_playback_beat)
			_step_button.tooltip_text = "播到下一次拍末后暂停。"
			_step_button.hide()
			header.add_child(_step_button)
		_rate_button = _button("0.5 倍速", "BattleRateToggle", _toggle_playback_rate)
		_rate_button.custom_minimum_size.x = 102
		_rate_button.toggle_mode = true
		_rate_button.tooltip_text = "切换交手演出速度"
		_rate_button.hide()
		header.add_child(_rate_button)
	if use_battle_audio:
		_audio_toggle = _button("", "BattleSoundToggle", _toggle_battle_audio)
		_audio_toggle.toggle_mode = true
		_refresh_audio_toggle()
		header.add_child(_audio_toggle)
	if enable_battle_review:
		_review_button = _button("逐拍复盘", "FormationReviewButton", _open_review)
		_review_button.hide()
		header.add_child(_review_button)
	_leave = _button(_leave_label(), "CloseSkirmish", func() -> void: closed.emit())
	header.add_child(_leave)

	var setting := PanelContainer.new()
	setting.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var frame := _paper(Color("#e2dfd6"), Color("#9da89f"), 2)
	if thin_battle_frame:
		frame.set_content_margin_all(1.0)
		frame.set_border_width_all(1)
		frame.set_corner_radius_all(0)
	setting.add_theme_stylebox_override("panel", frame)
	if battlefield_edge_hud:
		_field_setting = setting
		_field_frame = frame
		add_child(setting)
		move_child(setting, margin.get_index())
		_edge_shade = _build_edge_shade()
		add_child(_edge_shade)
		move_child(_edge_shade, margin.get_index())
		_field_slot = Control.new()
		_field_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_field_slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
		layout.add_child(_field_slot)
		_field_slot.item_rect_changed.connect(_fit_field_setting)
	else:
		layout.add_child(setting)
	if _battle.units.is_empty():
		_battle.reset()
	_field = _new_field()
	_field.allow_deployment_drag = enable_deployment_drag
	_field.native_deployment_touch = enable_native_deployment_touch
	_field.keyboard_deployment = enable_keyboard_deployment
	_field.staged_exchanges = staged_exchanges
	_field.use_jiang_motion = use_jiang_motion
	_field.jiang_battle_model = jiang_battle_model
	_field.show_blade_trails = show_blade_trails and staged_exchanges
	_field.readable_grid = compact_battle_ui or staged_exchanges
	_field.use_battle_audio = use_battle_audio
	_field.show_contact_log = enable_contact_log and staged_exchanges
	_field.live_edge_hud = battlefield_edge_hud
	_field.show_contact_effects = show_contact_effects and staged_exchanges
	_field.impact_feedback = impact_feedback and staged_exchanges
	_field.focus_exchange_nameplates = focus_exchange_nameplates and staged_exchanges
	_field.show_ground_actions = _field.show_ground_actions or _field.impact_feedback
	_field.animate_companion_guard = animate_companion_guard and staged_exchanges
	_field.battle_audio_enabled = battle_audio_enabled
	_field.setup(_battle)
	_field.name = "SkirmishField"
	_field.tile_pressed.connect(_board_click)
	if animate_battle_entrance:
		_field.battle_entrance_finished.connect(_start_first_beat_after_entrance)
	if enable_deployment_drag:
		_field.deployment_dropped.connect(_drop_deployment)
	if enable_keyboard_deployment or (enable_deployment_drag and enable_native_deployment_touch):
		_field.deployment_picked.connect(_select_unit)
	if staged_exchanges:
		_field.impact_visible.connect(_refresh_exchange_display)
		_field.beat_finished.connect(_staged_beat_finished)
	setting.add_child(_field)
	if battlefield_edge_hud:
		_fit_field_setting()

	var footer := VBoxContainer.new()
	_battle_footer = footer
	footer.add_theme_constant_override("separation", 6 if compact_battle_ui else 8)
	layout.add_child(footer)
	if compact_battle_ui:
		_phase_controls = HFlowContainer.new()
		_phase_controls.add_theme_constant_override("h_separation", 20)
		footer.add_child(_phase_controls)
	_hint = _label("", 17, Color("#2b332e"))
	_hint.name = "SkirmishHint"
	if compact_battle_ui:
		_hint.clip_text = true
		_hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_hint.mouse_filter = Control.MOUSE_FILTER_STOP
	footer.add_child(_hint)
	var lineup := HBoxContainer.new()
	lineup.add_theme_constant_override("separation", 9)
	footer.add_child(lineup)
	var portrait := TextureRect.new()
	portrait.texture = PORTRAIT
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait.custom_minimum_size = Vector2(52, 46) if compact_battle_ui else Vector2(65, 60)
	lineup.add_child(portrait)
	for index in range(2):
		var card := _button("", "LineupUnit_%d" % index, _select_unit.bind(index))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size.y = 46 if compact_battle_ui else 60
		card.toggle_mode = true
		lineup.add_child(card)
		_cards.append(card)
	_start = _button("开始演阵", "StartSkirmish", _advance_or_reset)
	_start.custom_minimum_size.x = 182
	_start.add_theme_stylebox_override("normal", _paper(Color(0.86, 0.94, 0.90, 0.86), Color(0.40, 0.60, 0.52, 0.78), 1))
	_start.add_theme_color_override("font_color", Color("#143d30"))
	lineup.add_child(_start)
	if enable_keyboard_deployment:
		_field.deployment_start_requested.connect(_start.grab_focus)
	if enable_paused_beat_summary and _step_button != null and enable_battle_review:
		_build_paused_summary(layout)
	if focus_battlefield:
		_build_live_roster()
		if live_exchange_cues and staged_exchanges:
			_field.exchange_cue.connect(_show_exchange_cue)

	_timer = Timer.new()
	_timer.wait_time = TICK_SECONDS
	_timer.one_shot = staged_exchanges
	_timer.timeout.connect(_play_tick)
	add_child(_timer)
	_reset()
	if enable_opening_forecast:
		_add_opening_buttons(header)
	var opening := str(court_dialogue.get("opening", ""))
	if not opening.is_empty():
		_court_line = CourtDialogue.new()
		_court_line.name = "CourtDialogue"
		_court_line.speaker = court_speaker
		_court_line.illustration = court_illustration
		_court_line.in_foreground = court_in_foreground
		_field.add_child(_court_line)
		_court_line.set_line(opening if not enable_opening_forecast or _preview_beat < 0 else "")


func _build_edge_shade() -> TextureRect:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.075, 0.145, 0.84, 0.945, 1.0])
	fade.colors = PackedColorArray([
		Color(0.96, 0.94, 0.90, 0.88), Color(0.96, 0.94, 0.90, 0.50), Color(0.96, 0.94, 0.90, 0.0),
		Color(0.96, 0.94, 0.90, 0.0), Color(0.96, 0.94, 0.90, 0.50), Color(0.96, 0.94, 0.90, 0.88),
	])
	var texture := GradientTexture2D.new()
	texture.width = 1
	texture.height = 512
	texture.gradient = fade
	texture.fill_to = Vector2(0, 1)
	var shade := TextureRect.new()
	shade.texture = texture
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.hide()
	return shade


func _fit_field_setting() -> void:
	if _running:
		_field_setting.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		_field_setting.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		_field_setting.global_position = _field_slot.global_position
		_field_setting.size = _field_slot.size


func _show_edge_hud(visible_in_battle: bool) -> void:
	if _field_setting == null:
		return
	_field_setting.add_theme_stylebox_override("panel", StyleBoxEmpty.new() if visible_in_battle else _field_frame)
	_edge_shade.visible = visible_in_battle
	_fit_field_setting()


func _title() -> String:
	return "后山演阵"


func _leave_label() -> String:
	return "离开剑坪"


func _toggle_battle_audio() -> void:
	battle_audio_enabled = not battle_audio_enabled
	_field.set_battle_audio_enabled(battle_audio_enabled)
	_refresh_audio_toggle()
	battle_audio_toggled.emit(battle_audio_enabled)


func _refresh_audio_toggle() -> void:
	_audio_toggle.text = "音效 开" if battle_audio_enabled else "音效 关"
	_audio_toggle.set_pressed_no_signal(battle_audio_enabled)


func _toggle_playback_pause() -> void:
	if not _running:
		return
	_step_pending = false
	_set_playback_paused(not _playback_paused)


func _step_playback_beat() -> void:
	if not _running or not _playback_paused:
		return
	_step_pending = true
	_pause_button.grab_focus()
	_set_playback_paused(false)


func _set_playback_paused(paused: bool) -> void:
	_playback_paused = paused
	_timer.paused = paused
	_field.set_playback_paused(paused)
	_pause_button.text = "继续交手" if paused else "暂停"
	_pause_button.set_pressed_no_signal(paused)
	if _step_button != null:
		if not paused and _step_button.has_focus():
			_pause_button.grab_focus()
		_step_button.visible = paused
	if paused:
		_status_before_pause = _status.text
		_status.text = "已暂停 · " + _status_before_pause
	else:
		_status.text = _status_before_pause
	if _paused_summary != null:
		_paused_summary.visible = paused and not _completed_beat.is_empty()
		if _paused_summary.visible:
			_refresh_paused_summary()


func _toggle_playback_rate() -> void:
	if not _running:
		return
	var previous := _playback_rate
	_playback_rate = 1.0 if _playback_rate < 0.75 else (2.0 if _playback_rate < 1.5 else 0.5)
	if not _timer.is_stopped():
		_timer.start(_timer.time_left * previous / _playback_rate)
	_field.set_playback_rate(_playback_rate)
	_rate_button.text = "2 倍速" if _playback_rate >= 1.5 else ("1 倍速" if _playback_rate >= 0.75 else "0.5 倍速")
	_rate_button.set_pressed_no_signal(_playback_rate >= 1.5)


func _new_field() -> Stage:
	return Stage.new()


func _reset() -> void:
	_battle.reset()
	for index in _deploy_cells.size():
		_battle.deploy(index, _deploy_cells[index])
	_show_deployment()


func _show_deployment() -> void:
	_running = false
	if _review_button != null:
		_review_button.hide()
	if _preview_picker != null:
		_preview_picker.show()
		_deployment_goal.show()
	if _live_roster != null:
		_live_roster.hide()
		_battle_footer.show()
		if _phase_controls != null:
			_phase_controls.show()
		for control: Control in _deployment_groups:
			control.show()
	_first_contact = ""
	_status.text = "布阵" if combine_deployment_previews else _battle_status()
	_start.text = _start_label()
	_start.disabled = false
	_refresh_lineup()
	_selected = mini(_selected, _battle.deploy_count - 1)
	_select_unit(_selected)
	_start.grab_focus()


func _select_unit(index: int) -> void:
	if index >= _battle.deploy_count or _battle.tick > 0 or _running:
		return
	_selected = index
	_set_hint(_deployment_hint(index))
	_refresh_lineup()
	_field.present(_battle, true, _selected)


func _deployment_hint(index: int) -> String:
	return "已选%s · 点青色六角格落位，点我方已占格可交换。" % _battle.units[index].name


func _start_label() -> String:
	return "开始演阵"


func _battle_status() -> String:
	return "第 %d 拍" % _battle.tick if _battle.tick > 0 else "布阵"


func _board_click(cell: Vector2i) -> void:
	if _running or _battle.tick > 0:
		return
	if _battle.deploy(_selected, cell):
		_field.present(_battle, true, _selected)
		_refresh_preview()


func _drop_deployment(index: int, cell: Vector2i) -> void:
	if _running or _battle.tick > 0:
		return
	_select_unit(index)
	_board_click(cell)


func cancel_deployment_drag() -> void:
	if enable_deployment_drag:
		_field.cancel_deployment_drag()


func has_deployment_drag() -> bool:
	return enable_deployment_drag and _field.has_deployment_drag()


func _refresh_lineup() -> void:
	for index in _cards.size():
		var unit: Dictionary = _battle.units[index]
		var card := _cards[index]
		var attack := "出手 %d   射程 %d 格" % [unit.power, unit.reach]
		if unit.get("pierce", false):
			attack = "近身 %d   穿云 4 · 直线两格" % unit.power
		var gap := "   ·   " if compact_battle_ui else "\n"
		card.text = "%s%s气血 %d/%d   %s" % [unit.name, gap, _field.display_health(index), unit.max_hp, attack]
		card.disabled = index >= _battle.deploy_count or _running or _battle.tick > 0
		card.set_pressed_no_signal(_selected == index)

	for index: int in _live_labels:
		var member: Dictionary = _battle.units[index]
		var hp := _field.display_health(index)
		var indicator := "%d/%d" % [hp, member.max_hp]
		if hp <= 0:
			indicator = "失守" if member.get("cargo", false) else "退阵"
		_live_labels[index].text = "%s    %s" % [member.short_name, indicator]
		_live_health[index].max_value = member.max_hp
		_live_health[index].value = hp


func _build_live_roster() -> void:
	_live_roster = HBoxContainer.new()
	_live_roster.name = "BattleLiveRoster"
	_live_roster.add_theme_constant_override("separation", 9)
	_live_roster.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_live_roster.hide()
	_battle_footer.get_parent().add_child(_live_roster)
	for index: int in _live_vitals_indices():
		var cargo: bool = _battle.units[index].get("cargo", false)
		var panel := PanelContainer.new()
		var border := Color("#b89552") if cargo else Color("#7c8f83")
		var skin := _paper(Color(0.97, 0.95, 0.91, 0.78), border, 1)
		skin.content_margin_top = 4
		skin.content_margin_bottom = 4
		panel.add_theme_stylebox_override("panel", skin)
		_live_roster.add_child(panel)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 9)
		panel.add_child(row)
		var icon := _live_vitals_icon(index)
		if icon != null:
			var portrait := TextureRect.new()
			portrait.texture = icon
			portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			portrait.clip_contents = true
			portrait.custom_minimum_size = Vector2(49, 49)
			row.add_child(portrait)
		var vitals := VBoxContainer.new()
		vitals.custom_minimum_size.x = 144
		vitals.alignment = BoxContainer.ALIGNMENT_CENTER
		vitals.add_theme_constant_override("separation", 4)
		row.add_child(vitals)
		var nameplate := _label("", 19, XUAN_INK)
		nameplate.name = "BattleLiveHealthLabel_%d" % index
		_live_labels[index] = nameplate
		vitals.add_child(nameplate)
		var bar := ProgressBar.new()
		bar.name = "BattleLiveHealth_%d" % index
		bar.show_percentage = false
		bar.custom_minimum_size.y = 6
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var well := StyleBoxFlat.new()
		well.bg_color = Color(0.84, 0.82, 0.77, 0.75)
		well.set_corner_radius_all(2)
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("#c49442") if cargo else Color("#3c8a72")
		fill.set_corner_radius_all(2)
		bar.add_theme_stylebox_override("background", well)
		bar.add_theme_stylebox_override("fill", fill)
		_live_health[index] = bar
		vitals.add_child(bar)
		if live_exchange_cues:
			var cue := _label("", 16, XUAN_INK)
			cue.name = "BattleLiveCue_%d" % index
			cue.clip_text = true
			cue.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			_live_cues[index] = cue
			_live_skins[index] = skin
			vitals.add_child(cue)


func _build_paused_summary(layout: VBoxContainer) -> void:
	_paused_summary = PanelContainer.new()
	_paused_summary.name = "BattlePausedSummary"
	_paused_summary.custom_minimum_size.x = 790
	_paused_summary.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_paused_summary.add_theme_stylebox_override("panel", _paper(Color(0.97, 0.95, 0.91, 0.88), Color(0.58, 0.66, 0.62, 0.68), 1))
	_paused_summary.hide()
	layout.add_child(_paused_summary)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	_paused_summary.add_child(list)
	_paused_summary_title = _label("", 19, XUAN_JADE)
	_paused_summary_title.name = "BattlePausedBeat"
	list.add_child(_paused_summary_title)
	for index in 2:
		var line := _label("", 20, XUAN_INK)
		line.name = "BattlePausedAction_%d" % index
		line.clip_text = true
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		line.mouse_filter = Control.MOUSE_FILTER_STOP
		list.add_child(line)
		_paused_summary_lines.append(line)


func _refresh_paused_summary() -> void:
	_paused_summary_title.text = "第 %d 拍已结 · 关键动作" % _completed_beat.beat
	var actions := Review.key_actions(_completed_beat, _paused_summary_lines.size())
	if actions.is_empty():
		actions.append("本拍无人移动或出手")
	for index in _paused_summary_lines.size():
		var line := _paused_summary_lines[index]
		line.visible = index < actions.size()
		if line.visible:
			line.text = actions[index]
			line.tooltip_text = line.text


func _clear_exchange_cues() -> void:
	for index: int in _live_cues:
		_live_cues[index].text = ""
		var cargo: bool = _battle.units[index].get("cargo", false)
		_live_skins[index].border_color = Color("#b89552") if cargo else Color("#7c8f83")


func _set_exchange_cue(index: int, caption: String, ink: Color) -> void:
	if not _live_cues.has(index):
		return
	_live_cues[index].text = caption
	_live_cues[index].add_theme_color_override("font_color", ink)
	_live_skins[index].border_color = ink


func _show_exchange_cue(events: Array[Dictionary], landed: bool) -> void:
	_clear_exchange_cues()
	var lead := events[0]
	if lead.type == "repair":
		_set_exchange_cue(lead.index, "紧结", XUAN_JADE)
		_set_exchange_cue(lead.target, "耐久 +%d" % lead.amount, XUAN_JADE)
		return
	var move_name := Review.attack_name(lead)
	_set_exchange_cue(lead.index, move_name, XUAN_ATTACK)
	for event: Dictionary in events:
		if not landed:
			_set_exchange_cue(event.target, "%s来势" % _battle.units[lead.index].short_name, XUAN_MUTE)
			continue
		var cover: Dictionary = event.get("cover", {})
		var guards := int(event.get("guarded", 0))
		var impact := "受击 −%d" % event.damage if event.damage > 0 else "挡下"
		if guards > 0:
			impact = "挡 %d · 受击 −%d" % [guards, event.damage] if event.damage > 0 else "挡 %d" % guards
		_set_exchange_cue(event.target, impact, XUAN_HURT if event.damage > 0 else XUAN_JADE)
		if not cover.is_empty():
			for index: int in _live_cues:
				if _battle.units[index].short_name == cover.name:
					_set_exchange_cue(index, "%s · 挡 %d" % [cover.get("label", "护篓"), cover.amount], XUAN_JADE)


func _live_vitals_indices() -> Array[int]:
	return [0, 1]


func _live_vitals_icon(index: int) -> Texture2D:
	var bust_path := ""
	if index >= 0 and index < _battle.units.size():
		var u: Dictionary = _battle.units[index]
		var uid := str(u.get("id", "")).to_lower()
		var uname := str(u.get("name", "")) + str(u.get("short_name", ""))
		if uid == "jiang" or "砚秋" in uname or index == 0:
			bust_path = "res://assets/art/chapter1_cast/busts/jiang_smile.webp"
		elif "xiaotang" in uid or "小棠" in uname:
			bust_path = "res://assets/art/chapter1_cast/busts/xiaotang_smile.webp"
		elif "yunzhou" in uid or "云舟" in uname:
			bust_path = "res://assets/art/chapter1_cast/busts/yunzhou_smile.webp"
		elif "tinglan" in uid or "听岚" in uname:
			bust_path = "res://assets/art/chapter1_cast/busts/tinglan_smile.webp"
		elif "guantao" in uid or "观涛" in uname:
			bust_path = "res://assets/art/chapter1_cast/uncle_guantao.webp"
	elif index == 0:
		bust_path = "res://assets/art/chapter1_cast/busts/jiang_smile.webp"
	if not bust_path.is_empty() and ResourceLoader.exists(bust_path):
		var bust_tex := load(bust_path) as Texture2D
		if bust_tex != null:
			return bust_tex
	var source: Texture2D = PORTRAIT if index == 0 else court_illustration
	if source == null:
		return null
	var crop := AtlasTexture.new()
	crop.atlas = source
	crop.region = LIVE_PORTRAIT_CROPS[index]
	crop.filter_clip = true
	return crop


func _advance_or_reset() -> void:
	if _running:
		return
	if not _battle.outcome.is_empty():
		_after_result()
		return
	if _court_line != null:
		_court_line.hide()
	_deploy_cells.clear()
	_review_rows.clear()
	_mentor_choice = Vector2i(-1, -1)
	if is_instance_valid(_mentor_links):
		_field.remove_child(_mentor_links)
		_mentor_links.queue_free()
		_mentor_links = null
	_completed_beat = {}
	for index in _battle.deploy_count:
		_deploy_cells.append(_battle.units[index].cell)
	var deployment_pose := _field.deployment_camera_pose() if animate_battle_entrance else {}
	_running = true
	_show_edge_hud(true)
	_start.disabled = true
	_start.text = "交战中"
	_set_hint(_running_hint())
	_field.present(_battle, false, -1)
	_field.set_playback_rate(_playback_rate)
	_field.set_live_battle(true, deployment_pose)
	for button: Button in _beat_buttons:
		button.hide()
	if _preview_picker != null:
		_preview_picker.hide()
		_deployment_goal.hide()
	if enable_opening_forecast:
		_field.show_opening({})
	_refresh_lineup()
	_status.text = "交手"
	if _pause_button != null:
		_pause_button.show()
		_rate_button.show()
	if _live_roster != null:
		_battle_footer.hide()
		if _phase_controls != null:
			_phase_controls.hide()
		for control: Control in _deployment_groups:
			control.hide()
		_clear_exchange_cues()
		_live_roster.show()
		if _pause_button != null:
			_pause_button.grab_focus()
	if deployment_pose.is_empty():
		_timer.start(TICK_SECONDS / _playback_rate)


func _start_first_beat_after_entrance() -> void:
	if _running:
		_timer.start((TICK_SECONDS - Stage.BATTLE_ENTRANCE_SECONDS) / _playback_rate)


func _add_opening_buttons(header: HBoxContainer) -> void:
	for beat in Rules.OPENING_BEATS:
		var button := _button(["首拍来势", "次拍来势"][beat], "ForecastBeat_%d" % beat, _select_preview.bind(beat))
		button.toggle_mode = true
		header.add_child(button)
		header.move_child(button, _status.get_index())
		_beat_buttons.append(button)
	_refresh_preview()


func _add_preview_picker(choices: Array[Button], goal: String) -> void:
	if not combine_deployment_previews or choices.is_empty():
		return
	_preview_choices = choices
	var header := _status.get_parent()
	_deployment_goal = _label(goal, 19, XUAN_INK)
	_deployment_goal.name = "BattleDeploymentGoal"
	header.add_child(_deployment_goal)
	header.move_child(_deployment_goal, _status.get_index() + 1)
	_preview_picker = MenuButton.new()
	_preview_picker.name = "BattlePreviewPicker"
	_preview_picker.flat = false
	_preview_picker.focus_mode = Control.FOCUS_ALL
	_preview_picker.custom_minimum_size.x = 180
	_preview_picker.icon = _preview_picker.get_theme_icon("arrow", "OptionButton")
	_preview_picker.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_preview_picker.add_theme_font_size_override("font_size", 18)
	_preview_picker.add_theme_color_override("font_color", XUAN_INK)
	_preview_picker.add_theme_color_override("font_hover_color", XUAN_INK)
	_preview_picker.add_theme_color_override("font_pressed_color", XUAN_INK)
	_preview_picker.add_theme_color_override("font_focus_color", XUAN_INK)
	_preview_picker.add_theme_stylebox_override("normal", _paper(Color(0.97, 0.95, 0.91, 0.78), Color(0.58, 0.66, 0.62, 0.62), 1))
	_preview_picker.add_theme_stylebox_override("hover", _paper(Color(0.88, 0.95, 0.91, 0.88), Color(0.40, 0.60, 0.52, 0.72), 1))
	_preview_picker.add_theme_stylebox_override("pressed", _paper(Color(0.84, 0.93, 0.89, 0.92), Color(0.40, 0.60, 0.52, 0.78), 2))
	_preview_picker.add_theme_stylebox_override("focus", _paper(Color.TRANSPARENT, Color("#c49746"), 2))
	header.add_child(_preview_picker)
	header.move_child(_preview_picker, _deployment_goal.get_index() + 1)
	var menu := _preview_picker.get_popup()
	menu.name = "BattlePreviewOptions"
	menu.about_to_popup.connect(func() -> void:
		menu.set_deferred("size", Vector2i(ceili(_preview_picker.size.x), 0)))
	menu.add_theme_stylebox_override("panel", _paper(Color(0.97, 0.95, 0.91, 0.92), Color(0.58, 0.66, 0.62, 0.68), 1))
	menu.add_theme_stylebox_override("hover", _paper(Color(0.87, 0.94, 0.90, 0.90), Color(0.40, 0.60, 0.52, 0.72), 1))
	menu.add_theme_color_override("font_color", XUAN_INK)
	menu.add_theme_color_override("font_hover_color", XUAN_JADE)
	menu.add_theme_font_size_override("font_size", 18)
	menu.add_theme_constant_override("v_separation", 7)
	menu.add_radio_check_item("关闭预演", 0)
	for index in choices.size():
		var button := choices[index]
		button.hide()
		menu.add_radio_check_item(button.text, index + 1)
	menu.id_pressed.connect(_select_preview_choice)
	_refresh_preview_picker()


func _refresh_preview_picker() -> void:
	if _preview_picker == null:
		return
	var menu := _preview_picker.get_popup()
	var active := _preview_choices.find_custom(func(button: Button) -> bool: return button.button_pressed)
	menu.set_item_checked(0, active < 0)
	for index in _preview_choices.size():
		menu.set_item_checked(index + 1, index == active)
		menu.set_item_disabled(index + 1, _preview_choices[index].disabled)
	_preview_picker.text = "预演 · " + ("未开启" if active < 0 else _preview_choices[active].text)


func _select_preview_choice(id: int) -> void:
	var active := _preview_choices.find_custom(func(button: Button) -> bool: return button.button_pressed)
	var next := id - 1
	if next == active:
		return
	var button := _preview_choices[active if id == 0 else next]
	if button not in _beat_buttons:
		button.set_pressed_no_signal(id != 0)
	button.pressed.emit()
	_refresh_preview_picker()


func _refresh_preview() -> void:
	if _beat_buttons.is_empty():
		return
	_preview_rows = _battle.opening_forecast()
	if _preview_beat >= _preview_rows.size():
		_preview_beat = 0 if not _preview_rows.is_empty() else -1
	_show_preview()


func _select_preview(beat: int) -> void:
	_preview_beat = -1 if _preview_beat == beat else beat
	_show_preview()


func _show_preview() -> void:
	for index in _beat_buttons.size():
		_beat_buttons[index].disabled = index >= _preview_rows.size()
		_beat_buttons[index].set_pressed_no_signal(index == _preview_beat)
	_refresh_preview_picker()
	var row := _active_preview_row()
	_field.show_opening(row)
	if _court_line != null and _battle.tick == 0 and not _running:
		_court_line.set_line(str(court_dialogue.opening) if row.is_empty() else "")
	if row.is_empty():
		_status.text = "布阵" if combine_deployment_previews else _battle_status()
	elif row.has("health"):
		_status.text = "第 %d 拍推演" % row.beat
	else:
		_status.text = "预判 · 药篓 %d → %d" % [row.before, row.after]


func _active_preview_row() -> Dictionary:
	return {} if _preview_beat < 0 else _preview_rows[_preview_beat]


func _running_hint() -> String:
	return "双方各自走向最近敌方。进入射程就出手。"


func _after_result() -> void:
	_reset()


func _play_tick() -> void:
	var before: Array[Dictionary] = []
	if enable_battle_review:
		before = _battle.units.duplicate(true)
	var events := _battle.advance()
	if enable_battle_review:
		_review_rows.append({"beat": _battle.tick, "before": before,
			"after": _battle.units.duplicate(true), "events": events.duplicate(true)})
	_status.text = _battle_status()
	if staged_exchanges:
		_queued_beat = events
		_leave.disabled = not _battle.outcome.is_empty()
		if not _field.play_beat(events):
			_staged_beat_finished()
		return
	_field.present(_battle, false, -1, events)
	_after_beat(events)


func _refresh_exchange_display() -> void:
	if _field.is_replaying_review():
		return
	_status.text = _battle_status()
	_refresh_lineup()


func _staged_beat_finished() -> void:
	_refresh_exchange_display()
	if _paused_summary != null:
		_completed_beat = _review_rows.back()
	_leave.disabled = false
	_after_beat(_queued_beat)
	_queued_beat = []
	if _running:
		_timer.start(BEAT_REST / _playback_rate)
		if _step_pending:
			_set_playback_paused(true)
			if _pause_button.has_focus():
				_step_button.grab_focus()
	_step_pending = false


func _after_beat(events: Array[Dictionary]) -> void:
	_refresh_lineup()
	if _first_contact.is_empty():
		for event: Dictionary in events:
			if event.type == "hit" and _battle.units[event.target].team == 0:
				_first_contact = _battle.units[event.target].name
				_set_hint("先接敌 · " + _first_contact)
				break
	if not _battle.outcome.is_empty():
		_timer.stop()
		_running = false
		if _paused_summary != null:
			_paused_summary.hide()
		_show_edge_hud(false)
		_field.set_live_battle(false)
		if _pause_button != null:
			_pause_button.hide()
			_rate_button.hide()
		if _live_roster != null:
			_live_roster.hide()
			_battle_footer.show()
		if _deployment_goal != null and not _review_rows.is_empty() and _review_rows.back().has("manual_round"):
			_deployment_goal.hide()
		_show_result()
		if _court_line != null:
			_court_line.set_line(_closing_court_line())
		_start.disabled = false
		_start.grab_focus()
		if enable_battle_review and not _review_rows.is_empty():
			_result_status = _status.text
			_review_button.show()
			if get_meta("mentor_review_enabled", false) or get_meta("wentian_trial", false):
				_build_contact_links()


# Read back the surviving action groups, never a second log that undo can leave stale.
func courtyard_tip() -> String:
	for i in range(_review_rows.size() - 1, -1, -1):
		var row := _review_rows[i]
		for action: Dictionary in row.events:
			var receipt := Review.qi_receipt(action, row.before)
			if not receipt.is_empty():
				return "第%d拍 · %s" % [row.beat, receipt]
	return "相邻出剑可回气，走出锁格可避招。"


func mentor_review_fact() -> Dictionary:
	if get_meta("mentor_review_enabled", false):
		var at := _mentor_choice
		if at.x < 0 or at.x >= _review_rows.size():
			at = Review.lesson_moment(_review_rows)
		if at.x >= 0:
			var fact := Review.mentor_fact(_review_rows[at.x], at.y)
			if not fact.is_empty():
				return fact
	return {"kind": "neutral", "beat": 0, "actor": "", "target": "", "damage": 0, "partner": ""}


func wentian_review_fact() -> Dictionary:
	if get_meta("wentian_trial", false):
		var at := Review.wentian_moment(_review_rows)
		if at.x >= 0:
			return Review.wentian_fact(_review_rows[at.x], at.y)
	return {}


func open_wentian_moment() -> void:
	if get_meta("wentian_trial", false):
		_open_contact(Review.wentian_moment(_review_rows))


func _build_contact_links() -> void:
	if is_instance_valid(_mentor_links):
		return
	var rows := _field.contact_snapshot()
	if rows.is_empty() or int(rows.front().get("action", -1)) < 0:
		return
	_mentor_links = VBoxContainer.new()
	_mentor_links.name = "MentorContactLinks"
	_mentor_links.anchor_left = 0.5
	_mentor_links.anchor_right = 1.0
	_mentor_links.offset_right = -14
	_mentor_links.offset_top = 10
	_mentor_links.add_theme_constant_override("separation", 2)
	_field.add_child(_mentor_links)
	for row: Dictionary in rows:
		var moment := Vector2i(int(row.beat) - 1, int(row.action))
		var link := _button("回看  " + str(row.text), "ContactReview_%d_%d" % [moment.x + 1, moment.y], _open_contact.bind(moment))
		link.alignment = HORIZONTAL_ALIGNMENT_LEFT
		link.clip_text = true
		link.tooltip_text = str(row.text)
		link.custom_minimum_size.y = 38
		_mentor_links.add_child(link)


func _open_contact(at: Vector2i) -> void:
	if _running or at.x < 0 or at.x >= _review_rows.size() or at.y < 0 or at.y >= _review_rows[at.x].events.size():
		return
	var hud := _field.get_node_or_null("WuxiaBattleHud")
	if hud != null and hud.visible:
		hud.call("hide_battle_settlement")
	if _review_footer == null or not _review_footer.visible:
		_open_review()
	_select_review_event(at.x, at.y)


func open_mentor_moment() -> void:
	if get_meta("mentor_review_enabled", false):
		_open_contact(Review.lesson_moment(_review_rows))


func _add_mentor_review_controls() -> void:
	var row := _review_actions.get_parent() as HBoxContainer
	if row == null:
		row = HBoxContainer.new()
		_review_footer.add_child(row)
		_review_actions.reparent(row, false)
		_review_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var choices := VBoxContainer.new()
	row.add_child(choices)
	var at := Review.lesson_moment(_review_rows)
	var jump := _button("关键 · 第%d拍" % (at.x + 1), "MentorKeyBeat", open_mentor_moment)
	jump.size_flags_vertical = Control.SIZE_EXPAND_FILL
	jump.disabled = at.x < 0
	choices.add_child(jump)
	if _battle.outcome in ["胜", "victory"]:
		_mentor_pick = _button("带回问剑", "MentorPickBeat", _keep_mentor_action)
		_mentor_pick.size_flags_vertical = Control.SIZE_EXPAND_FILL
		choices.add_child(_mentor_pick)


func _keep_mentor_action() -> void:
	var selected := _review_actions.get_selected_items()
	if selected.is_empty() or Review.mentor_fact(_review_rows[_review_beat_index], selected[0]).is_empty():
		return
	_mentor_choice = Vector2i(_review_beat_index, selected[0])
	_sync_mentor_choice(selected[0])
	_set_hint("已记下第 %d 拍，收下回报后带回问剑。" % (_review_beat_index + 1))
	_hint.show()


func _sync_mentor_choice(index: int) -> void:
	if not is_instance_valid(_mentor_pick):
		return
	var chosen := _mentor_choice == Vector2i(_review_beat_index, index)
	_mentor_pick.text = "已记第%d拍" % (_review_beat_index + 1) if chosen else "带回问剑"
	_mentor_pick.disabled = chosen or Review.mentor_fact(_review_rows[_review_beat_index], index).is_empty()
	_mentor_pick.tooltip_text = "收剑后请师父点评这次交手。移步需选中出手或避招的一拍。"


func _open_review() -> void:
	if _running or _review_rows.is_empty():
		return
	if _review_footer == null:
		_build_review()
		if get_meta("mentor_review_enabled", false):
			_add_mentor_review_controls()
	_sync_review_tabs()
	_set_reviewing(true)
	_select_review_beat(0)
	_review_actions.grab_focus()


func _build_review() -> void:
	_review_footer = VBoxContainer.new()
	_review_footer.add_theme_constant_override("separation", 7)
	_battle_footer.get_parent().add_child(_review_footer)
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 7)
	_review_footer.add_child(controls)
	_review_previous = _button("上一拍", "ReviewPreviousBeat", func() -> void: _select_review_beat(_review_beat_index - 1))
	controls.add_child(_review_previous)
	_review_scroll = ScrollContainer.new()
	_review_scroll.name = "ReviewBeatScroll"
	_review_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_review_scroll.follow_focus = true
	controls.add_child(_review_scroll)
	_review_tab_bar = HBoxContainer.new()
	_review_tab_bar.add_theme_constant_override("separation", 7)
	_review_scroll.add_child(_review_tab_bar)
	_review_next = _button("下一拍", "ReviewNextBeat", func() -> void: _select_review_beat(_review_beat_index + 1))
	controls.add_child(_review_next)
	_review_totals = _label("", 19, XUAN_JADE)
	_review_totals.name = "FormationReviewTotals"
	_review_totals.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_review_totals.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_review_totals.clip_text = true
	controls.add_child(_review_totals)
	if enable_review_attack_replay:
		_review_replay_button = _button("重放交手", "ReviewReplayAttack", _toggle_review_attack)
		_review_replay_button.custom_minimum_size.x = 124
		_review_replay_button.tooltip_text = "慢放选中的出手、接触与退格。"
		controls.add_child(_review_replay_button)
		_field.review_attack_finished.connect(_refresh_review_replay_button)
	if enable_review_close_up:
		_review_close_up = _button("近看", "ReviewCloseUp", _toggle_review_close_up)
		_review_close_up.toggle_mode = true
		_review_close_up.custom_minimum_size.x = 103
		_review_close_up.tooltip_text = "在全阵和当前动作近景之间切换。"
		controls.add_child(_review_close_up)
	controls.add_child(_button("回到收场", "CloseFormationReview", _close_review))
	_review_actions = ItemList.new()
	_review_actions.name = "FormationReviewActions"
	_review_actions.custom_minimum_size.y = 120
	_review_actions.allow_reselect = true
	_review_actions.add_theme_constant_override("v_separation", 7)
	_review_actions.add_theme_font_size_override("font_size", 20)
	_review_actions.add_theme_color_override("font_color", XUAN_INK)
	_review_actions.add_theme_color_override("font_selected_color", Color("#143d30"))
	_review_actions.add_theme_stylebox_override("panel", _paper(Color(0.97, 0.95, 0.91, 0.86), Color(0.58, 0.66, 0.62, 0.62), 1))
	_review_actions.add_theme_stylebox_override("hovered", _paper(Color(0.90, 0.95, 0.92, 0.90), Color(0.58, 0.66, 0.62, 0.62), 0))
	var selection := _paper(Color(0.85, 0.93, 0.89, 0.94), Color(0.40, 0.60, 0.52, 0.72), 1)
	for state: String in ["selected", "selected_focus", "hovered_selected", "hovered_selected_focus"]:
		_review_actions.add_theme_stylebox_override(state, selection)
	_review_actions.item_selected.connect(_select_review_action)
	_review_footer.add_child(_review_actions)


func _sync_review_tabs() -> void:
	var count := _review_beat_count()
	_review_previous.visible = count > 5
	_review_next.visible = count > 5
	_review_scroll.custom_minimum_size = Vector2(mini(430, 88 * count), 52)
	for index in range(_review_tabs.size(), count):
		var button := _button("第 %d 拍" % (index + 1), "ReviewBeat_%d" % index, _select_review_beat.bind(index))
		button.toggle_mode = true
		_review_tab_bar.add_child(button)
		_review_tabs.append(button)
	for index in _review_tabs.size():
		_review_tabs[index].visible = index < count


func _review_beat_count() -> int:
	return _review_rows.size()


func _review_source() -> Array[Dictionary]:
	return _review_rows


func _select_review_beat(index: int) -> void:
	var rows := _review_source()
	_review_beat_index = clampi(index, 0, rows.size() - 1)
	var row := rows[_review_beat_index]
	for beat in _review_tabs.size():
		_review_tabs[beat].disabled = beat >= rows.size()
		_review_tabs[beat].set_pressed_no_signal(beat == _review_beat_index)
	_review_previous.disabled = _review_beat_index == 0
	_review_next.disabled = _review_beat_index == rows.size() - 1
	_review_scroll.ensure_control_visible.call_deferred(_review_tabs[_review_beat_index])
	_status.text = "复盘 · 第 %d 拍 · 行动前" % row.beat
	_review_totals.text = Review.totals(row)
	_review_frames = Review.frames(row)
	_review_actions.clear()
	if _review_frames.is_empty():
		_sync_mentor_choice(-1)
		_review_actions.add_item("本拍无人移动或出手")
		_review_actions.set_item_selectable(0, false)
		_field.show_review({"units": row.before, "action": {}})
		_refresh_review_replay_button()
		return
	for frame: Dictionary in _review_frames:
		_review_actions.add_item(frame.title)
	_review_actions.select(0)
	_review_actions.ensure_current_is_visible()
	_select_review_action(0)


func _select_review_action(index: int) -> void:
	_sync_mentor_choice(index)
	_field.show_review(_review_frames[index])
	_refresh_review_replay_button()


func _select_review_event(beat_index: int, action_index: int) -> void:
	_select_review_beat(beat_index)
	_review_actions.select(action_index)
	_review_actions.ensure_current_is_visible()
	_select_review_action(action_index)


func _close_review() -> void:
	if _review_close_up != null and _review_close_up.button_pressed:
		_review_close_up.set_pressed_no_signal(false)
		_toggle_review_close_up()
	_field.show_review({})
	_status.text = _result_status
	_set_reviewing(false)
	_review_button.grab_focus()


func _toggle_review_close_up() -> void:
	var enabled := _review_close_up.button_pressed
	_review_close_up.text = "看全阵" if enabled else "近看"
	_field.set_review_close_up(enabled)


func _toggle_review_attack() -> void:
	if _field.is_replaying_review():
		_field.stop_review_attack()
		return
	var selected := _review_actions.get_selected_items()
	if selected.is_empty():
		return
	var replay := Review.attack_replay(_review_frames, selected[0])
	var frame := _review_frames[selected[0]]
	if _field.can_replay_support(frame.action) or _field.can_replay_step(frame.action):
		_field.play_review_attack(frame, [frame.action])
	elif not replay.is_empty():
		_field.play_review_attack(replay.frame, replay.attack)
	_refresh_review_replay_button()


func _refresh_review_replay_button() -> void:
	if _review_replay_button == null:
		return
	var playing := _field.is_replaying_review()
	var selected := _review_actions.get_selected_items()
	var event: Dictionary = {} if selected.is_empty() else _review_frames[selected[0]].action
	var supporting := _field.can_replay_support(event)
	var stepping := _field.can_replay_step(event)
	var action := "重放交手"
	if supporting and event.get("type") == "repair":
		action = "重放紧结"
	elif supporting and event.get("charge") == "miss":
		action = "重放冲阵"
	elif stepping:
		action = "重放移步"
	_review_replay_button.text = "停止重放" if playing else action
	_review_replay_button.tooltip_text = "慢放选中的移步和落脚。" if stepping else "慢放选中的出手、接触与退格。"
	_review_replay_button.disabled = event.get("type") != "hit" and not supporting and not stepping


func _set_reviewing(reviewing: bool) -> void:
	if is_instance_valid(_mentor_links):
		_mentor_links.visible = not reviewing
	_battle_footer.visible = not reviewing
	_leave.visible = not reviewing
	_review_button.visible = not reviewing
	_review_footer.visible = reviewing
	if _deployment_goal != null and not _review_rows.is_empty() and _review_rows.back().has("manual_round"):
		_deployment_goal.hide()
	if _court_line != null:
		_court_line.set_line("" if reviewing else _closing_court_line())


func _closing_court_line() -> String:
	return ""


func _show_result() -> void:
	_status.text = "演阵%s · %d 拍" % [_battle.outcome, _battle.tick]
	if not _battle.defeats.is_empty():
		var detail := "收场 · " + "、".join(_battle.defeats) + "退阵"
		_set_hint(detail if _first_contact.is_empty() else "先接敌 · " + _first_contact + "     " + detail)
	_start.text = "重新布阵"


func show_settlement_error(message: String) -> void:
	_timer.stop()
	_set_hint(message)


func _set_hint(message: String) -> void:
	_hint.text = message.replace("\n", "   ·   ") if compact_battle_ui else message
	if compact_battle_ui:
		_hint.tooltip_text = message


func _add_battle_controls(controls: HBoxContainer) -> void:
	if focus_battlefield:
		_deployment_groups.append(controls)
	if compact_battle_ui:
		_phase_controls.add_child(controls)
		return
	var footer := _hint.get_parent() as VBoxContainer
	footer.add_child(controls)
	footer.move_child(controls, _hint.get_index())


func _label(copy: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = copy
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(copy: String, node_name: String, activate: Callable) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = copy
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", XUAN_INK)
	button.add_theme_color_override("font_hover_color", XUAN_JADE)
	button.add_theme_color_override("font_pressed_color", XUAN_JADE)
	button.add_theme_color_override("font_hover_pressed_color", XUAN_INK)
	button.add_theme_color_override("font_focus_color", XUAN_INK)
	button.add_theme_color_override("font_disabled_color", XUAN_MUTE)
	button.add_theme_stylebox_override("normal", _paper(Color(0.97, 0.95, 0.91, 0.78), Color(0.58, 0.66, 0.62, 0.62), 1))
	button.add_theme_stylebox_override("hover", _paper(Color(0.88, 0.95, 0.91, 0.88), Color(0.40, 0.60, 0.52, 0.72), 1))
	button.add_theme_stylebox_override("pressed", _paper(Color(0.82, 0.92, 0.87, 0.92), Color(0.40, 0.60, 0.52, 0.78), 2))
	button.add_theme_stylebox_override("focus", _paper(Color.TRANSPARENT, Color("#c49746"), 2))
	button.add_theme_stylebox_override("disabled", _paper(Color(0.92, 0.91, 0.89, 0.45), Color(0.68, 0.68, 0.65, 0.40), 1))
	button.pressed.connect(activate)
	return button


func _paper(bg: Color, edge: Color, border: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = edge
	style.set_border_width_all(border)
	style.set_corner_radius_all(8)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style
