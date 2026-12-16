extends "res://addons/cultivation_mode/shu_huagang_walker.gd"
## Keep the near walkway and the shops' counters visible in the same frame.

const LAKE_MASK := preload("res://assets/art/hangzhou_lake_street/lake-mask.png")
const WILLOW_MASK := preload("res://assets/art/hangzhou_lake_street/willow-motion-mask.png")
const STREET_PLAYER_VISUAL_SCALE := 3.00
const MARKER_OFFSET_LEFT := {
	"linan_dock": 18.0,
	"linan_walk_to_qiantang": -17.0,
	"linan_tea_ask": 64.0,
	"linan_tea_handoff": 58.0,
	"linan_share_album": 74.0,
	"linan_walk_to_beiwa": 102.0,
	"linan_walk_to_chaotian": 12.0,
	"linan_song_paper": -12.0,
	"linan_song_talk": -34.0,
}

var offer_tea := false
var accept_delivery := false
var show_album := false


func _player_visual_scale() -> float:
	return STREET_PLAYER_VISUAL_SCALE


func _marker_offset(id: String) -> Vector2:
	var offset_left := float(MARKER_OFFSET_LEFT.get(id, 0.0))
	var lift := 155.0 if id.begins_with("linan_song_") else 117.0
	return super._marker_offset(id) - Vector2(offset_left, lift)


func tea_hand_offset(side: float) -> Vector2:
	return Vector2(19.0 * side, -32.0) * (STREET_PLAYER_VISUAL_SCALE / PLAYER_VISUAL_SCALE)


func setup(host: RefCounted, map_id: String, map: Dictionary, font: Font, enabled: bool) -> void:
	super.setup(host, map_id, map, font, enabled)
	var material := _paint.material as ShaderMaterial
	material.set_shader_parameter("painted_willow_mask", WILLOW_MASK)
	material.set_shader_parameter("painted_willow_enabled", true)


func _water_mask() -> Texture2D:
	return LAKE_MASK


func _target_camera() -> Vector2:
	var desired := player_position - view_size * Vector2(0.5, 0.88)
	return desired.clamp(Vector2.ZERO, _world_size() - view_size)


func _present() -> void:
	super._present()
	if not offer_tea and _markers.has("linan_tea_ask"):
		_markers["linan_tea_ask"].hide()
	if not accept_delivery and _markers.has("linan_tea_handoff"):
		_markers["linan_tea_handoff"].hide()
	if not show_album and _markers.has("linan_share_album"):
		_markers["linan_share_album"].hide()
