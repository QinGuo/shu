extends RefCounted
class_name XiakeMonthDirector

## 《侠客风云传 / 武林群侠传》式「蜀山一月养成」核心月历与旬回事件导演：
##   - 霜秋一月分为 上旬（初·中·末）/ 中旬（初·中·末）/ 下旬（初·中·末）共 9 旬回，第 10 回进入月终结业。
##   - 每旬回拥有 100 精力自由分配：习武快捷练功（受心情倍率与命格加成）、六艺小游戏、蜀山五景闲逛、同门赠礼、双城见闻。
##   - 所有 `month_*` 布尔标记均严格定义于 `games/shu_chapter1/game.json`，完全兼容存档读写。

const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const StrollEncounters := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
const EndingGallery := preload("res://scripts/chapter1/xiake_ending_gallery.gd")

const MONTH_NAME := "霜秋月"
const YEAR_LABEL := "蜀山一年"

const YEAR_SCHEDULE: Array[Dictionary] = [
	{
		"turn": 1,
		"season_idx": 0,
		"xun_idx": 0,
		"season_name": "春·初试松风",
		"xun_name": "正月",
		"sub_name": "立春",
		"full_label": "正月 · 立春",
		"lantern_text": "正\n月\n春",
		"weather_id": "blossom",
		"day_sync": 1,
		"theme_hint": "立春开山 · 命格定志",
		"event_id": "year_ev_01",
		"event_title": "正月立春 · 开山授剑",
		"event_flag": "year_ev_01_done",
	},
	{
		"turn": 2,
		"season_idx": 0,
		"xun_idx": 0,
		"season_name": "春·初试松风",
		"xun_name": "二月",
		"sub_name": "春雨",
		"full_label": "二月 · 春雨",
		"lantern_text": "二\n月\n春",
		"weather_id": "blossom",
		"day_sync": 1,
		"theme_hint": "药谷春雾 · 同小棠听岚巡山",
		"event_id": "year_ev_02",
		"event_title": "二月春谷 · 雾涧辨药",
		"event_flag": "year_ev_02_done",
	},
	{
		"turn": 3,
		"season_idx": 0,
		"xun_idx": 0,
		"season_name": "春·初试松风",
		"xun_name": "三月",
		"sub_name": "清明",
		"full_label": "三月 · 清明",
		"lantern_text": "三\n月\n春",
		"weather_id": "blossom",
		"day_sync": 1,
		"theme_hint": "清明试剑 · 余观涛师叔考校",
		"event_id": "year_ev_03",
		"event_title": "三月清明 · 山门考校",
		"event_flag": "year_ev_03_done",
	},
	{
		"turn": 4,
		"season_idx": 1,
		"xun_idx": 1,
		"season_name": "夏·江湖初鸣",
		"xun_name": "四月",
		"sub_name": "初夏",
		"full_label": "四月 · 初夏",
		"lantern_text": "四\n月\n夏",
		"weather_id": "firefly",
		"day_sync": 1,
		"theme_hint": "翠竹棋亭 · 谢清秋做客对棋",
		"event_id": "year_ev_04",
		"event_title": "四月初夏 · 竹亭对棋",
		"event_flag": "year_ev_04_done",
	},
	{
		"turn": 5,
		"season_idx": 1,
		"xun_idx": 1,
		"season_name": "夏·江湖初鸣",
		"xun_name": "五月",
		"sub_name": "盛夏",
		"full_label": "五月 · 盛夏",
		"lantern_text": "五\n月\n夏",
		"weather_id": "firefly",
		"day_sync": 2,
		"theme_hint": "蜀山茶会 · 客商云集共赏好物",
		"event_id": "year_ev_05",
		"event_title": "五月盛夏 · 蜀山茶会",
		"event_flag": "year_ev_05_done",
	},
	{
		"turn": 6,
		"season_idx": 1,
		"xun_idx": 1,
		"season_name": "夏·江湖初鸣",
		"xun_name": "六月",
		"sub_name": "夏雨",
		"full_label": "六月 · 夏雨",
		"lantern_text": "六\n月\n夏",
		"weather_id": "firefly",
		"day_sync": 2,
		"theme_hint": "锦官急书 · 南下成都启《成都总志》",
		"event_id": "year_ev_06",
		"event_title": "六月夏雨 · 锦官飞书",
		"event_flag": "year_ev_06_done",
	},
	{
		"turn": 7,
		"season_idx": 2,
		"xun_idx": 2,
		"season_name": "秋·问剑群侠",
		"xun_name": "七月",
		"sub_name": "初秋",
		"full_label": "七月 · 初秋",
		"lantern_text": "七\n月\n秋",
		"weather_id": "maple",
		"day_sync": 2,
		"theme_hint": "秋夕星灯 · 月下长廊深谈赠礼",
		"event_id": "year_ev_07",
		"event_title": "七月初秋 · 星灯赠礼",
		"event_flag": "year_ev_07_done",
	},
	{
		"turn": 8,
		"season_idx": 2,
		"xun_idx": 2,
		"season_name": "秋·问剑群侠",
		"xun_name": "八月",
		"sub_name": "中秋",
		"full_label": "八月 · 中秋",
		"lantern_text": "八\n月\n秋",
		"weather_id": "maple",
		"day_sync": 2,
		"theme_hint": "中秋大比 · 校场鸣鼓问鼎",
		"event_id": "year_ev_08",
		"event_title": "八月中秋 · 演武大比",
		"event_flag": "year_ev_08_done",
	},
	{
		"turn": 9,
		"season_idx": 2,
		"xun_idx": 2,
		"season_name": "秋·问剑群侠",
		"xun_name": "九月",
		"sub_name": "重阳",
		"full_label": "九月 · 重阳",
		"lantern_text": "九\n月\n秋",
		"weather_id": "maple",
		"day_sync": 3,
		"theme_hint": "重阳登高 · 青城陆沉舟战帖",
		"event_id": "year_ev_09",
		"event_title": "九月重阳 · 陆沉舟邀战",
		"event_flag": "year_ev_09_done",
	},
	{
		"turn": 10,
		"season_idx": 3,
		"xun_idx": 3,
		"season_name": "冬·霜雪问天",
		"xun_name": "十月",
		"sub_name": "初霜",
		"full_label": "十月 · 初霜",
		"lantern_text": "十\n月\n冬",
		"weather_id": "frost",
		"day_sync": 3,
		"theme_hint": "初霜东赴 · 下山杭州启《杭州总志》",
		"event_id": "year_ev_10",
		"event_title": "十月初霜 · 西湖听剑",
		"event_flag": "year_ev_10_done",
	},
	{
		"turn": 11,
		"season_idx": 3,
		"xun_idx": 3,
		"season_name": "冬·霜雪问天",
		"xun_name": "冬月",
		"sub_name": "风雪",
		"full_label": "冬月 · 风雪",
		"lantern_text": "冬\n月\n雪",
		"weather_id": "frost",
		"day_sync": 3,
		"theme_hint": "雪夜松崖 · 群侠合战试剑锋",
		"event_id": "year_ev_11",
		"event_title": "冬月风雪 · 松崖合战",
		"event_flag": "year_ev_11_done",
	},
	{
		"turn": 12,
		"season_idx": 3,
		"xun_idx": 3,
		"season_name": "冬·霜雪问天",
		"xun_name": "十二月",
		"sub_name": "岁末",
		"full_label": "十二月 · 岁末",
		"lantern_text": "岁\n末\n毕",
		"weather_id": "frost",
		"day_sync": 3,
		"theme_hint": "岁末大考 · 问天古坛终局试剑",
		"event_id": "year_ev_12",
		"event_title": "十二月岁末 · 问天终考",
		"event_flag": "year_ev_12_done",
	},
]

const TURN_SCHEDULE: Array[Dictionary] = [
	{
		"turn": 1,
		"xun_idx": 0,
		"xun_name": "上旬",
		"sub_name": "初",
		"full_label": "霜秋 · 上旬初",
		"lantern_text": "上\n旬\n初",
		"day_sync": 1,
		"theme_hint": "开月授剑 · 定本月修行重心",
		"event_id": "month_ev_open",
		"event_title": "开月授剑 · 命格定志",
		"event_flag": "month_ev_open_done",
	},
	{
		"turn": 2,
		"xun_idx": 0,
		"xun_name": "上旬",
		"sub_name": "中",
		"full_label": "霜秋 · 上旬中",
		"lantern_text": "上\n旬\n中",
		"day_sync": 1,
		"theme_hint": "自由修习 · 习武六艺五景闲逛",
		"event_id": "",
		"event_title": "自由修习旬回",
		"event_flag": "",
	},
	{
		"turn": 3,
		"xun_idx": 0,
		"xun_name": "上旬",
		"sub_name": "末",
		"full_label": "霜秋 · 上旬末",
		"lantern_text": "上\n旬\n末",
		"day_sync": 1,
		"theme_hint": "山门考校 · 余观涛师叔点拨",
		"event_id": "month_ev_guantao",
		"event_title": "山门考校 · 余观涛点拨",
		"event_flag": "month_ev_guantao_done",
	},
	{
		"turn": 4,
		"xun_idx": 1,
		"xun_name": "中旬",
		"sub_name": "初",
		"full_label": "霜秋 · 中旬初",
		"lantern_text": "中\n旬\n初",
		"day_sync": 2,
		"theme_hint": "演武小比 · 校场鸣鼓试剑",
		"event_id": "month_ev_tourney",
		"event_title": "蜀山演武小比 · 校场鸣鼓",
		"event_flag": "month_ev_tourney_done",
	},
	{
		"turn": 5,
		"xun_idx": 1,
		"xun_name": "中旬",
		"sub_name": "中",
		"full_label": "霜秋 · 中旬中",
		"lantern_text": "中\n旬\n中",
		"day_sync": 2,
		"theme_hint": "蜀山茶会 · 客商云集共赏好物",
		"event_id": "month_ev_fair",
		"event_title": "蜀山茶会 · 客商云集",
		"event_flag": "month_ev_fair_done",
	},
	{
		"turn": 6,
		"xun_idx": 1,
		"xun_name": "中旬",
		"sub_name": "末",
		"full_label": "霜秋 · 中旬末",
		"lantern_text": "中\n旬\n末",
		"day_sync": 2,
		"theme_hint": "青城战帖 · 宿敌陆沉舟约战",
		"event_id": "month_ev_rival",
		"event_title": "青城战帖 · 陆沉舟邀战",
		"event_flag": "month_ev_rival_done",
	},
	{
		"turn": 7,
		"xun_idx": 2,
		"xun_name": "下旬",
		"sub_name": "初",
		"full_label": "霜秋 · 下旬初",
		"lantern_text": "下\n旬\n初",
		"day_sync": 3,
		"theme_hint": "双城飞书 · 启成都/杭州双城总志",
		"event_id": "month_ev_cities",
		"event_title": "双城飞书 · 成都与西湖",
		"event_flag": "month_ev_cities_done",
	},
	{
		"turn": 8,
		"xun_idx": 2,
		"xun_name": "下旬",
		"sub_name": "中",
		"full_label": "霜秋 · 下旬中",
		"lantern_text": "下\n旬\n中",
		"day_sync": 3,
		"theme_hint": "月下听雨 · 情义深谈赠信物",
		"event_id": "month_ev_bond",
		"event_title": "月下听雨 · 情义深谈",
		"event_flag": "month_ev_bond_done",
	},
	{
		"turn": 9,
		"xun_idx": 2,
		"xun_name": "下旬",
		"sub_name": "末",
		"full_label": "霜秋 · 下旬末",
		"lantern_text": "下\n旬\n末",
		"day_sync": 3,
		"theme_hint": "月终大考 · 问天古坛与前夜",
		"event_id": "month_ev_finale",
		"event_title": "月终大考 · 问天古坛试剑",
		"event_flag": "month_ev_finale_done",
	},
]

const MONTHLY_DRILLS: Array[Dictionary] = [
	{
		"id": "month_drill_sword",
		"used_flag": "month_drill_sword_used",
		"label": "基本剑功 · 晨练松风",
		"desc": "精力 -35 ｜ 剑术 +4、修为 +2（心境 ±25% · 武学命格加成）",
		"energy": 35,
		"easel": "sword",
		"stats": {"sword": 4, "cultivation": 2, "mood": -4},
		"talent_bonus": {"id": "talent_wuxue", "sword": 2, "cultivation": 1},
	},
	{
		"id": "month_drill_qi",
		"used_flag": "month_drill_qi_used",
		"label": "内功吐纳 · 静坐听雨",
		"desc": "精力 -35 ｜ 修为 +4、理解 +2、心情 +3（博记命格再加理解）",
		"energy": 35,
		"easel": "dao",
		"stats": {"cultivation": 4, "understanding": 2, "mood": 3},
		"talent_bonus": {"id": "talent_boji", "cultivation": 1, "understanding": 2},
	},
	{
		"id": "month_drill_qinggong",
		"used_flag": "month_drill_qinggong_used",
		"label": "轻功身法 · 踏竹登崖",
		"desc": "精力 -30 ｜ 理解 +3、剑术 +2、心情 +2（轻功命格再加剑术）",
		"energy": 30,
		"easel": "sword",
		"stats": {"understanding": 3, "sword": 2, "mood": 2},
		"talent_bonus": {"id": "talent_qinggong", "sword": 2, "understanding": 1},
	},
	{
		"id": "month_drill_spar",
		"used_flag": "month_drill_spar_used",
		"label": "同门对拆 · 联手演剑",
		"desc": "精力 -40 ｜ 剑术 +3、修为 +2、三同门情义 +5（风流命格加成）",
		"energy": 40,
		"easel": "tea",
		"stats": {"sword": 3, "cultivation": 2, "affinity_tinglan": 5, "affinity_xiaotang": 5, "affinity_yunzhou": 5},
		"talent_bonus": {"id": "talent_fengliu", "sword": 1, "mood": 3},
	},
]

const YEAR_COMPANION_BONDS: Array[Dictionary] = [
	{
		"id": "yr_bond_tinglan_1",
		"flag": "yr_bond_tinglan_1",
		"season_idx": 0,
		"companion": "tinglan",
		"scene_id": "stroll_pine_cliff",
		"badge": "春之季 · 听岚心事",
		"title": "松间拭霜剑",
		"speaker": "沈听岚",
		"actors": [{"id": "tinglan", "expr": "determined", "x": 0.62, "facing": -1}],
		"line": "春寒未散，沈听岚独坐松崖边拭剑，抬眼见你走来：「开春练功讲究松腰沉气，你要不要陪我拆三十招正手剑？」",
		"choices": [
			{"label": "拔剑陪练三十招（听岚情义 +12 · 剑术 +2）", "stats": {"affinity_tinglan": 12, "sword": 2, "mood": 6}, "flags": ["yr_bond_tinglan_1"], "reply": "两柄青松剑连响三十声，沈听岚收剑轻笑：「你这一春进步极快，松崖剑势已见章法。」"},
			{"label": "留步替他添一盏温茶（听岚情义 +10 · 心情 +10）", "stats": {"affinity_tinglan": 10, "mood": 10}, "flags": ["yr_bond_tinglan_1"], "reply": "沈听岚接过热茶缓了一口气：「有你在身旁看着，练剑总算没那么孤清。」"},
		],
	},
	{
		"id": "yr_bond_xiaotang_1",
		"flag": "yr_bond_xiaotang_1",
		"season_idx": 0,
		"companion": "xiaotang",
		"scene_id": "stroll_herb_valley",
		"badge": "春之季 · 小棠心事",
		"title": "药圃寻春芽",
		"speaker": "唐小棠",
		"actors": [{"id": "xiaotang", "expr": "happy", "x": 0.62, "facing": -1}],
		"line": "唐小棠蹲在石阶旁指着一株新探芽的七叶草：「春天刚醒，百草才探头，师兄要不要帮我一起采春芽入药？」",
		"choices": [
			{"label": "俯身共采一筐新草药（小棠情义 +12 · 修为 +2）", "stats": {"affinity_xiaotang": 12, "cultivation": 2, "mood": 8}, "flags": ["yr_bond_xiaotang_1"], "reply": "小棠抱着满筐春芽眉开眼笑：「这下夏天煎回春散就不愁缺好药啦！」"},
			{"label": "替她留记药圃水脉位置（小棠情义 +10 · 理解 +2）", "stats": {"affinity_xiaotang": 10, "understanding": 2, "mood": 6}, "flags": ["yr_bond_xiaotang_1"], "reply": "唐小棠接过小册子直点头：「还是师兄细心，明年春我再也不怕找错石阶啦。」"},
		],
	},
	{
		"id": "yr_bond_yunzhou_1",
		"flag": "yr_bond_yunzhou_1",
		"season_idx": 0,
		"companion": "yunzhou",
		"scene_id": "stroll_bamboo_pavilion",
		"badge": "春之季 · 云舟心事",
		"title": "竹亭摆初局",
		"speaker": "顾云舟",
		"actors": [{"id": "yunzhou", "expr": "happy", "x": 0.62, "facing": -1}],
		"line": "顾云舟摇开竹扇，石桌上摆好一局春棋：「风动竹影正是落子时节，今天不聊正经书，就陪我随手下一盘闲棋可好？」",
		"choices": [
			{"label": "执黑先手落子问变（云舟情义 +12 · 理解 +2）", "stats": {"affinity_yunzhou": 12, "understanding": 2, "mood": 6}, "flags": ["yr_bond_yunzhou_1"], "reply": "顾云舟笑叹：「春棋才摆开你便敢抢中腹，这一年怕是要把我的旧谱全翻个新了。」"},
			{"label": "听他讲半局江湖掌故（云舟情义 +10 · 钱文 +30）", "stats": {"affinity_yunzhou": 10, "silver": 30, "mood": 8}, "flags": ["yr_bond_yunzhou_1"], "reply": "云舟将锦囊里的江南见闻一并相赠，令你对今夏远游甚多期待。"},
		],
	},
	{
		"id": "yr_bond_tinglan_2",
		"flag": "yr_bond_tinglan_2",
		"season_idx": 1,
		"companion": "tinglan",
		"scene_id": "stroll_corridor",
		"badge": "夏之季 · 听岚心事",
		"title": "雨廊共避雷",
		"speaker": "沈听岚",
		"actors": [{"id": "tinglan", "expr": "surprised", "x": 0.62, "facing": -1}],
		"line": "盛夏急雨伴雷声滚过山谷，沈听岚立在走廊柱旁望雨：「夏雷响亮最像剑招起势，你能分清哪一声是雷风、哪一声是水击青石么？」",
		"choices": [
			{"label": "静心辨音随雷步拆招（听岚情义 +12 · 剑术 +2）", "stats": {"affinity_tinglan": 12, "sword": 2, "understanding": 1}, "flags": ["yr_bond_tinglan_2"], "reply": "听岚眼中一亮：「外门弟子只怕雷声震耳，只你肯借雷势稳住收剑节奏。」"},
			{"label": "借檐下灯火一起磨去剑上水痕（听岚情义 +10 · 心情 +10）", "stats": {"affinity_tinglan": 10, "mood": 10}, "flags": ["yr_bond_tinglan_2"], "reply": "油布缓缓拭过冷铁，沈听岚话比平日多了两分，雨声也变得轻慢下来。"},
		],
	},
	{
		"id": "yr_bond_xiaotang_2",
		"flag": "yr_bond_xiaotang_2",
		"season_idx": 1,
		"companion": "xiaotang",
		"scene_id": "stroll_herb_valley",
		"badge": "夏之季 · 小棠心事",
		"title": "清泉煮夏茶",
		"speaker": "唐小棠",
		"actors": [{"id": "xiaotang", "expr": "happy", "x": 0.62, "facing": -1}],
		"line": "唐小棠挽起袖口正在井边淘青叶：「夏伏天练剑容易心里生燥，我试着用薄荷配清茶，师兄敢不敢当第一个试喝的人？」",
		"choices": [
			{"label": "一口饮尽替她点出茶味（小棠情义 +12 · 心情 +12）", "stats": {"affinity_xiaotang": 12, "mood": 12, "cultivation": 1}, "flags": ["yr_bond_xiaotang_2"], "reply": "一股清凉瞬间散入胸口，唐小棠拍手笑：「喝下这杯，大夏天的剑都不会发飘了！」"},
			{"label": "教她收少半勺苦药留回味（小棠情义 +10 · 理解 +2）", "stats": {"affinity_xiaotang": 10, "understanding": 2, "mood": 6}, "flags": ["yr_bond_xiaotang_2"], "reply": "小棠认真记在怀里药方本上，还塞给你两包凉茶粉留作练功解乏用。"},
		],
	},
	{
		"id": "yr_bond_yunzhou_2",
		"flag": "yr_bond_yunzhou_2",
		"season_idx": 1,
		"companion": "yunzhou",
		"scene_id": "stroll_bamboo_pavilion",
		"badge": "夏之季 · 云舟心事",
		"title": "墨扇题夏诗",
		"speaker": "顾云舟",
		"actors": [{"id": "yunzhou", "expr": "happy", "x": 0.62, "facing": -1}],
		"line": "顾云舟备好素面折扇与浓墨：「今夏风波比想象中热闹，咱们合写几句夏日诗留在扇面，来年翻出来一定好玩。」",
		"choices": [
			{"label": "挥笔写就一句剑气词（云舟情义 +12 · 剑术 +1 · 理解 +1）", "stats": {"affinity_yunzhou": 12, "sword": 1, "understanding": 1, "mood": 8}, "flags": ["yr_bond_yunzhou_2"], "reply": "顾云舟接扇题落年号，赞道：「笔意里全是少年剑风，妥妥当宝物收起！」"},
			{"label": "留白画一枝夏日墨竹（云舟情义 +10 · 心情 +10）", "stats": {"affinity_yunzhou": 10, "mood": 10, "silver": 25}, "flags": ["yr_bond_yunzhou_2"], "reply": "墨竹苍翠如画，云舟连呼好笔，另送你一枚青瓷镇纸。"},
		],
	},
	{
		"id": "yr_bond_tinglan_3",
		"flag": "yr_bond_tinglan_3",
		"season_idx": 2,
		"companion": "tinglan",
		"scene_id": "stroll_pine_cliff",
		"badge": "秋之季 · 听岚心事",
		"title": "剑台听秋声",
		"speaker": "沈听岚",
		"actors": [{"id": "tinglan", "expr": "serious", "x": 0.62, "facing": -1}],
		"line": "红枫飘过松崖古石碑，沈听岚收起剑穗低声问：「大比和青城来帖接连不断，若到关键一战我和你抽到对阵，你会留手吗？」",
		"choices": [
			{"label": "正色答以「全力相敬，绝不相让」（听岚情义 +14 · 剑术 +2）", "stats": {"affinity_tinglan": 14, "sword": 2, "mood": 8}, "flags": ["yr_bond_tinglan_3"], "reply": "沈听岚紧绷的眉眼瞬间放晴：「好！有你这句话，无论谁登峰首，咱们都决不虚度。」"},
			{"label": "笑道「场上拼剑，场下还一起喝茶」（听岚情义 +12 · 心情 +10）", "stats": {"affinity_tinglan": 12, "mood": 10}, "flags": ["yr_bond_tinglan_3"], "reply": "听岚难得笑了出声：「行，败了的人请喝一个月上等青茶，先说好。」"},
		],
	},
	{
		"id": "yr_bond_xiaotang_3",
		"flag": "yr_bond_xiaotang_3",
		"season_idx": 2,
		"companion": "xiaotang",
		"scene_id": "stroll_herb_valley",
		"badge": "秋之季 · 小棠心事",
		"title": "药谷晒秋草",
		"speaker": "唐小棠",
		"actors": [{"id": "xiaotang", "expr": "happy", "x": 0.62, "facing": -1}],
		"line": "秋阳把药圃整片竹架晒得金黄，唐小棠正忙着翻动草药：「入秋伤口恢复快，我按秋收草药给你做了一批上场救急伤药！」",
		"choices": [
			{"label": "留下来帮她分装十袋应急散（小棠情义 +12 · 修为 +2）", "stats": {"affinity_xiaotang": 12, "cultivation": 2, "mood": 8}, "flags": ["yr_bond_xiaotang_3"], "reply": "药囊装得满当当，唐小棠系紧绳结提醒你上阵切不可独自硬接受伤。"},
			{"label": "先尝两口她新制的清心蜜露（小棠情义 +10 · 心情 +12）", "stats": {"affinity_xiaotang": 10, "mood": 12}, "flags": ["yr_bond_xiaotang_3"], "reply": "入口清甜带药香，小棠笑眯了眼：「只要师兄高兴，我天天给你做！」"},
		],
	},
	{
		"id": "yr_bond_yunzhou_3",
		"flag": "yr_bond_yunzhou_3",
		"season_idx": 2,
		"companion": "yunzhou",
		"scene_id": "stroll_market_street",
		"badge": "秋之季 · 云舟心事",
		"title": "枫下论旧谱",
		"speaker": "顾云舟",
		"actors": [{"id": "yunzhou", "expr": "neutral", "x": 0.62, "facing": -1}],
		"line": "茶市石巷挂起秋节黄灯笼，顾云舟在旧书摊前捧着一本古阵残册：「青城来人的阵法路数里头正巧有破绽记载，陪我一起核对一遍？」",
		"choices": [
			{"label": "当街拆解三套旧阵变式（云舟情义 +12 · 理解 +3）", "stats": {"affinity_yunzhou": 12, "understanding": 3, "mood": 6}, "flags": ["yr_bond_yunzhou_3"], "reply": "顾云舟合扇赞叹：「难怪师叔说你直觉最准，这三处阵眼记下后大比必添胜算！」"},
			{"label": "合伙买下全套古册带回走廊夜读（云舟情义 +10 · 剑术 +1）", "stats": {"affinity_yunzhou": 10, "sword": 1, "mood": 8}, "flags": ["yr_bond_yunzhou_3"], "reply": "两人分担书钱携册返山，半路茶香与笑谈一路相伴。"},
		],
	},
	{
		"id": "yr_bond_tinglan_4",
		"flag": "yr_bond_tinglan_4",
		"season_idx": 3,
		"companion": "tinglan",
		"scene_id": "stroll_corridor",
		"badge": "冬之季 · 听岚心事",
		"title": "雪夜炉边约",
		"speaker": "沈听岚",
		"actors": [{"id": "tinglan", "expr": "happy", "x": 0.62, "facing": -1}],
		"line": "大雪覆盖听雨廊外青石，沈听岚难得收剑靠着铜炉低声道：「这一年风雨全靠我们并肩扛过来。来年下山以后，东行西走也别忘了常传一封书信回来。」",
		"choices": [
			{"label": "约定来年岁末仍回此廊再合演一剑（听岚情义 +14 · 剑术 +2 · 心情 +10）", "stats": {"affinity_tinglan": 14, "sword": 2, "mood": 10}, "flags": ["yr_bond_tinglan_4"], "reply": "沈听岚郑重颔首：「一言为定，到时看谁的剑势又快上一分。」"},
			{"label": "交换随身剑穗作岁末留念（听岚情义 +12 · 修为 +2）", "stats": {"affinity_tinglan": 12, "cultivation": 2, "mood": 8}, "flags": ["yr_bond_tinglan_4"], "reply": "青丝剑穗沉稳贴在腕间，冬夜暖灯映得彼此笑意平和暖心。"},
		],
	},
	{
		"id": "yr_bond_xiaotang_4",
		"flag": "yr_bond_xiaotang_4",
		"season_idx": 3,
		"companion": "xiaotang",
		"scene_id": "stroll_herb_valley",
		"badge": "冬之季 · 小棠心事",
		"title": "雪灶暖药汤",
		"speaker": "唐小棠",
		"actors": [{"id": "xiaotang", "expr": "happy", "x": 0.62, "facing": -1}],
		"line": "药鼎边积着一层细雪，灶火却正暖，唐小棠拎起刚缝好的护手香包：「外面这么冷，我算好这一年师兄练功耗气最多，特意加了十两好人参熬这锅暖身汤！」",
		"choices": [
			{"label": "陪她在鼎边喝两碗滚热参汤（小棠情义 +14 · 修为 +2 · 心情 +10）", "stats": {"affinity_xiaotang": 14, "cultivation": 2, "mood": 10}, "flags": ["yr_bond_xiaotang_4"], "reply": "暖流直冲百脉，小棠托脸笑问：「那师兄下山去双城游历，还要带着我认药好不好？」"},
			{"label": "把新得暖玉贴进她小药箱里（小棠情义 +12 · 理解 +2）", "stats": {"affinity_xiaotang": 12, "understanding": 2, "mood": 8}, "flags": ["yr_bond_xiaotang_4"], "reply": "唐小棠捧着药箱笑成弯月，把一整个冬天的笑语都收进了山门。"},
		],
	},
	{
		"id": "yr_bond_yunzhou_4",
		"flag": "yr_bond_yunzhou_4",
		"season_idx": 3,
		"companion": "yunzhou",
		"scene_id": "stroll_bamboo_pavilion",
		"badge": "冬之季 · 云舟心事",
		"title": "围炉复全年",
		"speaker": "顾云舟",
		"actors": [{"id": "yunzhou", "expr": "happy", "x": 0.62, "facing": -1}],
		"line": "冬雪压竹，顾云舟在棋亭石桌上摊开十二页竹纸：「春天刚上山时咱们写下的初志全在这儿。今年走过这一遭，你最难忘的是哪一刻？」",
		"choices": [
			{"label": "「同门同行，远胜独修百倍」（云舟情义 +14 · 理解 +2 · 全同门情义 +4）", "stats": {"affinity_yunzhou": 14, "understanding": 2, "affinity_tinglan": 4, "affinity_xiaotang": 4}, "flags": ["yr_bond_yunzhou_4"], "reply": "云舟含笑落下年度最后一纸按语，举杯代酒敬这满满一年山中风雪。"},
			{"label": "「只望问天大考剑气直冲青云」（云舟情义 +12 · 剑术 +2）", "stats": {"affinity_yunzhou": 12, "sword": 2, "mood": 8}, "flags": ["yr_bond_yunzhou_4"], "reply": "顾云舟折扇轻拍掌心：「既有青云壮志，今夜最后一盏茶我便替你壮行！」"},
		],
	},
]


static func is_month_mode(state: Dictionary) -> bool:
	return bool((state.get("flags", {}) as Dictionary).get("month_mode_active", false))


static func is_year_mode(state: Dictionary) -> bool:
	return bool((state.get("flags", {}) as Dictionary).get("year_mode_active", false))


static func max_turns(state: Dictionary) -> int:
	return 12 if is_year_mode(state) else 9


static func schedule_for_state(state: Dictionary) -> Array[Dictionary]:
	return YEAR_SCHEDULE if is_year_mode(state) else TURN_SCHEDULE


static func current_turn(state: Dictionary) -> int:
	var fl: Dictionary = state.get("flags", {}) as Dictionary
	if is_year_mode(state):
		for i in range(1, 13):
			if not bool(fl.get("year_step_%d_done" % i, false)):
				return i
		return 13
	for i in range(1, 10):
		if not bool(fl.get("month_step_%d_done" % i, false)):
			return i
	return 10


static func turn_meta(turn: int) -> Dictionary:
	if turn >= 1 and turn <= TURN_SCHEDULE.size():
		return TURN_SCHEDULE[turn - 1]
	return {
		"turn": 10,
		"xun_idx": 2,
		"xun_name": "月终",
		"sub_name": "毕",
		"full_label": "霜秋 · 月终结业",
		"lantern_text": "月\n终\n毕",
		"day_sync": 3,
		"theme_hint": "下山前夜 · 结局画卷",
		"event_id": "",
		"event_title": "月终结业",
		"event_flag": "",
	}


static func turn_meta_for_state(state: Dictionary, turn := -1) -> Dictionary:
	var t := turn if turn > 0 else current_turn(state)
	if is_year_mode(state):
		if t >= 1 and t <= YEAR_SCHEDULE.size():
			return YEAR_SCHEDULE[t - 1]
		return {
			"turn": 13,
			"season_idx": 3,
			"xun_idx": 3,
			"season_name": "冬·霜雪问天",
			"xun_name": "岁终",
			"sub_name": "毕",
			"full_label": "蜀山一年 · 岁终结业",
			"lantern_text": "岁\n终\n毕",
			"weather_id": "frost",
			"day_sync": 3,
			"theme_hint": "辞山赴江湖 · 结局画卷",
			"event_id": "",
			"event_title": "岁终结业",
			"event_flag": "",
		}
	return turn_meta(t)


static func next_milestone_hint(state: Dictionary) -> String:
	var cur := current_turn(state)
	var fl: Dictionary = state.get("flags", {}) as Dictionary
	for meta: Dictionary in schedule_for_state(state):
		var t := int(meta["turn"])
		var eid := str(meta.get("event_id", ""))
		var eflag := str(meta.get("event_flag", ""))
		if t >= cur and not eid.is_empty() and (eflag.is_empty() or not bool(fl.get(eflag, false))):
			return "%s·%s · %s" % [str(meta["xun_name"]), str(meta["sub_name"]), str(meta["event_title"])]
	return ("岁终辞山前夜 · 八大结局待启" if is_year_mode(state) else "月终下山前夜 · 八大结局待启")


static func mood_multiplier_info(mood: int) -> Dictionary:
	if mood >= 80:
		return {"mult": 1.25, "tag": "神完气足", "pct": "+25%", "color": Color("#2d6355")}
	if mood < 40:
		return {"mult": 0.80, "tag": "心神少欠", "pct": "-20%", "color": Color("#9a3529")}
	return {"mult": 1.00, "tag": "心境平和", "pct": "常速", "color": Color("#7c5f2c")}


static func pending_milestone_event(state: Dictionary) -> Dictionary:
	if not is_month_mode(state):
		return {}
	var t := current_turn(state)
	if t > max_turns(state):
		return {}
	var meta := turn_meta_for_state(state, t)
	var eid := str(meta.get("event_id", ""))
	var eflag := str(meta.get("event_flag", ""))
	if eid.is_empty():
		return {}
	var fl: Dictionary = state.get("flags", {}) as Dictionary
	if not eflag.is_empty() and bool(fl.get(eflag, false)):
		return {}
	return build_event_spec(eid, state)


static func _drill_by_id(drill_id: String) -> Dictionary:
	for d: Dictionary in MONTHLY_DRILLS:
		if str(d["id"]) == drill_id:
			return d
	return {}


static func execute_drill(session: RefCounted, drill_id: String) -> Dictionary:
	if session == null:
		return {"ok": false, "message": "未在正篇月历会话中。"}
	var state: Dictionary = session.get("state") as Dictionary
	if state.is_empty():
		return {"ok": false, "message": "当前状态不可用。"}
	var spec := _drill_by_id(drill_id)
	if spec.is_empty():
		return {"ok": false, "message": "未知的月历修习项。"}
	var stats: Dictionary = state.get("stats", {}) as Dictionary
	var fl: Dictionary = state.get("flags", {}) as Dictionary
	var cost := int(spec.get("energy", 30))
	var cur_e := int(stats.get("energy", 0))
	if cur_e < cost:
		return {"ok": false, "message": "精力不足（需 %d，当前 %d），请点「进入下一旬回」歇息回满精力！" % [cost, cur_e]}

	var prev_martial := BuildSystem.snapshot_unlocked_martial_keys(state, false)
	var cur_mood := int(stats.get("mood", 60))
	var m_info := mood_multiplier_info(cur_mood)
	var mult := float(m_info["mult"])
	var active_talent := BuildSystem.active_talent_id(fl)
	var t_bonus: Dictionary = spec.get("talent_bonus", {}) as Dictionary
	var has_t_bonus := active_talent == str(t_bonus.get("id", ""))

	stats["energy"] = cur_e - cost
	var parts: Array[String] = ["精力 -%d" % cost]
	var base_stats: Dictionary = spec.get("stats", {}) as Dictionary
	const STAT_NAMES := {
		"sword": "剑术",
		"cultivation": "修为",
		"understanding": "理解",
		"mood": "心情",
		"affinity_tinglan": "听岚情义",
		"affinity_xiaotang": "小棠情义",
		"affinity_yunzhou": "云舟情义",
	}
	for k_v: Variant in base_stats.keys():
		var k := str(k_v)
		var raw_d := int(base_stats[k])
		var adj_d := raw_d
		if raw_d > 0 and k != "mood":
			adj_d = maxi(1, roundi(float(raw_d) * mult))
			if has_t_bonus and t_bonus.has(k):
				adj_d += int(t_bonus[k])
		elif has_t_bonus and t_bonus.has(k):
			adj_d += int(t_bonus[k])
		BuildSystem.add_stat(state, k, adj_d, false)
		var sname := str(STAT_NAMES.get(k, k))
		parts.append("%s %s%d" % [sname, "+" if adj_d >= 0 else "", adj_d])

	var used_f := str(spec.get("used_flag", ""))
	if not used_f.is_empty() and fl.has(used_f):
		fl[used_f] = true
	var unlocked_style := ""
	if drill_id == "month_drill_qinggong" and fl.has("month_style_tingyu_unlocked") and not bool(fl.get("month_style_tingyu_unlocked", false)):
		fl["month_style_tingyu_unlocked"] = true
		unlocked_style = "听雨快剑 · 轻灵连击"
	elif drill_id == "month_drill_sword" and int(stats.get("sword", 0)) >= 8 and fl.has("month_style_cangya_unlocked") and not bool(fl.get("month_style_cangya_unlocked", false)):
		fl["month_style_cangya_unlocked"] = true
		unlocked_style = "苍崖重剑 · 沉锋破甲"
	var newly_learned := BuildSystem.sync_newly_unlocked_skills(state, prev_martial, false)
	state["revision"] = int(state.get("revision", 0)) + 1

	var deltas_txt := " · ".join(parts)
	var t_suffix := "（命格契合额外加成！）" if has_t_bonus else ""
	var st_suffix := ("  ★ 参透新剑路「%s」！" % unlocked_style) if not unlocked_style.is_empty() else ""
	var skill_names: Array[String] = []
	for nl: Dictionary in newly_learned:
		skill_names.append("「%s」" % str(nl.get("label", "")))
	var sk_suffix := ("  ★ 习得新武学：%s！" % "、".join(skill_names)) if not skill_names.is_empty() else ""
	var ser_enc := StrollEncounters.roll_serendipity_encounter(state, "", false, false)
	var ser_suffix := (" ｜ ★ 偶感灵机：《%s》！" % str(ser_enc.get("speaker", ""))) if not ser_enc.is_empty() else ""
	var msg := "%s【%s %s】：%s%s%s%s%s" % [str(spec["label"]), str(m_info["tag"]), str(m_info["pct"]), deltas_txt, t_suffix, st_suffix, sk_suffix, ser_suffix]
	return {
		"ok": true,
		"drill_id": drill_id,
		"label": str(spec["label"]),
		"easel": str(spec.get("easel", "sword")),
		"mood_tag": "%s（%s）" % [str(m_info["tag"]), str(m_info["pct"])],
		"deltas_text": deltas_txt,
		"talent_procced": has_t_bonus,
		"unlocked_style": unlocked_style,
		"unlocked_skills": newly_learned,
		"serendipity_encounter": ser_enc,
		"message": msg,
	}


static func advance_turn(session: RefCounted) -> Dictionary:
	if session == null:
		return {"ok": false, "message": "未在正篇月历会话中。"}
	var state: Dictionary = session.get("state") as Dictionary
	var fl: Dictionary = state.get("flags", {}) as Dictionary
	var stats: Dictionary = state.get("stats", {}) as Dictionary
	var cur := current_turn(state)
	var max_t := max_turns(state)
	var is_yr := is_year_mode(state)
	if cur >= 1 and cur <= max_t:
		var step_key := ("year_step_%d_done" if is_yr else "month_step_%d_done") % cur
		if fl.has(step_key) or is_yr:
			fl[step_key] = true
	for dk: String in ["month_drill_sword_used", "month_drill_qi_used", "month_drill_qinggong_used", "month_drill_spar_used"]:
		if fl.has(dk):
			fl[dk] = false

	var nxt := current_turn(state)
	var completed := nxt > max_t
	var meta := turn_meta_for_state(state, nxt)
	state["day"] = int(meta.get("day_sync", 3))
	state["slot"] = 0
	if not stats.is_empty():
		stats["energy"] = 100
		BuildSystem.add_stat(state, "mood", 10, false)
	StrollEncounters.cycle_tod(state, false)
	state["revision"] = int(state.get("revision", 0)) + 1

	var pend := pending_milestone_event(state) if not completed else {}
	var ser_turn := StrollEncounters.roll_serendipity_encounter(state, "", false, false) if (not completed and pend.is_empty()) else {}
	return {
		"ok": true,
		"prev_turn": cur,
		"new_turn": nxt,
		"completed_month": completed,
		"label": str(meta["full_label"]),
		"pending_event": pend,
		"serendipity_encounter": ser_turn,
	}


static func _top_companion_meta(state: Dictionary) -> Dictionary:
	var stats: Dictionary = state.get("stats", {}) as Dictionary
	var choices: Array[Dictionary] = [
		{"id": "tinglan", "name": "沈听岚", "stat": "affinity_tinglan", "gift": "亲手系的青松剑穗", "quote": "「这一月晨练夜巡，有你在左翼稳着，我的剑才敢全数放开。」"},
		{"id": "xiaotang", "name": "唐小棠", "stat": "affinity_xiaotang", "gift": "绣满银针纹的小药囊", "quote": "「师兄这一月护着我认药采露，下山后我还要给你配一壶热参汤！」"},
		{"id": "yunzhou", "name": "顾云舟", "stat": "affinity_yunzhou", "gift": "批注完整的《星图阵录》", "quote": "「这一月山中对棋论阵，抵过我独自翻卷三年。江南之路，必与你同往。」"},
	]
	var best: Dictionary = choices[0]
	var best_val := -1
	for c: Dictionary in choices:
		var v := int(stats.get(str(c["stat"]), 20))
		if v > best_val:
			best_val = v
			best = c
	best["affinity"] = best_val
	return best


static func build_event_spec(event_id: String, state: Dictionary) -> Dictionary:
	if event_id.begins_with("yr_bond_"):
		for yb: Dictionary in YEAR_COMPANION_BONDS:
			if str(yb.get("id", "")) == event_id:
				return yb.duplicate(true)
	var fl: Dictionary = state.get("flags", {}) as Dictionary
	var stats: Dictionary = state.get("stats", {}) as Dictionary
	var meta := turn_meta_for_state(state, current_turn(state))

	match event_id:
		"month_ev_open":
			return {
				"id": "month_ev_open",
				"flag": "month_ev_open_done",
				"badge": "%s · 开月授剑" % str(meta["full_label"]),
				"title": "开月授剑 · 命格定志",
				"scene_id": "stroll_corridor",
				"cg_path": "res://assets/art/ending_cgs/cg_story_baishi.webp",
				"speaker": "叶知闲",
				"line": "秋雨初歇，叶知闲携沈听岚、唐小棠、顾云舟立于听雨廊石阶前，沉声道：「霜秋一月，分为上中下旬共九旬回。山门小比、青城来帖与问天古坛皆已定档，你今月当以何为志？」",
				"actors": [
					{"id": "ye", "expr": "neutral", "x": 0.24, "facing": 1},
					{"id": "tinglan", "expr": "determined", "x": 0.56, "facing": -1},
					{"id": "xiaotang", "expr": "happy", "x": 0.72, "facing": -1},
					{"id": "yunzhou", "expr": "neutral", "x": 0.86, "facing": -1},
				],
				"choices": [
					{
						"label": "主修剑道 · 问鼎演武（剑术 +3 · 修为 +2 · 先立战意）",
						"stats": {"sword": 3, "cultivation": 2, "mood": 5},
						"flags": ["month_ev_open_done"],
						"reply": "叶知闲颔首赞许：「剑锋利落，中旬小比正等着你登台试锋！」",
					},
					{
						"label": "兼修六艺 · 悟通剑理（理解 +3 · 心情 +8 · 钱文 +50）",
						"stats": {"understanding": 3, "mood": 8, "silver": 50},
						"flags": ["month_ev_open_done"],
						"reply": "顾云舟展扇微笑：「炼剑点茶皆可入道，这五十文算茶市本钱。」",
					},
					{
						"label": "广交同门 · 共赴风云（全同门情义 +6 · 打开命格与剑心行囊）",
						"stats": {"affinity_tinglan": 6, "affinity_xiaotang": 6, "affinity_yunzhou": 6},
						"flags": ["month_ev_open_done"],
						"follow_up": "open_build",
						"reply": "沈听岚、唐小棠与顾云舟齐步上前：「上中下旬九回，我等随时同行！」",
					},
				],
			}
		"month_ev_guantao":
			return {
				"id": "month_ev_guantao",
				"flag": "month_ev_guantao_done",
				"badge": "%s · 山门考校" % str(meta["full_label"]),
				"title": "山门考校 · 余观涛点拨",
				"scene_id": "stroll_pine_cliff",
				"speaker": "余观涛师叔",
				"line": "余观涛师叔背负青松长剑立于云海碑侧，理须审视你上旬的进境：「上旬三回转瞬即过，入山不只看力气，且让我试一试你这十日握剑的沉稳。」",
				"actors": [
					{"id": "guantao", "expr": "determined", "x": 0.30, "facing": 1},
					{"id": "jiang", "expr": "determined", "x": 0.72, "facing": -1},
				],
				"choices": [
					{
						"label": "拔剑请师叔松崖指点（剑术 +3 · 参透「苍崖重剑」· 松崖 3D 切磋）",
						"stats": {"sword": 3, "cultivation": 2},
						"flags": ["month_ev_guantao_done", "uncle_guantao_met", "month_style_cangya_unlocked"],
						"follow_up": "open_tourney",
						"follow_arg": "spar_pine_cliff",
						"reply": "余观涛笑道：「好！这套苍崖重剑的路数你记牢了，先在松崖石坪走两招！」",
					},
					{
						"label": "虚心问师叔剑理心法（理解 +3 · 修为 +3 · 参透「苍崖重剑」）",
						"stats": {"understanding": 3, "cultivation": 3, "mood": 5},
						"flags": ["month_ev_guantao_done", "uncle_guantao_met", "month_style_cangya_unlocked"],
						"reply": "余观涛指石碑刻痕：「出招莫求快，重剑压势破甲，能留余地转守才叫剑诀。」",
					},
					{
						"label": "细陈山门所见获赏钱文（钱文 +80 · 心情 +6）",
						"stats": {"silver": 80, "mood": 6},
						"flags": ["month_ev_guantao_done", "uncle_guantao_met"],
						"reply": "余观涛含笑取出碎银：「记性不错，下山采买或打赏街坊正用得上。」",
					},
				],
			}
		"month_ev_tourney":
			return {
				"id": "month_ev_tourney",
				"flag": "month_ev_tourney_done",
				"badge": "%s · 演武小比" % str(meta["full_label"]),
				"title": "蜀山演武小比 · 校场鸣鼓",
				"scene_id": "stroll_pine_cliff",
				"cg_path": "res://assets/art/ending_cgs/cg_story_qiutai.webp",
				"speaker": "演武执事",
				"line": "中旬第一日晨钟敲响，松崖与金秋校场战旗飘展！外院弟子与各地游侠齐聚台下，师长正点名唤你登台参加「蜀山演武小比」！",
				"actors": [
					{"id": "jiang", "expr": "determined", "x": 0.28, "facing": 1},
					{"id": "tinglan", "expr": "determined", "x": 0.56, "facing": 1},
					{"id": "guantao", "expr": "neutral", "x": 0.80, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 当场登台问榜（剑术 +2 · 直入 3D 演武第一场 · 听雨初阵）",
						"stats": {"sword": 2, "mood": 6},
						"flags": ["month_ev_tourney_done"],
						"follow_up": "open_tourney",
						"follow_arg": "tourney_round_1",
						"reply": "铜锣声起，全场目光齐聚石台——正合少年剑客一试锋锐！",
					},
					{
						"label": "先观各路招路再约战（理解 +4 · 修为 +2 · 随时在习武面板出战）",
						"stats": {"understanding": 4, "cultivation": 2},
						"flags": ["month_ev_tourney_done"],
						"reply": "你静立台畔记下对手换步破绽，稍后随时可在「习武」中登台。",
					},
				],
			}
		"month_ev_fair":
			return {
				"id": "month_ev_fair",
				"flag": "month_ev_fair_done",
				"badge": "%s · 茶会集市" % str(meta["full_label"]),
				"title": "蜀山茶会 · 客商云集",
				"scene_id": "stroll_market_street",
				"speaker": "唐小棠",
				"line": "中旬正中，山下茶市张灯铺席，蜀中茶商、老药农与古籍摊主齐齐上山摆市。三位同门都很欢喜，你想邀谁同逛？",
				"actors": [
					{"id": "tinglan", "expr": "happy", "x": 0.24, "facing": 1},
					{"id": "xiaotang", "expr": "happy", "x": 0.52, "facing": 1},
					{"id": "yunzhou", "expr": "happy", "x": 0.80, "facing": -1},
				],
				"choices": [
					{
						"label": "陪沈听岚品竹叶名茶（听岚情义 +12 · 心情 +8 · 逛茶市铺面）",
						"stats": {"affinity_tinglan": 12, "mood": 8},
						"flags": ["month_ev_fair_done"],
						"follow_up": "open_shop",
						"follow_arg": "shushan_market",
						"reply": "听岚难得展颜：「难得偷闲半刻，走，看看茶市新到的好茶与心法。」",
					},
					{
						"label": "随唐小棠采买灵药材（小棠情义 +12 · 获回春草露 · 钱文 +40）",
						"stats": {"affinity_xiaotang": 12, "silver": 40, "mood": 6},
						"flags": ["month_ev_fair_done", "craft_herb_elixir_owned"],
						"reply": "小棠背好竹药篓笑吟吟递来一瓶草露：「逛市集最热闹啦！」",
					},
					{
						"label": "与顾云舟共评古籍残卷（云舟情义 +12 · 理解 +4 · 修为 +2）",
						"stats": {"affinity_yunzhou": 12, "understanding": 4, "cultivation": 2},
						"flags": ["month_ev_fair_done"],
						"reply": "顾云舟挑出一册旧阵注：「好眼光，这几页阵脚解法大有用处。」",
					},
					{
						"label": "★ 逛茶会「云游宝铺」（钱文 +50 · 心情 +8 · 直开限量剑谱/药匣/玉佩宝铺）",
						"stats": {"silver": 50, "mood": 8},
						"flags": ["month_ev_fair_done"],
						"follow_up": "open_shop",
						"follow_arg": "shushan_fair",
						"reply": "茶会深处灯火通明，云游行商、药商与玉商正摆开限量宝匣待客。",
					},
				],
			}
		"month_ev_rival":
			return {
				"id": "month_ev_rival",
				"flag": "month_ev_rival_done",
				"badge": "%s · 宿敌来帖" % str(meta["full_label"]),
				"title": "青城战帖 · 陆沉舟邀战",
				"scene_id": "stroll_pine_cliff",
				"speaker": "青城 · 陆沉舟",
				"line": "中旬将尽，青城重刀少侠陆沉舟亲递青铜战帖上山，抱拳抬头道：「闻你在蜀山连日精进！今日松崖风正硬，可敢当场与我走一遭真章？」",
				"actors": [
					{"id": "lu", "expr": "determined", "x": 0.30, "facing": 1},
					{"id": "jiang", "expr": "determined", "x": 0.72, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 接帖赴松崖 3D 宿敌决战（剑术 +2 · 首胜解锁天书「万剑归宗」）",
						"stats": {"sword": 2, "mood": 6},
						"flags": ["month_ev_rival_done", "sq_rival_1_done", "sq_rival_2_done", "sq_rival_3_done"],
						"follow_up": "open_tourney",
						"follow_arg": "spar_rival_duel",
						"reply": "陆沉舟哈哈一笑抽出重刀：「好极！今日不留半分情面，接刀！」",
					},
					{
						"label": "收帖定下旬松崖再战（修为 +3 · 心情 +4 · 于习武面板随时迎战）",
						"stats": {"cultivation": 3, "mood": 4},
						"flags": ["month_ev_rival_done", "sq_rival_1_done", "sq_rival_2_done", "sq_rival_3_done"],
						"reply": "陆沉舟拱手转身：「好，下旬松崖我还候着你。」",
					},
				],
			}
		"month_ev_cities":
			return {
				"id": "month_ev_cities",
				"flag": "month_ev_cities_done",
				"badge": "%s · 双城来信" % str(meta["full_label"]),
				"title": "双城飞书 · 成都与西湖",
				"scene_id": "stroll_bamboo_pavilion",
				"speaker": "顾云舟",
				"line": "进入下旬，信使携成都锦官城与临安西湖双城飞书而来：成都万里桥与杭州断桥均有高手与名铺相待，《锦官成都总志》与《临安杭州总志》皆已立卷，你要趁下旬出山一探么？",
				"actors": [
					{"id": "yunzhou", "expr": "determined", "x": 0.30, "facing": 1},
					{"id": "jiang", "expr": "happy", "x": 0.72, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 即刻入成都并启《成都总志》（钱文 +60 · 战攻 +2 · 主/支线与巴蜀十景）",
						"stats": {"silver": 60, "mood": 5},
						"flags": ["month_ev_cities_done", "month_relic_chengdu"],
						"follow_up": "open_city_chronicle",
						"follow_arg": "chengdu",
						"reply": "青石渡船解缆启行，蜀川烟火万里桥即在眼前——《锦官成都总志》五幕主线与巴蜀十景正待你推进！",
					},
					{
						"label": "★ 远赴杭州并启《杭州总志》（理解 +2 · 初真气 +15 · 主/支线与西湖十景）",
						"stats": {"understanding": 2, "mood": 5},
						"flags": ["month_ev_cities_done", "month_relic_hangzhou"],
						"follow_up": "open_city_chronicle",
						"follow_arg": "hangzhou",
						"reply": "烟雨西湖十景待人踏访，《临安杭州总志》五幕江南主线与林楚汐红颜卷已为你展开！",
					},
					{
						"label": "留山冲刺闭关悟剑（剑术 +3 · 修为 +4 · 理解 +3）",
						"stats": {"sword": 3, "cultivation": 4, "understanding": 3},
						"flags": ["month_ev_cities_done"],
						"reply": "你择清静竹亭闭关凝意，内功剑术又深一境。",
					},
				],
			}
		"month_ev_bond":
			var top_c := _top_companion_meta(state)
			var cid := str(top_c["id"])
			var cname := str(top_c["name"])
			var aff_k := str(top_c["stat"])
			var c_gift := str(top_c["gift"])
			var has_cd := bool(fl.get("month_relic_chengdu", false)) or bool(fl.get("chengdu_visited", false))
			var has_hz := bool(fl.get("month_relic_hangzhou", false)) or bool(fl.get("hangzhou_visited", false))
			var relic_names: Array[String] = []
			if has_cd:
				relic_names.append("锦官剑谱残页")
			if has_hz:
				relic_names.append("西湖龙井青茶")
			var relic_intro := ""
			if not relic_names.is_empty():
				relic_intro = " 更见你从江南蜀川携回的「%s」，灯下眼波愈发温和。" % "、".join(relic_names)
			var bond_choices: Array[Dictionary] = [
				{
					"label": "笑着收下信物并立约合璧（%s情义 +15 · 心情 +12 · 解锁合击强化）" % cname,
					"stats": {aff_k: 15, "mood": 12, "cultivation": 2},
					"flags": ["month_ev_bond_done", "stroll_combo_" + cid, "combo_" + cid + "_unlocked"],
					"reply": "%s浅浅一笑收起灯笼：「月终问天一试，我必与你并肩！」" % cname,
				},
				{
					"label": "月下切磋互印所学（%s情义 +10 · 剑术 +3 · 理解 +3）" % cname,
					"stats": {aff_k: 10, "sword": 3, "understanding": 3},
					"flags": ["month_ev_bond_done", "stroll_combo_" + cid],
					"reply": "木剑相击竹影摇动，二人招式心意又顺和了三分。",
				},
			]
			if has_cd or has_hz:
				var ex_stats := {aff_k: 20, "mood": 15}
				if has_cd:
					ex_stats["sword"] = 3
				if has_hz:
					ex_stats["understanding"] = 3
					ex_stats["cultivation"] = 3
				bond_choices.append({
					"label": "★ 共赏双城手礼「%s」（%s情义 +20 · 专属属性加成 · 合击全开）" % [" / ".join(relic_names), cname],
					"stats": ex_stats,
					"flags": ["month_ev_bond_done", "stroll_combo_" + cid, "combo_" + cid + "_unlocked"],
					"reply": "%s细细收好这份远行带回的心意，灯下击掌立约：从山门到双城江湖，绝不孤行！" % cname,
				})
			return {
				"id": "month_ev_bond",
				"flag": "month_ev_bond_done",
				"badge": "%s · 情义信物" % str(meta["full_label"]),
				"title": "月下听雨 · 情义深谈",
				"scene_id": "stroll_corridor",
				"speaker": cname,
				"line": "夜雨细细敲打听雨廊青瓦，与你情义最深的%s（当前情义 %d）独留廊柱下递来「%s」：%s%s" % [cname, int(top_c["affinity"]), c_gift, str(top_c["quote"]), relic_intro],
				"actors": [
					{"id": cid, "expr": "happy", "x": 0.30, "facing": 1},
					{"id": "jiang", "expr": "happy", "x": 0.72, "facing": -1},
				],
				"choices": bond_choices,
			}
		"month_ev_finale":
			var has_cd_f := bool(fl.get("month_relic_chengdu", false)) or bool(fl.get("chengdu_visited", false))
			var has_hz_f := bool(fl.get("month_relic_hangzhou", false)) or bool(fl.get("hangzhou_visited", false))
			var f_relic_line := ""
			var f_bonus := {"sword": 2, "cultivation": 2}
			var f_choice0_tag := ""
			if has_cd_f or has_hz_f:
				var f_parts: Array[String] = []
				if has_cd_f:
					f_parts.append("锦官残谱护锋(战攻+2)")
					f_bonus["sword"] = 4
				if has_hz_f:
					f_parts.append("西湖龙井养气(初气+15)")
					f_bonus["cultivation"] = 4
				f_relic_line = " 叶知闲望向你行囊中的双城信物赞许点头：「你兼纳%s入剑，正合蜀山融汇百川之意！」" % "与".join(f_parts)
				f_choice0_tag = " · 双城加持!"
			return {
				"id": "month_ev_finale",
				"flag": "month_ev_finale_done",
				"badge": "%s · 月终大考" % str(meta["full_label"]),
				"title": "月终大考 · 问天古坛试剑",
				"scene_id": "stroll_pine_cliff",
				"speaker": "叶知闲",
				"line": "霜秋下旬末终于到来。云海问天古坛大阵轰鸣开启，叶知闲站在古松前正色道：「一月苦修九旬回，今日便是登问天剑坛面迎玄霄剑灵、检验全月进境的时刻！」%s" % f_relic_line,
				"actors": [
					{"id": "ye", "expr": "determined", "x": 0.28, "facing": 1},
					{"id": "jiang", "expr": "determined", "x": 0.72, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 登临问天古坛迎战玄霄剑灵（直入 3D 终战「问天剑坛」%s）" % f_choice0_tag,
						"stats": f_bonus,
						"flags": ["month_ev_finale_done"],
						"follow_up": "open_wentian",
						"reply": "青松木剑出鞘长鸣，玄霄剑灵在雷鸣云海古坛中现身相迎！",
					},
					{
						"label": "★ 终极合战 · 迎战松崖双璧（陆沉舟 & 谢清秋联手试剑 · 首胜 +240文）",
						"stats": {"sword": 2, "mood": 6},
						"flags": ["month_ev_finale_done"],
						"follow_up": "open_tourney",
						"follow_arg": "spar_duo_masters",
						"reply": "陆沉舟与谢清秋并肩立于问天松崖，双剑出鞘共试蜀山全月修为！",
					},
					{
						"label": "整备行囊共赴结业总评与前夜茶话（修为 +3 · 打开「月终结业评分榜」）",
						"stats": {"cultivation": 3, "mood": 8},
						"flags": ["month_ev_finale_done"],
						"follow_up": "open_ending_gallery",
						"reply": "炉火渐温，三位同门在听雨廊摆好茶盏与结业卷轴，细数这一月点滴江湖。",
					},
					{
						"label": "再留半刻查缺补漏（心情 +5 · 完成最后练功与支线后点结业）",
						"stats": {"mood": 5},
						"flags": ["month_ev_finale_done"],
						"reply": "一切就绪后，点「月终大考 · 结业」即可正式结算本月评分榜与八大结局。",
					},
				],
			}
		"year_ev_01":
			return {
				"id": "year_ev_01",
				"flag": "year_ev_01_done",
				"badge": "%s · 立春开山" % str(meta["full_label"]),
				"title": "正月立春 · 开山授剑",
				"scene_id": "stroll_corridor",
				"cg_path": "res://assets/art/ending_cgs/cg_story_baishi.webp",
				"speaker": "叶知闲",
				"weather_id": "blossom",
				"line": "春风解冻，听雨廊檐下花影初动。叶知闲携沈听岚、唐小棠、顾云舟并立阶前道：「新岁已至，蜀山弟子历春夏秋冬十二月而赴大考。你在开春立下的第一桩心志是什么？」",
				"actors": [
					{"id": "ye", "expr": "neutral", "x": 0.24, "facing": 1},
					{"id": "tinglan", "expr": "determined", "x": 0.56, "facing": -1},
					{"id": "xiaotang", "expr": "happy", "x": 0.72, "facing": -1},
					{"id": "yunzhou", "expr": "neutral", "x": 0.86, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 潜心问剑 · 志在演武问鼎（剑术 +3 · 修为 +2 · 先声出众）",
						"stats": {"sword": 3, "cultivation": 2, "mood": 6},
						"flags": ["year_ev_01_done"],
						"reply": "叶知闲颔首赞许：「好气魄，且看你春夏秋冬四时进境如何！」",
					},
					{
						"label": "兼习百艺 · 融汇医茶棋书（理解 +3 · 心情 +8 · 钱文 +50）",
						"stats": {"understanding": 3, "mood": 8, "silver": 50},
						"flags": ["year_ev_01_done"],
						"reply": "顾云舟展扇而笑：「琴棋茶药皆含剑理，这五十文算你茶市本钱。」",
					},
					{
						"label": "同门守望 · 共赴四季风云（三同门情义 +8 · 打开剑心行囊配装）",
						"stats": {"affinity_tinglan": 8, "affinity_xiaotang": 8, "affinity_yunzhou": 8},
						"flags": ["year_ev_01_done"],
						"follow_up": "open_build",
						"reply": "沈听岚、唐小棠与顾云舟齐步抱拳：「十二月春去冬来，我等随时同行！」",
					},
				],
			}
		"year_ev_02":
			return {
				"id": "year_ev_02",
				"flag": "year_ev_02_done",
				"badge": "%s · 药谷异雾" % str(meta["full_label"]),
				"title": "二月春谷 · 雾涧辨药",
				"scene_id": "stroll_herb_valley",
				"speaker": "唐小棠",
				"weather_id": "blossom",
				"line": "二月春雷初响，百草药圃外山涧忽然升起浓白大雾，还有几名外路药贩在林畔暗探。唐小棠忙唤你与沈听岚共查究竟。",
				"actors": [
					{"id": "xiaotang", "expr": "surprised", "x": 0.26, "facing": 1},
					{"id": "tinglan", "expr": "determined", "x": 0.56, "facing": -1},
					{"id": "jiang", "expr": "determined", "x": 0.78, "facing": -1},
				],
				"choices": [
					{
						"label": "助小棠辨药配解雾露（小棠情义 +10 · 理解 +3 · 获回春草露）",
						"stats": {"affinity_xiaotang": 10, "understanding": 3, "mood": 6},
						"flags": ["year_ev_02_done", "craft_herb_elixir_owned", "xiaotang_met", "herb_lore_learned"],
						"reply": "清苦药香散开，山涧异雾顿时退尽！小棠雀跃递来一瓶亲调草露。",
					},
					{
						"label": "随听岚松崖巡检试剑（听岚情义 +10 · 剑术 +3 · 入松崖 3D 切磋）",
						"stats": {"affinity_tinglan": 10, "sword": 3},
						"flags": ["year_ev_02_done"],
						"follow_up": "open_tourney",
						"follow_arg": "spar_pine_cliff",
						"reply": "沈听岚横剑长笑：「正好活动身手，来松崖石台走两招！」",
					},
					{
						"label": "急录账册呈报师父得赏（修为 +3 · 钱文 +60 · 心情 +4）",
						"stats": {"cultivation": 3, "silver": 60, "mood": 4},
						"flags": ["year_ev_02_done"],
						"reply": "叶知闲看后详录点头记功，另拨六十文补山房日常用度。",
					},
				],
			}
		"year_ev_03":
			return {
				"id": "year_ev_03",
				"flag": "year_ev_03_done",
				"badge": "%s · 清明试剑" % str(meta["full_label"]),
				"title": "三月清明 · 山门考校",
				"scene_id": "stroll_pine_cliff",
				"speaker": "余观涛师叔",
				"weather_id": "blossom",
				"line": "清明细雨染青松崖古碑，余观涛师叔驻剑立于山门前考校春日进境：「三月春深，你这开春以来的握剑劲力与守势架子，且让我亲手一验！」",
				"actors": [
					{"id": "guantao", "expr": "determined", "x": 0.28, "facing": 1},
					{"id": "jiang", "expr": "determined", "x": 0.72, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 请师叔松崖当面指点（剑术 +3 · 参透「苍崖重剑」· 赴 3D 切磋）",
						"stats": {"sword": 3, "cultivation": 2},
						"flags": ["year_ev_03_done", "uncle_guantao_met", "month_style_cangya_unlocked"],
						"follow_up": "open_tourney",
						"follow_arg": "spar_pine_cliff",
						"reply": "余观涛哈哈大笑：「好！这苍崖重剑的破甲沉锋先记在心里，进阵试试手！」",
					},
					{
						"label": "细观碑文研习重剑心法（理解 +3 · 修为 +3 · 参透「苍崖重剑」）",
						"stats": {"understanding": 3, "cultivation": 3, "mood": 5},
						"flags": ["year_ev_03_done", "uncle_guantao_met", "month_style_cangya_unlocked"],
						"reply": "师叔指石刻旧痕细讲发力要诀，令你豁然贯通苍崖一路。",
					},
					{
						"label": "敬献春茶详述春日见闻（钱文 +80 · 三同门情义 +6）",
						"stats": {"silver": 80, "affinity_tinglan": 6, "affinity_xiaotang": 6, "affinity_yunzhou": 6},
						"flags": ["year_ev_03_done", "uncle_guantao_met"],
						"reply": "余观涛接茶微笑：「进退有度，同门和顺正是蜀山根基。」",
					},
				],
			}
		"year_ev_04":
			return {
				"id": "year_ev_04",
				"flag": "year_ev_04_done",
				"badge": "%s · 初夏竹亭" % str(meta["full_label"]),
				"title": "四月初夏 · 竹亭对棋",
				"scene_id": "stroll_bamboo_pavilion",
				"speaker": "顾云舟",
				"weather_id": "firefly",
				"line": "立夏竹林风生微凉，听剑楼名宿谢清秋携清茶偶访翠竹棋亭。顾云舟摆开残局，邀你同品江南快剑与棋阵轻功精义。",
				"actors": [
					{"id": "yunzhou", "expr": "happy", "x": 0.24, "facing": 1},
					{"id": "xie", "expr": "neutral", "x": 0.56, "facing": -1},
					{"id": "jiang", "expr": "determined", "x": 0.80, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 执白落子破局悟身法（云舟情义 +10 · 理解 +3 · 参透「听雨快剑」）",
						"stats": {"affinity_yunzhou": 10, "understanding": 3, "mood": 6},
						"flags": ["year_ev_04_done", "yunzhou_met", "month_style_tingyu_unlocked"],
						"reply": "谢清秋大声称赞，云舟含笑点头——你在棋路换形中顺势悟通「听雨快剑」！",
					},
					{
						"label": "请入竹亭切磋快剑身法（剑术 +3 · 参透「听雨快剑」· 竹亭 3D 交锋）",
						"stats": {"sword": 3, "cultivation": 2},
						"flags": ["year_ev_04_done", "month_style_tingyu_unlocked"],
						"follow_up": "open_tourney",
						"follow_arg": "spar_bamboo_duel",
						"reply": "竹叶随剑风连连落地，听雨快剑的连击步伐在实战中愈发清灵！",
					},
					{
						"label": "奉茶细听江南剑坛旧闻（钱文 +70 · 心情 +8）",
						"stats": {"silver": 70, "mood": 8},
						"flags": ["year_ev_04_done"],
						"reply": "谢清秋笑留茶资与杭州手记，相约秋后再会临安西湖。",
					},
				],
			}
		"year_ev_05":
			return {
				"id": "year_ev_05",
				"flag": "year_ev_05_done",
				"badge": "%s · 盛夏茶会" % str(meta["full_label"]),
				"title": "五月盛夏 · 蜀山茶会",
				"scene_id": "stroll_market_street",
				"speaker": "唐小棠",
				"weather_id": "firefly",
				"line": "五月暖风拂过灯笼长街，蜀中茶客、药商与行脚书生齐聚蜀山茶会。三位同门眼亮欢喜，都等着你拿主意同游。",
				"actors": [
					{"id": "tinglan", "expr": "happy", "x": 0.24, "facing": 1},
					{"id": "xiaotang", "expr": "happy", "x": 0.52, "facing": 1},
					{"id": "yunzhou", "expr": "happy", "x": 0.80, "facing": -1},
				],
				"choices": [
					{
						"label": "随听岚逛茶市铺面淘换（听岚情义 +12 · 心情 +8 · 逛茶市）",
						"stats": {"affinity_tinglan": 12, "mood": 8},
						"flags": ["year_ev_05_done"],
						"follow_up": "open_shop",
						"follow_arg": "shushan_market",
						"reply": "听岚浅笑颔首：「趁日长茶香正好，去铺子里挑几样合手的物件。」",
					},
					{
						"label": "陪小棠配药收新草露（小棠情义 +12 · 钱文 +50 · 心情 +6）",
						"stats": {"affinity_xiaotang": 12, "silver": 50, "mood": 6},
						"flags": ["year_ev_05_done", "craft_herb_elixir_owned"],
						"reply": "小棠把药筐装得满满当当，还顺手替你添了一味固气药散。",
					},
					{
						"label": "与云舟淘旧简研阵理（云舟情义 +12 · 理解 +4 · 修为 +2）",
						"stats": {"affinity_yunzhou": 12, "understanding": 4, "cultivation": 2},
						"flags": ["year_ev_05_done"],
						"reply": "顾云舟喜出望外收好残卷，当场替你批注了数处破阵要诀。",
					},
					{
						"label": "★ 直入茶会「云游宝铺」（钱文 +50 · 心情 +8 · 买限量神兵/宝佩）",
						"stats": {"silver": 50, "mood": 8},
						"flags": ["year_ev_05_done"],
						"follow_up": "open_shop",
						"follow_arg": "shushan_fair",
						"reply": "盛夏云游宝铺好物齐全，正待有缘少侠携银两而来。",
					},
				],
			}
		"year_ev_06":
			return {
				"id": "year_ev_06",
				"flag": "year_ev_06_done",
				"badge": "%s · 锦官飞书" % str(meta["full_label"]),
				"title": "六月夏雨 · 锦官飞书",
				"scene_id": "stroll_market_street",
				"speaker": "顾云舟",
				"weather_id": "firefly",
				"line": "六月急雨拍瓦，信使自成都锦官城送来急书：万里桥畔暗流涌动，锦里古戏台柱上甚至被人钉了一封「残戏客·莫笑生」的紫墨戏本，坊市亦传出「锦官剑谱残页」现世；师门同步备好《锦官成都总志》五幕主线、祝红缨红颜线与巴蜀十景名录。你要亲自南下探访一趟吗？",
				"actors": [
					{"id": "yunzhou", "expr": "determined", "x": 0.28, "facing": 1},
					{"id": "tinglan", "expr": "neutral", "x": 0.56, "facing": -1},
					{"id": "jiang", "expr": "determined", "x": 0.78, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 乘船南下成都并启《成都总志》（钱文 +60 · 战攻 +2 · 主线与巴蜀十景）",
						"stats": {"silver": 60, "mood": 6},
						"flags": ["year_ev_06_done", "month_relic_chengdu"],
						"follow_up": "open_city_chronicle",
						"follow_arg": "chengdu",
						"reply": "青石渡舟解缆顺流而下，锦官烟火五十四坊即在眼前——《锦官成都总志》已随行展开！",
					},
					{
						"label": "留守山门清查暗桩密报（剑术 +3 · 修为 +3 · 钱文 +70）",
						"stats": {"sword": 3, "cultivation": 3, "silver": 70},
						"flags": ["year_ev_06_done"],
						"reply": "你沿山道清点行栈往来文书，稳住了门内防务。",
					},
					{
						"label": "同门夏夜联手演阵（三同门情义 +7 · 理解 +3 · 剑术 +2）",
						"stats": {"affinity_tinglan": 7, "affinity_xiaotang": 7, "affinity_yunzhou": 7, "understanding": 3, "sword": 2},
						"flags": ["year_ev_06_done"],
						"reply": "夏夜廊下灯火如豆，四人反复演练合击换位，默契大增。",
					},
				],
			}
		"year_ev_07":
			var top_y7 := _top_companion_meta(state)
			var cid7 := str(top_y7["id"])
			var cname7 := str(top_y7["name"])
			var aff_k7 := str(top_y7["stat"])
			var gift7 := str(top_y7["gift"])
			var has_cd7 := bool(fl.get("month_relic_chengdu", false)) or bool(fl.get("chengdu_visited", false))
			var y7_choices: Array[Dictionary] = [
				{
					"label": "笑着系好信物并立下岁终之约（%s情义 +15 · 心情 +12 · 解锁合击强化）" % cname7,
					"stats": {aff_k7: 15, "mood": 12, "cultivation": 2},
					"flags": ["year_ev_07_done", "stroll_combo_" + cid7, "combo_" + cid7 + "_unlocked"],
					"reply": "%s轻声立约：「秋风已起，从今往后并肩试剑，绝不孤行！」" % cname7,
				},
				{
					"label": "星灯廊下互印招式身法（%s情义 +10 · 剑术 +3 · 理解 +3）" % cname7,
					"stats": {aff_k7: 10, "sword": 3, "understanding": 3},
					"flags": ["year_ev_07_done", "stroll_combo_" + cid7],
					"reply": "廊灯映剑影，双方拆招间又补全了数处衔接缝隙。",
				},
			]
			if has_cd7:
				y7_choices.append({
					"label": "★ 共赏成都手礼「锦官剑谱残页」（%s情义 +20 · 剑术 +3 · 合击全开）" % cname7,
					"stats": {aff_k7: 20, "sword": 3, "mood": 14},
					"flags": ["year_ev_07_done", "stroll_combo_" + cid7, "combo_" + cid7 + "_unlocked"],
					"reply": "%s细观残页赞叹不已，郑重收下这份来自锦官城的心意！" % cname7,
				})
			return {
				"id": "year_ev_07",
				"flag": "year_ev_07_done",
				"badge": "%s · 秋夕星灯" % str(meta["full_label"]),
				"title": "七月初秋 · 星灯赠礼",
				"scene_id": "stroll_corridor",
				"speaker": cname7,
				"tod_id": "night",
				"weather_id": "maple",
				"line": "入秋第一阵秋风拂动听雨廊灯笼。与你情义最笃的%s（当前情义 %d）在星灯下递来「%s」：%s" % [cname7, int(top_y7["affinity"]), gift7, str(top_y7["quote"])],
				"actors": [
					{"id": cid7, "expr": "happy", "x": 0.30, "facing": 1},
					{"id": "jiang", "expr": "happy", "x": 0.72, "facing": -1},
				],
				"choices": y7_choices,
			}
		"year_ev_08":
			return {
				"id": "year_ev_08",
				"flag": "year_ev_08_done",
				"badge": "%s · 中秋大比" % str(meta["full_label"]),
				"title": "八月中秋 · 演武大比",
				"scene_id": "stroll_pine_cliff",
				"cg_path": "res://assets/art/ending_cgs/cg_story_qiutai.webp",
				"speaker": "演武执事",
				"weather_id": "maple",
				"line": "八月中秋，红叶染遍松崖。蜀山周年演武大比正式鸣鼓开场，外院翘楚与江湖客悉数登台，叶知闲正点名唤你入阵试锋！",
				"actors": [
					{"id": "jiang", "expr": "determined", "x": 0.26, "facing": 1},
					{"id": "tinglan", "expr": "determined", "x": 0.56, "facing": 1},
					{"id": "guantao", "expr": "neutral", "x": 0.80, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 登台出战演武第一场（剑术 +2 · 心情 +6 · 3D 手操战棋）",
						"stats": {"sword": 2, "mood": 6},
						"flags": ["year_ev_08_done"],
						"follow_up": "open_tourney",
						"follow_arg": "tourney_round_1",
						"reply": "铜锣声振林梢，少年剑锋正配这秋风校场！",
					},
					{
						"label": "★ 直挑强阵演武第二场（剑术 +3 · 修为 +2 · 胜出可得疾风功体/名剑）",
						"stats": {"sword": 3, "cultivation": 2},
						"flags": ["year_ev_08_done"],
						"follow_up": "open_tourney",
						"follow_arg": "tourney_round_2",
						"reply": "满场喝彩声中，你提剑大步踏入高阶试剑台！",
					},
					{
						"label": "台下观战记各家招式破绽（理解 +4 · 修为 +2 · 钱文 +40）",
						"stats": {"understanding": 4, "cultivation": 2, "silver": 40},
						"flags": ["year_ev_08_done"],
						"reply": "你静心记下诸家换步要害，随时可在习武中补登试剑台。",
					},
				],
			}
		"year_ev_09":
			return {
				"id": "year_ev_09",
				"flag": "year_ev_09_done",
				"badge": "%s · 重阳战帖" % str(meta["full_label"]),
				"title": "九月重阳 · 陆沉舟邀战",
				"scene_id": "stroll_pine_cliff",
				"speaker": "青城 · 陆沉舟",
				"weather_id": "maple",
				"line": "九月重阳风劲，青城少侠陆沉舟亲携青铜战帖登上松崖抱拳道：「秋深试锋正当时！近来叶师父听闻青城失传快手与『残戏客』时竟少见沉默轻叹……先不提旧事，我苦练大半年的重刀，就等你今日松崖一决！」",
				"actors": [
					{"id": "lu", "expr": "determined", "x": 0.30, "facing": 1},
					{"id": "jiang", "expr": "determined", "x": 0.72, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 接帖迎战松崖 3D 宿敌决战（剑术 +2 · 首胜解锁天书「万剑归宗」）",
						"stats": {"sword": 2, "mood": 6},
						"flags": ["year_ev_09_done", "sq_rival_1_done", "sq_rival_2_done", "sq_rival_3_done"],
						"follow_up": "open_tourney",
						"follow_arg": "spar_rival_duel",
						"reply": "陆沉舟哈哈长笑抽出重刀：「快意！接刀！」",
					},
					{
						"label": "重阳共饮菊酒约期再战（修为 +3 · 心情 +6 · 于习武面板随时迎战）",
						"stats": {"cultivation": 3, "mood": 6},
						"flags": ["year_ev_09_done", "sq_rival_1_done", "sq_rival_2_done", "sq_rival_3_done"],
						"reply": "二人松崖举杯相约来日再决高下，大有难得对手之意。",
					},
					{
						"label": "切磋拆解青城重刀破绽（剑术 +2 · 理解 +4）",
						"stats": {"sword": 2, "understanding": 4},
						"flags": ["year_ev_09_done", "sq_rival_1_done"],
						"reply": "陆沉舟演示重刀起手势，你也摸清了几分破招契机。",
					},
				],
			}
		"year_ev_10":
			return {
				"id": "year_ev_10",
				"flag": "year_ev_10_done",
				"badge": "%s · 西湖来信" % str(meta["full_label"]),
				"title": "十月初霜 · 西湖听剑",
				"scene_id": "stroll_bamboo_pavilion",
				"speaker": "顾云舟",
				"weather_id": "frost",
				"line": "十月初霜落竹叶，杭州听剑楼捎来冬前邀约：西湖断桥烟柳已清冷，暗处天衡盟禁武令风声渐紧、各路探子频寻《天心剑谱》残卷，楼内正备好「西湖龙井青茶」待客；顾云舟亦整理了《临安杭州总志》五幕主线、林楚汐红颜卷与西湖十景名录。你要趁入冬前赴临安一游吗？",
				"actors": [
					{"id": "yunzhou", "expr": "determined", "x": 0.26, "facing": 1},
					{"id": "xiaotang", "expr": "happy", "x": 0.56, "facing": -1},
					{"id": "jiang", "expr": "happy", "x": 0.80, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 东赴临安杭州并启《杭州总志》（理解 +2 · 初真气 +15 · 主线与西湖十景）",
						"stats": {"understanding": 2, "mood": 6},
						"flags": ["year_ev_10_done", "month_relic_hangzhou"],
						"follow_up": "open_city_chronicle",
						"follow_arg": "hangzhou",
						"reply": "舟行水路东赴钱塘，临安西湖烟柳尽在眼前——《临安杭州总志》已随行展开！",
					},
					{
						"label": "留山闭关破境冲刺大考（剑术 +4 · 修为 +4 · 理解 +3）",
						"stats": {"sword": 4, "cultivation": 4, "understanding": 3},
						"flags": ["year_ev_10_done"],
						"reply": "冬霜初凝之际你在竹亭凝气归元，全身真气又深一重。",
					},
					{
						"label": "陪小棠配制冬日御寒药散（小棠情义 +10 · 钱文 +60 · 心情 +6）",
						"stats": {"affinity_xiaotang": 10, "silver": 60, "mood": 6},
						"flags": ["year_ev_10_done", "craft_herb_elixir_owned"],
						"reply": "炭火炉边药香微温，师门过冬的药匣都补得满满当当。",
					},
				],
			}
		"year_ev_11":
			return {
				"id": "year_ev_11",
				"flag": "year_ev_11_done",
				"badge": "%s · 冬月雪夜" % str(meta["full_label"]),
				"title": "冬月风雪 · 松崖合战",
				"scene_id": "stroll_pine_cliff",
				"speaker": "谢清秋",
				"weather_id": "frost",
				"line": "冬月飞雪覆满松崖石阶，陆沉舟竟与听剑楼主谢清秋联手上山：「岁末大考将至，我二人特来充当试金石——可敢一战松崖双璧？」",
				"actors": [
					{"id": "lu", "expr": "determined", "x": 0.22, "facing": 1},
					{"id": "xie", "expr": "determined", "x": 0.44, "facing": 1},
					{"id": "guantao", "expr": "neutral", "x": 0.68, "facing": -1},
					{"id": "jiang", "expr": "determined", "x": 0.86, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 终极合战 · 迎战松崖双璧（剑术 +3 · 心情 +8 · 3D 决战首胜 +240文）",
						"stats": {"sword": 3, "mood": 8},
						"flags": ["year_ev_11_done"],
						"follow_up": "open_tourney",
						"follow_arg": "spar_duo_masters",
						"reply": "风雪卷双剑之威扑面而来，这一战恰为问天终考最好磨砺！",
					},
					{
						"label": "同门围炉合演四象剑阵（三同门情义 +10 · 修为 +4 · 剑术 +2）",
						"stats": {"affinity_tinglan": 10, "affinity_xiaotang": 10, "affinity_yunzhou": 10, "cultivation": 4, "sword": 2},
						"flags": ["year_ev_11_done"],
						"reply": "雪夜炉暖茶清，三位同门与你把最后一套协同阵脚打磨周全。",
					},
					{
						"label": "踏雪悟剑静养气海（理解 +4 · 心情 +12 · 钱文 +80）",
						"stats": {"understanding": 4, "mood": 12, "silver": 80},
						"flags": ["year_ev_11_done"],
						"reply": "雪花落剑而不化，你的心境与内息反而愈发安稳明清。",
					},
				],
			}
		"year_ev_12":
			var top_y12 := _top_companion_meta(state)
			var cid12 := str(top_y12["id"])
			var has_cd_y := bool(fl.get("month_relic_chengdu", false)) or bool(fl.get("chengdu_visited", false))
			var has_hz_y := bool(fl.get("month_relic_hangzhou", false)) or bool(fl.get("hangzhou_visited", false))
			var y_relic_line := ""
			var y_bonus := {"sword": 3, "cultivation": 3}
			var y_choice0_tag := ""
			if has_cd_y or has_hz_y:
				var yp: Array[String] = []
				if has_cd_y:
					yp.append("锦官残谱护锋(战攻+2)")
					y_bonus["sword"] = 5
				if has_hz_y:
					yp.append("西湖龙井养气(初气+15)")
					y_bonus["cultivation"] = 5
				y_relic_line = " 叶知闲看着你一年间行遍双城带回的「%s」，真切赞叹：「融汇四海见闻入剑，实是我蜀山翘楚！」" % "与".join(yp)
				y_choice0_tag = " · 双城加持!"
			return {
				"id": "year_ev_12",
				"flag": "year_ev_12_done",
				"badge": "%s · 岁终终考" % str(meta["full_label"]),
				"title": "十二月岁末 · 问天终考",
				"scene_id": "stroll_pine_cliff",
				"speaker": "叶知闲",
				"weather_id": "frost",
				"line": "十二月岁末，问天古坛钟鼓齐鸣。叶知闲与%s立于雪松古坛之前：「春夏秋冬十二月已尽，今日登问天古坛迎战玄霄剑灵，定你一年修学总评与江湖前路！」%s" % [str(top_y12["name"]), y_relic_line],
				"actors": [
					{"id": "ye", "expr": "determined", "x": 0.24, "facing": 1},
					{"id": cid12, "expr": "happy", "x": 0.50, "facing": 1},
					{"id": "jiang", "expr": "determined", "x": 0.78, "facing": -1},
				],
				"choices": [
					{
						"label": "★ 登临问天古坛迎战玄霄剑灵（直入 3D 终战「问天剑坛」%s）" % y_choice0_tag,
						"stats": y_bonus,
						"flags": ["year_ev_12_done", "month_ev_finale_done"],
						"follow_up": "open_wentian",
						"reply": "青松剑出鞘如龙吟雪夜，问天剑灵自万丈古坛破空而现！",
					},
					{
						"label": "★ 围炉守岁启「岁终结业总评与八大结局」（修为 +4 · 心情 +10）",
						"stats": {"cultivation": 4, "mood": 10},
						"flags": ["year_ev_12_done", "month_ev_finale_done"],
						"follow_up": "open_ending_gallery",
						"reply": "辞岁炉火融融，三位同门在听雨廊摆好长卷茶盏，为你点亮一年风华画卷！",
					},
					{
						"label": "岁末最后筹备，稍后手动点「岁终结业」（心情 +8）",
						"stats": {"mood": 8},
						"flags": ["year_ev_12_done", "month_ev_finale_done"],
						"reply": "诸事就绪后，点右侧或灯笼旁「岁终结业」即可进入年度总评！",
					},
				],
			}
	return {}


static func apply_event_choice(session: RefCounted, event_id: String, choice_idx: int) -> Dictionary:
	if session == null:
		return {"ok": false, "message": "会话未就绪。"}
	var state: Dictionary = session.get("state") as Dictionary
	var spec := build_event_spec(event_id, state)
	if spec.is_empty():
		return {"ok": false, "message": "事件不存在。"}
	var choices: Array = spec.get("choices", []) as Array
	if choice_idx < 0 or choice_idx >= choices.size():
		return {"ok": false, "message": "无效选项。"}
	var ch: Dictionary = choices[choice_idx] as Dictionary
	var stats_map: Dictionary = ch.get("stats", {}) as Dictionary
	for sk_v: Variant in stats_map.keys():
		BuildSystem.add_stat(state, str(sk_v), int(stats_map[sk_v]), false)
	var fl: Dictionary = state.get("flags", {}) as Dictionary
	for fk_v: Variant in (ch.get("flags", []) as Array):
		var fk := str(fk_v)
		if fl.has(fk):
			fl[fk] = true
	state["revision"] = int(state.get("revision", 0)) + 1
	return {
		"ok": true,
		"event_id": event_id,
		"reply": str(ch.get("reply", "已记入霜秋月历。")),
		"follow_up": str(ch.get("follow_up", "")),
		"follow_arg": str(ch.get("follow_arg", "")),
	}


static func _score_grade(score: int) -> String:
	if score >= 85:
		return "甲上"
	if score >= 65:
		return "甲"
	if score >= 45:
		return "良"
	return "平"


static func _overall_eval_title(total_score: int) -> String:
	if total_score >= 88:
		return "独步青云 · 蜀山绝才"
	if total_score >= 74:
		return "剑心通明 · 少年宗师"
	if total_score >= 58:
		return "松风清越 · 门墙翘楚"
	if total_score >= 42:
		return "初成剑气 · 行道江湖"
	return "青衫初试 · 未来可期"


static func compute_month_graduation(state: Dictionary) -> Dictionary:
	var fl: Dictionary = state.get("flags", {}) as Dictionary
	var stats: Dictionary = state.get("stats", {}) as Dictionary
	var sw := int(stats.get("sword", 0))
	var cult := int(stats.get("cultivation", 0))
	var und := int(stats.get("understanding", 0))
	var sil := int(stats.get("silver", 0))

	var style_cnt := 0
	for st_d: Dictionary in BuildSystem.SWORD_STYLES:
		if BuildSystem.is_style_unlocked(str(st_d["id"]), state, false):
			style_cnt += 1
	var tourney_cnt := 0
	for tk: String in ["tourney_round_1_won", "tourney_round_2_won", "tourney_round_3_won"]:
		if bool(fl.get(tk, false)):
			tourney_cnt += 1
	var duo_won := bool(fl.get("spar_duo_masters_won", false))
	var martial_score := mini(100, 12 + sw * 2 + cult * 2 + style_cnt * 10 + tourney_cnt * 10 + (12 if bool(fl.get("spar_rival_duel_won", false)) else 0) + (16 if bool(fl.get("wentian_boss_won", false)) else 0) + (16 if duo_won else 0))

	var arts_won := 0
	var arts_master := 0
	for ak: String in ["herb", "tea", "sword", "forge", "calligraphy", "fishing"]:
		if bool(fl.get("art_%s_won" % ak, false)):
			arts_won += 1
		if bool(fl.get("art_%s_master" % ak, false)):
			arts_master += 1
	var craft_cnt := 0
	for rec: Dictionary in BuildSystem.WORKSHOP_RECIPES:
		if bool(fl.get(str(rec["flag"]), false)):
			craft_cnt += 1
	var arts_score := mini(100, 10 + und * 3 + arts_won * 12 + arts_master * 8 + craft_cnt * 10)

	var aff_t := int(stats.get("affinity_tinglan", 20))
	var aff_x := int(stats.get("affinity_xiaotang", 20))
	var aff_y := int(stats.get("affinity_yunzhou", 20))
	var max_aff := maxi(aff_t, maxi(aff_x, aff_y))
	var avg_aff := (aff_t + aff_x + aff_y) / 3
	var combo_cnt := 0
	for ck: String in ["combo_tinglan_unlocked", "combo_xiaotang_unlocked", "combo_yunzhou_unlocked"]:
		if bool(fl.get(ck, false)):
			combo_cnt += 1
	var year_on := is_year_mode(state)
	var bond_ev_ok := bool(fl.get("year_ev_07_done" if year_on else "month_ev_bond_done", false))
	var bond_score := mini(100, 8 + int(round(float(max_aff) * 0.45)) + int(round(float(avg_aff) * 0.40)) + combo_cnt * 8 + (10 if bond_ev_ok else 0))

	var has_cd := bool(fl.get("month_relic_chengdu", false)) or bool(fl.get("chengdu_visited", false))
	var has_hz := bool(fl.get("month_relic_hangzhou", false)) or bool(fl.get("hangzhou_visited", false))
	var ev_done_cnt := 0
	var ev_keys: Array[String] = []
	if year_on:
		for yi in range(1, 13):
			ev_keys.append("year_ev_%02d_done" % yi)
	else:
		ev_keys = ["month_ev_open_done", "month_ev_guantao_done", "month_ev_tourney_done", "month_ev_fair_done", "month_ev_rival_done", "month_ev_cities_done", "month_ev_bond_done", "month_ev_finale_done"]
	for ek: String in ev_keys:
		if bool(fl.get(ek, false)):
			ev_done_cnt += 1
	var fair_shop_any := bool(fl.get("shop_fair_blade_scroll_bought", false)) or bool(fl.get("shop_fair_elixir_box_bought", false)) or bool(fl.get("shop_fair_jade_gift_bought", false))
	var is_master := bool(fl.get("month_master_mode", false))
	var renown_ev_bonus := mini(48, ev_done_cnt * (4 if year_on else 6))
	var renown_score := mini(100, 10 + renown_ev_bonus + (16 if has_cd else 0) + (16 if has_hz else 0) + mini(16, sil / 25) + (10 if bool(fl.get("wentian_boss_won", false)) else 0) + (12 if duo_won else 0) + (6 if fair_shop_any else 0) + (10 if is_master else 0))

	var total := roundi(float(martial_score + arts_score + bond_score + renown_score) / 4.0)
	var relics: Array[String] = []
	if has_cd:
		relics.append("锦官剑谱残页")
	if has_hz:
		relics.append("西湖龙井青茶")
	var style_meta := BuildSystem.active_style_meta(fl)
	var endings_eval := EndingGallery.evaluate_endings(state, false)

	var dims: Array[Dictionary] = [
		{
			"id": "martial",
			"name": "武学",
			"score": martial_score,
			"grade": _score_grade(martial_score),
			"color": Color("#9a3529"),
			"detail": "剑术 %d · 修为 %d · 已通剑路 %d/3 · 演武 %d/3 胜%s" % [sw, cult, style_cnt, tourney_cnt, (" · 双璧胜" if duo_won else "")],
		},
		{
			"id": "arts",
			"name": "六艺",
			"score": arts_score,
			"grade": _score_grade(arts_score),
			"color": Color("#2d6355"),
			"detail": "理解 %d · 技艺胜出 %d 门（精通 %d） · 工坊成器 %d 件" % [und, arts_won, arts_master, craft_cnt],
		},
		{
			"id": "bond",
			"name": "情义",
			"score": bond_score,
			"grade": _score_grade(bond_score),
			"color": Color("#7a4fb0"),
			"detail": "岚 %d / 棠 %d / 舟 %d · 同门合击已通 %d 门" % [aff_t, aff_x, aff_y, combo_cnt],
		},
		{
			"id": "renown",
			"name": "侠名",
			"score": renown_score,
			"grade": _score_grade(renown_score),
			"color": Color("#b37824"),
			"detail": "%s大事 %d/%d · 双城信物 %d 件 · 钱文 %d 文%s" % ["岁历" if year_on else "月历", ev_done_cnt, ev_keys.size(), relics.size(), sil, (" · 宗师试剑" if is_master else "")],
		},
	]

	return {
		"total_score": total,
		"overall_grade": _score_grade(total),
		"overall_title": _overall_eval_title(total),
		"hero_title": str(endings_eval.get("hero_title", "初入蜀山")),
		"style_name": str(style_meta.get("name", "松风正剑")),
		"style_archetype": str(style_meta.get("archetype", "稳守反击")),
		"relics": relics,
		"dimensions": dims,
		"endings_eval": endings_eval,
		"master_mode": is_master,
		"is_year_mode": year_on,
		"year_chronicle": build_year_chronicle(state) if year_on else {},
	}


static func pending_year_bonds_for_season(state: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not is_year_mode(state):
		return out
	var fl: Dictionary = state.get("flags", {}) as Dictionary
	var meta := turn_meta_for_state(state, current_turn(state))
	var s_idx := int(meta.get("season_idx", 0))
	for yb: Dictionary in YEAR_COMPANION_BONDS:
		if int(yb.get("season_idx", 0)) == s_idx and not bool(fl.get(str(yb.get("flag", "")), false)):
			out.append(yb)
	return out


static func completed_year_bond_count(state: Dictionary, companion: String = "") -> int:
	var fl: Dictionary = state.get("flags", {}) as Dictionary
	var cnt := 0
	for yb: Dictionary in YEAR_COMPANION_BONDS:
		if not companion.is_empty() and str(yb.get("companion", "")) != companion:
			continue
		if bool(fl.get(str(yb.get("flag", "")), false)):
			cnt += 1
	return cnt


static func build_year_chronicle(state: Dictionary) -> Dictionary:
	var fl: Dictionary = state.get("flags", {}) as Dictionary
	var stats: Dictionary = state.get("stats", {}) as Dictionary
	var seasons_out: Array[Dictionary] = []
	var s_titles := ["春·初试松风", "夏·江湖初鸣", "秋·问剑群侠", "冬·霜雪问天"]
	var total_ev := 0
	for si in 4:
		var ev_titles: Array[String] = []
		for m_meta: Dictionary in YEAR_SCHEDULE:
			if int(m_meta.get("season_idx", 0)) == si:
				var eflag := str(m_meta.get("event_flag", ""))
				if not eflag.is_empty() and bool(fl.get(eflag, false)):
					total_ev += 1
					ev_titles.append(str(m_meta.get("event_title", "")))
		seasons_out.append({
			"season_idx": si,
			"name": s_titles[si],
			"events_done": ev_titles.size(),
			"summary": "、".join(ev_titles) if not ev_titles.is_empty() else "山中静修待启",
		})

	var comp_defs := [
		["tinglan", "沈听岚", "affinity_tinglan", "「四季同行山风霜雪，剑心未曾有过半分动摇。」", "「春启松崖至冬夜炉边，此一岁并肩足记江湖十年。」"],
		["xiaotang", "唐小棠", "affinity_xiaotang", "「四季春芽夏茶秋草冬汤，往后山外长路也请常带我同游。」", "「师兄这一年步步照拂，百草药圃永远给你留着一盏热茶。」"],
		["yunzhou", "顾云舟", "affinity_yunzhou", "「自开春竹亭初局至岁末复盘，你早已不弱于名门高足。」", "「一年十二月风烟落纸，来年随你同游双城再开新卷。」"],
	]
	var comps_out: Array[Dictionary] = []
	var total_bonds := 0
	for cd: Array in comp_defs:
		var cid := str(cd[0])
		var aff := int(stats.get(str(cd[2]), 20))
		var b_done := completed_year_bond_count(state, cid)
		total_bonds += b_done
		comps_out.append({
			"id": cid,
			"name": str(cd[1]),
			"affinity": aff,
			"bonds_done": b_done,
			"quote": str(cd[4]) if (b_done >= 2 or aff >= 45) else str(cd[3]),
		})

	return {
		"events_done": total_ev,
		"bonds_done": total_bonds,
		"seasons": seasons_out,
		"companions": comps_out,
		"highlights": "一年历月 %d/12 · 同门四季心事 %d/12 · 剑术 %d · 修为 %d · 理解 %d" % [
			total_ev,
			total_bonds,
			int(stats.get("sword", 0)),
			int(stats.get("cultivation", 0)),
			int(stats.get("understanding", 0)),
		],
	}
