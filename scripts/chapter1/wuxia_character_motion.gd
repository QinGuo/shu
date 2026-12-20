extends RefCounted
class_name WuxiaCharacterMotion

## Reusable data-driven character locomotion & combat motion controller.
## Handles Idle, 6-frame Walk, 6-frame Run, and 7-pose Combat chaining starting with Jiang Yanqiu,
## while preserving zero-allocation sampling and consistent body scale + foot baseline across poses.

const TEX_JIANG_IDLE := "res://assets/art/chapter1_cast/jiang_idle_unified.webp"
const TEX_JIANG_LOCO := "res://assets/art/chapter1_cast/jiang_locomotion.webp"
const TEX_JIANG_DORSAL_IDLE := "res://assets/art/chapter1_cast/jiang_dorsal_idle.webp"
const TEX_JIANG_DORSAL_LOCO := "res://assets/art/chapter1_cast/jiang_dorsal_locomotion.webp"
const TEX_JIANG_COMBAT := "res://assets/art/chapter1_cast/hd2d_poses_jiang.webp"

const COMPANION_LOCOMOTION_PATHS := {
	"tinglan": "res://assets/art/chapter1_cast/tinglan_locomotion.webp",
	"xiaotang": "res://assets/art/chapter1_cast/xiaotang_locomotion.webp",
	"yunzhou": "res://assets/art/chapter1_cast/yunzhou_locomotion.webp",
	"chuxi": "res://assets/art/chapter1_cast/chuxi_locomotion.webp",
	"hongying": "res://assets/art/chapter1_cast/hongying_locomotion.webp",
	"moxiaosheng": "res://assets/art/chapter1_cast/moxiaosheng_locomotion.webp",
	"xiaozhige": "res://assets/art/chapter1_cast/xiaozhige_locomotion.webp",
	"ye_zhixian": "res://assets/art/chapter1_cast/ye_zhixian_locomotion.webp",
}

const RUN_ROW_REUSES_WALK := {}

const COMPANION_MOVES := {
	"tinglan": {
		"light_1": {"id": "light_1", "label": "寒霜点刺", "windup": 0.08, "active": 0.22, "recover": 0.14, "pose": "strike_a", "lunge": 24.0, "sfx": "wood_sword_clack", "arc_kind": "slash_h", "color": Color("#8ef6ff")},
		"light_2": {"id": "light_2", "label": "听雪回锋", "windup": 0.08, "active": 0.24, "recover": 0.14, "pose": "strike_b", "lunge": 28.0, "sfx": "wood_sword_clack", "arc_kind": "slash_up", "color": Color("#7ce8ff")},
		"light_3": {"id": "light_3", "label": "寒江映雪", "windup": 0.10, "active": 0.30, "recover": 0.18, "pose": "finisher", "lunge": 40.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#a8f4ff")},
		"heavy": {"id": "heavy", "label": "断冰重斩", "windup": 0.14, "active": 0.26, "recover": 0.18, "pose": "strike_b", "lunge": 34.0, "sfx": "counter_clang", "arc_kind": "slash_heavy", "color": Color("#7de8ff")},
		"finisher": {"id": "finisher", "label": "碧霄霜绝", "windup": 0.14, "active": 0.34, "recover": 0.22, "pose": "finisher", "lunge": 48.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#b4f6ff")},
		"guard": {"id": "guard", "label": "冰心护阵", "windup": 0.04, "active": 0.48, "recover": 0.12, "pose": "guard_brace", "lunge": -6.0, "sfx": "counter_clang", "arc_kind": "guard_ring", "color": Color("#9ef0ff")},
	},
	"xiaotang": {
		"light_1": {"id": "light_1", "label": "银针渡穴", "windup": 0.07, "active": 0.20, "recover": 0.14, "pose": "strike_a", "lunge": 18.0, "sfx": "wood_sword_clack", "arc_kind": "slash_h", "color": Color("#7ef5b4")},
		"light_2": {"id": "light_2", "label": "飞针辨脉", "windup": 0.08, "active": 0.22, "recover": 0.14, "pose": "strike_b", "lunge": 22.0, "sfx": "wood_sword_clack", "arc_kind": "slash_up", "color": Color("#5ee8a8")},
		"light_3": {"id": "light_3", "label": "青囊风露", "windup": 0.10, "active": 0.28, "recover": 0.18, "pose": "finisher", "lunge": 32.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#92f5c8")},
		"heavy": {"id": "heavy", "label": "百草震气", "windup": 0.13, "active": 0.25, "recover": 0.17, "pose": "strike_b", "lunge": 28.0, "sfx": "counter_clang", "arc_kind": "slash_heavy", "color": Color("#52d49c")},
		"finisher": {"id": "finisher", "label": "灵草花雨", "windup": 0.14, "active": 0.32, "recover": 0.20, "pose": "finisher", "lunge": 40.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#a8ffd4")},
		"guard": {"id": "guard", "label": "药香护身", "windup": 0.04, "active": 0.48, "recover": 0.12, "pose": "guard_brace", "lunge": -6.0, "sfx": "counter_clang", "arc_kind": "guard_ring", "color": Color("#8ef5c8")},
	},
	"yunzhou": {
		"light_1": {"id": "light_1", "label": "清墨点笔", "windup": 0.08, "active": 0.22, "recover": 0.14, "pose": "strike_a", "lunge": 20.0, "sfx": "wood_sword_clack", "arc_kind": "slash_h", "color": Color("#7cb2ff")},
		"light_2": {"id": "light_2", "label": "折扇生风", "windup": 0.08, "active": 0.24, "recover": 0.14, "pose": "strike_b", "lunge": 24.0, "sfx": "wood_sword_clack", "arc_kind": "slash_up", "color": Color("#9ec4ff")},
		"light_3": {"id": "light_3", "label": "沉剑破势", "windup": 0.10, "active": 0.30, "recover": 0.18, "pose": "finisher", "lunge": 36.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#b8d4ff")},
		"heavy": {"id": "heavy", "label": "松烟玄阵", "windup": 0.14, "active": 0.26, "recover": 0.18, "pose": "strike_b", "lunge": 32.0, "sfx": "counter_clang", "arc_kind": "slash_heavy", "color": Color("#6ea8f0")},
		"finisher": {"id": "finisher", "label": "文武定鼎", "windup": 0.14, "active": 0.34, "recover": 0.22, "pose": "finisher", "lunge": 44.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#cfe0ff")},
		"guard": {"id": "guard", "label": "玄机守御", "windup": 0.04, "active": 0.48, "recover": 0.12, "pose": "guard_brace", "lunge": -6.0, "sfx": "counter_clang", "arc_kind": "guard_ring", "color": Color("#8cb8ff")},
	},
	"chuxi": {
		"light_1": {"id": "light_1", "label": "拂荷", "windup": 0.08, "active": 0.22, "recover": 0.14, "pose": "strike_a", "lunge": 20.0, "sfx": "wood_sword_clack", "arc_kind": "slash_h", "color": Color("#58d8c2")},
		"light_2": {"id": "light_2", "label": "清涟叠浪", "windup": 0.08, "active": 0.24, "recover": 0.14, "pose": "strike_b", "lunge": 24.0, "sfx": "wood_sword_clack", "arc_kind": "slash_up", "color": Color("#f6a8c0")},
		"light_3": {"id": "light_3", "label": "孤山飞花", "windup": 0.10, "active": 0.30, "recover": 0.18, "pose": "finisher", "lunge": 36.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#58d8c2")},
		"heavy": {"id": "heavy", "label": "听雨擎澜", "windup": 0.13, "active": 0.25, "recover": 0.17, "pose": "strike_b", "lunge": 30.0, "sfx": "counter_clang", "arc_kind": "slash_heavy", "color": Color("#5ee2ca")},
		"finisher": {"id": "finisher", "label": "烟雨归荷", "windup": 0.14, "active": 0.32, "recover": 0.20, "pose": "finisher", "lunge": 42.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#f7b2c8")},
		"guard": {"id": "guard", "label": "青莲屏风", "windup": 0.04, "active": 0.48, "recover": 0.12, "pose": "guard_brace", "lunge": -6.0, "sfx": "counter_clang", "arc_kind": "guard_ring", "color": Color("#58d8c2")},
	},
	"hongying": {
		"light_1": {"id": "light_1", "label": "双刀·斩风", "windup": 0.07, "active": 0.20, "recover": 0.13, "pose": "strike_a", "lunge": 28.0, "sfx": "wood_sword_clack", "arc_kind": "slash_h", "color": Color("#e8422e")},
		"light_2": {"id": "light_2", "label": "灼锋上挑", "windup": 0.07, "active": 0.22, "recover": 0.13, "pose": "strike_b", "lunge": 34.0, "sfx": "wood_sword_clack", "arc_kind": "slash_up", "color": Color("#f4be42")},
		"light_3": {"id": "light_3", "label": "炽凰裂阵", "windup": 0.09, "active": 0.28, "recover": 0.17, "pose": "finisher", "lunge": 48.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#e8422e")},
		"heavy": {"id": "heavy", "label": "红缨·破阵", "windup": 0.12, "active": 0.25, "recover": 0.17, "pose": "strike_b", "lunge": 42.0, "sfx": "counter_clang", "arc_kind": "slash_heavy", "color": Color("#f4be42")},
		"finisher": {"id": "finisher", "label": "流火旋斩", "windup": 0.13, "active": 0.32, "recover": 0.20, "pose": "finisher", "lunge": 54.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#ff6b42")},
		"guard": {"id": "guard", "label": "横枪断流", "windup": 0.04, "active": 0.46, "recover": 0.12, "pose": "guard_brace", "lunge": -8.0, "sfx": "counter_clang", "arc_kind": "guard_ring", "color": Color("#e8422e")},
	},
	"moxiaosheng": {
		"light_1": {"id": "light_1", "label": "裂面掠影", "windup": 0.07, "active": 0.20, "recover": 0.13, "pose": "strike_a", "lunge": 30.0, "sfx": "wood_sword_clack", "arc_kind": "slash_h", "color": Color("#c8323a")},
		"light_2": {"id": "light_2", "label": "朱砂快刃", "windup": 0.07, "active": 0.22, "recover": 0.13, "pose": "strike_b", "lunge": 34.0, "sfx": "wood_sword_clack", "arc_kind": "slash_up", "color": Color("#e05a4a")},
		"light_3": {"id": "light_3", "label": "青城幻相", "windup": 0.10, "active": 0.30, "recover": 0.18, "pose": "finisher", "lunge": 42.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#6b3b58")},
		"heavy": {"id": "heavy", "label": "墨面反绞", "windup": 0.13, "active": 0.25, "recover": 0.17, "pose": "strike_b", "lunge": 36.0, "sfx": "counter_clang", "arc_kind": "slash_heavy", "color": Color("#4a2a3a")},
		"finisher": {"id": "finisher", "label": "一袖换面", "windup": 0.14, "active": 0.34, "recover": 0.22, "pose": "finisher", "lunge": 48.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#c8323a")},
		"guard": {"id": "guard", "label": "白面卸力", "windup": 0.04, "active": 0.46, "recover": 0.12, "pose": "guard_brace", "lunge": -8.0, "sfx": "counter_clang", "arc_kind": "guard_ring", "color": Color("#efe6d8")},
	},
	"xiaozhige": {
		"light_1": {"id": "light_1", "label": "玄铁横扫", "windup": 0.12, "active": 0.26, "recover": 0.18, "pose": "strike_a", "lunge": 22.0, "sfx": "counter_clang", "arc_kind": "slash_h", "color": Color("#b08a4a")},
		"light_2": {"id": "light_2", "label": "墨石重挑", "windup": 0.13, "active": 0.27, "recover": 0.19, "pose": "strike_b", "lunge": 24.0, "sfx": "counter_clang", "arc_kind": "slash_up", "color": Color("#8a6a3a")},
		"light_3": {"id": "light_3", "label": "天衡落锤", "windup": 0.15, "active": 0.32, "recover": 0.22, "pose": "finisher", "lunge": 30.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#c9a45a")},
		"heavy": {"id": "heavy", "label": "镇岳重劈", "windup": 0.18, "active": 0.30, "recover": 0.22, "pose": "strike_b", "lunge": 28.0, "sfx": "counter_clang", "arc_kind": "slash_heavy", "color": Color("#8a6a3a")},
		"finisher": {"id": "finisher", "label": "归寂封剑", "windup": 0.18, "active": 0.38, "recover": 0.26, "pose": "finisher", "lunge": 36.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#c9a45a")},
		"guard": {"id": "guard", "label": "横剑镇守", "windup": 0.05, "active": 0.52, "recover": 0.14, "pose": "guard_brace", "lunge": -4.0, "sfx": "counter_clang", "arc_kind": "guard_ring", "color": Color("#b08a4a")},
	},
	"ye_zhixian": {
		"light_1": {"id": "light_1", "label": "松风拂袖", "windup": 0.08, "active": 0.22, "recover": 0.14, "pose": "strike_a", "lunge": 24.0, "sfx": "wood_sword_clack", "arc_kind": "slash_h", "color": Color("#8ceec4")},
		"light_2": {"id": "light_2", "label": "青松点穴", "windup": 0.08, "active": 0.24, "recover": 0.14, "pose": "strike_b", "lunge": 28.0, "sfx": "wood_sword_clack", "arc_kind": "slash_up", "color": Color("#7ce8ff")},
		"light_3": {"id": "light_3", "label": "太极回岚", "windup": 0.10, "active": 0.30, "recover": 0.18, "pose": "finisher", "lunge": 38.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#ffe082")},
		"heavy": {"id": "heavy", "label": "苍松破势", "windup": 0.14, "active": 0.26, "recover": 0.18, "pose": "strike_b", "lunge": 34.0, "sfx": "counter_clang", "arc_kind": "slash_heavy", "color": Color("#7de8ff")},
		"finisher": {"id": "finisher", "label": "问天归真", "windup": 0.14, "active": 0.34, "recover": 0.22, "pose": "finisher", "lunge": 46.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#ffe282")},
		"guard": {"id": "guard", "label": "无极守中", "windup": 0.04, "active": 0.48, "recover": 0.12, "pose": "guard_brace", "lunge": -6.0, "sfx": "counter_clang", "arc_kind": "guard_ring", "color": Color("#9ef0cf")},
	},
}

const WALK_SPEED_DEFAULT := 215.0
const RUN_SPEED_DEFAULT := 395.0
const COMBO_WINDOW_SEC := 0.85

const JIANG_MOVES := {
	"light_1": {
		"id": "light_1", "label": "松风平斩",
		"windup": 0.08, "active": 0.22, "recover": 0.14,
		"pose": "strike_a", "lunge": 26.0,
		"sfx": "wood_sword_clack", "arc_kind": "slash_h", "color": Color("#66d9b8"),
	},
	"light_2": {
		"id": "light_2", "label": "挑云上斩",
		"windup": 0.08, "active": 0.24, "recover": 0.14,
		"pose": "strike_b", "lunge": 30.0,
		"sfx": "wood_sword_clack", "arc_kind": "slash_up", "color": Color("#7ce8ff"),
	},
	"light_3": {
		"id": "light_3", "label": "飞燕回风",
		"windup": 0.10, "active": 0.30, "recover": 0.18,
		"pose": "finisher", "lunge": 44.0,
		"sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#ffe082"),
	},
	"heavy": {
		"id": "heavy", "label": "破岳重斩",
		"windup": 0.14, "active": 0.26, "recover": 0.18,
		"pose": "strike_b", "lunge": 38.0,
		"sfx": "counter_clang", "arc_kind": "slash_heavy", "color": Color("#7de8ff"),
	},
	"finisher": {
		"id": "finisher", "label": "蜀山剑意·旋岚",
		"windup": 0.14, "active": 0.34, "recover": 0.22,
		"pose": "finisher", "lunge": 52.0,
		"sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#ffe282"),
	},
	"guard": {
		"id": "guard", "label": "横剑格挡",
		"windup": 0.04, "active": 0.48, "recover": 0.12,
		"pose": "guard_brace", "lunge": -8.0,
		"sfx": "counter_clang", "arc_kind": "guard_ring", "color": Color("#9ef0cf"),
	},
}

const GENERIC_MOVES := {
	"light_1": {"id": "light_1", "label": "试招轻击", "windup": 0.08, "active": 0.22, "recover": 0.14, "pose": "strike_a", "lunge": 22.0, "sfx": "wood_sword_clack", "arc_kind": "slash_h", "color": Color("#8ceec4")},
	"light_2": {"id": "light_2", "label": "顺势连斩", "windup": 0.08, "active": 0.24, "recover": 0.14, "pose": "strike_b", "lunge": 26.0, "sfx": "wood_sword_clack", "arc_kind": "slash_up", "color": Color("#7ce8ff")},
	"light_3": {"id": "light_3", "label": "收势回锋", "windup": 0.10, "active": 0.30, "recover": 0.18, "pose": "finisher", "lunge": 38.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#ffe082")},
	"heavy": {"id": "heavy", "label": "破势重击", "windup": 0.14, "active": 0.26, "recover": 0.18, "pose": "strike_b", "lunge": 34.0, "sfx": "counter_clang", "arc_kind": "slash_heavy", "color": Color("#7de8ff")},
	"finisher": {"id": "finisher", "label": "绝学试锋", "windup": 0.14, "active": 0.34, "recover": 0.22, "pose": "finisher", "lunge": 46.0, "sfx": "combo_gong", "arc_kind": "whirl", "color": Color("#ffe282")},
	"guard": {"id": "guard", "label": "架兵护身", "windup": 0.04, "active": 0.48, "recover": 0.12, "pose": "guard_brace", "lunge": -6.0, "sfx": "counter_clang", "arc_kind": "guard_ring", "color": Color("#9ef0cf")},
}

var char_id: String = "jiang"
var state: String = "idle" # idle, walk, run, attack, guard
var run_mode: bool = false
var dorsal_mode: bool = false
var is_running_step: bool = false
var anim_time: float = 0.0
var frame_idx: int = 0
var last_step_frame: int = -1
var combo_step: int = 0
var combo_window_timer: float = 0.0
var action_id: String = ""
var action_elapsed: float = 0.0
var action_lunge_applied: bool = false
var active_vfx_emitted: bool = false

var _profile: Dictionary = {}
var _atlas_cache: Dictionary = {}


static func get_profile(cid: String) -> Dictionary:
	var key := "jiang" if cid.is_empty() or cid == "jiang" or cid == "jiang_mirror" else cid
	if key == "jiang":
		return {
			"id": "jiang",
			"natural_facing": 1.0,
			"visual_h": 156.0,
			"walk_speed": WALK_SPEED_DEFAULT,
			"run_speed": RUN_SPEED_DEFAULT,
			"idle": {
				"tex": TEX_JIANG_IDLE,
				"region": Rect2(),
				"body_ref_h": 0.0,
				"foot_pad_px": 0.0,
			},
			"dorsal_idle": {
				"tex": TEX_JIANG_DORSAL_IDLE,
				"region": Rect2(),
				"body_ref_h": 0.0,
				"foot_pad_px": 0.0,
			},
			"locomotion": {
				"tex": TEX_JIANG_LOCO,
				"cell_w": 256.0,
				"cell_h": 288.0,
				"body_ref_h": 236.0,
				"run_body_ref_h": 224.0,
				"foot_y": 276.0,
				"walk_row": 0,
				"walk_frames": 6,
				"walk_fps": 9.0,
				"run_row": 1,
				"run_frames": 6,
				"run_fps": 13.5,
			},
			"dorsal_locomotion": {
				"tex": TEX_JIANG_DORSAL_LOCO,
				"cell_w": 256.0,
				"cell_h": 288.0,
				"body_ref_h": 236.0,
				"run_body_ref_h": 224.0,
				"foot_y": 276.0,
				"walk_row": 0,
				"walk_frames": 6,
				"walk_fps": 9.0,
				"run_row": 1,
				"run_frames": 6,
				"run_fps": 13.5,
			},
			"combat": {
				"tex": TEX_JIANG_COMBAT,
				"cell_w": 512.0,
				"cell_h": 544.0,
				"body_ref_h": 420.0,
				"foot_y": 514.0,
				"poses": {
					"windup": Rect2(138, 108, 283, 406),
					"strike_a": Rect2(571, 93, 443, 422),
					"strike_b": Rect2(1096, 91, 375, 424),
					"finisher": Rect2(1567, 95, 450, 420),
					"turn_back": Rect2(2164, 74, 370, 441),
					"guard_brace": Rect2(2677, 87, 317, 428),
					"hit_recoil": Rect2(3115, 102, 377, 412),
				},
			},
			"moves": JIANG_MOVES,
		}
	return {}


static func get_combat_fallback(cid: String, cast_spec: Dictionary) -> Dictionary:
	var prof := get_profile(cid)
	if not prof.is_empty():
		return prof
	var idle_tex := str(cast_spec.get("tex", ""))
	var idle_reg: Rect2 = cast_spec.get("region", Rect2()) as Rect2
	var visual_h := float(cast_spec.get("visual_h", 156.0))
	var nat_f := float(cast_spec.get("natural_facing", 1.0))
	var ref_h := idle_reg.size.y if idle_reg.size.y > 0.0 else 360.0

	var out := {
		"id": cid,
		"natural_facing": nat_f,
		"visual_h": visual_h,
		"walk_speed": WALK_SPEED_DEFAULT,
		"run_speed": RUN_SPEED_DEFAULT,
		"idle": {
			"tex": idle_tex,
			"region": idle_reg,
			"body_ref_h": ref_h,
			"foot_pad_px": 0.0,
		},
		"moves": GENERIC_MOVES,
	}

	var pose_tex := ""
	var row_idx := -1
	var cell_w := 512.0
	var row_h := 544.0
	var reg_h := 526.0
	var body_ref := 410.0
	match cid:
		"tinglan":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_combat_poses.webp"
			row_idx = 0
			cell_w = 900.0
			row_h = 926.0
			reg_h = 926.0
			body_ref = 847.0
		"xiaotang":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_allies.webp"
			row_idx = 0
			body_ref = 425.0
		"yunzhou":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_allies.webp"
			row_idx = 1
			body_ref = 426.0
		"uncle_guantao":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_allies.webp"
			row_idx = 2
			body_ref = 424.0
		"ye_zhixian":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_allies.webp"
			row_idx = 2
			body_ref = 424.0
		"chuxi":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_heroines.webp"
			row_idx = 0
			cell_w = 384.0
			row_h = 408.0
			reg_h = 396.0
			body_ref = 294.8
		"hongying":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_heroines.webp"
			row_idx = 2
			cell_w = 384.0
			row_h = 408.0
			reg_h = 396.0
			body_ref = 284.1
		"moxiaosheng":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_villains.webp"
			row_idx = 0
			cell_w = 384.0
			row_h = 408.0
			reg_h = 396.0
			body_ref = 362.0
		"xiaozhige":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_villains.webp"
			row_idx = 1
			cell_w = 384.0
			row_h = 408.0
			reg_h = 396.0
			body_ref = 342.0
		"lu_chenzhou":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_rivals.webp"
			row_idx = 0
			body_ref = 380.0
		"xie_qingqiu":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_rivals.webp"
			row_idx = 1
			body_ref = 382.0
		"boss_xuanxiao":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_bosses.webp"
			row_idx = 0
			body_ref = 385.0
		"boss_cangyuan":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_bosses.webp"
			row_idx = 1
			body_ref = 380.0
		"jinjiang_archer":
			pose_tex = "res://assets/art/chapter1_cast/hd2d_poses_bosses.webp"
			row_idx = 2
			body_ref = 386.0

	if COMPANION_LOCOMOTION_PATHS.has(cid):
		out["locomotion"] = {
			"tex": str(COMPANION_LOCOMOTION_PATHS[cid]),
			"cell_w": 256.0,
			"cell_h": 288.0,
			"body_ref_h": 236.0,
			"run_body_ref_h": 224.0,
			"foot_y": 276.0,
			"walk_row": 0,
			"walk_frames": 6,
			"walk_fps": 9.0,
			"run_row": 1,
			"run_frames": 6,
			"run_fps": 15.5 if RUN_ROW_REUSES_WALK.has(cid) else 13.5,
		}
	if COMPANION_MOVES.has(cid):
		out["moves"] = (COMPANION_MOVES[cid] as Dictionary).duplicate(true)

	if not pose_tex.is_empty() and row_idx >= 0:
		const KEYS := ["windup", "strike_a", "strike_b", "finisher", "turn_back", "guard_brace", "hit_recoil"]
		var poses := {}
		var oy := float(row_idx) * row_h
		for col_i in KEYS.size():
			poses[KEYS[col_i]] = Rect2(float(col_i) * cell_w, oy, cell_w, reg_h)
		out["combat"] = {
			"tex": pose_tex,
			"cell_w": cell_w,
			"cell_h": reg_h,
			"body_ref_h": body_ref,
			"foot_y": reg_h,
			"poses": poses,
		}
	return out


func set_character(cid: String, cast_spec: Dictionary = {}) -> void:
	var target_id := "jiang" if cid.is_empty() else cid
	char_id = target_id
	_profile = get_combat_fallback(target_id, cast_spec)
	state = "idle"
	action_id = ""
	action_elapsed = 0.0
	combo_step = 0
	combo_window_timer = 0.0
	frame_idx = 0
	last_step_frame = -1
	dorsal_mode = false
	_atlas_cache.clear()


func update_dorsal_from_dir(move_dir: Vector2) -> void:
	var lsq := move_dir.length_squared()
	if lsq < 0.0004:
		return
	var dlen := sqrt(lsq)
	if move_dir.y < -0.28 * dlen:
		dorsal_mode = true
	elif move_dir.y > -0.08 * dlen:
		dorsal_mode = false


func current_move_speed(shift_held: bool, click_run: bool) -> float:
	var walk_spd := float(_profile.get("walk_speed", WALK_SPEED_DEFAULT))
	var run_spd := float(_profile.get("run_speed", RUN_SPEED_DEFAULT))
	var want_run := run_mode or shift_held or click_run
	return run_spd if want_run else walk_spd


func has_locomotion_sheet() -> bool:
	return _profile.has("locomotion")


static func has_character_locomotion_sheet(cid: String) -> bool:
	var key := "jiang" if cid.is_empty() or cid == "jiang" or cid == "jiang_mirror" else cid
	return key == "jiang" or COMPANION_LOCOMOTION_PATHS.has(key)


func is_action_locked() -> bool:
	return state == "attack" or state == "guard"


func trigger_attack(kind: String) -> Dictionary:
	var moves: Dictionary = _profile.get("moves", GENERIC_MOVES) as Dictionary
	var chosen_id := ""
	if kind == "light":
		var chain := ["light_1", "light_2", "light_3"]
		var idx := combo_step % chain.size() if combo_window_timer > 0.0 else 0
		chosen_id = chain[idx]
		combo_step = (idx + 1) % chain.size()
	elif moves.has(kind):
		chosen_id = kind
		combo_step = 0
	else:
		chosen_id = "light_1"

	var move_meta := (moves.get(chosen_id, {}) as Dictionary).duplicate()
	if move_meta.is_empty():
		return {}
	action_id = chosen_id
	action_elapsed = 0.0
	action_lunge_applied = false
	active_vfx_emitted = false
	state = "guard" if chosen_id == "guard" else "attack"
	combo_window_timer = COMBO_WINDOW_SEC + float(move_meta.get("windup", 0.08)) + float(move_meta.get("active", 0.22))
	return move_meta


func step(delta: float, is_moving: bool, want_run: bool) -> Dictionary:
	var events := {"footstep": false, "step_running": false, "vfx_move": {}, "lunge_px": 0.0}
	anim_time += delta
	if combo_window_timer > 0.0:
		combo_window_timer = maxf(0.0, combo_window_timer - delta)
		if combo_window_timer <= 0.0:
			combo_step = 0

	if state == "attack" or state == "guard":
		var moves: Dictionary = _profile.get("moves", GENERIC_MOVES) as Dictionary
		var mv: Dictionary = moves.get(action_id, {}) as Dictionary
		if mv.is_empty():
			state = "idle"
		else:
			action_elapsed += delta
			var t_wu := float(mv.get("windup", 0.08))
			var t_ac := float(mv.get("active", 0.24))
			var t_rec := float(mv.get("recover", 0.14))
			if action_elapsed >= t_wu and not active_vfx_emitted:
				active_vfx_emitted = true
				events["vfx_move"] = mv
				if not action_lunge_applied:
					action_lunge_applied = true
					events["lunge_px"] = float(mv.get("lunge", 0.0))
			if action_elapsed >= t_wu + t_ac + t_rec:
				action_id = ""
				action_elapsed = 0.0
				state = "idle"
			else:
				return events

	if is_moving:
		is_running_step = want_run
		state = "run" if want_run else "walk"
		var loco: Dictionary = _profile.get("locomotion", {}) as Dictionary
		if not loco.is_empty():
			var fps := float(loco.get("run_fps", 13.5)) if want_run else float(loco.get("walk_fps", 9.0))
			var fcount := maxi(1, int(loco.get("run_frames", 6) if want_run else loco.get("walk_frames", 6)))
			frame_idx = int(floor(anim_time * fps)) % fcount
			if frame_idx != last_step_frame:
				last_step_frame = frame_idx
				if frame_idx == 0 or frame_idx == 3:
					events["footstep"] = true
					events["step_running"] = want_run
		else:
			var step_half := int(floor(anim_time * (14.0 if want_run else 10.0) / PI))
			if step_half != last_step_frame:
				last_step_frame = step_half
				events["footstep"] = true
				events["step_running"] = want_run
	else:
		is_running_step = false
		state = "idle"
		frame_idx = 0
		last_step_frame = -1
	return events


static func authored_atlas_scale(tex: Texture2D) -> float:
	if tex == null:
		return 1.0
	var rp := tex.resource_path
	var auth_w := 0.0
	if rp.ends_with("_locomotion.webp") or rp.ends_with("park_unified_cast_6.webp"):
		auth_w = 1536.0
	elif rp.ends_with("hd2d_poses_park_beasts.webp"):
		auth_w = 1024.0
	elif rp.ends_with("hd2d_poses_heroines.webp") or rp.ends_with("hd2d_poses_villains.webp"):
		auth_w = 2688.0
	elif rp.ends_with("hd2d_poses_jiang.webp") or rp.ends_with("hd2d_poses_allies.webp") or rp.ends_with("hd2d_poses_rivals.webp") or rp.ends_with("hd2d_poses_bosses.webp"):
		auth_w = 3584.0
	if auth_w > 0.0:
		return maxf(0.25, float(tex.get_width()) / auth_w)
	return 1.0


func sample_frame(tex_loader: Callable) -> Dictionary:
	var visual_h := float(_profile.get("visual_h", 156.0))
	var nat_f := float(_profile.get("natural_facing", 1.0))

	if (state == "attack" or state == "guard") and _profile.has("combat"):
		var combat: Dictionary = _profile.get("combat", {}) as Dictionary
		var moves: Dictionary = _profile.get("moves", GENERIC_MOVES) as Dictionary
		var mv: Dictionary = moves.get(action_id, {}) as Dictionary
		var t_wu := float(mv.get("windup", 0.08))
		var t_ac := float(mv.get("active", 0.24))
		var poses: Dictionary = combat.get("poses", {}) as Dictionary
		var pose_key := str(mv.get("pose", "strike_a"))
		if action_elapsed < t_wu and poses.has("windup"):
			pose_key = "windup"
		elif action_elapsed >= t_wu + t_ac and poses.has("windup") and state == "attack":
			pose_key = str(mv.get("pose", "strike_a"))
		var reg: Rect2 = poses.get(pose_key, Rect2()) as Rect2
		var tex_path := str(combat.get("tex", ""))
		var base_c: Texture2D = tex_loader.call(tex_path) as Texture2D if not tex_path.is_empty() else null
		var sc_c := authored_atlas_scale(base_c)
		var s_reg := Rect2(reg.position * sc_c, reg.size * sc_c)
		var atl := _get_atlas(tex_loader, tex_path, s_reg)
		if atl != null and s_reg.size.y > 1.0:
			var ref_h := float(combat.get("body_ref_h", reg.size.y)) * sc_c
			var px_scale := visual_h / maxf(1.0, ref_h)
			var sz := s_reg.size * px_scale
			var rot := 0.0
			var sc := Vector2.ONE
			if action_elapsed < t_wu:
				rot = -0.05
				sc = Vector2(1.03, 0.96)
			elif action_elapsed < t_wu + t_ac:
				var p := (action_elapsed - t_wu) / maxf(0.01, t_ac)
				rot = lerpf(0.06, 0.0, p) if state == "attack" else 0.0
				sc = Vector2(lerpf(1.06, 1.0, p), lerpf(0.95, 1.0, p))
			return {
				"tex": atl,
				"tex_path": tex_path,
				"region_uv": _atlas_region_uv(tex_loader, tex_path, s_reg),
				"size": sz,
				"foot_offset_y": 0.0,
				"scale_mod": sc,
				"rot": rot,
				"natural_facing": nat_f,
				"state": state,
				"frame_idx": 0,
			}

	if (state == "walk" or state == "run") and _profile.has("locomotion"):
		var use_d_loco := dorsal_mode and _profile.has("dorsal_locomotion")
		var loco: Dictionary = _profile.get("dorsal_locomotion" if use_d_loco else "locomotion", {}) as Dictionary
		var tex_path := str(loco.get("tex", ""))
		var base_l: Texture2D = tex_loader.call(tex_path) as Texture2D if not tex_path.is_empty() else null
		var sc_l := authored_atlas_scale(base_l)
		var cw := float(loco.get("cell_w", 256.0)) * sc_l
		var ch := float(loco.get("cell_h", 288.0)) * sc_l
		var fy := float(loco.get("foot_y", 276.0)) * sc_l
		var row := int(loco.get("run_row", 1) if state == "run" else loco.get("walk_row", 0))
		var reg := Rect2(float(frame_idx) * cw, float(row) * ch, cw, ch)
		var atl := _get_atlas(tex_loader, tex_path, reg)
		if atl != null:
			# Keep head/torso scale constant across Walk (236) and leaned Run (224); run scales slightly tighter vertically
			var ref_h := float(loco.get("body_ref_h", 236.0)) * sc_l
			var px_scale := visual_h / maxf(1.0, ref_h)
			var sz := reg.size * px_scale
			var foot_off := (ch - fy) * px_scale
			return {
				"tex": atl,
				"tex_path": tex_path,
				"region_uv": _atlas_region_uv(tex_loader, tex_path, reg),
				"size": sz,
				"foot_offset_y": foot_off,
				"scale_mod": Vector2.ONE,
				"rot": 0.0,
				"natural_facing": nat_f,
				"state": state,
				"frame_idx": frame_idx,
			}

	var use_d_idle := dorsal_mode and _profile.has("dorsal_idle")
	var idle: Dictionary = _profile.get("dorsal_idle" if use_d_idle else "idle", {}) as Dictionary
	var i_path := str(idle.get("tex", TEX_JIANG_IDLE))
	var i_reg: Rect2 = idle.get("region", Rect2()) as Rect2
	var base_i: Texture2D = tex_loader.call(i_path) as Texture2D if not i_path.is_empty() else null
	var sc_i := authored_atlas_scale(base_i)
	if i_reg.size.x > 0.0 and i_reg.size.y > 0.0:
		i_reg = Rect2(i_reg.position * sc_i, i_reg.size * sc_i)
	var tex_out := _get_atlas(tex_loader, i_path, i_reg)
	var t_sz := tex_out.get_size() if tex_out != null else Vector2(110.0, visual_h)
	var i_ref_h := float(idle.get("body_ref_h", 0.0))
	if i_ref_h <= 1.0:
		i_ref_h = t_sz.y
	else:
		i_ref_h *= sc_i
	var px_sc := visual_h / maxf(1.0, i_ref_h)
	var sz_idle := t_sz * px_sc
	var breath := sin(anim_time * 2.1)
	var bob_mod := Vector2(1.0 - breath * 0.008, 1.0 + breath * 0.012) if state == "idle" else Vector2.ONE
	var rot_idle := 0.0
	var foot_pad := float(idle.get("foot_pad_px", 0.0)) * sc_i * px_sc
	if state == "walk" or state == "run":
		var phase := anim_time * (14.5 if state == "run" else 10.5)
		foot_pad -= absf(sin(phase)) * (8.0 if state == "run" else 4.5)
		rot_idle = sin(phase) * (0.045 if state == "run" else 0.025)
	elif state == "attack" or state == "guard":
		rot_idle = 0.08 if state == "attack" else -0.04
	return {
		"tex": tex_out,
		"tex_path": i_path,
		"region_uv": _atlas_region_uv(tex_loader, i_path, i_reg),
		"size": sz_idle,
		"foot_offset_y": foot_pad,
		"scale_mod": bob_mod,
		"rot": rot_idle,
		"natural_facing": nat_f,
		"state": state,
		"frame_idx": frame_idx,
	}


func _atlas_region_uv(tex_loader: Callable, tex_path: String, reg: Rect2) -> Vector4:
	if reg.size.x <= 0.0 or reg.size.y <= 0.0:
		return Vector4(0.0, 0.0, 1.0, 1.0)
	var base: Texture2D = tex_loader.call(tex_path) as Texture2D
	if base == null:
		return Vector4(0.0, 0.0, 1.0, 1.0)
	var tw := maxf(1.0, float(base.get_width()))
	var th := maxf(1.0, float(base.get_height()))
	return Vector4(reg.position.x / tw, reg.position.y / th, reg.size.x / tw, reg.size.y / th)


func _get_atlas(tex_loader: Callable, tex_path: String, reg: Rect2) -> Texture2D:
	if tex_path.is_empty():
		return null
	var base: Texture2D = tex_loader.call(tex_path) as Texture2D
	if base == null:
		return null
	if reg.size.x <= 0.0 or reg.size.y <= 0.0:
		return base
	var key := "%s|%d,%d,%d,%d" % [tex_path, int(reg.position.x), int(reg.position.y), int(reg.size.x), int(reg.size.y)]
	if _atlas_cache.has(key):
		return _atlas_cache[key] as Texture2D
	var atl := AtlasTexture.new()
	atl.atlas = base
	atl.region = reg
	_atlas_cache[key] = atl
	return atl
