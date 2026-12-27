extends RefCounted
class_name ShushanSandboxArenaDirector

## 自由演武沙盘（Custom Sandbox Arena）：
##   - 允许玩家自由组合 11 大名景战场 × 3 位同门助阵 × 5 套敌阵首领 × 词条规则
##   - 直接开赴 3D HD-2D 手操战棋，战后展示「本战高光录」并支持 [R] 一键重开

const CourtyardHumanRules := preload("res://scripts/chapter1/courtyard_human_rules.gd")
const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const ScenicStage := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
const DailyDirector := preload("res://scripts/chapter1/shushan_daily_trial_director.gd")

const SANDBOX_COMPANIONS: Array[Dictionary] = [
	{"id": "tinglan", "name": "沈听岚", "desc": "近身寒霜护阵 · 协防断势"},
	{"id": "xiaotang", "name": "唐小棠", "desc": "两格暗器灵巧 · 补伤断气"},
	{"id": "yunzhou", "name": "顾云舟", "desc": "沉剑守御破甲 · 稳阵合击"},
	{"id": "chuxi", "name": "林楚汐", "desc": "清风折扇×碧荷油纸伞 · 控场护阵"},
	{"id": "hongying", "name": "祝红缨", "desc": "双股短刀×红缨长枪 · 突袭破阵"},
]

const SANDBOX_PRIVILEGE_COMPANIONS: Array[Dictionary] = [
	{"id": "ally_xiaozhige", "name": "萧止戈", "desc": "百斤无锋重剑 · 震退断兵护阵"},
	{"id": "ally_moxiaosheng", "name": "莫笑生", "desc": "绯红傀儡丝 × 青城幻相 · 牵引破招"},
	{"id": "ally_situ_qingmo", "name": "司徒清墨", "desc": "藏经墨阵 · 判笔封招回气"},
	{"id": "ally_canglan_ke", "name": "苍澜客", "desc": "沧浪阔刀 · 叠浪震退碎盾"},
	{"id": "ally_hua_qianluo", "name": "花千络", "desc": "蜀锦飞针 · 二格穿刺破防"},
	{"id": "ally_shen_qiushui", "name": "沈秋水", "desc": "丹枫名剑 · 迅疾侧袭护体"},
	{"id": "ally_li_cangya", "name": "厉苍崖", "desc": "剑冢重锋 · 碎甲震阵破蓄"},
]

const SANDBOX_SQUADS: Array[Dictionary] = [
	{
		"id": "squad_cangxuan_guard",
		"title": "苍玄伏兵阵",
		"desc": "苍玄剑卫首领（重盾蓄势）+ 暗桩冷箭手（两格压制）",
		"round_limit": 5,
		"leader": {
			"id": "ch2_cangyuan_boss",
			"name": "苍玄剑卫首领",
			"short_name": "剑卫首",
			"team": "enemy",
			"role": "commander",
			"weapon": "sword",
			"advances": true,
			"pos": [3, 2],
			"hp": 22,
			"max_hp": 22,
			"shield": 2,
			"charging": true,
			"attack": {"label": "苍玄压阵斩", "effect": "strike", "range": 1, "damage": 5},
		},
		"flank": {
			"id": "jinjiang_archer",
			"name": "暗桩冷箭手",
			"short_name": "箭手",
			"team": "enemy",
			"role": "flanker",
			"weapon": "sword",
			"advances": true,
			"pos": [4, 1],
			"hp": 13,
			"max_hp": 13,
			"shield": 0,
			"charging": false,
			"attack": {"label": "穿云飞箭", "effect": "pierce", "range": 2, "damage": 4},
		},
	},
	{
		"id": "squad_xichuan_blade",
		"title": "西川重刀阵",
		"desc": "西川试锋刀首（沉锋重刀）+ 松门快刀客（近身夹击）",
		"round_limit": 5,
		"leader": {
			"id": "ch2_lu_chenzhou",
			"name": "西川试锋刀首",
			"short_name": "刀首",
			"team": "enemy",
			"role": "commander",
			"weapon": "blade",
			"advances": true,
			"pos": [3, 1],
			"hp": 21,
			"max_hp": 21,
			"shield": 1,
			"charging": true,
			"attack": {"label": "断浪重刀", "effect": "strike", "range": 1, "damage": 5},
		},
		"flank": {
			"id": "blade_disciple",
			"name": "松门快刀客",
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
			"attack": {"label": "斜风切", "effect": "strike", "range": 1, "damage": 4},
		},
	},
	{
		"id": "squad_altar_shield",
		"title": "古坛石碑阵",
		"desc": "古坛重盾卫（3层护盾壁垒）+ 伏廊刀卫（蓄势重劈）",
		"round_limit": 5,
		"leader": {
			"id": "ch2_altar_guard",
			"name": "古坛重盾卫",
			"short_name": "重盾卫",
			"team": "enemy",
			"role": "commander",
			"weapon": "sword",
			"advances": true,
			"pos": [3, 2],
			"hp": 22,
			"max_hp": 22,
			"shield": 3,
			"charging": false,
			"attack": {"label": "铁壁沉击", "effect": "strike", "range": 1, "damage": 5},
		},
		"flank": {
			"id": "blade_disciple",
			"name": "伏廊刀卫",
			"short_name": "刀卫",
			"team": "enemy",
			"role": "flanker",
			"weapon": "blade",
			"advances": true,
			"pos": [4, 3],
			"hp": 14,
			"max_hp": 14,
			"shield": 0,
			"charging": true,
			"attack": {"label": "蓄势劈斩", "effect": "strike", "range": 1, "damage": 5},
		},
	},
	{
		"id": "squad_xihu_duelist",
		"title": "西湖听雨剑阵",
		"desc": "江南名宿谢清秋（疾风剑路）+ 西湖清音乐师（远程音波）",
		"round_limit": 5,
		"leader": {
			"id": "ch2_xie_qingqiu",
			"name": "谢清秋",
			"short_name": "谢清秋",
			"team": "enemy",
			"role": "commander",
			"weapon": "sword",
			"advances": true,
			"pos": [3, 2],
			"hp": 23,
			"max_hp": 23,
			"shield": 1,
			"charging": true,
			"attack": {"label": "烟波快剑", "effect": "strike", "range": 1, "damage": 5},
		},
		"flank": {
			"id": "xihu_flute_scholar",
			"name": "西湖乐师",
			"short_name": "乐师",
			"team": "enemy",
			"role": "flanker",
			"weapon": "sword",
			"advances": true,
			"pos": [4, 2],
			"hp": 14,
			"max_hp": 14,
			"shield": 0,
			"charging": false,
			"attack": {"label": "孤山玉箫", "effect": "pierce", "range": 2, "damage": 4},
		},
	},
	{
		"id": "squad_duo_masters",
		"title": "蜀山双剑试锋",
		"desc": "余观涛师叔（高血稳守）+ 蜀山内门劲敌（护盾夹攻）",
		"round_limit": 6,
		"leader": {
			"id": "ch2_guantao_master",
			"name": "余观涛",
			"short_name": "余师叔",
			"team": "enemy",
			"role": "commander",
			"weapon": "sword",
			"advances": true,
			"pos": [3, 2],
			"hp": 25,
			"max_hp": 25,
			"shield": 2,
			"charging": true,
			"attack": {"label": "松崖宗师剑", "effect": "strike", "range": 1, "damage": 6},
		},
		"flank": {
			"id": "shushan_rival",
			"name": "蜀山内门师兄",
			"short_name": "内门师兄",
			"team": "enemy",
			"role": "flanker",
			"weapon": "sword",
			"advances": true,
			"pos": [4, 1],
			"hp": 16,
			"max_hp": 16,
			"shield": 1,
			"charging": false,
			"attack": {"label": "青松快刺", "effect": "strike", "range": 1, "damage": 4},
		},
	},
	{
		"id": "squad_moxiaosheng",
		"title": "残戏客 · 青城变脸",
		"desc": "莫笑生（白/赤/墨三面流转，破招或合击触发破相眩晕）+ 伏廊刀卫",
		"round_limit": 6,
		"leader": {
			"id": "boss_moxiaosheng",
			"name": "残戏客·莫笑生",
			"short_name": "莫笑生",
			"team": "enemy",
			"role": "commander",
			"weapon": "blade",
			"advances": true,
			"pos": [3, 2],
			"hp": 30,
			"max_hp": 30,
			"shield": 1,
			"charging": false,
			"attack": {"label": "白面·笑里藏锋", "effect": "strike", "range": 1, "damage": 5},
			"arsenal": [
				{"id": "mo_red_cleave", "label": "赤面·怒目快刃", "effect": "push", "range": 1, "damage": 6, "cooldown": 2},
				{"id": "mo_ink_puppet", "label": "墨面·悬丝反绞", "effect": "flurry", "range": 1, "damage": 5, "followup_damage": 2, "cooldown": 2},
				{"id": "mo_qingcheng_finisher", "label": "青城幻相", "effect": "uppercut", "range": 2, "damage": 6, "cooldown": 3},
			],
		},
		"flank": {
			"id": "blade_disciple",
			"name": "伏廊刀卫",
			"short_name": "刀卫",
			"team": "enemy",
			"role": "flanker",
			"weapon": "blade",
			"advances": true,
			"pos": [4, 3],
			"hp": 14,
			"max_hp": 14,
			"shield": 0,
			"charging": false,
			"attack": {"label": "快刃护台", "effect": "strike", "range": 1, "damage": 4},
		},
	},
	{
		"id": "squad_xiaozhige",
		"title": "天衡尊者 · 玄铁重剑",
		"desc": "萧止戈（2层玄铁剑罡·正面受击反震 · 半血觉醒《归寂封剑》）+ 古坛重盾卫",
		"round_limit": 7,
		"leader": {
			"id": "boss_xiaozhige",
			"name": "天衡尊者·萧止戈",
			"short_name": "萧止戈",
			"team": "enemy",
			"role": "commander",
			"weapon": "sword",
			"advances": true,
			"pos": [3, 2],
			"hp": 36,
			"max_hp": 36,
			"shield": 2,
			"charging": false,
			"attack": {"label": "玄铁横扫", "effect": "push", "range": 1, "damage": 6},
			"arsenal": [
				{"id": "xiao_iron_sweep", "label": "玄铁横扫", "effect": "push", "range": 1, "damage": 6, "cooldown": 2},
				{"id": "xiao_rock_uppercut", "label": "重剑断岳", "effect": "uppercut", "range": 2, "damage": 7, "break_guard": true, "cooldown": 2},
				{"id": "xiao_guiji_seal", "label": "归寂封剑", "effect": "uppercut", "range": 2, "damage": 8, "cooldown": 3},
			],
		},
		"flank": {
			"id": "ch2_altar_guard",
			"name": "古坛重盾卫",
			"short_name": "重盾卫",
			"team": "enemy",
			"role": "flanker",
			"weapon": "sword",
			"advances": true,
			"pos": [4, 1],
			"hp": 18,
			"max_hp": 18,
			"shield": 2,
			"charging": false,
			"attack": {"label": "玄坛重击", "effect": "strike", "range": 1, "damage": 4},
		},
	},
	{
		"id": "squad_tianheng_duo",
		"title": "天衡双煞 · 萧止戈 × 莫笑生",
		"desc": "玄铁无锋重剑萧止戈（2层剑罡护阵）联手青城变脸莫笑生（四相面具流转）！",
		"round_limit": 8,
		"leader": {
			"id": "boss_xiaozhige",
			"name": "天衡尊者·萧止戈",
			"short_name": "萧止戈",
			"team": "enemy",
			"role": "commander",
			"weapon": "sword",
			"advances": true,
			"pos": [3, 2],
			"hp": 34,
			"max_hp": 34,
			"shield": 2,
			"charging": false,
			"attack": {"label": "玄铁横扫", "effect": "push", "range": 1, "damage": 6},
			"arsenal": [
				{"id": "xiao_iron_sweep", "label": "玄铁横扫", "effect": "push", "range": 1, "damage": 6, "cooldown": 2},
				{"id": "xiao_rock_uppercut", "label": "重剑断岳", "effect": "uppercut", "range": 2, "damage": 7, "cooldown": 2},
			],
		},
		"flank": {
			"id": "boss_moxiaosheng",
			"name": "残戏客·莫笑生",
			"short_name": "莫笑生",
			"team": "enemy",
			"role": "flanker",
			"weapon": "blade",
			"advances": true,
			"pos": [4, 2],
			"hp": 28,
			"max_hp": 28,
			"shield": 1,
			"charging": false,
			"attack": {"label": "白面·笑里藏锋", "effect": "strike", "range": 1, "damage": 5},
			"arsenal": [
				{"id": "mo_red_cleave", "label": "赤面·怒目快刃", "effect": "push", "range": 1, "damage": 6, "cooldown": 2},
				{"id": "mo_ink_puppet", "label": "墨面·悬丝反绞", "effect": "flurry", "range": 1, "damage": 5, "followup_damage": 2, "cooldown": 2},
			],
		},
	},
	{
		"id": "squad_north_pass_legion",
		"title": "雁门铁兵 · 边关联合营",
		"desc": "终章北关三强联手：塞外铁兵统领 + 北境重甲铁盾 + 朝堂权贵密使",
		"round_limit": 10,
		"leader": {
			"id": "north_iron_general",
			"name": "塞外铁兵统领",
			"short_name": "铁兵统领",
			"team": "enemy",
			"role": "commander",
			"weapon": "blade",
			"advances": true,
			"pos": [4, 2],
			"hp": 42,
			"max_hp": 42,
			"shield": 3,
			"attack": {"label": "塞外裂甲刀", "effect": "strike", "range": 1, "damage": 6},
			"arsenal": [
				{"id": "north_cleave", "label": "铁壁横扫", "effect": "push", "range": 1, "damage": 6, "push_distance": 1, "cooldown": 2},
				{"id": "north_storm", "label": "寒风突阵", "effect": "uppercut", "range": 2, "damage": 7, "break_guard": true, "cooldown": 2},
			],
		},
		"flank": {
			"id": "north_heavy_vanguard",
			"name": "北境重甲铁盾",
			"short_name": "重甲盾卫",
			"team": "enemy",
			"role": "vanguard",
			"weapon": "blade",
			"advances": true,
			"pos": [4, 3],
			"hp": 30,
			"max_hp": 30,
			"shield": 2,
			"attack": {"label": "铁盾压击", "effect": "push", "range": 1, "damage": 5},
		},
		"extra_enemy": {
			"id": "court_corrupt_envoy",
			"name": "朝堂权贵密使",
			"short_name": "朝堂密使",
			"team": "enemy",
			"role": "ranged",
			"weapon": "staff",
			"advances": true,
			"pos": [5, 1],
			"hp": 26,
			"max_hp": 26,
			"shield": 1,
			"attack": {"label": "密诏暗箭", "effect": "pierce", "range": 3, "damage": 5},
		},
	},
	{
		"id": "squad_cangjing_masters",
		"title": "藏经双老 · 司徒清墨 × 叶知闲",
		"desc": "藏经宿老司徒清墨（墨简穿云·古谱封穴）偕掌门叶知闲（平心定桩）联手考校",
		"round_limit": 8,
		"leader": {
			"id": "situ_qingmo",
			"name": "司徒清墨",
			"short_name": "司徒清墨",
			"team": "enemy",
			"role": "commander",
			"weapon": "sword",
			"is_boss": true,
			"advances": true,
			"pos": [4, 2],
			"hp": 28,
			"max_hp": 28,
			"shield": 1,
			"attack": {"label": "墨韵清剑", "effect": "strike", "range": 1, "damage": 5},
			"arsenal": [
				{"id": "cangjing_lunge", "label": "墨简穿云", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
				{"id": "cangjing_seal", "label": "古谱封穴", "effect": "pierce", "range": 2, "damage": 4, "cooldown": 2},
			],
		},
		"flank": {
			"id": "ye_zhixian",
			"name": "叶知闲",
			"short_name": "叶掌门",
			"team": "enemy",
			"role": "flanker",
			"weapon": "sword",
			"is_boss": true,
			"advances": true,
			"pos": [4, 3],
			"hp": 28,
			"max_hp": 28,
			"shield": 1,
			"attack": {"label": "听雨归真剑", "effect": "strike", "range": 1, "damage": 5},
			"arsenal": [
				{"id": "ye_pingxin", "label": "平心定桩", "effect": "push", "range": 1, "damage": 4, "push_distance": 1, "cooldown": 2},
			],
		},
	},
	{
		"id": "squad_jianzhong_cangya",
		"title": "剑陵狂客 · 厉苍崖 × 残剑灵",
		"desc": "断崖剑狂厉苍崖（断崖裂云斩·破甲蓄势）偕古陵残剑灵试问剑骨",
		"round_limit": 7,
		"leader": {
			"id": "li_cangya",
			"name": "厉苍崖",
			"short_name": "厉苍崖",
			"team": "enemy",
			"role": "commander",
			"weapon": "blade",
			"is_boss": true,
			"advances": true,
			"pos": [4, 2],
			"hp": 30,
			"max_hp": 30,
			"shield": 1,
			"charging": true,
			"attack": {"label": "断崖裂云斩", "effect": "heavy", "range": 1, "damage": 5},
			"arsenal": [
				{"id": "jianzhong_sweep", "label": "万剑悲鸣", "effect": "sweep", "range": 1, "damage": 5, "cooldown": 2},
				{"id": "jianzhong_cleave", "label": "断崖裂云斩", "effect": "uppercut", "range": 1, "damage": 6, "break_guard": true, "cooldown": 2},
			],
		},
		"flank": {
			"id": "wentian_guardian",
			"name": "古陵残剑灵",
			"short_name": "残剑灵",
			"team": "enemy",
			"role": "flanker",
			"weapon": "sword",
			"advances": true,
			"pos": [4, 3],
			"hp": 20,
			"max_hp": 20,
			"attack": {"label": "古铁寒鸣", "effect": "strike", "range": 1, "damage": 4},
		},
	},
	{
		"id": "squad_snow_grandmasters",
		"title": "瑶雪双宗 · 玄霄 × 余观涛",
		"desc": "青城掌律玄霄（星铁凝霜剑）偕蜀山师叔余观涛（松涛震岳）联手大阵",
		"round_limit": 8,
		"leader": {
			"id": "boss_xuanxiao",
			"name": "玄霄",
			"short_name": "玄霄",
			"team": "enemy",
			"role": "commander",
			"weapon": "sword",
			"is_boss": true,
			"advances": true,
			"pos": [4, 2],
			"hp": 32,
			"max_hp": 32,
			"shield": 2,
			"charging": true,
			"attack": {"label": "星铁凝霜剑", "effect": "heavy", "range": 1, "damage": 5},
			"arsenal": [
				{"id": "snow_frost", "label": "星铁凝霜剑", "effect": "uppercut", "range": 2, "damage": 6, "cooldown": 2},
			],
		},
		"flank": {
			"id": "ch2_guantao_master",
			"name": "余观涛",
			"short_name": "余师叔",
			"team": "enemy",
			"role": "flanker",
			"weapon": "sword",
			"is_boss": true,
			"advances": true,
			"pos": [4, 3],
			"hp": 28,
			"max_hp": 28,
			"shield": 1,
			"attack": {"label": "青松镇山剑", "effect": "pierce", "range": 2, "damage": 5},
		},
	},
	{
		"id": "squad_waterfall_alchemy",
		"title": "水火双奇 · 苍澜客 × 赤松子",
		"desc": "三峡水剑苍澜客（三峡推浪）携手丹霞火工赤松子（九转丹火劈）刚柔并济",
		"round_limit": 7,
		"leader": {
			"id": "canglan_ke",
			"name": "苍澜客",
			"short_name": "苍澜客",
			"team": "enemy",
			"role": "commander",
			"weapon": "sword",
			"is_boss": true,
			"advances": true,
			"pos": [4, 2],
			"hp": 27,
			"max_hp": 27,
			"shield": 1,
			"attack": {"label": "三峡推浪", "effect": "push", "range": 1, "damage": 5, "push_distance": 1},
			"arsenal": [
				{"id": "canglan_arc", "label": "飞流断虹", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
			],
		},
		"flank": {
			"id": "chisong_zi",
			"name": "赤松子",
			"short_name": "赤松子",
			"team": "enemy",
			"role": "flanker",
			"weapon": "blade",
			"is_boss": true,
			"advances": true,
			"pos": [4, 3],
			"hp": 27,
			"max_hp": 27,
			"shield": 1,
			"attack": {"label": "九转丹火劈", "effect": "heavy", "range": 1, "damage": 5},
		},
	},
	{
		"id": "squad_chengdu_brocade_poet",
		"title": "锦官双绝 · 花千络 × 裴清辞",
		"desc": "锦官绣刃花千络（飞锦夺丝）与浣花诗剑裴清辞（秋风破茅剑）同台试锋",
		"round_limit": 7,
		"leader": {
			"id": "hua_qianluo",
			"name": "花千络",
			"short_name": "花千络",
			"team": "enemy",
			"role": "commander",
			"weapon": "blade",
			"is_boss": true,
			"advances": true,
			"pos": [4, 2],
			"hp": 28,
			"max_hp": 28,
			"shield": 1,
			"attack": {"label": "金梭穿霞", "effect": "lunge", "range": 2, "damage": 5},
			"arsenal": [
				{"id": "hua_silk", "label": "飞锦夺丝", "effect": "flurry", "range": 1, "damage": 4, "followup_damage": 3, "cooldown": 2},
			],
		},
		"flank": {
			"id": "pei_qingci",
			"name": "裴清辞",
			"short_name": "裴清辞",
			"team": "enemy",
			"role": "flanker",
			"weapon": "sword",
			"is_boss": true,
			"advances": true,
			"pos": [5, 2],
			"hp": 26,
			"max_hp": 26,
			"shield": 1,
			"attack": {"label": "细雨润竹刺", "effect": "pierce", "range": 2, "damage": 4},
		},
	},
	{
		"id": "squad_hangzhou_lotus_maple",
		"title": "西湖双隐 · 柳千盏 × 沈秋水",
		"desc": "醉荷狂客柳千盏（醉踏风荷）偕丹枫剑隐沈秋水（红鲤穿波）灵动快剑阵",
		"round_limit": 7,
		"leader": {
			"id": "liu_qianshang",
			"name": "柳千盏",
			"short_name": "柳千盏",
			"team": "enemy",
			"role": "commander",
			"weapon": "sword",
			"is_boss": true,
			"advances": true,
			"pos": [3, 2],
			"hp": 28,
			"max_hp": 28,
			"shield": 1,
			"attack": {"label": "醉踏风荷", "effect": "lunge", "range": 2, "damage": 5},
			"arsenal": [
				{"id": "liu_wine_wave", "label": "倾瓮泼浪", "effect": "push", "range": 1, "damage": 5, "push_distance": 1, "cooldown": 2},
			],
		},
		"flank": {
			"id": "shen_qiushui",
			"name": "沈秋水",
			"short_name": "沈秋水",
			"team": "enemy",
			"role": "flanker",
			"weapon": "sword",
			"is_boss": true,
			"advances": true,
			"pos": [4, 2],
			"hp": 26,
			"max_hp": 26,
			"shield": 1,
			"attack": {"label": "红鲤穿波", "effect": "flurry", "range": 1, "damage": 4, "followup_damage": 3},
		},
	},
]


static func available_stages() -> Array[Dictionary]:
	return ScenicStage.STAGE_CATALOG


static func available_companions() -> Array[Dictionary]:
	return SANDBOX_COMPANIONS


static func all_sandbox_companions() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Dictionary in SANDBOX_COMPANIONS:
		out.append(c)
	for sc: Dictionary in SANDBOX_PRIVILEGE_COMPANIONS:
		out.append(sc)
	return out


static func available_squads() -> Array[Dictionary]:
	return SANDBOX_SQUADS


static func available_modifiers() -> Array[Dictionary]:
	var out: Array[Dictionary] = [
		{
			"id": "mod_none",
			"title": "无词条 · 标准演武",
			"desc": "沿用当前行囊功体与基础规则，不附加额外限制或增益。",
			"start_qi": 85,
			"round_limit": 5,
			"enemy_hp_delta": 0,
			"enemy_shield_delta": 0,
			"awaken_combo": false,
		}
	]
	for m: Dictionary in DailyDirector.DAILY_MODIFIERS:
		out.append(m)
	return out


static func default_config() -> Dictionary:
	return {
		"stage_id": "stage_pine_cliff",
		"companion_id": "tinglan",
		"squad_id": "squad_cangxuan_guard",
		"modifier_id": "mod_none",
	}


static func sanitize_config(raw: Dictionary) -> Dictionary:
	var cfg := default_config()
	var sid := str(raw.get("stage_id", cfg["stage_id"]))
	var stage_ok := false
	for st: Dictionary in ScenicStage.STAGE_CATALOG:
		if str(st.get("id", "")) == sid:
			stage_ok = true
			break
	if stage_ok:
		cfg["stage_id"] = sid

	var cid := str(raw.get("companion_id", cfg["companion_id"]))
	for c: Dictionary in all_sandbox_companions():
		if str(c.get("id", "")) == cid:
			cfg["companion_id"] = cid
			break

	var sqid := str(raw.get("squad_id", cfg["squad_id"]))
	for sq: Dictionary in SANDBOX_SQUADS:
		if str(sq.get("id", "")) == sqid:
			cfg["squad_id"] = sqid
			break

	var mid := str(raw.get("modifier_id", cfg["modifier_id"]))
	for m: Dictionary in available_modifiers():
		if str(m.get("id", "")) == mid:
			cfg["modifier_id"] = mid
			break
	return cfg


static func random_config() -> Dictionary:
	var stages := available_stages()
	var comps := available_companions()
	var squads := available_squads()
	var mods := available_modifiers()
	return {
		"stage_id": str(stages[randi() % stages.size()].get("id", "stage_pine_cliff")),
		"companion_id": str(comps[randi() % comps.size()].get("id", "tinglan")),
		"squad_id": str(squads[randi() % squads.size()].get("id", "squad_cangxuan_guard")),
		"modifier_id": str(mods[randi() % mods.size()].get("id", "mod_none")),
	}


static func resolve_spec(raw_cfg: Dictionary) -> Dictionary:
	var cfg := sanitize_config(raw_cfg)
	var stage_id := str(cfg["stage_id"])
	var stage_meta := ScenicStage.catalog_entry(stage_id)
	var comp_id := str(cfg["companion_id"])
	var comp_meta: Dictionary = SANDBOX_COMPANIONS[0]
	for c: Dictionary in all_sandbox_companions():
		if str(c.get("id", "")) == comp_id:
			comp_meta = c
			break
	var squad_id := str(cfg["squad_id"])
	var squad_meta: Dictionary = (SANDBOX_SQUADS[0] as Dictionary).duplicate(true)
	for sq: Dictionary in SANDBOX_SQUADS:
		if str(sq.get("id", "")) == squad_id:
			squad_meta = (sq as Dictionary).duplicate(true)
			break
	var mod_id := str(cfg["modifier_id"])
	var mod_meta: Dictionary = (available_modifiers()[0] as Dictionary).duplicate(true)
	for m: Dictionary in available_modifiers():
		if str(m.get("id", "")) == mod_id:
			mod_meta = (m as Dictionary).duplicate(true)
			break

	var leader := (squad_meta.get("leader", {}) as Dictionary).duplicate(true)
	var flank := (squad_meta.get("flank", {}) as Dictionary).duplicate(true)
	var hp_d := int(mod_meta.get("enemy_hp_delta", 0))
	var sh_d := int(mod_meta.get("enemy_shield_delta", 0))
	leader["hp"] = int(leader.get("hp", 20)) + hp_d
	leader["max_hp"] = int(leader.get("max_hp", 20)) + hp_d
	leader["shield"] = int(leader.get("shield", 0)) + sh_d
	flank["hp"] = int(flank.get("hp", 13)) + int(hp_d / 2)
	flank["max_hp"] = int(flank.get("max_hp", 13)) + int(hp_d / 2)

	var r_lim := int(squad_meta.get("round_limit", 5))
	if mod_id != "mod_none":
		r_lim = int(mod_meta.get("round_limit", r_lim))

	var enemies: Array[Dictionary] = [leader, flank]
	if squad_meta.has("extra_enemy"):
		var extra := (squad_meta.get("extra_enemy", {}) as Dictionary).duplicate(true)
		extra["hp"] = int(extra.get("hp", 20)) + int(hp_d / 2)
		extra["max_hp"] = int(extra.get("max_hp", 20)) + int(hp_d / 2)
		extra["shield"] = int(extra.get("shield", 0)) + sh_d
		enemies.append(extra)

	return {
		"config": cfg,
		"stage_id": stage_id,
		"stage_name": str(stage_meta.get("name", "蜀山试剑台")),
		"hour": str(stage_meta.get("hour", "申时")),
		"weather_tag": str(stage_meta.get("weather_tag", "晴风清和")),
		"companion_id": comp_id,
		"companion_name": str(comp_meta.get("name", "沈听岚")),
		"squad_id": squad_id,
		"squad_title": str(squad_meta.get("title", "苍玄伏兵阵")),
		"squad_desc": str(squad_meta.get("desc", "")),
		"modifier": mod_meta,
		"round_limit": r_lim,
		"start_qi": int(mod_meta.get("start_qi", 85)),
		"awaken_combo": bool(mod_meta.get("awaken_combo", false)),
		"hero_pos": [1, 2],
		"hero_hp": 40,
		"hero_max_hp": 40,
		"ally_pos": [1, 1],
		"ally_hp": 28,
		"ally_max_hp": 28,
		"obstacles": [[2, 0], [3, 4]],
		"enemies": enemies,
		"open_log": "【自由演武沙盘】战场「%s」· 同门「%s」· 对阵「%s」· 词条「%s」！" % [
			str(stage_meta.get("name", "蜀山试剑台")),
			str(comp_meta.get("name", "沈听岚")),
			str(squad_meta.get("title", "苍玄伏兵阵")),
			str(mod_meta.get("title", "无词条")),
		],
	}


static func make_sandbox_board(chapter: Dictionary, raw_cfg: Dictionary, state: Dictionary = {}, free_practice := true) -> CourtyardHumanRules:
	var spec := resolve_spec(raw_cfg)
	return _build_configured_board(chapter, spec, state, free_practice)


const MUSIC_SQUARE_TIERS: Array[Dictionary] = [
	{"id": "beasts", "label": "兔蛇轻练", "full_title": "兔蛇陪练 · 全武艺畅试"},
	{"id": "moxiaosheng", "label": "莫笑生·变脸", "full_title": "莫笑生变脸试招 · 全武艺畅试"},
	{"id": "xiaozhige", "label": "萧止戈·重盾", "full_title": "萧止戈重盾破防 · 全武艺畅试"},
]


static func music_square_tier_meta(tier_id := "beasts") -> Dictionary:
	for td: Dictionary in MUSIC_SQUARE_TIERS:
		if str(td.get("id", "")) == tier_id:
			return td
	return MUSIC_SQUARE_TIERS[0]


static func make_music_square_duel_config(comp_id := "tinglan", tier_id := "beasts") -> Dictionary:
	var comp_meta: Dictionary = SANDBOX_COMPANIONS[0]
	for c: Dictionary in all_sandbox_companions():
		if str(c.get("id", "")) == comp_id:
			comp_meta = c
			break
	var cname := str(comp_meta.get("name", "沈听岚"))
	var t_meta := music_square_tier_meta(tier_id)
	var eff_tier := str(t_meta.get("id", "beasts"))
	var t_label := str(t_meta.get("label", "兔蛇轻练"))
	var t_full := str(t_meta.get("full_title", "兔蛇陪练 · 全武艺畅试"))
	var enemies_arr: Array = []
	var open_log := ""
	if eff_tier == "moxiaosheng":
		var sq_mo: Dictionary = {}
		for sq: Dictionary in SANDBOX_SQUADS:
			if str(sq.get("id", "")) == "squad_moxiaosheng":
				sq_mo = sq
				break
		var mo_leader := (sq_mo.get("leader", {}) as Dictionary).duplicate(true)
		mo_leader["hp"] = 56
		mo_leader["max_hp"] = 56
		mo_leader["shield"] = 2
		var mo_flank := (sq_mo.get("flank", {}) as Dictionary).duplicate(true)
		mo_flank["hp"] = 24
		mo_flank["max_hp"] = 24
		enemies_arr = [mo_leader, mo_flank]
		open_log = "【音乐广场·莫笑生变脸试招】偕「%s」演练破相断招，按 [T] 切派、[V] 换招、[G] 满气、[N] 换靶！" % cname
	elif eff_tier == "xiaozhige":
		var sq_xi: Dictionary = {}
		for sq2: Dictionary in SANDBOX_SQUADS:
			if str(sq2.get("id", "")) == "squad_xiaozhige":
				sq_xi = sq2
				break
		var xi_leader := (sq_xi.get("leader", {}) as Dictionary).duplicate(true)
		xi_leader["hp"] = 68
		xi_leader["max_hp"] = 68
		xi_leader["shield"] = 3
		var xi_flank := (sq_xi.get("flank", {}) as Dictionary).duplicate(true)
		xi_flank["hp"] = 28
		xi_flank["max_hp"] = 28
		enemies_arr = [xi_leader, xi_flank]
		open_log = "【音乐广场·萧止戈重盾破防】偕「%s」演练破盾重击，按 [T] 切派、[V] 换招、[G] 满气、[N] 换靶！" % cname
	else:
		enemies_arr = [
			{
				"id": "park_rabbit",
				"name": "草坪灵兔",
				"short_name": "灵兔",
				"team": "enemy",
				"role": "commander",
				"weapon": "staff",
				"advances": true,
				"pos": [3, 1],
				"hp": 36,
				"max_hp": 36,
				"shield": 1,
				"charging": false,
				"attack": {"label": "灵兔蹬腿", "effect": "strike", "range": 1, "damage": 3},
				"arsenal": [
					{"id": "rabbit_leap", "label": "疾风飞跃", "effect": "lunge", "range": 2, "damage": 4, "cooldown": 2},
				],
			},
			{
				"id": "park_snake",
				"name": "青竹草蛇",
				"short_name": "草蛇",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [3, 2],
				"hp": 40,
				"max_hp": 40,
				"shield": 1,
				"charging": true,
				"attack": {"label": "青竹毒牙", "effect": "pierce", "range": 1, "damage": 3},
				"arsenal": [
					{"id": "snake_whip", "label": "甩尾缠击", "effect": "push", "range": 1, "damage": 4, "cooldown": 2},
				],
			},
			{
				"id": "park_rabbit_b",
				"name": "敏捷花兔",
				"short_name": "花兔",
				"team": "enemy",
				"role": "flanker",
				"weapon": "staff",
				"advances": true,
				"pos": [4, 3],
				"hp": 32,
				"max_hp": 32,
				"shield": 0,
				"charging": false,
				"attack": {"label": "双耳旋风", "effect": "strike", "range": 1, "damage": 3},
			},
		]
		open_log = "【音乐广场全武艺试锋】偕同门「%s」迎战草坪灵兔与青竹草蛇，按 [T] 切派、[V] 换招、[G] 满气、[N] 换靶！" % cname
	return {
		"id": "music_square_" + eff_tier,
		"title": "世纪公园·音乐广场试武（%s）" % t_full,
		"stage_id": "stage_century_music_square",
		"stage_name": "世纪公园 · 音乐喷泉广场",
		"hour": "辰时",
		"companion_id": str(comp_meta.get("id", "tinglan")),
		"companion_name": cname,
		"all_arts_practice": true,
		"practice_tier_id": eff_tier,
		"practice_tier_label": t_label,
		"round_limit": 12,
		"start_qi": 100,
		"awaken_combo": true,
		"hero_hp": 60,
		"ally_hp": 40,
		"obstacles": [],
		"enemies": enemies_arr,
		"open_log": open_log,
	}


static func make_music_square_practice_board(chapter: Dictionary, comp_id := "tinglan", state: Dictionary = {}, tier_id := "beasts") -> CourtyardHumanRules:
	return make_custom_duel_board(chapter, make_music_square_duel_config(comp_id, tier_id), state, true)


static func make_custom_duel_board(chapter: Dictionary, duel_cfg: Dictionary, state: Dictionary = {}, free_practice := true) -> CourtyardHumanRules:
	var comp_id := str(duel_cfg.get("companion_id", "tinglan"))
	var comp_meta: Dictionary = SANDBOX_COMPANIONS[0]
	for c: Dictionary in all_sandbox_companions():
		if str(c.get("id", "")) == comp_id:
			comp_meta = c
			break
	var stage_id := str(duel_cfg.get("stage_id", "stage_pine_cliff"))
	var stage_meta: Dictionary = ScenicStage.catalog_entry(stage_id)
	var raw_enemies: Array = duel_cfg.get("enemies", []) as Array
	var enemies: Array = []
	for eu: Variant in raw_enemies:
		if eu is Dictionary:
			enemies.append((eu as Dictionary).duplicate(true))
	if enemies.is_empty():
		return null
	var all_arts := bool(duel_cfg.get("all_arts_practice", false))
	var spec := {
		"board_id": "century_park_" + str(duel_cfg.get("id", "duel")) + "_" + stage_id,
		"title": str(duel_cfg.get("title", "世纪公园切磋")),
		"stage_id": stage_id,
		"stage_name": str(stage_meta.get("name", "蜀山试剑台")),
		"hour": str(duel_cfg.get("hour", stage_meta.get("hour", "申时"))),
		"companion_id": comp_id,
		"companion_name": str(comp_meta.get("name", "沈听岚")),
		"squad_id": str(duel_cfg.get("id", "century_park_duel")),
		"all_arts_practice": all_arts,
		"practice_tier_id": str(duel_cfg.get("practice_tier_id", "beasts")),
		"practice_tier_label": str(duel_cfg.get("practice_tier_label", "兔蛇轻练")),
		"round_limit": int(duel_cfg.get("round_limit", 6)),
		"start_qi": int(duel_cfg.get("start_qi", 95)),
		"awaken_combo": bool(duel_cfg.get("awaken_combo", true)),
		"hero_pos": [1, 2],
		"hero_hp": int(duel_cfg.get("hero_hp", 42)),
		"hero_max_hp": int(duel_cfg.get("hero_hp", 42)),
		"ally_pos": [1, 1],
		"ally_hp": int(duel_cfg.get("ally_hp", 30)),
		"ally_max_hp": int(duel_cfg.get("ally_hp", 30)),
		"obstacles": (duel_cfg.get("obstacles", [[2, 0], [3, 4]]) as Array).duplicate(true),
		"enemies": enemies,
		"open_log": str(duel_cfg.get("open_log", "【世纪公园彩蛋切磋】全员随时开战！")),
	}
	return _build_configured_board(chapter, spec, state, true if all_arts else free_practice)


static func _build_configured_board(chapter: Dictionary, spec: Dictionary, state: Dictionary = {}, free_practice := true) -> CourtyardHumanRules:
	var rel := str(chapter.get("courtyard_human_encounter", "res://games/shu_chapter1/courtyard_human_encounter.json"))
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(rel))
	if not (parsed is Dictionary):
		return null
	var definition: Dictionary = (parsed as Dictionary).duplicate(true)
	var r_lim := int(spec.get("round_limit", 5))
	definition["id"] = str(spec.get("board_id", "sandbox_" + str(spec.get("stage_id", "pine")) + "_" + str(spec.get("squad_id", "guard"))))
	definition["round_limit"] = r_lim
	definition["obstacles"] = (spec.get("obstacles", [[2, 0], [3, 4]]) as Array).duplicate(true)
	definition["barricades"] = [{"id": "wooden_gate", "name": "演武石柱", "pos": [0, 4], "hp": 6, "max_hp": 6}]
	var b_title := str(spec.get("title", "自由演武 · " + str(spec.get("stage_name", ""))))
	definition["presentation"] = {
		"title": b_title,
		"win": "★ 演武破阵胜出！可于高光录复盘本战招式走势或换阵再战！",
		"loss": "此战未分全胜，按 [R] 立即可原阵重开或更换配装再战！",
		"open_log": str(spec.get("open_log", "")),
	}

	var comp_id := str(spec.get("companion_id", "tinglan"))
	var new_units: Array = []
	for u: Variant in (definition.get("units", []) as Array):
		if not (u is Dictionary):
			continue
		var ud := (u as Dictionary).duplicate(true)
		if str(ud.get("team", "")) != "player":
			continue
		if new_units.is_empty():
			ud["pos"] = (spec.get("hero_pos", [1, 2]) as Array).duplicate()
			ud["hp"] = int(spec.get("hero_hp", 40))
			ud["max_hp"] = int(spec.get("hero_max_hp", 40))
		else:
			ud["id"] = comp_id
			ud["name"] = str(spec.get("companion_name", "沈听岚"))
			match comp_id:
				"xiaotang":
					ud["short_name"] = "小棠"
				"yunzhou":
					ud["short_name"] = "云舟"
				"chuxi":
					ud["short_name"] = "楚汐"
				"hongying":
					ud["short_name"] = "红缨"
				"ally_xiaozhige":
					ud["short_name"] = "萧止戈"
				"ally_moxiaosheng":
					ud["short_name"] = "莫笑生"
				"ally_situ_qingmo":
					ud["short_name"] = "清墨"
				"ally_canglan_ke":
					ud["short_name"] = "苍澜"
				"ally_hua_qianluo":
					ud["short_name"] = "千络"
				"ally_shen_qiushui":
					ud["short_name"] = "秋水"
				"ally_li_cangya":
					ud["short_name"] = "苍崖"
				_:
					ud["short_name"] = "听岚"
			ud["pos"] = (spec.get("ally_pos", [1, 1]) as Array).duplicate()
			ud["hp"] = int(spec.get("ally_hp", 28))
			ud["max_hp"] = int(spec.get("ally_max_hp", 28))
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
	board.set_meta("sandbox_spec", spec.duplicate(true))
	var all_arts := bool(spec.get("all_arts_practice", false))
	if all_arts:
		free_practice = true
		board.set_meta("all_arts_practice", true)
		board.set_meta("practice_tier_id", str(spec.get("practice_tier_id", "beasts")))
		board.set_meta("practice_tier_label", str(spec.get("practice_tier_label", "兔蛇轻练")))

	var prof := BuildSystem.compute_combat_profile(state, free_practice)
	if all_arts:
		prof["all_arts_practice"] = true
		prof["qi_regen_bonus"] = int(prof.get("qi_regen_bonus", 0)) + 25
		prof["wentian_inherited"] = true
		prof["wentian_sword_unlocked"] = true
	var c_meta: Dictionary = {}
	for cm_v: Dictionary in BuildSystem.COMPANIONS + BuildSystem.NGPLUS_SPECIAL_COMPANIONS:
		if str(cm_v.get("id", "")) == comp_id:
			c_meta = cm_v
			break
	var active_flags: Dictionary = BuildSystem.get_sandbox_flags() if free_practice else (state.get("flags", {}) as Dictionary)
	prof["companion_id"] = comp_id
	prof["companion_unit_name"] = str(c_meta.get("unit_name", spec.get("companion_name", "沈听岚")))
	prof["companion_name"] = str(c_meta.get("name", spec.get("companion_name", "沈听岚")))
	prof["companion_hp"] = int(spec.get("ally_hp", c_meta.get("hp", 28)))
	prof["companion_reach"] = int(c_meta.get("reach", 1))
	prof["heroine_weapon"] = BuildSystem.active_heroine_weapon(comp_id, active_flags)
	if BuildSystem.COMPANION_RELICS.has(comp_id) and (free_practice or BuildSystem.is_companion_relic_unlocked(comp_id, state, false)):
		prof["companion_relic"] = (BuildSystem.COMPANION_RELICS[comp_id] as Dictionary).duplicate(true)
	elif not BuildSystem.COMPANION_RELICS.has(comp_id):
		prof["companion_relic"] = {}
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
	elif BuildSystem.COMBO_SKILLS.has(comp_id):
		prof["combo_skill"] = (BuildSystem.COMBO_SKILLS[comp_id] as Dictionary).duplicate(true)
	BuildSystem.apply_profile_to_board(board, prof)

	if board.units.size() > 0:
		board.units[0]["hp"] = int(spec.get("hero_hp", 40))
		board.units[0]["max_hp"] = int(spec.get("hero_max_hp", 40))
	if board.units.size() > 1:
		board.units[1]["hp"] = int(spec.get("ally_hp", 28))
		board.units[1]["max_hp"] = int(spec.get("ally_max_hp", 28))
	var e_defs: Array = spec.get("enemies", []) as Array
	var e_cursor := 0
	for uidx: int in range(board.units.size()):
		var bu: Dictionary = board.units[uidx]
		if int(bu.get("team", 0)) == 1 and e_cursor < e_defs.size():
			var edef: Dictionary = e_defs[e_cursor] as Dictionary
			bu["hp"] = int(edef.get("hp", 14))
			bu["max_hp"] = int(edef.get("max_hp", 14))
			bu["shield"] = int(edef.get("shield", 0))
			bu["sword_shield"] = int(edef.get("shield", 0))
			bu["charging"] = bool(edef.get("charging", false))
			e_cursor += 1
	return board
