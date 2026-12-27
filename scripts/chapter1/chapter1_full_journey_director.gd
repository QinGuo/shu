extends RefCounted
class_name Chapter1FullJourneyDirector

## 《蜀道侠客行 · 完整江湖篇》七章剧情主线编导：
## 将「蜀山拜师 → 山门试锋 → 问天出山 → 成都行旅与战斗 → 杭州西湖与战斗 → 苍玄终战 → 围炉多结局」
## 串联为可从零完整通关的一体化武侠主线，并保持现有自由模式与四幕切片完全兼容。

const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const WestLakeTenViews := preload("res://scripts/chapter1/westlake_ten_views_director.gd")
const ChengduBashuViews := preload("res://scripts/chapter1/chengdu_bashu_views_director.gd")
const RomanceStateCls := preload("res://scripts/chapter1/shu_romance_state.gd")
const ChapterLoaderCls := preload("res://scripts/chapter1/shu_chapter_loader.gd")

const CHAPTERS: Array[Dictionary] = [
	{"id": "ch1_init", "num": "一", "title": "蜀山拜师", "short": "山门入道 · 师父授剑"},
	{"id": "ch2_shushan", "num": "二", "title": "山门试锋", "short": "听雨习剑 · 松院 2v2"},
	{"id": "ch3_wentian", "num": "三", "title": "问天出山", "short": "破剑罡 · 辞别山门"},
	{"id": "ch4_chengdu", "num": "四", "title": "锦官行旅", "short": "成都游历 · 护船与陆沉舟"},
	{"id": "ch5_hangzhou", "num": "五", "title": "临安寻剑", "short": "杭州西湖 · 断桥与谢清秋"},
	{"id": "ch6_finale", "num": "六", "title": "苍玄终战", "short": "江南古坛 · 二阶段剑灵"},
	{"id": "ch7_epilogue", "num": "七", "title": "剑心归真", "short": "围炉茶话 · 多结局画卷"},
]

const TEN_CHAPTERS: Array[Dictionary] = [
	{"id": "ch0_teahouse", "num": "零", "title": "溪畔夜雨", "short": "茶寮初逢 · 初心破围"},
	{"id": "ch1_init", "num": "一", "title": "蜀山拜师", "short": "山门入道 · 师父授剑"},
	{"id": "ch2_shushan", "num": "二", "title": "山门试锋", "short": "松院 2v2 · 青石封坊"},
	{"id": "ch3_wentian", "num": "三", "title": "问天出山", "short": "破剑罡 · 辞别出蜀"},
	{"id": "ch4_chengdu", "num": "四", "title": "锦官行旅", "short": "护船救药 · 战陆沉舟"},
	{"id": "ch5_hangzhou", "num": "五", "title": "临安寻剑", "short": "孤山断桥 · 战谢清秋"},
	{"id": "ch6_finale", "num": "六", "title": "苍玄古坛", "short": "古坛二段 · 火塘交心"},
	{"id": "ch7_tianheng", "num": "七", "title": "天衡绝顶", "short": "绝顶问心 · 承诺或分途"},
	{"id": "ch8_northpass", "num": "八", "title": "雁门北关", "short": "水门迎战 · 破晓还图"},
	{"id": "ch9_return", "num": "九", "title": "剑心归真", "short": "新钟迎春 · 江湖判词"},
]

const STORY_SCENES: Dictionary = {
	"story_shushan_initiation": {
		"chapter": "序幕 · 拜入蜀山",
		"title": "蜀山山门 · 拜师入道",
		"backdrop": "res://assets/art/courtyard/mountain-gate-v1.png",
		"cg_path": "res://assets/art/ending_cgs/cg_story_baishi.webp",
		"allow_skip": false,
		"beats": [
			{
				"speaker": "叶知闲",
				"npc_id": "mentor",
				"hero_expr": "neutral",
				"npc_expr": "serious",
				"npc_emote": "sparkle",
				"text": "晨雾散尽，蜀山山门青石阶前松风微动。掌门叶知闲含笑点头：「江砚秋，自今日起你正式入我蜀山门墙，授你青松木剑一柄。」",
			},
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "大师姐沈听岚提剑上前含笑示意：「往后晨课练剑、闯阵破敌，若需护翼合击，随时唤我同阵。」",
			},
			{
				"speaker": "唐小棠 · 顾云舟",
				"npc_id": "xiaotang",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "music",
				"text": "唐小棠晃着青囊药箱笑闹，顾云舟轻摇折扇在旁附和：「山门六艺茶会、药谷山泉，还有川蜀成都与江南杭州的传闻，正等你一一游历！」",
			},
			{
				"speaker": "叶知闲",
				"npc_id": "mentor",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "qi",
				"text": "叶知闲温声问道：「拜师入门之际，须立下第一道剑心志向。少侠且择定今日习武路数，日后出蜀入江湖便以此为基！」",
			},
		],
		"choices": [
			{
				"label": "蜀道镖局出身 · 硬挡立誓「护人」，专攻沉劲重剑（剑术 +3 · 钱文 +60 · 命格「拳掌名师」）",
				"talent": "talent_boji",
				"stats": {"sword": 3, "silver": 60, "mood": 12},
				"flags": {
					"journey_initiated": true,
					"mentor_lesson_heard": true,
					"rm_active": true,
					"rm_origin_escort": true,
					"rm_origin_scribe": false,
					"rm_origin_herb": false,
					"rm_break_evade": false,
					"rm_break_wit": false,
					"rm_oath_hypocrisy": false,
					"rm_oath_middle": false,
					"rm_oath_force": false,
				},
				"finish_msg": "拜入蜀山门墙！习得「拳掌名师」（随身旧物：粗布缠手护腕），剑术 +3、钱文 +60、回春草露 +1。",
			},
			{
				"label": "山脚茶坊出身 · 硬挡立誓「护人」，愿守同门护阵情义（修为 +3 · 同门情义 +10 · 命格「侠义热心」）",
				"talent": "talent_jixia",
				"stats": {"cultivation": 3, "affinity_tinglan": 10, "affinity_xiaotang": 10, "affinity_yunzhou": 10, "silver": 60, "mood": 12},
				"flags": {
					"journey_initiated": true,
					"mentor_lesson_heard": true,
					"rm_active": true,
					"rm_origin_escort": false,
					"rm_origin_scribe": false,
					"rm_origin_herb": false,
					"rm_break_evade": false,
					"rm_break_wit": false,
					"rm_oath_hypocrisy": false,
					"rm_oath_middle": false,
					"rm_oath_force": false,
				},
				"finish_msg": "拜入蜀山门墙！习得「侠义热心」（随身旧物：旧粗瓷茶盏），修为 +3、同门情义 +10、钱文 +60。",
			},
			{
				"label": "寒窗抄书出身 · 巧解立誓「破伪」，愿游九州博学通脉（感悟 +3 · 钱文 +100 · 命格「武学通才」）",
				"talent": "talent_wuxue",
				"stats": {"understanding": 3, "silver": 100, "mood": 12},
				"flags": {
					"journey_initiated": true,
					"mentor_lesson_heard": true,
					"rm_active": true,
					"rm_origin_escort": false,
					"rm_origin_scribe": true,
					"rm_origin_herb": false,
					"rm_break_evade": false,
					"rm_break_wit": true,
					"rm_oath_hypocrisy": true,
					"rm_oath_middle": false,
					"rm_oath_force": false,
				},
				"finish_msg": "拜入蜀山门墙！习得「武学通才」（随身旧物：半卷残墨册），感悟 +3、钱文 +100、回春草露 +1。",
			},
			{
				"label": "川西采药客出身 · 巧身立誓「争强」，只信手快胜弱（剑术 +2 · 修为 +1 · 蒙尘 +10 · 命格「身轻如燕」）",
				"talent": "talent_qinggong",
				"stats": {"sword": 2, "cultivation": 1, "silver": 60, "mood": 12},
				"flags": {
					"journey_initiated": true,
					"mentor_lesson_heard": true,
					"rm_active": true,
					"rm_origin_escort": false,
					"rm_origin_scribe": false,
					"rm_origin_herb": true,
					"rm_break_evade": true,
					"rm_break_wit": false,
					"rm_oath_hypocrisy": false,
					"rm_oath_middle": false,
					"rm_oath_force": true,
				},
				"finish_msg": "拜入蜀山门墙！习得「身轻如燕」（随身旧物：麻绳轻履 · 蒙尘 +10），剑术 +2、修为 +1、钱文 +60。",
			},
		],
	},
	"story_shushan_after_courtyard": {
		"chapter": "第二章 · 山门试锋",
		"title": "松院胜出 · 问天坛启",
		"backdrop": "res://assets/art/stroll_scenes/stroll_pine_cliff.webp",
		"cg_path": "res://assets/art/ending_cgs/cg_story_qiutai.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "松院收剑入鞘，沈听岚赞许点头：「师父看了咱们这一场，说你已够格登问天剑坛一试真锋。」",
			},
			{
				"speaker": "叶知闲",
				"npc_id": "mentor",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "叶知闲望向山顶古坛：「问天剑灵护体剑罡厚重，记得善用「破绽」重招与坛边剑石破阵！按 [K] 整备妥当后便登坛吧。」",
			},
		],
		"choices": [
			{
				"label": "问明听岚慢半寸真相、不催她改快（听岚情义 +6 · 感悟 +1 · 钱文 +60）",
				"stats": {"affinity_tinglan": 6, "understanding": 1, "silver": 60, "mood": 10},
				"flags": {"rm_active": true, "rm_l2_a": false},
				"finish_msg": "问明「慢半寸」缘由，与听岚更增信任；感悟 +1 · 钱文 +60，问天剑坛试炼已开。",
			},
			{
				"label": "顺手递药却未多问、只催她加紧练势（剑术 +1 · 感悟 +1 · 钱文 +60）",
				"stats": {"sword": 1, "understanding": 1, "silver": 60, "mood": 10},
				"flags": {"rm_active": true, "rm_l2_a": true},
				"finish_msg": "松院试锋传闻传遍山门！剑术 +1 · 感悟 +1 · 钱文 +60，问天剑坛试炼已开。",
			},
		],
	},
	"story_depart_shushan": {
		"chapter": "第三章 · 问天出山",
		"title": "问天破罡 · 领路引出蜀",
		"backdrop": "res://assets/art/stroll_scenes/stroll_corridor.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "叶知闲",
				"npc_id": "mentor",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "问天古剑灵鸣钟收势，叶知闲将一枚竹简路引与青囊行装交到你手中：「连玄霄剑罡都能破开，蜀山已留不住你，该下山看万里江河了。」",
			},
			{
				"speaker": "唐小棠 · 顾云舟",
				"npc_id": "yunzhou",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "顾云舟指向西南与东南渡口：「第一站先入川蜀成都万里桥访五十四坊、接战西川刀主陆沉舟；再东渡临安杭州西湖，会一会听剑楼主谢清秋！」",
			},
			{
				"speaker": "叶知闲",
				"npc_id": "mentor",
				"hero_expr": "serious",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"text": "临行前叶知闲眉心微凝，多嘱一句：「近闻川西有名唤『残戏客』的紫墨戏子专掀名宿旧账，天衡盟亦在暗中推行禁武令。下山后若遇紫袖白瓷面人或玄铁重剑客，万事须留三分清醒。」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "tinglan",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "qi",
				"text": "盘缠一百二十文与药散已备齐！辞别山门踏上官道——前方便是烟火锦官成都城！",
			},
		],
		"finish_label": "★ 辞别师门 · 启程前往成都城 ▶",
		"finish_stats": {"silver": 120, "mood": 15},
		"finish_flags": {"journey_departed_shushan": true},
		"finish_msg": "已领师门路引出蜀！盘缠 +120 钱文，正式前往成都锦官城。",
	},
	"story_arrive_chengdu": {
		"chapter": "第四章 · 锦官行旅",
		"title": "初入成都 · 万里桥烟火",
		"backdrop": "res://assets/art/stroll_scenes/stroll_market_street.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "余观涛",
				"npc_id": "guantao",
				"hero_expr": "surprised",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "万里桥江风扑面，蜀锦染坊织机声阵阵。师叔余观涛正站在桥畔茶摊旁含笑迎候：「锦官五十四坊百余街坊见闻各异，别错过右上「★ 城中偶遇」与「行商铺面」！」",
			},
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "proud",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "城内共有两场紧要实战：「万里桥夜雨护船」与「川蜀武林会 · 战陆沉舟」。待你游历整备妥当，下方主线战牌随时可点战！",
			},
			{
				"speaker": "祝红缨（暗巷传闻）",
				"npc_id": "hongying",
				"hero_expr": "thoughtful",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "锦里古戏台柱上新钉着一封绯红戏本，落款「残戏客·莫笑生」；而醉仙居那位爱财泼辣的祝掌柜，深夜却悄悄将大笔银钱寄往蜀南边陲孤村。",
			},
		],
		"finish_label": "★ 步入成都长卷 · 开始游历与战斗 ▶",
		"finish_stats": {"mood": 8},
		"finish_flags": {"journey_chengdu_arrived": true, "chengdu_visited": true, "journey_in_chengdu": true},
		"finish_msg": "已抵达成都城！可自由逛坊市、点「★ 城中偶遇」或从左下主线战牌开战。",
	},
	"story_arrive_hangzhou": {
		"chapter": "第五章 · 临安寻剑",
		"title": "东渡临安 · 西湖烟雨桥",
		"backdrop": "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "顾云舟",
				"npc_id": "yunzhou",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "钱塘江潮声渐近，孤山冷梅与苏堤春柳映入眼帘。顾云舟指向西湖长卷：「成都带回的线索可在杭州孤山接续《双城锦书案》，龙井与虎跑名器也藏在城中偶遇里！」",
			},
			{
				"speaker": "顾云舟",
				"npc_id": "yunzhou",
				"hero_expr": "proud",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "临安有两场大战：「断桥烟柳 · 西湖试剑」与「听剑楼 · 谢清秋十招约战」。破此二战，江南苍玄古剑坛便会在前方开启！",
			},
			{
				"speaker": "林楚汐（听雨阁檐下）",
				"npc_id": "chuxi",
				"hero_expr": "thoughtful",
				"npc_expr": "shy",
				"npc_emote": "drop",
				"text": "听闻近来各路暗探齐聚西湖搜寻《天心剑谱》秘卷；断桥细雨中那位怯生生的抄书姑娘林楚汐，手里那柄旧油纸伞的伞柄却沉重得异乎寻常……",
			},
		],
		"finish_label": "★ 步入杭州长卷 · 游历西湖并约战 ▶",
		"finish_stats": {"silver": 80, "mood": 8},
		"finish_flags": {"journey_hangzhou_arrived": true, "hangzhou_visited": true},
		"finish_msg": "已抵达杭州临安城！川蜀盘缠补给 +80 钱文，西湖试剑与名宿约战已就绪。",
	},
	"story_before_finale": {
		"chapter": "第六章 · 苍玄终战",
		"title": "江南山顶 · 苍玄古剑坛",
		"backdrop": "res://assets/art/stroll_scenes/stroll_pine_cliff.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "沈听岚 · 顾云舟",
				"npc_id": "tinglan",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "踏过成都万里桥与杭州听剑楼，你我三人终于站上苍玄古剑坛云海石坪。古碑震响，二阶段苍玄剑灵已现真身！",
			},
			{
				"speaker": "唐小棠",
				"npc_id": "xiaotang",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "剑坛双石与你携来的双城名器神兵隐隐共鸣——「师兄，破开二阶段剑罡，咱们这一趟完整江湖便算完全立名了！」",
			},
		],
		"finish_label": "★ 执剑登坛 · 迎战苍玄剑灵！",
		"finish_stats": {"mood": 12},
		"finish_flags": {},
		"finish_msg": "苍玄古剑坛决战开启！善用双城名器与同门合击破除二阶段剑罡。",
	},
	"story_journey_epilogue": {
		"chapter": "终章 · 剑心归真",
		"title": "万里归帆 · 蜀山围炉夜话",
		"backdrop": "res://assets/art/stroll_scenes/stroll_corridor.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "叶知闲",
				"npc_id": "mentor",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "苍玄古剑坛灵光收尽，叶知闲站在听雨廊灯影下笑迎众人：「从蜀山拜师起步，经成都万里桥至杭州西湖再破苍玄古坛——你已真正独当一面。」",
			},
			{
				"speaker": "沈听岚 · 唐小棠 · 顾云舟",
				"npc_id": "tinglan",
				"hero_expr": "happy",
				"npc_expr": "shy",
				"npc_emote": "heart",
				"text": "同门四人围坐夜茶炉边：成都织坊茶碗、杭州孤山梅枝与山门木剑摆满石案。「来！看看这一趟为你立下了哪几卷江湖归宿！」",
			},
		],
		"finish_label": "★ 展开围炉夜话与多结局画卷 ▶",
		"finish_stats": {"mood": 25},
		"finish_flags": {"journey_completed": true},
		"finish_msg": "★ 《蜀道侠客行 · 完整江湖篇》七章圆满通关！",
	},
	"story_ch2_chengdu_pre": {
		"chapter": "第四章 · 锦官武林会",
		"title": "万里桥交锋 · 西川刀主陆沉舟",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_wanli.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "陆沉舟",
				"npc_id": "lu_chenzhou",
				"hero_expr": "proud",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "锦江晚雨敲打花岗石栏，陆沉舟横刀立在桥心大笑：「听说蜀山弟子剑法轻灵，今日先接住我三记厚背重刀，看看谁配做川蜀武林会头名！」",
			},
			{
				"speaker": "苏阿禾",
				"npc_id": "su_ahe",
				"hero_expr": "serious",
				"npc_expr": "worried",
				"npc_emote": "sweat",
				"text": "桥畔药铺门前，苏阿禾提着湿透的药箱急声提醒：「万里桥渡口刚截下一批受潮干姜，夹带川西官铁的人手就混在比武台周围。」",
			},
			{
				"speaker": "罗松年",
				"npc_id": "luo_songnian",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "罗松年磕了磕铜烟杆接话：「老夫闻出船底松香混了军营火油味——今日锦官比武台，只怕有人故意逼陆沉舟硬试蜀山剑骨。」",
			},
			{
				"speaker": "锦江神射手",
				"npc_id": "jinjiang_archer",
				"hero_expr": "serious",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"text": "石栏后传来弓弦轻响，锦江神射手搭箭笑道：「少废话！我在三步外给你留了风声，接得住我与陆刀主的远近夹击再谈江湖旧账！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "lu_chenzhou",
				"hero_expr": "proud",
				"npc_expr": "serious",
				"npc_emote": "sparkle",
				"text": "江砚秋按剑缓步登桥：「既赴锦官比武台，便请前辈与神射手指教——渡口之疑与台上一战，晚辈一并接着！」",
			},
		],
		"choices": [
			{
				"label": "★ 放行药船、替祝红缨担下偏仓夜查，再战陆沉舟（红缨情义 +8 · 心情 +6） ▶",
				"stats": {"affinity_hongying": 8, "mood": 6},
				"flags": {"rm_active": true, "rm_h4_seal": false, "ch2_chengdu_pre_done": true},
				"next_action": "story_ch4_lu_arena_prep",
				"finish_msg": "放行药船并接过偏仓夜账，先定登台方略再战陆沉舟！",
			},
			{
				"label": "冷心落锁、强封万里桥码头再登比武台（剑术 +2 · 蒙尘 +25 · 红缨裂痕）",
				"stats": {"sword": 2},
				"flags": {"rm_active": true, "rm_h4_seal": true, "ch2_chengdu_pre_done": true},
				"next_action": "story_ch4_lu_arena_prep",
				"finish_msg": "强封万里桥码头（蒙尘 +25），先定登台方略再登锦官比武台！",
			},
		],
	},
	"story_ch2_chengdu_post": {
		"chapter": "第四章 · 锦官胜出",
		"title": "断水斩浪 · 刀剑相赠",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_wanli.webp",
		"allow_skip": true,
		"arena_replies": {
			"stone_break": "陆沉舟收刀朗笑：「第{beat}拍那一剑直取观台玄铁暗锁，既破我刀罡又断暗桩夹制！这路「断水斩浪刀」残卷便托付给你了。」",
			"break": "陆沉舟收刀赞叹：「第{beat}拍正面破开重刀蓄势，干脆利落！这路「断水斩浪刀」残卷便托付给你了。」",
			"dodge": "陆沉舟收刀大笑：「第{beat}拍侧步让刀不贪半步，蜀山步法果然稳健！这路「断水斩浪刀」残卷便托付给你了。」",
			"guard": "陆沉舟收刀颔首：「第{beat}拍与同门并肩稳接重刀，有骨气有义气！这路「断水斩浪刀」残卷便托付给你了。」",
			"stone": "陆沉舟拱手赞道：「第{beat}拍先斩玄铁暗锁拆局，眼力不在刀锋之下！这路「断水斩浪刀」残卷便托付给你了。」",
			"friendly_fire": "陆沉舟大笑收刀：「第{beat}拍借势反制刀箭夹击，好胆色！这路「断水斩浪刀」残卷便托付给你了。」",
			"hit": "陆沉舟将厚背重刀收入鞘中：「第{beat}拍硬接我西川重刀稳住阵脚！这路「断水斩浪刀」残卷便托付给你了。」",
		},
		"beats": [
			{
				"speaker": "陆沉舟",
				"npc_id": "lu_chenzhou",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "陆沉舟将厚背重刀收入鞘中，拱手赞道：「脚步稳、出手快，破招时更不让半步！这路「断水斩浪刀」残卷便托付给你了。」",
			},
			{
				"speaker": "锦江神射手",
				"npc_id": "jinjiang_archer",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "锦江神射手收弓抱拳：「我这把穿云弓久未碰见敢顶箭风贴身的剑客，夜雾滩图我已留在船家手里，算是陪个礼。」",
			},
			{
				"speaker": "苏阿禾 · 罗松年",
				"npc_id": "su_ahe",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "苏阿禾递来备好的干爽伤药，罗松年低声叮嘱：「顺江东下至临安，若在断桥旁闻见江南名茶香，替我们多照应茶摊旧友。」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "lu_chenzhou",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "接过刀谱与赏格钱文收入行囊，万里桥夜灯映照水面——下一站，东行临安杭州西湖！",
			},
		],
		"choices": [
			{
				"label": "★ 当场将《断水斩浪刀》装入剑匣，留醉仙居喝汤并回听岚私信报平安（红缨 +6 · 听岚 +6） ▶",
				"equip_martial_slot": "blade_wave",
				"stats": {"affinity_hongying": 6, "affinity_tinglan": 6},
				"flags": {"rm_active": true, "rm_h2_b": false, "rm_l4_official": false, "ch2_chengdu_post_done": true, "ch4_shushan_home_letter_sent": true},
				"finish_msg": "饮完暖汤又寄出私信，收剑记名返回江湖舆图！",
			},
			{
				"label": "抱拳辞行早赴东路，仅按公文例式回函蜀山（感悟 +1）",
				"stats": {"understanding": 1},
				"flags": {"rm_active": true, "rm_h2_b": true, "rm_l4_official": true, "ch2_chengdu_post_done": true},
				"finish_msg": "只复公文即刻启程，返回江湖舆图。",
			},
		],
	},
	"story_ch2_hangzhou_pre": {
		"chapter": "第五章 · 临安听剑楼",
		"title": "断桥十招约 · 谢清秋",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_westlake.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "清溪茶博士",
				"npc_id": "tea_doctor",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "画舫轻靠断桥，清溪茶博士甩动长嘴铜壶稳稳点出一盏热茶：「江少侠赶早！前头听剑楼今日摆了十招阵，连湖上琴剑客也亲自调了弦。」",
			},
			{
				"speaker": "柳叔",
				"npc_id": "uncle_liu",
				"hero_expr": "thoughtful",
				"npc_expr": "worried",
				"npc_emote": "sweat",
				"text": "柳叔合上带水的旧书包：「昨夜几名黑衣暗探翻过孤山书铺，多亏听雨阁与琴剑客替我拦下——那群人冲的竟是前朝剑谱残篇。」",
			},
			{
				"speaker": "西湖琴剑客",
				"npc_id": "xihu_musician",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "烟柳亭下琴音一声清越：「既蒙谢楼主相托守此一渡，少侠过桥前须先听破我二格弦锋，免得进楼后顾此失彼。」",
			},
			{
				"speaker": "谢清秋",
				"npc_id": "xie_qingqiu",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"fx": "sword_draw",
				"text": "谢清秋抬袖含笑：「江南武学重多变连击，少侠若能在十招之内立稳身法，此卷「墨竹点穴扇」便是你的。」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "xie_qingqiu",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "qi",
				"text": "江砚秋目视白石桥栏与荷风石格，稳稳踏前一步：「借湖风试我蜀山剑意，请楼主先行出招！」",
			},
		],
		"choices": [
			{
				"label": "★ 退半步问楚汐十招够不够，并回红缨私信补齐干姜单（楚汐 +8 · 红缨 +6） ▶",
				"stats": {"affinity_chuxi": 8, "affinity_hongying": 6},
				"flags": {"rm_active": true, "rm_c2_a": false, "rm_h5_official": false, "ch2_hangzhou_pre_done": true},
				"next_action": "story_ch5_xie_pavilion_prep",
				"finish_msg": "既护楚汐分寸又答红缨私信，执剑过桥赴听剑楼前策！",
			},
			{
				"label": "强撑代楚汐出头，对红缨仅复一纸公文（剑术 +1）",
				"stats": {"sword": 1},
				"flags": {"rm_active": true, "rm_c2_a": true, "rm_h5_official": true, "ch2_hangzhou_pre_done": true},
				"next_action": "story_ch5_xie_pavilion_prep",
				"finish_msg": "孤身抢步过桥赴听剑楼前策！",
			},
		],
	},
	"story_ch2_hangzhou_post": {
		"chapter": "第五章 · 临安捷报",
		"title": "墨竹生风 · 十招既定",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_westlake.webp",
		"allow_skip": true,
		"pavilion_replies": {
			"stone_break": "谢清秋收扇轻笑：「第{beat}拍那一挑，正中栏边碧荷诱饵伞！借伞影破我烟雨锁格，「墨竹点穴扇」与西湖赏格请尽数收好。」",
			"stone": "谢清秋目光一亮：「第{beat}拍借栏边碧荷伞展影回气，步法从容，「墨竹点穴扇」请尽数收好。」",
			"dodged": "谢清秋收扇轻叹：「第{beat}拍听风让开我那一格落雨刺，慢半步却步步踩在空当里——不愧是蜀山传人。」",
			"guarded": "谢清秋颔首赞叹：「第{beat}拍与同门并肩硬扛我扇剑合流，寸步不让护住身侧，这份交情令人钦服。」",
			"break": "谢清秋抚扇朗笑：「第{beat}拍正面截断我听剑连势，痛快！这一卷《墨竹点穴扇》托付你再合适不过。」",
			"hit": "谢清秋合扇叹服：「第{beat}拍硬接十招锋芒仍不露乱象，「墨竹点穴扇」与西湖赏格尽数奉上。」",
			"default": "谢清秋收扇轻叹：「十合之间既顾护背又借荷风回气，名不虚传！「墨竹点穴扇」与西湖赏格，请尽数收好。」",
		},
		"beats": [
			{
				"speaker": "谢清秋",
				"npc_id": "xie_qingqiu",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "谢清秋收扇轻叹：「十合之间既顾护背又借荷风回气，名不虚传！「墨竹点穴扇」与西湖赏格，请尽数收好。」",
			},
			{
				"speaker": "西湖琴剑客",
				"npc_id": "xihu_musician",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "西湖琴剑客按下余音含笑：「你破弦不伤琴体、护人而不失锋，这手分寸倒很合听雨阁的性情。」",
			},
			{
				"speaker": "清溪茶博士 · 柳叔",
				"npc_id": "tea_doctor",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "茶博士与柳叔送至画舫阶前：「苍玄古坛双石近日异响不断，听说叶师父早年也曾独自踏过那片石庭，少侠千万小心！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "xie_qingqiu",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "川蜀与江南两关已破，古剑归茶在鞘中清鸣——前方便是终战之地，苍玄古剑坛！",
			},
		],
		"choices": [
			{
				"label": "★ 遮去街坊活人门牌并立时装配《墨竹点穴扇》（楚汐 +8 · 心情 +6） ▶",
				"equip_martial_slot": "fan_ink",
				"stats": {"affinity_chuxi": 8, "mood": 6},
				"flags": {"rm_active": true, "rm_c4_post": false, "ch2_hangzhou_post_done": true},
				"finish_msg": "护住长街无辜街坊并装配《墨竹点穴扇》，辞别临安！",
			},
			{
				"label": "原页直贴长街逼出幕后主使（感悟 +2 · 蒙尘 +25 · 楚汐贴址裂痕）",
				"stats": {"understanding": 2},
				"flags": {"rm_active": true, "rm_c4_post": true, "ch2_hangzhou_post_done": true},
				"finish_msg": "原页直贴长街（蒙尘 +25 · 楚汐疏离退五步），返回江湖舆图。",
			},
		],
	},
	"story_ch2_altar_pre": {
		"chapter": "第六章 · 苍玄终战",
		"title": "月夜残垣 · 古剑坛灵",
		"backdrop": "res://assets/art/battle_plates/plate_cangxuan_ruins.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "玄霄",
				"npc_id": "xuanxiao",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "踏入积水古庭的一瞬，佩剑归茶骤然颤鸣——问天剑坛守灵玄霄的剑意竟跨千里与古坛共鸣：「当年助你登坛破罡，今日便是检验双城所得之时！」",
			},
			{
				"speaker": "苍玄剑主",
				"npc_id": "cangyuan",
				"hero_expr": "serious",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "寒月洒满古道观八角石庭，苍玄剑主双目如电：「携蜀山青松古意踏上此坛者，须先震响两座共鸣剑石，再受我二阶段剑罡试炼！」",
			},
			{
				"speaker": "苍玄剑主",
				"npc_id": "cangyuan",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "sweat",
				"text": "他顿剑指向北方云海叹道：「切莫止步于此坛——真正逼问整个武林去留的天衡绝顶与诡谲戏台，正在双城之外等你拆局。」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "cangyuan",
				"hero_expr": "proud",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "江砚秋横剑守定中线：「同行诸位护好阵脚，先破护体剑罡，今日必让蜀山之名名动江南！」",
			},
		],
		"choices": [
			{
				"label": "★ 向楚汐明言心中恶念、不独饮石坛寒煞（楚汐 +8 · 心情 +6） ▶",
				"stats": {"affinity_chuxi": 8, "mood": 6},
				"flags": {"rm_active": true, "rm_c5_swallow": false},
				"finish_msg": "两人分担古坛真相，齐步共破苍玄剑罡！",
			},
			{
				"label": "独自饮下古坛寒煞独担恶名（修为 +2 · 蒙尘 +30 · 楚汐饮煞裂痕）",
				"stats": {"cultivation": 2},
				"flags": {"rm_active": true, "rm_c5_swallow": true},
				"finish_msg": "独饮石坛寒煞（蒙尘 +30），提剑直破苍玄古坛！",
			},
		],
	},
	"story_ch2_altar_post": {
		"chapter": "第六章 · 剑道大成",
		"title": "苍玄剑鸣 · 出蜀归真",
		"backdrop": "res://assets/art/battle_plates/plate_cangxuan_ruins.webp",
		"allow_skip": true,
		"reply_speaker": "苍玄剑主 · 沉元",
		"reply_npc_id": "cangyuan",
		"altar_replies": {
			"stone_break": "苍玄剑主颔首叹服：「第{beat}拍你借北辰南明星石共鸣截断我裂坛剑罡，二十载未见如此通透的破阵眼界！」",
			"stone": "苍玄剑主微笑收剑：「第{beat}拍踏动星石破我护体剑罡，星宿双石合鸣之景今朝重现。」",
			"dodged": "苍玄剑主赞道：「第{beat}拍听风让开古剑天落，慢半步而心不乱。」",
			"guarded": "苍玄剑主朗声赞叹：「第{beat}拍与同门并肩硬扛星河裂坛，此阵之破正当如此！」",
			"break": "苍玄剑主抚剑大笑：「第{beat}拍正面截断我归元剑势，蜀山后辈锋芒已成！」",
			"hit": "苍玄剑主收剑道：「第{beat}拍硬承古坛重锋而不折，苍玄剑意尽付于你。」",
			"default": "苍玄剑主收剑颔首：「北辰南明双石合鸣，二十载未见此景！」",
		},
		"beats": [
			{
				"speaker": "苍玄剑主",
				"npc_id": "cangyuan",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "古坛石碑灵光渐收，苍玄剑主收剑颔首：「蜀山青松剑骨，已足与川蜀重刀、江南墨扇并立当代武林！」",
			},
			{
				"speaker": "玄霄",
				"npc_id": "xuanxiao",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "问天星铁剑影微颔而散：「北辰南明与苍玄双石同鸣，二十载未见此景——若遇天衡封剑大阵，且记剑不在断兵而在护人！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "cangyuan",
				"hero_expr": "thoughtful",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "怀中归茶古剑渐温，远处成都锦里与杭州听雨阁灯火仿佛连成一线——天衡绝顶之约，已经不远了。",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "cangyuan",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "收剑回望万里云海——三关已过、名招全成，这一页少年出蜀江湖已圆满定格！",
			},
		],
		"choices": [
			{
				"label": "退后半步让听岚亲手拆阅师父自陈（听岚 +8 · 心情 +6） ▶",
				"stats": {"affinity_tinglan": 8, "mood": 6},
				"flags": {"rm_active": true, "rm_l5_a": false},
				"finish_msg": "先退半步尊重听岚本心，三关已过，前往天衡绝顶！",
			},
			{
				"label": "抢先取信欲替她一肩担过蜀山旧账（剑术 +1 · 听岚裂痕未愈）",
				"stats": {"sword": 1},
				"flags": {"rm_active": true, "rm_l5_a": true},
				"finish_msg": "先手抢信惹听岚冷眼退步（可在第七章正线补救），返回江湖舆图。",
			},
		],
	},
	"story_bond_tinglan_oath": {
		"chapter": "同门情义 · 霜剑同心",
		"title": "听雨回廊 · 夜雨立约",
		"backdrop": "res://assets/art/battle_plates/plate_tingyu_rain.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "serious",
				"npc_expr": "shy",
				"npc_emote": "sparkle",
				"text": "廊外夜雨细密，青石地砖映着盏盏灯火。沈听岚按剑轻声道：「出蜀之后强敌环伏，我的寒霜剑阵愿永远为你守住半步侧翼。」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "tinglan",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "江砚秋拔剑合击，两道剑气在廊前共鸣化作十字霜光：「好，你的守剑稳住破绽，我的攻剑直破护盾！」",
			},
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "qi",
				"text": "双剑交击清响入夜——二阶合击「霜剑破霄」已然贯通：耗气降至 35，出手兼带碎盾破绽！",
			},
		],
		"finish_label": "★ 霜剑合璧 · 觉醒「霜剑破霄」 ▶",
	},
	"story_bond_xiaotang_oath": {
		"chapter": "同门情义 · 百草明灯",
		"title": "药谷试茶 · 剑药相助",
		"backdrop": "res://assets/art/battle_plates/plate_herb_valley.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "唐小棠",
				"npc_id": "xiaotang",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "灵泉药谷雾气轻散，药鼎边青瓷茶盏温热。唐小棠托起药囊笑道：「我新炼成了青囊护体散，往后不论打几场苦战，有我在便不会让你孤身断血！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "xiaotang",
				"hero_expr": "proud",
				"npc_expr": "shy",
				"npc_emote": "heart",
				"text": "江砚秋接过药盏一饮而尽，只觉经脉清凉澄明：「剑走锋锐，药护生机——从今往后，攻守皆由咱俩同担！」",
			},
			{
				"speaker": "唐小棠",
				"npc_id": "xiaotang",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "qi",
				"text": "百草清香随剑风散开——二阶合击「青囊回春阵」已然觉醒：全队大幅回血并附护体清盾！",
			},
		],
		"finish_label": "★ 剑药同心 · 觉醒「青囊回春阵」 ▶",
	},
	"story_bond_yunzhou_oath": {
		"chapter": "同门情义 · 竹亭论棋",
		"title": "墨竹棋亭 · 太极墨心",
		"backdrop": "res://assets/art/battle_plates/plate_bamboo_pavilion.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "顾云舟",
				"npc_id": "yunzhou",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "竹叶沙沙落在黑白棋盘之上，顾云舟合扇一笑：「我算过天下十八路重阵，唯独与你并肩出剑时，每一步都能变出无尽后手。」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "yunzhou",
				"hero_expr": "proud",
				"npc_expr": "proud",
				"npc_emote": "qi",
				"text": "江砚秋并指拂过剑脊，折扇与长剑影落一处：「你以墨阵断敌蓄力，我以长剑直贯中宫，正是万墨镇玄之法！」",
			},
			{
				"speaker": "顾云舟",
				"npc_id": "yunzhou",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "棋盘墨影翻涌成阵——二阶合击「万墨镇玄阵」已然大成：3格远距十字破盾破招！",
			},
		],
		"finish_label": "★ 太极入墨 · 觉醒「万墨镇玄阵」 ▶",
	},
	"story_city_chengdu_forge": {
		"chapter": "成都见闻 · 万里桥铁坊",
		"title": "锦官炼锋 · 师叔留诀",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_wanli.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "余观涛",
				"npc_id": "guantao",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "锦官城铁坊炉火通红，师叔余观涛正站在桥边试剑台旁端茶远望：「在成都城既能于铺面炼成「破阵」「行云」剑印，也能在锦官茶坊比武台立威。」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "guantao",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "qi",
				"text": "师叔随手递来一只沉甸甸的铜钱袋：「拿着添置风物与炼锋剑印！出蜀路长，兵刃越利，江湖越宽！」",
			},
		],
		"finish_label": "谢过师叔 · 收下盘缠 ▶",
	},
	"story_city_hangzhou_tea": {
		"chapter": "杭州见闻 · 断桥茶肆",
		"title": "西湖听琴 · 江南剑意",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_westlake.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "谢清秋",
				"npc_id": "xie_qingqiu",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "断桥残雪亭边烟柳垂水，谢清秋执扇品茶：「来我临安，不妨先去行商铺面刻上「清心」「惊雷」二印，再到孤山竹亭摆一局十步琴剑比武台。」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "xie_qingqiu",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "谢楼主派茶童奉上江南茶资赏钱：「好茶配好剑——待你登台切磋，咱们西湖边再论高下！」",
			},
		],
		"finish_label": "抱拳告辞 · 收下赏资 ▶",
	},
	"story_ch3_r1_pre": {
		"chapter": "第七章 · 中原大会第一阵",
		"title": "金秋高台 · 中州刀剑会",
		"backdrop": "res://assets/art/battle_plates/plate_autumn_arena.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "苏阿禾",
				"npc_id": "su_ahe",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "金秋演武场红叶漫飞，苏阿禾把百草伤药盒放在台边茶案上：「中州大会开锣，我带着蜀下药铺的急用伤药赶来替你们压脚助威！」",
			},
			{
				"speaker": "锦江神射手",
				"npc_id": "jinjiang_archer",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "看台鼓架旁，锦江神射手按弓示意：「今日不放暗箭只做公证——外院剑手配合陆刀主一快一沉，若被逼到鼓风带里会很吃亏。」",
			},
			{
				"speaker": "陆沉舟",
				"npc_id": "lu_chenzhou",
				"hero_expr": "serious",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "战鼓如雷，陆沉舟拎刀大步踏上高台：「自成都万里桥别后，我再练三成厚刀势，今日特邀蜀山剑法再分高下！」",
			},
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "沈听岚提剑稳立在你身侧：「第一阵由我护住左翼！战鼓声响时攻势极盛，咱们先破其重刀蓄势！」",
			},
		],
		"finish_label": "★ 鼓声正盛 · 迎战第一阵 ▶",
	},
	"story_ch3_r2_pre": {
		"chapter": "第七章 · 中原大会第二阵",
		"title": "断桥连招 · 江南琴剑会",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_westlake.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "清溪茶博士",
				"npc_id": "tea_doctor",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "西湖烟雨画舫旁茶烟正暖，茶博士递上温热龙井：「喝口茶压压惊！西湖琴剑客跟谢楼主早就约好今天以弦音试阵。」",
			},
			{
				"speaker": "西湖琴剑客",
				"npc_id": "xihu_musician",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "古琴一声沉鸣，涟漪散满湖面：「长短弦锋皆循八方节奏，若被十连剑意压住中路，便难以脱身！」",
			},
			{
				"speaker": "谢清秋",
				"npc_id": "xie_qingqiu",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"fx": "sword_draw",
				"text": "谢清秋执扇含笑：「大会第二阵，我与西湖琴客摆开连环琴剑阵，看你如何拆解远近交错！」",
			},
			{
				"speaker": "顾云舟",
				"npc_id": "yunzhou",
				"hero_expr": "proud",
				"npc_expr": "proud",
				"npc_emote": "qi",
				"text": "顾云舟展扇一指桥栏：「我以太极墨阵封住对岸琴音，少侠尽管趁机绕背切入！」",
			},
		],
		"finish_label": "★ 展扇布阵 · 迎战第二阵 ▶",
	},
	"story_ch3_r3_pre": {
		"chapter": "第七章 · 宗师决胜台",
		"title": "苍玄剑坛 · 双宗师联试",
		"backdrop": "res://assets/art/battle_plates/plate_cangxuan_ruins.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "玄霄",
				"npc_id": "xuanxiao",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "云海石坛之上金雾微起，问天剑灵玄霄遥立高处见证：「连破中州、江南两阵已非易事，这第三关双宗师同阵，最见弟子生死定力！」",
			},
			{
				"speaker": "苍玄剑主",
				"npc_id": "cangyuan",
				"hero_expr": "serious",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "苍玄剑主周身凝起三重护体剑罡：「中原宗师台不讲虚名——能碎我三重剑罡且稳住同门阵脚者，方称当代剑首！」",
			},
			{
				"speaker": "余观涛",
				"npc_id": "guantao",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "qi",
				"text": "余观涛师叔与苍玄剑主并肩而立：「连过两阵，这最后一关便由我与剑主联手试你真剑成色——可别叫师叔失望！」",
			},
			{
				"speaker": "唐小棠",
				"npc_id": "xiaotang",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "唐小棠紧握药囊站在你身旁笑道：「双宗师联手极险，但青囊回春阵正能护住全队气血，今日一战定鼎！」",
			},
		],
		"finish_label": "★ 执剑登坛 · 迎战双宗师 ▶",
	},
	"story_ch3_finale": {
		"chapter": "终篇 · 当代剑首",
		"title": "青松云海 · 蜀山名动天下",
		"backdrop": "res://assets/art/stroll_scenes/stroll_pine_cliff.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "余观涛",
				"npc_id": "guantao",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "松崖朝阳冲破重云，余观涛师叔捋须大笑：「自听雨回廊拜师日起，经双城、论剑塔、天衡绝顶直至今日连克双宗师，果然青出于蓝！」",
			},
			{
				"speaker": "林楚汐 · 祝红缨",
				"npc_id": "chuxi",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "林楚汐撑伞轻笑，祝红缨举酒相邀：「西湖听雨与锦里辣酒都备好了——当代剑首，往后可别光顾着在山里练木剑！」",
			},
			{
				"speaker": "清溪茶博士 · 柳叔 · 苏阿禾",
				"npc_id": "tea_doctor",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "山下与双城旧友齐声举杯：茶香、旧卷与安和药香在山风里交织，江湖市井从此记住了「归茶剑鸣」的名字。",
			},
			{
				"speaker": "沈听岚 · 唐小棠 · 顾云舟",
				"npc_id": "tinglan",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "三人齐举茶盏同笑：「「当代剑首」之名实至名归——只是明日早课松风定桩，咱们照旧不许偷懒！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "yezhixian",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "江砚秋望向温润颔首的师父叶知闲与众位同伴，缓缓归剑入鞘：「山河还长，有诸位同行，此剑便永远不会孤单。」",
			},
		],
		"finish_label": "收剑抱拳 · 载入功业名录 ▶",
	},
	"story_city_chengdu_storyteller": {
		"chapter": "蜀中茶肆 · 评书江湖",
		"title": "说书《蜀山剑侠前传》",
		"backdrop": "res://assets/art/stroll_scenes/stroll_market_street.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "清溪茶博士",
				"npc_id": "tea_doctor",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "醒木一声拍案，满堂盖碗茶香顿时静下来。茶博士高声喝道：「列位看官，且听二十年前苍玄古坛那一夜，蜀山叶知闲单剑挑落七盏暗影玄灯的旧事！」",
			},
			{
				"speaker": "罗松年",
				"npc_id": "luo_songnian",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "sweat",
				"text": "罗松年在角落咬着铜烟杆补了一句：「不止蜀山——那晚连赤卫军遗部的接应信号都在青城外亮了半宿，好些陈年账如今都还藏在药包里呢。」",
			},
			{
				"speaker": "唐小棠",
				"npc_id": "xiaotang",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "小棠剥了半盘松子推到你手边，眼睛亮晶晶的：「原来师父当年也有差点把剑鞘丢在茶棚的时候！这比早课剑谱有趣多啦！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "tea_doctor",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "满堂喝彩声里，你记下成都水陆旧闻与前辈借力身法，怀中长剑似乎也随笑声轻颤。",
			},
		],
		"finish_label": "添盏茶钱 · 领悟剑心意趣 ▶",
	},
	"story_city_hangzhou_storyteller": {
		"chapter": "临安画舫 · 水调评话",
		"title": "评话《西湖秋水剑》",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_westlake.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "柳叔",
				"npc_id": "uncle_liu",
				"hero_expr": "thoughtful",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "暮雨轻敲乌篷窗格，柳叔展出一册泛黄画本讲起临安《霜降剑影案》旧闻——当年如何以三步缓剑引敌先动，再借白石栏回气破阵。",
			},
			{
				"speaker": "西湖琴剑客",
				"npc_id": "xihu_musician",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "船尾西湖琴剑客轻抚三声宫商角音：「弦慢则敌急，剑稳则敌乱——听剑楼十招的精义，原本就藏在这湖上听雨的拍子里。」",
			},
			{
				"speaker": "顾云舟 · 沈听岚",
				"npc_id": "yunzhou",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "顾云舟拿筷尾在青花瓷盘上比划半步方位：「这段借势留白的手法，与咱们蜀山《听雨留步诀》竟有七分暗合！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "uncle_liu",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "柳叔把书卷残笺折好递来：「走读万里，不如记住真正值得相护的人。」窗外湖灯映雨，心中阵法又明了一层。",
			},
		],
		"finish_label": "抱拳谢幕 · 记下战阵巧思 ▶",
	},
	"story_festival_autumn_lantern": {
		"chapter": "蜀山秋节 · 中秋灯会",
		"title": "中秋松崖放灯会",
		"backdrop": "res://assets/art/stroll_scenes/stroll_pine_cliff.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "山风微凉，松崖上千盏孔明灯次第升起。沈听岚提着一盏绘了竹影的绢灯站在你身侧：「灯上写什么？便写——愿同门明年此时，剑锋犹利，故人皆在。」",
			},
			{
				"speaker": "唐小棠 · 顾云舟",
				"npc_id": "xiaotang",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "小棠放飞一盏写满「药囊长满、伤病全消」的红灯，顾云舟紧跟着点亮橘灯，四人的影子在万丈松影间并肩拉长。",
			},
		],
		"finish_label": "放灯祝愿 · 山门岁岁同归 ▶",
	},
	"story_festival_frost_tea": {
		"chapter": "蜀山岁时 · 霜降围炉",
		"title": "霜降暖炉试新茶",
		"backdrop": "res://assets/art/stroll_scenes/stroll_corridor.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "余观涛师叔",
				"npc_id": "guantao",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "檐下白霜渐厚，廊中泥炉却烧得红火。余观涛师叔亲自注滚水入紫砂壶：「练剑讲究一张一松，这壶霜降陈茶喝暖了，方好迎寒冬风雪。」",
			},
			{
				"speaker": "沈听岚 · 唐小棠 · 顾云舟",
				"npc_id": "tinglan",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "茶烟徐徐里，三人轮流说起下山见闻与来日打算，连话最少的听岚也连饮三盏，笑说回廊暖得教人不舍收剑归房。",
			},
		],
		"finish_label": "暖手散席 · 剑心愈加笃定 ▶",
	},
	"story_duo_stroll_tinglan_xiaotang": {
		"chapter": "双城烟火 · 同游锦官",
		"title": "万里桥畔试茶点心",
		"backdrop": "res://assets/art/stroll_scenes/stroll_market_street.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "唐小棠",
				"npc_id": "xiaotang",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "小棠左手举着桂花蜜点心、右手替你端着青瓷冰甜茶：「砚秋师兄快尝尝！万里桥东第二家摊子的冷茶，比山门伙房甜上十倍！」",
			},
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "沈听岚静静把账付给摊主，转身轻咳一声递来手巾：「嘴角沾着甜丝了……既然出来逛街，便慢些走，不必处处端着大师兄架子。」",
			},
		],
		"finish_label": "收好点心 · 携笑回营 ▶",
	},
	"story_duo_stroll_yunzhou_tinglan": {
		"chapter": "双城烟火 · 苏堤手谈",
		"title": "断桥柳畔让三子快棋",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_westlake.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "顾云舟",
				"npc_id": "yunzhou",
				"hero_expr": "thoughtful",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "顾云舟摇着折扇在湖石桌前摆开黑白十九道：「今日不比真刀真剑，咱们让三子下一局「柳风快棋」，看看谁先看穿西湖水势之变。」",
			},
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "听岚一子落入天元旁小角，眉眼微扬：「舍小角而守中腹长气——这一步棋，竟与昨日咱们配合夹击断桥死士如出一辙。」",
			},
		],
		"finish_label": "收好棋盘 · 默契更胜往昔 ▶",
	},
	"story_ngplus_secret_epilogue": {
		"chapter": "二周目隐境 · 问鼎剑心",
		"title": "剑心归一 · 绝代剑首终试",
		"backdrop": "res://assets/art/battle_plates/plate_wentian_terrace.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "余观涛师叔",
				"npc_id": "guantao",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "问天峰云海翻涌，余观涛师叔负手而立：「既携旧剑印归来再入山门，寻常比试已难尽你剑意。今日我引动叶师昔年留在古坛的剑影，与你携手全力试锋！」",
			},
			{
				"speaker": "沈听岚 · 唐小棠 · 顾云舟",
				"npc_id": "tinglan",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "三位同门齐齐拔剑立于身侧，听岚含笑抬眼：「无论周目几转，剑心归一之战，我们陪你一并接下！」",
			},
		],
		"finish_label": "★ 执剑登峰 · 迎战隐境终试 ▶",
	},
	"story_ch2_hongying_duet_pre": {
		"chapter": "双城暗线 · 锦里破相",
		"title": "银杏夜巷 · 裂瓷初鸣",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_wanli.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "hongying",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "锦里夜雨灯影摇曳，莫笑生提着裂纹白瓷笑面踩瓦拦路，绯红傀儡丝悄悄缠遍巷口银杏老枝。",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "serious",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "祝红缨单脚踩定青石长阶，双股短刀出鞘照亮雨幕，嘴上大笑邀战，余光却不动声色护住巷尾老弱住户。",
			},
			{
				"speaker": "莫笑生",
				"npc_id": "moxiaosheng",
				"hero_expr": "determined",
				"npc_expr": "serious",
				"npc_emote": "sparkle",
				"fx": "mask_crack",
				"text": "莫笑生指尖红丝轻弹冷笑：「赤卫军少东家明明把银两偷送去蜀南边村，偏要在市井摆出一副爱财泼辣的假面！」",
			},
			{
				"kind": "monologue",
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "serious",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"text": "（祝红缨心头猛地一紧，随即咬牙把惊意压进笑声里——绝不能让他在江砚秋眼前扯开赤卫暗网！）",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "hongying",
				"hero_expr": "proud",
				"npc_expr": "determined",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "江砚秋一步横剑挡在巷口，松风剑意斩开漫天雨丝：「莫笑生，少拿别人伤疤唱戏——今日我们只用手中刀剑说话！」",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "determined",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "红缨挑眉大笑，左手提红缨枪、右手反握斩风刀并肩踏出：「小子好胆！今夜便叫他瞧瞧枪刀合击有多利落！」",
			},
		],
		"finish_label": "★ 枪刀合击 · 破相战莫笑生 ▶",
	},
	"story_ch2_hongying_duet_post": {
		"chapter": "双城暗线 · 赤卫真金",
		"title": "银杏叶落 · 同生共死",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_wanli.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "hongying",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "none",
				"fx": "mask_crack",
				"text": "枪芒掠过漫天银杏金叶，莫笑生脸上白瓷笑面震裂一角，踩着夜雨屋脊退入浓雾。",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "proud",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"text": "祝红缨倚着廊柱微喘，袖口鲜血顺着指尖滴落石阶，却还拨开断箭打趣：「江砚秋，刚才收刀慢了半寸，记你欠三盏热酒！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "hongying",
				"hero_expr": "thoughtful",
				"npc_expr": "shy",
				"npc_emote": "heart",
				"text": "江砚秋撕下青衫衣襟替她缠紧左臂旧伤，轻声道：「你把整间醉仙居家当都贴补了边陲孤孀，莫再一个人死扛。」",
			},
			{
				"kind": "monologue",
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "thoughtful",
				"npc_expr": "shy",
				"npc_emote": "heart",
				"text": "（月光落在她卸去防备的眉眼间，她轻声低语：当了太久大家的靠山，我都快忘了被人护在身后的滋味。）",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "她拍净你肩头落叶高声立誓：「江砚秋，从今往后，我的双刀护着天下孤弱，我的命……便交给你与蜀山长风！」",
			},
		],
		"finish_label": "★ 并肩收刀 · 邀红缨正式入队 ▶",
	},
	"story_ch2_chuxi_duet_pre": {
		"chapter": "双城暗线 · 听雨破相",
		"title": "烟雨阁前 · 无锋压境",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_westlake.webp",
		"cg_path": "res://assets/art/ending_cgs/cg_story_chuxi_qinglan.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "chuxi",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "none",
				"fx": "shake",
				"text": "西湖骤雨如注，天衡盟与各路密探火把围住听雨长廊，断桥残荷在风雨里剧烈摇晃。",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "serious",
				"npc_expr": "determined",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "林楚汐不再退回旧书肆竹帘之后，指尖发白扭开磨损极深的青伞伞柄，「清澜」古剑照破雨夜。",
			},
			{
				"speaker": "萧止戈",
				"npc_id": "xiaozhige",
				"hero_expr": "serious",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"text": "萧止戈按住磨平双刃的百斤玄铁重剑望向她，眼底竟露真实痛色：「天心林氏遗孤，交出剑谱吧，我只愿封兵止戈。」",
			},
			{
				"speaker": "莫笑生",
				"npc_id": "moxiaosheng",
				"hero_expr": "serious",
				"npc_expr": "angry",
				"npc_emote": "sparkle",
				"text": "一旁莫笑生折扇轻点笑叹：「天生剑心通明、厌恶杀戮的守卷人，偏撞上满口仁义却灭人满门的大宗师，好一出大戏！」",
			},
			{
				"kind": "monologue",
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "thoughtful",
				"npc_expr": "determined",
				"npc_emote": "qi",
				"text": "（楚汐听得见那柄无锋重剑底下沉如山岳的悲苦——可这一回，她绝不再因怕连累他人而松手躲避。）",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "chuxi",
				"hero_expr": "proud",
				"npc_expr": "determined",
				"npc_emote": "sparkle",
				"text": "江砚秋握住她轻颤的肩头踏前半步：「青伞沉，今夜我们两人同撑；西湖的风雨，一起扛过去！」",
			},
		],
		"finish_label": "★ 伞剑合一 · 迎战天衡双煞 ▶",
	},
	"story_ch2_chuxi_duet_post": {
		"chapter": "双城暗线 · 执伞破晓",
		"title": "西湖雨歇 · 剑心交托",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_westlake.webp",
		"cg_path": "res://assets/art/ending_cgs/cg_story_chuxi_qinglan.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "chuxi",
				"hero_expr": "serious",
				"npc_expr": "sad",
				"npc_emote": "none",
				"text": "湖雾漫过断桥残栏，天衡双煞借小舟退去，清澜剑芒上的雨珠顺伞骨滑落石阶。",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "happy",
				"npc_expr": "shy",
				"npc_emote": "heart",
				"text": "楚汐收剑入伞后双膝微软，靠在你肩头轻声落泪：「我原怕这双能听见剑意悲欢的眼睛，终究会害你卷入天心阁灭门之灾……」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "chuxi",
				"hero_expr": "thoughtful",
				"npc_expr": "shy",
				"npc_emote": "sparkle",
				"text": "江砚秋指腹抚过她掌心因十年偷练重伞留下的硬茧轻笑：「若非你自己不肯低头，又怎护得了满城雨燕与书卷？」",
			},
			{
				"kind": "monologue",
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "（身侧少年的心音清澈如西湖破晓，十年不敢言说的心防，终于在伞骨轻响里化作暖风。）",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "她将《天心剑谱》伞骨真意尽数相托，青裙立在断桥微风里：「往后风雨再急，楚汐愿为你执伞一生、共御寒潮。」",
			},
		],
		"finish_label": "★ 共执青伞 · 邀楚汐并肩同行 ▶",
	},
	"story_tianheng_summit_pre": {
		"chapter": "终局主线 · 天衡绝顶",
		"title": "归寂封剑台 · 双煞剑心终问",
		"backdrop": "res://assets/art/battle_plates/plate_wentian_terrace.webp",
		"cg_path": "res://assets/art/ending_cgs/cg_story_villains_showdown.webp",
		"allow_skip": false,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "xiaozhige",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "none",
				"fx": "shake",
				"text": "天衡绝顶寒风卷雪，归寂封剑大阵铜纹微亮，半壁江湖收来的剑谱与铁令尽数悬于青铜高台之上。",
			},
			{
				"speaker": "莫笑生（残戏客）",
				"npc_id": "moxiaosheng",
				"hero_expr": "serious",
				"npc_expr": "angry",
				"npc_emote": "sparkle",
				"fx": "mask_crack",
				"text": "莫笑生扬袖露出清规堂大火烧灼的腕疤大笑：「当年青城长老出卖无辜同道保住宗门颜面，事后依旧讲道论德！既然全武林都在演体面假戏，我便用《青城幻相》替你们一把火拆光！」",
			},
			{
				"speaker": "萧止戈（天衡尊者）",
				"npc_id": "xiaozhige",
				"hero_expr": "serious",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"text": "玄黑道袍在暴雪里纹丝不动，萧止戈摸着无锋百斤重剑平静递出一纸遗书：「至亲死于抢书焦土之后，我早定死志——封剑大阵功成之日，我自废武功伏法，独背万世骂名换百年无兵！」",
			},
			{
				"speaker": "叶知闲",
				"npc_id": "mentor",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "叶知闲携北方加急军报拾阶上台，向半生故友发出最痛切的一问：「萧止戈，你剪除赤卫军、覆灭天心阁、抽空江湖侠骨……可知朝堂权贵已坐大、塞外铁兵已在雁门列阵？！」",
			},
			{
				"speaker": "林楚汐 · 祝红缨",
				"npc_id": "chuxi",
				"hero_expr": "serious",
				"npc_expr": "determined",
				"npc_emote": "qi",
				"text": "楚汐急声点出大阵震散的更是民间护弱之力，红缨长枪直指边陲舆图怒喝：「你拼命换来的根本不是无兵太平，而是把山河最后一道脊梁亲手折断！」",
			},
			{
				"kind": "monologue",
				"speaker": "江砚秋",
				"npc_id": "xiaozhige",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "（一个痛绝名门虚伪而求彻底失序，一个畏极武夫乱世而求死寂严序——两面偏执铜镜，正同时照向少年胸中一寸青锋。）",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "xiaozhige",
				"hero_expr": "proud",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "霜风疾吹之中，少年剑客缓缓拔出青锋三寸，立下此刻破阵本心——",
			},
		],
		"choices": [
			{
				"label": "以「护人心意」回应：人间满是裂痕，剑正为替身后者挡风雨（战前气血 +6 · 减伤 +1 · 全员情义 +10）",
				"stats": {"mood": 15, "affinity_chuxi": 10, "affinity_hongying": 10, "affinity_tinglan": 10},
				"flags": {"jianxin_choice_shield": true, "jianxin_choice_blade": false, "jianxin_choice_balance": false, "villain_moxiaosheng_3_done": true, "villain_xiaozhige_3_done": true},
				"react_beats": [
					{
						"speaker": "林楚汐 · 祝红缨",
						"npc_id": "hongying",
						"hero_expr": "proud",
						"npc_expr": "happy",
						"npc_emote": "heart",
						"fx": "flash",
						"text": "楚汐青伞稳定撑开护住阵眼一侧，红缨双刀交鸣哈哈大笑：「算你小子没白在双城走一遭——今日咱们就护给天衡看！」",
					},
					{
						"speaker": "萧止戈",
						"npc_id": "xiaozhige",
						"hero_expr": "proud",
						"npc_expr": "sad",
						"npc_emote": "drop",
						"text": "萧止戈眼底掠过一丝极轻的震动，终究沉声提起玄铁重剑：「既立护民之志……先接过这柄百斤无锋再说！」",
					},
				],
				"finish_msg": "剑心归「护」！选定以仁心稳阵迎接天衡双煞终战！",
			},
			{
				"label": "以「破伪担当」回应：既敢背负血债，何必以绝世死局躲避活着担责（战前攻击 +2 · 剑术 +2）",
				"stats": {"sword": 2, "mood": 15},
				"flags": {"jianxin_choice_blade": true, "jianxin_choice_shield": false, "jianxin_choice_balance": false, "villain_moxiaosheng_3_done": true, "villain_xiaozhige_3_done": true},
				"react_beats": [
					{
						"speaker": "莫笑生（残戏客）",
						"npc_id": "moxiaosheng",
						"hero_expr": "determined",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"fx": "mask_crack",
						"text": "莫笑生听完狂拍竹板大笑：「好！这句连这位高洁苦修的死志都一道撕破了！小少侠，莫某陪你唱完这最后一场！」",
					},
					{
						"speaker": "叶知闲",
						"npc_id": "mentor",
						"hero_expr": "determined",
						"npc_expr": "proud",
						"npc_emote": "qi",
						"text": "叶知闲捋须缓缓颔首：剑贵直指本心——既敢点破虚伪与躲责，便持锋去劈开这重雪云！",
					},
				],
				"finish_msg": "剑心归「锋」！直破画皮与孤执，准备决战天衡绝顶！",
			},
			{
				"label": "以「并济中道」回应：绝不取无序乱世，亦不取无骨死水（攻击 +1 · 初真气 +20 · 理解 +2）",
				"stats": {"understanding": 2, "cultivation": 2, "mood": 15},
				"flags": {"jianxin_choice_balance": true, "jianxin_choice_shield": false, "jianxin_choice_blade": false, "villain_moxiaosheng_3_done": true, "villain_xiaozhige_3_done": true},
				"react_beats": [
					{
						"speaker": "萧止戈",
						"npc_id": "xiaozhige",
						"hero_expr": "thoughtful",
						"npc_expr": "serious",
						"npc_emote": "qi",
						"fx": "sword_draw",
						"text": "萧止戈握剑五指竟微微松了半分：「不取无序、亦不取死水……叶知闲，你倒当真教出个看透两极的好徒儿。」",
					},
					{
						"speaker": "林楚汐",
						"npc_id": "chuxi",
						"hero_expr": "proud",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "青碧剑意与赤金刀气同时应和少年中道之言，云台暴雪竟随剑鸣平分两旁！",
					},
				],
				"finish_msg": "剑心归「和」！刚柔并济立于两极之间，踏入归寂封剑台！",
			},
		],
	},
	"story_tianheng_summit_post": {
		"chapter": "终局主线 · 破相止戈",
		"title": "面具碎裂 · 铁剑北行",
		"backdrop": "res://assets/art/battle_plates/plate_wentian_terrace.webp",
		"cg_path": "res://assets/art/ending_cgs/cg_story_villains_showdown.webp",
		"allow_skip": true,
		"reply_speaker": "萧止戈 · 莫笑生",
		"reply_npc_id": "xiaozhige",
		"summit_replies": {
			"stone_break": "萧止戈低眉望向崩裂的锁柱：「第{beat}拍你借归茶嵌扣与断丝落柱一齐震开我二人的归寂幻丝……原来破相止戈，靠的从不是谁更狠。」",
			"stone": "莫笑生轻笑拾起碎瓷：「第{beat}拍便先把阵柱拨动了——江湖棋局，到底是你比我多看了一步。」",
			"dodged": "萧止戈缓缓吐气：「第{beat}拍让开我那式百斤镇岳，无锋重剑砸进空雪里，也砸醒了我二十年执念。」",
			"guarded": "萧止戈目光骤暖：「第{beat}拍你们并肩死守红格之内寸步不退——这便是归寂永远封不住的人心！」",
			"break": "萧止戈收剑叹息：「第{beat}拍正面截断我归寂重岳，痛快。江砚秋，北关风雪交给你了。」",
			"hit": "萧止戈颔首：「第{beat}拍正面接住无锋重岳仍不倒下，蜀山脊梁果然不断。」",
			"default": "萧止戈久久凝望碎瓷与重剑，轻声叹服。",
		},
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "moxiaosheng",
				"hero_expr": "serious",
				"npc_expr": "sad",
				"npc_emote": "none",
				"fx": "mask_crack",
				"text": "一声脆响震落檐雪，跟了莫笑生十余年的裂纹白瓷笑面终究崩碎石坪，露出长火疤下清冷沉静的容颜。",
			},
			{
				"speaker": "莫笑生（残戏客）",
				"npc_id": "moxiaosheng",
				"hero_expr": "serious",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"text": "莫笑生低头看着满地碎瓷轻声自叹：「清规堂那夜大火算是真灭了……江砚秋，走下去，莫让这世道再逼出下一个戴面具的疯子。」",
			},
			{
				"speaker": "萧止戈（天衡尊者）",
				"npc_id": "xiaozhige",
				"hero_expr": "thoughtful",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"fx": "flash",
				"text": "萧止戈久久凝望北境边防急报，终将抢来的《天心剑谱》与玄铁赤卫令整整齐齐放回石案：「我拆弱了天下脊梁……此身不去自裁了，从今日起，我独自北行守关至死方休！」",
			},
			{
				"speaker": "叶知闲",
				"npc_id": "mentor",
				"hero_expr": "thoughtful",
				"npc_expr": "sad",
				"npc_emote": "sparkle",
				"text": "云雾散处，叶知闲叫住那道背着玄铁重剑的孤高背影，抛去半坛蜀山老酒——二十年冰封隔意，在酒坛入怀一刻微响松动。",
			},
			{
				"speaker": "林楚汐 · 祝红缨",
				"npc_id": "chuxi",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "天衡台晨光穿透雪云。楚汐撑开碧荷油纸伞遮去融雪，红缨甩枪站到左侧笑道：「失序与死寂都碎了，咱们站的那条正道总算稳住！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "hongying",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "剑从来不是粉饰太平或宣泄毁灭之器，而是明知人间满是裂痕，仍愿替身后之人挡下漫天风雨的担当！",
			},
		],
		"finish_label": "★ 收剑下台 · 刻入《蜀道侠客行》终卷 ▶",
		"finish_stats": {"understanding": 3, "mood": 25},
		"finish_flags": {"ch2_tianheng_summit_won": true, "villain_moxiaosheng_4_done": true, "villain_xiaozhige_4_done": true},
		"finish_msg": "《天衡绝顶 · 归寂封剑》主线圆满收官！双煞真相彻底揭晓，解锁终局「剑心破相 · 止戈守河」。",
	},
	"story_ch3_north_pass_pre": {
		"chapter": "终章合战 · 雁门北关",
		"title": "风雪石城 · 群侠合守",
		"backdrop": "res://assets/art/battle_plates/plate_wentian_terrace.webp",
		"cg_path": "res://assets/art/ending_cgs/cg_story_north_pass_snow.webp",
		"allow_skip": false,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "xiaozhige",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "none",
				"fx": "shake",
				"text": "北境寒风卷雪扑打雁门石墙，谷下塞外铁兵黑压压连成十里，关后竟还有朝堂密使暗中动起门闩铁链。",
			},
			{
				"speaker": "萧止戈",
				"npc_id": "xiaozhige",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "独守关门的萧止戈衣袍结霜，见蜀山与双城众人赶至，握剑手背微微发颤：「这半生拆骨血债本该由我独扛……你们何必也踏入绝雪？」",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "proud",
				"npc_expr": "angry",
				"npc_emote": "sparkle",
				"text": "祝红缨单脚踩上城头火药箱大笑：「古蜀赤卫军祖上本就是守关的兵！权贵卖关求荣这笔账，姑奶奶早就想带着三百孤儿的刀意亲自讨回来！」",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "serious",
				"npc_expr": "determined",
				"npc_emote": "qi",
				"text": "林楚汐撑开碧荷油纸伞定住乱雪流风，清澜古剑斜指关内暗哨方位，声音轻柔却字字如金石：「天心阵眼已启，今日此伞只守活人与百姓。」",
			},
			{
				"speaker": "莫笑生",
				"npc_id": "moxiaosheng",
				"hero_expr": "happy",
				"npc_expr": "serious",
				"npc_emote": "sparkle",
				"text": "一道紫墨身影翻上女墙——卸下面具的莫笑生随手用绯红傀儡丝绑牢两名内应，甩碎密函笑道：「拆台掀桌这种热火戏码，少得了莫某？」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "xiaozhige",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "萧止戈、莫笑生、祝红缨、林楚汐与江砚秋五人并肩城头：「昔日恩怨先放剑外——今日齐守雁门北关，寸步不让！」",
			},
		],
		"finish_label": "★ 五侠并肩 · 迎战塞外铁兵与密使 ▶",
	},
	"story_ch3_north_pass_post": {
		"chapter": "终章合战 · 山河脊梁",
		"title": "雪停云开 · 晨照雁门",
		"backdrop": "res://assets/art/battle_plates/plate_wentian_terrace.webp",
		"cg_path": "res://assets/art/ending_cgs/cg_story_north_pass_snow.webp",
		"allow_skip": true,
		"reply_speaker": "叶知闲 · 萧止戈",
		"reply_npc_id": "mentor",
		"north_pass_replies": {
			"stone_break": "萧止戈望向雪下汹涌寒渠哈哈大笑：「第{beat}拍那一退逆楔、开闸放水，正中冯六留下的旧水门图纸！连铁浮屠都被冲散了阵脚。」",
			"stone": "萧止戈颔首赞道：「第{beat}拍便先拔开了关前逆楔，用山川水利破死铁，痛快！」",
			"dodged": "叶知闲微笑拍了拍徒儿肩头：「第{beat}拍在雪墙边让开那记破城重锤，慢半步的本事到底救了一整座关城。」",
			"guarded": "萧止戈望向并肩死战的四道身影：「第{beat}拍并肩顶住铁锤重压不退半寸——山河脊梁，原就在这一步里！」",
			"break": "叶知闲眼中满是欣慰：「第{beat}拍正面截断塞外统领破城锤势，从松院到雁门，你果然独当一面了。」",
			"hit": "萧止戈朗笑：「第{beat}拍硬撼玄铁重锤仍屹立北关城头，痛快！」",
			"default": "群侠并肩守住北关，雪霁天晴。",
		},
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "xiaozhige",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "none",
				"fx": "flash",
				"text": "朝阳破开雁门浓云照亮千尺雪原，塞外统领鸣金退军三十里，通敌密使被当场拿获押解回京。",
			},
			{
				"speaker": "萧止戈",
				"npc_id": "xiaozhige",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "萧止戈柱着磨平的百斤无锋重剑望见东方日出，终于松开紧锁二十年的眉头长叹：「我求了一辈子「无兵戈」，到头来却是江湖众生手中这口活生生的热剑，救下了整座北关！」",
			},
			{
				"speaker": "叶知闲",
				"npc_id": "mentor",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "叶知闲率蜀山弟子随补给车队抵达关下，望着城头并肩而立的故友与徒儿，眼中笑意如释重负：「长风一脉总算接住了这万里山河。」",
			},
			{
				"speaker": "莫笑生",
				"npc_id": "moxiaosheng",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "莫笑生甩净短刃积雪收起红丝挥手笑道：「好戏落幕！我回川西重查青城旧案替故人雪冤——小少侠，下回锦里醉仙居摆桌，别忘留碗热辣酒！」",
			},
			{
				"speaker": "林楚汐 · 祝红缨",
				"npc_id": "chuxi",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "林楚汐收拢青荷油纸伞、祝红缨肩扛红缨枪与你并立石城之上——山风吹开二人衣角，笑意明净如初逢西湖与锦里那夜。",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "chuxi",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "这一趟自听雨拜师而始，经蜀山松崖、双城烟火、天衡孤风直抵雁门北关的万里江湖，终成不朽传奇！",
			},
		],
		"finish_label": "★ 大捷定鼎 · 展开山河终局画卷 ▶",
		"finish_stats": {"sword": 4, "understanding": 4, "mood": 30},
		"finish_flags": {"ch3_north_pass_won": true},
		"finish_msg": "《雁门北关 · 山河脊梁》终章大捷！解锁最终结局「雁门并肩 · 山河脊梁」与「山河脊梁」称号！",
	},
	"story_ensemble_three_blades_night": {
		"chapter": "人物群像 · 松崖对剑",
		"title": "松崖三剑之夜",
		"backdrop": "res://assets/art/stroll_scenes/stroll_pine_cliff.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "tinglan",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "子夜蜀山松崖白雾漫阶，沈听岚提着石灯独自巡检崖壁剑痕，却见青苔新石上竟多了三道深及半寸的无锋压痕。",
			},
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "serious",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"text": "沈听岚五指按紧剑柄冷喝：「谁在蜀山后崖夜探？！若不是叶师门下剑路，滚出暗雾来！」",
			},
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "xiaozhige",
				"hero_expr": "determined",
				"npc_expr": "serious",
				"npc_emote": "none",
				"fx": "sword_draw",
				"text": "崖下老松无风一沉，玄黑道袍的萧止戈负重剑稳步现身，他并未向听岚出招，只借石灯看了眼崖上叶知闲当年刻下的旧碑。",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "tinglan",
				"hero_expr": "determined",
				"npc_expr": "determined",
				"npc_emote": "qi",
				"text": "江砚秋闻声持剑急步上崖，刚要抢步挡在前方，却见沈听岚早已反手横剑替他遮住了半侧山风；二人背影竟在这一刻重叠如出一辙。",
			},
			{
				"speaker": "萧止戈",
				"npc_id": "xiaozhige",
				"hero_expr": "serious",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"text": "萧止戈只瞥了一眼便淡声道出破绽：「师妹你右腕收剑慢了半寸——越是急着替身后师弟封死生门，越容易先折了自身剑脊。」说定转身没入云涛。",
			},
			{
				"kind": "monologue",
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "thoughtful",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"text": "（雾散后，沈听岚握紧微酸右腕久久无言：传闻天衡尊者好杀无情……可方才他明明只凭重剑劲气就能震碎我护手，却连一片松针也未折断。）",
			},
		],
		"choices": [
			{
				"label": "替师姐端来热茶，点明自己也早已练得接住后背的一剑",
				"react_beats": [
					{
						"speaker": "沈听岚",
						"npc_id": "tinglan",
						"hero_expr": "happy",
						"npc_expr": "shy",
						"npc_emote": "heart",
						"text": "沈听岚别过脸接过粗瓷热茶低声哼了一句：「少油嘴。明天卯时三刻照旧上崖陪练——不过……下次许你站平齐些。」",
					},
				],
			},
			{
				"label": "追问萧止戈既能指点蜀山剑路，为何仍要孤身立于对岸",
				"react_beats": [
					{
						"speaker": "沈听岚",
						"npc_id": "tinglan",
						"hero_expr": "thoughtful",
						"npc_expr": "serious",
						"npc_emote": "sparkle",
						"text": "她望向崖外黑夜沉吟良久：「有些人把天下重担扛在肩上太久，久到连求一句回头，都拉不下这张剑宗脸皮。」",
					},
				],
			},
		],
		"finish_label": "★ 合卷 · 收录《松崖三剑之夜》 ▶",
	},
	"story_ensemble_secret_keepers": {
		"chapter": "人物群像 · 暗室交底",
		"title": "藏经斋夜捉暗手",
		"backdrop": "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "xiaotang",
				"hero_expr": "neutral",
				"npc_expr": "happy",
				"npc_emote": "none",
				"text": "子夜藏经斋檐角雨铃轻响，唐小棠偷抱一箱伤药与茶饼走进竹廊，迎面却撞上同时翻阅旧卷的林楚汐与谢清秋。",
			},
			{
				"speaker": "谢清秋",
				"npc_id": "xie_qingqiu",
				"hero_expr": "thoughtful",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "谢清秋轻摇药罐笑而不语：「小棠姑娘大半夜背着金创散往山门走……莫非哪只松鼠摔断了腿，也要用军镇专供的止血方？」",
			},
			{
				"speaker": "唐小棠",
				"npc_id": "xiaotang",
				"hero_expr": "neutral",
				"npc_expr": "shy",
				"npc_emote": "drop",
				"text": "唐小棠鼓起面皮刚想推说，目光一偏却盯住了林楚汐摊在灯下的残卷：「咦！林姐姐你这抄本边角怎么全用古篆写了「天心」剑纹？！」",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "serious",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"text": "林楚汐指尖微顿险些收伞掩卷，谢清秋却早已把两只热茶推了过来：「一位借药方接济边民，一位藏古剑伪作抄书女，连我都偷偷抄了一整本门人脉案暗记……今晚咱们三人算平手如何？」",
			},
			{
				"kind": "monologue",
				"speaker": "江砚秋",
				"npc_id": "chuxi",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "（屋外恰巧巡夜经过的江砚秋听见竹屋内忽然低笑一片，还只当三位姑娘又在分吃茶点，哪里想到全书最密的三份底牌方才已在茶香里亮了半寸。）",
			},
			{
				"speaker": "唐小棠",
				"npc_id": "xiaotang",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "三人各自把竹签压回案角立下秘约：往后江湖风急，若撞破谁藏得太辛苦的秘密，便先不问来历，替她遮上半伞风雪。",
			},
		],
		"choices": [
			{
				"label": "江砚秋推门送进一盘热栗子，笑着装作什么都没听见",
				"react_beats": [
					{
						"speaker": "谢清秋 · 林楚汐 · 唐小棠",
						"npc_id": "xie_qingqiu",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "heart",
						"text": "三人同时收起桌角暗卷接过热栗，谢清秋轻笑一叹：「有这样浑厚实在却肯替人挡风的师兄在，倒是我们的造化。」",
					},
				],
			},
			{
				"label": "留下一句传信竹哨，许诺以后有难可直摇两声叫人",
				"react_beats": [
					{
						"speaker": "林楚汐",
						"npc_id": "chuxi",
						"hero_expr": "proud",
						"npc_expr": "shy",
						"npc_emote": "heart",
						"text": "楚汐把竹哨小心收入青布香囊，唐小棠立刻抢先盖章：「一言为定，欠账全记在小师弟身上！」",
					},
				],
			},
		],
		"finish_label": "★ 合卷 · 收录《藏经斋夜捉暗手》 ▶",
	},
	"story_ensemble_wanli_scabbard": {
		"chapter": "人物群像 · 锦里围炉",
		"title": "万里桥典鞘换酒",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_wanli.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "hongying",
				"hero_expr": "neutral",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "锦里初雪微寒，醉仙居老灶火锅红油翻浪，莫笑生偏挑最当街的那张八仙桌坐定，袖口露着裂纹白瓷面角。",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "serious",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"fx": "shake",
				"text": "祝红缨拎着两坛川西烈酒大步砸上桌面，嘴上骂着疯子赊账不还，目光却死死锁着他袖边那半片青铜旧印。",
			},
			{
				"speaker": "莫笑生",
				"npc_id": "moxiaosheng",
				"hero_expr": "determined",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "莫笑生拎起酒碗偏先敬向柜台后的老掌柜笑道：「观涛叔，您那口擦了三十年从不出鞘的古铜剑，配得上今夜这桌好戏吗？」",
			},
			{
				"speaker": "观涛叔",
				"npc_id": "uncle_guantao",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "观涛叔头也不抬继续抹着陈木柜台，声音沙重如磨铁：「少拿花哨试探这间铺子。蜀南死士还欠不欠青城的人情——敢掀桌就亮刃说话！」",
			},
			{
				"kind": "monologue",
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "thoughtful",
				"npc_expr": "shy",
				"npc_emote": "heart",
				"text": "（红缨眼眶猛地一热——原来每日算账总是反复念她少斤两的老掌柜，竟一直用这条旧伤腿替半个赤卫军守着成都后门。）",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "hongying",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "提着两捆青菜推门进来的江砚秋停在门槛边，却被一桌三人同时招手喊去添碗——那一夜火炉白雾里，三方各自收起了三分杀气。",
			},
		],
		"choices": [
			{
				"label": "举碗替三方满上辣酒，请观涛叔再唱一段川西老曲",
				"react_beats": [
					{
						"speaker": "祝红缨 · 莫笑生",
						"npc_id": "hongying",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "红缨率先端碗干尽一盏，连一向冷笑世人的莫笑生也不自觉合上扇子，在热辣火锅气里安静听了半首蜀道夜雨歌。",
					},
				],
			},
			{
				"label": "悄悄在桌底放下一枚蜀山平安结，当作今夜停战之信",
				"react_beats": [
					{
						"speaker": "莫笑生",
						"npc_id": "moxiaosheng",
						"hero_expr": "proud",
						"npc_expr": "sad",
						"npc_emote": "drop",
						"text": "莫笑生拎起那枚不起眼的青丝结看了一瞬，难得正色收入怀中：算我欠这碗热汤一次，将来天衡台上见真章。",
					},
				],
			},
		],
		"finish_label": "★ 合卷 · 收录《万里桥典鞘换酒》 ▶",
	},
	"story_ensemble_umbrella_and_wine": {
		"chapter": "人物群像 · 双姝夜话",
		"title": "听雨伞与红缨酒",
		"backdrop": "res://assets/art/battle_plates/plate_tingyu_rain.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "chuxi",
				"hero_expr": "neutral",
				"npc_expr": "happy",
				"npc_emote": "none",
				"text": "西湖夜雨沙沙敲着听雨阁竹檐，林楚汐刚把湿透的旧抄本铺在炭盆旁烘干，门帘却一阵烈风掀开，祝红缨拎着两坛川西陈酒大步迈了进来。",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "surprised",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "祝红缨震落肩头雨水畅快大笑：「孤山书肆冷得像冰屋，喝口姑奶奶从锦里背来的烧刀子，比什么药炉都暖手！」",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "serious",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"text": "林楚汐接酒时指尖轻轻一顿，目光落在红缨火红短打左袖下隐隐渗出的细密布条，一言不发便取出青瓷瓶与干净药帕递去：「别再瞒着伤势硬撑了。」",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "thoughtful",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "祝红缨正想打哈哈遮过去，指节却顺势叩了叩门边那柄青荷油纸伞沉如铁柱的伞骨笑道：「好一个弱不禁风的小抄书妹——这伞里藏着的剑气，够斩断西湖十座竹排啦！」",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "proud",
				"npc_expr": "shy",
				"npc_emote": "heart",
				"text": "林楚汐耳尖微红轻声低语：「这伞平时只替自己人遮雨，唯独真到退无可退时，才会向恶徒抽剑。」两人相视一笑，一盏冷茶碰上一碗烈酒。",
			},
			{
				"kind": "monologue",
				"speaker": "江砚秋",
				"npc_id": "hongying",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "（提着热茶赶回阁中的江砚秋停在竹阶前，看着一个握紧酒碗、一个轻拢青伞并肩取暖的背影，第一次心中泛暖——江南蜀中双剑原是一路同行人。）",
			},
		],
		"choices": [
			{
				"label": "替两位姑娘换上一盘热茶点，笑问这伞剑与红缨枪究竟谁先出招",
				"react_beats": [
					{
						"speaker": "林楚汐 · 祝红缨",
						"npc_id": "chuxi",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "祝红缨哈哈一笑搭住楚汐肩头：「自然是姑奶奶红缨枪先撕开铁阵，小楚汐紧跟在后用清澜剑替咱两人收尾断后！」",
					},
				],
			},
			{
				"label": "许诺往后无论西湖夜雨还是锦里雪风，都由自己来守住身侧阵角",
				"react_beats": [
					{
						"speaker": "林楚汐 · 祝红缨",
						"npc_id": "hongying",
						"hero_expr": "proud",
						"npc_expr": "shy",
						"npc_emote": "heart",
						"text": "红缨嘴上打趣他木头学坏了，却与楚汐一同收起笑闹认真点首：「记住你今夜立下的约——天衡台风雪再烈，少一个人都不许先退。」",
					},
				],
			},
		],
		"finish_label": "★ 合卷 · 收录《听雨伞与红缨酒》 ▶",
	},
	"story_ensemble_qingcheng_embers": {
		"chapter": "人物群像 · 师门旧叹",
		"title": "青城残火夜",
		"backdrop": "res://assets/art/battle_plates/plate_qingcheng_gate.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "yezhixian",
				"hero_expr": "serious",
				"npc_expr": "sad",
				"npc_emote": "none",
				"text": "细雨寒夜，蜀山听雨廊前青石阶忽然被人放下一份染着半点焦灰与金漆的杂剧戏折，旁侧还压着半本抄录密密麻麻的天衡盟暗账。",
			},
			{
				"speaker": "莫笑生",
				"npc_id": "moxiaosheng",
				"hero_expr": "surprised",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "紫墨戏袍的莫笑生斜倚廊外老松笑意薄凉：「叶掌门，当年清规堂冲天大火里您暗送我半口真气保命——这半本天衡暗账算连本带利还清，可不欠蜀山人情了。」",
			},
			{
				"speaker": "叶知闲",
				"npc_id": "yezhixian",
				"hero_expr": "serious",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"text": "叶知闲拎起残卷轻按长须长叹：「莫笑生啊莫笑生……当年烧掉的何止清规堂瓦梁。可叹了那副原本通透干净的青城灵气。」",
			},
			{
				"speaker": "莫笑生",
				"npc_id": "moxiaosheng",
				"hero_expr": "determined",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "莫笑生指尖绯红傀儡丝骤然绷直，笑面遮不住眼底烈火：「少讲长辈旧情！那夜青城长老满口仁义却出卖依附小派时，正道便只剩一张画皮——我倒要亲自试试，您最看重的小弟子江砚秋在绝境下，是不是也只会戴着面具求全！」",
			},
			{
				"speaker": "叶知闲",
				"npc_id": "yezhixian",
				"hero_expr": "determined",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "叶知闲手中青松古木剑稳稳点地三寸青苔，清亮声压过檐前暴雨：「正道门墙里确实出过欺世之徒，却从来不曾灭尽护人的剑骨。砚秋这孩子心里自有一杆称，不必你用火来试。」",
			},
			{
				"kind": "monologue",
				"speaker": "江砚秋",
				"npc_id": "yezhixian",
				"hero_expr": "thoughtful",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "（暗立廊柱后听完全程的江砚秋悄然握紧手中木剑——难怪恩师平日从未轻言批评青城旧案，原来他老人家心里装的不只蜀山一门。）",
			},
		],
		"choices": [
			{
				"label": "走上前替恩师递上热茶，坦言自己从不畏惧莫笑生的戏本试探",
				"react_beats": [
					{
						"speaker": "叶知闲",
						"npc_id": "yezhixian",
						"hero_expr": "proud",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "叶知闲接过粗瓷热茶微笑点头：「剑锋遇到硬石才会磨出真正亮光。无论他怎么出题，你只管守住脚下这三寸干净。」",
					},
				],
			},
			{
				"label": "细看暗账上留下的朱批印痕，记下救回迷途故心的可能",
				"react_beats": [
					{
						"speaker": "叶知闲",
						"npc_id": "yezhixian",
						"hero_expr": "thoughtful",
						"npc_expr": "sad",
						"npc_emote": "drop",
						"text": "叶知闲低声叹息：「莫笑生若真想灭蜀山，今晚递来的便不是暗账而是暗器了——有朝一日能震碎那张笑面，或许还能找回一点青城旧声。」",
					},
				],
			},
		],
		"finish_label": "★ 合卷 · 收录《青城残火夜》 ▶",
	},
	"story_ensemble_jinjiang_herb_night": {
		"chapter": "群像合演 · 锦江夜话",
		"title": "锦江夜验百草箱",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_wanli.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "苏阿禾",
				"npc_id": "su_ahe",
				"hero_expr": "serious",
				"npc_expr": "worried",
				"npc_emote": "sweat",
				"text": "子夜细雨落满锦江货栈，苏阿禾举灯拨开药箱夹层：「这几批标着安和药号的干姜底层夹着生铁粉——若照单往边陲荒村寄出去，是要出人命的。」",
			},
			{
				"speaker": "罗松年",
				"npc_id": "luo_songnian",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "罗松年捻起一点受潮草屑放在铜烟杆上轻嗅：「水路松脂混西川官铁油……动手脚的船帮，十有八九跟朝堂私查赤卫旧部脱不了干系。」",
			},
			{
				"speaker": "锦江神射手",
				"npc_id": "jinjiang_archer",
				"hero_expr": "serious",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "栈外瓦檐一声弓弦震响，神射手提箭跃进堂内：「暗哨我已经拿穿云箭逼退两条街——只是半块川军旧木牌露了行迹，再不换船今晚就得硬拼！」",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "祝红缨单脚踩上长凳把玄铁令扣在药秤旁笑道：「算盘声我替你盖着，缺药缺船走蜀南镖局暗线——咱们锦里的人，轮不到外人拿药箱做局！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "su_ahe",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "江砚秋守在栈门雨幕下轻按剑柄，药香、铁味与川蜀辣酒的热气混在一处——这座看似市井的锦官城，原来早就靠他们彼此托底撑着。",
			},
		],
		"choices": [
			{
				"label": "按苏阿禾急单路线连夜换船护药（侠义 · 市井相守）",
				"react_beats": [
					{
						"speaker": "苏阿禾 · 祝红缨",
						"npc_id": "su_ahe",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "heart",
						"text": "药秤敲定暗账、镖车顶雨启行，天亮前整批干净药散已稳稳送出万里桥南渡。",
					},
				],
			},
			{
				"label": "随锦江神射手反设空箱引出私盐铁手（机警 · 以箭追源）",
				"react_beats": [
					{
						"speaker": "锦江神射手 · 罗松年",
						"npc_id": "jinjiang_archer",
						"hero_expr": "proud",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "两枝响箭震落黑手腰牌，顺着水路账目追下去，天衡暗桩又被斩断一环。",
					},
				],
			},
		],
		"finish_label": "★ 合卷 · 收录《锦江夜验百草箱》 ▶",
	},
	"story_ensemble_westlake_tea_scroll": {
		"chapter": "群像合演 · 断桥茶烟",
		"title": "断桥茶烟护残卷",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_westlake.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "清溪茶博士",
				"npc_id": "tea_doctor",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "秋雨打湿断桥石栏，清溪茶博士故意把滚水铜壶高扬三尺泼出白雾：「几位茶客行色好紧——要打听船期还是找旧书摊，先喝盏凉不透的龙井再说！」",
			},
			{
				"speaker": "柳叔",
				"npc_id": "uncle_liu",
				"hero_expr": "thoughtful",
				"npc_expr": "worried",
				"npc_emote": "sweat",
				"text": "茶烟掩护下，柳叔把两箱用油布包紧的古篆残本推进画舫暗舱，低声叹道：「这回不是寻常书商问价，是带着禁武冷气的北边密探……」",
			},
			{
				"speaker": "西湖琴剑客",
				"npc_id": "xihu_musician",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "亭柱边西湖琴剑客稳稳按住七弦琴，一记无形清音正割断对岸竹梢暗探的帽檐：「柳岸只有茶香与琴声，再往前半步，弦中剑可就不客气了。」",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "林楚汐撑开碧荷油纸伞站在画舫廊口轻声道谢：「若非茶博士的风信、柳叔护书、先生弹琴压阵，楚汐孤身守着这半卷天心剑意，早已撑不过这一秋。」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "tea_doctor",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "茶雾散尽、湖水重明，江砚秋握剑守在柳桥头——所谓江湖文脉，原是一盏热茶、一折旧书与一声清弦共同守下的灯火。",
			},
		],
		"choices": [
			{
				"label": "请茶博士摆三日迷雾茶阵绕开追兵（从容 · 烟火藏锋）",
				"react_beats": [
					{
						"speaker": "清溪茶博士 · 柳叔",
						"npc_id": "tea_doctor",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "长嘴壶水线翻飞间，各路探子全被假舟期引去钱塘南渡，残卷安稳收入听雨阁。",
					},
				],
			},
			{
				"label": "与琴剑客、楚汐合奏定风波惊退竹影暗哨（雅意 · 琴伞和鸣）",
				"react_beats": [
					{
						"speaker": "西湖琴剑客 · 林楚汐",
						"npc_id": "xihu_musician",
						"hero_expr": "proud",
						"npc_expr": "happy",
						"npc_emote": "heart",
						"text": "玉竹笛音合七弦清漪荡过西湖雨面，孤山暗影闻音自散，余韵绕桥三日不绝。",
					},
				],
			},
		],
		"finish_label": "★ 合卷 · 收录《断桥茶烟护残卷》 ▶",
	},
	"story_ensemble_twin_altars_resonance": {
		"chapter": "群像合演 · 剑魄共鸣",
		"title": "双坛剑魄共鸣",
		"backdrop": "res://assets/art/battle_plates/plate_cangxuan_ruins.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "玄霄",
				"npc_id": "xuanxiao",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "清霜漫过古石庭，问天剑灵玄霄凝望手中星铁重剑：「守坛三百年只问剑脊直不直；直到见了今代弟子出蜀护人，才知先祖留坛原不止为了试强弱。」",
			},
			{
				"speaker": "苍玄剑主",
				"npc_id": "cangyuan",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "sparkle",
				"text": "苍玄剑主双罡微收点头接话：「蜀川北辰石与江南苍玄双石今日首次跨云共振——咱们两处恶关摆了百年，偏等出一个肯回头替别人挡雨的少年。」",
			},
			{
				"speaker": "余观涛",
				"npc_id": "guantao",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "余观涛把归茶旧剑插在坛心石隙笑骂：「两位老前辈可别净往自个儿脸上贴金！砚秋那手稳劲，多半是在蜀山松院练枯枝定桩练出来的。」",
			},
			{
				"speaker": "玄霄 · 苍玄剑主",
				"npc_id": "cangyuan",
				"hero_expr": "proud",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "两股跨越百年的剑罡同时震散庭前浮尘：「少废话！且把今日双坛合鸣的剑路记住——无论是萧止戈的封剑大阵，还是北境关外的铁兵，都由今代接过去吧！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "xuanxiao",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "双坛古剑吟声归于掌心，前辈孤守百年的期许与人间温度在此刻合二为一。",
			},
		],
		"choices": [
			{
				"label": "敬告双剑灵：此剑不只断兵，更要护住活在人间烟火里的人",
				"react_beats": [
					{
						"speaker": "玄霄 · 苍玄剑主",
						"npc_id": "xuanxiao",
						"hero_expr": "proud",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "双灵齐声收锋：「好一个护字！双坛石门，今日彻底为你敞开。」",
					},
				],
			},
			{
				"label": "再邀玄霄与苍玄以双罡合力再试一记青松迎锋剑",
				"react_beats": [
					{
						"speaker": "余观涛 · 苍玄剑主",
						"npc_id": "cangyuan",
						"hero_expr": "serious",
						"npc_expr": "happy",
						"npc_emote": "qi",
						"text": "清鸣激荡万里云海，青松剑骨在双罡交击中磨得更加透彻明亮。",
					},
				],
			},
		],
		"finish_label": "★ 合卷 · 收录《双坛剑魄共鸣》 ▶",
	},
	"story_pre_tianheng_eve": {
		"chapter": "天衡前夜 · 众人立誓",
		"title": "天衡灯前拭剑",
		"backdrop": "res://assets/art/battle_plates/plate_tianheng_summit.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "叶知弦",
				"npc_id": "yezhixian",
				"hero_expr": "serious",
				"npc_expr": "worried",
				"npc_emote": "sweat",
				"text": "子夜寒雾压在天衡栈道外，叶知弦拨亮油灯望向昔日同门留下的剑痕：「明日登顶见萧止戈，若他执意启动归寂大阵，这一剑便不再只是门墙切磋。」",
			},
			{
				"speaker": "唐听澜",
				"npc_id": "tinglan",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "唐听澜将九枚青竹袖箭细细扣紧袖筒：「话虽沉重，咱们的退路与暗哨图倒备得周全。师弟只要稳住正中剑线，两翼暗探自有人替你扫清。」",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "determined",
				"npc_expr": "worried",
				"npc_emote": "heart",
				"text": "林楚汐将天心伞骨中那半卷残谱按在掌心，指节微白却语气沉稳：「我不再把伞躲在雨后了。明日天衡石台若起剑鸣，音律护阵由我替你们托底。」",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "proud",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "祝红缨擦亮双股短刀与红缨枪尖，把两碗烈酒推到灯前笑骂：「少说泄气话！赤卫军旧部与蜀山同门今夜都在山下守灯，天亮便一道劈开那座高台！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "yezhixian",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "灯花一爆，四双目光在寒夜里落定在江砚秋肩头——少年缓缓收剑入鞘，只等五更天明上山问剑。",
			},
		],
		"choices": [
			{
				"label": "先邀众人饮尽半碗暖茶，约好山顶互为后背（定心 · 守望）",
				"react_beats": [
					{
						"speaker": "叶知弦 · 众人",
						"npc_id": "yezhixian",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "heart",
						"text": "粗陶茶碗轻碰作响，寒风再紧，灯火围坐的半寸暖意却未曾动摇半丝。",
					},
				],
			},
			{
				"label": "起身连夜校对剑势与阵眼破法，立下天明登坛之约（锐意 · 破阵）",
				"react_beats": [
					{
						"speaker": "祝红缨 · 唐听澜",
						"npc_id": "hongying",
						"hero_expr": "proud",
						"npc_expr": "happy",
						"npc_emote": "qi",
						"text": "油灯下笔墨划出三条破阵路线，每一道锋芒都把同伴留给了彼此。",
					},
				],
			},
		],
		"finish_label": "★ 合卷 · 记下天衡前夜誓言 ▶",
	},
	"story_epilogue_chuxi_umbrella": {
		"chapter": "北关归后 · 烟雨收束",
		"title": "共执青荷伞",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_westlake.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "北关雪散后的第一个江南春雨天，林楚汐没有独自躲在孤山书肆角落，而是撑着那柄修补好的碧荷油纸伞站在断桥石阶旁等归人。",
			},
			{
				"speaker": "西湖琴剑客",
				"npc_id": "xihu_musician",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "西湖琴剑客在画舫檐下抚琴轻笑：「当年天心阁旧抄本里最缺的不是招式，而是收剑之后谁肯听她慢慢说一句体己话——如今这一弦总算补齐了。」",
			},
			{
				"speaker": "柳叔",
				"npc_id": "uncle_liu",
				"hero_expr": "thoughtful",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "柳叔拎着两捆新裱好的江南诗抄走过长堤，难得打趣：「江少侠可别光顾着替她撑伞——旧书肆东边那张抄书桌，我一直替你们留着半边晒墨处呢。」",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"fx": "sword_draw",
				"text": "林楚汐轻轻旋开伞面，清澜旧剑化作雨声里一道温润青光：「天心剑谱本为护生而非争胜。今后江南风急雨密，换我替你挡住半边天。」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "chuxi",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "细雨落在油纸伞面沙沙作响，伞柄处再不觉百钧沉重——原来有人分担的宿命，落进人间便只是温柔烟雨。",
			},
		],
		"choices": [
			{
				"label": "伸手接过半边伞柄，陪她沿着断桥慢慢走回孤山书肆（温存 · 共伞）",
				"react_beats": [
					{
						"speaker": "林楚汐",
						"npc_id": "chuxi",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "heart",
						"text": "她眉眼弯起浅浅一抹笑意，把那只手织菖蒲香囊重新系回你腰间剑穗旁。",
					},
				],
			},
			{
				"label": "约定开春在听雨阁设琴剑义塾，将天心音律传与护乡少年（传道 · 护生）",
				"react_beats": [
					{
						"speaker": "林楚汐 · 西湖琴剑客",
						"npc_id": "xihu_musician",
						"hero_expr": "proud",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "柳岸笛声伴琴韵荡开，当年深藏避世的奇书，终于化作护佑水乡的新灯。",
					},
				],
			},
		],
		"finish_label": "★ 收束 · 收录《共执青荷伞》 ▶",
	},
	"story_epilogue_hongying_redguard": {
		"chapter": "北关归后 · 烈焰归乡",
		"title": "赤卫归乡簿",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_wanli.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "北境定边回到成都锦里那夜，祝红缨把醉仙居二楼全包下来点亮灯笼，桌案上摊开一叠厚厚的青布账簿——不再是暗账，而是各地战死赤卫孤老的安家田契。",
			},
			{
				"speaker": "苏阿禾",
				"npc_id": "su_ahe",
				"hero_expr": "thoughtful",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "苏阿禾拎着药箱挨桌把脉笑着摇头：「这几年你夜里替别人挡刀留下的暗伤，半本医案都写满了。往后若再敢一个人偷偷去边村送银两，我先把你酒坛没收！」",
			},
			{
				"speaker": "罗松年",
				"npc_id": "luo_songnian",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "qi",
				"text": "锦里镖师罗松年和锦江守桥箭手一同拱手抱拳：「少东家，蜀南三十二处旧商栈都挂回赤卫新旗啦！大伙儿不再躲在暗巷认令牌，往后堂堂正正押镖护商！」",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "jinjiang_archer",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"fx": "sword_draw",
				"text": "祝红缨把那块传了数代的青铜玄铁令搁在火锅铜炉旁笑道：「江砚秋，从前我只敢自己顶在前面当恶女掌柜，如今这坛热酒敬给并肩回来的所有人！」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "hongying",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "heart",
				"text": "红油老灶翻涌、漫街银杏微黄，昔日背负千钧秘密的赤卫首领，终于在人间烟火里露出了不必伪装的痛快笑声。",
			},
		],
		"choices": [
			{
				"label": "替她接过下一月往返边村的护送镖旗，约好双剑双刀同路（担当 · 同行）",
				"react_beats": [
					{
						"speaker": "祝红缨",
						"npc_id": "hongying",
						"hero_expr": "proud",
						"npc_expr": "happy",
						"npc_emote": "heart",
						"text": "她一脚踩上长凳举碗大笑，眼底却亮得比满街灯笼还要柔和：「好小子，这趟长镖算你入伙！」",
					},
				],
			},
			{
				"label": "请苏阿禾先替她调理肩背旧伤，再开坛设席（护短 · 相顾）",
				"react_beats": [
					{
						"speaker": "祝红缨 · 苏阿禾",
						"npc_id": "su_ahe",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "heart",
						"text": "她嘴上抱怨医师管得太宽，却难得安静坐回竹椅上伸出左腕，任暖风把酒香吹满锦里小院。",
					},
				],
			},
		],
		"finish_label": "★ 收束 · 收录《赤卫归乡簿》 ▶",
	},
	"story_epilogue_moxiaosheng_unmasked": {
		"chapter": "北关归后 · 戏面碎雪",
		"title": "青城雪卸面",
		"backdrop": "res://assets/art/battle_plates/plate_qingcheng_gate.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "莫笑生",
				"npc_id": "moxiaosheng",
				"hero_expr": "thoughtful",
				"npc_expr": "worried",
				"npc_emote": "sweat",
				"text": "青城山外石阶覆了薄雪，那半张裂开的旧白瓷面具静静搁在当年旧律堂烧焦的石碑前——莫笑生第一次没有施展变脸手法，任寒风吹过眉眼旧疤。",
			},
			{
				"speaker": "叶知弦",
				"npc_id": "yezhixian",
				"hero_expr": "serious",
				"npc_expr": "thoughtful",
				"npc_emote": "none",
				"text": "叶知弦将青城当年被掩盖的故人名录重新刻入蜀山义碑，低声开口：「当年出卖同道的几位旧长老已依律废去名号。你还肯再看一次这山门春绿吗？」",
			},
			{
				"speaker": "陆沉舟",
				"npc_id": "lu_chenzhou",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "断臂大师兄陆沉舟抱剑立在雪松下补了一句：「疯戏子闹够了也该记得，江湖不只有戴着画皮谈仁义的人——至少北关那一夜，咱们没拿同伴换体面。」",
			},
			{
				"speaker": "莫笑生",
				"npc_id": "moxiaosheng",
				"hero_expr": "determined",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "莫笑生把指尖最后几缕绯红傀儡丝抛进松火炭盆里，扯起嘴角冷笑却不再带刺：「戏台拆了，面具碎了。往后我只当个挑刺的看客——江砚秋，你的剑可别让我看笑话。」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "moxiaosheng",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "紫墨戏袍转过山门弯道渐行渐远，这一次，雪地里留下的再不是鬼影戏步，而是堂堂正正的一串青城直步足印。",
			},
		],
		"choices": [
			{
				"label": "拱手送行，邀他明年桂花节再来锦里看一出不用戴面的真戏（坦荡 · 相知）",
				"react_beats": [
					{
						"speaker": "莫笑生",
						"npc_id": "moxiaosheng",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "山腰雾气里飘回一声极轻的应答，那人未曾回头，却抬手抛回半截平安木牌。",
					},
				],
			},
			{
				"label": "把白瓷碎面封存蜀山旧藏阁，记住江湖曾有过的裂痕（明鉴 · 警醒）",
				"react_beats": [
					{
						"speaker": "叶知弦 · 陆沉舟",
						"npc_id": "yezhixian",
						"hero_expr": "serious",
						"npc_expr": "serious",
						"npc_emote": "qi",
						"text": "师门松风重新吹过山碑，唯有不回避过往旧尘，后辈的剑才立得稳当。",
					},
				],
			},
		],
		"finish_label": "★ 收束 · 收录《青城雪卸面》 ▶",
	},
	"story_epilogue_xiaozhige_broken_blade": {
		"chapter": "北关归后 · 止戈守碑",
		"title": "无锋守北碑",
		"backdrop": "res://assets/art/battle_plates/plate_north_pass_snow.webp",
		"allow_skip": true,
		"beats": [
			{
				"speaker": "萧止戈",
				"npc_id": "xiaozhige",
				"hero_expr": "serious",
				"npc_expr": "worried",
				"npc_emote": "none",
				"text": "北关大战尘埃落定，萧止戈亲手散去天衡盟秘库印信，把那柄无锋玄铁重剑斜插在塞北风雪里的无名义士碑旁——剑身沉凝如山，再不指向任何江湖同道。",
			},
			{
				"speaker": "苍玄剑主",
				"npc_id": "cangyuan",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "苍玄剑主驻足石碑前望了一阵长风，终是长叹：「你前半生太想替天下人折断锋刃，却忘了风雪真到家门口时，正是这身铁骨才护得住身后村镇。」",
			},
			{
				"speaker": "余观涛",
				"npc_id": "guantao",
				"hero_expr": "happy",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "余观涛把一壶尚温的蜀地老茶放在碑座旁淡淡道：「朝堂文书我都替你接回来了——用不着靠伏法寻死洗清名声，留在这北关替守边民兵修十年城墙刀枪，方算补清前过。」",
			},
			{
				"speaker": "萧止戈",
				"npc_id": "xiaozhige",
				"hero_expr": "determined",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "玄袍老者缓缓望向东方蜀道，良久才向江砚秋沉沉一礼：「江小友，我败给你的不是一招两式……是你教我看见，止戈之剑原来也可以握在守灯人手里。」",
			},
			{
				"speaker": "江砚秋",
				"npc_id": "xiaozhige",
				"hero_expr": "proud",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "北风卷雪掠过无锋重剑，曾差点冻结半个武林的绝世剑宗，终于在北关边墙下寻到了真正的归处。",
			},
		],
		"choices": [
			{
				"label": "将边防各派轮番守关的名册交托给他，让“止戈”真正护住北境苍生（济世 · 承志）",
				"react_beats": [
					{
						"speaker": "萧止戈",
						"npc_id": "xiaozhige",
						"hero_expr": "proud",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "他双手接过染尘的守关名册，眼底数十年的冰霜终于化开一分微亮。",
					},
				],
			},
			{
				"label": "约他每逢冬至归蜀问茶，把两代剑心的是非留待炉火边慢慢讲清（释怀 · 问剑）",
				"react_beats": [
					{
						"speaker": "萧止戈 · 余观涛",
						"npc_id": "guantao",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "塞北的风声虽冷，山南却已留了一座温茶的炭炉，等每一位迷途回头者归来。",
					},
				],
			},
		],
		"finish_label": "★ 收束 · 收录《无锋守北碑》 ▶",
	},
	"story_ch7_three_heroines_eve": {
		"chapter": "第七章前夜 · 群芳雪夜三约",
		"title": "群芳 · 雪夜三约（天衡山脚客栈偏室）",
		"backdrop": "res://assets/art/battle_plates/plate_tianheng_summit.webp",
		"cg_path": "res://assets/art/ending_cgs/cg_story_villains_showdown.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "旁白（风雪偏室）",
				"npc_id": "tinglan",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "天衡山脚客栈偏室，火盆劈爆作响。江砚秋此时正留于院外整备行囊，并不在场；屋内油灯下，沈听岚、祝红缨与林楚汐三人首次齐坐定计。",
			},
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "serious",
				"npc_expr": "determined",
				"npc_emote": "qi",
				"text": "「上台之后，若仍按旧例等名门先开口，莫笑生只会借着这层假体面反咬一口。」听岚先将抄正的师父自陈帖推到桌心，「第一手，便由我先念出这封自陈，先拆掉名门遮挡。」",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "serious",
				"npc_expr": "determined",
				"npc_emote": "sparkle",
				"text": "「第二手，名册与证词不能再交到旁人手里。」楚汐摊开那叠写着天心遗孤真名的证词副本，「即便暗账被撕或被毁，这份亲笔名录足以当场抢回作证的主动。」",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "serious",
				"npc_expr": "determined",
				"npc_emote": "qi",
				"fx": "sword_draw",
				"text": "「第三手最简明——」红缨一声清响将赤卫玄铁令拍上桌沿，又低声把先父遗言托付清楚：「明日登台我先钉令逼萧止戈解封商栈与工匠铁器；若他不肯收手，赤卫三十二间商栈便从今夜起停调北军军草！」",
			},
			{
				"speaker": "祝红缨 · 林楚汐",
				"npc_id": "hongying",
				"hero_expr": "thoughtful",
				"npc_expr": "sad",
				"npc_emote": "drop",
				"text": "正事定妥，偏室松泛下来。祝红缨看着眼前面生的黑衣姑娘忽然问起十年前父亲在船篓里到底说了什么；林楚汐放下茶盏轻声复述出那句颤抖的话：「他说——『小女娃再往里缩缩，快压坏老子给女儿买的糖了。』」",
			},
			{
				"speaker": "【旁白】",
				"kind": "narration",
				"npc_id": "chuxi",
				"hero_expr": "happy",
				"npc_expr": "neutral",
				"npc_emote": "sparkle",
				"text": "祝红缨先是静了半息随后大笑出泪，推开木门蹲在雪地里闷了许久。翌日清晨上山前，江砚秋解开马背绑绳才发觉里头被悄悄塞进了一包冰硬的川西麦芽糖——而另一包，正稳稳落在林楚汐的行囊夹层里。",
			},
			{
				"speaker": "沈听岚 · 祝红缨 · 林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "determined",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "「私怨归私怨，山河大局无门槛。」三盏热茶碰响半声，雪夜之外马鸣隐隐传来，天衡绝顶已在眼前。",
			},
		],
		"finish_flags": {"rm_three_eve_done": true},
		"finish_msg": "【群芳·雪夜三约】三计已定，主线同盟稳固，准备共赴天衡绝顶！",
		"finish_label": "★ 三计已定 · 共赴天衡绝顶 ▶",
	},
	"story_ch7_post_resolution": {
		"chapter": "第七章终局 · 绝顶心境选定",
		"title": "雪停云散 · 前路与前过",
		"backdrop": "res://assets/art/battle_plates/plate_tianheng_summit.webp",
		"allow_skip": false,
		"beats": [
			{
				"speaker": "江砚秋",
				"npc_id": "tinglan",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "天衡双煞剑势已止，雪阶风止。可这一路走来所落下的心尘与旧伤，此刻就横在众人眼前。",
			},
		],
		"choices": [
			{
				"label": "★ 守正前行 · 前往【承诺场·绝顶雪阶下】 ▶",
				"flags": {"rm_active": true, "rm_dark_iron": false, "rm_dark_opera": false},
				"finish_msg": "心归正道，踏向绝顶雪阶【承诺场】！",
			},
		],
	},
	"story_shushan_cangjing": {
		"chapter": "蜀山秘境 · 藏经松阁",
		"title": "藏经松阁 · 墨剑论经",
		"backdrop": "res://assets/art/battle_plates/plate_shushan_cangjing.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "situ_qingmo",
				"hero_expr": "neutral",
				"npc_expr": "happy",
				"npc_emote": "none",
				"text": "巳时晨光穿松过叶，银杏金雨飘落藏经阁前青石坪。守阁数十载的宿老司徒清墨正与掌门叶知闲围案校勘《蜀道残谱》。",
			},
			{
				"speaker": "司徒清墨",
				"npc_id": "situ_qingmo",
				"hero_expr": "thoughtful",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "司徒清墨合起古竹简淡笑：「纸上剑理终归是墨痕。叶师兄说你定桩稳当，老夫今日偏想瞧瞧，墨韵青石坪上你接得住几行残谱！」",
			},
			{
				"speaker": "叶知闲",
				"npc_id": "yezhixian",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "none",
				"text": "叶知闲抚须微笑步入石坪东侧：「今日我也陪清墨师弟过两招——砚秋、云舟，且借墨韵回气移步，莫滞于招式字面。」",
			},
			{
				"speaker": "顾云舟",
				"npc_id": "yunzhou",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "顾云舟折扇一收压低声音：「掌门与司徒宿老联手考校，机会难得！站定藏经墨韵格回气换位，可破双老连环剑意！」",
			},
		],
		"choices": [
			{
				"label": "以文印剑，先抢藏经墨韵格蓄气拆解古谱",
				"react_beats": [
					{
						"speaker": "司徒清墨",
						"npc_id": "situ_qingmo",
						"hero_expr": "serious",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「好眼力！清风翻简，且接我一式墨简穿云！」",
					},
				],
			},
			{
				"label": "与顾云舟分左右翼互守，先试掌门平心定桩",
				"react_beats": [
					{
						"speaker": "叶知闲",
						"npc_id": "yezhixian",
						"hero_expr": "serious",
						"npc_expr": "serious",
						"npc_emote": "qi",
						"text": "叶知闲长剑轻鸣，青松剑势悄然铺开整个石坪。",
					},
				],
			},
		],
		"finish_label": "★ 拔剑论经 · 藏经松阁 ▶",
	},
	"story_shushan_jianzhong": {
		"chapter": "蜀山秘境 · 剑陵断崖",
		"title": "剑陵断崖 · 残剑问心",
		"backdrop": "res://assets/art/battle_plates/plate_shushan_jianzhong.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "li_cangya",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "暮霞将残剑云台染成沉金，崖边数十柄无主古剑随山风齐声低鸣。守陵狂客厉苍崖背负玄铁阔刃，独坐碑石之下。",
			},
			{
				"speaker": "厉苍崖",
				"npc_id": "li_cangya",
				"hero_expr": "thoughtful",
				"npc_expr": "angry",
				"npc_emote": "qi",
				"text": "厉苍崖猛然拔剑顿石，火星四溅：「这些葬在崖上的前辈，哪个当年不曾骄傲自夸？说！你们小辈练剑，是为青史虚名，还是敢替身后人挡刃！」",
			},
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "沈听岚踏前半步横起寒霜剑：「剑陵古剑沉睡多年，怎容只凭空口争论——厉前辈，请以剑锋来验蜀山弟子的脊梁！」",
			},
			{
				"speaker": "厉苍崖",
				"npc_id": "li_cangya",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "厉苍崖仰天朗喝：「好硬气！踏上古剑共鸣格便锋锐暴增、破绽亦显——有胆便正面接我裂云重斩！」",
			},
		],
		"choices": [
			{
				"label": "踏上古剑共鸣格抢攻破防，正面印证剑骨",
				"react_beats": [
					{
						"speaker": "厉苍崖",
						"npc_id": "li_cangya",
						"hero_expr": "serious",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「痛快！满崖残剑替我们击节，看刃！」",
					},
				],
			},
			{
				"label": "请沈听岚守住左翼协防，待重斩落空反击",
				"react_beats": [
					{
						"speaker": "沈听岚",
						"npc_id": "tinglan",
						"hero_expr": "serious",
						"npc_expr": "serious",
						"npc_emote": "none",
						"text": "寒霜剑意掠过残碑，双剑一左一右锁住厉苍崖来路。",
					},
				],
			},
		],
		"finish_label": "★ 残剑问心 · 剑陵断崖 ▶",
	},
	"story_shushan_waterfall": {
		"chapter": "蜀山秘境 · 飞瀑洗剑潭",
		"title": "飞瀑洗剑潭 · 三峡试波",
		"backdrop": "res://assets/art/battle_plates/plate_shushan_waterfall.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "canglan_ke",
				"hero_expr": "neutral",
				"npc_expr": "happy",
				"npc_emote": "none",
				"text": "双道白练飞瀑自绝壁倾落而下，潭水石坪泛起清冽虹雾。一名靛青劲装、佩分水青锋的侠客正踏水试剑。",
			},
			{
				"speaker": "苍澜客",
				"npc_id": "canglan_ke",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "苍澜客收剑抱拳朗笑：「在下三峡苍澜客，逆三峡急流而来，特借贵派洗剑潭试一试『借水推浪』与蜀山定桩谁更稳当！」",
			},
			{
				"speaker": "沈听岚",
				"npc_id": "tinglan",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "沈听岚低声提醒：「潭边湿石极易滑步，震退多出半尺距离，若逼近水沿还要吃激浪暗伤——切记护稳后背。」",
			},
			{
				"speaker": "苍澜客",
				"npc_id": "canglan_ke",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "「听闻二位皆是后山松崖俊才，今日不比生死，只论谁先把谁震进虹雾潭波里——请！」",
			},
		],
		"choices": [
			{
				"label": "借洗剑湿石震退效果，反客为主逼其退水",
				"react_beats": [
					{
						"speaker": "苍澜客",
						"npc_id": "canglan_ke",
						"hero_expr": "serious",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「哈哈哈！就喜欢这股借势反推的干脆劲儿！」",
					},
				],
			},
			{
				"label": "稳据石坪内侧步位，以寒霜剑气化开水势",
				"react_beats": [
					{
						"speaker": "沈听岚",
						"npc_id": "tinglan",
						"hero_expr": "serious",
						"npc_expr": "serious",
						"npc_emote": "none",
						"text": "水雾随双剑寒意分作两道白练，切磋一触即发！",
					},
				],
			},
		],
		"finish_label": "★ 虹雾试波 · 飞瀑洗剑潭 ▶",
	},
	"story_shushan_snow_peak": {
		"chapter": "蜀山秘境 · 瑶雪观星台",
		"title": "瑶雪观星台 · 双宗论道",
		"backdrop": "res://assets/art/battle_plates/plate_shushan_snow_peak.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "xuanxiao",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "子时雪霁，寒月悬于青铜浑天仪正上方。蜀山师叔余观涛与青城掌律玄霄负手并立雪松旁，石桌上两盏热茶白烟微散。",
			},
			{
				"speaker": "玄霄",
				"npc_id": "xuanxiao",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "玄霄眸色清冷：「蜀山与青城同饮巴山雪水，然法度各异。观涛兄既夸此子可担大事，不如今夜你我联手一验他寒月定力。」",
			},
			{
				"speaker": "余观涛",
				"npc_id": "uncle_guantao",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "余观涛哈哈一笑抚须：「正合我意！砚秋、云舟，别嫌师叔偏心——星台寒罡能助你护体回气，接住两派宗师十招便算过关！」",
			},
			{
				"speaker": "顾云舟",
				"npc_id": "yunzhou",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "drop",
				"text": "顾云舟深吸一口寒气握紧长剑：「蜀山青城两位宗师同阵……这一战定要步步为营！」",
			},
		],
		"choices": [
			{
				"label": "占据星台寒罡格稳守回气，先破玄霄护盾",
				"react_beats": [
					{
						"speaker": "玄霄",
						"npc_id": "xuanxiao",
						"hero_expr": "serious",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「不错！心若明镜，方能看清星铁剑路——接剑！」",
					},
				],
			},
			{
				"label": "与云舟配合游走拆招，先引开师叔松涛震岳",
				"react_beats": [
					{
						"speaker": "余观涛",
						"npc_id": "uncle_guantao",
						"hero_expr": "serious",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「机灵小子！看师叔这套青松镇山剑！」",
					},
				],
			},
		],
		"finish_label": "★ 月夜论道 · 瑶雪观星台 ▶",
	},
	"story_shushan_alchemy": {
		"chapter": "蜀山秘境 · 丹霞炼炉坪",
		"title": "丹霞炼炉坪 · 护鼎试火",
		"backdrop": "res://assets/art/battle_plates/plate_shushan_alchemy.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "chisong_zi",
				"hero_expr": "neutral",
				"npc_expr": "angry",
				"npc_emote": "none",
				"text": "申时丹霞暖光洒满炼炉坪，青铜大丹炉紫雾轻升。扛着火纹重药杖的老道赤松子正睁圆双目叉腰立在鼎前。",
			},
			{
				"speaker": "赤松子",
				"npc_id": "chisong_zi",
				"hero_expr": "surprised",
				"npc_expr": "angry",
				"npc_emote": "exclaim",
				"text": "赤松子吹胡子嚷道：「小棠姑娘！你私自给炉引添了两滴百草晨露，差点害老夫这炉九转丹火飘味——想领灵露，先问过我手中重杖！」",
			},
			{
				"speaker": "唐小棠",
				"npc_id": "xiaotang",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "唐小棠吐吐舌头躲到江砚秋身侧：「师叔明明闻出药香更醇了，就是嘴硬想拉师兄过招活动筋骨！师兄快帮我赢下这坛丹露！」",
			},
			{
				"speaker": "赤松子",
				"npc_id": "chisong_zi",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "赤松子咧嘴一笑抡起药杖：「丹火烈锋格越战越盛还能回气血——来，让我瞧瞧你护师妹的剑有多硬！」",
			},
		],
		"choices": [
			{
				"label": "踏上丹火烈锋格正面硬刚，替小棠讨回灵露",
				"react_beats": [
					{
						"speaker": "赤松子",
						"npc_id": "chisong_zi",
						"hero_expr": "serious",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「好！炉火盛，人更盛——看杖！」",
					},
				],
			},
			{
				"label": "请小棠银针牵制后排司火师，自己稳防重杖",
				"react_beats": [
					{
						"speaker": "唐小棠",
						"npc_id": "xiaotang",
						"hero_expr": "serious",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「明白！看我一针断他丹砂飞火！」",
					},
				],
			},
		],
		"finish_label": "★ 护鼎试火 · 丹霞炼炉坪 ▶",
	},
	# --- 临安 / 锦官市井支线（源自 story/sub/）---
	"story_sub_hz_liangzhu_dream": {
		"chapter": "临安市井 · 良渚一梦",
		"title": "良渚一梦 · 史前水泽",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_three_pools.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "chuxi",
				"hero_expr": "surprised",
				"npc_expr": "thoughtful",
				"npc_emote": "none",
				"text": "书案上的仿琮玉镇微凉，江砚秋与林楚汐恍惚入梦，眼前化作烟波浩渺的良渚水泽。田埂外风起水凉，背着旧苇席的种稻人稻生正焦急俯察堤脚。",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "林楚汐蹲身按了按湿泥：「土先发凉，暗水已沿稻田水口往里渗。稻生叔守着阿母留下的苇席，怕是一夜都不敢合眼。」",
			},
			{
				"speaker": "林楚汐",
				"npc_id": "chuxi",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "「砚秋，趁天光未亮——我们是先帮稻生垫土护住水口堤脚，还是先帮他把近水一茬早稻抢收上高坡？」",
			},
		],
		"choices": [
			{
				"label": "先垫石封土护住水口，替整片稻泽守住根基",
				"stats": {"cultivation": 2},
				"flags": {"sub_hz_liangzhu_dream_done": true},
				"persona_obs": {"id": "sub_hz_liangzhu_dike", "deltas": {"SN": 1, "JP": 1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_hz_liangzhu_dream", "chapter": 5, "tag": "市井", "summary": "在良渚水泽梦境中偕林楚汐垫石护堤，稳住水口。"},
				"finish_msg": "修为 +2 · 已记下「良渚水泽 · 护堤」见闻。",
				"react_beats": [
					{
						"speaker": "林楚汐",
						"npc_id": "chuxi",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「堤脚稳住了，水声也缓了下来。梦醒之后，这方仿琮玉镇怕是还带着苇草清香。」",
					},
				],
			},
			{
				"label": "先助稻生抢收近水早稻，保住今岁口粮",
				"stats": {"cultivation": 1, "mood": 5},
				"flags": {"sub_hz_liangzhu_dream_done": true},
				"persona_obs": {"id": "sub_hz_liangzhu_harvest", "deltas": {"TF": -1, "EI": 1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_hz_liangzhu_dream", "chapter": 5, "tag": "市井", "summary": "在良渚水泽梦境中偕林楚汐抢收早稻，保住农家生计。"},
				"finish_msg": "修为 +1 · 心情 +5 · 已记下「良渚水泽 · 抢稻」见闻。",
				"react_beats": [
					{
						"speaker": "林楚汐",
						"npc_id": "chuxi",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「稻生连声道谢，把新编的草绳塞给我们记路。原来千里烟波里，人情总比传说更暖。」",
					},
				],
			},
		],
		"finish_label": "★ 收起仿琮梦记 ▶",
	},
	"story_sub_hz_east_lantern": {
		"chapter": "临安市井 · 东岸水路",
		"title": "东岸水路 · 长桥编篮",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_lotus_yard.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "liu_qianshang",
				"hero_expr": "neutral",
				"npc_expr": "happy",
				"npc_emote": "none",
				"text": "柳浪闻莺转过长桥水口，两道水流在石墩旁分合。提着酒葫芦的柳千盏斜倚柳干，朝岸边低头看叶的蒋晓藻与补篮的姚荻青抬了抬下巴。",
			},
			{
				"speaker": "柳千盏",
				"npc_id": "liu_qianshang",
				"hero_expr": "thoughtful",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "柳千盏笑吟吟晃着酒盏：「小友瞧仔仔细细——桥洞里的落叶打转又退回芦脚，柳篮底下的旧孔反倒是用来放水的。世间不少裂口与旧孔，混在一起最难辨。」",
			},
			{
				"speaker": "柳千盏",
				"npc_id": "liu_qianshang",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "none",
				"text": "「趁水面还浅，你打算先帮蒋晓藻清开松枝留记号，还是帮姚荻青沿旧孔补一道柳边？」",
			},
		],
		"choices": [
			{
				"label": "帮蒋晓藻清开外侧断草，插两道短枝记水流",
				"stats": {"body": 2, "silver": 18},
				"flags": {"sub_hz_east_lantern_done": true},
				"persona_obs": {"id": "sub_hz_east_channel", "deltas": {"SN": 1, "TF": 1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_hz_east_lantern", "chapter": 5, "tag": "市井", "summary": "偕柳千盏察长桥水口并插枝留记，助蒋晓藻辨清回水。"},
				"finish_msg": "体魄 +2 · 钱文 +18 · 已记下「东岸水路」见闻。",
				"react_beats": [
					{
						"speaker": "柳千盏",
						"npc_id": "liu_qianshang",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「留一半水草好藏鱼，清一半浅水好行舟。你小子懂得顺势，比我喝的醉荷酿还顺喉！」",
					},
				],
			},
			{
				"label": "帮姚荻青绕过旧孔补牢裂柳，守住姐姐留的法子",
				"stats": {"cultivation": 1, "silver": 18},
				"flags": {"sub_hz_east_lantern_done": true},
				"persona_obs": {"id": "sub_hz_east_basket", "deltas": {"TF": -1, "JP": 1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_hz_east_lantern", "chapter": 5, "tag": "市井", "summary": "偕柳千盏沿旧孔补好裂柳篮，替姚荻青保住疏水旧艺。"},
				"finish_msg": "修为 +1 · 钱文 +18 · 已记下「白堤柳篮」见闻。",
				"react_beats": [
					{
						"speaker": "柳千盏",
						"npc_id": "liu_qianshang",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「旧孔仍在，新边已牢。剑招亦然，留得住旧根基，才接得起新风浪。」",
					},
				],
			},
		],
		"finish_label": "★ 收起东岸水记 ▶",
	},
	"story_sub_hz_north_umbrella": {
		"chapter": "临安市井 · 北岸渡线",
		"title": "北岸渡线 · 纸背旧埠",
		"backdrop": "res://assets/art/battle_plates/plate_hangzhou_autumn_moon.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "shen_qiushui",
				"hero_expr": "neutral",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "孤山北岸的旧纸书棚迎着晚风。纸铺掌柜宋知书将一张薄纸举在夕光下，背面透出一条直抵旧石埠的斜线，偏偏在临水处断了一截。",
			},
			{
				"speaker": "沈秋水",
				"npc_id": "shen_qiushui",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "沈秋水指尖点在严背文摊开的旧校本上：「年款早过今岁新画。原来那截空白不是漏笔，是被大水冲走的旧水埠。」",
			},
			{
				"speaker": "沈秋水",
				"npc_id": "shen_qiushui",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "none",
				"text": "「明早买主便要取纸，纸工还等工钱。江少侠看，是细摹渡线将原纸交还纸工，还是把原图留在铺里、另给买主换新纸？」",
			},
		],
		"choices": [
			{
				"label": "连同断线细摹入校本，原纸归还纸工",
				"stats": {"sword": 2, "mood": 4},
				"flags": {"sub_hz_north_umbrella_done": true},
				"persona_obs": {"id": "sub_hz_north_copy", "deltas": {"SN": -1, "JP": 1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_hz_north_umbrella", "chapter": 5, "tag": "市井", "summary": "偕沈秋水细摹旧埠断线入校本，原纸与工钱一并归还纸工。"},
				"finish_msg": "剑术 +2 · 心情 +4 · 已记下「纸背渡线」见闻。",
				"react_beats": [
					{
						"speaker": "沈秋水",
						"npc_id": "shen_qiushui",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「缺处不补，反见真迹。少侠这份分寸，令沈某佩服。」",
					},
				],
			},
			{
				"label": "原图留铺供路人翻阅，另取新纸交买主",
				"stats": {"cultivation": 2, "mood": 4},
				"flags": {"sub_hz_north_umbrella_done": true},
				"persona_obs": {"id": "sub_hz_north_keep", "deltas": {"EI": 1, "TF": -1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_hz_north_umbrella", "chapter": 5, "tag": "市井", "summary": "偕沈秋水将旧渡原图留在北岸书铺，让过客也能见纸背旧史。"},
				"finish_msg": "修为 +2 · 心情 +4 · 已记下「北岸旧册」见闻。",
				"react_beats": [
					{
						"speaker": "沈秋水",
						"npc_id": "shen_qiushui",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「此后买不起一刀纸的过路人，也能在这檐下看一眼昔年渡口。好一段风雅。」",
					},
				],
			},
		],
		"finish_label": "★ 收起北岸纸记 ▶",
	},
	"story_sub_cd_ferry_lantern": {
		"chapter": "锦官市井 · 合江夜渡",
		"title": "合江夜渡 · 给晚船留盏灯",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_wanli.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "pei_qingci",
				"hero_expr": "neutral",
				"npc_expr": "happy",
				"npc_emote": "none",
				"text": "暮色漫上合江亭两江会流处，送花姑娘白汶鱼拎着小篮候在石埠边，点灯人晁青正将最后一块竹路签系上湿木桩。",
			},
			{
				"speaker": "裴清辞",
				"npc_id": "pei_qingci",
				"hero_expr": "thoughtful",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "裴清辞拂袖低叹：「玉局观重九药市刚散，晚归船户全凭晁青这盏风灯认准回水弯道。江湖剑光千丈，有时还不及渡口一盏稳灯。」",
			},
			{
				"speaker": "裴清辞",
				"npc_id": "pei_qingci",
				"hero_expr": "happy",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "「风起得早，江少侠要帮忙把灯笼再挂高半尺避浪，还是先陪白汶鱼把路签核对清楚、写明停船时辰？」",
			},
		],
		"choices": [
			{
				"label": "垫稳木桩将风灯挂高半尺，让晚船远望不迷",
				"stats": {"cultivation": 2, "silver": 16},
				"flags": {"sub_cd_ferry_lantern_done": true},
				"persona_obs": {"id": "sub_cd_ferry_raise", "deltas": {"SN": 1, "TF": -1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_cd_ferry_lantern", "chapter": 4, "tag": "市井", "summary": "偕裴清辞加固合江亭木桩并挂高风灯，替晚船照亮两江弯道。"},
				"finish_msg": "修为 +2 · 钱文 +16 · 已记下「合江留灯」见闻。",
				"react_beats": [
					{
						"speaker": "裴清辞",
						"npc_id": "pei_qingci",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「灯高一寸，夜渡之人便早一分安心。此情胜似佳诗。」",
					},
				],
			},
			{
				"label": "细核小东门路签与更牌，写明末船靠岸次序",
				"stats": {"sword": 1, "silver": 16},
				"flags": {"sub_cd_ferry_lantern_done": true},
				"persona_obs": {"id": "sub_cd_ferry_tally", "deltas": {"JP": 1, "TF": 1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_cd_ferry_lantern", "chapter": 4, "tag": "市井", "summary": "偕裴清辞核对合江路签与更牌，护送末班渡船有序靠岸。"},
				"finish_msg": "剑术 +1 · 钱文 +16 · 已记下「合江路签」见闻。",
				"react_beats": [
					{
						"speaker": "裴清辞",
						"npc_id": "pei_qingci",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「次序分明，船户不必争渡，白姑娘的花篮也顺顺当当送回了祖母家。」",
					},
				],
			},
		],
		"finish_label": "★ 收起合江灯记 ▶",
	},
	"story_sub_cd_luo_cat": {
		"chapter": "锦官市井 · 罗城檐影",
		"title": "罗城檐影 · 橘猫巡街",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_caotang.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "xiaotang",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "罗城首街的面摊刚揭开蒸笼，一缕麦香顺着青瓦飘散。一只圆滚滚的橘猫轻巧跃下屋檐，乖乖蹲在热气腾腾的炉灶旁。",
			},
			{
				"speaker": "唐小棠",
				"npc_id": "xiaotang",
				"hero_expr": "happy",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "唐小棠双眼一亮，压低声音笑：「师兄快看！罗师傅说它天天闻着面香就来报到，熟客都叫它罗城小巡官呢！」",
			},
			{
				"speaker": "唐小棠",
				"npc_id": "xiaotang",
				"hero_expr": "happy",
				"npc_expr": "thoughtful",
				"npc_emote": "none",
				"text": "「等罗师傅忙完这一锅，咱们是留点温水鱼干放在檐下，还是跟罗师傅打听它平常都去哪几条巷子？」",
			},
		],
		"choices": [
			{
				"label": "静静置一碟温水鱼干，不惊扰这小家伙晒太阳",
				"stats": {"mood": 5, "body": 1},
				"flags": {"sub_cd_luo_cat_done": true},
				"persona_obs": {"id": "sub_cd_cat_quiet", "deltas": {"EI": -1, "TF": -1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_cd_luo_cat", "chapter": 4, "tag": "市井", "summary": "在罗城首街面摊与唐小棠悄悄照料巡街橘猫，偷得半刻闲情。"},
				"finish_msg": "心情 +5 · 体魄 +1 · 已记下「罗城橘猫」见闻。",
				"react_beats": [
					{
						"speaker": "唐小棠",
						"npc_id": "xiaotang",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「它眯着眼蹭了下你的靴边！师兄，这趟下山可真值！」",
					},
				],
			},
			{
				"label": "坐在摊前陪罗师傅聊两句街坊趣事，记下巷口路况",
				"stats": {"mood": 4, "cultivation": 1},
				"flags": {"sub_cd_luo_cat_done": true},
				"persona_obs": {"id": "sub_cd_cat_chat", "deltas": {"EI": 1, "SN": 1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_cd_luo_cat", "chapter": 4, "tag": "市井", "summary": "偕唐小棠在面摊听罗师傅闲话街坊，熟稔罗城巷陌。"},
				"finish_msg": "心情 +4 · 修为 +1 · 已记下「罗城早面」见闻。",
				"react_beats": [
					{
						"speaker": "唐小棠",
						"npc_id": "xiaotang",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「热汤下肚，连赶路的疲乏都没啦！下回咱们还来找这只胖橘猫！」",
					},
				],
			},
		],
		"finish_label": "★ 收起橘猫手札 ▶",
	},
	"story_sub_cd_rain_page": {
		"chapter": "锦官市井 · 一页雨痕",
		"title": "青羊石阶 · 一页雨痕",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_qingyang.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "yunzhou",
				"hero_expr": "neutral",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "骤雨刚停，大西门石工邵砾与补漆工秦芮守在青羊廊檐下，案上一张泛黄的修门记页角被雨水浸晕，老匠人的尺寸墨迹几欲散开。",
			},
			{
				"speaker": "顾云舟",
				"npc_id": "yunzhou",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "顾云舟轻声抚平吸水棉纸：「百花潭边湿气重，这一页记着旧城门榫卯与补漆次序。若不及时抢护，往后重修便少了一份真凭。」",
			},
			{
				"speaker": "顾云舟",
				"npc_id": "yunzhou",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "none",
				"text": "「纸尚潮软，你是要我用干压法先吸干雨痕再补抄一份，还是先请邵砾口述旧工并校对门缝实物？」",
			},
		],
		"choices": [
			{
				"label": "以吸湿棉纸轻压保住原页，再逐字誊抄副本",
				"stats": {"cultivation": 2, "sword": 1},
				"flags": {"sub_cd_rain_page_done": true},
				"persona_obs": {"id": "sub_cd_rain_press", "deltas": {"JP": 1, "SN": -1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_cd_rain_page", "chapter": 4, "tag": "市井", "summary": "偕顾云舟压干并誊抄修门记，替青羊工匠留住原始笔迹。"},
				"finish_msg": "修为 +2 · 剑术 +1 · 已记下「一页雨痕」见闻。",
				"react_beats": [
					{
						"speaker": "顾云舟",
						"npc_id": "yunzhou",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「字迹竟保住九成！旧纸留雨痕，新纸续匠心，两全其美。」",
					},
				],
			},
			{
				"label": "随邵砾核对大西门石缝实物，把实测尺寸补注页背",
				"stats": {"body": 1, "cultivation": 2},
				"flags": {"sub_cd_rain_page_done": true},
				"persona_obs": {"id": "sub_cd_rain_measure", "deltas": {"SN": 1, "TF": 1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_cd_rain_page", "chapter": 4, "tag": "市井", "summary": "偕顾云舟实测石缝尺寸并补注页背，印证修门记旧法。"},
				"finish_msg": "体魄 +1 · 修为 +2 · 已记下「修门实测」见闻。",
				"react_beats": [
					{
						"speaker": "顾云舟",
						"npc_id": "yunzhou",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「纸上得来与手上实量两相印证，往后石工再也不怕风吹雨淋。」",
					},
				],
			},
		],
		"finish_label": "★ 收起修门雨记 ▶",
	},
	"story_sub_cd_two_scales": {
		"chapter": "锦官市井 · 秤上两枚星",
		"title": "大慈药市 · 秤上两枚星",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_wuhou.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "chisong_zi",
				"hero_expr": "neutral",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "大慈寺香药市里药香与松木屑交融。竹秤匠夏松蹙眉盯着一杆旧秤杆，木匠郑槐捧着药匣站在一旁，书舍的交接单上赫然记着两枚并排的秤星。",
			},
			{
				"speaker": "赤松子",
				"npc_id": "chisong_zi",
				"hero_expr": "surprised",
				"npc_expr": "angry",
				"npc_emote": "exclaim",
				"text": "赤松子哼了一声摸着火纹药杖：「药材差半分都能改药性！老夫平生最恨糊涂秤，还好夏松自己先停手喊停核对！」",
			},
			{
				"speaker": "赤松子",
				"npc_id": "chisong_zi",
				"hero_expr": "thoughtful",
				"npc_expr": "happy",
				"npc_emote": "none",
				"text": "「小子，你看是先按重药匣复称补足分量，还是先把交接单上的两枚星痕原样注明、交回书舍留档？」",
			},
		],
		"choices": [
			{
				"label": "当场重称药匣并校齐新秤星，确保无半分亏欠",
				"stats": {"cultivation": 2, "silver": 20},
				"flags": {"sub_cd_two_scales_done": true},
				"persona_obs": {"id": "sub_cd_scales_reweigh", "deltas": {"TF": 1, "JP": 1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_cd_two_scales", "chapter": 4, "tag": "市井", "summary": "偕赤松子当场复称药匣并校齐秤星，护住大慈药市公信。"},
				"finish_msg": "修为 +2 · 钱文 +20 · 已记下「秤上双星」见闻。",
				"react_beats": [
					{
						"speaker": "赤松子",
						"npc_id": "chisong_zi",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「好！秤平心更平，这才是医家与侠客该有的手底功夫！」",
					},
				],
			},
			{
				"label": "保留双星来历并在交接单上详注，让来人自查明白",
				"stats": {"sword": 1, "silver": 20},
				"flags": {"sub_cd_two_scales_done": true},
				"persona_obs": {"id": "sub_cd_scales_note", "deltas": {"SN": -1, "TF": -1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_cd_two_scales", "chapter": 4, "tag": "市井", "summary": "偕赤松子在交接单上详注两枚秤星来历，免生误会。"},
				"finish_msg": "剑术 +1 · 钱文 +20 · 已记下「双星留档」见闻。",
				"react_beats": [
					{
						"speaker": "赤松子",
						"npc_id": "chisong_zi",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「哈哈，倒也细心！把疑处摊在明面上，比遮遮掩掩强上十倍！」",
					},
				],
			},
		],
		"finish_label": "★ 收起药市秤记 ▶",
	},
	"story_sub_cd_brocade_sign": {
		"chapter": "锦官市井 · 一匹锦的落款",
		"title": "柳岸花机 · 一匹锦的落款",
		"backdrop": "res://assets/art/battle_plates/plate_chengdu_brocade.webp",
		"allow_skip": true,
		"beats": [
			{
				"kind": "narration",
				"speaker": "【旁白】",
				"npc_id": "hua_qianluo",
				"hero_expr": "neutral",
				"npc_expr": "serious",
				"npc_emote": "none",
				"text": "锦官织坊的晒锦架在柳风里铺开彩霞。学徒丁素弦攥着一截红线发急，船户孟潮则一笔一划核对收货船簿，只因两包蜀锦模样相近、险些抹掉了织工姓氏。",
			},
			{
				"speaker": "花千络",
				"npc_id": "hua_qianluo",
				"hero_expr": "thoughtful",
				"npc_expr": "serious",
				"npc_emote": "qi",
				"text": "花千络指尖挑起锦边那股细红线冷哼：「丝尾留红线是素弦母亲教的记号。做锦的人熬坏了眼睛，凭什么落款只记坊名、不记手艺人名字？」",
			},
			{
				"speaker": "祝红缨",
				"npc_id": "hongying",
				"hero_expr": "serious",
				"npc_expr": "happy",
				"npc_emote": "sparkle",
				"text": "祝红缨抱臂点头：「这话我爱听！砚秋，趁船还没解缆，你帮孟潮补清这笔落款！」",
			},
		],
		"choices": [
			{
				"label": "逐卷辨明红线记号，将丁素弦姓名端正写入船簿与锦签",
				"stats": {"sword": 2, "silver": 22},
				"flags": {"sub_cd_brocade_sign_done": true},
				"persona_obs": {"id": "sub_cd_brocade_credit", "deltas": {"TF": -1, "JP": 1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_cd_brocade_sign", "chapter": 4, "tag": "市井", "summary": "偕花千络与祝红缨辨明红线记号，在船簿上补齐织工丁素弦落款。"},
				"finish_msg": "剑术 +2 · 钱文 +22 · 已记下「蜀锦落款」见闻。",
				"react_beats": [
					{
						"speaker": "花千络",
						"npc_id": "hua_qianluo",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「红线不乱，名字不埋。少侠这份利落劲儿，值得我织坊送你一寸锦绦。」",
					},
				],
			},
			{
				"label": "请孟潮把往后收货单全改留织工一栏，永不漏名",
				"stats": {"cultivation": 2, "silver": 22},
				"flags": {"sub_cd_brocade_sign_done": true},
				"persona_obs": {"id": "sub_cd_brocade_rule", "deltas": {"SN": -1, "EI": 1}, "phase": "p2"},
				"chronicle_event": {"id": "sub_cd_brocade_sign", "chapter": 4, "tag": "市井", "summary": "偕花千络与祝红缨定下收货单留名新规，长久护住织工署名。"},
				"finish_msg": "修为 +2 · 钱文 +22 · 已记下「柳岸新簿」见闻。",
				"react_beats": [
					{
						"speaker": "祝红缨",
						"npc_id": "hongying",
						"hero_expr": "happy",
						"npc_expr": "happy",
						"npc_emote": "sparkle",
						"text": "「痛快！改一页簿子不算本事，立住往后的规矩才算侠气！」",
					},
				],
			},
		],
		"finish_label": "★ 收起锦坊落款记 ▶",
	},
}


static func _append_l5_confession_beat(d: Dictionary, flags: Dictionary) -> void:
	if d.is_empty() or not RomanceStateCls.has_explicit_romance_state({"flags": flags}):
		return
	var rs_l5: RefCounted = RomanceStateCls.from_flags(flags)
	var ev_l5: Dictionary = rs_l5.call("evaluate") as Dictionary
	var l5_q := str(ev_l5.get("l5_text", ""))
	if not l5_q.is_empty():
		var beats_l5: Array = (d.get("beats", []) as Array).duplicate(true)
		beats_l5.append({
			"speaker": "沈听岚（古坛火堆旁追问）",
			"npc_id": "tinglan",
			"hero_expr": "serious",
			"npc_expr": "serious",
			"npc_emote": "drop",
			"text": l5_q,
		})
		d["beats"] = beats_l5


static func _mapped_ch0_campaign_scene_id(scene_id: String, flags: Dictionary) -> String:
	if not (bool(flags.get("ch0_completed", false)) or bool(flags.get("campaign_ten_chapter", false))):
		return ""
	var is_iron := bool(flags.get("rm_dark_iron", false))
	var is_opera := bool(flags.get("rm_dark_opera", false))
	match scene_id:
		"story_shushan_initiation":
			return "story_ch1_baishi_post_ch0"
		"story_shushan_after_courtyard":
			return "story_ch2_m2_iron_wedge"
		"story_depart_shushan":
			return "story_ch3_m3_flashback"
		"story_arrive_chengdu":
			return "story_ch4_arrive_chengdu"
		"story_ch2_chengdu_pre":
			return "story_ch4_m4_bridge"
		"story_ch2_chengdu_post":
			return "story_ch4_m4_post_trial"
		"story_arrive_hangzhou":
			return "story_ch5_arrive_hangzhou"
		"story_ch2_hangzhou_pre":
			return "story_ch5_m5_gushan"
		"story_ch2_hangzhou_post":
			return "story_ch5_m5_post_duel"
		"story_ch2_altar_pre":
			return "story_ch6_m6_sluice_model"
		"story_ch2_altar_post":
			return "story_ch6_c5_l5_confession"
		"story_tianheng_summit_pre":
			return "story_ch7_m7_summit_debate"
		"story_ch3_north_pass_pre":
			if is_iron:
				return "story_ch8_m10_dark_iron_pre"
			if is_opera:
				return "story_ch8_m10_dark_opera_pre"
			return "story_ch8_m8_north_pass_pre"
		"story_ch3_north_pass_post":
			if is_iron:
				return "story_ch8_m10_dark_iron_post"
			if is_opera:
				return "story_ch8_m10_dark_opera_post"
			return "story_ch8_m8_north_pass_post"
	return ""


## Each choice is saved before opening the next theatre. Use settled flags, never
## the last mounted overlay, to resume a refresh in the middle of the crossing.
static func pending_departure_scene(flags: Dictionary) -> String:
	if not bool(flags.get("wentian_boss_won", false)):
		return ""
	var ten := bool(flags.get("ch0_completed", false)) or bool(flags.get("campaign_ten_chapter", false))
	if not bool(flags.get("journey_departed_shushan", false)):
		if ten and bool(flags.get("wentian_clue_found", false)):
			return "story_ch3_l3_departure_tea"
		return "story_depart_shushan"
	if bool(flags.get("journey_chengdu_arrived", false)):
		return ""
	if ten and not bool(flags.get("ch3_fengliu_knife_found", false)):
		return "story_ch3_s4_fengliu_knife"
	return "story_arrive_chengdu"


## Two-stage Chengdu Ch4 pre-duel flow:
## Stage 1: bridge ledger -> nine lamps -> port medicine-boat decision (returns to city scroll)
## Stage 2: night-market clinic -> Lu Chenzhou arena prep (launches ch2_chengdu_arena)
static func pending_chengdu_pre_duel_scene(flags: Dictionary) -> String:
	if bool(flags.get("ch2_chengdu_won", false)):
		return ""
	var ten := bool(flags.get("ch0_completed", false)) or bool(flags.get("campaign_ten_chapter", false))
	if ten:
		if not bool(flags.get("ch4_bridge_ledger_done", false)) and not bool(flags.get("city_story_cd_bridge_done", false)):
			return "story_ch4_m4_bridge"
		if not bool(flags.get("ch4_h2_nine_lamps_done", false)):
			return "story_ch4_h2_nine_lamps"
		if not bool(flags.get("ch4_port_decision_done", false)):
			return "story_ch4_h1_h4_decision"
		if not bool(flags.get("ch4_xiaotang_clinic_done", false)):
			return "story_ch4_q_xiaotang_clinic"
		return "story_ch4_lu_arena_prep"
	if not bool(flags.get("ch2_chengdu_pre_done", false)):
		return "story_ch2_chengdu_pre"
	return "story_ch4_lu_arena_prep"


static func active_chengdu_boon_from_flags(flags: Dictionary) -> String:
	if bool(flags.get("ch4_boon_city", false)):
		return "city_cd"
	if bool(flags.get("ch4_boon_qi", false)):
		return "qi"
	return "atk"


## Stage 1: Gushan old bookshop -> Shushan urgent letter (returns to Hangzhou scroll)
## Stage 2: Tingyu fire & C4 ledger -> Yunzhou map survey -> Xie Qingqiu pavilion prep (launches ch2_hangzhou_pavilion)
static func pending_hangzhou_pre_duel_scene(flags: Dictionary) -> String:
	if bool(flags.get("ch2_hangzhou_won", false)):
		return ""
	var ten := bool(flags.get("ch0_completed", false)) or bool(flags.get("campaign_ten_chapter", false))
	if ten:
		if not bool(flags.get("ch5_gushan_done", false)):
			return "story_ch5_m5_gushan"
		if not bool(flags.get("ch5_l4_letter_done", false)):
			return "story_ch5_l4_shushan_letter"
		if not bool(flags.get("ch5_fire_c4_done", false)):
			return "story_ch5_m5_fire_and_c4"
		if not bool(flags.get("ch5_yunzhou_map_done", false)):
			return "story_ch5_q_yunzhou_map"
		if not bool(flags.get("ch5_xie_prep_done", false)):
			return "story_ch5_xie_pavilion_prep"
		return ""
	if not bool(flags.get("ch2_hangzhou_pre_done", false)):
		return "story_ch2_hangzhou_pre"
	if not bool(flags.get("ch5_xie_prep_done", false)):
		return "story_ch5_xie_pavilion_prep"
	return ""


static func active_hangzhou_boon_from_flags(flags: Dictionary) -> String:
	if bool(flags.get("ch5_boon_atk", false)):
		return "prep_atk"
	if bool(flags.get("ch5_boon_qi", false)):
		return "prep_qi"
	if bool(flags.get("ch5_boon_city", false)) or bool(flags.get("shop_hz_longjing_bought", false)) or bool(flags.get("shop_hz_ink_bought", false)) or bool(flags.get("westlake_view_autumn_moon_won", false)) or bool(flags.get("westlake_view_sudi_chunxiao_won", false)):
		return "city_hz"
	return ""


static func _inject_fact_reply(scene: Dictionary, replies_key: String, fact_key: String, flags: Dictionary, beat_idx: int = 0, append_if_missing := false) -> void:
	if scene.is_empty():
		return
	var replies: Variant = scene.get(replies_key, {})
	if not (replies is Dictionary) or (replies as Dictionary).is_empty():
		return
	var fact: Dictionary = flags.get(fact_key, {})
	if int(fact.get("beat", 0)) <= 0:
		return
	var reply := str((replies as Dictionary).get(str(fact.get("kind", "")), (replies as Dictionary).get("default", "")))
	if reply.is_empty():
		return
	var formatted := reply.format(fact.merged({"beat": int(fact.beat)}, true))
	var beats: Array = scene.get("beats", [])
	if beat_idx >= 0 and beat_idx < beats.size() and beats[beat_idx] is Dictionary and not append_if_missing:
		beats[beat_idx]["text"] = formatted
	elif append_if_missing:
		beats.append({
			"speaker": str(scene.get("reply_speaker", "【战局回响】")),
			"kind": "dialogue",
			"npc_id": str(scene.get("reply_npc_id", "tinglan")),
			"hero_expr": "proud",
			"npc_expr": "happy",
			"npc_emote": "sparkle",
			"text": formatted,
		})


static func _inject_chengdu_arena_reply(scene: Dictionary, flags: Dictionary) -> void:
	_inject_fact_reply(scene, "arena_replies", "_chengdu_arena_fact", flags, 0, false)


static func _append_departure_memory(scene: Dictionary, flags: Dictionary) -> void:
	if scene.is_empty():
		return
	var line: Dictionary = ChapterLoaderCls.load_chapter("ch03").get("departure_memory", {})
	if line.is_empty():
		return
	var fact: Dictionary = flags.get("_wentian_fact", {})
	var reply: String = line.replies.get(str(fact.get("kind", "")), "")
	line.erase("replies")
	if not reply.is_empty() and int(fact.get("beat", 0)) > 0:
		if ("{actor}" not in reply or not str(fact.get("actor", "")).is_empty()) and ("{target}" not in reply or not str(fact.get("target", "")).is_empty()):
			line.text = reply.format(fact.merged({"beat": int(fact.beat)}, true))
	# Append only. The existing dialogue and recorded voice indices stay intact.
	scene.beats.append(line)


static func get_story_scene(scene_id: String, flags: Dictionary = {}) -> Dictionary:
	if scene_id.begins_with("story_westlake_"):
		return WestLakeTenViews.get_story_scene(scene_id, str(flags.get("_westlake_backdrop_override", "")), flags)
	if scene_id.begins_with("story_bashu_"):
		return ChengduBashuViews.get_story_scene(scene_id, str(flags.get("_bashu_backdrop_override", "")), flags)
	var mapped_id := _mapped_ch0_campaign_scene_id(scene_id, flags)
	if not mapped_id.is_empty():
		var m_sc := ChapterLoaderCls.get_scene(mapped_id, flags)
		if mapped_id == "story_ch3_m3_flashback":
			_append_departure_memory(m_sc, flags)
		if mapped_id == "story_ch6_l5_rain_firepit":
			_append_l5_confession_beat(m_sc, flags)
		if mapped_id == "story_ch4_m4_post_trial":
			_inject_chengdu_arena_reply(m_sc, flags)
		if mapped_id == "story_ch5_m5_post_duel":
			_inject_fact_reply(m_sc, "pavilion_replies", "_hangzhou_pavilion_fact", flags, 0, false)
		if mapped_id in ["story_ch6_c5_l5_confession", "story_ch6_l5_rain_firepit"]:
			_inject_fact_reply(m_sc, "altar_replies", "_cangxuan_altar_fact", flags, -1, true)
		if mapped_id == "story_ch7_m7_summit_post":
			_inject_fact_reply(m_sc, "summit_replies", "_tianheng_summit_fact", flags, -1, true)
		if mapped_id in ["story_ch8_m8_north_pass_post", "story_ch8_m10_dark_iron_post", "story_ch8_m10_dark_opera_post"]:
			_inject_fact_reply(m_sc, "north_pass_replies", "_north_pass_fact", flags, -1, true)
		if not m_sc.is_empty():
			return m_sc
	for ch_i: int in range(10):
		if scene_id.begins_with("story_ch%d_" % ch_i):
			var ext_sc := ChapterLoaderCls.get_scene(scene_id, flags)
			if not ext_sc.is_empty():
				if scene_id == "story_ch3_m3_flashback":
					_append_departure_memory(ext_sc, flags)
				if scene_id == "story_ch2_mentor_review":
					var beats: Array = ext_sc["beats"]
					if bool(flags.get("mentor_lesson_accepted", false)):
						beats[0]["text"] = ext_sc["lesson_taken"]
					elif bool(flags.get("journey_mentor_seen", false)):
						beats[0]["text"] = ext_sc["lesson_skipped"]
					var fact: Dictionary = flags.get("_mentor_fact", {})
					var reply := str(ext_sc["replies"].get(str(fact.get("kind", "")), ""))
					if int(fact.get("beat", 0)) > 0 and not reply.is_empty():
						# JSON restores numbers as floats. Keep the saved fact intact.
						beats[1]["text"] = reply.format(fact.merged({"beat": int(fact.beat)}, true))
				if scene_id == "story_ch6_l5_rain_firepit":
					_append_l5_confession_beat(ext_sc, flags)
				if scene_id == "story_ch4_m4_post_trial":
					_inject_chengdu_arena_reply(ext_sc, flags)
				if scene_id == "story_ch5_m5_post_duel":
					_inject_fact_reply(ext_sc, "pavilion_replies", "_hangzhou_pavilion_fact", flags, 0, false)
				if scene_id in ["story_ch6_c5_l5_confession", "story_ch6_l5_rain_firepit"]:
					_inject_fact_reply(ext_sc, "altar_replies", "_cangxuan_altar_fact", flags, -1, true)
				if scene_id == "story_ch7_m7_summit_post":
					_inject_fact_reply(ext_sc, "summit_replies", "_tianheng_summit_fact", flags, -1, true)
				if scene_id in ["story_ch8_m8_north_pass_post", "story_ch8_m10_dark_iron_post", "story_ch8_m10_dark_opera_post"]:
					_inject_fact_reply(ext_sc, "north_pass_replies", "_north_pass_fact", flags, -1, true)
				if scene_id == "story_ch4_lu_arena_prep":
					var prep_choices: Array = (ext_sc.get("choices", []) as Array).duplicate(true)
					var has_city_boon := bool(flags.get("shop_cd_tassel_bought", false)) or bool(flags.get("shop_cd_mengding_bought", false)) or bool(flags.get("bashu_view_wuhou_shrine_won", false))
					if has_city_boon:
						prep_choices.append({
							"label": "★ 携成都风物与武侯八阵定力登台（本战攻击 +2 · 初始真气 +15） ▶",
							"flags": {"ch4_boon_atk": false, "ch4_boon_qi": false, "ch4_boon_city": true},
							"finish_msg": "剑穗生风、八阵入心，战意大盛登台！",
						})
					var is_ten_prep := bool(flags.get("ch0_completed", false)) or bool(flags.get("campaign_ten_chapter", false))
					if is_ten_prep and bool(flags.get("heroine_hongying_1_done", false)) and not bool(flags.get("rm_h4_seal", false)):
						prep_choices.append({
							"label": "★ 邀祝红缨提红缨枪并肩登台拆局（切换同行：祝红缨 · 本战攻击 +1） ▶",
							"select_companion": "hongying",
							"flags": {"ch4_boon_atk": true, "ch4_boon_qi": false, "ch4_boon_city": false},
							"finish_msg": "祝红缨横枪跃上石阶：「走，会会陆刀主的三刀与那帮暗桩！」",
						})
					ext_sc["choices"] = prep_choices
				elif scene_id == "story_ch5_xie_pavilion_prep":
					var hz_choices: Array = (ext_sc.get("choices", []) as Array).duplicate(true)
					var has_hz_boon := bool(flags.get("shop_hz_longjing_bought", false)) or bool(flags.get("shop_hz_ink_bought", false)) or bool(flags.get("westlake_view_autumn_moon_won", false)) or bool(flags.get("westlake_view_sudi_chunxiao_won", false))
					if has_hz_boon:
						hz_choices.append({
							"label": "★ 携临安龙井茶韵与西湖剑心登楼（本战攻击 +1 · 初始真气 +15 · 减伤 +1） ▶",
							"flags": {"ch5_xie_prep_done": true, "ch5_boon_atk": false, "ch5_boon_qi": false, "ch5_boon_city": true},
							"finish_msg": "茶香清心、西湖水韵入剑，稳步登听剑楼！",
						})
					if bool(flags.get("heroine_chuxi_1_done", false)) and not bool(flags.get("rm_c4_post", false)):
						hz_choices.append({
							"label": "★ 请林楚汐携碧荷伞同登听剑水榭（切换同行：林楚汐 · 初始真气 +25） ▶",
							"select_companion": "chuxi",
							"flags": {"ch5_xie_prep_done": true, "ch5_boon_atk": false, "ch5_boon_qi": true, "ch5_boon_city": false},
							"finish_msg": "林楚汐执伞并肩而行：「谢楼主既借我伞影掩护，我便陪你守这十招！」",
						})
					ext_sc["choices"] = hz_choices
				return ext_sc
	var d: Dictionary = (STORY_SCENES.get(scene_id, {}) as Dictionary).duplicate(true)
	if d.is_empty():
		return d
	if scene_id == "story_depart_shushan":
		_append_departure_memory(d, flags)
	elif scene_id == "story_ch2_chengdu_post":
		_inject_chengdu_arena_reply(d, flags)
	elif scene_id == "story_ch2_hangzhou_post":
		_inject_fact_reply(d, "pavilion_replies", "_hangzhou_pavilion_fact", flags, 0, false)
	elif scene_id == "story_tianheng_summit_post":
		_inject_fact_reply(d, "summit_replies", "_tianheng_summit_fact", flags, -1, true)
	elif scene_id == "story_ch3_north_pass_post":
		_inject_fact_reply(d, "north_pass_replies", "_north_pass_fact", flags, -1, true)
	if scene_id in ["story_ch2_altar_post", "story_journey_epilogue"]:
		_inject_fact_reply(d, "altar_replies", "_cangxuan_altar_fact", flags, -1, true)
	if scene_id == "story_arrive_chengdu":
		var call_line: Dictionary = ChapterLoaderCls.load_chapter("ch04").get("bridge_call", {})
		if not call_line.is_empty():
			d.beats.append(call_line)
	elif scene_id == "story_ch3_north_pass_pre":
		var stance := str(flags.get("sword_heart_stance", ""))
		if stance.is_empty():
			if bool(flags.get("jianxin_choice_blade", false)):
				stance = "break_hypocrisy"
			elif bool(flags.get("jianxin_choice_balance", false)):
				stance = "middle_way"
			elif bool(flags.get("jianxin_choice_shield", false)):
				stance = "protect_folk"
			elif bool(flags.get("rm_oath_hypocrisy", false)):
				stance = "break_hypocrisy"
			elif bool(flags.get("rm_oath_middle", false)):
				stance = "middle_way"
		var beats: Array = (d.get("beats", []) as Array).duplicate(true)
		var echo_line := ""
		if stance == "protect_folk":
			echo_line = "萧止戈、莫笑生、祝红缨、林楚汐与江砚秋五人并肩城头：「你在天衡台立过「护人心意」之誓——今日齐守雁门北关，替万民挡尽风雪！」"
		elif stance == "break_hypocrisy":
			echo_line = "五人并肩石城之上：「天衡台上一句「破伪担当」尚在耳边——今日偏要当着权贵的面，把卖国密函劈成两半！」"
		elif stance == "middle_way":
			echo_line = "五人并肩立于关门之前：「不取无序、亦不取死水，剑心「并济中道」今朝便在这雁门雪原成阵！」"
		if not echo_line.is_empty() and not beats.is_empty():
			var last_b: Dictionary = (beats[beats.size() - 1] as Dictionary).duplicate(true)
			last_b["text"] = echo_line
			beats[beats.size() - 1] = last_b
			d["beats"] = beats
	elif scene_id == "story_ch7_three_heroines_eve":
		var rs_eve: RefCounted = RomanceStateCls.from_flags(flags)
		var ev_eve: Dictionary = rs_eve.call("evaluate") as Dictionary
		var hpre: Dictionary = ev_eve.get("harm_pre", {}) as Dictionary
		var cool_notes: Array[String] = []
		if str(hpre.get("H", "none")) == "unhealed":
			cool_notes.append("红缨冷声补了一句：「成都封埠这笔账单我只当军机公事记着，明日破关之后别来讨热脸。」")
		if str(hpre.get("C", "none")) == "unhealed":
			cool_notes.append("楚汐合拢书卷退坐灯影后：「长街与古坛旧事此刻不提；只论名册与证人，按公礼办便是。」")
		if str(hpre.get("L", "none")) == "unhealed":
			cool_notes.append("听岚收指压住自陈纸角，语气微冷：「自陈我自己会上前念完，不劳旁人抢在半途代为拆封。」")
		if not cool_notes.is_empty():
			var b_eve: Array = (d.get("beats", []) as Array).duplicate(true)
			b_eve.append({
				"speaker": "偏室余响（未愈裂痕 · 公私分明）",
				"npc_id": "tinglan",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "drop",
				"text": "\n".join(cool_notes),
			})
			d["beats"] = b_eve
	elif scene_id == "story_ch7_post_resolution":
		var rs_res: RefCounted = RomanceStateCls.from_flags(flags)
		var ev_res: Dictionary = rs_res.call("evaluate") as Dictionary
		var sh := int(ev_res.get("shadow_heart", 0))
		var hpre_r: Dictionary = ev_res.get("harm_pre", {}) as Dictionary
		var c_cause := str(ev_res.get("c_harm_cause", "none"))
		var has_fixable_harm := (
			str(hpre_r.get("L", "none")) == "unhealed"
			or str(hpre_r.get("H", "none")) == "unhealed"
			or (str(hpre_r.get("C", "none")) == "unhealed" and c_cause != "both")
		)
		var beats_r: Array = (d.get("beats", []) as Array).duplicate(true)
		var summary_txt := "当前蒙尘：%d（暗线解锁门坎：60）。" % sh
		if has_fixable_harm:
			summary_txt += " 尚有前过裂痕可于此刻公开补救。"
		elif c_cause == "both":
			summary_txt += " 林楚汐贴址与饮煞双错并生，已成不可挽回之伤。"
		var res_voice_id := "ch7_post_res_dark" if sh >= 60 else ("ch7_post_res_harm" if (has_fixable_harm or c_cause == "both") else "ch7_post_res_clean")
		beats_r[0] = {
			"speaker": "江砚秋（天衡绝顶）",
			"npc_id": "tinglan",
			"hero_expr": "thoughtful",
			"npc_expr": "serious",
			"npc_emote": "none",
			"voice_clip_id": res_voice_id,
			"text": summary_txt,
		}
		d["beats"] = beats_r
		var ch_list: Array = []
		if has_fixable_harm:
			var patch_flags := {
				"rm_active": true,
				"rm_dark_iron": false,
				"rm_dark_opera": false,
				"rm_patch_l": str(hpre_r.get("L", "none")) == "unhealed",
				"rm_patch_h": str(hpre_r.get("H", "none")) == "unhealed",
				"rm_patch_c": str(hpre_r.get("C", "none")) == "unhealed" and c_cause != "both",
				"rm_patch_c_confess": c_cause == "miasma",
			}
			ch_list.append({
				"label": "★ 守正回头并当众补救前过（带疤重圆 · 入【承诺场】） ▶",
				"flags": patch_flags,
				"finish_msg": "当众扛下旧债并弥补可救裂痕，踏雪走向【承诺场】！",
			})
		ch_list.append({
			"label": ("悬崖勒马 · 守正拆锁还锤（%s入【承诺场】）" % ("保留原伤 · " if has_fixable_harm else "")) if sh >= 60 else "踏正道前往【承诺场·绝顶雪阶下】",
			"flags": {"rm_active": true, "rm_dark_iron": false, "rm_dark_opera": false},
			"finish_msg": "稳住剑心正道，前往【承诺场·绝顶雪阶下】！",
		})
		if sh >= 60:
			ch_list.append({
				"label": "【岔路甲 · 抢令】挑落天衡令强征军草（进黑甲单卷 · 不进承诺场）",
				"flags": {"rm_active": true, "rm_dark_iron": true, "rm_dark_opera": false, "rm_ch7_committed": true},
				"finish_msg": "走入【岔路甲 · 孤锋镇世】单卷线！",
			})
			ch_list.append({
				"label": "【岔路二 · 接面】戴上第二张笑面抖出原卷（进黑二单卷 · 不进承诺场）",
				"flags": {"rm_active": true, "rm_dark_iron": false, "rm_dark_opera": true, "rm_ch7_committed": true},
				"finish_msg": "走入【岔路二 · 双面火戏】单卷线！",
			})
		d["choices"] = ch_list
	elif scene_id == "story_ch2_altar_post" and RomanceStateCls.has_explicit_romance_state({"flags": flags}):
		var rs_l5: RefCounted = RomanceStateCls.from_flags(flags)
		var ev_l5: Dictionary = rs_l5.call("evaluate") as Dictionary
		var l5_q := str(ev_l5.get("l5_text", ""))
		if not l5_q.is_empty():
			var beats_l5: Array = (d.get("beats", []) as Array).duplicate(true)
			beats_l5.append({
				"speaker": "沈听岚（古坛火堆旁追问）",
				"npc_id": "tinglan",
				"hero_expr": "serious",
				"npc_expr": "serious",
				"npc_emote": "drop",
				"text": l5_q,
			})
			d["beats"] = beats_l5
	var bdrop_chk := str(d.get("backdrop", ""))
	if bdrop_chk.begins_with("res://assets/art/battle_plates/") and not ResourceLoader.exists(bdrop_chk):
		d["backdrop"] = "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp"
	return d


const MAINLINE_SCENIC_STAGES: Dictionary = {
	"shushan": [
		{"stage_id": "stage_shushan_cangjing", "short": "藏经", "title": "藏经松阁", "flag": "spar_cangjing_pavilion_won", "chapters": [1, 9]},
		{"stage_id": "stage_shushan_alchemy", "short": "丹霞", "title": "丹霞炼炉坪", "flag": "spar_alchemy_court_won", "chapters": [1, 3, 9]},
		{"stage_id": "stage_shushan_jianzhong", "short": "剑陵", "title": "剑陵断崖", "flag": "spar_jianzhong_cliff_won", "chapters": [2, 9]},
		{"stage_id": "stage_shushan_waterfall", "short": "飞瀑", "title": "飞瀑洗剑潭", "flag": "spar_waterfall_pool_won", "chapters": [2, 3, 9]},
		{"stage_id": "stage_shushan_snow_peak", "short": "观星", "title": "瑶雪观星台", "flag": "spar_snow_stargaze_won", "chapters": [3, 9]},
	],
	"chengdu": [
		{"stage_id": "stage_chengdu_brocade", "short": "蜀锦", "title": "蜀锦织坊", "flag": "bashu_view_brocade_guild_won", "view_id": "brocade_guild"},
		{"stage_id": "stage_chengdu_wuhou", "short": "武侯", "title": "武侯祠", "flag": "bashu_view_wuhou_shrine_won", "view_id": "wuhou_shrine"},
		{"stage_id": "stage_chengdu_caotang", "short": "草堂", "title": "杜甫草堂", "flag": "bashu_view_dufu_caotang_won", "view_id": "dufu_caotang"},
		{"stage_id": "stage_chengdu_qingyang", "short": "青羊", "title": "青羊宫", "flag": "bashu_view_qingyang_palace_won", "view_id": "qingyang_palace"},
		{"stage_id": "stage_chengdu_xuetao", "short": "薛涛", "title": "薛涛竹汀", "flag": "bashu_view_xue_tao_river_won", "view_id": "xue_tao_river"},
	],
	"hangzhou": [
		{"stage_id": "stage_hangzhou_lotus_yard", "short": "曲院", "title": "曲院风荷", "flag": "westlake_view_lotus_yard_won", "view_id": "lotus_yard"},
		{"stage_id": "stage_hangzhou_autumn_moon", "short": "秋月", "title": "平湖秋月", "flag": "westlake_view_autumn_moon_won", "view_id": "autumn_moon"},
		{"stage_id": "stage_hangzhou_huagang", "short": "花港", "title": "花港观鱼", "flag": "westlake_view_huagang_won", "view_id": "huagang"},
		{"stage_id": "stage_hangzhou_leifeng", "short": "雷峰", "title": "雷峰夕照", "flag": "westlake_view_leifeng_won", "view_id": "leifeng"},
		{"stage_id": "stage_hangzhou_three_pools", "short": "三潭", "title": "三潭印月", "flag": "westlake_view_three_pools_won", "view_id": "three_pools"},
	],
}


static func scenic_nodes_for_region(region: String, flags: Dictionary, chapter_idx: int = -1) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var arr: Array = MAINLINE_SCENIC_STAGES.get(region, []) as Array
	for item_v: Variant in arr:
		if not (item_v is Dictionary):
			continue
		var item := item_v as Dictionary
		if chapter_idx >= 0 and item.has("chapters"):
			var chs: Array = item.get("chapters", []) as Array
			if not (chapter_idx in chs):
				continue
		var copy := item.duplicate(true)
		var fk := str(copy.get("flag", ""))
		copy["done"] = bool(flags.get(fk, false)) if not fk.is_empty() else false
		copy["action_id"] = "_journey_scenic_story:" + str(copy.get("stage_id", ""))
		out.append(copy)
	return out


static func scenic_progress_summary(flags: Dictionary) -> Dictionary:
	var counts := {"shushan": 0, "chengdu": 0, "hangzhou": 0}
	var total := 0
	var cleared := 0
	for reg: String in ["shushan", "chengdu", "hangzhou"]:
		var nodes := scenic_nodes_for_region(reg, flags, -1)
		for nd: Dictionary in nodes:
			total += 1
			if bool(nd.get("done", false)):
				cleared += 1
				counts[reg] = int(counts[reg]) + 1
	return {"cleared": cleared, "total": total, "shushan": counts["shushan"], "chengdu": counts["chengdu"], "hangzhou": counts["hangzhou"]}


# Both campaigns share the trial, then resume their own authored scenes.
static func _trial_step(flags: Dictionary, scene_id: String, drills: int, sword: int, ten: bool) -> Dictionary:
	if bool(flags.get("courtyard_human_won", false)):
		if bool(flags.get("courtyard_review_pending", false)):
			return {"id": "_story_mentor_review", "label": "回听雨廊 · 松院问剑", "hint": "师父还在等你，带着刚才那一拍去问他。"}
		if not ten:
			return {"id": "_story_ch2_after_courtyard", "label": "与听岚说说慢半寸", "hint": "听岚收了剑，似乎还有话要说。"}
		if bool(flags.get("courtyard_workshop_duel_pending", false)):
			return {"id": "_story_workshop_duel", "label": "青石封坊 · 护住木凿", "hint": "暗探尚未退去，回封坊助周师傅一臂之力。"}
		if bool(flags.get("ch2_workshop_resolved", false)):
			return {"id": "_story_slow_half_inch", "label": "松崖夜话 · 慢半寸", "hint": "带一碗热汤，去松崖找听岚。"}
		if bool(flags.get("ch2_wedge_inspected", false)):
			return {"id": "_story_workshop", "label": "夜探青石封坊", "hint": "带上平口铁楔，查一查周师傅的旧居。"}
		return {"id": "_story_ch2_after_courtyard", "label": "查铁楔与青石封坊", "hint": "回松崖验看那枚生铁楔。"}
	var tried := bool(flags.get("courtyard_human_tried", false))
	var duel := "_journey_courtyard_battle"
	var can_duel := sword >= 2 or drills > 0 or bool(flags.get("mentor_lesson_heard", false))
	var lesson := scene_id == "tingyu_corridor" and not bool(flags.get("journey_mentor_seen", false)) and not bool(flags.get("mentor_lesson_accepted", false))
	var buffs := bool(flags.get("breathing_hint", false))
	var second := []
	if not tried and lesson:
		second.append(["journey_mentor_tip", "慢半步 · 请教师父"])
		if can_duel and drills == 0:
			second.append(["go_to_mountain", "自行练剑"])
			return {"id": duel, "label": "松院试锋 · 2v2", "hint": "可先点师父听雨，再去后山练一剑。", "extra": second}
	if not tried and (buffs or drills == 0):
		if scene_id == "back_mountain":
			second.append(["rising_peak", "挑月剑 · 贴身断招"])
			if can_duel:
				second.append([duel, "直赴松院"])
			return {"id": "pine_wind", "label": "松风剑 · 直线穿两格", "hint": "任选一式 · 1 时辰，精力 22，剑术 +10" + ("，调息修为 +6" if buffs else ""), "extra": second}
		if scene_id == "tingyu_corridor":
			if can_duel:
				second.append([duel, "直赴松院"])
			return {"id": "go_to_mountain", "label": "去后山练剑", "hint": "调息已就，下次练剑修为 +6。" if buffs else ("点师父听雨，也可自行练剑或直接试锋。" if lesson else "去后山试一剑，或直接试锋。"), "extra": second}
		if not can_duel or buffs:
			return {"id": "return_to_corridor", "label": "返回听雨廊", "hint": "从听雨廊前往后山练剑。"}
	return {"id": duel, "label": "再试松院 · 2v2" if tried else "松院试锋 · 2v2", "hint": "再看一眼锁定格。并肩能回气，离开落刀处能避招。", "extra": second}


static func _compute_ten_chapter_status(_state: Dictionary, flags: Dictionary, stats: Dictionary, scene_id: String, drills: int) -> Dictionary:
	var ch0_done := bool(flags.get("ch0_completed", false))
	var ch1_done := ch0_done and bool(flags.get("journey_initiated", false))
	var ch2_done := ch1_done and bool(flags.get("courtyard_human_won", false)) and bool(flags.get("ch2_workshop_resolved", false)) and not bool(flags.get("courtyard_story_pending", false))
	var departure_scene := pending_departure_scene(flags)
	var ch3_done := ch2_done and bool(flags.get("wentian_boss_won", false)) and bool(flags.get("journey_departed_shushan", false))
	# A settled later chapter from an older save must never rewind to the knife.
	var cd_escort := bool(flags.get("chengdu_escort_won", false))
	var cd_duel := bool(flags.get("ch2_chengdu_won", false))
	var cd_cleared := bool(flags.get("journey_chengdu_cleared", false))
	var cd_heroine := bool(flags.get("heroine_hongying_1_done", false))
	if departure_scene == "story_ch3_s4_fengliu_knife" and not (cd_duel and cd_cleared):
		ch3_done = false
	var ch4_done := ch3_done and cd_duel and cd_cleared

	var hz_trial := bool(flags.get("hangzhou_trial_won", false))
	var hz_duel := bool(flags.get("ch2_hangzhou_won", false))
	var hz_cleared := bool(flags.get("journey_hangzhou_cleared", false))
	var hz_heroine := bool(flags.get("heroine_chuxi_1_done", false))
	var ch5_done := ch4_done and hz_duel and hz_cleared

	var ch6_done := ch5_done and bool(flags.get("ch2_altar_won", false)) and bool(flags.get("ch6_l5_firepit_done", false))
	var ch7_settled := bool(flags.get("ch7_resolution_done", false)) or bool(flags.get("rm_dark_iron", false)) or bool(flags.get("rm_dark_opera", false))
	var ch7_done := ch6_done and bool(flags.get("ch2_tianheng_summit_won", false)) and ch7_settled
	var ch8_done := ch7_done and bool(flags.get("ch3_north_pass_won", false)) and bool(flags.get("ch8_north_pass_settled", false))
	var ch9_done := ch8_done and bool(flags.get("journey_completed", false))

	var cur_ch := 0
	if ch0_done and not ch1_done:
		cur_ch = 1
	elif ch1_done and not ch2_done:
		cur_ch = 2
	elif ch2_done and not ch3_done:
		cur_ch = 3
	elif ch3_done and not ch4_done:
		cur_ch = 4
	elif ch4_done and not ch5_done:
		cur_ch = 5
	elif ch5_done and not ch6_done:
		cur_ch = 6
	elif ch6_done and not ch7_done:
		cur_ch = 7
	elif ch7_done and not ch8_done:
		cur_ch = 8
	elif ch8_done:
		cur_ch = 9

	var next_id := ""
	var next_lbl := ""
	var hint := ""
	var trial: Dictionary = {}
	match cur_ch:
		0:
			hint = "续行第零章「溪畔夜雨茶寮」，择定出身并突围救老丈，启程拜入蜀山。"
			next_id = "_story_ch0_resume"
			next_lbl = "★ 第零章 · 续行溪畔夜雨"
		1:
			hint = "茶寮雨止，随叶知闲掌门与沈听岚师姐登蜀山，立誓入道。"
			next_id = "_story_shushan_initiation"
			next_lbl = "★ 第一章 · 蜀山拜师入道"
		2:
			trial = _trial_step(flags, scene_id, drills, int(stats.get("sword", 0)), true)
			next_id = str(trial.id)
			next_lbl = str(trial.label)
			hint = str(trial.hint)
		3:
			if not bool(flags.get("wentian_boss_won", false)):
				hint = "青石封坊脉络渐明！按 [K] 整备药散名剑，直登问天剑坛迎战玄霄。"
				next_id = "_journey_wentian_battle"
				next_lbl = "★ 第三章 · 登问天剑坛破剑罡"
			else:
				hint = "已破问天剑罡！回廊听陈年回响、领师门路引，再拾冯六木刻刀出蜀。"
				next_id = "_story_depart_shushan"
				next_lbl = "★ 第三章 · 辞别师门出蜀赴成都"
				if departure_scene == "story_ch3_l3_departure_tea":
					hint = "云舟已核过官铁印纹，小棠的药也收好了。回听雨廊喝杯姜茶，向师父辞行。"
					next_lbl = "回廊辞行 · 领路引"
				elif departure_scene == "story_ch3_s4_fengliu_knife":
					hint = "路引与一百二十文已收妥。镇口茶棚外，货车旁掉下了什么？"
					next_lbl = "镇口茶棚 · 拾起旧物"
		4:
			if not bool(flags.get("journey_chengdu_arrived", false)):
				hint = "携冯六刻刀顺道南行！入成都锦官城，逛五十四坊并追查赤卫铁料。"
				next_id = "_journey_enter_chengdu"
				next_lbl = "★ 第四章 · 乘舟入成都游历开战"
			elif not bool(flags.get("journey_in_chengdu", false)):
				hint = "万里桥的渡船还在，回成都接着走。"
				next_id = "_journey_enter_chengdu"
				next_lbl = "返回成都 · 万里桥"
			elif not cd_escort:
				hint = "祝红缨守在栈桥，船家还在箭下。先护住这条船，再查官铁来路。"
				next_id = "_journey_city_battle_chengdu"
				next_lbl = "★ 第四章 · 迎战万里桥护船"
			elif not cd_duel:
				next_id = "_journey_ch2_chengdu"
				if not bool(flags.get("ch4_port_decision_done", false)):
					hint = "护船既胜！先过「醉仙居暗账与封埠决断」，整备后赴夜市巡诊与陆沉舟三刀之约。"
					next_lbl = "★ 第四章 · 暗账封埠 · 战陆沉舟"
				elif not bool(flags.get("ch4_xiaotang_clinic_done", false)):
					hint = "醉仙居封埠决断已定！可先在锦官城逛铺整备 [K] 或探武侯祠，再点战牌赴夜市巡诊与陆沉舟三刀之约。"
					next_lbl = "★ 第四章 · 夜市巡诊 · 战陆沉舟"
				else:
					hint = "巡诊既毕！拟定登台方略，迎战西川刀主陆沉舟与观台玄铁暗锁。"
					next_lbl = "★ 第四章 · 登台方略 · 战陆沉舟"
			else:
				hint = "陆沉舟已败！收妥赤卫玄铁令与焦边暗账，准备东渡杭州。"
				next_id = "_story_ch4_post_trial"
				next_lbl = "★ 第四章 · 破局余响与出蜀东渡"
		5:
			if not bool(flags.get("journey_hangzhou_arrived", false)) or not bool(flags.get("hangzhou_visited", false)):
				hint = "顺江东渡临安杭州城！寻西湖孤山旧案线索，再约战听剑楼主谢清秋。"
				next_id = "_journey_enter_hangzhou"
				next_lbl = "★ 第五章 · 东渡入杭州西湖"
			elif not hz_trial:
				hint = "正在杭州：先战「断桥烟柳 · 西湖试剑」，亦可在西湖街巷结识林楚汐。"
				next_id = "_journey_city_battle_hangzhou"
				next_lbl = "★ 第五章 · 迎战断桥西湖试剑"
			elif not hz_duel:
				next_id = "_journey_ch2_hangzhou"
				if not bool(flags.get("ch5_l4_letter_done", false)):
					hint = "西湖初试告捷！先过「孤山旧书铺与蜀山急信」，阅毕可自由游历西湖再赴听剑楼十招之约。"
					next_lbl = "★ 第五章 · 孤山旧书铺与急信"
				elif not bool(flags.get("ch5_yunzhou_map_done", false)):
					hint = "已阅家书，可游西湖十景或访茶墨铺面备战；就绪后续行「听雨阁大火与补图」，迎战谢清秋！"
					next_lbl = "★ 第五章 · 听雨阁大火与补图"
				else:
					hint = "山图已补！整备完毕即赴听剑楼，借栏边碧荷诱饵伞破谢清秋十招！"
					next_lbl = "★ 第五章 · 听剑楼战谢清秋"
			else:
				hint = "听剑楼十招胜出！揭破谢清秋旧藏密录，直指第六章苍玄古坛。"
				next_id = "_story_ch5_post_duel"
				next_lbl = "★ 第五章 · 收官并赴苍玄古坛"
		6:
			if not bool(flags.get("ch2_altar_won", false)):
				hint = "先赴古坛暗廊查清清规堂旧火之结，再迎战「苍玄古剑坛」二阶段决战！"
				next_id = "_journey_finale_battle"
				next_lbl = "★ 第六章 · 苍玄古坛决战"
			else:
				hint = "古坛既破！赴火塘边与林楚汐、沈听岚深谈交心，定下剑心正暗基调。"
				next_id = "_story_ch6_post_altar"
				next_lbl = "★ 第六章 · 火塘夜话交心"
		7:
			if not bool(flags.get("ch2_tianheng_summit_won", false)):
				hint = "赴天衡绝顶前夕，历经偏室夜谈与剑心立场之辩，决战萧止戈与莫笑生！"
				next_id = "_journey_ch7_summit"
				next_lbl = "★ 第七章 · 天衡绝顶之战"
			else:
				hint = "绝顶一战分晓！此刻定下守正回头与【承诺场】，或踏入孤锋/双面岔路。"
				next_id = "_journey_ch7_resolution"
				next_lbl = "★ 第七章 · 天衡问心与承诺场"
		8:
			if not bool(flags.get("ch3_north_pass_won", false)):
				hint = "冰雪封关！奔赴雁门北关水门迎战杜承简大阵，护住周师傅与冯六。"
				next_id = "_journey_ch8_north_pass"
				next_lbl = "★ 第八章 · 雁门北关水门决战"
			else:
				hint = "北关大捷！见证破晓还图与故人终曲，迈向第九章最终回响。"
				next_id = "_story_ch8_post_pass"
				next_lbl = "★ 第八章 · 破晓还图与归途"
		9:
			if not bool(flags.get("journey_completed", false)):
				hint = "重返蜀山山门，迎春审、敲新钟、看遍人间烟火与各线归宿。"
				next_id = "_story_ch9_epilogue"
				next_lbl = "★ 第九章 · 剑心归真终幕"
			else:
				hint = "十章主线圆满落幕！点击展开专属于此世历程的《江湖判词》与水墨画卷。"
				next_id = "_journey_open_verdict"
				next_lbl = "★ 第九章 · 《江湖判词》与画卷"

	var rows: Array[Dictionary] = []
	var done_map := [ch0_done, ch1_done, ch2_done, ch3_done, ch4_done, ch5_done, ch6_done, ch7_done, ch8_done, ch9_done]
	for idx: int in range(TEN_CHAPTERS.size()):
		var cdef := TEN_CHAPTERS[idx]
		var copy := cdef.duplicate(true)
		copy["index"] = idx
		copy["done"] = bool(done_map[idx])
		copy["active"] = (idx == cur_ch)
		rows.append(copy)

	var cd_next_id := "_journey_city_battle_chengdu"
	var cd_next_lbl := "★ 万里桥护船战"
	if cd_escort and not cd_duel:
		cd_next_id = "_journey_ch2_chengdu"
		if not bool(flags.get("ch4_port_decision_done", false)):
			cd_next_lbl = "★ 暗账封埠 · 战陆沉舟"
		elif not bool(flags.get("ch4_xiaotang_clinic_done", false)):
			cd_next_lbl = "★ 夜市巡诊 · 战陆沉舟"
		else:
			cd_next_lbl = "★ 登台方略 · 战陆沉舟"
	elif cd_duel and not cd_cleared:
		cd_next_id = "_story_ch4_post_trial"
		cd_next_lbl = "★ 破局余响 · 领密账出蜀"
	elif cd_cleared:
		cd_next_id = "_journey_enter_hangzhou"
		cd_next_lbl = "★ 东渡赴杭州城 ▶"

	var hz_next_id := "_journey_city_battle_hangzhou"
	var hz_next_lbl := "★ 断桥西湖试剑"
	if hz_trial and not hz_duel:
		hz_next_id = "_journey_ch2_hangzhou"
		if not bool(flags.get("ch5_l4_letter_done", false)):
			hz_next_lbl = "★ 孤山焙书 · 阅急信"
		elif not bool(flags.get("ch5_yunzhou_map_done", false)):
			hz_next_lbl = "★ 听雨暗账 · 补西湖图"
		else:
			hz_next_lbl = "★ 听剑前策 · 战谢清秋"
	elif hz_duel and not hz_cleared:
		hz_next_id = "_story_ch5_post_duel"
		hz_next_lbl = "★ 听剑收官 · 赴苍玄古坛"
	elif hz_cleared:
		hz_next_id = "_journey_finale_battle"
		hz_next_lbl = "★ 第六章 · 苍玄古坛 ▶"

	var ch_meta := TEN_CHAPTERS[cur_ch]
	var sc_prog := scenic_progress_summary(flags)
	var sh_nodes := scenic_nodes_for_region("shushan", flags, cur_ch)
	var cd_nodes := scenic_nodes_for_region("chengdu", flags, -1)
	var hz_nodes := scenic_nodes_for_region("hangzhou", flags, -1)
	return {
		"chapter": cur_ch,
		"total_chapters": 10,
		"ten_chapter_mode": true,
		"tracker_header": "◆ 十章主线 · 第%s章（境%d/%d）" % [str(ch_meta["num"]), int(sc_prog["cleared"]), int(sc_prog["total"])],
		"chapter_title": "第%s章 · %s" % [str(ch_meta["num"]), str(ch_meta["title"])],
		"all_done": ch9_done,
		"chapters": rows,
		"hint": hint,
		"next_action_id": next_id,
		"trial_actions": trial.get("extra", []),
		"next_action_label": next_lbl,
		"shushan_scenic_nodes": sh_nodes,
		"scenic_progress": sc_prog,
		"chengdu_banner": {
			"title": "主线第四章 · 锦官行旅（成都 · 五境%d/5）" % int(sc_prog["chengdu"]),
			"steps": [
				"%s 万里桥护船" % ("●" if cd_escort else "◇"),
				"%s 暗账与战陆沉舟" % ("●" if cd_duel else "◇"),
				"%s 收账出蜀" % ("●" if cd_cleared else "◇"),
			],
			"heroine_id": "hongying",
			"heroine_met": cd_heroine,
			"heroine_hint": "" if cd_heroine else "推进「暗账与战陆沉舟」即可结识祝红缨，亦可先在城中逛醉仙居。",
			"next_id": cd_next_id,
			"next_label": cd_next_lbl,
			"scenic_nodes": cd_nodes,
		},
		"hangzhou_banner": {
			"title": "主线第五章 · 临安寻剑（杭州 · 五境%d/5）" % int(sc_prog["hangzhou"]),
			"steps": [
				"%s 断桥试剑" % ("●" if hz_trial else "◇"),
				"%s 孤山与战谢清秋" % ("●" if hz_duel else "◇"),
				"%s 听剑收官" % ("●" if hz_cleared else "◇"),
			],
			"heroine_id": "chuxi",
			"heroine_met": hz_heroine,
			"heroine_hint": "" if hz_heroine else "推进「孤山与战谢清秋」即可结识林楚汐，亦可先赴听雨阁一探。",
			"next_id": hz_next_id,
			"next_label": hz_next_lbl,
			"scenic_nodes": hz_nodes,
		},
	}


static func compute_status(state: Dictionary) -> Dictionary:
	var flags: Dictionary = state.get("flags", {}) as Dictionary
	var stats: Dictionary = state.get("stats", {}) as Dictionary
	var counts: Dictionary = state.get("counts", {}) as Dictionary
	var scene_id := str(state.get("scene", ""))

	var drills := int(counts.get("pine_wind", 0)) + int(counts.get("listening_rain", 0)) + int(counts.get("returning_tide", 0)) + int(counts.get("rising_peak", 0)) + int(counts.get("swift_swallow", 0))
	if bool(flags.get("ch0_completed", false)) or bool(flags.get("campaign_ten_chapter", false)):
		return _compute_ten_chapter_status(state, flags, stats, scene_id, drills)

	var init_done := bool(flags.get("journey_initiated", false))
	var ch2_done := init_done and bool(flags.get("courtyard_human_won", false)) and not bool(flags.get("courtyard_story_pending", false))
	var ch3_done := ch2_done and bool(flags.get("wentian_boss_won", false)) and bool(flags.get("journey_departed_shushan", false))

	var cd_escort := bool(flags.get("chengdu_escort_won", false))
	var cd_duel := bool(flags.get("ch2_chengdu_won", false))
	var cd_heroine := bool(flags.get("heroine_hongying_1_done", false))
	var cd_story := cd_heroine or bool(flags.get("city_story_cd_bridge_done", false)) or bool(flags.get("city_story_cd_brocade_done", false)) or bool(flags.get("cross_city_case_1_done", false))
	var ch4_done := ch3_done and (cd_escort or cd_duel) and cd_duel

	var hz_trial := bool(flags.get("hangzhou_trial_won", false))
	var hz_duel := bool(flags.get("ch2_hangzhou_won", false))
	var hz_heroine := bool(flags.get("heroine_chuxi_1_done", false))
	var hz_story := hz_heroine or bool(flags.get("city_story_hz_plum_done", false)) or bool(flags.get("city_story_hz_hupao_done", false)) or bool(flags.get("cross_city_case_2_done", false))
	var ch5_done := ch4_done and (hz_trial or hz_duel) and hz_duel

	var ch6_done := ch5_done and bool(flags.get("ch2_altar_won", false))
	var ch7_done := ch6_done and bool(flags.get("journey_completed", false))

	var cur_ch := 1
	if init_done and not ch2_done:
		cur_ch = 2
	elif ch2_done and not ch3_done:
		cur_ch = 3
	elif ch3_done and not ch4_done:
		cur_ch = 4
	elif ch4_done and not ch5_done:
		cur_ch = 5
	elif ch5_done and not ch6_done:
		cur_ch = 6
	elif ch6_done:
		cur_ch = 7

	var next_id := ""
	var next_lbl := ""
	var hint := ""
	var trial: Dictionary = {}
	match cur_ch:
		1:
			hint = "完成山门拜师仪式，立下习剑志向并获师父叶知闲传剑。"
			next_id = "_story_shushan_initiation"
			next_lbl = "★ 第一章 · 完成拜师入道"
		2:
			trial = _trial_step(flags, scene_id, drills, int(stats.get("sword", 0)), false)
			next_id = str(trial.id)
			next_lbl = str(trial.label)
			hint = str(trial.hint)
		3:
			if not bool(flags.get("wentian_boss_won", false)):
				hint = "松院已胜！按 [K] 备好名剑药散，直登问天剑坛迎战守坛剑灵玄霄。"
				next_id = "_journey_wentian_battle"
				next_lbl = "★ 第三章 · 登问天剑坛破剑罡"
			else:
				hint = "已破问天剑罡！领师门路引与盘缠出蜀，直赴成都锦官城！"
				next_id = "_story_depart_shushan"
				next_lbl = "★ 辞别师门 · 领路引赴成都"
		4:
			if not bool(flags.get("journey_chengdu_arrived", false)):
				hint = "出蜀首站抵达成都！入城逛五十四坊、破「万里桥护船」并战西川刀主陆沉舟。"
				next_id = "_journey_enter_chengdu"
				next_lbl = "★ 第四章 · 乘舟入成都游历开战"
			elif not bool(flags.get("journey_in_chengdu", false)):
				hint = "万里桥的渡船还在，回成都接着走。"
				next_id = "_journey_enter_chengdu"
				next_lbl = "返回成都 · 万里桥"
			elif not cd_escort:
				hint = "万里桥下有人要凿船，先护船家上岸。醉仙居的祝掌柜也可稍后再访。"
				next_id = "_journey_city_battle_chengdu"
				next_lbl = "★ 迎战成都 · 万里桥护船"
			else:
				hint = "护船已胜！前往成都武林会比武台迎战西川刀主「陆沉舟」，胜后即可东渡杭州。"
				next_id = "_journey_ch2_chengdu"
				next_lbl = "★ 第四章决战 · 川蜀武林会 陆沉舟"
		5:
			if not bool(flags.get("journey_hangzhou_arrived", false)) or not bool(flags.get("hangzhou_visited", false)):
				hint = "成都胜出！顺江东渡临安杭州城，逛西湖十景并约战听剑楼主谢清秋。"
				next_id = "_journey_enter_hangzhou"
				next_lbl = "★ 第五章 · 东渡入杭州西湖"
			elif not hz_trial:
				hint = "正在杭州游历：先战「断桥烟柳 · 西湖试剑」，亦可在孤山寻梅剑与虎跑佩。"
				if not hz_heroine:
					hint = "正在杭州游历：先点右上「★ 城中偶遇」到西湖听雨阁结识撑伞少女林楚汐，再战「断桥烟柳 · 西湖试剑」。"
				next_id = "_journey_city_battle_hangzhou"
				next_lbl = "★ 迎战杭州 · 断桥西湖试剑"
			else:
				hint = "西湖初试告捷！赴听剑楼接「谢清秋」十招约战，胜出直指苍玄古坛终局！"
				next_id = "_journey_ch2_hangzhou"
				next_lbl = "★ 第五章决战 · 听剑楼 谢清秋"
		6:
			hint = "双城名宿皆服！整备「剑心行囊 [K]」，赴江南苍玄古剑坛迎来二阶段终局决战！"
			next_id = "_journey_finale_battle"
			next_lbl = "★ 第六章 · 苍玄古剑坛终局决战"
		7:
			hint = "全七章江湖主线已破关！重温围炉夜话与八大结局水墨画卷，或自由续游双城与论剑塔。"
			next_id = "_journey_open_ending"
			next_lbl = "★ 第七章 · 围炉茶话与多结局画卷"

	var rows: Array[Dictionary] = []
	var done_map := [init_done, ch2_done, ch3_done, ch4_done, ch5_done, ch6_done, ch7_done]
	for idx: int in range(CHAPTERS.size()):
		var cdef := CHAPTERS[idx]
		var copy := cdef.duplicate(true)
		copy["index"] = idx + 1
		copy["done"] = bool(done_map[idx])
		copy["active"] = (idx + 1 == cur_ch)
		rows.append(copy)

	# City banner descriptors when inside Chengdu or Hangzhou
	var cd_next_id := "_journey_city_battle_chengdu"
	var cd_next_lbl := "★ 万里桥护船战"
	if cd_escort and not cd_duel:
		cd_next_id = "_journey_ch2_chengdu"
		cd_next_lbl = "★ 挑战陆沉舟（川蜀武林会）"
	elif cd_duel:
		cd_next_id = "_journey_enter_hangzhou"
		cd_next_lbl = "★ 东渡赴杭州城 ▶"

	var hz_next_id := "_journey_city_battle_hangzhou"
	var hz_next_lbl := "★ 断桥西湖试剑"
	if hz_trial and not hz_duel:
		hz_next_id = "_journey_ch2_hangzhou"
		hz_next_lbl = "★ 约战谢清秋（听剑楼十招）"
	elif hz_duel:
		hz_next_id = "_journey_finale_battle"
		hz_next_lbl = "★ 苍玄古坛终战 ▶"

	var sc_prog7 := scenic_progress_summary(flags)
	var cd_nodes7 := scenic_nodes_for_region("chengdu", flags, -1)
	var hz_nodes7 := scenic_nodes_for_region("hangzhou", flags, -1)
	return {
		"chapter": cur_ch,
		"chapter_title": "第 %s 章 · %s" % [str(CHAPTERS[cur_ch - 1]["num"]), str(CHAPTERS[cur_ch - 1]["title"])],
		"all_done": ch7_done,
		"chapters": rows,
		"hint": hint,
		"next_action_id": next_id,
		"trial_actions": trial.get("extra", []),
		"tracker_header": "◆ 七章速通 · 第 %d/7 章" % cur_ch,
		"next_action_label": next_lbl,
		"shushan_scenic_nodes": scenic_nodes_for_region("shushan", flags, cur_ch if cur_ch <= 3 else (9 if cur_ch == 7 else -1)),
		"scenic_progress": sc_prog7,
		"chengdu_banner": {
			"title": "主线第四章 · 锦官行旅（成都 · 五境%d/5）" % int(sc_prog7["chengdu"]),
			"steps": [
				"%s 城中偶遇 · 红缨" % ("●" if cd_story else "◇"),
				"%s 万里桥护船" % ("●" if cd_escort else "◇"),
				"%s 战陆沉舟" % ("●" if cd_duel else "◇"),
			],
			"heroine_id": "hongying",
			"heroine_met": cd_heroine,
			"heroine_hint": "" if cd_heroine else "锦里醉仙居的火辣女掌柜似乎在等你——点「★ 城中偶遇」结识祝红缨。",
			"next_id": cd_next_id,
			"next_label": cd_next_lbl,
			"scenic_nodes": cd_nodes7,
		},
		"hangzhou_banner": {
			"title": "主线第五章 · 临安寻剑（杭州 · 五境%d/5）" % int(sc_prog7["hangzhou"]),
			"steps": [
				"%s 城中偶遇 · 楚汐" % ("●" if hz_story else "◇"),
				"%s 断桥试剑" % ("●" if hz_trial else "◇"),
				"%s 战谢清秋" % ("●" if hz_duel else "◇"),
			],
			"heroine_id": "chuxi",
			"heroine_met": hz_heroine,
			"heroine_hint": "" if hz_heroine else "西湖听雨阁的撑伞少女正在雨中抄书——点「★ 城中偶遇」结识林楚汐。",
			"next_id": hz_next_id,
			"next_label": hz_next_lbl,
			"scenic_nodes": hz_nodes7,
		},
	}


static func apply_story_choice(scene_id: String, choice_idx: int, state: Dictionary, persona: RefCounted = null, chronicle: RefCounted = null) -> Dictionary:
	var flags: Dictionary = state.get("flags", {}) as Dictionary
	var def := get_story_scene(scene_id, flags)
	if def.is_empty():
		return {"ok": false, "message": "未找到剧情章节。"}
	var trial_scene := str(def.get("scene_id", scene_id))
	if bool(flags.get("journey_mode", false)) and trial_scene in [
		"story_depart_shushan", "story_ch3_m3_flashback", "story_ch3_l3_departure_tea",
		"story_ch3_s4_fengliu_knife", "story_arrive_chengdu", "story_ch4_arrive_chengdu",
	]:
		var expected := pending_departure_scene(flags)
		var mapped := _mapped_ch0_campaign_scene_id(expected, flags)
		if trial_scene != (mapped if not mapped.is_empty() else expected):
			return {"ok": false, "message": "请从当前行旅接续，路引与盘缠只领一次。"}
	var trial_done := bool(flags.get("courtyard_story_complete", false))
	if trial_scene == "story_ch2_mentor_review" and not bool(flags.get("courtyard_review_pending", false)):
		return {"ok": false, "message": "此番问剑已经记下。"}
	if trial_scene in ["story_ch2_m2_iron_wedge", "story_ch2_q_ferry_workshop", "story_shushan_after_courtyard", "story_ch2_l2_slow_half_inch"]:
		var wedge_done := trial_scene == "story_ch2_m2_iron_wedge" and bool(flags.get("ch2_wedge_inspected", false))
		var workshop_done := trial_scene == "story_ch2_q_ferry_workshop" and bool(flags.get("ch2_workshop_resolved", false))
		if trial_done or bool(flags.get("courtyard_review_pending", false)) or wedge_done or workshop_done:
			return {"ok": false, "message": "这一段已记入行旅，请从当前目标继续。"}
	if bool(flags.get("journey_mode", false)):
		var ch4_dup := (
			(trial_scene == "story_ch4_m4_bridge" and bool(flags.get("ch4_bridge_ledger_done", false)))
			or (trial_scene == "story_ch4_h2_nine_lamps" and bool(flags.get("ch4_h2_nine_lamps_done", false)))
			or (trial_scene == "story_ch4_h1_h4_decision" and bool(flags.get("ch4_port_decision_done", false)))
			or (trial_scene == "story_ch4_q_xiaotang_clinic" and bool(flags.get("ch4_xiaotang_clinic_done", false)))
			or (trial_scene == "story_ch2_chengdu_pre" and bool(flags.get("ch2_chengdu_pre_done", false)))
			or (trial_scene == "story_ch4_m4_post_trial" and bool(flags.get("journey_chengdu_cleared", false)))
			or (trial_scene == "story_ch2_chengdu_post" and bool(flags.get("ch2_chengdu_post_done", false)))
		)
		var ch5_dup := (
			(trial_scene == "story_ch5_m5_gushan" and bool(flags.get("ch5_gushan_done", false)))
			or (trial_scene == "story_ch5_l4_shushan_letter" and bool(flags.get("ch5_l4_letter_done", false)))
			or (trial_scene == "story_ch5_m5_fire_and_c4" and bool(flags.get("ch5_fire_c4_done", false)))
			or (trial_scene == "story_ch5_q_yunzhou_map" and bool(flags.get("ch5_yunzhou_map_done", false)))
			or (trial_scene == "story_ch2_hangzhou_pre" and bool(flags.get("ch2_hangzhou_pre_done", false)))
			or (trial_scene == "story_ch5_m5_post_duel" and bool(flags.get("journey_hangzhou_cleared", false)))
			or (trial_scene == "story_ch2_hangzhou_post" and bool(flags.get("ch2_hangzhou_post_done", false)))
		)
		if ch4_dup or ch5_dup:
			return {"ok": false, "message": "这一段已记入行旅，请从当前目标继续。"}
	var choices: Array = def.get("choices", []) as Array
	var msg := ""
	var next_action := str(def.get("next_action", ""))
	var early_ending: Dictionary = {}
	var resolved_talent := ""
	if not choices.is_empty():
		var idx := clampi(choice_idx, 0, choices.size() - 1)
		var ch: Dictionary = choices[idx] as Dictionary
		if ch.get("early_ending") is Dictionary and not (ch["early_ending"] as Dictionary).is_empty():
			early_ending = (ch["early_ending"] as Dictionary).duplicate(true)
			var e_flag := str(early_ending.get("flag", ""))
			if not e_flag.is_empty() and flags.has(e_flag):
				flags[e_flag] = true
			return {
				"ok": true,
				"message": str(early_ending.get("title", "早期结局")),
				"early_ending": early_ending,
				"next_action": "",
			}
		var tal := str(ch.get("talent", ""))
		if not tal.is_empty():
			BuildSystem.select_talent(flags, tal)
			resolved_talent = tal
		var st_gains: Dictionary = ch.get("stats", {}) as Dictionary
		_apply_story_stat_gains(state, st_gains)
		var f_sets: Dictionary = ch.get("flags", {}) as Dictionary
		for fk: Variant in f_sets.keys():
			var k_str := str(fk)
			if k_str == "sword_heart_stance":
				continue
			flags[k_str] = f_sets[fk]
		var stance_set := str(ch.get("set_sword_heart_stance", "")).strip_edges()
		if not stance_set.is_empty():
			flags["sword_heart_stance"] = stance_set
		if bool(ch.get("resolve_origin_breakout_talent", false)):
			var origin_id := ChapterLoaderCls.origin_from_flags(flags)
			var breakout_id := str(ch.get("breakout_id", ChapterLoaderCls.breakout_from_flags(flags)))
			resolved_talent = ChapterLoaderCls.resolve_origin_breakout_talent(origin_id, breakout_id)
			BuildSystem.select_talent(flags, resolved_talent)
		if persona != null and ch.get("persona_obs") is Dictionary:
			var obs := ch["persona_obs"] as Dictionary
			var obs_id := str(obs.get("id", ""))
			if not obs_id.is_empty() and persona.has_method("observe"):
				persona.call("observe", obs_id, obs.get("deltas", {}) as Dictionary, str(obs.get("phase", "p1")))
		if chronicle != null and ch.get("chronicle_event") is Dictionary:
			var cev := ch["chronicle_event"] as Dictionary
			var ev_id := str(cev.get("id", ""))
			if not ev_id.is_empty() and chronicle.has_method("record"):
				chronicle.call("record", ev_id, int(cev.get("chapter", 0)), str(cev.get("tag", "")), str(cev.get("summary", "")), cev.get("args", {}) as Dictionary)
		if ch.has("next_action"):
			next_action = str(ch.get("next_action", ""))
		msg = str(ch.get("finish_msg", "已立定志向！"))
		var sel_comp := str(ch.get("select_companion", "")).strip_edges()
		if not sel_comp.is_empty():
			BuildSystem.select_companion(flags, state, sel_comp, false)
		var eq_slot := str(ch.get("equip_martial_slot", "")).strip_edges()
		if not eq_slot.is_empty():
			var eq_res := BuildSystem.quick_equip_martial_slot(flags, state, eq_slot, false)
			if bool(eq_res.get("ok", false)):
				msg += "（%s）" % str(eq_res.get("message", ""))
	else:
		var st_g2: Dictionary = def.get("finish_stats", {}) as Dictionary
		_apply_story_stat_gains(state, st_g2)
		var f_s2: Dictionary = def.get("finish_flags", {}) as Dictionary
		for fk2: Variant in f_s2.keys():
			var k2_str := str(fk2)
			if k2_str == "sword_heart_stance":
				continue
			flags[k2_str] = f_s2[fk2]
		msg = str(def.get("finish_msg", "剧情推进完成！"))
	if trial_scene in ["story_shushan_after_courtyard", "story_ch2_l2_slow_half_inch"]:
		flags["courtyard_story_pending"] = false
		flags["courtyard_story_complete"] = true
	elif trial_scene == "story_ch2_q_ferry_workshop":
		flags["courtyard_story_pending"] = true
		flags["courtyard_workshop_duel_pending"] = next_action == "ch2_workshop_skirmish"
	return {
		"ok": true,
		"message": msg,
		"next_action": next_action,
		"resolved_talent": resolved_talent,
		"early_ending": early_ending,
	}


static func _apply_story_stat_gains(state: Dictionary, st_gains: Dictionary) -> void:
	var has_session_stats: bool = not state.is_empty() and (state.get("stats") is Dictionary) and (state["stats"] as Dictionary).has("energy")
	var st_dict: Dictionary = state.get("stats", {}) as Dictionary
	for sk: Variant in st_gains.keys():
		var k_s := str(sk)
		if has_session_stats and not st_dict.has(k_s):
			if k_s == "attack" and st_dict.has("sword"):
				k_s = "sword"
			else:
				continue
		BuildSystem.add_stat(state, k_s, int(st_gains[sk]), state.is_empty())


static func build_city_campaign_banner(info: Dictionary, is_hangzhou: bool, on_story: Callable, on_action: Callable) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "CampaignCityBanner"
	panel.anchor_left = 0.0
	panel.anchor_right = 0.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 14
	panel.offset_right = 468
	panel.offset_bottom = -52 if is_hangzhou else -16
	panel.offset_top = panel.offset_bottom - 116
	panel.z_index = 40
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.11, 0.09, 0.07, 0.90)
	st.border_color = Color("#d8b668")
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	st.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", st)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	panel.add_child(vb)

	var top_r := HBoxContainer.new()
	top_r.add_theme_constant_override("separation", 8)
	vb.add_child(top_r)
	var tl := Label.new()
	tl.text = str(info.get("title", "主线行程"))
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.add_theme_font_size_override("font_size", 17)
	tl.add_theme_color_override("font_color", Color("#ffe29a"))
	top_r.add_child(tl)

	var steps_txt := " · ".join(info.get("steps", []) as Array)
	var sl := Label.new()
	sl.text = steps_txt
	sl.add_theme_font_size_override("font_size", 15)
	sl.add_theme_color_override("font_color", Color("#f2e8d2"))
	vb.add_child(sl)

	var heroine_hint := str(info.get("heroine_hint", ""))
	if not heroine_hint.is_empty():
		var hl := Label.new()
		hl.name = "BannerHeroineHint"
		hl.text = "◆ " + heroine_hint
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hl.add_theme_font_size_override("font_size", 14)
		hl.add_theme_color_override("font_color", Color("#f6b8c8") if is_hangzhou else Color("#ffb27a"))
		vb.add_child(hl)
		panel.offset_top -= 24

	var btn_r := HBoxContainer.new()
	btn_r.add_theme_constant_override("separation", 8)
	vb.add_child(btn_r)

	var sb := Button.new()
	sb.name = "BannerCityStoryBtn"
	sb.text = "★ 城中偶遇"
	sb.custom_minimum_size = Vector2(114, 36)
	sb.add_theme_font_size_override("font_size", 15)
	var ss := StyleBoxFlat.new()
	ss.bg_color = Color("#2f6356")
	ss.border_color = Color("#d8b668")
	ss.set_border_width_all(1)
	if not heroine_hint.is_empty():
		sb.text = "★ 结识楚汐" if is_hangzhou else "★ 结识红缨"
		ss.bg_color = Color("#3a7a6c") if is_hangzhou else Color("#8a3529")
		ss.border_color = Color("#ffe29a")
		ss.set_border_width_all(2)
	ss.set_corner_radius_all(5)
	ss.set_content_margin_all(6)
	sb.add_theme_stylebox_override("normal", ss)
	sb.add_theme_color_override("font_color", Color("#fff8e4"))
	sb.pressed.connect(func() -> void:
		if on_story.is_valid():
			on_story.call()
	)
	btn_r.add_child(sb)

	var next_id := str(info.get("next_id", ""))
	if not next_id.is_empty():
		var nb := Button.new()
		nb.name = "BannerNextBattleBtn"
		nb.text = str(info.get("next_label", "前往主线战斗 ▶"))
		nb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nb.custom_minimum_size.y = 36
		nb.add_theme_font_size_override("font_size", 16)
		var ns := StyleBoxFlat.new()
		ns.bg_color = Color("#74281f")
		ns.border_color = Color("#ffe29a")
		ns.set_border_width_all(1)
		ns.set_corner_radius_all(5)
		ns.set_content_margin_all(6)
		nb.add_theme_stylebox_override("normal", ns)
		nb.add_theme_color_override("font_color", Color("#fff8e4"))
		nb.pressed.connect(func() -> void:
			if on_action.is_valid():
				on_action.call(next_id)
		)
		btn_r.add_child(nb)

	var sc_nodes: Array = info.get("scenic_nodes", []) as Array
	if not sc_nodes.is_empty():
		var sc_row := HBoxContainer.new()
		sc_row.name = "BannerScenicNodesRow"
		sc_row.add_theme_constant_override("separation", 5)
		vb.add_child(sc_row)
		for sn_v: Variant in sc_nodes:
			if not (sn_v is Dictionary):
				continue
			var sn := sn_v as Dictionary
			var sn_done := bool(sn.get("done", false))
			var sn_id := str(sn.get("stage_id", ""))
			var sn_act := str(sn.get("action_id", "_journey_scenic_story:" + sn_id))
			var chip := Button.new()
			chip.name = "BannerScenicBtn_" + sn_id
			chip.text = ("%s%s" % ["●" if sn_done else "◇", str(sn.get("short", ""))])
			chip.tooltip_text = "%s · 点击体验剧情与实战" % str(sn.get("title", ""))
			chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			chip.custom_minimum_size = Vector2(72, 28)
			chip.add_theme_font_size_override("font_size", 13)
			var cs := StyleBoxFlat.new()
			cs.bg_color = Color("#1e463a") if sn_done else Color("#242019")
			cs.border_color = Color("#9ad6b5") if sn_done else Color("#9e8453")
			cs.set_border_width_all(1)
			cs.set_corner_radius_all(4)
			cs.set_content_margin_all(3)
			chip.add_theme_stylebox_override("normal", cs)
			chip.add_theme_color_override("font_color", Color("#d7ffe5") if sn_done else Color("#f4e8ca"))
			chip.pressed.connect(func() -> void:
				if on_action.is_valid():
					on_action.call(sn_act)
			)
			sc_row.add_child(chip)
		panel.offset_top -= 34

	return panel
