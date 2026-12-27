extends RefCounted
class_name ShushanPuzzleDirector

## 「蜀山残局谱」16 关宗师战棋残局：限定回合巧用地形玄机、破蓄碎盾、名宿助阵与二阶合击破阵。

const SAVE_PATH := "user://shu_puzzles_v1.json"
const CourtyardHumanRules := preload("res://scripts/chapter1/courtyard_human_rules.gd")
const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const ScenicStage := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")

const PUZZLES: Array[Dictionary] = [
	{
		"id": "pz_rain_knockback",
		"num": 1,
		"title": "一 · 听雨借势",
		"stage_id": "stage_tingyu_rain",
		"stage_name": "听雨回廊 · 烟雨青石庭",
		"hour": "申时",
		"round_limit": 2,
		"companion_id": "tinglan",
		"awaken_combo": false,
		"start_qi": 85,
		"reward_silver": 80,
		"hint": "善用挑月破蓄或湿石震退，两回合内合击清场！",
		"open_log": "【残局一 · 听雨借势】雨廊对手已蓄大招，限 2 回合内破蓄并全灭敌阵！",
		"obstacles": [[2, 0], [3, 4]],
		"barricades": [{"id": "wooden_gate", "name": "湿石木栅", "pos": [2, 3], "hp": 5, "max_hp": 5}],
		"hero_pos": [1, 2],
		"hero_hp": 38,
		"hero_max_hp": 38,
		"ally_pos": [1, 1],
		"ally_hp": 26,
		"ally_max_hp": 26,
		"enemies": [
			{
				"id": "shushan_rival",
				"name": "青松外院剑客",
				"short_name": "剑客",
				"team": "enemy",
				"role": "raider",
				"weapon": "sword",
				"advances": true,
				"pos": [3, 2],
				"hp": 14,
				"max_hp": 14,
				"shield": 0,
				"charging": true,
				"attack": {"label": "听雨穿步", "effect": "strike", "range": 1, "damage": 4},
			},
			{
				"id": "staff_disciple",
				"name": "演武棍童",
				"short_name": "棍童",
				"team": "enemy",
				"role": "flanker",
				"weapon": "staff",
				"advances": true,
				"pos": [3, 1],
				"hp": 10,
				"max_hp": 10,
				"shield": 0,
				"charging": false,
				"attack": {"label": "平沙落棍", "effect": "strike", "range": 1, "damage": 3},
			},
		],
	},
	{
		"id": "pz_bamboo_combo",
		"num": 2,
		"title": "二 · 竹亭合击",
		"stage_id": "stage_bamboo_pavilion",
		"stage_name": "墨竹棋亭 · 石盘对局",
		"hour": "午时",
		"round_limit": 2,
		"companion_id": "yunzhou",
		"awaken_combo": true,
		"start_qi": 90,
		"reward_silver": 80,
		"hint": "砚秋与云舟相邻发动「万墨镇玄阵」十字清场！",
		"open_log": "【残局二 · 竹亭合击】墨竹石盘双剑合围，限 2 回合借二阶合击「万墨镇玄阵」速胜！",
		"obstacles": [[2, 0], [3, 3]],
		"barricades": [{"id": "wooden_gate", "name": "竹林棋案", "pos": [2, 3], "hp": 5, "max_hp": 5}],
		"hero_pos": [1, 2],
		"hero_hp": 38,
		"hero_max_hp": 38,
		"ally_pos": [1, 1],
		"ally_hp": 26,
		"ally_max_hp": 26,
		"enemies": [
			{
				"id": "jiangnan_duelist",
				"name": "江南名剑客",
				"short_name": "剑客",
				"team": "enemy",
				"role": "raider",
				"weapon": "sword",
				"advances": true,
				"pos": [3, 2],
				"hp": 16,
				"max_hp": 16,
				"shield": 0,
				"charging": false,
				"attack": {"label": "烟雨快剑", "effect": "strike", "range": 1, "damage": 4},
			},
			{
				"id": "xihu_flute_scholar",
				"name": "西湖琴客",
				"short_name": "琴客",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [3, 1],
				"hp": 13,
				"max_hp": 13,
				"shield": 0,
				"charging": false,
				"attack": {"label": "碧波断音", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
	},
	{
		"id": "pz_qingcheng_shatter",
		"num": 3,
		"title": "三 · 青城破盾",
		"stage_id": "stage_qingcheng_gate",
		"stage_name": "青城山门 · 苍崖古阶",
		"hour": "辰时",
		"round_limit": 3,
		"companion_id": "tinglan",
		"awaken_combo": true,
		"start_qi": 90,
		"reward_silver": 80,
		"hint": "先以破蓄或二阶合击碎盾，再集火后排神射！",
		"open_log": "【残局三 · 青城破盾】厚盾古卫把守山阶且正蓄势，限 3 回合内碎盾清敌！",
		"obstacles": [[2, 0], [3, 4]],
		"barricades": [{"id": "wooden_gate", "name": "青城石栏", "pos": [2, 3], "hp": 6, "max_hp": 6}],
		"hero_pos": [1, 2],
		"hero_hp": 40,
		"hero_max_hp": 40,
		"ally_pos": [1, 3],
		"ally_hp": 28,
		"ally_max_hp": 28,
		"enemies": [
			{
				"id": "ch2_altar_guard",
				"name": "古坛守盾卫",
				"short_name": "盾卫",
				"team": "enemy",
				"role": "vanguard",
				"weapon": "blade",
				"advances": true,
				"pos": [3, 2],
				"hp": 18,
				"max_hp": 18,
				"shield": 3,
				"charging": true,
				"attack": {"label": "山门重斩", "effect": "strike", "range": 1, "damage": 5},
			},
			{
				"id": "jinjiang_archer",
				"name": "锦江神射手",
				"short_name": "射手",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 1],
				"hp": 12,
				"max_hp": 12,
				"shield": 0,
				"charging": false,
				"attack": {"label": "连珠远射", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
	},
	{
		"id": "pz_autumn_drum",
		"num": 4,
		"title": "四 · 秋台借鼓",
		"stage_id": "stage_autumn_arena",
		"stage_name": "蜀山秋场 · 金秋大比",
		"hour": "酉时",
		"round_limit": 3,
		"companion_id": "xiaotang",
		"awaken_combo": true,
		"start_qi": 90,
		"reward_silver": 80,
		"hint": "借小棠「青囊回春阵」稳血并抢占战鼓连斩！",
		"open_log": "【残局四 · 秋台借鼓】残血迎战西川刀主陆沉舟，限 3 回合内反守为胜！",
		"obstacles": [[2, 0], [3, 0]],
		"barricades": [{"id": "wooden_gate", "name": "金秋木栅", "pos": [2, 3], "hp": 5, "max_hp": 5}],
		"hero_pos": [1, 2],
		"hero_hp": 20,
		"hero_max_hp": 40,
		"ally_pos": [1, 1],
		"ally_hp": 28,
		"ally_max_hp": 28,
		"enemies": [
			{
				"id": "ch2_lu_chenzhou",
				"name": "西川刀主·陆沉舟",
				"short_name": "陆沉舟",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"advances": true,
				"pos": [3, 2],
				"hp": 20,
				"max_hp": 20,
				"shield": 0,
				"charging": true,
				"attack": {"label": "断水重刀", "effect": "strike", "range": 1, "damage": 5},
			},
			{
				"id": "blade_disciple",
				"name": "松门刀客",
				"short_name": "刀客",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [3, 3],
				"hp": 14,
				"max_hp": 14,
				"shield": 0,
				"charging": false,
				"attack": {"label": "斩雪刀", "effect": "strike", "range": 1, "damage": 4},
			},
		],
	},
	{
		"id": "pz_altar_endgame",
		"num": 5,
		"title": "五 · 苍玄残局",
		"stage_id": "stage_cangxuan_altar",
		"stage_name": "江南名山 · 苍玄古剑坛",
		"hour": "子时",
		"round_limit": 3,
		"companion_id": "tinglan",
		"awaken_combo": true,
		"start_qi": 100,
		"reward_silver": 80,
		"hint": "三回合限时终局：碎盾破蓄接霜剑破霄一举定鼎！",
		"open_log": "【残局五 · 苍玄残局】古剑坛主护盾蓄势压阵，限 3 回合内连破剑主与护卫！",
		"obstacles": [[2, 0], [3, 4]],
		"barricades": [{"id": "wooden_gate", "name": "古坛石柱", "pos": [2, 3], "hp": 6, "max_hp": 6}],
		"hero_pos": [1, 2],
		"hero_hp": 42,
		"hero_max_hp": 42,
		"ally_pos": [1, 1],
		"ally_hp": 30,
		"ally_max_hp": 30,
		"enemies": [
			{
				"id": "ch2_cangyuan_boss",
				"name": "苍玄剑主·剑灵",
				"short_name": "苍玄剑主",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"advances": true,
				"pos": [3, 2],
				"hp": 26,
				"max_hp": 26,
				"shield": 3,
				"charging": true,
				"attack": {"label": "苍玄剑罡", "effect": "strike", "range": 1, "damage": 6},
			},
			{
				"id": "ch2_altar_guard",
				"name": "古坛剑卫",
				"short_name": "剑卫",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 2],
				"hp": 12,
				"max_hp": 12,
				"shield": 0,
				"charging": false,
				"attack": {"label": "古碑剑气", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
	},
	{
		"id": "pz_wanli_river_push",
		"num": 6,
		"title": "六 · 锦江震浪",
		"stage_id": "stage_chengdu_wanli",
		"stage_name": "锦官城 · 万里桥江岸",
		"hour": "申时",
		"round_limit": 2,
		"companion_id": "yunzhou",
		"awaken_combo": false,
		"start_qi": 85,
		"reward_silver": 90,
		"hint": "借万里桥「逼水临江」地形：震退江栏敌手触发逼水+5重创并顺势清场！",
		"open_log": "【残局六 · 锦江震浪】桥边江栏近在眼前，限 2 回合内震浪逼水斩落二敌！",
		"obstacles": [[0, 0], [5, 4]],
		"barricades": [{"id": "wooden_gate", "name": "渡口木栏", "pos": [4, 2], "hp": 5, "max_hp": 5}],
		"hero_pos": [2, 1],
		"hero_hp": 40,
		"hero_max_hp": 40,
		"ally_pos": [1, 1],
		"ally_hp": 28,
		"ally_max_hp": 28,
		"enemies": [
			{
				"id": "blade_disciple",
				"name": "江桥重刀手",
				"short_name": "刀手",
				"team": "enemy",
				"role": "breaker",
				"weapon": "blade",
				"advances": true,
				"pos": [2, 0],
				"hp": 15,
				"max_hp": 15,
				"shield": 0,
				"charging": true,
				"attack": {"label": "横江断桥斩", "effect": "strike", "range": 1, "damage": 5},
			},
			{
				"id": "jinjiang_archer",
				"name": "桥头弓手",
				"short_name": "弓手",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [3, 4],
				"hp": 12,
				"max_hp": 12,
				"shield": 0,
				"charging": false,
				"attack": {"label": "江风飞箭", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
	},
	{
		"id": "pz_pine_stele_flaw",
		"num": 7,
		"title": "七 · 古碑剑意",
		"stage_id": "stage_pine_cliff",
		"stage_name": "松崖 · 云海剑碑",
		"hour": "卯时",
		"round_limit": 2,
		"companion_id": "tinglan",
		"awaken_combo": false,
		"start_qi": 90,
		"reward_silver": 90,
		"hint": "抢占松崖「古碑剑意」灵格[2,1]/[3,1]，攻击+25%并先叠破绽，一举破盾斩敌！",
		"open_log": "【残局七 · 古碑剑意】松风剑意锋锐，抢占古碑灵格叠破绽，限 2 回合内速破重盾！",
		"obstacles": [[0, 3], [4, 4]],
		"barricades": [{"id": "wooden_gate", "name": "松崖石柱", "pos": [2, 3], "hp": 5, "max_hp": 5}],
		"hero_pos": [1, 1],
		"hero_hp": 40,
		"hero_max_hp": 40,
		"ally_pos": [1, 2],
		"ally_hp": 28,
		"ally_max_hp": 28,
		"enemies": [
			{
				"id": "ch2_altar_guard",
				"name": "碑前重盾卫",
				"short_name": "重盾卫",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"advances": true,
				"pos": [3, 2],
				"hp": 18,
				"max_hp": 18,
				"shield": 3,
				"charging": true,
				"attack": {"label": "沉岳崩拳", "effect": "strike", "range": 1, "damage": 5},
			},
			{
				"id": "blade_disciple",
				"name": "断崖刀客",
				"short_name": "刀客",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 1],
				"hp": 13,
				"max_hp": 13,
				"shield": 0,
				"charging": false,
				"attack": {"label": "惊风斜劈", "effect": "strike", "range": 1, "damage": 4},
			},
		],
	},
	{
		"id": "pz_westlake_lotus_stride",
		"num": 8,
		"title": "八 · 西湖踏荷",
		"stage_id": "stage_hangzhou_westlake",
		"stage_name": "杭州 · 西湖断桥荷风",
		"hour": "酉时",
		"round_limit": 2,
		"companion_id": "xiaotang",
		"awaken_combo": true,
		"start_qi": 95,
		"reward_silver": 100,
		"hint": "借西湖「荷风踏波」灵格[1,2]/[4,2]获移步+1与回气+15，联手二阶合击兼逼水破敌！",
		"open_log": "【残局八 · 西湖踏荷】断桥暮色将至，借荷风身法速援全场，限 2 回合定鼎！",
		"obstacles": [[3, 1]],
		"barricades": [{"id": "wooden_gate", "name": "断桥石柱", "pos": [4, 3], "hp": 5, "max_hp": 5}],
		"hero_pos": [1, 2],
		"hero_hp": 42,
		"hero_max_hp": 42,
		"ally_pos": [1, 3],
		"ally_hp": 30,
		"ally_max_hp": 30,
		"enemies": [
			{
				"id": "ch2_lu_chenzhou",
				"name": "湖畔截击首",
				"short_name": "截击首",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"advances": true,
				"pos": [2, 0],
				"hp": 18,
				"max_hp": 18,
				"shield": 2,
				"charging": true,
				"attack": {"label": "断浪重刀", "effect": "strike", "range": 1, "damage": 5},
			},
			{
				"id": "blade_disciple",
				"name": "湖桥暗桩",
				"short_name": "暗桩",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [3, 4],
				"hp": 14,
				"max_hp": 14,
				"shield": 0,
				"charging": false,
				"attack": {"label": "孤舟刺", "effect": "strike", "range": 1, "damage": 4},
			},
		],
	},
	{
		"id": "pz_09_cangjing_ink",
		"num": 9,
		"title": "九 · 藏经墨阵",
		"stage_id": "stage_shushan_cangjing",
		"stage_name": "藏经松阁 · 银杏墨韵",
		"hour": "巳时",
		"round_limit": 3,
		"companion_id": "ally_situ_qingmo",
		"awaken_combo": false,
		"start_qi": 90,
		"reward_silver": 28,
		"hint": "偕司徒清墨踏「藏经墨韵」格回气移步，连发封招打断双敌蓄势！",
		"open_log": "【残局九 · 藏经墨阵】墨简封天阵起，限 3 回合内断势破敌！",
		"obstacles": [[2, 0], [3, 4]],
		"barricades": [{"id": "wooden_gate", "name": "经阁木案", "pos": [2, 3], "hp": 5, "max_hp": 5}],
		"hero_pos": [1, 2],
		"hero_hp": 40,
		"hero_max_hp": 40,
		"ally_pos": [1, 1],
		"ally_hp": 25,
		"ally_max_hp": 25,
		"enemies": [
			{"id": "shushan_rival", "name": "守阁剑侍", "short_name": "剑侍", "team": "enemy", "role": "commander", "weapon": "sword", "advances": true, "pos": [3, 2], "hp": 18, "max_hp": 18, "shield": 1, "charging": true, "attack": {"label": "松影疾刺", "effect": "strike", "range": 1, "damage": 5}},
			{"id": "xihu_flute_scholar", "name": "抄经琴客", "short_name": "琴客", "team": "enemy", "role": "flanker", "weapon": "sword", "advances": true, "pos": [4, 1], "hp": 14, "max_hp": 14, "shield": 0, "charging": true, "attack": {"label": "断简飞音", "effect": "pierce", "range": 2, "damage": 4}},
		],
	},
	{
		"id": "pz_10_waterfall_surge",
		"num": 10,
		"title": "十 · 飞瀑叠浪",
		"stage_id": "stage_shushan_waterfall",
		"stage_name": "飞瀑洗剑潭 · 虹雾湿石",
		"hour": "未时",
		"round_limit": 2,
		"companion_id": "ally_canglan_ke",
		"awaken_combo": false,
		"start_qi": 95,
		"reward_silver": 32,
		"hint": "偕苍澜客借湿石强推与「三峡叠浪斩」，把对手逼退潭沿吃激浪伤！",
		"open_log": "【残局十 · 飞瀑叠浪】潭边湿石滑步加倍，限 2 回合逼水速胜！",
		"obstacles": [[2, 4], [4, 4]],
		"barricades": [{"id": "wooden_gate", "name": "湿石木桩", "pos": [2, 3], "hp": 5, "max_hp": 5}],
		"hero_pos": [1, 1],
		"hero_hp": 40,
		"hero_max_hp": 40,
		"ally_pos": [1, 2],
		"ally_hp": 27,
		"ally_max_hp": 27,
		"enemies": [
			{"id": "ch2_lu_chenzhou", "name": "踏浪刀手", "short_name": "刀手", "team": "enemy", "role": "commander", "weapon": "blade", "advances": true, "pos": [3, 1], "hp": 18, "max_hp": 18, "shield": 1, "charging": true, "attack": {"label": "断流刀", "effect": "strike", "range": 1, "damage": 5}},
			{"id": "blade_disciple", "name": "护潭武士", "short_name": "武士", "team": "enemy", "role": "flanker", "weapon": "blade", "advances": true, "pos": [3, 2], "hp": 14, "max_hp": 14, "shield": 0, "charging": false, "attack": {"label": "劈波式", "effect": "strike", "range": 1, "damage": 4}},
		],
	},
	{
		"id": "pz_11_jianzhong_shatter",
		"num": 11,
		"title": "十一 · 剑陵碎甲",
		"stage_id": "stage_shushan_jianzhong",
		"stage_name": "剑陵断崖 · 残剑云台",
		"hour": "酉时",
		"round_limit": 3,
		"companion_id": "ally_li_cangya",
		"awaken_combo": false,
		"start_qi": 95,
		"reward_silver": 36,
		"hint": "占残剑格享额外碎盾+1与破绽，配厉苍崖「万剑齐鸣」击穿重盾！",
		"open_log": "【残局十一 · 剑陵碎甲】厚盾守将横据云台，限 3 回合碎盾破敌！",
		"obstacles": [[1, 0], [4, 4]],
		"barricades": [{"id": "wooden_gate", "name": "残剑石碑", "pos": [2, 0], "hp": 6, "max_hp": 6}],
		"hero_pos": [1, 2],
		"hero_hp": 42,
		"hero_max_hp": 42,
		"ally_pos": [1, 3],
		"ally_hp": 28,
		"ally_max_hp": 28,
		"enemies": [
			{"id": "ch2_altar_guard", "name": "玄铁守冢卫", "short_name": "守冢卫", "team": "enemy", "role": "vanguard", "weapon": "blade", "advances": true, "pos": [3, 2], "hp": 22, "max_hp": 22, "shield": 3, "charging": true, "attack": {"label": "裂碑重斩", "effect": "strike", "range": 1, "damage": 5}},
			{"id": "jiangnan_duelist", "name": "护崖快剑", "short_name": "快剑", "team": "enemy", "role": "flanker", "weapon": "sword", "advances": true, "pos": [4, 2], "hp": 14, "max_hp": 14, "shield": 1, "charging": false, "attack": {"label": "残云刺", "effect": "strike", "range": 1, "damage": 4}},
		],
	},
	{
		"id": "pz_12_alchemy_flare",
		"num": 12,
		"title": "十二 · 丹火溅星",
		"stage_id": "stage_shushan_alchemy",
		"stage_name": "丹霞炼炉坪 · 紫雾铜鼎",
		"hour": "申时",
		"round_limit": 2,
		"companion_id": "xiaotang",
		"awaken_combo": true,
		"start_qi": 90,
		"reward_silver": 30,
		"hint": "立「丹火烈锋」格攻击溅射邻格敌军 2 伤，配小棠群攻一举清场！",
		"open_log": "【残局十二 · 丹火溅星】敌众挤作一团，限 2 回合借丹火溅射连破！",
		"obstacles": [[2, 0], [3, 4]],
		"barricades": [{"id": "wooden_gate", "name": "炼丹药架", "pos": [2, 3], "hp": 5, "max_hp": 5}],
		"hero_pos": [1, 2],
		"hero_hp": 38,
		"hero_max_hp": 38,
		"ally_pos": [1, 1],
		"ally_hp": 26,
		"ally_max_hp": 26,
		"enemies": [
			{"id": "chisong_zi", "name": "司火执事", "short_name": "司火", "team": "enemy", "role": "commander", "weapon": "blade", "advances": true, "pos": [3, 2], "hp": 18, "max_hp": 18, "shield": 1, "charging": true, "attack": {"label": "火杖横扫", "effect": "strike", "range": 1, "damage": 5}},
			{"id": "staff_disciple", "name": "看炉童子", "short_name": "炉童", "team": "enemy", "role": "flanker", "weapon": "staff", "advances": true, "pos": [3, 1], "hp": 12, "max_hp": 12, "shield": 0, "charging": false, "attack": {"label": "炭火棍", "effect": "strike", "range": 1, "damage": 3}},
			{"id": "jinjiang_archer", "name": "丹砂哨卫", "short_name": "哨卫", "team": "enemy", "role": "flanker", "weapon": "sword", "advances": true, "pos": [4, 2], "hp": 11, "max_hp": 11, "shield": 0, "charging": false, "attack": {"label": "飞砂针", "effect": "pierce", "range": 2, "damage": 4}},
		],
	},
	{
		"id": "pz_13_brocade_flank",
		"num": 13,
		"title": "十三 · 彩锦穿丝",
		"stage_id": "stage_chengdu_brocade",
		"stage_name": "成都蜀锦织坊 · 柳岸染架",
		"hour": "辰时",
		"round_limit": 2,
		"companion_id": "ally_hua_qianluo",
		"awaken_combo": false,
		"start_qi": 90,
		"reward_silver": 34,
		"hint": "借「彩锦轻步」加移步侧背袭，与花千络「朱丝金梭阵」穿刺双敌！",
		"open_log": "【残局十三 · 彩锦穿丝】染架间步法轻灵，限 2 回合侧袭穿刺破阵！",
		"obstacles": [[2, 0], [3, 4]],
		"barricades": [{"id": "wooden_gate", "name": "蜀锦染架", "pos": [2, 3], "hp": 5, "max_hp": 5}],
		"hero_pos": [1, 2],
		"hero_hp": 40,
		"hero_max_hp": 40,
		"ally_pos": [1, 1],
		"ally_hp": 23,
		"ally_max_hp": 23,
		"enemies": [
			{"id": "chengdu_artificer", "name": "机坊窃图客", "short_name": "窃图客", "team": "enemy", "role": "commander", "weapon": "blade", "advances": true, "pos": [3, 2], "hp": 17, "max_hp": 17, "shield": 1, "charging": true, "attack": {"label": "断经刃", "effect": "strike", "range": 1, "damage": 5}},
			{"id": "jinjiang_archer", "name": "暗巷弩手", "short_name": "弩手", "team": "enemy", "role": "flanker", "weapon": "sword", "advances": true, "pos": [4, 2], "hp": 13, "max_hp": 13, "shield": 0, "charging": false, "attack": {"label": "连弦箭", "effect": "pierce", "range": 2, "damage": 4}},
		],
	},
	{
		"id": "pz_14_xuetao_gale",
		"num": 14,
		"title": "十四 · 红笺逼江",
		"stage_id": "stage_chengdu_xuetao",
		"stage_name": "薛涛井竹汀 · 晚风红笺",
		"hour": "酉时",
		"round_limit": 2,
		"companion_id": "hongying",
		"awaken_combo": true,
		"start_qi": 95,
		"reward_silver": 36,
		"hint": "借红笺湿汀击退+1与逼水+5伤，同祝红缨「炽凰双刃破」速清敌众！",
		"open_log": "【残局十四 · 红笺逼江】江畔夜风急骤，限 2 回合击退碎盾！",
		"obstacles": [[2, 2]],
		"barricades": [{"id": "wooden_gate", "name": "竹汀诗案", "pos": [2, 3], "hp": 5, "max_hp": 5}],
		"hero_pos": [1, 1],
		"hero_hp": 40,
		"hero_max_hp": 40,
		"ally_pos": [1, 0],
		"ally_hp": 26,
		"ally_max_hp": 26,
		"enemies": [
			{"id": "ch2_lu_chenzhou", "name": "拦汀刀首", "short_name": "刀首", "team": "enemy", "role": "commander", "weapon": "blade", "advances": true, "pos": [3, 1], "hp": 19, "max_hp": 19, "shield": 1, "charging": true, "attack": {"label": "惊江劈", "effect": "strike", "range": 1, "damage": 5}},
			{"id": "blade_disciple", "name": "截笺刀手", "short_name": "刀手", "team": "enemy", "role": "flanker", "weapon": "blade", "advances": true, "pos": [3, 3], "hp": 14, "max_hp": 14, "shield": 0, "charging": false, "attack": {"label": "掠苇刃", "effect": "strike", "range": 1, "damage": 4}},
		],
	},
	{
		"id": "pz_15_huagang_maple",
		"num": 15,
		"title": "十五 · 花港惊澜",
		"stage_id": "stage_hangzhou_huagang",
		"stage_name": "花港观鱼 · 丹枫锦池",
		"hour": "未时",
		"round_limit": 3,
		"companion_id": "ally_shen_qiushui",
		"awaken_combo": false,
		"start_qi": 90,
		"reward_silver": 38,
		"hint": "借锦池格移步+1回血稳阵，偕沈秋水「丹枫惊澜剑」破盾制敌！",
		"open_log": "【残局十五 · 花港惊澜】枫影照水剑意清，限 3 回合内连破湖畔双强！",
		"obstacles": [[2, 0], [3, 4]],
		"barricades": [{"id": "wooden_gate", "name": "观鱼木栏", "pos": [2, 3], "hp": 5, "max_hp": 5}],
		"hero_pos": [1, 2],
		"hero_hp": 36,
		"hero_max_hp": 40,
		"ally_pos": [1, 1],
		"ally_hp": 25,
		"ally_max_hp": 25,
		"enemies": [
			{"id": "ch2_xie_qingqiu", "name": "临湖试剑客", "short_name": "试剑客", "team": "enemy", "role": "commander", "weapon": "sword", "advances": true, "pos": [3, 2], "hp": 20, "max_hp": 20, "shield": 2, "charging": true, "attack": {"label": "枫影快剑", "effect": "strike", "range": 1, "damage": 5}},
			{"id": "xihu_flute_scholar", "name": "锦池箫客", "short_name": "箫客", "team": "enemy", "role": "flanker", "weapon": "sword", "advances": true, "pos": [4, 1], "hp": 14, "max_hp": 14, "shield": 0, "charging": false, "attack": {"label": "断波曲", "effect": "pierce", "range": 2, "damage": 4}},
		],
	},
	{
		"id": "pz_16_three_pools_moon",
		"num": 16,
		"title": "十六 · 三潭终局",
		"stage_id": "stage_hangzhou_three_pools",
		"stage_name": "三潭印月 · 寒夜石塔",
		"hour": "子时",
		"round_limit": 3,
		"companion_id": "chuxi",
		"awaken_combo": true,
		"start_qi": 100,
		"reward_silver": 40,
		"hint": "终卷压轴：踏灯影格获护体回气，与林楚汐合璧破盾并逼敌入湖！",
		"open_log": "【残局十六 · 三潭终局】三潭月色如霜，限 3 回合内力破三大守阵敌手！",
		"obstacles": [[2, 4]],
		"barricades": [{"id": "wooden_gate", "name": "湖心石灯", "pos": [2, 3], "hp": 6, "max_hp": 6}],
		"hero_pos": [1, 2],
		"hero_hp": 42,
		"hero_max_hp": 42,
		"ally_pos": [1, 1],
		"ally_hp": 26,
		"ally_max_hp": 26,
		"enemies": [
			{"id": "ch2_cangyuan_boss", "name": "寒潭镇塔使", "short_name": "镇塔使", "team": "enemy", "role": "commander", "weapon": "sword", "advances": true, "pos": [3, 2], "hp": 22, "max_hp": 22, "shield": 2, "charging": true, "attack": {"label": "印月重斩", "effect": "strike", "range": 1, "damage": 5}},
			{"id": "jiangnan_duelist", "name": "灯影剑卫", "short_name": "剑卫", "team": "enemy", "role": "flanker", "weapon": "sword", "advances": true, "pos": [3, 1], "hp": 14, "max_hp": 14, "shield": 0, "charging": false, "attack": {"label": "夜波刺", "effect": "strike", "range": 1, "damage": 4}},
			{"id": "xihu_flute_scholar", "name": "暗舟琴师", "short_name": "琴师", "team": "enemy", "role": "flanker", "weapon": "sword", "advances": true, "pos": [4, 2], "hp": 12, "max_hp": 12, "shield": 0, "charging": false, "attack": {"label": "碎影音", "effect": "pierce", "range": 2, "damage": 4}},
		],
	},
]


static func puzzle_by_id(pid: String) -> Dictionary:
	for p: Dictionary in PUZZLES:
		if str(p.get("id", "")) == pid:
			return p.duplicate(true)
	return {}


static func load_progress(save_path := SAVE_PATH) -> Dictionary:
	var base := {"cleared": {}}
	if not FileAccess.file_exists(save_path):
		return base
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return base
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		var cleared_raw: Variant = (parsed as Dictionary).get("cleared", {})
		if cleared_raw is Dictionary:
			base["cleared"] = (cleared_raw as Dictionary).duplicate(true)
	return base


static func save_progress(data: Dictionary, save_path := SAVE_PATH) -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()


static func cleared_count(progress: Dictionary) -> int:
	var c: Dictionary = progress.get("cleared", {}) as Dictionary
	var n := 0
	for p: Dictionary in PUZZLES:
		var pid := str(p.get("id", ""))
		if int(c.get(pid, 0)) > 0:
			n += 1
	return n


static func record_clear(puzzle_id: String, rounds_used: int, save_path := SAVE_PATH) -> Dictionary:
	var prog := load_progress(save_path)
	var c: Dictionary = (prog.get("cleared", {}) as Dictionary).duplicate(true)
	var prev := int(c.get(puzzle_id, 0))
	var first_clear := (prev <= 0)
	var used := maxi(1, rounds_used)
	c[puzzle_id] = used if prev <= 0 else mini(prev, used)
	prog["cleared"] = c
	save_progress(prog, save_path)
	return {
		"first_clear": first_clear,
		"best_rounds": int(c.get(puzzle_id, used)),
		"progress": prog,
	}


static func make_puzzle_board(chapter: Dictionary, puzzle_id: String, state: Dictionary = {}, free_practice := true) -> CourtyardHumanRules:
	var spec := puzzle_by_id(puzzle_id)
	if spec.is_empty():
		return null
	var rel := str(chapter.get("courtyard_human_encounter", "res://games/shu_chapter1/courtyard_human_encounter.json"))
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(rel))
	if not (parsed is Dictionary):
		return null
	var definition: Dictionary = (parsed as Dictionary).duplicate(true)
	var r_lim := int(spec.get("round_limit", 3))
	definition["id"] = puzzle_id
	definition["round_limit"] = r_lim
	definition["obstacles"] = (spec.get("obstacles", [[2, 0], [3, 4]]) as Array).duplicate(true)
	definition["barricades"] = (spec.get("barricades", []) as Array).duplicate(true)
	definition["presentation"] = {
		"title": "蜀山残局 · " + str(spec.get("title", "")),
		"win": "★ 残局已破！「%s」于限回合内一举清场！" % str(spec.get("title", "")),
		"loss": "已过 %d 回合限时或力竭，再推演一番招式与合击顺序！" % r_lim,
		"open_log": str(spec.get("open_log", "")),
	}

	var hero_pos: Array = spec.get("hero_pos", [1, 2]) as Array
	var ally_pos: Array = spec.get("ally_pos", [1, 1]) as Array
	var comp_id := str(spec.get("companion_id", "tinglan"))
	var new_units: Array = []
	for u: Variant in (definition.get("units", []) as Array):
		if not (u is Dictionary):
			continue
		var ud := (u as Dictionary).duplicate(true)
		if str(ud.get("team", "")) != "player":
			continue
		if new_units.is_empty():
			ud["pos"] = hero_pos.duplicate()
			ud["hp"] = int(spec.get("hero_hp", 38))
			ud["max_hp"] = int(spec.get("hero_max_hp", 38))
		else:
			ud["id"] = comp_id
			ud["pos"] = ally_pos.duplicate()
			ud["hp"] = int(spec.get("ally_hp", 26))
			ud["max_hp"] = int(spec.get("ally_max_hp", 26))
		new_units.append(ud)
	for eu: Variant in (spec.get("enemies", []) as Array):
		if eu is Dictionary:
			new_units.append((eu as Dictionary).duplicate(true))
	definition["units"] = new_units

	var board := CourtyardHumanRules.new()
	board.cover_available = true
	board.record_opening = true
	board.record_south_blocks = true
	board.record_review = true
	if not board.configure(definition).ok:
		return null

	var prof := BuildSystem.compute_combat_profile(state, free_practice)
	prof["companion_id"] = comp_id
	prof["start_qi"] = int(spec.get("start_qi", 85))
	if bool(spec.get("awaken_combo", false)) and BuildSystem.COMBO_SKILLS.has(comp_id):
		var csk := (BuildSystem.COMBO_SKILLS[comp_id] as Dictionary).duplicate(true)
		var oath := BuildSystem.BOND_OATH_SCENES.get(comp_id, {}) as Dictionary
		csk["awakened"] = true
		csk["label"] = str(oath.get("awaken_label", csk.get("label", "")))
		csk["desc"] = str(oath.get("awaken_desc", csk.get("desc", "")))
		csk["qi"] = 35
		csk["mult"] = float(csk.get("mult", 1.5)) + 0.35
		csk["shatter_shield"] = true
		if csk.has("heal"):
			csk["heal"] = int(csk["heal"]) + 6
			csk["ward"] = true
		prof["combo_skill"] = csk
	BuildSystem.apply_profile_to_board(board, prof)

	# Re-enforce deterministic puzzle HP, shields, and charging states after profile scaling
	if board.units.size() > 0:
		board.units[0]["hp"] = int(spec.get("hero_hp", 38))
		board.units[0]["max_hp"] = int(spec.get("hero_max_hp", 38))
	if board.units.size() > 1:
		board.units[1]["hp"] = int(spec.get("ally_hp", 26))
		board.units[1]["max_hp"] = int(spec.get("ally_max_hp", 26))
	var e_defs: Array = spec.get("enemies", []) as Array
	var e_cursor := 0
	for uidx: int in range(board.units.size()):
		var bu: Dictionary = board.units[uidx]
		if int(bu.get("team", 0)) == 1 and e_cursor < e_defs.size():
			var edef: Dictionary = e_defs[e_cursor] as Dictionary
			bu["hp"] = int(edef.get("hp", 14))
			bu["max_hp"] = int(edef.get("max_hp", 14))
			var sh_v := int(edef.get("shield", 0))
			bu["sword_shield"] = sh_v
			if bool(edef.get("charging", false)):
				var atk_d: Dictionary = bu.get("attack", {"label": "蓄势重击", "damage": 5}) as Dictionary
				bu["charging"] = true
				bu["charging_label"] = str(atk_d.get("label", "蓄势重招"))
				bu["charging_dmg"] = int(atk_d.get("damage", 5)) + 3
			e_cursor += 1
	board.beat_limit = r_lim
	board.set_meta("puzzle_spec", spec)
	board.set_meta("puzzle_id", puzzle_id)
	board.set_meta("scenic_stage_id", str(spec.get("stage_id", ScenicStage.stage_id_for_battle(puzzle_id))))
	return board
