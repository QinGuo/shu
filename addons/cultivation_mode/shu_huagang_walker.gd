extends "res://addons/cultivation_mode/shu_jiuxi_walker.gd"
## Keep the whole painted landscape in view along the near bank.

const POND_MASK := preload("res://assets/art/hangzhou_huagang/pond-mask.png")
const GARDEN_PLAYER_SCALE := 3.00

var water_mask: Texture2D = POND_MASK


func _water_mask() -> Texture2D:
	return water_mask


func _player_visual_scale() -> float:
	return GARDEN_PLAYER_SCALE


func _map_scale() -> float:
	return maxf(size.x / 1536.0, maxf(size.y / 1024.0, 0.001))


func _target_camera() -> Vector2:
	var room := (_world_size() - view_size).max(Vector2.ZERO)
	return Vector2(clampf(player_position.x - view_size.x * 0.5, 0.0, room.x),
		maxf(room.y - 34.0, 0.0))


func _marker_offset(id: String) -> Vector2:
	return super._marker_offset(id) - Vector2(0.0, 96.0)
