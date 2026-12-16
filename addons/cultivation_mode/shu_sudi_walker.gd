extends "res://addons/cultivation_mode/shu_huagang_walker.gd"
## Use the lakeside camera and character proportions on the causeway.

const LAKE_MASK := preload("res://assets/art/hangzhou_sudi/lake-mask.png")
const WILLOW_MASK := preload("res://assets/art/hangzhou_sudi/willow-mask.png")


func setup(host: RefCounted, map_id: String, map: Dictionary, font: Font, enabled: bool) -> void:
	super.setup(host, map_id, map, font, enabled)
	var material := _paint.material as ShaderMaterial
	material.set_shader_parameter("painted_willow_enabled", true)
	material.set_shader_parameter("painted_willow_mask", WILLOW_MASK)


func _water_mask() -> Texture2D:
	return LAKE_MASK
