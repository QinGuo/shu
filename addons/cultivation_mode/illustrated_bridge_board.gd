extends "res://addons/cultivation_mode/bridge_rounds_board.gd"

const Tokens := preload("res://addons/cultivation_mode/bridge_token_layer.gd")
var _figures: Tokens


func _build() -> void:
	super._build()
	_figures = Tokens.new()
	_figures.name = "BridgeFigures"
	_figures.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_figures.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_figures.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_figures)
	move_child(_figures, _playback.get_index())
	_figures.setup(_tiles, _token_overrides())
	_grid.resized.connect(_figures.queue_redraw)
	_playback.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_playback.token_renderer = _figures.draw_moving_token


func _token_overrides() -> Dictionary:
	return {}


func _sync_tiles(state: Dictionary) -> void:
	super._sync_tiles(state)
	var statuses := {}
	for tile: Button in _tiles.values():
		tile.tooltip_text = tile.text
	for member: Dictionary in _figures.present(state):
		var tile: Button = _tiles.get(_key(member.pos))
		if tile != null:
			tile.text = ""
			tile.tooltip_text = "%s · %d/%d" % [member.name, int(member.hp), int(member.max_hp)]
		if not detailed_status or state.phase != "player":
			continue
		if member.team == "player":
			var tags := _ally_status(_battle.unit(member.id), int(state.round))
			if not tags.is_empty():
				statuses[member.id] = "·".join(tags)
		elif member.id == "objective" and int(member.get("cover", 0)) > 0:
			statuses[member.id] = "护篓%d" % int(member.cover)
		if tile != null and statuses.has(member.id):
			tile.tooltip_text += " · " + statuses[member.id]
	_figures.show_statuses(statuses)
	if detailed_status:
		_show_incoming(state)


func _show_incoming(state: Dictionary) -> void:
	_figures.show_incoming(state, _potential if _potential.get("ok", false) else _baseline)


func ui_control(id: String) -> Control:
	if id == "BridgeFigures":
		return _figures
	return super.ui_control(id)
