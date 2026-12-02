extends "res://addons/cultivation_mode/illustrated_bridge_board.gd"

const WOOD_SOURCE := "res://assets/art/back_mountain_battle/token-source.json"
const MID := preload("res://assets/art/back_mountain_training/mid.png")
const NEAR := preload("res://assets/art/back_mountain_training/near.png")


func _build() -> void:
	super._build()
	_art.texture = BACKDROP
	for texture: Texture2D in [MID, NEAR]:
		var layer := TextureRect.new()
		layer.texture = texture
		layer.expand_mode = _art.expand_mode
		layer.stretch_mode = _art.stretch_mode
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_art.add_child(layer)


func _token_overrides() -> Dictionary:
	var source: Variant = JSON.parse_string(FileAccess.get_file_as_string(WOOD_SOURCE))
	return source.get("sprites", {}) if source is Dictionary else {}


func _sync_tiles(state: Dictionary) -> void:
	super._sync_tiles(state)
	if not detailed_status:
		_show_incoming(state)


func _show_review() -> void:
	super._show_review()
	_legend.text += " 红签显示预计受伤。"


func _review_title() -> String:
	return "%s复盘" % _presentation.get("title", "后山试剑")


func ui_control(id: String) -> Control:
	return _art if id == "MountainBattleArt" else super.ui_control(id)
