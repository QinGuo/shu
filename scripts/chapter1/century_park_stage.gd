extends Control
class_name CenturyParkStage

## 现代彩蛋与全角色调试广场（上海世纪公园）：
##   - 3000x900 现代山水漫游全景：音乐喷泉草坪 · 镜天湖栈道 · 世纪钟广场 · 银杏决战道
##   - 全 28 位《蜀道侠客行》核心角色同园现身：可自由行走、WASD/点击交互、查看现代彩蛋对白
##   - 支持一键任选「搭档 × 名景战场」，对全 28 位角色及「天衡双煞」随时发起 3D 战棋切磋

signal closed()
signal battle_requested(duel_cfg: Dictionary)
signal open_sandbox_requested()
signal open_dossier_requested()
signal heroine_story_requested(heroine_id: String, scene_id: String, enc_id: String)
signal villain_story_requested(villain_id: String, scene_id: String, enc_id: String)
signal ensemble_story_requested(scene_id: String)

const ScenicStage := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
const SandboxDirector := preload("res://scripts/chapter1/shushan_sandbox_arena_director.gd")
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const CharacterMotion := preload("res://scripts/chapter1/wuxia_character_motion.gd")
const ForegroundOcc := preload("res://scripts/chapter1/wuxia_foreground_occluder.gd")
const NavPoly := preload("res://scripts/chapter1/wuxia_nav_polygon.gd")

const POST_FINALE_NPC_LINES: Dictionary = {
	"moxiaosheng": [
		"青城旧案与雁门雪阵都唱完啦！如今来申城世纪公园逛灯会，戏服下不必再藏面具，连这只白瓷笑面也改作留念之物。",
		"想再拆一遍北关雪地阵法？随时点右边「雁门北关演练」，这回我把傀儡丝借你作同门先手！",
	],
	"xiaozhige": [
		"雁门一战后方知，止戈不在折断天下剑锋，而在守住身后百姓安居的春风草坪。",
		"这柄玄铁无锋重剑在园中权当镇风石。若想重演北关雪阵守城之战，点「雁门北关演练」，萧某随你并肩迎敌。",
	],
}

const TEX_PARK_BG := "res://assets/art/xiake_ui/century_park_bg.webp"
const TEX_JIANG_POSE := "res://assets/art/chapter1_cast/jiang_idle_unified.webp"
const JIANG_POSE_REGION := Rect2()
const TEX_UNIFIED_6 := "res://assets/art/chapter1_cast/park_unified_cast_6.webp"
const TEX_PARK_BEASTS := "res://assets/art/chapter1_cast/hd2d_poses_park_beasts.webp"
const JIANG_NORMAL_MAP_PATHS := {
	"res://assets/art/chapter1_cast/jiang_idle_unified.webp": "res://assets/art/chapter1_cast/jiang_idle_unified_normal.webp",
	"res://assets/art/chapter1_cast/jiang_locomotion.webp": "res://assets/art/chapter1_cast/jiang_locomotion_normal.webp",
	"res://assets/art/chapter1_cast/jiang_dorsal_idle.webp": "res://assets/art/chapter1_cast/jiang_dorsal_idle_normal.webp",
	"res://assets/art/chapter1_cast/jiang_dorsal_locomotion.webp": "res://assets/art/chapter1_cast/jiang_dorsal_locomotion_normal.webp",
	"res://assets/art/chapter1_cast/hd2d_poses_jiang.webp": "res://assets/art/chapter1_cast/hd2d_poses_jiang_normal.webp",
}

const PARK_BEASTS: Array[Dictionary] = [
	{"id": "park_rabbit", "name": "草坪灵兔 · 试武", "pos": Vector2(500.0, 738.0), "row": 0, "visual_h": 84.0, "shadow_w": 52.0},
	{"id": "park_snake", "name": "青竹草蛇 · 试武", "pos": Vector2(655.0, 742.0), "row": 1, "visual_h": 88.0, "shadow_w": 56.0},
]

const WORLD_SIZE := Vector2(3000.0, 900.0)
const WALK_RECT := Rect2(90.0, 675.0, 2820.0, 195.0)
const LAKE_WATER_OBSTACLE := Rect2(880.0, 650.0, 1080.0, 140.0)
const PARK_FOOT_RADIUS := 10.0
const PARK_OUTER_POLY: Array = [
	Vector2(108.0, 678.0),
	Vector2(2892.0, 676.0),
	Vector2(2908.0, 868.0),
	Vector2(92.0, 868.0),
]
# Chamfered obstacle hole polygons: fountain stone coping, lake basin bay, and ginkgo lamp plinth
const PARK_HOLE_POLYS: Array = [
	[
		Vector2(342.0, 655.0),
		Vector2(496.0, 655.0),
		Vector2(484.0, 694.0),
		Vector2(420.0, 706.0),
		Vector2(356.0, 694.0),
	],
	[
		Vector2(878.0, 645.0),
		Vector2(1965.0, 645.0),
		Vector2(1965.0, 770.0),
		Vector2(1916.0, 794.0),
		Vector2(924.0, 794.0),
		Vector2(878.0, 770.0),
	],
	[
		Vector2(2724.0, 660.0),
		Vector2(2756.0, 660.0),
		Vector2(2762.0, 686.0),
		Vector2(2740.0, 700.0),
		Vector2(2718.0, 686.0),
	],
]
const WALK_SPEED := 215.0
const RUN_SPEED := 395.0
const AUTO_RUN_CLICK_DIST := 320.0
const INTERACT_RANGE := 165.0
const ACTOR_HEIGHT_PX := 162.0

const PAPER_CARD := Color(0.965, 0.945, 0.898, 0.96)
const PAPER_PILL := Color(0.976, 0.960, 0.918, 0.94)
const PARK_MINT := Color("#e9f3ee")
const PARK_TEAL := Color("#1f5a47")
const PARK_TEAL_DARK := Color("#164335")
const PARK_GOLD := Color("#c4933a")
const INK_DARK := Color("#1f2421")
const INK_MUTED := Color("#4f5b54")
const CRIMSON := Color("#8a3529")

const ZONES: Array[Dictionary] = [
	{"id": "fountain", "label": "喷泉草坪", "title": "音乐喷泉草坪", "x_min": 0.0, "x_max": 900.0, "jump_x": 430.0, "jump_y": 770.0},
	{"id": "lake", "label": "镜天湖", "title": "镜天湖栈道", "x_min": 900.0, "x_max": 1660.0, "jump_x": 1280.0, "jump_y": 825.0},
	{"id": "clock", "label": "世纪钟", "title": "世纪钟广场", "x_min": 1660.0, "x_max": 2300.0, "jump_x": 1980.0, "jump_y": 820.0},
	{"id": "ginkgo", "label": "银杏道", "title": "银杏决战道", "x_min": 2300.0, "x_max": 3000.0, "jump_x": 2580.0, "jump_y": 765.0},
]

const PARK_WEATHER_ORDER: Array[String] = ["sunny", "sunset", "rain", "night"]
const PARK_WEATHER_LABELS := {
	"sunny": "晴午",
	"sunset": "暮金",
	"rain": "烟雨",
	"night": "夜游",
}
const PARK_WEATHER_TOASTS := {
	"sunny": "晴光喷泉",
	"sunset": "夕照金风",
	"rain": "烟雨江南",
	"night": "华灯夜游",
}
const PARK_LAMP_XS: Array[float] = [160.0, 214.0, 678.0, 714.0, 2740.0]
const PARK_AMBIENT_CHATTER := {
	"ye_zhixian": "此间山水，亦合剑心。",
	"tinglan": "喷泉水雾，正似春雨。",
	"xiaotang": "百草药香，清心凝神。",
	"yunzhou": "园景布局，暗合八卦。",
	"uncle_guantao": "日照松间，甚是舒坦。",
	"chuxi": "湖风带着荷香呢……",
	"xie_qingqiu": "栈道平整，宜试十招。",
	"xihu_musician": "松风拂柳，清音入耳。",
	"tea_doctor": "龙行十八式，好茶来也！",
	"uncle_liu": "旧书漂流，别有雅趣。",
	"hongying": "这跑道真带劲！",
	"lu_chenzhou": "热身已毕，正欲挥刀。",
	"jinjiang_archer": "风速平稳，正宜测距。",
	"su_ahe": "常备药箱，有备无患。",
	"luo_songnian": "银杏飘金，风清气爽。",
	"jiang_mirror": "随时可试全套招式！",
	"moxiaosheng": "白面赤面，且看今朝。",
	"xiaozhige": "重剑无锋，大巧不工。",
	"boss_xuanxiao": "难得下山晒一晒晴光。",
	"boss_cangyuan": "银杏飘金，正宜试剑。",
	"situ_qingmo": "馆里旧书，可读千年。",
	"canglan_ke": "这喷泉水势，像极三峡。",
	"chisong_zi": "好大的铜锅，借来熬丹。",
	"liu_qianshang": "荷塘夜风，正宜小酌。",
	"shen_qiushui": "湖鲤不惊，水韵静好。",
	"hua_qianluo": "这身丝缎，织法绝妙。",
	"pei_qingci": "草坪清风，也入诗行。",
	"li_cangya": "银杏如铁，剑骨长存。",
}

const PARK_CAST: Array[Dictionary] = [
	{
		"id": "ye_zhixian", "name": "叶知闲", "role": "蜀山掌门 · 晨练太极", "seal": "知闲", "zone": "fountain",
		"pos": Vector2(205.0, 765.0), "facing": 1.0, "natural_facing": 1.0, "visual_h": 162.0,
		"tex": "res://assets/art/chapter1_cast/park_unified_cast_6.webp", "region": Rect2(72, 24, 111, 282),
		"portrait": "res://assets/art/chapter1_cast/busts/yezhixian_smile.webp",
		"enemy_id": "mentor_ye", "enemy_name": "叶知闲 · 问天剑师", "short_name": "叶师",
		"weapon": "sword", "hp": 34, "shield": 2,
		"attack": {"label": "听雨定桩剑", "effect": "strike", "range": 1, "damage": 6},
		"arsenal": [
			{"id": "ye_rain_sweep", "label": "问天归真扫", "effect": "push", "range": 1, "damage": 6, "cooldown": 2},
			{"id": "ye_pine_pierce", "label": "青松点穴", "effect": "pierce", "range": 2, "damage": 5, "cooldown": 2},
		],
		"line_moods": ["smile", "smile", "worried", "worried", "fierce"],
		"lines": [
			"「清晨六点半来音乐喷泉打一套太极，比蜀山山门还舒坦。就是广场舞大妈的音响分贝有点高。」",
			"「那咖啡亭的拿铁倒挺香醇——不过真要论提神，还得是咱们听雨廊的手焙茶。」",
			"「难得见萧止戈和莫笑生肯安静踩着银杏落叶散步……若当年西南也这般太平，何至于兵刃相见。」",
			"「方才见祝红缨拉着林楚汐在湖边试跑道，莫笑生又在一旁添火打趣，倒是难得的热闹。」",
			"「既然全员都在园里歇脚，要不要就地摆开六角格，叫老夫考校你三合近况？」",
		],
	},
	{
		"id": "tinglan", "name": "沈听岚", "role": "寒霜师姐 · 长椅读谱", "seal": "听岚", "zone": "fountain", "companion_id": "tinglan",
		"pos": Vector2(360.0, 822.0), "facing": 1.0, "natural_facing": 1.0, "visual_h": 152.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_combat_poses.webp", "region": Rect2(103, 106, 471, 816),
		"portrait": "res://assets/art/chapter1_cast/busts/tinglan_smile.webp",
		"enemy_id": "fellow_tinglan", "enemy_name": "沈听岚（寒霜试锋）", "short_name": "听岚",
		"weapon": "sword", "hp": 28, "shield": 2,
		"attack": {"label": "听雪寒霜刺", "effect": "strike", "range": 1, "damage": 5},
		"line_moods": ["smile", "fierce", "worried", "smile", "fierce"],
		"lines": [
			"「喷泉水雾扑面而来时很像蜀山春雨……就是刚才手机弹出提示，说我步数已经排公园第一。」",
			"「冰美式少冰就好。我手里新记了几页寒霜剑变招，随时可以跟你拆解两招。」",
			"「方才绕过石桥，碰见萧止戈竟也站在树荫下盯我的剑步出神——松崖夜试之仇未算，人倒不像魔头。」",
			"「唐小棠正忙着把顾云舟的点心偷偷分给林楚汐，你待会记得多留几步替我挡风。」",
			"「走吧，若是想选我作同行搭档去银杏道会一会双煞，点下面按钮便成。」",
		],
	},
	{
		"id": "xiaotang", "name": "唐小棠", "role": "百草小药师 · 草坪野餐", "seal": "小棠", "zone": "fountain", "companion_id": "xiaotang",
		"pos": Vector2(575.0, 775.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 148.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_allies.webp", "region": Rect2(102, 88, 307, 425),
		"portrait": "res://assets/art/chapter1_cast/busts/xiaotang_smile.webp",
		"enemy_id": "fellow_xiaotang", "enemy_name": "唐小棠（银针试手）", "short_name": "小棠",
		"weapon": "staff", "hp": 25, "shield": 0,
		"attack": {"label": "百草飞针", "effect": "pierce", "range": 2, "damage": 5},
		"line_moods": ["smile", "smile", "worried", "fierce", "smile"],
		"lines": [
			"「哇！师兄你看草坪旁边的蒲公英和车前草！虽然城里写着请勿采摘，但我用相机全拍进图鉴啦！」",
			"「我在咖啡亭买了抹茶千层和气泡水，放进我的百草药箱里居然一点没压扁！」",
			"「小声说……我刚才发现祝红缨姐姐左袖底下缠着创可贴，跟谢清秋姐姐凑一块递了好几张止血方子呢。」",
			"「顾云舟敢偷算我多吃了两块点心？看我百草飞针点他手腕三寸！」",
			"「师兄要是觉得气血浮躁，要我给你扎两针顺顺气，还是下场切磋试锋呀？」",
		],
	},
	{
		"id": "yunzhou", "name": "顾云舟", "role": "墨扇书生 · 咖啡桌对弈", "seal": "云舟", "zone": "fountain", "companion_id": "yunzhou",
		"pos": Vector2(705.0, 825.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 156.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_allies.webp", "region": Rect2(144, 632, 215, 426),
		"portrait": "res://assets/art/chapter1_cast/busts/yunzhou_smile.webp",
		"enemy_id": "fellow_yunzhou", "enemy_name": "顾云舟（墨阵点星）", "short_name": "云舟",
		"weapon": "sword", "hp": 27, "shield": 1,
		"attack": {"label": "玄机判笔点破", "effect": "pierce", "range": 2, "damage": 5},
		"line_moods": ["smile", "worried", "smile", "fierce", "fierce"],
		"lines": [
			"「我算过公园里游船的航线和红跑道的曲率——这整座园子的布局其实暗合奇门八卦阵。」",
			"「方才在咖啡亭扫码点单差点按成全糖，又撞见莫笑生拿着手机研究扫码点单，总觉得他下一秒又要写剧本了。」",
			"「叶掌门坐在喷泉边看似闭目养神，其实隔着半个湖面都在照看沈师姐与两城姑娘呢。」",
			"「你想验证什么配装或克制倍率？找我过几招，木桩可比不上活人接招。」",
			"「若去银杏道拆双煞连阵，记得先算好我这两格判笔点破的走位余地。」",
		],
	},
	{
		"id": "uncle_guantao", "name": "余观涛", "role": "青松剑叔 · 长凳小憩", "seal": "观涛", "zone": "fountain",
		"pos": Vector2(835.0, 725.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 162.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_allies.webp", "region": Rect2(125, 1177, 241, 424),
		"portrait": "res://assets/art/chapter1_cast/busts/guantao_smile.webp",
		"enemy_id": "ch2_guantao_master", "enemy_name": "余观涛 · 青松剑叔", "short_name": "余师叔",
		"weapon": "sword", "hp": 32, "shield": 2,
		"attack": {"label": "青松沉劲压锋", "effect": "push", "range": 1, "damage": 6},
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「远处的尖塔叫环球金融中心还是上海中心来着？站这么高望出去，心胸倒是比山谷还要开阔几分。」",
			"「夜里老寒腿一痛，就想起当年赤卫军旧友把最后半囊伤药塞给我的模样……幸好现今锦里小辈们都平平安安长大了。」",
			"「来，陪师叔过两手松崖沉劲剑，顺便瞧瞧这副青松剑架子在日光下威风不？」",
			"「现代人讲究松弛有度，练剑亦然——歇够了再拎剑起身，才压得住浮躁气。」",
		],
	},
	{
		"id": "chuxi", "name": "林楚汐", "role": "杭州红颜 · 湖畔撑伞听荷", "seal": "楚汐", "zone": "lake", "companion_id": "chuxi",
		"pos": Vector2(985.0, 825.0), "facing": 1.0, "natural_facing": 1.0, "visual_h": 150.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_heroines.webp", "region": Rect2(89, 96, 206, 292),
		"portrait": "res://assets/art/chapter1_cast/busts/chuxi_smile.webp",
		"enemy_id": "fellow_chuxi", "enemy_name": "林楚汐（清风折扇×油纸伞）", "short_name": "楚汐",
		"weapon": "sword", "hp": 29, "shield": 2,
		"attack": {"label": "听雨擎澜伞", "effect": "push", "range": 1, "damage": 5},
		"line_moods": ["smile", "smile", "worried", "fierce", "smile"],
		"lines": [
			"「原以为只有西湖才有这般满池新荷……原来现代的镜天湖风过柳梢时，也是一样的清雅温柔。」",
			"「方才有小朋友问我这柄油纸伞是不是汉服摄影道具，我害羞得差点把清澜剑鞘露出来呢。」",
			"「祝红缨姐姐一跑起来就不肯顾着左臂伤处，我包里还替她留了半瓶百草药散……待会借茶塞给她。」",
			"「若砚秋兄想试试我的折扇风阵与伞剑护盾怎么配合，咱们就在湖畔轻点一二。」",
			"「无论江南烟雨还是申城晴风，只要你在身侧，我这柄伞就永远多撑向你那一分。」",
		],
	},
	{
		"id": "xie_qingqiu", "name": "谢清秋", "role": "听剑楼主 · 倚栏观水", "seal": "清秋", "zone": "lake",
		"pos": Vector2(1145.0, 836.0), "facing": -1.0, "natural_facing": -1.0, "visual_h": 158.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_rivals.webp", "region": Rect2(75, 687, 309, 382),
		"portrait": "res://assets/art/chapter1_cast/busts/xieqingqiu_smile.webp",
		"enemy_id": "ch2_xie_qingqiu", "enemy_name": "谢清秋 · 听剑楼主", "short_name": "谢清秋",
		"weapon": "sword", "hp": 30, "shield": 1,
		"attack": {"label": "墨竹点穴扇", "effect": "pierce", "range": 1, "damage": 6},
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「听剑楼外的西湖是水墨写意，此处玻璃幕墙映水又是另一番清冷剑光，各有千秋。」",
			"「昨夜重读天心阁旧笺，方知当年我们一味讲清高避世，反倒让孤女林楚汐独扛那么多风雨。」",
			"「十招之内若能破我竹扇虚实，这镜天湖畔的切磋便算你占上风——请接扇风！」",
			"「这木栈道宽阔平整，正好检验我的十招约战还能逼出多少真元变化。」",
		],
	},
	{
		"id": "xihu_musician", "name": "西湖琴剑客", "role": "湖山琴客 · 栈道觅韵", "seal": "琴剑", "zone": "lake",
		"pos": Vector2(1305.0, 820.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 158.0,
		"tex": "res://assets/art/chapter1_cast/park_unified_cast_6.webp", "region": Rect2(318, 26, 131, 280),
		"portrait": "res://assets/art/chapter1_cast/busts/xihu_musician_smile.webp",
		"enemy_id": "xihu_flute_scholar", "enemy_name": "西湖琴剑客", "short_name": "琴剑客",
		"weapon": "sword", "hp": 24, "shield": 1,
		"attack": {"label": "孤山清音破", "effect": "pierce", "range": 2, "damage": 5},
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「刚才左边的音乐喷泉在放《茉莉花》变奏曲，弦律竟还能与我琴中松风相合，颇有意思。」",
			"「听雨阁当年琴剑和鸣的旧事已散入湖烟，有时抚弦想起故友，指尖倒仍会微颤。」",
			"「闲愁暂且搁下——少侠可愿接我一记两格远程清音剑气？」",
			"「湖面上那两只黄鸭脚踏船看着慢悠悠的，实则最考验稳住下盘的功夫，待会切磋完陪我去撑一圈？」",
		],
	},
	{
		"id": "tea_doctor", "name": "清溪茶博士", "role": "茶摊宗师 · 赏景说书", "seal": "清溪", "zone": "lake",
		"pos": Vector2(1465.0, 842.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 154.0,
		"tex": "res://assets/art/chapter1_cast/park_unified_cast_6.webp", "region": Rect2(583, 44, 113, 262),
		"portrait": "res://assets/art/chapter1_cast/busts/tea_doctor_smile.webp",
		"enemy_id": "fellow_bamboo_scholar", "enemy_name": "清溪茶博士（长嘴壶功）", "short_name": "茶博士",
		"weapon": "sword", "hp": 22, "shield": 1,
		"attack": {"label": "百沸滚水点茶", "effect": "strike", "range": 1, "damage": 4},
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「好消息好消息！听说今天全游戏二十号人物全聚在这座现代公园里，连舟期都不用打听了！」",
			"「只是蜀中到临安这一路风波暗起，茶叶和旧友消息都断了不少，老汉倒时常惦记着。」",
			"「不过既进了场就得打起精神——接老夫一记龙行十八式长嘴壶滚水点穴！」",
			"「那边咖啡馆手冲虽然花哨，哪里比得上老汉盏里这一口热茶暖人心？」",
		],
	},
	{
		"id": "uncle_liu", "name": "柳叔", "role": "柳记书摊 · 旧书漂流", "seal": "柳记", "zone": "lake",
		"pos": Vector2(1615.0, 822.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 154.0,
		"tex": "res://assets/art/chapter1_cast/park_unified_cast_6.webp", "region": Rect2(847, 38, 97, 268),
		"portrait": "res://assets/art/chapter1_cast/busts/uncle_liu_smile.webp",
		"enemy_id": "fellow_herb_guard", "enemy_name": "柳记旧书掌柜", "short_name": "柳叔",
		"weapon": "sword", "hp": 22, "shield": 1,
		"attack": {"label": "残卷护书剑", "effect": "strike", "range": 1, "damage": 4},
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「我在树荫下见着几个写着『图书漂流站』的木箱子，这主意比咱们山下旧书摊还雅致。」",
			"「前些天临安旧书肆雨重风急，好几箱残卷差点浸湿，楚汐姑娘一个人在屋檐下护书护到半夜。」",
			"「别小看守书老翁——真有人来抢书，老夫手里这卷旧册也能打出外院木剑的风骨！」",
			"「这本《蜀道侠客行》实录设定集快翻烂了，倒欢迎大伙随时打开《人物志》核对字形。」",
		],
	},
	{
		"id": "hongying", "name": "祝红缨", "role": "成都红颜 · 世纪钟畔飒姿", "seal": "红缨", "zone": "clock", "companion_id": "hongying",
		"pos": Vector2(1760.0, 828.0), "facing": 1.0, "natural_facing": 1.0, "visual_h": 155.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_heroines.webp", "region": Rect2(68, 901, 248, 303),
		"portrait": "res://assets/art/chapter1_cast/busts/hongying_smile.webp",
		"enemy_id": "fellow_hongying", "enemy_name": "祝红缨（双刀×红缨枪）", "short_name": "红缨",
		"weapon": "blade", "hp": 30, "shield": 1,
		"attack": {"label": "红缨·破阵", "effect": "push", "range": 2, "damage": 6},
		"line_moods": ["smile", "smile", "worried", "fierce", "fierce"],
		"lines": [
			"「哈哈！江砚秋，你看前面那条红色橡胶跑道，踩上去弹得要命——正好给姑奶奶我热身冲刺！」",
			"「前头银杏叶子全黄透了，林楚汐这小姑娘表面文静，刚才还偷偷塞给我热姜茶怕我吹风。」",
			"「有时站在这片平安闹市里出神……真想叫蜀南那些故去的赤卫兄弟们也来看看，没有刀兵的秋风是什么滋味。」",
			"「东头莫笑生那混账又在戏台边晃悠，拉上观涛叔一块去把他那张白瓷假笑敲个碎！」",
			"「要切磋双刀红缨枪的手感，还是拉我当搭档去银杏道揍莫笑生？你一声令下！」",
		],
	},
	{
		"id": "lu_chenzhou", "name": "陆沉舟", "role": "西川刀主 · 跑道热身", "seal": "沉舟", "zone": "clock",
		"pos": Vector2(1900.0, 840.0), "facing": -1.0, "natural_facing": -1.0, "visual_h": 162.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_rivals.webp", "region": Rect2(29, 145, 339, 380),
		"portrait": "res://assets/art/chapter1_cast/busts/luchenzhou_fierce.webp",
		"enemy_id": "ch2_lu_chenzhou", "enemy_name": "陆沉舟 · 断水刀主", "short_name": "陆沉舟",
		"weapon": "blade", "hp": 31, "shield": 1,
		"attack": {"label": "断水斩浪刀", "effect": "push", "range": 1, "damage": 6},
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「我刚顺着红色跑道慢跑五公里回来，这缓冲塑胶可比山道青石板护膝盖多了！」",
			"「蜀中各派以前总爱关起门算清账，真该学学万里桥典鞘换酒的痛快——提起来倒教人心烦。」",
			"「别光站着聊天，来吃我一记热完身的断水重刀——出招吧！」",
			"「莫笑生那家伙就在东头银杏林子里阴阳怪气，待会儿一起看我厚背刀劈不劈得动他！」",
		],
	},
	{
		"id": "jinjiang_archer", "name": "锦江神射手", "role": "蜀川弓客 · 测距标靶", "seal": "连珠", "zone": "clock",
		"pos": Vector2(2040.0, 816.0), "facing": -1.0, "natural_facing": -1.0, "visual_h": 156.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_bosses.webp", "region": Rect2(96, 1226, 291, 386),
		"portrait": "res://assets/art/chapter1_cast/busts/jinjiang_archer_fierce.webp",
		"enemy_id": "jinjiang_archer", "enemy_name": "锦江神射手", "short_name": "神射手",
		"weapon": "sword", "hp": 21, "shield": 0,
		"attack": {"label": "穿云连珠箭", "effect": "pierce", "range": 2, "damage": 5},
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「前面那个绿色公园指示牌我早就拿心眼量过距离了，恰好两格步距，今天不放冷箭只测手感！」",
			"「只是想到蜀南边陲还有赤卫孤儿吃不饱穿不暖，手里的弓弦每回拉满总觉得沉了几分。」",
			"「少废话——敢不敢顶着我两格穿云连珠箭的风压贴身切入？」",
			"「园里鸟语花香，专陪大伙测试远程穿透与走位遮挡，随时开弓！」",
		],
	},
	{
		"id": "su_ahe", "name": "苏阿禾", "role": "安和掌柜 · 便民药箱", "seal": "安和", "zone": "clock",
		"pos": Vector2(2180.0, 835.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 150.0,
		"tex": "res://assets/art/chapter1_cast/park_unified_cast_6.webp", "region": Rect2(1098, 46, 107, 260),
		"portrait": "res://assets/art/chapter1_cast/busts/su_ahe_smile.webp",
		"enemy_id": "staff_disciple", "enemy_name": "安和掌柜 · 苏阿禾", "short_name": "苏阿禾",
		"weapon": "staff", "hp": 22, "shield": 1,
		"attack": {"label": "药秤定衡击", "effect": "strike", "range": 1, "damage": 4},
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「听说园子里夜跑的人多，我在路边支了个便携急救箱，贴创可贴和外伤药包一律半价！」",
			"「不过最近蜀中几味救命的药材老被人暗中截货，半夜盘点药柜时总心里打鼓。」",
			"「真要碰上趁火打劫的混账，别看我平常温顺，药秤和算盘照样能当场敲歪他脑门！」",
			"「行囊里的服药快捷键 [7/8/9] 都测顺手了吗？来比划两下活动筋骨吧。」",
		],
	},
	{
		"id": "luo_songnian", "name": "罗松年", "role": "百草老手 · 识草闻香", "seal": "松年", "zone": "clock",
		"pos": Vector2(2305.0, 745.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 154.0,
		"tex": "res://assets/art/chapter1_cast/park_unified_cast_6.webp", "region": Rect2(1353, 38, 110, 268),
		"portrait": "res://assets/art/chapter1_cast/busts/luo_songnian_smile.webp",
		"enemy_id": "blade_disciple", "enemy_name": "百草老手 · 罗松年", "short_name": "罗松年",
		"weapon": "blade", "hp": 22, "shield": 1,
		"attack": {"label": "银杏焙药斩", "effect": "strike", "range": 1, "damage": 4},
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「秋风吹过白果林，这满地银杏叶可都是正经清肺好药材，风一吹老夫就能闻出干湿几成。」",
			"「只是药篓里偏有受潮夹私的坏药材，追查到最后往往牵出几个令人寒心的旧面孔。」",
			"「少侠若是想拿老朽当沙包试刀法，只管来——老骨头这杆铜烟杆照样稳如松柏！」",
			"「昔年在成都锦江防潮抓内鬼，如今在这里晒着太阳晒银杏，这日子才叫安逸。」",
		],
	},
	{
		"id": "jiang_mirror", "name": "江砚秋·镜影", "role": "测试分身 · 镜像试招", "seal": "镜影", "zone": "clock",
		"pos": Vector2(2435.0, 825.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 156.0,
		"tex": "res://assets/art/chapter1_cast/jiang_idle_unified.webp",
		"portrait": "res://assets/art/chapter1_cast/busts/jiang_fierce.webp",
		"enemy_id": "mirror_jiang", "enemy_name": "江砚秋 · 心魔镜影", "short_name": "镜影",
		"weapon": "sword", "hp": 30, "shield": 1,
		"attack": {"label": "松风正剑·镜像", "effect": "strike", "range": 1, "damage": 6},
		"line_moods": ["smile", "worried", "fierce"],
		"lines": [
			"「嘿！我是特意留在这个彩蛋公园里的『二号调试镜像体』——毕竟总得有人让你测试『自己打自己』。」",
			"「遇到顿帧或半身立绘表情切换哪里不合心意，记得多试几遍『微笑 / 正色 / 微惊』校验一下。」",
			"「拔剑吧，江砚秋，看看今日是你真身剑意更稳，还是镜中幻影更利落！」",
		],
	},
	{
		"id": "moxiaosheng", "name": "莫笑生", "role": "残戏客 · 银杏戏台彩蛋", "seal": "莫笑", "zone": "ginkgo", "duo_boss": true,
		"pos": Vector2(2565.0, 725.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 158.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_villains.webp", "region": Rect2(79, 26, 225, 362),
		"portrait": "res://assets/art/chapter1_cast/busts/moxiaosheng_smile.webp",
		"enemy_id": "boss_moxiaosheng", "enemy_name": "残戏客·莫笑生", "short_name": "莫笑生",
		"weapon": "blade", "hp": 30, "shield": 1,
		"attack": {"label": "白面·笑里藏锋", "effect": "strike", "range": 1, "damage": 5},
		"arsenal": [
			{"id": "mo_red_cleave", "label": "赤面·怒目快刃", "effect": "push", "range": 1, "damage": 6, "cooldown": 2},
			{"id": "mo_ink_puppet", "label": "墨面·悬丝反绞", "effect": "flurry", "range": 1, "damage": 5, "followup_damage": 2, "cooldown": 2},
		],
		"line_moods": ["smile", "smile", "worried", "fierce", "fierce"],
		"lines": [
			"「嘻嘻……路过凉亭的老阿姨问我是不是京剧变脸街头艺人，差点塞我一张扫码打赏牌。」",
			"「前面那个跑得飞快的红衣老板娘，还是跟锦里一样爱管闲事；倒让观涛叔那张黑脸好看了不少。」",
			"「银杏味混着热栗香……难得有不用趁火夜走的秋光，叶知闲当年借给我的半口真气，总算不欠了。」",
			"「在世纪公园的银杏道里休战也不错——不过我的白面、赤面、墨面与裂面，你测试全了么？」",
			"「点开下头直接开战，看你破不破得了我头顶与行动条上的『一袖换面』！」",
		],
	},
	{
		"id": "xiaozhige", "name": "萧止戈", "role": "天衡尊者 · 重剑倚亭", "seal": "止戈", "zone": "ginkgo", "duo_boss": true,
		"pos": Vector2(2695.0, 825.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 164.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_villains.webp", "region": Rect2(73, 454, 237, 342),
		"portrait": "res://assets/art/chapter1_cast/busts/xiaozhige_fierce.webp",
		"enemy_id": "boss_xiaozhige", "enemy_name": "天衡尊者·萧止戈", "short_name": "萧止戈",
		"weapon": "sword", "hp": 36, "shield": 2,
		"attack": {"label": "玄铁横扫", "effect": "push", "range": 1, "damage": 6},
		"arsenal": [
			{"id": "xiao_iron_sweep", "label": "玄铁横扫", "effect": "push", "range": 1, "damage": 6, "cooldown": 2},
			{"id": "xiao_rock_uppercut", "label": "重剑断岳", "effect": "uppercut", "range": 2, "damage": 7, "cooldown": 2},
		],
		"line_moods": ["smile", "smile", "worried", "fierce", "fierce"],
		"lines": [
			"「这亭子柱子倒挺结实，玄铁重剑倚在上面半天竟未裂出一丝缝隙。现代木料有些门道。」",
			"「听闻叶知闲清早在喷泉畔打太极……若把山川风波全化作几步拳架，倒胜过天下所有禁武令。」",
			"「看着草坪上放风筝的孩童才真正明白——能守住这一方人间热闹的，从来不是封死江湖，而是有脊梁之人。」",
			"「正面强攻我两层剑罡只会吃『玄铁反震』。若想联手把莫笑生也拉下场，点『天衡双煞』便成。」",
			"「话少说，出剑吧。接得住半血《归寂封剑》方算合格。」",
		],
	},
	{
		"id": "boss_xuanxiao", "name": "玄霄", "role": "守坛剑灵 · 沐日散步", "seal": "玄霄", "zone": "ginkgo",
		"pos": Vector2(2805.0, 725.0), "facing": -1.0, "natural_facing": -1.0, "visual_h": 164.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_bosses.webp", "region": Rect2(74, 139, 315, 385),
		"portrait": "res://assets/art/chapter1_cast/busts/xuanxiao_fierce.webp",
		"enemy_id": "boss_xuanxiao", "enemy_name": "玄霄 · 守坛剑灵", "short_name": "玄霄",
		"weapon": "sword", "hp": 36, "shield": 2,
		"attack": {"label": "问天裂石重斩", "effect": "push", "range": 1, "damage": 6},
		"arsenal": [
			{"id": "xx_split", "label": "万剑罡斩", "effect": "uppercut", "range": 1, "damage": 7, "cooldown": 2},
			{"id": "xx_quake", "label": "古坛震岳", "effect": "push", "range": 2, "damage": 5, "cooldown": 2},
		],
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「在问天剑坛冷云孤峰间守了三百年……难得下界来这阳光通透的公园晒一日晴光。」",
			"「千年剑意渐散，有时看着跑道上意气风发的后辈们，倒也怕自己一剑挥断了这份难得晴光。」",
			"「若怀念问天剑坛二阶段万剑罡斩的压迫感——且凝神，接本座问天裂石一剑！」",
			"「方才在跑道边还见人放风筝，倒让本座想起当年蜀山剑虹贯日的光景。」",
		],
	},
	{
		"id": "boss_cangyuan", "name": "苍玄剑主", "role": "古坛宗师 · 东门收官", "seal": "苍玄", "zone": "ginkgo",
		"pos": Vector2(2890.0, 818.0), "facing": -1.0, "natural_facing": -1.0, "visual_h": 166.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_bosses.webp", "region": Rect2(137, 689, 308, 380),
		"portrait": "res://assets/art/chapter1_cast/busts/cangyuan_fierce.webp",
		"enemy_id": "ch2_cangyuan_boss", "enemy_name": "苍玄剑主", "short_name": "苍玄剑主",
		"weapon": "sword", "hp": 38, "shield": 2,
		"attack": {"label": "苍玄双罡压阵", "effect": "push", "range": 1, "damage": 7},
		"arsenal": [
			{"id": "cy_domain", "label": "苍玄剑界斩", "effect": "uppercut", "range": 2, "damage": 7, "cooldown": 2},
		],
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「江砚秋，连你出蜀之后见过的最高摩天楼都能同框入画，这方天地倒真奇妙。」",
			"「只是细看古今棋局，守剑人最怕的从不是外敌锋芒，而是后来者迷失了自己的本心。」",
			"「少废话——准备好接住苍玄百年双罡剑界了么？亮剑吧！」",
			"「园里二十八人皆可一战，我也在此替你压阵看门。调试新招、检验数值，尽管挑我出手。」",
		],
	},
	{
		"id": "situ_qingmo", "name": "司徒清墨", "role": "藏经宿老 · 湖畔校书", "seal": "清墨", "zone": "fountain",
		"pos": Vector2(138.0, 828.0), "facing": 1.0, "natural_facing": 1.0, "visual_h": 158.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_allies.webp", "region": Rect2(125, 1177, 241, 424),
		"portrait": "res://assets/art/chapter1_cast/busts/situ_qingmo_smile.webp",
		"enemy_id": "situ_qingmo", "enemy_name": "司徒清墨 · 藏经宿老", "short_name": "司徒清墨",
		"weapon": "sword", "hp": 32, "shield": 2,
		"attack": {"label": "墨简穿云刺", "effect": "pierce", "range": 2, "damage": 5},
		"arsenal": [
			{"id": "sq_seal", "label": "古谱封穴", "effect": "strike", "range": 2, "damage": 5, "cooldown": 2},
		],
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「听闻现代人把整座藏经阁都装进了一块掌中玻璃里，老夫倒真想翻翻那页『电子剑谱』。」",
			"「不过纸墨书香与青石坪定桩，还是得亲手练在筋骨上才踏实。」",
			"「既来公园闲逛，不妨先接老夫三行墨简穿云，看看手腕有没有松开？」",
			"「有空回蜀山银杏坪坐坐，叶师兄新焙的茶还温着呢。」",
		],
	},
	{
		"id": "canglan_ke", "name": "苍澜客", "role": "三峡水剑 · 喷泉观浪", "seal": "苍澜", "zone": "fountain",
		"pos": Vector2(465.0, 842.0), "facing": 1.0, "natural_facing": 1.0, "visual_h": 156.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_allies.webp", "region": Rect2(144, 632, 215, 426),
		"portrait": "res://assets/art/chapter1_cast/busts/canglan_ke_smile.webp",
		"enemy_id": "canglan_ke", "enemy_name": "苍澜客 · 三峡水剑", "short_name": "苍澜客",
		"weapon": "sword", "hp": 30, "shield": 1,
		"attack": {"label": "三峡推浪", "effect": "push", "range": 1, "damage": 6},
		"arsenal": [
			{"id": "cl_wave", "label": "逆水截锋", "effect": "push", "range": 2, "damage": 5, "cooldown": 2},
		],
		"line_moods": ["smile", "smile", "fierce", "worried"],
		"lines": [
			"「哈哈，这音乐喷泉一窜高起来，水花扑面还真有点三峡滩头那股劲！」",
			"「要是在洗剑潭也装一套会响的泉眼，我能练到天黑不歇气。」",
			"「来来来，站稳脚跟，尝尝我刚借喷泉节奏悟出的推浪快剑！」",
			"「顺便一提，刚才草坪边打太极的老前辈底盘太稳了，我都不敢轻易推他。」",
		],
	},
	{
		"id": "chisong_zi", "name": "赤松子", "role": "丹霞炼师 · 草坪晒药", "seal": "赤松", "zone": "fountain",
		"pos": Vector2(780.0, 845.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 160.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_bosses.webp", "region": Rect2(96, 1226, 291, 386),
		"portrait": "res://assets/art/chapter1_cast/busts/chisong_zi_fierce.webp",
		"enemy_id": "chisong_zi", "enemy_name": "赤松子 · 丹霞炼师", "short_name": "赤松子",
		"weapon": "staff", "hp": 34, "shield": 2,
		"attack": {"label": "九转丹火劈", "effect": "push", "range": 1, "damage": 6},
		"arsenal": [
			{"id": "cs_flame", "label": "药气归元", "effect": "strike", "range": 1, "damage": 5, "cooldown": 2},
		],
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「好太阳！正好摊开几味干草晒一晒——就是护卫大哥说草坪上不许生铜炉！」",
			"「小棠这孩子又躲在咖啡亭偷喝冰饮，待会儿准得喝老夫两碗姜汤才行。」",
			"「想活动筋骨？接得住老道这根火纹重药杖，算你气血过关！」",
			"「练武先养气，记住了，别总空着肚子啃冷饭。」",
		],
	},
	{
		"id": "liu_qianshang", "name": "柳千盏", "role": "醉荷狂客 · 湖畔独酌", "seal": "千盏", "zone": "lake",
		"pos": Vector2(1065.0, 848.0), "facing": 1.0, "natural_facing": 1.0, "visual_h": 160.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_rivals.webp", "region": Rect2(29, 145, 339, 380),
		"portrait": "res://assets/art/chapter1_cast/busts/liu_qianshang_smile.webp",
		"enemy_id": "liu_qianshang", "enemy_name": "柳千盏 · 醉荷狂客", "short_name": "柳千盏",
		"weapon": "sword", "hp": 31, "shield": 1,
		"attack": {"label": "醉踏风荷", "effect": "push", "range": 1, "damage": 6},
		"arsenal": [
			{"id": "lq_spin", "label": "荷香剑旋", "effect": "uppercut", "range": 1, "damage": 6, "cooldown": 2},
		],
		"line_moods": ["smile", "smile", "fierce", "worried"],
		"lines": [
			"「这镜天湖风一吹，倒是与西湖曲院风荷有八分神似——独缺一坛十年荷花酒！」",
			"「咖啡亭里倒是有气泡饮，冰冰凉凉凑合过过酒兴，哈哈。」",
			"「谁敢来接老夫三招醉步？洒了我青瓷碗里半滴水，可就得请客！」",
			"「少侠啊，酒醒之后仍能守住本心，才算真痛快。」",
		],
	},
	{
		"id": "shen_qiushui", "name": "沈秋水", "role": "丹枫剑隐 · 栈道观鱼", "seal": "秋水", "zone": "lake",
		"pos": Vector2(1385.0, 848.0), "facing": -1.0, "natural_facing": -1.0, "visual_h": 154.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_rivals.webp", "region": Rect2(75, 687, 309, 382),
		"portrait": "res://assets/art/chapter1_cast/busts/shen_qiushui_smile.webp",
		"enemy_id": "shen_qiushui", "enemy_name": "沈秋水 · 丹枫剑隐", "short_name": "沈秋水",
		"weapon": "sword", "hp": 29, "shield": 1,
		"attack": {"label": "红鲤穿波", "effect": "pierce", "range": 2, "damage": 5},
		"arsenal": [
			{"id": "sq_ripple", "label": "惊澜不染", "effect": "strike", "range": 1, "damage": 6, "cooldown": 2},
		],
		"line_moods": ["smile", "smile", "fierce", "worried"],
		"lines": [
			"「湖畔锦鲤倒自在，见游人投食也不惊慌，正合我那套无声快剑。」",
			"「刚才林楚汐妹妹把油纸伞借我遮阳，倒像又回到花港观鱼的秋午。」",
			"「若想比比谁收招更轻、落点更稳，随时可以起势过招。」",
			"「风急水乱之时，记得留住心底那一寸清静。」",
		],
	},
	{
		"id": "hua_qianluo", "name": "花千络", "role": "锦官绣刃 · 广场采风", "seal": "千络", "zone": "clock",
		"pos": Vector2(1830.0, 848.0), "facing": 1.0, "natural_facing": 1.0, "visual_h": 154.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_heroines.webp", "region": Rect2(68, 901, 248, 303),
		"portrait": "res://assets/art/chapter1_cast/busts/hua_qianluo_fierce.webp",
		"enemy_id": "hua_qianluo", "enemy_name": "花千络 · 锦官绣刃", "short_name": "花千络",
		"weapon": "blade", "hp": 30, "shield": 1,
		"attack": {"label": "飞锦夺丝", "effect": "pierce", "range": 2, "damage": 6},
		"arsenal": [
			{"id": "hq_silk", "label": "朱线锁步", "effect": "strike", "range": 2, "damage": 5, "cooldown": 2},
		],
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「这座大钟广场逛街的姑娘衣裳配色倒是讲究，回头得带回去给锦官绣娘瞧瞧新花样。」",
			"「祝红缨那个急性子跑太快，也不怕把红缨流苏缠在栏杆上。」",
			"「少侠既来切磋，可别被我这根赤红锦线绕住了步子！」",
			"「该算的账一文不让，该护的人一步不退——做生意和练武是一个理儿。」",
		],
	},
	{
		"id": "pei_qingci", "name": "裴清辞", "role": "浣花诗剑 · 广场吟风", "seal": "清辞", "zone": "clock",
		"pos": Vector2(2110.0, 848.0), "facing": -1.0, "natural_facing": 1.0, "visual_h": 156.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_allies.webp", "region": Rect2(144, 632, 215, 426),
		"portrait": "res://assets/art/chapter1_cast/busts/pei_qingci_smile.webp",
		"enemy_id": "pei_qingci", "enemy_name": "裴清辞 · 浣花诗剑", "short_name": "裴清辞",
		"weapon": "sword", "hp": 30, "shield": 2,
		"attack": {"label": "秋风破茅剑", "effect": "strike", "range": 1, "damage": 5},
		"arsenal": [
			{"id": "pq_bamboo", "label": "竹露清心", "effect": "pierce", "range": 2, "damage": 5, "cooldown": 2},
		],
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「广楼千万间，今日在此处得见游人笑语盈盈，工部先贤若见，想来亦会展颜。」",
			"「刚才与顾云舟聊了半盏茶，此间棋局算学与杜诗气象竟颇有相通之处。」",
			"「此处人声虽盛，然不伤草木一叶，不妨以剑代诗与少侠试招三合。」",
			"「愿天下风雪寒士，皆有遮风避雨之地。」",
		],
	},
	{
		"id": "li_cangya", "name": "厉苍崖", "role": "剑陵狂客 · 银杏驻剑", "seal": "苍崖", "zone": "ginkgo",
		"pos": Vector2(2495.0, 845.0), "facing": 1.0, "natural_facing": 1.0, "visual_h": 162.0,
		"tex": "res://assets/art/chapter1_cast/hd2d_poses_rivals.webp", "region": Rect2(29, 145, 339, 380),
		"portrait": "res://assets/art/chapter1_cast/busts/li_cangya_fierce.webp",
		"enemy_id": "li_cangya", "enemy_name": "厉苍崖 · 剑陵狂客", "short_name": "厉苍崖",
		"weapon": "blade", "hp": 34, "shield": 2,
		"attack": {"label": "断崖裂云斩", "effect": "push", "range": 1, "damage": 7},
		"arsenal": [
			{"id": "lc_cleave", "label": "残锋问骨", "effect": "uppercut", "range": 1, "damage": 6, "cooldown": 2},
		],
		"line_moods": ["smile", "worried", "fierce", "smile"],
		"lines": [
			"「这满地银杏金黄，倒叫我想起蜀山后崖落叶盖碑的傍晚。」",
			"「只要还有后来者肯替无辜人挡一刀，那些葬在崖上的旧兵刃就没白旧。」",
			"「来吧！让我看看你如今的剑骨，比在残剑云台那回硬了多少！」",
			"「痛快！能在这等太平草坪上切磋，比守着孤碑强百倍。」",
		],
	},
]

var _actor_pos: Vector2 = Vector2(430.0, 775.0)
var _target_pos: Vector2 = Vector2(430.0, 775.0)
var _facing_x: float = 1.0
var _moving: bool = false
var _walk_phase: float = 0.0
var _cam_x: float = 0.0
var _scale_factor: float = 1.0
var _ambient_time: float = 0.0

var _active_companion_idx: int = 0
var _active_stage_idx: int = 0
var _avatar_npc_id: String = ""
var _selected_npc_id: String = ""
var _dialog_line_idx: int = 0
var _dialog_mood_override: String = ""
var _pending_interact_id: String = ""
var _nearest_npc_id: String = ""
var _roster_open: bool = false
var _status_msg: String = ""

var _viewport_clip: Control
var _world_root: Control
var _bg_rect: TextureRect
var _living_water_root: Control
var _living_water_mat: ShaderMaterial
var _atmo_draw: _CenturyParkAtmosphereDraw
var _fg_parallax_draw: _CenturyParkForegroundDraw
var _actors_layer: Control
var _player_node: Control
var _player_reflection: TextureRect
var _player_refl_mat: ShaderMaterial
var _player_shadow: _ParkEllipseShadow
var _player_sprite: TextureRect
var _player_visual_size: Vector2 = Vector2(108.0, 156.0)
var _player_natural_facing: float = 1.0
var _fg_occluder_bands: Array[TextureRect] = []
var _npc_nodes: Dictionary = {}
var _npc_sprites: Dictionary = {}
var _npc_shadows: Dictionary = {}
var _npc_visual_sizes: Dictionary = {}
var _npc_foot_offsets: Dictionary = {}
var _npc_stroll_state: Dictionary = {}
var _npc_micro_timers: Dictionary = {}
var _npc_flourish_timers: Dictionary = {}
var _npc_turn_timers: Dictionary = {}
var _npc_prev_look_facing: Dictionary = {}
var _npc_ambient_bubble_timer: float = 1.8
var _park_rabbit_hop_x: float = 0.0
var _park_rabbit_timer: float = 2.6
var _beast_sprites: Dictionary = {}
var _beast_shadows: Dictionary = {}
var _beast_visual_sizes: Dictionary = {}
var _beast_pill_btns: Dictionary = {}

var _hud_layer: Control
var _zone_plaque_lbl: Label
var _status_lbl: Label
var _weather_mood: String = "sunny"
var _weather_btn: Button
var _comp_btn: Button
var _stage_btn: Button
var _avatar_reset_btn: Button
var _interact_btn: Button
var _action_bar: PanelContainer
var _top_bar_panel: PanelContainer
var _top_bar_scroll: ScrollContainer
var _foot_bar_panel: PanelContainer
var _top_row: HBoxContainer
var _top_tag: PanelContainer
var _interact_btn_key := ""
var _hud_compact := false
var _last_hud_vp: Vector2 = Vector2.ZERO
var _roster_btn: Button
var _pills_layer: Control
var _ambient_bubbles_layer: _ParkAmbientBubblesDraw
var _npc_pill_btns: Dictionary = {}

var _interact_panel: PanelContainer
var _interact_scroll: ScrollContainer
var _interact_portrait_frame: PanelContainer
var _interact_portrait: TextureRect
var _interact_seal_lbl: Label
var _interact_title_lbl: Label
var _interact_role_lbl: Label
var _interact_line_lbl: Label
var _interact_actions_row: HFlowContainer

var _roster_overlay: PanelContainer
var _roster_grid: GridContainer
var _tex_cache: Dictionary = {}

var _motion: CharacterMotion = CharacterMotion.new()
var _click_wants_run: bool = false
var _last_click_msec: int = 0
var _last_click_pos: Vector2 = Vector2.ZERO
var _vfx_draw: _ParkCombatVfxDraw
var _gait_btn: Button
var _player_foot_offset_y: float = 0.0
var _player_scale_mod: Vector2 = Vector2.ONE
var _player_rot: float = 0.0
var _player_light_state: Dictionary = {}
var _sword_flash_timer: float = 0.0
var _sword_flash_dur: float = 0.36
var _sword_flash_col: Color = Color("#7ce8ff")
var _sword_flash_uv: Vector2 = Vector2(0.84, 0.44)
var _parallax_shift_cur: float = 0.0
var _last_actor_x: float = 430.0
var _shared_vol_shader: Shader = null
var _prev_facing_x: float = 1.0
var _prev_dorsal: bool = false
var _prev_motion_state: String = "idle"
var _turn_pivot_timer: float = 0.0
var _hair_inertia_pos: float = 0.0
var _hair_inertia_vel: float = 0.0
var _park_spotlight_timer: float = 0.0
var _park_spotlight_dur: float = 0.38
var _park_spotlight_col: Color = Color("#ffe082")


func _ready() -> void:
	_motion.set_character("jiang")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	_build_tree()
	_init_companion_patrols()
	resized.connect(_apply_layout.bind(true))
	resized.connect(_layout_responsive_hud)
	call_deferred("_layout_responsive_hud")
	_refresh_hud()
	_apply_layout(true)
	call_deferred("_apply_layout", true)
	grab_focus()


func get_player_motion_state() -> String:
	return _motion.state


func get_player_motion_profile_id() -> String:
	return _motion.char_id


func set_run_mode(enabled: bool) -> void:
	_motion.run_mode = enabled
	if is_instance_valid(_gait_btn):
		_gait_btn.text = "疾跑[R]" if enabled else "步行[R]"
		var bg := PARK_TEAL if enabled else PAPER_PILL
		var bg_h := PARK_TEAL_DARK if enabled else PARK_MINT
		var brd := PARK_GOLD if enabled else Color("#7da08d")
		var fc := Color("#fff8e8") if enabled else INK_DARK
		_gait_btn.add_theme_stylebox_override("normal", _song_style(bg, brd, 6, 1, 10, 4))
		_gait_btn.add_theme_stylebox_override("hover", _song_style(bg_h, PARK_GOLD, 6, 1, 10, 4))
		for cname: String in ["font_color", "font_hover_color", "font_pressed_color"]:
			_gait_btn.add_theme_color_override(cname, fc)
	set_status_toast("已切为「%s」步态。" % ("疾跑" if enabled else "漫步"))


func trigger_park_combat_move(kind: String) -> bool:
	var mv := _motion.trigger_attack(kind)
	if mv.is_empty():
		return false
	_moving = false
	_pending_interact_id = ""
	_sword_flash_dur = 0.48
	_sword_flash_timer = 0.48
	_sword_flash_col = mv.get("color", Color("#7ce8ff")) as Color
	_sword_flash_uv = Vector2(0.84, 0.44)
	_hair_inertia_vel = clampf(_hair_inertia_vel - _facing_x * 6.8, -12.0, 12.0)
	if kind == "finisher" or kind == "heavy":
		_park_spotlight_dur = 0.40 if kind == "finisher" else 0.28
		_park_spotlight_timer = _park_spotlight_dur
		_park_spotlight_col = _sword_flash_col
	if is_instance_valid(_vfx_draw):
		_vfx_draw.disturb_foliage(_actor_pos, Vector2(_facing_x, 0.0), 135.0, 1.65)
	var sfx_id := str(mv.get("sfx", "wood_sword_clack"))
	if not sfx_id.is_empty():
		WuxiaUiSfx.play(self, sfx_id, -7.0)
	_sync_player_visual_from_motion()
	_update_player_volumetric_cd(0.0)
	set_status_toast("试招「%s」！" % str(mv.get("label", "出剑")))
	return true


func get_player_lighting_state() -> Dictionary:
	return _player_light_state.duplicate(true)


func get_airborne_foliage_count() -> int:
	return _vfx_draw.airborne_count() if is_instance_valid(_vfx_draw) else 0


func get_npc_count() -> int:
	return PARK_CAST.size()


func get_npc_ids() -> Array[String]:
	var ids: Array[String] = []
	for spec: Dictionary in PARK_CAST:
		ids.append(str(spec.get("id", "")))
	return ids


func set_active_companion(comp_id: String) -> void:
	var comps: Array = SandboxDirector.available_companions()
	for i in comps.size():
		if str((comps[i] as Dictionary).get("id", "")) == comp_id:
			_active_companion_idx = i
			_refresh_hud()
			return


func set_status_toast(msg: String) -> void:
	_status_msg = msg
	_refresh_hud()


func export_view_state() -> Dictionary:
	return {
		"actor_pos": _actor_pos,
		"facing_x": _facing_x,
		"cam_x": _cam_x,
		"companion_idx": _active_companion_idx,
		"stage_idx": _active_stage_idx,
		"avatar_npc_id": _avatar_npc_id,
		"selected_npc_id": _selected_npc_id,
		"dialog_line_idx": _dialog_line_idx,
		"weather_mood": _weather_mood,
	}


func restore_view_state(st: Dictionary) -> void:
	if st.has("weather_mood"):
		set_park_weather_mood(str(st.get("weather_mood", "sunny")))
	if st.has("actor_pos") and st["actor_pos"] is Vector2:
		_actor_pos = _clamp_walkable(st["actor_pos"] as Vector2)
		_target_pos = _actor_pos
		_moving = false
	if st.has("facing_x"):
		_facing_x = float(st["facing_x"])
	if st.has("companion_idx"):
		_active_companion_idx = clampi(int(st["companion_idx"]), 0, maxi(0, SandboxDirector.available_companions().size() - 1))
	if st.has("stage_idx"):
		_active_stage_idx = clampi(int(st["stage_idx"]), 0, maxi(0, ScenicStage.STAGE_CATALOG.size() - 1))
	if st.has("avatar_npc_id"):
		_avatar_npc_id = str(st["avatar_npc_id"])
		_apply_player_avatar(_avatar_npc_id)
	_selected_npc_id = str(st.get("selected_npc_id", ""))
	_dialog_line_idx = int(st.get("dialog_line_idx", 0))
	_roster_open = false
	if is_instance_valid(_roster_overlay):
		_roster_overlay.visible = false
	if is_inside_tree():
		_refresh_interact_panel()
		_refresh_hud()
		_apply_layout(true)
		grab_focus()


func teleport_to_npc(npc_id: String, open_dialog: bool = true) -> void:
	var spec := _find_npc(npc_id)
	if spec.is_empty():
		return
	var npos: Vector2 = spec.get("pos", Vector2(430.0, 775.0)) as Vector2
	var approach := _clamp_walkable(Vector2(npos.x - 66.0 if npos.x > 260.0 else npos.x + 66.0, clampf(npos.y + 8.0, WALK_RECT.position.y + 12.0, WALK_RECT.end.y - 12.0)))
	_actor_pos = approach
	_target_pos = approach
	_moving = false
	_pending_interact_id = ""
	_facing_x = 1.0 if npos.x >= approach.x else -1.0
	if open_dialog:
		_open_npc_dialog(npc_id, 0)
	else:
		_close_npc_dialog()
	_roster_open = false
	if is_instance_valid(_roster_overlay):
		_roster_overlay.visible = false
	_apply_layout(true)
	_refresh_hud()


func build_duel_config(npc_id: String, duo_boss: bool = false) -> Dictionary:
	var spec := _find_npc(npc_id)
	if spec.is_empty():
		return {}
	var comps: Array = SandboxDirector.available_companions()
	var comp_meta: Dictionary = comps[_active_companion_idx % comps.size()] as Dictionary
	var stages: Array = ScenicStage.STAGE_CATALOG
	var stage_meta: Dictionary = stages[_active_stage_idx % stages.size()] as Dictionary
	var comp_id := str(comp_meta.get("id", "tinglan"))
	var stage_id := str(stage_meta.get("id", "stage_pine_cliff"))

	var enemies: Array = []
	if duo_boss and (npc_id == "moxiaosheng" or npc_id == "xiaozhige"):
		var mo := _find_npc("moxiaosheng")
		var xiao := _find_npc("xiaozhige")
		enemies.append(_enemy_dict_from_spec(xiao, [3, 2]))
		enemies.append(_enemy_dict_from_spec(mo, [4, 2]))
		return {
			"id": "duo_tianheng",
			"title": "世纪公园彩蛋 · 天衡双煞（萧止戈 × 莫笑生）",
			"stage_id": stage_id,
			"stage_name": str(stage_meta.get("name", "蜀山试剑台")),
			"companion_id": comp_id,
			"companion_name": str(comp_meta.get("name", "沈听岚")),
			"target_npc_id": npc_id,
			"target_name": "天衡双煞 · 萧止戈 × 莫笑生",
			"round_limit": 8,
			"start_qi": 100,
			"awaken_combo": true,
			"hero_hp": 44,
			"ally_hp": 32,
			"park_weather_mood": _weather_mood,
			"enemies": enemies,
			"open_log": "【世纪公园彩蛋约战】偕同门「%s」于「%s」双战萧止戈与莫笑生！" % [str(comp_meta.get("name", "")), str(stage_meta.get("name", ""))],
		}

	enemies.append(_enemy_dict_from_spec(spec, [3, 2]))
	var flank := {
		"id": "shushan_rival",
		"name": "园景陪练护卫",
		"short_name": "陪练",
		"team": "enemy",
		"role": "flanker",
		"weapon": "sword",
		"advances": true,
		"pos": [4, 1],
		"hp": 12,
		"max_hp": 12,
		"shield": 0,
		"charging": false,
		"attack": {"label": "试招快刺", "effect": "strike", "range": 1, "damage": 4},
	}
	enemies.append(flank)
	return {
		"id": npc_id,
		"title": "世纪公园切磋 · " + str(spec.get("name", "")),
		"stage_id": stage_id,
		"stage_name": str(stage_meta.get("name", "蜀山试剑台")),
		"companion_id": comp_id,
		"companion_name": str(comp_meta.get("name", "沈听岚")),
		"target_npc_id": npc_id,
		"target_name": str(spec.get("name", "")),
		"round_limit": 6,
		"start_qi": 95,
		"awaken_combo": true,
		"hero_hp": 42,
		"ally_hp": 30,
		"park_weather_mood": _weather_mood,
		"enemies": enemies,
		"open_log": "【世纪公园全员试锋】偕同门「%s」于「%s」对阵「%s」！" % [str(comp_meta.get("name", "")), str(stage_meta.get("name", "")), str(spec.get("name", ""))],
	}


func build_north_pass_drill_config() -> Dictionary:
	var comps: Array = SandboxDirector.all_sandbox_companions()
	var comp_meta: Dictionary = comps[_active_companion_idx % comps.size()] as Dictionary
	var comp_id := str(comp_meta.get("id", "tinglan"))
	var enemies: Array = [
		{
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
			"charging": false,
			"attack": {"label": "塞外裂甲刀", "effect": "strike", "range": 1, "damage": 6},
			"arsenal": [
				{"id": "north_cleave", "label": "铁壁横扫", "effect": "push", "range": 1, "damage": 6, "push_distance": 1, "cooldown": 2},
				{"id": "north_storm", "label": "寒风突阵", "effect": "uppercut", "range": 2, "damage": 7, "break_guard": true, "cooldown": 2},
			],
		},
		{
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
			"charging": false,
			"attack": {"label": "铁盾压击", "effect": "push", "range": 1, "damage": 5},
		},
		{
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
			"charging": false,
			"attack": {"label": "密诏暗箭", "effect": "pierce", "range": 3, "damage": 5},
		},
	]
	return {
		"id": "park_north_pass_drill",
		"title": "世纪公园终章复盘 · 雁门北关演练",
		"stage_id": "stage_north_pass_snow",
		"stage_name": "雁门北关 · 风雪边关",
		"companion_id": comp_id,
		"companion_name": str(comp_meta.get("name", "沈听岚")),
		"target_npc_id": "xiaozhige",
		"target_name": "雁门铁兵 · 边关联合营",
		"round_limit": 10,
		"start_qi": 100,
		"awaken_combo": true,
		"all_arts_practice": true,
		"hero_hp": 46,
		"ally_hp": 34,
		"park_weather_mood": _weather_mood,
		"enemies": enemies,
		"open_log": "【雁门北关风雪演练】偕同门「%s」踏入北关雪阵，共御塞外铁兵与朝堂密使！" % str(comp_meta.get("name", "")),
	}


func _is_post_finale_unlocked() -> bool:
	var ch2_scr: GDScript = load("res://scripts/chapter1/chapter2_director.gd") as GDScript
	if ch2_scr != null:
		var prog2: Dictionary = ch2_scr.call("load_progress") as Dictionary
		if bool(prog2.get("tianheng_summit_won", false)):
			return true
	var ch3_scr: GDScript = load("res://scripts/chapter1/chapter3_assembly_director.gd") as GDScript
	if ch3_scr != null:
		var prog3: Dictionary = ch3_scr.call("load_progress") as Dictionary
		if bool(ch3_scr.call("is_stop_won", "ch3_north_pass_finale", prog3)):
			return true
	return false


func _npc_dialog_lines(nid: String, spec: Dictionary) -> Array:
	var out: Array = (spec.get("lines", []) as Array).duplicate()
	if POST_FINALE_NPC_LINES.has(nid) and _is_post_finale_unlocked():
		for ln: String in (POST_FINALE_NPC_LINES.get(nid, []) as Array):
			out.append(ln)
	return out


func _enemy_dict_from_spec(spec: Dictionary, grid_pos: Array) -> Dictionary:
	var d := {
		"id": str(spec.get("enemy_id", "shushan_rival")),
		"name": str(spec.get("enemy_name", spec.get("name", "武林高手"))),
		"short_name": str(spec.get("short_name", spec.get("name", "高手"))),
		"team": "enemy",
		"role": "commander",
		"weapon": str(spec.get("weapon", "sword")),
		"advances": true,
		"pos": grid_pos.duplicate(),
		"hp": int(spec.get("hp", 26)),
		"max_hp": int(spec.get("hp", 26)),
		"shield": int(spec.get("shield", 1)),
		"charging": false,
		"attack": (spec.get("attack", {"label": "切磋一剑", "effect": "strike", "range": 1, "damage": 5}) as Dictionary).duplicate(true),
	}
	if spec.has("arsenal"):
		d["arsenal"] = (spec.get("arsenal", []) as Array).duplicate(true)
	return d


func _find_npc(npc_id: String) -> Dictionary:
	for spec: Dictionary in PARK_CAST:
		if str(spec.get("id", "")) == npc_id:
			return spec
	return {}


func _load_tex(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path)
	return _tex_cache[path] as Texture2D


func _make_default_player_texture() -> Texture2D:
	return _load_tex(TEX_JIANG_POSE)


func _make_actor_texture(spec: Dictionary) -> Texture2D:
	var base := _load_tex(str(spec.get("tex", TEX_JIANG_POSE)))
	if base == null:
		return null
	if spec.has("region"):
		var s := CharacterMotion.authored_atlas_scale(base)
		var reg: Rect2 = spec.get("region", Rect2()) as Rect2
		var atl := AtlasTexture.new()
		atl.atlas = base
		atl.region = Rect2(reg.position * s, reg.size * s)
		return atl
	return base


func _compute_sprite_size(tex: Texture2D, visual_h: float) -> Vector2:
	if tex == null:
		return Vector2(110.0, visual_h)
	var tsz := tex.get_size()
	var w := visual_h * (tsz.x / maxf(1.0, tsz.y))
	return Vector2(w, visual_h)


func _song_style(bg: Color, border: Color, radius: int = 8, bw: int = 1, pad_h: int = 10, pad_v: int = 6) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(bw)
	st.set_corner_radius_all(radius)
	st.content_margin_left = pad_h
	st.content_margin_right = pad_h
	st.content_margin_top = pad_v
	st.content_margin_bottom = pad_v
	return st


func _lbl(txt: String, sz: int, col: Color, wrap: bool = false) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _btn(txt: String, node_name: String, cb: Callable, accent: bool = false, sz: int = 13, h_px: int = 32) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = txt
	b.custom_minimum_size.y = h_px
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", sz)
	var bg := PARK_TEAL if accent else PAPER_PILL
	var bg_h := PARK_TEAL_DARK if accent else PARK_MINT
	var brd := PARK_GOLD if accent else Color("#7da08d")
	var fc := Color("#fff8e8") if accent else INK_DARK
	b.add_theme_stylebox_override("normal", _song_style(bg, brd, 6, 1, 10, 4))
	b.add_theme_stylebox_override("hover", _song_style(bg_h, PARK_GOLD, 6, 1, 10, 4))
	b.add_theme_stylebox_override("pressed", _song_style(bg_h.darkened(0.1), PARK_GOLD, 6, 1, 10, 4))
	for cname: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(cname, fc)
	if cb.is_valid():
		b.pressed.connect(cb)
	return b


func _build_tree() -> void:
	_viewport_clip = Control.new()
	_viewport_clip.name = "CenturyParkViewportClip"
	_viewport_clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_viewport_clip.clip_contents = true
	_viewport_clip.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_viewport_clip)

	_world_root = Control.new()
	_world_root.name = "CenturyParkWorldRoot"
	_world_root.size = WORLD_SIZE
	_world_root.mouse_filter = Control.MOUSE_FILTER_PASS
	_viewport_clip.add_child(_world_root)

	_bg_rect = TextureRect.new()
	_bg_rect.name = "CenturyParkBackdrop"
	_bg_rect.position = Vector2.ZERO
	_bg_rect.size = WORLD_SIZE
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_bg_rect.texture = _load_tex(TEX_PARK_BG)
	_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_root.add_child(_bg_rect)

	_build_living_water()

	_atmo_draw = _CenturyParkAtmosphereDraw.new()
	_atmo_draw.name = "CenturyParkAtmosphere"
	_atmo_draw.position = Vector2.ZERO
	_atmo_draw.size = WORLD_SIZE
	_atmo_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_root.add_child(_atmo_draw)

	_actors_layer = Control.new()
	_actors_layer.name = "CenturyParkActorsLayer"
	_actors_layer.position = Vector2.ZERO
	_actors_layer.size = WORLD_SIZE
	_actors_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_root.add_child(_actors_layer)

	_vfx_draw = _ParkCombatVfxDraw.new()
	_vfx_draw.name = "CenturyParkCombatVfx"
	_vfx_draw.position = Vector2.ZERO
	_vfx_draw.size = WORLD_SIZE
	_vfx_draw.z_index = 950
	_vfx_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vfx_draw.init_ground_foliage()
	_world_root.add_child(_vfx_draw)

	_shared_vol_shader = load("res://scripts/chapter1/canvas_volumetric_actor.gdshader") as Shader

	for cast_i in PARK_CAST.size():
		var spec: Dictionary = PARK_CAST[cast_i]
		var nid := str(spec.get("id", ""))
		_npc_micro_timers[nid] = 2.6 + fmod(float(cast_i) * 1.43, 5.4)
		var npos: Vector2 = spec.get("pos", Vector2(400.0, 760.0)) as Vector2
		var holder := Control.new()
		holder.name = "ParkActor_" + nid
		holder.position = npos
		holder.z_index = int(npos.y)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_actors_layer.add_child(holder)

		var sh := _ParkEllipseShadow.new()
		sh.size = Vector2(72.0, 20.0)
		sh.position = Vector2(-36.0, -10.0)
		sh.pivot_offset = Vector2(36.0, 10.0)
		holder.add_child(sh)

		var spr := TextureRect.new()
		spr.name = "Sprite"
		spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _shared_vol_shader != null:
			var n_mat := ShaderMaterial.new()
			n_mat.shader = _shared_vol_shader
			n_mat.set_shader_parameter("relief_strength", 0.72)
			spr.material = n_mat
		var tex := _make_actor_texture(spec)
		spr.texture = tex
		var vh := float(spec.get("visual_h", 156.0))
		var s_sz := _compute_sprite_size(tex, vh)
		spr.size = s_sz
		spr.position = Vector2(-s_sz.x * 0.5, -s_sz.y + 4.0)
		spr.pivot_offset = Vector2(s_sz.x * 0.5, s_sz.y * 0.5)
		var nat_f := float(spec.get("natural_facing", 1.0))
		var des_f := float(spec.get("facing", 1.0))
		spr.flip_h = (des_f * nat_f) < 0.0
		_apply_zone_volumetric_to_sprite(spr, sh, npos, false)
		holder.add_child(spr)

		_npc_nodes[nid] = holder
		_npc_sprites[nid] = spr
		_npc_shadows[nid] = sh
		_npc_visual_sizes[nid] = s_sz

	for bspec: Dictionary in PARK_BEASTS:
		var bid := str(bspec.get("id", ""))
		var bpos: Vector2 = bspec.get("pos", Vector2(500.0, 740.0)) as Vector2
		var bholder := Control.new()
		bholder.name = "ParkBeast_" + bid
		bholder.position = bpos
		bholder.z_index = int(bpos.y)
		bholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_actors_layer.add_child(bholder)

		var bsh := _ParkEllipseShadow.new()
		var sw := float(bspec.get("shadow_w", 52.0))
		bsh.size = Vector2(sw, 15.0)
		bsh.position = Vector2(-sw * 0.5, -7.5)
		bsh.pivot_offset = Vector2(sw * 0.5, 7.5)
		bholder.add_child(bsh)
		_beast_shadows[bid] = bsh

		var bspr := TextureRect.new()
		bspr.name = "Sprite"
		bspr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bspr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bspr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var b_base := _load_tex(TEX_PARK_BEASTS)
		if b_base != null:
			var b_s := CharacterMotion.authored_atlas_scale(b_base)
			var batl := AtlasTexture.new()
			batl.atlas = b_base
			batl.region = Rect2(0.0, float(int(bspec.get("row", 0))) * 256.0 * b_s, 256.0 * b_s, 256.0 * b_s)
			bspr.texture = batl
		var bvh := float(bspec.get("visual_h", 84.0))
		var bsz := Vector2(bvh, bvh)
		bspr.size = bsz
		bspr.position = Vector2(-bsz.x * 0.5, -bsz.y + 4.0)
		bspr.pivot_offset = Vector2(bsz.x * 0.5, bsz.y)
		bspr.flip_h = (bid == "park_rabbit")
		bholder.add_child(bspr)
		_beast_sprites[bid] = bspr
		_beast_visual_sizes[bid] = bsz

	_player_node = Control.new()
	_player_node.name = "ParkPlayerActor"
	_player_node.position = _actor_pos
	_player_node.z_index = int(_actor_pos.y)
	_player_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_actors_layer.add_child(_player_node)

	_player_reflection = TextureRect.new()
	_player_reflection.name = "PlayerPlanarReflection"
	_player_reflection.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_player_reflection.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_player_reflection.flip_v = true
	_player_reflection.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var refl_sh := Shader.new()
	refl_sh.code = """
shader_type canvas_item;
uniform vec4 region_uv = vec4(0.0, 0.0, 1.0, 1.0);
uniform float ripple_time = 0.0;
uniform float refl_alpha = 0.16;
void fragment() {
	float lu_y = clamp((UV.y - region_uv.y) / max(0.0001, region_uv.w), 0.0, 1.0);
	float shim = sin(lu_y * 24.0 + ripple_time * 3.4) * 0.0075 * region_uv.z * (1.0 - lu_y * 0.5);
	vec2 mn = region_uv.xy + region_uv.zw * 0.003;
	vec2 mx = region_uv.xy + region_uv.zw * 0.997;
	vec4 c = texture(TEXTURE, clamp(vec2(UV.x + shim, UV.y), mn, mx));
	float fade = pow(clamp((lu_y - 0.36) / 0.64, 0.0, 1.0), 2.1) * refl_alpha;
	COLOR = vec4(mix(c.rgb, vec3(0.72, 0.90, 0.98), 0.30) * 0.85, c.a * fade);
}
"""
	_player_refl_mat = ShaderMaterial.new()
	_player_refl_mat.shader = refl_sh
	_player_reflection.material = _player_refl_mat
	_player_node.add_child(_player_reflection)

	_player_shadow = _ParkEllipseShadow.new()
	_player_shadow.size = Vector2(76.0, 22.0)
	_player_shadow.position = Vector2(-38.0, -11.0)
	_player_shadow.pivot_offset = Vector2(38.0, 11.0)
	_player_node.add_child(_player_shadow)

	_player_sprite = TextureRect.new()
	_player_sprite.name = "PlayerSprite"
	_player_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_player_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_player_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p_vol_shader := _shared_vol_shader if _shared_vol_shader != null else (load("res://scripts/chapter1/canvas_volumetric_actor.gdshader") as Shader)
	if p_vol_shader != null:
		var p_vol_mat := ShaderMaterial.new()
		p_vol_mat.shader = p_vol_shader
		_player_sprite.material = p_vol_mat
	var p_tex := _make_default_player_texture()
	_player_sprite.texture = p_tex
	_player_visual_size = _compute_sprite_size(p_tex, 156.0)
	_player_natural_facing = 1.0
	_player_sprite.size = _player_visual_size
	_player_sprite.position = Vector2(-_player_visual_size.x * 0.5, -_player_visual_size.y + 4.0)
	_player_sprite.pivot_offset = Vector2(_player_visual_size.x * 0.5, _player_visual_size.y)
	_player_node.add_child(_player_sprite)

	_fg_parallax_draw = _CenturyParkForegroundDraw.new()
	_fg_parallax_draw.name = "CenturyParkForegroundParallax"
	_fg_parallax_draw.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fg_parallax_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport_clip.add_child(_fg_parallax_draw)

	_build_hud()
	_rebuild_fg_occluder_bands()
	_sync_player_visual_from_motion()
	_update_player_volumetric_cd(0.0)
	_sync_fg_occluders()


func _rebuild_fg_occluder_bands() -> void:
	for b: TextureRect in _fg_occluder_bands:
		if is_instance_valid(b):
			b.queue_free()
	_fg_occluder_bands.clear()
	if not is_instance_valid(_actors_layer) or not is_instance_valid(_bg_rect) or _bg_rect.texture == null:
		return
	_fg_occluder_bands = ForegroundOcc.build_ysort_occluder_bands(
		_actors_layer,
		"century_park",
		_bg_rect.texture,
		WORLD_SIZE,
		_bg_rect.stretch_mode,
		"ParkFgOccluderBand",
		Callable(self, "_load_tex")
	)


func _sync_fg_occluders() -> void:
	if _fg_occluder_bands.is_empty() or not is_instance_valid(_bg_rect) or _bg_rect.texture == null:
		return
	ForegroundOcc.update_ysort_bands_state(
		_fg_occluder_bands,
		_actor_pos,
		_player_visual_size,
		WORLD_SIZE,
		_bg_rect.texture.get_size(),
		_bg_rect.stretch_mode,
		_bg_rect.self_modulate
	)


func get_foreground_occluder_band_count() -> int:
	var n := 0
	for b: TextureRect in _fg_occluder_bands:
		if is_instance_valid(b) and b.visible:
			n += 1
	return n


func _build_hud() -> void:
	_hud_layer = Control.new()
	_hud_layer.name = "CenturyParkHUD"
	_hud_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud_layer.z_as_relative = false
	_hud_layer.z_index = 1200
	_hud_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_hud_layer)

	_pills_layer = Control.new()
	_pills_layer.name = "ParkNamePills"
	_pills_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pills_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	_hud_layer.add_child(_pills_layer)

	for spec: Dictionary in PARK_CAST:
		var nid := str(spec.get("id", ""))
		var pb := Button.new()
		pb.name = "ParkPill_" + nid
		pb.text = str(spec.get("name", ""))
		pb.focus_mode = Control.FOCUS_NONE
		pb.add_theme_font_size_override("font_size", 13)
		pb.add_theme_stylebox_override("normal", _song_style(PAPER_PILL, Color("#6e9682"), 10, 1, 8, 2))
		pb.add_theme_stylebox_override("hover", _song_style(PARK_MINT, PARK_GOLD, 10, 1, 8, 2))
		for cn: String in ["font_color", "font_hover_color", "font_pressed_color"]:
			pb.add_theme_color_override(cn, INK_DARK)
		pb.pressed.connect(func() -> void:
			WuxiaUiSfx.play(self, "ui_tick", -8.0)
			_walk_or_open_npc(nid)
		)
		_pills_layer.add_child(pb)
		_npc_pill_btns[nid] = pb

	for bspec: Dictionary in PARK_BEASTS:
		var bid := str(bspec.get("id", ""))
		var bpb := Button.new()
		bpb.name = "ParkBeastPill_" + bid
		bpb.text = str(bspec.get("name", ""))
		bpb.focus_mode = Control.FOCUS_NONE
		bpb.add_theme_font_size_override("font_size", 13)
		bpb.add_theme_stylebox_override("normal", _song_style(Color(0.96, 0.98, 0.94, 0.94), PARK_GOLD, 10, 1, 7, 2))
		bpb.add_theme_stylebox_override("hover", _song_style(PARK_TEAL, PARK_GOLD, 10, 1, 7, 2))
		bpb.add_theme_color_override("font_color", PARK_TEAL_DARK)
		bpb.add_theme_color_override("font_hover_color", Color("#fff8e8"))
		bpb.add_theme_color_override("font_pressed_color", Color("#fff8e8"))
		bpb.pressed.connect(launch_music_square_duel)
		_pills_layer.add_child(bpb)
		_beast_pill_btns[bid] = bpb

	_ambient_bubbles_layer = _ParkAmbientBubblesDraw.new()
	_ambient_bubbles_layer.name = "ParkAmbientBubbles"
	_ambient_bubbles_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ambient_bubbles_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(_ambient_bubbles_layer)

	# Top bar
	var top_bar := PanelContainer.new()
	top_bar.name = "CenturyParkTopBar"
	top_bar.anchor_left = 0.0
	top_bar.anchor_right = 1.0
	top_bar.anchor_top = 0.0
	top_bar.anchor_bottom = 0.0
	top_bar.offset_left = 14.0
	top_bar.offset_right = -14.0
	top_bar.offset_top = 12.0
	top_bar.offset_bottom = 64.0
	top_bar.add_theme_stylebox_override("panel", _song_style(PAPER_CARD, PARK_GOLD, 10, 1, 12, 8))
	_hud_layer.add_child(top_bar)
	_top_bar_panel = top_bar

	var outer_tr := HBoxContainer.new()
	outer_tr.add_theme_constant_override("separation", 6)
	outer_tr.alignment = BoxContainer.ALIGNMENT_BEGIN
	top_bar.add_child(outer_tr)

	_top_bar_scroll = ScrollContainer.new()
	_top_bar_scroll.name = "ParkTopBarScroll"
	_top_bar_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_bar_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_top_bar_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_top_bar_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_top_bar_scroll.custom_minimum_size = Vector2(0.0, 32.0)
	_top_bar_scroll.clip_contents = true
	outer_tr.add_child(_top_bar_scroll)

	var tr := HBoxContainer.new()
	tr.add_theme_constant_override("separation", 7)
	tr.alignment = BoxContainer.ALIGNMENT_BEGIN
	tr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_top_bar_scroll.add_child(tr)

	var tag_p := PanelContainer.new()
	tag_p.add_theme_stylebox_override("panel", _song_style(PARK_TEAL, PARK_GOLD, 5, 1, 8, 3))
	tag_p.add_child(_lbl("彩蛋调试广场 · 全员28位", 14, Color("#fff8e8")))
	tr.add_child(tag_p)

	_zone_plaque_lbl = _lbl("世纪公园 · 音乐喷泉草坪", 17, INK_DARK)
	tr.add_child(_zone_plaque_lbl)

	for z: Dictionary in ZONES:
		var zid := str(z.get("id", ""))
		var zbtn := _btn(str(z.get("label", "")), "ParkZoneJump_" + zid, func() -> void:
			_jump_to_zone(zid)
		, false, 12, 30)
		tr.add_child(zbtn)

	_weather_btn = _btn("天象：晴午", "ParkWeatherMoodBtn", func() -> void:
		cycle_park_weather_mood()
	, false, 12, 30)
	_weather_btn.tooltip_text = "切换四时天象 [T]：晴午 · 暮金 · 烟雨 · 夜游（同步带入音乐广场战斗）"
	tr.add_child(_weather_btn)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tr.add_child(sp)

	_roster_btn = _btn("全员名册[M]", "ParkRosterBtn", _toggle_roster, true, 12, 30)
	tr.add_child(_roster_btn)

	tr.add_child(_btn("音乐广场试武", "ParkMusicSquareDuelBtn", launch_music_square_duel, true, 12, 30))

	_comp_btn = _btn("搭档：沈听岚", "ParkCycleCompanionBtn", _cycle_companion, false, 12, 30)
	tr.add_child(_comp_btn)

	_stage_btn = _btn("战场：松崖", "ParkCycleStageBtn", _cycle_stage, false, 12, 30)
	tr.add_child(_stage_btn)

	_avatar_reset_btn = _btn("还原砚秋", "ParkResetAvatarBtn", func() -> void:
		_avatar_npc_id = ""
		_apply_player_avatar("")
		set_status_toast("已还原江砚秋外观漫步。")
	, false, 12, 30)
	_avatar_reset_btn.visible = false
	tr.add_child(_avatar_reset_btn)

	tr.add_child(_btn("演武沙盘", "ParkOpenSandboxBtn", func() -> void: open_sandbox_requested.emit(), false, 12, 30))
	tr.add_child(_btn("人物志", "ParkOpenDossierBtn", func() -> void: open_dossier_requested.emit(), false, 12, 30))
	outer_tr.add_child(_btn("返回[Esc]", "ParkExitBtn", func() -> void: closed.emit(), false, 12, 30))

	# Compact Song-style Walk / Run / Combat test bar above bottom hint bar
	var act_p := PanelContainer.new()
	act_p.name = "ParkActionTestBar"
	act_p.anchor_left = 0.0
	act_p.anchor_right = 0.0
	act_p.anchor_top = 1.0
	act_p.anchor_bottom = 1.0
	act_p.offset_left = 14.0
	act_p.offset_right = 452.0
	act_p.offset_top = -92.0
	act_p.offset_bottom = -52.0
	act_p.add_theme_stylebox_override("panel", _song_style(PAPER_CARD, PARK_GOLD, 8, 1, 8, 4))
	_hud_layer.add_child(act_p)

	var act_r := HBoxContainer.new()
	act_r.add_theme_constant_override("separation", 6)
	act_p.add_child(act_r)
	_gait_btn = _btn("步行[R]", "ParkGaitToggleBtn", func() -> void:
		WuxiaUiSfx.play(self, "ui_tick", -8.0)
		set_run_mode(not _motion.run_mode)
	, false, 12, 28)
	act_r.add_child(_gait_btn)
	act_r.add_child(_btn("轻击[J]", "ParkActLightBtn", func() -> void:
		trigger_park_combat_move("light")
	, false, 12, 28))
	act_r.add_child(_btn("重斩[K]", "ParkActHeavyBtn", func() -> void:
		trigger_park_combat_move("heavy")
	, false, 12, 28))
	act_r.add_child(_btn("绝招[L]", "ParkActFinisherBtn", func() -> void:
		trigger_park_combat_move("finisher")
	, true, 12, 28))
	act_r.add_child(_btn("格挡[U]", "ParkActGuardBtn", func() -> void:
		trigger_park_combat_move("guard")
	, false, 12, 28))
	_interact_btn = _btn("交谈[E]", "ParkActInteractBtn", interact_nearest, true, 12, 28)
	_interact_btn.tooltip_text = "与附近角色交谈；靠近音乐广场灵兔/草蛇时直接开启试武"
	act_r.add_child(_interact_btn)
	_action_bar = act_p
	_top_row = tr
	_top_tag = tag_p

	# Bottom left hint + status toast
	var foot_p := PanelContainer.new()
	foot_p.name = "ParkBottomHintBar"
	foot_p.anchor_left = 0.0
	foot_p.anchor_right = 0.0
	foot_p.anchor_top = 1.0
	foot_p.anchor_bottom = 1.0
	foot_p.offset_left = 14.0
	foot_p.offset_right = 640.0
	foot_p.offset_top = -46.0
	foot_p.offset_bottom = -12.0
	foot_p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot_p.add_theme_stylebox_override("panel", _song_style(Color(0.96, 0.95, 0.90, 0.88), Color("#7ea08d"), 8, 1, 10, 4))
	_hud_layer.add_child(foot_p)
	_foot_bar_panel = foot_p
	_status_lbl = _lbl("WASD / 点击漫步 · Shift 疾跑 · [J/K/L/U] 试招格挡 · [E] 交谈开战 · [M] 名册", 14, INK_DARK)
	foot_p.add_child(_status_lbl)

	# Bottom-right NPC interaction card
	_interact_panel = PanelContainer.new()
	_interact_panel.name = "ParkInteractCard"
	_interact_panel.anchor_left = 1.0
	_interact_panel.anchor_right = 1.0
	_interact_panel.anchor_top = 1.0
	_interact_panel.anchor_bottom = 1.0
	_interact_panel.offset_left = -640.0
	_interact_panel.offset_right = -16.0
	_interact_panel.offset_top = -258.0
	_interact_panel.offset_bottom = -14.0
	_interact_panel.visible = false
	_interact_panel.add_theme_stylebox_override("panel", _song_style(PAPER_CARD, PARK_GOLD, 12, 2, 14, 12))
	_hud_layer.add_child(_interact_panel)

	var ih := HBoxContainer.new()
	ih.add_theme_constant_override("separation", 12)
	_interact_panel.add_child(ih)

	var p_frame := PanelContainer.new()
	p_frame.custom_minimum_size = Vector2(124.0, 148.0)
	p_frame.add_theme_stylebox_override("panel", _song_style(PARK_MINT, Color("#739784"), 8, 1, 4, 4))
	ih.add_child(p_frame)
	_interact_portrait_frame = p_frame
	_interact_portrait = TextureRect.new()
	_interact_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_interact_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p_frame.add_child(_interact_portrait)

	_interact_scroll = ScrollContainer.new()
	_interact_scroll.name = "ParkInteractScroll"
	_interact_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_interact_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_interact_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ih.add_child(_interact_scroll)

	var iv := VBoxContainer.new()
	iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	iv.add_theme_constant_override("separation", 6)
	_interact_scroll.add_child(iv)

	var title_r := HBoxContainer.new()
	title_r.add_theme_constant_override("separation", 8)
	iv.add_child(title_r)

	var seal_p := PanelContainer.new()
	seal_p.add_theme_stylebox_override("panel", _song_style(CRIMSON, PARK_GOLD, 4, 1, 6, 2))
	_interact_seal_lbl = _lbl("知闲", 13, Color("#fff8e8"))
	seal_p.add_child(_interact_seal_lbl)
	title_r.add_child(seal_p)

	_interact_title_lbl = _lbl("叶知闲", 20, INK_DARK)
	title_r.add_child(_interact_title_lbl)

	_interact_role_lbl = _lbl("", 15, PARK_TEAL)
	title_r.add_child(_interact_role_lbl)

	_interact_line_lbl = _lbl("", 15, INK_DARK, true)
	_interact_line_lbl.custom_minimum_size = Vector2(430.0, 58.0)
	iv.add_child(_interact_line_lbl)

	_interact_actions_row = HFlowContainer.new()
	_interact_actions_row.add_theme_constant_override("h_separation", 8)
	_interact_actions_row.add_theme_constant_override("v_separation", 6)
	iv.add_child(_interact_actions_row)

	# Roster modal overlay (all 20 characters quick-jump + instant duel)
	_build_roster_overlay()


func _build_roster_overlay() -> void:
	_roster_overlay = PanelContainer.new()
	_roster_overlay.name = "CenturyParkRosterOverlay"
	_roster_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_roster_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_roster_overlay.visible = false
	_roster_overlay.add_theme_stylebox_override("panel", _song_style(Color(0.06, 0.09, 0.08, 0.62), Color.TRANSPARENT, 0, 0, 0, 0))
	_hud_layer.add_child(_roster_overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_roster_overlay.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(1180.0, 680.0)
	card.add_theme_stylebox_override("panel", _song_style(PAPER_CARD, PARK_GOLD, 12, 2, 16, 14))
	cc.add_child(card)

	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 10)
	card.add_child(mv)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	mv.add_child(hdr)
	hdr.add_child(_lbl("世纪公园 · 全角色 20 人彩蛋名册（点击瞬移交谈或直接切磋）", 20, INK_DARK))
	var hsp := Control.new()
	hsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hsp)
	hdr.add_child(_btn("合上 [M/Esc]", "CloseRosterBtn", _toggle_roster, false, 13, 32))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	mv.add_child(scroll)

	_roster_grid = GridContainer.new()
	_roster_grid.columns = 4
	_roster_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_roster_grid.add_theme_constant_override("h_separation", 8)
	_roster_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_roster_grid)

	for spec: Dictionary in PARK_CAST:
		var nid := str(spec.get("id", ""))
		var item := PanelContainer.new()
		item.custom_minimum_size = Vector2(272.0, 96.0)
		item.add_theme_stylebox_override("panel", _song_style(PAPER_PILL, Color("#8aa897"), 8, 1, 10, 8))
		_roster_grid.add_child(item)

		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		item.add_child(row)

		var top_line := HBoxContainer.new()
		top_line.add_theme_constant_override("separation", 6)
		row.add_child(top_line)
		var seal_box := PanelContainer.new()
		seal_box.add_theme_stylebox_override("panel", _song_style(CRIMSON if bool(spec.get("duo_boss", false)) else PARK_TEAL, PARK_GOLD, 4, 1, 5, 1))
		seal_box.add_child(_lbl(str(spec.get("seal", "")), 12, Color("#fff8e8")))
		top_line.add_child(seal_box)
		top_line.add_child(_lbl(str(spec.get("name", "")), 16, INK_DARK))

		row.add_child(_lbl(str(spec.get("role", "")), 13, INK_MUTED))

		var act_r := HBoxContainer.new()
		act_r.add_theme_constant_override("separation", 6)
		row.add_child(act_r)
		act_r.add_child(_btn("瞬移交谈", "RosterTeleport_" + nid, func() -> void:
			WuxiaUiSfx.play(self, "ui_tick", -7.0)
			teleport_to_npc(nid, true)
		, false, 11, 26))
		act_r.add_child(_btn("★ 开战", "RosterDuel_" + nid, func() -> void:
			_emit_duel(nid, false)
		, true, 11, 26))


func _process(delta: float) -> void:
	_ambient_time += delta
	if is_instance_valid(_atmo_draw):
		_atmo_draw.ambient_time = _ambient_time
		_atmo_draw.weather_mood = _weather_mood
		_atmo_draw.queue_redraw()
	if _living_water_mat != null:
		_living_water_mat.set_shader_parameter("wave_time", _ambient_time)
		_living_water_mat.set_shader_parameter("mood_mode", _weather_mood_idx())
	if is_instance_valid(_vfx_draw):
		_vfx_draw.step_vfx(delta)

	var currently_moving := false
	var want_run := false
	# Keyboard WASD / Arrow roaming & Shift sprint
	if visible and not _roster_open and not _motion.is_action_locked():
		var shift_held := Input.is_key_pressed(KEY_SHIFT)
		var kdir := Vector2.ZERO
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			kdir.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			kdir.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			kdir.y -= 0.72
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			kdir.y += 0.72
		if kdir.length_squared() > 0.01:
			_pending_interact_id = ""
			_click_wants_run = false
			kdir = kdir.normalized()
			want_run = _motion.run_mode or shift_held
			var spd := RUN_SPEED if want_run else WALK_SPEED
			var nxt := _move_with_collision(_actor_pos, _actor_pos + kdir * spd * delta)
			if absf(kdir.x) > 0.05:
				_facing_x = 1.0 if kdir.x > 0.0 else -1.0
			_motion.update_dorsal_from_dir(kdir)
			_actor_pos = nxt
			_target_pos = nxt
			_moving = true
			currently_moving = true
			_walk_phase += delta * (14.5 if want_run else 10.5)
		elif _moving:
			var diff := _target_pos - _actor_pos
			var dist := diff.length()
			if dist <= 6.0:
				_actor_pos = _target_pos
				_moving = false
				_click_wants_run = false
				_walk_phase = 0.0
				if not _pending_interact_id.is_empty():
					var pid := _pending_interact_id
					_pending_interact_id = ""
					_open_npc_dialog(pid, 0)
			else:
				want_run = _motion.run_mode or shift_held or _click_wants_run
				var spd := RUN_SPEED if want_run else WALK_SPEED
				var dir := diff / dist
				if absf(dir.x) > 0.05:
					_facing_x = 1.0 if dir.x > 0.0 else -1.0
				_motion.update_dorsal_from_dir(dir)
				var step_v := minf(dist, spd * delta)
				_actor_pos = _move_with_collision(_actor_pos, _actor_pos + dir * step_v)
				currently_moving = true
				_walk_phase += delta * (14.5 if want_run else 10.5)

	var m_ev := _motion.step(delta, currently_moving, want_run)
	if bool(m_ev.get("footstep", false)):
		var is_run_step := bool(m_ev.get("step_running", false))
		WuxiaUiSfx.play(self, "stone_step", -11.5 if is_run_step else -15.5, 0.12)
		if is_instance_valid(_vfx_draw):
			_vfx_draw.spawn_dust(_actor_pos, _facing_x, 1.0 if is_run_step else 0.55)
	var lunge_px := float(m_ev.get("lunge_px", 0.0))
	if absf(lunge_px) > 0.1:
		_actor_pos = _move_with_collision(_actor_pos, _actor_pos + Vector2(_facing_x * lunge_px, 0.0))
		_target_pos = _actor_pos
		if is_instance_valid(_vfx_draw):
			_vfx_draw.spawn_dust(_actor_pos, _facing_x, 0.95)
	var vfx_mv: Dictionary = m_ev.get("vfx_move", {}) as Dictionary
	if not vfx_mv.is_empty():
		var mv_col := vfx_mv.get("color", Color("#7ce8ff")) as Color
		_sword_flash_dur = 0.48
		_sword_flash_timer = 0.48
		_sword_flash_col = mv_col
		_sword_flash_uv = Vector2(0.84, 0.44)
		_hair_inertia_vel = clampf(_hair_inertia_vel - _facing_x * 6.5, -12.0, 12.0)
		if is_instance_valid(_vfx_draw):
			_vfx_draw.disturb_foliage(_actor_pos, Vector2(_facing_x, 0.0), 135.0, 1.65)
			_vfx_draw.spawn_move_vfx(
				_actor_pos + Vector2(0.0, -76.0),
				_facing_x,
				str(vfx_mv.get("arc_kind", "slash_h")),
				mv_col
			)
		_trigger_nearby_spar_spark(vfx_mv)

	if is_instance_valid(_vfx_draw) and currently_moving:
		_vfx_draw.disturb_foliage(_actor_pos, Vector2(_facing_x, 0.0), 68.0 if want_run else 48.0, 1.35 if want_run else 0.78)

	_sync_player_visual_from_motion()
	_step_companion_patrols(delta)
	_step_npc_micro_ecology(delta)
	_update_nearest_npc()
	_sync_interact_btn()
	_apply_layout(false)
	_update_player_volumetric_cd(delta)
	_sync_fg_occluders()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ek := event as InputEventKey
		if ek.pressed and not ek.echo:
			if ek.keycode == KEY_ESCAPE:
				if _roster_open:
					_toggle_roster()
				elif is_instance_valid(_interact_panel) and _interact_panel.visible:
					_close_npc_dialog()
				else:
					closed.emit()
				get_viewport().set_input_as_handled()
			elif ek.keycode == KEY_M:
				_toggle_roster()
				get_viewport().set_input_as_handled()
			elif not _roster_open and ek.keycode == KEY_T:
				cycle_park_weather_mood()
				get_viewport().set_input_as_handled()
			elif not _roster_open and ek.keycode == KEY_R:
				set_run_mode(not _motion.run_mode)
				get_viewport().set_input_as_handled()
			elif not _roster_open and ek.keycode == KEY_J:
				trigger_park_combat_move("light")
				get_viewport().set_input_as_handled()
			elif not _roster_open and ek.keycode == KEY_K:
				trigger_park_combat_move("heavy")
				get_viewport().set_input_as_handled()
			elif not _roster_open and ek.keycode == KEY_L:
				trigger_park_combat_move("finisher")
				get_viewport().set_input_as_handled()
			elif not _roster_open and ek.keycode == KEY_U:
				trigger_park_combat_move("guard")
				get_viewport().set_input_as_handled()
			elif ek.keycode == KEY_E or ek.keycode == KEY_SPACE:
				if not _roster_open and (not _nearest_npc_id.is_empty() or not _nearest_beast_id().is_empty()):
					interact_nearest()
					get_viewport().set_input_as_handled()


## Shared by [E]/Space and the touch-friendly 交谈[E] pill.
func interact_nearest() -> void:
	if _roster_open:
		return
	if not _nearest_npc_id.is_empty():
		if _selected_npc_id == _nearest_npc_id and is_instance_valid(_interact_panel) and _interact_panel.visible:
			_cycle_dialog_line()
		else:
			_open_npc_dialog(_nearest_npc_id, 0)
		return
	if not _nearest_beast_id().is_empty():
		launch_music_square_duel()
		return
	set_status_toast("附近没有可交谈的角色——点名牌或在名册[M]中选择即可走过去。")


func _nearest_beast_id() -> String:
	for bspec: Dictionary in PARK_BEASTS:
		if _actor_pos.distance_to(bspec.get("pos", Vector2.ZERO) as Vector2) <= INTERACT_RANGE * 1.15:
			return str(bspec.get("id", ""))
	return ""


func _sync_interact_btn() -> void:
	if not is_instance_valid(_interact_btn):
		return
	var key := _nearest_npc_id if not _nearest_npc_id.is_empty() else ("beast:" + _nearest_beast_id() if not _nearest_beast_id().is_empty() else "")
	if key == _interact_btn_key:
		return
	_interact_btn_key = key
	if key.is_empty():
		_interact_btn.text = "交谈[E]"
		_interact_btn.modulate = Color(1, 1, 1, 0.72)
	elif key.begins_with("beast:"):
		_interact_btn.text = "试武[E]"
		_interact_btn.modulate = Color.WHITE
	else:
		var spec := _find_npc(key)
		var nm := str(spec.get("short_name", spec.get("name", "")))
		if nm.length() > 4:
			nm = nm.substr(0, 4)
		_interact_btn.text = "交谈·%s[E]" % nm
		_interact_btn.modulate = Color.WHITE


## Tablet / phone viewport: keep top bar scrollable with pinned exit, and scale HUD/interaction cards cleanly.
func _layout_responsive_hud() -> void:
	if not is_instance_valid(_top_row):
		return
	var vp := size
	if vp.x <= 10.0 or vp.y <= 10.0:
		vp = get_viewport_rect().size if is_inside_tree() else Vector2(1440.0, 900.0)
	if vp.x <= 10.0 or vp.y <= 10.0:
		vp = Vector2(1440.0, 900.0)
	var compact := vp.x < 1180.0
	var is_compact_h := vp.y > 0.0 and vp.y <= 460.0
	var is_narrow := vp.x > 0.0 and vp.x <= 920.0
	var is_port := vp.x > 0.0 and vp.x <= 560.0
	if compact == _hud_compact and _last_hud_vp == vp and _top_row.has_meta("responsive_done"):
		return
	_hud_compact = compact
	_last_hud_vp = vp
	_top_row.set_meta("responsive_done", true)
	_top_row.add_theme_constant_override("separation", 4 if compact else 7)
	if is_instance_valid(_top_tag):
		_top_tag.visible = not compact
	if is_instance_valid(_zone_plaque_lbl):
		_zone_plaque_lbl.add_theme_font_size_override("font_size", 14 if compact else 17)
	for ch: Node in _top_row.get_children():
		if ch is Button:
			var b := ch as Button
			if str(b.name).begins_with("ParkZoneJump_"):
				b.visible = not compact
			b.add_theme_font_size_override("font_size", 13 if compact else 14)
	if is_instance_valid(_top_bar_panel):
		_top_bar_panel.offset_left = 10.0 if (is_compact_h or is_narrow) else 14.0
		_top_bar_panel.offset_right = -10.0 if (is_compact_h or is_narrow) else -14.0
		_top_bar_panel.offset_top = 8.0 if is_compact_h else 12.0
		_top_bar_panel.offset_bottom = 54.0 if is_compact_h else 64.0
	if is_instance_valid(_action_bar):
		if is_port:
			_action_bar.offset_left = 10.0
			_action_bar.offset_right = minf(380.0, vp.x - 10.0)
			_action_bar.offset_top = -114.0
			_action_bar.offset_bottom = -42.0
		elif is_compact_h:
			_action_bar.offset_left = 10.0
			_action_bar.offset_right = minf(405.0, vp.x * 0.47)
			_action_bar.offset_top = -78.0
			_action_bar.offset_bottom = -42.0
		else:
			_action_bar.offset_left = 14.0
			_action_bar.offset_right = 452.0
			_action_bar.offset_top = -92.0
			_action_bar.offset_bottom = -52.0
	if is_instance_valid(_foot_bar_panel):
		_foot_bar_panel.offset_left = 10.0 if (is_compact_h or is_port) else 14.0
		_foot_bar_panel.offset_right = minf(640.0, vp.x - 10.0)
		_foot_bar_panel.offset_top = -38.0 if (is_compact_h or is_port) else -46.0
		_foot_bar_panel.offset_bottom = -6.0 if (is_compact_h or is_port) else -12.0
	if is_instance_valid(_interact_panel):
		if is_port:
			var panel_w := minf(520.0, maxf(300.0, vp.x - 20.0))
			var panel_h := minf(290.0, maxf(180.0, vp.y - 196.0))
			_interact_panel.offset_left = -panel_w - 10.0
			_interact_panel.offset_right = -10.0
			_interact_panel.offset_bottom = -120.0
			_interact_panel.offset_top = _interact_panel.offset_bottom - panel_h
		elif is_compact_h:
			var panel_w := minf(420.0, maxf(320.0, vp.x - 424.0))
			var panel_h := minf(276.0, maxf(176.0, vp.y - 104.0))
			_interact_panel.offset_left = -panel_w - 10.0
			_interact_panel.offset_right = -10.0
			_interact_panel.offset_bottom = -42.0
			_interact_panel.offset_top = _interact_panel.offset_bottom - panel_h
		else:
			var panel_w := minf(624.0, maxf(340.0, vp.x - 24.0))
			_interact_panel.offset_left = -panel_w - 12.0
			_interact_panel.offset_right = -12.0
			_interact_panel.offset_bottom = -14.0
			_interact_panel.offset_top = _interact_panel.offset_bottom - 244.0
	if is_instance_valid(_interact_portrait_frame):
		_interact_portrait_frame.custom_minimum_size = Vector2(74.0, 90.0) if (is_compact_h or is_narrow) else Vector2(124.0, 148.0)
	if is_instance_valid(_interact_line_lbl):
		_interact_line_lbl.custom_minimum_size = Vector2(160.0, 36.0) if (is_compact_h or is_narrow) else Vector2(430.0, 58.0)


func _gui_input(event: InputEvent) -> void:
	if not visible or _roster_open:
		return
	# Direct touch taps when the platform does not emulate mouse from touch.
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed and not bool(ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch", true)):
		var te := event as InputEventScreenTouch
		var fake := InputEventMouseButton.new()
		fake.button_index = MOUSE_BUTTON_LEFT
		fake.pressed = true
		fake.position = te.position
		event = fake
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.position.y < 70.0:
				return
			var world_pt := Vector2(_cam_x + mb.position.x / maxf(0.1, _scale_factor), mb.position.y / maxf(0.1, _scale_factor))
			var clamped_pt := _clamp_walkable(world_pt)
			var now_ms := Time.get_ticks_msec()
			var dbl_click := (now_ms - _last_click_msec <= 360) and (clamped_pt.distance_to(_last_click_pos) < 120.0)
			_last_click_msec = now_ms
			_last_click_pos = clamped_pt
			_click_wants_run = dbl_click or (_actor_pos.distance_to(clamped_pt) >= AUTO_RUN_CLICK_DIST)
			_pending_interact_id = ""
			_target_pos = clamped_pt
			_moving = true
			WuxiaUiSfx.play(self, "ui_tick", -14.0)
			accept_event()


func _clamp_walkable(pt: Vector2) -> Vector2:
	return NavPoly.clamp_walkable_poly(pt, PARK_OUTER_POLY, PARK_HOLE_POLYS, PARK_FOOT_RADIUS)


func _move_with_collision(from_pt: Vector2, to_pt: Vector2) -> Vector2:
	return NavPoly.slide_move_poly(from_pt, to_pt, PARK_OUTER_POLY, PARK_HOLE_POLYS, PARK_FOOT_RADIUS)


func _walk_or_open_npc(nid: String) -> void:
	var spec := _find_npc(nid)
	if spec.is_empty():
		return
	var npos: Vector2 = _npc_live_pos(nid, spec.get("pos", _actor_pos) as Vector2)
	if _actor_pos.distance_to(npos) <= INTERACT_RANGE:
		_open_npc_dialog(nid, 0)
	else:
		_pending_interact_id = nid
		_target_pos = _clamp_walkable(Vector2(npos.x - 58.0 if npos.x > _actor_pos.x else npos.x + 58.0, npos.y + 6.0))
		_moving = true


const PARK_BUST_MAP: Dictionary = {
	"ye_zhixian": "yezhixian",
	"tinglan": "tinglan",
	"xiaotang": "xiaotang",
	"yunzhou": "yunzhou",
	"chuxi": "chuxi",
	"hongying": "hongying",
	"jiang_mirror": "jiang",
	"moxiaosheng": "moxiaosheng",
	"xiaozhige": "xiaozhige",
	"uncle_guantao": "guantao",
	"lu_chenzhou": "luchenzhou",
	"xie_qingqiu": "xieqingqiu",
	"xihu_musician": "xihu_musician",
	"tea_doctor": "tea_doctor",
	"uncle_liu": "uncle_liu",
	"jinjiang_archer": "jinjiang_archer",
	"su_ahe": "su_ahe",
	"luo_songnian": "luo_songnian",
	"boss_xuanxiao": "xuanxiao",
	"boss_cangyuan": "cangyuan",
}
const PARK_BUST_TEXTURES: Dictionary = {
	"jiang_smile": "res://assets/art/chapter1_cast/busts/jiang_smile.webp",
	"jiang_fierce": "res://assets/art/chapter1_cast/busts/jiang_fierce.webp",
	"jiang_worried": "res://assets/art/chapter1_cast/busts/jiang_worried.webp",
	"yezhixian_smile": "res://assets/art/chapter1_cast/busts/yezhixian_smile.webp",
	"yezhixian_fierce": "res://assets/art/chapter1_cast/busts/yezhixian_fierce.webp",
	"yezhixian_worried": "res://assets/art/chapter1_cast/busts/yezhixian_worried.webp",
	"tinglan_smile": "res://assets/art/chapter1_cast/busts/tinglan_smile.webp",
	"tinglan_fierce": "res://assets/art/chapter1_cast/busts/tinglan_fierce.webp",
	"tinglan_worried": "res://assets/art/chapter1_cast/busts/tinglan_worried.webp",
	"xiaotang_smile": "res://assets/art/chapter1_cast/busts/xiaotang_smile.webp",
	"xiaotang_fierce": "res://assets/art/chapter1_cast/busts/xiaotang_fierce.webp",
	"xiaotang_worried": "res://assets/art/chapter1_cast/busts/xiaotang_worried.webp",
	"yunzhou_smile": "res://assets/art/chapter1_cast/busts/yunzhou_smile.webp",
	"yunzhou_fierce": "res://assets/art/chapter1_cast/busts/yunzhou_fierce.webp",
	"yunzhou_worried": "res://assets/art/chapter1_cast/busts/yunzhou_worried.webp",
	"chuxi_smile": "res://assets/art/chapter1_cast/busts/chuxi_smile.webp",
	"chuxi_fierce": "res://assets/art/chapter1_cast/busts/chuxi_fierce.webp",
	"chuxi_worried": "res://assets/art/chapter1_cast/busts/chuxi_worried.webp",
	"hongying_smile": "res://assets/art/chapter1_cast/busts/hongying_smile.webp",
	"hongying_fierce": "res://assets/art/chapter1_cast/busts/hongying_fierce.webp",
	"hongying_worried": "res://assets/art/chapter1_cast/busts/hongying_worried.webp",
	"moxiaosheng_smile": "res://assets/art/chapter1_cast/busts/moxiaosheng_smile.webp",
	"moxiaosheng_fierce": "res://assets/art/chapter1_cast/busts/moxiaosheng_fierce.webp",
	"moxiaosheng_worried": "res://assets/art/chapter1_cast/busts/moxiaosheng_worried.webp",
	"xiaozhige_smile": "res://assets/art/chapter1_cast/busts/xiaozhige_smile.webp",
	"xiaozhige_fierce": "res://assets/art/chapter1_cast/busts/xiaozhige_fierce.webp",
	"xiaozhige_worried": "res://assets/art/chapter1_cast/busts/xiaozhige_worried.webp",
	"guantao_smile": "res://assets/art/chapter1_cast/busts/guantao_smile.webp",
	"guantao_fierce": "res://assets/art/chapter1_cast/busts/guantao_fierce.webp",
	"guantao_worried": "res://assets/art/chapter1_cast/busts/guantao_worried.webp",
	"luchenzhou_smile": "res://assets/art/chapter1_cast/busts/luchenzhou_smile.webp",
	"luchenzhou_fierce": "res://assets/art/chapter1_cast/busts/luchenzhou_fierce.webp",
	"luchenzhou_worried": "res://assets/art/chapter1_cast/busts/luchenzhou_worried.webp",
	"xieqingqiu_smile": "res://assets/art/chapter1_cast/busts/xieqingqiu_smile.webp",
	"xieqingqiu_fierce": "res://assets/art/chapter1_cast/busts/xieqingqiu_fierce.webp",
	"xieqingqiu_worried": "res://assets/art/chapter1_cast/busts/xieqingqiu_worried.webp",
	"xuanxiao_smile": "res://assets/art/chapter1_cast/busts/xuanxiao_smile.webp",
	"xuanxiao_fierce": "res://assets/art/chapter1_cast/busts/xuanxiao_fierce.webp",
	"xuanxiao_worried": "res://assets/art/chapter1_cast/busts/xuanxiao_worried.webp",
	"cangyuan_smile": "res://assets/art/chapter1_cast/busts/cangyuan_smile.webp",
	"cangyuan_fierce": "res://assets/art/chapter1_cast/busts/cangyuan_fierce.webp",
	"cangyuan_worried": "res://assets/art/chapter1_cast/busts/cangyuan_worried.webp",
	"jinjiang_archer_smile": "res://assets/art/chapter1_cast/busts/jinjiang_archer_smile.webp",
	"jinjiang_archer_fierce": "res://assets/art/chapter1_cast/busts/jinjiang_archer_fierce.webp",
	"jinjiang_archer_worried": "res://assets/art/chapter1_cast/busts/jinjiang_archer_worried.webp",
	"xihu_musician_smile": "res://assets/art/chapter1_cast/busts/xihu_musician_smile.webp",
	"xihu_musician_fierce": "res://assets/art/chapter1_cast/busts/xihu_musician_fierce.webp",
	"xihu_musician_worried": "res://assets/art/chapter1_cast/busts/xihu_musician_worried.webp",
	"su_ahe_smile": "res://assets/art/chapter1_cast/busts/su_ahe_smile.webp",
	"su_ahe_fierce": "res://assets/art/chapter1_cast/busts/su_ahe_fierce.webp",
	"su_ahe_worried": "res://assets/art/chapter1_cast/busts/su_ahe_worried.webp",
	"luo_songnian_smile": "res://assets/art/chapter1_cast/busts/luo_songnian_smile.webp",
	"luo_songnian_fierce": "res://assets/art/chapter1_cast/busts/luo_songnian_fierce.webp",
	"luo_songnian_worried": "res://assets/art/chapter1_cast/busts/luo_songnian_worried.webp",
	"uncle_liu_smile": "res://assets/art/chapter1_cast/busts/uncle_liu_smile.webp",
	"uncle_liu_fierce": "res://assets/art/chapter1_cast/busts/uncle_liu_fierce.webp",
	"uncle_liu_worried": "res://assets/art/chapter1_cast/busts/uncle_liu_worried.webp",
	"tea_doctor_smile": "res://assets/art/chapter1_cast/busts/tea_doctor_smile.webp",
	"tea_doctor_fierce": "res://assets/art/chapter1_cast/busts/tea_doctor_fierce.webp",
	"tea_doctor_worried": "res://assets/art/chapter1_cast/busts/tea_doctor_worried.webp",
}
const PARK_ENSEMBLE_SCENES: Dictionary = {
	"ye_zhixian": {"scene_id": "story_ensemble_qingcheng_embers", "label": "★ 合演《青城残火夜》"},
	"moxiaosheng": {"scene_id": "story_ensemble_qingcheng_embers", "label": "★ 合演《青城残火夜》"},
	"xiaozhige": {"scene_id": "story_ensemble_three_blades_night", "label": "★ 合演《松崖三剑之夜》"},
	"tinglan": {"scene_id": "story_ensemble_three_blades_night", "label": "★ 合演《松崖三剑之夜》"},
	"yunzhou": {"scene_id": "story_ensemble_three_blades_night", "label": "★ 合演《松崖三剑之夜》"},
	"chuxi": {"scene_id": "story_ensemble_umbrella_and_wine", "label": "★ 合演《听雨伞与红缨酒》"},
	"hongying": {"scene_id": "story_ensemble_umbrella_and_wine", "label": "★ 合演《听雨伞与红缨酒》"},
	"xiaotang": {"scene_id": "story_ensemble_secret_keepers", "label": "★ 合演《藏经斋夜捉暗手》"},
	"xie_qingqiu": {"scene_id": "story_ensemble_secret_keepers", "label": "★ 合演《藏经斋夜捉暗手》"},
	"uncle_guantao": {"scene_id": "story_ensemble_wanli_scabbard", "label": "★ 合演《万里桥典鞘换酒》"},
	"lu_chenzhou": {"scene_id": "story_ensemble_wanli_scabbard", "label": "★ 合演《万里桥典鞘换酒》"},
	"su_ahe": {"scene_id": "story_ensemble_jinjiang_herb_night", "label": "★ 合演《锦江夜验百草箱》"},
	"luo_songnian": {"scene_id": "story_ensemble_jinjiang_herb_night", "label": "★ 合演《锦江夜验百草箱》"},
	"jinjiang_archer": {"scene_id": "story_ensemble_jinjiang_herb_night", "label": "★ 合演《锦江夜验百草箱》"},
	"tea_doctor": {"scene_id": "story_ensemble_westlake_tea_scroll", "label": "★ 合演《断桥茶烟护残卷》"},
	"uncle_liu": {"scene_id": "story_ensemble_westlake_tea_scroll", "label": "★ 合演《断桥茶烟护残卷》"},
	"xihu_musician": {"scene_id": "story_ensemble_westlake_tea_scroll", "label": "★ 合演《断桥茶烟护残卷》"},
	"boss_xuanxiao": {"scene_id": "story_ensemble_twin_altars_resonance", "label": "★ 合演《双坛剑魄共鸣》"},
	"boss_cangyuan": {"scene_id": "story_ensemble_twin_altars_resonance", "label": "★ 合演《双坛剑魄共鸣》"},
	"jiang_mirror": {"scene_id": "story_ensemble_twin_altars_resonance", "label": "★ 合演《双坛剑魄共鸣》"},
	"situ_qingmo": {"scene_id": "story_ensemble_secret_keepers", "label": "★ 合演《藏经斋夜捉暗手》"},
	"chisong_zi": {"scene_id": "story_ensemble_jinjiang_herb_night", "label": "★ 合演《锦江夜验百草箱》"},
	"li_cangya": {"scene_id": "story_ensemble_twin_altars_resonance", "label": "★ 合演《双坛剑魄共鸣》"},
	"canglan_ke": {"scene_id": "story_ensemble_wanli_scabbard", "label": "★ 合演《万里桥典鞘换酒》"},
	"hua_qianluo": {"scene_id": "story_ensemble_umbrella_and_wine", "label": "★ 合演《听雨伞与红缨酒》"},
	"pei_qingci": {"scene_id": "story_ensemble_three_blades_night", "label": "★ 合演《松崖三剑之夜》"},
	"liu_qianshang": {"scene_id": "story_ensemble_westlake_tea_scroll", "label": "★ 合演《断桥茶烟护残卷》"},
	"shen_qiushui": {"scene_id": "story_ensemble_westlake_tea_scroll", "label": "★ 合演《断桥茶烟护残卷》"},
}

func get_active_dialog_mood() -> String:
	if not _dialog_mood_override.is_empty():
		return _dialog_mood_override
	if _selected_npc_id.is_empty():
		return "smile"
	var spec := _find_npc(_selected_npc_id)
	var moods: Array = spec.get("line_moods", []) as Array
	if _dialog_line_idx >= 0 and _dialog_line_idx < moods.size():
		return str(moods[_dialog_line_idx])
	var lines := _npc_dialog_lines(_selected_npc_id, spec)
	var line_txt := str(lines[_dialog_line_idx]) if _dialog_line_idx < lines.size() else ""
	if "面具" in line_txt or "风雪" in line_txt or "故去" in line_txt:
		return "worried"
	if "演练" in line_txt or "出剑" in line_txt or "迎敌" in line_txt or "试" in line_txt:
		return "fierce"
	return "smile"


func set_dialog_mood_override(mood: String) -> void:
	_dialog_mood_override = mood if mood in ["smile", "fierce", "worried"] else ""
	_refresh_interact_panel()


func _open_npc_dialog(nid: String, line_idx: int) -> void:
	var spec := _find_npc(nid)
	if spec.is_empty():
		return
	_selected_npc_id = nid
	_dialog_mood_override = ""
	var lines: Array = _npc_dialog_lines(nid, spec)
	_dialog_line_idx = wrapi(line_idx, 0, maxi(1, lines.size()))
	_refresh_interact_panel()


func _cycle_dialog_line() -> void:
	if _selected_npc_id.is_empty():
		return
	var spec := _find_npc(_selected_npc_id)
	var lines: Array = _npc_dialog_lines(_selected_npc_id, spec)
	if lines.is_empty():
		return
	_dialog_mood_override = ""
	_dialog_line_idx = (_dialog_line_idx + 1) % lines.size()
	WuxiaUiSfx.play(self, "ui_tick", -8.0)
	_refresh_interact_panel()


func _close_npc_dialog() -> void:
	_selected_npc_id = ""
	_dialog_mood_override = ""
	if is_instance_valid(_interact_panel):
		_interact_panel.visible = false


func _refresh_interact_panel() -> void:
	if not is_instance_valid(_interact_panel):
		return
	if _selected_npc_id.is_empty():
		_interact_panel.visible = false
		return
	var spec := _find_npc(_selected_npc_id)
	if spec.is_empty():
		_interact_panel.visible = false
		return
	_interact_panel.visible = true
	var nid := _selected_npc_id
	var has_bust := PARK_BUST_MAP.has(nid)
	var cur_mood := get_active_dialog_mood()
	var p_base: Texture2D = null
	if has_bust:
		var bust_path := str(PARK_BUST_TEXTURES.get("%s_%s" % [str(PARK_BUST_MAP[nid]), cur_mood], ""))
		p_base = _load_tex(bust_path)
	if p_base == null:
		p_base = _load_tex(str(spec.get("portrait", TEX_JIANG_POSE)))
	if p_base != null and not has_bust and spec.has("portrait_region"):
		var p_atl := AtlasTexture.new()
		p_atl.atlas = p_base
		p_atl.region = spec.get("portrait_region", Rect2()) as Rect2
		_interact_portrait.texture = p_atl
	else:
		_interact_portrait.texture = p_base
	_interact_seal_lbl.text = str(spec.get("seal", ""))
	_interact_title_lbl.text = str(spec.get("name", ""))
	var mood_lbl := "微笑" if cur_mood == "smile" else ("正色" if cur_mood == "fierce" else "微惊")
	_interact_role_lbl.text = ("%s · 【%s】" % [str(spec.get("role", "")), mood_lbl]) if has_bust else str(spec.get("role", ""))
	var lines: Array = _npc_dialog_lines(_selected_npc_id, spec)
	var cur_line := str(lines[_dialog_line_idx]) if _dialog_line_idx < lines.size() else ""
	_interact_line_lbl.text = "%s  （%d/%d）" % [cur_line, _dialog_line_idx + 1, maxi(1, lines.size())]

	for ch: Node in _interact_actions_row.get_children():
		_interact_actions_row.remove_child(ch)
		ch.queue_free()
	_interact_actions_row.add_child(_btn("再聊一句", "ParkNextLineBtn", _cycle_dialog_line, false, 12, 30))
	if has_bust:
		for m_spec: Array in [["smile", "微笑"], ["fierce", "正色"], ["worried", "微惊"]]:
			var m_key := str(m_spec[0])
			var m_txt := str(m_spec[1])
			_interact_actions_row.add_child(_btn(m_txt, "ParkMoodBtn_" + m_key, func() -> void:
				set_dialog_mood_override(m_key)
			, cur_mood == m_key, 11, 28))
	if PARK_ENSEMBLE_SCENES.has(nid):
		var ens_d: Dictionary = PARK_ENSEMBLE_SCENES[nid] as Dictionary
		var ens_sid := str(ens_d.get("scene_id", ""))
		_interact_actions_row.add_child(_btn(str(ens_d.get("label", "★ 群像合演")), "ParkEnsembleStoryBtn", func() -> void:
			_close_npc_dialog()
			ensemble_story_requested.emit(ens_sid)
		, false, 12, 30))
	_interact_actions_row.add_child(_btn("★ 立即切磋开战", "ParkStartDuelBtn", func() -> void:
		_emit_duel(nid, false)
	, true, 12, 30))
	if nid in ["chuxi", "hongying"]:
		_interact_actions_row.add_child(_btn("★ 红颜解密支线", "ParkHeroineStoryBtn", func() -> void:
			_close_npc_dialog()
			heroine_story_requested.emit(nid, "", "")
		, true, 12, 30))
	if nid in ["moxiaosheng", "xiaozhige"]:
		_interact_actions_row.add_child(_btn("★ 追查四层暗线", "ParkVillainStoryBtn", func() -> void:
			_close_npc_dialog()
			villain_story_requested.emit(nid, "", "")
		, true, 12, 30))
	if bool(spec.get("duo_boss", false)):
		_interact_actions_row.add_child(_btn("★ 挑战天衡双煞", "ParkDuoBossBtn", func() -> void:
			_emit_duel(nid, true)
		, true, 12, 30))
	if nid in ["moxiaosheng", "xiaozhige"]:
		_interact_actions_row.add_child(_btn("★ 雁门北关演练", "ParkNorthPassDrillBtn", func() -> void:
			WuxiaUiSfx.play(self, "ui_click", -5.0)
			_close_npc_dialog()
			battle_requested.emit(build_north_pass_drill_config())
		, true, 12, 30))
	var comp_id := str(spec.get("companion_id", ""))
	if not comp_id.is_empty():
		_interact_actions_row.add_child(_btn("设为同行搭档", "ParkSetCompBtn", func() -> void:
			set_active_companion(comp_id)
			set_status_toast("已切为「%s」同行出战！" % str(spec.get("name", "")))
		, false, 12, 30))
	_interact_actions_row.add_child(_btn("换装漫步", "ParkMorphBtn", func() -> void:
		_avatar_npc_id = nid
		_apply_player_avatar(nid)
		set_status_toast("已换用「%s」立绘在园中漫步！" % str(spec.get("name", "")))
	, false, 12, 30))
	_interact_actions_row.add_child(_btn("合上", "ParkCloseDialogBtn", _close_npc_dialog, false, 12, 30))


func _apply_player_avatar(npc_id: String) -> void:
	if not is_instance_valid(_player_sprite):
		return
	if npc_id.is_empty():
		_motion.set_character("jiang")
	else:
		_motion.set_character(npc_id, _find_npc(npc_id))
	_sync_player_visual_from_motion()
	if is_instance_valid(_avatar_reset_btn):
		_avatar_reset_btn.visible = not npc_id.is_empty()


func _sync_player_visual_from_motion() -> void:
	if not is_instance_valid(_player_sprite):
		return
	var fr := _motion.sample_frame(Callable(self, "_load_tex"))
	var p_tex := fr.get("tex", null) as Texture2D
	if p_tex != null:
		_player_sprite.texture = p_tex
	_player_visual_size = fr.get("size", Vector2(76.0, 156.0)) as Vector2
	_player_foot_offset_y = float(fr.get("foot_offset_y", 0.0))
	_player_scale_mod = fr.get("scale_mod", Vector2.ONE) as Vector2
	_player_rot = float(fr.get("rot", 0.0))
	_player_natural_facing = float(fr.get("natural_facing", 1.0))
	_player_sprite.size = _player_visual_size
	_player_sprite.pivot_offset = Vector2(_player_visual_size.x * 0.5, _player_visual_size.y)
	var p_mat := _player_sprite.material as ShaderMaterial
	var r_uv: Vector4 = fr.get("region_uv", Vector4(0.0, 0.0, 1.0, 1.0)) as Vector4
	if p_mat != null:
		p_mat.set_shader_parameter("region_uv", r_uv)
		var raw_path := str(fr.get("tex_path", ""))
		var norm_path := str(JIANG_NORMAL_MAP_PATHS.get(raw_path, ""))
		var norm_tex := _load_tex(norm_path) if not norm_path.is_empty() else null
		p_mat.set_shader_parameter("has_normal_map", norm_tex != null)
		if norm_tex != null:
			p_mat.set_shader_parameter("normal_tex", norm_tex)
	if is_instance_valid(_player_reflection):
		_player_reflection.texture = _player_sprite.texture
		if _player_refl_mat != null:
			_player_refl_mat.set_shader_parameter("region_uv", r_uv)


func _compute_tex_region_uv(tex: Texture2D) -> Vector4:
	if tex is AtlasTexture:
		var atl := tex as AtlasTexture
		if atl.atlas != null:
			var aw := maxf(1.0, float(atl.atlas.get_width()))
			var ah := maxf(1.0, float(atl.atlas.get_height()))
			var r := atl.region
			return Vector4(r.position.x / aw, r.position.y / ah, r.size.x / aw, r.size.y / ah)
	return Vector4(0.0, 0.0, 1.0, 1.0)


func _weather_mood_idx() -> int:
	match _weather_mood:
		"sunset":
			return 1
		"rain":
			return 2
		"night":
			return 3
		_:
			return 0


func get_park_weather_mood() -> String:
	return _weather_mood


func cycle_park_weather_mood() -> String:
	var idx := PARK_WEATHER_ORDER.find(_weather_mood)
	var next_id := PARK_WEATHER_ORDER[(idx + 1) % PARK_WEATHER_ORDER.size()]
	set_park_weather_mood(next_id)
	return next_id


func set_park_weather_mood(mood_id: String) -> void:
	var valid := mood_id if mood_id in PARK_WEATHER_ORDER else "sunny"
	_weather_mood = valid
	if is_instance_valid(_bg_rect):
		match valid:
			"sunset":
				_bg_rect.self_modulate = Color(1.06, 0.89, 0.74, 1.0)
			"rain":
				_bg_rect.self_modulate = Color(0.84, 0.91, 0.98, 1.0)
			"night":
				_bg_rect.self_modulate = Color(0.46, 0.54, 0.78, 1.0)
			_:
				_bg_rect.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	if is_instance_valid(_weather_btn):
		var w_lbl := str(PARK_WEATHER_LABELS.get(valid, "晴午"))
		_weather_btn.text = "天象：" + w_lbl
		var accent_b := (valid == "night" or valid == "sunset")
		var bg := PARK_TEAL if accent_b else PAPER_PILL
		var bg_h := PARK_TEAL_DARK if accent_b else PARK_MINT
		var brd := PARK_GOLD if accent_b else Color("#7da08d")
		var fc := Color("#fff8e8") if accent_b else INK_DARK
		_weather_btn.add_theme_stylebox_override("normal", _song_style(bg, brd, 6, 1, 10, 4))
		_weather_btn.add_theme_stylebox_override("hover", _song_style(bg_h, PARK_GOLD, 6, 1, 10, 4))
		for cn: String in ["font_color", "font_hover_color", "font_pressed_color"]:
			_weather_btn.add_theme_color_override(cn, fc)
	if _living_water_mat != null:
		_living_water_mat.set_shader_parameter("mood_mode", _weather_mood_idx())
	_update_player_volumetric_cd(0.0)
	_sync_fg_occluders()
	_apply_layout(false)
	set_status_toast("已切为「%s · %s」天象。" % [str(PARK_WEATHER_LABELS.get(valid, "晴午")), str(PARK_WEATHER_TOASTS.get(valid, "晴光喷泉"))])


func _build_living_water() -> void:
	if not is_instance_valid(_world_root) or is_instance_valid(_living_water_root):
		return
	_living_water_root = Control.new()
	_living_water_root.name = "CenturyParkLivingWater"
	_living_water_root.position = Vector2.ZERO
	_living_water_root.size = WORLD_SIZE
	_living_water_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_root.add_child(_living_water_root)

	var w_sh := Shader.new()
	w_sh.code = """
shader_type canvas_item;
uniform float wave_time = 0.0;
uniform int mood_mode = 0;

void fragment() {
	float ex = smoothstep(0.0, 0.16, UV.x) * (1.0 - smoothstep(0.84, 1.0, UV.x));
	float ey = smoothstep(0.0, 0.22, UV.y) * (1.0 - smoothstep(0.76, 1.0, UV.y));
	float edge_fade = pow(ex * ey, 0.72);
	float w1 = sin(UV.x * 46.0 + wave_time * 1.9 + sin(UV.y * 14.0 - wave_time * 1.2) * 1.4);
	float w2 = cos(UV.y * 32.0 - wave_time * 2.4 + UV.x * 16.0);
	float glint = smoothstep(0.66, 0.96, 0.5 + 0.28 * w1 + 0.22 * w2);
	float ripple_band = 0.5 + 0.5 * sin(UV.y * 42.0 + wave_time * 2.1 + w1 * 0.7);

	vec3 col = vec3(0.86, 0.97, 1.0);
	float alpha = glint * 0.22 + ripple_band * 0.05;
	if (mood_mode == 1) {
		col = mix(vec3(1.0, 0.82, 0.42), vec3(1.0, 0.94, 0.68), glint);
		alpha = glint * 0.28 + ripple_band * 0.06;
	} else if (mood_mode == 2) {
		float rx = fract(UV.x * 11.0 + sin(UV.y * 19.0) * 0.23);
		float ry = fract(UV.y * 6.0);
		float cyc = fract(wave_time * 0.85 + floor(UV.x * 11.0) * 0.37 + floor(UV.y * 6.0) * 0.61);
		float ring = smoothstep(0.09, 0.02, abs(length(vec2(rx - 0.5, (ry - 0.5) * 1.6)) - cyc * 0.45)) * (1.0 - cyc);
		col = vec3(0.84, 0.96, 1.0);
		alpha = glint * 0.14 + ring * 0.28;
	} else if (mood_mode == 3) {
		float neon = smoothstep(0.45, 0.92, 0.5 + 0.5 * sin(UV.x * 22.0 + wave_time * 1.3));
		col = mix(vec3(0.32, 0.78, 1.0), vec3(1.0, 0.76, 0.32), neon);
		alpha = glint * 0.26 + ripple_band * 0.09;
	}
	COLOR = vec4(col, clamp(alpha * edge_fade, 0.0, 0.46));
}
"""
	_living_water_mat = ShaderMaterial.new()
	_living_water_mat.shader = w_sh

	var specs: Array[Array] = [
		["MirrorLakeWaterShader", Rect2(940.0, 420.0, 950.0, 275.0)],
		["FountainBasinWaterShader", Rect2(265.0, 585.0, 315.0, 82.0)],
	]
	for sp_item: Array in specs:
		var rc := ColorRect.new()
		rc.name = str(sp_item[0])
		var rect_v := sp_item[1] as Rect2
		rc.position = rect_v.position
		rc.size = rect_v.size
		rc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rc.material = _living_water_mat
		_living_water_root.add_child(rc)


func trigger_npc_micro_action(npc_id: String) -> bool:
	var spec := _find_npc(npc_id)
	if spec.is_empty():
		return false
	var npos: Vector2 = _npc_live_pos(npc_id, spec.get("pos", Vector2.ZERO) as Vector2)
	_npc_flourish_timers[npc_id] = 0.54
	if is_instance_valid(_vfx_draw):
		match npc_id:
			"moxiaosheng":
				_vfx_draw.spawn_move_vfx(npos + Vector2(0.0, -78.0), -1.0, "opera_mask_flash", Color("#d83b2d"))
			"chuxi":
				_vfx_draw.spawn_move_vfx(npos + Vector2(0.0, -86.0), 1.0, "lotus_petal", Color("#f6a8c0"))
			"hongying", "lu_chenzhou", "xiaozhige":
				_vfx_draw.spawn_move_vfx(npos + Vector2(0.0, -72.0), 1.0, "guard_ring", Color("#ff9848"))
				_vfx_draw.disturb_foliage(npos, Vector2.RIGHT, 86.0, 0.92)
			"xihu_musician", "xie_qingqiu":
				_vfx_draw.spawn_move_vfx(npos + Vector2(0.0, -84.0), -1.0, "jade_note", Color("#64dfc4"))
			"tea_doctor", "su_ahe", "luo_songnian":
				_vfx_draw.spawn_move_vfx(npos + Vector2(0.0, -72.0), 1.0, "tea_steam", Color("#f4eee0"))
			_:
				_vfx_draw.spawn_move_vfx(npos + Vector2(0.0, -78.0), 1.0, "tea_steam", Color("#cdece2"))
	return true


func spawn_ambient_bubble_for_npc(npc_id: String) -> bool:
	var spec := _find_npc(npc_id)
	if spec.is_empty() or not is_instance_valid(_ambient_bubbles_layer):
		return false
	var txt := str(PARK_AMBIENT_CHATTER.get(npc_id, ""))
	if txt.is_empty():
		var lines: Array = spec.get("lines", []) as Array
		if lines.is_empty():
			return false
		txt = str(lines[0]).substr(0, 14) + "…"
	return _ambient_bubbles_layer.add_bubble(npc_id, txt)


func get_active_ambient_bubble_count() -> int:
	if not is_instance_valid(_ambient_bubbles_layer):
		return 0
	return _ambient_bubbles_layer.bubble_count()


func _step_npc_micro_ecology(delta: float) -> void:
	for nid_v: Variant in _npc_flourish_timers.keys():
		var k := str(nid_v)
		var t_f := float(_npc_flourish_timers[k]) - delta
		if t_f <= 0.0:
			_npc_flourish_timers.erase(k)
		else:
			_npc_flourish_timers[k] = t_f
	for t_v: Variant in _npc_turn_timers.keys():
		var k2 := str(t_v)
		var t_r := float(_npc_turn_timers[k2]) - delta
		if t_r <= 0.0:
			_npc_turn_timers.erase(k2)
		else:
			_npc_turn_timers[k2] = t_r

	for spec: Dictionary in PARK_CAST:
		var nid := str(spec.get("id", ""))
		var rem := float(_npc_micro_timers.get(nid, 5.5)) - delta
		if rem <= 0.0:
			var st_p: Variant = _npc_stroll_state.get(nid, null)
			var is_walking := (st_p is Dictionary) and str((st_p as Dictionary).get("phase", "pause")) == "walk"
			if not is_walking:
				trigger_npc_micro_action(nid)
			_npc_micro_timers[nid] = 5.4 + fmod(absf((spec.get("pos", Vector2.ZERO) as Vector2).x * 0.013 + _ambient_time), 4.2)
		else:
			_npc_micro_timers[nid] = rem

	_park_rabbit_timer -= delta
	if _park_rabbit_timer <= 0.0:
		_park_rabbit_timer = 4.2
	var hop_phase := clampf(1.0 - _park_rabbit_timer / 4.2, 0.0, 1.0)
	_park_rabbit_hop_x = sin(hop_phase * TAU) * 18.0 if hop_phase < 0.35 else 0.0

	if is_instance_valid(_ambient_bubbles_layer):
		_ambient_bubbles_layer.step_bubbles(delta)
		_npc_ambient_bubble_timer -= delta
		if _npc_ambient_bubble_timer <= 0.0 and visible and not _roster_open and not (is_instance_valid(_interact_panel) and _interact_panel.visible):
			var cands: Array[String] = []
			for spec: Dictionary in PARK_CAST:
				var nid2 := str(spec.get("id", ""))
				var npos2 := _npc_live_pos(nid2, spec.get("pos", Vector2.ZERO) as Vector2)
				if absf(npos2.x - _actor_pos.x) <= 680.0:
					cands.append(nid2)
			if not cands.is_empty():
				var pick_idx := int(floor(_ambient_time * 7.3)) % cands.size()
				spawn_ambient_bubble_for_npc(cands[pick_idx])
			_npc_ambient_bubble_timer = 3.6


func _compute_park_shadow_params(env: Dictionary, pos: Vector2, sun_off_override: Vector2 = Vector2.INF) -> Dictionary:
	var s_off: Vector2 = (env["sun_offset"] as Vector2) if sun_off_override == Vector2.INF else sun_off_override
	var cast_v := Vector2(s_off.x * 4.4, clampf(s_off.y * 8.2, -62.0, -40.0))
	var w_east := _smooth01(1600.0, 2250.0, pos.x)
	var mul_rgb := Color(0.50, 0.58, 0.70).lerp(Color(0.52, 0.54, 0.62), w_east)
	var cast_op := 0.80
	var cont_op := 0.80
	var softness := 0.96
	match _weather_mood:
		"sunset":
			cast_v.x *= 1.32
			cast_v.y *= 1.12
			cast_op = 0.84
			cont_op = 0.84
			softness = 0.94
			mul_rgb = Color(0.44, 0.48, 0.66)
		"rain":
			cast_v *= 0.62
			cast_op = 0.50
			cont_op = 0.74
			softness = 1.78
			mul_rgb = Color(0.56, 0.64, 0.76)
		"night":
			cast_v *= 0.86
			cast_op = 0.66
			cont_op = 0.78
			softness = 1.32
			mul_rgb = Color(0.38, 0.46, 0.66)
			var lx := float(env.get("amb_pt_x", pos.x))
			var le := float(env.get("amb_pt_energy", 0.0))
			var dx := pos.x - lx
			if absf(dx) < 260.0 and le > 0.20:
				var lamp_k := clampf(1.0 - absf(dx) / 260.0, 0.0, 1.0) * clampf(le, 0.0, 1.0)
				cast_v.x = lerpf(cast_v.x, signf(dx if absf(dx) > 4.0 else 1.0) * 76.0, lamp_k * 0.82)
	var canopy_occ := clampf((1.0 - float(env.get("canopy_shade", 1.0))) * 3.0, 0.0, 0.60)
	return {
		"cast_vec": cast_v,
		"cast_op": cast_op,
		"cont_op": cont_op,
		"softness": softness,
		"mul_rgb": mul_rgb,
		"canopy_occ": canopy_occ,
	}


func _apply_zone_volumetric_to_sprite(spr: TextureRect, sh: _ParkEllipseShadow, world_pos: Vector2, walking: bool, foot_off_y: float = 0.0, air_lift_px: float = 0.0) -> void:
	if not is_instance_valid(spr):
		return
	var env := _compute_park_environment_lighting(world_pos)
	var mat := spr.material as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("region_uv", _compute_tex_region_uv(spr.texture))
		mat.set_shader_parameter("flip_h", spr.flip_h)
		mat.set_shader_parameter("env_tint", env["env_tint"])
		mat.set_shader_parameter("key_dir", env["key_dir"])
		mat.set_shader_parameter("rim_color", env["rim_color"])
		mat.set_shader_parameter("canopy_shade", env["canopy_shade"])
		mat.set_shader_parameter("bounce_color", env["bounce_color"])
		var scr_side := signf(float(env.get("amb_pt_x", world_pos.x)) - world_pos.x)
		var flip_mul := -1.0 if spr.flip_h else 1.0
		mat.set_shader_parameter("point_light_local", Vector3(clampf(0.5 + scr_side * flip_mul * 0.34, 0.12, 0.88), 0.74, float(env.get("amb_pt_energy", 0.0))))
		mat.set_shader_parameter("point_light_color", env.get("amb_pt_col", Color("#7ce8ff")))
		mat.set_shader_parameter("breath_time", _ambient_time + world_pos.x * 0.005)
		mat.set_shader_parameter("idle_weight", 0.18 if walking else 0.72)
		mat.set_shader_parameter("wind_strength", float(env["wind_strength"]) * 0.65)
	if is_instance_valid(sh):
		sh.set_sun_cast(env["sun_offset"] as Vector2, float(env["sun_rot"]), float(env["sun_alpha"]), 0.28)
		var sp := _compute_park_shadow_params(env, world_pos)
		sh.sync_silhouette(
			spr.texture,
			spr.size,
			spr.flip_h,
			foot_off_y,
			air_lift_px,
			sp["cast_vec"] as Vector2,
			float(sp["cast_op"]),
			float(sp["cont_op"]),
			sp["mul_rgb"] as Color,
			float(sp["softness"]),
			float(sp["canopy_occ"]),
			_ambient_time + world_pos.x * 0.005,
			float(env["wind_strength"]) * 0.65
		)


func _smooth01(edge0: float, edge1: float, x: float) -> float:
	var t := clampf((x - edge0) / maxf(0.001, edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _compute_park_environment_lighting(pos: Vector2) -> Dictionary:
	# Blend smoothly across the 4 scenic park zones (Fountain -> Lake -> Clock -> Ginkgo)
	var w_lake := _smooth01(830.0, 970.0, pos.x) * (1.0 - _smooth01(1590.0, 1730.0, pos.x))
	var w_clock := _smooth01(1590.0, 1730.0, pos.x) * (1.0 - _smooth01(2230.0, 2370.0, pos.x))
	var w_ginkgo := _smooth01(2230.0, 2370.0, pos.x)
	var w_fount := clampf(1.0 - _smooth01(830.0, 970.0, pos.x), 0.0, 1.0)
	var w_sum := maxf(0.001, w_fount + w_lake + w_clock + w_ginkgo)
	w_fount /= w_sum
	w_lake /= w_sum
	w_clock /= w_sum
	w_ginkgo /= w_sum

	# Fountain lawn mist near spray jet (420, 665)
	var d_spray := pos.distance_to(Vector2(420.0, 665.0))
	var mist_k := clampf(1.0 - d_spray / 280.0, 0.0, 1.0)
	var b_fount := Color(0.30, 0.88, 0.98, 0.34 * mist_k)
	var b_lake := Color(0.24, 0.80, 0.98, 0.42 + 0.08 * sin(_ambient_time * 3.1 + pos.x * 0.025))
	var b_clock := Color(0.94, 0.84, 0.68, 0.20)
	var b_ginkgo := Color(0.98, 0.74, 0.18, 0.36)

	var env_t := Color(1.00, 1.02, 1.00) * w_fount \
		+ Color(0.97, 1.01, 1.04) * w_lake \
		+ Color(0.98, 0.97, 0.99) * w_clock \
		+ Color(1.03, 0.99, 0.92) * w_ginkgo
	env_t.a = 1.0

	var key_d := Vector2(-0.52, -0.58) * w_fount \
		+ Vector2(-0.28, -0.62) * w_lake \
		+ Vector2(0.18, -0.60) * w_clock \
		+ Vector2(0.48, -0.54) * w_ginkgo

	var rim_c := Color(1.0, 0.94, 0.74, 0.46) * w_fount \
		+ Color(0.74, 0.95, 1.0, 0.54) * w_lake \
		+ Color(0.98, 0.88, 0.68, 0.42) * w_clock \
		+ Color(1.0, 0.78, 0.24, 0.58) * w_ginkgo

	var clock_canopy := 0.85 + 0.05 * sin(pos.x * 0.04 + _ambient_time * 0.9)
	var ginkgo_canopy := 0.88 + 0.07 * cos(pos.x * 0.042 - _ambient_time * 1.1)
	var canopy := 1.0 * w_fount + 1.0 * w_lake + clock_canopy * w_clock + ginkgo_canopy * w_ginkgo

	var bounce := b_fount * w_fount + b_lake * w_lake + b_clock * w_clock + b_ginkgo * w_ginkgo
	var wind := 0.36 * w_fount + 0.52 * w_lake + 0.30 * w_clock + 0.54 * w_ginkgo

	var sun_off := Vector2(16.0, -5.5) * w_fount \
		+ Vector2(9.0, -6.5) * w_lake \
		+ Vector2(-6.0, -6.0) * w_clock \
		+ Vector2(-15.5, -5.5) * w_ginkgo
	var sun_rot := -0.18 * w_fount - 0.09 * w_lake + 0.07 * w_clock + 0.18 * w_ginkgo
	var sun_alpha := 0.14 * w_fount + 0.14 * w_lake + 0.10 * w_clock + 0.15 * w_ginkgo

	# Ambient point emitter (fountain mist / lake glint / promenade warm lamp / ginkgo sunbeam)
	var amb_pt_x := 420.0
	var amb_pt_col := Color(0.46, 0.92, 1.0, 1.0)
	var amb_pt_e := 0.26 * mist_k
	if w_clock > 0.35:
		amb_pt_x = 1980.0
		amb_pt_col = Color(1.0, 0.76, 0.42, 1.0)
		amb_pt_e = clampf(1.0 - absf(pos.x - 1980.0) / 280.0, 0.0, 1.0) * 0.42 * w_clock
	elif w_lake > 0.40:
		amb_pt_x = pos.x + 80.0
		amb_pt_col = Color(0.42, 0.88, 1.0, 1.0)
		amb_pt_e = 0.28 * w_lake
	elif w_ginkgo > 0.40:
		amb_pt_x = 2620.0
		amb_pt_col = Color(1.0, 0.80, 0.28, 1.0)
		amb_pt_e = 0.24 * w_ginkgo

	match _weather_mood:
		"sunset":
			env_t = Color(minf(1.12, env_t.r * 1.06), env_t.g * 0.90, env_t.b * 0.76, 1.0)
			rim_c = rim_c.lerp(Color(1.0, 0.66, 0.22, 0.80), 0.72)
			key_d = key_d.lerp(Vector2(-0.78, -0.34), 0.55)
			bounce = bounce.lerp(Color(1.0, 0.68, 0.28, 0.34), 0.48)
			sun_off = sun_off * Vector2(2.05, 1.15)
			sun_alpha *= 1.35
		"rain":
			env_t = Color(env_t.r * 0.88, env_t.g * 0.94, minf(1.08, env_t.b * 1.02), 1.0)
			rim_c = rim_c.lerp(Color(0.76, 0.94, 1.0, 0.62), 0.68)
			bounce = bounce.lerp(Color(0.44, 0.78, 0.96, 0.38), 0.55)
			wind = clampf(wind + 0.24, 0.0, 1.0)
			sun_alpha *= 0.55
		"night":
			env_t = Color(env_t.r * 0.68, env_t.g * 0.76, minf(1.05, env_t.b * 0.96), 1.0)
			rim_c = rim_c.lerp(Color(0.62, 0.82, 1.0, 0.56), 0.62)
			bounce = bounce.lerp(Color(0.24, 0.50, 0.88, 0.34), 0.52)
			sun_alpha *= 0.65
			var best_lamp_x := PARK_LAMP_XS[0]
			var best_lamp_d := 9999.0
			for lx: float in PARK_LAMP_XS:
				var dl := absf(pos.x - lx)
				if dl < best_lamp_d:
					best_lamp_d = dl
					best_lamp_x = lx
			if best_lamp_d < 260.0:
				var lamp_k := clampf(1.0 - best_lamp_d / 260.0, 0.0, 1.0)
				amb_pt_x = best_lamp_x
				amb_pt_col = Color(1.0, 0.76, 0.36, 1.0)
				amb_pt_e = maxf(amb_pt_e, lamp_k * 0.92)
				rim_c = rim_c.lerp(Color(1.0, 0.80, 0.42, 0.78), lamp_k * 0.58)

	return {
		"env_tint": env_t,
		"key_dir": key_d,
		"rim_color": rim_c,
		"canopy_shade": canopy,
		"bounce_color": bounce,
		"wind_strength": wind,
		"sun_offset": sun_off,
		"sun_rot": sun_rot,
		"sun_alpha": sun_alpha,
		"amb_pt_x": amb_pt_x,
		"amb_pt_col": amb_pt_col,
		"amb_pt_energy": amb_pt_e,
	}


func _update_player_volumetric_cd(delta: float) -> void:
	if not is_instance_valid(_player_sprite):
		return
	var env := _compute_park_environment_lighting(_actor_pos)
	var p_mat := _player_sprite.material as ShaderMaterial
	var vp_sz := get_viewport_rect().size
	var view_w := vp_sz.x / maxf(0.1, _scale_factor) if _scale_factor > 0.0 else 1440.0
	var cam_center := _cam_x + view_w * 0.5
	var cam_offset := clampf((_actor_pos.x - cam_center) / maxf(240.0, view_w * 0.45), -0.85, 0.85)
	var vel_x := (_actor_pos.x - _last_actor_x) / maxf(0.008, delta) if delta > 0.001 else 0.0
	_last_actor_x = _actor_pos.x
	var target_para := clampf(cam_offset * 0.55 + clampf(vel_x / 360.0, -0.75, 0.75) * 0.45, -1.0, 1.0)
	_parallax_shift_cur = target_para if delta <= 0.001 else lerpf(_parallax_shift_cur, target_para, clampf(delta * 9.0, 0.05, 1.0))

	if _sword_flash_timer > 0.0 and delta > 0.0:
		_sword_flash_timer = maxf(0.0, _sword_flash_timer - delta)
	var flash_u := clampf(_sword_flash_timer / maxf(0.05, _sword_flash_dur), 0.0, 1.0)
	var flash_energy := flash_u * flash_u * 1.45

	# Scheme H: 90-degree turn micro-pivot & secondary ponytail/hem damped spring inertia
	var turned := (not is_equal_approx(_facing_x, _prev_facing_x)) or (_motion.dorsal_mode != _prev_dorsal)
	if turned:
		_turn_pivot_timer = 0.085
		_hair_inertia_vel = clampf(_hair_inertia_vel - _facing_x * 6.8, -14.0, 14.0)
	if _prev_motion_state == "run" and _motion.state != "run":
		_hair_inertia_vel = clampf(_hair_inertia_vel + _facing_x * 4.5, -14.0, 14.0)
	_prev_facing_x = _facing_x
	_prev_dorsal = _motion.dorsal_mode
	_prev_motion_state = _motion.state
	if _turn_pivot_timer > 0.0 and delta > 0.0:
		_turn_pivot_timer = maxf(0.0, _turn_pivot_timer - delta)
	if delta > 0.0:
		var dt_s := minf(delta, 0.05)
		_hair_inertia_vel += (-38.0 * _hair_inertia_pos - 8.5 * _hair_inertia_vel) * dt_s
		_hair_inertia_pos = clampf(_hair_inertia_pos + _hair_inertia_vel * dt_s, -1.35, 1.35)
	if _park_spotlight_timer > 0.0 and delta > 0.0:
		_park_spotlight_timer = maxf(0.0, _park_spotlight_timer - delta)

	var pt_local := Vector3(0.5, 0.5, 0.0)
	var pt_col := env.get("amb_pt_col", Color("#7ce8ff")) as Color
	if flash_energy > 0.02:
		pt_local = Vector3(_sword_flash_uv.x, _sword_flash_uv.y, flash_energy)
		pt_col = _sword_flash_col
	else:
		var scr_side := signf(float(env.get("amb_pt_x", _actor_pos.x)) - _actor_pos.x)
		var flip_mul := -1.0 if _player_sprite.flip_h else 1.0
		pt_local = Vector3(clampf(0.5 + scr_side * flip_mul * 0.34, 0.12, 0.88), 0.74, float(env.get("amb_pt_energy", 0.0)))

	var is_idle := _motion.state == "idle"
	var idle_w := 1.0 if is_idle else 0.18
	if p_mat != null:
		p_mat.set_shader_parameter("env_tint", env["env_tint"])
		p_mat.set_shader_parameter("key_dir", env["key_dir"])
		p_mat.set_shader_parameter("rim_color", env["rim_color"])
		p_mat.set_shader_parameter("canopy_shade", env["canopy_shade"])
		p_mat.set_shader_parameter("bounce_color", env["bounce_color"])
		p_mat.set_shader_parameter("point_light_local", pt_local)
		p_mat.set_shader_parameter("point_light_color", pt_col)
		p_mat.set_shader_parameter("breath_time", _ambient_time)
		p_mat.set_shader_parameter("idle_weight", idle_w)
		p_mat.set_shader_parameter("wind_strength", env["wind_strength"])
		p_mat.set_shader_parameter("parallax_shift", _parallax_shift_cur)
		p_mat.set_shader_parameter("hair_inertia", _hair_inertia_pos)

	if is_instance_valid(_player_reflection) and _player_refl_mat != null:
		var base_refl := 0.22 if (_actor_pos.x >= 830.0 and _actor_pos.x <= 1730.0) else (0.18 if _actor_pos.distance_to(Vector2(420.0, 680.0)) < 260.0 else (0.11 if _actor_pos.x < 2280.0 else 0.05))
		var mood_mult := 1.75 if _weather_mood == "rain" else (1.35 if _weather_mood == "night" else (1.15 if _weather_mood == "sunset" else 1.0))
		_player_refl_mat.set_shader_parameter("ripple_time", _ambient_time)
		_player_refl_mat.set_shader_parameter("refl_alpha", clampf(base_refl * mood_mult, 0.05, 0.42))

	if is_instance_valid(_fg_parallax_draw):
		var sp_u := clampf(_park_spotlight_timer / maxf(0.05, _park_spotlight_dur), 0.0, 1.0)
		var scr_pos := Vector2((_actor_pos.x - _cam_x) * _scale_factor, (_actor_pos.y - 72.0) * _scale_factor)
		_fg_parallax_draw.cam_x = _cam_x
		_fg_parallax_draw.scale_f = _scale_factor
		_fg_parallax_draw.ambient_time = _ambient_time
		_fg_parallax_draw.weather_mood = _weather_mood
		_fg_parallax_draw.spotlight_u = sp_u
		_fg_parallax_draw.spotlight_pos = scr_pos
		_fg_parallax_draw.spotlight_col = _park_spotlight_col
		_fg_parallax_draw.queue_redraw()

	if is_instance_valid(_player_shadow):
		var s_off := env["sun_offset"] as Vector2
		if flash_energy > 0.05:
			s_off += Vector2(-_facing_x * 6.0 * flash_u, 1.5 * flash_u)
		_player_shadow.set_sun_cast(s_off, float(env["sun_rot"]), float(env["sun_alpha"]), 0.30)
		var p_sp := _compute_park_shadow_params(env, _actor_pos, s_off)
		_player_shadow.sync_silhouette(
			_player_sprite.texture,
			_player_visual_size,
			_player_sprite.flip_h,
			_player_foot_offset_y,
			0.0,
			p_sp["cast_vec"] as Vector2,
			float(p_sp["cast_op"]),
			float(p_sp["cont_op"]),
			p_sp["mul_rgb"] as Color,
			float(p_sp["softness"]),
			float(p_sp["canopy_occ"]),
			_ambient_time,
			float(env["wind_strength"])
		)

	_player_light_state = {
		"env_tint": env["env_tint"],
		"key_dir": env["key_dir"],
		"rim_color": env["rim_color"],
		"canopy_shade": env["canopy_shade"],
		"bounce_color": env["bounce_color"],
		"point_light_local": pt_local,
		"point_light_color": pt_col,
		"parallax_shift": _parallax_shift_cur,
		"sun_offset": env["sun_offset"],
	}


func _trigger_nearby_spar_spark(move_meta: Dictionary) -> void:
	if str(move_meta.get("arc_kind", "")) == "guard_ring":
		return
	var best_spec: Dictionary = {}
	var best_d := INTERACT_RANGE
	for spec: Dictionary in PARK_CAST:
		var npos: Vector2 = spec.get("pos", Vector2.ZERO) as Vector2
		var d := _actor_pos.distance_to(npos)
		if d < best_d:
			best_d = d
			best_spec = spec
	if best_spec.is_empty():
		return
	var hit_pt: Vector2 = (best_spec.get("pos", _actor_pos) as Vector2) + Vector2(0.0, -78.0)
	if is_instance_valid(_vfx_draw):
		_vfx_draw.spawn_hit_spark(hit_pt, move_meta.get("color", Color("#ffe082")) as Color)
	WuxiaUiSfx.play(self, "emote_sparkle", -8.0)
	set_status_toast("切磋试招 · 剑风拂过「%s」！" % str(best_spec.get("name", "")))


func _emit_duel(npc_id: String, duo_boss: bool) -> void:
	var cfg := build_duel_config(npc_id, duo_boss)
	if not cfg.is_empty():
		WuxiaUiSfx.play(self, "battle_start", -5.0)
		battle_requested.emit(cfg)


func launch_music_square_duel() -> void:
	var comps: Array = SandboxDirector.available_companions()
	var comp_meta: Dictionary = comps[_active_companion_idx % comps.size()] as Dictionary
	var comp_id := str(comp_meta.get("id", "tinglan"))
	var cfg := SandboxDirector.make_music_square_duel_config(comp_id)
	if not cfg.is_empty():
		cfg["park_weather_mood"] = _weather_mood
		WuxiaUiSfx.play(self, "battle_start", -5.0)
		battle_requested.emit(cfg)


func _toggle_roster() -> void:
	_roster_open = not _roster_open
	if is_instance_valid(_roster_overlay):
		_roster_overlay.visible = _roster_open
	WuxiaUiSfx.play(self, "ui_tick", -8.0)


func _cycle_companion() -> void:
	var comps: Array = SandboxDirector.available_companions()
	_active_companion_idx = (_active_companion_idx + 1) % comps.size()
	WuxiaUiSfx.play(self, "ui_tick", -8.0)
	_refresh_hud()


func _cycle_stage() -> void:
	var stages: Array = ScenicStage.STAGE_CATALOG
	_active_stage_idx = (_active_stage_idx + 1) % stages.size()
	WuxiaUiSfx.play(self, "ui_tick", -8.0)
	_refresh_hud()


func _jump_to_zone(zone_id: String) -> void:
	for z: Dictionary in ZONES:
		if str(z.get("id", "")) == zone_id:
			var pt := _clamp_walkable(Vector2(float(z.get("jump_x", 430.0)), float(z.get("jump_y", 775.0))))
			_actor_pos = pt
			_target_pos = pt
			_moving = false
			_pending_interact_id = ""
			_close_npc_dialog()
			WuxiaUiSfx.play(self, "ui_tick", -8.0)
			_apply_layout(true)
			_refresh_hud()
			return


func _npc_live_pos(nid: String, fallback: Vector2) -> Vector2:
	var st_v: Variant = _npc_stroll_state.get(nid, null)
	if st_v is Dictionary:
		return (st_v as Dictionary).get("cur_pos", fallback) as Vector2
	return fallback


func _init_companion_patrols() -> void:
	_npc_stroll_state.clear()
	var patrol_ids := ["tinglan", "xiaotang", "yunzhou", "chuxi", "hongying", "moxiaosheng", "xiaozhige", "ye_zhixian"]
	for i in patrol_ids.size():
		var nid: String = patrol_ids[i]
		if not CharacterMotion.has_character_locomotion_sheet(nid):
			continue
		var spec := _find_npc(nid)
		if spec.is_empty():
			continue
		var home_pos: Vector2 = spec.get("pos", Vector2(400.0, 760.0)) as Vector2
		var dir_init := -1.0 if (i % 2 == 1) else 1.0
		var idle_tex := _make_actor_texture(spec)
		var idle_sz: Vector2 = _npc_visual_sizes.get(nid, Vector2(110.0, float(spec.get("visual_h", 156.0)))) as Vector2
		_npc_stroll_state[nid] = {
			"home_pos": home_pos,
			"cur_pos": home_pos,
			"target_x": home_pos.x,
			"dir": dir_init,
			"next_sign": dir_init,
			"phase": "pause",
			"timer": 1.1 + float(i) * 0.65,
			"anim_t": 0.0,
			"visual_h": float(spec.get("visual_h", 156.0)),
			"idle_tex": idle_tex,
			"idle_size": idle_sz,
			"nat_f": float(spec.get("natural_facing", 1.0)),
			"home_facing": float(spec.get("facing", 1.0)),
		}


func _restore_patrol_idle(nid: String, st: Dictionary, face_toward_player: bool) -> void:
	var spr := _npc_sprites.get(nid, null) as TextureRect
	var idle_tex := st.get("idle_tex", null) as Texture2D
	var idle_sz: Vector2 = st.get("idle_size", Vector2(110.0, 156.0)) as Vector2
	if is_instance_valid(spr):
		if idle_tex != null and spr.texture != idle_tex:
			spr.texture = idle_tex
		spr.size = idle_sz
		var cur_pos: Vector2 = st.get("cur_pos", Vector2.ZERO) as Vector2
		var des_f := (1.0 if _actor_pos.x >= cur_pos.x else -1.0) if face_toward_player else float(st.get("home_facing", 1.0))
		var nat_f := float(st.get("nat_f", 1.0))
		spr.flip_h = (des_f * nat_f) < 0.0
	_npc_visual_sizes[nid] = idle_sz
	_npc_foot_offsets[nid] = 0.0
	st["phase"] = "pause"


func _step_companion_patrols(delta: float) -> void:
	if _npc_stroll_state.is_empty():
		return
	var dialog_nid := _selected_npc_id if (is_instance_valid(_interact_panel) and _interact_panel.visible) else ""
	for nid_v: Variant in _npc_stroll_state.keys():
		var nid := str(nid_v)
		var st: Dictionary = _npc_stroll_state[nid] as Dictionary
		var cur_pos: Vector2 = st.get("cur_pos", Vector2.ZERO) as Vector2
		var near_player := _actor_pos.distance_to(cur_pos) < 140.0
		var busy := (not visible) or _roster_open or (dialog_nid == nid) or (_avatar_npc_id == nid)
		if busy or near_player:
			if str(st.get("phase", "pause")) == "walk" or near_player:
				_restore_patrol_idle(nid, st, near_player)
				st["timer"] = maxf(float(st.get("timer", 1.5)), 2.2)
			continue
		var phase := str(st.get("phase", "pause"))
		if phase == "pause":
			var t_rem := float(st.get("timer", 0.0)) - delta
			if t_rem <= 0.0:
				var home_pos: Vector2 = st.get("home_pos", cur_pos) as Vector2
				var next_s := float(st.get("next_sign", 1.0))
				var cand_x := clampf(home_pos.x + next_s * 68.0, WALK_RECT.position.x + 24.0, WALK_RECT.end.x - 24.0)
				if absf(cand_x - cur_pos.x) < 18.0:
					next_s = -next_s
					cand_x = clampf(home_pos.x + next_s * 68.0, WALK_RECT.position.x + 24.0, WALK_RECT.end.x - 24.0)
				st["next_sign"] = -next_s
				st["target_x"] = cand_x
				st["dir"] = 1.0 if cand_x >= cur_pos.x else -1.0
				st["phase"] = "walk"
				st["anim_t"] = 0.0
			else:
				st["timer"] = t_rem
		elif phase == "walk":
			var dir := float(st.get("dir", 1.0))
			var target_x := float(st.get("target_x", cur_pos.x))
			var step_x := dir * 46.0 * delta
			var reached := (dir >= 0.0 and cur_pos.x + step_x >= target_x) or (dir < 0.0 and cur_pos.x + step_x <= target_x)
			if reached:
				cur_pos.x = target_x
				st["cur_pos"] = cur_pos
				_restore_patrol_idle(nid, st, false)
				st["timer"] = 3.2 + fmod(absf(cur_pos.x) * 0.037, 1.8)
			else:
				cur_pos.x += step_x
				st["cur_pos"] = cur_pos
				var anim_t := float(st.get("anim_t", 0.0)) + delta
				st["anim_t"] = anim_t
				var loco_path := str(CharacterMotion.COMPANION_LOCOMOTION_PATHS.get(nid, ""))
				var base_tex := _load_tex(loco_path)
				var spr := _npc_sprites.get(nid, null) as TextureRect
				if base_tex != null and is_instance_valid(spr):
					var l_s := CharacterMotion.authored_atlas_scale(base_tex)
					var fi := int(floor(anim_t * 7.5)) % 6
					var atl := AtlasTexture.new()
					atl.atlas = base_tex
					atl.region = Rect2(float(fi) * 256.0 * l_s, 0.0, 256.0 * l_s, 288.0 * l_s)
					spr.texture = atl
					var vh := float(st.get("visual_h", 156.0))
					var px_scale := vh / 236.0
					var s_sz := Vector2(256.0 * px_scale, 288.0 * px_scale)
					spr.size = s_sz
					spr.flip_h = dir < 0.0
					_npc_visual_sizes[nid] = s_sz
					_npc_foot_offsets[nid] = (288.0 - 276.0) * px_scale
			var holder := _npc_nodes.get(nid, null) as Control
			if is_instance_valid(holder):
				holder.position = cur_pos
				holder.z_index = int(cur_pos.y)


func _update_nearest_npc() -> void:
	var best_id := ""
	var best_d := INTERACT_RANGE
	for spec: Dictionary in PARK_CAST:
		var nid := str(spec.get("id", ""))
		var d := _actor_pos.distance_to(_npc_live_pos(nid, spec.get("pos", Vector2.ZERO) as Vector2))
		if d < best_d:
			best_d = d
			best_id = nid
	if best_id != _nearest_npc_id:
		_nearest_npc_id = best_id


func _zone_title_for_x(x: float) -> String:
	for z: Dictionary in ZONES:
		if x >= float(z.get("x_min", 0.0)) and x <= float(z.get("x_max", 3000.0)):
			return str(z.get("title", "世纪公园"))
	return "世纪公园"


func _refresh_hud() -> void:
	var comps: Array = SandboxDirector.available_companions()
	var stages: Array = ScenicStage.STAGE_CATALOG
	var comp_meta: Dictionary = comps[_active_companion_idx % comps.size()] as Dictionary
	var stage_meta: Dictionary = stages[_active_stage_idx % stages.size()] as Dictionary
	if is_instance_valid(_comp_btn):
		_comp_btn.text = "搭档：" + str(comp_meta.get("name", "沈听岚"))
	if is_instance_valid(_stage_btn):
		_stage_btn.text = "战场：" + str(stage_meta.get("name", "松崖"))
	if is_instance_valid(_zone_plaque_lbl):
		_zone_plaque_lbl.text = "世纪公园 · " + _zone_title_for_x(_actor_pos.x)
	if is_instance_valid(_status_lbl):
		if not _status_msg.is_empty():
			_status_lbl.text = _status_msg
		else:
			_status_lbl.text = "WASD / 点击漫步 · Shift 疾跑 · [J/K/L/U] 试招格挡 · [E] 交谈开战 · [M] 名册"
	if is_instance_valid(_avatar_reset_btn):
		_avatar_reset_btn.visible = not _avatar_npc_id.is_empty()


func _apply_layout(snap_cam: bool) -> void:
	var vp_sz := size
	if vp_sz.x < 10.0 or vp_sz.y < 10.0:
		return
	_scale_factor = maxf(vp_sz.y / WORLD_SIZE.y, vp_sz.x / WORLD_SIZE.x)
	var view_w_world := vp_sz.x / _scale_factor
	var desired_cam_x := clampf(_actor_pos.x - view_w_world * 0.5, 0.0, maxf(0.0, WORLD_SIZE.x - view_w_world))
	_cam_x = desired_cam_x if snap_cam else lerpf(_cam_x, desired_cam_x, 0.16)

	if is_instance_valid(_world_root):
		_world_root.scale = Vector2(_scale_factor, _scale_factor)
		_world_root.position = Vector2(-_cam_x * _scale_factor, 0.0)

	if is_instance_valid(_player_node):
		_player_node.position = _actor_pos
		_player_node.z_index = int(_actor_pos.y)
		var turn_p := clampf(1.0 - _turn_pivot_timer / 0.085, 0.0, 1.0) if _turn_pivot_timer > 0.0 else 0.0
		var pivot_x := lerpf(1.0, 0.85, sin(turn_p * PI)) if _turn_pivot_timer > 0.0 else 1.0
		var pivot_dip := 2.2 * sin(turn_p * PI) if _turn_pivot_timer > 0.0 else 0.0
		if is_instance_valid(_player_sprite):
			_player_sprite.position = Vector2(-_player_visual_size.x * 0.5, -_player_visual_size.y + 4.0 + _player_foot_offset_y + pivot_dip)
			_player_sprite.pivot_offset = Vector2(_player_visual_size.x * 0.5, _player_visual_size.y)
			_player_sprite.scale = Vector2(_player_scale_mod.x * pivot_x, _player_scale_mod.y)
			_player_sprite.rotation = _player_rot * _facing_x
			_player_sprite.flip_h = (_facing_x * _player_natural_facing) < 0.0
			var p_mat2 := _player_sprite.material as ShaderMaterial
			if p_mat2 != null:
				p_mat2.set_shader_parameter("flip_h", _player_sprite.flip_h)
		if is_instance_valid(_player_reflection):
			_player_reflection.size = Vector2(_player_visual_size.x, _player_visual_size.y * 0.48)
			_player_reflection.position = Vector2(-_player_visual_size.x * 0.5, -2.0 + _player_foot_offset_y)
			_player_reflection.flip_h = is_instance_valid(_player_sprite) and _player_sprite.flip_h
			_player_reflection.scale = Vector2(pivot_x, 1.0)
			_player_reflection.pivot_offset = Vector2(_player_visual_size.x * 0.5, 0.0)
		if is_instance_valid(_player_shadow):
			if _motion.state == "run":
				_player_shadow.scale = Vector2(1.06, 1.0)
			elif _motion.state == "attack" or _motion.state == "guard":
				_player_shadow.scale = Vector2(1.04, 1.0)
			else:
				_player_shadow.scale = Vector2.ONE

	var bubble_pos_map: Dictionary = {}
	for spec: Dictionary in PARK_CAST:
		var nid := str(spec.get("id", ""))
		var npos: Vector2 = _npc_live_pos(nid, spec.get("pos", Vector2.ZERO) as Vector2)
		var s_sz: Vector2 = _npc_visual_sizes.get(nid, Vector2(110.0, 156.0)) as Vector2
		var foot_off := float(_npc_foot_offsets.get(nid, 0.0))
		var spr := _npc_sprites.get(nid, null) as TextureRect
		if is_instance_valid(spr):
			var st_p: Variant = _npc_stroll_state.get(nid, null)
			var is_patrol_walk := (st_p is Dictionary) and str((st_p as Dictionary).get("phase", "pause")) == "walk"
			var idle_bob := 0.0 if is_patrol_walk else sin(_ambient_time * 1.9 + npos.x * 0.01) * 1.4
			var fl_rem := float(_npc_flourish_timers.get(nid, 0.0))
			var fl_sin := sin(clampf(1.0 - fl_rem / 0.54, 0.0, 1.0) * PI) if fl_rem > 0.0 else 0.0
			var fl_lift := -fl_sin * 4.2
			if not is_patrol_walk:
				var nat_f := float(spec.get("natural_facing", 1.0))
				var want_f := float(spec.get("facing", 1.0))
				if absf(_actor_pos.x - npos.x) > 10.0 and _actor_pos.distance_to(npos) <= 185.0:
					want_f = 1.0 if _actor_pos.x >= npos.x else -1.0
				var prev_f := float(_npc_prev_look_facing.get(nid, want_f))
				if not is_equal_approx(want_f, prev_f):
					_npc_prev_look_facing[nid] = want_f
					_npc_turn_timers[nid] = 0.065
				elif not _npc_prev_look_facing.has(nid):
					_npc_prev_look_facing[nid] = want_f
				spr.flip_h = (want_f * nat_f) < 0.0
			var nt_rem := float(_npc_turn_timers.get(nid, 0.0))
			var turn_sx := lerpf(1.0, 0.86, sin(clampf(1.0 - nt_rem / 0.065, 0.0, 1.0) * PI)) if nt_rem > 0.0 else 1.0
			spr.pivot_offset = Vector2(s_sz.x * 0.5, s_sz.y)
			spr.scale = Vector2(turn_sx * (1.0 + fl_sin * 0.03), 1.0 + fl_sin * 0.04)
			spr.rotation = (fl_sin * 0.035) if (nid in ["chuxi", "xihu_musician"]) else 0.0
			spr.position = Vector2(-s_sz.x * 0.5, -s_sz.y + 4.0 + foot_off + idle_bob + fl_lift)
			var sh_npc := _npc_shadows.get(nid, null) as _ParkEllipseShadow
			_apply_zone_volumetric_to_sprite(spr, sh_npc, npos, is_patrol_walk, foot_off, maxf(0.0, -fl_lift))
		var pb := _npc_pill_btns.get(nid, null) as Button
		if is_instance_valid(pb):
			var scr_x := (npos.x - _cam_x) * _scale_factor
			var scr_y := (npos.y - s_sz.y - 8.0) * _scale_factor
			var bw := maxf(54.0, pb.get_combined_minimum_size().x)
			var vis_ok := scr_x - bw * 0.5 >= 2.0 and scr_x + bw * 0.5 <= vp_sz.x - 2.0
			pb.visible = vis_ok
			if vis_ok:
				var py := maxf(70.0, scr_y - 22.0)
				pb.position = Vector2(scr_x - bw * 0.5, py)
				bubble_pos_map[nid] = Vector2(scr_x, py - 8.0)
				var is_near := (nid == _nearest_npc_id or nid == _selected_npc_id)
				pb.modulate = Color(1.06, 1.03, 0.92, 1.0) if is_near else Color(1.0, 1.0, 1.0, 0.92)

	if is_instance_valid(_ambient_bubbles_layer):
		var hide_b := _roster_open or (is_instance_valid(_interact_panel) and _interact_panel.visible)
		_ambient_bubbles_layer.sync_layout(bubble_pos_map, vp_sz, hide_b)

	for bspec: Dictionary in PARK_BEASTS:
		var bid := str(bspec.get("id", ""))
		var bpos: Vector2 = bspec.get("pos", Vector2.ZERO) as Vector2
		if bid == "park_rabbit":
			bpos.x += _park_rabbit_hop_x
		var bsz: Vector2 = _beast_visual_sizes.get(bid, Vector2(84.0, 84.0)) as Vector2
		var bspr := _beast_sprites.get(bid, null) as TextureRect
		if is_instance_valid(bspr):
			var motion_y := -absf(sin(_ambient_time * 3.1)) * (7.5 if absf(_park_rabbit_hop_x) > 1.0 else 5.0) if bid == "park_rabbit" else sin(_ambient_time * 2.2) * 1.6
			var bx_off := _park_rabbit_hop_x if bid == "park_rabbit" else 0.0
			bspr.position = Vector2(-bsz.x * 0.5 + bx_off, -bsz.y + 4.0 + motion_y)
			if bid == "park_snake":
				bspr.scale = Vector2(1.0 + sin(_ambient_time * 2.6) * 0.03, 1.0 - sin(_ambient_time * 2.6) * 0.03)
			var bsh_n := _beast_shadows.get(bid, null) as _ParkEllipseShadow
			if is_instance_valid(bsh_n):
				var bsw := float(bspec.get("shadow_w", 52.0))
				bsh_n.position = Vector2(-bsw * 0.5 + bx_off, -7.5)
				var b_env := _compute_park_environment_lighting(bpos)
				bsh_n.set_sun_cast(b_env["sun_offset"] as Vector2, float(b_env["sun_rot"]), float(b_env["sun_alpha"]), 0.28)
				var b_sp := _compute_park_shadow_params(b_env, bpos)
				bsh_n.sync_silhouette(
					bspr.texture,
					bsz,
					bspr.flip_h,
					0.0,
					maxf(0.0, -motion_y),
					b_sp["cast_vec"] as Vector2,
					float(b_sp["cast_op"]),
					float(b_sp["cont_op"]),
					b_sp["mul_rgb"] as Color,
					float(b_sp["softness"]),
					float(b_sp["canopy_occ"]),
					_ambient_time + bpos.x * 0.005,
					float(b_env["wind_strength"]) * 0.55
				)
		var bpb := _beast_pill_btns.get(bid, null) as Button
		if is_instance_valid(bpb):
			var bscr_x := (bpos.x - _cam_x) * _scale_factor
			var bscr_y := (bpos.y - bsz.y - 2.0) * _scale_factor
			var bbw := maxf(68.0, bpb.get_combined_minimum_size().x)
			var bbh := maxf(21.0, bpb.get_combined_minimum_size().y)
			var bvis := bscr_x - bbw * 0.5 >= 2.0 and bscr_x + bbw * 0.5 <= vp_sz.x - 2.0
			bpb.visible = bvis
			if bvis:
				var bpos_px := Vector2(bscr_x - bbw * 0.5, maxf(70.0, bscr_y - 14.0))
				for _pass in 3:
					var br := Rect2(bpos_px, Vector2(bbw, bbh))
					var hit_any := false
					for other_pb_v: Variant in _npc_pill_btns.values():
						var opb := other_pb_v as Button
						if is_instance_valid(opb) and opb.visible:
							var or_r := Rect2(opb.position, opb.size if opb.size.x > 4.0 else opb.get_combined_minimum_size())
							if br.intersects(or_r):
								bpos_px.y = maxf(70.0, or_r.position.y - bbh - 4.0)
								hit_any = true
								break
					if not hit_any:
						break
				bpb.position = bpos_px


class _ParkEllipseShadow extends "res://scripts/chapter1/roam_silhouette_shadow.gd":
	pass


class _CenturyParkAtmosphereDraw extends Control:
	var ambient_time: float = 0.0
	var weather_mood: String = "sunny"

	func _draw() -> void:
		var is_night := (weather_mood == "night")
		var is_sunset := (weather_mood == "sunset")
		var is_rain := (weather_mood == "rain")

		# 1. Multi-tier Music Fountain parabolic water arcs, pearl droplets & basin splash rings
		var fx := 420.0
		var fy := 565.0
		var arc_col := Color(1.0, 0.86, 0.58, 0.56) if is_sunset else (Color(0.56, 0.88, 1.0, 0.62) if is_night else Color(0.84, 0.96, 1.0, 0.58))
		for j in 9:
			var ang := -1.35 + float(j) * 0.3375
			var tier := 1.25 if (j % 2 == 0) else 0.92
			var jet_h := (40.0 + sin(ambient_time * 3.4 + float(j) * 0.85) * 14.0) * tier
			var end_pt := Vector2(fx + sin(ang) * 56.0 * tier, fy - jet_h * 0.55)
			var mid_pt := Vector2(fx + sin(ang) * 28.0 * tier, fy - jet_h)
			draw_line(Vector2(fx, fy), mid_pt, arc_col, 2.2)
			draw_line(mid_pt, end_pt, Color(arc_col.r, arc_col.g, arc_col.b, arc_col.a * 0.72), 1.8)
			draw_circle(mid_pt, 2.8, Color(0.95, 0.99, 1.0, 0.72))
			draw_circle(end_pt + Vector2(0.0, 38.0), 4.5 + fmod(ambient_time * 8.0 + float(j) * 2.0, 7.0), Color(arc_col.r, arc_col.g, arc_col.b, 0.18))

		# 2. Mirror Lake water shimmer bars + duck-boat V-wakes
		var shimmer_c := Color(1.0, 0.84, 0.44, 0.28) if is_sunset else (Color(0.62, 0.88, 1.0, 0.28) if is_night else Color(0.95, 0.99, 1.0, 0.24))
		for k in 14:
			var rx := 1020.0 + float((k * 173) % 760) + sin(ambient_time * 0.7 + float(k)) * 14.0
			var ry := 430.0 + float((k * 97) % 240)
			var rw := 26.0 + sin(ambient_time * 1.4 + float(k)) * 8.0
			draw_line(Vector2(rx - rw, ry), Vector2(rx + rw, ry), shimmer_c, 2.0)
		for boat_p: Vector2 in [Vector2(1525.0, 532.0), Vector2(1698.0, 550.0)]:
			for w_k in 3:
				var u := fmod(ambient_time * 0.55 + float(w_k) * 0.33, 1.0)
				var spread := 14.0 + u * 36.0
				var bx := boat_p.x + 18.0 + u * 44.0
				var wa := (1.0 - u) * 0.28
				draw_line(Vector2(boat_p.x + 8.0, boat_p.y + 4.0), Vector2(bx, boat_p.y + 4.0 - spread * 0.28), Color(0.92, 0.98, 1.0, wa), 1.6)
				draw_line(Vector2(boat_p.x + 8.0, boat_p.y + 4.0), Vector2(bx, boat_p.y + 4.0 + spread * 0.24), Color(0.92, 0.98, 1.0, wa), 1.6)

		# 3. Drifting golden ginkgo leaves on East Boulevard (x ~ 2150..2950)
		for g in 22:
			var gx := 2140.0 + fposmod(float(g) * 67.0 + ambient_time * (16.0 + float(g % 5) * 4.0), 820.0)
			var gy := 240.0 + fposmod(float(g) * 53.0 + ambient_time * (28.0 + float(g % 4) * 5.0), 610.0)
			var rot := ambient_time * 1.8 + float(g)
			var p1 := Vector2(gx, gy) + Vector2(cos(rot), sin(rot)) * 6.0
			var p2 := Vector2(gx, gy) - Vector2(cos(rot), sin(rot)) * 5.0
			draw_line(p1, p2, Color(0.96, 0.78, 0.22, 0.78 if not is_night else 0.45), 3.4)

		# 4. Mood-specific world atmosphere
		if is_rain:
			for r_i in 24:
				var cyc := fmod(ambient_time * 1.45 + float(r_i) * 0.19, 1.0)
				var rx2 := 160.0 + float((r_i * 193) % 2680)
				var ry2 := 690.0 + float((r_i * 61) % 160)
				draw_set_transform(Vector2(rx2, ry2), 0.0, Vector2(1.0, 0.36))
				draw_arc(Vector2.ZERO, 4.0 + cyc * 14.0, 0.0, TAU, 16, Color(0.84, 0.96, 1.0, (1.0 - cyc) * 0.34), 1.5, true)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif is_night:
			# Soft multi-layered warm glow anchored ONLY on actual painted streetlamps & ginkgo pavilion eaves
			var lamp_heads: Array[Vector2] = [
				Vector2(160.0, 530.0),
				Vector2(214.0, 495.0),
				Vector2(678.0, 620.0),
				Vector2(714.0, 515.0),
				Vector2(2740.0, 520.0),
			]
			for lh: Vector2 in lamp_heads:
				draw_circle(lh, 36.0, Color(1.0, 0.78, 0.34, 0.08))
				draw_circle(lh, 20.0, Color(1.0, 0.84, 0.44, 0.16))
				draw_circle(lh, 8.0, Color(1.0, 0.94, 0.68, 0.42))
				draw_set_transform(Vector2(lh.x, 738.0), 0.0, Vector2(1.0, 0.32))
				draw_circle(Vector2.ZERO, 130.0, Color(1.0, 0.74, 0.32, 0.055))
				draw_circle(Vector2.ZERO, 72.0, Color(1.0, 0.78, 0.38, 0.065))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			# Subtle Oriental Pearl & Lujiazui night skyline lights (soft concentric glow)
			for sky_p: Vector2 in [Vector2(1310.0, 148.0), Vector2(1310.0, 212.0), Vector2(1785.0, 118.0), Vector2(1690.0, 182.0), Vector2(1595.0, 224.0)]:
				var tw := 0.55 + 0.45 * sin(ambient_time * 2.2 + sky_p.x * 0.03)
				draw_circle(sky_p, 11.0, Color(1.0, 0.72, 0.38, 0.10 * tw))
				draw_circle(sky_p, 4.5, Color(1.0, 0.86, 0.56, 0.24 * tw))
			# Floating fireflies near Lake & Ginkgo
			for ff in 18:
				var ffx := 980.0 + fposmod(float(ff) * 119.0 + sin(ambient_time * 0.9 + float(ff)) * 42.0, 1940.0)
				var ffy := 560.0 + fposmod(float(ff) * 47.0 + cos(ambient_time * 1.2 + float(ff)) * 28.0, 250.0)
				var fa := 0.35 + 0.65 * (0.5 + 0.5 * sin(ambient_time * 2.8 + float(ff) * 1.7))
				draw_circle(Vector2(ffx, ffy), 3.0, Color(0.86, 1.0, 0.48, fa * 0.78))


class _ParkCombatVfxDraw extends Control:
	var _effects: Array[Dictionary] = []
	var _foliage: Array[Dictionary] = []

	func init_ground_foliage() -> void:
		_foliage.clear()
		var rng := RandomNumberGenerator.new()
		rng.seed = 20261213
		for i in 38:
			var gx := rng.randf_range(2180.0, 2940.0)
			var gy := rng.randf_range(700.0, 855.0)
			_foliage.append({
				"home": Vector2(gx, gy),
				"pos": Vector2(gx, gy),
				"z": 0.0,
				"vx": 0.0,
				"vy": 0.0,
				"vz": 0.0,
				"rot": rng.randf_range(0.0, TAU),
				"vrot": 0.0,
				"col": Color(0.95, 0.74, 0.16, 0.88) if (i % 3 != 0) else Color(0.99, 0.84, 0.28, 0.86),
				"r": rng.randf_range(4.2, 6.2),
			})
		for j in 14:
			var px := rng.randf_range(260.0, 1580.0)
			var py := rng.randf_range(710.0, 855.0)
			_foliage.append({
				"home": Vector2(px, py),
				"pos": Vector2(px, py),
				"z": 0.0,
				"vx": 0.0,
				"vy": 0.0,
				"vz": 0.0,
				"rot": rng.randf_range(0.0, TAU),
				"vrot": 0.0,
				"col": Color(0.98, 0.78, 0.84, 0.82),
				"r": rng.randf_range(3.6, 5.0),
			})

	func disturb_foliage(origin: Vector2, vel_dir: Vector2, radius: float, power: float) -> void:
		var r_sq := radius * radius
		var dir_n := vel_dir.normalized() if vel_dir.length_squared() > 0.01 else Vector2.RIGHT
		for i in _foliage.size():
			var lf: Dictionary = _foliage[i]
			var lp: Vector2 = lf["pos"] as Vector2
			var d_sq := lp.distance_squared_to(origin)
			if d_sq <= r_sq:
				var falloff := 1.0 - sqrt(d_sq) / maxf(1.0, radius)
				var kick_s := (55.0 + 95.0 * falloff) * power
				var out_d := (lp - origin).normalized() if d_sq > 4.0 else dir_n
				lf["vx"] = out_d.x * kick_s * 0.75 + dir_n.x * kick_s * 0.55 + float((i % 5) - 2) * 14.0
				lf["vy"] = out_d.y * kick_s * 0.35 + float((i % 3) - 1) * 9.0
				lf["vz"] = maxf(float(lf["vz"]), (72.0 + 78.0 * falloff) * power)
				lf["z"] = maxf(float(lf["z"]), 2.5)
				lf["vrot"] = (8.0 + float(i % 4) * 3.0) * (-1.0 if i % 2 == 0 else 1.0)

	func airborne_count() -> int:
		var cnt := 0
		for lf: Dictionary in _foliage:
			if float(lf.get("z", 0.0)) > 1.0:
				cnt += 1
		return cnt

	func spawn_dust(pos: Vector2, facing_x: float, strength: float = 1.0) -> void:
		for i in 2:
			_effects.append({
				"kind": "dust",
				"pos": pos + Vector2(-facing_x * (10.0 + float(i) * 8.0), -2.0 - float(i) * 3.0),
				"vel": Vector2(-facing_x * (22.0 + float(i) * 14.0), -18.0 - float(i) * 6.0),
				"r": (7.0 + float(i) * 3.0) * strength,
				"t": 0.0,
				"dur": 0.34,
				"col": Color(0.86, 0.82, 0.72, 0.48 * strength),
			})

	func spawn_move_vfx(center: Vector2, facing_x: float, arc_kind: String, col: Color) -> void:
		_effects.append({
			"kind": arc_kind,
			"pos": center,
			"facing": facing_x,
			"t": 0.0,
			"dur": 0.38 if arc_kind == "guard_ring" else 0.30,
			"col": col,
		})

	func spawn_hit_spark(pos: Vector2, col: Color) -> void:
		_effects.append({
			"kind": "spark",
			"pos": pos,
			"t": 0.0,
			"dur": 0.28,
			"col": col,
		})

	func step_vfx(delta: float) -> void:
		var dirty := false
		if not _effects.is_empty():
			var keep: Array[Dictionary] = []
			for fx: Dictionary in _effects:
				var t := float(fx.get("t", 0.0)) + delta
				if t < float(fx.get("dur", 0.3)):
					fx["t"] = t
					if fx.has("vel"):
						fx["pos"] = (fx["pos"] as Vector2) + (fx["vel"] as Vector2) * delta
					keep.append(fx)
			_effects = keep
			dirty = true
		for lf: Dictionary in _foliage:
			if float(lf["z"]) > 0.0 or float(lf["vz"]) > 0.0:
				var dt_l := minf(delta, 0.05)
				lf["vz"] = float(lf["vz"]) - 185.0 * dt_l
				lf["z"] = float(lf["z"]) + float(lf["vz"]) * dt_l
				var npos := (lf["pos"] as Vector2) + Vector2(float(lf["vx"]), float(lf["vy"])) * dt_l
				npos.x = clampf(npos.x, 120.0, 2960.0)
				npos.y = clampf(npos.y, 680.0, 868.0)
				lf["pos"] = npos
				lf["vx"] = float(lf["vx"]) * maxf(0.0, 1.0 - dt_l * 1.6)
				lf["vy"] = float(lf["vy"]) * maxf(0.0, 1.0 - dt_l * 1.6)
				lf["rot"] = float(lf["rot"]) + float(lf["vrot"]) * dt_l
				if float(lf["z"]) <= 0.0:
					lf["z"] = 0.0
					lf["vz"] = 0.0
					lf["vx"] = 0.0
					lf["vy"] = 0.0
					lf["vrot"] = 0.0
				dirty = true
		if dirty:
			queue_redraw()

	func _draw() -> void:
		for lf: Dictionary in _foliage:
			var gp: Vector2 = lf["pos"] as Vector2
			var az := float(lf["z"])
			var rot := float(lf["rot"])
			var rr := float(lf["r"])
			var lc: Color = lf["col"] as Color
			if az > 1.0:
				draw_circle(gp + Vector2(3.0, 1.5), rr * 0.55, Color(0.05, 0.07, 0.05, 0.24))
			var air_p := gp + Vector2(0.0, -az)
			var d1 := Vector2(cos(rot), sin(rot)) * rr
			var d2 := Vector2(-sin(rot), cos(rot)) * (rr * 0.45)
			draw_line(air_p - d1, air_p + d1, lc, 2.8)
			draw_line(air_p - d2, air_p + d2, lc.lightened(0.15), 1.8)
		for fx: Dictionary in _effects:
			var kind := str(fx.get("kind", ""))
			var p: Vector2 = fx.get("pos", Vector2.ZERO) as Vector2
			var t := float(fx.get("t", 0.0))
			var dur := maxf(0.05, float(fx.get("dur", 0.3)))
			var u := clampf(t / dur, 0.0, 1.0)
			var alpha := (1.0 - u) * (1.0 - u * 0.35)
			var col: Color = fx.get("col", Color.WHITE) as Color
			col.a *= alpha
			var f := float(fx.get("facing", 1.0))

			if kind == "dust":
				draw_circle(p, float(fx.get("r", 8.0)) * (1.0 + u * 0.8), col)
			elif kind == "slash_h" or kind == "slash_up" or kind == "slash_heavy":
				var r := 68.0 if kind == "slash_heavy" else 56.0
				var base_a := (-0.28 if kind == "slash_up" else 0.0)
				var a0 := base_a - 0.95 if f > 0.0 else PI - base_a - 0.95
				var a1 := base_a + 0.95 if f > 0.0 else PI - base_a + 0.95
				draw_arc(p + Vector2(f * 26.0, 0.0), r + u * 12.0, a0, a1, 18, col, 6.5 if kind == "slash_heavy" else 4.5, true)
				draw_arc(p + Vector2(f * 24.0, -4.0), r * 0.82 + u * 10.0, a0 + 0.2, a1 - 0.2, 14, Color(1.0, 0.99, 0.92, col.a * 0.85), 2.2, true)
			elif kind == "whirl":
				draw_arc(p + Vector2(f * 10.0, 4.0), 66.0 + u * 18.0, 0.0, TAU * 0.92, 28, col, 5.2, true)
				draw_arc(p + Vector2(f * 10.0, -4.0), 48.0 + u * 14.0, 0.6, TAU * 0.96, 24, Color(1.0, 0.98, 0.88, col.a * 0.82), 2.5, true)
			elif kind == "guard_ring":
				draw_arc(p + Vector2(f * 16.0, -4.0), 46.0 + u * 6.0, -1.25 if f > 0.0 else PI - 1.25, 1.25 if f > 0.0 else PI + 1.25, 20, col, 4.2, true)
			elif kind == "spark":
				var sr := 22.0 + u * 26.0
				for k in 6:
					var ang := float(k) * (TAU / 6.0) + u * 0.6
					draw_line(p + Vector2(cos(ang), sin(ang)) * (sr * 0.35), p + Vector2(cos(ang), sin(ang)) * sr, col, 2.8)
			elif kind == "opera_mask_flash":
				draw_arc(p, 20.0 + u * 28.0, 0.0, TAU, 24, Color(0.86, 0.22, 0.18, alpha * 0.86), 3.0, true)
				draw_arc(p, 12.0 + u * 20.0, 0.5, TAU * 0.85, 20, Color(0.18, 0.16, 0.22, alpha * 0.80), 2.2, true)
			elif kind == "lotus_petal":
				for lp_i in 3:
					var lpx := p.x + sin(u * 4.0 + float(lp_i) * 2.1) * 18.0 + float(lp_i - 1) * 10.0
					var lpy := p.y - 10.0 + u * 34.0 + float(lp_i) * 5.0
					draw_circle(Vector2(lpx, lpy), 4.2 * (1.0 - u * 0.3), Color(0.98, 0.68, 0.78, alpha * 0.84))
			elif kind == "jade_note":
				draw_arc(p + Vector2(0.0, -u * 26.0), 14.0 + u * 16.0, -0.9, 0.9, 14, Color(0.38, 0.90, 0.78, alpha * 0.84), 2.4, true)
				draw_arc(p + Vector2(0.0, -u * 32.0), 22.0 + u * 22.0, -0.7, 0.7, 14, Color(0.56, 0.95, 0.86, alpha * 0.62), 1.8, true)
			elif kind == "tea_steam":
				for ts_i in 3:
					var tsy := p.y - float(ts_i) * 9.0 - u * 26.0
					var tsx := p.x + sin(u * 5.0 + float(ts_i) * 1.6) * 7.0
					draw_circle(Vector2(tsx, tsy), 5.0 + u * 6.0, Color(0.95, 0.96, 0.92, alpha * 0.42))


class _CenturyParkForegroundDraw extends Control:
	var cam_x: float = 0.0
	var scale_f: float = 1.0
	var ambient_time: float = 0.0
	var weather_mood: String = "sunny"
	var spotlight_u: float = 0.0
	var spotlight_pos: Vector2 = Vector2(720.0, 740.0)
	var spotlight_col: Color = Color("#ffe082")

	func _draw() -> void:
		var vp := size
		if vp.x < 10.0 or vp.y < 10.0:
			return
		var fg_scroll := cam_x * 1.24 * scale_f

		# 1. Sunbeams (brighter & golden-amber across park in "sunset")
		var beam_mult := 2.2 if weather_mood == "sunset" else (0.15 if weather_mood in ["rain", "night"] else 1.0)
		var beam_col := Color(1.0, 0.78, 0.42) if weather_mood == "sunset" else Color(1.0, 0.92, 0.68)
		for b_i in 5:
			var bx := (1180.0 + float(b_i) * 420.0) * scale_f - fg_scroll * 0.92
			if bx > -260.0 and bx < vp.x + 260.0:
				var pts := PackedVector2Array([
					Vector2(bx, 0.0),
					Vector2(bx + 120.0, 0.0),
					Vector2(bx + 310.0, vp.y),
					Vector2(bx + 110.0, vp.y),
				])
				draw_polygon(pts, PackedColorArray([
					Color(beam_col.r, beam_col.g, beam_col.b, 0.052 * beam_mult),
					Color(beam_col.r, beam_col.g, beam_col.b, 0.028 * beam_mult),
					Color(beam_col.r, beam_col.g, beam_col.b, 0.0),
					Color(beam_col.r, beam_col.g, beam_col.b, 0.0),
				]))

		# 2. Painterly overhanging foreground willow leaf curtains over Mirror Lake (1.24x parallax)
		for w_i in 6:
			var wx := (1140.0 + float(w_i) * 124.0) * scale_f - fg_scroll
			if wx > -140.0 and wx < vp.x + 140.0:
				var sway := sin(ambient_time * 1.45 + float(w_i) * 0.9) * 11.0
				var base_y := 48.0 + float(w_i % 2) * 8.0
				var strand_len := 42.0 + float(w_i % 3) * 16.0
				for k in 5:
					var f := float(k) / 4.0
					var px := wx + sway * (f * f) + float((k % 2) * 2 - 1) * 4.5
					var py := base_y + f * strand_len
					var rad := lerpf(13.0, 5.5, f)
					var col := Color(0.32, 0.50, 0.24, lerpf(0.22, 0.14, f)) if (k % 2 == 0) else Color(0.46, 0.64, 0.30, lerpf(0.20, 0.12, f))
					draw_circle(Vector2(px, py), rad, col)

		# 3. Painterly golden ginkgo boughs & out-of-focus close-up drifting leaves on East Boulevard
		for g_i in 7:
			var gx := (2660.0 + float(g_i) * 105.0) * scale_f - fg_scroll
			if gx > -160.0 and gx < vp.x + 160.0:
				var g_sway := cos(ambient_time * 1.65 + float(g_i)) * 9.0
				var gy := 54.0 + float(g_i % 3) * 12.0
				draw_circle(Vector2(gx + g_sway, gy), 22.0 + float(g_i % 3) * 5.0, Color(0.92, 0.70, 0.14, 0.20))
				draw_circle(Vector2(gx + g_sway + 16.0, gy + 12.0), 15.0, Color(0.99, 0.84, 0.28, 0.18))
				draw_circle(Vector2(gx + g_sway - 12.0, gy + 10.0), 14.0, Color(0.84, 0.62, 0.12, 0.16))
		for dl in 6:
			var lx := fposmod(float(dl) * 290.0 + ambient_time * 36.0 - cam_x * 0.28, vp.x + 160.0) - 80.0
			var ly := fposmod(float(dl) * 155.0 + ambient_time * 42.0, vp.y * 0.86) + 60.0
			var lrot := ambient_time * 2.2 + float(dl)
			var d := Vector2(cos(lrot), sin(lrot)) * 9.5
			draw_line(Vector2(lx, ly) - d, Vector2(lx, ly) + d, Color(0.98, 0.78, 0.20, 0.42), 4.2)

		# 4. Translucent fountain spray mist rising near Fountain zone
		var f_scr_x := 420.0 * scale_f - cam_x * scale_f
		if f_scr_x > -240.0 and f_scr_x < vp.x + 240.0:
			for m_i in 5:
				var mp := fposmod(ambient_time * 0.45 + float(m_i) * 0.2, 1.0)
				var mx := f_scr_x + sin(ambient_time * 1.4 + float(m_i) * 1.7) * 58.0
				var my := (670.0 - mp * 110.0) * scale_f
				draw_circle(Vector2(mx, my), 18.0 + mp * 24.0, Color(0.84, 0.97, 1.0, (1.0 - mp) * 0.14))

		# 5. Weather atmospheric overlay (slanted misty rain streaks or night moon haze)
		if weather_mood == "rain":
			for rn in 58:
				var rx := fposmod(float(rn) * 149.0 - ambient_time * 210.0 - cam_x * 0.4, vp.x + 120.0) - 60.0
				var ry := fposmod(float(rn) * 89.0 + ambient_time * 680.0, vp.y + 120.0) - 60.0
				draw_line(Vector2(rx, ry), Vector2(rx - 14.0, ry + 42.0), Color(0.86, 0.95, 1.0, 0.34), 1.4)
		elif weather_mood == "night":
			draw_rect(Rect2(Vector2.ZERO, vp), Color(0.05, 0.09, 0.18, 0.14), true)
		elif weather_mood == "sunset":
			draw_rect(Rect2(Vector2.ZERO, vp), Color(1.0, 0.72, 0.36, 0.06), true)

		# 6. Scheme H: Theatrical spotlight vignette during finisher slash
		if spotlight_u > 0.01:
			draw_rect(Rect2(Vector2.ZERO, vp), Color(0.05, 0.08, 0.14, spotlight_u * 0.16), true)
			draw_circle(spotlight_pos, 168.0, Color(spotlight_col.r, spotlight_col.g, spotlight_col.b, spotlight_u * 0.11))
			draw_arc(spotlight_pos, 168.0, 0.0, TAU, 36, Color(spotlight_col.r, spotlight_col.g, spotlight_col.b, spotlight_u * 0.28), 2.5, true)


class _ParkAmbientBubblesDraw extends Control:
	var _bubbles: Array[Dictionary] = []
	var _positions: Dictionary = {}
	var _vp_size: Vector2 = Vector2(1440.0, 900.0)
	var _hidden: bool = false

	func add_bubble(npc_id: String, text: String) -> bool:
		if npc_id.is_empty() or text.is_empty():
			return false
		var kept: Array[Dictionary] = []
		for b: Dictionary in _bubbles:
			if str(b.get("npc_id", "")) != npc_id:
				kept.append(b)
		if kept.size() >= 2:
			kept.pop_front()
		kept.append({"npc_id": npc_id, "text": text, "t": 0.0, "dur": 3.8})
		_bubbles = kept
		queue_redraw()
		return true

	func bubble_count() -> int:
		return _bubbles.size()

	func step_bubbles(delta: float) -> void:
		if _bubbles.is_empty():
			return
		var kept: Array[Dictionary] = []
		for b: Dictionary in _bubbles:
			var t := float(b.get("t", 0.0)) + delta
			if t < float(b.get("dur", 3.8)):
				b["t"] = t
				kept.append(b)
		_bubbles = kept
		queue_redraw()

	func sync_layout(pos_map: Dictionary, vp_sz: Vector2, hide_all: bool) -> void:
		_positions = pos_map
		_vp_size = vp_sz
		_hidden = hide_all
		if not _bubbles.is_empty():
			queue_redraw()

	func _draw() -> void:
		if _hidden or _bubbles.is_empty():
			return
		var font := get_theme_default_font()
		for b: Dictionary in _bubbles:
			var nid := str(b.get("npc_id", ""))
			if not _positions.has(nid):
				continue
			var anchor := _positions[nid] as Vector2
			if anchor.x < -80.0 or anchor.x > _vp_size.x + 80.0:
				continue
			var t := float(b.get("t", 0.0))
			var dur := float(b.get("dur", 3.8))
			var alpha := clampf(t / 0.32, 0.0, 1.0) * clampf((dur - t) / 0.55, 0.0, 1.0)
			if alpha <= 0.02:
				continue
			var txt := str(b.get("text", ""))
			var tsz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
			var bw := tsz.x + 18.0
			var bh := 24.0
			var bx := clampf(anchor.x - bw * 0.5, 16.0, maxf(16.0, _vp_size.x - bw - 16.0))
			var by := maxf(72.0, anchor.y - bh)
			var rect := Rect2(bx, by, bw, bh)
			draw_rect(rect, Color(0.98, 0.96, 0.92, 0.92 * alpha))
			draw_rect(rect, Color(0.76, 0.58, 0.24, 0.85 * alpha), false, 1.2)
			var tx := clampf(anchor.x, bx + 10.0, bx + bw - 10.0)
			draw_colored_polygon(PackedVector2Array([
				Vector2(tx - 5.0, by + bh),
				Vector2(tx + 5.0, by + bh),
				Vector2(tx, by + bh + 6.0),
			]), Color(0.98, 0.96, 0.92, 0.92 * alpha))
			draw_string(font, Vector2(bx + 9.0, by + 16.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.12, 0.14, 0.13, alpha))

