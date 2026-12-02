extends "res://addons/cultivation_mode/tactical_board.gd"

const BattlePlayback = preload("res://addons/cultivation_mode/battle_playback.gd")

var _playback: BattlePlayback
var _settled_board: Dictionary = {}


func _build() -> void:
	super._build()
	_playback = BattlePlayback.new()
	_playback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_playback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_playback.tiles = _tiles
	_playback.skills = _skill_by_id
	add_child(_playback)
	_playback.hide()
	_playback.frame_changed.connect(_show_playback_frame)
	_playback.finished.connect(_playback_ended)


func _sync() -> void:
	_settled_board = _battle.snapshot()
	super._sync()


func ui_control(id: String) -> Control:
	if id == "BattlePlayback":
		return _playback
	if id == "BattleSkip":
		return _leave if _playback.is_playing() else null
	return super.ui_control(id)


func _apply(result: Dictionary) -> void:
	if result.ok and _play_events(_settled_board, result.get("events", [])):
		return
	super._apply(result)


func _play_events(before: Dictionary, events: Array) -> bool:
	if not _playback.play(before, events):
		return false
	_hover_cells.clear()
	_hover_landing.clear()
	_potential.clear()
	_hovering_tile.clear()
	_routes_overlay.hide()
	_leave.text = "跳过演出"
	_end.disabled = true
	for group: Dictionary in [_units, _actions, _threats, _tiles]:
		for button: Button in group.values():
			button.disabled = true
	return true


func _show_playback_frame(state: Dictionary, moving: Array[String], caption: String) -> void:
	var frame := state.duplicate()
	frame.phase = "playback"
	frame.units = state.units.filter(func(member: Dictionary) -> bool: return member.id not in moving)
	var current_action := _action
	_action = ""
	_sync_tiles(frame)
	_action = current_action
	_feedback.text = caption
	_sync_objective(state)
	for id: String in _units:
		var button: Button = _units[id]
		for member: Dictionary in state.units:
			if member.id == id:
				button.text = "%s · %d/%d\n交手中" % [member.name, member.hp, member.max_hp]
				break


func _playback_ended() -> void:
	_routes_overlay.show()
	_feedback.text = ""
	_sync()


func _leave_battle() -> void:
	if _playback.is_playing():
		_playback.skip()
	else:
		super._leave_battle()


func _preview_tile(tile: Array) -> void:
	if not _playback.is_playing():
		super._preview_tile(tile)


func _clear_preview() -> void:
	if not _playback.is_playing():
		super._clear_preview()
