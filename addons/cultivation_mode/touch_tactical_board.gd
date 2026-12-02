extends "res://addons/cultivation_mode/animated_tactical_board.gd"

var _review := false
var _pending := ""
var _pending_tile: Array = []
var _pending_revision := -1
var _review_toggle: Button
var _review_row: HBoxContainer
var _confirm: Button
var _cancel: Button
var _mouse_legend := ""
var _compact_sidebar := false


func _build() -> void:
	super._build()
	_compact_sidebar = _threats.size() > 2 or _actions.size() > 10 or _battle.definition.get("shared_teamwork", false)
	_compact_sidebar = _compact_sidebar or _battle.definition.units.any(func(member: Dictionary) -> bool:
		return member.has("familiar_forms") or member.has("varied_forms"))
	if _compact_sidebar:
		_sidebar.add_theme_constant_override("separation", 6)
		_log.max_lines_visible = 2
	_mouse_legend = _legend.text
	_review = DisplayServer.is_touchscreen_available()
	_review_toggle = _button("点按预览", Callable())
	_review_toggle.toggle_mode = true
	_review_toggle.custom_minimum_size.x = 130
	_review_toggle.toggled.connect(_set_review)
	var header := _leave.get_parent()
	header.add_child(_review_toggle)
	header.move_child(_review_toggle, _leave.get_index())

	_review_row = HBoxContainer.new()
	_review_row.add_theme_constant_override("separation", 6)
	_sidebar.add_child(_review_row)
	_sidebar.move_child(_review_row, _end.get_index())
	_cancel = _button("取消", _cancel_pending)
	_confirm = _button("确认落子", _commit_pending)
	_tone(_confirm, Color("#b6d2bb"), JADE, 2)
	for button: Button in [_cancel, _confirm]:
		button.custom_minimum_size.y = 60
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_review_row.add_child(button)
	_show_review()


func ui_control(id: String) -> Control:
	match id:
		"BattleReviewToggle": return _review_toggle
		"BattleConfirm": return _confirm
		"BattleCancel": return _cancel
	return super.ui_control(id)


func _input(event: InputEvent) -> void:
	var touch_source: bool = (event is InputEventScreenTouch and event.device != InputEvent.DEVICE_ID_EMULATION
		or event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device == InputEvent.DEVICE_ID_EMULATION)
	if touch_source and not _review_toggle.button_pressed:
		# Set behavior on press. Wait for release to reflow controls under the pointer.
		_review = true
		if not event.is_pressed():
			_show_review.call_deferred()
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and not _pending.is_empty():
		_cancel_pending()
		get_viewport().set_input_as_handled()


func _set_review(enabled: bool) -> void:
	_review = enabled
	_cancel_pending()
	_show_review()


func _show_review() -> void:
	_review_toggle.set_pressed_no_signal(_review)
	_legend.text = "点格子可先看走位和伤害，再确认。朱格是将受击的位置。" if _review else _mouse_legend
	var tactics := _actions.move.get_parent() as GridContainer
	tactics.columns = 3 if _review or _compact_sidebar else 2
	var button_height := 45
	if _review:
		button_height = 48 if _compact_sidebar else 54
	for button: Button in _actions.values():
		button.custom_minimum_size.y = button_height
	_review_row.visible = _review and not _pending.is_empty()


func _sync() -> void:
	_forget_pending()
	super._sync()
	if _compact_sidebar:
		_log.tooltip_text = _log.text
		_log.text = _battle.state.log.back() if not _battle.state.log.is_empty() else ""
	_review_toggle.disabled = _battle.state.phase != "player"


func _preview_tile(tile: Array) -> void:
	if not _review:
		super._preview_tile(tile)


func _clear_preview() -> void:
	if not _review:
		super._clear_preview()


func _choose_tile(tile: Array) -> void:
	if not _review:
		super._choose_tile(tile)
		return
	if not _can_review():
		return
	if _skill_by_id.get(_action, {}).get("effect") != "swap":
		for unit: Dictionary in _battle.state.units:
			if unit.pos != tile or int(unit.hp) <= 0 or unit.id == _selected:
				continue
			if unit.team == "player" or _action == "move":
				_cancel_pending()
				super._choose_tile(tile)
				return
	super._preview_tile(tile)
	if not _potential.get("ok", false):
		_forget_pending()
		_feedback.text = "此格不能落子。请试试其他格子。"
		return
	_pending_tile = tile.duplicate()
	_prepare("tile", "确认移动" if _action == "move" else "确认出招",
		"已选落脚格，可继续比较。" if _action == "move" else str(_skill_by_id[_action].description))


func _select_action(id: String) -> void:
	if not _review or id != "guard":
		super._select_action(id)
		return
	if not _can_review():
		return
	_cancel_pending()
	var previous := _action
	_action = id
	super._preview_tile(_battle.unit(_selected).pos)
	_action = previous
	if _potential.get("ok", false):
		_prepare("guard", "确认守势", str(_skill_by_id.guard.description))


func _advance() -> void:
	if not _review:
		super._advance()
		return
	if not _can_review():
		return
	_cancel_pending()
	_prepare("round", "确认结束", "核对本轮来势，再确认结束。")


func _can_review() -> bool:
	return _battle.state.phase == "player" and not _playback.is_playing()


func _prepare(command: String, label: String, hint: String) -> void:
	_pending = command
	_pending_revision = int(_battle.state.revision)
	_confirm.text = label
	_confirm.disabled = false
	_cancel.disabled = false
	_feedback.text = hint
	if _compact_sidebar:
		_feedback.hide()
		_log.hide()
	_review_row.show()


func _forget_pending() -> void:
	_pending = ""
	_pending_tile.clear()
	_pending_revision = -1
	_review_row.hide()
	_confirm.disabled = true
	_cancel.disabled = true
	if _compact_sidebar:
		_feedback.show()
		_log.show()


func _cancel_pending() -> void:
	_forget_pending()
	super._clear_preview()
	_feedback.text = ""


func _commit_pending() -> void:
	if not _can_review() or _pending_revision != int(_battle.state.revision):
		_cancel_pending()
		return
	var command := _pending
	var tile := _pending_tile.duplicate()
	_forget_pending()
	match command:
		"tile": super._choose_tile(tile)
		"guard": super._select_action("guard")
		"round": super._advance()


func _apply(result: Dictionary) -> void:
	_forget_pending()
	super._apply(result)
	_review_toggle.disabled = not _can_review()
