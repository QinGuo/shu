extends RefCounted
class_name WuxiaForegroundOccluder

## Shared foreground depth-occlusion helper for 2.5D real-proportion roaming
## (TeaWalkStage, CenturyParkStage) and all 12 painted 3D scenic battlefields.

const SHADER_OCCLUDER: Shader = preload("res://scripts/chapter1/foreground_depth_occluder.gdshader")

const ROAM_SCENE_SPECS := {
	"tea.sword_terrace": {
		"mask": "res://assets/art/occluder_masks/tea_sword_terrace_occ.webp",
		"bands": [
			{"range": Vector2(0.0, 0.77), "z": 562},
			{"range": Vector2(0.77, 0.86), "z": 626},
			{"range": Vector2(0.86, 0.96), "z": 708},
			{"range": Vector2(0.96, 1.01), "z": 900},
		],
	},
	"tea.old_courtyard": {
		"mask": "res://assets/art/occluder_masks/tea_old_courtyard_occ.webp",
		"bands": [
			{"range": Vector2(0.0, 0.975), "z": 808},
			{"range": Vector2(0.975, 1.01), "z": 840},
		],
	},
	"century_park": {
		"mask": "res://assets/art/occluder_masks/century_park_bg_occ.webp",
		"bands": [
			{"range": Vector2(0.0, 0.84), "z": 742},
			{"range": Vector2(0.84, 0.87), "z": 770},
			{"range": Vector2(0.87, 0.90), "z": 800},
			{"range": Vector2(0.90, 0.925), "z": 821},
			{"range": Vector2(0.925, 0.955), "z": 844},
			{"range": Vector2(0.955, 1.01), "z": 885},
		],
	},
}

const PLATE_MASK_PATHS := {
	"res://assets/art/battle_plates/plate_shushan_courtyard.webp": "res://assets/art/occluder_masks/plate_shushan_courtyard_occ.webp",
	"res://assets/art/battle_plates/plate_tingyu_rain.webp": "res://assets/art/occluder_masks/plate_tingyu_rain_occ.webp",
	"res://assets/art/battle_plates/plate_bamboo_pavilion.webp": "res://assets/art/occluder_masks/plate_bamboo_pavilion_occ.webp",
	"res://assets/art/battle_plates/plate_herb_valley.webp": "res://assets/art/occluder_masks/plate_herb_valley_occ.webp",
	"res://assets/art/battle_plates/plate_market_street.webp": "res://assets/art/occluder_masks/plate_market_street_occ.webp",
	"res://assets/art/battle_plates/plate_wentian_terrace.webp": "res://assets/art/occluder_masks/plate_wentian_terrace_occ.webp",
	"res://assets/art/battle_plates/plate_chengdu_wanli.webp": "res://assets/art/occluder_masks/plate_chengdu_wanli_occ.webp",
	"res://assets/art/battle_plates/plate_hangzhou_westlake.webp": "res://assets/art/occluder_masks/plate_hangzhou_westlake_occ.webp",
	"res://assets/art/battle_plates/plate_cangxuan_ruins.webp": "res://assets/art/occluder_masks/plate_cangxuan_ruins_occ.webp",
	"res://assets/art/battle_plates/plate_qingcheng_gate.webp": "res://assets/art/occluder_masks/plate_qingcheng_gate_occ.webp",
	"res://assets/art/battle_plates/plate_autumn_arena.webp": "res://assets/art/occluder_masks/plate_autumn_arena_occ.webp",
	"res://assets/art/battle_plates/plate_century_music_square.webp": "res://assets/art/occluder_masks/plate_century_music_square_occ.webp",
	"res://assets/art/battle_plates/plate_tianheng_summit.webp": "res://assets/art/occluder_masks/plate_tianheng_summit_occ.webp",
	"res://assets/art/battle_plates/plate_north_pass_snow.webp": "res://assets/art/occluder_masks/plate_north_pass_snow_occ.webp",
	"res://assets/art/battle_plates/plate_shushan_cangjing.webp": "res://assets/art/occluder_masks/plate_shushan_cangjing_occ.webp",
	"res://assets/art/battle_plates/plate_shushan_jianzhong.webp": "res://assets/art/occluder_masks/plate_shushan_jianzhong_occ.webp",
	"res://assets/art/battle_plates/plate_shushan_waterfall.webp": "res://assets/art/occluder_masks/plate_shushan_waterfall_occ.webp",
	"res://assets/art/battle_plates/plate_shushan_snow_peak.webp": "res://assets/art/occluder_masks/plate_shushan_snow_peak_occ.webp",
	"res://assets/art/battle_plates/plate_shushan_alchemy.webp": "res://assets/art/occluder_masks/plate_shushan_alchemy_occ.webp",
	"res://assets/art/battle_plates/plate_chengdu_brocade.webp": "res://assets/art/occluder_masks/plate_chengdu_brocade_occ.webp",
	"res://assets/art/battle_plates/plate_chengdu_wuhou.webp": "res://assets/art/occluder_masks/plate_chengdu_wuhou_occ.webp",
	"res://assets/art/battle_plates/plate_chengdu_caotang.webp": "res://assets/art/occluder_masks/plate_chengdu_caotang_occ.webp",
	"res://assets/art/battle_plates/plate_chengdu_qingyang.webp": "res://assets/art/occluder_masks/plate_chengdu_qingyang_occ.webp",
	"res://assets/art/battle_plates/plate_chengdu_xuetao.webp": "res://assets/art/occluder_masks/plate_chengdu_xuetao_occ.webp",
	"res://assets/art/battle_plates/plate_hangzhou_lotus_yard.webp": "res://assets/art/occluder_masks/plate_hangzhou_lotus_yard_occ.webp",
	"res://assets/art/battle_plates/plate_hangzhou_autumn_moon.webp": "res://assets/art/occluder_masks/plate_hangzhou_autumn_moon_occ.webp",
	"res://assets/art/battle_plates/plate_hangzhou_huagang.webp": "res://assets/art/occluder_masks/plate_hangzhou_huagang_occ.webp",
	"res://assets/art/battle_plates/plate_hangzhou_leifeng.webp": "res://assets/art/occluder_masks/plate_hangzhou_leifeng_occ.webp",
	"res://assets/art/battle_plates/plate_hangzhou_three_pools.webp": "res://assets/art/occluder_masks/plate_hangzhou_three_pools_occ.webp",
}


static func mask_path_for_plate(plate_path: String) -> String:
	return str(PLATE_MASK_PATHS.get(plate_path, ""))


static func mask_path_for_roam(scene_key: String) -> String:
	var spec: Dictionary = ROAM_SCENE_SPECS.get(scene_key, {}) as Dictionary
	return str(spec.get("mask", ""))


static func control_pt_to_covered_uv(
	ctrl_pt: Vector2,
	rect_pos: Vector2,
	rect_sz: Vector2,
	rect_pivot: Vector2,
	rect_scale: Vector2,
	tex_sz: Vector2,
	stretch_mode: int
) -> Vector2:
	if rect_sz.x <= 1.0 or rect_sz.y <= 1.0 or tex_sz.x <= 1.0 or tex_sz.y <= 1.0:
		return Vector2(0.5, 0.5)
	var sx := maxf(0.001, rect_scale.x)
	var sy := maxf(0.001, rect_scale.y)
	var p_local := Vector2(
		(ctrl_pt.x - rect_pos.x - rect_pivot.x) / sx + rect_pivot.x,
		(ctrl_pt.y - rect_pos.y - rect_pivot.y) / sy + rect_pivot.y
	)
	if stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_COVERED:
		var rect_aspect := rect_sz.x / rect_sz.y
		var tex_aspect := tex_sz.x / tex_sz.y
		if tex_aspect > rect_aspect:
			var disp_h := rect_sz.y
			var disp_w := disp_h * tex_aspect
			var off_x := (rect_sz.x - disp_w) * 0.5
			return Vector2((p_local.x - off_x) / maxf(1.0, disp_w), p_local.y / maxf(1.0, disp_h))
		else:
			var disp_w := rect_sz.x
			var disp_h := disp_w / maxf(0.001, tex_aspect)
			var off_y := (rect_sz.y - disp_h) * 0.5
			return Vector2(p_local.x / maxf(1.0, disp_w), (p_local.y - off_y) / maxf(1.0, disp_h))
	return Vector2(p_local.x / rect_sz.x, p_local.y / rect_sz.y)


static func build_ysort_occluder_bands(
	parent_layer: Control,
	scene_key: String,
	bg_tex: Texture2D,
	world_size: Vector2,
	stretch_mode: int,
	name_prefix: String,
	tex_loader: Callable
) -> Array[TextureRect]:
	var out: Array[TextureRect] = []
	if parent_layer == null or bg_tex == null:
		return out
	var spec: Dictionary = ROAM_SCENE_SPECS.get(scene_key, {}) as Dictionary
	var mask_path := str(spec.get("mask", ""))
	if mask_path.is_empty():
		return out
	var mask_tex: Texture2D = null
	if tex_loader.is_valid():
		mask_tex = tex_loader.call(mask_path) as Texture2D
	elif ResourceLoader.exists(mask_path):
		mask_tex = ResourceLoader.load(mask_path) as Texture2D
	if mask_tex == null:
		return out

	var bands: Array = spec.get("bands", []) as Array
	for i in bands.size():
		var bspec := bands[i] as Dictionary
		var rng: Vector2 = bspec.get("range", Vector2(0.0, 1.01)) as Vector2
		var z_val := int(bspec.get("z", 900))
		var tr := TextureRect.new()
		tr.name = "%s_%d" % [name_prefix, i]
		tr.anchor_left = 0.0
		tr.anchor_top = 0.0
		tr.anchor_right = 0.0
		tr.anchor_bottom = 0.0
		tr.offset_left = 0.0
		tr.offset_top = 0.0
		tr.position = Vector2.ZERO
		tr.size = world_size
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = stretch_mode
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.texture = bg_tex
		tr.z_index = z_val

		var mat := ShaderMaterial.new()
		mat.shader = SHADER_OCCLUDER
		mat.set_shader_parameter("occ_mask", mask_tex)
		mat.set_shader_parameter("occ_mode", 0)
		mat.set_shader_parameter("band_uv_range", rng)
		mat.set_shader_parameter("player_uv_box", Vector4(0.0, 0.0, 0.0, 0.0))
		mat.set_shader_parameter("modulate_tint", Color(1.0, 1.0, 1.0, 1.0))
		tr.material = mat
		parent_layer.add_child(tr)
		out.append(tr)
	return out


static func update_ysort_bands_state(
	bands: Array[TextureRect],
	player_foot_world: Vector2,
	player_size: Vector2,
	world_size: Vector2,
	tex_sz: Vector2,
	stretch_mode: int,
	tint: Color
) -> void:
	if bands.is_empty():
		return
	var foot_uv := control_pt_to_covered_uv(
		player_foot_world,
		Vector2.ZERO,
		world_size,
		Vector2.ZERO,
		Vector2.ONE,
		tex_sz,
		stretch_mode
	)
	var top_uv := control_pt_to_covered_uv(
		player_foot_world - Vector2(0.0, player_size.y),
		Vector2.ZERO,
		world_size,
		Vector2.ZERO,
		Vector2.ONE,
		tex_sz,
		stretch_mode
	)
	var hw_uv := maxf(0.008, (player_size.x * 0.34) / maxf(1.0, world_size.x))
	var h_uv := maxf(0.02, foot_uv.y - top_uv.y)
	var p_box := Vector4(foot_uv.x, foot_uv.y, hw_uv, h_uv)
	for tr: TextureRect in bands:
		if not is_instance_valid(tr):
			continue
		if tr.size != world_size:
			tr.size = world_size
		var mat := tr.material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("player_uv_box", p_box)
			mat.set_shader_parameter("modulate_tint", tint)
