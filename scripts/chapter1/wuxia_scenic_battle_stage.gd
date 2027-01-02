extends "res://scripts/chapter1/courtyard_human_stage.gd"
class_name WuxiaScenicBattleStage

## Unified 3D HD-2D Craft Engine for the 10 Bespoke Wuxia Battlegrounds:
## Loads each stage's headless Blender 5.3.0 multi-material .glb craft package,
## binds 512/1024px seamless PBR + normal-mapped GLSL surface shaders, adds
## benchmark botanicals, palace lanterns, flowing river/cloud-sea shaders,
## dynamic weather, and stage-specific atmospheric particles.

const TEX_BLUESTONE_A := preload("res://assets/art/courtyard_3d/bluestone_albedo.webp")
const TEX_BLUESTONE_N := preload("res://assets/art/courtyard_3d/bluestone_normal.png")
const TEX_CLOUD_A := preload("res://assets/art/courtyard_3d/cloud_relief_albedo.webp")
const TEX_CLOUD_N := preload("res://assets/art/courtyard_3d/cloud_relief_normal.png")
const TEX_CELADON_A := preload("res://assets/art/courtyard_3d/celadon_tile_albedo.webp")
const TEX_CELADON_N := preload("res://assets/art/courtyard_3d/celadon_tile_normal.png")

const TEX_WET_SLATE_A := preload("res://assets/art/battle_stages_3d/pbr_wet_slate_albedo.webp")
const TEX_WET_SLATE_N := preload("res://assets/art/battle_stages_3d/pbr_wet_slate_normal.png")
const TEX_MOSS_FLAG_A := preload("res://assets/art/battle_stages_3d/pbr_moss_flagstone_albedo.webp")
const TEX_MOSS_FLAG_N := preload("res://assets/art/battle_stages_3d/pbr_moss_flagstone_normal.png")
const TEX_MARKET_COBBLE_A := preload("res://assets/art/battle_stages_3d/pbr_market_cobble_albedo.webp")
const TEX_MARKET_COBBLE_N := preload("res://assets/art/battle_stages_3d/pbr_market_cobble_normal.png")
const TEX_WHITE_MARBLE_A := preload("res://assets/art/battle_stages_3d/pbr_white_marble_albedo.webp")
const TEX_WHITE_MARBLE_N := preload("res://assets/art/battle_stages_3d/pbr_white_marble_normal.png")
const TEX_ARENA_SAND_A := preload("res://assets/art/battle_stages_3d/pbr_arena_sand_albedo.webp")
const TEX_ARENA_SAND_N := preload("res://assets/art/battle_stages_3d/pbr_arena_sand_normal.png")
const TEX_ALTAR_STONE_A := preload("res://assets/art/battle_stages_3d/pbr_altar_stone_albedo.webp")
const TEX_ALTAR_STONE_N := preload("res://assets/art/battle_stages_3d/pbr_altar_stone_normal.png")
const TEX_SLATE_ROOF_A := preload("res://assets/art/battle_stages_3d/pbr_slate_roof_albedo.webp")
const TEX_SLATE_ROOF_N := preload("res://assets/art/battle_stages_3d/pbr_slate_roof_normal.png")
const TEX_AUTUMN_ATLAS := preload("res://assets/art/battle_stages_3d/atlas_autumn_canopy.webp")
const TEX_BANNERS_ATLAS := preload("res://assets/art/battle_stages_3d/atlas_banners.webp")

signal scenic_stage_changed(stage_id: String, meta: Dictionary)

const STAGE_TERRAIN_MECHANICS := {
	"stage_pine_cliff": {
		"id": "pine_stele_qi",
		"title": "古碑剑意",
		"short_rule": "站剑意格攻击+25%并破绽",
		"color": "#7ee8ff",
		"cells": [Vector2i(2, 1), Vector2i(3, 1)],
		"atk_bonus_pct": 0.25,
		"inflict_flaw": true,
	},
	"stage_tingyu_rain": {
		"id": "tingyu_wet_eaves",
		"title": "湿石回廊",
		"short_rule": "廊檐格回气+12 / 湿石震退+1格",
		"color": "#6bb8ff",
		"cells": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
		"turn_qi": 12,
		"wet_push_extra": 1,
	},
	"stage_bamboo_pavilion": {
		"id": "bamboo_go_eyes",
		"title": "黑白棋眼",
		"short_rule": "棋眼格回合获护体并回血+2",
		"color": "#86eba4",
		"cells": [Vector2i(2, 2), Vector2i(3, 2)],
		"turn_ward": true,
		"turn_heal": 2,
	},
	"stage_herb_valley": {
		"id": "herb_spring_cauldron",
		"title": "灵泉药气",
		"short_rule": "药鼎灵泉格回血+4并清异常",
		"color": "#6ff2c4",
		"cells": [Vector2i(1, 1), Vector2i(2, 1), Vector2i(4, 1)],
		"turn_heal": 4,
		"cleanse": true,
	},
	"stage_market_street": {
		"id": "market_lantern_footwork",
		"title": "市井巧步",
		"short_rule": "灯笼巧步格移步+1且侧背袭+20%",
		"color": "#ffbe68",
		"cells": [Vector2i(2, 3), Vector2i(3, 1)],
		"move_bonus": 1,
		"flank_bonus_pct": 0.20,
	},
	"stage_chengdu_wanli": {
		"id": "wanli_river_railing",
		"title": "逼水临江",
		"short_rule": "震退至桥边江栏触发逼水+5伤",
		"color": "#64d2ff",
		"cells": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(1, 4), Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4)],
		"edge_push_dmg": 5,
	},
	"stage_hangzhou_westlake": {
		"id": "westlake_lotus_stride",
		"title": "荷风踏波",
		"short_rule": "荷风格回气+15且移步+1 / 逼水+4伤",
		"color": "#f6a6c4",
		"cells": [Vector2i(1, 2), Vector2i(4, 2)],
		"turn_qi": 15,
		"move_bonus": 1,
		"edge_push_dmg": 4,
	},
	"stage_wentian_altar": {
		"id": "wentian_sword_altar",
		"title": "共鸣剑坛",
		"short_rule": "击剑石落雷破罡 / 坛心攻击+15%",
		"color": "#ffd66b",
		"cells": [Vector2i(2, 1), Vector2i(3, 3), Vector2i(2, 2)],
		"atk_bonus_pct": 0.15,
	},
	"stage_cangxuan_altar": {
		"id": "cangxuan_moon_stele",
		"title": "残垣古碑",
		"short_rule": "站古碑格攻击+20%并获护体",
		"color": "#9ed0ff",
		"cells": [Vector2i(2, 1), Vector2i(3, 3), Vector2i(2, 2)],
		"atk_bonus_pct": 0.20,
		"turn_ward": true,
	},
	"stage_qingcheng_gate": {
		"id": "qingcheng_incense_ward",
		"title": "香炉护罡",
		"short_rule": "铜炉格获护体+10气且首击+2伤",
		"color": "#ff9b6e",
		"cells": [Vector2i(1, 0), Vector2i(4, 0)],
		"turn_ward": true,
		"turn_qi": 10,
		"flat_atk_bonus": 2,
	},
	"stage_autumn_arena": {
		"id": "autumn_war_drum",
		"title": "校场战鼓",
		"short_rule": "踏战鼓格全队攻击+25%并回气+10",
		"color": "#ffd25a",
		"cells": [Vector2i(1, 1), Vector2i(4, 1)],
		"team_drum_atk_pct": 0.25,
		"turn_qi": 10,
	},
	"stage_century_music_square": {
		"id": "music_fountain_qi",
		"title": "喷泉灵韵",
		"short_rule": "踏喷泉格每回合回气+20且攻击+15%",
		"color": "#6de8c8",
		"cells": [Vector2i(2, 1), Vector2i(2, 2), Vector2i(3, 2)],
		"turn_qi": 20,
		"atk_bonus_pct": 0.15,
	},
	"stage_tianheng_summit": {
		"id": "tianheng_seal_array",
		"title": "封剑铜阵",
		"short_rule": "坛心阵眼格攻击+20%并回气+12",
		"color": "#f4c266",
		"cells": [Vector2i(2, 1), Vector2i(3, 2), Vector2i(2, 3)],
		"atk_bonus_pct": 0.20,
		"turn_qi": 12,
	},
	"stage_north_pass_snow": {
		"id": "north_pass_brazier",
		"title": "北关寒火",
		"short_rule": "暖火格攻击+20%并获护体 / 逼退关墙+4伤",
		"color": "#ff9e72",
		"cells": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0)],
		"atk_bonus_pct": 0.20,
		"turn_ward": true,
		"edge_push_dmg": 4,
	},
	# --- 蜀山新增 5 景 ---
	"stage_shushan_cangjing": {
		"id": "cangjing_scroll_qi",
		"title": "藏经墨韵",
		"short_rule": "墨韵格每回合回气+16且移步+1",
		"color": "#f2cf70",
		"cells": [Vector2i(1, 1), Vector2i(4, 1), Vector2i(2, 3)],
		"turn_qi": 16,
		"move_bonus": 1,
	},
	"stage_shushan_jianzhong": {
		"id": "jianzhong_remnant_edge",
		"title": "古剑共鸣",
		"short_rule": "残剑格攻击+25%破绽且碎盾+1",
		"color": "#ffbe73",
		"cells": [Vector2i(2, 1), Vector2i(3, 2), Vector2i(2, 3)],
		"atk_bonus_pct": 0.25,
		"inflict_flaw": true,
		"extra_shatter": 1,
	},
	"stage_shushan_waterfall": {
		"id": "waterfall_mist_push",
		"title": "洗剑湿石",
		"short_rule": "湿石震退+1格且逼水+4伤",
		"color": "#6ce4e0",
		"cells": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(4, 1), Vector2i(4, 2)],
		"wet_push_extra": 1,
		"edge_push_dmg": 4,
	},
	"stage_shushan_snow_peak": {
		"id": "snow_peak_starlight",
		"title": "星台寒罡",
		"short_rule": "阵眼格获护体+1盾并回气+15",
		"color": "#9ee2ff",
		"cells": [Vector2i(2, 1), Vector2i(3, 1), Vector2i(2, 2)],
		"turn_ward": true,
		"turn_shield": 1,
		"turn_qi": 15,
	},
	"stage_shushan_alchemy": {
		"id": "alchemy_furnace_heat",
		"title": "丹火烈锋",
		"short_rule": "炉火格攻击+20%回血+3且溅射2伤",
		"color": "#ff9e72",
		"cells": [Vector2i(1, 1), Vector2i(2, 2), Vector2i(4, 2)],
		"atk_bonus_pct": 0.20,
		"turn_heal": 3,
		"splash_adj_dmg": 2,
	},
	# --- 成都新增 5 景 ---
	"stage_chengdu_brocade": {
		"id": "brocade_silk_step",
		"title": "彩锦轻步",
		"short_rule": "染架格移步+1且侧背袭+20%",
		"color": "#f6a6c4",
		"cells": [Vector2i(1, 2), Vector2i(2, 1), Vector2i(3, 3)],
		"move_bonus": 1,
		"flank_bonus_pct": 0.20,
	},
	"stage_chengdu_wuhou": {
		"id": "wuhou_cypress_ward",
		"title": "古柏忠义",
		"short_rule": "柏影格获护体+1盾且攻击+15%",
		"color": "#96e0a2",
		"cells": [Vector2i(1, 1), Vector2i(3, 1), Vector2i(2, 3)],
		"turn_ward": true,
		"turn_shield": 1,
		"atk_bonus_pct": 0.15,
	},
	"stage_chengdu_caotang": {
		"id": "caotang_bamboo_poise",
		"title": "草堂诗意",
		"short_rule": "修竹格回气+16并获护体",
		"color": "#86eba4",
		"cells": [Vector2i(1, 2), Vector2i(3, 2), Vector2i(2, 1)],
		"turn_qi": 16,
		"turn_ward": true,
	},
	"stage_chengdu_qingyang": {
		"id": "qingyang_bagua_array",
		"title": "八卦道坛",
		"short_rule": "阵眼格攻击+20%回血+3且震卦溅射2伤",
		"color": "#ffd66b",
		"cells": [Vector2i(2, 1), Vector2i(2, 2), Vector2i(3, 2)],
		"atk_bonus_pct": 0.20,
		"turn_heal": 3,
		"splash_adj_dmg": 2,
	},
	"stage_chengdu_xuetao": {
		"id": "xuetao_paper_gale",
		"title": "红笺江风",
		"short_rule": "湿汀震退+1格且逼水+5伤",
		"color": "#f6a6c4",
		"cells": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(4, 4), Vector2i(3, 4)],
		"wet_push_extra": 1,
		"edge_push_dmg": 5,
	},
	# --- 杭州新增 5 景 ---
	"stage_hangzhou_lotus_yard": {
		"id": "lotus_wine_breeze",
		"title": "风荷酒香",
		"short_rule": "荷风酒格回气+18获1盾并清异常",
		"color": "#f6b2c6",
		"cells": [Vector2i(1, 1), Vector2i(2, 2), Vector2i(4, 2)],
		"turn_qi": 18,
		"turn_shield": 1,
		"cleanse": true,
	},
	"stage_hangzhou_autumn_moon": {
		"id": "autumn_moon_mirror",
		"title": "秋月镜台",
		"short_rule": "镜月格攻击+20%回气+12且碎盾+1",
		"color": "#a8d8ff",
		"cells": [Vector2i(2, 1), Vector2i(3, 2), Vector2i(2, 3)],
		"atk_bonus_pct": 0.20,
		"turn_qi": 12,
		"extra_shatter": 1,
	},
	"stage_hangzhou_huagang": {
		"id": "huagang_koi_flow",
		"title": "观鱼灵步",
		"short_rule": "锦池格移步+1并回血+3",
		"color": "#ffa876",
		"cells": [Vector2i(1, 2), Vector2i(2, 3), Vector2i(4, 1)],
		"move_bonus": 1,
		"turn_heal": 3,
	},
	"stage_hangzhou_leifeng": {
		"id": "leifeng_sunset_might",
		"title": "夕照重锋",
		"short_rule": "塔影格全队攻击+20% / 逼退+4伤",
		"color": "#ffd25a",
		"cells": [Vector2i(1, 1), Vector2i(4, 1)],
		"team_drum_atk_pct": 0.20,
		"edge_push_dmg": 4,
	},
	"stage_hangzhou_three_pools": {
		"id": "three_pools_phantom",
		"title": "三潭灯影",
		"short_rule": "灯影格回气+15并获护体 / 逼水+4伤",
		"color": "#9ecbff",
		"cells": [Vector2i(1, 0), Vector2i(2, 2), Vector2i(4, 0)],
		"turn_qi": 15,
		"turn_ward": true,
		"edge_push_dmg": 4,
	},
}

const STAGE_STANDEE_LIGHTING := {
	"stage_tingyu_rain": {
		"env_tint": Color(0.90, 0.94, 0.98),
		"rim_col": Color(1.0, 0.76, 0.42, 0.36),
		"wet_boost": 0.42,
		"rim_dir_x": -0.82,
		"sun_dir_cam": Vector2(0.24, 0.34),
		"shadow_len": 0.48,
		"shadow_opacity": 0.44,
		"shadow_mul_tint": Color(0.34, 0.43, 0.54),
		"penumbra_softness": 1.85,
		"sun_elev_deg": 54.0,
		"sun_side_contrast": 0.16,
		"footstep_tint": Color("#b8dcf0"),
		"footstep_kind": "water",
	},
	"stage_pine_cliff": {
		"env_tint": Color(0.92, 0.96, 1.0),
		"rim_col": Color(1.0, 0.94, 0.80, 0.28),
		"wet_boost": 0.0,
		"rim_dir_x": -0.78,
		"sun_dir_cam": Vector2(0.66, 0.42),
		"shadow_len": 0.86,
		"shadow_opacity": 0.68,
		"shadow_mul_tint": Color(0.38, 0.45, 0.56),
		"penumbra_softness": 1.00,
		"sun_elev_deg": 38.0,
		"sun_side_contrast": 0.34,
		"footstep_tint": Color("#d4dfe6"),
		"footstep_kind": "stone",
	},
	"stage_bamboo_pavilion": {
		"env_tint": Color(0.91, 0.97, 0.92),
		"rim_col": Color(0.76, 0.95, 0.72, 0.28),
		"wet_boost": 0.08,
		"rim_dir_x": -0.82,
		"sun_dir_cam": Vector2(0.74, 0.48),
		"shadow_len": 0.94,
		"shadow_opacity": 0.66,
		"shadow_mul_tint": Color(0.38, 0.49, 0.44),
		"penumbra_softness": 1.15,
		"sun_elev_deg": 34.0,
		"sun_side_contrast": 0.34,
		"footstep_tint": Color("#9cc996"),
		"footstep_kind": "leaves",
	},
	"stage_herb_valley": {
		"env_tint": Color(0.95, 0.98, 0.90),
		"rim_col": Color(1.0, 0.95, 0.76, 0.28),
		"wet_boost": 0.14,
		"rim_dir_x": 0.62,
		"sun_dir_cam": Vector2(-0.42, 0.46),
		"shadow_len": 0.64,
		"shadow_opacity": 0.68,
		"shadow_mul_tint": Color(0.42, 0.47, 0.42),
		"penumbra_softness": 0.88,
		"sun_elev_deg": 52.0,
		"sun_side_contrast": 0.30,
		"footstep_tint": Color("#c8dfb0"),
		"footstep_kind": "leaves",
	},
	"stage_market_street": {
		"env_tint": Color(0.99, 0.94, 0.89),
		"rim_col": Color(1.0, 0.78, 0.46, 0.34),
		"wet_boost": 0.0,
		"rim_dir_x": 0.78,
		"sun_dir_cam": Vector2(-0.76, 0.44),
		"shadow_len": 1.04,
		"shadow_opacity": 0.60,
		"shadow_mul_tint": Color(0.38, 0.42, 0.52),
		"penumbra_softness": 1.18,
		"sun_elev_deg": 28.0,
		"sun_side_contrast": 0.34,
		"footstep_tint": Color("#e0c69a"),
		"footstep_kind": "sand",
	},
	"stage_chengdu_wanli": {
		"env_tint": Color(0.90, 0.94, 0.98),
		"rim_col": Color(1.0, 0.82, 0.54, 0.32),
		"wet_boost": 0.32,
		"rim_dir_x": -0.86,
		"sun_dir_cam": Vector2(0.58, 0.28),
		"shadow_len": 0.68,
		"shadow_opacity": 0.50,
		"shadow_mul_tint": Color(0.26, 0.33, 0.46),
		"penumbra_softness": 1.72,
		"sun_elev_deg": 42.0,
		"sun_side_contrast": 0.26,
		"footstep_tint": Color("#b2d8ea"),
		"footstep_kind": "water",
	},
	"stage_hangzhou_westlake": {
		"env_tint": Color(0.90, 0.96, 0.98),
		"rim_col": Color(0.84, 0.97, 0.95, 0.34),
		"wet_boost": 0.34,
		"rim_dir_x": -0.68,
		"sun_dir_cam": Vector2(0.46, 0.40),
		"shadow_len": 0.66,
		"shadow_opacity": 0.52,
		"shadow_mul_tint": Color(0.40, 0.49, 0.50),
		"penumbra_softness": 1.45,
		"sun_elev_deg": 46.0,
		"sun_side_contrast": 0.22,
		"footstep_tint": Color("#bceae8"),
		"footstep_kind": "water",
	},
	"stage_wentian_altar": {
		"env_tint": Color(0.91, 0.95, 1.0),
		"rim_col": Color(0.58, 0.92, 1.0, 0.38),
		"wet_boost": 0.18,
		"rim_dir_x": 0.86,
		"sun_dir_cam": Vector2(-0.82, 0.50),
		"shadow_len": 1.12,
		"shadow_opacity": 0.74,
		"shadow_mul_tint": Color(0.35, 0.41, 0.50),
		"penumbra_softness": 0.94,
		"sun_elev_deg": 26.0,
		"sun_side_contrast": 0.42,
		"footstep_tint": Color("#9ee8ff"),
		"footstep_kind": "rune",
	},
	"stage_cangxuan_altar": {
		"env_tint": Color(0.89, 0.92, 0.99),
		"rim_col": Color(0.68, 0.84, 1.0, 0.36),
		"wet_boost": 0.15,
		"rim_dir_x": -0.74,
		"sun_dir_cam": Vector2(0.48, 0.58),
		"shadow_len": 0.92,
		"shadow_opacity": 0.60,
		"shadow_mul_tint": Color(0.28, 0.36, 0.50),
		"penumbra_softness": 1.16,
		"sun_elev_deg": 36.0,
		"sun_side_contrast": 0.32,
		"footstep_tint": Color("#a8c8ee"),
		"footstep_kind": "rune",
	},
	"stage_qingcheng_gate": {
		"env_tint": Color(0.97, 0.94, 0.89),
		"rim_col": Color(1.0, 0.72, 0.48, 0.32),
		"wet_boost": 0.0,
		"rim_dir_x": -0.80,
		"sun_dir_cam": Vector2(0.72, 0.42),
		"shadow_len": 0.96,
		"shadow_opacity": 0.68,
		"shadow_mul_tint": Color(0.38, 0.43, 0.53),
		"penumbra_softness": 1.02,
		"sun_elev_deg": 32.0,
		"sun_side_contrast": 0.36,
		"footstep_tint": Color("#d8c2a4"),
		"footstep_kind": "stone",
	},
	"stage_autumn_arena": {
		"env_tint": Color(0.99, 0.92, 0.89),
		"rim_col": Color(1.0, 0.64, 0.32, 0.38),
		"wet_boost": 0.0,
		"rim_dir_x": 0.80,
		"sun_dir_cam": Vector2(-0.66, 0.52),
		"shadow_len": 1.02,
		"shadow_opacity": 0.70,
		"shadow_mul_tint": Color(0.46, 0.38, 0.34),
		"penumbra_softness": 0.94,
		"sun_elev_deg": 30.0,
		"sun_side_contrast": 0.38,
		"footstep_tint": Color("#e09b64"),
		"footstep_kind": "leaves",
	},
	"stage_century_music_square": {
		"env_tint": Color(0.97, 0.98, 0.95),
		"rim_col": Color(0.95, 0.98, 0.88, 0.28),
		"wet_boost": 0.10,
		"rim_dir_x": 0.74,
		"sun_dir_cam": Vector2(-0.68, 0.44),
		"shadow_len": 0.88,
		"shadow_opacity": 0.68,
		"shadow_mul_tint": Color(0.42, 0.47, 0.54),
		"penumbra_softness": 0.95,
		"sun_elev_deg": 36.0,
		"sun_side_contrast": 0.34,
		"footstep_tint": Color("#d6e4da"),
		"footstep_kind": "stone",
	},
	"stage_tianheng_summit": {
		"env_tint": Color(0.96, 0.92, 0.89),
		"rim_col": Color(1.0, 0.78, 0.36, 0.42),
		"wet_boost": 0.14,
		"rim_dir_x": 0.58,
		"sun_dir_cam": Vector2(-0.38, 0.68),
		"shadow_len": 1.06,
		"shadow_opacity": 0.72,
		"shadow_mul_tint": Color(0.37, 0.42, 0.50),
		"penumbra_softness": 0.96,
		"sun_elev_deg": 28.0,
		"sun_side_contrast": 0.40,
		"footstep_tint": Color("#e8c882"),
		"footstep_kind": "rune",
	},
	"stage_north_pass_snow": {
		"env_tint": Color(0.90, 0.94, 1.0),
		"rim_col": Color(1.0, 0.72, 0.44, 0.38),
		"wet_boost": 0.28,
		"rim_dir_x": 0.68,
		"sun_dir_cam": Vector2(-0.52, 0.46),
		"shadow_len": 0.78,
		"shadow_opacity": 0.58,
		"shadow_mul_tint": Color(0.36, 0.46, 0.60),
		"penumbra_softness": 1.36,
		"sun_elev_deg": 38.0,
		"sun_side_contrast": 0.28,
		"footstep_tint": Color("#dceeff"),
		"footstep_kind": "snow",
	},	# --- 蜀山新增 5 景 ---
	"stage_shushan_cangjing": {
		"env_tint": Color(0.96, 0.97, 0.92),
		"rim_col": Color(1.0, 0.90, 0.62, 0.30),
		"wet_boost": 0.0,
		"rim_dir_x": -0.76,
		"sun_dir_cam": Vector2(0.62, 0.46),
		"shadow_len": 0.88,
		"shadow_opacity": 0.64,
		"shadow_mul_tint": Color(0.40, 0.45, 0.52),
		"penumbra_softness": 1.02,
		"sun_elev_deg": 38.0,
		"sun_side_contrast": 0.34,
		"footstep_tint": Color("#e4d6a8"),
		"footstep_kind": "leaves",
	},
	"stage_shushan_jianzhong": {
		"env_tint": Color(0.98, 0.91, 0.86),
		"rim_col": Color(1.0, 0.72, 0.38, 0.42),
		"wet_boost": 0.06,
		"rim_dir_x": 0.82,
		"sun_dir_cam": Vector2(-0.74, 0.50),
		"shadow_len": 1.12,
		"shadow_opacity": 0.72,
		"shadow_mul_tint": Color(0.36, 0.40, 0.52),
		"penumbra_softness": 0.96,
		"sun_elev_deg": 26.0,
		"sun_side_contrast": 0.40,
		"footstep_tint": Color("#dfcab0"),
		"footstep_kind": "stone",
	},
	"stage_shushan_waterfall": {
		"env_tint": Color(0.91, 0.97, 0.96),
		"rim_col": Color(0.76, 0.96, 0.94, 0.32),
		"wet_boost": 0.36,
		"rim_dir_x": -0.64,
		"sun_dir_cam": Vector2(0.42, 0.44),
		"shadow_len": 0.62,
		"shadow_opacity": 0.56,
		"shadow_mul_tint": Color(0.34, 0.47, 0.50),
		"penumbra_softness": 1.38,
		"sun_elev_deg": 50.0,
		"sun_side_contrast": 0.24,
		"footstep_tint": Color("#b4ebe8"),
		"footstep_kind": "water",
	},
	"stage_shushan_snow_peak": {
		"env_tint": Color(0.86, 0.92, 1.0),
		"rim_col": Color(0.72, 0.88, 1.0, 0.40),
		"wet_boost": 0.20,
		"rim_dir_x": -0.72,
		"sun_dir_cam": Vector2(0.56, 0.52),
		"shadow_len": 0.86,
		"shadow_opacity": 0.60,
		"shadow_mul_tint": Color(0.28, 0.38, 0.56),
		"penumbra_softness": 1.30,
		"sun_elev_deg": 36.0,
		"sun_side_contrast": 0.30,
		"footstep_tint": Color("#dceeff"),
		"footstep_kind": "snow",
	},
	"stage_shushan_alchemy": {
		"env_tint": Color(0.99, 0.93, 0.88),
		"rim_col": Color(1.0, 0.66, 0.34, 0.40),
		"wet_boost": 0.04,
		"rim_dir_x": 0.78,
		"sun_dir_cam": Vector2(-0.68, 0.46),
		"shadow_len": 0.98,
		"shadow_opacity": 0.68,
		"shadow_mul_tint": Color(0.44, 0.37, 0.36),
		"penumbra_softness": 1.00,
		"sun_elev_deg": 30.0,
		"sun_side_contrast": 0.38,
		"footstep_tint": Color("#e4be94"),
		"footstep_kind": "rune",
	},
	# --- 成都新增 5 景 ---
	"stage_chengdu_brocade": {
		"env_tint": Color(0.99, 0.95, 0.91),
		"rim_col": Color(1.0, 0.82, 0.62, 0.30),
		"wet_boost": 0.0,
		"rim_dir_x": -0.70,
		"sun_dir_cam": Vector2(0.58, 0.44),
		"shadow_len": 0.78,
		"shadow_opacity": 0.64,
		"shadow_mul_tint": Color(0.44, 0.42, 0.48),
		"penumbra_softness": 0.96,
		"sun_elev_deg": 42.0,
		"sun_side_contrast": 0.32,
		"footstep_tint": Color("#e8cbb8"),
		"footstep_kind": "stone",
	},
	"stage_chengdu_wuhou": {
		"env_tint": Color(0.97, 0.92, 0.88),
		"rim_col": Color(1.0, 0.74, 0.42, 0.36),
		"wet_boost": 0.0,
		"rim_dir_x": -0.76,
		"sun_dir_cam": Vector2(0.68, 0.46),
		"shadow_len": 1.02,
		"shadow_opacity": 0.68,
		"shadow_mul_tint": Color(0.40, 0.38, 0.46),
		"penumbra_softness": 1.04,
		"sun_elev_deg": 30.0,
		"sun_side_contrast": 0.36,
		"footstep_tint": Color("#c8c6b2"),
		"footstep_kind": "leaves",
	},
	"stage_chengdu_caotang": {
		"env_tint": Color(0.93, 0.98, 0.91),
		"rim_col": Color(0.84, 0.96, 0.74, 0.28),
		"wet_boost": 0.10,
		"rim_dir_x": -0.78,
		"sun_dir_cam": Vector2(0.70, 0.44),
		"shadow_len": 0.90,
		"shadow_opacity": 0.64,
		"shadow_mul_tint": Color(0.39, 0.48, 0.42),
		"penumbra_softness": 1.12,
		"sun_elev_deg": 36.0,
		"sun_side_contrast": 0.32,
		"footstep_tint": Color("#b2d4a4"),
		"footstep_kind": "leaves",
	},
	"stage_chengdu_qingyang": {
		"env_tint": Color(0.98, 0.95, 0.89),
		"rim_col": Color(1.0, 0.84, 0.48, 0.36),
		"wet_boost": 0.0,
		"rim_dir_x": -0.66,
		"sun_dir_cam": Vector2(0.52, 0.48),
		"shadow_len": 0.94,
		"shadow_opacity": 0.68,
		"shadow_mul_tint": Color(0.42, 0.44, 0.50),
		"penumbra_softness": 0.98,
		"sun_elev_deg": 34.0,
		"sun_side_contrast": 0.36,
		"footstep_tint": Color("#e4cfa0"),
		"footstep_kind": "rune",
	},
	"stage_chengdu_xuetao": {
		"env_tint": Color(0.90, 0.92, 0.98),
		"rim_col": Color(1.0, 0.72, 0.68, 0.34),
		"wet_boost": 0.34,
		"rim_dir_x": -0.82,
		"sun_dir_cam": Vector2(0.48, 0.34),
		"shadow_len": 0.64,
		"shadow_opacity": 0.50,
		"shadow_mul_tint": Color(0.30, 0.36, 0.48),
		"penumbra_softness": 1.64,
		"sun_elev_deg": 44.0,
		"sun_side_contrast": 0.24,
		"footstep_tint": Color("#f0c6d2"),
		"footstep_kind": "water",
	},
	# --- 杭州新增 5 景 ---
	"stage_hangzhou_lotus_yard": {
		"env_tint": Color(0.94, 0.98, 0.95),
		"rim_col": Color(0.98, 0.86, 0.88, 0.30),
		"wet_boost": 0.22,
		"rim_dir_x": -0.66,
		"sun_dir_cam": Vector2(0.50, 0.42),
		"shadow_len": 0.72,
		"shadow_opacity": 0.58,
		"shadow_mul_tint": Color(0.38, 0.48, 0.48),
		"penumbra_softness": 1.24,
		"sun_elev_deg": 46.0,
		"sun_side_contrast": 0.28,
		"footstep_tint": Color("#f0ced8"),
		"footstep_kind": "water",
	},
	"stage_hangzhou_autumn_moon": {
		"env_tint": Color(0.88, 0.93, 1.0),
		"rim_col": Color(0.76, 0.90, 1.0, 0.38),
		"wet_boost": 0.26,
		"rim_dir_x": 0.62,
		"sun_dir_cam": Vector2(-0.46, 0.50),
		"shadow_len": 0.82,
		"shadow_opacity": 0.56,
		"shadow_mul_tint": Color(0.28, 0.37, 0.52),
		"penumbra_softness": 1.38,
		"sun_elev_deg": 40.0,
		"sun_side_contrast": 0.28,
		"footstep_tint": Color("#c8e4ff"),
		"footstep_kind": "water",
	},
	"stage_hangzhou_huagang": {
		"env_tint": Color(0.98, 0.94, 0.90),
		"rim_col": Color(1.0, 0.74, 0.48, 0.34),
		"wet_boost": 0.18,
		"rim_dir_x": 0.72,
		"sun_dir_cam": Vector2(-0.60, 0.48),
		"shadow_len": 0.92,
		"shadow_opacity": 0.66,
		"shadow_mul_tint": Color(0.44, 0.39, 0.40),
		"penumbra_softness": 1.06,
		"sun_elev_deg": 34.0,
		"sun_side_contrast": 0.34,
		"footstep_tint": Color("#e8a47c"),
		"footstep_kind": "leaves",
	},
	"stage_hangzhou_leifeng": {
		"env_tint": Color(1.0, 0.92, 0.86),
		"rim_col": Color(1.0, 0.68, 0.30, 0.42),
		"wet_boost": 0.08,
		"rim_dir_x": 0.84,
		"sun_dir_cam": Vector2(-0.76, 0.50),
		"shadow_len": 1.14,
		"shadow_opacity": 0.72,
		"shadow_mul_tint": Color(0.44, 0.36, 0.36),
		"penumbra_softness": 0.94,
		"sun_elev_deg": 24.0,
		"sun_side_contrast": 0.40,
		"footstep_tint": Color("#f0be74"),
		"footstep_kind": "stone",
	},
	"stage_hangzhou_three_pools": {
		"env_tint": Color(0.88, 0.92, 1.0),
		"rim_col": Color(1.0, 0.80, 0.48, 0.38),
		"wet_boost": 0.32,
		"rim_dir_x": 0.60,
		"sun_dir_cam": Vector2(-0.42, 0.48),
		"shadow_len": 0.76,
		"shadow_opacity": 0.54,
		"shadow_mul_tint": Color(0.26, 0.35, 0.50),
		"penumbra_softness": 1.48,
		"sun_elev_deg": 42.0,
		"sun_side_contrast": 0.26,
		"footstep_tint": Color("#c0dcfa"),
		"footstep_kind": "water",
	},
}

const STAGE_CATALOG: Array[Dictionary] = [
	{
		"id": "stage_pine_cliff",
		"name": "后山松崖 · 云海古碑台",
		"subtitle": "悬崖青石碑坪 / 铁索护栏 / 翻涌云海",
		"region": "蜀山后山",
		"default_weather": "morning_clear",
		"hour": "辰时",
		"weather_tag": "晨光云海",
		"accent": "#7edbb8",
		"glb": "res://assets/art/battle_stages_3d/stage_pine_cliff.glb",
		"music_suite": "sword_skirmish",
	},
	{
		"id": "stage_tingyu_rain",
		"name": "听雨回廊 · 烟雨青石庭",
		"subtitle": "宋式琉璃回廊 / 湿润青石雨痕 / 暖灯花窗",
		"region": "蜀山内院",
		"default_weather": "night_rain",
		"hour": "酉时",
		"weather_tag": "烟雨夜灯",
		"accent": "#74c2ff",
		"glb": "res://assets/art/battle_stages_3d/stage_tingyu_rain.glb",
		"music_suite": "rain_pavilion_clash",
	},
	{
		"id": "stage_bamboo_pavilion",
		"name": "墨竹棋亭 · 翠篁石坪",
		"subtitle": "八角飞檐棋亭 / 拂风翠竹林 / 苔石棋坪",
		"region": "蜀山竹坞",
		"default_weather": "morning_clear",
		"hour": "辰时",
		"weather_tag": "翠竹晨光",
		"accent": "#8de49d",
		"glb": "res://assets/art/battle_stages_3d/stage_bamboo_pavilion.glb",
		"music_suite": "qingcheng_bell_duel",
	},
	{
		"id": "stage_herb_valley",
		"name": "百草药圃 · 灵泉药鼎坪",
		"subtitle": "三足青铜药鼎 / 叠水灵泉 / 阶梯药田",
		"region": "蜀山药谷",
		"default_weather": "morning_clear",
		"hour": "午时",
		"weather_tag": "灵泉草香",
		"accent": "#7df2c9",
		"glb": "res://assets/art/battle_stages_3d/stage_herb_valley.glb",
		"music_suite": "rain_pavilion_clash",
	},
	{
		"id": "stage_market_street",
		"name": "山脚茶市 · 青石灯笼街",
		"subtitle": "二层竹溪茶肆 / 药坊彩旗 / 暮色石街",
		"region": "蜀山集镇",
		"default_weather": "sunset_glow",
		"hour": "申时",
		"weather_tag": "暮市红灯",
		"accent": "#ffbe73",
		"glb": "res://assets/art/battle_stages_3d/stage_market_street.glb",
		"music_suite": "autumn_drum_march",
	},
	{
		"id": "stage_chengdu_wanli",
		"name": "锦官万里桥 · 夜雨江岸",
		"subtitle": "花岗拱桥石栏 / 碧绿锦江水 / 乌篷夜泊船",
		"region": "成都锦官",
		"default_weather": "night_rain",
		"hour": "酉时",
		"weather_tag": "江风夜雨",
		"accent": "#86d4ff",
		"glb": "res://assets/art/battle_stages_3d/stage_chengdu_wanli.glb",
		"music_suite": "chengdu_jinjiang_breeze",
	},
	{
		"id": "stage_hangzhou_westlake",
		"name": "西湖断桥 · 烟柳荷塘",
		"subtitle": "汉白玉断桥栏 / 粉荷绿盖 / 遥望雷峰塔",
		"region": "临安西湖",
		"default_weather": "morning_clear",
		"hour": "辰时",
		"weather_tag": "春雨烟柳",
		"accent": "#f6b2c6",
		"glb": "res://assets/art/battle_stages_3d/stage_hangzhou_westlake.glb",
		"music_suite": "hangzhou_westlake_rain",
	},
	{
		"id": "stage_wentian_altar",
		"name": "问天剑坛 · 暮霞崖顶石坛",
		"subtitle": "崖顶花岗岩圆台 / 刻剑石碑 / 青铜香炉青烟",
		"region": "蜀山绝顶",
		"default_weather": "sunset_glow",
		"hour": "申时",
		"weather_tag": "金红夕照",
		"accent": "#ffd56b",
		"glb": "res://assets/art/battle_stages_3d/stage_wentian_altar.glb",
		"music_suite": "cangyuan_altar_duel",
	},
	{
		"id": "stage_cangxuan_altar",
		"name": "苍玄古剑坛 · 月夜道观残垣",
		"subtitle": "八角青石积水庭 / 残破石牌坊 / 塌檐古道观",
		"region": "江南深山",
		"default_weather": "night_rain",
		"hour": "子时",
		"weather_tag": "寒月残垣",
		"accent": "#9ecbff",
		"glb": "res://assets/art/battle_stages_3d/stage_wentian_altar.glb",
		"music_suite": "cangyuan_altar_duel",
	},
	{
		"id": "stage_qingcheng_gate",
		"name": "青城剑门 · 苍崖山门",
		"subtitle": "三间青瓦牌坊 / 霜枫陡崖 / 铜炉香火",
		"region": "青城山麓",
		"default_weather": "sunset_glow",
		"hour": "酉时",
		"weather_tag": "残阳古门",
		"accent": "#ff9e78",
		"glb": "res://assets/art/battle_stages_3d/stage_qingcheng_gate.glb",
		"music_suite": "qingcheng_bell_duel",
	},
	{
		"id": "stage_autumn_arena",
		"name": "金秋演武场 · 校场点将台",
		"subtitle": "细沙比武坪 / 战鼓点将台 / 金叶红战旗",
		"region": "蜀山校场",
		"default_weather": "morning_clear",
		"hour": "辰时",
		"weather_tag": "金秋大比",
		"accent": "#f2cf70",
		"glb": "res://assets/art/battle_stages_3d/stage_autumn_arena.glb",
		"music_suite": "autumn_drum_march",
	},
	{
		"id": "stage_century_music_square",
		"name": "世纪公园 · 音乐喷泉广场",
		"subtitle": "晴空喷泉石坪 / 绿茵兔蛇试武 / 陆家嘴远景",
		"region": "现代彩蛋",
		"default_weather": "morning_clear",
		"hour": "辰时",
		"weather_tag": "晴光喷泉",
		"accent": "#66d9b8",
		"glb": "res://assets/art/battle_stages_3d/stage_autumn_arena.glb",
		"music_suite": "hangzhou_westlake_rain",
	},
	{
		"id": "stage_tianheng_summit",
		"name": "天衡绝顶 · 归寂封剑台",
		"subtitle": "八角青石封剑阵 / 古铜香炉云海 / 残阳秋崖",
		"region": "天衡山顶",
		"default_weather": "sunset_glow",
		"hour": "酉时",
		"weather_tag": "云海封剑",
		"accent": "#f4c266",
		"glb": "res://assets/art/battle_stages_3d/stage_wentian_altar.glb",
		"music_suite": "tianheng_villains_duel",
	},
	{
		"id": "stage_north_pass_snow",
		"name": "雁门北关 · 风雪关城头",
		"subtitle": "寒雪古关城墙 / 暖火铁盆 / 塞外玄铁战旗",
		"region": "北方边关",
		"default_weather": "night_rain",
		"hour": "辰时",
		"weather_tag": "风雪镇关",
		"accent": "#9ee2ff",
		"glb": "res://assets/art/battle_stages_3d/stage_autumn_arena.glb",
		"music_suite": "north_pass_anthem",
	},
	# --- 蜀山新增 5 景 ---
	{
		"id": "stage_shushan_cangjing",
		"name": "藏经松阁 · 墨卷青石坪",
		"subtitle": "两层宋式藏经阁 / 金黄银杏 / 青石墨韵方坪",
		"region": "蜀山内院",
		"default_weather": "morning_clear",
		"hour": "巳时",
		"weather_tag": "银杏晨光",
		"accent": "#f2cf70",
		"glb": "res://assets/art/battle_stages_3d/stage_pine_cliff.glb",
		"music_suite": "qingcheng_bell_duel",
	},
	{
		"id": "stage_shushan_jianzhong",
		"name": "剑陵断崖 · 残剑云台",
		"subtitle": "绝壁云海古台 / 青铜残剑林 / 暮霞长影",
		"region": "蜀山后山",
		"default_weather": "sunset_glow",
		"hour": "酉时",
		"weather_tag": "残剑暮霞",
		"accent": "#ffbe73",
		"glb": "res://assets/art/battle_stages_3d/stage_wentian_altar.glb",
		"music_suite": "cangyuan_altar_duel",
	},
	{
		"id": "stage_shushan_waterfall",
		"name": "飞瀑洗剑潭 · 虹雾石坪",
		"subtitle": "双瀑翡翠深潭 / 石拱古桥 / 润泽青石坪",
		"region": "蜀山幽谷",
		"default_weather": "morning_clear",
		"hour": "午时",
		"weather_tag": "虹雾碧潭",
		"accent": "#6ce4e0",
		"glb": "res://assets/art/battle_stages_3d/stage_herb_valley.glb",
		"music_suite": "rain_pavilion_clash",
	},
	{
		"id": "stage_shushan_snow_peak",
		"name": "瑶雪观星台 · 寒松月坪",
		"subtitle": "高寒云顶石台 / 青铜浑天仪 / 月雪暖火盆",
		"region": "蜀山绝顶",
		"default_weather": "night_rain",
		"hour": "子时",
		"weather_tag": "月雪星台",
		"accent": "#9ee2ff",
		"glb": "res://assets/art/battle_stages_3d/stage_wentian_altar.glb",
		"music_suite": "north_pass_anthem",
	},
	{
		"id": "stage_shushan_alchemy",
		"name": "丹霞炼炉坪 · 紫雾丹庭",
		"subtitle": "赭红丹霞崖壁 / 三足青铜丹炉 / 药架斜阳",
		"region": "蜀山丹房",
		"default_weather": "sunset_glow",
		"hour": "申时",
		"weather_tag": "丹烟斜阳",
		"accent": "#ff9e72",
		"glb": "res://assets/art/battle_stages_3d/stage_herb_valley.glb",
		"music_suite": "boss_storm_duel",
	},
	# --- 成都新增 5 景 ---
	{
		"id": "stage_chengdu_brocade",
		"name": "蜀锦织坊 · 朱霞染巷",
		"subtitle": "彩锦垂幕染架 / 黑瓦绣坊楼 / 阳光麻石庭",
		"region": "成都锦官",
		"default_weather": "morning_clear",
		"hour": "巳时",
		"weather_tag": "彩锦晨光",
		"accent": "#f6a6c4",
		"glb": "res://assets/art/battle_stages_3d/stage_market_street.glb",
		"music_suite": "chengdu_jinjiang_breeze",
	},
	{
		"id": "stage_chengdu_wuhou",
		"name": "武侯祠 · 古柏红墙庭",
		"subtitle": "朱红宋式照壁 / 苍劲千年古柏 / 条石古院",
		"region": "成都锦官",
		"default_weather": "sunset_glow",
		"hour": "申时",
		"weather_tag": "红墙柏影",
		"accent": "#96e0a2",
		"glb": "res://assets/art/battle_stages_3d/stage_qingcheng_gate.glb",
		"music_suite": "boss_storm_duel",
	},
	{
		"id": "stage_chengdu_caotang",
		"name": "杜甫草堂 · 茅檐竹径",
		"subtitle": "茅顶竹木草堂 / 修长南竹林 / 浅碧清溪",
		"region": "成都锦官",
		"default_weather": "morning_clear",
		"hour": "卯时",
		"weather_tag": "竹溪晨露",
		"accent": "#86eba4",
		"glb": "res://assets/art/battle_stages_3d/stage_bamboo_pavilion.glb",
		"music_suite": "chengdu_jinjiang_breeze",
	},
	{
		"id": "stage_chengdu_qingyang",
		"name": "青羊宫 · 八卦青石坛",
		"subtitle": "八角琉璃八卦亭 / 嵌入太极石坪 / 香炉银杏",
		"region": "成都锦官",
		"default_weather": "sunset_glow",
		"hour": "申时",
		"weather_tag": "道坛金霞",
		"accent": "#ffd66b",
		"glb": "res://assets/art/battle_stages_3d/stage_wentian_altar.glb",
		"music_suite": "cangyuan_altar_duel",
	},
	{
		"id": "stage_chengdu_xuetao",
		"name": "薛涛竹汀 · 红笺望江坪",
		"subtitle": "晾挂绯红诗笺 / 翠竹水阁灯影 / 锦江夜雨",
		"region": "成都锦官",
		"default_weather": "night_rain",
		"hour": "酉时",
		"weather_tag": "红笺江雨",
		"accent": "#f6a6c4",
		"glb": "res://assets/art/battle_stages_3d/stage_chengdu_wanli.glb",
		"music_suite": "boss_storm_duel",
	},
	# --- 杭州新增 5 景 ---
	{
		"id": "stage_hangzhou_lotus_yard",
		"name": "曲院风荷 · 酒坊荷池",
		"subtitle": "满池粉荷绿盖 / 宋式酒坊水阁 / 白石湖台",
		"region": "临安西湖",
		"default_weather": "morning_clear",
		"hour": "辰时",
		"weather_tag": "风荷春晨",
		"accent": "#f6b2c6",
		"glb": "res://assets/art/battle_stages_3d/stage_hangzhou_westlake.glb",
		"music_suite": "hangzhou_westlake_rain",
	},
	{
		"id": "stage_hangzhou_autumn_moon",
		"name": "平湖秋月 · 碧水玉台",
		"subtitle": "临水白玉月台 / 明月倒映西湖 / 暖灯轩阁",
		"region": "临安西湖",
		"default_weather": "night_rain",
		"hour": "酉时",
		"weather_tag": "明月镜湖",
		"accent": "#a8d8ff",
		"glb": "res://assets/art/battle_stages_3d/stage_hangzhou_westlake.glb",
		"music_suite": "hangzhou_westlake_rain",
	},
	{
		"id": "stage_hangzhou_huagang",
		"name": "花港观鱼 · 枫桥锦鲤池",
		"subtitle": "火红丹枫月门 / 翡翠锦鲤清池 / 暖秋石庭",
		"region": "临安西湖",
		"default_weather": "sunset_glow",
		"hour": "申时",
		"weather_tag": "红枫锦池",
		"accent": "#ffa876",
		"glb": "res://assets/art/battle_stages_3d/stage_tingyu_rain.glb",
		"music_suite": "hangzhou_westlake_rain",
	},
	{
		"id": "stage_hangzhou_leifeng",
		"name": "雷峰夕照 · 暮霞塔坪",
		"subtitle": "五层雷峰古塔 / 金鳞波光西湖 / 暮霞石台",
		"region": "临安西湖",
		"default_weather": "sunset_glow",
		"hour": "申时",
		"weather_tag": "夕照古塔",
		"accent": "#ffd25a",
		"glb": "res://assets/art/battle_stages_3d/stage_autumn_arena.glb",
		"music_suite": "boss_storm_duel",
	},
	{
		"id": "stage_hangzhou_three_pools",
		"name": "三潭印月 · 湖心石灯洲",
		"subtitle": "三座中空石塔 / 九曲木桥湖洲 / 碎月灯火",
		"region": "临安西湖",
		"default_weather": "night_rain",
		"hour": "子时",
		"weather_tag": "三潭灯月",
		"accent": "#9ecbff",
		"glb": "res://assets/art/battle_stages_3d/stage_hangzhou_westlake.glb",
		"music_suite": "boss_storm_duel",
	},
]

const PAINTED_STAGE_PLATES: Dictionary = {
	"stage_pine_cliff": {
		"plate": "res://assets/art/battle_plates/plate_shushan_courtyard.webp",
		"target": Vector3(-0.62, 0.20, -0.78),
		"yaw": 0.50,
		"pitch": 0.56,
		"size": 10.25,
	},
	"stage_tingyu_rain": {
		"plate": "res://assets/art/battle_plates/plate_tingyu_rain.webp",
		"target": Vector3(-0.75, 0.20, -1.35),
		"yaw": 0.52,
		"pitch": 0.58,
		"size": 10.20,
	},
	"stage_bamboo_pavilion": {
		"plate": "res://assets/art/battle_plates/plate_bamboo_pavilion.webp",
		"target": Vector3(-0.15, 0.20, -1.60),
		"yaw": 0.52,
		"pitch": 0.56,
		"size": 10.30,
	},
	"stage_herb_valley": {
		"plate": "res://assets/art/battle_plates/plate_herb_valley.webp",
		"target": Vector3(0.00, 0.20, -1.45),
		"yaw": 0.00,
		"pitch": 0.56,
		"size": 9.20,
	},
	"stage_market_street": {
		"plate": "res://assets/art/battle_plates/plate_market_street.webp",
		"target": Vector3(-1.05, 0.20, -1.35),
		"yaw": 0.50,
		"pitch": 0.56,
		"size": 10.10,
	},
	"stage_wentian_altar": {
		"plate": "res://assets/art/battle_plates/plate_wentian_terrace.webp",
		"target": Vector3(0.42, 0.20, 0.08),
		"yaw": 0.04,
		"pitch": 0.58,
		"size": 10.45,
	},
	"stage_chengdu_wanli": {
		"plate": "res://assets/art/battle_plates/plate_chengdu_wanli.webp",
		"target": Vector3(3.18, 0.20, -1.25),
		"yaw": -0.64,
		"pitch": 0.54,
		"size": 12.85,
	},
	"stage_hangzhou_westlake": {
		"plate": "res://assets/art/battle_plates/plate_hangzhou_westlake.webp",
		"target": Vector3(-3.10, 0.20, -1.42),
		"yaw": 0.50,
		"pitch": 0.56,
		"size": 11.75,
	},
	"stage_cangxuan_altar": {
		"plate": "res://assets/art/battle_plates/plate_cangxuan_ruins.webp",
		"target": Vector3(0.08, 0.20, -1.78),
		"yaw": 0.02,
		"pitch": 0.58,
		"size": 10.25,
	},
	"stage_qingcheng_gate": {
		"plate": "res://assets/art/battle_plates/plate_qingcheng_gate.webp",
		"target": Vector3(0.20, 0.20, -1.55),
		"yaw": 0.52,
		"pitch": 0.56,
		"size": 10.45,
	},
	"stage_autumn_arena": {
		"plate": "res://assets/art/battle_plates/plate_autumn_arena.webp",
		"target": Vector3(0.00, 0.20, -1.20),
		"yaw": 0.00,
		"pitch": 0.54,
		"size": 8.95,
	},
	"stage_century_music_square": {
		"plate": "res://assets/art/battle_plates/plate_century_music_square.webp",
		"target": Vector3(0.00, 0.20, -1.25),
		"yaw": 0.00,
		"pitch": 0.54,
		"size": 9.20,
	},
	"stage_tianheng_summit": {
		"plate": "res://assets/art/battle_plates/plate_tianheng_summit.webp",
		"target": Vector3(0.10, 0.20, -1.10),
		"yaw": 0.02,
		"pitch": 0.56,
		"size": 9.80,
	},
	"stage_north_pass_snow": {
		"plate": "res://assets/art/battle_plates/plate_north_pass_snow.webp",
		"target": Vector3(0.10, 0.20, -1.10),
		"yaw": 0.02,
		"pitch": 0.56,
		"size": 9.80,
	},
	"stage_shushan_cangjing": {
		"plate": "res://assets/art/battle_plates/plate_shushan_cangjing.webp",
		"target": Vector3(-0.01, 0.20, -0.70),
		"yaw": -0.52,
		"pitch": 0.52,
		"size": 11.45,
	},
	"stage_shushan_jianzhong": {
		"plate": "res://assets/art/battle_plates/plate_shushan_jianzhong.webp",
		"target": Vector3(0.18, 0.20, -0.48),
		"yaw": 0.00,
		"pitch": 0.52,
		"size": 10.81,
	},
	"stage_shushan_waterfall": {
		"plate": "res://assets/art/battle_plates/plate_shushan_waterfall.webp",
		"target": Vector3(-0.18, 0.20, -1.28),
		"yaw": 0.79,
		"pitch": 0.44,
		"size": 13.37,
	},
	"stage_shushan_snow_peak": {
		"plate": "res://assets/art/battle_plates/plate_shushan_snow_peak.webp",
		"target": Vector3(-0.17, 0.20, -1.11),
		"yaw": 0.79,
		"pitch": 0.52,
		"size": 12.99,
	},
	"stage_shushan_alchemy": {
		"plate": "res://assets/art/battle_plates/plate_shushan_alchemy.webp",
		"target": Vector3(-0.25, 0.20, -2.08),
		"yaw": -0.08,
		"pitch": 0.52,
		"size": 9.60,
	},
	"stage_chengdu_brocade": {
		"plate": "res://assets/art/battle_plates/plate_chengdu_brocade.webp",
		"target": Vector3(0.03, 0.20, -0.54),
		"yaw": 0.62,
		"pitch": 0.44,
		"size": 12.60,
	},
	"stage_chengdu_wuhou": {
		"plate": "res://assets/art/battle_plates/plate_chengdu_wuhou.webp",
		"target": Vector3(-0.01, 0.20, -2.65),
		"yaw": 0.00,
		"pitch": 0.52,
		"size": 11.91,
	},
	"stage_chengdu_caotang": {
		"plate": "res://assets/art/battle_plates/plate_chengdu_caotang.webp",
		"target": Vector3(-0.73, 0.20, -0.29),
		"yaw": 0.79,
		"pitch": 0.52,
		"size": 12.06,
	},
	"stage_chengdu_qingyang": {
		"plate": "res://assets/art/battle_plates/plate_chengdu_qingyang.webp",
		"target": Vector3(-0.32, 0.20, -0.90),
		"yaw": 0.00,
		"pitch": 0.52,
		"size": 9.30,
	},
	"stage_chengdu_xuetao": {
		"plate": "res://assets/art/battle_plates/plate_chengdu_xuetao.webp",
		"target": Vector3(-0.12, 0.20, -0.75),
		"yaw": 0.79,
		"pitch": 0.52,
		"size": 11.49,
	},
	"stage_hangzhou_lotus_yard": {
		"plate": "res://assets/art/battle_plates/plate_hangzhou_lotus_yard.webp",
		"target": Vector3(0.04, 0.20, -0.85),
		"yaw": 0.79,
		"pitch": 0.52,
		"size": 11.29,
	},
	"stage_hangzhou_autumn_moon": {
		"plate": "res://assets/art/battle_plates/plate_hangzhou_autumn_moon.webp",
		"target": Vector3(-0.30, 0.20, -0.24),
		"yaw": 0.79,
		"pitch": 0.52,
		"size": 11.34,
	},
	"stage_hangzhou_huagang": {
		"plate": "res://assets/art/battle_plates/plate_hangzhou_huagang.webp",
		"target": Vector3(-0.25, 0.20, -0.62),
		"yaw": 0.79,
		"pitch": 0.52,
		"size": 11.50,
	},
	"stage_hangzhou_leifeng": {
		"plate": "res://assets/art/battle_plates/plate_hangzhou_leifeng.webp",
		"target": Vector3(0.99, 0.20, -1.17),
		"yaw": -0.79,
		"pitch": 0.46,
		"size": 12.99,
	},
	"stage_hangzhou_three_pools": {
		"plate": "res://assets/art/battle_plates/plate_hangzhou_three_pools.webp",
		"target": Vector3(-0.43, 0.20, -1.21),
		"yaw": 0.79,
		"pitch": 0.52,
		"size": 12.11,
	},
}

const STAGE_NEXTGEN_PROFILES := {
	"stage_pine_cliff": {
		"core_col": Color("#88e8cc"),
		"core_energy": 0.36,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ffdca0"),
		"promenade_energy": 0.24,
		"refl_op": 0.14,
		"refl_tint": Color(0.74, 0.86, 0.84, 1.0),
		"refl_bounds": Vector4(-4.6, 4.6, -2.5, 2.8),
		"overlay_mood": "sunny",
		"adaptive_near_col": Color(0.54, 0.92, 0.82, 1.0),
		"adaptive_far_col": Color(0.96, 0.86, 0.64, 0.22),
	},
	"stage_tingyu_rain": {
		"core_col": Color("#74dcf2"),
		"core_energy": 0.44,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#f5bd6e"),
		"promenade_energy": 0.38,
		"refl_op": 0.30,
		"refl_tint": Color(0.68, 0.84, 0.96, 1.0),
		"overlay_mood": "rain",
		"adaptive_near_col": Color(0.46, 0.86, 0.98, 1.0),
		"adaptive_far_col": Color(0.96, 0.78, 0.48, 0.26),
	},
	"stage_bamboo_pavilion": {
		"core_col": Color("#86f0aa"),
		"core_energy": 0.36,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#f7dc92"),
		"promenade_energy": 0.24,
		"refl_op": 0.16,
		"refl_tint": Color(0.72, 0.88, 0.78, 1.0),
		"overlay_mood": "sunny",
		"adaptive_near_col": Color(0.56, 0.94, 0.72, 1.0),
		"adaptive_far_col": Color(0.96, 0.88, 0.60, 0.22),
	},
	"stage_herb_valley": {
		"core_col": Color("#64ead4"),
		"core_energy": 0.42,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ffbf78"),
		"promenade_energy": 0.32,
		"refl_op": 0.24,
		"refl_tint": Color(0.68, 0.88, 0.84, 1.0),
		"overlay_mood": "westlake_mist",
		"adaptive_near_col": Color(0.44, 0.92, 0.84, 1.0),
		"adaptive_far_col": Color(0.98, 0.80, 0.56, 0.24),
	},
	"stage_market_street": {
		"core_col": Color("#ffb84d"),
		"core_energy": 0.48,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ff8f52"),
		"promenade_energy": 0.44,
		"refl_op": 0.20,
		"refl_tint": Color(0.92, 0.78, 0.62, 1.0),
		"overlay_mood": "sunset",
		"adaptive_near_col": Color(1.0, 0.76, 0.42, 1.0),
		"adaptive_far_col": Color(1.0, 0.62, 0.38, 0.26),
	},
	"stage_chengdu_wanli": {
		"core_col": Color("#ffd07a"),
		"core_energy": 0.42,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#7ac4e8"),
		"promenade_energy": 0.30,
		"refl_op": 0.24,
		"refl_tint": Color(0.84, 0.82, 0.74, 1.0),
		"refl_bounds": Vector4(-4.9, 4.9, -2.3, 2.5),
		"overlay_mood": "sunny",
		"adaptive_near_col": Color(0.98, 0.84, 0.54, 1.0),
		"adaptive_far_col": Color(0.66, 0.86, 0.96, 0.24),
	},
	"stage_hangzhou_westlake": {
		"core_col": Color("#82e4ef"),
		"core_energy": 0.40,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#f6d298"),
		"promenade_energy": 0.28,
		"refl_op": 0.29,
		"refl_tint": Color(0.72, 0.88, 0.94, 1.0),
		"refl_bounds": Vector4(-4.8, 4.8, -2.2, 2.4),
		"overlay_mood": "westlake_mist",
		"adaptive_near_col": Color(0.56, 0.90, 0.96, 1.0),
		"adaptive_far_col": Color(0.94, 0.84, 0.66, 0.22),
	},
	"stage_wentian_altar": {
		"core_col": Color("#b8dcff"),
		"core_energy": 0.44,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ffd88e"),
		"promenade_energy": 0.28,
		"refl_op": 0.22,
		"refl_tint": Color(0.76, 0.84, 0.94, 1.0),
		"refl_bounds": Vector4(-4.5, 4.5, -2.4, 2.6),
		"overlay_mood": "moon_wisps",
		"adaptive_near_col": Color(0.74, 0.88, 1.0, 1.0),
		"adaptive_far_col": Color(0.96, 0.86, 0.62, 0.24),
	},
	"stage_cangxuan_altar": {
		"core_col": Color("#9ec4ff"),
		"core_energy": 0.48,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#8ae2f2"),
		"promenade_energy": 0.34,
		"refl_op": 0.26,
		"refl_tint": Color(0.66, 0.78, 0.96, 1.0),
		"refl_bounds": Vector4(-4.5, 4.5, -2.4, 2.6),
		"overlay_mood": "moon_wisps",
		"adaptive_near_col": Color(0.66, 0.84, 1.0, 1.0),
		"adaptive_far_col": Color(0.58, 0.88, 0.96, 0.24),
	},
	"stage_qingcheng_gate": {
		"core_col": Color("#94e0c4"),
		"core_energy": 0.38,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#f5c27a"),
		"promenade_energy": 0.32,
		"refl_op": 0.18,
		"refl_tint": Color(0.74, 0.84, 0.80, 1.0),
		"overlay_mood": "westlake_mist",
		"adaptive_near_col": Color(0.62, 0.90, 0.82, 1.0),
		"adaptive_far_col": Color(0.96, 0.82, 0.56, 0.24),
	},
	"stage_autumn_arena": {
		"core_col": Color("#ffad5c"),
		"core_energy": 0.44,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ff8652"),
		"promenade_energy": 0.36,
		"refl_op": 0.15,
		"refl_tint": Color(0.90, 0.74, 0.58, 1.0),
		"overlay_mood": "autumn_leaves",
		"adaptive_near_col": Color(1.0, 0.74, 0.42, 1.0),
		"adaptive_far_col": Color(0.98, 0.64, 0.42, 0.26),
	},
	"stage_century_music_square": {
		"core_col": Color("#5ceaff"),
		"core_energy": 0.38,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ffd28a"),
		"promenade_energy": 0.22,
		"refl_op": 0.16,
		"refl_tint": Color(0.76, 0.88, 0.94, 1.0),
		"overlay_mood": "sunny",
		"adaptive_near_col": Color(0.28, 0.88, 1.0, 1.0),
		"adaptive_far_col": Color(0.98, 0.84, 0.56, 0.24),
	},
	"stage_tianheng_summit": {
		"core_col": Color("#ffca68"),
		"core_energy": 0.44,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ffb45c"),
		"promenade_energy": 0.34,
		"refl_op": 0.16,
		"refl_tint": Color(0.92, 0.80, 0.64, 1.0),
		"overlay_mood": "tianheng_clouds",
		"adaptive_near_col": Color(1.0, 0.82, 0.44, 1.0),
		"adaptive_far_col": Color(0.98, 0.66, 0.42, 0.26),
	},
	"stage_north_pass_snow": {
		"core_col": Color("#9ee2ff"),
		"core_energy": 0.40,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ff944d"),
		"promenade_energy": 0.42,
		"refl_op": 0.22,
		"refl_tint": Color(0.76, 0.86, 0.96, 1.0),
		"overlay_mood": "north_snow",
		"adaptive_near_col": Color(0.68, 0.90, 1.0, 1.0),
		"adaptive_far_col": Color(1.0, 0.66, 0.36, 0.26),
	},
	"stage_shushan_cangjing": {
		"core_col": Color("#f2cf70"),
		"core_energy": 0.36,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#a4e6c8"),
		"promenade_energy": 0.24,
		"refl_op": 0.14,
		"refl_tint": Color(0.84, 0.88, 0.80, 1.0),
		"overlay_mood": "autumn_leaves",
		"adaptive_near_col": Color(0.96, 0.86, 0.56, 1.0),
		"adaptive_far_col": Color(0.74, 0.90, 0.82, 0.22),
	},
	"stage_shushan_jianzhong": {
		"core_col": Color("#ffbe73"),
		"core_energy": 0.44,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#92d8f2"),
		"promenade_energy": 0.3,
		"refl_op": 0.18,
		"refl_tint": Color(0.84, 0.78, 0.72, 1.0),
		"overlay_mood": "tianheng_clouds",
		"adaptive_near_col": Color(1.0, 0.76, 0.44, 1.0),
		"adaptive_far_col": Color(0.76, 0.88, 0.98, 0.24),
	},
	"stage_shushan_waterfall": {
		"core_col": Color("#6ce4e0"),
		"core_energy": 0.42,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ffd99a"),
		"promenade_energy": 0.26,
		"refl_op": 0.28,
		"refl_tint": Color(0.70, 0.88, 0.90, 1.0),
		"overlay_mood": "westlake_mist",
		"adaptive_near_col": Color(0.46, 0.92, 0.90, 1.0),
		"adaptive_far_col": Color(0.94, 0.88, 0.68, 0.22),
	},
	"stage_shushan_snow_peak": {
		"core_col": Color("#9ee2ff"),
		"core_energy": 0.42,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ff9d52"),
		"promenade_energy": 0.38,
		"refl_op": 0.24,
		"refl_tint": Color(0.72, 0.84, 0.98, 1.0),
		"overlay_mood": "north_snow",
		"adaptive_near_col": Color(0.64, 0.88, 1.0, 1.0),
		"adaptive_far_col": Color(1.0, 0.68, 0.38, 0.26),
	},
	"stage_shushan_alchemy": {
		"core_col": Color("#ff9e72"),
		"core_energy": 0.46,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#c6a4f0"),
		"promenade_energy": 0.3,
		"refl_op": 0.18,
		"refl_tint": Color(0.88, 0.78, 0.74, 1.0),
		"overlay_mood": "sunset",
		"adaptive_near_col": Color(1.0, 0.68, 0.38, 1.0),
		"adaptive_far_col": Color(0.86, 0.74, 0.96, 0.24),
	},
	"stage_chengdu_brocade": {
		"core_col": Color("#f6a6c4"),
		"core_energy": 0.38,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ffd480"),
		"promenade_energy": 0.28,
		"refl_op": 0.15,
		"refl_tint": Color(0.88, 0.82, 0.82, 1.0),
		"overlay_mood": "sunny",
		"adaptive_near_col": Color(0.98, 0.72, 0.82, 1.0),
		"adaptive_far_col": Color(0.98, 0.86, 0.58, 0.22),
	},
	"stage_chengdu_wuhou": {
		"core_col": Color("#ffba70"),
		"core_energy": 0.4,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#8ad69a"),
		"promenade_energy": 0.28,
		"refl_op": 0.16,
		"refl_tint": Color(0.82, 0.78, 0.72, 1.0),
		"overlay_mood": "sunset",
		"adaptive_near_col": Color(0.98, 0.78, 0.46, 1.0),
		"adaptive_far_col": Color(0.64, 0.88, 0.68, 0.22),
	},
	"stage_chengdu_caotang": {
		"core_col": Color("#86eba4"),
		"core_energy": 0.36,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#f7e09a"),
		"promenade_energy": 0.24,
		"refl_op": 0.16,
		"refl_tint": Color(0.74, 0.88, 0.76, 1.0),
		"overlay_mood": "sunny",
		"adaptive_near_col": Color(0.56, 0.94, 0.70, 1.0),
		"adaptive_far_col": Color(0.96, 0.88, 0.60, 0.22),
	},
	"stage_chengdu_qingyang": {
		"core_col": Color("#ffd66b"),
		"core_energy": 0.44,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#92e0cc"),
		"promenade_energy": 0.3,
		"refl_op": 0.18,
		"refl_tint": Color(0.86, 0.84, 0.74, 1.0),
		"overlay_mood": "tianheng_clouds",
		"adaptive_near_col": Color(1.0, 0.84, 0.48, 1.0),
		"adaptive_far_col": Color(0.68, 0.92, 0.84, 0.24),
	},
	"stage_chengdu_xuetao": {
		"core_col": Color("#f6a6c4"),
		"core_energy": 0.42,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#74c2ff"),
		"promenade_energy": 0.34,
		"refl_op": 0.28,
		"refl_tint": Color(0.74, 0.80, 0.92, 1.0),
		"overlay_mood": "rain",
		"adaptive_near_col": Color(0.98, 0.72, 0.82, 1.0),
		"adaptive_far_col": Color(0.58, 0.84, 0.98, 0.26),
	},
	"stage_hangzhou_lotus_yard": {
		"core_col": Color("#f6b2c6"),
		"core_energy": 0.38,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#82e4ef"),
		"promenade_energy": 0.28,
		"refl_op": 0.26,
		"refl_tint": Color(0.76, 0.88, 0.90, 1.0),
		"overlay_mood": "westlake_mist",
		"adaptive_near_col": Color(0.98, 0.78, 0.86, 1.0),
		"adaptive_far_col": Color(0.56, 0.90, 0.94, 0.22),
	},
	"stage_hangzhou_autumn_moon": {
		"core_col": Color("#a8d8ff"),
		"core_energy": 0.44,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ffd482"),
		"promenade_energy": 0.32,
		"refl_op": 0.28,
		"refl_tint": Color(0.68, 0.82, 0.96, 1.0),
		"overlay_mood": "moon_wisps",
		"adaptive_near_col": Color(0.70, 0.88, 1.0, 1.0),
		"adaptive_far_col": Color(0.98, 0.82, 0.52, 0.24),
	},
	"stage_hangzhou_huagang": {
		"core_col": Color("#ffa876"),
		"core_energy": 0.42,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#7ae2d2"),
		"promenade_energy": 0.3,
		"refl_op": 0.24,
		"refl_tint": Color(0.84, 0.80, 0.76, 1.0),
		"overlay_mood": "autumn_leaves",
		"adaptive_near_col": Color(1.0, 0.72, 0.46, 1.0),
		"adaptive_far_col": Color(0.54, 0.90, 0.86, 0.24),
	},
	"stage_hangzhou_leifeng": {
		"core_col": Color("#ffd25a"),
		"core_energy": 0.46,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ff8b4a"),
		"promenade_energy": 0.38,
		"refl_op": 0.2,
		"refl_tint": Color(0.92, 0.78, 0.62, 1.0),
		"overlay_mood": "sunset",
		"adaptive_near_col": Color(1.0, 0.80, 0.42, 1.0),
		"adaptive_far_col": Color(1.0, 0.62, 0.36, 0.26),
	},
	"stage_hangzhou_three_pools": {
		"core_col": Color("#9ecbff"),
		"core_energy": 0.46,
		"core_cell": Vector2i(2, 2),
		"promenade_col": Color("#ffb860"),
		"promenade_energy": 0.38,
		"refl_op": 0.3,
		"refl_tint": Color(0.68, 0.80, 0.96, 1.0),
		"overlay_mood": "moon_wisps",
		"adaptive_near_col": Color(0.66, 0.86, 1.0, 1.0),
		"adaptive_far_col": Color(1.0, 0.78, 0.42, 0.26),
	},
}

const STAGE_LIVING_PLATE_PROFILES := {
	"stage_chengdu_wanli": {
		"water_rect": Vector4(0.46, 0.10, 1.0, 0.96),
		"water_strength": 0.72,
		"lantern_flicker": 0.85,
		"canopy_gobo": 0.25,
		"cas_sharp": 0.24,
		"arena_focus": 0.48,
		"haze_color": Color(0.56, 0.68, 0.80),
		"fg_sway": 0.22,
		"cloud_shadow": 0.28,
	},
	"stage_hangzhou_westlake": {
		"water_rect": Vector4(0.0, 0.34, 0.66, 0.96),
		"water_strength": 0.56,
		"water_red_weight": 0.98,
		"lantern_flicker": 0.25,
		"canopy_gobo": 0.42,
		"cas_sharp": 0.24,
		"arena_focus": 0.46,
		"haze_color": Color(0.76, 0.88, 0.92),
		"fg_sway": 0.72,
		"cloud_shadow": 0.68,
	},
	"stage_century_music_square": {
		"water_rect": Vector4(0.22, 0.22, 0.80, 0.56),
		"water_strength": 0.68,
		"lantern_flicker": 0.20,
		"canopy_gobo": 0.38,
		"cas_sharp": 0.24,
		"arena_focus": 0.36,
		"haze_color": Color(0.84, 0.92, 0.96),
		"fg_sway": 0.58,
		"cloud_shadow": 0.62,
	},
	"stage_tingyu_rain": {
		"water_rect": Vector4(0.14, 0.28, 0.88, 0.92),
		"water_strength": 0.36,
		"lantern_flicker": 0.78,
		"canopy_gobo": 0.28,
		"cas_sharp": 0.22,
		"arena_focus": 0.45,
		"haze_color": Color(0.58, 0.70, 0.80),
		"fg_sway": 0.65,
		"cloud_shadow": 0.22,
	},
	"stage_herb_valley": {
		"water_rect": Vector4(0.0, 0.20, 1.0, 0.88),
		"water_strength": 0.42,
		"lantern_flicker": 0.30,
		"canopy_gobo": 0.52,
		"cas_sharp": 0.22,
		"arena_focus": 0.42,
		"haze_color": Color(0.78, 0.88, 0.82),
		"fg_sway": 0.68,
		"cloud_shadow": 0.64,
	},
	"stage_pine_cliff": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.22,
		"canopy_gobo": 0.56,
		"cas_sharp": 0.24,
		"arena_focus": 0.44,
		"haze_color": Color(0.78, 0.86, 0.94),
		"fg_sway": 0.60,
		"cloud_shadow": 0.74,
	},
	"stage_bamboo_pavilion": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.24,
		"canopy_gobo": 0.62,
		"cas_sharp": 0.22,
		"arena_focus": 0.44,
		"haze_color": Color(0.74, 0.86, 0.78),
		"fg_sway": 0.78,
		"cloud_shadow": 0.58,
	},
	"stage_market_street": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.84,
		"canopy_gobo": 0.32,
		"cas_sharp": 0.24,
		"arena_focus": 0.48,
		"haze_color": Color(0.90, 0.74, 0.60),
		"fg_sway": 0.45,
		"cloud_shadow": 0.26,
	},
	"stage_wentian_altar": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.52,
		"canopy_gobo": 0.48,
		"cas_sharp": 0.24,
		"arena_focus": 0.46,
		"haze_color": Color(0.86, 0.74, 0.66),
		"fg_sway": 0.25,
		"cloud_shadow": 0.60,
	},
	"stage_cangxuan_altar": {
		"water_rect": Vector4(0.16, 0.34, 0.84, 0.88),
		"water_strength": 0.32,
		"lantern_flicker": 0.48,
		"canopy_gobo": 0.34,
		"cas_sharp": 0.24,
		"arena_focus": 0.50,
		"haze_color": Color(0.54, 0.64, 0.82),
		"fg_sway": 0.20,
		"cloud_shadow": 0.30,
	},
	"stage_qingcheng_gate": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.58,
		"canopy_gobo": 0.50,
		"cas_sharp": 0.24,
		"arena_focus": 0.45,
		"haze_color": Color(0.84, 0.74, 0.66),
		"fg_sway": 0.55,
		"cloud_shadow": 0.55,
	},
	"stage_autumn_arena": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.35,
		"canopy_gobo": 0.54,
		"cas_sharp": 0.24,
		"arena_focus": 0.42,
		"haze_color": Color(0.92, 0.80, 0.66),
		"fg_sway": 0.62,
		"cloud_shadow": 0.66,
	},
	"stage_tianheng_summit": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.62,
		"canopy_gobo": 0.52,
		"cas_sharp": 0.24,
		"arena_focus": 0.46,
		"haze_color": Color(0.90, 0.76, 0.62),
		"fg_sway": 0.35,
		"cloud_shadow": 0.78,
	},
	"stage_north_pass_snow": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.76,
		"canopy_gobo": 0.34,
		"cas_sharp": 0.24,
		"arena_focus": 0.48,
		"haze_color": Color(0.70, 0.80, 0.90),
		"fg_sway": 0.48,
		"cloud_shadow": 0.52,
	},
	"stage_shushan_cangjing": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.38,
		"canopy_gobo": 0.52,
		"cas_sharp": 0.24,
		"arena_focus": 0.42,
		"haze_color": Color(0.84, 0.88, 0.82),
		"fg_sway": 0.62,
		"cloud_shadow": 0.58,
	},
	"stage_shushan_jianzhong": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.34,
		"canopy_gobo": 0.44,
		"cas_sharp": 0.24,
		"arena_focus": 0.46,
		"haze_color": Color(0.88, 0.76, 0.64),
		"fg_sway": 0.38,
		"cloud_shadow": 0.72,
	},
	"stage_shushan_waterfall": {
		"water_rect": Vector4(0.0, 0.08, 1.0, 0.96),
		"water_strength": 0.66,
		"water_red_weight": 0.98,
		"lantern_flicker": 0.18,
		"canopy_gobo": 0.42,
		"cas_sharp": 0.24,
		"arena_focus": 0.44,
		"haze_color": Color(0.72, 0.88, 0.88),
		"fg_sway": 0.64,
		"cloud_shadow": 0.54,
	},
	"stage_shushan_snow_peak": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.72,
		"canopy_gobo": 0.28,
		"cas_sharp": 0.24,
		"arena_focus": 0.48,
		"haze_color": Color(0.58, 0.70, 0.88),
		"fg_sway": 0.4,
		"cloud_shadow": 0.42,
	},
	"stage_shushan_alchemy": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.76,
		"canopy_gobo": 0.4,
		"cas_sharp": 0.24,
		"arena_focus": 0.46,
		"haze_color": Color(0.90, 0.76, 0.66),
		"fg_sway": 0.44,
		"cloud_shadow": 0.5,
	},
	"stage_chengdu_brocade": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.4,
		"canopy_gobo": 0.5,
		"cas_sharp": 0.24,
		"arena_focus": 0.4,
		"haze_color": Color(0.92, 0.86, 0.80),
		"fg_sway": 0.6,
		"cloud_shadow": 0.54,
	},
	"stage_chengdu_wuhou": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.42,
		"canopy_gobo": 0.56,
		"cas_sharp": 0.24,
		"arena_focus": 0.44,
		"haze_color": Color(0.84, 0.76, 0.68),
		"fg_sway": 0.58,
		"cloud_shadow": 0.56,
	},
	"stage_chengdu_caotang": {
		"water_rect": Vector4(0.68, 0.38, 1.0, 0.96),
		"water_strength": 0.44,
		"water_red_weight": 0.98,
		"lantern_flicker": 0.24,
		"canopy_gobo": 0.62,
		"cas_sharp": 0.22,
		"arena_focus": 0.42,
		"haze_color": Color(0.76, 0.88, 0.78),
		"fg_sway": 0.76,
		"cloud_shadow": 0.56,
	},
	"stage_chengdu_qingyang": {
		"water_rect": Vector4(0.0, 0.0, 0.0, 0.0),
		"water_strength": 0.0,
		"lantern_flicker": 0.52,
		"canopy_gobo": 0.46,
		"cas_sharp": 0.24,
		"arena_focus": 0.44,
		"haze_color": Color(0.88, 0.82, 0.70),
		"fg_sway": 0.46,
		"cloud_shadow": 0.62,
	},
	"stage_chengdu_xuetao": {
		"water_rect": Vector4(0.58, 0.16, 1.0, 0.96),
		"water_strength": 0.68,
		"water_red_weight": 1.04,
		"lantern_flicker": 0.82,
		"canopy_gobo": 0.3,
		"cas_sharp": 0.24,
		"arena_focus": 0.48,
		"haze_color": Color(0.58, 0.66, 0.80),
		"fg_sway": 0.66,
		"cloud_shadow": 0.28,
	},
	"stage_hangzhou_lotus_yard": {
		"water_rect": Vector4(0.0, 0.16, 1.0, 0.96),
		"water_strength": 0.62,
		"water_red_weight": 0.98,
		"lantern_flicker": 0.28,
		"canopy_gobo": 0.44,
		"cas_sharp": 0.24,
		"arena_focus": 0.44,
		"haze_color": Color(0.78, 0.88, 0.88),
		"fg_sway": 0.68,
		"cloud_shadow": 0.62,
	},
	"stage_hangzhou_autumn_moon": {
		"water_rect": Vector4(0.0, 0.08, 1.0, 0.92),
		"water_strength": 0.66,
		"water_red_weight": 1.08,
		"lantern_flicker": 0.64,
		"canopy_gobo": 0.26,
		"cas_sharp": 0.24,
		"arena_focus": 0.48,
		"haze_color": Color(0.56, 0.68, 0.86),
		"fg_sway": 0.42,
		"cloud_shadow": 0.34,
	},
	"stage_hangzhou_huagang": {
		"water_rect": Vector4(0.0, 0.32, 0.56, 0.98),
		"water_strength": 0.56,
		"water_red_weight": 0.98,
		"lantern_flicker": 0.36,
		"canopy_gobo": 0.52,
		"cas_sharp": 0.24,
		"arena_focus": 0.42,
		"haze_color": Color(0.88, 0.80, 0.72),
		"fg_sway": 0.64,
		"cloud_shadow": 0.54,
	},
	"stage_hangzhou_leifeng": {
		"water_rect": Vector4(0.46, 0.16, 1.0, 0.72),
		"water_strength": 0.48,
		"water_red_weight": 0.98,
		"lantern_flicker": 0.54,
		"canopy_gobo": 0.44,
		"cas_sharp": 0.24,
		"arena_focus": 0.46,
		"haze_color": Color(0.94, 0.74, 0.58),
		"fg_sway": 0.48,
		"cloud_shadow": 0.66,
	},
	"stage_hangzhou_three_pools": {
		"water_rect": Vector4(0.0, 0.10, 1.0, 0.96),
		"water_strength": 0.7,
		"water_red_weight": 1.08,
		"lantern_flicker": 0.78,
		"canopy_gobo": 0.28,
		"cas_sharp": 0.24,
		"arena_focus": 0.48,
		"haze_color": Color(0.54, 0.66, 0.84),
		"fg_sway": 0.46,
		"cloud_shadow": 0.32,
	},
}

const STAGE_SPATIAL_LIGHT_ZONES := {
	"stage_chengdu_wanli": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ff9c4a"), "radius": 3.4, "energy": 0.56, "flicker": 0.90},
			{"cell": Vector2i(1, 0), "col": Color("#ffad5c"), "radius": 3.2, "energy": 0.48, "flicker": 0.85},
			{"cell": Vector2i(4, 2), "col": Color("#66c8e0"), "radius": 3.0, "energy": 0.34, "flicker": 0.15},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.4, "depth": 0.18},
		],
	},
	"stage_hangzhou_westlake": {
		"warm_lights": [
			{"cell": Vector2i(3, 1), "col": Color("#a8e6f0"), "radius": 3.4, "energy": 0.38, "flicker": 0.25},
			{"cell": Vector2i(0, 1), "col": Color("#ffd080"), "radius": 3.0, "energy": 0.44, "flicker": 0.35},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.4, "depth": 0.16},
			{"cell": Vector2i(4, 2), "radius": 2.2, "depth": 0.14},
		],
	},
	"stage_century_music_square": {
		"warm_lights": [
			{"cell": Vector2i(2, 2), "col": Color("#5ee8ff"), "radius": 3.0, "energy": 0.46, "flicker": 0.20},
			{"cell": Vector2i(0, 1), "col": Color("#ffd482"), "radius": 2.8, "energy": 0.38, "flicker": 0.25},
			{"cell": Vector2i(4, 1), "col": Color("#ffd482"), "radius": 2.8, "energy": 0.38, "flicker": 0.25},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.15},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.15},
		],
	},
	"stage_tingyu_rain": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ff9e48"), "radius": 3.2, "energy": 0.56, "flicker": 0.85},
			{"cell": Vector2i(0, 3), "col": Color("#ff9e48"), "radius": 3.0, "energy": 0.48, "flicker": 0.80},
			{"cell": Vector2i(3, 2), "col": Color("#76b4e6"), "radius": 3.2, "energy": 0.32, "flicker": 0.10},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 0), "radius": 2.3, "depth": 0.18},
			{"cell": Vector2i(4, 3), "radius": 2.2, "depth": 0.16},
		],
	},
	"stage_herb_valley": {
		"warm_lights": [
			{"cell": Vector2i(2, 2), "col": Color("#d8f5d6"), "radius": 3.2, "energy": 0.34, "flicker": 0.15},
			{"cell": Vector2i(0, 1), "col": Color("#ffc874"), "radius": 3.0, "energy": 0.44, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.4, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.4, "depth": 0.16},
		],
	},
	"stage_pine_cliff": {
		"warm_lights": [
			{"cell": Vector2i(3, 1), "col": Color("#ffe0a2"), "radius": 3.4, "energy": 0.38, "flicker": 0.10},
			{"cell": Vector2i(0, 2), "col": Color("#ffad58"), "radius": 2.9, "energy": 0.42, "flicker": 0.35},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.4, "depth": 0.18},
			{"cell": Vector2i(4, 3), "radius": 2.2, "depth": 0.14},
		],
	},
	"stage_bamboo_pavilion": {
		"warm_lights": [
			{"cell": Vector2i(2, 2), "col": Color("#e4f2be"), "radius": 3.0, "energy": 0.34, "flicker": 0.10},
			{"cell": Vector2i(0, 1), "col": Color("#ffc972"), "radius": 3.0, "energy": 0.42, "flicker": 0.35},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.18},
			{"cell": Vector2i(4, 1), "radius": 2.1, "depth": 0.15},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.18},
		],
	},
	"stage_market_street": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ff9a46"), "radius": 3.2, "energy": 0.54, "flicker": 0.95},
			{"cell": Vector2i(4, 1), "col": Color("#ff9a46"), "radius": 3.2, "energy": 0.52, "flicker": 0.90},
			{"cell": Vector2i(2, 0), "col": Color("#ffb866"), "radius": 3.0, "energy": 0.42, "flicker": 0.50},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.17},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.17},
		],
	},
	"stage_wentian_altar": {
		"warm_lights": [
			{"cell": Vector2i(1, 1), "col": Color("#ffa650"), "radius": 3.1, "energy": 0.52, "flicker": 0.65},
			{"cell": Vector2i(3, 1), "col": Color("#ffa650"), "radius": 3.1, "energy": 0.52, "flicker": 0.65},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_cangxuan_altar": {
		"warm_lights": [
			{"cell": Vector2i(2, 2), "col": Color("#66e8ff"), "radius": 3.1, "energy": 0.48, "flicker": 0.35},
			{"cell": Vector2i(0, 1), "col": Color("#ffd07a"), "radius": 2.8, "energy": 0.42, "flicker": 0.60},
			{"cell": Vector2i(4, 1), "col": Color("#ffd07a"), "radius": 2.8, "energy": 0.42, "flicker": 0.60},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_qingcheng_gate": {
		"warm_lights": [
			{"cell": Vector2i(1, 0), "col": Color("#ffaa56"), "radius": 3.2, "energy": 0.50, "flicker": 0.65},
			{"cell": Vector2i(3, 0), "col": Color("#ffaa56"), "radius": 3.2, "energy": 0.50, "flicker": 0.65},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.4, "depth": 0.17},
			{"cell": Vector2i(4, 3), "radius": 2.4, "depth": 0.17},
		],
	},
	"stage_autumn_arena": {
		"warm_lights": [
			{"cell": Vector2i(2, 2), "col": Color("#ffd278"), "radius": 3.3, "energy": 0.38, "flicker": 0.15},
			{"cell": Vector2i(0, 1), "col": Color("#ff9a52"), "radius": 2.9, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ff9a52"), "radius": 2.9, "energy": 0.44, "flicker": 0.45},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_tianheng_summit": {
		"warm_lights": [
			{"cell": Vector2i(3, 1), "col": Color("#ffcf74"), "radius": 3.4, "energy": 0.46, "flicker": 0.15},
			{"cell": Vector2i(2, 2), "col": Color("#ffcf74"), "radius": 3.0, "energy": 0.34, "flicker": 0.15},
			{"cell": Vector2i(0, 2), "col": Color("#ff9442"), "radius": 2.9, "energy": 0.48, "flicker": 0.70},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_north_pass_snow": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ff8b3d"), "radius": 3.3, "energy": 0.56, "flicker": 1.00},
			{"cell": Vector2i(4, 1), "col": Color("#ff8b3d"), "radius": 3.3, "energy": 0.56, "flicker": 1.00},
			{"cell": Vector2i(2, 2), "col": Color("#9cd8ff"), "radius": 3.2, "energy": 0.34, "flicker": 0.00},
		],
		"shade_zones": [
			{"cell": Vector2i(1, 0), "radius": 2.2, "depth": 0.14},
			{"cell": Vector2i(3, 0), "radius": 2.2, "depth": 0.14},
		],
	},
	"stage_shushan_cangjing": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_shushan_jianzhong": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ff9e52"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ff9e52"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_shushan_waterfall": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_shushan_snow_peak": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#9ad4ff"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#9ad4ff"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_shushan_alchemy": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ff9e52"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ff9e52"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_chengdu_brocade": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_chengdu_wuhou": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ff9e52"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ff9e52"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_chengdu_caotang": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_chengdu_qingyang": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_chengdu_xuetao": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_hangzhou_lotus_yard": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_hangzhou_autumn_moon": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#9ad4ff"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#9ad4ff"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_hangzhou_huagang": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ffd484"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_hangzhou_leifeng": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#ff9e52"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#ff9e52"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
	"stage_hangzhou_three_pools": {
		"warm_lights": [
			{"cell": Vector2i(0, 1), "col": Color("#9ad4ff"), "radius": 3.1, "energy": 0.44, "flicker": 0.45},
			{"cell": Vector2i(4, 1), "col": Color("#9ad4ff"), "radius": 3.1, "energy": 0.42, "flicker": 0.40},
		],
		"shade_zones": [
			{"cell": Vector2i(0, 3), "radius": 2.3, "depth": 0.16},
			{"cell": Vector2i(4, 3), "radius": 2.3, "depth": 0.16},
		],
	},
}

var scenic_stage_id: String = ""
var century_park_cd_enabled: bool = false
var century_park_weather_mood: String = "sunny"
var _has_explicit_park_weather_override: bool = false
var _century_park_lights_root: Node3D
var _fountain_core_omni: OmniLight3D
var _promenade_omni_l: OmniLight3D
var _promenade_omni_r: OmniLight3D
var _spotlight_overlay: ColorRect
var _spotlight_mat: ShaderMaterial
var _spotlight_timer: float = 0.0
var _spotlight_dur: float = 0.46
var _spotlight_world_pos: Vector3 = Vector3.ZERO
var _spotlight_peak: float = 0.0
var _combat_dof_timer: float = 0.0
var _combat_dof_dur: float = 0.46
var _combat_dof_peak: float = 0.0
var _ink_domain_timer: float = 0.0
var _ink_domain_dur: float = 0.92
var _ink_domain_peak: float = 0.0
var _ink_domain_col: Color = Color(0.45, 0.94, 0.86)
var _impact_flash_timer: float = 0.0
var _impact_flash_dur: float = 0.068
var _impact_flash_peak: float = 0.0
var _impact_uv: Vector2 = Vector2(0.5, 0.52)
var _water_ripple_timer: float = 0.0
var _water_ripple_dur: float = 0.65
var _water_ripple_uv: Vector2 = Vector2(0.5, 0.55)
var _lantern_blast_timer: float = 0.0
var _ground_light_timer: float = 0.0
var _ground_light_dur: float = 0.28
var _ground_light_peak: float = 0.0
var _ground_light_world_pos: Vector3 = Vector3.ZERO
var _ground_light_col: Color = Color(0.5, 0.9, 1.0)
var _active_fg_sway: float = 0.45
var _base_cloud_shadow: float = 0.0
var _active_cloud_shadow: float = 0.0
var _blast_wind_pos: float = 0.0
var _blast_wind_vel: float = 0.0
var _blast_wind_mag: float = 0.0
var _natural_gust: float = 0.0
var _mote_blast_offset_x: float = 0.0
var _century_park_plate_mat: ShaderMaterial
var _century_park_decals_root: Node3D
var _century_park_decals: Array[Dictionary] = []
var _battle_weather_overlay: Control
var _scenic_craft_root: Node3D
var _mechanism_beacons: Array[Dictionary] = []
var _scenic_time: float = 0.0
var _scenic_motes: Array[Dictionary] = []
var _ember_mats: Array[StandardMaterial3D] = []

static var _banner_wind_shader: Shader
static var _cp_decal_shader: Shader
static var _cp_plate_shader: Shader


static func catalog_entry(stage_id: String) -> Dictionary:
	for entry: Dictionary in STAGE_CATALOG:
		if str(entry.get("id", "")) == stage_id:
			return entry
	return STAGE_CATALOG[0]


static func terrain_spec(stage_id: String) -> Dictionary:
	if STAGE_TERRAIN_MECHANICS.has(stage_id):
		return (STAGE_TERRAIN_MECHANICS[stage_id] as Dictionary).duplicate(true)
	return (STAGE_TERRAIN_MECHANICS["stage_pine_cliff"] as Dictionary).duplicate(true)


func get_terrain_spec() -> Dictionary:
	if _battle != null and _battle.has_meta("scenic_terrain_override"):
		var ov: Variant = _battle.get_meta("scenic_terrain_override")
		if ov is Dictionary and not (ov as Dictionary).is_empty():
			return (ov as Dictionary).duplicate(true)
	return terrain_spec(_resolve_scenic_stage_id())


static func stage_id_for_battle(context_key: String) -> String:
	match context_key:
		"spar_pine_cliff", "spar_fellow_tinglan":
			return "stage_pine_cliff"
		"spar_market_brawl", "spar_chengdu_teahouse":
			return "stage_market_street"
		"spar_bamboo_duel", "spar_fellow_yunzhou", "spar_hangzhou_gushan", "pz_bamboo_combo":
			return "stage_bamboo_pavilion"
		"tourney_round_1", "pz_rain_knockback":
			return "stage_tingyu_rain"
		"tourney_round_2", "pz_autumn_drum", "ch3_round1_blade_sect":
			return "stage_autumn_arena"
		"tourney_round_3", "spar_rival_duel", "qingcheng", "tower_f2", "pz_qingcheng_shatter":
			return "stage_qingcheng_gate"
		"chengdu", "ch2_chengdu_arena", "ch2_chengdu_hongying_duet", "tower_f1", "spar_chengdu_bounty":
			return "stage_chengdu_wanli"
		"hangzhou", "ch2_hangzhou_pavilion", "ch2_hangzhou_chuxi_duet", "tower_f3", "ch3_round2_jiangnan_alliance", "spar_hangzhou_bounty":
			return "stage_hangzhou_westlake"
		"wentian", "spar_duo_masters", "spar_fellow_guantao", "spar_ngplus_sword_saint":
			return "stage_wentian_altar"
		"ch2_ancient_altar", "tower_f5", "pz_altar_endgame", "ch3_round3_grandmaster":
			return "stage_cangxuan_altar"
		"herb_valley", "ch2_ngplus_guantao", "tower_f4", "spar_fellow_xiaotang":
			return "stage_herb_valley"
		"ch2_tianheng_summit", "tianheng", "tower_f6":
			return "stage_tianheng_summit"
		"ch3_north_pass_finale", "north_pass", "tower_f7":
			return "stage_north_pass_snow"
		"spar_cangjing_pavilion":
			return "stage_shushan_cangjing"
		"spar_jianzhong_cliff":
			return "stage_shushan_jianzhong"
		"spar_waterfall_pool":
			return "stage_shushan_waterfall"
		"spar_snow_stargaze":
			return "stage_shushan_snow_peak"
		"spar_alchemy_court":
			return "stage_shushan_alchemy"
	return "stage_pine_cliff"


func _default_scenic_stage_id() -> String:
	return "stage_pine_cliff"


func _resolve_scenic_stage_id() -> String:
	if not scenic_stage_id.is_empty():
		return scenic_stage_id
	if has_meta("scenic_stage_id"):
		return str(get_meta("scenic_stage_id"))
	var p := get_parent()
	while p != null:
		if p.has_meta("scenic_stage_id"):
			return str(p.get_meta("scenic_stage_id"))
		p = p.get_parent()
	return _default_scenic_stage_id()


func _realism_arena_mode() -> String:
	return "custom_sanctuary"


func _should_use_default_courtyard_plate() -> bool:
	return false


func _set_painted_plate_orbited_fallback(orbited: bool) -> void:
	if _painted_plate_orbited_fallback == orbited:
		return
	_painted_plate_orbited_fallback = orbited
	if is_instance_valid(_painted_plate_rect):
		_painted_plate_rect.visible = not orbited
	_sync_painted_plate_fg_visibility(not orbited)
	if is_instance_valid(_scenic_craft_root):
		_scenic_craft_root.visible = orbited
	if _world != null:
		for ch in _world.get_children():
			if ch is WorldEnvironment and (ch as WorldEnvironment).environment != null:
				var env := (ch as WorldEnvironment).environment
				if orbited:
					env.background_mode = Environment.BG_SKY
				else:
					env.background_mode = Environment.BG_COLOR
					env.background_color = Color(0.0, 0.0, 0.0, 0.0)


func _apply_scenic_plate_or_clear(stage_id: String) -> void:
	var cfg: Dictionary = PAINTED_STAGE_PLATES.get(stage_id, {}) as Dictionary
	var plate_path := str(cfg.get("plate", ""))
	var has_plate := not plate_path.is_empty() and ResourceLoader.exists(plate_path)
	if has_plate:
		if is_instance_valid(_scenic_craft_root):
			_scenic_craft_root.visible = false
		install_painted_stage_plate(plate_path, cfg)
		if century_park_cd_enabled and is_instance_valid(_painted_plate_rect) and _century_park_plate_mat != null:
			_painted_plate_rect.material = _century_park_plate_mat
		_sync_fg_occluder_plate_uniforms()
	else:
		clear_painted_stage_plate()
		_default_cam_target = Vector3(0.15, 0.44, 0.15)
		_default_cam_yaw = 0.34
		_default_cam_pitch = 0.67
		_default_cam_size = 6.35
		_cam_rig_initialized = true
		reset_camera_view(true)
		if is_instance_valid(_scenic_craft_root):
			_scenic_craft_root.visible = true
	if _tactical_grid != null and _tactical_grid.has_method("set_environment_theme"):
		_tactical_grid.set_environment_theme(stage_id, has_plate)
	if has_method("style_barricade_prop_for_stage"):
		style_barricade_prop_for_stage(stage_id)
	_apply_stage_shadow_and_standee_profile()


func _ready() -> void:
	super._ready()
	var resolved_id := _resolve_scenic_stage_id()
	scenic_stage_id = resolved_id
	_hide_default_pine_courtyard_meshes()
	_build_scenic_stage(resolved_id)
	_apply_terrain_visuals(resolved_id)
	var meta := catalog_entry(resolved_id)
	set_courtyard_weather(str(meta.get("default_weather", "morning_clear")))
	_default_cam_size = 6.35
	_cam_size_goal = 6.35
	_cam_cur_size = 6.35
	_apply_camera_rig()
	_apply_scenic_plate_or_clear(resolved_id)
	set_century_park_cd_mode(true)


func switch_scenic_stage(next_stage_id: String) -> Dictionary:
	var meta := catalog_entry(next_stage_id)
	var valid_id := str(meta.get("id", "stage_pine_cliff"))
	if is_instance_valid(_scenic_craft_root):
		_scenic_craft_root.get_parent().remove_child(_scenic_craft_root)
		_scenic_craft_root.free()
		_scenic_craft_root = null
	_scenic_motes.clear()
	_ember_mats.clear()
	clear_century_park_battle_decals()
	_ink_domain_timer = 0.0
	_ink_domain_peak = 0.0
	_impact_flash_timer = 0.0
	_impact_flash_peak = 0.0
	_water_ripple_timer = 0.0
	_lantern_blast_timer = 0.0
	_has_explicit_park_weather_override = false
	century_park_weather_mood = "sunny"
	if _realism != null and _realism.has_method("reset_dynamic_scenic_lights_and_materials"):
		_realism.reset_dynamic_scenic_lights_and_materials()
	scenic_stage_id = valid_id
	set_meta("scenic_stage_id", valid_id)
	_build_scenic_stage(valid_id)
	_apply_terrain_visuals(valid_id)
	set_courtyard_weather(str(meta.get("default_weather", "morning_clear")))
	_apply_scenic_plate_or_clear(valid_id)
	set_century_park_cd_mode(true)
	scenic_stage_changed.emit(valid_id, meta)
	return meta


func _detect_century_park_cd_context() -> bool:
	return true


func set_century_park_cd_mode(enabled: bool) -> void:
	century_park_cd_enabled = enabled
	if _post_mat != null:
		_post_mat.set_shader_parameter("transparent_plate_clarity", 1.0 if enabled else 0.0)
	if _tactical_grid != null and _tactical_grid.has_method("set_century_park_inlay_mode"):
		_tactical_grid.call("set_century_park_inlay_mode", enabled)
	_rebuild_century_park_dynamic_lights()
	if enabled:
		_ensure_boost_spotlight_overlay()
		_ensure_century_park_plate_shader()
		_ensure_century_park_battle_decals_root()
		_ensure_century_park_battle_weather_overlay()
	else:
		if is_instance_valid(_painted_plate_rect):
			_painted_plate_rect.material = null
		if is_instance_valid(_battle_weather_overlay):
			_battle_weather_overlay.visible = false
	for idx: int in _standees:
		var st := _standees[idx]
		if is_instance_valid(st) and st.has_method("set_century_park_cd_enabled"):
			st.call("set_century_park_cd_enabled", enabled)
	if enabled:
		_sync_century_park_adaptive_standees()
		if _has_explicit_park_weather_override:
			set_century_park_weather_mood(century_park_weather_mood)
		else:
			_apply_stage_nextgen_profile(scenic_stage_id)


func is_nextgen_hd2d_pipeline_active() -> bool:
	return century_park_cd_enabled


static func get_stage_nextgen_profile(stage_id: String) -> Dictionary:
	return (STAGE_NEXTGEN_PROFILES.get(stage_id, STAGE_NEXTGEN_PROFILES["stage_pine_cliff"]) as Dictionary).duplicate()


func clear_century_park_battle_decals() -> void:
	for d: Dictionary in _century_park_decals:
		var dn := d.get("node", null) as Node3D
		if is_instance_valid(dn):
			dn.queue_free()
	_century_park_decals.clear()


func _apply_stage_nextgen_profile(stage_id: String) -> void:
	if not century_park_cd_enabled:
		return
	var prof := get_stage_nextgen_profile(stage_id)
	_ensure_century_park_plate_shader()
	_ensure_century_park_battle_weather_overlay()
	if _century_park_plate_mat != null:
		_century_park_plate_mat.set_shader_parameter("mood_tint", Vector3(1.0, 1.0, 1.0))
		_century_park_plate_mat.set_shader_parameter("sunset_warmth", 0.0)
		_century_park_plate_mat.set_shader_parameter("night_glow", 0.0)
		var lprof := (STAGE_LIVING_PLATE_PROFILES.get(stage_id, STAGE_LIVING_PLATE_PROFILES["stage_pine_cliff"]) as Dictionary)
		var hc: Color = lprof.get("haze_color", Color(0.75, 0.85, 0.92)) as Color
		_century_park_plate_mat.set_shader_parameter("water_rect", lprof.get("water_rect", Vector4.ZERO))
		_century_park_plate_mat.set_shader_parameter("water_strength", float(lprof.get("water_strength", 0.0)))
		_century_park_plate_mat.set_shader_parameter("water_red_weight", float(lprof.get("water_red_weight", 0.88)))
		_century_park_plate_mat.set_shader_parameter("lantern_flicker", float(lprof.get("lantern_flicker", 0.0)))
		_century_park_plate_mat.set_shader_parameter("canopy_gobo", float(lprof.get("canopy_gobo", 0.0)))
		var base_cas := float(lprof.get("cas_sharp", 0.24))
		var taps_cas := int(WuxiaSettingsStore.graphics_profile().get("shadow_taps", 12))
		var eff_cas := 0.0 if taps_cas <= 4 else (base_cas * 1.15 if taps_cas >= 12 else base_cas * 0.72)
		_century_park_plate_mat.set_shader_parameter("cas_sharp", eff_cas)
		_century_park_plate_mat.set_shader_parameter("ink_domain_strength", 0.0)
		_century_park_plate_mat.set_shader_parameter("impact_flash", 0.0)
		_century_park_plate_mat.set_shader_parameter("water_ripple_prog", 0.0)
		_century_park_plate_mat.set_shader_parameter("arena_focus", float(lprof.get("arena_focus", 0.42)))
		_century_park_plate_mat.set_shader_parameter("haze_color", Vector3(hc.r, hc.g, hc.b))
		_active_fg_sway = float(lprof.get("fg_sway", 0.45))
		_base_cloud_shadow = float(lprof.get("cloud_shadow", 0.45))
		_active_cloud_shadow = _effective_cloud_shadow_strength()
		_century_park_plate_mat.set_shader_parameter("cloud_shadow_strength", _active_cloud_shadow)
	_sync_fg_occluder_plate_uniforms()
	var refl_op := float(prof.get("refl_op", 0.16))
	var refl_tint: Color = prof.get("refl_tint", Color(0.76, 0.88, 0.94, 1.0)) as Color
	var refl_bounds: Vector4 = prof.get("refl_bounds", Vector4(-6.8, 6.8, -4.5, 4.5)) as Vector4
	for idx: int in _standees:
		var st := _standees[idx]
		if not is_instance_valid(st):
			continue
		if st.has_method("set_planar_reflection_style"):
			st.call("set_planar_reflection_style", refl_op, refl_tint)
		elif st.has_method("set_planar_reflection_opacity"):
			st.call("set_planar_reflection_opacity", refl_op)
		if st.has_method("set_reflection_bounds"):
			st.call("set_reflection_bounds", refl_bounds)
		if st.has_method("set_depth_clip_guard"):
			st.call("set_depth_clip_guard", 0.045)
	var overlay_mood := str(prof.get("overlay_mood", "sunny"))
	if is_instance_valid(_battle_weather_overlay):
		var w_ov := _battle_weather_overlay as _CenturyParkBattleWeatherDraw
		w_ov.weather_mood = overlay_mood
		w_ov.stage_id = scenic_stage_id
		w_ov.visible = w_ov.has_micro_ecology()
		w_ov.queue_redraw()


func get_century_park_weather_mood() -> String:
	return century_park_weather_mood


func get_combat_dof_strength() -> float:
	if _combat_dof_timer <= 0.0 or _combat_dof_dur <= 0.0:
		return 0.0
	return clampf(_combat_dof_timer / _combat_dof_dur, 0.0, 1.0) * _combat_dof_peak


func get_century_park_decal_count() -> int:
	var cnt := 0
	for d: Dictionary in _century_park_decals:
		if is_instance_valid(d.get("node", null)):
			cnt += 1
	return cnt


static func _eval_cloud_band_at_uv(p_uv: Vector2, t: float) -> float:
	var drift := t * 0.058
	var w1 := sin((p_uv.x * 3.1 + p_uv.y * 1.9) - drift * 1.25)
	var w2 := sin((p_uv.x * 1.7 - p_uv.y * 2.6) - drift * 0.85 + 1.4)
	var w3 := cos((p_uv.x * 4.8 + p_uv.y * 3.4) - drift * 1.75)
	var raw := w1 * 0.48 + w2 * 0.34 + w3 * 0.18
	var band := smoothstep(-0.18, 0.72, raw)
	return band * smoothstep(0.08, 0.36, p_uv.y)


func _effective_cloud_shadow_strength() -> float:
	var mult := 0.28 if century_park_weather_mood == "night" else (0.55 if century_park_weather_mood == "rain" else 1.0)
	return _base_cloud_shadow * mult


func _ensure_century_park_plate_shader() -> void:
	if _cp_plate_shader == null:
		_cp_plate_shader = Shader.new()
		_cp_plate_shader.code = """
shader_type canvas_item;
uniform vec3 mood_tint = vec3(1.0, 1.0, 1.0);
uniform float sunset_warmth : hint_range(0.0, 1.0) = 0.0;
uniform float night_glow : hint_range(0.0, 1.0) = 0.0;
uniform float combat_dof_blur : hint_range(0.0, 1.2) = 0.0;
uniform vec2 focus_uv = vec2(0.5, 0.55);

uniform float u_time = 0.0;
uniform float cas_sharp : hint_range(0.0, 0.6) = 0.24;
uniform vec4 water_rect = vec4(0.0, 0.0, 0.0, 0.0);
uniform float water_strength : hint_range(0.0, 1.2) = 0.0;
uniform float water_red_weight : hint_range(0.75, 1.25) = 0.88;
uniform float lantern_flicker : hint_range(0.0, 1.2) = 0.0;
uniform float canopy_gobo : hint_range(0.0, 1.0) = 0.0;
uniform float arena_focus : hint_range(0.0, 1.0) = 0.0;
uniform vec3 haze_color = vec3(0.75, 0.85, 0.92);
uniform vec2 spell_light_uv = vec2(0.5, 0.55);
uniform vec3 spell_light_col = vec3(0.5, 0.9, 1.0);
uniform float spell_light_energy = 0.0;
uniform float cloud_shadow_strength : hint_range(0.0, 1.0) = 0.0;
uniform float water_blast : hint_range(0.0, 1.5) = 0.0;
uniform float ink_domain_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec3 ink_domain_col = vec3(0.45, 0.94, 0.86);
uniform float impact_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec2 impact_uv = vec2(0.5, 0.52);
uniform vec2 water_ripple_uv = vec2(0.5, 0.55);
uniform float water_ripple_prog : hint_range(0.0, 1.5) = 0.0;

float _eval_cloud_band(vec2 p_uv, float t) {
	float drift = t * 0.058;
	float w1 = sin((p_uv.x * 3.1 + p_uv.y * 1.9) - drift * 1.25);
	float w2 = sin((p_uv.x * 1.7 - p_uv.y * 2.6) - drift * 0.85 + 1.4);
	float w3 = cos((p_uv.x * 4.8 + p_uv.y * 3.4) - drift * 1.75);
	return smoothstep(-0.18, 0.72, w1 * 0.48 + w2 * 0.34 + w3 * 0.18);
}

void fragment() {
	vec2 sample_uv = UV;
	float water_mask = 0.0;
	if (water_strength > 0.01 && water_rect.z > water_rect.x && water_rect.w > water_rect.y) {
		vec4 raw_w = texture(TEXTURE, UV);
		float w_lum = dot(raw_w.rgb, vec3(0.299, 0.587, 0.114));
		float cool_water = smoothstep(-0.04, 0.12, raw_w.b - raw_w.r * water_red_weight) * smoothstep(0.14, 0.72, w_lum);
		float rx = smoothstep(water_rect.x - 0.04, water_rect.x + 0.04, UV.x) * (1.0 - smoothstep(water_rect.z - 0.04, water_rect.z + 0.04, UV.x));
		float ry = smoothstep(water_rect.y - 0.04, water_rect.y + 0.04, UV.y) * (1.0 - smoothstep(water_rect.w - 0.04, water_rect.w + 0.04, UV.y));
		water_mask = cool_water * rx * ry * water_strength;
		if (water_mask > 0.01) {
			float w_wave1 = sin(UV.y * 82.0 - u_time * 2.1 + UV.x * 16.0);
			float w_wave2 = cos(UV.x * 58.0 + u_time * 1.5 - UV.y * 24.0);
			sample_uv = clamp(UV + vec2(w_wave1 * 0.0014, w_wave2 * 0.0007) * water_mask * (1.0 + water_blast * 0.95), vec2(0.001), vec2(0.999));
			if (water_ripple_prog > 0.005 && water_ripple_prog < 1.05) {
				vec2 d_wr = (UV - water_ripple_uv) * vec2(1.0, 2.2);
				float r_wr = length(d_wr);
				float target_r = water_ripple_prog * 0.24;
				float band_wr = exp(-pow((r_wr - target_r) / 0.022, 2.0)) * (1.0 - clamp(water_ripple_prog, 0.0, 1.0));
				vec2 dir_wr = (r_wr > 0.001) ? (d_wr / r_wr) : vec2(1.0, 0.0);
				sample_uv = clamp(sample_uv + dir_wr * (band_wr * 0.0085 * water_mask), vec2(0.001), vec2(0.999));
			}
		}
	}
	vec4 base = texture(TEXTURE, sample_uv);
	vec3 col = base.rgb;
	if (cas_sharp > 0.01 && combat_dof_blur < 0.05) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		vec3 n_avg = (
			texture(TEXTURE, sample_uv + vec2(px.x, 0.0)).rgb +
			texture(TEXTURE, sample_uv - vec2(px.x, 0.0)).rgb +
			texture(TEXTURE, sample_uv + vec2(0.0, px.y)).rgb +
			texture(TEXTURE, sample_uv - vec2(0.0, px.y)).rgb
		) * 0.25;
		vec3 delta_c = clamp(col - n_avg, vec3(-0.12), vec3(0.12));
		col = clamp(col + delta_c * cas_sharp, vec3(0.0), vec3(1.0));
	}
	if (combat_dof_blur > 0.01) {
		float dist = distance(UV * vec2(1.45, 1.0), focus_uv * vec2(1.45, 1.0));
		float blur_k = smoothstep(0.16, 0.54, dist) * clamp(combat_dof_blur, 0.0, 1.0);
		if (blur_k > 0.01) {
			vec2 r = TEXTURE_PIXEL_SIZE * (3.2 * blur_k);
			vec3 acc = col * 2.0;
			acc += texture(TEXTURE, sample_uv + vec2(r.x, 0.0)).rgb;
			acc += texture(TEXTURE, sample_uv - vec2(r.x, 0.0)).rgb;
			acc += texture(TEXTURE, sample_uv + vec2(0.0, r.y)).rgb;
			acc += texture(TEXTURE, sample_uv - vec2(0.0, r.y)).rgb;
			acc += texture(TEXTURE, sample_uv + r * 0.72).rgb;
			acc += texture(TEXTURE, sample_uv - r * 0.72).rgb;
			acc += texture(TEXTURE, sample_uv + vec2(-r.x, r.y) * 0.72).rgb;
			acc += texture(TEXTURE, sample_uv + vec2(r.x, -r.y) * 0.72).rgb;
			col = mix(col, acc / 10.0, clamp(blur_k * 0.85, 0.0, 0.90));
		}
	}
	if (water_mask > 0.01) {
		// Organic anisotropic horizontal silk-water caustics (ZERO periodic polka-dot grid artifacts!)
		float mist_fade = smoothstep(0.28, 0.50, UV.y);
		float n_a = sin(UV.y * 124.0 - u_time * 1.65 + sin(UV.x * 13.0 + u_time * 0.55) * 2.4);
		float n_b = cos(UV.y * 78.0 + u_time * 1.15 - cos(UV.x * 9.0 - u_time * 0.42) * 2.1);
		float silk_wave = smoothstep(0.35, 0.96, n_a * 0.58 + n_b * 0.42);
		float fine_streak = smoothstep(0.68, 0.98, sin(UV.y * 230.0 - u_time * 2.3 + sin(UV.x * 21.0 - UV.y * 18.0) * 1.8));
		float warm_w = clamp(sunset_warmth + night_glow * 0.8 + lantern_flicker * 0.55, 0.0, 1.0);
		vec3 spark_col = mix(vec3(0.80, 0.94, 0.98), vec3(1.0, 0.86, 0.54), warm_w);
		float crest = 0.0;
		if (water_ripple_prog > 0.005 && water_ripple_prog < 1.05) {
			float r_wr2 = length((UV - water_ripple_uv) * vec2(1.0, 2.2));
			crest = exp(-pow((r_wr2 - water_ripple_prog * 0.24) / 0.014, 2.0)) * (1.0 - clamp(water_ripple_prog, 0.0, 1.0)) * 0.34;
		}
		col += spark_col * ((silk_wave * 0.075 + fine_streak * 0.085 * (1.0 + water_blast * 0.45)) * mist_fade + crest) * water_mask;
	}
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	if (lantern_flicker > 0.01) {
		float warm_lamp = step(col.b * 1.24, col.r) * step(col.g * 1.02, col.r) * smoothstep(0.40, 0.78, lum);
		float flk = (sin(u_time * 5.3 + UV.x * 19.0) * 0.6 + sin(u_time * 11.7 - UV.y * 13.0) * 0.4) * 0.11 * lantern_flicker;
		col *= (1.0 + warm_lamp * flk);
		// Warm wet-flagstone lantern halation pool in evening/rainy town plates (e.g. Chengdu Wanli Bridge)
		float wet_pool = warm_lamp * smoothstep(0.44, 0.92, UV.y) * 0.12 * lantern_flicker;
		col += vec3(1.0, 0.62, 0.24) * wet_pool;
	}
	if (canopy_gobo > 0.01) {
		float floor_m = smoothstep(0.24, 0.48, UV.y);
		float g_wave = sin(UV.x * 14.0 - u_time * 0.45 + UV.y * 8.0) * 0.55 + cos(UV.x * 9.0 + UV.y * 15.0 + u_time * 0.32) * 0.45;
		col *= (1.0 + g_wave * 0.045 * canopy_gobo * floor_m);
	}
	vec3 out_col = col * mood_tint;
	if (sunset_warmth > 0.01) {
		float sky_w = (1.0 - smoothstep(0.15, 0.65, UV.y)) * sunset_warmth;
		out_col = mix(out_col, out_col * vec3(1.10, 0.92, 0.76) + vec3(0.06, 0.02, 0.0), sky_w * 0.65);
	}
	if (night_glow > 0.01) {
		float city_band = smoothstep(0.06, 0.22, UV.y) * (1.0 - smoothstep(0.32, 0.50, UV.y));
		float bright_pts = smoothstep(0.58, 0.90, lum);
		float glow_mask = bright_pts * mix(0.24, 1.0, city_band) * night_glow;
		out_col += vec3(1.0, 0.78, 0.34) * glow_mask * 0.62;
	}
	if (arena_focus > 0.01) {
		float sky_haze = (1.0 - smoothstep(0.05, 0.36, UV.y)) * 0.11 * arena_focus;
		out_col = mix(out_col, haze_color * mood_tint, sky_haze);
		float perim = distance(UV * vec2(1.25, 1.0), vec2(0.50 * 1.25, 0.56));
		float edge_dim = smoothstep(0.38, 0.85, perim) * 0.10 * arena_focus;
		out_col *= (1.0 - edge_dim);
	}
	if (cloud_shadow_strength > 0.01) {
		float c_band = _eval_cloud_band(sample_uv, u_time) * cloud_shadow_strength * smoothstep(0.08, 0.36, sample_uv.y);
		out_col *= mix(vec3(1.0), vec3(0.82, 0.87, 0.96), c_band * 0.78);
	}
	if (spell_light_energy > 0.005) {
		vec2 d_sp = (UV - spell_light_uv) * vec2(1.0, 1.65);
		float falloff = exp(-dot(d_sp, d_sp) * 32.0);
		out_col += spell_light_col * (falloff * spell_light_energy * 0.55) * (0.30 + 0.70 * out_col);
	}
	if (ink_domain_strength > 0.005) {
		float d_lum = dot(out_col, vec3(0.299, 0.587, 0.114));
		vec3 ink_wash = mix(vec3(0.07, 0.09, 0.11), vec3(0.88, 0.84, 0.76), smoothstep(0.06, 0.90, d_lum));
		out_col = mix(out_col, ink_wash, 0.74 * ink_domain_strength);
		float perim_d = distance(UV * vec2(1.35, 1.0), focus_uv * vec2(1.35, 1.0));
		out_col *= (1.0 - smoothstep(0.18, 0.72, perim_d) * 0.26 * ink_domain_strength);
		out_col += ink_domain_col * (exp(-perim_d * perim_d * 9.0) * 0.14 * ink_domain_strength);
	}
	if (impact_flash > 0.005) {
		vec2 d_im = (UV - impact_uv) * vec2(1.35, 1.0);
		float ang_im = atan(d_im.y, d_im.x);
		float rays = smoothstep(0.55, 0.96, abs(sin(ang_im * 26.0))) * smoothstep(0.06, 0.42, length(d_im));
		float f_lum = dot(out_col, vec3(0.299, 0.587, 0.114));
		vec3 stark = mix(vec3(0.04, 0.05, 0.07), vec3(0.98, 0.95, 0.88), clamp(smoothstep(0.24, 0.72, f_lum) + rays * 0.45, 0.0, 1.0));
		out_col = mix(out_col, stark, clamp(impact_flash * 0.68, 0.0, 0.68));
	}
	COLOR = vec4(clamp(out_col, vec3(0.0), vec3(1.15)), base.a);
}
"""
	if _century_park_plate_mat == null:
		_century_park_plate_mat = ShaderMaterial.new()
		_century_park_plate_mat.shader = _cp_plate_shader
	if century_park_cd_enabled and is_instance_valid(_painted_plate_rect):
		_painted_plate_rect.material = _century_park_plate_mat


func _ensure_century_park_battle_decals_root() -> void:
	if _world == null or is_instance_valid(_century_park_decals_root):
		return
	_century_park_decals_root = Node3D.new()
	_century_park_decals_root.name = "CenturyParkBattleDecals"
	_world.add_child(_century_park_decals_root)


func _ensure_century_park_battle_weather_overlay() -> void:
	if is_instance_valid(_battle_weather_overlay):
		return
	_battle_weather_overlay = _CenturyParkBattleWeatherDraw.new()
	_battle_weather_overlay.name = "CenturyParkBattleWeatherOverlay"
	_battle_weather_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_battle_weather_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_battle_weather_overlay.z_index = 1
	add_child(_battle_weather_overlay)


func set_century_park_weather_mood(mood_id: String) -> void:
	var valid := mood_id if mood_id in ["sunny", "sunset", "rain", "night"] else "sunny"
	century_park_weather_mood = valid
	_has_explicit_park_weather_override = true
	if not century_park_cd_enabled:
		return
	_ensure_century_park_plate_shader()
	_ensure_century_park_battle_weather_overlay()
	var m_tint := Vector3(1.0, 1.0, 1.0)
	var sun_w := 0.0
	var night_g := 0.0
	var refl_op := 0.16
	var st_env := Color(0.97, 0.98, 0.95, 1.0)
	var st_rim := Color(0.95, 0.98, 0.88, 0.28)
	var st_wet := 0.10
	match valid:
		"sunset":
			m_tint = Vector3(1.06, 0.88, 0.72)
			sun_w = 1.0
			refl_op = 0.19
			st_env = Color(1.05, 0.88, 0.76, 1.0)
			st_rim = Color(1.0, 0.68, 0.24, 0.56)
		"rain":
			m_tint = Vector3(0.84, 0.91, 0.98)
			refl_op = 0.30
			st_env = Color(0.86, 0.92, 1.0, 1.0)
			st_rim = Color(0.76, 0.94, 1.0, 0.42)
			st_wet = 0.58
		"night":
			m_tint = Vector3(0.46, 0.55, 0.78)
			night_g = 1.0
			refl_op = 0.23
			st_env = Color(0.68, 0.76, 0.96, 1.0)
			st_rim = Color(0.86, 0.80, 0.52, 0.44)
			st_wet = 0.24
	_active_cloud_shadow = _effective_cloud_shadow_strength()
	_cur_plate_mood_tint = m_tint
	if _century_park_plate_mat != null:
		_century_park_plate_mat.set_shader_parameter("mood_tint", m_tint)
		_century_park_plate_mat.set_shader_parameter("sunset_warmth", sun_w)
		_century_park_plate_mat.set_shader_parameter("night_glow", night_g)
		_century_park_plate_mat.set_shader_parameter("cloud_shadow_strength", _active_cloud_shadow)
	_sync_fg_occluder_plate_uniforms()
	if is_instance_valid(_promenade_omni_l):
		_promenade_omni_l.light_energy = 0.86 if valid == "night" else (0.55 if valid == "sunset" else 0.22)
	if is_instance_valid(_promenade_omni_r):
		_promenade_omni_r.light_energy = 0.86 if valid == "night" else (0.55 if valid == "sunset" else 0.22)
	for idx: int in _standees:
		var st := _standees[idx]
		if not is_instance_valid(st):
			continue
		st.set_weather_lighting(st_env, st_rim, st_wet, _cur_shadow_dir, _cur_shadow_opacity)
		if st.has_method("set_planar_reflection_opacity"):
			st.call("set_planar_reflection_opacity", refl_op)
	_apply_stage_shadow_and_standee_profile()
	if is_instance_valid(_battle_weather_overlay):
		var w_ov_m := _battle_weather_overlay as _CenturyParkBattleWeatherDraw
		w_ov_m.weather_mood = valid
		w_ov_m.stage_id = scenic_stage_id
		w_ov_m.visible = w_ov_m.has_micro_ecology()
		w_ov_m.queue_redraw()


func _sync_fg_occluder_plate_uniforms() -> void:
	if _painted_plate_fg_mat == null:
		return
	if _century_park_plate_mat != null and century_park_cd_enabled:
		for p_name: String in ["mood_tint", "sunset_warmth", "night_glow", "combat_dof_blur", "focus_uv", "u_time", "lantern_flicker", "arena_focus", "haze_color", "cloud_shadow_strength", "spell_light_uv", "spell_light_col", "spell_light_energy", "ink_domain_strength", "ink_domain_col", "impact_flash", "impact_uv"]:
			_painted_plate_fg_mat.set_shader_parameter(p_name, _century_park_plate_mat.get_shader_parameter(p_name))
		_painted_plate_fg_mat.set_shader_parameter("fg_sway_strength", _active_fg_sway)
		_painted_plate_fg_mat.set_shader_parameter("blast_wind_x", _blast_wind_pos)
	else:
		_painted_plate_fg_mat.set_shader_parameter("mood_tint", Vector3(1.0, 1.0, 1.0))
		_painted_plate_fg_mat.set_shader_parameter("sunset_warmth", 0.0)
		_painted_plate_fg_mat.set_shader_parameter("night_glow", 0.0)
		_painted_plate_fg_mat.set_shader_parameter("combat_dof_blur", 0.0)
		_painted_plate_fg_mat.set_shader_parameter("fg_sway_strength", 0.0)
		_painted_plate_fg_mat.set_shader_parameter("blast_wind_x", 0.0)
		_painted_plate_fg_mat.set_shader_parameter("lantern_flicker", 0.0)
		_painted_plate_fg_mat.set_shader_parameter("arena_focus", 0.0)
		_painted_plate_fg_mat.set_shader_parameter("cloud_shadow_strength", 0.0)
		_painted_plate_fg_mat.set_shader_parameter("spell_light_energy", 0.0)
		_painted_plate_fg_mat.set_shader_parameter("ink_domain_strength", 0.0)
		_painted_plate_fg_mat.set_shader_parameter("impact_flash", 0.0)


func pulse_combat_wind_blast(world_pos: Vector3, dir_x := 0.0, strength := 0.9, _duration := 0.45) -> void:
	var s_dir := signf(dir_x) if absf(dir_x) > 0.05 else (-1.0 if world_pos.x > 0.2 else 1.0)
	var eff_s := clampf(strength, 0.2, 1.5)
	_blast_wind_vel = clampf(_blast_wind_vel + s_dir * eff_s * 12.5, -22.0, 22.0)
	_blast_wind_mag = clampf(maxf(_blast_wind_mag, eff_s), 0.0, 1.5)
	for idx: int in _standees:
		var st := _standees[idx]
		if not is_instance_valid(st):
			continue
		var gp := (st as Node3D).global_position
		var dx := gp.x - world_pos.x
		var out_s := signf(dx) if absf(dx) > 0.12 else s_dir
		var dist := Vector2(dx, gp.z - world_pos.z).length()
		var fall := clampf(1.0 - dist / 6.5, 0.25, 1.0)
		if st.has_method("nudge_wind_impulse"):
			st.call("nudge_wind_impulse", out_s * eff_s * 4.4 * fall)


func pulse_world_qi_impulse(world_pos: Vector3, dir_xz := Vector2.RIGHT, strength := 0.9) -> void:
	if not century_park_cd_enabled:
		return
	var eff_s := clampf(strength, 0.2, 1.5)
	pulse_combat_wind_blast(world_pos, dir_xz.x, eff_s)
	_lantern_blast_timer = maxf(_lantern_blast_timer, 0.55)
	var uv_p := _project_world_to_plate_uv(Vector3(world_pos.x, 0.02, world_pos.z))
	_water_ripple_uv = uv_p
	_water_ripple_timer = _water_ripple_dur
	if _century_park_plate_mat != null:
		_century_park_plate_mat.set_shader_parameter("water_ripple_uv", _water_ripple_uv)
		_century_park_plate_mat.set_shader_parameter("water_ripple_prog", 0.01)
	if int(WuxiaSettingsStore.graphics_profile().get("shadow_taps", 12)) > 4 and is_instance_valid(_battle_weather_overlay):
		var w_ov := _battle_weather_overlay as _CenturyParkBattleWeatherDraw
		var scr_pt := _unproject_to_stage(world_pos + Vector3(0.0, 0.65, 0.0))
		var d2 := dir_xz.normalized() if dir_xz.length_squared() > 0.001 else Vector2.RIGHT
		w_ov.spawn_qi_burst(scr_pt, d2, scenic_stage_id, century_park_weather_mood, eff_s)


func trigger_ink_domain_shift(world_pos: Vector3, accent_col: Color, duration := 0.92, strength := 0.88) -> void:
	if not century_park_cd_enabled:
		return
	if int(WuxiaSettingsStore.graphics_profile().get("shadow_taps", 12)) <= 4:
		return
	_ensure_century_park_plate_shader()
	_ink_domain_dur = maxf(0.28, duration)
	_ink_domain_timer = _ink_domain_dur
	_ink_domain_peak = clampf(strength, 0.0, 1.0)
	_ink_domain_col = accent_col
	var uv_p := _project_world_to_plate_uv(world_pos + Vector3(0.0, 0.65, 0.0))
	if _century_park_plate_mat != null:
		_century_park_plate_mat.set_shader_parameter("focus_uv", uv_p)
		_century_park_plate_mat.set_shader_parameter("ink_domain_col", Vector3(accent_col.r, accent_col.g, accent_col.b))
		_century_park_plate_mat.set_shader_parameter("ink_domain_strength", _ink_domain_peak)
	if _post_mat != null:
		_post_mat.set_shader_parameter("ink_domain_accent", Vector3(accent_col.r, accent_col.g, accent_col.b))
		_post_mat.set_shader_parameter("ink_domain_strength", _ink_domain_peak)
	_sync_fg_occluder_plate_uniforms()


func trigger_wuxia_impact_frame(world_pos: Vector3, accent_col: Color, strength := 0.85) -> void:
	if not century_park_cd_enabled:
		return
	if int(WuxiaSettingsStore.graphics_profile().get("shadow_taps", 12)) <= 4:
		return
	_ensure_century_park_plate_shader()
	_impact_flash_dur = 0.068
	_impact_flash_timer = _impact_flash_dur
	_impact_flash_peak = clampf(strength, 0.0, 1.0)
	_impact_uv = _project_world_to_plate_uv(world_pos + Vector3(0.0, 0.72, 0.0))
	if _century_park_plate_mat != null:
		_century_park_plate_mat.set_shader_parameter("impact_uv", _impact_uv)
		_century_park_plate_mat.set_shader_parameter("impact_flash", _impact_flash_peak)
	if _post_mat != null:
		_post_mat.set_shader_parameter("impact_uv", _impact_uv)
		_post_mat.set_shader_parameter("impact_flash", _impact_flash_peak)
		_post_mat.set_shader_parameter("ink_domain_accent", Vector3(accent_col.r, accent_col.g, accent_col.b))
	_sync_fg_occluder_plate_uniforms()


func _project_world_to_plate_uv(world_pos: Vector3) -> Vector2:
	if not _painted_plate_mode or not is_instance_valid(_painted_plate_rect) or _painted_plate_rect.texture == null or _camera == null:
		return Vector2(0.5, 0.55)
	var ctrl_pt := _unproject_to_stage(world_pos)
	return ForegroundOcc.control_pt_to_covered_uv(
		ctrl_pt,
		_painted_plate_rect.position,
		_painted_plate_rect.size,
		_painted_plate_rect.pivot_offset,
		_painted_plate_rect.scale,
		_painted_plate_rect.texture.get_size(),
		_painted_plate_rect.stretch_mode
	)


func pulse_painted_ground_light(world_pos: Vector3, col: Color, peak_energy := 1.0, duration := 0.28) -> void:
	if not century_park_cd_enabled or not _painted_plate_mode:
		return
	_ensure_century_park_plate_shader()
	_ground_light_world_pos = Vector3(world_pos.x, 0.02, world_pos.z)
	_ground_light_col = col
	_ground_light_peak = clampf(peak_energy * 0.55, 0.15, 1.15)
	_ground_light_dur = maxf(0.12, duration)
	_ground_light_timer = _ground_light_dur
	var uv_p := _project_world_to_plate_uv(_ground_light_world_pos)
	if _century_park_plate_mat != null:
		_century_park_plate_mat.set_shader_parameter("spell_light_uv", uv_p)
		_century_park_plate_mat.set_shader_parameter("spell_light_col", Vector3(col.r, col.g, col.b))
		_century_park_plate_mat.set_shader_parameter("spell_light_energy", _ground_light_peak)
	_sync_fg_occluder_plate_uniforms()


func spawn_century_park_battle_decal(world_pos: Vector3, decal_kind: String, accent_col: Color, dir_xz := Vector2.RIGHT) -> void:
	if not century_park_cd_enabled or _world == null:
		return
	_ensure_century_park_battle_decals_root()
	if not is_instance_valid(_century_park_decals_root):
		return
	if _cp_decal_shader == null:
		_cp_decal_shader = Shader.new()
		_cp_decal_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 accent_col : source_color = vec4(0.45, 0.94, 0.86, 1.0);
uniform int kind_mode = 0;
uniform float opacity : hint_range(0.0, 1.0) = 0.85;

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float r = length(p);
	if (r > 1.0) { discard; }
	float a = 0.0;
	vec3 col = vec3(0.12, 0.14, 0.16);
	if (kind_mode == 0) {
		// Sword calligraphy slash scar
		float line_m = exp(-abs(p.y - sin(p.x * 2.2) * 0.14) * 18.0) * smoothstep(0.95, 0.15, abs(p.x));
		float qi_m = exp(-abs(p.y - sin(p.x * 2.2) * 0.14) * 42.0) * smoothstep(0.85, 0.10, abs(p.x));
		col = mix(vec3(0.09, 0.11, 0.13), accent_col.rgb, qi_m * 0.75);
		a = line_m * 0.56 + qi_m * 0.24;
	} else if (kind_mode == 1) {
		// Scorch ink wash + warm ember flecks
		float wash = exp(-r * 2.6) * 0.42;
		float fleck = smoothstep(0.86, 0.96, sin(p.x * 24.0) * cos(p.y * 24.0)) * (1.0 - smoothstep(0.35, 0.95, r));
		col = mix(vec3(0.14, 0.11, 0.09), accent_col.rgb * 1.15, fleck);
		a = wash * 0.72 + fleck * 0.55;
	} else if (kind_mode == 2) {
		// Lotus/frost ripples & scattered petal silhouettes
		float ang = atan(p.y, p.x);
		float ring1 = smoothstep(0.055, 0.0, abs(r - 0.66)) * 0.45;
		float ring2 = smoothstep(0.045, 0.0, abs(r - 0.40)) * 0.35;
		float petals = smoothstep(0.70, 0.95, sin(ang * 5.0 + r * 4.0)) * exp(-abs(r - 0.54) * 9.0) * 0.52;
		col = mix(accent_col.rgb, vec3(0.96, 0.76, 0.84), petals);
		a = ring1 + ring2 + petals;
	} else {
		// Heavy impact crater hairline cracks
		float ang = atan(p.y, p.x);
		float ring = smoothstep(0.05, 0.0, abs(r - 0.55)) * 0.50;
		float cracks = smoothstep(0.90, 0.98, abs(sin(ang * 3.0 + r * 2.2))) * smoothstep(0.12, 0.35, r) * (1.0 - smoothstep(0.65, 0.95, r));
		col = mix(vec3(0.10, 0.11, 0.13), accent_col.rgb * 0.8, 0.22);
		a = ring + cracks * 0.62;
	}
	if (a < 0.02) { discard; }
	ALBEDO = col;
	ALPHA = clamp(a * opacity, 0.0, 0.76);
}
"""
	while _century_park_decals.size() >= 24:
		var old_d := _century_park_decals.pop_front() as Dictionary
		var old_n := old_d.get("node", null) as Node3D
		if is_instance_valid(old_n):
			old_n.queue_free()

	var pm := PlaneMesh.new()
	pm.size = Vector2(1.12, 1.12)
	var d_mat := ShaderMaterial.new()
	d_mat.shader = _cp_decal_shader
	var k_mode := 0
	if decal_kind == "scorch_ember":
		k_mode = 1
	elif decal_kind == "lotus_frost":
		k_mode = 2
	elif decal_kind == "impact_crater":
		k_mode = 3
	d_mat.set_shader_parameter("kind_mode", k_mode)
	d_mat.set_shader_parameter("accent_col", accent_col)
	d_mat.set_shader_parameter("opacity", 0.85)
	d_mat.render_priority = -3

	var mi := MeshInstance3D.new()
	mi.name = "ParkBattleDecal_%d" % _century_park_decals.size()
	mi.mesh = pm
	mi.material_override = d_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(world_pos.x, 0.019, world_pos.z)
	if dir_xz.length_squared() > 0.001:
		mi.rotation.y = -atan2(dir_xz.y, dir_xz.x)
	_century_park_decals_root.add_child(mi)
	_century_park_decals.append({"node": mi, "mat": d_mat, "ttl": 180.0})


func _ensure_boost_spotlight_overlay() -> void:
	if is_instance_valid(_spotlight_overlay):
		return
	var sp_sh := Shader.new()
	sp_sh.code = """
shader_type canvas_item;
uniform vec2 focus_uv = vec2(0.5, 0.5);
uniform float strength = 0.0;
uniform vec4 accent_col : source_color = vec4(0.5, 0.95, 1.0, 1.0);
void fragment() {
	float d = distance(UV * vec2(1.45, 1.0), focus_uv * vec2(1.45, 1.0));
	float edge_fade = smoothstep(0.0, 0.16, UV.x) * smoothstep(1.0, 0.84, UV.x) * smoothstep(0.0, 0.16, UV.y) * smoothstep(1.0, 0.84, UV.y);
	float dim_a = smoothstep(0.20, 0.70, d) * 0.11 * strength * edge_fade;
	float ring_a = smoothstep(0.08, 0.0, abs(d - 0.24)) * 0.07 * strength * edge_fade;
	vec3 col = mix(vec3(0.05, 0.08, 0.14), accent_col.rgb, ring_a / max(0.001, dim_a + ring_a));
	COLOR = vec4(col, clamp(dim_a + ring_a, 0.0, 0.18));
}
"""
	_spotlight_mat = ShaderMaterial.new()
	_spotlight_mat.shader = sp_sh
	_spotlight_overlay = ColorRect.new()
	_spotlight_overlay.name = "CenturyParkSpotlightOverlay"
	_spotlight_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_spotlight_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spotlight_overlay.z_index = 2
	_spotlight_overlay.material = _spotlight_mat
	_spotlight_overlay.visible = false
	add_child(_spotlight_overlay)


func trigger_boost_spotlight(world_pos: Vector3, accent_col: Color, duration := 0.46, intensity := 1.0) -> void:
	if not century_park_cd_enabled:
		return
	_ensure_boost_spotlight_overlay()
	_ensure_century_park_plate_shader()
	_spotlight_world_pos = world_pos
	_spotlight_dur = maxf(0.12, duration)
	_spotlight_timer = _spotlight_dur
	_spotlight_peak = clampf(intensity, 0.0, 1.2)
	_combat_dof_dur = _spotlight_dur
	_combat_dof_timer = _combat_dof_dur
	_combat_dof_peak = clampf(intensity, 0.0, 1.0)
	_pulse_cinematic_camera(world_pos, lerpf(0.93, 0.87, _combat_dof_peak), maxf(0.16, _spotlight_dur * 0.50))
	if _spotlight_mat != null:
		_spotlight_mat.set_shader_parameter("accent_col", accent_col)
		_spotlight_mat.set_shader_parameter("strength", _spotlight_peak)
	if _century_park_plate_mat != null:
		_century_park_plate_mat.set_shader_parameter("combat_dof_blur", _combat_dof_peak)
		if _camera != null and _viewport != null:
			var vp_sz := Vector2(_viewport.size)
			if vp_sz.x > 1.0 and vp_sz.y > 1.0:
				var scr := _camera.unproject_position(world_pos + Vector3(0.0, 0.8, 0.0))
				_century_park_plate_mat.set_shader_parameter("focus_uv", Vector2(clampf(scr.x / vp_sz.x, 0.1, 0.9), clampf(scr.y / vp_sz.y, 0.1, 0.9)))
	_sync_fg_occluder_plate_uniforms()
	if is_instance_valid(_spotlight_overlay):
		_spotlight_overlay.visible = true
	if _vfx != null and is_inside_tree():
		_vfx.spawn_combat_point_light(world_pos + Vector3(0.0, 1.15, 0.35), accent_col, 1.25 * _spotlight_peak, 3.6, duration)


func get_boost_spotlight_strength() -> float:
	if _spotlight_timer <= 0.0 or _spotlight_dur <= 0.0:
		return 0.0
	return clampf(_spotlight_timer / _spotlight_dur, 0.0, 1.0) * _spotlight_peak


func _rebuild_century_park_dynamic_lights() -> void:
	if is_instance_valid(_century_park_lights_root):
		if _century_park_lights_root.get_parent() != null:
			_century_park_lights_root.get_parent().remove_child(_century_park_lights_root)
		_century_park_lights_root.free()
	_century_park_lights_root = null
	_fountain_core_omni = null
	_promenade_omni_l = null
	_promenade_omni_r = null
	if not century_park_cd_enabled or _world == null:
		return

	var prof := get_stage_nextgen_profile(scenic_stage_id)
	_century_park_lights_root = Node3D.new()
	_century_park_lights_root.name = "DynamicCenturyParkLights"
	_world.add_child(_century_park_lights_root)

	var core_cell: Vector2i = prof.get("core_cell", Vector2i(2, 2)) as Vector2i
	var f_pos := _world_position(core_cell) + Vector3(0.0, 0.92, 0.15)
	var core_col: Color = prof.get("core_col", Color("#5ceaff")) as Color
	_fountain_core_omni = OmniLight3D.new()
	_fountain_core_omni.name = "MusicFountainCoreOmni"
	_fountain_core_omni.light_color = core_col
	_fountain_core_omni.light_energy = float(prof.get("core_energy", 0.38))
	_fountain_core_omni.omni_range = 3.6
	_fountain_core_omni.omni_attenuation = 1.65
	_fountain_core_omni.position = f_pos
	_century_park_lights_root.add_child(_fountain_core_omni)

	var prom_col: Color = prof.get("promenade_col", Color("#ffd28a")) as Color
	var prom_e: float = float(prof.get("promenade_energy", 0.24))
	for pair_spec: Array in [["PromenadeWarmOmniL", Vector3(-4.2, 1.6, -1.8)], ["PromenadeWarmOmniR", Vector3(4.2, 1.6, -1.8)]]:
		var pl := OmniLight3D.new()
		pl.name = str(pair_spec[0])
		pl.light_color = prom_col
		pl.light_energy = prom_e
		pl.omni_range = 3.9
		pl.omni_attenuation = 1.45
		pl.position = pair_spec[1] as Vector3
		_century_park_lights_root.add_child(pl)
		if str(pair_spec[0]) == "PromenadeWarmOmniL":
			_promenade_omni_l = pl
		else:
			_promenade_omni_r = pl


func _sync_century_park_adaptive_standees() -> void:
	if not century_park_cd_enabled:
		return
	var prof := get_stage_nextgen_profile(scenic_stage_id)
	var lprof := (STAGE_LIVING_PLATE_PROFILES.get(scenic_stage_id, STAGE_LIVING_PLATE_PROFILES["stage_pine_cliff"]) as Dictionary)
	var zone_spec := (STAGE_SPATIAL_LIGHT_ZONES.get(scenic_stage_id, {}) as Dictionary)
	var warm_lights: Array = zone_spec.get("warm_lights", []) as Array
	var shade_zones: Array = zone_spec.get("shade_zones", []) as Array
	var canopy_gobo := float(lprof.get("canopy_gobo", 0.0))
	var night_boost := 1.22 if century_park_weather_mood == "night" else 1.0

	var f_center := _world_position(prof.get("core_cell", Vector2i(2, 2)) as Vector2i)
	var near_col: Color = prof.get("adaptive_near_col", Color(0.28, 0.88, 1.0, 1.0)) as Color
	var far_col: Color = prof.get("adaptive_far_col", Color(0.98, 0.84, 0.56, 0.24)) as Color
	for idx: int in _standees:
		var st := _standees[idx]
		if not is_instance_valid(st):
			continue
		if st.has_method("is_century_park_cd_enabled") and not bool(st.call("is_century_park_cd_enabled")):
			st.call("set_century_park_cd_enabled", true)
		if st.has_method("set_painted_ground_shadow_enabled"):
			st.call("set_painted_ground_shadow_enabled", _painted_plate_mode)

		var gp := (st as Node3D).global_position
		var d_fount := Vector2(gp.x - f_center.x, gp.z - f_center.z).length()
		var core_blend := clampf(1.0 - d_fount / 3.4, 0.0, 1.0)
		var eff_bounce := far_col.lerp(Color(near_col.r, near_col.g, near_col.b, 0.54), core_blend)

		var eff_eaves := 1.0
		for sz_var: Variant in shade_zones:
			var sz := sz_var as Dictionary
			var sp := _world_position(sz.get("cell", Vector2i(0, 3)) as Vector2i)
			var s_rad := maxf(0.5, float(sz.get("radius", 2.2)))
			var s_dist := Vector2(gp.x - sp.x, gp.z - sp.z).length()
			var s_fall := pow(clampf(1.0 - s_dist / s_rad, 0.0, 1.0), 1.4)
			eff_eaves -= float(sz.get("depth", 0.15)) * s_fall
		if canopy_gobo > 0.25:
			eff_eaves += 0.03 * sin(_scenic_time * 1.4 + gp.x * 1.3)
		eff_eaves = clampf(eff_eaves, 0.78, 1.03)

		if st.has_method("set_adaptive_stage_lighting"):
			st.call("set_adaptive_stage_lighting", eff_bounce, eff_eaves)

		var sum_r := 0.0
		var sum_g := 0.0
		var sum_b := 0.0
		var sum_e := 0.0
		var dom_e := 0.0
		var dom_dir_x := 0.0
		var away_world := Vector3.ZERO
		for l_var: Variant in warm_lights:
			var l := l_var as Dictionary
			var lp := _world_position(l.get("cell", Vector2i(2, 2)) as Vector2i)
			var l_rad := maxf(0.5, float(l.get("radius", 3.0)))
			var dx_w := gp.x - lp.x
			var dz_w := gp.z - lp.z
			var dist := Vector2(dx_w, dz_w).length()
			var fall := pow(clampf(1.0 - dist / l_rad, 0.0, 1.0), 1.6)
			if fall <= 0.005:
				continue
			var flk := 1.0 + sin(_scenic_time * 5.3 + lp.x * 2.1) * 0.09 * float(l.get("flicker", 0.0))
			var e := float(l.get("energy", 0.4)) * fall * flk * night_boost
			var lc: Color = l.get("col", Color.WHITE) as Color
			sum_r += lc.r * e
			sum_g += lc.g * e
			sum_b += lc.b * e
			sum_e += e
			if dist > 0.08:
				away_world += Vector3(dx_w / dist, 0.0, dz_w / dist) * e
			if e > dom_e and absf(lp.x - gp.x) > 0.14:
				dom_e = e
				dom_dir_x = signf(lp.x - gp.x)

		var clamped_e := clampf(sum_e, 0.0, 0.62)
		var zone_rim_col := Color(sum_r / maxf(0.001, sum_e), sum_g / maxf(0.001, sum_e), sum_b / maxf(0.001, sum_e), clamped_e) if sum_e > 0.005 else Color(1.0, 0.62, 0.28, 0.0)
		if dom_e > 0.14 and st.has_method("set_rim_direction"):
			st.call("set_rim_direction", dom_dir_x)

		var c_band := _eval_cloud_band_at_uv(_project_world_to_plate_uv(gp), _scenic_time)
		var c_shade := 1.0 - c_band * _active_cloud_shadow * 0.19
		if st.has_method("set_spatial_lighting"):
			st.call("set_spatial_lighting", c_shade, zone_rim_col, true)
		var canopy_occ := clampf((1.0 - eff_eaves) * 2.5, 0.0, 0.68)
		var local_light_off := Vector2.ZERO
		if away_world.length_squared() > 0.0001:
			var cam_b := _camera_upright_basis()
			local_light_off = Vector2(away_world.dot(cam_b.x), away_world.dot(cam_b.z)) * 0.26
			local_light_off = local_light_off.limit_length(0.24)
		if st.has_method("set_shadow_environment_modulation"):
			st.call("set_shadow_environment_modulation", canopy_occ, local_light_off)


static func standee_lighting_profile(stage_id: String) -> Dictionary:
	return (STAGE_STANDEE_LIGHTING.get(stage_id, STAGE_STANDEE_LIGHTING["stage_pine_cliff"]) as Dictionary).duplicate()


func _apply_stage_directional_sun(sun_dir_cam: Vector2, elev_deg: float) -> void:
	if not _painted_plate_mode or _painted_plate_orbited_fallback or _camera == null or _realism == null:
		return
	var sun_n := _realism.get("_sun") as DirectionalLight3D
	if sun_n == null:
		return
	var cam_b := _camera_upright_basis()
	var dir_n := sun_dir_cam.normalized() if sun_dir_cam.length_squared() > 0.0001 else Vector2(0.66, 0.42).normalized()
	var elev := deg_to_rad(clampf(elev_deg, 16.0, 68.0))
	var horiz := (cam_b.x * dir_n.x + cam_b.z * dir_n.y).normalized()
	var world_ray := (horiz * cos(elev) + Vector3.DOWN * sin(elev)).normalized()
	sun_n.global_basis = Basis.looking_at(world_ray, Vector3.UP)


func _apply_stage_shadow_and_standee_profile() -> void:
	var prof := standee_lighting_profile(scenic_stage_id)
	if prof.is_empty():
		return
	var s_dir: Vector2 = prof.get("sun_dir_cam", Vector2(0.66, 0.42)) as Vector2
	var s_len := float(prof.get("shadow_len", 0.86))
	var s_op := float(prof.get("shadow_opacity", 0.68))
	var s_soft := float(prof.get("penumbra_softness", 1.0))
	var s_mul: Color = prof.get("shadow_mul_tint", Color(0.38, 0.45, 0.56)) as Color
	var elev_deg := float(prof.get("sun_elev_deg", 36.0))
	var s_contrast := float(prof.get("sun_side_contrast", 0.32))
	var rim_dx := float(prof.get("rim_dir_x", -0.75))

	if _has_explicit_park_weather_override:
		match century_park_weather_mood:
			"sunset":
				s_len *= 1.18
				s_op = clampf(s_op * 1.10, 0.50, 0.78)
				s_soft *= 0.96
				elev_deg = maxf(18.0, elev_deg - 8.0)
			"rain":
				s_len *= 0.66
				s_op *= 0.64
				s_soft *= 1.55
				elev_deg = minf(62.0, elev_deg + 12.0)
			"night":
				s_len *= 0.78
				s_op *= 0.72
				s_soft *= 1.32
				elev_deg = minf(56.0, elev_deg + 6.0)

	var mood_v := Vector3.ONE
	if century_park_cd_enabled and _century_park_plate_mat != null:
		var mv: Variant = _century_park_plate_mat.get_shader_parameter("mood_tint")
		if mv is Vector3:
			mood_v = mv as Vector3
	_cur_shadow_dir = s_dir
	_cur_shadow_len = clampf(s_len, 0.25, 1.80)
	_cur_shadow_opacity = clampf(s_op, 0.14, 0.86)
	_cur_shadow_softness = clampf(s_soft, 0.4, 2.6)
	_cur_shadow_mul_tint = s_mul
	_cur_plate_mood_tint = mood_v
	_apply_stage_directional_sun(_cur_shadow_dir, elev_deg)

	var shadows_on := _painted_plate_mode and not _painted_plate_orbited_fallback
	for idx: int in _standees:
		var st := _standees[idx]
		if not is_instance_valid(st):
			continue
		if st.has_method("set_rim_direction"):
			st.call("set_rim_direction", rim_dx)
		if st.has_method("set_sun_shadow_vector"):
			st.call("set_sun_shadow_vector", _cur_shadow_dir, _cur_shadow_opacity)
		if st.has_method("set_shadow_style"):
			st.call("set_shadow_style", _cur_shadow_len, _cur_shadow_softness, _cur_shadow_mul_tint, s_contrast)
		if st.has_method("set_painted_ground_shadow_enabled"):
			st.call("set_painted_ground_shadow_enabled", shadows_on)
	_sync_shadow_plate_context_all()


func _apply_weather_info(info: Dictionary) -> void:
	super._apply_weather_info(info)
	var prof := standee_lighting_profile(scenic_stage_id)
	if prof.is_empty():
		return
	var base_env: Color = info.get("env_tint", Color.WHITE) as Color
	var stage_env: Color = prof.get("env_tint", Color.WHITE) as Color
	var eff_env := base_env.lerp(Color(base_env.r * stage_env.r, base_env.g * stage_env.g, base_env.b * stage_env.b, 1.0), 0.72)
	var base_rim: Color = info.get("rim_col", Color(1.0, 0.9, 0.7, 0.16)) as Color
	var stage_rim: Color = prof.get("rim_col", base_rim) as Color
	var eff_rim := base_rim.lerp(stage_rim, 0.58)
	eff_rim.a = maxf(base_rim.a, stage_rim.a)
	var eff_wet := maxf(float(info.get("wet_sheen", 0.0)), float(prof.get("wet_boost", 0.0)))
	for idx: int in _standees:
		var st := _standees[idx]
		if is_instance_valid(st):
			st.set_weather_lighting(eff_env, eff_rim, eff_wet, _cur_shadow_dir, _cur_shadow_opacity)
	if _vfx != null and _vfx.has_method("set_stage_footstep_theme"):
		_vfx.call("set_stage_footstep_theme", prof.get("footstep_tint", Color("#dcd3c0")), str(prof.get("footstep_kind", "stone")))
	set_century_park_cd_mode(true)
	_apply_stage_shadow_and_standee_profile()


func _apply_terrain_visuals(stage_id: String) -> void:
	var tspec := get_terrain_spec()
	if tspec.is_empty():
		tspec = terrain_spec(stage_id)
	var col := Color(str(tspec.get("color", "#7ef2d4")))
	var valid_cells: Array[Vector2i] = []
	for c_var: Variant in (tspec.get("cells", []) as Array):
		if c_var is Vector2i:
			var c := c_var as Vector2i
			if _tactical_grid == null or _tactical_grid.is_walkable(c):
				valid_cells.append(c)
	if _tactical_grid != null and _tactical_grid.has_method("set_terrain_cells"):
		_tactical_grid.call("set_terrain_cells", valid_cells, col)
	if _tactical_grid != null and _tactical_grid.has_method("set_edge_hazard_mode"):
		var edge_dmg := int(tspec.get("edge_push_dmg", 0))
		_tactical_grid.call("set_edge_hazard_mode", edge_dmg > 0, col)

	if _scenic_craft_root == null or valid_cells.size() > 4:
		return
	var mech_cells: Array[Vector2i] = []
	if _battle != null and _battle.get("mechanisms") != null:
		for mc: Dictionary in _battle.mechanisms:
			if mc.has("cell"):
				mech_cells.append(mc["cell"] as Vector2i)
	var bmat := StandardMaterial3D.new()
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bmat.albedo_color = Color(col.r, col.g, col.b, 0.72)
	bmat.emission_enabled = true
	bmat.emission = col
	bmat.emission_energy_multiplier = 1.45
	var torus := TorusMesh.new()
	torus.inner_radius = 0.24
	torus.outer_radius = 0.29
	for c2: Vector2i in valid_cells:
		if c2 in mech_cells:
			continue
		var wp := _world_position(c2)
		var ring := MeshInstance3D.new()
		ring.name = "TerrainBeacon_%d_%d" % [c2.x, c2.y]
		ring.mesh = torus
		ring.material_override = bmat
		ring.position = wp + Vector3(0.0, 0.045, 0.0)
		ring.scale = Vector3(1.0, 0.16, 1.0)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_scenic_craft_root.add_child(ring)


func _hide_default_pine_courtyard_meshes() -> void:
	if _world == null:
		return
	var keep_nodes: Array[Node] = [_camera, _realism, _tactical_grid, _vfx]
	for ac in _actors:
		if ac is Node:
			keep_nodes.append(ac as Node)
	for fg in _figures:
		if fg is Node:
			keep_nodes.append(fg as Node)
			if (fg as Node).get_parent() != null:
				keep_nodes.append((fg as Node).get_parent())
	for child in _world.get_children():
		if child in keep_nodes:
			continue
		if child is DirectionalLight3D or child is WorldEnvironment or child is OmniLight3D:
			continue
		if child.name in ["CourtyardRealismEnhancer", "WuxiaTacticalHexGrid", "Hd2dWuxiaVfx", "VolumetricSunbeams", "CourtyardRainCurtain", "BattleScarsRoot", "BlenderScenicCraft", "CenturyParkBattleDecals"]:
			continue
		if child.name.begins_with("Dynamic") or child.name.begins_with("Ambient"):
			continue
		if child is Node3D:
			(child as Node3D).visible = false


func _build_scenic_stage(stage_id: String) -> void:
	if _world == null or _realism == null:
		return
	var meta := catalog_entry(stage_id)
	var glb_path := str(meta.get("glb", ""))
	if glb_path.is_empty() or not ResourceLoader.exists(glb_path):
		return

	_scenic_craft_root = Node3D.new()
	_scenic_craft_root.name = "BlenderScenicCraft"
	_world.add_child(_scenic_craft_root)

	var mat_table := _build_stage_material_table(stage_id)
	var packed := ResourceLoader.load(glb_path) as PackedScene
	if packed != null:
		var inst := packed.instantiate()
		inst.name = "StageMeshRoot"
		_scenic_craft_root.add_child(inst)
		_apply_scenic_materials_recursive(inst, mat_table)

	_install_center_medallion_if_needed(stage_id)
	_install_scenic_obstacles(stage_id, mat_table)
	_dress_scenic_stage_atmosphere(stage_id, mat_table)
	_build_scenic_mechanisms()


func _build_scenic_mechanisms() -> void:
	_mechanism_beacons.clear()
	if _scenic_craft_root == null or _battle == null or _battle.get("mechanisms") == null:
		return
	var activated: Array = _battle.get("activated_cells") if _battle.get("activated_cells") != null else []
	for mc_v: Variant in _battle.mechanisms:
		if not (mc_v is Dictionary):
			continue
		var mc := mc_v as Dictionary
		if not mc.has("cell"):
			continue
		var cell: Vector2i = mc["cell"] as Vector2i
		var eff_kind := str(mc.get("effect_kind", "standard"))
		var wp := _world_position(cell)
		var root_m := Node3D.new()
		root_m.name = "ScenicMechanism_%d_%d" % [cell.x, cell.y]
		root_m.position = wp
		_scenic_craft_root.add_child(root_m)

		var ring_mat := StandardMaterial3D.new()
		ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var is_done := cell in activated
		var active_col := Color("#79d8ff")
		if eff_kind in ["iron_lock", "fire_wedge"]:
			active_col = Color("#ff8a3d")
		elif eff_kind == "decoy_umbrella":
			active_col = Color("#58d8b2")
		elif eff_kind == "sluice_wedge":
			active_col = Color("#74c9f5")
		var done_col := Color("#66e2b4")
		var c_now := done_col if is_done else active_col
		ring_mat.albedo_color = Color(c_now.r, c_now.g, c_now.b, 0.42 if is_done else 0.85)
		ring_mat.emission_enabled = true
		ring_mat.emission = c_now
		ring_mat.emission_energy_multiplier = 0.55 if is_done else 1.85
		var torus := TorusMesh.new()
		torus.inner_radius = 0.28
		torus.outer_radius = 0.36
		var ring := MeshInstance3D.new()
		ring.mesh = torus
		ring.material_override = ring_mat
		ring.position = Vector3(0.0, 0.05, 0.0)
		ring.scale = Vector3(1.0, 0.16, 1.0)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root_m.add_child(ring)

		var cable_mesh: MeshInstance3D = null
		var cable_mat: StandardMaterial3D = null
		if eff_kind == "iron_lock":
			var iron_mat := StandardMaterial3D.new()
			iron_mat.albedo_color = Color("#2f3136")
			iron_mat.metallic = 0.78
			iron_mat.roughness = 0.38
			var post_m := CylinderMesh.new()
			post_m.top_radius = 0.13
			post_m.bottom_radius = 0.18
			post_m.height = 0.56
			var post := MeshInstance3D.new()
			post.mesh = post_m
			post.material_override = iron_mat
			post.position = Vector3(0.0, 0.28, 0.0)
			root_m.add_child(post)

			var cap_m := CylinderMesh.new()
			cap_m.top_radius = 0.21
			cap_m.bottom_radius = 0.21
			cap_m.height = 0.08
			var cap := MeshInstance3D.new()
			cap.mesh = cap_m
			cap.material_override = iron_mat
			cap.position = Vector3(0.0, 0.54, 0.0)
			root_m.add_child(cap)

			cable_mat = StandardMaterial3D.new()
			cable_mat.albedo_color = Color("#4c433e") if is_done else Color("#d98b52")
			cable_mat.metallic = 0.72
			cable_mat.roughness = 0.35
			cable_mat.emission_enabled = not is_done
			cable_mat.emission = Color("#ff8a3d")
			cable_mat.emission_energy_multiplier = 0.75
			var cab_m := CylinderMesh.new()
			cab_m.top_radius = 0.025
			cab_m.bottom_radius = 0.025
			cab_m.height = 2.0
			cable_mesh = MeshInstance3D.new()
			cable_mesh.mesh = cab_m
			cable_mesh.material_override = cable_mat
			cable_mesh.position = Vector3(0.0, 1.54, 0.0)
			cable_mesh.visible = not is_done
			root_m.add_child(cable_mesh)
		elif eff_kind == "decoy_umbrella":
			var bamboo_mat := StandardMaterial3D.new()
			bamboo_mat.albedo_color = Color("#6f5838")
			bamboo_mat.roughness = 0.72
			var shaft_m := CylinderMesh.new()
			shaft_m.top_radius = 0.024
			shaft_m.bottom_radius = 0.028
			shaft_m.height = 0.92
			var shaft := MeshInstance3D.new()
			shaft.mesh = shaft_m
			shaft.material_override = bamboo_mat
			shaft.position = Vector3(0.0, 0.45, 0.0)
			shaft.rotation_degrees = Vector3(14.0, 0.0, -18.0)
			root_m.add_child(shaft)
			var canopy_mat := StandardMaterial3D.new()
			canopy_mat.albedo_color = Color("#3e8f77") if not is_done else Color("#5e7b70")
			canopy_mat.roughness = 0.58
			canopy_mat.emission_enabled = not is_done
			canopy_mat.emission = Color("#46b898")
			canopy_mat.emission_energy_multiplier = 0.28
			var canopy_m := CylinderMesh.new()
			canopy_m.top_radius = 0.04
			canopy_m.bottom_radius = 0.44
			canopy_m.height = 0.16
			var canopy := MeshInstance3D.new()
			canopy.mesh = canopy_m
			canopy.material_override = canopy_mat
			canopy.position = Vector3(0.14, 0.86, 0.10)
			canopy.rotation_degrees = Vector3(14.0, 0.0, -18.0)
			root_m.add_child(canopy)
		elif eff_kind in ["sluice_wedge", "fire_wedge"]:
			var timber_mat := StandardMaterial3D.new()
			timber_mat.albedo_color = Color("#5a3b2a") if eff_kind == "sluice_wedge" else Color("#4a251d")
			timber_mat.roughness = 0.78
			if eff_kind == "fire_wedge":
				timber_mat.emission_enabled = not is_done
				timber_mat.emission = Color("#d94c1f")
				timber_mat.emission_energy_multiplier = 0.65
			var wedge_m := BoxMesh.new()
			wedge_m.size = Vector3(0.26, 0.72, 0.22)
			var wedge := MeshInstance3D.new()
			wedge.mesh = wedge_m
			wedge.material_override = timber_mat
			wedge.position = Vector3(0.0, 0.36, 0.0)
			wedge.rotation_degrees = Vector3(0.0, 12.0, -12.0)
			root_m.add_child(wedge)
			var band_mat := StandardMaterial3D.new()
			band_mat.albedo_color = Color("#637b87") if eff_kind == "sluice_wedge" else Color("#ff8a3d")
			band_mat.metallic = 0.70
			band_mat.roughness = 0.35
			var band_m := BoxMesh.new()
			band_m.size = Vector3(0.32, 0.10, 0.28)
			var band := MeshInstance3D.new()
			band.mesh = band_m
			band.material_override = band_mat
			band.position = Vector3(0.0, 0.50, 0.0)
			band.rotation_degrees = Vector3(0.0, 12.0, -12.0)
			root_m.add_child(band)
		else:
			var stone_mat := StandardMaterial3D.new()
			stone_mat.albedo_color = Color("#5d6a6c")
			stone_mat.roughness = 0.72
			var st_m := BoxMesh.new()
			st_m.size = Vector3(0.24, 0.85, 0.24)
			var st_n := MeshInstance3D.new()
			st_n.mesh = st_m
			st_n.material_override = stone_mat
			st_n.position = Vector3(0.0, 0.425, 0.0)
			root_m.add_child(st_n)

		_mechanism_beacons.append({
			"cell": cell,
			"done": is_done,
			"ring_mat": ring_mat,
			"ring": ring,
			"cable": cable_mesh,
			"cable_mat": cable_mat,
			"active_col": active_col,
			"done_col": done_col,
		})


func _ensure_banner_wind_shader() -> void:
	if _banner_wind_shader != null:
		return
	_banner_wind_shader = Shader.new()
	_banner_wind_shader.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;

uniform sampler2D banner_tex : source_color, filter_linear_mipmap;
uniform float wind_time = 0.0;

void vertex() {
	float drop = clamp(1.0 - UV.y * 2.0 + 0.5, 0.0, 1.0);
	float sway = sin(wind_time * 2.4 + VERTEX.x * 2.2) * 0.045 * drop;
	VERTEX.z += sway;
}

void fragment() {
	vec3 tex = texture(banner_tex, UV).rgb;
	ALBEDO = tex;
	ROUGHNESS = 0.68;
	EMISSION = tex * 0.08;
}
"""


func _build_stage_material_table(stage_id: String) -> Dictionary:
	var shared := _realism.get_shared_materials()
	var floor_tex_a: Texture2D = TEX_BLUESTONE_A
	var floor_tex_n: Texture2D = TEX_BLUESTONE_N
	var trim_tex_a: Texture2D = TEX_BLUESTONE_A
	var trim_tex_n: Texture2D = TEX_BLUESTONE_N
	var norm_str := 0.85

	match stage_id:
		"stage_tingyu_rain", "stage_chengdu_wanli":
			floor_tex_a = TEX_WET_SLATE_A
			floor_tex_n = TEX_WET_SLATE_N
			norm_str = 0.92
		"stage_bamboo_pavilion", "stage_herb_valley":
			floor_tex_a = TEX_MOSS_FLAG_A
			floor_tex_n = TEX_MOSS_FLAG_N
			norm_str = 0.88
		"stage_market_street":
			floor_tex_a = TEX_MARKET_COBBLE_A
			floor_tex_n = TEX_MARKET_COBBLE_N
			norm_str = 0.95
		"stage_hangzhou_westlake":
			floor_tex_a = TEX_WHITE_MARBLE_A
			floor_tex_n = TEX_WHITE_MARBLE_N
			trim_tex_a = TEX_WHITE_MARBLE_A
			trim_tex_n = TEX_WHITE_MARBLE_N
			norm_str = 0.65
		"stage_wentian_altar":
			floor_tex_a = TEX_WET_SLATE_A
			floor_tex_n = TEX_WET_SLATE_N
			norm_str = 0.94
		"stage_tianheng_summit":
			floor_tex_a = TEX_ALTAR_STONE_A
			floor_tex_n = TEX_ALTAR_STONE_N
			norm_str = 0.90
		"stage_north_pass_snow":
			floor_tex_a = TEX_WET_SLATE_A
			floor_tex_n = TEX_WET_SLATE_N
			norm_str = 0.92
		"stage_autumn_arena":
			floor_tex_a = TEX_ARENA_SAND_A
			floor_tex_n = TEX_ARENA_SAND_N
			norm_str = 0.78
		"stage_century_music_square":
			floor_tex_a = TEX_WHITE_MARBLE_A
			floor_tex_n = TEX_WHITE_MARBLE_N
			trim_tex_a = TEX_WHITE_MARBLE_A
			trim_tex_n = TEX_WHITE_MARBLE_N
			norm_str = 0.62
		"stage_shushan_waterfall", "stage_chengdu_xuetao":
			floor_tex_a = TEX_WET_SLATE_A
			floor_tex_n = TEX_WET_SLATE_N
			norm_str = 0.90
		"stage_chengdu_caotang":
			floor_tex_a = TEX_MOSS_FLAG_A
			floor_tex_n = TEX_MOSS_FLAG_N
			norm_str = 0.86
		"stage_shushan_snow_peak", "stage_hangzhou_lotus_yard", "stage_hangzhou_autumn_moon", "stage_hangzhou_three_pools":
			floor_tex_a = TEX_WHITE_MARBLE_A
			floor_tex_n = TEX_WHITE_MARBLE_N
			trim_tex_a = TEX_WHITE_MARBLE_A
			trim_tex_n = TEX_WHITE_MARBLE_N
			norm_str = 0.64
		"stage_chengdu_qingyang", "stage_shushan_jianzhong":
			floor_tex_a = TEX_ALTAR_STONE_A
			floor_tex_n = TEX_ALTAR_STONE_N
			norm_str = 0.90
		"stage_chengdu_brocade", "stage_shushan_alchemy", "stage_hangzhou_leifeng":
			floor_tex_a = TEX_MARKET_COBBLE_A
			floor_tex_n = TEX_MARKET_COBBLE_N
			norm_str = 0.86

	var floor_mat := _realism.create_pbr_stone_material(floor_tex_a, floor_tex_n, norm_str)
	var trim_mat := _realism.create_pbr_stone_material(trim_tex_a, trim_tex_n, 0.78)
	var celadon_mat := _realism.create_pbr_roof_material(TEX_CELADON_A, TEX_CELADON_N, Color(1.06, 1.12, 1.08, 1.0))
	var slate_roof_mat := _realism.create_pbr_roof_material(TEX_SLATE_ROOF_A, TEX_SLATE_ROOF_N, Color(0.92, 0.98, 1.06, 1.0))
	var pan_tile_mat := _realism.create_pbr_roof_material(TEX_SLATE_ROOF_A, TEX_SLATE_ROOF_N, Color(0.45, 0.56, 0.62, 1.0))
	var water_mat := _realism.create_river_water_material()
	var cloud_mat := _realism.create_cloud_sea_material(Color(0.92, 0.96, 0.98, 0.64))

	var timber_mat := ShaderMaterial.new()
	timber_mat.shader = shared["wood"].shader
	timber_mat.set_shader_parameter("wood_tint", Color("#6e4628"))

	var bronze_mat := StandardMaterial3D.new()
	bronze_mat.albedo_color = Color("#424b40")
	bronze_mat.metallic = 0.62
	bronze_mat.roughness = 0.42

	var iron_mat := StandardMaterial3D.new()
	iron_mat.albedo_color = Color("#2c2f34")
	iron_mat.metallic = 0.72
	iron_mat.roughness = 0.46

	var crimson_mat := StandardMaterial3D.new()
	crimson_mat.albedo_color = Color("#9c221b")
	crimson_mat.roughness = 0.62

	_ember_mats.clear()
	var ember_mat := StandardMaterial3D.new()
	ember_mat.albedo_color = Color("#ff8a36")
	ember_mat.emission_enabled = true
	ember_mat.emission = Color("#ff621c")
	ember_mat.emission_energy_multiplier = 2.2
	_ember_mats.append(ember_mat)

	var lotus_pad_mat := StandardMaterial3D.new()
	lotus_pad_mat.albedo_color = Color("#2f6d4a")
	lotus_pad_mat.roughness = 0.54

	var lotus_petal_mat := StandardMaterial3D.new()
	lotus_petal_mat.albedo_color = Color("#f4a6bc")
	lotus_petal_mat.emission_enabled = true
	lotus_petal_mat.emission = Color("#df7a98")
	lotus_petal_mat.emission_energy_multiplier = 0.42
	lotus_petal_mat.roughness = 0.46

	var soil_mat := StandardMaterial3D.new()
	soil_mat.albedo_color = Color("#433528")
	soil_mat.roughness = 0.94

	var peak_mat := StandardMaterial3D.new()
	peak_mat.albedo_color = Color("#455d62")
	peak_mat.roughness = 0.88
	peak_mat.vertex_color_use_as_albedo = true

	var abyss_mat := StandardMaterial3D.new()
	abyss_mat.albedo_color = Color("#283b46")
	abyss_mat.roughness = 0.94

	_ensure_banner_wind_shader()
	var banner_mat := StandardMaterial3D.new()
	banner_mat.albedo_texture = TEX_BANNERS_ATLAS
	banner_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	banner_mat.roughness = 0.68
	banner_mat.emission_enabled = true
	banner_mat.emission = Color("#ffffff")
	banner_mat.emission_texture = TEX_BANNERS_ATLAS
	banner_mat.emission_energy_multiplier = 0.22

	return {
		"Mat_StageFloor": floor_mat,
		"Mat_StoneTrim": trim_mat,
		"Mat_CarvedGranite": shared["granite"],
		"Mat_CeladonRoof": celadon_mat,
		"Mat_SlateRoof": slate_roof_mat,
		"Mat_DarkPanTile": pan_tile_mat,
		"Mat_LacquerWood": shared["wood"],
		"Mat_WarmTimber": timber_mat,
		"Mat_PlasterWall": shared["wall"],
		"Mat_GiltBronze": shared["gilt"],
		"Mat_DarkBronze": bronze_mat,
		"Mat_WroughtIron": iron_mat,
		"Mat_WindowPaper": _realism.get_window_paper_material(),
		"Mat_LanternSilk": _realism.get_lantern_silk_material(),
		"Mat_CrimsonBanner": crimson_mat,
		"Mat_BannerAtlas": banner_mat,
		"Mat_EmberGlow": ember_mat,
		"Mat_BambooCulm": shared["bamboo_culm"],
		"Mat_BambooLeaf": shared["bamboo_leaf"],
		"Mat_Bark": shared["bark"],
		"Mat_MossBoulder": shared["boulder"],
		"Mat_DistantPeak": peak_mat,
		"Mat_WaterSurface": water_mat,
		"Mat_CloudSea": cloud_mat,
		"Mat_LotusPad": lotus_pad_mat,
		"Mat_LotusPetal": lotus_petal_mat,
		"Mat_RichSoil": soil_mat,
		"Mat_OuterTurf": shared["turf"],
		"Mat_AbyssMist": abyss_mat,
	}


func _apply_scenic_materials_recursive(node: Node, mat_table: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s in mi.mesh.get_surface_count():
				var orig := mi.mesh.surface_get_material(s)
				var mname: String = orig.resource_name if orig != null else ""
				if mat_table.has(mname):
					var m_target: Material = mat_table[mname]
					mi.set_surface_override_material(s, m_target)
	for child in node.get_children():
		_apply_scenic_materials_recursive(child, mat_table)


func _install_center_medallion_if_needed(stage_id: String) -> void:
	if stage_id not in ["stage_wentian_altar", "stage_pine_cliff", "stage_qingcheng_gate"]:
		return
	var alb: Texture2D = TEX_ALTAR_STONE_A if stage_id == "stage_wentian_altar" else TEX_CLOUD_A
	var nrm: Texture2D = TEX_ALTAR_STONE_N if stage_id == "stage_wentian_altar" else TEX_CLOUD_N
	var med_mat := _realism.create_pbr_stone_material(alb, nrm, 1.35)
	var q := QuadMesh.new()
	q.size = Vector2(3.4, 3.4) if stage_id == "stage_wentian_altar" else Vector2(2.4, 2.4)
	var mi := MeshInstance3D.new()
	mi.name = "CenterCarvedMedallion"
	mi.mesh = q
	mi.material_override = med_mat
	mi.rotation_degrees.x = -90.0
	mi.position = Vector3(0.0, 0.005, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_scenic_craft_root.add_child(mi)


func _install_scenic_obstacles(stage_id: String, mat_table: Dictionary) -> void:
	if _battle == null or _battle.get("obstacles") == null:
		return
	var obs: Array = _battle.obstacles
	if obs.is_empty():
		return
	var bot_scene := _realism.get_shared_botanicals_scene()
	var arch_scene := _realism.get_shared_arch_props_scene()
	var bot_inst: Node = bot_scene.instantiate() if bot_scene != null else null
	var arch_inst: Node = arch_scene.instantiate() if arch_scene != null else null
	var rock_a := bot_inst.get_node_or_null("Boulder_MossyTaihu_A") as MeshInstance3D if bot_inst != null else null
	var rock_b := bot_inst.get_node_or_null("Boulder_MossyTaihu_B") as MeshInstance3D if bot_inst != null else null
	var pal_tpl := arch_inst.get_node_or_null("Prop_MartialPalisade") as MeshInstance3D if arch_inst != null else null
	var shared := _realism.get_shared_materials()

	var mech_cells: Array[Vector2i] = []
	if _battle.get("mechanisms") != null:
		for mc: Dictionary in _battle.mechanisms:
			if mc.has("cell"):
				mech_cells.append(mc["cell"] as Vector2i)

	for i in obs.size():
		var oc: Vector2i = obs[i]
		if oc in mech_cells:
			continue
		var wp := _world_position(oc)
		if stage_id == "stage_autumn_arena" and pal_tpl != null:
			var pal := pal_tpl.duplicate() as MeshInstance3D
			pal.position = wp
			pal.scale = Vector3(0.86, 0.86, 0.86)
			pal.rotation.y = 0.25 if i % 2 == 0 else -0.25
			for s in pal.mesh.get_surface_count():
				var sm := pal.mesh.surface_get_material(s)
				var sn: String = sm.resource_name if sm != null else ""
				if (shared["arch_mats"] as Dictionary).has(sn):
					pal.set_surface_override_material(s, shared["arch_mats"][sn])
			_scenic_craft_root.add_child(pal)
		else:
			var r_tpl := rock_a if (i % 2 == 0) else rock_b
			if r_tpl != null and r_tpl.mesh != null:
				var rk := MeshInstance3D.new()
				rk.mesh = r_tpl.mesh
				rk.material_override = mat_table["Mat_MossBoulder"]
				rk.position = wp
				rk.scale = Vector3(1.18, 1.24, 1.18)
				rk.rotation.y = float(oc.x * 1.1 + oc.y * 0.7)
				_scenic_craft_root.add_child(rk)

	if bot_inst != null:
		bot_inst.free()
	if arch_inst != null:
		arch_inst.free()


func _dress_scenic_stage_atmosphere(stage_id: String, mat_table: Dictionary) -> void:
	var shared := _realism.get_shared_materials()
	var arch_scene := _realism.get_shared_arch_props_scene()
	var arch_src: Node = arch_scene.instantiate() if arch_scene != null else null
	var lan_tpl := arch_src.get_node_or_null("Lantern_HexPalace") as MeshInstance3D if arch_src != null else null
	var tas_tpl := arch_src.get_node_or_null("Lantern_SilkTassel") as MeshInstance3D if arch_src != null else null

	var pine_spots: Array[Dictionary] = []
	var maple_spots: Array[Dictionary] = []
	var bamboo_spots: Array[Dictionary] = []
	var flora_spots: Array[Dictionary] = []
	var rock_spots: Array[Dictionary] = []
	var cloud_spots: Array[Dictionary] = []
	var peak_spots: Array[Dictionary] = []
	var grass_zones: Array[Dictionary] = []
	var lantern_locs: Array[Vector3] = []
	var extra_trees: Array[Dictionary] = [] # {"pos": Vector3, "quad": Vector2, "sc": float}
	var mote_color := Color("#fff2b8")
	var mote_count := 10
	var mote_mode := "firefly"

	match stage_id:
		"stage_pine_cliff":
			pine_spots = [
				{"pos": Vector3(-5.2, 0.0, -3.0), "sc": 1.24, "rot": 0.4},
				{"pos": Vector3(5.3, 0.0, -2.9), "sc": 1.18, "rot": -0.5},
				{"pos": Vector3(-5.4, 0.0, 2.2), "sc": 0.96, "rot": 1.2},
			]
			flora_spots = [
				{"kind": "orchid", "pos": Vector3(-4.5, 0.0, -3.1), "sc": 1.1, "rot": 0.3},
				{"kind": "fern", "pos": Vector3(4.4, 0.0, -3.1), "sc": 1.1, "rot": 1.8},
			]
			cloud_spots = [
				{"pos": Vector3(-5.5, -0.55, -5.8), "rot": Vector3(-54, 18, 0)},
				{"pos": Vector3(5.5, -0.55, -5.8), "rot": Vector3(-54, -18, 0)},
			]
			mote_color = Color("#e8f8ef")
			mote_mode = "petal"
		"stage_tingyu_rain":
			maple_spots = [
				{"pos": Vector3(5.55, 0.0, 2.25), "sc": 1.12, "rot": 0.6},
			]
			flora_spots = [
				{"kind": "fern", "pos": Vector3(5.3, 0.0, -0.4), "sc": 1.05, "rot": 0.4},
				{"kind": "orchid", "pos": Vector3(5.2, 0.0, 1.3), "sc": 1.0, "rot": 1.5},
			]
			lantern_locs = [
				Vector3(-3.4, 2.15, -3.38), Vector3(0.0, 2.15, -3.38), Vector3(3.4, 2.15, -3.38),
				Vector3(-5.05, 2.10, -2.2), Vector3(-5.05, 2.10, 1.2),
				Vector3(4.95, 1.55, -1.6), Vector3(4.95, 1.55, 1.5),
			]
			mote_color = Color("#ffd498")
			mote_mode = "lantern_mote"
		"stage_bamboo_pavilion":
			bamboo_spots = [
				{"pos": Vector3(-5.3, 0.0, -1.8), "sc": 1.05, "rot": 0.2},
				{"pos": Vector3(5.3, 0.0, -2.1), "sc": 1.08, "rot": 1.4},
				{"pos": Vector3(5.2, 0.0, 1.4), "sc": 1.02, "rot": 2.4},
			]
			flora_spots = [
				{"kind": "fern", "pos": Vector3(-4.8, 0.0, 2.6), "sc": 1.12, "rot": 0.5},
				{"kind": "orchid", "pos": Vector3(4.6, 0.0, -3.0), "sc": 1.08, "rot": 1.7},
				{"kind": "osmanthus", "pos": Vector3(1.5, 0.0, -3.6), "sc": 1.05, "rot": 0.9},
			]
			lantern_locs = [Vector3(-2.1, 2.28, -3.65)]
			mote_color = Color("#b8f5a8")
			mote_mode = "petal"
		"stage_herb_valley":
			maple_spots = [
				{"pos": Vector3(-5.6, 0.0, -3.5), "sc": 1.10, "rot": 0.3},
			]
			flora_spots = [
				{"kind": "osmanthus", "pos": Vector3(-5.55, 0.38, -2.4), "sc": 1.15, "rot": 0.4},
				{"kind": "wildflower", "pos": Vector3(-5.55, 0.38, 0.2), "sc": 1.15, "rot": 1.2},
				{"kind": "orchid", "pos": Vector3(-5.55, 0.38, 2.2), "sc": 1.15, "rot": 2.1},
				{"kind": "fern", "pos": Vector3(4.9, 0.0, 2.4), "sc": 1.05, "rot": 0.8},
			]
			mote_color = Color("#9ef7b0")
			mote_count = 14
			mote_mode = "firefly"
		"stage_market_street":
			lantern_locs = [
				Vector3(-3.8, 2.22, -3.45), Vector3(0.2, 2.22, -3.45), Vector3(4.2, 2.22, -3.45),
				Vector3(-5.05, 2.08, -2.0), Vector3(-5.05, 2.08, 1.6),
			]
			flora_spots = [
				{"kind": "osmanthus", "pos": Vector3(5.3, 0.0, 2.6), "sc": 1.12, "rot": 0.7},
			]
			mote_color = Color("#ffcf80")
			mote_mode = "lantern_mote"
		"stage_chengdu_wanli":
			lantern_locs = [
				Vector3(-5.05, 2.22, -2.65), Vector3(-5.05, 2.22, 2.65),
				Vector3(1.5, 2.05, -4.45), Vector3(5.2, 2.05, -4.45),
			]
			pine_spots = [
				{"pos": Vector3(-6.4, 0.0, -4.2), "sc": 1.15, "rot": 0.4},
				{"pos": Vector3(6.6, 0.0, -4.4), "sc": 1.10, "rot": 2.1},
			]
			mote_color = Color("#a8d8ff")
			mote_mode = "lantern_mote"
		"stage_hangzhou_westlake":
			lantern_locs = [
				Vector3(-6.2, 2.05, -3.35), Vector3(-4.2, 2.05, -3.35),
			]
			pine_spots = [
				{"pos": Vector3(-6.8, 0.0, -1.2), "sc": 1.20, "rot": 0.6},
				{"pos": Vector3(6.2, 0.0, -3.6), "sc": 1.15, "rot": 1.9},
			]
			maple_spots = [
				{"pos": Vector3(6.3, 0.0, 1.6), "sc": 1.08, "rot": 0.8},
			]
			mote_color = Color("#ffd6e6")
			mote_count = 12
			mote_mode = "firefly"
		"stage_wentian_altar":
			cloud_spots = [
				{"pos": Vector3(-5.2, -0.65, -5.8), "rot": Vector3(-52, 16, 0)},
				{"pos": Vector3(5.2, -0.65, -5.8), "rot": Vector3(-52, -16, 0)},
			]
			mote_color = Color("#ffe078")
			mote_count = 16
			mote_mode = "ember"
		"stage_qingcheng_gate":
			maple_spots = [
				{"pos": Vector3(-5.6, 0.0, -2.2), "sc": 1.22, "rot": 0.4},
				{"pos": Vector3(5.7, 0.0, -2.0), "sc": 1.18, "rot": 2.1},
				{"pos": Vector3(-5.9, 0.0, 1.8), "sc": 1.05, "rot": 1.2},
				{"pos": Vector3(5.9, 0.0, 1.9), "sc": 1.02, "rot": 2.6},
			]
			cloud_spots = [
				{"pos": Vector3(-5.8, -0.55, -6.2), "rot": Vector3(-52, 18, 0)},
				{"pos": Vector3(5.8, -0.55, -6.2), "rot": Vector3(-52, -18, 0)},
			]
			mote_color = Color("#ff8a62")
			mote_count = 14
			mote_mode = "petal"
		"stage_autumn_arena":
			maple_spots = [
				{"pos": Vector3(-6.0, 0.0, -3.6), "sc": 1.24, "rot": 0.7},
				{"pos": Vector3(6.0, 0.0, -3.6), "sc": 1.20, "rot": 1.9},
				{"pos": Vector3(-6.1, 0.0, 0.8), "sc": 1.12, "rot": 2.8},
				{"pos": Vector3(6.1, 0.0, 0.8), "sc": 1.10, "rot": 0.3},
			]
			mote_color = Color("#ffcf56")
			mote_count = 16
			mote_mode = "petal"
		"stage_century_music_square":
			mote_color = Color("#d8f6ff")
			mote_count = 14
			mote_mode = "mist"
		"stage_tianheng_summit":
			mote_color = Color("#ffd06b")
			mote_count = 16
			mote_mode = "ember"
		"stage_north_pass_snow":
			mote_color = Color("#e8f4ff")
			mote_count = 20
			mote_mode = "petal"
		"stage_shushan_cangjing", "stage_hangzhou_huagang":
			mote_color = Color("#f6d268")
			mote_count = 14
			mote_mode = "petal"
		"stage_shushan_jianzhong", "stage_shushan_alchemy", "stage_hangzhou_leifeng":
			mote_color = Color("#ffcf74")
			mote_count = 14
			mote_mode = "ember"
		"stage_shushan_waterfall", "stage_hangzhou_lotus_yard":
			mote_color = Color("#dff6ff")
			mote_count = 14
			mote_mode = "mist"
		"stage_shushan_snow_peak":
			mote_color = Color("#e8f4ff")
			mote_count = 20
			mote_mode = "petal"
		"stage_chengdu_brocade", "stage_chengdu_caotang", "stage_chengdu_wuhou":
			mote_color = Color("#d8f0c8")
			mote_count = 12
			mote_mode = "petal"
		"stage_chengdu_qingyang":
			mote_color = Color("#ffe6a0")
			mote_count = 12
			mote_mode = "firefly"
		"stage_chengdu_xuetao":
			mote_color = Color("#ffc4d2")
			mote_count = 14
			mote_mode = "lantern_mote"
		"stage_hangzhou_autumn_moon", "stage_hangzhou_three_pools":
			mote_color = Color("#c8e4ff")
			mote_count = 14
			mote_mode = "firefly"

	if not (pine_spots.is_empty() and maple_spots.is_empty() and bamboo_spots.is_empty() and flora_spots.is_empty() and cloud_spots.is_empty()):
		_realism.populate_sanctuary_flora_and_vista(
			_scenic_craft_root,
			bamboo_spots, pine_spots, maple_spots, grass_zones,
			flora_spots, rock_spots, cloud_spots, peak_spots
		)

	if lan_tpl != null and tas_tpl != null and not lantern_locs.is_empty():
		for lp: Vector3 in lantern_locs:
			_realism.add_hanging_palace_lantern(_scenic_craft_root, lp, lan_tpl, tas_tpl)
			_realism.add_lantern_omni_light(lp + Vector3(0.0, -0.18, 0.0))

	_spawn_scenic_motes(mote_color, mote_count, mote_mode)
	if arch_src != null:
		arch_src.free()


func _spawn_scenic_motes(col: Color, count: int, mode: String) -> void:
	_scenic_motes.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = scenic_stage_id.hash()
	var mm := StandardMaterial3D.new()
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.albedo_color = Color(col.r, col.g, col.b, 0.88)
	mm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var qm := QuadMesh.new()
	qm.size = Vector2(0.11, 0.09) if mode == "petal" else Vector2(0.075, 0.075)
	for i in count:
		var mi := MeshInstance3D.new()
		mi.mesh = qm
		mi.material_override = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var home := Vector3(rng.randf_range(-5.2, 5.2), rng.randf_range(0.5, 2.8), rng.randf_range(-3.6, 3.2))
		mi.position = home
		_scenic_craft_root.add_child(mi)
		_scenic_motes.append({
			"node": mi,
			"home": home,
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(0.8, 1.7),
			"mode": mode,
		})


func _process(delta: float) -> void:
	super._process(delta)
	_scenic_time += delta
	if not _mechanism_beacons.is_empty() and _battle != null and _battle.get("activated_cells") != null:
		var act_list: Array = _battle.get("activated_cells")
		for mb: Dictionary in _mechanism_beacons:
			var now_done := (mb["cell"] as Vector2i) in act_list
			if now_done != bool(mb["done"]):
				mb["done"] = now_done
				var col: Color = mb["done_col"] if now_done else mb["active_col"]
				var rmat := mb["ring_mat"] as StandardMaterial3D
				if rmat != null:
					rmat.albedo_color = Color(col.r, col.g, col.b, 0.42 if now_done else 0.85)
					rmat.emission = col
					rmat.emission_energy_multiplier = 0.55 if now_done else 1.85
				var cab := mb.get("cable") as Node3D
				if cab != null:
					cab.visible = not now_done
			elif not now_done:
				var rmat_p := mb["ring_mat"] as StandardMaterial3D
				if rmat_p != null:
					rmat_p.emission_energy_multiplier = 1.65 + 0.55 * sin(_scenic_time * 3.8)
	var dt_b := minf(delta, 0.05)
	if absf(_blast_wind_pos) > 0.0005 or absf(_blast_wind_vel) > 0.0005 or _blast_wind_mag > 0.001:
		_blast_wind_vel += (-58.0 * _blast_wind_pos - 7.8 * _blast_wind_vel) * dt_b
		_blast_wind_pos = clampf(_blast_wind_pos + _blast_wind_vel * dt_b, -1.4, 1.4)
		_blast_wind_mag = maxf(0.0, _blast_wind_mag - dt_b * 1.95)
	else:
		_blast_wind_pos = 0.0
		_blast_wind_vel = 0.0
		_blast_wind_mag = 0.0
	_natural_gust = pow(0.5 + 0.5 * sin(_scenic_time * 0.58 + sin(_scenic_time * 0.23) * 1.4), 2.4)
	var eff_wind_x := _blast_wind_pos + _natural_gust * 0.26 * sin(_scenic_time * 1.35)
	var water_ripple := clampf(_blast_wind_mag + _natural_gust * 0.35, 0.0, 1.5)
	_mote_blast_offset_x = lerpf(_mote_blast_offset_x + (_blast_wind_pos * 1.8 + _natural_gust * 0.08 * sin(_scenic_time * 1.35)) * dt_b, 0.0, clampf(dt_b * 2.2, 0.0, 1.0))
	if century_park_cd_enabled:
		var wt_b := _realism.get_wind_time() if _realism != null else _scenic_time
		var wg_b := (_realism.get_wind_gust() if _realism != null else 0.25) + _natural_gust * 0.52 + _blast_wind_mag * 1.45
		for s_idx: int in _standees:
			var st_b := _standees[s_idx]
			if not is_instance_valid(st_b):
				continue
			if _realism != null and st_b.has_method("set_wind_state"):
				st_b.call("set_wind_state", wt_b, wg_b)
			if st_b.has_method("set_reflection_ripple"):
				st_b.call("set_reflection_ripple", water_ripple)
		if is_instance_valid(_fountain_core_omni):
			var base_f_e := 0.66 if century_park_weather_mood == "night" else 0.36
			_fountain_core_omni.light_energy = base_f_e + 0.10 * sin(_scenic_time * 3.2)
		_sync_century_park_adaptive_standees()
		if _spotlight_timer > 0.0:
			_spotlight_timer = maxf(0.0, _spotlight_timer - delta)
			var sp_s := get_boost_spotlight_strength()
			if _spotlight_mat != null:
				_spotlight_mat.set_shader_parameter("strength", sp_s)
				if _camera != null and _viewport != null:
					var vp_sz := Vector2(_viewport.size)
					if vp_sz.x > 1.0 and vp_sz.y > 1.0:
						var scr := _camera.unproject_position(_spotlight_world_pos + Vector3(0.0, 0.8, 0.0))
						_spotlight_mat.set_shader_parameter("focus_uv", Vector2(clampf(scr.x / vp_sz.x, 0.1, 0.9), clampf(scr.y / vp_sz.y, 0.1, 0.9)))
			if is_instance_valid(_spotlight_overlay):
				_spotlight_overlay.visible = _spotlight_timer > 0.001
		if _combat_dof_timer > 0.0:
			_combat_dof_timer = maxf(0.0, _combat_dof_timer - delta)
			var dof_s := get_combat_dof_strength()
			if _century_park_plate_mat != null:
				_century_park_plate_mat.set_shader_parameter("combat_dof_blur", dof_s)
			_sync_fg_occluder_plate_uniforms()
		elif _century_park_plate_mat != null:
			_century_park_plate_mat.set_shader_parameter("combat_dof_blur", 0.0)
			if _painted_plate_fg_mat != null:
				_painted_plate_fg_mat.set_shader_parameter("combat_dof_blur", 0.0)
		if _ink_domain_timer > 0.0:
			_ink_domain_timer = maxf(0.0, _ink_domain_timer - delta)
			var id_t := _ink_domain_timer / maxf(0.01, _ink_domain_dur)
			var id_env := clampf(minf(id_t / 0.28, 1.0) * minf((1.0 - id_t) / 0.14 + 0.18, 1.0), 0.0, 1.0)
			var id_s := id_env * _ink_domain_peak
			if _century_park_plate_mat != null:
				_century_park_plate_mat.set_shader_parameter("ink_domain_strength", id_s)
			if _painted_plate_fg_mat != null:
				_painted_plate_fg_mat.set_shader_parameter("ink_domain_strength", id_s)
			if _post_mat != null:
				_post_mat.set_shader_parameter("ink_domain_strength", id_s)
		else:
			if _century_park_plate_mat != null:
				_century_park_plate_mat.set_shader_parameter("ink_domain_strength", 0.0)
			if _painted_plate_fg_mat != null:
				_painted_plate_fg_mat.set_shader_parameter("ink_domain_strength", 0.0)
			if _post_mat != null:
				_post_mat.set_shader_parameter("ink_domain_strength", 0.0)
		if _impact_flash_timer > 0.0:
			_impact_flash_timer = maxf(0.0, _impact_flash_timer - delta)
			var if_r := _impact_flash_timer / maxf(0.01, _impact_flash_dur)
			var if_s := _impact_flash_peak if if_r > 0.48 else (if_r / 0.48) * _impact_flash_peak
			if _century_park_plate_mat != null:
				_century_park_plate_mat.set_shader_parameter("impact_flash", if_s)
			if _painted_plate_fg_mat != null:
				_painted_plate_fg_mat.set_shader_parameter("impact_flash", if_s)
			if _post_mat != null:
				_post_mat.set_shader_parameter("impact_flash", if_s)
		else:
			if _century_park_plate_mat != null:
				_century_park_plate_mat.set_shader_parameter("impact_flash", 0.0)
			if _painted_plate_fg_mat != null:
				_painted_plate_fg_mat.set_shader_parameter("impact_flash", 0.0)
			if _post_mat != null:
				_post_mat.set_shader_parameter("impact_flash", 0.0)
		if _water_ripple_timer > 0.0:
			_water_ripple_timer = maxf(0.0, _water_ripple_timer - delta)
			var wr_p := clampf(1.0 - _water_ripple_timer / maxf(0.01, _water_ripple_dur), 0.0, 1.0)
			if _century_park_plate_mat != null:
				_century_park_plate_mat.set_shader_parameter("water_ripple_prog", wr_p if _water_ripple_timer > 0.001 else 0.0)
		elif _century_park_plate_mat != null:
			_century_park_plate_mat.set_shader_parameter("water_ripple_prog", 0.0)
		if _lantern_blast_timer > 0.0:
			_lantern_blast_timer = maxf(0.0, _lantern_blast_timer - delta)
			if _century_park_plate_mat != null:
				var lprof_b := (STAGE_LIVING_PLATE_PROFILES.get(scenic_stage_id, STAGE_LIVING_PLATE_PROFILES["stage_pine_cliff"]) as Dictionary)
				var base_lf := float(lprof_b.get("lantern_flicker", 0.0))
				var boost_lf := minf(1.2, base_lf + (_lantern_blast_timer / 0.55) * 0.55)
				_century_park_plate_mat.set_shader_parameter("lantern_flicker", boost_lf)
				if _painted_plate_fg_mat != null:
					_painted_plate_fg_mat.set_shader_parameter("lantern_flicker", boost_lf)
		if _century_park_plate_mat != null:
			_century_park_plate_mat.set_shader_parameter("u_time", _scenic_time)
			_century_park_plate_mat.set_shader_parameter("water_blast", water_ripple)
		if _ground_light_timer > 0.0:
			_ground_light_timer = maxf(0.0, _ground_light_timer - delta)
			var gl_e := clampf(_ground_light_timer / maxf(0.01, _ground_light_dur), 0.0, 1.0) * _ground_light_peak
			if _century_park_plate_mat != null:
				_century_park_plate_mat.set_shader_parameter("spell_light_uv", _project_world_to_plate_uv(_ground_light_world_pos))
				_century_park_plate_mat.set_shader_parameter("spell_light_energy", gl_e)
		elif _century_park_plate_mat != null:
			_century_park_plate_mat.set_shader_parameter("spell_light_energy", 0.0)
		if _painted_plate_fg_mat != null:
			_painted_plate_fg_mat.set_shader_parameter("u_time", _scenic_time)
			_painted_plate_fg_mat.set_shader_parameter("blast_wind_x", eff_wind_x)
			if _ground_light_timer > 0.0 and _century_park_plate_mat != null:
				_painted_plate_fg_mat.set_shader_parameter("spell_light_uv", _century_park_plate_mat.get_shader_parameter("spell_light_uv"))
				_painted_plate_fg_mat.set_shader_parameter("spell_light_energy", _century_park_plate_mat.get_shader_parameter("spell_light_energy"))
			else:
				_painted_plate_fg_mat.set_shader_parameter("spell_light_energy", 0.0)
		if not _century_park_decals.is_empty():
			var keep_decals: Array[Dictionary] = []
			for d: Dictionary in _century_park_decals:
				var dn := d.get("node", null) as Node3D
				var dm := d.get("mat", null) as ShaderMaterial
				var ttl := float(d.get("ttl", 0.0)) - delta
				if is_instance_valid(dn) and ttl > 0.0:
					d["ttl"] = ttl
					if dm != null:
						dm.set_shader_parameter("opacity", clampf(ttl / 3.0, 0.0, 1.0) * 0.85)
					keep_decals.append(d)
				elif is_instance_valid(dn):
					dn.queue_free()
			_century_park_decals = keep_decals
		if is_instance_valid(_battle_weather_overlay) and _battle_weather_overlay.visible:
			(_battle_weather_overlay as _CenturyParkBattleWeatherDraw).step_time(_scenic_time, eff_wind_x, dt_b)
	for em: StandardMaterial3D in _ember_mats:
		if em != null:
			em.emission_energy_multiplier = 2.0 + sin(_scenic_time * 4.5) * 0.45
	for m: Dictionary in _scenic_motes:
		var node := m["node"] as Node3D
		if not is_instance_valid(node):
			continue
		var h: Vector3 = m["home"]
		var ph := float(m["phase"])
		var sp := float(m["speed"])
		var md := str(m["mode"])
		var t := _scenic_time * sp + ph
		if md == "petal":
			var drop_y := fmod(t * 0.42, 2.8)
			node.position = Vector3(h.x + sin(t * 1.3) * 0.55 + _mote_blast_offset_x, 3.1 - drop_y, h.z + cos(t * 1.1) * 0.35)
		elif md == "ember":
			var rise_y := fmod(t * 0.48, 2.6)
			node.position = Vector3(h.x + sin(t * 2.1) * 0.25 + _mote_blast_offset_x * 0.7, 0.35 + rise_y, h.z + cos(t * 1.7) * 0.25)
		else:
			node.position = h + Vector3(sin(t * 1.2) * 0.42 + _mote_blast_offset_x * 0.8, sin(t * 1.9) * 0.24, cos(t * 0.9) * 0.36)


class _CenturyParkBattleWeatherDraw extends Control:
	var weather_mood: String = "sunny"
	var stage_id: String = ""
	var _t: float = 0.0
	var wind_blast_x: float = 0.0
	var _wind_drift_accum: float = 0.0
	var _burst_particles: Array[Dictionary] = []

	func has_micro_ecology() -> bool:
		return weather_mood != "sunny" or not stage_id.is_empty()

	func spawn_qi_burst(screen_pt: Vector2, dir_2d: Vector2, p_stage_id: String, p_mood: String, strength := 1.0) -> void:
		var count := 10
		var col := Color("#9be0a8")
		var kind := "leaf"
		if p_mood == "rain" or ("rain" in p_stage_id) or ("wanli" in p_stage_id) or ("waterfall" in p_stage_id):
			col = Color("#b8e6ff")
			kind = "drop"
		elif p_mood == "north_snow" or ("snow" in p_stage_id):
			col = Color("#eef6ff")
			kind = "snow"
		elif ("westlake" in p_stage_id) or ("lotus" in p_stage_id) or ("brocade" in p_stage_id):
			col = Color("#f6b4c8")
			kind = "petal"
		elif p_mood == "autumn_leaves" or ("autumn" in p_stage_id) or ("cangjing" in p_stage_id) or ("ginkgo" in p_stage_id):
			col = Color("#f5a642")
			kind = "leaf"
		elif p_mood == "tianheng_clouds" or ("alchemy" in p_stage_id) or ("jianzhong" in p_stage_id):
			col = Color("#ffcf6e")
			kind = "ember"
		var base_dir := dir_2d.normalized() if dir_2d.length_squared() > 0.01 else Vector2.RIGHT
		for i in count:
			while _burst_particles.size() >= 36:
				_burst_particles.pop_front()
			var ang := base_dir.angle() + (float(i) - 4.5) * 0.24 + sin(_t * 17.0 + float(i) * 2.3) * 0.18
			var spd := (120.0 + float((i * 37) % 140)) * clampf(strength, 0.5, 1.4)
			var life := 0.65 + float(i % 4) * 0.08
			_burst_particles.append({
				"pos": screen_pt + Vector2(cos(ang), sin(ang)) * 12.0,
				"vel": Vector2(cos(ang), sin(ang)) * spd + Vector2(0.0, -75.0 if kind == "ember" else -35.0),
				"life": life,
				"max_life": life,
				"size": 3.4 + float(i % 3) * 1.4,
				"rot": ang,
				"col": col,
				"kind": kind,
			})

	func _draw_qi_bursts() -> void:
		for p: Dictionary in _burst_particles:
			var r := clampf(float(p["life"]) / maxf(0.01, float(p["max_life"])), 0.0, 1.0)
			var pos: Vector2 = p["pos"]
			var c: Color = p["col"]
			var sz := float(p["size"])
			var rot := float(p["rot"])
			var k := str(p["kind"])
			var a := r * 0.85
			if k == "drop":
				var v: Vector2 = (p["vel"] as Vector2).normalized()
				draw_line(pos - v * sz * 2.2, pos + v * sz * 1.4, Color(c.r, c.g, c.b, a), 1.6, true)
			elif k == "ember" or k == "snow":
				draw_circle(pos, sz * 1.7, Color(c.r, c.g, c.b, a * 0.24))
				draw_circle(pos, sz * 0.85, Color(c.r, c.g, c.b, a))
			else:
				var d := Vector2(cos(rot), sin(rot)) * (sz * 1.55)
				draw_line(pos - d, pos + d, Color(c.r, c.g, c.b, a), 2.5, true)

	func step_time(t: float, blast_x := 0.0, dt := 0.016) -> void:
		_t = t
		wind_blast_x = blast_x
		_wind_drift_accum += blast_x * dt * 210.0
		if not _burst_particles.is_empty():
			var keep: Array[Dictionary] = []
			for p: Dictionary in _burst_particles:
				var nl := float(p["life"]) - dt
				if nl > 0.0:
					p["life"] = nl
					var v: Vector2 = p["vel"]
					var k := str(p["kind"])
					var drag := maxf(0.0, 1.0 - dt * 2.4)
					v = v * drag + Vector2(blast_x * 95.0 + sin(_t * 6.0 + float(p["rot"])) * 24.0, -55.0 if k == "ember" else 110.0) * dt
					p["vel"] = v
					p["pos"] = (p["pos"] as Vector2) + v * dt
					p["rot"] = float(p["rot"]) + dt * 4.2
					keep.append(p)
			_burst_particles = keep
		queue_redraw()

	func _draw_distant_birds(vp: Vector2) -> void:
		if weather_mood in ["night", "rain"]:
			return
		var bird_stages := [
			"stage_tianheng_summit", "stage_pine_cliff", "stage_hangzhou_westlake",
			"stage_herb_valley", "stage_century_music_square", "stage_autumn_arena",
			"stage_north_pass_snow", "stage_qingcheng_gate",
			"stage_shushan_cangjing", "stage_shushan_jianzhong", "stage_shushan_waterfall",
			"stage_chengdu_caotang", "stage_hangzhou_lotus_yard", "stage_hangzhou_leifeng",
		]
		if not (stage_id in bird_stages):
			return
		var bird_col := Color(0.20, 0.24, 0.30, 0.48) if stage_id != "stage_tianheng_summit" else Color(0.32, 0.24, 0.20, 0.46)
		for i in 3:
			var speed := 19.0 + float(i) * 5.5
			var bx := fposmod(float(i) * 265.0 + _t * speed + _wind_drift_accum * 0.22, vp.x + 180.0) - 90.0
			var by := vp.y * (0.095 + float(i) * 0.042) + sin(_t * 0.6 + float(i) * 1.9) * 8.0
			var wing := 4.8 + float(i % 2) * 1.5
			var flap := sin(_t * 4.4 + float(i) * 2.1) * wing * 0.62
			var c := Vector2(bx, by)
			draw_line(c + Vector2(-wing, -flap), c, bird_col, 1.35, true)
			draw_line(c, c + Vector2(wing, -flap), bird_col, 1.35, true)

	func _draw_lantern_fireflies(vp: Vector2) -> void:
		var lantern_stages := [
			"stage_chengdu_wanli", "stage_market_street", "stage_tingyu_rain",
			"stage_wentian_altar", "stage_cangxuan_altar", "stage_bamboo_pavilion",
			"stage_shushan_snow_peak", "stage_shushan_alchemy", "stage_chengdu_xuetao",
			"stage_hangzhou_autumn_moon", "stage_hangzhou_three_pools",
		]
		if weather_mood != "night" and not (stage_id in lantern_stages):
			return
		for i in 6:
			var side_x := 0.16 if (i % 2 == 0) else 0.84
			var base_x := vp.x * side_x + sin(_t * (0.85 + float(i % 3) * 0.22) + float(i) * 1.7) * 34.0 + wind_blast_x * 16.0
			var base_y := vp.y * (0.32 + float(i % 3) * 0.07) + cos(_t * (1.05 + float(i % 2) * 0.3) + float(i) * 1.3) * 18.0
			var pulse := 0.35 + 0.65 * (0.5 + 0.5 * sin(_t * 2.8 + float(i) * 2.1))
			draw_circle(Vector2(base_x, base_y), 5.2, Color(1.0, 0.84, 0.42, pulse * 0.16))
			draw_circle(Vector2(base_x, base_y), 1.9, Color(1.0, 0.94, 0.66, pulse * 0.64))

	func _draw_incense_wisps(vp: Vector2) -> void:
		var sources: Array[Vector2] = []
		match stage_id:
			"stage_tianheng_summit":
				sources = [Vector2(vp.x * 0.305, vp.y * 0.36)]
			"stage_wentian_altar":
				sources = [Vector2(vp.x * 0.24, vp.y * 0.38), Vector2(vp.x * 0.76, vp.y * 0.38)]
			"stage_north_pass_snow":
				sources = [Vector2(vp.x * 0.41, vp.y * 0.42), Vector2(vp.x * 0.76, vp.y * 0.45)]
			"stage_qingcheng_gate":
				sources = [Vector2(vp.x * 0.50, vp.y * 0.35)]
			"stage_shushan_alchemy":
				sources = [Vector2(vp.x * 0.32, vp.y * 0.36)]
			"stage_chengdu_qingyang", "stage_chengdu_wuhou":
				sources = [Vector2(vp.x * 0.50, vp.y * 0.34)]
		if sources.is_empty():
			return
		var wisp_col := Color(0.92, 0.90, 0.86, 0.11) if stage_id != "stage_north_pass_snow" else Color(0.94, 0.95, 0.98, 0.12)
		for s_idx in sources.size():
			var origin := sources[s_idx]
			for wi in 4:
				var cyc := fmod(_t * 0.34 + float(wi) * 0.25 + float(s_idx) * 0.17, 1.0)
				var rise := cyc * 96.0
				var sway := sin(cyc * 4.2 + _t * 1.1 + float(s_idx)) * (8.0 + cyc * 14.0) + wind_blast_x * 24.0 * cyc
				var fade := sin(cyc * PI)
				_draw_feathered_wisp(origin + Vector2(sway, -rise), 1.45 + cyc * 1.1, 0.65, 8.0 + cyc * 10.0, Color(wisp_col.r, wisp_col.g, wisp_col.b, wisp_col.a * fade))

	func _draw_feathered_wisp(pos: Vector2, sx: float, sy: float, radius: float, col: Color) -> void:
		draw_set_transform(pos, 0.0, Vector2(sx, sy))
		draw_circle(Vector2.ZERO, radius * 1.45, Color(col.r, col.g, col.b, col.a * 0.28))
		draw_circle(Vector2.ZERO, radius * 1.0, Color(col.r, col.g, col.b, col.a * 0.55))
		draw_circle(Vector2.ZERO, radius * 0.58, Color(col.r, col.g, col.b, col.a * 0.80))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_warm_shafts(vp: Vector2, col: Color) -> void:
		for sh_i in 3:
			var x0 := vp.x * (0.14 + float(sh_i) * 0.28) + sin(_t * 0.35 + float(sh_i)) * 14.0
			var top_w := vp.x * 0.065
			var bot_w := vp.x * 0.14
			var drift := vp.x * 0.14
			var poly := PackedVector2Array([
				Vector2(x0, 0.0),
				Vector2(x0 + top_w, 0.0),
				Vector2(x0 + drift + bot_w, vp.y * 0.82),
				Vector2(x0 + drift - bot_w * 0.3, vp.y * 0.82),
			])
			var pulse := 0.78 + 0.22 * sin(_t * 0.85 + float(sh_i) * 1.7)
			var cols := PackedColorArray([
				Color(col.r, col.g, col.b, col.a * pulse),
				Color(col.r, col.g, col.b, col.a * 0.45 * pulse),
				Color(col.r, col.g, col.b, 0.0),
				Color(col.r, col.g, col.b, 0.0),
			])
			draw_polygon(poly, cols)

	func _draw() -> void:
		var vp := size
		if vp.x < 10.0 or vp.y < 10.0:
			return
		_draw_distant_birds(vp)
		_draw_incense_wisps(vp)
		_draw_lantern_fireflies(vp)
		_draw_qi_bursts()
		if weather_mood == "sunny":
			if stage_id in ["stage_pine_cliff", "stage_wentian_altar", "stage_shushan_cangjing", "stage_chengdu_caotang"]:
				_draw_warm_shafts(vp, Color(1.0, 0.92, 0.72, 0.048))
			elif stage_id == "stage_hangzhou_westlake":
				for wi_s in 6:
					var wxs := fposmod(float(wi_s) * 265.0 + _t * (14.0 + float(wi_s % 3) * 5.0), vp.x + 280.0) - 140.0
					var wys := vp.y * (0.24 + float(wi_s % 3) * 0.085) + sin(_t * 0.55 + float(wi_s)) * 7.0
					_draw_feathered_wisp(Vector2(wxs, wys), 4.6, 0.40, 26.0, Color(0.90, 0.97, 0.96, 0.06))
			return
		if weather_mood == "rain":
			# Dual-depth rain streaks: far fine slow layer + near longer brighter layer
			for i in 42:
				var rx_f := fposmod(float(i) * 151.0 - _t * 145.0 + _wind_drift_accum * 0.65, vp.x + 120.0) - 60.0
				var ry_f := fposmod(float(i) * 89.0 + _t * 470.0, vp.y + 120.0) - 60.0
				draw_line(Vector2(rx_f, ry_f), Vector2(rx_f - 9.0 + wind_blast_x * 24.0, ry_f + 26.0), Color(0.78, 0.90, 0.98, 0.20), 0.95)
			for j in 28:
				var rx_n := fposmod(float(j) * 197.0 - _t * 245.0 + _wind_drift_accum * 0.65, vp.x + 140.0) - 70.0
				var ry_n := fposmod(float(j) * 113.0 + _t * 780.0, vp.y + 140.0) - 70.0
				draw_line(Vector2(rx_n, ry_n), Vector2(rx_n - 16.0 + wind_blast_x * 44.0, ry_n + 46.0), Color(0.88, 0.96, 1.0, 0.34), 1.45)
			for p_i in 12:
				var cyc := fmod(_t * 1.55 + float(p_i) * 0.27, 1.0)
				var px := lerpf(vp.x * 0.20, vp.x * 0.80, float(p_i) / 11.0)
				var py := lerpf(vp.y * 0.48, vp.y * 0.72, float((p_i * 5) % 7) / 6.0)
				var fade := 1.0 - cyc
				draw_set_transform(Vector2(px, py), 0.0, Vector2(1.0, 0.35))
				draw_arc(Vector2.ZERO, 4.0 + cyc * 14.0, 0.0, TAU, 16, Color(0.86, 0.96, 1.0, fade * 0.30), 1.3, true)
				if cyc > 0.22:
					var cyc2 := (cyc - 0.22) / 0.78
					draw_arc(Vector2.ZERO, 3.0 + cyc2 * 10.0, 0.0, TAU, 14, Color(0.90, 0.98, 1.0, (1.0 - cyc2) * 0.22), 1.0, true)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif weather_mood == "sunset":
			_draw_warm_shafts(vp, Color(1.0, 0.84, 0.50, 0.065))
			for m_i in 22:
				var mx := fposmod(float(m_i) * 197.0 + _t * 24.0 + _wind_drift_accum * 0.55, vp.x)
				var my := fposmod(float(m_i) * 131.0 + sin(_t * 1.3 + float(m_i)) * 30.0, vp.y * 0.82)
				var mr := 2.0 + float(m_i % 3) * 0.8
				draw_circle(Vector2(mx, my), mr * 1.8, Color(1.0, 0.82, 0.40, 0.14))
				draw_circle(Vector2(mx, my), mr, Color(1.0, 0.88, 0.52, 0.36))
		elif weather_mood == "night":
			for lp: Vector2 in [Vector2(vp.x * 0.125, vp.y * 0.40), Vector2(vp.x * 0.865, vp.y * 0.40)]:
				draw_circle(lp, 26.0, Color(1.0, 0.80, 0.38, 0.18))
				draw_circle(lp, 9.0, Color(1.0, 0.92, 0.64, 0.44))
			for ff in 16:
				var fx := fposmod(float(ff) * 179.0 + sin(_t * 0.9 + float(ff)) * 38.0 + _wind_drift_accum * 0.55, vp.x * 0.84) + vp.x * 0.08
				var fy := vp.y * 0.38 + fposmod(float(ff) * 53.0 + cos(_t * 1.2 + float(ff)) * 22.0, vp.y * 0.34)
				var fa := 0.35 + 0.65 * (0.5 + 0.5 * sin(_t * 2.6 + float(ff)))
				draw_circle(Vector2(fx, fy), 2.8, Color(0.86, 1.0, 0.48, fa * 0.72))
		elif weather_mood == "westlake_mist":
			for wi in 10:
				var wx := fposmod(float(wi) * 211.0 + _t * (18.0 + float(wi % 3) * 7.0) + _wind_drift_accum * 0.55, vp.x + 240.0) - 120.0
				var wy := vp.y * 0.54 + float(wi % 5) * (vp.y * 0.065) + sin(_t * 0.7 + float(wi)) * 10.0
				_draw_feathered_wisp(Vector2(wx, wy), 3.8, 0.42, 24.0, Color(0.84, 0.96, 0.98, 0.065))
		elif weather_mood == "moon_wisps":
			for mi in 14:
				var mx2 := vp.x * 0.10 + fposmod(float(mi) * 173.0 + sin(_t * 0.8 + float(mi)) * 28.0 + _wind_drift_accum * 0.55, vp.x * 0.80)
				var my2 := vp.y * 0.78 - fposmod(_t * 26.0 + float(mi) * 41.0, vp.y * 0.52)
				var ma := 0.25 + 0.55 * (0.5 + 0.5 * sin(_t * 2.2 + float(mi)))
				draw_circle(Vector2(mx2, my2), 5.0, Color(0.76, 0.92, 1.0, ma * 0.18))
				draw_circle(Vector2(mx2, my2), 2.4, Color(0.84, 0.96, 1.0, ma * 0.55))
		elif weather_mood == "autumn_leaves":
			_draw_warm_shafts(vp, Color(1.0, 0.78, 0.42, 0.055))
			for li in 22:
				var lx := fposmod(float(li) * 149.0 + _t * 64.0 + sin(_t * 1.5 + float(li)) * 22.0 + _wind_drift_accum * 1.45, vp.x + 80.0) - 40.0
				var ly := fposmod(float(li) * 89.0 + _t * 48.0, vp.y * 0.88)
				var rot := _t * 2.1 + float(li) * 0.9 + wind_blast_x * 3.0
				var lcol := Color(0.96, 0.48, 0.22, 0.58) if (li % 2 == 0) else Color(0.98, 0.80, 0.30, 0.54)
				var d := Vector2(cos(rot), sin(rot)) * (4.6 + float(li % 3) * 1.1)
				draw_line(Vector2(lx, ly) - d, Vector2(lx, ly) + d, lcol, 2.2)
		elif weather_mood == "tianheng_clouds":
			for ci in 8:
				var cx := fposmod(float(ci) * 240.0 + _t * (14.0 + float(ci % 3) * 6.0) + _wind_drift_accum * 0.55, vp.x + 280.0) - 140.0
				var cy := vp.y * (0.20 + float(ci % 4) * 0.08) + sin(_t * 0.65 + float(ci)) * 8.0
				_draw_feathered_wisp(Vector2(cx, cy), 4.4, 0.44, 26.0, Color(0.98, 0.82, 0.52, 0.055))
			for ei in 16:
				var ex := vp.x * 0.14 + fposmod(float(ei) * 167.0 + sin(_t * 1.1 + float(ei)) * 26.0 + _wind_drift_accum * 0.55, vp.x * 0.72)
				var ey := vp.y * 0.78 - fposmod(_t * 32.0 + float(ei) * 39.0, vp.y * 0.58)
				var ea := 0.28 + 0.52 * (0.5 + 0.5 * sin(_t * 2.8 + float(ei)))
				draw_circle(Vector2(ex, ey), 4.6, Color(1.0, 0.76, 0.30, ea * 0.20))
				draw_circle(Vector2(ex, ey), 2.3, Color(1.0, 0.84, 0.42, ea * 0.70))
		elif weather_mood == "north_snow":
			for lp_n: Vector2 in [Vector2(vp.x * 0.41, vp.y * 0.42), Vector2(vp.x * 0.76, vp.y * 0.45)]:
				var flick := 0.86 + 0.14 * sin(_t * 6.4 + lp_n.x)
				draw_circle(lp_n, 28.0 * flick, Color(1.0, 0.56, 0.18, 0.14))
				draw_circle(lp_n, 10.0 * flick, Color(1.0, 0.84, 0.42, 0.32))
			# Dual-depth snowfall: far tiny crisp flakes + near larger soft-halo flakes
			for sf in 28:
				var sx_f := fposmod(float(sf) * 137.0 + _t * 34.0 + sin(_t * 1.1 + float(sf)) * 12.0 + _wind_drift_accum * 0.85, vp.x + 80.0) - 40.0
				var sy_f := fposmod(float(sf) * 79.0 + _t * 68.0, vp.y + 40.0) - 20.0
				draw_circle(Vector2(sx_f, sy_f), 1.35, Color(0.90, 0.95, 1.0, 0.38))
			for sn in 20:
				var sx_n := fposmod(float(sn) * 179.0 + _t * 64.0 + sin(_t * 1.7 + float(sn)) * 22.0 + _wind_drift_accum * 1.35, vp.x + 80.0) - 40.0
				var sy_n := fposmod(float(sn) * 97.0 + _t * 122.0, vp.y + 40.0) - 20.0
				var sr_n := 2.2 + float(sn % 3) * 0.75
				if absf(wind_blast_x) > 0.18:
					draw_line(Vector2(sx_n, sy_n), Vector2(sx_n - wind_blast_x * 16.0, sy_n - 5.0), Color(0.94, 0.98, 1.0, clampf(absf(wind_blast_x) * 0.45, 0.10, 0.42)), 1.6)
				draw_circle(Vector2(sx_n, sy_n), sr_n * 1.9, Color(0.92, 0.96, 1.0, 0.16))
				draw_circle(Vector2(sx_n, sy_n), sr_n, Color(0.95, 0.98, 1.0, 0.62))
