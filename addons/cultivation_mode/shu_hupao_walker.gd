extends "res://addons/cultivation_mode/shu_hangzhou_resident_walker.gd"
## Keep the temple roof and pavilion in view while walking the lower bank.

const PLAYER_VISUAL_SCALE := 1.26


func _player_visual_scale() -> float:
	return PLAYER_VISUAL_SCALE


func _create_stage() -> Node:
	var stage := super._create_stage()
	stage.player_visual_scale = _player_visual_scale()
	return stage


func _create_shadows() -> Node2D:
	var layer := super._create_shadows()
	_contact_shadow.scale = Vector2.ONE * _player_visual_scale()
	return layer


func _marker_offset(id: String) -> Vector2:
	var offset := super._marker_offset(id)
	offset.y -= 18.0
	return offset


func _map_scale() -> float:
	return maxf(size.x / 1150.0, maxf(size.y / 900.0, 0.001))


func _target_camera() -> Vector2:
	var desired := player_position - view_size * 0.5 - Vector2(0, 146)
	return desired.clamp(Vector2.ZERO, _world_size() - view_size)
