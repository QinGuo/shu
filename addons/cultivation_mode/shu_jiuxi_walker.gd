extends "res://addons/cultivation_mode/shu_hupao_walker.gd"
## Frame the falls and the near bank together as the player follows the shore.

const WATER_SHADER := preload("res://addons/cultivation_mode/shu_jiuxi_water.gdshader")
const WATER_MASK := preload("res://assets/art/hangzhou_jiuxi/water-mask.png")


func _painting_shader() -> Shader:
	return WATER_SHADER


func setup(host: RefCounted, map_id: String, map: Dictionary, font: Font, enabled: bool) -> void:
	super.setup(host, map_id, map, font, enabled)
	var material := _paint.material as ShaderMaterial
	material.set_shader_parameter("water_mask", _water_mask())


func _water_mask() -> Texture2D:
	return WATER_MASK


func _map_scale() -> float:
	return maxf(size.x / 1320.0, maxf(size.y / 930.0, 0.001))


func _target_camera() -> Vector2:
	var desired := player_position - view_size * Vector2(0.5, 0.90)
	return desired.clamp(Vector2.ZERO, _world_size() - view_size)
