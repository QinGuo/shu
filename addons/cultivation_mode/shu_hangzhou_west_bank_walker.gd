extends "res://addons/cultivation_mode/shu_huagang_walker.gd"
## Use the same foot-depth curve for the hero and the local painting's residents.

const MODEL_HEIGHT := 195.0

var look_up_at_y := -1.0
var valley_mist := false
var lakeside_weather := 0.0


func setup(host: RefCounted, map_id: String, map: Dictionary, font: Font, enabled: bool) -> void:
	super.setup(host, map_id, map, font, enabled)
	var material := _paint.material as ShaderMaterial
	material.set_shader_parameter("valley_mist_enabled", valley_mist)
	material.set_shader_parameter("lakeside_weather", lakeside_weather)


func _target_camera() -> Vector2:
	var room := (_world_size() - view_size).max(Vector2.ZERO)
	var lower_bank_weight := 0.73
	if look_up_at_y >= 0.0:
		lower_bank_weight *= smoothstep(look_up_at_y, look_up_at_y + 136.0, player_position.y)
	return Vector2(clampf(player_position.x - view_size.x * 0.5, 0.0, room.x), room.y * lower_bank_weight)


func _present() -> void:
	var height := _height_at(player_position)
	var actor: Node3D = _stage.actors.player
	actor.scale = Vector3.ONE * height / MODEL_HEIGHT
	_contact_shadow.scale = Vector2.ONE * _player_visual_scale() * height / MODEL_HEIGHT
	super._present()


func _marker_offset(id: String) -> Vector2:
	var offset := super._marker_offset(id)
	var foot: Array = definition.interactions[id].position
	offset.y += MODEL_HEIGHT - _height_at(Vector2(float(foot[0]), float(foot[1]))) - 12.0
	return offset


func _height_at(foot: Vector2) -> float:
	var bounds: Array = resident_layout.depth
	return lerpf(float(bounds[1]), float(bounds[3]),
		clampf(inverse_lerp(float(bounds[0]), float(bounds[2]), foot.y), 0.0, 1.0))
