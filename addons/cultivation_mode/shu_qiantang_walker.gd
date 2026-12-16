extends "res://addons/cultivation_mode/shu_huagang_walker.gd"

const BASKET := "qiantang_basket_open"
const MARKER_HEAD_GAP := 10.0
const CLEAN_GATE := preload("res://assets/art/hangzhou_qiantang/gate-residents.webp")

var basket_returned := false
var watch_finished := false
var player_perspective: Dictionary


func _painting_texture() -> Texture2D:
	return CLEAN_GATE


func player_height_at(foot_y: float) -> float:
	var far: Array = player_perspective.far
	var near: Array = player_perspective.near
	var depth := clampf(inverse_lerp(float(far[0]), float(near[0]), foot_y), 0.0, 1.0)
	return lerpf(float(far[1]), float(near[1]), depth)


func _target_camera() -> Vector2:
	var camera := super._target_camera()
	var room := (_world_size() - view_size).max(Vector2.ZERO)
	camera.y = maxf(room.y * 0.45, player_position.y - view_size.y + 32.0)
	return camera


func _marker_offset(id: String) -> Vector2:
	var offset := super._marker_offset(id)
	var foot: Array = definition.interactions[id].position
	offset.y += float(player_perspective.model_height) - player_height_at(float(foot[1])) - MARKER_HEAD_GAP
	if id == "qiantang_walk_to_lake":
		offset.x -= 90.0
	return offset


func _present() -> void:
	var proportion := player_height_at(player_position.y) / float(player_perspective.model_height)
	var actor: Node3D = _stage.actors.player
	actor.scale = Vector3.ONE * proportion
	_contact_shadow.scale = Vector2.ONE * _player_visual_scale() * proportion
	super._present()
	if basket_returned:
		_markers[BASKET].hide()
	if watch_finished:
		_markers["qiantang_watch_open"].hide()
