extends Node
class_name Hd2dBattleDirector

## Shared Gold-Standard HD-2D Tactical Battle Director for 《蜀 · 蜀山三日》:
## Powers all 4 campaign & practice battlegrounds outside CourtyardHumanStage:
##   1. SwordCourtHd2dStage      ("sword_terrace" / "human"  — 剑坪试招 / 与听岚切磋)
##   2. CourtyardWoodenHd2dStage ("courtyard"     / "wooden" — 木人演阵 / 松院闯阵)
##   3. StoneBridgeHd2dStage     ("stone_bridge"  / "human"  — 石桥演练 / 护药过桥)
##   4. BambooTrialHd2dStage     ("bamboo_ravine" / "wooden" — 竹径守篓 / 后山试剑)
##
## Integrates:
##   - Volumetric normal-mapped HD-2D Standees (2.4x chiaroscuro, 2.5D overhang self-shadow,
##     filmic highlight roll-off, sub-pixel silhouette feather, dorsal turn_back pose)
##   - CourtyardRealismEnhancer multi-arena PBR stonework, celadon roofs, flowing river, wind foliage & 3-shichen weather
##   - Diegetic 3D WuxiaTacticalHexGrid + Hd2dWuxiaVfx Feibai ink slashes, asymmetric hitstop & 0.4ms WuxiaCombatAudio
##   - Spring-damped 360° Keyboard + Mouse + Trackpad Camera Rig + occlusion-aware grounded/docked HP & Qi bars

signal weather_changed(preset_id: String, weather_label: String)
signal camera_view_changed(yaw_deg: float, pitch_deg: float, zoom_ratio: float, is_custom: bool)
signal live_combat_move_cast(actor_index: int, form_id: String, form_label: String)

const Hd2dStandee := preload("res://scripts/chapter1/hd2d_standee_fighter.gd")
const WuxiaVfx := preload("res://scripts/chapter1/hd2d_wuxia_vfx.gd")
const WuxiaHexGrid := preload("res://scripts/chapter1/wuxia_tactical_hex_grid.gd")
const CourtyardRealism := preload("res://scripts/chapter1/courtyard_realism_enhancer.gd")
const WuxiaAudio := preload("res://scripts/chapter1/wuxia_combat_audio.gd")
const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
const SHADER_CINEMATIC_POST := preload("res://scripts/chapter1/hd2d_cinematic_post.gdshader")

const TEX_JIANG_STAND := preload("res://assets/art/chapter1_cast/jiang_idle_unified.webp")
const TEX_JIANG_STAND_NORM := preload("res://assets/art/chapter1_cast/jiang_idle_unified_normal.webp")
const TEX_JIANG_LOCOMOTION := preload("res://assets/art/chapter1_cast/jiang_locomotion.webp")
const TEX_JIANG_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/jiang_locomotion_normal.webp")
const TEX_JIANG_DORSAL_IDLE := preload("res://assets/art/chapter1_cast/jiang_dorsal_idle.webp")
const TEX_JIANG_DORSAL_IDLE_NORM := preload("res://assets/art/chapter1_cast/jiang_dorsal_idle_normal.webp")
const TEX_JIANG_DORSAL_LOCOMOTION := preload("res://assets/art/chapter1_cast/jiang_dorsal_locomotion.webp")
const TEX_JIANG_DORSAL_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/jiang_dorsal_locomotion_normal.webp")
const TEX_TINGLAN_LOCOMOTION := preload("res://assets/art/chapter1_cast/tinglan_locomotion.webp")
const TEX_TINGLAN_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/tinglan_locomotion_normal.webp")
const TEX_YUNZHOU_LOCOMOTION := preload("res://assets/art/chapter1_cast/yunzhou_locomotion.webp")
const TEX_YUNZHOU_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/yunzhou_locomotion_normal.webp")
const TEX_XIAOZHIGE_LOCOMOTION := preload("res://assets/art/chapter1_cast/xiaozhige_locomotion.webp")
const TEX_XIAOZHIGE_LOCOMOTION_NORM := preload("res://assets/art/chapter1_cast/xiaozhige_locomotion_normal.webp")
const TEX_POSES_JIANG := preload("res://assets/art/chapter1_cast/hd2d_poses_jiang.webp")
const TEX_POSES_JIANG_NORM := preload("res://assets/art/chapter1_cast/hd2d_poses_jiang_normal.webp")
const TEX_TINGLAN := preload("res://assets/art/tinglan/back-mountain.webp")
const TEX_TINGLAN_NORM := preload("res://assets/art/tinglan/back-mountain_normal.webp")
const TEX_RIVALS := preload("res://assets/art/shanxia_stone_bridge/token-sample.png")
const TEX_RIVALS_NORM := preload("res://assets/art/shanxia_stone_bridge/token-sample_normal.webp")
const TEX_WOODEN := preload("res://assets/art/back_mountain_battle/wooden-tokens.png")
const TEX_WOODEN_NORM := preload("res://assets/art/back_mountain_battle/wooden-tokens_normal.webp")
const TEX_COMBAT_POSES := preload("res://assets/art/chapter1_cast/hd2d_combat_poses.webp")
const TEX_COMBAT_POSES_NORM := preload("res://assets/art/chapter1_cast/hd2d_combat_poses_normal.webp")

const NO_CELL := Vector2i(-1, -1)
const FORM_LIGHT := Color("#aee7d7")
const HIT_INK := Color("#f3aa88")
const FROST_INK := Color("#8ef6ff")
const STAFF_INK := Color("#ffa438")
const BLADE_INK := Color("#ff2e55")
const PUPPET_INK := Color("#e8b86d")
const GUARD_JADE := Color("#7ef5c8")
const HEAL_INK := Color("#8cf2b8")

const CAM_MIN_PITCH_RAD := deg_to_rad(18.0)
const CAM_MAX_PITCH_RAD := deg_to_rad(66.0)
const CAM_MIN_SIZE := 2.15
const CAM_MAX_SIZE := 11.80
const CAM_PAN_MIN := Vector2(-6.20, -4.80)
const CAM_PAN_MAX := Vector2(6.20, 4.60)

var use_hd2d_standees := true
var arena_mode := "courtyard"
var enemy_kind := "human"
var arena_title_prefix := ""

var _stage: Control
var _standees: Dictionary[int, Hd2dStandee] = {}
var _mesh_3d_roots: Dictionary[int, Array] = {}
var _tag_heights_3d: Dictionary[int, float] = {}
var _tag_heights_2d: Dictionary[int, float] = {}
var _vfx: WuxiaVfx
var _tactical_grid: WuxiaHexGrid
var _realism: CourtyardRealism
var _wuxia_audio: WuxiaAudio
var _post_mat: ShaderMaterial

var _hp_trail_ratio: Dictionary[int, float] = {}
var _hp_trail_hold: Dictionary[int, float] = {}
var _hp_bar_shake: Dictionary[int, float] = {}
var _pops: Array[Dictionary] = []
var _hovered_board_cell := NO_CELL
var _hitstop_remaining := 0.0
var _vignette_alpha := 0.0

var _cam_rig_initialized := false
var _default_cam_target := Vector3(0.05, 0.42, 0.05)
var _default_cam_yaw := 0.34
var _default_cam_pitch := 0.67
var _default_cam_dist := 16.5
var _default_cam_size := 6.20

var _cam_target_goal := Vector3(0.05, 0.42, 0.05)
var _cam_cur_target := Vector3(0.05, 0.42, 0.05)
var _cam_yaw_goal := 0.34
var _cam_cur_yaw := 0.34
var _cam_pitch_goal := 0.67
var _cam_cur_pitch := 0.67
var _cam_size_goal := 6.20
var _cam_cur_size := 6.20

var _cam_cinematic_zoom_mult := 1.0
var _cam_cinematic_focus_offset := Vector3.ZERO
var _cam_punch_offset := Vector3.ZERO
var _cam_punch_zoom := 0.0
var _cam_punch_tween: Tween
var _camera_zoom_tween: Tween

var _cam_orbit_dragging := false
var _cam_pan_dragging := false
var _cam_mouse_press_pos := Vector2.ZERO
var _cam_mouse_button_down := 0
var _cam_hud_toast_timer := 0.0
var _cam_was_custom := false


func bind_stage(stage: Control, p_arena_mode: String, p_enemy_kind: String, p_title_prefix := "") -> void:
	_stage = stage
	arena_mode = p_arena_mode
	enemy_kind = p_enemy_kind
	arena_title_prefix = p_title_prefix


func _unproject_to_stage(cam: Camera3D, world_pos: Vector3) -> Vector2:
	if _stage != null and _stage.has_method("_unproject_to_stage"):
		return _stage.call("_unproject_to_stage", world_pos) as Vector2
	var vp_pt := cam.unproject_position(world_pos)
	var vp := _stage.get("_viewport") as SubViewport if _stage != null else null
	if _stage != null and vp != null and vp.size.x > 0 and vp.size.y > 0 and _stage.size.x > 0.0 and _stage.size.y > 0.0:
		return Vector2(vp_pt.x * (_stage.size.x / float(vp.size.x)), vp_pt.y * (_stage.size.y / float(vp.size.y)))
	return vp_pt


func _stage_to_viewport_point(stage_pos: Vector2) -> Vector2:
	if _stage != null and _stage.has_method("_stage_to_viewport_point"):
		return _stage.call("_stage_to_viewport_point", stage_pos) as Vector2
	var vp := _stage.get("_viewport") as SubViewport if _stage != null else null
	if _stage != null and vp != null and vp.size.x > 0 and vp.size.y > 0 and _stage.size.x > 0.0 and _stage.size.y > 0.0:
		return Vector2(stage_pos.x * (float(vp.size.x) / _stage.size.x), stage_pos.y * (float(vp.size.y) / _stage.size.y))
	return stage_pos


func setup(stage: Control, p_arena_mode: String, p_enemy_kind: String, p_title_prefix := "") -> void:
	bind_stage(stage, p_arena_mode, p_enemy_kind, p_title_prefix)

	var vp := _stage.get("_viewport") as SubViewport
	var world := _stage.get("_world") as Node3D
	var cam := _stage.get("_camera") as Camera3D
	var grid_mesh := _stage.get("_grid") as MeshInstance3D
	var battle: RefCounted = _stage.get("_battle")

	if grid_mesh != null and use_hd2d_standees:
		grid_mesh.visible = false
	if vp != null:
		vp.msaa_3d = Viewport.MSAA_4X
		vp.positional_shadow_atlas_size = 4096
		var vp_tex := vp.get_texture()
		for ch in _stage.get_children():
			if ch is TextureRect and (ch as TextureRect).texture == vp_tex:
				_post_mat = ShaderMaterial.new()
				_post_mat.shader = SHADER_CINEMATIC_POST
				(ch as TextureRect).material = _post_mat
				break
	if cam != null:
		cam.near = 0.45
		cam.far = 54.0
		_ensure_camera_rig_initialized()
	RenderingServer.directional_shadow_atlas_set_size(4096, true)

	_realism = CourtyardRealism.new()
	_realism.name = "CourtyardRealismEnhancer"
	world.add_child(_realism)
	_realism.setup_arena(world, battle, Callable(_stage, "_world_position"), arena_mode)

	_tactical_grid = WuxiaHexGrid.new()
	_tactical_grid.name = "WuxiaTacticalHexGrid"
	world.add_child(_tactical_grid)
	_tactical_grid.setup(battle.board_size, battle.obstacles)

	_vfx = WuxiaVfx.new()
	_vfx.name = "Hd2dWuxiaVfx"
	world.add_child(_vfx)
	_vfx.setup(world, cam, _stage)

	_wuxia_audio = WuxiaAudio.new()
	_wuxia_audio.name = "WuxiaCombatAudio"
	_stage.add_child(_wuxia_audio)
	_wuxia_audio.set_audio_enabled(bool(_stage.get("battle_audio_enabled")))

	# Re-capture 3D figure children AFTER CourtyardRealismEnhancer (e.g. Blender_Prop_MartialPalisade on pine_gate!)
	var figures: Array = _stage.get("_figures")
	for idx in figures.size():
		_refresh_3d_roots_and_sync_mode(idx)
		if _standees.has(idx):
			_standees[idx].set_vfx_director(_vfx)

	var init_preset := _infer_initial_weather_preset()
	set_courtyard_weather(init_preset)
	sync_resting_hex_grid(0)


func _infer_initial_weather_preset() -> String:
	var hr := ""
	if _stage.get("bridge_hour") != null and not str(_stage.get("bridge_hour")).is_empty():
		hr = str(_stage.get("bridge_hour"))
	elif _stage.get("courtyard_hour") != null and not str(_stage.get("courtyard_hour")).is_empty():
		hr = str(_stage.get("courtyard_hour"))
	if "酉时" in hr:
		return "night_rain"
	if "申时" in hr:
		return "sunset_glow"
	return "morning_clear"


func register_fighter(index: int) -> void:
	var figures: Array = _stage.get("_figures")
	var cam := _stage.get("_camera") as Camera3D
	if index < 0 or index >= figures.size():
		return
	var figure := figures[index] as Node3D
	var mesh_children: Array = []
	for child in figure.get_children():
		mesh_children.append(child)
	_mesh_3d_roots[index] = mesh_children
	_tag_heights_3d[index] = float(figure.get_meta("tag_height", 1.62 if index == 0 else 1.44))

	var spec := _standee_spec_for(index)
	if not spec.is_empty():
		var standee := Hd2dStandee.new()
		standee.name = "Hd2dStandee_%d" % index
		figure.add_child(standee)
		standee.setup(spec, cam, float(index) * 1.45, _vfx)
		standee.set_century_park_cd_enabled(true)
		_standees[index] = standee
		var fig_scale := maxf(0.1, figure.scale.y)
		_tag_heights_2d[index] = (float(spec.get("height", 1.54)) + 0.14) / fig_scale

	_sync_fighter_visual_mode(index)


func _refresh_3d_roots_and_sync_mode(index: int) -> void:
	var figures: Array = _stage.get("_figures")
	if index < 0 or index >= figures.size():
		return
	var figure := figures[index] as Node3D
	var mesh_children: Array = []
	for child in figure.get_children():
		if not (child is Hd2dStandee):
			mesh_children.append(child)
	_mesh_3d_roots[index] = mesh_children
	_sync_fighter_visual_mode(index)


static func _make_7pose_row(tex: Texture2D, norm_tex: Texture2D, row_idx: int, body_px := 430.0) -> Dictionary:
	const KEYS := ["windup", "strike_a", "strike_b", "finisher", "turn_back", "guard_brace", "hit_recoil"]
	var out: Dictionary = {}
	var oy := row_idx * 544
	for col_i in KEYS.size():
		out[KEYS[col_i]] = {
			"tex": tex,
			"normal_tex": norm_tex,
			"region": Rect2(col_i * 512, oy, 512, 526),
			"body_px": body_px,
		}
	return out


func _standee_spec_for(index: int) -> Dictionary:
	var battle: RefCounted = _stage.get("_battle")
	if battle == null or index < 0 or index >= battle.units.size():
		return {}
	var unit: Dictionary = battle.units[index]
	var id := str(unit.get("id", ""))
	var team_sign := 1.0 if int(unit.get("team", 0)) == 0 else -1.0

	if id == "jiang" or (index == 0 and id.is_empty()):
		return {
			"idle_tex": TEX_JIANG_STAND,
			"idle_normal_tex": TEX_JIANG_STAND_NORM,
			"weapon_style": "sword",
			"animated_jiang_cycle": false,
			"ink_contrast": 1.06,
			"attack_poses": _make_7pose_row(TEX_POSES_JIANG, TEX_POSES_JIANG_NORM, 0, 409.0),
			"locomotion_tex": TEX_JIANG_LOCOMOTION,
			"locomotion_normal_tex": TEX_JIANG_LOCOMOTION_NORM,
			"dorsal_idle_tex": TEX_JIANG_DORSAL_IDLE,
			"dorsal_idle_normal_tex": TEX_JIANG_DORSAL_IDLE_NORM,
			"dorsal_locomotion_tex": TEX_JIANG_DORSAL_LOCOMOTION,
			"dorsal_locomotion_normal_tex": TEX_JIANG_DORSAL_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"natural_facing": 1.0,
			"initial_facing": team_sign,
			"height": 1.66,
		}
	if id == "tinglan":
		return {
			"idle_tex": TEX_COMBAT_POSES,
			"idle_normal_tex": TEX_COMBAT_POSES_NORM,
			"idle_region": Rect2(103, 106, 471, 816),
			"weapon_style": "frost",
			"ink_contrast": 1.03,
			"locomotion_tex": TEX_TINGLAN_LOCOMOTION,
			"locomotion_normal_tex": TEX_TINGLAN_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"attack_poses": {
				"windup": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(0, 0, 900, 926), "body_px": 816.0},
				"strike_a": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(900, 0, 900, 926), "body_px": 816.0},
				"strike_b": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(1800, 0, 900, 926), "body_px": 816.0},
				"finisher": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(2700, 0, 900, 926), "body_px": 816.0},
				"turn_back": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(3600, 0, 900, 926), "body_px": 816.0},
				"guard_brace": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(4500, 0, 900, 926), "body_px": 816.0},
				"hit_recoil": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(5400, 0, 900, 926), "body_px": 816.0},
			},
			"natural_facing": 1.0,
			"initial_facing": team_sign,
			"height": 1.60,
		}
	if id == "basket":
		return {
			"idle_tex": TEX_RIVALS,
			"idle_normal_tex": TEX_RIVALS_NORM,
			"idle_region": Rect2(1271, 360, 398, 442),
			"weapon_style": "sword",
			"ink_contrast": 1.04,
			"idle_weight": 0.0,
			"natural_facing": 1.0,
			"initial_facing": 1.0,
			"height": 0.74,
		}
	if id == "pine_gate":
		return {
			"idle_tex": TEX_WOODEN,
			"idle_normal_tex": TEX_WOODEN_NORM,
			"idle_region": Rect2(699, 791, 470, 364),
			"weapon_style": "staff",
			"ink_contrast": 1.05,
			"idle_weight": 0.0,
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.04,
		}
	if enemy_kind == "human" and id in ["ram", "staff_disciple"]:
		return {
			"idle_tex": TEX_COMBAT_POSES,
			"idle_normal_tex": TEX_COMBAT_POSES_NORM,
			"idle_region": Rect2(145, 1121, 665, 744),
			"weapon_style": "staff",
			"ink_contrast": 1.06,
			"locomotion_tex": TEX_YUNZHOU_LOCOMOTION,
			"locomotion_normal_tex": TEX_YUNZHOU_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"attack_poses": {
				"windup": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(0, 960, 900, 926), "body_px": 744.0},
				"strike_a": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(900, 960, 900, 926), "body_px": 744.0},
				"strike_b": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(1800, 960, 900, 926), "body_px": 744.0},
				"finisher": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(2700, 960, 900, 926), "body_px": 744.0},
				"turn_back": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(3600, 960, 900, 926), "body_px": 744.0},
				"guard_brace": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(4500, 960, 900, 926), "body_px": 744.0},
				"hit_recoil": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(5400, 960, 900, 926), "body_px": 744.0},
			},
			"natural_facing": -1.0,
			"initial_facing": team_sign,
			"height": 1.64,
		}
	if enemy_kind == "human" and id in ["sweep", "blade_disciple"]:
		return {
			"idle_tex": TEX_COMBAT_POSES,
			"idle_normal_tex": TEX_COMBAT_POSES_NORM,
			"idle_region": Rect2(107, 2086, 609, 738),
			"weapon_style": "blade",
			"ink_contrast": 1.06,
			"locomotion_tex": TEX_XIAOZHIGE_LOCOMOTION,
			"locomotion_normal_tex": TEX_XIAOZHIGE_LOCOMOTION_NORM,
			"locomotion_cell_size": Vector2(256.0, 288.0),
			"locomotion_body_px": 236.0,
			"locomotion_walk_frames": 6,
			"locomotion_run_frames": 6,
			"attack_poses": {
				"windup": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(0, 1920, 900, 926), "body_px": 738.0},
				"strike_a": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(900, 1920, 900, 926), "body_px": 738.0},
				"strike_b": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(1800, 1920, 900, 926), "body_px": 738.0},
				"finisher": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(2700, 1920, 900, 926), "body_px": 738.0},
				"turn_back": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(3600, 1920, 900, 926), "body_px": 738.0},
				"guard_brace": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(4500, 1920, 900, 926), "body_px": 738.0},
				"hit_recoil": {"tex": TEX_COMBAT_POSES, "normal_tex": TEX_COMBAT_POSES_NORM, "region": Rect2(5400, 1920, 900, 926), "body_px": 738.0},
			},
			"natural_facing": -1.0,
			"initial_facing": team_sign,
			"height": 1.64,
		}
	if id in ["ram", "center_dummy"]:
		return {
			"idle_tex": TEX_WOODEN,
			"idle_normal_tex": TEX_WOODEN_NORM,
			"idle_region": Rect2(134, 82, 425, 499),
			"weapon_style": "staff",
			"ink_contrast": 1.05,
			"idle_weight": 0.22,
			"natural_facing": -1.0,
			"initial_facing": team_sign,
			"height": 1.40,
		}
	if id in ["sweep", "south_dummy"]:
		return {
			"idle_tex": TEX_WOODEN,
			"idle_normal_tex": TEX_WOODEN_NORM,
			"idle_region": Rect2(706, 61, 496, 521),
			"weapon_style": "staff",
			"ink_contrast": 1.05,
			"idle_weight": 0.22,
			"natural_facing": -1.0,
			"initial_facing": team_sign,
			"height": 1.44,
		}
	if id == "north_dummy":
		return {
			"idle_tex": TEX_WOODEN,
			"idle_normal_tex": TEX_WOODEN_NORM,
			"idle_region": Rect2(198, 652, 242, 544),
			"weapon_style": "sword",
			"ink_contrast": 1.05,
			"idle_weight": 0.16,
			"natural_facing": -1.0,
			"initial_facing": team_sign,
			"height": 1.44,
		}
	return {}


func set_battle_audio_enabled(enabled: bool) -> void:
	if _wuxia_audio != null:
		_wuxia_audio.set_audio_enabled(enabled)


func cycle_courtyard_weather() -> String:
	if _realism == null:
		return "辰时·晨光"
	var info := _realism.cycle_weather_preset()
	_apply_weather_info(info)
	return str(info.get("label", "辰时·晨光"))


func set_courtyard_weather(preset_id: String) -> String:
	if _realism == null:
		return "辰时·晨光"
	var info := _realism.set_weather_preset(preset_id)
	_apply_weather_info(info)
	return str(info.get("label", "辰时·晨光"))


func current_weather_preset() -> String:
	return _realism.current_weather_preset() if _realism != null else "morning_clear"


func _apply_weather_info(info: Dictionary) -> void:
	var pid := str(info.get("preset", "morning_clear"))
	var lbl := str(info.get("label", "辰时·晨光"))
	var env_t: Color = info.get("env_tint", Color.WHITE)
	var rim_c: Color = info.get("rim_col", Color(1.0, 0.9, 0.7, 0.30))
	var wet := float(info.get("wet_sheen", 0.0))
	var svec: Vector2 = info.get("sun_shadow_vec", Vector2(0.56, -0.48))
	var salpha := float(info.get("sun_shadow_alpha", 0.38))
	for idx: int in _standees:
		_standees[idx].set_weather_lighting(env_t, rim_c, wet, svec, salpha)
	if _vfx != null:
		_vfx.set_lighting_baseline(
			float(info.get("sun_energy", 1.34)),
			float(info.get("amb_energy", 0.36)),
			info.get("amb_color", Color("#6f86a3"))
		)
	if _wuxia_audio != null:
		_wuxia_audio.set_wet_rain_mode(wet > 0.5)
	if _post_mat != null:
		_post_mat.set_shader_parameter("cas_sharp", _effective_post_cas_sharp())
		match pid:
			"sunset_glow":
				_post_mat.set_shader_parameter("bloom_strength", 0.10)
				_post_mat.set_shader_parameter("bloom_threshold", 0.89)
				_post_mat.set_shader_parameter("shadow_grade", Vector3(0.93, 0.92, 1.05))
				_post_mat.set_shader_parameter("highlight_grade", Vector3(1.09, 0.97, 0.88))
				_post_mat.set_shader_parameter("saturation_boost", 1.12)
				_post_mat.set_shader_parameter("contrast_boost", 1.05)
			"night_rain":
				_post_mat.set_shader_parameter("bloom_strength", 0.11)
				_post_mat.set_shader_parameter("bloom_threshold", 0.88)
				_post_mat.set_shader_parameter("shadow_grade", Vector3(0.90, 0.95, 1.08))
				_post_mat.set_shader_parameter("highlight_grade", Vector3(1.08, 0.99, 0.88))
				_post_mat.set_shader_parameter("saturation_boost", 1.06)
				_post_mat.set_shader_parameter("contrast_boost", 1.05)
			_:
				_post_mat.set_shader_parameter("bloom_strength", 0.07)
				_post_mat.set_shader_parameter("bloom_threshold", 0.92)
				_post_mat.set_shader_parameter("shadow_grade", Vector3(0.95, 0.99, 1.04))
				_post_mat.set_shader_parameter("highlight_grade", Vector3(1.05, 1.01, 0.95))
				_post_mat.set_shader_parameter("saturation_boost", 1.08)
				_post_mat.set_shader_parameter("contrast_boost", 1.04)
	weather_changed.emit(pid, lbl)


func set_hd2d_mode(enabled: bool) -> void:
	use_hd2d_standees = enabled
	var grid_mesh := _stage.get("_grid") as MeshInstance3D
	var in_cutscene := _is_cutscene_or_arrival_active()
	if _tactical_grid != null:
		_tactical_grid.visible = enabled and not in_cutscene
	if grid_mesh != null:
		grid_mesh.visible = (not enabled) and not in_cutscene
	var figures: Array = _stage.get("_figures")
	for index in figures.size():
		_sync_fighter_visual_mode(index)
	_stage.call("_update_tags")
	var sl := _stage.get("_strike_layer") as Control
	if sl != null:
		sl.queue_redraw()


func _sync_fighter_visual_mode(index: int) -> void:
	if not _standees.has(index):
		return
	var figures: Array = _stage.get("_figures")
	if index < 0 or index >= figures.size():
		return
	var show_2d := use_hd2d_standees
	_standees[index].visible = show_2d
	if show_2d:
		_standees[index].reset_pose()
	for node in _mesh_3d_roots.get(index, []):
		if is_instance_valid(node) and node is Node3D:
			(node as Node3D).visible = not show_2d
	(figures[index] as Node3D).set_meta("tag_height", _tag_heights_2d[index] if show_2d else _tag_heights_3d[index])


func _is_cutscene_or_arrival_active() -> bool:
	if bool(_stage.get("_closing_active")) or bool(_stage.get("_duel_arrival_active")):
		return true
	if _stage.get("_arrival_active") != null and bool(_stage.get("_arrival_active")):
		return true
	return false


func sync_cutscene_visibility() -> void:
	var hide_grid := _is_cutscene_or_arrival_active()
	var grid_mesh := _stage.get("_grid") as MeshInstance3D
	if _tactical_grid != null:
		_tactical_grid.visible = use_hd2d_standees and not hide_grid
	if grid_mesh != null and use_hd2d_standees:
		grid_mesh.visible = false


# ==============================================================================
# 360-DEGREE KEYBOARD + MOUSE + TRACKPAD CAMERA RIG
# ==============================================================================
func _ensure_camera_rig_initialized() -> void:
	var cam := _stage.get("_camera") as Camera3D
	if cam == null:
		return
	var wide_xf: Transform3D = _stage.get("_wide_camera_transform")
	var arm: Vector3 = wide_xf.basis.z.normalized()
	if arm.length_squared() < 0.01:
		arm = Vector3(0.32, 0.62, 0.72).normalized()
	_default_cam_pitch = clampf(asin(clampf(arm.y, 0.25, 0.92)), CAM_MIN_PITCH_RAD, CAM_MAX_PITCH_RAD)
	_default_cam_yaw = atan2(arm.x, arm.z)
	_default_cam_target = Vector3(0.05, 0.38, 0.0)
	if arena_mode == "sword_terrace":
		_default_cam_target = Vector3(-0.10, 0.36, -0.25)
	elif arena_mode == "bamboo_ravine":
		_default_cam_target = Vector3(0.08, 0.34, -0.28)
	var live := bool(_stage.get("_live_battle"))
	var wide_sz := float(_stage.call("_wide_camera_size"))
	_default_cam_size = clampf(cam.size if cam.size > 1.0 else wide_sz, 4.60, 9.20) if live else clampf(wide_sz * 0.94, 5.40, 8.20)
	if not _cam_rig_initialized:
		_cam_rig_initialized = true
		_cam_target_goal = _default_cam_target
		_cam_cur_target = _default_cam_target
		_cam_yaw_goal = _default_cam_yaw
		_cam_cur_yaw = _default_cam_yaw
		_cam_pitch_goal = _default_cam_pitch
		_cam_cur_pitch = _default_cam_pitch
		_cam_size_goal = _default_cam_size
		_cam_cur_size = _default_cam_size
		_apply_camera_rig()


func on_fit_camera() -> void:
	var cam := _stage.get("_camera") as Camera3D
	if cam == null:
		return
	var was_custom := is_camera_view_modified()
	var rev_frame: Dictionary = _stage.get("_review_frame")
	var ent_from: Dictionary = _stage.get("_entrance_camera_from")
	_ensure_camera_rig_initialized()
	if not was_custom and rev_frame.is_empty() and not _is_cutscene_or_arrival_active():
		_default_cam_size = clampf(cam.size, 4.50, 9.20)
		_cam_size_goal = _default_cam_size
		_cam_cur_size = _default_cam_size
	if rev_frame.is_empty() and ent_from.is_empty() and not _is_cutscene_or_arrival_active():
		_apply_camera_rig()


func is_camera_view_modified() -> bool:
	if not _cam_rig_initialized:
		return false
	var dyaw := absf(angle_difference(_default_cam_yaw, _cam_yaw_goal))
	var dpitch := absf(_cam_pitch_goal - _default_cam_pitch)
	var dsz := absf(_cam_size_goal - _default_cam_size)
	var dpan := Vector2(_cam_target_goal.x - _default_cam_target.x, _cam_target_goal.z - _default_cam_target.z).length()
	return dyaw > 0.03 or dpitch > 0.03 or dsz > 0.14 or dpan > 0.15


func get_camera_rig_state() -> Dictionary:
	_ensure_camera_rig_initialized()
	return {
		"yaw_deg": rad_to_deg(_cam_cur_yaw),
		"pitch_deg": rad_to_deg(_cam_cur_pitch),
		"size": _cam_cur_size,
		"zoom_ratio": _default_cam_size / maxf(0.5, _cam_cur_size),
		"target": _cam_cur_target,
		"is_custom": is_camera_view_modified(),
	}


func reset_camera_view(instant := false) -> void:
	_ensure_camera_rig_initialized()
	_cam_target_goal = _default_cam_target
	_cam_yaw_goal = _cam_cur_yaw + angle_difference(_cam_cur_yaw, _default_cam_yaw)
	_cam_pitch_goal = _default_cam_pitch
	_cam_size_goal = _default_cam_size
	_cam_hud_toast_timer = 1.45
	if instant:
		_cam_cur_target = _default_cam_target
		_cam_cur_yaw = _default_cam_yaw
		_cam_yaw_goal = _default_cam_yaw
		_cam_cur_pitch = _default_cam_pitch
		_cam_cur_size = _default_cam_size
		_apply_camera_rig()
	_emit_camera_state_if_needed(true)


func orbit_camera(yaw_delta_rad: float, pitch_delta_rad: float, instant := false) -> void:
	_ensure_camera_rig_initialized()
	_cam_yaw_goal += yaw_delta_rad
	_cam_pitch_goal = clampf(_cam_pitch_goal + pitch_delta_rad, CAM_MIN_PITCH_RAD, CAM_MAX_PITCH_RAD)
	_cam_hud_toast_timer = 1.75
	if instant:
		_cam_cur_yaw = _cam_yaw_goal
		_cam_cur_pitch = _cam_pitch_goal
		_apply_camera_rig()
	_emit_camera_state_if_needed()


func pan_camera_world(world_xz_delta: Vector2, instant := false) -> void:
	_ensure_camera_rig_initialized()
	_cam_target_goal.x = clampf(_cam_target_goal.x + world_xz_delta.x, CAM_PAN_MIN.x, CAM_PAN_MAX.x)
	_cam_target_goal.z = clampf(_cam_target_goal.z + world_xz_delta.y, CAM_PAN_MIN.y, CAM_PAN_MAX.y)
	_cam_hud_toast_timer = 1.75
	if instant:
		_cam_cur_target = _cam_target_goal
		_apply_camera_rig()
	_emit_camera_state_if_needed()


func pan_camera_screen(screen_delta: Vector2) -> void:
	var cam := _stage.get("_camera") as Camera3D
	var vp := _stage.get("_viewport") as SubViewport
	if cam == null or vp == null:
		return
	_ensure_camera_rig_initialized()
	var m_per_px: float = cam.size / maxf(1.0, _stage.size.y)
	var cam_r := Vector3(cam.global_basis.x.x, 0.0, cam.global_basis.x.z)
	cam_r = cam_r.normalized() if cam_r.length_squared() > 0.0001 else Vector3.RIGHT
	var cam_fwd := Vector3(-cam.global_basis.z.x, 0.0, -cam.global_basis.z.z)
	cam_fwd = cam_fwd.normalized() if cam_fwd.length_squared() > 0.0001 else Vector3.FORWARD
	var sin_p: float = maxf(0.32, sin(_cam_cur_pitch))
	var move_3d: Vector3 = -cam_r * (screen_delta.x * m_per_px) + cam_fwd * (screen_delta.y * m_per_px / sin_p)
	_cam_target_goal.x = clampf(_cam_target_goal.x + move_3d.x, CAM_PAN_MIN.x, CAM_PAN_MAX.x)
	_cam_target_goal.z = clampf(_cam_target_goal.z + move_3d.z, CAM_PAN_MIN.y, CAM_PAN_MAX.y)
	_cam_cur_target = _cam_cur_target.lerp(_cam_target_goal, 0.65)
	_cam_hud_toast_timer = 1.75
	_apply_camera_rig()
	_emit_camera_state_if_needed()


func zoom_camera(step_factor: float, anchor_screen := Vector2(-1.0, -1.0), instant := false) -> void:
	var cam := _stage.get("_camera") as Camera3D
	if cam == null:
		return
	_ensure_camera_rig_initialized()
	var old_goal := _cam_size_goal
	var new_goal := clampf(old_goal * step_factor, CAM_MIN_SIZE, CAM_MAX_SIZE)
	if absf(new_goal - old_goal) < 0.001:
		return
	if anchor_screen.x >= 0.0 and anchor_screen.y >= 0.0 and new_goal < old_goal:
		var vp_anchor := _stage_to_viewport_point(anchor_screen)
		var ray_o := cam.project_ray_origin(vp_anchor)
		var ray_d := cam.project_ray_normal(vp_anchor)
		if absf(ray_d.y) > 0.06:
			var t_hit := (_default_cam_target.y - ray_o.y) / ray_d.y
			var hit_pt := ray_o + ray_d * t_hit
			var pull := clampf((1.0 - new_goal / maxf(0.1, old_goal)) * 0.58, 0.0, 0.45)
			_cam_target_goal.x = clampf(lerpf(_cam_target_goal.x, hit_pt.x, pull), CAM_PAN_MIN.x, CAM_PAN_MAX.x)
			_cam_target_goal.z = clampf(lerpf(_cam_target_goal.z, hit_pt.z, pull), CAM_PAN_MIN.y, CAM_PAN_MAX.y)
	_cam_size_goal = new_goal
	_cam_hud_toast_timer = 1.75
	if instant:
		_cam_cur_size = _cam_size_goal
		_cam_cur_target = _cam_target_goal
		_apply_camera_rig()
	_emit_camera_state_if_needed()


func _emit_camera_state_if_needed(force := false) -> void:
	var cur_custom := is_camera_view_modified()
	if force or cur_custom != _cam_was_custom or _cam_hud_toast_timer > 1.65:
		_cam_was_custom = cur_custom
		camera_view_changed.emit(
			rad_to_deg(_cam_cur_yaw),
			rad_to_deg(_cam_cur_pitch),
			_default_cam_size / maxf(0.5, _cam_cur_size),
			cur_custom
		)


func _apply_camera_rig() -> void:
	var cam := _stage.get("_camera") as Camera3D
	if cam == null or not _cam_rig_initialized:
		return
	var rev_frame: Dictionary = _stage.get("_review_frame")
	var ent_from: Dictionary = _stage.get("_entrance_camera_from")
	if not rev_frame.is_empty() or not ent_from.is_empty() or _is_cutscene_or_arrival_active():
		return
	var sx := sin(_cam_cur_yaw)
	var cz := cos(_cam_cur_yaw)
	# Auto-elevate minimum pitch behind North galleries/ravine canopies so fighters never get occluded!
	var back_roof := 0.0
	if arena_mode in ["courtyard", "sword_terrace"]:
		back_roof = clampf(maxf((-cz - 0.15) / 0.65, (-sx - 0.58) / 0.38 if arena_mode == "courtyard" else 0.0), 0.0, 1.0)
	elif arena_mode == "bamboo_ravine":
		back_roof = clampf((-cz - 0.25) / 0.65, 0.0, 0.85)
	var min_clear_pitch := lerpf(CAM_MIN_PITCH_RAD, deg_to_rad(39.0), back_roof)
	var eff_pitch := clampf(maxf(min_clear_pitch, _cam_cur_pitch), CAM_MIN_PITCH_RAD, CAM_MAX_PITCH_RAD)
	var cp := cos(eff_pitch)
	var arm := Vector3(sx * cp, sin(eff_pitch), cz * cp).normalized()
	var focus_pt := _cam_cur_target + _cam_cinematic_focus_offset + _cam_punch_offset
	var cam_pos := focus_pt + arm * _default_cam_dist
	cam.look_at_from_position(cam_pos, focus_pt, Vector3.UP)
	cam.size = clampf(_cam_cur_size * _cam_cinematic_zoom_mult + _cam_punch_zoom, CAM_MIN_SIZE * 0.85, CAM_MAX_SIZE * 1.05)


func trigger_camera_punch(impact_dir: Vector3, strength := 0.09, zoom_delta := -0.15, duration := 0.28) -> void:
	var cam := _stage.get("_camera") as Camera3D
	if cam == null:
		return
	_ensure_camera_rig_initialized()
	if _cam_punch_tween != null and _cam_punch_tween.is_valid():
		_cam_punch_tween.kill()
	var right: Vector3 = cam.global_basis.x
	var up: Vector3 = cam.global_basis.y
	var dir_n: Vector3 = impact_dir.normalized() if impact_dir.length_squared() > 0.001 else (right + up * 0.35).normalized()
	var sx: float = dir_n.dot(right)
	var sy: float = dir_n.dot(up)
	if absf(sx) < 0.15 and absf(sy) < 0.15:
		sx = 0.85
		sy = -0.35
	var punch_vec: Vector3 = (right * sx + up * sy).normalized() * clampf(strength, 0.0, 0.24)
	var clamped_zoom: float = clampf(zoom_delta, -0.32, 0.20)

	_cam_punch_tween = create_tween()
	_cam_punch_tween.tween_property(self, "_cam_punch_offset", punch_vec, 0.024).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	if clamped_zoom != 0.0:
		_cam_punch_tween.parallel().tween_property(self, "_cam_punch_zoom", clamped_zoom, 0.040).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_cam_punch_tween.tween_property(self, "_cam_punch_offset", -punch_vec * 0.56, 0.036).set_trans(Tween.TRANS_SINE)
	_cam_punch_tween.tween_property(self, "_cam_punch_offset", punch_vec * 0.32, 0.038).set_trans(Tween.TRANS_SINE)
	_cam_punch_tween.tween_property(self, "_cam_punch_offset", -punch_vec * 0.14, 0.040).set_trans(Tween.TRANS_SINE)
	_cam_punch_tween.tween_property(self, "_cam_punch_offset", Vector3.ZERO, 0.052).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if clamped_zoom != 0.0:
		_cam_punch_tween.tween_interval(maxf(0.02, duration - 0.22))
		_cam_punch_tween.tween_property(self, "_cam_punch_zoom", 0.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cam_punch_tween.tween_callback(func() -> void:
		_cam_punch_offset = Vector3.ZERO
		_cam_punch_zoom = 0.0
	)


func pulse_cinematic_camera(focus_world: Vector3, zoom_factor := 0.86, hold_sec := 0.38) -> void:
	var cam := _stage.get("_camera") as Camera3D
	if cam == null:
		return
	_ensure_camera_rig_initialized()
	if _camera_zoom_tween != null and _camera_zoom_tween.is_valid():
		_camera_zoom_tween.kill()
	var focus_delta := (focus_world - _cam_target_goal) * 0.26
	focus_delta.y = 0.0
	_camera_zoom_tween = create_tween()
	_camera_zoom_tween.set_parallel(true)
	_camera_zoom_tween.tween_property(self, "_cam_cinematic_zoom_mult", clampf(zoom_factor, 0.74, 1.05), 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_camera_zoom_tween.tween_property(self, "_cam_cinematic_focus_offset", focus_delta, 0.16).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_camera_zoom_tween.tween_property(self, "_vignette_alpha", 0.30, 0.16)
	_camera_zoom_tween.chain().tween_interval(hold_sec)
	_camera_zoom_tween.chain().set_parallel(true)
	_camera_zoom_tween.tween_property(self, "_cam_cinematic_zoom_mult", 1.0, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_camera_zoom_tween.tween_property(self, "_cam_cinematic_focus_offset", Vector3.ZERO, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_camera_zoom_tween.tween_property(self, "_vignette_alpha", 0.0, 0.26)


func _poll_keyboard_camera(delta: float) -> void:
	var cam := _stage.get("_camera") as Camera3D
	var rev_frame: Dictionary = _stage.get("_review_frame")
	if not _stage.is_visible_in_tree() or cam == null or not rev_frame.is_empty() or _is_cutscene_or_arrival_active():
		return
	if Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_META) or Input.is_key_pressed(KEY_ALT):
		return
	var shift_held := Input.is_key_pressed(KEY_SHIFT)

	var pan_in := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_I) or (not shift_held and Input.is_key_pressed(KEY_UP)):
		pan_in.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_K) or (not shift_held and Input.is_key_pressed(KEY_DOWN)):
		pan_in.y -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_L) or (not shift_held and Input.is_key_pressed(KEY_RIGHT)):
		pan_in.x += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_J) or (not shift_held and Input.is_key_pressed(KEY_LEFT)):
		pan_in.x -= 1.0
	if pan_in.length_squared() > 0.01:
		pan_in = pan_in.normalized()
		var speed_scale := (_cam_cur_size / 5.80) * (7.2 if shift_held else 4.6) * delta
		var cam_r := Vector3(cam.global_basis.x.x, 0.0, cam.global_basis.x.z)
		cam_r = cam_r.normalized() if cam_r.length_squared() > 0.0001 else Vector3.RIGHT
		var cam_fwd := Vector3(-cam.global_basis.z.x, 0.0, -cam.global_basis.z.z)
		cam_fwd = cam_fwd.normalized() if cam_fwd.length_squared() > 0.0001 else Vector3.FORWARD
		var world_step: Vector3 = cam_r * (pan_in.x * speed_scale) + cam_fwd * (pan_in.y * speed_scale)
		pan_camera_world(Vector2(world_step.x, world_step.z))

	var yaw_in := 0.0
	if Input.is_key_pressed(KEY_BRACKETLEFT) or Input.is_key_pressed(KEY_U) or (shift_held and Input.is_key_pressed(KEY_LEFT)):
		yaw_in -= 1.0
	if Input.is_key_pressed(KEY_BRACKETRIGHT) or Input.is_key_pressed(KEY_O) or (shift_held and Input.is_key_pressed(KEY_RIGHT)):
		yaw_in += 1.0

	var pitch_in := 0.0
	if Input.is_key_pressed(KEY_PAGEUP) or Input.is_key_pressed(KEY_SEMICOLON) or (shift_held and Input.is_key_pressed(KEY_UP)):
		pitch_in += 1.0
	if Input.is_key_pressed(KEY_PAGEDOWN) or Input.is_key_pressed(KEY_APOSTROPHE) or (shift_held and Input.is_key_pressed(KEY_DOWN)):
		pitch_in -= 1.0
	if absf(yaw_in) > 0.01 or absf(pitch_in) > 0.01:
		orbit_camera(yaw_in * 1.55 * delta, pitch_in * 0.95 * delta)

	var zoom_in_dir := 0.0
	if Input.is_key_pressed(KEY_EQUAL) or Input.is_key_pressed(KEY_KP_ADD):
		zoom_in_dir -= 1.0
	if Input.is_key_pressed(KEY_MINUS) or Input.is_key_pressed(KEY_KP_SUBTRACT):
		zoom_in_dir += 1.0
	if absf(zoom_in_dir) > 0.01:
		zoom_camera(pow(1.85, zoom_in_dir * delta))


func handle_key_input(event: InputEvent) -> void:
	if not _stage.is_visible_in_tree() or not (event is InputEventKey):
		return
	var ke := event as InputEventKey
	if ke.ctrl_pressed or ke.alt_pressed or ke.meta_pressed:
		return
	var vp := _stage.get_viewport() if is_instance_valid(_stage) and _stage.is_inside_tree() else null
	if ke.pressed and not ke.echo and ke.keycode in [KEY_HOME, KEY_BACKSPACE, KEY_BACKSLASH]:
		if vp != null and vp.is_inside_tree():
			vp.set_input_as_handled()
		reset_camera_view()
		return
	if ke.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_PAGEUP, KEY_PAGEDOWN]:
		if vp != null and vp.is_inside_tree():
			vp.set_input_as_handled()


func handle_gui_input(event: InputEvent) -> bool:
	if _is_cutscene_or_arrival_active():
		return false

	if event is InputEventMagnifyGesture:
		var mg := event as InputEventMagnifyGesture
		zoom_camera(clampf(1.0 / maxf(0.25, mg.factor), 0.85, 1.18), mg.position)
		_stage.accept_event()
		return true
	if event is InputEventPanGesture:
		var pg := event as InputEventPanGesture
		if pg.alt_pressed or pg.ctrl_pressed:
			orbit_camera(-pg.delta.x * 0.035, pg.delta.y * 0.025)
		else:
			if absf(pg.delta.y) > 0.005:
				zoom_camera(clampf(1.0 + pg.delta.y * 0.045, 0.86, 1.16), pg.position)
			if absf(pg.delta.x) > 0.01:
				orbit_camera(-pg.delta.x * 0.024, 0.0)
		_stage.accept_event()
		return true

	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _cam_mouse_button_down == MOUSE_BUTTON_MIDDLE or _cam_mouse_button_down == MOUSE_BUTTON_RIGHT or (_cam_mouse_button_down == MOUSE_BUTTON_LEFT and mm.alt_pressed):
			if not _cam_orbit_dragging and not _cam_pan_dragging and (mm.position - _cam_mouse_press_pos).length() >= 5.0:
				if mm.shift_pressed:
					_cam_pan_dragging = true
				else:
					_cam_orbit_dragging = true
			if _cam_pan_dragging:
				pan_camera_screen(mm.relative)
				_stage.accept_event()
				return true
			if _cam_orbit_dragging:
				orbit_camera(-mm.relative.x * 0.0068, mm.relative.y * 0.0052)
				_stage.accept_event()
				return true
		elif _cam_mouse_button_down == MOUSE_BUTTON_LEFT:
			if not _cam_pan_dragging and (mm.position - _cam_mouse_press_pos).length() >= 6.0:
				_cam_pan_dragging = true
			if _cam_pan_dragging:
				pan_camera_screen(mm.relative)
				_stage.accept_event()
				return true

		if _tactical_grid != null:
			var hc: Vector2i = _stage.call("_cell_at", mm.position)
			if hc != _hovered_board_cell:
				_hovered_board_cell = hc
				_tactical_grid.set_hover_cell(hc)
				var sl := _stage.get("_strike_layer") as Control
				if sl != null:
					sl.queue_redraw()

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				zoom_camera(0.89, mb.position)
				_stage.accept_event()
				return true
			if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				zoom_camera(1.12, mb.position)
				_stage.accept_event()
				return true
			if mb.button_index == MOUSE_BUTTON_WHEEL_LEFT or mb.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
				orbit_camera(-0.08 if mb.button_index == MOUSE_BUTTON_WHEEL_LEFT else 0.08, 0.0)
				_stage.accept_event()
				return true
			if mb.button_index == MOUSE_BUTTON_MIDDLE:
				if mb.double_click:
					reset_camera_view()
					_cam_mouse_button_down = 0
					_stage.accept_event()
					return true
				_cam_mouse_button_down = MOUSE_BUTTON_MIDDLE
				_cam_mouse_press_pos = mb.position
				_cam_orbit_dragging = not mb.shift_pressed
				_cam_pan_dragging = mb.shift_pressed
				_stage.accept_event()
				return true
			if mb.button_index == MOUSE_BUTTON_RIGHT:
				_cam_mouse_button_down = MOUSE_BUTTON_RIGHT
				_cam_mouse_press_pos = mb.position
				_cam_orbit_dragging = false
				_cam_pan_dragging = false
				_stage.accept_event()
				return true
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.alt_pressed:
					_cam_mouse_button_down = MOUSE_BUTTON_LEFT
					_cam_mouse_press_pos = mb.position
					_cam_orbit_dragging = true
					_cam_pan_dragging = false
					_stage.accept_event()
					return true
				var cell_l: Vector2i = _stage.call("_cell_at", mb.position)
				var deploying := bool(_stage.get("_deploying"))
				var live_b := bool(_stage.get("_live_battle"))
				var allow_drag := bool(_stage.get("allow_deployment_drag"))
				var deploy_src := -1
				if deploying and allow_drag and not live_b:
					deploy_src = int(_stage.call("_deployment_source_at", mb.position, cell_l))
				var is_deploy_grab := (
					deploying and not live_b
					and not mb.shift_pressed and not Input.is_key_pressed(KEY_SPACE)
					and deploy_src >= 0
				)
				if not is_deploy_grab:
					_cam_mouse_button_down = MOUSE_BUTTON_LEFT
					_cam_mouse_press_pos = mb.position
					_cam_pan_dragging = false
					_cam_orbit_dragging = false
					_stage.accept_event()
					return true
		else:
			if mb.button_index == _cam_mouse_button_down:
				var was_orbit := _cam_orbit_dragging
				var was_pan := _cam_pan_dragging
				var btn_rel := _cam_mouse_button_down
				_cam_mouse_button_down = 0
				_cam_orbit_dragging = false
				_cam_pan_dragging = false
				if was_orbit or was_pan:
					_stage.accept_event()
					return true
				var clicked: Vector2i = _stage.call("_cell_at", mb.position)
				var deploying_now := bool(_stage.get("_deploying"))
				var live_now := bool(_stage.get("_live_battle"))
				if btn_rel == MOUSE_BUTTON_RIGHT and not live_now:
					_try_turn_fighter_at_hex(clicked)
				elif btn_rel == MOUSE_BUTTON_LEFT and clicked.x >= 0:
					_stage.emit_signal("tile_pressed", clicked)
				_stage.accept_event()
				return true
	return false


func on_mouse_exit() -> void:
	if _tactical_grid != null:
		_hovered_board_cell = NO_CELL
		_tactical_grid.set_hover_cell(NO_CELL)


func _try_turn_fighter_at_hex(cell: Vector2i) -> bool:
	var battle: RefCounted = _stage.get("_battle")
	var actors: Array = _stage.get("_actors")
	if battle == null:
		return false
	for i in battle.units.size():
		var u: Dictionary = battle.units[i]
		if u.cell == cell and not bool(u.get("cargo", false)) and int(u.hp) > 0:
			if _standees.has(i):
				_standees[i].play_turn_around_demo()
				if _wuxia_audio != null:
					_wuxia_audio.play_cue("step_stone", -1.5, 0.08)
				if _realism != null and i < actors.size():
					_realism.trigger_qi_gust((actors[i] as Node3D).position, 1.5, 0.45, _standees[i].get_tactical_facing())
				add_pop((actors[i] as Node3D).position + Vector3(0.0, 1.32, 0.0), "旋身换向", Color("#a8f5e0"))
			return true
	return false


# ==============================================================================
# TACTICAL HEX GRID + LIVE COMBAT PRESENTATION & MARTIAL HIT-FEEL
# ==============================================================================
func _ally_and_enemy_cells() -> Array[Array]:
	var allies: Array[Vector2i] = []
	var enemies: Array[Vector2i] = []
	var battle: RefCounted = _stage.get("_battle")
	var actors: Array = _stage.get("_actors")
	if battle == null:
		return [allies, enemies]
	for i in battle.units.size():
		var u: Dictionary = battle.units[i]
		if int(u.hp) <= 0:
			continue
		if i < actors.size() and not (actors[i] as Node3D).visible:
			continue
		if int(u.team) == 0:
			allies.append(u.cell)
		elif not bool(u.get("cargo", false)):
			enemies.append(u.cell)
	return [allies, enemies]


func sync_unit_facings_on_grid() -> void:
	var battle: RefCounted = _stage.get("_battle")
	var actors: Array = _stage.get("_actors")
	if _tactical_grid == null or battle == null:
		return
	var fmap := {}
	for i in battle.units.size():
		var u: Dictionary = battle.units[i]
		if int(u.hp) <= 0 or bool(u.get("cargo", false)):
			continue
		if i < actors.size() and not (actors[i] as Node3D).visible:
			continue
		if _standees.has(i):
			var tf := _standees[i].get_tactical_facing()
			fmap[u.cell] = Vector2(tf.x, tf.z)
		else:
			fmap[u.cell] = Vector2(1.0 if int(u.team) == 0 else -1.0, 0.0)
	_tactical_grid.set_unit_facings(fmap)


func sync_resting_hex_grid(active_idx := 0) -> void:
	var battle: RefCounted = _stage.get("_battle")
	if _tactical_grid == null or battle == null:
		return
	var teams := _ally_and_enemy_cells()
	var act: Array[Vector2i] = []
	if active_idx >= 0 and active_idx < battle.units.size() and int(battle.units[active_idx].hp) > 0:
		act.append(battle.units[active_idx].cell)
	_tactical_grid.set_tactical_state(act, [], [], [], teams[0], teams[1])
	sync_unit_facings_on_grid()


func on_face(actor: Node3D, direction: Vector3) -> void:
	var actors: Array = _stage.get("_actors")
	var idx := actors.find(actor)
	if idx >= 0 and _standees.has(idx):
		_standees[idx].set_facing_world(direction)


func on_set_live_battle(_active: bool) -> void:
	sync_cutscene_visibility()
	if _tactical_grid != null and use_hd2d_standees:
		sync_resting_hex_grid(0)


func on_present(battle: RefCounted, deploying: bool, selected: int, events: Array[Dictionary]) -> void:
	sync_cutscene_visibility()
	if use_hd2d_standees and (deploying or events.is_empty()):
		for index: int in _standees:
			_standees[index].reset_pose()
			var unit: Dictionary = battle.units[index]
			_standees[index].set_facing_instant(1.0 if int(unit.team) == 0 else -1.0)
		if _tactical_grid != null:
			var sel := selected if (selected >= 0 and selected < battle.units.size()) else 0
			var deploy_gold: Array[Vector2i] = []
			if deploying:
				for r in battle.board_size.y:
					for c in battle.board_size.x:
						var cell := Vector2i(c, r)
						if battle.can_deploy(cell) and cell != battle.units[sel].cell:
							deploy_gold.append(cell)
			var teams := _ally_and_enemy_cells()
			_tactical_grid.set_tactical_state([battle.units[sel].cell], deploy_gold, [], [], teams[0], teams[1])
			sync_unit_facings_on_grid()


func has_standee(index: int) -> bool:
	return use_hd2d_standees and _standees.has(index)


func on_animate_step(index: int, duration: float, pace: Tween, lead: float, destination: Vector3) -> bool:
	var actors: Array = _stage.get("_actors")
	if index < 0 or index >= actors.size():
		return false
	var actor_pos := (actors[index] as Node3D).position
	if _tactical_grid != null and use_hd2d_standees:
		var from_c := _tactical_grid.world_to_nearest_cell(actor_pos)
		var to_c := _tactical_grid.world_to_nearest_cell(destination)
		var teams := _ally_and_enemy_cells()
		_tactical_grid.set_tactical_state([from_c], [to_c], [], [], teams[0], teams[1])
		pace.tween_callback(func() -> void:
			if _tactical_grid != null:
				var t2 := _ally_and_enemy_cells()
				_tactical_grid.set_tactical_state([to_c], [], [], [], t2[0], t2[1])
		).set_delay(maxf(0.05, duration * 0.7))
	if use_hd2d_standees and _standees.has(index):
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("step_stone")
		_standees[index].set_facing_world(destination - actor_pos)
		_standees[index].play_step(duration, pace, lead)
		return true
	return false


func on_brace_for_attack(lead: Dictionary, windup_sec: float, pres_tween: Tween) -> bool:
	var battle: RefCounted = _stage.get("_battle")
	var idx := int(lead.get("index", -1))
	if _tactical_grid != null and use_hd2d_standees and battle != null and idx >= 0 and idx < battle.units.size():
		var from_c: Vector2i = lead.get("from", battle.units[idx].cell)
		var to_c: Vector2i = lead.get("to", from_c)
		var fid := str(lead.get("form_id", ""))
		var eff := str(lead.get("effect", "strike"))
		var fp := _tactical_grid.compute_move_tactical_footprint(from_c, [to_c], eff, fid)
		var aoe_c: Array[Vector2i] = []
		for c: Vector2i in fp["aoe"]:
			aoe_c.append(c)
		if lead.has("sweep_cells"):
			for sc: Vector2i in lead.sweep_cells:
				if sc not in aoe_c:
					aoe_c.append(sc)
		var teams := _ally_and_enemy_cells()
		_tactical_grid.set_tactical_state([from_c], [], aoe_c, [to_c], teams[0], teams[1])
	if use_hd2d_standees and _standees.has(idx):
		var p_from: Vector3 = _stage.call("_world_position", lead.from)
		var p_to: Vector3 = _stage.call("_world_position", lead.to)
		_standees[idx].set_facing_world(p_to - p_from)
		_standees[idx].play_windup(windup_sec, pres_tween)
		return true
	return false


func on_strike(event: Dictionary, push_contact_sec: float, pres_tween: Tween) -> bool:
	var battle: RefCounted = _stage.get("_battle")
	var actors: Array = _stage.get("_actors")
	var idx := int(event.get("index", -1))
	if battle == null or idx < 0 or idx >= battle.units.size():
		return false

	var effect := str(event.get("effect", event.get("basic_attack", {}).get("effect", "strike")))
	var target_idx := int(event.get("target", -1))
	var t_indices: Array[int] = []
	if target_idx >= 0:
		t_indices.append(target_idx)
	if event.has("sweep_cells"):
		t_indices.clear()
		for sc: Vector2i in event.sweep_cells:
			var uid: int = battle.unit_at(sc)
			if uid >= 0:
				t_indices.append(uid)
		if t_indices.is_empty() and target_idx >= 0:
			t_indices.append(target_idx)

	if _tactical_grid != null and use_hd2d_standees:
		var from_c: Vector2i = event.get("from", battle.units[idx].cell)
		var to_c: Vector2i = event.get("to", from_c)
		var fid_h := str(event.get("form_id", ""))
		var t_cells: Array[Vector2i] = [to_c]
		if event.has("sweep_cells"):
			for sc2: Vector2i in event.sweep_cells:
				if sc2 not in t_cells:
					t_cells.append(sc2)
		var fp2 := _tactical_grid.compute_move_tactical_footprint(from_c, t_cells, effect, fid_h)
		var aoe2: Array[Vector2i] = []
		for ac2: Vector2i in fp2["aoe"]:
			aoe2.append(ac2)
		for tc2 in t_cells:
			if tc2 not in aoe2:
				aoe2.append(tc2)
		var gold2: Array[Vector2i] = []
		if event.has("push"):
			var sh: Dictionary = event.push
			if int(sh.get("steps", 0)) > 0:
				gold2.append(sh.landing)
		var teams2 := _ally_and_enemy_cells()
		_tactical_grid.set_tactical_state([from_c], gold2, aoe2, t_cells, teams2[0], teams2[1])

	var unit: Dictionary = battle.units[idx]
	var unit_id := str(unit.get("id", ""))
	var is_ally := int(unit.get("team", 0)) == 0
	_spawn_3d_move_spectacle(idx, unit_id, t_indices, effect, FORM_LIGHT if is_ally else HIT_INK)

	if event.has("form") and _vfx != null:
		var fid := str(event.get("form_id", ""))
		live_combat_move_cast.emit(idx, fid, str(event.form))
		var actor_name := str(unit.get("name", unit.get("short_name", "")))
		var badge := "【蜀山剑诀】" if unit_id == "jiang" else ("【寒霜剑诀】" if unit_id == "tinglan" else "【江湖武学】")
		var banner_col := Color("#7ef0d4") if unit_id == "jiang" else (FROST_INK if unit_id == "tinglan" else STAFF_INK)
		_vfx.show_cutin(badge, "%s · %s" % [actor_name, str(event.form)], "", banner_col, 0.50)
		var hud := _find_battle_hud()
		if hud != null and hud.has_method("show_skill_calligraphy"):
			hud.call("show_skill_calligraphy", actor_name, str(event.form), is_ally)

	if use_hd2d_standees and _standees.has(idx):
		var p_from: Vector3 = _stage.call("_world_position", event.from)
		var p_to: Vector3 = _stage.call("_world_position", event.to)
		var dir := (p_to - p_from).normalized()
		if idx < actors.size():
			_stage.call("_face", actors[idx], dir)
		_play_weapon_swing_sfx(unit_id)
		_standees[idx].play_strike(dir, push_contact_sec, pres_tween, effect, true)
		return true
	return false


func _find_battle_hud() -> Node:
	if _stage == null:
		return null
	var cur: Node = _stage.get_parent()
	for _hop: int in 4:
		if cur == null:
			break
		var hud := cur.find_child("WuxiaBattleHud", true, false)
		if hud != null:
			return hud
		cur = cur.get_parent()
	return null


func _play_weapon_swing_sfx(unit_id: String) -> void:
	if _wuxia_audio == null:
		return
	if unit_id in ["ram", "staff_disciple", "center_dummy", "south_dummy"]:
		_wuxia_audio.play_cue("staff_whoosh", 0.4)
	elif unit_id in ["sweep", "blade_disciple"] and enemy_kind == "human":
		_wuxia_audio.play_cue("blade_slash", 0.0)
	else:
		_wuxia_audio.play_cue("sword_ring", -0.5)


func _spawn_3d_move_spectacle(actor_idx: int, unit_id: String, target_indices: Array[int], effect: String, _accent: Color) -> void:
	var actors: Array = _stage.get("_actors")
	if _vfx == null or actor_idx < 0 or actor_idx >= actors.size():
		return
	var origin := (actors[actor_idx] as Node3D).position
	var targets_3d: Array[Vector3] = []
	for tid in target_indices:
		if tid >= 0 and tid < actors.size():
			targets_3d.append((actors[tid] as Node3D).position)
	if targets_3d.is_empty():
		targets_3d.append(origin + Vector3(1.5, 0.0, 0.0))
	var primary_3d := targets_3d[0]

	if unit_id == "tinglan":
		_vfx.spawn_low_ice_crystals(origin, primary_3d, 2)
		_vfx.spawn_clash_sparks(primary_3d + Vector3(0.0, 0.86, 0.0), FROST_INK, 0.86)
		return
	if enemy_kind == "human" and unit_id in ["ram", "staff_disciple"]:
		_vfx.spawn_compact_ground_crack(primary_3d, 0.95)
		_vfx.spawn_clash_sparks(primary_3d + Vector3(0.0, 0.80, 0.0), STAFF_INK, 0.88)
		return
	if enemy_kind == "human" and unit_id in ["sweep", "blade_disciple"]:
		if effect == "line":
			_vfx.spawn_pierce_lance(origin, primary_3d, BLADE_INK, 0.90)
		_vfx.spawn_clash_sparks(primary_3d + Vector3(0.0, 0.86, 0.0), BLADE_INK, 0.88)
		return
	if enemy_kind == "wooden" and unit_id not in ["jiang", "tinglan"]:
		_vfx.spawn_clash_sparks(primary_3d + Vector3(0.0, 0.78, 0.0), PUPPET_INK, 0.82)
		return

	match effect:
		"pierce", "line", "lunge":
			_vfx.spawn_pierce_lance(origin, primary_3d, Color("#7de8ff"), 0.94)
			_vfx.spawn_clash_sparks(primary_3d + Vector3(0.0, 0.88, 0.0), Color("#9ef4ff"), 0.90)
		"sweep":
			_vfx.spawn_clash_sparks(primary_3d + Vector3(0.0, 0.88, 0.0), Color("#d89eff"), 0.90)
		_:
			_vfx.spawn_clash_sparks(primary_3d + Vector3(0.0, 0.88, 0.0), Color("#9ef0d8"), 0.85)


func on_support(event: Dictionary) -> void:
	if not use_hd2d_standees:
		return
	var battle: RefCounted = _stage.get("_battle")
	var actors: Array = _stage.get("_actors")
	if battle == null:
		return
	var idx := int(event.get("index", -1))
	var ev_type := str(event.get("type", ""))
	if ev_type == "swap" and idx >= 0 and idx < actors.size():
		if _vfx != null:
			_vfx.spawn_boot_dust((actors[idx] as Node3D).position, 1.0, Color("#a8f0da"), 0.85)
		add_pop((actors[idx] as Node3D).position + Vector3(0.0, 1.25, 0.0), "协防换位", GUARD_JADE)
	elif ev_type == "repair":
		var t_idx := int(event.get("target", -1))
		if t_idx >= 0 and t_idx < actors.size():
			if _standees.has(t_idx):
				_standees[t_idx].pulse_rim_light(HEAL_INK, 0.65, 0.35)
			add_pop((actors[t_idx] as Node3D).position + Vector3(0.0, 0.95, 0.0), "+%d 护篓修补" % int(event.get("amount", 1)), HEAL_INK)


func _apply_asymmetric_hitstop(attacker_idx: int, defenders: Array[int], duration := 0.068, heavy_blow := false) -> void:
	_hitstop_remaining = maxf(_hitstop_remaining, duration)
	if _standees.has(attacker_idx):
		_standees[attacker_idx].trigger_hitstop(duration)
	var amp := 0.068 if heavy_blow else 0.050
	for did in defenders:
		if _standees.has(did):
			_standees[did].trigger_hitstop(duration * 0.45)
			_standees[did].trigger_hit_vibration(duration * 1.25, amp)
		_hp_bar_shake[did] = maxf(float(_hp_bar_shake.get(did, 0.0)), 0.16 if heavy_blow else 0.11)


func on_play_hit_reaction(hit: Dictionary, remaining: int, push_travel_sec: float, pres_tween_fn: Callable) -> bool:
	var idx := int(hit.get("target", -1))
	if not (use_hd2d_standees and _standees.has(idx)):
		return false
	var battle: RefCounted = _stage.get("_battle")
	var actors: Array = _stage.get("_actors")
	if battle == null or idx < 0 or idx >= actors.size():
		return false

	var shove: Dictionary = hit.get("push", {})
	var pushed := int(shove.get("steps", 0)) > 0
	var guarded_amt := int(hit.get("guarded", 0))
	var cover_dict: Dictionary = hit.get("cover", {})
	var cover_amt := int(cover_dict.get("amount", 0))
	var absorbed := guarded_amt + cover_amt
	var dmg := int(hit.get("damage", 0))
	var p_from: Vector3 = _stage.call("_world_position", hit.from)
	var p_to: Vector3 = _stage.call("_world_position", hit.to)
	var impact_dir := (p_to - p_from).normalized()
	var actor := actors[idx] as Node3D
	var target_pos := actor.position
	var target_unit: Dictionary = battle.units[idx]
	var target_id := str(target_unit.get("id", ""))
	var is_wooden_or_prop := (enemy_kind == "wooden" and target_id not in ["jiang", "tinglan"]) or target_id in ["pine_gate", "basket"]

	if _realism != null:
		_realism.trigger_qi_gust(target_pos, 2.4, 0.90 if pushed or dmg >= 5 else 0.65, impact_dir, false)
		if pushed or dmg >= 5:
			_realism.spawn_battle_scar(target_pos, "crater")

	# Highlight companion cover interception (护篓挡伤)!
	if cover_amt > 0:
		for c_i in battle.deploy_count:
			if str(battle.units[c_i].get("short_name", "")) == str(cover_dict.get("name", "")):
				if _standees.has(c_i):
					_standees[c_i].pulse_rim_light(GUARD_JADE, 0.78, 0.36)
				if c_i < actors.size():
					add_pop((actors[c_i] as Node3D).position + Vector3(0.0, 1.32, 0.0), "护篓挡 %d!" % cover_amt, GUARD_JADE)
				break

	if dmg <= 0 and not pushed:
		if absorbed > 0:
			if _wuxia_audio != null:
				_wuxia_audio.play_cue("parry_clang", 0.5)
			if _vfx != null:
				_vfx.spawn_clash_sparks(target_pos + Vector3(0.0, 0.85, 0.0), Color("#fff2a6"), 0.95, impact_dir)
				_vfx.directional_camera_punch(impact_dir, 0.055, -0.06, 0.16)
			_standees[idx].play_parry_block(impact_dir, pres_tween_fn.call() as Tween)
			if guarded_amt > 0:
				add_pop(target_pos + Vector3(0.0, 1.24, 0.0), "守势挡 %d" % guarded_amt, GUARD_JADE)
		return true

	var attacker_idx := int(hit.get("index", -1))
	var attacker_id := str(battle.units[attacker_idx].get("id", "")) if (attacker_idx >= 0 and attacker_idx < battle.units.size()) else ""
	var is_heavy: bool = pushed or dmg >= 5 or str(hit.get("charge", "")) == "release" or attacker_id in ["ram", "staff_disciple"]

	_apply_asymmetric_hitstop(attacker_idx, [idx], 0.088 if is_heavy else 0.064, is_heavy)
	if _wuxia_audio != null:
		if is_wooden_or_prop:
			_wuxia_audio.play_cue("crate_smash" if remaining == 0 else "heavy_staff_slam", 0.6)
		else:
			_wuxia_audio.play_cue("heavy_staff_slam" if is_heavy else "flesh_hit", 0.6)
	if _vfx != null:
		_vfx.directional_camera_punch(impact_dir, 0.115 if is_heavy else 0.082, -0.15 if is_heavy else -0.10, 0.26)
		if is_wooden_or_prop:
			_vfx.spawn_clash_sparks(target_pos + Vector3(0.0, 0.68, 0.0), PUPPET_INK, 1.02, impact_dir, true)

	if dmg > 0:
		var pop_y := 0.92 if target_id in ["basket", "pine_gate"] else 1.28
		var pop_txt := ("−%d 震退!" % dmg) if pushed else (("−%d 破阵!" % dmg) if (remaining == 0 and target_id == "pine_gate") else ("−%d" % dmg))
		add_pop(target_pos + Vector3(0.0, pop_y, 0.0), pop_txt, Color("#ffd86b") if is_heavy else HIT_INK, 0.0, is_heavy)

	var keep_defeated := bool(_stage.call("_keep_defeated_fighter", idx))
	var falls := remaining == 0 and not keep_defeated and target_id != "basket"
	var reaction := (pres_tween_fn.call() as Tween).set_parallel(true)
	if pushed:
		var landing: Vector3 = _stage.call("_world_position", shove.landing)
		if target_id not in ["basket", "pine_gate"]:
			_stage.call("_face", actor, actor.position - landing)
		if _wuxia_audio != null:
			_wuxia_audio.play_cue("skid_stone", 0.2)
		if _vfx != null:
			_vfx.spawn_boot_dust(actor.position, -_standees[idx].facing_sign(), Color("#dcd2be"), 0.95)
		reaction.tween_property(actor, "position", landing, push_travel_sec).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	_standees[idx].play_hit(impact_dir, maxi(1, remaining) if target_id == "basket" else remaining, reaction)
	sync_unit_facings_on_grid()

	if falls:
		pulse_cinematic_camera(target_pos, 0.86, 0.38)
		if bool(_stage.get("show_push_landings")) and pushed:
			reaction.tween_interval(push_travel_sec)
		reaction.chain().tween_callback(actor.hide)
	return true


func on_finish_beat() -> void:
	if _tactical_grid != null and use_hd2d_standees:
		sync_resting_hex_grid(0)


func add_pop(world_pos: Vector3, text: String, col: Color, delay := 0.0, force_crit := false) -> void:
	var is_heavy := force_crit or text.contains("!")
	_pops.append({
		"pos": world_pos,
		"text": text,
		"color": col,
		"elapsed": -delay,
		"is_heavy": is_heavy,
		"drift_x": randf_range(-14.0, 14.0),
	})


# ==============================================================================
# FRAME STEPPING, 60FPS 3D-ANCHORED NAMEPLATES & OCCLUSION-FREE HP/QI BARS
# ==============================================================================
func _effective_post_cas_sharp() -> float:
	var taps := int(SettingsStore.graphics_profile().get("shadow_taps", 12))
	if taps >= 12:
		return 0.26
	if taps >= 6:
		return 0.12
	return 0.0


func process_frame(delta: float) -> void:
	_poll_keyboard_camera(delta)
	_step_camera_rig_smoothing(delta)
	if _post_mat != null:
		_post_mat.set_shader_parameter("skill_vignette", _vignette_alpha)
		_post_mat.set_shader_parameter("cas_sharp", _effective_post_cas_sharp())
	if _realism != null:
		var wt := _realism.get_wind_time()
		var wg := _realism.get_wind_gust()
		for s_idx: int in _standees:
			_standees[s_idx].set_wind_state(wt, wg)
	if _hitstop_remaining > 0.0:
		_hitstop_remaining = maxf(0.0, _hitstop_remaining - delta)

	var battle: RefCounted = _stage.get("_battle")
	if battle != null:
		for uid in battle.units.size():
			var u_d: Dictionary = battle.units[uid]
			var max_u := maxf(1.0, float(u_d.max_hp))
			var eff_hp := float(int(_stage.call("display_health", uid)))
			var target_r := clampf(eff_hp / max_u, 0.0, 1.0)
			var prev_trail := float(_hp_trail_ratio.get(uid, target_r))
			if target_r > prev_trail + 0.002:
				_hp_trail_ratio[uid] = target_r
				_hp_trail_hold[uid] = 0.0
			elif prev_trail > target_r + 0.002:
				if not _hp_trail_hold.has(uid):
					_hp_trail_hold[uid] = 0.22
				var h_rem := float(_hp_trail_hold.get(uid, 0.0))
				if h_rem > 0.0:
					_hp_trail_hold[uid] = maxf(0.0, h_rem - delta)
				else:
					_hp_trail_ratio[uid] = move_toward(prev_trail, target_r, delta * 1.28)
			if float(_hp_bar_shake.get(uid, 0.0)) > 0.0:
				_hp_bar_shake[uid] = maxf(0.0, float(_hp_bar_shake[uid]) - delta)

	var grid_mesh := _stage.get("_grid") as MeshInstance3D
	if grid_mesh != null and grid_mesh.visible and use_hd2d_standees:
		grid_mesh.visible = false

	if not _pops.is_empty():
		var alive: Array[Dictionary] = []
		for pop: Dictionary in _pops:
			pop["elapsed"] = float(pop["elapsed"]) + delta
			if float(pop["elapsed"]) < 0.90:
				alive.append(pop)
		_pops = alive

	var sl := _stage.get("_strike_layer") as Control
	if sl != null and (use_hd2d_standees or not _pops.is_empty() or _cam_hud_toast_timer > 0.0):
		sl.queue_redraw()
	if battle != null and use_hd2d_standees and not _is_cutscene_or_arrival_active():
		_stage.call("_update_tags")


func _step_camera_rig_smoothing(delta: float) -> void:
	var cam := _stage.get("_camera") as Camera3D
	if cam == null:
		return
	_ensure_camera_rig_initialized()
	if _cam_hud_toast_timer > 0.0:
		_cam_hud_toast_timer = maxf(0.0, _cam_hud_toast_timer - delta)
	var blend := clampf(1.0 - exp(-15.0 * minf(delta, 0.05)), 0.0, 1.0)
	_cam_cur_target = _cam_cur_target.lerp(_cam_target_goal, blend)
	_cam_cur_yaw = lerpf(_cam_cur_yaw, _cam_yaw_goal, blend)
	_cam_cur_pitch = lerpf(_cam_cur_pitch, _cam_pitch_goal, blend)
	_cam_cur_size = lerpf(_cam_cur_size, _cam_size_goal, blend)
	_apply_camera_rig()


func update_tags_layout() -> void:
	if _is_cutscene_or_arrival_active():
		return
	var tags: Array = _stage.get("_tags")
	var hbars: Array = _stage.get("_health_bars")
	var actors: Array = _stage.get("_actors")
	var figures: Array = _stage.get("_figures")
	var cam := _stage.get("_camera") as Camera3D
	var vis_indices: Array[int] = []

	for i in tags.size():
		var tag_lbl := tags[i] as Label
		var hbar := hbars[i] as ProgressBar
		if i < actors.size() and not (actors[i] as Node3D).visible:
			tag_lbl.visible = false
			hbar.visible = false
		elif use_hd2d_standees:
			hbar.visible = false
			tag_lbl.z_index = 2
			if tag_lbl.visible:
				if _standees.has(i) and cam != null and i < figures.size():
					var anc_gp: Vector3 = _standees[i].card_anchor().global_position
					var lh: float = float(_tag_heights_2d.get(i, 1.60)) * (figures[i] as Node3D).scale.y
					var scr: Vector2 = _unproject_to_stage(cam, anc_gp + Vector3.UP * lh)
					var p_sz: Vector2 = tag_lbl.size
					tag_lbl.position = Vector2(
						clampf(scr.x - p_sz.x * 0.5, 5.0, maxf(5.0, _stage.size.x - p_sz.x - 5.0)),
						scr.y - p_sz.y
					)
				vis_indices.append(i)

	vis_indices.sort_custom(func(a: int, b: int) -> bool:
		return (tags[a] as Label).position.y > (tags[b] as Label).position.y
	)
	for k in range(1, vis_indices.size()):
		var cur_tag := tags[vis_indices[k]] as Label
		var cur_w := maxf(88.0, cur_tag.size.x)
		for prev_k in range(k):
			var prev_tag := tags[vis_indices[prev_k]] as Label
			var prev_w := maxf(88.0, prev_tag.size.x)
			var dx := absf((cur_tag.position.x + cur_w * 0.5) - (prev_tag.position.x + prev_w * 0.5))
			if dx < (cur_w + prev_w) * 0.52:
				var min_gap := 24.0
				if cur_tag.position.y > prev_tag.position.y - min_gap and cur_tag.position.y <= prev_tag.position.y + min_gap:
					cur_tag.position.y = prev_tag.position.y - min_gap


func draw_overlay(canvas: Control) -> void:
	if _is_cutscene_or_arrival_active():
		return
	var battle: RefCounted = _stage.get("_battle")
	var cam := _stage.get("_camera") as Camera3D
	var actors: Array = _stage.get("_actors")
	var tags: Array = _stage.get("_tags")

	if _vignette_alpha > 0.01:
		var vr := Rect2(Vector2.ZERO, _stage.size)
		var border_col := Color(0.03, 0.05, 0.06, _vignette_alpha)
		canvas.draw_rect(Rect2(0.0, 0.0, vr.size.x, 30.0), border_col)
		canvas.draw_rect(Rect2(0.0, vr.size.y - 30.0, vr.size.x, 30.0), border_col)
		canvas.draw_rect(Rect2(0.0, 30.0, 32.0, vr.size.y - 60.0), border_col * Color(1, 1, 1, 0.72))
		canvas.draw_rect(Rect2(vr.size.x - 32.0, 30.0, 32.0, vr.size.y - 60.0), border_col * Color(1, 1, 1, 0.72))

	if use_hd2d_standees and battle != null and cam != null:
		update_tags_layout()
		for i in actors.size():
			var act_n := actors[i] as Node3D
			if not act_n.visible:
				continue
			var u: Dictionary = battle.units[i]
			var raw_hp := float(int(_stage.call("display_health", i)))
			if raw_hp <= 0.0:
				continue
			var max_hp_f := maxf(1.0, float(u.max_hp))
			var is_cargo := bool(u.get("cargo", false)) or str(u.get("id", "")) == "pine_gate"
			var self_gp: Vector3 = _standees[i].card_anchor().global_position if _standees.has(i) else act_n.global_position
			var foot_screen := _unproject_to_stage(cam, Vector3(self_gp.x, 0.0, self_gp.z))
			var shake_t := float(_hp_bar_shake.get(i, 0.0))
			var shake_dx := sin(shake_t * 210.0) * 4.2 * clampf(shake_t / 0.16, 0.0, 1.0) if shake_t > 0.0 else 0.0
			var bar_w := 40.0 if is_cargo else 48.0
			var bar_h := 5.0
			var bx := foot_screen.x - bar_w * 0.5 + shake_dx
			var by := foot_screen.y + 11.0
			var occluded_by_front := false
			for j in actors.size():
				var oth_act := actors[j] as Node3D
				if j == i or not oth_act.visible or int(_stage.call("display_health", j)) <= 0:
					continue
				var oth_gp: Vector3 = _standees[j].card_anchor().global_position if _standees.has(j) else oth_act.global_position
				var other_foot := _unproject_to_stage(cam, Vector3(oth_gp.x, 0.0, oth_gp.z))
				var other_h_px := 58.0 if bool(battle.units[j].get("cargo", false)) else 116.0
				if other_foot.y > foot_screen.y + 8.0 and absf(other_foot.x - foot_screen.x) < 46.0 and by > other_foot.y - other_h_px and by < other_foot.y + 14.0:
					occluded_by_front = true
					break
			if occluded_by_front and i < tags.size() and (tags[i] as Label).visible:
				var tag_ctrl := tags[i] as Label
				var tag_cx := tag_ctrl.position.x + maxf(56.0, tag_ctrl.size.x) * 0.5
				var tag_bot := tag_ctrl.position.y + maxf(20.0, tag_ctrl.size.y)
				bx = tag_cx - bar_w * 0.5 + shake_dx
				by = tag_bot + 1.0

			canvas.draw_rect(Rect2(bx - 1.5, by - 1.5, bar_w + 3.0, bar_h + (3.0 if is_cargo else 6.0)), Color(0.04, 0.06, 0.06, 0.92))
			var hp_ratio := clampf(raw_hp / max_hp_f, 0.0, 1.0)
			var trail_ratio := clampf(float(_hp_trail_ratio.get(i, hp_ratio)), hp_ratio, 1.0)
			var hp_col := Color("#e0b858") if is_cargo else (Color("#4ce83e") if int(u.team) == 0 else Color("#eb3b3b"))
			canvas.draw_rect(Rect2(bx, by, bar_w, bar_h), Color(0.18, 0.12, 0.12, 0.88))
			if trail_ratio > hp_ratio + 0.005:
				canvas.draw_rect(Rect2(bx + bar_w * hp_ratio, by, bar_w * (trail_ratio - hp_ratio), bar_h), Color(1.0, 0.96, 0.82, 0.96))
			canvas.draw_rect(Rect2(bx, by, bar_w * hp_ratio, bar_h), hp_col)
			canvas.draw_rect(Rect2(bx, by, bar_w * hp_ratio, 1.4), hp_col.lightened(0.35))
			if not is_cargo:
				var qi_col := Color("#3ca8ff") if int(u.team) == 0 else Color("#d99838")
				canvas.draw_rect(Rect2(bx, by + bar_h + 1.2, bar_w, 2.2), qi_col)

		var font := _stage.get_theme_default_font()
		if _cam_hud_toast_timer > 0.01 and font != null:
			var cam_alpha := clampf(_cam_hud_toast_timer / 0.45, 0.0, 1.0)
			var yaw_deg_wrapped := fposmod(rad_to_deg(_cam_cur_yaw) + 180.0, 360.0) - 180.0
			var pitch_deg := rad_to_deg(_cam_cur_pitch)
			var zoom_pct := int(round((_default_cam_size / maxf(0.5, _cam_cur_size)) * 100.0))
			var cam_txt := "运镜  环绕 %+d度 · 高低 %d度 · 缩放 %d%%  [Backspace复位]" % [int(round(yaw_deg_wrapped)), int(round(pitch_deg)), zoom_pct]
			var ctw := font.get_string_size(cam_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 22.0
			var vis_w := minf(_stage.size.x, _stage.get_viewport_rect().size.x - _stage.global_position.x)
			var cpx := maxf(16.0, vis_w - ctw - 18.0)
			var cpy := 46.0 if arena_mode == "bamboo_ravine" else 14.0
			var cpr := Rect2(cpx, cpy, ctw, 25.0)
			canvas.draw_rect(cpr, Color(0.05, 0.09, 0.09, 0.84 * cam_alpha))
			canvas.draw_rect(cpr, Color(0.58, 0.85, 0.78, 0.85 * cam_alpha), false, 1.0)
			canvas.draw_string(font, Vector2(cpx + 11.0, cpy + 17.0), cam_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.92, 0.98, 0.95, cam_alpha))

	if not _pops.is_empty() and cam != null:
		var font2 := _stage.get_theme_default_font()
		for pop: Dictionary in _pops:
			var el := float(pop["elapsed"])
			if el < 0.0:
				continue
			var is_heavy_pop: bool = bool(pop.get("is_heavy", false))
			var alpha := clampf(1.0 - smoothstep(0.50, 0.88, el), 0.0, 1.0)
			var scale_mult := 1.0
			if el < 0.075:
				scale_mult = lerpf(2.02 if is_heavy_pop else 1.68, 0.94, el / 0.075)
			elif el < 0.13:
				scale_mult = lerpf(0.94, 1.0, (el - 0.075) / 0.055)
			var base_fsize := 25 if is_heavy_pop else 21
			var fsize := clampi(int(round(float(base_fsize) * scale_mult)), 15, 52)
			var rise_y := 42.0 * (1.0 - pow(maxf(0.0, 1.0 - minf(1.0, el / 0.34)), 2.4)) + el * 14.0
			var drift_x := float(pop.get("drift_x", 0.0)) * minf(1.0, el / 0.25)
			var txt := str(pop["text"])
			var str_sz := font2.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
			var center_screen := _unproject_to_stage(cam, pop["pos"]) + Vector2(drift_x, -rise_y)
			var draw_pt := Vector2(center_screen.x - str_sz.x * 0.5, center_screen.y)
			var col := Color(pop["color"], alpha)
			if is_heavy_pop:
				var pad_x := 11.0 * scale_mult
				var pad_y := 4.5 * scale_mult
				var bx0 := draw_pt.x - pad_x
				var by0 := draw_pt.y - str_sz.y * 0.78 - pad_y
				var bw := str_sz.x + pad_x * 2.0
				var bh := str_sz.y * 0.92 + pad_y * 2.0
				var skew := 8.0
				var seal_pts := PackedVector2Array([
					Vector2(bx0 + skew, by0),
					Vector2(bx0 + bw + skew, by0),
					Vector2(bx0 + bw - skew, by0 + bh),
					Vector2(bx0 - skew, by0 + bh),
				])
				canvas.draw_colored_polygon(seal_pts, Color(0.24, 0.04, 0.06, 0.84 * alpha))
				var border_pts := seal_pts.duplicate()
				border_pts.append(seal_pts[0])
				canvas.draw_polyline(border_pts, Color(1.0, 0.84, 0.42, 0.92 * alpha), 1.8)
			canvas.draw_string_outline(font2, draw_pt, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, 6 if is_heavy_pop else 4, Color(0.05, 0.06, 0.07, alpha))
			canvas.draw_string(font2, draw_pt, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)
