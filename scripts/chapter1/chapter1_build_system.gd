extends RefCounted
class_name Chapter1BuildSystem

## 养成与战斗深度打通系统（「剑心经脉 · 随身名剑与信物 · 行囊药散 · 剑匣配招」）:
## - 100% 兼容 EngineSession 确定性存档校验（全部持久状态编码为 game.json 注册的布尔旗标）
## - 同时支持：
##     1. 正篇山居城镇养成模式（随修为/理解/剑术、后山练剑、药铺验货、同门研习、师叔奇遇、《两盏茶》逐步解锁）
##     2. 标题页与战前自由试炼模式（全解锁试炼配装，支持随时调配并立刻进入 3D 战场实测）

const MAX_EQUIPPED_SKILLS := 4

const MERIDIANS: Array[Dictionary] = [
	{
		"id": "qihai",
		"flag": "meridian_qihai",
		"name": "气海 · 听雨养气",
		"short": "气海",
		"cost": 1,
		"chart_uv": Vector2(0.54, 0.70),
		"links": ["zhongting", "guanyuan"],
		"req_desc": "初入山门即可贯通",
		"effect_desc": "入阵初始真气 +20，每回合自然回气 +5，气血上限 +4。",
	},
	{
		"id": "zhongting",
		"flag": "meridian_zhongting",
		"name": "中庭 · 松风归元",
		"short": "中庭",
		"cost": 1,
		"chart_uv": Vector2(0.50, 0.46),
		"links": ["shenmen", "lingtai"],
		"req_desc": "需贯通「气海」或修为达 4",
		"effect_desc": "调息额外恢复 +10 真气并回血 +3；每次受击减伤 1 点。",
	},
	{
		"id": "guanyuan",
		"flag": "meridian_guanyuan",
		"name": "关元 · 活步流云",
		"short": "关元",
		"cost": 1,
		"chart_uv": Vector2(0.30, 0.76),
		"links": ["shenmen"],
		"req_desc": "初入山门即可贯通（习过晨课活步更顺）",
		"effect_desc": "手操战棋每回合移动力 +1 格（2 格 → 3 格），绕背身法大增！",
	},
	{
		"id": "shenmen",
		"flag": "meridian_shenmen",
		"name": "神门 · 惊雷贯刃",
		"short": "神门",
		"cost": 2,
		"chart_uv": Vector2(0.24, 0.54),
		"links": ["tianchong"],
		"req_desc": "需剑术达 5，或贯通「关元 / 中庭」",
		"effect_desc": "全剑招基础攻击 +2，穿云与破势招式伤害额外 +15%。",
	},
	{
		"id": "lingtai",
		"flag": "meridian_lingtai",
		"name": "灵台 · 明心识势",
		"short": "灵台",
		"cost": 2,
		"chart_uv": Vector2(0.76, 0.52),
		"links": ["tianchong"],
		"req_desc": "需理解达 4，或贯通「中庭」",
		"effect_desc": "背袭与侧袭伤害加成再 +15%，且所有剑招间隔 -1 回合。",
	},
	{
		"id": "tianchong",
		"flag": "meridian_tianchong",
		"name": "天冲 · 归真通明",
		"short": "天冲",
		"cost": 2,
		"chart_uv": Vector2(0.50, 0.22),
		"links": [],
		"req_desc": "需已贯通任意 3 处穴位，或走完《两盏茶》",
		"effect_desc": "每回合首次出招返还 10 真气；气血半数以下时招式伤害 +25%！",
	},
]

const EQUIP_RARITIES: Dictionary = {
	"common": {"label": "凡品", "color_hex": "#6c6356", "bg_hex": "#ece4d4", "border_hex": "#b6a88e"},
	"fine": {"label": "良品", "color_hex": "#2b6352", "bg_hex": "#e3efe8", "border_hex": "#5f9882"},
	"superior": {"label": "上品", "color_hex": "#2a4f78", "bg_hex": "#e3ebf4", "border_hex": "#c4963f"},
	"legendary": {"label": "名器", "color_hex": "#8c2f24", "bg_hex": "#f5e6de", "border_hex": "#d49b35"},
}

const EQUIPMENT_SETS: Array[Dictionary] = [
	{
		"id": "set_songfeng",
		"name": "听雨松风",
		"max_pieces": 3,
		"desc_2": "气血 +4 · 每回合回气 +3",
		"desc_3": "受击减伤 +1 · 调息回血 +4",
		"summary": "2件：血+4 回气+3 ｜ 3件：减伤+1 调息+4血",
	},
	{
		"id": "set_iron",
		"name": "百炼玄铁",
		"max_pieces": 3,
		"desc_2": "攻击 +2 · 碎盾 +1",
		"desc_3": "气血 +8 · 穿云破势 +15%",
		"summary": "2件：攻+2 碎盾+1 ｜ 3件：血+8 破势+15%",
	},
	{
		"id": "set_herb",
		"name": "青囊回春",
		"max_pieces": 2,
		"desc_2": "气血 +8 · 药效 +25% · 受击减伤 +1",
		"desc_3": "",
		"summary": "2件（百搭护身）：血+8 药效+25% 减伤+1",
	},
	{
		"id": "set_cities",
		"name": "双城行云",
		"max_pieces": 3,
		"desc_2": "步数 +1 格 · 侧背袭 +12%",
		"desc_3": "初真气 +15 · 剑招间隔 -1",
		"summary": "2件：步数+1 侧背袭+12% ｜ 3件：初真气+15 间隔-1",
	},
	{
		"id": "set_wentian",
		"name": "问天归真",
		"max_pieces": 3,
		"desc_2": "攻击 +2 · 气血 +8 · 首招返气 +8",
		"desc_3": "绝学剑阵 +20% · 开战护体 2 回合",
		"summary": "2件：攻+2 血+8 首招返气+8 ｜ 3件：绝学+20% 护体2",
	},
	{
		"id": "set_taixu",
		"name": "太虚隐锋",
		"max_pieces": 3,
		"desc_2": "攻击 +3 · 气血 +10 · 侧背袭 +15%",
		"desc_3": "每回合回气 +6 · 绝学剑阵 +25% · 开战护体 2 回合",
		"summary": "2件：攻+3 血+10 侧背袭+15% ｜ 3件：回气+6 绝学+25% 护体2",
	},
]

const TEMPER_COSTS: Array[int] = [50, 90, 140]

const SWORDS: Array[Dictionary] = [
	{
		"id": "sword_pine_wood",
		"flag": "",
		"name": "青松木剑",
		"tag": "师门初授",
		"rarity": "common",
		"set_id": "set_songfeng",
		"stat_tags": ["血+2", "普攻回气+5"],
		"stats": {"hp": 2},
		"unlock_desc": "初始随身木剑",
		"effect_desc": "气血上限 +2，基础剑式回气额外 +5。",
	},
	{
		"id": "sword_stream_steel",
		"flag": "equip_sword_stream",
		"name": "寒溪青锋",
		"tag": "后山清锋",
		"rarity": "fine",
		"set_id": "set_songfeng",
		"stat_tags": ["攻+2", "轻灵耗气-5"],
		"stats": {"power": 2},
		"unlock_desc": "后山练剑累计 2 次或剑坪切磋取胜可得",
		"effect_desc": "攻击 +2，松风穿云、回澜横扫与斜影掠步耗气 -5。",
	},
	{
		"id": "sword_forged_bronze",
		"flag": "equip_sword_forged",
		"name": "青松百炼剑",
		"tag": "亲手炼成",
		"rarity": "superior",
		"set_id": "set_iron",
		"stat_tags": ["攻+3", "首招返气+5"],
		"stats": {"power": 3},
		"unlock_desc": "炼剑技艺胜出亲手开锋可得",
		"effect_desc": "攻击 +3，每回合首次出招返还 5 真气；炼剑精通再 +1 攻击！",
	},
	{
		"id": "sword_ferry_iron",
		"flag": "equip_sword_iron",
		"name": "渡口沉铁剑",
		"tag": "重锋破甲",
		"rarity": "fine",
		"set_id": "set_iron",
		"stat_tags": ["攻+3", "碎盾+1"],
		"stats": {"power": 3},
		"unlock_desc": "山门偶遇余观涛师叔或结案渡口旧单可得",
		"effect_desc": "攻击 +3，挑月破势与九霄惊雷额外削去 1 层剑罡或额外 +3 破防伤。",
	},
	{
		"id": "sword_jinjiang_wave",
		"flag": "equip_sword_jinjiang",
		"name": "锦江断流剑",
		"tag": "万里桥传",
		"rarity": "superior",
		"set_id": "set_cities",
		"stat_tags": ["攻+3", "回气+4", "破势+15%"],
		"stats": {"power": 3, "turn_qi": 4},
		"unlock_desc": "赢下成都「锦江试锋」或收录成都行旅见闻可得",
		"effect_desc": "攻击 +3，每回合回气 +4，穿云与破势伤害再 +15%。",
	},
	{
		"id": "sword_wentian_old",
		"flag": "equip_sword_wentian",
		"name": "问天旧剑 · 归茶",
		"tag": "前辈遗锋",
		"rarity": "legendary",
		"set_id": "set_wentian",
		"story_only": true,
		"stat_tags": ["攻+4", "血+6", "绝学+20%"],
		"stats": {"power": 4, "hp": 6},
		"unlock_desc": "接下《两盏茶》旧剑之托或通关问天剑坛可得（故事专属）",
		"effect_desc": "攻击 +4、气血上限 +6，剑阵与问天归真剑伤害 +20%！",
	},
	{
		"id": "sword_autumn_star",
		"flag": "equip_sword_autumn_star",
		"name": "秋水寒星剑",
		"tag": "星夜偶得",
		"rarity": "legendary",
		"set_id": "set_taixu",
		"story_only": true,
		"stat_tags": ["攻+4", "步数+1", "侧背袭+18%"],
		"stats": {"power": 4, "move": 1, "backstab_pct": 18},
		"unlock_desc": "【偶遇故事】深夜松崖起雾时偶闻剑鸣，似有前辈断剑藏于老松石缝……",
		"effect_desc": "攻击 +4，步数 +1 格，侧背袭伤害 +18%，轻灵剑式耗气 -5；战中特技「寒星追锋」侧背袭追击！",
	},
	{
		"id": "sword_xihu_plum",
		"flag": "equip_sword_xihu_plum",
		"name": "孤山梅影剑",
		"tag": "西湖偶得",
		"rarity": "legendary",
		"set_id": "set_cities",
		"story_only": true,
		"stat_tags": ["攻+4", "初真气+15", "侧背袭+15%"],
		"stats": {"power": 4, "start_qi": 15, "backstab_pct": 15},
		"unlock_desc": "【杭州偶遇】孤山梅亭残谱故事偶得（非市集可买）",
		"effect_desc": "攻击 +4，初真气 +15，侧背袭 +15%，轻灵耗气 -5；战中特技「暗香剑意」穿刺扇面附失明！",
	},
	{
		"id": "sword_chuxi_umbrella",
		"flag": "equip_sword_chuxi_umbrella",
		"name": "碧荷清漪伞剑",
		"tag": "天心遗剑",
		"rarity": "legendary",
		"set_id": "set_cities",
		"story_only": true,
		"stat_tags": ["攻+4", "血+8"],
		"stats": {"power": 4, "hp": 8},
		"unlock_desc": "杭州林楚汐羁绊第3幕「倾盖如故」可得",
		"effect_desc": "伞中暗藏清澜古剑：攻击 +4、气血 +8，轻灵与护体剑意并济。",
	},
	{
		"id": "sword_hongying_blades",
		"flag": "equip_sword_hongying_blades",
		"name": "双股斩风短刀",
		"tag": "赤卫双刃",
		"rarity": "legendary",
		"set_id": "set_cities",
		"story_only": true,
		"stat_tags": ["攻+5", "初真气+12"],
		"stats": {"power": 5, "start_qi": 12},
		"unlock_desc": "成都祝红缨羁绊第3幕「同生共死」可得",
		"effect_desc": "银杏血战定情双刃：攻击 +5、初始真气 +12，突击破阵气势如虹。",
	},
]

const ARMORS: Array[Dictionary] = [
	{
		"id": "armor_qing_robe",
		"flag": "",
		"name": "听雨青衫",
		"tag": "师门常服",
		"rarity": "common",
		"set_id": "set_songfeng",
		"stat_tags": ["血+2", "调息回血+2"],
		"stats": {"hp": 2, "meditate_heal": 2},
		"unlock_desc": "蜀山弟子入门常服",
		"effect_desc": "气血上限 +2，调息额外回血 +2。",
	},
	{
		"id": "armor_songfeng_vest",
		"flag": "equip_armor_songfeng",
		"name": "松风软甲",
		"tag": "护身内甲",
		"rarity": "fine",
		"set_id": "set_songfeng",
		"stat_tags": ["血+6", "减伤+1"],
		"stats": {"hp": 6, "dr": 1},
		"unlock_desc": "晨课定桩、演武首胜、山脚松风布庄买得或修为达 6 可得",
		"effect_desc": "气血上限 +6，受击减伤 +1。",
	},
	{
		"id": "armor_herb_cloak",
		"flag": "equip_armor_herb",
		"name": "百草素袍",
		"tag": "药香护心",
		"rarity": "fine",
		"set_id": "set_herb",
		"stat_tags": ["血+8", "药效+20%", "调息+3"],
		"stats": {"hp": 8, "meditate_heal": 3},
		"unlock_desc": "药铺验货、辨药胜出、唐小棠情义达 40 或药铺支线可得",
		"effect_desc": "气血上限 +8，战场服药效提升 +20%，调息回血 +3。",
	},
	{
		"id": "armor_xuan_mail",
		"flag": "equip_armor_xuan",
		"name": "玄铁护心甲",
		"tag": "沉甲固守",
		"rarity": "superior",
		"set_id": "set_iron",
		"stat_tags": ["血+10", "减伤+2", "开战护体"],
		"stats": {"hp": 10, "dr": 2},
		"unlock_desc": "炼剑胜出、工坊打造玄铁重剑、渡口结案或剑术达 12 可得",
		"effect_desc": "气血上限 +10，受击减伤 +2，入阵初立 1 回合「护体」！",
	},
	{
		"id": "armor_silk_robe",
		"flag": "equip_armor_silk",
		"name": "锦江云袍",
		"tag": "轻步云锦",
		"rarity": "superior",
		"set_id": "set_cities",
		"stat_tags": ["血+8", "步数+1", "侧背袭+10%"],
		"stats": {"hp": 8, "move": 1, "backstab_pct": 10},
		"unlock_desc": "成都蜀锦绣庄买得、双城试剑或收得双城印记可得",
		"effect_desc": "气血上限 +8，战棋步数 +1 格，侧背袭伤害 +10%。",
	},
	{
		"id": "armor_wentian_mantle",
		"flag": "equip_armor_wentian",
		"name": "归真道袍",
		"tag": "剑坛传衣",
		"rarity": "legendary",
		"set_id": "set_wentian",
		"story_only": true,
		"stat_tags": ["血+14", "减伤+2", "回气+5", "护体2"],
		"stats": {"hp": 14, "dr": 2, "turn_qi": 5},
		"unlock_desc": "【偶遇故事】茶市旧摊偶遇蜀山归真云纹残袍；或通关问天剑坛 / 《两盏茶》可得",
		"effect_desc": "气血上限 +14，减伤 +2，每回合回气 +5，入阵护体 2 回合！",
	},
	{
		"id": "armor_ice_silk",
		"flag": "equip_armor_ice_silk",
		"name": "冰蚕云丝衣",
		"tag": "药谷旧匣",
		"rarity": "legendary",
		"set_id": "set_taixu",
		"story_only": true,
		"stat_tags": ["血+12", "减伤+2", "回气+4", "药效+25%"],
		"stats": {"hp": 12, "dr": 2, "turn_qi": 4},
		"unlock_desc": "【偶遇故事】药谷晨雾雨歇后，青苔石板下似封存着老药王旧松木匣……",
		"effect_desc": "气血上限 +12，受击减伤 +2，每回合回气 +4，战场服药效 +25%；战中特技「寒蚕反震」受近战反伤致内伤！",
	},
	{
		"id": "armor_shujin_cloud",
		"flag": "equip_armor_shujin_cloud",
		"name": "蜀锦云织袍",
		"tag": "锦官古织",
		"rarity": "legendary",
		"set_id": "set_cities",
		"story_only": true,
		"stat_tags": ["血+12", "步数+1", "侧背袭+16%", "减伤+1"],
		"stats": {"hp": 12, "move": 1, "backstab_pct": 16, "dr": 1},
		"unlock_desc": "【成都偶遇】蜀锦古织坊故事偶得（非市集可买）",
		"effect_desc": "气血 +12，步数 +1 格，侧背袭 +16%，减伤 +1；战中特技「云锦轻身」走位回气 +6！",
	},
]

const CHARMS: Array[Dictionary] = [
	{
		"id": "charm_bamboo",
		"flag": "",
		"name": "听雨竹牌",
		"tag": "弟子腰牌",
		"rarity": "common",
		"set_id": "set_songfeng",
		"stat_tags": ["回气+4"],
		"stats": {"turn_qi": 4},
		"unlock_desc": "听雨廊弟子随身腰牌",
		"effect_desc": "每回合自然恢复真气 +4。",
	},
	{
		"id": "charm_herb_sachet",
		"flag": "equip_charm_herb",
		"name": "安和香囊",
		"tag": "百草灵囊",
		"rarity": "fine",
		"set_id": "set_herb",
		"stat_tags": ["血+6", "药效+35%"],
		"stats": {"hp": 6},
		"unlock_desc": "药铺帮苏阿禾验货或随唐小棠习得药理可得",
		"effect_desc": "气血上限 +6，战场服药回血与回气效果提升 +35%！",
	},
	{
		"id": "charm_scroll_note",
		"flag": "equip_charm_scroll",
		"name": "书铺残卷旧笺",
		"tag": "识势残页",
		"rarity": "fine",
		"set_id": "set_cities",
		"stat_tags": ["初真气+15", "侧背袭+10%"],
		"stats": {"start_qi": 15, "backstab_pct": 10},
		"unlock_desc": "柳记书铺校记、同顾云舟对册或归还河畔遗签可得",
		"effect_desc": "入阵初始真气 +15，侧袭与背袭额外 +10% 伤害。",
	},
	{
		"id": "charm_forged_ink",
		"flag": "equip_charm_calligraphy",
		"name": "青松剑意笺",
		"tag": "亲手题墨",
		"rarity": "superior",
		"set_id": "set_iron",
		"stat_tags": ["初真气+18", "侧背袭+12%"],
		"stats": {"start_qi": 18, "backstab_pct": 12},
		"unlock_desc": "书画技艺胜出亲手题笺可得",
		"effect_desc": "入阵初始真气 +18，侧背袭伤害 +12%；书画精通再 +1 感悟！",
	},
	{
		"id": "charm_longjing_jade",
		"flag": "equip_charm_longjing",
		"name": "龙井茶佩",
		"tag": "西湖约信",
		"rarity": "superior",
		"set_id": "set_cities",
		"stat_tags": ["初真气+20", "调息+4血", "耗气-5"],
		"stats": {"start_qi": 20, "meditate_heal": 4},
		"unlock_desc": "赢下杭州「西湖试剑」或收录杭州行旅见闻可得",
		"effect_desc": "初始真气 +20，调息回血 +4，轻灵剑式耗气再 -5。",
	},
	{
		"id": "charm_wentian_seal",
		"flag": "equip_charm_wentian",
		"name": "问天剑印",
		"tag": "玄坛古印",
		"rarity": "legendary",
		"set_id": "set_wentian",
		"story_only": true,
		"stat_tags": ["初真气+20", "返气+8", "绝学+15%"],
		"stats": {"start_qi": 20},
		"unlock_desc": "【偶遇故事】听雨廊夜灯下可寻檐角旧匾铜印匣；或通关问天剑坛 / 《两盏茶》可得",
		"effect_desc": "初始真气 +20，每回合首招返气 +8，绝学与剑阵伤害 +15%！",
	},
	{
		"id": "charm_taixu_mirror",
		"flag": "equip_charm_taixu_mirror",
		"name": "太虚古镜",
		"tag": "残局赠宝",
		"rarity": "legendary",
		"set_id": "set_taixu",
		"story_only": true,
		"stat_tags": ["初真气+22", "间隔-1", "返气+8"],
		"stats": {"start_qi": 22},
		"unlock_desc": "【偶遇故事】竹亭细雨中常有隐居棋客摆下残局，破局者可得先师古镜……",
		"effect_desc": "入阵初真气 +22，全剑招间隔 -1 回合，每回合首招返气 +8；战中特技「太虚镜鸣」开战流光 +12 气护体！",
	},
	{
		"id": "charm_hupao_spring",
		"flag": "equip_charm_hupao_spring",
		"name": "虎跑灵泉佩",
		"tag": "清泉论剑",
		"rarity": "legendary",
		"set_id": "set_cities",
		"story_only": true,
		"stat_tags": ["血+8", "回气+6", "调息+6血"],
		"stats": {"hp": 8, "turn_qi": 6, "meditate_heal": 6},
		"unlock_desc": "【杭州偶遇】虎跑泉边论剑故事偶得（非市集可买）",
		"effect_desc": "气血 +8，每回合回气 +6，调息回血 +6，药效 +20%；战中特技「灵泉润脉」每回合自回血 +2！",
	},
	{
		"id": "charm_chuxi_calamus",
		"flag": "equip_charm_chuxi_calamus",
		"name": "菖蒲香囊",
		"tag": "楚汐手织",
		"rarity": "superior",
		"set_id": "set_cities",
		"story_only": true,
		"stat_tags": ["初真气+18", "调息+4血"],
		"stats": {"start_qi": 18, "meditate_heal": 4},
		"unlock_desc": "杭州林楚汐羁绊第1幕「伞下同舟」可得",
		"effect_desc": "西湖草木清香萦绕：初始真气 +18，调息回血 +4，抚平躁动剑气。",
	},
	{
		"id": "charm_hongying_token",
		"flag": "equip_charm_hongying_token",
		"name": "赤卫玄铁令",
		"tag": "古蜀密令",
		"rarity": "superior",
		"set_id": "set_cities",
		"story_only": true,
		"stat_tags": ["攻+3", "侧背袭+14%"],
		"stats": {"power": 3, "backstab_pct": 14},
		"unlock_desc": "成都祝红缨羁绊第2幕「烈火微寒」可得",
		"effect_desc": "刻有古蜀图腾的青铜玄铁令：攻击 +3，侧背袭伤害 +14%。",
	},
	{
		"id": "charm_jianxin_gourd",
		"flag": "equip_charm_jianxin_gourd",
		"name": "剑心酒葫芦",
		"tag": "宗师传承",
		"rarity": "legendary",
		"set_id": "set_wentian",
		"story_only": true,
		"stat_tags": ["血+6", "初真气+24", "回气+6"],
		"stats": {"hp": 6, "start_qi": 24, "turn_qi": 6},
		"unlock_desc": "开启二周目传承，或连胜「飞瀑洗剑潭」与「曲院风荷」宗师试剑可得",
		"effect_desc": "酒暖剑心：气血 +6，初真气 +24，每回合回气 +6；战中特技「剑心酒暖」首回合再充 +10 真气！",
	},
]

const RELIC_PASSIVES: Dictionary = {
	"sword_autumn_star": {"id": "sword_autumn_star", "name": "寒星追锋", "short": "寒星", "color_hex": "#7ae6ff", "desc": "侧背袭命中存活敌手时，每回合自动追出 40% 寒星剑气并附「破绽 1」"},
	"armor_ice_silk": {"id": "armor_ice_silk", "name": "寒蚕反震", "short": "寒蚕", "color_hex": "#8ef2ff", "desc": "受敌近战命中时反震 3 伤并致敌「内伤 2」"},
	"charm_taixu_mirror": {"id": "charm_taixu_mirror", "name": "太虚镜鸣", "short": "镜鸣", "color_hex": "#d4b2ff", "desc": "开战首回合自动流光回气 +12 并启初阵「护体 1」"},
	"sword_wentian_old": {"id": "sword_wentian_old", "name": "问天剑鸣", "short": "问天", "color_hex": "#ffd970", "desc": "绝学、剑阵与流派技额外削去 1 层剑罡并追加 +4 伤"},
	"armor_wentian_mantle": {"id": "armor_wentian_mantle", "name": "归真护脉", "short": "归真", "color_hex": "#80f0c8", "desc": "每战首次半血以下自动回血 +6 并续「护体 2」"},
	"charm_wentian_seal": {"id": "charm_wentian_seal", "name": "古印引气", "short": "古印", "color_hex": "#ffb86b", "desc": "江砚秋击倒敌手时全队回复 +15 真气"},
	"sword_xihu_plum": {"id": "sword_xihu_plum", "name": "暗香剑意", "short": "暗香", "color_hex": "#ff9ec4", "desc": "直线穿刺或扇面招式命中时附「失明 1」"},
	"armor_shujin_cloud": {"id": "armor_shujin_cloud", "name": "云锦轻身", "short": "云锦", "color_hex": "#7ae6c4", "desc": "每回合走位落步自动回复 +6 真气"},
	"charm_hupao_spring": {"id": "charm_hupao_spring", "name": "灵泉润脉", "short": "灵泉", "color_hex": "#6be0ff", "desc": "每回合开始自动润脉回血 +2"},
	"charm_jianxin_gourd": {"id": "charm_jianxin_gourd", "name": "剑心酒暖", "short": "酒暖", "color_hex": "#ffd37a", "desc": "开战首回合酒气冲脉额外 +10 真气"},
}

const COMPANION_RELICS: Dictionary = {
	"tinglan": {
		"id": "comp_relic_tinglan",
		"flag": "comp_relic_tinglan_unlocked",
		"name": "寒江映雪剑",
		"passive_name": "霜华破绽",
		"color_hex": "#8ce8ff",
		"hp": 6,
		"power": 2,
		"skill_mult": 0.15,
		"heal_bonus": 0,
		"unlock_desc": "听岚情义达 40、完成《听岚心结》或听岚相约解锁",
		"effect_desc": "气血 +6 · 攻击 +2 · 招式威力 +15% · 霜雪穿刺与截风断脉附「破绽 1」",
	},
	"xiaotang": {
		"id": "comp_relic_xiaotang",
		"flag": "comp_relic_xiaotang_unlocked",
		"name": "百草青囊针匣",
		"passive_name": "灵草润气",
		"color_hex": "#5ee8a8",
		"hp": 5,
		"power": 2,
		"skill_mult": 0.10,
		"heal_bonus": 3,
		"unlock_desc": "小棠情义达 40、完成《山泉七药》或小棠相约解锁",
		"effect_desc": "气血 +5 · 攻击 +2 · 青囊回春回血 +3 · 每次出招全队回气 +8",
	},
	"yunzhou": {
		"id": "comp_relic_yunzhou",
		"flag": "comp_relic_yunzhou_unlocked",
		"name": "松烟玄机笔",
		"passive_name": "点墨破罡",
		"color_hex": "#7cb2ff",
		"hp": 5,
		"power": 2,
		"skill_mult": 0.15,
		"heal_bonus": 0,
		"unlock_desc": "云舟情义达 40、完成《古碑剑意》或云舟相约解锁",
		"effect_desc": "气血 +5 · 攻击 +2 · 招式威力 +15% · 破势与墨阵额外碎盾 1 层并返气 +10",
	},
	"chuxi": {
		"id": "comp_relic_chuxi",
		"flag": "heroine_chuxi_3_done",
		"name": "清澜碧荷伞骨",
		"passive_name": "音律护阵",
		"color_hex": "#58d8c2",
		"hp": 5,
		"power": 2,
		"skill_mult": 0.15,
		"heal_bonus": 2,
		"unlock_desc": "楚汐好感达 40 或完成杭州第 3 幕《清澜破晓》解锁",
		"effect_desc": "气血 +5 · 攻击 +2 · 招式威力 +15% · 孤山飞花/烟雨归荷额外护盾并回气 +10",
	},
	"hongying": {
		"id": "comp_relic_hongying",
		"flag": "heroine_hongying_3_done",
		"name": "赤卫古蜀玄铁令",
		"passive_name": "烈焰破阵",
		"color_hex": "#f4be42",
		"hp": 6,
		"power": 3,
		"skill_mult": 0.15,
		"heal_bonus": 0,
		"unlock_desc": "红缨好感达 40 或完成成都第 3 幕《银杏血战》解锁",
		"effect_desc": "气血 +6 · 攻击 +3 · 招式威力 +15% · 破阵穿刺/炽凰裂阵无视部分护盾并附「破绽」",
	},
}

const COMPANIONS: Array[Dictionary] = [
	{
		"id": "tinglan",
		"flag": "",
		"name": "沈听岚 · 寒霜护阵",
		"unit_name": "沈听岚",
		"hp": 24,
		"reach": 1,
		"unlock_desc": "初始同行师姐",
		"effect_desc": "冰剑近身护阵，精于霜雪穿刺、冰心回风与截风断脉。",
	},
	{
		"id": "xiaotang",
		"flag": "companion_xiaotang",
		"name": "唐小棠 · 百草药师",
		"unit_name": "唐小棠",
		"hp": 22,
		"reach": 2,
		"unlock_desc": "山门结识唐小棠、习得药理或完成送药解锁",
		"effect_desc": "二格银针远程牵制，独门「青囊回春」双人回血护盾与「百草雾阵」群伤。",
	},
	{
		"id": "yunzhou",
		"flag": "companion_yunzhou",
		"name": "顾云舟 · 玄机书生",
		"unit_name": "顾云舟",
		"hp": 23,
		"reach": 2,
		"unlock_desc": "山门结识顾云舟、习得对册或柳记研读解锁",
		"effect_desc": "二格判笔点穴破招，独门「推演生门」碎盾震退与「墨阵封门」远程十字阵。",
	},
	{
		"id": "chuxi",
		"flag": "companion_chuxi",
		"name": "林楚汐 · 清风荷影",
		"unit_name": "林楚汐",
		"hp": 23,
		"reach": 2,
		"unlock_desc": "踏入杭州府或于西湖断桥开启「伞下同舟」解锁",
		"effect_desc": "可切换「清风折扇」与「碧荷油纸伞」双兵流派，兼顾控场震退、断招护盾与友方回气。",
	},
	{
		"id": "hongying",
		"flag": "companion_hongying",
		"name": "祝红缨 · 赤卫烈锋",
		"unit_name": "祝红缨",
		"hp": 25,
		"reach": 1,
		"unlock_desc": "踏入成都府或于锦里醉仙居开启「痛饮狂歌」解锁",
		"effect_desc": "可切换「双股短刀 × 红缨长枪」与「纯双刀变式」，擅直线破防穿刺与赤焰裂阵群伤。",
	},
]

const NGPLUS_SPECIAL_COMPANIONS: Array[Dictionary] = [
	{
		"id": "ally_xiaozhige",
		"flag": "ngplus_villain_allies_unlocked",
		"name": "萧止戈 · 无锋重剑",
		"unit_name": "萧止戈",
		"hp": 34,
		"reach": 1,
		"unlock_desc": "二周目传承或胜出天衡绝顶/雁门北关终章后解锁（自由试武全开）",
		"effect_desc": "特权助战同伴：百斤无锋重剑震退敌阵并附加「卸兵」，开战稳守前排压制。",
	},
	{
		"id": "ally_moxiaosheng",
		"flag": "ngplus_villain_allies_unlocked",
		"name": "莫笑生 · 残戏傀儡丝",
		"unit_name": "莫笑生",
		"hp": 28,
		"reach": 2,
		"unlock_desc": "二周目传承或胜出天衡绝顶/雁门北关终章后解锁（自由试武全开）",
		"effect_desc": "特权助战同伴：绯丝牵引破招断势，擅侧背突刺与青城幻相全阵压制。",
	},
	{
		"id": "ally_situ_qingmo",
		"flag": "companion_ally_situ_qingmo",
		"name": "司徒清墨 · 藏经墨阵",
		"unit_name": "司徒清墨",
		"hp": 25,
		"reach": 2,
		"unlock_desc": "胜出「藏经松阁 · 墨剑论经」或二周目传承解锁（自由试武全开）",
		"effect_desc": "名宿助战同伴：判笔墨阵二格控场，擅破蓄封招与全队回气。",
	},
	{
		"id": "ally_canglan_ke",
		"flag": "companion_ally_canglan_ke",
		"name": "苍澜客 · 沧浪阔刀",
		"unit_name": "苍澜客",
		"hp": 27,
		"reach": 1,
		"unlock_desc": "胜出「飞瀑洗剑潭」或二周目传承解锁（自由试武全开）",
		"effect_desc": "名宿助战同伴：阔刀怒涛重斩震退破盾，擅借湿石地形强推敌军。",
	},
	{
		"id": "ally_hua_qianluo",
		"flag": "companion_ally_hua_qianluo",
		"name": "花千络 · 蜀锦飞针",
		"unit_name": "花千络",
		"hp": 23,
		"reach": 2,
		"unlock_desc": "胜出成都「蜀锦织坊」或二周目传承解锁（自由试武全开）",
		"effect_desc": "名宿助战同伴：金梭朱丝二格穿刺破防，擅绕背点穴与连环飞针。",
	},
	{
		"id": "ally_shen_qiushui",
		"flag": "companion_ally_shen_qiushui",
		"name": "沈秋水 · 丹枫名剑",
		"unit_name": "沈秋水",
		"hp": 25,
		"reach": 1,
		"unlock_desc": "胜出杭州「花港观鱼」或二周目传承解锁（自由试武全开）",
		"effect_desc": "名宿助战同伴：枫影细剑迅疾游走，擅侧袭碎盾与护身回气。",
	},
	{
		"id": "ally_li_cangya",
		"flag": "companion_ally_li_cangya",
		"name": "厉苍崖 · 剑冢重锋",
		"unit_name": "厉苍崖",
		"hp": 28,
		"reach": 1,
		"unlock_desc": "胜出「剑陵断崖」或二周目传承解锁（自由试武全开）",
		"effect_desc": "名宿助战同伴：古剑重斩撼山破甲，擅震碎重盾与大范围剑气横扫。",
	},
]


static func all_companions_for(state: Dictionary, free_practice := false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Dictionary in COMPANIONS:
		out.append(c)
	for sc: Dictionary in NGPLUS_SPECIAL_COMPANIONS:
		if free_practice or is_companion_unlocked(str(sc.get("id", "")), state, false):
			out.append(sc)
	return out

const ELIXIRS: Array[Dictionary] = [
	{
		"id": "elixir_heal_dew",
		"hk": "7",
		"name": "回春草露",
		"unlock_desc": "初始携 1 份；药铺验货或习得药理后每战携 2 份",
		"effect_desc": "战场按 [7] 立即恢复 12 点气血（携香囊 +16），不耗出招回合；自动推演低血时自动饮用。",
	},
	{
		"id": "elixir_qi_dew",
		"hk": "8",
		"name": "清心养气露",
		"unlock_desc": "集镇茶摊搭话、药铺验货、晨课或习得药理解锁（每战 1 份，双达成 2 份）",
		"effect_desc": "战场按 [8] 立即充盈 +45 真气（携香囊 +60），当回合可立发绝招！",
	},
	{
		"id": "elixir_surge_powder",
		"hk": "9",
		"name": "惊鸿破障散",
		"unlock_desc": "习得唐小棠药理、完成石桥护药或见余观涛师叔解锁（每战 1 份）",
		"effect_desc": "战场按 [9] 使本回合招式伤害 +35% 且移动力 +1 格！",
	},
]

const MARTIAL_SLOTS: Array[Dictionary] = [
	{
		"id": "songfeng_pierce",
		"flag": "loadout_songfeng",
		"school": "剑法",
		"label": "松风穿云",
		"qi": 20,
		"cd": 0,
		"range": 2,
		"shape": "line2",
		"mult": 1.25,
		"form": "chuanyun_thrust",
		"unlock_desc": "入门第一式 · 初始习得",
		"desc": "20真气 · 直线两格贯刺，可隔位穿敌。",
	},
	{
		"id": "huilan_sweep",
		"flag": "loadout_huilan",
		"school": "剑法",
		"label": "回澜横扫",
		"qi": 25,
		"cd": 0,
		"range": 1,
		"shape": "arc3",
		"push": 1,
		"mult": 1.18,
		"form": "huilan_sweep",
		"unlock_desc": "剑术达 4、听师父讲剑或完成基本功/后山练剑解锁",
		"desc": "25真气 · 前方三格扇面连斩并震退 1 格（撞墙/撞敌触发破背连锁）！",
	},
	{
		"id": "tiaoyue_break",
		"flag": "loadout_tiaoyue",
		"school": "剑法",
		"label": "挑月破势",
		"qi": 30,
		"cd": 2,
		"range": 1,
		"shape": "single_push",
		"mult": 1.38,
		"breaks": true,
		"form": "tiaoyue_rise",
		"unlock_desc": "剑术达 8、后山演剑或胜出任意一场演武/切磋解锁",
		"desc": "30真气/间隔2 · 挑剑震退 1 格，直接打断首领蓄势重招！",
	},
	{
		"id": "guiyuan_array",
		"flag": "loadout_guiyuan",
		"school": "剑法",
		"label": "归元剑诀",
		"qi": 45,
		"cd": 3,
		"range": 2,
		"shape": "cross",
		"mult": 1.45,
		"heal": 3,
		"form": "myriad_swords_return",
		"unlock_desc": "剑术 10 且修为 8（或剑术达 14 / 破木人阵 / 演武首胜）解锁",
		"desc": "45真气/间隔3 · 剑阵十字轰击目标并回血 3 点。",
	},
	{
		"id": "xieying_step",
		"flag": "loadout_xieying",
		"school": "剑法",
		"label": "斜影掠步",
		"qi": 20,
		"cd": 1,
		"range": 2,
		"shape": "blink_flank",
		"mult": 1.34,
		"form": "startled_swan_lunge",
		"unlock_desc": "习练轻功身法、理解达 4 或剑术达 7 解锁",
		"desc": "20真气/间隔1 · 射程 2 格瞬步跃至敌侧斩击，必定触发侧袭/背袭身位！",
	},
	{
		"id": "jinglei_thunder",
		"flag": "loadout_jinglei",
		"school": "剑法",
		"label": "九霄惊雷",
		"qi": 40,
		"cd": 2,
		"range": 3,
		"shape": "single",
		"mult": 1.68,
		"breaks": true,
		"form": "nine_heavens_thunder",
		"unlock_desc": "剑术达 12、山门见余观涛师叔或演武二胜解锁",
		"desc": "40真气/间隔2 · 射程 3 格远程落雷重击，可破蓄势并削去护罡！",
	},
	{
		"id": "taixu_ward",
		"flag": "loadout_taixu",
		"school": "剑法",
		"label": "太虚护体",
		"qi": 30,
		"cd": 2,
		"range": 1,
		"shape": "self_aura",
		"mult": 1.15,
		"heal": 5,
		"ward": true,
		"form": "dual_taiji_array",
		"unlock_desc": "修为达 6、晨课定桩或走完《两盏茶》解锁",
		"desc": "30真气/间隔2 · 双侠恢复 5 点气血并结护体剑盾，震伤周身邻格敌手！",
	},
	{
		"id": "blade_wave",
		"flag": "loadout_blade_wave",
		"school": "刀法",
		"label": "断水斩浪刀",
		"qi": 25,
		"cd": 1,
		"range": 1,
		"shape": "arc3",
		"mult": 1.42,
		"inflict": {"inner": 2},
		"form": "huilan_sweep",
		"unlock_desc": "赢下成都「锦江试锋」或剑术达 18 解锁",
		"desc": "【跨派刀法】25真气 · 前方三格连斩并附「内伤2」减敌攻击！",
	},
	{
		"id": "palm_soft",
		"flag": "loadout_palm_soft",
		"school": "拳掌",
		"label": "青城云掌",
		"qi": 20,
		"cd": 1,
		"range": 1,
		"shape": "single_push",
		"mult": 1.28,
		"breaks": true,
		"inflict": {"flaw": 2},
		"form": "tiaoyue_rise",
		"unlock_desc": "修为达 15 或点茶初试胜出解锁",
		"desc": "【跨派拳掌】20真气 · 震退并打断蓄势，附「破绽2」增后续伤害！",
	},
	{
		"id": "fan_ink",
		"flag": "loadout_fan_ink",
		"school": "扇法",
		"label": "墨竹点穴扇",
		"qi": 25,
		"cd": 1,
		"range": 2,
		"shape": "line2",
		"mult": 1.32,
		"inflict": {"blind": 2},
		"form": "chuanyun_thrust",
		"unlock_desc": "赢下杭州「西湖试剑」、理解达 15 或完成顾云舟贴身对棋解锁",
		"desc": "【跨派扇法】25真气 · 二格点穴直线穿刺并附「失明2」令敌伤害减半！",
	},
]

# Sandbox flags & stats for Title-Screen / Free-Practice customization
static var _sandbox_flags: Dictionary = {}
static var _sandbox_stats: Dictionary = {}

const STAT_BOUNDS := {
	"energy": [0, 100, 100],
	"cultivation": [0, 100, 0],
	"understanding": [0, 100, 0],
	"sword": [0, 100, 0],
	"mood": [0, 100, 60],
	"silver": [0, 9999, 120],
	"affinity_tinglan": [0, 100, 20],
	"affinity_xiaotang": [0, 100, 20],
	"affinity_yunzhou": [0, 100, 20],
	"affinity_chuxi": [0, 100, 0],
	"affinity_hongying": [0, 100, 0],
}

const COMBO_SKILLS := {
	"tinglan": {
		"id": "combo_tinglan_frost",
		"label": "★霜剑同心",
		"qi": 40,
		"cd": 3,
		"range": 2,
		"shape": "cross",
		"mult": 1.70,
		"inflict": {"flaw": 1},
		"form": "dual_taiji_array",
		"desc": "【双侠合击】40真气/间隔3 · 与听岚相邻可发，十字霜剑轰落并施加「破绽」！",
	},
	"xiaotang": {
		"id": "combo_xiaotang_elixir",
		"label": "★剑药合璧",
		"qi": 40,
		"cd": 3,
		"range": 1,
		"shape": "self_aura",
		"mult": 1.15,
		"heal": 8,
		"ward": true,
		"inflict": {"poison": 2},
		"form": "dual_taiji_array",
		"desc": "【双侠合击】40真气/间隔3 · 与小棠相邻可发，全队回血+8并使周身敌人「麻痹」！",
	},
	"yunzhou": {
		"id": "combo_yunzhou_ink",
		"label": "★太极墨阵",
		"qi": 40,
		"cd": 3,
		"range": 3,
		"shape": "cross",
		"mult": 1.60,
		"breaks": true,
		"inflict": {"blind": 1},
		"form": "nine_heavens_thunder",
		"desc": "【双侠合击】40真气/间隔3 · 与云舟相邻可发，射程3格十字墨阵破招并致「失明」！",
	},
	"chuxi": {
		"id": "combo_chuxi_lotus",
		"label": "★天心伞剑阵",
		"qi": 40,
		"cd": 3,
		"range": 2,
		"shape": "cross",
		"mult": 1.65,
		"heal": 5,
		"ward": true,
		"breaks": true,
		"form": "dual_taiji_array",
		"desc": "【双侠合击】40真气/间隔3 · 与楚汐相邻可发，清涟荷影伞剑并起，护盾回血+5、破招并震伤敌阵！",
	},
	"hongying": {
		"id": "combo_hongying_phoenix",
		"label": "★炽凰双刃破",
		"qi": 40,
		"cd": 3,
		"range": 2,
		"shape": "arc3",
		"mult": 1.75,
		"breaks": true,
		"shatter_shield": true,
		"inflict": {"flaw": 1},
		"form": "tianren_finisher",
		"desc": "【双侠合击】40真气/间隔3 · 与红缨相邻可发，赤焰银杏扫清三格敌军并碎盾破招！",
	},
	"ally_xiaozhige": {
		"id": "combo_xiaozhige_bastion",
		"label": "★玄铁破军斩",
		"qi": 40,
		"cd": 3,
		"range": 2,
		"shape": "cross",
		"mult": 1.72,
		"breaks": true,
		"shatter_shield": true,
		"ward": true,
		"form": "tianren_finisher",
		"desc": "【双侠合击】40真气/间隔3 · 与萧止戈相邻可发，重剑合璧碎盾破蓄并护体！",
	},
	"ally_moxiaosheng": {
		"id": "combo_moxiaosheng_veil",
		"label": "★无影诡扇阵",
		"qi": 40,
		"cd": 3,
		"range": 2,
		"shape": "ring2",
		"mult": 1.66,
		"breaks": true,
		"inflict": {"blind": 1, "flaw": 1},
		"form": "nine_heavens_thunder",
		"desc": "【双侠合击】40真气/间隔3 · 与莫笑生相邻可发，红丝幻相笼罩敌阵致盲留破绽！",
	},
	"ally_situ_qingmo": {
		"id": "combo_situ_ink_seal",
		"label": "★墨简封天阵",
		"qi": 40,
		"cd": 3,
		"range": 3,
		"shape": "cross",
		"mult": 1.64,
		"breaks": true,
		"inflict": {"inner": 2},
		"form": "nine_heavens_thunder",
		"desc": "【双侠合击】40真气/间隔3 · 与司徒清墨相邻可发，三格墨简十字封招致内伤！",
	},
	"ally_canglan_ke": {
		"id": "combo_canglan_surge",
		"label": "★三峡叠浪斩",
		"qi": 40,
		"cd": 3,
		"range": 2,
		"shape": "arc3",
		"mult": 1.74,
		"push": 2,
		"shatter_shield": true,
		"form": "tianren_finisher",
		"desc": "【双侠合击】40真气/间隔3 · 与苍澜客相邻可发，怒涛刀势震退两格并碎盾！",
	},
	"ally_hua_qianluo": {
		"id": "combo_hua_silk_shuttle",
		"label": "★朱丝金梭阵",
		"qi": 40,
		"cd": 3,
		"range": 3,
		"shape": "pierce2",
		"mult": 1.68,
		"breaks": true,
		"inflict": {"flaw": 1, "blind": 1},
		"form": "dual_taiji_array",
		"desc": "【双侠合击】40真气/间隔3 · 与花千络相邻可发，金梭穿刺破绽致盲！",
	},
	"ally_shen_qiushui": {
		"id": "combo_shen_maple_wave",
		"label": "★丹枫惊澜剑",
		"qi": 40,
		"cd": 3,
		"range": 2,
		"shape": "cross",
		"mult": 1.68,
		"heal": 4,
		"ward": true,
		"inflict": {"flaw": 1},
		"form": "dual_taiji_array",
		"desc": "【双侠合击】40真气/间隔3 · 与沈秋水相邻可发，枫影十字连斩并护体回血！",
	},
	"ally_li_cangya": {
		"id": "combo_li_cliff_blades",
		"label": "★断崖万剑鸣",
		"qi": 40,
		"cd": 3,
		"range": 2,
		"shape": "ring2",
		"mult": 1.78,
		"breaks": true,
		"shatter_shield": true,
		"inflict": {"flaw": 1},
		"form": "tianren_finisher",
		"desc": "【双侠合击】40真气/间隔3 · 与厉苍崖相邻可发，断崖剑气横扫碎盾破势！",
	},
}

const WEAPON_INSCRIPTIONS: Array[Dictionary] = [
	{
		"id": "insc_pojun",
		"name": "破阵印",
		"city": "chengdu",
		"city_name": "成都 · 锦官铁坊",
		"price": 65,
		"flag": "insc_pojun_forged",
		"effect_desc": "破蓄与破盾威力 +25% · 额外碎盾 +1 · 攻击 +1",
	},
	{
		"id": "insc_xingyun",
		"name": "行云印",
		"city": "chengdu",
		"city_name": "成都 · 锦官铁坊",
		"price": 60,
		"flag": "insc_xingyun_forged",
		"effect_desc": "战棋步数 +1 格 · 轻剑耗气 -5 · 侧背袭 +12%",
	},
	{
		"id": "insc_qingxin",
		"name": "清心印",
		"city": "hangzhou",
		"city_name": "杭州 · 临安精工肆",
		"price": 65,
		"flag": "insc_qingxin_forged",
		"effect_desc": "每回合回气 +6 · 首招返气 +8 · 调息回血 +4",
	},
	{
		"id": "insc_leiting",
		"name": "惊雷印",
		"city": "hangzhou",
		"city_name": "杭州 · 临安精工肆",
		"price": 80,
		"flag": "insc_leiting_forged",
		"effect_desc": "全剑招攻击 +2 · 合击与绝招威力 +18%",
	},
]

const BOND_OATH_SCENES: Dictionary = {
	"tinglan": {
		"scene_id": "story_bond_tinglan_oath",
		"flag": "bond_oath_tinglan_done",
		"awaken_label": "★霜剑破霄",
		"awaken_desc": "【二阶觉醒合击】35真气/间隔3 · 与听岚相邻可发，十字霜剑碎盾并施加「破绽」！",
	},
	"xiaotang": {
		"scene_id": "story_bond_xiaotang_oath",
		"flag": "bond_oath_xiaotang_done",
		"awaken_label": "★青囊回春阵",
		"awaken_desc": "【二阶觉醒合击】35真气/间隔3 · 与小棠相邻可发，全队回血+14护体并麻痹周身敌人！",
	},
	"yunzhou": {
		"scene_id": "story_bond_yunzhou_oath",
		"flag": "bond_oath_yunzhou_done",
		"awaken_label": "★万墨镇玄阵",
		"awaken_desc": "【二阶觉醒合击】35真气/间隔3 · 与云舟相邻可发，3格十字碎盾破招并致「失明」！",
	},
}


static func inscription_meta(insc_id: String) -> Dictionary:
	for it: Dictionary in WEAPON_INSCRIPTIONS:
		if str(it.get("id", "")) == insc_id:
			return it
	return {}


static func is_inscription_unlocked(insc_id: String, flags: Dictionary, free_practice: bool) -> bool:
	var meta := inscription_meta(insc_id)
	if meta.is_empty():
		return false
	var fkey := str(meta.get("flag", ""))
	if bool(flags.get(fkey, false)):
		return true
	if not free_practice and bool(flags.get("ngplus_inherited", false)) and bool(get_sandbox_flags().get(fkey, false)):
		return true
	return false


static func active_inscription_id(flags: Dictionary) -> String:
	var direct := str(flags.get("active_weapon_inscription", ""))
	if not direct.is_empty():
		return direct
	if bool(flags.get("ngplus_inherited", false)):
		return str(get_sandbox_flags().get("active_weapon_inscription", ""))
	return ""


static func forge_inscription(insc_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	var meta := inscription_meta(insc_id)
	if meta.is_empty():
		return {"ok": false, "message": "未见此兵刃剑印。"}
	var flags: Dictionary = get_sandbox_flags() if (free_practice or state.is_empty()) else (state.get("flags", {}) as Dictionary)
	var fkey := str(meta.get("flag", ""))
	if bool(flags.get(fkey, false)):
		flags["active_weapon_inscription"] = insc_id
		return {"ok": true, "message": "「%s」早已炼入剑脊，已为你佩上！" % str(meta["name"])}
	var price := int(meta.get("price", 60))
	var silver := get_stat(state, "silver", free_practice)
	if silver < price:
		return {"ok": false, "message": "钱文不足（炼锋需 %d 文，身上 %d 文）。" % [price, silver]}
	add_stat(state, "silver", -price, free_practice)
	flags[fkey] = true
	flags["active_weapon_inscription"] = insc_id
	return {"ok": true, "message": "★ 名匠炼锋完成！兵刃刻成「%s」：%s" % [str(meta["name"]), str(meta["effect_desc"])]}


static func equip_inscription(insc_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	var flags: Dictionary = get_sandbox_flags() if (free_practice or state.is_empty()) else (state.get("flags", {}) as Dictionary)
	if insc_id.is_empty():
		flags["active_weapon_inscription"] = ""
		return {"ok": true, "message": "已收起兵刃剑印。"}
	var meta := inscription_meta(insc_id)
	if meta.is_empty():
		return {"ok": false, "message": "未知剑印。"}
	if not is_inscription_unlocked(insc_id, flags, free_practice):
		return {"ok": false, "message": "需先于「%s」行商铺面炼锋解锁「%s」。" % [str(meta["city_name"]), str(meta["name"])]}
	flags["active_weapon_inscription"] = insc_id
	return {"ok": true, "message": "已为随身名剑换上「%s」：%s" % [str(meta["name"]), str(meta["effect_desc"])]}


static func realm_label(v: int) -> String:
	if v >= 80:
		return "融会贯通"
	if v >= 50:
		return "登堂入室"
	if v >= 20:
		return "略有小成"
	return "初入门径"


static func gongti_passive(flags: Dictionary) -> Dictionary:
	var gid := active_gongti_id(flags)
	if gid != "gongti_qingsong":
		for g: Dictionary in GONGTIS:
			if str(g["id"]) == gid:
				return g.duplicate(true)
	if bool(flags.get("meridian_tianchong", false)):
		return {"id": "gongti_qingsong", "name": "归真通明功", "desc": "每回合首招返气10，半血以下剑招威力+25%"}
	if bool(flags.get("meridian_lingtai", false)):
		return {"id": "gongti_qingsong", "name": "明心识势诀", "desc": "侧背袭再+15%，剑招间隔-1回合"}
	if bool(flags.get("meridian_shenmen", false)):
		return {"id": "gongti_qingsong", "name": "惊雷贯刃劲", "desc": "全剑招攻击+2，穿云/破势伤害+15%"}
	if bool(flags.get("meridian_zhongting", false)):
		return {"id": "gongti_qingsong", "name": "松风归元功", "desc": "调息额外+10气+3血，受击减伤1点"}
	if bool(flags.get("meridian_guanyuan", false)):
		return {"id": "gongti_qingsong", "name": "流云活步诀", "desc": "战棋步数+1格，绕背穿插极快"}
	if bool(flags.get("meridian_qihai", false)):
		return {"id": "gongti_qingsong", "name": "听雨养气功", "desc": "入阵真气+20，每回合自然回气+5"}
	return {"id": "gongti_qingsong", "name": "无名吐纳", "desc": "师门基础呼吸之法，尚待点亮周天穴位"}


const GONGTIS: Array[Dictionary] = [
	{
		"id": "gongti_qingsong",
		"flag": "",
		"name": "青松归元功",
		"unlock_desc": "蜀山入门心法 · 初始自带",
		"effect_desc": "每回合回气 +6 · 受击减伤 +1 · 攻击 +1",
		"desc": "每回合回气+6、受击减伤1点、攻击+1",
	},
	{
		"id": "gongti_lianzhan",
		"flag": "gongti_lianzhan",
		"name": "疾风连斩诀",
		"unlock_desc": "后山练剑累计 2 次或破成都川蜀武林会可得",
		"effect_desc": "击倒敌手触发「连斩」：回气 +25 并立刻再次行动！（每回合至多 2 次）",
		"desc": "击倒敌手触发连斩：回气+25并立刻再动",
	},
	{
		"id": "gongti_fanji",
		"flag": "gongti_fanji",
		"name": "寒霜反击心法",
		"unlock_desc": "贯通「中庭」或沈听岚情义达 30 可得",
		"effect_desc": "受近战攻击额外减伤 20% 并以 60% 威力自动「反击」！",
		"desc": "受击减伤20%并自动「寒霜反击」",
	},
	{
		"id": "gongti_huayuan",
		"flag": "gongti_huayuan",
		"name": "苍玄化元神功",
		"unlock_desc": "贯通 2 处穴位或破杭州/问天剑坛可得",
		"effect_desc": "出招吸取 25% 气血与 +8 真气，且可触发「左右连击」补刀！",
		"desc": "出招吸血25%+8气，并触发左右连击",
	},
]


static func active_gongti_id(flags: Dictionary) -> String:
	if bool(flags.get("gongti_lianzhan", false)):
		return "gongti_lianzhan"
	if bool(flags.get("gongti_fanji", false)):
		return "gongti_fanji"
	if bool(flags.get("gongti_huayuan", false)):
		return "gongti_huayuan"
	return "gongti_qingsong"


static func is_gongti_unlocked(gid: String, state: Dictionary, free_practice: bool) -> bool:
	if free_practice or gid == "gongti_qingsong":
		return true
	var flags: Dictionary = state.get("flags", {})
	var counts: Dictionary = state.get("action_counts", {})
	match gid:
		"gongti_lianzhan":
			return int(counts.get("pine_wind", 0)) >= 2 or bool(flags.get("ch2_chengdu_won", false)) or bool(flags.get("formation_cleared", false)) or bool(flags.get("sq_drunk_elder_3_done", false))
		"gongti_fanji":
			return bool(flags.get("meridian_zhongting", false)) or get_stat(state, "affinity_tinglan", false) >= 30 or bool(flags.get("stroll_tinglan_rain_done", false)) or bool(flags.get("sq_tinglan_3_done", false))
		"gongti_huayuan":
			var lit := 0
			for m: Dictionary in MERIDIANS:
				if bool(flags.get(str(m["flag"]), false)):
					lit += 1
			return lit >= 2 or bool(flags.get("ch2_hangzhou_won", false)) or bool(flags.get("wentian_boss_won", false)) or bool(flags.get("sq_dual_blade_3_done", false))
	return false


static func select_gongti(flags: Dictionary, state: Dictionary, gid: String, free_practice: bool) -> Dictionary:
	if not is_gongti_unlocked(gid, state, free_practice):
		return {"ok": false, "message": "此套功体心法尚未参透解锁。"}
	for k: String in ["gongti_lianzhan", "gongti_fanji", "gongti_huayuan"]:
		flags[k] = (k == gid)
	var nm := "青松归元功"
	for g: Dictionary in GONGTIS:
		if str(g["id"]) == gid:
			nm = str(g["name"])
			break
	return {"ok": true, "message": "已运转「%s」心法周天。" % nm}


const SWORD_STYLES: Array[Dictionary] = [
	{
		"id": "style_songfeng",
		"flag": "",
		"name": "松风正剑",
		"short": "松风",
		"archetype": "稳守反击",
		"tactical_role": "【定位：护体稳阵 · 并肩硬接重刀】",
		"battle_tag": "松风正剑 · 稳守",
		"accent_hex": "#66e2b4",
		"banner_bg_hex": "#163b2f",
		"seal_text": "松风",
		"unlock_desc": "蜀山初授剑路 · 初始可用（剑术达 7 或修为达 6 领悟绝招）",
		"effect_desc": "受击减伤 +1 · 每合回气 +4 · 触发同门合璧或护翼时，助阵同门获护体且下一招耗气 -10 · 专精【松风守势】",
		"style_songfeng_duet_discount": true,
		"signature_skill": {
			"id": "sig_songfeng_guard",
			"hk": "F",
			"style_sig": true,
			"label": "★松风守势",
			"qi": 20,
			"cd": 2,
			"range": 1,
			"shape": "self_aura",
			"mult": 1.25,
			"heal": 4,
			"ward": true,
			"qi_refund_after": 15,
			"form": "dual_taiji_array",
			"accent_hex": "#66e2b4",
			"banner_bg_hex": "#163b2f",
			"desc": "【松风绝招】20真气/隔2 · 全队回血+4并结2回合护体，震伤邻格敌手且返气+15！",
		},
	},
	{
		"id": "style_tingyu",
		"flag": "month_style_tingyu_unlocked",
		"name": "听雨快剑",
		"short": "听雨",
		"archetype": "轻灵连击",
		"tactical_role": "【定位：+1步机动 · 瞬身切后断锁/猎弓】",
		"battle_tag": "听雨快剑 · 连击",
		"accent_hex": "#68d8ff",
		"banner_bg_hex": "#122b3d",
		"seal_text": "听雨",
		"unlock_desc": "习练「轻功身法」、理解 ≥ 8 或听岚月下研习可得",
		"effect_desc": "移动力 +1 · 侧背暴击 +18% · 避开敌方朱砂锁格令其落空时，凝寒霜残影回刺 3 伤并附湿缓 · 专精【听雨疾掠】",
		"style_tingyu_whiff_riposte": true,
		"signature_skill": {
			"id": "sig_tingyu_flurry",
			"hk": "F",
			"style_sig": true,
			"label": "★听雨疾掠",
			"qi": 25,
			"cd": 1,
			"range": 3,
			"shape": "blink_flank",
			"mult": 1.48,
			"inflict": {"flaw": 1},
			"form": "startled_swan_lunge",
			"accent_hex": "#68d8ff",
			"banner_bg_hex": "#122b3d",
			"desc": "【听雨绝招】25真气/隔1 · 3格瞬步绕背强袭，触发听雨追锋并附「破绽1」！",
		},
	},
	{
		"id": "style_cangya",
		"flag": "month_style_cangya_unlocked",
		"name": "苍崖重剑",
		"short": "苍崖",
		"archetype": "沉锋破甲",
		"tactical_role": "【定位：破甲碎罡 · 正面强断首领蓄势】",
		"battle_tag": "苍崖重剑 · 破甲",
		"accent_hex": "#ffb258",
		"banner_bg_hex": "#3d2212",
		"seal_text": "苍崖",
		"unlock_desc": "基本剑功达 8、山门余观涛点拨或赢下演武第一场可得",
		"effect_desc": "震退撞壁/撞碑/撞人时立返 +15 真气并激起 2 伤震岳余波 · 攻击削盾且附破绽 · 专精【苍崖断石】",
		"style_cangya_crash_rebound": true,
		"signature_skill": {
			"id": "sig_cangya_sunder",
			"hk": "F",
			"style_sig": true,
			"label": "★苍崖断石",
			"qi": 35,
			"cd": 2,
			"range": 2,
			"shape": "single_push",
			"mult": 1.72,
			"breaks": true,
			"shatter_shield": true,
			"inflict": {"inner": 2, "flaw": 1},
			"form": "tiaoyue_rise",
			"accent_hex": "#ffb258",
			"banner_bg_hex": "#3d2212",
			"desc": "【苍崖绝招】35真气/隔2 · 2格重锋震退并立碎护盾与蓄势，附「内伤2/破绽1」！",
		},
	},
]


static func active_style_id(flags: Dictionary) -> String:
	if bool(flags.get("equip_style_tingyu", false)):
		return "style_tingyu"
	if bool(flags.get("equip_style_cangya", false)):
		return "style_cangya"
	return "style_songfeng"


static func active_style_meta(flags: Dictionary) -> Dictionary:
	var sid := active_style_id(flags)
	for st: Dictionary in SWORD_STYLES:
		if str(st["id"]) == sid:
			return st
	return SWORD_STYLES[0]


static func is_style_unlocked(style_id: String, state: Dictionary, free_practice: bool) -> bool:
	if free_practice or style_id == "style_songfeng":
		return true
	var flags: Dictionary = get_sandbox_flags() if state.is_empty() else (state.get("flags", {}) as Dictionary)
	match style_id:
		"style_tingyu":
			return (
				bool(flags.get("month_style_tingyu_unlocked", false))
				or get_stat(state, "understanding", false) >= 8
				or bool(flags.get("stroll_tinglan_rain_done", false))
			)
		"style_cangya":
			return (
				bool(flags.get("month_style_cangya_unlocked", false))
				or get_stat(state, "sword", false) >= 10
				or bool(flags.get("uncle_guantao_met", false))
				or bool(flags.get("tourney_round_1_won", false))
			)
	return false


static func is_style_signature_unlocked(style_id: String, state: Dictionary, free_practice: bool) -> bool:
	if free_practice:
		return true
	var flags: Dictionary = get_sandbox_flags() if state.is_empty() else (state.get("flags", {}) as Dictionary)
	match style_id:
		"style_songfeng":
			return (
				get_stat(state, "sword", false) >= 7
				or get_stat(state, "cultivation", false) >= 6
				or bool(flags.get("tourney_round_1_won", false))
				or bool(flags.get("formation_cleared", false))
				or bool(flags.get("courtyard_human_won", false))
				or bool(flags.get("mentor_practice_finished", false))
			)
		"style_tingyu", "style_cangya":
			return is_style_unlocked(style_id, state, false)
	return false


static func select_style(flags: Dictionary, state: Dictionary, style_id: String, free_practice: bool) -> Dictionary:
	if not is_style_unlocked(style_id, state, free_practice):
		return {"ok": false, "message": "该套剑法套路尚未参透解锁。"}
	if flags.has("equip_style_tingyu") or free_practice:
		flags["equip_style_tingyu"] = (style_id == "style_tingyu")
	if flags.has("equip_style_cangya") or free_practice:
		flags["equip_style_cangya"] = (style_id == "style_cangya")
	var nm := "松风正剑"
	for st: Dictionary in SWORD_STYLES:
		if str(st["id"]) == style_id:
			nm = "%s · %s" % [str(st["name"]), str(st["archetype"])]
			break
	return {"ok": true, "style_id": style_id, "message": "已切换剑路套路：「%s」！" % nm}


static func get_sandbox_stats() -> Dictionary:
	if _sandbox_stats.is_empty():
		for sid: String in STAT_BOUNDS:
			_sandbox_stats[sid] = int((STAT_BOUNDS[sid] as Array)[2])
	return _sandbox_stats


static func get_stat(state: Dictionary, stat_id: String, free_practice: bool) -> int:
	if free_practice or state.is_empty():
		var sb := get_sandbox_stats()
		return int(sb.get(stat_id, int((STAT_BOUNDS.get(stat_id, [0, 100, 0]) as Array)[2])))
	var stats: Dictionary = state.get("stats", {})
	if stats.has(stat_id):
		return int(stats[stat_id])
	return int((STAT_BOUNDS.get(stat_id, [0, 100, 0]) as Array)[2])


static func add_stat(state_or_sandbox: Dictionary, stat_id: String, delta: int, free_practice: bool) -> int:
	var bounds: Array = STAT_BOUNDS.get(stat_id, [0, 9999, 0])
	var lo := int(bounds[0])
	var hi := int(bounds[1])
	var def_v := int(bounds[2])
	var stats: Dictionary
	var flags: Dictionary
	if free_practice or state_or_sandbox.is_empty() or not (state_or_sandbox.get("stats") is Dictionary):
		stats = get_sandbox_stats()
		flags = get_sandbox_flags()
	else:
		stats = state_or_sandbox["stats"] as Dictionary
		flags = state_or_sandbox.get("flags", {}) as Dictionary
		# Live Chapter1Session stats follow rules.json keys; do not inject unknown stat IDs that fail _validate_stats().
		if stats.has("energy") and not stats.has(stat_id):
			return int(stats.get(stat_id, def_v))
	var cur := int(stats.get(stat_id, def_v))
	var adj_delta := delta
	if delta > 0 and stat_id.begins_with("affinity_") and active_talent_id(flags) == "talent_fengliu":
		adj_delta = delta + maxi(1, roundi(float(delta) * 0.30))
	var nxt := clampi(cur + adj_delta, lo, hi)
	stats[stat_id] = nxt
	if stat_id.begins_with("affinity_") and nxt >= 60:
		var cid := stat_id.trim_prefix("affinity_")
		var cflag := "combo_%s_unlocked" % cid
		if not flags.is_empty():
			flags[cflag] = true
	return nxt


const GIFTS := [
	{"flag": "gift_mengding_owned", "name": "竹叶青", "fav": "tinglan", "dislike": "xiaotang"},
	{"flag": "gift_longjing_owned", "name": "雨前龙井", "fav": "xiaotang", "dislike": "yunzhou"},
	{"flag": "gift_ink_owned", "name": "松烟墨", "fav": "yunzhou", "dislike": "xiaotang"},
	{"flag": "craft_tea_gift_owned", "name": "蜀山手焙茶", "fav": "any", "dislike": ""},
	{"flag": "workshop_yulu_tea_owned", "name": "玉露银芽茶", "fav": "tinglan", "dislike": "xiaotang"},
	{"flag": "workshop_sweet_carp_owned", "name": "香煎金鲤", "fav": "xiaotang", "dislike": "tinglan"},
	{"flag": "workshop_lanting_scroll_owned", "name": "兰亭残帖摹本", "fav": "yunzhou", "dislike": "xiaotang"},
	{"flag": "gift_fair_jade_owned", "name": "云游羊脂玉佩", "fav": "any", "dislike": ""},
]

const TALENTS: Array[Dictionary] = [
	{
		"id": "talent_wuxue",
		"name": "武学通才",
		"short": "通才",
		"tag": "悟剑速成",
		"desc": "感悟 +2 · 全剑招熟练度 +1 阶（威力升、耗气降）",
	},
	{
		"id": "talent_boji",
		"name": "拳掌名师",
		"short": "拳掌",
		"tag": "重击破势",
		"desc": "战斗攻击 +2 · 气血 +6 · 破防系数 +20%",
	},
	{
		"id": "talent_fengliu",
		"name": "风流名士",
		"short": "名士",
		"tag": "情义倍增",
		"desc": "初始心情 +15 · 情义正向获取 +30% · 初真气 +10",
	},
	{
		"id": "talent_jixia",
		"name": "侠义热心",
		"short": "侠义",
		"tag": "护阵厚盾",
		"desc": "战初自带 2 回合「护体」 · 受击减伤 +1 · 调息回血 +3",
	},
	{
		"id": "talent_qiaoshou",
		"name": "巧手匠心",
		"short": "巧手",
		"tag": "工坊半价",
		"desc": "山门工坊造价减半 · 闲逛/支线属性检定门槛 -1",
	},
	{
		"id": "talent_qinggong",
		"name": "身轻如燕",
		"short": "轻功",
		"tag": "灵动绕背",
		"desc": "移动力 +1 格 · 侧背袭伤害 +20% · 轻灵招式耗气 -5",
	},
]

const TIANSHU_ARTS: Array[Dictionary] = [
	{
		"id": "tianshu_zuoyou",
		"label": "左右双击",
		"qi": 30,
		"unlock_desc": "剑术达 4、理解达 6、听师父讲剑或胜出一场演武解锁",
		"desc": "30真气/每战1次 · 立清已移动并获「破障」+35%伤与「聚气」，可二度走位强攻！",
	},
	{
		"id": "tianshu_tongqiang",
		"label": "铜墙铁壁",
		"qi": 25,
		"unlock_desc": "行囊携工坊重剑/九转露或听岚情义≥40解锁",
		"desc": "25真气/每战1次 · 我方全员瞬间回血 +8 并将「护体」续至 2 回合！",
	},
	{
		"id": "tianshu_weiwo",
		"label": "万剑归宗",
		"qi": 35,
		"unlock_desc": "获胜《青城宿敌录》决战或任一技艺精通或演武第二场获胜解锁",
		"desc": "35真气/每战1次 · 全敌染「破绽」且我方全体充盈 +20 真气！",
	},
]

const WORKSHOP_RECIPES: Array[Dictionary] = [
	{
		"id": "workshop_iron_sword",
		"flag": "workshop_iron_sword_crafted",
		"name": "玄铁松纹重剑",
		"req_art": "art_forge_won",
		"req_name": "炼剑胜出",
		"silver": 80,
		"desc": "需炼剑技艺 · 实战攻击 +2 · 碎盾 +1（打造即生效）",
	},
	{
		"id": "workshop_jiuzhuan",
		"flag": "workshop_jiuzhuan_crafted",
		"name": "九转回春露",
		"req_art": "art_herb_won",
		"req_name": "辨药胜出",
		"silver": 60,
		"desc": "需辨药技艺 · 每战永久多携 1 份回春草露且气血上限 +6",
	},
	{
		"id": "workshop_yulu_tea",
		"flag": "workshop_yulu_tea_owned",
		"name": "玉露银芽茶",
		"req_art": "art_tea_won",
		"req_name": "点茶胜出",
		"silver": 45,
		"desc": "需点茶技艺 · 沈听岚极爱之品（+40情义）；唐小棠嫌苦",
	},
	{
		"id": "workshop_sweet_carp",
		"flag": "workshop_sweet_carp_owned",
		"name": "香煎金鲤",
		"req_art": "art_fishing_won",
		"req_name": "捕鲤胜出",
		"silver": 45,
		"desc": "需捕鲤技艺 · 唐小棠极爱之好菜（+40情义）；沈听岚嫌太甜",
	},
	{
		"id": "workshop_lanting_scroll",
		"flag": "workshop_lanting_scroll_owned",
		"name": "兰亭残帖摹本",
		"req_art": "art_calligraphy_won",
		"req_name": "书画胜出",
		"silver": 55,
		"desc": "需书画技艺 · 顾云舟极爱之宝（+40情义）；初真气额外 +8",
	},
	{
		"id": "workshop_tactics_map",
		"flag": "workshop_tactics_map_crafted",
		"name": "青城布防阵图",
		"req_art": "art_sword_won",
		"req_name": "拆招胜出",
		"silver": 70,
		"desc": "需拆招技艺 · 实战初真气 +12 · 侧背袭伤害 +10%",
	},
	{
		"id": "workshop_songfeng_tassel",
		"flag": "workshop_songfeng_tassel_crafted",
		"name": "松风青玉剑穗",
		"req_art": "art_tea_won",
		"req_name": "点茶胜出",
		"silver": 90,
		"desc": "【松风专属】气血 +4；执「松风正剑」时减伤再 +1、调息回血 +4",
	},
	{
		"id": "workshop_tingyu_scabbard",
		"flag": "workshop_tingyu_scabbard_crafted",
		"name": "听雨轻锋剑鞘",
		"req_art": "art_sword_won",
		"req_name": "拆招胜出",
		"silver": 95,
		"desc": "【听雨专属】初真气 +10；执「听雨快剑」时追锋再 +15%、侧背袭 +10%",
	},
	{
		"id": "workshop_cangya_weight",
		"flag": "workshop_cangya_weight_crafted",
		"name": "苍崖玄铁剑镇",
		"req_art": "art_forge_won",
		"req_name": "炼剑胜出",
		"silver": 100,
		"desc": "【苍崖专属】攻击 +1；执「苍崖重剑」时攻击再 +2、额外碎盾 +1",
	},
]


static func active_talent_id(flags: Dictionary) -> String:
	for t: Dictionary in TALENTS:
		var tid := str(t["id"])
		if bool(flags.get(tid, false)):
			return tid
	return "talent_wuxue"


static func active_talent_meta(flags: Dictionary) -> Dictionary:
	var tid := active_talent_id(flags)
	for t: Dictionary in TALENTS:
		if str(t["id"]) == tid:
			return t
	return TALENTS[0]


static func select_talent(flags: Dictionary, talent_id: String) -> Dictionary:
	var matched := false
	var tname := ""
	for t: Dictionary in TALENTS:
		var tid := str(t["id"])
		var on := (tid == talent_id)
		flags[tid] = on
		if on:
			matched = true
			tname = str(t["name"])
	if not matched:
		return {"ok": false, "message": "未知命格。"}
	return {"ok": true, "talent_id": talent_id, "message": "已选定侠客命格「%s」！" % tname}


static func roll_random_talent(flags: Dictionary) -> Dictionary:
	var cur := active_talent_id(flags)
	var pool: Array[String] = []
	for t: Dictionary in TALENTS:
		var tid := str(t["id"])
		if tid != cur:
			pool.append(tid)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var pick := pool[rng.randi_range(0, pool.size() - 1)]
	return select_talent(flags, pick)


static func trial_practice_summary(state: Dictionary, action_id: String) -> String:
	var equipped := equipped_skill_ids(state.get("flags", {}), state, false)
	var lines: Array[String] = []
	for sid: String in (["songfeng_pierce", "tiaoyue_break"] if action_id == "pine_wind" else ["tiaoyue_break", "songfeng_pierce"]):
		var name := str(_martial_slot_meta(sid).label)
		var use := "直线穿两格" if sid == "songfeng_pierce" else "近身断蓄势"
		var status := "尚未习得"
		if is_martial_slot_unlocked(sid, state, false):
			var rank := str(skill_mastery_info(state, sid, false).label)
			status = rank + (" · 已入匣" if sid in equipped else " · 待入匣")
		lines.append("%s · %s ｜ %s" % [name, use, status])
	return "\n".join(lines)


static func skill_mastery_info(state: Dictionary, skill_id: String, free_practice: bool) -> Dictionary:
	var flags: Dictionary = get_sandbox_flags() if (free_practice or state.is_empty()) else state.get("flags", {})
	var counts: Dictionary = {} if (free_practice or state.is_empty()) else (state.get("counts", {}) as Dictionary)
	var sw := 10 if free_practice else get_stat(state, "sword", false)
	var und := 10 if free_practice else get_stat(state, "understanding", false)
	var use_cnt := int(counts.get(skill_id, 0))
	if skill_id == "songfeng_pierce":
		use_cnt = maxi(use_cnt, int(counts.get("pine_wind", 0)))
	elif skill_id == "huilan_sweep":
		use_cnt = maxi(use_cnt, int(counts.get("returning_tide", 0)))
	elif skill_id == "tiaoyue_break":
		use_cnt = maxi(use_cnt, int(counts.get("rising_peak", 0)))
	elif skill_id == "xieying_step":
		use_cnt = maxi(use_cnt, int(counts.get("swift_swallow", 0)))
	var score := use_cnt + sw / 4 + und / 6
	var rank := 1
	if score >= 8:
		rank = 4
	elif score >= 4:
		rank = 3
	elif score >= 2:
		rank = 2
	if active_talent_id(flags) == "talent_wuxue":
		rank = mini(4, rank + 1)
	if bool(flags.get("tourney_round_3_won", false)) or free_practice:
		rank = mini(4, maxi(rank, 3))
	var names := {1: "初学", 2: "小成", 3: "大成", 4: "圆满"}
	var mults := {1: 0.0, 2: 0.12, 3: 0.24, 4: 0.36}
	var discounts := {1: 0, 2: 0, 3: 5, 4: 5}
	return {
		"rank": rank,
		"label": str(names.get(rank, "初学")),
		"mult_bonus": float(mults.get(rank, 0.0)),
		"qi_discount": int(discounts.get(rank, 0)),
	}


static func is_tianshu_unlocked(tianshu_id: String, state: Dictionary, free_practice: bool) -> bool:
	if free_practice:
		return true
	var flags: Dictionary = state.get("flags", {})
	match tianshu_id:
		"tianshu_zuoyou":
			return bool(flags.get("morning_lesson_done", false)) or bool(flags.get("mentor_lesson_heard", false)) or bool(flags.get("tourney_round_1_won", false)) or get_stat(state, "sword", false) >= 4 or get_stat(state, "understanding", false) >= 6
		"tianshu_tongqiang":
			return bool(flags.get("workshop_iron_sword_crafted", false)) or bool(flags.get("workshop_jiuzhuan_crafted", false)) or get_stat(state, "affinity_tinglan", false) >= 40 or bool(flags.get("tourney_round_1_won", false))
		"tianshu_weiwo":
			return bool(flags.get("spar_rival_duel_won", false)) or bool(flags.get("tourney_round_2_won", false)) or bool(flags.get("art_sword_master", false)) or bool(flags.get("art_forge_master", false))
	return false


static func unlocked_tianshu_list(state: Dictionary, free_practice: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: Dictionary in TIANSHU_ARTS:
		if is_tianshu_unlocked(str(t["id"]), state, free_practice):
			out.append(t.duplicate(true))
	return out


static func craft_workshop_recipe(state: Dictionary, recipe_id: String, free_practice: bool) -> Dictionary:
	var flags: Dictionary = get_sandbox_flags() if (free_practice or state.is_empty()) else state.get("flags", {})
	var rec := {}
	for r: Dictionary in WORKSHOP_RECIPES:
		if str(r["id"]) == recipe_id:
			rec = r
			break
	if rec.is_empty():
		return {"ok": false, "message": "未知工坊图谱。"}
	var fkey := str(rec["flag"])
	if bool(flags.get(fkey, false)):
		return {"ok": false, "message": "「%s」已在行囊之中，无需重复打造。" % str(rec["name"])}
	var req_art := str(rec.get("req_art", ""))
	if not free_practice and not req_art.is_empty() and not bool(flags.get(req_art, false)):
		return {"ok": false, "message": "需先在技艺中「%s」，方可领悟「%s」制法。" % [str(rec["req_name"]), str(rec["name"])]}
	var cost := int(rec.get("silver", 50))
	if active_talent_id(flags) == "talent_qiaoshou":
		cost = maxi(10, cost / 2)
	if not free_practice and get_stat(state, "silver", false) < cost:
		return {"ok": false, "message": "钱文不足 %d 文，暂难买齐打造材料。" % cost}
	if not free_practice:
		add_stat(state, "silver", -cost, false)
	flags[fkey] = true
	return {"ok": true, "message": "山门工坊打造成功：获得「%s」（耗银 %d 文）！" % [str(rec["name"]), cost]}


static func owned_gifts(flags: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for g: Dictionary in GIFTS:
		if bool(flags.get(str(g["flag"]), false)):
			out.append(g)
	return out


## Gives a specific owned gift (or best favourite when gift_flag is empty) with love/like/dislike reactions.
static func give_specific_gift(state: Dictionary, comp_id: String, gift_flag: String, free_practice: bool) -> Dictionary:
	var flags: Dictionary = get_sandbox_flags() if (free_practice or state.is_empty()) else state.get("flags", {})
	var given_flag := "gift_%s_given" % comp_id
	if bool(flags.get(given_flag, false)):
		return {"ok": false, "reaction": "like", "message": "这位同门已经收过你的礼了。"}
	var owned := owned_gifts(flags)
	if owned.is_empty():
		return {"ok": false, "reaction": "like", "message": "行囊里没有可赠之礼，可去茶市、工坊打造或双城铺面买得。"}
	var pick: Dictionary = owned[0]
	var matched := false
	if not gift_flag.is_empty():
		for g0: Dictionary in owned:
			if str(g0["flag"]) == gift_flag:
				pick = g0
				matched = true
				break
	if not matched:
		for g: Dictionary in owned:
			if str(g["fav"]) == comp_id:
				pick = g
				matched = true
				break
	if not matched:
		for g2: Dictionary in owned:
			if str(g2["fav"]) == "any":
				pick = g2
				break
	var is_workshop := str(pick["flag"]).begins_with("workshop_")
	var exact := (str(pick["fav"]) == comp_id)
	var is_dislike := (str(pick.get("dislike", "")) == comp_id)
	var is_hand_tea := (str(pick["fav"]) == "any")
	var gain := 10
	var reaction := "like"
	if exact:
		gain = 40 if is_workshop else 30
		reaction = "love"
	elif is_dislike:
		gain = 2
		reaction = "dislike"
	elif is_hand_tea:
		gain = 45 if str(pick["flag"]) == "gift_fair_jade_owned" else 25
		reaction = "love"
	flags[str(pick["flag"])] = false
	flags[given_flag] = true
	var nv := add_stat(state, companion_affinity_key(comp_id), gain, free_practice or state.is_empty())
	var nm := "沈听岚" if comp_id == "tinglan" else ("唐小棠" if comp_id == "xiaotang" else "顾云舟")
	var extra := "（正合心意！心喜不已）" if reaction == "love" else ("（微微皱眉，似乎并不太喜此味……）" if reaction == "dislike" else "（欢喜收下。）")
	var combo_tip := "  双人合击已解锁！" if nv >= 60 else ""
	return {"ok": true, "gain": gain, "affinity": nv, "reaction": reaction, "message": "赠给%s「%s」%s，情义 +%d → %d。%s" % [nm, str(pick["name"]), extra, gain, nv, combo_tip]}


## Gives the best owned gift (favourite first) to a companion. +30/+40 favourite / +25 hand-roasted tea / +10 otherwise.
static func give_gift(state: Dictionary, comp_id: String, free_practice: bool) -> Dictionary:
	return give_specific_gift(state, comp_id, "", free_practice)


static func feast_carp(state: Dictionary, free_practice: bool) -> Dictionary:
	var flags: Dictionary = get_sandbox_flags() if (free_practice or state.is_empty()) else state.get("flags", {})
	if not bool(flags.get("craft_carp_owned", false)):
		return {"ok": false, "message": "行囊中暂无青溪金鲤，可于技艺「捕鲤」捕得。"}
	flags["craft_carp_owned"] = false
	flags["craft_carp_feasted"] = true
	for cid: String in ["tinglan", "xiaotang", "yunzhou"]:
		add_stat(state, companion_affinity_key(cid), 20, free_practice or state.is_empty())
	add_stat(state, "mood", 15, free_practice or state.is_empty())
	return {"ok": true, "message": "设下青溪全鱼小席！三位同门情义各 +20、心情 +15！"}


static func craft_inventory_summary(flags: Dictionary) -> Array[Dictionary]:
	return [
		{
			"id": "sword_forged_bronze",
			"name": "青松百炼剑",
			"held": bool(flags.get("art_forge_won", false)) or bool(flags.get("art_forge_master", false)),
			"tag": "已炼 · 剑心可执" if (bool(flags.get("art_forge_won", false)) or bool(flags.get("art_forge_master", false))) else "炼剑可得",
		},
		{
			"id": "charm_forged_ink",
			"name": "青松剑意笺",
			"held": bool(flags.get("art_calligraphy_won", false)) or bool(flags.get("art_calligraphy_master", false)),
			"tag": "已题 · 剑心可佩" if (bool(flags.get("art_calligraphy_won", false)) or bool(flags.get("art_calligraphy_master", false))) else "书画可得",
		},
		{
			"id": "craft_tea_gift",
			"name": "蜀山手焙茶",
			"held": bool(flags.get("craft_tea_gift_owned", false)),
			"tag": "在囊 · 赠同门/茶市50文" if bool(flags.get("craft_tea_gift_owned", false)) else "点茶可得",
		},
		{
			"id": "craft_herb_elixir",
			"name": "百草灵露",
			"held": bool(flags.get("craft_herb_elixir_owned", false)),
			"tag": "已炼 · 破障/回春+1" if bool(flags.get("craft_herb_elixir_owned", false)) else "辨药可得",
		},
		{
			"id": "craft_carp",
			"name": "青溪金鲤",
			"held": bool(flags.get("craft_carp_owned", false)),
			"tag": "在囊 · 鱼席全员+20/卖70文" if bool(flags.get("craft_carp_owned", false)) else ("已设鱼席" if bool(flags.get("craft_carp_feasted", false)) else "捕鲤可得"),
		},
		{
			"id": "craft_manual",
			"name": "拆招手谱",
			"held": bool(flags.get("craft_manual_owned", false)),
			"tag": "在囊 · 初真气+10" if bool(flags.get("craft_manual_owned", false)) else "拆招可得",
		},
	]


## Ending line for the finale scroll / summary based on the highest affinity (>= 60).
static func affinity_ending(state: Dictionary, free_practice: bool) -> Dictionary:
	var best_id := ""
	var best_v := -1
	for cid: String in ["tinglan", "xiaotang", "yunzhou"]:
		var v := get_stat(state, companion_affinity_key(cid), free_practice)
		if v > best_v:
			best_v = v
			best_id = cid
	if best_v < 60:
		return {"id": "lone", "title": "独行剑客", "line": "三日行来，你多与山风竹影为伴。剑心已成，江湖路远，且独自一人慢慢走。"}
	match best_id:
		"xiaotang":
			return {"id": "xiaotang", "title": "剑药同行", "line": "唐小棠把新配的药囊系在你剑穗旁：「下山若再受伤，记得先找我。」"}
		"yunzhou":
			return {"id": "yunzhou", "title": "墨剑知音", "line": "顾云舟合上竹简笑道：「这一路的阵图，我都替你记下了。下一卷，一起写。」"}
	return {"id": "tinglan", "title": "霜剑同心", "line": "沈听岚收剑回鞘，与你并肩立在听雨廊下：「往后过桥，我仍守你后背。」"}


static func companion_affinity_key(comp_id: String) -> String:
	match comp_id:
		"xiaotang":
			return "affinity_xiaotang"
		"yunzhou":
			return "affinity_yunzhou"
		"chuxi":
			return "affinity_chuxi"
		"hongying":
			return "affinity_hongying"
		_:
			return "affinity_tinglan"


static func get_sandbox_flags() -> Dictionary:
	if _sandbox_flags.is_empty():
		_sandbox_flags = {
			"meridian_qihai": true,
			"meridian_zhongting": false,
			"meridian_guanyuan": true,
			"meridian_shenmen": false,
			"meridian_lingtai": false,
			"meridian_tianchong": false,
			"equip_sword_stream": false,
			"equip_sword_iron": false,
			"equip_sword_jinjiang": false,
			"equip_sword_wentian": true,
			"equip_charm_herb": true,
			"equip_charm_scroll": false,
			"equip_charm_longjing": false,
			"companion_xiaotang": false,
			"companion_yunzhou": false,
			"companion_chuxi": false,
			"companion_hongying": false,
			"heroine_chuxi_weapon_umbrella": false,
			"heroine_hongying_weapon_blades": false,
			"chengdu_escort_won": false,
			"hangzhou_trial_won": false,
			"loadout_songfeng": true,
			"loadout_huilan": false,
			"loadout_tiaoyue": true,
			"loadout_guiyuan": false,
			"loadout_xieying": true,
			"loadout_jinglei": true,
			"loadout_taixu": false,
			"wentian_sword_inherited": false,
			"art_herb_done": false,
			"art_tea_done": false,
			"art_sword_done": false,
			"art_herb_won": false,
			"art_tea_won": false,
			"art_sword_won": false,
			"art_herb_master": false,
			"art_tea_master": false,
			"art_sword_master": false,
			"art_forge_done": false,
			"art_forge_won": false,
			"art_forge_master": false,
			"art_calligraphy_done": false,
			"art_calligraphy_won": false,
			"art_calligraphy_master": false,
			"art_fishing_done": false,
			"art_fishing_won": false,
			"art_fishing_master": false,
			"gongti_lianzhan": false,
			"gongti_fanji": false,
			"gongti_huayuan": false,
			"stroll_tinglan_rain_done": false,
			"stroll_tinglan_oath_done": false,
			"stroll_xiaotang_dew_done": false,
			"stroll_xiaotang_sachet_done": false,
			"stroll_yunzhou_chess_done": false,
			"stroll_yunzhou_fan_done": false,
			"stroll_corridor_scroll_done": false,
			"stroll_cliff_guantao_done": false,
			"stroll_cliff_stele_done": false,
			"stroll_valley_spring_done": false,
			"stroll_bamboo_hermit_done": false,
			"stroll_market_peddler_done": false,
			"stroll_market_storyteller_done": false,
			"sq_stele_1_done": false,
			"sq_stele_2_done": false,
			"sq_stele_3_done": false,
			"sq_herb_1_done": false,
			"sq_herb_2_done": false,
			"sq_herb_3_done": false,
			"sq_market_1_done": false,
			"sq_market_2_done": false,
			"sq_market_3_done": false,
			"sq_tinglan_1_done": false,
			"sq_tinglan_2_done": false,
			"sq_tinglan_3_done": false,
			"shop_shushan_mengding_bought": false,
			"shop_shushan_longjing_bought": false,
			"shop_shushan_ink_bought": false,
			"shop_shushan_manual_bought": false,
			"stroll_combo_tinglan": false,
			"stroll_combo_xiaotang": false,
			"stroll_combo_yunzhou": false,
			"ch2_chengdu_won": false,
			"ch2_hangzhou_won": false,
			"ch2_altar_won": false,
			"ch2_guantao_won": false,
			"loadout_blade_wave": false,
			"loadout_palm_soft": false,
			"loadout_fan_ink": false,
			"ngplus_blade_unlocked": false,
			"ngplus_palm_unlocked": false,
			"ngplus_fan_unlocked": false,
			"shop_cd_herb_bought": false,
			"shop_cd_tassel_bought": false,
			"shop_cd_mengding_bought": false,
			"shop_hz_manual_bought": false,
			"shop_hz_longjing_bought": false,
			"shop_hz_ink_bought": false,
			"gift_mengding_owned": false,
			"gift_longjing_owned": false,
			"gift_ink_owned": false,
			"gift_tinglan_given": false,
			"gift_xiaotang_given": false,
			"gift_yunzhou_given": false,
			"combo_tinglan_unlocked": true,
			"combo_xiaotang_unlocked": false,
			"combo_yunzhou_unlocked": false,
			"bond_tinglan_40_done": false,
			"bond_tinglan_60_done": false,
			"bond_tinglan_80_done": false,
			"bond_xiaotang_40_done": false,
			"bond_xiaotang_60_done": false,
			"bond_xiaotang_80_done": false,
			"bond_yunzhou_40_done": false,
			"bond_yunzhou_60_done": false,
			"bond_yunzhou_80_done": false,
			"equip_sword_forged": false,
			"equip_charm_calligraphy": false,
			"craft_tea_gift_owned": false,
			"craft_herb_elixir_owned": false,
			"craft_carp_owned": false,
			"craft_carp_feasted": false,
			"craft_manual_owned": false,
			"spar_pine_cliff_won": false,
			"spar_market_brawl_won": false,
			"spar_bamboo_duel_won": false,
			"tourney_round_1_won": false,
			"tourney_round_2_won": false,
			"tourney_round_3_won": false,
			"talent_wuxue": true,
			"talent_boji": false,
			"talent_fengliu": false,
			"talent_jixia": false,
			"talent_qiaoshou": false,
			"talent_qinggong": false,
			"workshop_iron_sword_crafted": false,
			"workshop_jiuzhuan_crafted": false,
			"workshop_yulu_tea_owned": false,
			"workshop_sweet_carp_owned": false,
			"workshop_lanting_scroll_owned": false,
			"workshop_tactics_map_crafted": false,
			"sq_rival_1_done": false,
			"sq_rival_2_done": false,
			"sq_rival_3_done": false,
			"spar_rival_duel_won": false,
			"ending_gallery_seen": false,
			"dispatch_herb_done": false,
			"dispatch_tea_done": false,
			"dispatch_cliff_done": false,
			"dispatch_chess_done": false,
			"dispatch_corridor_done": false,
			"dispatch_escort_done": false,
			"tod_override_morning": false,
			"tod_override_noon": false,
			"tod_override_dusk": false,
			"tod_override_night": false,
			"tod_enc_morning_cliff_done": false,
			"tod_enc_dusk_market_done": false,
			"tod_enc_night_corridor_done": false,
			"curio_morning_tea_bought": false,
			"curio_noon_whetstone_bought": false,
			"curio_dusk_talisman_bought": false,
			"sq_fake_herb_1_done": false,
			"sq_fake_herb_2_done": false,
			"sq_fake_herb_3_done": false,
			"sq_drunk_elder_1_done": false,
			"sq_drunk_elder_2_done": false,
			"sq_drunk_elder_3_done": false,
			"sq_dual_blade_1_done": false,
			"sq_dual_blade_2_done": false,
			"sq_dual_blade_3_done": false,
			"sq_plague_aid_1_done": false,
			"sq_plague_aid_2_done": false,
			"sq_plague_aid_3_done": false,
			"slow_roam_mode": false,
			"month_style_tingyu_unlocked": false,
			"month_style_cangya_unlocked": false,
			"equip_style_tingyu": false,
			"equip_style_cangya": false,
			"month_relic_chengdu": false,
			"month_relic_hangzhou": false,
			"spar_duo_masters_won": false,
			"shop_fair_blade_scroll_bought": false,
			"shop_fair_elixir_box_bought": false,
			"shop_fair_jade_gift_bought": false,
			"gift_fair_jade_owned": false,
			"workshop_songfeng_tassel_crafted": false,
			"workshop_tingyu_scabbard_crafted": false,
			"workshop_cangya_weight_crafted": false,
			"month_legacy_inherited": false,
			"month_master_mode": false,
			"equip_armor_songfeng": false,
			"equip_armor_xuan": false,
			"equip_armor_herb": false,
			"equip_armor_silk": false,
			"equip_armor_wentian": false,
			"equip_charm_wentian": false,
			"shop_shushan_armor_bought": false,
			"shop_cd_armor_bought": false,
			"shop_fair_wentian_seal_bought": false,
			"equip_temper_sword_1": false,
			"equip_temper_sword_2": false,
			"equip_temper_sword_3": false,
			"equip_temper_armor_1": false,
			"equip_temper_armor_2": false,
			"equip_temper_armor_3": false,
			"equip_temper_charm_1": false,
			"equip_temper_charm_2": false,
			"equip_temper_charm_3": false,
			"equip_sword_autumn_star": false,
			"equip_armor_ice_silk": false,
			"equip_charm_taixu_mirror": false,
			"relic_story_autumn_star_done": false,
			"relic_story_ice_silk_done": false,
			"relic_story_taixu_mirror_done": false,
			"relic_story_wentian_seal_done": false,
			"relic_story_wentian_mantle_done": false,
			"relic_story_xuan_mail_done": false,
			"shop_fair_secret_map_bought": false,
			"comp_relic_tinglan_unlocked": false,
			"comp_relic_xiaotang_unlocked": false,
			"comp_relic_yunzhou_unlocked": false,
			"equip_sword_xihu_plum": false,
			"equip_armor_shujin_cloud": false,
			"equip_charm_hupao_spring": false,
			"city_story_cd_bridge_done": false,
			"city_story_cd_brocade_done": false,
			"city_story_hz_plum_done": false,
			"city_story_hz_hupao_done": false,
			"cross_city_case_1_done": false,
			"cross_city_case_2_done": false,
			"cross_city_case_3_done": false,
			"cross_city_seal_earned": false,
			"journey_mode": false,
			"journey_initiated": false,
			"journey_departed_shushan": false,
			"journey_chengdu_arrived": false,
			"journey_hangzhou_arrived": false,
			"journey_completed": false,
			"heroine_chuxi_1_done": false,
			"heroine_chuxi_2_done": false,
			"heroine_chuxi_3_done": false,
			"heroine_chuxi_4_done": false,
			"heroine_hongying_1_done": false,
			"heroine_hongying_2_done": false,
			"heroine_hongying_3_done": false,
			"heroine_hongying_4_done": false,
			"villain_moxiaosheng_1_done": false,
			"villain_moxiaosheng_2_done": false,
			"villain_moxiaosheng_3_done": false,
			"villain_moxiaosheng_4_done": false,
			"villain_xiaozhige_1_done": false,
			"villain_xiaozhige_2_done": false,
			"villain_xiaozhige_3_done": false,
			"villain_xiaozhige_4_done": false,
			"hongying_duet_won": false,
			"chuxi_duet_won": false,
			"ch2_tianheng_summit_won": false,
			"ch3_north_pass_won": false,
			"jianxin_choice_shield": false,
			"jianxin_choice_blade": false,
			"jianxin_choice_balance": false,
			"equip_charm_chuxi_calamus": false,
			"equip_sword_chuxi_umbrella": false,
			"equip_charm_hongying_token": false,
			"equip_sword_hongying_blades": false,
		}
	return _sandbox_flags


static func compute_insight_total(state: Dictionary, free_practice: bool) -> int:
	if free_practice or state.is_empty():
		return 9
	var stats: Dictionary = state.get("stats", {})
	var flags: Dictionary = state.get("flags", {})
	var is_slice := bool(flags.get("slice_mode", false)) or bool(flags.get("journey_mode", false))
	var pts := 2 if is_slice else 1 # 切片模式开局自带 2 点感悟，可即刻点亮双穴
	var cult := int(stats.get("cultivation", 0))
	var sword := int(stats.get("sword", 0))
	var und := int(stats.get("understanding", 0))
	if cult >= 4: pts += 1
	if cult >= 10: pts += 1
	if cult >= 18: pts += 1
	if sword >= (2 if is_slice else 5): pts += 1
	if sword >= 12: pts += 1
	if und >= (2 if is_slice else 4): pts += 1
	if und >= 10: pts += 1
	if bool(flags.get("morning_lesson_done", false)): pts += 1
	if bool(flags.get("herb_lore_learned", false)) or bool(flags.get("herb_delivery_done", false)) or (is_slice and (bool(flags.get("xiaotang_met", false)) or bool(flags.get("yunzhou_met", false)) or bool(flags.get("town_visited", false)))):
		pts += 1
	if bool(flags.get("archive_sense_learned", false)) or bool(flags.get("bookstall_studied", false)): pts += 1
	if bool(flags.get("uncle_guantao_met", false)): pts += 1
	if bool(flags.get("tea_quest_complete", false)): pts += 2
	if bool(flags.get("courtyard_human_won", false)) or bool(flags.get("formation_cleared", false)) or (is_slice and bool(flags.get("courtyard_human_tried", false))):
		pts += (2 if is_slice else 1)
	if bool(flags.get("chengdu_visited", false)): pts += 1
	if bool(flags.get("hangzhou_visited", false)): pts += 1
	if bool(flags.get("chengdu_escort_won", false)): pts += 1
	if bool(flags.get("hangzhou_trial_won", false)): pts += 1
	if bool(flags.get("shop_hz_manual_bought", false)): pts += 1
	if bool(flags.get("shop_shushan_manual_bought", false)): pts += 1
	if bool(flags.get("sq_stele_3_done", false)): pts += 1
	if bool(flags.get("sq_dual_blade_3_done", false)): pts += 1
	if bool(flags.get("art_sword_won", false)): pts += 1
	if bool(flags.get("art_sword_master", false)): pts += 1
	if bool(flags.get("art_calligraphy_won", false)): pts += 1
	if bool(flags.get("art_calligraphy_master", false)): pts += 1
	if bool(flags.get("bond_yunzhou_40_done", false)): pts += 1
	if bool(flags.get("spar_pine_cliff_won", false)): pts += 1
	if bool(flags.get("tourney_round_1_won", false)): pts += 1
	if bool(flags.get("tourney_round_3_won", false)): pts += 1
	if bool(flags.get("spar_rival_duel_won", false)): pts += 1
	if active_talent_id(flags) == "talent_wuxue": pts += 2
	if bool(flags.get("dispatch_cliff_done", false)): pts += 1
	if bool(flags.get("tod_enc_morning_cliff_done", false)): pts += 1
	if bool(flags.get("ch2_chengdu_won", false)): pts += 1
	if bool(flags.get("ch2_hangzhou_won", false)): pts += 1
	if bool(flags.get("ch2_altar_won", false)): pts += 1
	if bool(flags.get("shop_fair_blade_scroll_bought", false)): pts += 1
	if bool(flags.get("spar_duo_masters_won", false)): pts += 1
	if bool(flags.get("month_legacy_inherited", false)): pts += 1
	return pts


static func compute_insight_spent(flags: Dictionary) -> int:
	var spent := 0
	for m: Dictionary in MERIDIANS:
		if bool(flags.get(str(m["flag"]), false)):
			spent += int(m["cost"])
	return spent


static func is_meridian_prereq_met(meridian_id: String, state: Dictionary, flags: Dictionary, free_practice: bool) -> bool:
	if free_practice:
		return true
	var stats: Dictionary = state.get("stats", {})
	match meridian_id:
		"qihai", "guanyuan":
			return true
		"zhongting":
			return bool(flags.get("meridian_qihai", false)) or int(stats.get("cultivation", 0)) >= 4
		"shenmen":
			return int(stats.get("sword", 0)) >= 5 or bool(flags.get("meridian_guanyuan", false)) or bool(flags.get("meridian_zhongting", false))
		"lingtai":
			return int(stats.get("understanding", 0)) >= 4 or bool(flags.get("meridian_zhongting", false))
		"tianchong":
			if bool(flags.get("tea_quest_complete", false)):
				return true
			var lit_cnt := 0
			for m: Dictionary in MERIDIANS:
				if str(m["id"]) != "tianchong" and bool(flags.get(str(m["flag"]), false)):
					lit_cnt += 1
			return lit_cnt >= 3
	return true


static func is_sword_unlocked(sword_id: String, state: Dictionary, free_practice: bool) -> bool:
	if free_practice or sword_id == "sword_pine_wood":
		return true
	var flags: Dictionary = state.get("flags", {})
	var is_slice := bool(flags.get("slice_mode", false))
	var counts: Dictionary = state.get("counts", {})
	var sword_stat := int(state.get("stats", {}).get("sword", 0))
	var drills := int(counts.get("pine_wind", 0)) + int(counts.get("listening_rain", 0)) + int(counts.get("returning_tide", 0)) + int(counts.get("rising_peak", 0)) + int(counts.get("swift_swallow", 0))
	match sword_id:
		"sword_stream_steel":
			return drills >= (1 if is_slice else 2) or sword_stat >= 6 or bool(flags.get("sparring_passed", false)) or bool(flags.get("mountain_duel_won", false))
		"sword_forged_bronze":
			return bool(flags.get("art_forge_won", false)) or bool(flags.get("art_forge_master", false))
		"sword_ferry_iron":
			return bool(flags.get("uncle_guantao_met", false)) or bool(flags.get("ferry_case_resolved", false)) or bool(flags.get("courtyard_human_won", false)) or bool(flags.get("chengdu_visited", false)) or (is_slice and bool(flags.get("courtyard_human_tried", false)))
		"sword_jinjiang_wave":
			return bool(flags.get("chengdu_escort_won", false)) or bool(flags.get("chengdu_chronicled", false)) or bool(flags.get("month_relic_chengdu", false)) or bool(flags.get("city_story_cd_bridge_done", false))
		"sword_wentian_old":
			return bool(flags.get("tea_active", false)) or bool(flags.get("tea_quest_complete", false)) or bool(flags.get("wentian_sword_inherited", false)) or bool(flags.get("wentian_boss_won", false)) or bool(flags.get("spar_duo_masters_won", false))
		"sword_autumn_star":
			return bool(flags.get("relic_story_autumn_star_done", false))
		"sword_xihu_plum":
			return bool(flags.get("city_story_hz_plum_done", false))
		"sword_chuxi_umbrella":
			return bool(flags.get("equip_sword_chuxi_umbrella", false)) or bool(flags.get("heroine_chuxi_3_done", false))
		"sword_hongying_blades":
			return bool(flags.get("equip_sword_hongying_blades", false)) or bool(flags.get("heroine_hongying_3_done", false))
	return false


static func is_armor_unlocked(armor_id: String, state: Dictionary, free_practice: bool) -> bool:
	if free_practice or armor_id == "armor_qing_robe":
		return true
	var flags: Dictionary = state.get("flags", {})
	var stats: Dictionary = state.get("stats", {})
	match armor_id:
		"armor_songfeng_vest":
			return (
				bool(flags.get("morning_lesson_done", false))
				or bool(flags.get("tourney_round_1_won", false))
				or bool(flags.get("shop_shushan_armor_bought", false))
				or int(stats.get("cultivation", 0)) >= 6
			)
		"armor_herb_cloak":
			return (
				bool(flags.get("herb_delivery_done", false))
				or bool(flags.get("art_herb_won", false))
				or get_stat(state, "affinity_xiaotang", false) >= 40
				or bool(flags.get("sq_herb_2_done", false))
				or bool(flags.get("sq_plague_aid_2_done", false))
			)
		"armor_xuan_mail":
			return (
				bool(flags.get("art_forge_won", false))
				or bool(flags.get("workshop_iron_sword_crafted", false))
				or bool(flags.get("ferry_case_resolved", false))
				or bool(flags.get("relic_story_xuan_mail_done", false))
				or int(stats.get("sword", 0)) >= 12
			)
		"armor_silk_robe":
			return (
				bool(flags.get("shop_cd_armor_bought", false))
				or bool(flags.get("chengdu_escort_won", false))
				or bool(flags.get("hangzhou_trial_won", false))
				or bool(flags.get("month_relic_chengdu", false))
				or bool(flags.get("month_relic_hangzhou", false))
			)
		"armor_wentian_mantle":
			return (
				bool(flags.get("wentian_boss_won", false))
				or bool(flags.get("tourney_round_3_won", false))
				or bool(flags.get("spar_duo_masters_won", false))
				or bool(flags.get("tea_quest_complete", false))
				or bool(flags.get("relic_story_wentian_mantle_done", false))
			)
		"armor_ice_silk":
			return bool(flags.get("relic_story_ice_silk_done", false))
		"armor_shujin_cloud":
			return bool(flags.get("city_story_cd_brocade_done", false))
	return false


static func is_charm_unlocked(charm_id: String, state: Dictionary, free_practice: bool) -> bool:
	if free_practice or charm_id == "charm_bamboo":
		return true
	var flags: Dictionary = state.get("flags", {})
	match charm_id:
		"charm_herb_sachet":
			return bool(flags.get("herb_delivery_done", false)) or bool(flags.get("herb_lore_learned", false)) or bool(flags.get("escort_delivered", false)) or bool(flags.get("chengdu_visited", false))
		"charm_scroll_note":
			return bool(flags.get("bookstall_studied", false)) or bool(flags.get("archive_sense_learned", false)) or bool(flags.get("river_tag_returned", false)) or bool(flags.get("hangzhou_visited", false))
		"charm_forged_ink":
			return bool(flags.get("art_calligraphy_won", false)) or bool(flags.get("art_calligraphy_master", false))
		"charm_longjing_jade":
			return bool(flags.get("hangzhou_trial_won", false)) or bool(flags.get("hangzhou_chronicled", false)) or bool(flags.get("month_relic_hangzhou", false))
		"charm_wentian_seal":
			return (
				bool(flags.get("relic_story_wentian_seal_done", false))
				or bool(flags.get("wentian_boss_won", false))
				or bool(flags.get("tea_quest_complete", false))
				or bool(flags.get("spar_duo_masters_won", false))
				or bool(flags.get("month_legacy_inherited", false))
			)
		"charm_taixu_mirror":
			return bool(flags.get("relic_story_taixu_mirror_done", false))
		"charm_hupao_spring":
			return bool(flags.get("city_story_hz_hupao_done", false))
		"charm_chuxi_calamus":
			return bool(flags.get("equip_charm_chuxi_calamus", false)) or bool(flags.get("heroine_chuxi_1_done", false))
		"charm_hongying_token":
			return bool(flags.get("equip_charm_hongying_token", false)) or bool(flags.get("heroine_hongying_2_done", false))
		"charm_jianxin_gourd":
			return bool(flags.get("equip_charm_jianxin_gourd", false)) or bool(flags.get("ngplus_inherited", false)) or (bool(flags.get("spar_waterfall_pool_won", false)) and bool(flags.get("westlake_view_lotus_yard_won", false)))
	return false


static func is_companion_unlocked(comp_id: String, state: Dictionary, free_practice: bool) -> bool:
	if free_practice or comp_id == "tinglan":
		return true
	var flags: Dictionary = state.get("flags", {})
	var sb_f: Dictionary = get_sandbox_flags()
	var is_slice := bool(flags.get("slice_mode", false))
	var ng_all := bool(flags.get("ngplus_villain_allies_unlocked", false)) or bool(sb_f.get("ngplus_villain_allies_unlocked", false)) or bool(flags.get("ch2_tianheng_summit_won", false)) or bool(flags.get("ch3_north_pass_won", false))
	match comp_id:
		"xiaotang":
			return bool(flags.get("xiaotang_met", false)) or bool(flags.get("herb_lore_learned", false)) or bool(flags.get("herb_delivery_done", false)) or bool(flags.get("chengdu_visited", false)) or bool(flags.get("journey_chengdu_arrived", false)) or bool(flags.get("bond_xiaotang_40_done", false)) or (is_slice and bool(flags.get("town_visited", false)))
		"yunzhou":
			return bool(flags.get("yunzhou_met", false)) or bool(flags.get("archive_sense_learned", false)) or bool(flags.get("bookstall_studied", false)) or bool(flags.get("hangzhou_visited", false)) or bool(flags.get("bond_yunzhou_40_done", false)) or (is_slice and bool(flags.get("mountain_gate_visited", false)))
		"chuxi":
			return bool(flags.get("heroine_chuxi_1_done", false)) or bool(flags.get("hangzhou_visited", false)) or bool(flags.get("companion_chuxi", false)) or get_stat(state, "affinity_chuxi", false) >= 20
		"hongying":
			return bool(flags.get("heroine_hongying_1_done", false)) or bool(flags.get("chengdu_visited", false)) or bool(flags.get("journey_chengdu_arrived", false)) or bool(flags.get("companion_hongying", false)) or get_stat(state, "affinity_hongying", false) >= 20
		"ally_xiaozhige", "ally_moxiaosheng":
			return ng_all
		"ally_situ_qingmo":
			return ng_all or bool(flags.get("companion_ally_situ_qingmo", false)) or bool(flags.get("spar_cangjing_pavilion_won", false)) or bool(sb_f.get("spar_cangjing_pavilion_won", false))
		"ally_canglan_ke":
			return ng_all or bool(flags.get("companion_ally_canglan_ke", false)) or bool(flags.get("spar_waterfall_pool_won", false)) or bool(sb_f.get("spar_waterfall_pool_won", false))
		"ally_hua_qianluo":
			return ng_all or bool(flags.get("companion_ally_hua_qianluo", false)) or bool(flags.get("bashu_view_brocade_guild_won", false)) or bool(sb_f.get("bashu_view_brocade_guild_won", false))
		"ally_shen_qiushui":
			return ng_all or bool(flags.get("companion_ally_shen_qiushui", false)) or bool(flags.get("westlake_view_huagang_won", false)) or bool(sb_f.get("westlake_view_huagang_won", false))
		"ally_li_cangya":
			return ng_all or bool(flags.get("companion_ally_li_cangya", false)) or bool(flags.get("spar_jianzhong_cliff_won", false)) or bool(sb_f.get("spar_jianzhong_cliff_won", false))
	return false


static func is_martial_slot_unlocked(slot_id: String, state: Dictionary, free_practice: bool) -> bool:
	if free_practice or slot_id == "songfeng_pierce":
		return true
	var flags: Dictionary = state.get("flags", {})
	var is_slice := bool(flags.get("slice_mode", false))
	var counts: Dictionary = state.get("counts", {})
	var stats: Dictionary = state.get("stats", {})
	var drills := int(counts.get("pine_wind", 0)) + int(counts.get("listening_rain", 0)) + int(counts.get("returning_tide", 0)) + int(counts.get("rising_peak", 0)) + int(counts.get("swift_swallow", 0))
	match slot_id:
		"huilan_sweep":
			return (
				int(stats.get("sword", 0)) >= 4
				or int(counts.get("returning_tide", 0)) > 0
				or drills >= 1
				or bool(flags.get("mentor_lesson_heard", false))
				or bool(flags.get("month_drill_sword_used", false))
				or bool(flags.get("month_drill_spar_used", false))
			)
		"xieying_step":
			return (
				int(counts.get("swift_swallow", 0)) > 0
				or int(counts.get("morning_stride", 0)) > 0
				or bool(flags.get("month_drill_qinggong_used", false))
				or bool(flags.get("month_style_tingyu_unlocked", false))
				or int(stats.get("understanding", 0)) >= 4
				or int(stats.get("sword", 0)) >= 7
				or (is_slice and drills >= 2)
			)
		"tiaoyue_break":
			return (
				int(stats.get("sword", 0)) >= 8
				or int(counts.get("rising_peak", 0)) > 0
				or bool(flags.get("tourney_round_1_won", false))
				or bool(flags.get("courtyard_human_won", false))
				or bool(flags.get("formation_cleared", false))
				or bool(flags.get("sparring_passed", false))
			)
		"taixu_ward":
			return (
				int(counts.get("morning_root", 0)) > 0
				or int(stats.get("cultivation", 0)) >= 6
				or bool(flags.get("tea_quest_complete", false))
				or bool(flags.get("hangzhou_visited", false))
				or (is_slice and (bool(flags.get("herb_lore_learned", false)) or bool(flags.get("herb_delivery_done", false)) or bool(flags.get("archive_sense_learned", false))))
			)
		"guiyuan_array":
			return (
				(int(stats.get("sword", 0)) >= 10 and int(stats.get("cultivation", 0)) >= 8)
				or int(stats.get("sword", 0)) >= 14
				or int(stats.get("cultivation", 0)) >= 12
				or bool(flags.get("tourney_round_1_won", false))
				or bool(flags.get("formation_cleared", false))
				or bool(flags.get("wentian_boss_tried", false))
				or bool(flags.get("wentian_boss_won", false))
			)
		"jinglei_thunder":
			return (
				bool(flags.get("uncle_guantao_met", false))
				or bool(flags.get("formation_cleared", false))
				or bool(flags.get("tourney_round_2_won", false))
				or bool(flags.get("courtyard_human_won", false))
				or int(stats.get("sword", 0)) >= 12
			)
		"blade_wave":
			return bool(flags.get("chengdu_escort_won", false)) or bool(flags.get("ch2_chengdu_won", false)) or int(stats.get("sword", 0)) >= 18 or bool(flags.get("ngplus_blade_unlocked", false)) or bool(flags.get("sq_stele_3_done", false))
		"palm_soft":
			return int(stats.get("cultivation", 0)) >= 15 or bool(flags.get("art_tea_won", false)) or bool(flags.get("ngplus_palm_unlocked", false)) or bool(flags.get("sq_herb_3_done", false))
		"fan_ink":
			return bool(flags.get("hangzhou_trial_won", false)) or bool(flags.get("ch2_hangzhou_won", false)) or int(stats.get("understanding", 0)) >= 15 or bool(flags.get("event_yunzhou_bond_done", false)) or bool(flags.get("ngplus_fan_unlocked", false)) or bool(flags.get("sq_market_3_done", false))
	return false


static func _martial_slot_meta(slot_id: String) -> Dictionary:
	for s: Dictionary in MARTIAL_SLOTS:
		if str(s.get("id", "")) == slot_id:
			return s
	return {}


static func next_martial_unlock_hint(state: Dictionary, free_practice: bool) -> String:
	if free_practice:
		return "自由试炼模式：十式武学与绝招悉数通晓"
	var order: Array[Array] = [
		["skill", "huilan_sweep"],
		["skill", "xieying_step"],
		["sig", "style_songfeng"],
		["skill", "taixu_ward"],
		["skill", "tiaoyue_break"],
		["skill", "guiyuan_array"],
		["skill", "jinglei_thunder"],
		["skill", "palm_soft"],
		["skill", "fan_ink"],
		["skill", "blade_wave"],
	]
	for item: Array in order:
		var kind := str(item[0])
		var tid := str(item[1])
		if kind == "skill":
			if not is_martial_slot_unlocked(tid, state, false):
				var sm := _martial_slot_meta(tid)
				return "下一式：%s（%s）" % [str(sm.get("label", tid)), str(sm.get("unlock_desc", ""))]
		elif kind == "sig":
			if not is_style_signature_unlocked(tid, state, false):
				return "下一式：★松风守势（剑术达 7 或修为达 6 领悟）"
	return "十式武学皆已参透"


static func snapshot_unlocked_martial_keys(state: Dictionary, free_practice: bool = false) -> Array[String]:
	var keys: Array[String] = []
	for s: Dictionary in MARTIAL_SLOTS:
		var sid := str(s.get("id", ""))
		if not sid.is_empty() and is_martial_slot_unlocked(sid, state, free_practice):
			keys.append("skill:" + sid)
	for st_d: Dictionary in SWORD_STYLES:
		var st_id := str(st_d.get("id", ""))
		if not st_id.is_empty() and is_style_unlocked(st_id, state, free_practice) and is_style_signature_unlocked(st_id, state, free_practice):
			keys.append("sig:" + st_id)
	for t: Dictionary in TIANSHU_ARTS:
		var tid := str(t.get("id", ""))
		if not tid.is_empty() and is_tianshu_unlocked(tid, state, free_practice):
			keys.append("tianshu:" + tid)
	return keys


static func sync_newly_unlocked_skills(state: Dictionary, prev_keys: Array[String], free_practice: bool = false) -> Array[Dictionary]:
	var newly: Array[Dictionary] = []
	var now_keys := snapshot_unlocked_martial_keys(state, free_practice)
	var prev_set: Dictionary = {}
	for pk: String in prev_keys:
		prev_set[pk] = true
	var flags_val: Variant = state.get("flags", {})
	var flags: Dictionary = flags_val as Dictionary if flags_val is Dictionary else {}
	for nk: String in now_keys:
		if prev_set.has(nk):
			continue
		if nk.begins_with("skill:"):
			var sid := nk.substr(6)
			var sm := _martial_slot_meta(sid)
			var slot_flag := str(sm.get("flag", ""))
			var auto_eq := false
			if not free_practice and not flags.is_empty() and not slot_flag.is_empty():
				var cur_eq := equipped_skill_ids(flags, state, false)
				if not (sid in cur_eq) and cur_eq.size() < MAX_EQUIPPED_SKILLS and flags.has(slot_flag):
					flags[slot_flag] = true
					auto_eq = true
			newly.append({
				"key": nk,
				"id": sid,
				"kind": "skill",
				"label": str(sm.get("label", sid)),
				"auto_equipped": auto_eq,
				"desc": str(sm.get("desc", "")),
			})
		elif nk.begins_with("sig:"):
			var st_id := nk.substr(4)
			for st_d: Dictionary in SWORD_STYLES:
				if str(st_d.get("id", "")) == st_id:
					var sig_d: Dictionary = st_d.get("signature_skill", {}) as Dictionary
					newly.append({
						"key": nk,
						"id": str(sig_d.get("id", st_id)),
						"kind": "signature",
						"label": str(sig_d.get("label", st_d.get("name", ""))),
						"auto_equipped": true,
						"desc": str(sig_d.get("desc", "")),
					})
					break
		elif nk.begins_with("tianshu:"):
			var tid := nk.substr(8)
			for t: Dictionary in TIANSHU_ARTS:
				if str(t.get("id", "")) == tid:
					newly.append({
						"key": nk,
						"id": tid,
						"kind": "tianshu",
						"label": "天书 · " + str(t.get("label", tid)),
						"auto_equipped": true,
						"desc": str(t.get("desc", "")),
					})
					break
	return newly


static func compute_elixir_charges(state: Dictionary, free_practice: bool) -> Dictionary:
	if free_practice or state.is_empty():
		var sb := get_sandbox_flags()
		var fair_box := 1 if bool(sb.get("shop_fair_elixir_box_bought", false)) else 0
		var h_sb := 2 + (1 if (bool(sb.get("art_herb_won", false)) or bool(sb.get("shop_cd_herb_bought", false))) else 0) + (1 if bool(sb.get("stroll_valley_spring_done", false)) else 0) + fair_box
		var q_sb := mini(2, 1 + (1 if bool(sb.get("art_tea_won", false)) else 0)) + fair_box
		return {
			"elixir_heal_dew": h_sb,
			"elixir_qi_dew": q_sb,
			"elixir_surge_powder": 1,
		}
	var flags: Dictionary = state.get("flags", {})
	var is_slice := bool(flags.get("slice_mode", false)) or bool(flags.get("journey_mode", false))
	var fair_box_c := 1 if bool(flags.get("shop_fair_elixir_box_bought", false)) else 0
	var heal_cnt := 1
	if bool(flags.get("journey_initiated", false)):
		heal_cnt += 1
	if bool(flags.get("herb_delivery_done", false)) or bool(flags.get("herb_lore_learned", false)):
		heal_cnt = 2
	if bool(flags.get("art_herb_won", false)) or bool(flags.get("shop_cd_herb_bought", false)):
		heal_cnt += 1
	if bool(flags.get("art_herb_master", false)):
		heal_cnt += 1
	if bool(flags.get("stroll_valley_spring_done", false)):
		heal_cnt += 1
	if bool(flags.get("bond_xiaotang_40_done", false)):
		heal_cnt += 1
	if bool(flags.get("sq_plague_aid_3_done", false)):
		heal_cnt += 1
	if bool(flags.get("workshop_jiuzhuan_crafted", false)):
		heal_cnt += 1
	heal_cnt += fair_box_c
	var qi_sources := 1 if is_slice else 0
	if bool(flags.get("town_tea_greeted", false)): qi_sources += 1
	if bool(flags.get("herb_delivery_done", false)): qi_sources += 1
	if bool(flags.get("herb_lore_learned", false)): qi_sources += 1
	if bool(flags.get("morning_lesson_done", false)): qi_sources += 1
	if bool(flags.get("art_tea_won", false)): qi_sources += 1
	var qi_cnt := mini(2, qi_sources) + fair_box_c
	var surge_cnt := 0
	if bool(flags.get("herb_lore_learned", false)) or bool(flags.get("escort_delivered", false)) or bool(flags.get("escort_relay_delivered", false)) or bool(flags.get("uncle_guantao_met", false)) or bool(flags.get("craft_herb_elixir_owned", false)) or bool(flags.get("bond_xiaotang_60_done", false)) or (is_slice and (bool(flags.get("herb_delivery_done", false)) or bool(flags.get("xiaotang_met", false)) or bool(flags.get("yunzhou_met", false)))):
		surge_cnt = 1
	if bool(flags.get("craft_herb_elixir_owned", false)) and bool(flags.get("bond_xiaotang_60_done", false)):
		surge_cnt = 2
	return {
		"elixir_heal_dew": heal_cnt,
		"elixir_qi_dew": qi_cnt,
		"elixir_surge_powder": surge_cnt,
	}


static func active_sword_id(flags: Dictionary) -> String:
	if bool(flags.get("equip_sword_chuxi_umbrella", false)):
		return "sword_chuxi_umbrella"
	if bool(flags.get("equip_sword_hongying_blades", false)):
		return "sword_hongying_blades"
	if bool(flags.get("equip_sword_xihu_plum", false)):
		return "sword_xihu_plum"
	if bool(flags.get("equip_sword_autumn_star", false)):
		return "sword_autumn_star"
	if bool(flags.get("equip_sword_wentian", false)):
		return "sword_wentian_old"
	if bool(flags.get("equip_sword_jinjiang", false)):
		return "sword_jinjiang_wave"
	if bool(flags.get("equip_sword_iron", false)):
		return "sword_ferry_iron"
	if bool(flags.get("equip_sword_forged", false)):
		return "sword_forged_bronze"
	if bool(flags.get("equip_sword_stream", false)):
		return "sword_stream_steel"
	return "sword_pine_wood"


static func active_armor_id(flags: Dictionary) -> String:
	if bool(flags.get("equip_armor_shujin_cloud", false)):
		return "armor_shujin_cloud"
	if bool(flags.get("equip_armor_ice_silk", false)):
		return "armor_ice_silk"
	if bool(flags.get("equip_armor_wentian", false)):
		return "armor_wentian_mantle"
	if bool(flags.get("equip_armor_silk", false)):
		return "armor_silk_robe"
	if bool(flags.get("equip_armor_xuan", false)):
		return "armor_xuan_mail"
	if bool(flags.get("equip_armor_herb", false)):
		return "armor_herb_cloak"
	if bool(flags.get("equip_armor_songfeng", false)):
		return "armor_songfeng_vest"
	return "armor_qing_robe"


static func active_charm_id(flags: Dictionary) -> String:
	if bool(flags.get("equip_charm_chuxi_calamus", false)):
		return "charm_chuxi_calamus"
	if bool(flags.get("equip_charm_hongying_token", false)):
		return "charm_hongying_token"
	if bool(flags.get("equip_charm_hupao_spring", false)):
		return "charm_hupao_spring"
	if bool(flags.get("equip_charm_taixu_mirror", false)):
		return "charm_taixu_mirror"
	if bool(flags.get("equip_charm_wentian", false)):
		return "charm_wentian_seal"
	if bool(flags.get("equip_charm_longjing", false)):
		return "charm_longjing_jade"
	if bool(flags.get("equip_charm_calligraphy", false)):
		return "charm_forged_ink"
	if bool(flags.get("equip_charm_herb", false)):
		return "charm_herb_sachet"
	if bool(flags.get("equip_charm_scroll", false)):
		return "charm_scroll_note"
	return "charm_bamboo"


static func relic_passive_for(item_id: String) -> Dictionary:
	return (RELIC_PASSIVES.get(item_id, {}) as Dictionary)


static func compute_active_relic_passives(sword_id: String, armor_id: String, charm_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for item_id: String in [sword_id, armor_id, charm_id]:
		var rp := relic_passive_for(item_id)
		if not rp.is_empty():
			out.append(rp.duplicate(true))
	return out


static func is_companion_relic_unlocked(comp_id: String, state: Dictionary, free_practice: bool) -> bool:
	if free_practice:
		return true
	var flags: Dictionary = state.get("flags", {}) if not state.is_empty() else get_sandbox_flags()
	var aff := get_stat(state, companion_affinity_key(comp_id), free_practice)
	if aff >= 40 or bool(flags.get("bond_%s_40_done" % comp_id, false)):
		return true
	match comp_id:
		"tinglan":
			return bool(flags.get("comp_relic_tinglan_unlocked", false)) or bool(flags.get("sq_tinglan_3_done", false)) or bool(flags.get("stroll_tinglan_oath_done", false))
		"xiaotang":
			return bool(flags.get("comp_relic_xiaotang_unlocked", false)) or bool(flags.get("sq_herb_3_done", false)) or bool(flags.get("stroll_xiaotang_sachet_done", false))
		"yunzhou":
			return bool(flags.get("comp_relic_yunzhou_unlocked", false)) or bool(flags.get("sq_stele_3_done", false)) or bool(flags.get("stroll_yunzhou_fan_done", false))
		"chuxi":
			return bool(flags.get("heroine_chuxi_3_done", false))
		"hongying":
			return bool(flags.get("heroine_hongying_3_done", false))
	return false


static func compute_companion_growth(comp_id: String, state: Dictionary, flags: Dictionary, free_practice: bool) -> Dictionary:
	if comp_id.begins_with("ally_"):
		return {
			"id": comp_id,
			"affinity": 60,
			"tier_idx": 2,
			"tier_label": "名宿助阵" if comp_id not in ["ally_xiaozhige", "ally_moxiaosheng"] else "并肩特援",
			"hp_bonus": 0,
			"power_bonus": 0,
			"skill_mult_bonus": 0.0,
			"heal_bonus": 0,
			"relic_unlocked": false,
			"relic": {},
		}
	var aff := get_stat(state, companion_affinity_key(comp_id), free_practice)
	var tier_idx := 0
	var tier_label := "初入同门"
	var hp_bonus := 0
	var power_bonus := 0
	var skill_mult_bonus := 0.0
	if aff >= 80:
		tier_idx = 3
		tier_label = "生死同契"
		hp_bonus = 10
		power_bonus = 3
		skill_mult_bonus = 0.10
	elif aff >= 60:
		tier_idx = 2
		tier_label = "心意相通"
		hp_bonus = 6
		power_bonus = 2
	elif aff >= 40:
		tier_idx = 1
		tier_label = "并肩试剑"
		hp_bonus = 3
		power_bonus = 1
	var relic_meta: Dictionary = (COMPANION_RELICS.get(comp_id, {}) as Dictionary).duplicate(true)
	var relic_ok := (not relic_meta.is_empty()) and is_companion_relic_unlocked(comp_id, state, free_practice)
	var heal_bonus := 0
	if relic_ok:
		hp_bonus += int(relic_meta.get("hp", 0))
		power_bonus += int(relic_meta.get("power", 0))
		skill_mult_bonus += float(relic_meta.get("skill_mult", 0.0))
		heal_bonus += int(relic_meta.get("heal_bonus", 0))
	return {
		"id": comp_id,
		"affinity": aff,
		"tier_idx": tier_idx,
		"tier_label": tier_label,
		"hp_bonus": hp_bonus,
		"power_bonus": power_bonus,
		"skill_mult_bonus": skill_mult_bonus,
		"heal_bonus": heal_bonus,
		"relic_unlocked": relic_ok,
		"relic": relic_meta,
	}


static func rarity_meta(rarity_id: String) -> Dictionary:
	return (EQUIP_RARITIES.get(rarity_id, EQUIP_RARITIES["common"]) as Dictionary)


static func set_meta_by_id(set_id: String) -> Dictionary:
	for s: Dictionary in EQUIPMENT_SETS:
		if str(s["id"]) == set_id:
			return s
	return {}


static func find_equipment_meta(slot_kind: String, item_id: String) -> Dictionary:
	var pool: Array[Dictionary] = SWORDS if slot_kind == "sword" else (ARMORS if slot_kind == "armor" else CHARMS)
	for it: Dictionary in pool:
		if str(it["id"]) == item_id:
			return it
	return pool[0] if not pool.is_empty() else {}


static func get_temper_level(flags: Dictionary, slot_kind: String) -> int:
	var lv := 0
	for i: int in range(1, 4):
		if bool(flags.get("equip_temper_%s_%d" % [slot_kind, i], false)):
			lv = i
		else:
			break
	return lv


static func temper_slot_meta(slot_kind: String, cur_level: int, state: Dictionary, flags: Dictionary, free_practice: bool) -> Dictionary:
	var label := "兵刃开锋" if slot_kind == "sword" else ("护甲织炼" if slot_kind == "armor" else "信物温养")
	var verb := "开锋" if slot_kind == "sword" else ("织炼" if slot_kind == "armor" else "温养")
	var max_lv := 3
	var stats: Dictionary = state.get("stats", {})
	var req_met := true
	var req_desc := ""
	if cur_level == 2 and not free_practice:
		match slot_kind:
			"sword":
				req_met = bool(flags.get("art_forge_won", false)) or int(stats.get("sword", 0)) >= 10
				req_desc = "3阶需炼剑胜出或剑术≥10"
			"armor":
				req_met = bool(flags.get("art_herb_won", false)) or int(stats.get("cultivation", 0)) >= 10
				req_desc = "3阶需辨药胜出或修为≥10"
			"charm":
				req_met = bool(flags.get("art_calligraphy_won", false)) or int(stats.get("understanding", 0)) >= 10
				req_desc = "3阶需书画胜出或理解≥10"
	var next_cost := 0
	if cur_level < max_lv:
		next_cost = int(TEMPER_COSTS[cur_level])
		if active_talent_id(flags) == "talent_qiaoshou":
			next_cost = maxi(20, int(round(float(next_cost) * 0.75)))
		if free_practice:
			next_cost = 0
	var silver := get_stat(state, "silver", free_practice)
	var can_temper := (cur_level < max_lv) and req_met and (free_practice or silver >= next_cost)

	var eff_summary := "未精炼"
	var next_desc := "已至宗师满阶"
	match slot_kind:
		"sword":
			if cur_level > 0:
				eff_summary = "攻+%d%s" % [cur_level, " · 破势+10%" if cur_level >= 3 else ""]
			if cur_level == 0:
				next_desc = "下阶：攻击+1"
			elif cur_level == 1:
				next_desc = "下阶：攻击再+1（共+2）"
			elif cur_level == 2:
				next_desc = "下阶：攻击再+1、破势+10%"
		"armor":
			if cur_level > 0:
				eff_summary = "血+%d%s" % [cur_level * 4, " · 减伤+1" if cur_level >= 2 else ""]
			if cur_level == 0:
				next_desc = "下阶：气血+4"
			elif cur_level == 1:
				next_desc = "下阶：气血+4、减伤+1"
			elif cur_level == 2:
				next_desc = "下阶：气血+4（共+12、减伤+1）"
		"charm":
			if cur_level > 0:
				eff_summary = "初气+%d%s" % [cur_level * 6, " · 回气+3" if cur_level >= 3 else ""]
			if cur_level == 0:
				next_desc = "下阶：初真气+6"
			elif cur_level == 1:
				next_desc = "下阶：初真气+6（共+12）"
			elif cur_level == 2:
				next_desc = "下阶：初真气+6、每回合回气+3"
	return {
		"slot": slot_kind,
		"label": label,
		"action_verb": verb,
		"level": cur_level,
		"max_level": max_lv,
		"next_cost": next_cost,
		"req_met": req_met,
		"req_desc": req_desc,
		"can_temper": can_temper,
		"effect_summary": eff_summary,
		"next_effect_desc": next_desc,
	}


static func temper_equipment_slot(state_or_flags: Dictionary, slot_kind: String, free_practice: bool, session_state: Dictionary = {}) -> Dictionary:
	var state := session_state if not session_state.is_empty() else state_or_flags
	var flags: Dictionary
	if free_practice or state.is_empty():
		flags = get_sandbox_flags()
	elif state.get("flags") is Dictionary:
		flags = state["flags"] as Dictionary
	else:
		flags = state_or_flags
	if not (slot_kind in ["sword", "armor", "charm"]):
		return {"ok": false, "message": "未知装备槽位。"}
	var cur := get_temper_level(flags, slot_kind)
	if cur >= 3:
		return {"ok": false, "message": "该槽位已达满阶（+3）。"}
	var meta := temper_slot_meta(slot_kind, cur, state, flags, free_practice)
	if not bool(meta["req_met"]):
		return {"ok": false, "message": "尚未满足精炼条件：" + str(meta["req_desc"])}
	var cost := int(meta["next_cost"])
	var silver := get_stat(state, "silver", free_practice)
	if not free_practice and silver < cost:
		return {"ok": false, "message": "钱文不足 %d 文（身上 %d 文）。" % [cost, silver]}
	if not free_practice and cost > 0:
		add_stat(state, "silver", -cost, false)
	var nxt := cur + 1
	flags["equip_temper_%s_%d" % [slot_kind, nxt]] = true
	return {
		"ok": true,
		"level": nxt,
		"message": "%s成功！升至 +%d 阶（%s）。" % [str(meta["label"]), nxt, str(meta["next_effect_desc"]).replace("下阶：", "")],
	}


static func compute_active_equipment_sets(sword_id: String, armor_id: String, charm_id: String) -> Array[Dictionary]:
	var counts: Dictionary = {}
	for pair: Array in [["sword", sword_id], ["armor", armor_id], ["charm", charm_id]]:
		var m := find_equipment_meta(str(pair[0]), str(pair[1]))
		var sid := str(m.get("set_id", ""))
		if not sid.is_empty():
			counts[sid] = int(counts.get(sid, 0)) + 1
	var out: Array[Dictionary] = []
	for sdef: Dictionary in EQUIPMENT_SETS:
		var sid := str(sdef["id"])
		var cnt := int(counts.get(sid, 0))
		if cnt <= 0:
			continue
		var max_p := int(sdef.get("max_pieces", 3))
		var tier := 3 if (max_p >= 3 and cnt >= 3) else (2 if cnt >= 2 else 0)
		var b_parts: Array[String] = []
		if tier >= 2 and not str(sdef.get("desc_2", "")).is_empty():
			b_parts.append("2件：" + str(sdef["desc_2"]))
		if tier >= 3 and not str(sdef.get("desc_3", "")).is_empty():
			b_parts.append("3件：" + str(sdef["desc_3"]))
		var next_hint := ""
		if cnt < 2:
			next_hint = "再配 1 件开启 2 件共鸣（%s）" % str(sdef.get("desc_2", ""))
		elif max_p >= 3 and cnt == 2:
			next_hint = "再配 1 件开启 3 件共鸣（%s）" % str(sdef.get("desc_3", ""))
		else:
			next_hint = "套装共鸣已全满！"
		out.append({
			"id": sid,
			"name": str(sdef["name"]),
			"count": cnt,
			"max_pieces": max_p,
			"active_tier": tier,
			"bonuses_text": " ｜ ".join(b_parts) if not b_parts.is_empty() else str(sdef.get("summary", "")),
			"next_hint": next_hint,
		})
	return out


static func compare_equipment_deltas(slot_kind: String, candidate_id: String, flags: Dictionary, _state: Dictionary = {}, _free_practice := false) -> Array[Dictionary]:
	var cur_sw := active_sword_id(flags)
	var cur_ar := active_armor_id(flags)
	var cur_ch := active_charm_id(flags)
	var cur_id := cur_sw if slot_kind == "sword" else (cur_ar if slot_kind == "armor" else cur_ch)
	if candidate_id == cur_id:
		return []
	var cand_sw := candidate_id if slot_kind == "sword" else cur_sw
	var cand_ar := candidate_id if slot_kind == "armor" else cur_ar
	var cand_ch := candidate_id if slot_kind == "charm" else cur_ch
	var cur_tot := _equip_and_set_totals(cur_sw, cur_ar, cur_ch)
	var cand_tot := _equip_and_set_totals(cand_sw, cand_ar, cand_ch)
	var labels: Array[Array] = [
		["power", "攻", ""],
		["hp", "血", ""],
		["dr", "减伤", ""],
		["move", "步数", ""],
		["start_qi", "初气", ""],
		["turn_qi", "回气", ""],
		["backstab_pct", "侧背", "%"],
		["meditate_heal", "调息血", ""],
	]
	var out: Array[Dictionary] = []
	for row: Array in labels:
		var k := str(row[0])
		var d := int(cand_tot.get(k, 0)) - int(cur_tot.get(k, 0))
		if d > 0:
			out.append({"text": "%s +%d%s" % [str(row[1]), d, str(row[2])], "positive": true})
		elif d < 0:
			out.append({"text": "%s %d%s" % [str(row[1]), d, str(row[2])], "positive": false})
	var set_diff := int(cand_tot.get("set_count", 0)) - int(cur_tot.get("set_count", 0))
	if set_diff > 0:
		out.append({"text": "套装成套 +%d" % set_diff, "positive": true})
	elif set_diff < 0:
		out.append({"text": "套装减少 %d" % set_diff, "positive": false})
	return out


static func _equip_and_set_totals(sword_id: String, armor_id: String, charm_id: String) -> Dictionary:
	var power := 0
	var hp := 0
	var dr := 0
	var move := 0
	var start_qi := 0
	var turn_qi := 0
	var backstab_pct := 0
	var meditate_heal := 0
	for pair: Array in [["sword", sword_id], ["armor", armor_id], ["charm", charm_id]]:
		var m := find_equipment_meta(str(pair[0]), str(pair[1]))
		var st: Dictionary = m.get("stats", {}) as Dictionary
		power += int(st.get("power", 0))
		hp += int(st.get("hp", 0))
		dr += int(st.get("dr", 0))
		move += int(st.get("move", 0))
		start_qi += int(st.get("start_qi", 0))
		turn_qi += int(st.get("turn_qi", 0))
		backstab_pct += int(st.get("backstab_pct", 0))
		meditate_heal += int(st.get("meditate_heal", 0))
	var active_set_count := 0
	for aset_v: Variant in compute_active_equipment_sets(sword_id, armor_id, charm_id):
		if not (aset_v is Dictionary):
			continue
		var aset := aset_v as Dictionary
		var sid_s := str(aset["id"])
		var tier_s := int(aset["active_tier"])
		if tier_s < 2:
			continue
		active_set_count += 1
		match sid_s:
			"set_songfeng":
				hp += 4
				turn_qi += 3
				if tier_s >= 3:
					dr += 1
					meditate_heal += 4
			"set_iron":
				power += 2
				if tier_s >= 3:
					hp += 8
			"set_herb":
				hp += 8
				dr += 1
			"set_cities":
				move += 1
				backstab_pct += 12
				if tier_s >= 3:
					start_qi += 15
			"set_wentian":
				power += 2
				hp += 8
			"set_taixu":
				power += 3
				hp += 10
				backstab_pct += 15
				if tier_s >= 3:
					turn_qi += 6
	return {
		"power": power,
		"hp": hp,
		"dr": dr,
		"move": move,
		"start_qi": start_qi,
		"turn_qi": turn_qi,
		"backstab_pct": backstab_pct,
		"meditate_heal": meditate_heal,
		"set_count": active_set_count,
	}


const BUILD_PRESETS: Array[Dictionary] = [
	{
		"id": "preset_songfeng_counter",
		"name": "松风稳守反击",
		"short": "稳守反击",
		"desc": "重血护体 · 受击寒霜反击 · 回气持久",
		"styles": ["style_songfeng"],
		"gongtis": ["gongti_fanji", "gongti_qingsong"],
		"companions": ["tinglan"],
		"swords": ["sword_wentian_old", "sword_forged_bronze", "sword_stream_steel", "sword_pine_wood"],
		"armors": ["armor_wentian_mantle", "armor_songfeng_vest", "armor_herb_cloak", "armor_qing_robe"],
		"charms": ["charm_wentian_seal", "charm_hupao_spring", "charm_herb_sachet", "charm_bamboo"],
		"skills": ["taixu_ward", "guiyuan_array", "tiaoyue_break", "songfeng_pierce", "palm_soft", "huilan_sweep"],
	},
	{
		"id": "preset_tingyu_flurry",
		"name": "听雨极速连斩",
		"short": "极速连斩",
		"desc": "步数身法 · 侧背强袭 · 破敌连斩再动",
		"styles": ["style_tingyu", "style_songfeng"],
		"gongtis": ["gongti_lianzhan", "gongti_huayuan", "gongti_qingsong"],
		"companions": ["yunzhou", "tinglan"],
		"swords": ["sword_autumn_star", "sword_xihu_plum", "sword_jinjiang_wave", "sword_stream_steel", "sword_pine_wood"],
		"armors": ["armor_shujin_cloud", "armor_ice_silk", "armor_silk_robe", "armor_qing_robe"],
		"charms": ["charm_taixu_mirror", "charm_longjing_jade", "charm_scroll_note", "charm_bamboo"],
		"skills": ["xieying_step", "jinglei_thunder", "fan_ink", "songfeng_pierce", "huilan_sweep", "guiyuan_array"],
	},
	{
		"id": "preset_cangya_breaker",
		"name": "苍崖重剑破罡",
		"short": "重剑破罡",
		"desc": "高攻碎盾 · 击退断蓄势 · 化元吸血持久",
		"styles": ["style_cangya", "style_songfeng"],
		"gongtis": ["gongti_huayuan", "gongti_lianzhan", "gongti_qingsong"],
		"companions": ["xiaotang", "tinglan"],
		"swords": ["sword_ferry_iron", "sword_wentian_old", "sword_forged_bronze", "sword_pine_wood"],
		"armors": ["armor_xuan_mail", "armor_wentian_mantle", "armor_songfeng_vest", "armor_qing_robe"],
		"charms": ["charm_forged_ink", "charm_wentian_seal", "charm_bamboo"],
		"skills": ["tiaoyue_break", "blade_wave", "jinglei_thunder", "huilan_sweep", "guiyuan_array", "songfeng_pierce"],
	},
]


static func apply_build_preset(preset_id: String, flags: Dictionary, state: Dictionary, free_practice: bool) -> Dictionary:
	var target: Dictionary = {}
	for p: Dictionary in BUILD_PRESETS:
		if str(p.get("id", "")) == preset_id:
			target = p
			break
	if target.is_empty():
		return {"ok": false, "message": "未找到对应流派配装方案。"}

	var chosen_sw := "sword_pine_wood"
	for sid: String in (target.get("swords", []) as Array):
		if is_sword_unlocked(sid, state, free_practice):
			equip_sword(flags, state, sid, free_practice)
			chosen_sw = sid
			break

	var chosen_ar := "armor_qing_robe"
	for aid: String in (target.get("armors", []) as Array):
		if is_armor_unlocked(aid, state, free_practice):
			equip_armor(flags, state, aid, free_practice)
			chosen_ar = aid
			break

	var chosen_ch := "charm_bamboo"
	for cid: String in (target.get("charms", []) as Array):
		if is_charm_unlocked(cid, state, free_practice):
			equip_charm(flags, state, cid, free_practice)
			chosen_ch = cid
			break

	var chosen_st := "style_songfeng"
	for stid: String in (target.get("styles", []) as Array):
		if is_style_unlocked(stid, state, free_practice):
			flags["equip_style_tingyu"] = (stid == "style_tingyu")
			flags["equip_style_cangya"] = (stid == "style_cangya")
			chosen_st = stid
			break

	var chosen_gt := "gongti_qingsong"
	for gid: String in (target.get("gongtis", []) as Array):
		if is_gongti_unlocked(gid, state, free_practice):
			select_gongti(flags, state, gid, free_practice)
			chosen_gt = gid
			break

	var chosen_cp := "tinglan"
	for cpid: String in (target.get("companions", []) as Array):
		if is_companion_unlocked(cpid, state, free_practice):
			select_companion(flags, state, cpid, free_practice)
			chosen_cp = cpid
			break

	for slot: Dictionary in MARTIAL_SLOTS:
		flags[str(slot.get("flag", ""))] = false
	var chosen_skills: Array[String] = []
	for sk_id: String in (target.get("skills", []) as Array):
		if is_martial_slot_unlocked(sk_id, state, free_practice):
			for slot: Dictionary in MARTIAL_SLOTS:
				if str(slot.get("id", "")) == sk_id:
					flags[str(slot.get("flag", ""))] = true
					chosen_skills.append(sk_id)
					break
			if chosen_skills.size() >= MAX_EQUIPPED_SKILLS:
				break
	if chosen_skills.is_empty():
		flags["loadout_songfeng"] = true
		chosen_skills.append("songfeng_pierce")

	var sw_name := str(find_equipment_meta("sword", chosen_sw).get("name", "青松木剑"))
	var st_name := "松风正剑"
	for st: Dictionary in SWORD_STYLES:
		if str(st.get("id", "")) == chosen_st:
			st_name = str(st.get("name", st_name))
			break
	var gt_name := "青松归元功"
	for g: Dictionary in GONGTIS:
		if str(g.get("id", "")) == chosen_gt:
			gt_name = str(g.get("name", gt_name))
			break
	var pname := str(target.get("name", preset_id))
	return {
		"ok": true,
		"preset_id": preset_id,
		"name": pname,
		"sword_id": chosen_sw,
		"armor_id": chosen_ar,
		"charm_id": chosen_ch,
		"style_id": chosen_st,
		"gongti_id": chosen_gt,
		"companion_id": chosen_cp,
		"skills": chosen_skills,
		"message": "已一键套用「%s」配装（%s · %s · %s）。" % [pname, sw_name, st_name, gt_name],
	}


static func compare_equipment_item(slot_kind: String, candidate_id: String, flags: Dictionary, _state: Dictionary = {}, _free_practice := false) -> String:
	var cur_id := active_sword_id(flags) if slot_kind == "sword" else (active_armor_id(flags) if slot_kind == "armor" else active_charm_id(flags))
	if candidate_id == cur_id:
		return ""
	var cur_m := find_equipment_meta(slot_kind, cur_id)
	var cand_m := find_equipment_meta(slot_kind, candidate_id)
	var cur_st: Dictionary = cur_m.get("stats", {}) as Dictionary
	var cand_st: Dictionary = cand_m.get("stats", {}) as Dictionary
	var labels: Array[Array] = [
		["power", "攻", ""],
		["hp", "血", ""],
		["dr", "减伤", ""],
		["move", "步数", ""],
		["start_qi", "初真气", ""],
		["turn_qi", "回气", ""],
		["backstab_pct", "侧背袭", "%"],
		["meditate_heal", "调息血", ""],
	]
	var diffs: Array[String] = []
	for row: Array in labels:
		var k := str(row[0])
		var d := int(cand_st.get(k, 0)) - int(cur_st.get(k, 0))
		if d > 0:
			diffs.append("%s+%d%s" % [str(row[1]), d, str(row[2])])
		elif d < 0:
			diffs.append("%s%d%s" % [str(row[1]), d, str(row[2])])
	if diffs.is_empty():
		return "与当前数值相近（特技不同）"
	return "对比当前：" + " · ".join(diffs)


static func active_companion_id(flags: Dictionary) -> String:
	for aid: String in ["ally_xiaozhige", "ally_moxiaosheng", "ally_situ_qingmo", "ally_canglan_ke", "ally_hua_qianluo", "ally_shen_qiushui", "ally_li_cangya"]:
		if bool(flags.get("companion_" + aid, false)):
			return aid
	if bool(flags.get("companion_chuxi", false)):
		return "chuxi"
	if bool(flags.get("companion_hongying", false)):
		return "hongying"
	if bool(flags.get("companion_xiaotang", false)):
		return "xiaotang"
	if bool(flags.get("companion_yunzhou", false)):
		return "yunzhou"
	return "tinglan"


static func active_heroine_weapon(comp_id: String, flags: Dictionary) -> String:
	match comp_id:
		"chuxi":
			return "umbrella" if bool(flags.get("heroine_chuxi_weapon_umbrella", false)) else "fan"
		"hongying":
			return "blades" if bool(flags.get("heroine_hongying_weapon_blades", false)) else "spear"
	return ""


static func toggle_heroine_weapon(flags: Dictionary, comp_id: String) -> Dictionary:
	match comp_id:
		"chuxi":
			var nxt := not bool(flags.get("heroine_chuxi_weapon_umbrella", false))
			flags["heroine_chuxi_weapon_umbrella"] = nxt
			var w := "umbrella" if nxt else "fan"
			var lbl := "碧荷油纸伞（点刺护阵）" if nxt else "清风折扇（风劲控场）"
			return {"ok": true, "weapon": w, "label": lbl, "message": "林楚汐已切换兵器：「%s」" % lbl}
		"hongying":
			var nxt_h := not bool(flags.get("heroine_hongying_weapon_blades", false))
			flags["heroine_hongying_weapon_blades"] = nxt_h
			var w_h := "blades" if nxt_h else "spear"
			var lbl_h := "纯双刀变式（近战爆发）" if nxt_h else "双股短刀 × 红缨长枪"
			return {"ok": true, "weapon": w_h, "label": lbl_h, "message": "祝红缨已切换兵器：「%s」" % lbl_h}
	return {"ok": false, "weapon": "", "label": "", "message": "当前助战同门无需切换双兵形态。"}


static func equipped_skill_ids(flags: Dictionary, state: Dictionary, free_practice: bool) -> Array[String]:
	var out: Array[String] = []
	for s: Dictionary in MARTIAL_SLOTS:
		var sid := str(s["id"])
		var flg := str(s["flag"])
		if bool(flags.get(flg, false)) and is_martial_slot_unlocked(sid, state, free_practice):
			out.append(sid)
			if out.size() >= MAX_EQUIPPED_SKILLS:
				break
	if out.is_empty():
		out.append("songfeng_pierce")
	return out


static func toggle_meridian(flags: Dictionary, state: Dictionary, meridian_id: String, free_practice: bool) -> Dictionary:
	for m: Dictionary in MERIDIANS:
		if str(m["id"]) != meridian_id:
			continue
		var flg := str(m["flag"])
		if bool(flags.get(flg, false)):
			flags[flg] = false
			return {"ok": true, "lit": false, "message": "已收回「%s」穴位真气。" % str(m["name"])}
		if not is_meridian_prereq_met(meridian_id, state, flags, free_practice):
			return {"ok": false, "message": "尚未满足贯通条件：" + str(m["req_desc"])}
		var avail := compute_insight_total(state, free_practice) - compute_insight_spent(flags)
		var cost := int(m["cost"])
		if avail < cost:
			return {"ok": false, "message": "可用剑心感悟不足（需 %d 点，当前余 %d 点）。通过听师父讲剑、练剑或下山见闻可增进感悟。" % [cost, avail]}
		flags[flg] = true
		return {"ok": true, "lit": true, "message": "周天贯通：「%s」已点亮！" % str(m["name"])}
	return {"ok": false, "message": "未知穴位"}


static func reset_meridians(flags: Dictionary) -> void:
	for m: Dictionary in MERIDIANS:
		flags[str(m["flag"])] = false


static func equip_sword(flags: Dictionary, state: Dictionary, sword_id: String, free_practice: bool) -> Dictionary:
	if not is_sword_unlocked(sword_id, state, free_practice):
		return {"ok": false, "message": "该名剑尚未解锁。"}
	flags["equip_sword_stream"] = (sword_id == "sword_stream_steel")
	flags["equip_sword_forged"] = (sword_id == "sword_forged_bronze")
	flags["equip_sword_iron"] = (sword_id == "sword_ferry_iron")
	flags["equip_sword_jinjiang"] = (sword_id == "sword_jinjiang_wave")
	flags["equip_sword_wentian"] = (sword_id == "sword_wentian_old")
	flags["equip_sword_autumn_star"] = (sword_id == "sword_autumn_star")
	flags["equip_sword_xihu_plum"] = (sword_id == "sword_xihu_plum")
	flags["equip_sword_chuxi_umbrella"] = (sword_id == "sword_chuxi_umbrella")
	flags["equip_sword_hongying_blades"] = (sword_id == "sword_hongying_blades")
	for s: Dictionary in SWORDS:
		if str(s["id"]) == sword_id:
			return {"ok": true, "message": "已执剑：「%s」！" % str(s["name"])}
	return {"ok": true, "message": "已切换随身名剑。"}


static func equip_armor(flags: Dictionary, state: Dictionary, armor_id: String, free_practice: bool) -> Dictionary:
	if not is_armor_unlocked(armor_id, state, free_practice):
		return {"ok": false, "message": "该护甲道袍尚未解锁。"}
	flags["equip_armor_songfeng"] = (armor_id == "armor_songfeng_vest")
	flags["equip_armor_herb"] = (armor_id == "armor_herb_cloak")
	flags["equip_armor_xuan"] = (armor_id == "armor_xuan_mail")
	flags["equip_armor_silk"] = (armor_id == "armor_silk_robe")
	flags["equip_armor_wentian"] = (armor_id == "armor_wentian_mantle")
	flags["equip_armor_ice_silk"] = (armor_id == "armor_ice_silk")
	flags["equip_armor_shujin_cloud"] = (armor_id == "armor_shujin_cloud")
	for a: Dictionary in ARMORS:
		if str(a["id"]) == armor_id:
			return {"ok": true, "message": "已披甲：「%s」！" % str(a["name"])}
	return {"ok": true, "message": "已切换护甲道袍。"}


static func equip_charm(flags: Dictionary, state: Dictionary, charm_id: String, free_practice: bool) -> Dictionary:
	if not is_charm_unlocked(charm_id, state, free_practice):
		return {"ok": false, "message": "该随身信物尚未解锁。"}
	flags["equip_charm_herb"] = (charm_id == "charm_herb_sachet")
	flags["equip_charm_scroll"] = (charm_id == "charm_scroll_note")
	flags["equip_charm_calligraphy"] = (charm_id == "charm_forged_ink")
	flags["equip_charm_longjing"] = (charm_id == "charm_longjing_jade")
	flags["equip_charm_wentian"] = (charm_id == "charm_wentian_seal")
	flags["equip_charm_taixu_mirror"] = (charm_id == "charm_taixu_mirror")
	flags["equip_charm_hupao_spring"] = (charm_id == "charm_hupao_spring")
	flags["equip_charm_chuxi_calamus"] = (charm_id == "charm_chuxi_calamus")
	flags["equip_charm_hongying_token"] = (charm_id == "charm_hongying_token")
	for c: Dictionary in CHARMS:
		if str(c["id"]) == charm_id:
			return {"ok": true, "message": "已携带信物：「%s」！" % str(c["name"])}
	return {"ok": true, "message": "已切换随身信物。"}


static func select_companion(flags: Dictionary, state: Dictionary, comp_id: String, free_practice: bool) -> Dictionary:
	if not is_companion_unlocked(comp_id, state, free_practice):
		return {"ok": false, "message": "该同门尚未结识或未达到助战条件。"}
	flags["companion_xiaotang"] = (comp_id == "xiaotang")
	flags["companion_yunzhou"] = (comp_id == "yunzhou")
	flags["companion_chuxi"] = (comp_id == "chuxi")
	flags["companion_hongying"] = (comp_id == "hongying")
	flags["companion_ally_xiaozhige"] = (comp_id == "ally_xiaozhige")
	flags["companion_ally_moxiaosheng"] = (comp_id == "ally_moxiaosheng")
	flags["companion_ally_situ_qingmo"] = (comp_id == "ally_situ_qingmo")
	flags["companion_ally_canglan_ke"] = (comp_id == "ally_canglan_ke")
	flags["companion_ally_hua_qianluo"] = (comp_id == "ally_hua_qianluo")
	flags["companion_ally_shen_qiushui"] = (comp_id == "ally_shen_qiushui")
	flags["companion_ally_li_cangya"] = (comp_id == "ally_li_cangya")
	for c: Dictionary in COMPANIONS + NGPLUS_SPECIAL_COMPANIONS:
		if str(c["id"]) == comp_id:
			return {"ok": true, "message": "已邀同门「%s」共赴阵前！" % str(c["unit_name"])}
	return {"ok": true, "message": "已切换上阵同门。"}


static func toggle_martial_slot(flags: Dictionary, state: Dictionary, slot_id: String, free_practice: bool) -> Dictionary:
	if not is_martial_slot_unlocked(slot_id, state, free_practice):
		return {"ok": false, "message": "该剑招尚未习得。"}
	var target_flag := ""
	var target_lbl := slot_id
	for s: Dictionary in MARTIAL_SLOTS:
		if str(s["id"]) == slot_id:
			target_flag = str(s["flag"])
			target_lbl = str(s["label"])
			break
	if target_flag.is_empty():
		return {"ok": false, "message": "未知剑招"}
	var cur_equipped := equipped_skill_ids(flags, state, free_practice)
	if bool(flags.get(target_flag, false)):
		if cur_equipped.size() <= 1:
			return {"ok": false, "message": "剑匣中至少需保留 1 式主动剑招。"}
		flags[target_flag] = false
		return {"ok": true, "equipped": false, "message": "已从剑匣卸下「%s」。" % target_lbl}
	if cur_equipped.size() >= MAX_EQUIPPED_SKILLS:
		return {"ok": false, "message": "剑匣最多装配 %d 式主动剑招，请先点击已入匣剑招卸下一式。" % MAX_EQUIPPED_SKILLS}
	flags[target_flag] = true
	return {"ok": true, "equipped": true, "message": "已将「%s」装入战前剑匣！" % target_lbl}


static func quick_equip_martial_slot(flags: Dictionary, state: Dictionary, slot_id: String, free_practice := false) -> Dictionary:
	if not is_martial_slot_unlocked(slot_id, state, free_practice):
		return {"ok": false, "message": "该武学尚未习得。"}
	var meta := _martial_slot_meta(slot_id)
	if meta.is_empty():
		return {"ok": false, "message": "未知武学"}
	var target_flag := str(meta["flag"])
	var target_lbl := str(meta["label"])
	if bool(flags.get(target_flag, false)):
		return {"ok": true, "equipped": true, "message": "「%s」已在战前剑匣中" % target_lbl}
	var cur_eq := equipped_skill_ids(flags, state, free_practice)
	if cur_eq.size() < MAX_EQUIPPED_SKILLS:
		flags[target_flag] = true
		return {"ok": true, "equipped": true, "message": "已将「%s」装入剑匣（%d/%d）" % [target_lbl, cur_eq.size() + 1, MAX_EQUIPPED_SKILLS]}
	for sid_keep: String in cur_eq:
		var keep_meta := _martial_slot_meta(sid_keep)
		if not keep_meta.is_empty():
			flags[str(keep_meta["flag"])] = true
	var swapped_id := cur_eq[cur_eq.size() - 1]
	var swapped_meta := _martial_slot_meta(swapped_id)
	if not swapped_meta.is_empty():
		flags[str(swapped_meta["flag"])] = false
	flags[target_flag] = true
	return {
		"ok": true,
		"equipped": true,
		"swapped_out": swapped_id,
		"message": "已替下「%s」，将「%s」装入剑匣（可按 [K] 随时调整）" % [str(swapped_meta.get("label", swapped_id)), target_lbl],
	}


static func _apply_skill_discount(skill: Dictionary, discount: int, sources: PackedStringArray) -> void:
	if discount <= 0:
		return
	var base := int(skill["qi"])
	var cost := maxi(5, base - discount)
	skill["qi"] = cost
	var amount := "%d真气（基础%d，%s减%d）" % [cost, base, "、".join(sources), base - cost]
	skill["desc"] = str(skill["desc"]).replace("%d真气" % base, amount)


static func compute_combat_profile(state: Dictionary, free_practice: bool) -> Dictionary:
	var flags: Dictionary = get_sandbox_flags() if (free_practice or state.is_empty()) else state.get("flags", {})
	var sword_id := active_sword_id(flags)
	if not is_sword_unlocked(sword_id, state, free_practice):
		sword_id = "sword_pine_wood"
	var armor_id := active_armor_id(flags)
	if not is_armor_unlocked(armor_id, state, free_practice):
		armor_id = "armor_qing_robe"
	var charm_id := active_charm_id(flags)
	if not is_charm_unlocked(charm_id, state, free_practice):
		charm_id = "charm_bamboo"
	var comp_id := active_companion_id(flags)
	if not is_companion_unlocked(comp_id, state, free_practice):
		comp_id = "tinglan"

	var bonus_hp := 0
	var bonus_power := 0
	var bonus_start_qi := 0
	var bonus_turn_qi := 0
	var bonus_meditate_qi := 0
	var bonus_meditate_heal := 0
	var bonus_move_range := 0
	var damage_reduction := 0
	var cooldown_reduction := 0
	var backstab_bonus_pct := 0.0
	var pierce_break_mult := 1.0
	var ultimate_mult := 1.0
	var qi_discount_sources := PackedStringArray()
	var basic_extra_qi := 0
	var extra_shield_shatter := 0
	var first_cast_qi_refund := 0
	var low_hp_surge_mult := 1.0
	var elixir_potency_mult := 1.0

	# Cultivation raw stat subtle scaling in campaign
	if not free_practice and not state.is_empty():
		var stats: Dictionary = state.get("stats", {})
		bonus_hp += mini(8, int(stats.get("cultivation", 0)) / 4)
		bonus_power += mini(3, int(stats.get("sword", 0)) / 6)

	if bool(flags.get("shop_cd_tassel_bought", false)):
		bonus_power += 1
	if bool(flags.get("sq_herb_3_done", false)):
		bonus_hp += 8
	if bool(flags.get("sq_tinglan_3_done", false)):
		bonus_power += 1
	if bool(flags.get("shop_shushan_manual_bought", false)):
		bonus_start_qi += 15
	if bool(flags.get("art_forge_won", false)):
		bonus_power += 1
	if bool(flags.get("art_forge_master", false)):
		bonus_power += 1
	if bool(flags.get("art_calligraphy_won", false)):
		bonus_start_qi += 10
	if bool(flags.get("art_calligraphy_master", false)):
		backstab_bonus_pct += 0.10
	if bool(flags.get("art_fishing_won", false)):
		bonus_hp += 6
	if bool(flags.get("art_fishing_master", false)):
		bonus_hp += 6
	if bool(flags.get("craft_manual_owned", false)):
		bonus_start_qi += 10
	if bool(flags.get("bond_tinglan_40_done", false)):
		damage_reduction += 1
		bonus_start_qi += 10
	if bool(flags.get("bond_tinglan_80_done", false)):
		bonus_power += 2
		bonus_hp += 6
	if bool(flags.get("bond_xiaotang_80_done", false)):
		bonus_hp += 10
		elixir_potency_mult += 0.25
	if bool(flags.get("bond_yunzhou_60_done", false)):
		backstab_bonus_pct += 0.10
	if bool(flags.get("bond_yunzhou_80_done", false)):
		cooldown_reduction += 1
		bonus_start_qi += 15
	if bool(flags.get("tod_enc_night_corridor_done", false)):
		bonus_start_qi += 12
	if bool(flags.get("curio_morning_tea_bought", false)):
		bonus_turn_qi += 4
	if bool(flags.get("curio_noon_whetstone_bought", false)):
		bonus_power += 1
	if bool(flags.get("curio_dusk_talisman_bought", false)):
		backstab_bonus_pct += 0.10
		bonus_start_qi += 10
	if bool(flags.get("sq_fake_herb_3_done", false)):
		damage_reduction += 1
	if bool(flags.get("sq_drunk_elder_3_done", false)):
		bonus_power += 1
	if bool(flags.get("sq_plague_aid_3_done", false)):
		bonus_hp += 12
	if bool(flags.get("tourney_round_2_won", false)):
		bonus_power += 1
		bonus_hp += 8
	if bool(flags.get("tourney_round_3_won", false)):
		bonus_power += 1
		bonus_start_qi += 15
	if bool(flags.get("spar_rival_duel_won", false)):
		bonus_power += 1
		backstab_bonus_pct += 0.10
	if bool(flags.get("workshop_iron_sword_crafted", false)):
		bonus_power += 2
		extra_shield_shatter += 1
	if bool(flags.get("workshop_jiuzhuan_crafted", false)):
		bonus_hp += 6
	if bool(flags.get("workshop_lanting_scroll_owned", false)):
		bonus_start_qi += 8
	if bool(flags.get("workshop_tactics_map_crafted", false)):
		bonus_start_qi += 12
		backstab_bonus_pct += 0.10
	if bool(flags.get("spar_duo_masters_won", false)):
		bonus_power += 2
		bonus_hp += 8
		bonus_start_qi += 10
	if bool(flags.get("shop_fair_blade_scroll_bought", false)):
		bonus_power += 2
		pierce_break_mult += 0.10
	if bool(flags.get("shop_fair_jade_gift_bought", false)):
		bonus_start_qi += 10
	var has_chengdu_relic := bool(flags.get("month_relic_chengdu", false))
	var has_hangzhou_relic := bool(flags.get("month_relic_hangzhou", false))
	if has_chengdu_relic:
		bonus_power += 2
		pierce_break_mult += 0.10
	if has_hangzhou_relic:
		bonus_start_qi += 15
		bonus_meditate_heal += 4

	var dual_city_bonuses: Array[String] = []
	if not free_practice and ResourceLoader.exists("res://scripts/chapter1/chengdu_bashu_views_director.gd") and ResourceLoader.exists("res://scripts/chapter1/westlake_ten_views_director.gd"):
		var cd_cls := load("res://scripts/chapter1/chengdu_bashu_views_director.gd") as GDScript
		var hz_cls := load("res://scripts/chapter1/westlake_ten_views_director.gd") as GDScript
		var cd_sum: Dictionary = cd_cls.call("chengdu_quest_summary", flags) as Dictionary if cd_cls != null else {}
		var hz_sum: Dictionary = hz_cls.call("hangzhou_quest_summary", flags) as Dictionary if hz_cls != null else {}
		var cd_main := int(cd_sum.get("main_cleared", 0))
		var cd_v := int(cd_sum.get("both_done", 0))
		var hz_main := int(hz_sum.get("main_cleared", 0))
		var hz_v := int(hz_sum.get("both_done", 0))
		if cd_main > 0:
			bonus_power += mini(3, cd_main)
			dual_city_bonuses.append("锦官试剑 +%d攻" % mini(3, cd_main))
		if cd_v >= 3:
			bonus_hp += 6
			extra_shield_shatter += 1
			dual_city_bonuses.append("巴蜀风物 +6血·破盾+1")
		if cd_main >= 5:
			bonus_hp += 8
			bonus_power += 2
			dual_city_bonuses.append("锦官五幕贯通 +8血+2攻")
		if hz_main > 0:
			var hz_qi := mini(9, hz_main * 3)
			bonus_turn_qi += hz_qi
			dual_city_bonuses.append("临安悟剑 +%d回气" % hz_qi)
		if hz_v >= 3:
			bonus_start_qi += 15
			bonus_meditate_heal += 2
			dual_city_bonuses.append("西湖十景 +15初气+2调息")
		if hz_main >= 5:
			bonus_turn_qi += 8
			damage_reduction += 1
			dual_city_bonuses.append("西湖五幕贯通 +8回气·减伤1")
	var has_cross_city_seal := bool(flags.get("cross_city_seal_earned", false))
	if has_cross_city_seal:
		bonus_power += 2
		bonus_hp += 8
		bonus_start_qi += 15

	var talent_id := active_talent_id(flags)
	var talent_meta := active_talent_meta(flags)
	var start_ward_turns := 0
	match talent_id:
		"talent_boji":
			bonus_power += 2
			bonus_hp += 6
			pierce_break_mult += 0.20
		"talent_fengliu":
			bonus_start_qi += 10
		"talent_jixia":
			start_ward_turns = 2
			damage_reduction += 1
			bonus_meditate_heal += 3
		"talent_qinggong":
			bonus_move_range += 1
			backstab_bonus_pct += 0.20
			qi_discount_sources.append(str(talent_meta["name"]))

	var mood_val := get_stat(state, "mood", free_practice)
	if mood_val >= 70:
		bonus_start_qi += 10
	elif mood_val <= 30:
		bonus_start_qi -= 10
	var silver_val := get_stat(state, "silver", free_practice)
	var gongti := gongti_passive(flags)
	var gongti_id := str(gongti.get("id", "gongti_qingsong"))
	var lianzhan_enabled := (gongti_id == "gongti_lianzhan")
	var counter_enabled := (gongti_id == "gongti_fanji")
	var lifesteal_pct := 0.25 if gongti_id == "gongti_huayuan" else 0.0
	var double_strike_enabled := (gongti_id == "gongti_huayuan")
	if gongti_id == "gongti_qingsong":
		var any_meridian_lit := false
		for gm: Dictionary in MERIDIANS:
			if bool(flags.get(str(gm["flag"]), false)):
				any_meridian_lit = true
				break
		if free_practice or any_meridian_lit or get_stat(state, "cultivation", free_practice) >= 6:
			bonus_turn_qi += 6
			damage_reduction += 1
			bonus_power += 1
		else:
			bonus_turn_qi += 2
	elif gongti_id == "gongti_fanji":
		damage_reduction += 1

	var style_id := active_style_id(flags)
	if not is_style_unlocked(style_id, state, free_practice):
		style_id = "style_songfeng"
	var style_meta := SWORD_STYLES[0]
	for st_m: Dictionary in SWORD_STYLES:
		if str(st_m["id"]) == style_id:
			style_meta = st_m
			break
	var style_followup_pct := 0.0
	var style_heavy_flaw := false
	var sig_unlocked := is_style_signature_unlocked(style_id, state, free_practice)
	match style_id:
		"style_songfeng":
			if sig_unlocked:
				bonus_hp += 4
				damage_reduction += 1
				bonus_turn_qi += 4
				start_ward_turns = maxi(start_ward_turns, 1)
			else:
				bonus_hp += 2
				bonus_turn_qi += 2
		"style_tingyu":
			bonus_move_range += 1
			backstab_bonus_pct += 0.18
			qi_discount_sources.append(str(style_meta["name"]))
			style_followup_pct = 0.35
		"style_cangya":
			bonus_power += 3
			pierce_break_mult += 0.20
			extra_shield_shatter += 1
			style_heavy_flaw = true

	if bool(flags.get("workshop_songfeng_tassel_crafted", false)):
		bonus_hp += 4
		if style_id == "style_songfeng":
			damage_reduction += 1
			bonus_meditate_heal += 4
	if bool(flags.get("workshop_tingyu_scabbard_crafted", false)):
		bonus_start_qi += 10
		if style_id == "style_tingyu":
			style_followup_pct += 0.15
			backstab_bonus_pct += 0.10
	if bool(flags.get("workshop_cangya_weight_crafted", false)):
		bonus_power += 1
		if style_id == "style_cangya":
			bonus_power += 2
			extra_shield_shatter += 1

	var combo_unlocked := comp_id.begins_with("ally_") or bool(flags.get("combo_%s_unlocked" % comp_id, false)) or get_stat(state, companion_affinity_key(comp_id), free_practice) >= 60
	var combo_skill: Dictionary = (COMBO_SKILLS[comp_id] as Dictionary).duplicate(true) if (combo_unlocked and COMBO_SKILLS.has(comp_id)) else {}
	var bond60_flag := "bond_%s_60_done" % comp_id
	if not combo_skill.is_empty() and (bool(flags.get("stroll_combo_%s" % comp_id, false)) or bool(flags.get(bond60_flag, false))):
		combo_skill["bond_boosted"] = true
		if combo_skill.has("heal"):
			combo_skill["heal"] = int(combo_skill["heal"]) + 4
		else:
			combo_skill["power_mult"] = float(combo_skill.get("power_mult", 1.5)) + 0.25
	var oath_meta: Dictionary = BOND_OATH_SCENES.get(comp_id, {}) as Dictionary
	var oath_flag := str(oath_meta.get("flag", ""))
	var oath_ok := not oath_flag.is_empty() and (bool(flags.get(oath_flag, false)) or (bool(flags.get("ngplus_inherited", false)) and bool(get_sandbox_flags().get(oath_flag, false))))
	if not combo_skill.is_empty() and oath_ok:
		combo_skill["awakened"] = true
		combo_skill["label"] = str(oath_meta.get("awaken_label", combo_skill.get("label", "")))
		combo_skill["desc"] = str(oath_meta.get("awaken_desc", combo_skill.get("desc", "")))
		combo_skill["qi"] = 35
		combo_skill["mult"] = float(combo_skill.get("mult", 1.5)) + 0.35
		combo_skill["shatter_shield"] = true
		if combo_skill.has("heal"):
			combo_skill["heal"] = int(combo_skill["heal"]) + 6
			combo_skill["ward"] = true

	var yb_comp := 0
	for bi: int in range(1, 5):
		if bool(flags.get("yr_bond_%s_%d" % [comp_id, bi], false)):
			yb_comp += 1
	var yb_total := 0
	for cid_y: String in ["tinglan", "xiaotang", "yunzhou"]:
		for bi2: int in range(1, 5):
			if bool(flags.get("yr_bond_%s_%d" % [cid_y, bi2], false)):
				yb_total += 1
	var year_bond_tier := maxi(yb_comp, mini(4, int(yb_total / 2)))

	var insc_id := active_inscription_id(flags)
	var insc_name := ""
	var insc_desc := ""
	if not insc_id.is_empty() and is_inscription_unlocked(insc_id, flags, free_practice):
		var imeta := inscription_meta(insc_id)
		insc_name = str(imeta.get("name", ""))
		insc_desc = str(imeta.get("effect_desc", ""))
		match insc_id:
			"insc_pojun":
				pierce_break_mult += 0.25
				extra_shield_shatter += 1
				bonus_power += 1
			"insc_xingyun":
				bonus_move_range += 1
				qi_discount_sources.append(insc_name)
				backstab_bonus_pct += 0.12
			"insc_qingxin":
				bonus_turn_qi += 6
				first_cast_qi_refund += 8
				bonus_meditate_heal += 4
			"insc_leiting":
				bonus_power += 2
				ultimate_mult += 0.18
	else:
		insc_id = ""

	# Meridians
	var lit_meridians: Array[String] = []
	if bool(flags.get("meridian_qihai", false)):
		lit_meridians.append("气海")
		bonus_start_qi += 20
		bonus_turn_qi += 5
		bonus_hp += 4
	if bool(flags.get("meridian_zhongting", false)):
		lit_meridians.append("中庭")
		bonus_meditate_qi += 10
		bonus_meditate_heal += 3
		damage_reduction += 1
	if bool(flags.get("meridian_guanyuan", false)):
		lit_meridians.append("关元")
		bonus_move_range += 1
	if bool(flags.get("meridian_shenmen", false)):
		lit_meridians.append("神门")
		bonus_power += 2
		pierce_break_mult += 0.15
	if bool(flags.get("meridian_lingtai", false)):
		lit_meridians.append("灵台")
		backstab_bonus_pct += 0.15
		cooldown_reduction += 1
	if bool(flags.get("meridian_tianchong", false)):
		lit_meridians.append("天冲")
		first_cast_qi_refund += 10
		low_hp_surge_mult = 1.25

	# Sword
	var sword_name := "青松木剑"
	for s: Dictionary in SWORDS:
		if str(s["id"]) == sword_id:
			sword_name = str(s["name"])
			break
	match sword_id:
		"sword_pine_wood":
			bonus_hp += 2
			basic_extra_qi += 5
		"sword_stream_steel":
			bonus_power += 2
			qi_discount_sources.append(sword_name)
		"sword_forged_bronze":
			bonus_power += 3 + (1 if bool(flags.get("art_forge_master", false)) else 0)
			first_cast_qi_refund += 5
		"sword_ferry_iron":
			bonus_power += 3
			extra_shield_shatter += 1
		"sword_jinjiang_wave":
			bonus_power += 3
			bonus_turn_qi += 4
			pierce_break_mult += 0.15
		"sword_wentian_old":
			bonus_power += 4
			bonus_hp += 6
			ultimate_mult += 0.20
		"sword_autumn_star":
			bonus_power += 4
			bonus_move_range += 1
			backstab_bonus_pct += 0.18
			qi_discount_sources.append(sword_name)
		"sword_xihu_plum":
			bonus_power += 4
			bonus_start_qi += 15
			backstab_bonus_pct += 0.15
			qi_discount_sources.append(sword_name)

	# Armor
	var armor_name := "听雨青衫"
	for a: Dictionary in ARMORS:
		if str(a["id"]) == armor_id:
			armor_name = str(a["name"])
			break
	match armor_id:
		"armor_qing_robe":
			bonus_hp += 2
			bonus_meditate_heal += 2
		"armor_songfeng_vest":
			bonus_hp += 6
			damage_reduction += 1
		"armor_herb_cloak":
			bonus_hp += 8
			elixir_potency_mult += 0.20
			bonus_meditate_heal += 3
		"armor_xuan_mail":
			bonus_hp += 10
			damage_reduction += 2
			start_ward_turns = maxi(start_ward_turns, 1)
		"armor_silk_robe":
			bonus_hp += 8
			bonus_move_range += 1
			backstab_bonus_pct += 0.10
		"armor_wentian_mantle":
			bonus_hp += 14
			damage_reduction += 2
			bonus_turn_qi += 5
			start_ward_turns = maxi(start_ward_turns, 2)
		"armor_ice_silk":
			bonus_hp += 12
			damage_reduction += 2
			bonus_turn_qi += 4
			elixir_potency_mult += 0.25
		"armor_shujin_cloud":
			bonus_hp += 12
			bonus_move_range += 1
			backstab_bonus_pct += 0.16
			damage_reduction += 1

	# Charm
	var charm_name := "听雨竹牌"
	for c: Dictionary in CHARMS:
		if str(c["id"]) == charm_id:
			charm_name = str(c["name"])
			break
	match charm_id:
		"charm_bamboo":
			bonus_turn_qi += 4
		"charm_herb_sachet":
			bonus_hp += 6
			elixir_potency_mult += 0.35
		"charm_scroll_note":
			bonus_start_qi += 15
			backstab_bonus_pct += 0.10
		"charm_forged_ink":
			bonus_start_qi += 18
			backstab_bonus_pct += 0.12
		"charm_longjing_jade":
			bonus_start_qi += 20
			bonus_meditate_heal += 4
			qi_discount_sources.append(charm_name)
		"charm_wentian_seal":
			bonus_start_qi += 20
			first_cast_qi_refund += 8
			ultimate_mult += 0.15
		"charm_taixu_mirror":
			bonus_start_qi += 22
			cooldown_reduction += 1
			first_cast_qi_refund += 8
		"charm_hupao_spring":
			bonus_hp += 8
			bonus_turn_qi += 6
			bonus_meditate_heal += 6
			elixir_potency_mult += 0.20

	# Slot Tempering Bonuses
	var sword_temper := get_temper_level(flags, "sword")
	var armor_temper := get_temper_level(flags, "armor")
	var charm_temper := get_temper_level(flags, "charm")
	if sword_temper > 0:
		bonus_power += sword_temper
		if sword_temper >= 3:
			pierce_break_mult += 0.10
	if armor_temper > 0:
		bonus_hp += armor_temper * 4
		if armor_temper >= 2:
			damage_reduction += 1
	if charm_temper > 0:
		bonus_start_qi += charm_temper * 6
		if charm_temper >= 3:
			bonus_turn_qi += 3

	# Equipment Set Resonance Bonuses
	var active_sets := compute_active_equipment_sets(sword_id, armor_id, charm_id)
	var active_set_labels: Array[String] = []
	for aset: Dictionary in active_sets:
		var sid_s := str(aset["id"])
		var tier_s := int(aset["active_tier"])
		if tier_s < 2:
			continue
		active_set_labels.append("%s(%d/%d)" % [str(aset["name"]), int(aset["count"]), int(aset["max_pieces"])])
		match sid_s:
			"set_songfeng":
				bonus_hp += 4
				bonus_turn_qi += 3
				if tier_s >= 3:
					damage_reduction += 1
					bonus_meditate_heal += 4
			"set_iron":
				bonus_power += 2
				extra_shield_shatter += 1
				if tier_s >= 3:
					bonus_hp += 8
					pierce_break_mult += 0.15
			"set_herb":
				bonus_hp += 8
				elixir_potency_mult += 0.25
				damage_reduction += 1
			"set_cities":
				bonus_move_range += 1
				backstab_bonus_pct += 0.12
				if tier_s >= 3:
					bonus_start_qi += 15
					cooldown_reduction += 1
			"set_wentian":
				bonus_power += 2
				bonus_hp += 8
				first_cast_qi_refund += 8
				if tier_s >= 3:
					ultimate_mult += 0.20
					start_ward_turns = maxi(start_ward_turns, 2)
			"set_taixu":
				bonus_power += 3
				bonus_hp += 10
				backstab_bonus_pct += 0.15
				if tier_s >= 3:
					bonus_turn_qi += 6
					ultimate_mult += 0.25
					start_ward_turns = maxi(start_ward_turns, 2)
	var set_summary_text := " · ".join(active_set_labels) if not active_set_labels.is_empty() else "未成套"
	var sword_disp := "%s%s" % [sword_name, (" +%d" % sword_temper) if sword_temper > 0 else ""]
	var armor_disp := "%s%s" % [armor_name, (" +%d" % armor_temper) if armor_temper > 0 else ""]
	var charm_disp := "%s%s" % [charm_name, (" +%d" % charm_temper) if charm_temper > 0 else ""]
	var equip_summary_text := "剑：%s ｜ 甲：%s ｜ 佩：%s%s" % [
		sword_disp, armor_disp, charm_disp,
		(" 【%s】" % set_summary_text) if not active_set_labels.is_empty() else ""
	]

	var active_relic_passives := compute_active_relic_passives(sword_id, armor_id, charm_id)
	var comp_growth := compute_companion_growth(comp_id, state, flags, free_practice)
	var comp_name := "沈听岚 · 寒霜护阵"
	var comp_unit_name := "沈听岚"
	var comp_hp := 24
	var comp_reach := 1
	for cmp: Dictionary in COMPANIONS + NGPLUS_SPECIAL_COMPANIONS:
		if str(cmp["id"]) == comp_id:
			comp_name = str(cmp["name"])
			comp_unit_name = str(cmp["unit_name"])
			comp_hp = int(cmp["hp"]) + int(comp_growth.get("hp_bonus", 0))
			comp_reach = int(cmp["reach"])
			break
	var comp_relic_active := (comp_growth.get("relic", {}) as Dictionary).duplicate(true) if bool(comp_growth.get("relic_unlocked", false)) else {}

	var qi_discount_agile := 5 * qi_discount_sources.size()
	var skill_ids := equipped_skill_ids(flags, state, free_practice)
	var skill_defs: Array[Dictionary] = []
	for sid: String in skill_ids:
		for sdef: Dictionary in MARTIAL_SLOTS:
			if str(sdef["id"]) == sid:
				var copy := sdef.duplicate(true)
				var mastery := skill_mastery_info(state, sid, free_practice)
				copy["mastery_rank"] = int(mastery["rank"])
				copy["mastery_label"] = str(mastery["label"])
				copy["mult"] = float(copy.get("mult", 1.0)) + float(mastery["mult_bonus"])
				var m_qi_disc := int(mastery["qi_discount"])
				var sources := PackedStringArray()
				if sid in ["songfeng_pierce", "huilan_sweep", "xieying_step"]:
					sources = qi_discount_sources.duplicate()
				var discount := 5 * sources.size() + m_qi_disc
				if m_qi_disc > 0:
					sources.append("熟练度")
				_apply_skill_discount(copy, discount, sources)
				if int(copy.get("cd", 0)) > 0 and cooldown_reduction > 0:
					copy["cd"] = maxi(1, int(copy["cd"]) - cooldown_reduction)
				skill_defs.append(copy)
				break

	var sig_skill: Dictionary = (style_meta.get("signature_skill", {}) as Dictionary).duplicate(true) if sig_unlocked else {}
	var sig_locked_hint := "" if sig_unlocked else "剑术达 7 或修为达 6 领悟「★松风守势」"
	if not sig_skill.is_empty():
		if style_id == "style_tingyu" and qi_discount_agile > 0:
			_apply_skill_discount(sig_skill, 5, PackedStringArray([str(style_meta["name"])]))
		if int(sig_skill.get("cd", 0)) > 0 and cooldown_reduction > 0:
			sig_skill["cd"] = maxi(1, int(sig_skill["cd"]) - cooldown_reduction)

	var unlocked_skill_count := 0
	for s_cnt: Dictionary in MARTIAL_SLOTS:
		if is_martial_slot_unlocked(str(s_cnt["id"]), state, free_practice):
			unlocked_skill_count += 1
	var total_attr := 30 if free_practice else (get_stat(state, "sword", false) + get_stat(state, "cultivation", false) + get_stat(state, "understanding", false))
	var martial_realm := "初涉剑途"
	if total_attr >= 48 or unlocked_skill_count >= 9:
		martial_realm = "剑心通明"
	elif total_attr >= 32 or unlocked_skill_count >= 7:
		martial_realm = "融会贯通"
	elif total_attr >= 18 or unlocked_skill_count >= 5:
		martial_realm = "登堂入室"
	elif total_attr >= 8 or unlocked_skill_count >= 3:
		martial_realm = "略有小成"
	elif unlocked_skill_count >= 2 or total_attr >= 3:
		martial_realm = "初入门径"
	var next_skill_hint := next_martial_unlock_hint(state, free_practice)

	var elixirs := compute_elixir_charges(state, free_practice)
	var total_elixirs := int(elixirs.get("elixir_heal_dew", 0)) + int(elixirs.get("elixir_qi_dew", 0)) + int(elixirs.get("elixir_surge_powder", 0))
	var insight_total := compute_insight_total(state, free_practice)
	var insight_spent := compute_insight_spent(flags)
	var tianshu_arts := unlocked_tianshu_list(state, free_practice)

	return {
		"free_practice": free_practice,
		"sword_id": sword_id,
		"sword_name": sword_name,
		"armor_id": armor_id,
		"armor_name": armor_name,
		"charm_id": charm_id,
		"charm_name": charm_name,
		"sword_temper": sword_temper,
		"armor_temper": armor_temper,
		"charm_temper": charm_temper,
		"active_sets": active_sets,
		"active_relic_passives": active_relic_passives,
		"set_summary_text": set_summary_text,
		"equip_summary_text": equip_summary_text,
		"companion_id": comp_id,
		"chuxi_weapon": active_heroine_weapon("chuxi", flags),
		"hongying_weapon": active_heroine_weapon("hongying", flags),
		"heroine_weapon": active_heroine_weapon(comp_id, flags),
		"companion_name": comp_name,
		"companion_unit_name": comp_unit_name,
		"companion_hp": comp_hp,
		"companion_reach": comp_reach,
		"companion_power_bonus": int(comp_growth.get("power_bonus", 0)),
		"companion_skill_mult": float(comp_growth.get("skill_mult_bonus", 0.0)),
		"companion_heal_bonus": int(comp_growth.get("heal_bonus", 0)),
		"companion_growth": comp_growth,
		"companion_relic": comp_relic_active,
		"lit_meridians": lit_meridians,
		"insight_total": insight_total,
		"insight_spent": insight_spent,
		"insight_available": maxi(0, insight_total - insight_spent),
		"bonus_hp": bonus_hp,
		"bonus_power": bonus_power,
		"start_qi": clampi(65 + bonus_start_qi, 20, 100),
		"turn_qi": 12 + bonus_turn_qi,
		"meditate_qi": 25 + bonus_meditate_qi,
		"meditate_heal": bonus_meditate_heal,
		"move_range": 2 + bonus_move_range,
		"damage_reduction": damage_reduction,
		"cooldown_reduction": cooldown_reduction,
		"backstab_bonus_pct": backstab_bonus_pct,
		"pierce_break_mult": pierce_break_mult,
		"ultimate_mult": ultimate_mult,
		"basic_extra_qi": basic_extra_qi,
		"extra_shield_shatter": extra_shield_shatter,
		"first_cast_qi_refund": first_cast_qi_refund,
		"low_hp_surge_mult": low_hp_surge_mult,
		"elixir_potency_mult": elixir_potency_mult,
		"elixirs": elixirs,
		"total_elixirs": total_elixirs,
		"equipped_skill_ids": skill_ids,
		"equipped_skills": skill_defs,
		"unlocked_skill_count": unlocked_skill_count,
		"total_skill_count": MARTIAL_SLOTS.size(),
		"martial_realm": martial_realm,
		"next_skill_hint": next_skill_hint,
		"signature_locked_hint": sig_locked_hint,
		"wentian_inherited": bool(flags.get("wentian_sword_inherited", false)),
		"gongti_id": gongti_id,
		"gongti_name": str(gongti.get("name", "青松归元功")),
		"gongti_desc": str(gongti.get("desc", "")),
		"talent_id": talent_id,
		"talent_name": str(talent_meta.get("name", "武学通才")),
		"talent_desc": str(talent_meta.get("desc", "")),
		"start_ward_turns": start_ward_turns,
		"tianshu_arts": tianshu_arts,
		"lianzhan_enabled": lianzhan_enabled,
		"counter_enabled": counter_enabled,
		"lifesteal_pct": lifesteal_pct,
		"double_strike_enabled": double_strike_enabled,
		"mood": mood_val,
		"silver": silver_val,
		"combo_skill": combo_skill,
		"year_bond_tier": year_bond_tier,
		"style_id": style_id,
		"style_name": str(style_meta.get("name", "松风正剑")),
		"style_short": str(style_meta.get("short", "松风")),
		"style_archetype": str(style_meta.get("archetype", "稳守反击")),
		"style_battle_tag": str(style_meta.get("battle_tag", "松风正剑 · 稳守")),
		"style_desc": str(style_meta.get("effect_desc", "")),
		"style_accent_hex": str(style_meta.get("accent_hex", "#66e2b4")),
		"style_banner_bg": str(style_meta.get("banner_bg_hex", "#163b2f")),
		"style_seal_text": str(style_meta.get("seal_text", "松风")),
		"signature_skill": sig_skill,
		"style_followup_pct": style_followup_pct,
		"style_heavy_flaw": style_heavy_flaw,
		"style_songfeng_duet_discount": bool(style_meta.get("style_songfeng_duet_discount", style_id == "style_songfeng")),
		"style_tingyu_whiff_riposte": bool(style_meta.get("style_tingyu_whiff_riposte", style_id == "style_tingyu")),
		"style_cangya_crash_rebound": bool(style_meta.get("style_cangya_crash_rebound", style_id == "style_cangya")),
		"month_relic_chengdu": has_chengdu_relic,
		"month_relic_hangzhou": has_hangzhou_relic,
		"dual_city_bonuses": dual_city_bonuses,
		"cross_city_seal_earned": has_cross_city_seal,
		"master_mode": bool(flags.get("month_master_mode", false)),
		"legacy_inherited": bool(flags.get("month_legacy_inherited", false)),
		"inscription_id": insc_id,
		"inscription_name": insc_name,
		"inscription_desc": insc_desc,
	}


static func apply_profile_to_board(board: RefCounted, profile: Dictionary) -> void:
	if board == null or profile.is_empty():
		return
	board.set_meta("chapter1_build", profile.duplicate(true))
	var units_val: Variant = board.get("units")
	if not (units_val is Array):
		return
	var units: Array = units_val
	if units.is_empty() or not (units[0] is Dictionary):
		return
	var hero: Dictionary = units[0]
	if hero.has("max_hp") and hero.has("hp"):
		if not hero.has("_base_max_hp"):
			hero["_base_max_hp"] = int(hero["max_hp"])
			hero["_base_hp"] = int(hero["hp"])
		var bhp := int(hero["_base_max_hp"])
		var add_hp := int(profile.get("bonus_hp", 0))
		hero["max_hp"] = bhp + add_hp
		if int(board.get("tick") if board.get("tick") != null else 0) == 0:
			hero["hp"] = int(hero["_base_hp"]) + add_hp
		else:
			hero["hp"] = mini(int(hero["max_hp"]), int(hero["hp"]))
	if hero.has("power"):
		if not hero.has("_base_power"):
			hero["_base_power"] = int(hero["power"])
		hero["power"] = int(hero["_base_power"]) + int(profile.get("bonus_power", 0))
	hero["_auto_elixir_ready"] = int((profile.get("elixirs", {}) as Dictionary).get("elixir_heal_dew", 0)) > 0
	hero["_damage_reduction"] = int(profile.get("damage_reduction", 0))

	if units.size() > 1 and units[1] is Dictionary:
		var ally: Dictionary = units[1]
		if int(ally.get("team", 1)) == 0 and not bool(ally.get("cargo", false)) and (str(ally.get("id", "")) in ["tinglan", "xiaotang", "yunzhou", "chuxi", "hongying"] or str(ally.get("id", "")).begins_with("ally_")):
			var comp_id := str(profile.get("companion_id", "tinglan"))
			var spar_tgt := str(board.get_meta("fellow_spar_target")) if board.has_meta("fellow_spar_target") else ""
			var active_reach := int(profile.get("companion_reach", 1))
			var active_uname := str(profile.get("companion_unit_name", ""))
			for c_row: Dictionary in COMPANIONS + NGPLUS_SPECIAL_COMPANIONS:
				if str(c_row.get("id", "")) == comp_id:
					if active_uname.is_empty() or (comp_id != "tinglan" and active_uname == "沈听岚"):
						active_uname = str(c_row.get("unit_name", "沈听岚"))
						active_reach = int(c_row.get("reach", active_reach))
					break
			if active_uname.is_empty():
				active_uname = "沈听岚"
			if not spar_tgt.is_empty() and comp_id == spar_tgt:
				comp_id = "xiaotang" if spar_tgt == "tinglan" else "tinglan"
				active_uname = "唐小棠" if comp_id == "xiaotang" else "沈听岚"
				active_reach = 2 if comp_id == "xiaotang" else 1
			ally["id"] = comp_id
			ally["name"] = active_uname
			match comp_id:
				"xiaotang":
					ally["short_name"] = "小棠"
				"yunzhou":
					ally["short_name"] = "云舟"
				"chuxi":
					ally["short_name"] = "楚汐"
				"hongying":
					ally["short_name"] = "红缨"
				"ally_xiaozhige":
					ally["short_name"] = "萧止戈"
				"ally_moxiaosheng":
					ally["short_name"] = "莫笑生"
				"ally_situ_qingmo":
					ally["short_name"] = "清墨"
				"ally_canglan_ke":
					ally["short_name"] = "苍澜"
				"ally_hua_qianluo":
					ally["short_name"] = "千络"
				"ally_shen_qiushui":
					ally["short_name"] = "秋水"
				"ally_li_cangya":
					ally["short_name"] = "苍崖"
				_:
					ally["short_name"] = "听岚"
			var hv := str(profile.get("heroine_weapon", ""))
			if hv.is_empty():
				if comp_id == "chuxi":
					hv = str(profile.get("chuxi_weapon", "fan"))
				elif comp_id == "hongying":
					hv = str(profile.get("hongying_weapon", "spear"))
			ally["weapon_variant"] = hv
			ally["reach"] = active_reach
			var comp_hp := int(profile.get("companion_hp", 24))
			ally["max_hp"] = comp_hp
			if int(board.get("tick") if board.get("tick") != null else 0) == 0:
				ally["hp"] = comp_hp
			else:
				ally["hp"] = mini(comp_hp, int(ally.get("hp", comp_hp)))
			if board.has_method("apply_companion_roster"):
				board.call("apply_companion_roster", comp_id)
			var comp_pow_bonus := int(profile.get("companion_power_bonus", 0))
			if ally.has("power"):
				if not ally.has("_base_power"):
					ally["_base_power"] = int(ally["power"])
				ally["power"] = int(ally["_base_power"]) + comp_pow_bonus

	if bool(profile.get("master_mode", false)):
		var is_t0 := (int(board.get("tick")) if board.get("tick") != null else 0) == 0
		for eu_v: Variant in units:
			if not (eu_v is Dictionary):
				continue
			var eu := eu_v as Dictionary
			if int(eu.get("team", 0)) != 1 or bool(eu.get("cargo", false)) or bool(eu.get("gate", false)):
				continue
			if eu.has("max_hp") and eu.has("hp"):
				if not eu.has("_base_max_hp"):
					eu["_base_max_hp"] = int(eu["max_hp"])
					eu["_base_hp"] = int(eu["hp"])
				var ebhp := int(eu["_base_max_hp"])
				var scaled_hp := maxi(ebhp + 2, roundi(float(ebhp) * 1.35))
				eu["max_hp"] = scaled_hp
				if is_t0:
					eu["hp"] = scaled_hp
				else:
					eu["hp"] = mini(scaled_hp, int(eu["hp"]))
			if eu.has("power"):
				if not eu.has("_base_power"):
					eu["_base_power"] = int(eu["power"])
				eu["power"] = int(eu["_base_power"]) + 1
