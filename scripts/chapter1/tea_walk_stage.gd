class_name TeaWalkStage
extends Control

const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const WuxiaMotion := preload("res://scripts/chapter1/wuxia_character_motion.gd")
const VOL_ACTOR_SHADER := preload("res://scripts/chapter1/canvas_volumetric_actor.gdshader")
const ForegroundOcc := preload("res://scripts/chapter1/wuxia_foreground_occluder.gd")
const NavPoly := preload("res://scripts/chapter1/wuxia_nav_polygon.gd")

signal object_interacted(object_id: String)
signal object_action_requested(object_id: String, action_id: String)
signal scene_action_requested(action_id: String)
signal inspect_panel_closed()
signal toggle_system_menu_requested()
signal toggle_music_requested()
signal actor_moved(scene_id: String, world_pos: Vector2, cam_x: float)

const PAPER_CARD := Color(0.957, 0.925, 0.859, 0.95)
const PAPER_PILL := Color(0.965, 0.937, 0.875, 0.92)
const PAPER_PILL_ACTIVE := Color(0.996, 0.969, 0.886, 0.98)
const INK_DARK := Color("#231c16")
const INK_MUTED := Color("#5c4d3c")
const BORDER_BRONZE := Color("#8c6d46")
const BORDER_GOLD := Color("#c8933d")
const ACCENT_TEAL := Color("#255849")
const ACCENT_CRIMSON := Color("#8a3529")

const TEX_JIANG := "res://assets/art/chapter1_cast/jiang_idle_unified.webp"
const TEX_UNIFIED_6 := "res://assets/art/chapter1_cast/park_unified_cast_6.webp"
const TEX_UNIFIED_6_NORM := "res://assets/art/chapter1_cast/park_unified_cast_6_normal.webp"
const YE_UNIFIED_RECT := Rect2(72.0, 24.0, 111.0, 282.0)
const JIANG_NORMAL_MAP_PATHS := {
	"res://assets/art/chapter1_cast/jiang_idle_unified.webp": "res://assets/art/chapter1_cast/jiang_idle_unified_normal.webp",
	"res://assets/art/chapter1_cast/jiang_locomotion.webp": "res://assets/art/chapter1_cast/jiang_locomotion_normal.webp",
	"res://assets/art/chapter1_cast/jiang_dorsal_idle.webp": "res://assets/art/chapter1_cast/jiang_dorsal_idle_normal.webp",
	"res://assets/art/chapter1_cast/jiang_dorsal_locomotion.webp": "res://assets/art/chapter1_cast/jiang_dorsal_locomotion_normal.webp",
	"res://assets/art/chapter1_cast/hd2d_poses_jiang.webp": "res://assets/art/chapter1_cast/hd2d_poses_jiang_normal.webp",
}
const WALK_SPEED := 215.0
const RUN_SPEED := 385.0
const AUTO_RUN_CLICK_DIST := 280.0
const TEX_YE := "res://assets/art/v2/ye-zhixian-v2.png"
const TEX_CUPS := "res://assets/art/tea/tea-cups-v1.png"
const TEX_BUST_SMILE := "res://assets/art/chapter1_cast/busts/jiang_smile.webp"
const TEX_BUST_WORRIED := "res://assets/art/chapter1_cast/busts/jiang_worried.webp"

const SCENE_CONFIGS := {
	"tea.sword_terrace": {
		"title": "问天峰 · 剑台",
		"subtitle": "云岚石台 · 一案两盏",
		"bg": "res://assets/art/tea/tea-terrace-v1.png",
		"world_size": Vector2(2048.0, 768.0),
		"spawn": Vector2(700.0, 682.0),
		"walk_rect": Rect2(190.0, 566.0, 1710.0, 180.0),
		"walk_poly": [
			Vector2(228.0, 574.0),
			Vector2(1005.0, 566.0),
			Vector2(1874.0, 576.0),
			Vector2(1900.0, 744.0),
			Vector2(192.0, 744.0),
		],
		"obstacles": [
			Rect2(1005.0, 500.0, 690.0, 168.0),
		],
		"hole_polys": [
			[
				Vector2(1008.0, 500.0),
				Vector2(1692.0, 500.0),
				Vector2(1695.0, 656.0),
				Vector2(1672.0, 668.0),
				Vector2(1026.0, 668.0),
				Vector2(1005.0, 656.0),
			],
		],
		"foot_radius": 10.0,
		"actor_height": 172.0,
		"ye_pos": Vector2(1778.0, 588.0),
		"env_profile": {
			"tint": Color(0.92, 0.95, 0.96, 1.0),
			"ambient": Color(0.84, 0.89, 0.91, 1.0),
			"sun_color": Color(1.0, 0.97, 0.90, 1.0),
			"rim_color": Color(0.76, 0.88, 0.92, 0.55),
			"warmth": 0.04,
			"contrast": 1.04,
		},
	},
	"tea.old_courtyard": {
		"title": "旧院",
		"subtitle": "青砖小院 · 旧物余温",
		"bg": "res://assets/art/tea-c/tea-courtyard-reference-v1.png",
		"world_size": Vector2(1869.0, 842.0),
		"spawn": Vector2(640.0, 636.0),
		"walk_rect": Rect2(200.0, 586.0, 1320.0, 214.0),
		"walk_poly": [
			Vector2(216.0, 588.0),
			Vector2(1504.0, 588.0),
			Vector2(1520.0, 796.0),
			Vector2(200.0, 796.0),
		],
		"obstacles": [
			Rect2(908.0, 636.0, 960.0, 206.0),
		],
		"hole_polys": [
			[
				Vector2(918.0, 636.0),
				Vector2(1868.0, 636.0),
				Vector2(1868.0, 842.0),
				Vector2(908.0, 842.0),
				Vector2(908.0, 650.0),
			],
		],
		"foot_radius": 8.0,
		"actor_height": 178.0,
		"ye_pos": Vector2(-999.0, -999.0),
		"env_profile": {
			"tint": Color(0.93, 0.91, 0.88, 1.0),
			"ambient": Color(0.82, 0.80, 0.78, 1.0),
			"sun_color": Color(0.98, 0.90, 0.76, 1.0),
			"rim_color": Color(0.88, 0.78, 0.64, 0.45),
			"warmth": 0.12,
			"contrast": 1.05,
		},
	},
}

const OBJECT_WORLD_MAP := {
	# tea.sword_terrace (2048 x 768)
	"tea.cup_first": {"pos": Vector2(1248.0, 488.0), "approach": Vector2(1176.0, 704.0), "offset": Vector2(0.0, -76.0), "cup": 1},
	"tea.cup_second": {"pos": Vector2(1498.0, 492.0), "approach": Vector2(1432.0, 704.0), "offset": Vector2(0.0, -76.0), "cup": 2},
	"tea.cup_first_return": {"pos": Vector2(1248.0, 488.0), "approach": Vector2(1176.0, 704.0), "offset": Vector2(0.0, -76.0), "cup": 1},
	"tea.cup_second_return": {"pos": Vector2(1498.0, 492.0), "approach": Vector2(1432.0, 704.0), "offset": Vector2(0.0, -76.0), "cup": 2},
	# tea.old_courtyard (1869 x 842)
	"tea.medicine_pot": {"pos": Vector2(288.0, 566.0), "approach": Vector2(360.0, 632.0), "offset": Vector2(0.0, -58.0)},
	"tea.medical_early": {"pos": Vector2(298.0, 560.0), "approach": Vector2(360.0, 632.0), "offset": Vector2(0.0, -58.0)},
	"tea.window": {"pos": Vector2(285.0, 326.0), "approach": Vector2(340.0, 608.0), "offset": Vector2(0.0, -40.0)},
	"tea.coats": {"pos": Vector2(1152.0, 376.0), "approach": Vector2(1145.0, 608.0), "offset": Vector2(0.0, -40.0)},
	"tea.household": {"pos": Vector2(1228.0, 638.0), "approach": Vector2(1195.0, 622.0), "offset": Vector2(0.0, -54.0)},
	"tea.ledger": {"pos": Vector2(1505.0, 668.0), "approach": Vector2(1385.0, 616.0), "offset": Vector2(0.0, -54.0)},
	"tea.medical_habits": {"pos": Vector2(1492.0, 668.0), "approach": Vector2(1385.0, 616.0), "offset": Vector2(0.0, -54.0)},
	"tea.cabinet": {"pos": Vector2(1515.0, 442.0), "approach": Vector2(1410.0, 608.0), "offset": Vector2(0.0, -42.0)},
	"tea.letter": {"pos": Vector2(1555.0, 666.0), "approach": Vector2(1395.0, 616.0), "offset": Vector2(0.0, -54.0)},
	"tea.memory": {"pos": Vector2(1545.0, 664.0), "approach": Vector2(1395.0, 616.0), "offset": Vector2(0.0, -54.0)},
	"tea.record_early": {"pos": Vector2(1425.0, 666.0), "approach": Vector2(1330.0, 616.0), "offset": Vector2(-10.0, -54.0)},
	"tea.record_late": {"pos": Vector2(1555.0, 666.0), "approach": Vector2(1395.0, 616.0), "offset": Vector2(0.0, -54.0)},
	"tea.record_last": {"pos": Vector2(1685.0, 666.0), "approach": Vector2(1455.0, 616.0), "offset": Vector2(10.0, -54.0)},
	"tea.last_day": {"pos": Vector2(1558.0, 664.0), "approach": Vector2(1395.0, 616.0), "offset": Vector2(0.0, -54.0)},
	"tea.notice_death": {"pos": Vector2(1432.0, 606.0), "approach": Vector2(1335.0, 614.0), "offset": Vector2(0.0, -52.0)},
	"tea.notice_cups": {"pos": Vector2(1568.0, 664.0), "approach": Vector2(1395.0, 616.0), "offset": Vector2(0.0, -54.0)},
}

var _scene_id: String = "tea.sword_terrace"
var _quest: Dictionary = {}
var _objects: Array[Dictionary] = []
var _actions: Array[Dictionary] = []
var _flags: Dictionary = {}
var _journal_lines: Array[String] = []
var _selected_object: Dictionary = {}
var _status_message: String = ""
var _input_locked: bool = false
var _music_enabled: bool = true
var _journal_open: bool = false
var _npc_speech: Dictionary = {}

var _actor_pos: Vector2 = Vector2(700.0, 682.0)
var _target_pos: Vector2 = Vector2(700.0, 682.0)
var _waypoints: Array[Vector2] = []
var _facing_x: float = 1.0
var _moving: bool = false
var _walk_phase: float = 0.0
var _pending_trigger_kind: String = ""
var _pending_trigger_id: String = ""
var _cam_x: float = 0.0
var _cam_y: float = 0.0
var _ending_zoom: float = 1.0
var _last_step_half: int = 0
var _scale_factor: float = 1.0
var _nearest_hotspot_id: String = ""
var _nearest_hotspot_kind: String = ""
var _ambient_time: float = 0.0

var _viewport_clip: Control
var _world_root: Control
var _bg_rect: TextureRect
var _mist_layer: Control
var _actors_layer: Control
var _cups_node: Control
var _cup_first_view: Control
var _cup_second_view: Control
var _ye_sprite: TextureRect
var _ye_shadow: _EllipseShadow
var _jiang_node: Control
var _jiang_reflection: TextureRect
var _jiang_refl_mat: ShaderMaterial
var _jiang_sprite: TextureRect
var _jiang_shadow: _EllipseShadow
var _fg_occluder_bands: Array[TextureRect] = []
var _motion: RefCounted
var _run_mode: bool = false
var _auto_run_target: bool = false
var _jiang_visual_size := Vector2(84.0, 172.0)
var _jiang_foot_offset_y := 0.0
var _jiang_natural_facing := 1.0
var _parallax_shift_cur := 0.0
var _last_actor_x := 700.0
var _hair_inertia_pos := 0.0
var _hair_inertia_vel := 0.0
var _prev_facing_x := 1.0
var _prev_dorsal := false
var _prev_motion_state := "idle"
var _atmosphere_overlay: _TeaAtmosphereDraw
var _pills_layer: Control
var _pill_buttons: Dictionary = {}

var _hud_layer: Control
var _place_plaque: PanelContainer
var _place_title_lbl: Label
var _place_stage_lbl: Label
var _place_hint_lbl: Label
var _utility_bar: HBoxContainer
var _journal_btn: Button
var _music_btn: Button
var _journal_drawer: PanelContainer
var _journal_list: VBoxContainer
var _actions_bar: PanelContainer
var _actions_row: HBoxContainer
var _inspect_scroll: PanelContainer
var _inspect_portrait: TextureRect
var _inspect_title: Label
var _inspect_badge: Label
var _inspect_body: Label
var _inspect_actions_row: HFlowContainer
var _status_pill: PanelContainer
var _status_lbl: Label

var _tex_cache: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	_motion = WuxiaMotion.new()
	_motion.set_character("jiang")
	_motion._profile["visual_h"] = float((SCENE_CONFIGS.get(_scene_id, SCENE_CONFIGS["tea.sword_terrace"]) as Dictionary).get("actor_height", 172.0))
	_build_tree()
	resized.connect(_on_resized)
	_refresh_scene_visuals()
	_refresh_hud()
	_apply_layout(true)
	call_deferred("_apply_layout", true)


func setup(payload: Dictionary) -> void:
	var next_scene := str(payload.get("scene_id", "tea.sword_terrace"))
	if not SCENE_CONFIGS.has(next_scene):
		next_scene = "tea.sword_terrace"
	var scene_changed := next_scene != _scene_id
	_scene_id = next_scene
	_quest = (payload.get("quest", {}) as Dictionary).duplicate(true)
	_flags = (payload.get("flags", {}) as Dictionary).duplicate(true)
	_selected_object = (payload.get("selected_object", {}) as Dictionary).duplicate(true)
	_status_message = str(payload.get("status_message", ""))
	_input_locked = bool(payload.get("input_locked", false))
	_music_enabled = bool(payload.get("music_enabled", true))
	_journal_open = bool(payload.get("journal_open", _journal_open))
	_objects.clear()
	for raw_obj: Variant in payload.get("objects", []):
		if raw_obj is Dictionary:
			_objects.append((raw_obj as Dictionary).duplicate(true))
	_actions.clear()
	for raw_act: Variant in payload.get("actions", []):
		if raw_act is Dictionary:
			_actions.append((raw_act as Dictionary).duplicate(true))
	_journal_lines.clear()
	for raw_line: Variant in payload.get("journal_lines", []):
		_journal_lines.append(str(raw_line))

	var cfg: Dictionary = SCENE_CONFIGS[_scene_id]
	if payload.has("actor_pos") and payload["actor_pos"] is Vector2:
		_actor_pos = _clamp_walkable(payload["actor_pos"] as Vector2)
		_target_pos = _actor_pos
		_moving = false
	elif scene_changed:
		_actor_pos = cfg["spawn"] as Vector2
		_target_pos = _actor_pos
		_moving = false
		_pending_trigger_kind = ""
		_pending_trigger_id = ""
		_npc_speech = {}
		_facing_x = 1.0 if _scene_id == "tea.sword_terrace" else 1.0
	if payload.has("cam_x"):
		_cam_x = float(payload["cam_x"])
	if not _selected_object.is_empty():
		_npc_speech = {}

	if is_inside_tree():
		_refresh_scene_visuals()
		_refresh_hud()
		_apply_layout(scene_changed)


func get_actor_pos() -> Vector2:
	return _actor_pos


func get_cam_x() -> float:
	return _cam_x


func is_journal_open() -> bool:
	return _journal_open


func _load_tex(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path)
	return _tex_cache[path] as Texture2D


func _build_tree() -> void:
	_viewport_clip = Control.new()
	_viewport_clip.name = "TeaViewportClip"
	_viewport_clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_viewport_clip.clip_contents = true
	_viewport_clip.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_viewport_clip)

	_world_root = Control.new()
	_world_root.name = "TeaWorldRoot"
	_world_root.mouse_filter = Control.MOUSE_FILTER_PASS
	_viewport_clip.add_child(_world_root)

	_bg_rect = TextureRect.new()
	_bg_rect.name = "TeaBackdrop"
	_bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_root.add_child(_bg_rect)

	_mist_layer = Control.new()
	_mist_layer.name = "TeaMistLayer"
	_mist_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mist_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_root.add_child(_mist_layer)

	_actors_layer = Control.new()
	_actors_layer.name = "TeaActorsLayer"
	_actors_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_actors_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_root.add_child(_actors_layer)

	_cups_node = Control.new()
	_cups_node.name = "TeaCupsLayer"
	_cups_node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cups_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_actors_layer.add_child(_cups_node)

	_cup_first_view = _build_cup_widget("TeaCupFirst", 1)
	_cup_second_view = _build_cup_widget("TeaCupSecond", 2)
	_cups_node.add_child(_cup_first_view)
	_cups_node.add_child(_cup_second_view)

	_ye_shadow = _EllipseShadow.new()
	_ye_shadow.name = "YeShadow"
	_ye_shadow.size = Vector2(76.0, 22.0)
	_actors_layer.add_child(_ye_shadow)

	_ye_sprite = TextureRect.new()
	_ye_sprite.name = "YeZhixianActor"
	_ye_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ye_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_ye_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if VOL_ACTOR_SHADER != null:
		var y_mat := ShaderMaterial.new()
		y_mat.shader = VOL_ACTOR_SHADER
		_ye_sprite.material = y_mat
	_actors_layer.add_child(_ye_sprite)

	_jiang_node = Control.new()
	_jiang_node.name = "JiangWalkActor"
	_jiang_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_actors_layer.add_child(_jiang_node)

	_jiang_reflection = TextureRect.new()
	_jiang_reflection.name = "JiangPlanarReflection"
	_jiang_reflection.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_jiang_reflection.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_jiang_reflection.flip_v = true
	_jiang_reflection.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var refl_sh := Shader.new()
	refl_sh.code = """
shader_type canvas_item;
uniform vec4 region_uv = vec4(0.0, 0.0, 1.0, 1.0);
uniform float ripple_time = 0.0;
uniform float refl_alpha = 0.14;
void fragment() {
	float lu_y = clamp((UV.y - region_uv.y) / max(0.0001, region_uv.w), 0.0, 1.0);
	float shim = sin(lu_y * 24.0 + ripple_time * 3.4) * 0.0075 * region_uv.z * (1.0 - lu_y * 0.5);
	vec2 mn = region_uv.xy + region_uv.zw * 0.003;
	vec2 mx = region_uv.xy + region_uv.zw * 0.997;
	vec4 c = texture(TEXTURE, clamp(vec2(UV.x + shim, UV.y), mn, mx));
	float fade = pow(clamp((lu_y - 0.36) / 0.64, 0.0, 1.0), 2.1) * refl_alpha;
	COLOR = vec4(mix(c.rgb, vec3(0.76, 0.88, 0.94), 0.30) * 0.85, c.a * fade);
}
"""
	_jiang_refl_mat = ShaderMaterial.new()
	_jiang_refl_mat.shader = refl_sh
	_jiang_reflection.material = _jiang_refl_mat
	_jiang_node.add_child(_jiang_reflection)

	_jiang_shadow = _EllipseShadow.new()
	_jiang_shadow.name = "JiangShadow"
	_jiang_shadow.size = Vector2(76.0, 22.0)
	_jiang_shadow.position = Vector2(-38.0, -11.0)
	_jiang_node.add_child(_jiang_shadow)

	_jiang_sprite = TextureRect.new()
	_jiang_sprite.name = "JiangSprite"
	_jiang_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_jiang_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_jiang_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if VOL_ACTOR_SHADER != null:
		var j_mat := ShaderMaterial.new()
		j_mat.shader = VOL_ACTOR_SHADER
		_jiang_sprite.material = j_mat
	_jiang_sprite.texture = _load_tex(TEX_JIANG)
	_jiang_node.add_child(_jiang_sprite)

	_atmosphere_overlay = _TeaAtmosphereDraw.new()
	_atmosphere_overlay.name = "TeaAtmosphereDraw"
	_atmosphere_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_atmosphere_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_root.add_child(_atmosphere_overlay)

	_build_hud()


func _build_cup_widget(node_name: String, cup_idx: int) -> Control:
	var holder := Control.new()
	holder.name = node_name
	holder.size = Vector2(76.0, 70.0)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sh := _EllipseShadow.new()
	sh.sun_alpha = 0.0
	sh.size = Vector2(60.0, 16.0)
	sh.position = Vector2(8.0, 52.0)
	holder.add_child(sh)

	var tex_rect := TextureRect.new()
	tex_rect.name = "CupArt"
	tex_rect.position = Vector2(4.0, 4.0)
	tex_rect.size = Vector2(68.0, 62.0)
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base_tex := _load_tex(TEX_CUPS)
	if base_tex != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = base_tex
		atlas.region = Rect2(139.0, 184.0, 611.0, 535.0) if cup_idx == 1 else Rect2(1024.0, 184.0, 613.0, 535.0)
		tex_rect.texture = atlas
	holder.add_child(tex_rect)

	var fill_draw := _TeaCupFillDraw.new()
	fill_draw.name = "TeaFillSurface"
	fill_draw.position = Vector2(0.0, 0.0)
	fill_draw.size = Vector2(76.0, 70.0)
	fill_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill_draw.visible = false
	holder.add_child(fill_draw)
	return holder


func _build_hud() -> void:
	_hud_layer = Control.new()
	_hud_layer.name = "TeaWalkHUD"
	_hud_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud_layer.z_as_relative = false
	_hud_layer.z_index = 1200
	_hud_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_hud_layer)

	_pills_layer = Control.new()
	_pills_layer.name = "TeaHotspotPills"
	_pills_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pills_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	_hud_layer.add_child(_pills_layer)

	# Top-left scene & quest stage plaque
	_place_plaque = PanelContainer.new()
	_place_plaque.name = "TeaPlacePlaque"
	_place_plaque.position = Vector2(20.0, 16.0)
	_place_plaque.add_theme_stylebox_override("panel", _song_style(PAPER_CARD, BORDER_BRONZE, 8, 2, 12, 8))
	_hud_layer.add_child(_place_plaque)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 3)
	_place_plaque.add_child(pv)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 8)
	pv.add_child(top_row)

	var tag_lbl := _make_label("两盏茶 · 漫游", 13, PAPER_CARD, false)
	var tag_box := PanelContainer.new()
	tag_box.add_theme_stylebox_override("panel", _song_style(ACCENT_TEAL, BORDER_GOLD, 4, 1, 7, 2))
	tag_box.add_child(tag_lbl)
	top_row.add_child(tag_box)

	_place_title_lbl = _make_label("问天峰 · 剑台", 20, INK_DARK, false)
	top_row.add_child(_place_title_lbl)

	_place_stage_lbl = _make_label("", 15, ACCENT_CRIMSON, false)
	pv.add_child(_place_stage_lbl)

	_place_hint_lbl = _make_label("点击地面漫步 · 点击名牌走近查看 · WASD/E 交互", 13, INK_MUTED, false)
	pv.add_child(_place_hint_lbl)

	# Top-right compact utility pills
	_utility_bar = HBoxContainer.new()
	_utility_bar.name = "TeaTopRightBar"
	_utility_bar.anchor_left = 1.0
	_utility_bar.anchor_right = 1.0
	_utility_bar.offset_left = -310.0
	_utility_bar.offset_right = -20.0
	_utility_bar.offset_top = 16.0
	_utility_bar.offset_bottom = 54.0
	_utility_bar.alignment = BoxContainer.ALIGNMENT_END
	_utility_bar.add_theme_constant_override("separation", 8)
	_hud_layer.add_child(_utility_bar)

	_journal_btn = _make_pill_button("行止札记", "TeaJournalToggleBtn", _on_toggle_journal)
	_utility_bar.add_child(_journal_btn)

	_music_btn = _make_pill_button("清音:开", "TeaMusicToggleBtn", func() -> void: toggle_music_requested.emit())
	_utility_bar.add_child(_music_btn)

	var sys_btn := _make_pill_button("系统", "TeaSystemMenuBtn", func() -> void: toggle_system_menu_requested.emit())
	_utility_bar.add_child(sys_btn)

	# Slide-over journal drawer (closed by default)
	_journal_drawer = PanelContainer.new()
	_journal_drawer.name = "TeaJournalDrawer"
	_journal_drawer.anchor_left = 1.0
	_journal_drawer.anchor_right = 1.0
	_journal_drawer.offset_left = -356.0
	_journal_drawer.offset_right = -20.0
	_journal_drawer.offset_top = 108.0
	_journal_drawer.offset_bottom = 456.0
	_journal_drawer.visible = false
	_journal_drawer.add_theme_stylebox_override("panel", _song_style(PAPER_CARD, BORDER_BRONZE, 8, 2, 14, 10))
	_hud_layer.add_child(_journal_drawer)

	var jv := VBoxContainer.new()
	jv.add_theme_constant_override("separation", 6)
	_journal_drawer.add_child(jv)
	var j_hdr := HBoxContainer.new()
	var j_title := _make_label("《两盏茶》 · 行止与札记", 17, INK_DARK, false)
	j_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	j_hdr.add_child(j_title)
	var j_close := _make_pill_button("收起", "TeaJournalCloseBtn", _on_toggle_journal)
	j_close.custom_minimum_size = Vector2(56.0, 26.0)
	j_hdr.add_child(j_close)
	jv.add_child(j_hdr)

	var j_scroll := ScrollContainer.new()
	j_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	j_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	jv.add_child(j_scroll)
	_journal_list = VBoxContainer.new()
	_journal_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_journal_list.add_theme_constant_override("separation", 6)
	j_scroll.add_child(_journal_list)

	# Status feedback toast (top-center subtle pill)
	_status_pill = PanelContainer.new()
	_status_pill.name = "TeaStatusPill"
	_status_pill.anchor_left = 0.5
	_status_pill.anchor_right = 0.5
	_status_pill.offset_left = -240.0
	_status_pill.offset_right = 240.0
	_status_pill.offset_top = 18.0
	_status_pill.visible = false
	_status_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_pill.add_theme_stylebox_override("panel", _song_style(Color(0.98, 0.95, 0.88, 0.94), BORDER_GOLD, 6, 1, 12, 6))
	_hud_layer.add_child(_status_pill)
	_status_lbl = _make_label("", 15, INK_DARK, true)
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_pill.add_child(_status_lbl)

	# Scene progression / go-to actions bar (top-right under utility bar)
	_actions_bar = PanelContainer.new()
	_actions_bar.name = "TeaSceneActionsBar"
	_actions_bar.anchor_left = 1.0
	_actions_bar.anchor_right = 1.0
	_actions_bar.anchor_top = 0.0
	_actions_bar.anchor_bottom = 0.0
	_actions_bar.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_actions_bar.grow_vertical = Control.GROW_DIRECTION_END
	_actions_bar.offset_right = -20.0
	_actions_bar.offset_top = 60.0
	_actions_bar.offset_bottom = 98.0
	_actions_bar.add_theme_stylebox_override("panel", _song_style(PAPER_CARD, BORDER_BRONZE, 8, 2, 10, 6))
	_hud_layer.add_child(_actions_bar)

	_actions_row = HBoxContainer.new()
	_actions_row.add_theme_constant_override("separation", 8)
	_actions_bar.add_child(_actions_row)

	# Bottom Song-paper inspection / NPC dialogue scroll
	_inspect_scroll = PanelContainer.new()
	_inspect_scroll.name = "TeaInspectScroll"
	_inspect_scroll.anchor_left = 0.0
	_inspect_scroll.anchor_right = 1.0
	_inspect_scroll.anchor_top = 1.0
	_inspect_scroll.anchor_bottom = 1.0
	_inspect_scroll.offset_left = 36.0
	_inspect_scroll.offset_right = -36.0
	_inspect_scroll.offset_top = -196.0
	_inspect_scroll.offset_bottom = -16.0
	_inspect_scroll.visible = false
	_inspect_scroll.add_theme_stylebox_override("panel", _song_style(PAPER_CARD, BORDER_BRONZE, 10, 2, 14, 12))
	_hud_layer.add_child(_inspect_scroll)

	var ih := HBoxContainer.new()
	ih.add_theme_constant_override("separation", 14)
	_inspect_scroll.add_child(ih)

	var portrait_frame := PanelContainer.new()
	portrait_frame.custom_minimum_size = Vector2(118.0, 140.0)
	portrait_frame.add_theme_stylebox_override("panel", _song_style(Color(0.91, 0.87, 0.78, 1.0), BORDER_BRONZE, 6, 1, 4, 4))
	ih.add_child(portrait_frame)

	_inspect_portrait = TextureRect.new()
	_inspect_portrait.name = "TeaInspectPortrait"
	_inspect_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_inspect_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_inspect_portrait.custom_minimum_size = Vector2(108.0, 132.0)
	portrait_frame.add_child(_inspect_portrait)

	var iv := VBoxContainer.new()
	iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	iv.add_theme_constant_override("separation", 6)
	ih.add_child(iv)

	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 8)
	iv.add_child(header_row)

	_inspect_title = _make_label("", 20, INK_DARK, false, "ObjectTitle")
	_inspect_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(_inspect_title)

	_inspect_badge = _make_label("", 14, ACCENT_TEAL, false)
	header_row.add_child(_inspect_badge)

	var close_btn := _make_pill_button("收起 [Esc]", "ObjectCloseButton", _close_inspect_panel)
	close_btn.custom_minimum_size = Vector2(92.0, 30.0)
	header_row.add_child(close_btn)

	_inspect_body = _make_label("", 16, INK_DARK, true, "ObjectDescription")
	_inspect_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	iv.add_child(_inspect_body)

	_inspect_actions_row = HFlowContainer.new()
	_inspect_actions_row.add_theme_constant_override("h_separation", 8)
	_inspect_actions_row.add_theme_constant_override("v_separation", 6)
	iv.add_child(_inspect_actions_row)


func _refresh_scene_visuals() -> void:
	var cfg: Dictionary = SCENE_CONFIGS[_scene_id]
	_bg_rect.texture = _load_tex(str(cfg["bg"]))
	if _motion != null:
		_motion._profile["visual_h"] = float(cfg.get("actor_height", 172.0))

	var ye_base := _load_tex(TEX_UNIFIED_6)
	var ye_s := WuxiaMotion.authored_atlas_scale(ye_base)
	var ye_reg := Rect2(YE_UNIFIED_RECT.position * ye_s, YE_UNIFIED_RECT.size * ye_s)
	if ye_base != null:
		var y_atl := AtlasTexture.new()
		y_atl.atlas = ye_base
		y_atl.region = ye_reg
		_ye_sprite.texture = y_atl
	else:
		_ye_sprite.texture = _load_tex(TEX_YE)

	var y_mat := _ye_sprite.material as ShaderMaterial
	if y_mat != null:
		var yn_tex := _load_tex(TEX_UNIFIED_6_NORM)
		y_mat.set_shader_parameter("has_normal_map", yn_tex != null)
		if yn_tex != null:
			y_mat.set_shader_parameter("normal_tex", yn_tex)
		if ye_base != null:
			var yw := maxf(1.0, float(ye_base.get_width()))
			var yh := maxf(1.0, float(ye_base.get_height()))
			y_mat.set_shader_parameter("region_uv", Vector4(
				ye_reg.position.x / yw,
				ye_reg.position.y / yh,
				ye_reg.size.x / yw,
				ye_reg.size.y / yh
			))
		else:
			y_mat.set_shader_parameter("region_uv", Vector4(0.0, 0.0, 1.0, 1.0))

	var is_terrace := _scene_id == "tea.sword_terrace"
	_cups_node.visible = is_terrace
	var both_filled := bool(_flags.get("tea_cup_first_filled", false)) and bool(_flags.get("tea_cup_second_filled", false))
	_ye_sprite.visible = is_terrace and not both_filled
	_ye_shadow.visible = _ye_sprite.visible
	if is_instance_valid(_jiang_reflection):
		_jiang_reflection.visible = is_terrace
	if is_terrace:
		var c1_filled := bool(_flags.get("tea_cup_first_filled", false))
		var c2_filled := bool(_flags.get("tea_cup_second_filled", false))
		var c1_draw := _cup_first_view.get_node_or_null("TeaFillSurface") as _TeaCupFillDraw
		var c2_draw := _cup_second_view.get_node_or_null("TeaFillSurface") as _TeaCupFillDraw
		if c1_draw != null:
			c1_draw.set_filled(c1_filled)
		if c2_draw != null:
			c2_draw.set_filled(c2_filled)

	_atmosphere_overlay.set_scene(_scene_id, bool(_flags.get("tea_cup_first_filled", false)), bool(_flags.get("tea_cup_second_filled", false)))
	_rebuild_fg_occluder_bands()
	_rebuild_hotspot_pills()
	_sync_jiang_motion_visual()
	_update_tea_volumetric_cd(0.0)
	_sync_actor_transforms()


func _rebuild_fg_occluder_bands() -> void:
	for b: TextureRect in _fg_occluder_bands:
		if is_instance_valid(b):
			b.queue_free()
	_fg_occluder_bands.clear()
	if not is_instance_valid(_actors_layer) or not is_instance_valid(_bg_rect) or _bg_rect.texture == null:
		return
	var cfg: Dictionary = SCENE_CONFIGS[_scene_id]
	var world_sz: Vector2 = cfg.get("world_size", Vector2(2048.0, 768.0)) as Vector2
	_fg_occluder_bands = ForegroundOcc.build_ysort_occluder_bands(
		_actors_layer,
		_scene_id,
		_bg_rect.texture,
		world_sz,
		_bg_rect.stretch_mode,
		"TeaFgOccluderBand",
		Callable(self, "_load_tex")
	)


func get_foreground_occluder_band_count() -> int:
	var n := 0
	for b: TextureRect in _fg_occluder_bands:
		if is_instance_valid(b) and b.visible:
			n += 1
	return n


func _rebuild_hotspot_pills() -> void:
	for child: Node in _pills_layer.get_children():
		child.queue_free()
	_pill_buttons.clear()

	# Ye Zhixian pill on sword terrace (unless silent ending reached)
	var both_filled := bool(_flags.get("tea_cup_first_filled", false)) and bool(_flags.get("tea_cup_second_filled", false))
	if _scene_id == "tea.sword_terrace" and not both_filled:
		var ye_pos: Vector2 = SCENE_CONFIGS[_scene_id]["ye_pos"] as Vector2
		var ye_btn := _create_hotspot_pill(
			"npc:ye_zhixian",
			"◆ 叶师叔 · 叶之闲",
			ye_pos + Vector2(0.0, -198.0),
			func() -> void: _walk_to_and_trigger(ye_pos + Vector2(-95.0, 26.0), "npc", "ye_zhixian")
		)
		_pills_layer.add_child(ye_btn)
		_pill_buttons["npc:ye_zhixian"] = {"btn": ye_btn, "world": ye_pos + Vector2(0.0, -198.0), "anchor": ye_pos}

	# Walkable doorway/staircase scene portal hotspots
	if _scene_id == "tea.sword_terrace" and not both_filled:
		for act: Dictionary in _actions:
			if str(act.get("id", "")) == "tea_go_courtyard" and bool(act.get("enabled", false)):
				var p_world := Vector2(1895.0, 420.0)
				var p_btn := _create_hotspot_pill(
					"portal:courtyard",
					"◆ 沿石阶前往旧院 →",
					p_world,
					func() -> void: _walk_to_and_trigger(Vector2(1845.0, 682.0), "portal", "tea_go_courtyard")
				)
				_pills_layer.add_child(p_btn)
				_pill_buttons["portal:tea_go_courtyard"] = {"btn": p_btn, "world": p_world, "anchor": Vector2(1845.0, 682.0)}
				break
	elif _scene_id == "tea.old_courtyard":
		var portal_aid := ""
		var portal_label := "◆ 沿石阶重返剑台"
		for aid_try: String in ["tea_open_ending", "tea_revisit_terrace"]:
			for act: Dictionary in _actions:
				if str(act.get("id", "")) == aid_try and bool(act.get("enabled", false)):
					portal_aid = aid_try
					portal_label = "◆ " + str(act.get("label", portal_label))
					break
			if not portal_aid.is_empty():
				break
		if not portal_aid.is_empty():
			var p_world_cy := Vector2(635.0, 488.0)
			var p_btn_cy := _create_hotspot_pill(
				"portal:terrace",
				portal_label,
				p_world_cy,
				func() -> void: _walk_to_and_trigger(Vector2(635.0, 616.0), "portal", portal_aid)
			)
			_pills_layer.add_child(p_btn_cy)
			_pill_buttons["portal:" + portal_aid] = {"btn": p_btn_cy, "world": p_world_cy, "anchor": Vector2(635.0, 616.0)}

	# Quest objects filtered by backend session
	var stacked_counts: Dictionary = {}
	for obj: Dictionary in _objects:
		var oid := str(obj.get("id", ""))
		if oid.is_empty():
			continue
		var map_entry: Dictionary = OBJECT_WORLD_MAP.get(oid, {"pos": Vector2(1000.0, 620.0), "approach": Vector2(1000.0, 640.0), "offset": Vector2(0.0, -54.0)})
		var base_pos: Vector2 = map_entry["pos"] as Vector2
		var off: Vector2 = map_entry.get("offset", Vector2(0.0, -54.0)) as Vector2
		var stack_key := "%d_%d" % [int(round(base_pos.x / 64.0)), int(round(base_pos.y / 64.0))]
		var stack_idx := int(stacked_counts.get(stack_key, 0))
		stacked_counts[stack_key] = stack_idx + 1
		var pill_world := base_pos + off + Vector2(0.0, -34.0 * float(stack_idx))
		var inspected := bool(obj.get("inspected", false))
		var label_str := str(obj.get("label", oid))
		var badge := "✓ " if inspected else "★ "
		var approach_pos: Vector2 = map_entry.get("approach", base_pos) as Vector2
		var btn := _create_hotspot_pill(
			oid,
			badge + label_str,
			pill_world,
			func() -> void: _walk_to_and_trigger(approach_pos, "object", oid),
			inspected
		)
		_pills_layer.add_child(btn)
		_pill_buttons[oid] = {"btn": btn, "world": pill_world, "anchor": base_pos}


func _create_hotspot_pill(key: String, text_val: String, world_pt: Vector2, on_click: Callable, muted: bool = false) -> Button:
	var btn := Button.new()
	btn.name = "TeaHotspot_%s" % key.replace(".", "_").replace(":", "_")
	btn.text = text_val
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 15)
	var tc := INK_MUTED if muted else INK_DARK
	btn.add_theme_color_override("font_color", tc)
	btn.add_theme_color_override("font_hover_color", ACCENT_CRIMSON)
	btn.add_theme_color_override("font_pressed_color", INK_DARK)
	var normal := _song_style(PAPER_PILL if muted else PAPER_PILL_ACTIVE, BORDER_BRONZE if muted else BORDER_GOLD, 12, 1, 10, 4)
	var hover := _song_style(PAPER_PILL_ACTIVE, ACCENT_CRIMSON, 12, 2, 10, 4)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.pressed.connect(on_click)
	btn.set_meta("pill_world", world_pt)
	btn.set_meta("pill_muted", muted)
	return btn


func _refresh_hud() -> void:
	var cfg: Dictionary = SCENE_CONFIGS[_scene_id]
	_place_title_lbl.text = str(cfg["title"])
	var stage_label := str(_quest.get("stage_label", "归剑问天"))
	var both_filled := _scene_id == "tea.sword_terrace" and bool(_flags.get("tea_cup_first_filled", false)) and bool(_flags.get("tea_cup_second_filled", false))
	if both_filled:
		stage_label = "两盏已满 · 静立台前"
		_place_hint_lbl.visible = false
		_utility_bar.visible = false
		_journal_open = false
		_journal_drawer.visible = false
		_pills_layer.visible = false
		_status_pill.visible = false
	else:
		_place_hint_lbl.visible = true
		_place_hint_lbl.text = "点击地面漫步 · 点击名牌走近查看 · WASD/E 交互"
		_utility_bar.visible = true
		_pills_layer.visible = true
	_place_stage_lbl.text = "两盏热茶，静静立在剑台木案之上。" if both_filled else ("%s · %s" % [str(cfg["subtitle"]), stage_label])

	_music_btn.text = "清音:开" if _music_enabled else "清音:关"
	_journal_drawer.visible = _journal_open
	_journal_btn.text = "收起札记" if _journal_open else "行止札记"

	for child: Node in _journal_list.get_children():
		child.queue_free()
	var stages: Array = _quest.get("stages", []) as Array
	if not stages.is_empty():
		_journal_list.add_child(_make_label("当前线索进度：", 14, ACCENT_TEAL, false))
		for st: Variant in stages:
			if not (st is Dictionary):
				continue
			var sd := st as Dictionary
			var done := bool(sd.get("done", false))
			var cur := bool(sd.get("current", false))
			var mark := "✓ " if done else ("◆ " if cur else "· ")
			var col := ACCENT_TEAL if done else (ACCENT_CRIMSON if cur else INK_MUTED)
			_journal_list.add_child(_make_label(mark + str(sd.get("label", "")), 14, col, true))
	if not _journal_lines.is_empty():
		var sep := HSeparator.new()
		_journal_list.add_child(sep)
		_journal_list.add_child(_make_label("近期札记：", 14, ACCENT_TEAL, false))
		for line: String in _journal_lines:
			_journal_list.add_child(_make_label("· " + line, 14, INK_DARK, true))

	if not _status_message.is_empty() and _selected_object.is_empty() and _npc_speech.is_empty():
		_status_lbl.text = _status_message
		_status_pill.visible = true
	else:
		_status_pill.visible = false

	# Scene-level actions: show enabled actions plus at most 1 upcoming locked milestone
	for child: Node in _actions_row.get_children():
		child.queue_free()
	var shown_actions := 0
	var shown_locked := 0
	for act: Dictionary in _actions:
		var aid := str(act.get("id", ""))
		if not aid.begins_with("tea_") and aid != "rest":
			continue
		var enabled := bool(act.get("enabled", false))
		if not enabled:
			if shown_locked >= 1:
				continue
			shown_locked += 1
		var b := _make_pill_button(str(act.get("label", aid)), "SceneAction_%s" % aid, func() -> void: scene_action_requested.emit(aid))
		b.disabled = not enabled or _input_locked
		b.tooltip_text = str(act.get("reason", act.get("description", "")))
		if enabled:
			b.add_theme_stylebox_override("normal", _song_style(Color(0.985, 0.945, 0.84, 0.96), BORDER_GOLD, 6, 2, 12, 6))
			b.add_theme_color_override("font_color", ACCENT_CRIMSON)
		_actions_row.add_child(b)
		shown_actions += 1
	_actions_bar.visible = shown_actions > 0

	# Bottom inspection scroll (Quest Object or Ye Zhixian dialogue)
	for child: Node in _inspect_actions_row.get_children():
		child.queue_free()
	if not _selected_object.is_empty():
		var oid := str(_selected_object.get("id", ""))
		_inspect_title.text = str(_selected_object.get("label", "物件"))
		_inspect_badge.text = "已查看 · 可再次细看" if bool(_selected_object.get("inspected", false)) else "初见此物"
		_inspect_body.text = str(_selected_object.get("description", ""))
		_inspect_portrait.texture = _load_tex(TEX_BUST_WORRIED if _scene_id == "tea.old_courtyard" else TEX_BUST_SMILE)
		var acts_arr: Variant = _selected_object.get("actions", [])
		if acts_arr is Array:
			for raw_oa: Variant in acts_arr as Array:
				if not (raw_oa is Dictionary):
					continue
				var oa := raw_oa as Dictionary
				var act_id := str(oa.get("id", ""))
				if act_id.is_empty():
					continue
				var ob := _make_pill_button(str(oa.get("label", act_id)), "ObjectAction_%s" % act_id, func() -> void:
					if act_id in ["tea_fill_first", "tea_fill_second"]:
						WuxiaUiSfx.play(self, "tea_pour", -6.0)
					else:
						WuxiaUiSfx.play(self, "page_turn", -8.0)
					object_action_requested.emit(oid, act_id)
				)
				ob.disabled = not bool(oa.get("enabled", false)) or _input_locked
				ob.tooltip_text = str(oa.get("reason", oa.get("description", "")))
				if bool(oa.get("enabled", false)):
					ob.add_theme_stylebox_override("normal", _song_style(Color(0.16, 0.35, 0.29, 1.0), BORDER_GOLD, 6, 1, 12, 6))
					ob.add_theme_color_override("font_color", Color("#fff8e4"))
					ob.add_theme_color_override("font_hover_color", Color("#ffe596"))
				_inspect_actions_row.add_child(ob)
		_inspect_scroll.visible = true
	elif not _npc_speech.is_empty():
		_inspect_title.text = str(_npc_speech.get("speaker", "叶之闲"))
		_inspect_badge.text = "问天峰 · 台畔旧谈"
		_inspect_body.text = str(_npc_speech.get("text", ""))
		_inspect_portrait.texture = _load_tex(TEX_YE)
		_inspect_scroll.visible = true
	else:
		_inspect_scroll.visible = false


func _on_resized() -> void:
	_apply_layout(false)


func _apply_layout(snap_camera: bool = false) -> void:
	var vp := size
	if vp.x <= 1.0 or vp.y <= 1.0:
		return
	var cfg: Dictionary = SCENE_CONFIGS[_scene_id]
	var world_size: Vector2 = cfg["world_size"] as Vector2
	_scale_factor = vp.y / maxf(world_size.y, 1.0)
	var both_filled := _scene_id == "tea.sword_terrace" and bool(_flags.get("tea_cup_first_filled", false)) and bool(_flags.get("tea_cup_second_filled", false))
	_ending_zoom = 1.07 if (both_filled and snap_camera) else (1.0 if not both_filled else _ending_zoom)
	var eff_scale := _scale_factor * _ending_zoom
	_world_root.size = world_size
	_world_root.scale = Vector2.ONE * eff_scale

	var scaled_w := world_size.x * eff_scale
	var scaled_h := world_size.y * eff_scale
	var focus_pt := Vector2(1373.0, 490.0) if both_filled else _actor_pos
	if scaled_w <= vp.x:
		_cam_x = (scaled_w - vp.x) * 0.5
	else:
		var target_cam := clampf(focus_pt.x * eff_scale - vp.x * 0.5, 0.0, scaled_w - vp.x)
		_cam_x = target_cam if snap_camera else lerpf(_cam_x, target_cam, 0.22)
	_cam_y = clampf(focus_pt.y * eff_scale - vp.y * 0.5, 0.0, maxf(0.0, scaled_h - vp.y)) if both_filled else 0.0
	_world_root.position = Vector2(-_cam_x, -_cam_y)
	_sync_actor_transforms()
	_layout_pills()


func get_player_lighting_state() -> Dictionary:
	return _compute_tea_environment_lighting(_actor_pos)


func _compute_tea_environment_lighting(pos: Vector2) -> Dictionary:
	if _scene_id == "tea.old_courtyard":
		var in_eaves := pos.y < 612.0 or pos.x < 420.0
		var near_stove := pos.x < 520.0
		return {
			"env_tint": Color(0.98, 0.94, 0.88, 1.0),
			"key_dir": Vector2(0.52, -0.56),
			"rim_color": Color(1.0, 0.84, 0.58, 0.44),
			"canopy_shade": 0.78 if in_eaves else 0.98,
			"bounce_color": Color(0.96, 0.72, 0.44, 0.28 if near_stove else 0.16),
			"wind_strength": 0.28,
			"sun_offset": Vector2(-15.0, -5.0),
			"sun_rot": 0.18,
			"sun_alpha": 0.15,
			"contact_alpha": 0.34,
		}
	var cliff_t := clampf((pos.x - 950.0) / 750.0, 0.0, 1.0)
	return {
		"env_tint": Color(0.95, 0.98, 1.0, 1.0),
		"key_dir": Vector2(-0.54, -0.58),
		"rim_color": Color(0.72, 0.94, 0.98, 0.50),
		"canopy_shade": 1.0,
		"bounce_color": Color(0.56, 0.88, 0.96, lerpf(0.14, 0.34, cliff_t)),
		"wind_strength": 0.48,
		"sun_offset": Vector2(15.0, -5.0),
		"sun_rot": -0.18,
		"sun_alpha": 0.14,
		"contact_alpha": 0.32,
	}


func _compute_tea_shadow_params(env: Dictionary) -> Dictionary:
	var s_off: Vector2 = env.get("sun_offset", Vector2(15.0, -5.0)) as Vector2
	var cast_v := Vector2(s_off.x * 4.4, clampf(s_off.y * 8.2, -62.0, -40.0))
	var mul_rgb := Color(0.54, 0.54, 0.60) if _scene_id == "tea.old_courtyard" else Color(0.50, 0.58, 0.70)
	return {
		"cast_vec": cast_v,
		"cast_op": 0.80,
		"cont_op": 0.80,
		"softness": 0.96,
		"mul_rgb": mul_rgb,
		"canopy_occ": clampf((1.0 - float(env.get("canopy_shade", 1.0))) * 3.0, 0.0, 0.60),
		"wind": float(env.get("wind_strength", 0.35)),
	}


func _sync_tea_silhouette(sh: Control, spr: TextureRect, env: Dictionary, foot_off_y: float, flip: bool, w_time: float) -> void:
	if not is_instance_valid(sh) or not is_instance_valid(spr) or not sh.has_method("sync_silhouette"):
		return
	var sp := _compute_tea_shadow_params(env)
	sh.call("sync_silhouette",
		spr.texture,
		spr.size,
		flip,
		foot_off_y,
		0.0,
		sp["cast_vec"] as Vector2,
		float(sp["cast_op"]),
		float(sp["cont_op"]),
		sp["mul_rgb"] as Color,
		float(sp["softness"]),
		float(sp["canopy_occ"]),
		w_time,
		float(sp["wind"])
	)


func _sync_jiang_motion_visual() -> void:
	if not is_instance_valid(_jiang_sprite) or _motion == null:
		return
	var fr: Dictionary = _motion.sample_frame(Callable(self, "_load_tex"))
	var p_tex := fr.get("tex", null) as Texture2D
	if p_tex != null:
		_jiang_sprite.texture = p_tex
	_jiang_visual_size = fr.get("size", Vector2(84.0, 172.0)) as Vector2
	_jiang_foot_offset_y = float(fr.get("foot_offset_y", 0.0))
	_jiang_natural_facing = float(fr.get("natural_facing", 1.0))
	var r_uv: Vector4 = fr.get("region_uv", Vector4(0.0, 0.0, 1.0, 1.0)) as Vector4
	var j_mat := _jiang_sprite.material as ShaderMaterial
	if j_mat != null:
		j_mat.set_shader_parameter("region_uv", r_uv)
		var raw_path := str(fr.get("tex_path", ""))
		var norm_path := str(JIANG_NORMAL_MAP_PATHS.get(raw_path, ""))
		var norm_tex := _load_tex(norm_path) if not norm_path.is_empty() else null
		j_mat.set_shader_parameter("has_normal_map", norm_tex != null)
		if norm_tex != null:
			j_mat.set_shader_parameter("normal_tex", norm_tex)
	if is_instance_valid(_jiang_reflection):
		_jiang_reflection.texture = _jiang_sprite.texture
		if _jiang_refl_mat != null:
			_jiang_refl_mat.set_shader_parameter("region_uv", r_uv)


func _update_tea_volumetric_cd(delta: float) -> void:
	if not is_instance_valid(_jiang_sprite):
		return
	var env := _compute_tea_environment_lighting(_actor_pos)
	var vp := get_viewport_rect().size
	var view_w := vp.x / maxf(0.1, _scale_factor) if _scale_factor > 0.0 else 1440.0
	var cam_center := _cam_x / maxf(0.1, _scale_factor) + view_w * 0.5
	var cam_offset := clampf((_actor_pos.x - cam_center) / maxf(240.0, view_w * 0.45), -0.85, 0.85)
	var vel_x := (_actor_pos.x - _last_actor_x) / maxf(0.008, delta) if delta > 0.001 else 0.0
	_last_actor_x = _actor_pos.x
	var target_para := clampf(cam_offset * 0.55 + clampf(vel_x / 360.0, -0.75, 0.75) * 0.45, -1.0, 1.0)
	_parallax_shift_cur = target_para if delta <= 0.001 else lerpf(_parallax_shift_cur, target_para, clampf(delta * 9.0, 0.05, 1.0))

	var cur_dorsal := bool(_motion.dorsal_mode) if _motion != null else false
	var cur_state := str(_motion.state) if _motion != null else "idle"
	if (not is_equal_approx(_facing_x, _prev_facing_x)) or (cur_dorsal != _prev_dorsal):
		_hair_inertia_vel = clampf(_hair_inertia_vel - _facing_x * 6.8, -14.0, 14.0)
	if _prev_motion_state == "run" and cur_state != "run":
		_hair_inertia_vel = clampf(_hair_inertia_vel + _facing_x * 4.5, -14.0, 14.0)
	_prev_facing_x = _facing_x
	_prev_dorsal = cur_dorsal
	_prev_motion_state = cur_state
	if delta > 0.0:
		var dt_s := minf(delta, 0.05)
		_hair_inertia_vel += (-38.0 * _hair_inertia_pos - 8.5 * _hair_inertia_vel) * dt_s
		_hair_inertia_pos = clampf(_hair_inertia_pos + _hair_inertia_vel * dt_s, -1.35, 1.35)

	var j_mat := _jiang_sprite.material as ShaderMaterial
	if j_mat != null:
		j_mat.set_shader_parameter("env_tint", env["env_tint"])
		j_mat.set_shader_parameter("key_dir", env["key_dir"])
		j_mat.set_shader_parameter("rim_color", env["rim_color"])
		j_mat.set_shader_parameter("canopy_shade", env["canopy_shade"])
		j_mat.set_shader_parameter("bounce_color", env["bounce_color"])
		j_mat.set_shader_parameter("breath_time", _ambient_time)
		j_mat.set_shader_parameter("idle_weight", 1.0 if cur_state == "idle" else 0.18)
		j_mat.set_shader_parameter("wind_strength", env["wind_strength"])
		j_mat.set_shader_parameter("parallax_shift", _parallax_shift_cur)
		j_mat.set_shader_parameter("hair_inertia", _hair_inertia_pos)
	if is_instance_valid(_jiang_shadow):
		_jiang_shadow.set_sun_cast(env["sun_offset"] as Vector2, float(env["sun_rot"]), float(env["sun_alpha"]), float(env["contact_alpha"]))
	if is_instance_valid(_jiang_refl_mat):
		_jiang_refl_mat.set_shader_parameter("ripple_time", _ambient_time)
		_jiang_refl_mat.set_shader_parameter("refl_alpha", 0.14 if _scene_id == "tea.sword_terrace" else 0.0)

	if is_instance_valid(_ye_sprite) and _ye_sprite.visible:
		var y_env := _compute_tea_environment_lighting((SCENE_CONFIGS[_scene_id] as Dictionary).get("ye_pos", Vector2(1778.0, 588.0)) as Vector2)
		var y_mat := _ye_sprite.material as ShaderMaterial
		if y_mat != null:
			y_mat.set_shader_parameter("env_tint", y_env["env_tint"])
			y_mat.set_shader_parameter("key_dir", y_env["key_dir"])
			y_mat.set_shader_parameter("rim_color", y_env["rim_color"])
			y_mat.set_shader_parameter("canopy_shade", y_env["canopy_shade"])
			y_mat.set_shader_parameter("bounce_color", y_env["bounce_color"])
			y_mat.set_shader_parameter("breath_time", _ambient_time + 1.1)
			y_mat.set_shader_parameter("idle_weight", 0.95)
			y_mat.set_shader_parameter("wind_strength", y_env["wind_strength"])
			y_mat.set_shader_parameter("parallax_shift", -_parallax_shift_cur * 0.45)
			y_mat.set_shader_parameter("flip_h", true)
		if is_instance_valid(_ye_shadow):
			_ye_shadow.set_sun_cast(y_env["sun_offset"] as Vector2, float(y_env["sun_rot"]), float(y_env["sun_alpha"]), float(y_env["contact_alpha"]))


func _sync_actor_transforms() -> void:
	var cfg: Dictionary = SCENE_CONFIGS[_scene_id]
	var walk_rect: Rect2 = cfg["walk_rect"] as Rect2
	var depth_t := clampf((_actor_pos.y - walk_rect.position.y) / maxf(walk_rect.size.y, 1.0), 0.0, 1.0)
	var depth_scale := lerpf(0.93, 1.04, depth_t)
	var j_w := _jiang_visual_size.x * depth_scale
	var j_h := _jiang_visual_size.y * depth_scale
	var foot_off := _jiang_foot_offset_y * depth_scale

	_jiang_node.position = _actor_pos
	_jiang_node.z_index = int(round(_actor_pos.y))
	_jiang_sprite.size = Vector2(j_w, j_h)
	_jiang_sprite.position = Vector2(-j_w * 0.5, -j_h + foot_off)
	_jiang_sprite.pivot_offset = Vector2(j_w * 0.5, j_h)
	_jiang_sprite.rotation = 0.0
	var flip_it := (_facing_x * _jiang_natural_facing) < 0.0
	_jiang_sprite.flip_h = flip_it
	if _jiang_sprite.material is ShaderMaterial:
		(_jiang_sprite.material as ShaderMaterial).set_shader_parameter("flip_h", flip_it)
	if is_instance_valid(_jiang_reflection):
		_jiang_reflection.size = Vector2(j_w, j_h * 0.56)
		_jiang_reflection.position = Vector2(-j_w * 0.5, -4.0)
		_jiang_reflection.pivot_offset = Vector2(j_w * 0.5, 0.0)
		_jiang_reflection.flip_h = flip_it
	_sync_tea_silhouette(_jiang_shadow, _jiang_sprite, _compute_tea_environment_lighting(_actor_pos), foot_off - 4.0, flip_it, _ambient_time)

	if _scene_id == "tea.sword_terrace":
		var ye_pos: Vector2 = cfg["ye_pos"] as Vector2
		var ye_h := 174.0
		var ye_w := ye_h * (YE_UNIFIED_RECT.size.x / maxf(1.0, YE_UNIFIED_RECT.size.y))
		_ye_sprite.size = Vector2(ye_w, ye_h)
		_ye_sprite.position = ye_pos + Vector2(-ye_w * 0.5, -ye_h + 2.0)
		_ye_sprite.flip_h = true
		_ye_sprite.z_index = int(round(ye_pos.y))
		_ye_shadow.position = ye_pos + Vector2(-38.0, -11.0)
		_ye_shadow.z_index = int(round(ye_pos.y)) - 1
		if _ye_sprite.visible:
			_sync_tea_silhouette(_ye_shadow, _ye_sprite, _compute_tea_environment_lighting(ye_pos), -2.0, true, _ambient_time + 1.1)

		var c1_map: Dictionary = OBJECT_WORLD_MAP["tea.cup_first"]
		var c2_map: Dictionary = OBJECT_WORLD_MAP["tea.cup_second"]
		_cup_first_view.position = (c1_map["pos"] as Vector2) - _cup_first_view.size * 0.5
		_cup_second_view.position = (c2_map["pos"] as Vector2) - _cup_second_view.size * 0.5
		_cup_first_view.z_index = 709
		_cup_second_view.z_index = 709

	if is_instance_valid(_bg_rect) and _bg_rect.texture != null and not _fg_occluder_bands.is_empty():
		var world_sz: Vector2 = cfg.get("world_size", Vector2(2048.0, 768.0)) as Vector2
		ForegroundOcc.update_ysort_bands_state(
			_fg_occluder_bands,
			_actor_pos,
			Vector2(j_w, j_h),
			world_sz,
			_bg_rect.texture.get_size(),
			_bg_rect.stretch_mode,
			Color(1.0, 1.0, 1.0, 1.0)
		)


func _layout_pills() -> void:
	var vp := size
	for key: String in _pill_buttons.keys():
		var entry: Dictionary = _pill_buttons[key] as Dictionary
		var btn: Button = entry["btn"] as Button
		if not is_instance_valid(btn):
			continue
		var world_pt: Vector2 = entry["world"] as Vector2
		var eff_scale := _scale_factor * _ending_zoom
		var screen_pt := world_pt * eff_scale - Vector2(_cam_x, _cam_y)
		if screen_pt.x < -60.0 or screen_pt.x > vp.x + 60.0:
			btn.visible = false
			continue
		btn.visible = true
		var b_size := btn.get_combined_minimum_size()
		btn.size = b_size
		btn.position = Vector2(
			clampf(screen_pt.x - b_size.x * 0.5, 14.0, maxf(14.0, vp.x - b_size.x - 14.0)),
			clampf(screen_pt.y - b_size.y * 0.5, 12.0, maxf(12.0, vp.y - b_size.y - 12.0))
		)
		var is_near := (key == _nearest_hotspot_id)
		var muted := bool(btn.get_meta("pill_muted", false))
		if is_near:
			btn.add_theme_stylebox_override("normal", _song_style(PAPER_PILL_ACTIVE, ACCENT_CRIMSON, 12, 2, 10, 4))
		else:
			btn.add_theme_stylebox_override("normal", _song_style(PAPER_PILL if muted else PAPER_PILL_ACTIVE, BORDER_BRONZE if muted else BORDER_GOLD, 12, 1, 10, 4))


func _process(delta: float) -> void:
	_ambient_time += delta
	_atmosphere_overlay.tick(delta)

	var wasd := Vector2.ZERO
	var shift_sprint := false
	if not _input_locked and visible:
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			wasd.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			wasd.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			wasd.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			wasd.y += 1.0
		shift_sprint = Input.is_key_pressed(KEY_SHIFT)

	var currently_moving := false
	var want_run := _run_mode or shift_sprint
	if wasd.length_squared() > 0.0:
		_waypoints.clear()
		_pending_trigger_kind = ""
		_pending_trigger_id = ""
		_auto_run_target = false
		var w_dir := wasd.normalized()
		var spd := RUN_SPEED if want_run else WALK_SPEED
		var next := _move_with_collision(_actor_pos, _actor_pos + w_dir * spd * delta)
		if absf(w_dir.x) > 0.05:
			_facing_x = signf(w_dir.x)
		if _motion != null:
			_motion.update_dorsal_from_dir(w_dir)
		currently_moving = next.distance_to(_actor_pos) > 0.25
		_moving = currently_moving
		_actor_pos = next
		_walk_phase += delta * (14.5 if want_run else 10.5)
		_emit_actor_state()
	elif _moving:
		want_run = want_run or _auto_run_target
		var delta_vec := _target_pos - _actor_pos
		var dist := delta_vec.length()
		if dist <= 8.0:
			_actor_pos = _target_pos
			if not _waypoints.is_empty():
				_target_pos = _waypoints.pop_front()
				if absf(_target_pos.x - _actor_pos.x) > 2.0:
					_facing_x = signf(_target_pos.x - _actor_pos.x)
				currently_moving = true
			else:
				_moving = false
				_auto_run_target = false
				_emit_actor_state()
				_complete_pending_trigger()
		else:
			var spd2 := RUN_SPEED if want_run else WALK_SPEED
			var step := minf(dist, spd2 * delta)
			var t_dir := delta_vec / dist
			var next := _move_with_collision(_actor_pos, _actor_pos + t_dir * step)
			if absf(t_dir.x) > 0.05:
				_facing_x = signf(t_dir.x)
			if _motion != null:
				_motion.update_dorsal_from_dir(t_dir)
			if next.distance_to(_actor_pos) < 0.15 and dist > 8.0:
				if not _waypoints.is_empty():
					_target_pos = _waypoints.pop_front()
					currently_moving = true
				else:
					_moving = false
					_auto_run_target = false
					_complete_pending_trigger()
			else:
				_actor_pos = next
				currently_moving = true
				_walk_phase += delta * (14.5 if want_run else 10.5)
	else:
		_auto_run_target = false
		_walk_phase = lerpf(_walk_phase, 0.0, minf(1.0, delta * 8.0))

	if _motion != null:
		var m_ev: Dictionary = _motion.step(delta, currently_moving, want_run)
		if bool(m_ev.get("footstep", false)):
			var is_run_step := bool(m_ev.get("step_running", false))
			WuxiaUiSfx.play(self, "stone_step", -11.5 if is_run_step else -15.5, 0.14)
	elif currently_moving:
		var half_step := int(floor(_walk_phase / PI))
		if half_step != _last_step_half:
			_last_step_half = half_step
			WuxiaUiSfx.play(self, "stone_step", -14.0, 0.14)

	# Camera follow / Stage I silent ending gentle zoom + nearest hotspot check
	var vp := size
	var world_size: Vector2 = SCENE_CONFIGS[_scene_id]["world_size"] as Vector2
	var both_filled := _scene_id == "tea.sword_terrace" and bool(_flags.get("tea_cup_first_filled", false)) and bool(_flags.get("tea_cup_second_filled", false))
	_ending_zoom = lerpf(_ending_zoom, 1.07 if both_filled else 1.0, minf(1.0, delta * 0.45 if both_filled else delta * 4.0))
	var eff_scale := _scale_factor * _ending_zoom
	_world_root.scale = Vector2.ONE * eff_scale
	var scaled_w := world_size.x * eff_scale
	var scaled_h := world_size.y * eff_scale
	var focus_pt := Vector2(1373.0, 490.0) if both_filled else _actor_pos
	if scaled_w > vp.x and vp.x > 1.0:
		var target_cam := clampf(focus_pt.x * eff_scale - vp.x * 0.5, 0.0, scaled_w - vp.x)
		_cam_x = lerpf(_cam_x, target_cam, minf(1.0, delta * (1.2 if both_filled else 6.5)))
	_cam_y = lerpf(_cam_y, clampf(focus_pt.y * eff_scale - vp.y * 0.5, 0.0, maxf(0.0, scaled_h - vp.y)) if both_filled else 0.0, minf(1.0, delta * 1.6))
	_world_root.position = Vector2(-_cam_x, -_cam_y)

	_update_nearest_hotspot()
	_sync_jiang_motion_visual()
	_sync_actor_transforms()
	_update_tea_volumetric_cd(delta)
	_layout_pills()


func _gui_input(event: InputEvent) -> void:
	if not visible or _input_locked:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var eff_scale := maxf(_scale_factor * _ending_zoom, 0.01)
			var local_pt := (mb.position + Vector2(_cam_x, _cam_y)) / eff_scale
			if _try_click_world_target(local_pt):
				accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or _input_locked:
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE:
				if _journal_open:
					_on_toggle_journal()
					get_viewport().set_input_as_handled()
				elif _inspect_scroll.visible:
					_close_inspect_panel()
					get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_R:
				_run_mode = not _run_mode
				if _motion != null:
					_motion.run_mode = _run_mode
				get_viewport().set_input_as_handled()
			elif ke.keycode in [KEY_E, KEY_ENTER, KEY_SPACE]:
				if not _nearest_hotspot_id.is_empty():
					_activate_hotspot(_nearest_hotspot_kind, _nearest_hotspot_id)
					get_viewport().set_input_as_handled()


func _try_click_world_target(world_pt: Vector2) -> bool:
	var cfg: Dictionary = SCENE_CONFIGS[_scene_id]
	var world_size: Vector2 = cfg["world_size"] as Vector2
	if world_pt.x < 0.0 or world_pt.x > world_size.x or world_pt.y < 0.0 or world_pt.y > world_size.y:
		return false
	# Check nearby object sprites directly on painting
	for obj: Dictionary in _objects:
		var oid := str(obj.get("id", ""))
		var entry: Dictionary = OBJECT_WORLD_MAP.get(oid, {})
		if entry.is_empty():
			continue
		var opos: Vector2 = entry["pos"] as Vector2
		if world_pt.distance_to(opos) <= 82.0:
			_walk_to_and_trigger(entry.get("approach", opos) as Vector2, "object", oid)
			return true
	if _ye_sprite.visible:
		var ye_pos: Vector2 = cfg["ye_pos"] as Vector2
		if absf(world_pt.x - ye_pos.x) <= 52.0 and world_pt.y >= ye_pos.y - 190.0 and world_pt.y <= ye_pos.y + 20.0:
			_walk_to_and_trigger(ye_pos + Vector2(-95.0, 26.0), "npc", "ye_zhixian")
			return true
	_walk_to_and_trigger(world_pt, "", "")
	return true


func _walk_to_and_trigger(dest: Vector2, kind: String, target_id: String) -> void:
	_pending_trigger_kind = kind
	_pending_trigger_id = target_id
	var final_dest := _clamp_walkable(dest)
	_auto_run_target = _actor_pos.distance_to(final_dest) >= AUTO_RUN_CLICK_DIST
	_waypoints.clear()
	var cfg: Dictionary = SCENE_CONFIGS[_scene_id]
	for obs_raw: Variant in cfg.get("obstacles", []):
		var obs: Rect2 = obs_raw as Rect2
		var hits := false
		for si: int in range(1, 10):
			if obs.grow(3.0).has_point(_actor_pos.lerp(final_dest, float(si) / 10.0)):
				hits = true
				break
		if hits:
			if _scene_id == "tea.sword_terrace":
				var side_x := obs.position.x - 16.0 if _actor_pos.x <= obs.position.x else obs.end.x + 16.0
				_waypoints.append(_clamp_walkable(Vector2(side_x, obs.end.y + 14.0)))
			else:
				_waypoints.append(_clamp_walkable(Vector2(obs.position.x - 16.0, obs.position.y - 18.0)))
	_waypoints.append(final_dest)
	_target_pos = _waypoints.pop_front()
	if _waypoints.is_empty() and _actor_pos.distance_to(_target_pos) <= 12.0:
		_actor_pos = _target_pos
		_moving = false
		_complete_pending_trigger()
	else:
		_moving = true
		if absf(_target_pos.x - _actor_pos.x) > 2.0:
			_facing_x = signf(_target_pos.x - _actor_pos.x)


func _complete_pending_trigger() -> void:
	var k := _pending_trigger_kind
	var tid := _pending_trigger_id
	_pending_trigger_kind = ""
	_pending_trigger_id = ""
	if not tid.is_empty():
		_activate_hotspot(k, tid)


func _activate_hotspot(kind: String, target_id: String) -> void:
	if kind == "object":
		_npc_speech = {}
		WuxiaUiSfx.play(self, "page_turn", -8.0)
		object_interacted.emit(target_id)
	elif kind == "portal":
		WuxiaUiSfx.play(self, "page_turn", -8.0)
		scene_action_requested.emit(target_id)
	elif kind == "npc" and target_id == "ye_zhixian":
		_facing_x = 1.0 if (SCENE_CONFIGS[_scene_id]["ye_pos"] as Vector2).x > _actor_pos.x else -1.0
		var stage_id := str(_quest.get("stage", ""))
		var speech := "两只旧杯都在木案上。你可以先修细裂，再问清它们从何而来。"
		if stage_id == "cups_return":
			speech = "旧院里能查的都查过了。两盏茶，各自倒满吧。"
		_npc_speech = {"speaker": "叶师叔 · 叶之闲", "text": speech}
		WuxiaUiSfx.play(self, "page_turn", -8.0)
		if not _selected_object.is_empty():
			_selected_object = {}
			inspect_panel_closed.emit()
		_refresh_hud()


func _update_nearest_hotspot() -> void:
	var best_id := ""
	var best_kind := ""
	var best_dist := 148.0
	for key: String in _pill_buttons.keys():
		var entry: Dictionary = _pill_buttons[key] as Dictionary
		var anchor: Vector2 = entry["anchor"] as Vector2
		var d := _actor_pos.distance_to(anchor)
		if d < best_dist:
			best_dist = d
			if key.begins_with("npc:"):
				best_kind = "npc"
				best_id = key.trim_prefix("npc:")
			elif key.begins_with("portal:"):
				best_kind = "portal"
				best_id = key.trim_prefix("portal:")
			else:
				best_kind = "object"
				best_id = key
	if best_kind == "npc":
		_nearest_hotspot_id = "npc:" + best_id
	elif best_kind == "portal":
		_nearest_hotspot_id = "portal:" + best_id
	else:
		_nearest_hotspot_id = best_id
	_nearest_hotspot_kind = best_kind


func _clamp_walkable(pt: Vector2) -> Vector2:
	var cfg: Dictionary = SCENE_CONFIGS[_scene_id]
	var outer: Variant = cfg.get("walk_poly", [])
	var holes: Array = cfg.get("hole_polys", []) as Array
	var foot_r: float = float(cfg.get("foot_radius", 8.0))
	if outer is Array and not (outer as Array).is_empty():
		return NavPoly.clamp_walkable_poly(pt, outer, holes, foot_r)
	var r: Rect2 = cfg["walk_rect"] as Rect2
	return Vector2(clampf(pt.x, r.position.x, r.end.x), clampf(pt.y, r.position.y, r.end.y))


func _move_with_collision(from_pt: Vector2, to_pt: Vector2) -> Vector2:
	var cfg: Dictionary = SCENE_CONFIGS[_scene_id]
	var outer: Variant = cfg.get("walk_poly", [])
	var holes: Array = cfg.get("hole_polys", []) as Array
	var foot_r: float = float(cfg.get("foot_radius", 8.0))
	if outer is Array and not (outer as Array).is_empty():
		return NavPoly.slide_move_poly(from_pt, to_pt, outer, holes, foot_r)
	var direct := _clamp_walkable(to_pt)
	if direct.distance_to(from_pt) > 0.25:
		return direct
	var slide_x := _clamp_walkable(Vector2(to_pt.x, from_pt.y))
	if slide_x.distance_to(from_pt) > 0.25:
		return slide_x
	return _clamp_walkable(Vector2(from_pt.x, to_pt.y))


func _emit_actor_state() -> void:
	actor_moved.emit(_scene_id, _actor_pos, _cam_x)


func _on_toggle_journal() -> void:
	_journal_open = not _journal_open
	_refresh_hud()


func _close_inspect_panel() -> void:
	WuxiaUiSfx.play(self, "page_turn", -9.0)
	_selected_object = {}
	_npc_speech = {}
	inspect_panel_closed.emit()
	_refresh_hud()


func _song_style(bg: Color, border: Color, radius: int, border_w: int, pad_x: int, pad_y: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = float(pad_x)
	sb.content_margin_right = float(pad_x)
	sb.content_margin_top = float(pad_y)
	sb.content_margin_bottom = float(pad_y)
	return sb


func _make_label(text_val: String, font_sz: int, col: Color, wrap: bool, ctrl_name: String = "") -> Label:
	var lbl := Label.new()
	if not ctrl_name.is_empty():
		lbl.name = ctrl_name
	lbl.text = text_val
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", col)
	if wrap:
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return lbl


func _make_pill_button(text_val: String, ctrl_name: String, cb: Callable) -> Button:
	var btn := Button.new()
	btn.name = ctrl_name
	btn.text = text_val
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_ALL
	btn.add_theme_font_size_override("font_size", 15)
	btn.add_theme_color_override("font_color", INK_DARK)
	btn.add_theme_color_override("font_hover_color", ACCENT_CRIMSON)
	btn.add_theme_color_override("font_pressed_color", INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.50, 0.44, 0.72))
	btn.add_theme_stylebox_override("normal", _song_style(PAPER_PILL, BORDER_BRONZE, 6, 1, 10, 5))
	btn.add_theme_stylebox_override("hover", _song_style(PAPER_PILL_ACTIVE, ACCENT_CRIMSON, 6, 1, 10, 5))
	btn.add_theme_stylebox_override("pressed", _song_style(PAPER_PILL_ACTIVE, INK_DARK, 6, 1, 10, 5))
	btn.add_theme_stylebox_override("disabled", _song_style(Color(0.88, 0.85, 0.79, 0.65), Color(0.72, 0.67, 0.58, 0.55), 6, 1, 10, 5))
	btn.pressed.connect(cb)
	return btn


class _EllipseShadow extends "res://scripts/chapter1/roam_silhouette_shadow.gd":
	pass


class _TeaCupFillDraw extends Control:
	var _filled: bool = false
	var _phase: float = 0.0

	func set_filled(val: bool) -> void:
		_filled = val
		visible = val
		queue_redraw()

	func _process(delta: float) -> void:
		if _filled:
			_phase += delta
			queue_redraw()

	func _draw() -> void:
		if not _filled:
			return
		var center := Vector2(size.x * 0.5, size.y * 0.36)
		draw_set_transform(center, 0.0, Vector2(1.0, 0.42))
		draw_circle(Vector2.ZERO, 15.5, Color(0.68, 0.43, 0.14, 0.88))
		draw_circle(Vector2(-2.5, -2.5), 9.0, Color(0.84, 0.59, 0.23, 0.45))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for i: int in range(3):
			var t := fmod(_phase * 0.55 + float(i) * 0.33, 1.0)
			var sy := center.y - 6.0 - t * 32.0
			var sx := center.x + sin(_phase * 2.2 + float(i) * 2.1) * (4.0 + t * 5.0)
			var alpha := (1.0 - t) * 0.38
			draw_circle(Vector2(sx, sy), 3.0 + t * 4.5, Color(0.96, 0.94, 0.88, alpha))


class _TeaAtmosphereDraw extends Control:
	var _scene_id: String = "tea.sword_terrace"
	var _t: float = 0.0
	var _c1: bool = false
	var _c2: bool = false

	func set_scene(sid: String, c1: bool, c2: bool) -> void:
		_scene_id = sid
		_c1 = c1
		_c2 = c2
		queue_redraw()

	func tick(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if _scene_id == "tea.sword_terrace":
			for i: int in range(4):
				var drift := fmod(_t * (14.0 + float(i) * 4.0) + float(i) * 480.0, w + 520.0) - 260.0
				var my := 130.0 + float(i) * 76.0
				draw_set_transform(Vector2(drift, my), 0.0, Vector2(2.6, 0.36))
				draw_circle(Vector2.ZERO, 120.0, Color(0.95, 0.97, 0.99, 0.09 if i % 2 == 0 else 0.06))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			for i: int in range(10):
				var px := fmod(float(i) * 193.0 + _t * 9.0, w)
				var py := fmod(float(i) * 97.0 - _t * 6.0 + h, h)
				draw_circle(Vector2(px, py), 2.2, Color(0.96, 0.89, 0.72, 0.20 + 0.10 * sin(_t * 1.5 + float(i))))
