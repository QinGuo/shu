extends RefCounted
class_name WestLakeTenViewsDirector

## 西湖十景 · 每景独立交互剧情 + 3D HD-2D 专属试剑战局导演
## NOTE: Deliberately stores NO res://assets/art/hangzhou_* literals so build_chapter1_web.py
## never pulls hangzhou.pck textures into core index.pck. Backdrops resolve dynamically at runtime
## from the streamed Hangzhou pack (with core FALLBACK_BACKDROP safety fallback).

const ShushanSandboxArenaDirector := preload("res://scripts/chapter1/shushan_sandbox_arena_director.gd")
const CourtyardHumanRules := preload("res://scripts/chapter1/courtyard_human_rules.gd")

const PROGRESS_PATH := "user://shu_westlake_ten_views.json"
const FALLBACK_BACKDROP := "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp"
const ALL_CLEARED_TITLE := "十景听雨客"

const TEN_VIEWS: Array[Dictionary] = [
	{
		"id": "sudi_chunxiao",
		"order": 1,
		"numeral": "一",
		"name": "苏堤春晓",
		"subtitle": "堤碑晨露 · 初试春风",
		"scene_id": "hangzhou_sudi_chunxiao",
		"alias_scenes": ["hangzhou_sudi"],
		"visit_action": "hangzhou_visit_sudi_chunxiao",
		"story_scene_id": "story_westlake_sudi_chunxiao",
		"battle_title": "苏堤春晓 · 堤碑试锋",
		"stage_id": "stage_hangzhou_westlake",
		"hour": "辰时",
		"weather": "morning_mist",
		"music_suite": "hangzhou_westlake_rain",
		"companion_id": "chuxi",
		"companion_name": "林楚汐",
		"tier": "ink_plaque",
		"opponent_summary": "钱塘快剑手 × 堤岸游侠",
		"open_log": "【西湖十景 · 苏堤春晓】晨雾未散，偕林楚汐依苏堤碑亭试剑，借荷风步法截击钱塘快剑！",
		"enemies": [
			{
				"id": "jiangnan_duelist",
				"name": "钱塘快剑手",
				"short_name": "快剑手",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"advances": true,
				"pos": [3, 2],
				"hp": 19,
				"max_hp": 19,
				"shield": 1,
				"charging": false,
				"attack": {"label": "春堤穿柳刺", "effect": "strike", "range": 1, "damage": 4},
			},
			{
				"id": "blade_disciple",
				"name": "堤岸游侠",
				"short_name": "游侠",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 1],
				"hp": 13,
				"max_hp": 13,
				"shield": 0,
				"charging": false,
				"attack": {"label": "斜掠快刃", "effect": "strike", "range": 1, "damage": 3},
			},
		],
		"story": {
			"chapter": "西湖十景 · 其一",
			"title": "苏堤春晓 · 堤碑晨露",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "chuxi",
					"hero_expr": "neutral",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "辰时微露润在苏堤石碑上，六桥烟柳才刚泛青，湖面却已掠来几名不善的游侠。",
				},
				{
					"speaker": "林楚汐",
					"npc_id": "chuxi",
					"hero_expr": "thoughtful",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "林楚汐合拢碧荷油纸伞轻点石阶：「有人嫌今晨湖风太静，想借苏堤古碑试一试蜀山弟子的新剑。」",
				},
				{
					"speaker": "江砚秋",
					"npc_id": "chuxi",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "江砚秋抬剑挽了半圈剑花：「正巧苏堤晓风清爽，既送上门来练手，便陪他们过上几招！」",
				},
				{
					"speaker": "林楚汐",
					"npc_id": "chuxi",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "林楚汐袖间清风微展：「留神他们沿堤绕背，站稳荷风步位便可蓄气先发！」",
				},
			],
			"choices": [
				{
					"label": "先占堤碑侧位，待林楚汐展伞护阵",
					"react_beats": [
						{
							"speaker": "林楚汐",
							"npc_id": "chuxi",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "林楚汐唇角含笑：「好眼光——今朝第一剑，便从苏堤春晓起势！」",
						},
					],
				},
				{
					"label": "迎着晓雾抢步试锋，莫让对方布开阵脚",
					"react_beats": [
						{
							"speaker": "江砚秋",
							"npc_id": "chuxi",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "青锋出鞘半寸，水露随剑气四散，两人即刻踏步入阵！",
						},
					],
				},
			],
		},
	},
	{
		"id": "lotus_yard",
		"order": 2,
		"numeral": "二",
		"name": "曲院风荷",
		"subtitle": "醉步踏荷 · 酒瓮护泉",
		"scene_id": "hangzhou_lotus_yard",
		"alias_scenes": [],
		"visit_action": "hangzhou_visit_lotus_yard",
		"story_scene_id": "story_westlake_lotus_yard",
		"battle_title": "曲院风荷 · 醉荷试剑",
		"stage_id": "stage_hangzhou_lotus_yard",
		"hour": "辰时",
		"weather": "sunny",
		"music_suite": "hangzhou_westlake_rain",
		"companion_id": "xiaotang",
		"companion_name": "唐小棠",
		"tier": "boss_duel",
		"opponent_summary": "醉荷狂客·柳千盏 × 护酒暗弓客",
		"open_log": "【西湖十景 · 曲院风荷】酒剑狂客柳千盏抱瓮当廊，偕唐小棠借荷风步位接招护酒！",
		"enemies": [
			{
				"id": "liu_qianshang",
				"name": "柳千盏",
				"short_name": "柳千盏",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"is_boss": true,
				"advances": true,
				"pos": [3, 2],
				"hp": 27,
				"max_hp": 27,
				"shield": 1,
				"charging": true,
				"attack": {"label": "醉踏风荷", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "liu_lotus_step", "label": "醉踏风荷", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
					{"id": "liu_wine_wave", "label": "倾瓮泼浪", "effect": "push", "range": 1, "damage": 5, "push_distance": 1, "cooldown": 2},
				],
			},
			{
				"id": "jinjiang_archer",
				"name": "护酒暗弓客",
				"short_name": "暗弓客",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 1],
				"hp": 15,
				"max_hp": 15,
				"shield": 0,
				"charging": false,
				"attack": {"label": "穿荷暗箭", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
		"story": {
			"chapter": "西湖十景 · 其二",
			"title": "曲院风荷 · 醉荷论酒",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "liu_qianshang",
					"hero_expr": "neutral",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "曲院荷塘酒香扑鼻，碧荷长衫的醉汉柳千盏斜倚栏杆，左手高举青瓷酒碗，右肩稳稳扛着秋水阔剑。",
				},
				{
					"speaker": "柳千盏",
					"npc_id": "liu_qianshang",
					"hero_expr": "thoughtful",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "柳千盏仰头饮尽半碗朗笑：「想讨这坊里压箱底的十年荷花酒？先接老夫三招醉步踏荷！谁溅湿酒坛半滴就算败！」",
				},
				{
					"speaker": "唐小棠",
					"npc_id": "xiaotang",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "唐小棠亮起银杏针哼道：「醉鬼大叔好大口气！师兄，咱们借风荷叠浪格灵巧走位，看我替他醒醒酒！」",
				},
				{
					"speaker": "柳千盏",
					"npc_id": "liu_qianshang",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "阔剑划开荷风清香：「痛快！别踩翻老夫的青瓷碗——出招吧！」",
				},
			],
			"choices": [
				{
					"label": "抢占荷叶步格逼水反推，先破酒剑蓄势",
					"react_beats": [
						{
							"speaker": "唐小棠",
							"npc_id": "xiaotang",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "「好！银梭封住竹廊弓手，酒坛一滴莫洒！」",
						},
					],
				},
				{
					"label": "稳护酒瓮与水栏之间，待醉步露绽合击",
					"react_beats": [
						{
							"speaker": "柳千盏",
							"npc_id": "liu_qianshang",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "none",
							"text": "荷风叠浪卷起酒香，两人已迎上阔剑！",
						},
					],
				},
			],
		},
	},
	{
		"id": "autumn_moon",
		"order": 3,
		"numeral": "三",
		"name": "平湖秋月",
		"subtitle": "白玉月台 · 琴剑澄心",
		"scene_id": "hangzhou_autumn_moon",
		"alias_scenes": [],
		"visit_action": "hangzhou_visit_autumn_moon",
		"story_scene_id": "story_westlake_autumn_moon",
		"battle_title": "平湖秋月 · 听剑夜台",
		"stage_id": "stage_hangzhou_autumn_moon",
		"hour": "酉时",
		"weather": "night_rain",
		"music_suite": "hangzhou_westlake_rain",
		"companion_id": "chuxi",
		"companion_name": "林楚汐",
		"tier": "boss_duel",
		"opponent_summary": "听剑楼主·谢清秋 × 白堤玉箫客",
		"open_log": "【西湖十景 · 平湖秋月】白玉月台镜湖映月，听剑楼主谢清秋设十步琴剑台，邀以伞剑印心！",
		"enemies": [
			{
				"id": "ch2_xie_qingqiu",
				"name": "谢清秋",
				"short_name": "谢清秋",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"is_boss": true,
				"advances": true,
				"pos": [3, 2],
				"hp": 29,
				"max_hp": 29,
				"shield": 1,
				"charging": true,
				"attack": {"label": "平湖秋月剑", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "xie_split_moon", "label": "平湖分月", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
					{"id": "xie_fan_wave", "label": "流波折扇", "effect": "flurry", "range": 1, "damage": 4, "followup_damage": 3, "cooldown": 2},
				],
			},
			{
				"id": "xihu_flute_scholar",
				"name": "白堤玉箫客",
				"short_name": "玉箫客",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 2],
				"hp": 16,
				"max_hp": 16,
				"shield": 0,
				"charging": false,
				"attack": {"label": "秋水玉箫", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
		"story": {
			"chapter": "西湖十景 · 其三",
			"title": "平湖秋月 · 白堤问剑",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "xie_qingqiu",
					"hero_expr": "neutral",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "秋月正沉入碧水玉台，湖面静若古镜。听剑楼主谢清秋素手按扇立在月影里，身侧玉箫客轻拭竹箫。",
				},
				{
					"speaker": "谢清秋",
					"npc_id": "xie_qingqiu",
					"hero_expr": "thoughtful",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "谢清秋轻笑回眸：「平湖秋月一年只得这几夜清色，空赏怎可轻负？楚汐小头，让我看看你新悟的天心伞剑配上蜀山剑意，有几分火候。」",
				},
				{
					"speaker": "林楚汐",
					"npc_id": "chuxi",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "heart",
					"text": "林楚汐展扇护住江砚秋身侧低声道：「谢楼主剑路轻灵极快，借月台镜心格侧背袭破绽，留神玉箫客远程呼应！」",
				},
				{
					"speaker": "谢清秋",
					"npc_id": "xie_qingqiu",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "sparkle",
					"text": "水波轻晃，谢清秋收扇出剑：「秋月澄心——请两位指教！」",
				},
			],
			"choices": [
				{
					"label": "拱手一礼，抢占月台镜心格正面拆解快剑",
					"react_beats": [
						{
							"speaker": "谢清秋",
							"npc_id": "xie_qingqiu",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "「爽快！且看这一剑『平湖分月』！」",
						},
					],
				},
				{
					"label": "同林楚汐伞剑合鸣，先断白堤玉箫音波",
					"react_beats": [
						{
							"speaker": "林楚汐",
							"npc_id": "chuxi",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "伞影垂落玉台，二人默契踏定六角星位！",
						},
					],
				},
			],
		},
	},
	{
		"id": "duanqiao",
		"order": 4,
		"numeral": "四",
		"name": "断桥残雪",
		"subtitle": "石拱残雪 · 寒霜映伞",
		"scene_id": "hangzhou_duanqiao",
		"alias_scenes": [],
		"visit_action": "hangzhou_visit_duanqiao",
		"story_scene_id": "story_westlake_duanqiao",
		"battle_title": "断桥残雪 · 桥脊截风",
		"stage_id": "stage_hangzhou_westlake",
		"hour": "辰时",
		"weather": "sunset_glow",
		"music_suite": "hangzhou_westlake_rain",
		"companion_id": "tinglan",
		"companion_name": "沈听岚",
		"tier": "ink_plaque",
		"opponent_summary": "断桥快剑首 × 伏廊刀卫",
		"open_log": "【西湖十景 · 断桥残雪】白堤桥脊狭路相逢，偕沈听岚寒霜护阵，借桥栏逼退袭者！",
		"enemies": [
			{
				"id": "jiangnan_duelist",
				"name": "断桥快剑首",
				"short_name": "断桥剑",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"advances": true,
				"pos": [3, 2],
				"hp": 21,
				"max_hp": 21,
				"shield": 1,
				"charging": true,
				"attack": {"label": "桥脊急掠", "effect": "strike", "range": 1, "damage": 5},
			},
			{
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
				"attack": {"label": "侧栏劈斩", "effect": "strike", "range": 1, "damage": 4},
			},
		],
		"story": {
			"chapter": "西湖十景 · 其四",
			"title": "断桥残雪 · 桥脊试锋",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "tinglan",
					"hero_expr": "neutral",
					"npc_expr": "neutral",
					"npc_emote": "none",
					"text": "断桥石拱半遮寒霜，桥身窄而长，正可凭栏而守。几名借查验桥堤为名的剑客却突然横剑截路。",
				},
				{
					"speaker": "沈听岚",
					"npc_id": "tinglan",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "沈听岚指尖扣紧剑格，吐息在冷风里凝出一缕白雾：「石桥两侧便是湖水，正适合一记挑月把他们逼下水去。」",
				},
				{
					"speaker": "江砚秋",
					"npc_id": "tinglan",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "江砚秋顺手拍了拍石栏：「桥栏虽有残雪不滑，不过咱们占定桥心，看谁先被震退！」",
				},
				{
					"speaker": "沈听岚",
					"npc_id": "tinglan",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "「听岚剑意随时协防——走，上桥！」",
				},
			],
			"choices": [
				{
					"label": "依石拱卡定正中，借击退触发桥畔逼水伤",
					"react_beats": [
						{
							"speaker": "沈听岚",
							"npc_id": "tinglan",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "霜锋出匣，断桥之上立刻寒光相映！",
						},
					],
				},
				{
					"label": "稳守待敌绕背时反手合击",
					"react_beats": [
						{
							"speaker": "江砚秋",
							"npc_id": "tinglan",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "none",
							"text": "两人脚踩石拱稳步向前，只等对手招老！",
						},
					],
				},
			],
		},
	},
	{
		"id": "willow_orioles",
		"order": 5,
		"numeral": "五",
		"name": "柳浪闻莺",
		"subtitle": "柳荫听莺 · 枪风惊枝",
		"scene_id": "hangzhou_willow_orioles",
		"alias_scenes": [],
		"visit_action": "hangzhou_visit_willow_orioles",
		"story_scene_id": "story_westlake_willow_orioles",
		"battle_title": "柳浪闻莺 · 竹柳破阵",
		"stage_id": "stage_bamboo_pavilion",
		"hour": "辰时",
		"weather": "sunny",
		"music_suite": "hangzhou_westlake_rain",
		"companion_id": "hongying",
		"companion_name": "祝红缨",
		"tier": "ink_plaque",
		"opponent_summary": "清波重盾卫 × 北境游哨箭手",
		"open_log": "【西湖十景 · 柳浪闻莺】深柳丛中竟藏边关暗哨，偕祝红缨双刀红缨直破重盾！",
		"enemies": [
			{
				"id": "ch2_altar_guard",
				"name": "清波重盾卫",
				"short_name": "重盾卫",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"advances": true,
				"pos": [3, 2],
				"hp": 22,
				"max_hp": 22,
				"shield": 2,
				"charging": false,
				"attack": {"label": "重盾顿击", "effect": "strike", "range": 1, "damage": 5},
			},
			{
				"id": "jinjiang_archer",
				"name": "北境游哨箭手",
				"short_name": "游哨箭",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 2],
				"hp": 14,
				"max_hp": 14,
				"shield": 0,
				"charging": false,
				"attack": {"label": "穿柳快箭", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
		"story": {
			"chapter": "西湖十景 · 其五",
			"title": "柳浪闻莺 · 柳暗惊哨",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "hongying",
					"hero_expr": "neutral",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "东岸长柳垂成绿浪，本该只闻黄莺清鸣，祝红缨却忽然横枪拦住去路，目光一凝望向柳林深处。",
				},
				{
					"speaker": "祝红缨",
					"npc_id": "hongying",
					"hero_expr": "thoughtful",
					"npc_expr": "serious",
					"npc_emote": "drop",
					"text": "祝红缨压低声音：「这不是临安本地口音——柳荫背面伏着戴铁盾的重装哨兵，十有八九是从北境潜入城的细作！」",
				},
				{
					"speaker": "江砚秋",
					"npc_id": "hongying",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "江砚秋立刻反手按住剑鞘：「难怪刚刚那声鸟鸣调子不对，原来是暗哨传信！」",
				},
				{
					"speaker": "祝红缨",
					"npc_id": "hongying",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "祝红缨振腕抖出红缨枪花：「盾甲交给我的红缨破甲，你只管截住后头的弓箭手，别惊飞了满枝真黄莺！」",
				},
			],
			"choices": [
				{
					"label": "正面以重招配合红缨枪先碎铁盾",
					"react_beats": [
						{
							"speaker": "祝红缨",
							"npc_id": "hongying",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "「好！看本姑娘一枪挑开他的铁壳！」",
						},
					],
				},
				{
					"label": "绕柳侧斜影掠步，先断远射暗箭",
					"react_beats": [
						{
							"speaker": "江砚秋",
							"npc_id": "hongying",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "绿柳翻涌间枪剑齐动，瞬间扑入战圈！",
						},
					],
				},
			],
		},
	},
	{
		"id": "huagang",
		"order": 6,
		"numeral": "六",
		"name": "花港观鱼",
		"subtitle": "枫桥锦鲤 · 观水悟剑",
		"scene_id": "hangzhou_huagang",
		"alias_scenes": [],
		"visit_action": "hangzhou_visit_huagang",
		"story_scene_id": "story_westlake_huagang",
		"battle_title": "花港观鱼 · 丹枫试剑",
		"stage_id": "stage_hangzhou_huagang",
		"hour": "申时",
		"weather": "sunset_glow",
		"music_suite": "hangzhou_westlake_rain",
		"companion_id": "yunzhou",
		"companion_name": "顾云舟",
		"tier": "boss_duel",
		"opponent_summary": "丹枫剑隐·沈秋水 × 追枫女剑徒",
		"open_log": "【西湖十景 · 花港观鱼】红枫落满锦鲤清池，园主沈秋水执秋水细剑邀试轻灵合击！",
		"enemies": [
			{
				"id": "shen_qiushui",
				"name": "沈秋水",
				"short_name": "沈秋水",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"is_boss": true,
				"advances": true,
				"pos": [3, 2],
				"hp": 27,
				"max_hp": 27,
				"shield": 1,
				"charging": false,
				"attack": {"label": "红鲤穿波", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "shen_maple_dash", "label": "追枫掠影", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
					{"id": "shen_carp_flurry", "label": "红鲤穿波", "effect": "flurry", "range": 1, "damage": 4, "followup_damage": 3, "cooldown": 2},
				],
			},
			{
				"id": "jiangnan_duelist",
				"name": "追枫女剑徒",
				"short_name": "追枫徒",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 2],
				"hp": 16,
				"max_hp": 16,
				"shield": 0,
				"charging": false,
				"attack": {"label": "追枫断风", "effect": "strike", "range": 1, "damage": 4},
			},
		],
		"story": {
			"chapter": "西湖十景 · 其六",
			"title": "花港观鱼 · 丹枫悟剑",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "shen_qiushui",
					"hero_expr": "neutral",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "枫桥下锦鲤成群，落叶红似云霞。素白剑衣外披丹枫披帛的沈秋水倚栏观鱼，指尖轻按秋水细剑。",
				},
				{
					"speaker": "沈秋水",
					"npc_id": "shen_qiushui",
					"hero_expr": "thoughtful",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "沈秋水轻声一笑：「听闻听剑楼师姐夸你与顾少侠身法灵动。我观这池锦鲤『游而不惊水纹』，今日正好比比谁的步法更轻巧！」",
				},
				{
					"speaker": "顾云舟",
					"npc_id": "yunzhou",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "顾云舟合扇应礼：「丹枫剑隐的名头早有耳闻！砚秋，莫惊扰池中红鲤，咱们以静制动迎她快剑！」",
				},
				{
					"speaker": "沈秋水",
					"npc_id": "shen_qiushui",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "一片丹枫贴水面掠过：「请看这一式『红鲤穿波』——莫眨眼！」",
				},
			],
			"choices": [
				{
					"label": "以静制动，待红枫快剑落空时反手合击",
					"react_beats": [
						{
							"speaker": "顾云舟",
							"npc_id": "yunzhou",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "「妙极，看清步位破绽再递剑！」",
						},
					],
				},
				{
					"label": "抢步前压，与顾云舟连环破盾合击",
					"react_beats": [
						{
							"speaker": "沈秋水",
							"npc_id": "shen_qiushui",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "none",
							"text": "池面锦鲤摆尾散开，剑光已如红枫飞舞！",
						},
					],
				},
			],
		},
	},
	{
		"id": "leifeng",
		"order": 7,
		"numeral": "七",
		"name": "雷峰夕照",
		"subtitle": "残阳塔影 · 止戈重剑",
		"scene_id": "hangzhou_leifeng",
		"alias_scenes": [],
		"visit_action": "hangzhou_visit_leifeng",
		"story_scene_id": "story_westlake_leifeng",
		"battle_title": "雷峰夕照 · 尊者重剑",
		"stage_id": "stage_hangzhou_leifeng",
		"hour": "申时",
		"weather": "sunset_glow",
		"music_suite": "boss_storm_duel",
		"companion_id": "yunzhou",
		"companion_name": "顾云舟",
		"tier": "boss_duel",
		"opponent_summary": "天衡尊者·萧止戈 × 天衡铁盾卫",
		"open_log": "【西湖十景 · 雷峰夕照】暮霞塔影压湖，天衡尊者萧止戈横百斤玄铁重剑，直问正道剑心！",
		"enemies": [
			{
				"id": "boss_xiaozhige",
				"name": "萧止戈",
				"short_name": "萧止戈",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"is_boss": true,
				"advances": true,
				"pos": [3, 2],
				"hp": 33,
				"max_hp": 33,
				"shield": 2,
				"charging": true,
				"attack": {"label": "玄铁归寂斩", "effect": "strike", "range": 1, "damage": 6},
				"arsenal": [
					{"id": "xiao_iron_sweep", "label": "玄铁横扫", "effect": "push", "range": 1, "damage": 6, "cooldown": 2},
					{"id": "xiao_rock_uppercut", "label": "重剑断岳", "effect": "uppercut", "range": 2, "damage": 7, "break_guard": true, "cooldown": 2},
				],
			},
			{
				"id": "ch2_altar_guard",
				"name": "天衡铁盾卫",
				"short_name": "铁盾卫",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 2],
				"hp": 18,
				"max_hp": 18,
				"shield": 1,
				"charging": false,
				"attack": {"label": "夕照横挡", "effect": "strike", "range": 1, "damage": 4},
			},
		],
		"story": {
			"chapter": "西湖十景 · 其七",
			"title": "雷峰夕照 · 玄铁拦湖",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "xiaozhige",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "酉初残阳将雷峰古塔长影洒满暮霞塔坪，天衡尊者萧止戈单手按住百斤无锋玄铁重剑，背对湖光静候多时。",
				},
				{
					"speaker": "萧止戈",
					"npc_id": "xiaozhige",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "qi",
					"text": "萧止戈声若沉铁：「江砚秋，若执剑入世却遇强权乱法，你是欲『止戈』收剑求安，还是敢亮锋替苍生破开死水？」",
				},
				{
					"speaker": "顾云舟",
					"npc_id": "yunzhou",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "drop",
					"text": "顾云舟横剑身前低喝：「他身上玄铁罡阵厚重无比！借夕照破甲格侧翼破盾后再合击，切忌正面硬拼！」",
				},
				{
					"speaker": "萧止戈",
					"npc_id": "xiaozhige",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "萧止戈单臂抡起玄铁重剑，晚霞尘烟骤起：「话再多不如一剑答卷——立稳脚跟再来！」",
				},
			],
			"choices": [
				{
					"label": "请顾云舟正面御盾，自侧面破盾切入作答",
					"react_beats": [
						{
							"speaker": "顾云舟",
							"npc_id": "yunzhou",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "「好，我来承第一记沉势，你趁空绕侧碎他重盾！」",
						},
					],
				},
				{
					"label": "迎着残阳直出破防重剑，正面回应尊者之问",
					"react_beats": [
						{
							"speaker": "萧止戈",
							"npc_id": "xiaozhige",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "「有胆气！夕照塔前，请接剑！」",
						},
					],
				},
			],
		},
	},
	{
		"id": "twin_peaks",
		"order": 8,
		"numeral": "八",
		"name": "双峰插云",
		"subtitle": "洪春云岭 · 问剑双峰",
		"scene_id": "hangzhou_twin_peaks",
		"alias_scenes": [],
		"visit_action": "hangzhou_visit_twin_peaks",
		"story_scene_id": "story_westlake_twin_peaks",
		"battle_title": "双峰插云 · 师叔考较",
		"stage_id": "stage_pine_cliff",
		"hour": "申时",
		"weather": "morning_mist",
		"music_suite": "sword_skirmish",
		"companion_id": "tinglan",
		"companion_name": "沈听岚",
		"tier": "boss_duel",
		"opponent_summary": "余观涛师叔 × 蜀山内门师兄",
		"open_log": "【西湖十景 · 双峰插云】洪春桥上云雾涌起，余观涛师叔于江南山岭突考蜀山阵法！",
		"enemies": [
			{
				"id": "ch2_guantao_master",
				"name": "余观涛",
				"short_name": "余师叔",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"is_boss": true,
				"advances": true,
				"pos": [3, 2],
				"hp": 26,
				"max_hp": 26,
				"shield": 2,
				"charging": true,
				"attack": {"label": "双峰云海剑", "effect": "strike", "range": 1, "damage": 6},
			},
			{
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
				"attack": {"label": "青崖刺", "effect": "strike", "range": 1, "damage": 4},
			},
		],
		"story": {
			"chapter": "西湖十景 · 其八",
			"title": "双峰插云 · 洪春论剑",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "guantao",
					"hero_expr": "neutral",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "雨后山云漫过洪春桥，南北两峰只露青黑尖顶。白须青袍的身影正倚栏望山，竟是远游至此的余观涛师叔！",
				},
				{
					"speaker": "余观涛",
					"npc_id": "guantao",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "余观涛抚须大笑：「出来历练数月，听闻你们在钱塘声名渐起——恰逢云破双峰，师叔不摆架子，就近考校你们几剑！」",
				},
				{
					"speaker": "沈听岚",
					"npc_id": "tinglan",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "沈听岚拱手施礼，眼中跃跃欲试：「师叔稳守反制最严密，切忌急躁轻进，趁云石地形加攻再同出天书绝招！」",
				},
				{
					"speaker": "余观涛",
					"npc_id": "guantao",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "sparkle",
					"text": "余观涛并指作剑一引：「山风既起——把在蜀山学过的真功夫全使出来！」",
				},
			],
			"choices": [
				{
					"label": "恭请师叔指点：弟子必以十成剑意作答",
					"react_beats": [
						{
							"speaker": "余观涛",
							"npc_id": "guantao",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "「好气象！双峰为证，放手递剑！」",
						},
					],
				},
				{
					"label": "抢占云石剑意高地，请师妹协防合击",
					"react_beats": [
						{
							"speaker": "沈听岚",
							"npc_id": "tinglan",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "寒光映雪松，双剑当即随山风起势！",
						},
					],
				},
			],
		},
	},
	{
		"id": "nanping_bell",
		"order": 9,
		"numeral": "九",
		"name": "南屏晚钟",
		"subtitle": "净慈暮钟 · 铁血论道",
		"scene_id": "hangzhou_nanping_bell",
		"alias_scenes": [],
		"visit_action": "hangzhou_visit_nanping_bell",
		"story_scene_id": "story_westlake_nanping_bell",
		"battle_title": "南屏晚钟 · 钟院试锋",
		"stage_id": "stage_qingcheng_gate",
		"hour": "酉时",
		"weather": "sunset_glow",
		"music_suite": "boss_storm_duel",
		"companion_id": "hongying",
		"companion_name": "祝红缨",
		"tier": "boss_duel",
		"opponent_summary": "北关铁将·陆沉舟 × 边关刀卫",
		"open_log": "【西湖十景 · 南屏晚钟】暮钟余韵震山谷，北关铁将陆沉舟亲以军阵枪法叩问南屏！",
		"enemies": [
			{
				"id": "north_iron_general",
				"name": "陆沉舟",
				"short_name": "陆沉舟",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"is_boss": true,
				"advances": true,
				"pos": [3, 2],
				"hp": 28,
				"max_hp": 28,
				"shield": 2,
				"charging": true,
				"attack": {"label": "南屏铁甲枪", "effect": "strike", "range": 1, "damage": 6},
			},
			{
				"id": "blade_disciple",
				"name": "边关刀卫",
				"short_name": "刀卫",
				"team": "enemy",
				"role": "flanker",
				"weapon": "blade",
				"advances": true,
				"pos": [4, 2],
				"hp": 15,
				"max_hp": 15,
				"shield": 0,
				"charging": false,
				"attack": {"label": "铁壁沉刀", "effect": "strike", "range": 1, "damage": 4},
			},
		],
		"story": {
			"chapter": "西湖十景 · 其九",
			"title": "南屏晚钟 · 钟声问阵",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "lu_chenzhou",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "酉时暮钟自净慈寺铜钟荡开，一声余韵落尽南屏山墙。披玄铁残甲的陆沉舟竟也独自站在院墙之外听钟。",
				},
				{
					"speaker": "祝红缨",
					"npc_id": "hongying",
					"hero_expr": "serious",
					"npc_expr": "worried",
					"npc_emote": "drop",
					"text": "祝红缨握紧枪杆迎上前去：「陆将军——你身带旧伤还在临安逗留，究竟要护谁，还是要试我们的锋芒？」",
				},
				{
					"speaker": "陆沉舟",
					"npc_id": "lu_chenzhou",
					"hero_expr": "thoughtful",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "陆沉舟抬眼望了望钟楼：「北关来信说不久后山海关外必起风雪……若不能亲眼看看你们是否当真接得住沙场煞气，我怎敢把背后托付于人？」",
				},
				{
					"speaker": "陆沉舟",
					"npc_id": "lu_chenzhou",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "第二声暮钟悠然再鸣，陆沉舟铁枪顿地：「就在这钟声落尽前，让我试试江南双锋！」",
				},
			],
			"choices": [
				{
					"label": "以枪剑合璧正迎铁甲重势，证明可托生死",
					"react_beats": [
						{
							"speaker": "祝红缨",
							"npc_id": "hongying",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "「好！请陆将军验明我们的斤两！」",
						},
					],
				},
				{
					"label": "趁暮钟余音先破边卫护卫，再合围断招",
					"react_beats": [
						{
							"speaker": "陆沉舟",
							"npc_id": "lu_chenzhou",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "暮色沉落石坪，铁枪与青锋破空相撞！",
						},
					],
				},
			],
		},
	},
	{
		"id": "three_pools",
		"order": 10,
		"numeral": "十",
		"name": "三潭印月",
		"subtitle": "石灯洲心 · 破相压轴",
		"scene_id": "hangzhou_three_pools",
		"alias_scenes": [],
		"visit_action": "hangzhou_visit_three_pools",
		"story_scene_id": "story_westlake_three_pools",
		"battle_title": "三潭印月 · 镜湖破相",
		"stage_id": "stage_hangzhou_three_pools",
		"hour": "酉时",
		"weather": "night_rain",
		"music_suite": "boss_storm_duel",
		"companion_id": "chuxi",
		"companion_name": "林楚汐",
		"tier": "boss_duel",
		"opponent_summary": "残戏客·莫笑生 × 影阁镜月使",
		"open_log": "【西湖十景 · 三潭印月】三座中空石塔映月成阵，残戏客莫笑生三面变脸压轴登场！",
		"enemies": [
			{
				"id": "boss_moxiaosheng",
				"name": "莫笑生",
				"short_name": "莫笑生",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"is_boss": true,
				"advances": true,
				"pos": [3, 2],
				"hp": 34,
				"max_hp": 34,
				"shield": 2,
				"charging": true,
				"attack": {"label": "三潭幻相丝", "effect": "strike", "range": 1, "damage": 6},
				"arsenal": [
					{"id": "mo_red_cleave", "label": "赤面·怒目快刃", "effect": "push", "range": 1, "damage": 6, "cooldown": 2},
					{"id": "mo_ink_puppet", "label": "墨面·悬丝反绞", "effect": "flurry", "range": 1, "damage": 5, "followup_damage": 2, "cooldown": 2},
				],
			},
			{
				"id": "xihu_flute_scholar",
				"name": "影阁镜月使",
				"short_name": "镜月使",
				"team": "enemy",
				"role": "flanker",
				"weapon": "sword",
				"advances": true,
				"pos": [4, 2],
				"hp": 17,
				"max_hp": 17,
				"shield": 0,
				"charging": false,
				"attack": {"label": "夜舟惊弦", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
		"story": {
			"chapter": "西湖十景 · 其十（压轴）",
			"title": "三潭印月 · 镜面戏台",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "moxiaosheng",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "湖心石灯洲外三座中空石塔点亮灯月，水面映出三十三轮明月。影阁镜月使轻拨弦音，莫笑生自白雾里掀面而笑。",
				},
				{
					"speaker": "莫笑生",
					"npc_id": "moxiaosheng",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "莫笑生指尖缠着绯红傀儡丝轻拍石灯：「天上一个月，水里三口潭——各位少侠分得清哪一张是我真笑面，哪一张是画皮么？」",
				},
				{
					"speaker": "林楚汐",
					"npc_id": "chuxi",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "drop",
					"text": "林楚汐撑开碧荷油纸伞挡下弦风：「灯月影乱最易助他换面——盯紧白面、赤面、墨面破绽，伞剑合击便能震碎幻相！」",
				},
				{
					"speaker": "莫笑生",
					"npc_id": "moxiaosheng",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "三塔灯火微微一晃：「西湖十景压轴这一场，且请两位做我的台下唯一看客——开戏！」",
				},
			],
			"choices": [
				{
					"label": "以天心伞剑与林楚汐连携破相，拆穿三面戏法",
					"react_beats": [
						{
							"speaker": "林楚汐",
							"npc_id": "chuxi",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "「清风折扇，碧荷护阵——这出荒唐戏，今日便替湖月收场！」",
						},
					],
				},
				{
					"label": "站稳石灯回气步位，以静破幻等待反打",
					"react_beats": [
						{
							"speaker": "莫笑生",
							"npc_id": "moxiaosheng",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "剑光映水，镜湖三潭之上立刻剑气交错！",
						},
					],
				},
			],
		},
	},
]


static func all_views() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for item: Dictionary in TEN_VIEWS:
		out.append(item.duplicate(true))
	return out


static func view_by_id(view_id: String) -> Dictionary:
	for item: Dictionary in TEN_VIEWS:
		if str(item.get("id", "")) == view_id:
			return item.duplicate(true)
	return {}


static func view_for_story_scene(story_scene_id: String) -> Dictionary:
	for item: Dictionary in TEN_VIEWS:
		if str(item.get("story_scene_id", "")) == story_scene_id:
			return item.duplicate(true)
	return {}


static func view_for_hangzhou_scene(scene_id: String) -> Dictionary:
	if scene_id.is_empty():
		return {}
	for item: Dictionary in TEN_VIEWS:
		if str(item.get("scene_id", "")) == scene_id:
			return item.duplicate(true)
		var aliases: Array = item.get("alias_scenes", []) as Array
		if scene_id in aliases:
			return item.duplicate(true)
	return {}


static func get_story_scene(story_scene_id: String, backdrop_override: String = "", _flags: Dictionary = {}) -> Dictionary:
	var item := view_for_story_scene(story_scene_id)
	if item.is_empty():
		return {}
	var story := (item.get("story", {}) as Dictionary).duplicate(true)
	var bd := backdrop_override.strip_edges()
	if bd.is_empty():
		var sid := str(item.get("stage_id", ""))
		var plate_map := {
			"stage_hangzhou_lotus_yard": "res://assets/art/battle_plates/plate_hangzhou_lotus_yard.webp",
			"stage_hangzhou_autumn_moon": "res://assets/art/battle_plates/plate_hangzhou_autumn_moon.webp",
			"stage_hangzhou_huagang": "res://assets/art/battle_plates/plate_hangzhou_huagang.webp",
			"stage_hangzhou_leifeng": "res://assets/art/battle_plates/plate_hangzhou_leifeng.webp",
			"stage_hangzhou_three_pools": "res://assets/art/battle_plates/plate_hangzhou_three_pools.webp",
		}
		var cand := str(plate_map.get(sid, ""))
		if not cand.is_empty() and ResourceLoader.exists(cand):
			bd = cand
		else:
			bd = FALLBACK_BACKDROP
	story["backdrop"] = bd
	story["finish_label"] = "★ 拔剑入阵 · %s ▶" % str(item.get("battle_title", item.get("name", "西湖试剑")))
	return story


static func terrain_mechanic_for_view(view_id: String) -> Dictionary:
	match view_id:
		"sudi_chunxiao":
			return {
				"id": "wl_sudi_dew",
				"title": "堤碑晨露",
				"short_rule": "碑亭晓风格攻击+20%并回气+10",
				"color": "#7ef2d4",
				"cells": [Vector2i(2, 1), Vector2i(3, 2)],
				"atk_bonus_pct": 0.20,
				"turn_qi": 10,
			}
		"lotus_yard":
			return {
				"id": "wl_lotus_wave",
				"title": "风荷叠浪",
				"short_rule": "荷叶步格移步+1 / 逼水入湖+5伤",
				"color": "#f6a6c4",
				"cells": [Vector2i(1, 2), Vector2i(4, 2)],
				"move_bonus": 1,
				"edge_push_dmg": 5,
			}
		"autumn_moon":
			return {
				"id": "wl_autumn_mirror",
				"title": "平湖明镜",
				"short_rule": "月台镜心格侧背袭+25%并破绽",
				"color": "#ffe28a",
				"cells": [Vector2i(2, 2), Vector2i(3, 1)],
				"flank_bonus_pct": 0.25,
				"inflict_flaw": true,
			}
		"duanqiao":
			return {
				"id": "wl_duanqiao_snow",
				"title": "残雪断桥",
				"short_rule": "桥脊寒石格震退+1格且逼水+6伤",
				"color": "#9ee2ff",
				"cells": [Vector2i(2, 0), Vector2i(2, 4), Vector2i(3, 2)],
				"wet_push_extra": 1,
				"edge_push_dmg": 6,
			}
		"willow_orioles":
			return {
				"id": "wl_willow_stride",
				"title": "柳影穿步",
				"short_rule": "翠柳阵格移步+1且首击+2伤",
				"color": "#86eba4",
				"cells": [Vector2i(1, 1), Vector2i(4, 3)],
				"move_bonus": 1,
				"flat_atk_bonus": 2,
			}
		"huagang":
			return {
				"id": "wl_huagang_spring",
				"title": "花港灵泉",
				"short_rule": "灵池格回血+4、清异常并回气+8",
				"color": "#6ff2c4",
				"cells": [Vector2i(1, 3), Vector2i(3, 1)],
				"turn_heal": 4,
				"cleanse": true,
				"turn_qi": 8,
			}
		"leifeng":
			return {
				"id": "wl_leifeng_sunset",
				"title": "雷峰夕照",
				"short_rule": "古塔赤霞格全队攻击+25%并护体",
				"color": "#ff9b6e",
				"cells": [Vector2i(2, 1), Vector2i(3, 3)],
				"team_drum_atk_pct": 0.25,
				"turn_ward": true,
			}
		"twin_peaks":
			return {
				"id": "wl_twin_peaks",
				"title": "双峰云势",
				"short_rule": "峰脊云眼格攻击+25%且破绽",
				"color": "#9ed0ff",
				"cells": [Vector2i(1, 0), Vector2i(4, 4)],
				"atk_bonus_pct": 0.25,
				"inflict_flaw": true,
			}
		"nanping_bell":
			return {
				"id": "wl_nanping_bell",
				"title": "晚钟震鼓",
				"short_rule": "古钟铜台格护体、全队+20%攻、回气+12",
				"color": "#ffd25a",
				"cells": [Vector2i(2, 2), Vector2i(3, 2)],
				"turn_ward": true,
				"team_drum_atk_pct": 0.20,
				"turn_qi": 12,
			}
		"three_pools":
			return {
				"id": "wl_three_pools",
				"title": "三潭镜阵",
				"short_rule": "三塔阵眼格攻击+25%·回气+15·护体",
				"color": "#ffd66b",
				"cells": [Vector2i(1, 1), Vector2i(2, 3), Vector2i(4, 1)],
				"atk_bonus_pct": 0.25,
				"turn_qi": 15,
				"turn_ward": true,
			}
		_:
			return {
				"id": "wl_default_lake",
				"title": "西湖烟水",
				"short_rule": "湖心荷风回气+12 / 逼水+4伤",
				"color": "#7ef2d4",
				"cells": [Vector2i(2, 2), Vector2i(3, 2)],
				"turn_qi": 12,
				"edge_push_dmg": 4,
			}


static func obstacles_for_view(view_id: String) -> Array:
	match view_id:
		"sudi_chunxiao", "willow_orioles":
			return [[2, 0], [3, 4]]
		"lotus_yard", "huagang":
			return [[1, 0], [4, 4]]
		"autumn_moon", "three_pools":
			return [[2, 1], [3, 3]]
		"duanqiao", "twin_peaks":
			return [[1, 4], [4, 0]]
		"leifeng", "nanping_bell":
			return [[2, 4], [3, 0]]
		_:
			return [[2, 0], [3, 4]]


static func make_battle_board(chapter: Dictionary, view_id: String, state: Dictionary = {}, free_practice := true) -> CourtyardHumanRules:
	var item := view_by_id(view_id)
	if item.is_empty():
		return null
	var spec := {
		"board_id": "westlake_" + view_id,
		"stage_id": str(item.get("stage_id", "stage_hangzhou_westlake")),
		"stage_name": str(item.get("name", "西湖十景")),
		"hour": str(item.get("hour", "辰时")),
		"companion_id": str(item.get("companion_id", "chuxi")),
		"companion_name": str(item.get("companion_name", "林楚汐")),
		"squad_id": "westlake_" + view_id,
		"title": str(item.get("battle_title", str(item.get("name", "")) + " · 西湖试剑")),
		"round_limit": 6 if str(item.get("tier", "")) == "boss_duel" else 5,
		"start_qi": 85,
		"hero_pos": [1, 2],
		"hero_hp": 40,
		"hero_max_hp": 40,
		"ally_pos": [1, 1],
		"ally_hp": 28,
		"ally_max_hp": 28,
		"obstacles": obstacles_for_view(view_id),
		"enemies": (item.get("enemies", []) as Array).duplicate(true),
		"open_log": str(item.get("open_log", "")),
	}
	var board := ShushanSandboxArenaDirector._build_configured_board(chapter, spec, state, free_practice)
	if board != null:
		board.set_meta("westlake_view_id", view_id)
		board.set_meta("scenic_stage_id", str(item.get("stage_id", "stage_hangzhou_westlake")))
		board.set_meta("scenic_terrain_override", terrain_mechanic_for_view(view_id))
	return board


static func _web_kv_get(key: String) -> String:
	if not OS.has_feature("web"):
		return ""
	return str(JavaScriptBridge.eval("try{window.localStorage.getItem(%s)||'';}catch(e){'';}" % JSON.stringify(key), true))


static func _web_kv_set(key: String, raw: String) -> void:
	if not OS.has_feature("web"):
		return
	JavaScriptBridge.eval("try{window.localStorage.setItem(%s,%s);}catch(e){}" % [JSON.stringify(key), JSON.stringify(raw)], true)


static func load_progress(path: String = PROGRESS_PATH) -> Dictionary:
	var data := {"stories": {}, "battles": {}, "grand_reward_claimed": false}
	var raw_txt := ""
	if FileAccess.file_exists(path):
		raw_txt = FileAccess.get_file_as_string(path)
	elif path == PROGRESS_PATH:
		raw_txt = _web_kv_get("shu_wl_views_v1")
	if not raw_txt.is_empty():
		var parsed: Variant = JSON.parse_string(raw_txt)
		if parsed is Dictionary:
			var p := parsed as Dictionary
			if p.get("stories") is Dictionary:
				data["stories"] = (p.get("stories") as Dictionary).duplicate(true)
			if p.get("battles") is Dictionary:
				data["battles"] = (p.get("battles") as Dictionary).duplicate(true)
			data["grand_reward_claimed"] = bool(p.get("grand_reward_claimed", false))
	return data


static func save_progress(data: Dictionary, path: String = PROGRESS_PATH) -> void:
	var raw_txt := JSON.stringify(data)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(raw_txt)
		f.close()
	if path == PROGRESS_PATH:
		_web_kv_set("shu_wl_views_v1", raw_txt)


static func record_story_done(view_id: String, path: String = PROGRESS_PATH) -> Dictionary:
	var item := view_by_id(view_id)
	if item.is_empty():
		return {"ok": false}
	var data := load_progress(path)
	var stories: Dictionary = data.get("stories", {}) as Dictionary
	var first_time := not bool(stories.get(view_id, false))
	stories[view_id] = true
	data["stories"] = stories
	var summary := _summarize(data)
	var grand_unlocked := false
	if bool(summary.get("all_cleared", false)) and not bool(data.get("grand_reward_claimed", false)):
		data["grand_reward_claimed"] = true
		grand_unlocked = true
	save_progress(data, path)
	return {
		"ok": true,
		"first_time": first_time,
		"grand_unlocked": grand_unlocked,
		"summary": summary,
	}


static func record_battle_win(view_id: String, path: String = PROGRESS_PATH) -> Dictionary:
	var item := view_by_id(view_id)
	if item.is_empty():
		return {"ok": false}
	var data := load_progress(path)
	var battles: Dictionary = data.get("battles", {}) as Dictionary
	var first_time := not bool(battles.get(view_id, false))
	battles[view_id] = true
	data["battles"] = battles
	var summary := _summarize(data)
	var grand_unlocked := false
	if bool(summary.get("all_cleared", false)) and not bool(data.get("grand_reward_claimed", false)):
		data["grand_reward_claimed"] = true
		grand_unlocked = true
	save_progress(data, path)
	return {
		"ok": true,
		"first_time": first_time,
		"grand_unlocked": grand_unlocked,
		"summary": summary,
	}


static func _summarize(data: Dictionary) -> Dictionary:
	var stories: Dictionary = data.get("stories", {}) as Dictionary
	var battles: Dictionary = data.get("battles", {}) as Dictionary
	var s_cnt := 0
	var b_cnt := 0
	var both_cnt := 0
	for item: Dictionary in TEN_VIEWS:
		var vid := str(item.get("id", ""))
		var sd := bool(stories.get(vid, false))
		var bd := bool(battles.get(vid, false))
		if sd:
			s_cnt += 1
		if bd:
			b_cnt += 1
		if sd and bd:
			both_cnt += 1
	return {
		"stories_done": s_cnt,
		"battles_done": b_cnt,
		"both_done": both_cnt,
		"total": TEN_VIEWS.size(),
		"all_cleared": s_cnt == TEN_VIEWS.size() and b_cnt == TEN_VIEWS.size(),
		"title": ALL_CLEARED_TITLE,
		"stories": stories,
		"battles": battles,
	}


static func completion_summary(path: String = PROGRESS_PATH) -> Dictionary:
	return _summarize(load_progress(path))


const HANGZHOU_QUEST_PATH := "user://shu_hangzhou_quests.json"

const HANGZHOU_MAIN_ACTS: Array[Dictionary] = [
	{
		"id": "hz_main_1",
		"order": 1,
		"title": "第一幕 · 初抵临安烟雨楼",
		"subtitle": "烟雨入杭 · 断桥试剑护书行",
		"place": "杭州 · 城门长街与古书肆",
		"story_scene_id": "story_arrive_hangzhou",
		"flag": "ch1_hangzhou_arrived",
		"battle_kind": "city_hangzhou",
		"battle_label": "临安长街护阵战",
		"summary": "初踏临安青石板，于烟雨楼与旧书肆暗探交锋，立稳江南脚跟。",
		"reward": "解锁临安城内全坊自由行旅 · 声望 +25",
	},
	{
		"id": "hz_main_2",
		"order": 2,
		"title": "第二幕 · 清澜听雨伞剑合鸣",
		"subtitle": "雨夜追兵 · 双璧并肩破暗哨",
		"place": "杭州 · 孤山听雨阁",
		"story_scene_id": "story_ch2_chuxi_duet_pre",
		"post_story_id": "story_ch2_chuxi_duet_post",
		"ch2_stop_id": "ch2_hangzhou_chuxi_duet",
		"battle_kind": "ch2_stop",
		"battle_label": "听雨阁 · 双人合战",
		"summary": "林楚汐首次拔出伞中清澜古剑，与你背靠背击退影阁夜袭。",
		"reward": "解开清澜伞剑之秘 · 楚汐好感 +25",
	},
	{
		"id": "hz_main_3",
		"order": 3,
		"title": "第三幕 · 三潭印月镜阵破眼",
		"subtitle": "水月镜阵 · 破西湖十景阵眼",
		"place": "杭州 · 三潭印月水亭",
		"story_scene_id": "story_westlake_three_pools",
		"view_id": "three_pools",
		"battle_kind": "westlake_view",
		"battle_label": "三潭印月 · 镜月石塔战",
		"summary": "潜入湖心三潭石塔拆解墨香幻阵，取回前朝密匣舆图残页。",
		"reward": "十景印记精进 · 灵机定力长进",
	},
	{
		"id": "hz_main_4",
		"order": 4,
		"title": "第四幕 · 钱塘水阁天心终局战",
		"subtitle": "风云决战 · 血战水阁破总坛",
		"place": "杭州 · 钱塘望海水阁",
		"story_scene_id": "story_ch2_hangzhou_pre",
		"post_story_id": "story_ch2_hangzhou_post",
		"ch2_stop_id": "ch2_hangzhou_pavilion",
		"battle_kind": "ch2_stop",
		"battle_label": "钱塘水阁 · 主线决战",
		"summary": "直捣钱塘水阁总坛，与同门及江南侠友正面击破黑衣总坛首领。",
		"reward": "平定临安风波 · 声望 +60",
	},
	{
		"id": "hz_main_5",
		"order": 5,
		"title": "第五幕 · 西湖晴雨伞剑同归",
		"subtitle": "终章尾声 · 碧水天心共白头",
		"place": "杭州 · 断桥晴岚",
		"story_scene_id": "story_epilogue_chuxi_umbrella",
		"battle_kind": "story_only",
		"battle_label": "",
		"summary": "烟波散尽后与林楚汐同立断桥听雨，定下江南白首与双城守望之约。",
		"reward": "江南主线圆满 · 获得称号「钱塘听雨客」",
	},
]

const HANGZHOU_SIDE_QUESTS: Array[Dictionary] = [
	{
		"id": "side_hz_plum",
		"category": "奇遇",
		"title": "孤山梅亭残谱",
		"place": "孤山梅亭",
		"companion": "顾云舟",
		"companion_id": "yunzhou",
		"kind": "encounter",
		"enc_id": "city_story_hz_plum",
		"scene_id": "city_hangzhou_plum",
		"flag": "city_story_hz_plum_done",
		"summary": "同顾云舟破解二十四折梅影古图，启匣取出名器「孤山梅影剑」。",
	},
	{
		"id": "side_hz_hupao",
		"category": "奇遇",
		"title": "虎跑泉边论剑",
		"place": "虎跑清泉",
		"companion": "唐小棠",
		"companion_id": "xiaotang",
		"kind": "encounter",
		"enc_id": "city_story_hz_hupao",
		"scene_id": "city_hangzhou_hupao",
		"flag": "city_story_hz_hupao_done",
		"summary": "与唐小棠剑指聚水试泉不洒半滴，赢取隐士信物「虎跑灵泉佩」。",
	},
	{
		"id": "side_chuxi_1",
		"category": "红颜",
		"title": "林楚汐 · 初识 · 伞下同舟",
		"place": "断桥烟雨",
		"companion": "林楚汐",
		"companion_id": "chuxi",
		"kind": "encounter",
		"enc_id": "heroine_chuxi_1",
		"scene_id": "city_hangzhou_plum",
		"flag": "heroine_chuxi_1_done",
		"summary": "雨夜共撑沉重旧青伞，初见古篆剑纹并获赠「菖蒲香囊」。",
	},
	{
		"id": "side_chuxi_2",
		"category": "红颜",
		"title": "林楚汐 · 渐知 · 听雨辨心",
		"place": "听雨阁夜雨",
		"companion": "林楚汐",
		"companion_id": "chuxi",
		"kind": "encounter",
		"enc_id": "heroine_chuxi_2",
		"scene_id": "city_hangzhou_hupao",
		"flag": "heroine_chuxi_2_done",
		"summary": "笛音抚平逆行真气，她首次明言自己天生能听见剑心悲欢。",
	},
	{
		"id": "side_chuxi_3",
		"category": "红颜",
		"title": "林楚汐 · 相恋 · 倾盖如故",
		"place": "破晓听雨阁",
		"companion": "林楚汐",
		"companion_id": "chuxi",
		"kind": "encounter",
		"enc_id": "heroine_chuxi_3",
		"scene_id": "city_hangzhou_plum",
		"flag": "heroine_chuxi_3_done",
		"summary": "伞骨清澜出鞘退敌，受赠「碧荷清漪伞剑」，共誓无惧风雨。",
	},
	{
		"id": "side_chuxi_4",
		"category": "红颜",
		"title": "林楚汐 · 终局 · 执手共白头",
		"place": "孤山天心遗卷",
		"companion": "林楚汐",
		"companion_id": "chuxi",
		"kind": "encounter",
		"enc_id": "heroine_chuxi_4",
		"scene_id": "city_hangzhou_hupao",
		"flag": "heroine_chuxi_4_done",
		"summary": "揭晓前朝天心阁身世秘辛，立下白首之约并承下「天心剑意」。",
	},
	{
		"id": "side_hz_tea",
		"category": "风物",
		"title": "风物志 · 龙井新茶点墨",
		"place": "龙井茶馆",
		"companion": "唐小棠",
		"companion_id": "xiaotang",
		"kind": "story",
		"story_id": "story_city_hangzhou_tea",
		"flag": "",
		"summary": "共品头春龙井新茶，从茶气沉浮里参详江南与巴蜀两派剑韵。",
	},
	{
		"id": "side_hz_storyteller",
		"category": "市井",
		"title": "市井奇谈 · 钱塘说书夜",
		"place": "御街说书台",
		"companion": "顾清霜",
		"companion_id": "qingshuang",
		"kind": "story",
		"story_id": "story_city_hangzhou_storyteller",
		"flag": "",
		"summary": "夜听老说书人讲前朝双剑沉江旧事，顺藤查清影阁临安暗桩。",
	},
	{
		"id": "side_ens_tea_scroll",
		"category": "群像",
		"title": "群像剧 · 西湖品茶残卷",
		"place": "湖畔茶阁",
		"companion": "同门群侠",
		"companion_id": "yunzhou",
		"kind": "story",
		"story_id": "story_ensemble_westlake_tea_scroll",
		"flag": "",
		"summary": "众人茶会并勘蜀山剑谱与天心古篆，拼全江南武林秘闻一角。",
	},
	{
		"id": "side_ens_secret",
		"category": "群像",
		"title": "群像剧 · 守秘同心盟",
		"place": "孤山书室",
		"companion": "同门群侠",
		"companion_id": "chuxi",
		"kind": "story",
		"story_id": "story_ensemble_secret_keepers",
		"flag": "",
		"summary": "林楚汐与诸位故友月夜深谈，齐立守密之盟共护江左安宁。",
	},
	{
		"id": "side_ens_umbrella",
		"category": "群像",
		"title": "群像剧 · 青伞映醉月",
		"place": "西湖画舫",
		"companion": "同门群侠",
		"companion_id": "chuxi",
		"kind": "story",
		"story_id": "story_ensemble_umbrella_and_wine",
		"flag": "",
		"summary": "战前乘夜舫饮新酒，青伞映月下倾吐各自少年侠气与归途心愿。",
	},
	{
		"id": "side_sub_liangzhu_dream",
		"category": "市井",
		"title": "支线十二 · 良渚一梦（史前水泽）",
		"place": "钱塘水泽 · 仿琮书案",
		"companion": "林楚汐",
		"companion_id": "chuxi",
		"kind": "story",
		"story_id": "story_sub_hz_liangzhu_dream",
		"flag": "sub_hz_liangzhu_dream_done",
		"roam_flag": "liangzhu_dream_helped",
		"summary": "偕林楚汐访仿琮书案入梦，与泽边稻生同察水口护堤、抢收早稻。",
	},
	{
		"id": "side_sub_hz_east_lantern",
		"category": "市井",
		"title": "支线十三 · 东岸水路（长桥编篮）",
		"place": "长桥水口 · 白堤东岸",
		"companion": "柳千盏",
		"companion_id": "liu_qianshang",
		"kind": "story",
		"story_id": "story_sub_hz_east_lantern",
		"flag": "sub_hz_east_lantern_done",
		"summary": "偕柳千盏过长桥察两道水路，听蒋晓藻与姚荻青说清柳篮旧孔与水草去路。",
	},
	{
		"id": "side_sub_hz_north_umbrella",
		"category": "市井",
		"title": "支线十四 · 北岸渡线（纸背旧埠）",
		"place": "孤山北岸 · 旧纸书棚",
		"companion": "沈秋水",
		"companion_id": "shen_qiushui",
		"kind": "story",
		"story_id": "story_sub_hz_north_umbrella",
		"flag": "sub_hz_north_umbrella_done",
		"summary": "偕沈秋水访宋知书与严背文，辨明薄纸背面那截冲失的旧渡桩水线。",
	},
]


static func all_main_acts() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for act in HANGZHOU_MAIN_ACTS:
		out.append(act.duplicate(true))
	return out


static func main_act_by_id(act_id: String) -> Dictionary:
	for act in HANGZHOU_MAIN_ACTS:
		if str(act.get("id", "")) == act_id:
			return act.duplicate(true)
	return {}


static func all_side_quests() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for sq in HANGZHOU_SIDE_QUESTS:
		out.append(sq.duplicate(true))
	return out


static func side_quest_by_id(sq_id: String) -> Dictionary:
	for sq in HANGZHOU_SIDE_QUESTS:
		if str(sq.get("id", "")) == sq_id:
			return sq.duplicate(true)
	return {}


static func load_hangzhou_quest_data(path: String = HANGZHOU_QUEST_PATH) -> Dictionary:
	var data: Dictionary = {"main_stories": {}, "main_battles": {}, "side_done": {}, "main_reward_claimed": false}
	var raw_txt := ""
	if FileAccess.file_exists(path):
		raw_txt = FileAccess.get_file_as_string(path)
	elif path == HANGZHOU_QUEST_PATH:
		raw_txt = _web_kv_get("shu_wl_quests_v1")
	if raw_txt.is_empty():
		return data
	var parsed: Variant = JSON.parse_string(raw_txt)
	if parsed is Dictionary:
		for k in ["main_stories", "main_battles", "side_done"]:
			if parsed.get(k) is Dictionary:
				data[k] = (parsed.get(k) as Dictionary).duplicate()
		data["main_reward_claimed"] = bool(parsed.get("main_reward_claimed", false))
	return data


static func save_hangzhou_quest_data(data: Dictionary, path: String = HANGZHOU_QUEST_PATH) -> void:
	var raw_txt := JSON.stringify(data, "\t")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(raw_txt)
		f.close()
	if path == HANGZHOU_QUEST_PATH:
		_web_kv_set("shu_wl_quests_v1", raw_txt)


static func export_bundle(views_path: String = PROGRESS_PATH, quests_path: String = HANGZHOU_QUEST_PATH) -> Dictionary:
	return {
		"views": load_progress(views_path),
		"quests": load_hangzhou_quest_data(quests_path),
	}


static func import_bundle(bundle: Dictionary, views_path: String = PROGRESS_PATH, quests_path: String = HANGZHOU_QUEST_PATH) -> void:
	var raw_v: Dictionary = bundle.get("views", {}) as Dictionary if bundle.get("views") is Dictionary else {}
	var v_clean := {
		"stories": (raw_v.get("stories", {}) as Dictionary).duplicate(true) if raw_v.get("stories") is Dictionary else {},
		"battles": (raw_v.get("battles", {}) as Dictionary).duplicate(true) if raw_v.get("battles") is Dictionary else {},
		"grand_reward_claimed": bool(raw_v.get("grand_reward_claimed", false)),
	}
	save_progress(v_clean, views_path)
	var raw_q: Dictionary = bundle.get("quests", {}) as Dictionary if bundle.get("quests") is Dictionary else {}
	var q_clean := {
		"main_stories": (raw_q.get("main_stories", {}) as Dictionary).duplicate(true) if raw_q.get("main_stories") is Dictionary else {},
		"main_battles": (raw_q.get("main_battles", {}) as Dictionary).duplicate(true) if raw_q.get("main_battles") is Dictionary else {},
		"side_done": (raw_q.get("side_done", {}) as Dictionary).duplicate(true) if raw_q.get("side_done") is Dictionary else {},
		"main_reward_claimed": bool(raw_q.get("main_reward_claimed", false)),
	}
	save_hangzhou_quest_data(q_clean, quests_path)


static func reset_progress(views_path: String = PROGRESS_PATH, quests_path: String = HANGZHOU_QUEST_PATH) -> void:
	import_bundle({}, views_path, quests_path)


static func record_main_act_story(act_id: String, path: String = HANGZHOU_QUEST_PATH) -> Dictionary:
	var act := main_act_by_id(act_id)
	if act.is_empty():
		return load_hangzhou_quest_data(path)
	var data := load_hangzhou_quest_data(path)
	var stories: Dictionary = data.get("main_stories", {})
	stories[act_id] = true
	data["main_stories"] = stories
	save_hangzhou_quest_data(data, path)
	return data


static func record_main_act_battle(act_id: String, path: String = HANGZHOU_QUEST_PATH) -> Dictionary:
	var act := main_act_by_id(act_id)
	if act.is_empty():
		return load_hangzhou_quest_data(path)
	var data := load_hangzhou_quest_data(path)
	var battles: Dictionary = data.get("main_battles", {})
	battles[act_id] = true
	data["main_battles"] = battles
	save_hangzhou_quest_data(data, path)
	return data


static func record_side_done(sq_id: String, path: String = HANGZHOU_QUEST_PATH) -> Dictionary:
	var sq := side_quest_by_id(sq_id)
	if sq.is_empty():
		return load_hangzhou_quest_data(path)
	var data := load_hangzhou_quest_data(path)
	var done: Dictionary = data.get("side_done", {})
	done[sq_id] = true
	data["side_done"] = done
	save_hangzhou_quest_data(data, path)
	return data


static func hangzhou_quest_summary(
	state_flags: Dictionary = {},
	ch2_progress: Dictionary = {},
	viewed_theatre: Dictionary = {},
	city_battles_won: Dictionary = {},
	views_path: String = PROGRESS_PATH,
	quests_path: String = HANGZHOU_QUEST_PATH
) -> Dictionary:
	var views_sum := completion_summary(views_path)
	var qdata := load_hangzhou_quest_data(quests_path)
	var m_stories: Dictionary = qdata.get("main_stories", {})
	var m_battles: Dictionary = qdata.get("main_battles", {})
	var s_done: Dictionary = qdata.get("side_done", {})
	var ch2_cleared: Dictionary = ch2_progress.get("cleared_stops", {}) if ch2_progress.get("cleared_stops") is Dictionary else {}
	var wl_stories: Dictionary = views_sum.get("stories", {}) if views_sum.get("stories") is Dictionary else {}
	var wl_battles: Dictionary = views_sum.get("battles", {}) if views_sum.get("battles") is Dictionary else {}

	var main_states := {}
	var main_cleared := 0
	var next_main_act_id := ""
	for act in HANGZHOU_MAIN_ACTS:
		var aid := str(act.get("id", ""))
		var story_id := str(act.get("story_scene_id", ""))
		var post_id := str(act.get("post_story_id", ""))
		var s_ok := bool(m_stories.get(aid, false)) or bool(viewed_theatre.get(story_id, false)) or (post_id != "" and bool(viewed_theatre.get(post_id, false)))
		var b_kind := str(act.get("battle_kind", "story_only"))
		var b_ok := bool(m_battles.get(aid, false))
		if b_kind == "city_hangzhou":
			b_ok = b_ok or bool(state_flags.get("hangzhou_trial_won", false)) or bool(state_flags.get("city_hangzhou_battle_won", false)) or bool(city_battles_won.get("hangzhou", false))
		elif b_kind == "ch2_stop":
			var stop_id := str(act.get("ch2_stop_id", ""))
			b_ok = b_ok or bool(ch2_cleared.get(stop_id, false))
		elif b_kind == "westlake_view":
			var vid := str(act.get("view_id", ""))
			b_ok = b_ok or bool(wl_battles.get(vid, false))
			s_ok = s_ok or bool(wl_stories.get(vid, false))
		elif b_kind == "story_only":
			b_ok = s_ok
		var fkey := str(act.get("flag", ""))
		if fkey != "" and bool(state_flags.get(fkey, false)) and not s_ok:
			s_ok = true
		var done := s_ok and b_ok
		if done:
			main_cleared += 1
		elif next_main_act_id == "":
			next_main_act_id = aid
		main_states[aid] = {
			"story_done": s_ok,
			"battle_done": b_ok,
			"done": done,
		}

	var side_states := {}
	var side_cleared := 0
	for sq in HANGZHOU_SIDE_QUESTS:
		var sid := str(sq.get("id", ""))
		var ok := bool(s_done.get(sid, false))
		var fkey := str(sq.get("flag", ""))
		if fkey != "":
			ok = ok or bool(state_flags.get(fkey, false))
		var rkey := str(sq.get("roam_flag", ""))
		if rkey != "":
			ok = ok or bool(state_flags.get(rkey, false))
		var st_id := str(sq.get("story_id", ""))
		if st_id != "":
			ok = ok or bool(viewed_theatre.get(st_id, false))
		if ok:
			side_cleared += 1
		side_states[sid] = {"done": ok}

	var merged := views_sum.duplicate(true)
	merged["main_acts"] = main_states
	merged["main_cleared"] = main_cleared
	merged["main_total"] = HANGZHOU_MAIN_ACTS.size()
	merged["next_main_act_id"] = next_main_act_id
	merged["side_quests"] = side_states
	merged["side_cleared"] = side_cleared
	merged["side_total"] = HANGZHOU_SIDE_QUESTS.size()
	merged["all_hangzhou_done"] = (main_cleared >= HANGZHOU_MAIN_ACTS.size()) and (side_cleared >= HANGZHOU_SIDE_QUESTS.size()) and bool(views_sum.get("all_cleared", false))
	return merged

