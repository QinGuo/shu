extends PanelContainer
class_name XiakeStrollEncounters

## 《侠客风云传》式「闲逛 · 蜀山五景」侠友奇遇剧场：
##   - 听雨回廊 / 后山松崖 / 百草药圃 / 墨竹棋亭 / 山脚茶市 5 大实景手绘舞台
##   - 13 段专属奇遇（6 段同伴递进奇遇 + 7 段场景专属奇遇）+ 5 段常驻场景重逛事件
##   - 100% 兼容 EngineSession 确定性存档（所有状态写入 game.json 注册之 stats / flags / journal）

signal encounter_finished(enc_id: String, result: Dictionary)
signal open_shop_requested(shop_id: String)
signal spar_requested(spar_id: String)
signal tod_changed(tod_id: String)
signal living_drama_requested(drama_kind: String)
signal closed

const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const XiakeCharacterActor := preload("res://scripts/chapter1/xiake_character_actor.gd")
const SeasonalWeather := preload("res://scripts/chapter1/xiake_seasonal_weather.gd")
const ScenicLivingLayer := preload("res://scripts/chapter1/xiake_scenic_living_layer.gd")
const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
const AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")
const WuxiaVoiceStreamer := preload("res://scripts/chapter1/wuxia_voice_streamer.gd")

const TEX_JIANG := preload("res://assets/art/chapter1_cast/jiang_standing.webp")
const TEX_XIAOTANG := preload("res://assets/art/chapter1_cast/disciple_xiaotang.webp")
const TEX_YUNZHOU := preload("res://assets/art/chapter1_cast/disciple_yunzhou.webp")
const TEX_TINGLAN := preload("res://assets/art/tinglan/back-mountain.webp")
const TEX_GUANTAO := preload("res://assets/art/chapter1_cast/uncle_guantao.webp")
const TEX_LU_CHENZHOU := preload("res://assets/art/chapter1_cast/enemy_lu_chenzhou.webp")
const TEX_CHUXI := preload("res://assets/art/chapter1_cast/busts/chuxi_smile.webp")
const TEX_HONGYING := preload("res://assets/art/chapter1_cast/busts/hongying_smile.webp")

const TEX_SCENE_CORRIDOR := preload("res://assets/art/stroll_scenes/stroll_corridor.webp")
const TEX_SCENE_PINE_CLIFF := preload("res://assets/art/stroll_scenes/stroll_pine_cliff.webp")
const TEX_SCENE_HERB_VALLEY := preload("res://assets/art/stroll_scenes/stroll_herb_valley.webp")
const TEX_SCENE_BAMBOO_PAVILION := preload("res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp")
const TEX_SCENE_MARKET_STREET := preload("res://assets/art/stroll_scenes/stroll_market_street.webp")

const INK := Color("#2a221b")
const MUTED := Color("#665a4b")
const PAPER := Color("#f7efe0")
const JADE := Color("#2d6355")
const CRIMSON := Color("#9a3529")
const GOLD := Color("#c69a47")

const ENERGY_COST := 10

const STROLL_SCENES: Array[Dictionary] = [
	{
		"id": "stroll_corridor",
		"name": "听雨回廊",
		"short_tag": "雨檐磨剑",
		"subtitle": "雨打青石 · 檐下拭剑与旧案残谱",
		"hint": "沈听岚 · 残剑谱",
		"tex_path": "res://assets/art/stroll_scenes/stroll_corridor.webp",
	},
	{
		"id": "stroll_pine_cliff",
		"name": "后山松崖",
		"short_tag": "云海试剑",
		"subtitle": "松涛云海 · 霜灯试剑石与古碑",
		"hint": "听岚 · 观涛 · 古碑",
		"tex_path": "res://assets/art/stroll_scenes/stroll_pine_cliff.webp",
	},
	{
		"id": "stroll_herb_valley",
		"name": "百草药圃",
		"short_tag": "晨露药泉",
		"subtitle": "药香满园 · 清泉药鼎与回春露",
		"hint": "唐小棠 · 灵泉药露",
		"tex_path": "res://assets/art/stroll_scenes/stroll_herb_valley.webp",
	},
	{
		"id": "stroll_bamboo_pavilion",
		"name": "墨竹棋亭",
		"short_tag": "竹影残局",
		"subtitle": "翠竹石案 · 残局试棋与墨扇论剑",
		"hint": "顾云舟 · 竹林棋友",
		"tex_path": "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp",
	},
	{
		"id": "stroll_market_street",
		"name": "山脚茶市",
		"short_tag": "烟火市声",
		"subtitle": "青石古街 · 茶肆药铺与说书旧闻",
		"hint": "小棠 · 药商 · 说书",
		"tex_path": "res://assets/art/stroll_scenes/stroll_market_street.webp",
	},
]

const SIDE_QUESTS: Array[Dictionary] = [
	{
		"id": "sq_stele",
		"title": "《古碑剑意》",
		"reward_text": "提前解锁绝学「断水斩浪刀」· 感悟 +1",
		"steps": [
			{"enc_id": "sq_stele_1", "scene_id": "stroll_corridor", "flag": "sq_stele_1_done", "clue": "回廊木案旁寻得残破剑碑拓片"},
			{"enc_id": "sq_stele_2", "scene_id": "stroll_bamboo_pavilion", "flag": "sq_stele_2_done", "clue": "请顾云舟于棋亭推演拓片星位"},
			{"enc_id": "sq_stele_3", "scene_id": "stroll_pine_cliff", "flag": "sq_stele_3_done", "clue": "携完整剑意赴松崖古碑合招印证"},
		],
	},
	{
		"id": "sq_herb",
		"title": "《山泉七药》",
		"reward_text": "提前解锁绝招「青城云掌」· 气血上限 +8",
		"steps": [
			{"enc_id": "sq_herb_1", "scene_id": "stroll_herb_valley", "flag": "sq_herb_1_done", "clue": "百草药圃山泉受阻，与小棠查明竹管缺料"},
			{"enc_id": "sq_herb_2", "scene_id": "stroll_market_street", "flag": "sq_herb_2_done", "clue": "前往山脚茶市老药铺换取净水竹筒"},
			{"enc_id": "sq_herb_3", "scene_id": "stroll_herb_valley", "flag": "sq_herb_3_done", "clue": "回药圃疏通灵泉并共煎青城百草方"},
		],
	},
	{
		"id": "sq_market",
		"title": "《茶市寻印》",
		"reward_text": "提前解锁绝招「墨竹点穴扇」· 钱文 +80",
		"steps": [
			{"enc_id": "sq_market_1", "scene_id": "stroll_market_street", "flag": "sq_market_1_done", "clue": "茶肆青松茶印失踪，石街留下竹叶墨痕"},
			{"enc_id": "sq_market_2", "scene_id": "stroll_bamboo_pavilion", "flag": "sq_market_2_done", "clue": "于墨竹棋亭循迹断定调皮野猫跑往回廊"},
			{"enc_id": "sq_market_3", "scene_id": "stroll_corridor", "flag": "sq_market_3_done", "clue": "往听雨回廊引出野猫寻回茶印获重谢"},
		],
	},
	{
		"id": "sq_tinglan",
		"title": "《听岚心结》",
		"reward_text": "解锁功体「寒霜反击心法」· 攻击 +1",
		"steps": [
			{"enc_id": "sq_tinglan_1", "scene_id": "stroll_corridor", "flag": "sq_tinglan_1_done", "clue": "听雨廊察觉沈听岚失落旧松木剑坠"},
			{"enc_id": "sq_tinglan_2", "scene_id": "stroll_pine_cliff", "flag": "sq_tinglan_2_done", "clue": "赴后山松崖石灯旁找回裂痕木剑坠"},
			{"enc_id": "sq_tinglan_3", "scene_id": "stroll_market_street", "flag": "sq_tinglan_3_done", "clue": "往茶市铺请巧匠修补木坠并系还听岚"},
		],
	},
	{
		"id": "sq_fake_herb",
		"title": "《茶肆假药案》",
		"reward_text": "钱文 +90 · 实战受击减伤 +1 · 理解 +3",
		"steps": [
			{"enc_id": "sq_fake_herb_1", "scene_id": "stroll_market_street", "flag": "sq_fake_herb_1_done", "clue": "山脚茶市发现染色草根充作蜀中三七"},
			{"enc_id": "sq_fake_herb_2", "scene_id": "stroll_herb_valley", "flag": "sq_fake_herb_2_done", "clue": "赴百草药圃请小棠验明假药出自石巷货栈"},
			{"enc_id": "sq_fake_herb_3", "scene_id": "stroll_bamboo_pavilion", "flag": "sq_fake_herb_3_done", "clue": "携证词往墨竹棋亭请顾云舟对账结案"},
		],
	},
	{
		"id": "sq_drunk_elder",
		"title": "《酒剑老人》",
		"reward_text": "解锁功体「疾风连斩诀」· 攻击 +1",
		"steps": [
			{"enc_id": "sq_drunk_elder_1", "scene_id": "stroll_bamboo_pavilion", "flag": "sq_drunk_elder_1_done", "clue": "墨竹棋亭遇手持枯枝酒壶的青衫老人"},
			{"enc_id": "sq_drunk_elder_2", "scene_id": "stroll_market_street", "flag": "sq_drunk_elder_2_done", "clue": "往山脚茶市替老人买一壶青城陈酒"},
			{"enc_id": "sq_drunk_elder_3", "scene_id": "stroll_pine_cliff", "flag": "sq_drunk_elder_3_done", "clue": "赴后山松崖观老人演练连环快剑心法"},
		],
	},
	{
		"id": "sq_dual_blade",
		"title": "《双城名剑录》",
		"reward_text": "解锁功体「苍玄化元神功」· 感悟 +1",
		"steps": [
			{"enc_id": "sq_dual_blade_1", "scene_id": "stroll_corridor", "flag": "sq_dual_blade_1_done", "clue": "听雨廊旧案旁拾得半页双城名剑谱序"},
			{"enc_id": "sq_dual_blade_2", "scene_id": "stroll_pine_cliff", "flag": "sq_dual_blade_2_done", "clue": "赴后山松崖请余观涛师叔印证剑谱真假"},
			{"enc_id": "sq_dual_blade_3", "scene_id": "stroll_market_street", "flag": "sq_dual_blade_3_done", "clue": "往山脚茶市书摊补齐余页悟透苍玄心法"},
		],
	},
	{
		"id": "sq_plague_aid",
		"title": "《百草义诊》",
		"reward_text": "气血上限 +12 · 回春草露 +1 · 全员情义 +15",
		"steps": [
			{"enc_id": "sq_plague_aid_1", "scene_id": "stroll_herb_valley", "flag": "sq_plague_aid_1_done", "clue": "山中寒雨多日，唐小棠在药圃筹备避寒汤方"},
			{"enc_id": "sq_plague_aid_2", "scene_id": "stroll_corridor", "flag": "sq_plague_aid_2_done", "clue": "赴听雨回廊请听岚分派热汤送往各院"},
			{"enc_id": "sq_plague_aid_3", "scene_id": "stroll_market_street", "flag": "sq_plague_aid_3_done", "clue": "同赴山脚茶市义诊赠药照料街邻"},
		],
	},
	{
		"id": "sq_rival",
		"title": "《青城宿敌录》",
		"reward_text": "解锁天书「万剑归宗」 · 宿敌松崖决战 · 攻击 +1 · 感悟 +1",
		"steps": [
			{"enc_id": "sq_rival_1", "scene_id": "stroll_pine_cliff", "flag": "sq_rival_1_done", "clue": "后山松崖遇青城少主陆沉舟登台下战贴"},
			{"enc_id": "sq_rival_2", "scene_id": "stroll_market_street", "flag": "sq_rival_2_done", "clue": "山脚茶市偶遇陆沉舟暗助乡邻见其孤高本心"},
			{"enc_id": "sq_rival_3", "scene_id": "stroll_corridor", "flag": "sq_rival_3_done", "clue": "听雨回廊收下正式约战贴，开启松崖宿敌决战"},
		],
	},
]

const COMPANION_BONDS: Array[Dictionary] = [
	{
		"id": "tinglan",
		"name": "沈听岚",
		"tiers": [
			{"threshold": 40, "enc_id": "bond_tinglan_40", "flag": "bond_tinglan_40_done", "scene_id": "stroll_corridor", "title": "《霜灯共拭》", "reward": "受击减伤 +1 · 初真气 +10"},
			{"threshold": 60, "enc_id": "bond_tinglan_60", "flag": "bond_tinglan_60_done", "scene_id": "stroll_pine_cliff", "title": "《松崖合璧》", "reward": "合击「霜雪穿云」倍率强化"},
			{"threshold": 80, "enc_id": "bond_tinglan_80", "flag": "bond_tinglan_80_done", "scene_id": "stroll_corridor", "title": "《听雨之约》", "reward": "全剑招攻击 +2 · 气血上限 +6"},
		],
	},
	{
		"id": "xiaotang",
		"name": "唐小棠",
		"tiers": [
			{"threshold": 40, "enc_id": "bond_xiaotang_40", "flag": "bond_xiaotang_40_done", "scene_id": "stroll_herb_valley", "title": "《药露同煎》", "reward": "解锁小棠助战 · 回春草露 +1"},
			{"threshold": 60, "enc_id": "bond_xiaotang_60", "flag": "bond_xiaotang_60_done", "scene_id": "stroll_market_street", "title": "《茶棚论药》", "reward": "合击治疗 +4 · 破障散 +1"},
			{"threshold": 80, "enc_id": "bond_xiaotang_80", "flag": "bond_xiaotang_80_done", "scene_id": "stroll_herb_valley", "title": "《青囊相托》", "reward": "气血上限 +10 · 服药效用 +25%"},
		],
	},
	{
		"id": "yunzhou",
		"name": "顾云舟",
		"tiers": [
			{"threshold": 40, "enc_id": "bond_yunzhou_40", "flag": "bond_yunzhou_40_done", "scene_id": "stroll_bamboo_pavilion", "title": "《残局破阵》", "reward": "解锁云舟助战 · 感悟 +1"},
			{"threshold": 60, "enc_id": "bond_yunzhou_60", "flag": "bond_yunzhou_60_done", "scene_id": "stroll_bamboo_pavilion", "title": "《墨扇点星》", "reward": "合击强化 · 侧背袭 +10%"},
			{"threshold": 80, "enc_id": "bond_yunzhou_80", "flag": "bond_yunzhou_80_done", "scene_id": "stroll_pine_cliff", "title": "《星图剑谱》", "reward": "剑招冷却 -1 · 初真气 +15"},
		],
	},
]

const SHUSHAN_SPARS: Dictionary = {
	"stroll_pine_cliff": {
		"id": "spar_pine_cliff",
		"flag": "spar_pine_cliff_won",
		"btn_label": "◆ 松崖试剑切磋（首胜 +50文 · 剑术+3）",
	},
	"stroll_market_street": {
		"id": "spar_market_brawl",
		"flag": "spar_market_brawl_won",
		"btn_label": "◆ 茶市逐走闹客（首胜 +65文 · 情义+15）",
	},
	"stroll_bamboo_pavilion": {
		"id": "spar_bamboo_duel",
		"flag": "spar_bamboo_duel_won",
		"btn_label": "◆ 墨竹以武会友（首胜 +55文 · 理解+3）",
	},
}

const DISPATCHES: Array[Dictionary] = [
	{
		"id": "dispatch_herb",
		"title": "《药圃急寻清露》",
		"scene_id": "stroll_herb_valley",
		"flag": "dispatch_herb_done",
		"reward_text": "赏 45文 · 修为 +2 · 小棠情义 +12",
		"summary": "药房晨露告急，唐小棠托信急召人手助采晨露。",
	},
	{
		"id": "dispatch_tea",
		"title": "《茶肆辨陈茶》",
		"scene_id": "stroll_market_street",
		"flag": "dispatch_tea_done",
		"reward_text": "赏 55文 · 理解 +3 · 心情 +10",
		"summary": "山脚茶肆新收一篓陈茶真假难明，请山门弟子赴摊验茶。",
	},
	{
		"id": "dispatch_cliff",
		"title": "《松崖陪师叔试招》",
		"scene_id": "stroll_pine_cliff",
		"flag": "dispatch_cliff_done",
		"reward_text": "赏 45文 · 剑术 +3 · 感悟 +1",
		"summary": "余观涛师叔在后山松崖摆开试招石坪，缺名陪练弟子。",
	},
	{
		"id": "dispatch_chess",
		"title": "《棋亭解古残局》",
		"scene_id": "stroll_bamboo_pavilion",
		"flag": "dispatch_chess_done",
		"reward_text": "赏 50文 · 理解 +3 · 云舟情义 +12",
		"summary": "顾云舟留信棋亭：石案新摆一局残阵棋谱，邀你前去破题。",
	},
	{
		"id": "dispatch_corridor",
		"title": "《雨廊寻遗青穗》",
		"scene_id": "stroll_corridor",
		"flag": "dispatch_corridor_done",
		"reward_text": "赏 40文 · 听岚情义 +15 · 心情 +10",
		"summary": "沈听岚传讯失了一枚青松剑穗，似是遗落在听雨回廊石柱旁。",
	},
	{
		"id": "dispatch_escort",
		"title": "《茶市护送药商》",
		"scene_id": "stroll_market_street",
		"flag": "dispatch_escort_done",
		"reward_text": "赏 65文 · 剑术 +2 · 全员情义 +8",
		"summary": "山脚药商满载新药欲上山门，特请蜀山剑徒沿街护送。",
	},
]

const TOD_CYCLE: Array[String] = ["morning", "noon", "dusk", "night"]

const NPC_SCHEDULE: Dictionary = {
	"morning": {
		"stroll_corridor": "听岚早起擦剑",
		"stroll_pine_cliff": "听岚 · 云海悟剑",
		"stroll_herb_valley": "小棠采晨露百草",
		"stroll_bamboo_pavilion": "青衣道人独坐",
		"stroll_market_street": "茶肆初开 · 晨露摊",
	},
	"noon": {
		"stroll_corridor": "雨檐静听松风",
		"stroll_pine_cliff": "观涛巡查松崖",
		"stroll_herb_valley": "小棠晾晒百草",
		"stroll_bamboo_pavilion": "云舟亭中对棋",
		"stroll_market_street": "集镇午市 · 磨锋摊",
	},
	"dusk": {
		"stroll_corridor": "红灯初亮旧廊",
		"stroll_pine_cliff": "暮色试剑云海",
		"stroll_herb_valley": "药香归鼎暮烟",
		"stroll_bamboo_pavilion": "云舟收简论阵",
		"stroll_market_street": "灯笼夜话 · 好物摊",
	},
	"night": {
		"stroll_corridor": "听岚夜廊独剑",
		"stroll_pine_cliff": "星石冷露静松",
		"stroll_herb_valley": "山泉夜澄百草",
		"stroll_bamboo_pavilion": "墨竹风声静夜",
		"stroll_market_street": "茶棚夜灯 · 晚集摊",
	},
}

const ENCOUNTERS: Array[Dictionary] = [
	{
		"id": "stroll_tinglan_rain",
		"scene_id": "stroll_corridor",
		"companion": "tinglan",
		"speaker": "沈听岚",
		"flag": "stroll_tinglan_rain_done",
		"min_affinity": 0,
		"place": "听雨廊东角 · 檐下磨剑石",
		"line": "沈听岚正蹲在檐下替青锋拭去露水，见你步履轻轻走来，微抬眼道：「听雨廊风斜，你这一步踏得很稳。要不要顺便同我对两招起手换位？」",
		"beats": [
			{"side": "right", "speaker": "沈听岚", "text": "沈听岚替青锋拭去檐露，抬眼望你：「听雨廊风斜，你这步法倒比前两日稳了。要不要同我对两招起手换位？」", "hero_expr": "happy", "hero_emote": "none", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋握住青松木剑轻笑：「师姐难得肯抽空指点，我正愁几处变招卡手呢！」", "hero_expr": "serious", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "none"},
			{"side": "right", "speaker": "沈听岚", "text": "沈听岚唇角微弯：「少说笑，先递招吧——雨声未歇，咱们正好比划一阵。」", "hero_expr": "proud", "hero_emote": "sparkle", "npc_expr": "shy", "npc_emote": "heart"},
		],
		"choices": [
			{
				"label": "陪她并肩对练十招换位步法（剑术 +2 · 听岚情义 +15）",
				"reply": "双剑点地交错，她收剑微笑：「嗯，这回你的落步比前日稳了三分，后面再接战我替你挡下左翼。」",
				"effects": {"sword": 2, "affinity_tinglan": 15, "mood": 6},
				"set_flags": {"stroll_tinglan_rain_done": true},
			},
			{
				"label": "递去一只温热粗瓷茶杯一同听雨（心情 +12 · 听岚情义 +12）",
				"reply": "她接过茶盏吹了口热气，难得轻声道：「蜀山的雨总这样不停，幸好廊下还有茶喝。」",
				"effects": {"mood": 12, "affinity_tinglan": 12, "cultivation": 1},
				"set_flags": {"stroll_tinglan_rain_done": true},
			},
			{
				"label": "★ 拆演「听雨逆斩」快剑变招惊叹同门（剑术 +3 · 钱文 +35 · 听岚情义 +20）",
				"req_stat": {"key": "sword", "min": 5},
				"reply": "沈听岚眼神一亮，微惊道：「你连这记逆腕反挑也压住了！今日这一手真教我佩服。」",
				"effects": {"sword": 3, "silver": 35, "affinity_tinglan": 20, "mood": 10},
				"set_flags": {"stroll_tinglan_rain_done": true},
			},
		],
	},
	{
		"id": "stroll_corridor_scroll",
		"scene_id": "stroll_corridor",
		"companion": "guantao",
		"speaker": "廊下旧案 · 残谱",
		"flag": "stroll_corridor_scroll_done",
		"min_affinity": 0,
		"place": "听雨回廊 · 西侧木案旁",
		"line": "廊柱木格间压着半册被山雨润湿边角的《松风侧步注》，墨迹已旧，旁批却写尽了顺檐退步与借柱护背的巧劲。",
		"choices": [
			{
				"label": "细摹其中三页侧身进招批注（剑术 +2 · 理解 +2）",
				"reply": "对照批注在湿润青石上试踏三步，果觉回剑收势比平日省力近三成。",
				"effects": {"sword": 2, "understanding": 2},
				"set_flags": {"stroll_corridor_scroll_done": true},
			},
			{
				"label": "晾干纸角再听檐雨调息半晌（修为 +2 · 心情 +8）",
				"reply": "雨声点滴入耳，气脉温热沉稳，把旧谱工整收入木函后顿觉神清气定。",
				"effects": {"cultivation": 2, "mood": 8},
				"set_flags": {"stroll_corridor_scroll_done": true},
			},
			{
				"label": "★ 以炼剑识铁之眼复原残谱护锋批注（剑术 +3 · 理解 +3 · 钱文 +30）",
				"req_flag": "art_forge_won",
				"reply": "既通炼剑火候与剑脊受力，几处残字一望即明，收剑入鞘更添犀利剑意！",
				"effects": {"sword": 3, "understanding": 3, "silver": 30},
				"set_flags": {"stroll_corridor_scroll_done": true},
			},
		],
	},
	{
		"id": "stroll_tinglan_oath",
		"scene_id": "stroll_pine_cliff",
		"companion": "tinglan",
		"speaker": "沈听岚",
		"flag": "stroll_tinglan_oath_done",
		"req_flag": "stroll_tinglan_rain_done",
		"min_affinity": 30,
		"place": "后山松崖 · 霜灯试剑石",
		"line": "松枝挂着未散的山岚，沈听岚回身收剑，将一面冰纹护心符放在石案上：「往后出蜀入江湖，敌手只怕愈发难缠。这套「双剑听霜诀」，今日教与你。」",
		"choices": [
			{
				"label": "接下护心符，合练「双剑听霜诀」（解锁强化合击 +25% · 剑术 +3）",
				"reply": "两道剑影同落青石，青松震落阵阵松针。她望定你：「以后开战只要同站一处，我便随你破阵！」",
				"effects": {"sword": 3, "affinity_tinglan": 15, "understanding": 2},
				"set_flags": {"stroll_tinglan_oath_done": true, "combo_tinglan_unlocked": true, "stroll_combo_tinglan": true},
			},
			{
				"label": "回赠自刻青松竹牌共立此约（解锁强化合击 +25% · 修为 +3）",
				"reply": "她将竹牌系在腰畔，神色清净：「一言为定，川蜀江南我都与你同行。」",
				"effects": {"cultivation": 3, "affinity_tinglan": 18, "mood": 8},
				"set_flags": {"stroll_tinglan_oath_done": true, "combo_tinglan_unlocked": true, "stroll_combo_tinglan": true},
			},
		],
	},
	{
		"id": "stroll_cliff_guantao",
		"scene_id": "stroll_pine_cliff",
		"companion": "guantao",
		"speaker": "余观涛",
		"flag": "stroll_cliff_guantao_done",
		"min_affinity": 0,
		"place": "后山松崖 · 古松云台",
		"line": "余观涛师叔负手站在临崖古松下看云海翻涌，见你走上石台便笑道：「正好！接我三记空手听风势，看看你山中这段苦练有几分火候！」",
		"choices": [
			{
				"label": "提剑正步迎上，接下三记试探劲风（剑术 +3 · 心情 +6）",
				"reply": "余观涛颔首赞许：「腕力沉稳、收锋不乱，已有下山独当一面的气象了！」",
				"effects": {"sword": 3, "mood": 6},
				"set_flags": {"stroll_cliff_guantao_done": true},
			},
			{
				"label": "请教高崖引气吐纳与稳桩门道（修为 +3 · 理解 +1）",
				"reply": "借着崖风吐纳三次，师叔随手一拨气门，教你体悟到松风沉气不散的法门。",
				"effects": {"cultivation": 3, "understanding": 1},
				"set_flags": {"stroll_cliff_guantao_done": true},
			},
			{
				"label": "★ 借拆招六艺反震松风三记劲气（剑术 +4 · 钱文 +40 · 全员情义 +8）",
				"req_flag": "art_sword_won",
				"reply": "余观涛拍掌大笑：「好家伙，拆招工夫练到火候了，竟连借力震返都用得分寸不差！」",
				"effects": {"sword": 4, "silver": 40, "affinity_tinglan": 8, "affinity_yunzhou": 8, "mood": 12},
				"set_flags": {"stroll_cliff_guantao_done": true},
			},
		],
	},
	{
		"id": "stroll_cliff_stele",
		"scene_id": "stroll_pine_cliff",
		"companion": "tinglan",
		"speaker": "古松石碑 · 剑痕",
		"flag": "stroll_cliff_stele_done",
		"min_affinity": 0,
		"place": "后山松崖 · 青苔旧碑",
		"line": "石灯旁半人高的古碑上斜贯着三道深寸许的旧剑痕，苔痕较厚，却仍能辨出当年剑锋由低挑高、一往无回的破势气魄。",
		"choices": [
			{
				"label": "以竹枝顺着碑上剑痕推演转折发力（理解 +3 · 剑术 +1）",
				"reply": "反复试画七遍，豁然看明中段那一记微顿收腕正是破敌护罡的关节所在。",
				"effects": {"understanding": 3, "sword": 1},
				"set_flags": {"stroll_cliff_stele_done": true},
			},
			{
				"label": "拂去碑前青苔静立怀古吹风（修为 +2 · 心情 +10）",
				"reply": "晨光穿云照亮半山林海，整个人胸襟随云海开阔起来。",
				"effects": {"cultivation": 2, "mood": 10},
				"set_flags": {"stroll_cliff_stele_done": true},
			},
		],
	},
	{
		"id": "stroll_xiaotang_dew",
		"scene_id": "stroll_herb_valley",
		"companion": "xiaotang",
		"speaker": "唐小棠",
		"flag": "stroll_xiaotang_dew_done",
		"min_affinity": 0,
		"place": "百草药圃 · 晨露石阶",
		"line": "唐小棠背着一只轻轻晃动的竹药篓，额角沾着半片草叶，看见你眼睛一亮：「砚秋师兄！这株七叶参正赶在露水干前采，快来搭把手吧！」",
		"beats": [
			{"side": "right", "speaker": "唐小棠", "text": "唐小棠背着竹药篓小跑过来，眼睛亮晶晶的：「砚秋师兄！这株七叶参得趁晨露未干采下，快来搭把手呀！」", "hero_expr": "happy", "hero_emote": "none", "npc_expr": "happy", "npc_emote": "music"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋俯身接过小药铲：「可别挑断主根——先顺着土纹松开再起。」", "hero_expr": "serious", "hero_emote": "sparkle", "npc_expr": "surprised", "npc_emote": "none"},
			{"side": "right", "speaker": "唐小棠", "text": "她甜甜一笑：「还是师兄手稳！等晒干这篓好药，分你一包随身备着！」", "hero_expr": "happy", "hero_emote": "sparkle", "npc_expr": "shy", "npc_emote": "heart"},
		],
		"choices": [
			{
				"label": "帮她按方挑净七叶参须（修为 +2 · 小棠情义 +15 · 解锁随行）",
				"reply": "她拍拍袖口药泥笑得眉眼弯弯：「谢谢师兄！往后出阵受了伤可千万别硬撑，我药囊里全备着呢！」",
				"effects": {"cultivation": 2, "affinity_xiaotang": 15, "mood": 8},
				"set_flags": {"stroll_xiaotang_dew_done": true, "xiaotang_met": true},
			},
			{
				"label": "替她提着药篓一起挑拣晒架（理解 +2 · 小棠情义 +12 · 解锁随行）",
				"reply": "「分寒温、辨药性和使剑挑破绽其实一个道理呢！」她兴致极高地记下药簿。",
				"effects": {"understanding": 2, "affinity_xiaotang": 12, "silver": 20},
				"set_flags": {"stroll_xiaotang_dew_done": true, "xiaotang_met": true},
			},
			{
				"label": "★ 依辨药心得一举辨出双倍金心参芽（修为 +3 · 钱文 +45 · 小棠情义 +20）",
				"req_flag": "art_herb_won",
				"reply": "唐小棠眼睛亮晶晶直拍手：「连藏在岩缝的十年紫茎参都认出来了！师兄太厉害啦！」",
				"effects": {"cultivation": 3, "silver": 45, "affinity_xiaotang": 20, "mood": 12},
				"set_flags": {"stroll_xiaotang_dew_done": true, "xiaotang_met": true},
			},
		],
	},
	{
		"id": "stroll_valley_spring",
		"scene_id": "stroll_herb_valley",
		"companion": "xiaotang",
		"speaker": "唐小棠",
		"flag": "stroll_valley_spring_done",
		"min_affinity": 0,
		"place": "百草药圃 · 灵泉药鼎旁",
		"line": "翠绿山泉从青苔石阶跌落池中，铜药鼎里正飘出清润草木香。唐小棠盛起一瓢初流泉水递给你：「晨起头道山泉配新采兰草，熬出的回春露最养元气！」",
		"choices": [
			{
				"label": "帮她守火凝练灵泉回春露（实战永久回春草露 +1 · 修为 +2 · 小棠情义 +12）",
				"reply": "小棠喜滋滋地把新炼好的青瓷小瓶塞进你行囊：「往后每场硬战，你都能多备一瓶回春草露啦！」",
				"effects": {"cultivation": 2, "affinity_xiaotang": 12, "mood": 8},
				"set_flags": {"stroll_valley_spring_done": true, "xiaotang_met": true},
			},
			{
				"label": "替她采收两捆晾干青草送往市集分利（钱文 +30 · 心情 +10）",
				"reply": "集镇药铺掌柜见成色极好，当场照上等新药价结清铜钱，小棠高兴地分了你大半。",
				"effects": {"silver": 30, "mood": 10, "affinity_xiaotang": 8},
				"set_flags": {"stroll_valley_spring_done": true},
			},
			{
				"label": "★ 以深厚修为引灵气凝练药鼎成上品露（实战回春露 +1 · 修为 +3 · 小棠情义 +18）",
				"req_stat": {"key": "cultivation", "min": 5},
				"reply": "内劲文火分寸不差，药鼎凝成双倍清透回春玉露！小棠连赞师兄真气好稳。",
				"effects": {"cultivation": 3, "silver": 35, "affinity_xiaotang": 18, "mood": 12},
				"set_flags": {"stroll_valley_spring_done": true, "xiaotang_met": true},
			},
		],
	},
	{
		"id": "stroll_yunzhou_chess",
		"scene_id": "stroll_bamboo_pavilion",
		"companion": "yunzhou",
		"speaker": "顾云舟",
		"flag": "stroll_yunzhou_chess_done",
		"min_affinity": 0,
		"place": "墨竹棋亭 · 石桌棋盘",
		"line": "顾云舟摇着折扇靠在石栏旁，黑白棋子正排成一局精巧的七星阵。见你慢步过来，他含笑点棋：「这一子若落西南角，倒像剑法里的绕背虚步——来下一手？」",
		"beats": [
			{"side": "right", "speaker": "顾云舟", "text": "顾云舟轻摇竹扇点向棋盘：「你看这西南角残子，正像剑招里的绕背虚步——砚秋，可看得出破阵之处？」", "hero_expr": "serious", "hero_emote": "dots", "npc_expr": "happy", "npc_emote": "none"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋凝神端详七星子路：「若先让出一手引他出击，再斜插棋眼，定能一口破局？」", "hero_expr": "proud", "hero_emote": "sparkle", "npc_expr": "surprised", "npc_emote": "exclaim"},
			{"side": "right", "speaker": "顾云舟", "text": "顾云舟拍案轻笑：「好极！既看出了关键，不如落手试他一试。」", "hero_expr": "happy", "hero_emote": "none", "npc_expr": "happy", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "落子点破「金鸡独立」破阵点（理解 +3 · 云舟情义 +15 · 解锁随行）",
				"reply": "顾云舟击节大笑：「好棋！一眼看穿棋眼所在，这份眼力用来拆招必能占尽先机！」",
				"effects": {"understanding": 3, "affinity_yunzhou": 15, "mood": 6},
				"set_flags": {"stroll_yunzhou_chess_done": true, "yunzhou_met": true},
			},
			{
				"label": "借棋势请教江湖风物掌故（理解 +2 · 钱文 +25 · 云舟情义 +12）",
				"reply": "他摊开随手批注的《巴蜀江南游记》借你抄录，字里行间全是各地门派的招式路数。",
				"effects": {"understanding": 2, "silver": 25, "affinity_yunzhou": 12},
				"set_flags": {"stroll_yunzhou_chess_done": true, "yunzhou_met": true},
			},
			{
				"label": "★ 当面另开「反先七星变手」折服云舟（理解 +4 · 剑术 +2 · 云舟情义 +22）",
				"req_stat": {"key": "understanding", "min": 5},
				"reply": "顾云舟扇坠一震失笑叹服：「竟从生门外另起一手冷招！这局我心服口服。」",
				"effects": {"understanding": 4, "sword": 2, "affinity_yunzhou": 22, "silver": 30},
				"set_flags": {"stroll_yunzhou_chess_done": true, "yunzhou_met": true},
			},
		],
	},
	{
		"id": "stroll_yunzhou_fan",
		"scene_id": "stroll_bamboo_pavilion",
		"companion": "yunzhou",
		"speaker": "顾云舟",
		"flag": "stroll_yunzhou_fan_done",
		"req_flag": "stroll_yunzhou_chess_done",
		"min_affinity": 30,
		"place": "墨竹棋亭 · 青瓷茶案",
		"line": "顾云舟执墨笔在一柄乌骨折扇上疾书收笔，墨迹未干：「刚拟好一套扇剑合流之法——先以玄机折扇点破敌手真气节律，你的青松剑便能直贯要害！」",
		"choices": [
			{
				"label": "在竹亭空地试演「太极墨阵合击」（解锁玄机合击破防 +25% · 理解 +3）",
				"reply": "扇风掠影与剑锋清鸣几乎同时落点。「好！自此后不论杭州听剑楼还是江南古坛，都有你我一席！」",
				"effects": {"understanding": 3, "affinity_yunzhou": 16, "sword": 2},
				"set_flags": {"stroll_yunzhou_fan_done": true, "combo_yunzhou_unlocked": true, "stroll_combo_yunzhou": true},
			},
			{
				"label": "题下一首松风短句留作扇面题记（解锁玄机合击破防 +25% · 心情 +14）",
				"reply": "顾云舟收扇入袖含笑道：「好句！待下山闯出名堂，定要把你我的名字也添进去。」",
				"effects": {"mood": 14, "affinity_yunzhou": 16, "understanding": 2},
				"set_flags": {"stroll_yunzhou_fan_done": true, "combo_yunzhou_unlocked": true, "stroll_combo_yunzhou": true},
			},
		],
	},
	{
		"id": "stroll_bamboo_hermit",
		"scene_id": "stroll_bamboo_pavilion",
		"companion": "yunzhou",
		"speaker": "竹林茶客 · 顾云舟",
		"flag": "stroll_bamboo_hermit_done",
		"min_affinity": 0,
		"place": "墨竹棋亭 · 翠竹石径",
		"line": "清风穿竹沙沙作响，顾云舟正用青瓷壶煮着新芽竹叶青，抬头朝你招手：「刚布好一局三手拆招棋，不问胜败，过来喝杯清茶再谈。」",
		"choices": [
			{
				"label": "边饮竹茶边推演三手变招（理解 +3 · 云舟情义 +10）",
				"reply": "三盏清茶喝下，棋盘上的虚实进退与剑招变式竟越看越通透。",
				"effects": {"understanding": 3, "affinity_yunzhou": 10, "mood": 6},
				"set_flags": {"stroll_bamboo_hermit_done": true},
			},
			{
				"label": "替亭中石桌拾净落叶共赏竹影（心情 +12 · 钱文 +25）",
				"reply": "云舟笑称有林下名士之风，顺手将上次托买墨纸剩下的碎银一并塞给了你。",
				"effects": {"mood": 12, "silver": 25, "affinity_yunzhou": 8},
				"set_flags": {"stroll_bamboo_hermit_done": true},
			},
			{
				"label": "★ 凭捕鲤稳杆定心法细辨三手沉气机（修为 +3 · 理解 +3 · 云舟情义 +16）",
				"req_flag": "art_fishing_won",
				"reply": "捕鲤练出的沉稳定力竟令竹影三动尽收眼底！云舟拍扇喝彩：「定气若金石！」",
				"effects": {"cultivation": 3, "understanding": 3, "affinity_yunzhou": 16, "mood": 10},
				"set_flags": {"stroll_bamboo_hermit_done": true},
			},
		],
	},
	{
		"id": "stroll_xiaotang_sachet",
		"scene_id": "stroll_market_street",
		"companion": "xiaotang",
		"speaker": "唐小棠",
		"flag": "stroll_xiaotang_sachet_done",
		"req_flag": "stroll_xiaotang_dew_done",
		"min_affinity": 30,
		"place": "山脚茶市 · 药肆后院",
		"line": "市集药铺炉火正微，唐小棠把一只绣着银针松纹的新药囊轻轻递过来：「连着几晚熬成的安和回春散都在里头。下次战场上咱俩合击，回血劲儿还要再添几分！」",
		"choices": [
			{
				"label": "收下银针松纹药囊，同记配伍口诀（解锁百草合击回血强化 +4）",
				"reply": "「记住啦，金针渡气、银针护脉！哪怕面对古剑坛强敌，我也能保住你血线！」",
				"effects": {"affinity_xiaotang": 16, "cultivation": 2, "mood": 10},
				"set_flags": {"stroll_xiaotang_sachet_done": true, "combo_xiaotang_unlocked": true, "stroll_combo_xiaotang": true},
			},
			{
				"label": "请她品尝刚买的山泉清露共喜成药（解锁百草合击强化 + 钱文 35）",
				"reply": "唐小棠开心得直点头，把多出的成药卖与集镇行商分了你一袋赏钱。",
				"effects": {"affinity_xiaotang": 15, "silver": 35, "mood": 12},
				"set_flags": {"stroll_xiaotang_sachet_done": true, "combo_xiaotang_unlocked": true, "stroll_combo_xiaotang": true},
			},
		],
	},
	{
		"id": "stroll_market_peddler",
		"scene_id": "stroll_market_street",
		"companion": "guantao",
		"speaker": "行脚药商",
		"flag": "stroll_market_peddler_done",
		"min_affinity": 0,
		"place": "山脚茶市 · 青石摊位",
		"line": "石街巷口摆着一担青瓷药罐与各色旧器，一名行脚老商压低声招呼：「小师父可曾见识过川中名匠编织的青丝剑穗？三两零钱便能让出，或者帮我瞧瞧那块旧玉坠真假？」",
		"choices": [
			{
				"label": "买下川中青丝剑穗细细试手（钱文 -30 · 剑术 +3 · 修为 +2）",
				"reply": "剑穗系在剑格上果觉破空趁手，商贩还多送了半包护刃细油。",
				"silver_cost": 30,
				"effects": {"sword": 3, "cultivation": 2},
				"set_flags": {"stroll_market_peddler_done": true},
			},
			{
				"label": "细看纹路识破假玉坠子保住摊位名声（钱文 +45 · 理解 +2）",
				"reply": "老商拱手谢过，执意奉上四十五文谢礼与一包地道巴蜀清茶。",
				"effects": {"silver": 45, "understanding": 2, "mood": 6},
				"set_flags": {"stroll_market_peddler_done": true},
			},
			{
				"label": "★ 借点茶闻香辨出陈茶匣底暗藏玉章（钱文 +80 · 理解 +3 · 心情 +12）",
				"req_flag": "art_tea_won",
				"reply": "老商惊叹小师父茶道真灵！一口开价八十文收走整箱陈茶，还送上真品青丝穗。",
				"effects": {"silver": 80, "understanding": 3, "sword": 2, "mood": 12},
				"set_flags": {"stroll_market_peddler_done": true},
			},
		],
	},
	{
		"id": "stroll_market_storyteller",
		"scene_id": "stroll_market_street",
		"companion": "yunzhou",
		"speaker": "茶棚说书人",
		"flag": "stroll_market_storyteller_done",
		"min_affinity": 0,
		"place": "山脚茶市 · 灯笼茶楼下",
		"line": "暮色灯笼刚亮起，茶楼檐下正讲到成都武林与杭州听剑楼的高手传闻，说书老先生惊堂木一拍，把两地剑路拆得活灵活现。",
		"choices": [
			{
				"label": "端碗粗茶静听各地门派绝学风闻（理解 +2 · 心情 +12）",
				"reply": "听完这段成都、杭州剑客过招段子，心中对下山江湖路数顿时亮堂许多。",
				"effects": {"understanding": 2, "mood": 12},
				"set_flags": {"stroll_market_storyteller_done": true},
			},
			{
				"label": "打赏两声喝彩顺手替茶博士收杯结伴（钱文 +20 · 心情 +8 · 修为 +1）",
				"reply": "掌柜笑着塞给你一小袋跑堂谢钱，整条青石街满是暖意。",
				"effects": {"silver": 20, "mood": 8, "cultivation": 1},
				"set_flags": {"stroll_market_storyteller_done": true},
			},
		],
	},
	# ---- 支线 1：《古碑剑意》（听雨回廊 -> 墨竹棋亭 -> 后山松崖）----
	{
		"id": "sq_stele_1",
		"quest_id": "sq_stele",
		"quest_stage": 1,
		"scene_id": "stroll_corridor",
		"companion": "guantao",
		"hero_expr": "serious",
		"hero_emote": "question",
		"npc_expr": "serious",
		"npc_emote": "dots",
		"speaker": "廊柱石缝 · 残拓片",
		"flag": "sq_stele_1_done",
		"min_affinity": 0,
		"place": "听雨回廊 · 东柱暗格",
		"line": "风斜扫过檐下，一枚木卡忽然从廊柱夹缝滑落——竟是一纸绘有七处连点星位的《松风剑碑拓片》，尾端缺了半角，似乎还缺后手印证。",
		"beats": [
			{"side": "left", "speaker": "江砚秋", "text": "一枚陈旧纸卷忽然从东柱石缝滑落！江砚秋拾起一瞧：「咦，这上面画的莫非是七星连点的《松风剑碑拓片》？」", "hero_expr": "surprised", "hero_emote": "exclaim", "npc_expr": "serious", "npc_emote": "none"},
			{"side": "right", "speaker": "余观涛", "text": "余观涛负手走近扫了一眼，沉声道：「确是当年先师所留拓图，只欠尾角残了半块。」", "hero_expr": "serious", "hero_emote": "question", "npc_expr": "serious", "npc_emote": "dots"},
			{"side": "right", "speaker": "余观涛", "text": "师叔挑眉：「这星位转折极似云舟那小子常翻的古谱，先记下前几式再找他合对。」", "hero_expr": "serious", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "细心收起拓片摹下前四处剑势轨迹（理解 +2 · 剑术 +1 · 推进古碑剑意）",
				"reply": "余观涛路过扫了一眼笑道：「这路星位很像云舟棋谱的路数，不妨去墨竹棋亭找他合对。」",
				"effects": {"understanding": 2, "sword": 1},
				"set_flags": {"sq_stele_1_done": true},
			},
			{
				"label": "按残图试吐纳一轮看真气何处受阻（修为 +2 · 心情 +6 · 推进古碑剑意）",
				"reply": "刚行到第四折果然气机微顿，显是尚欠墨竹棋亭那一脉转腕巧劲。",
				"effects": {"cultivation": 2, "mood": 6},
				"set_flags": {"sq_stele_1_done": true},
			},
		],
	},
	{
		"id": "sq_stele_2",
		"quest_id": "sq_stele",
		"quest_stage": 2,
		"scene_id": "stroll_bamboo_pavilion",
		"companion": "yunzhou",
		"speaker": "顾云舟",
		"flag": "sq_stele_2_done",
		"req_flag": "sq_stele_1_done",
		"min_affinity": 0,
		"place": "墨竹棋亭 · 星位石盘",
		"line": "顾云舟把拓片平铺在石桌上，摸出黑子逐一落点：「果然！缺的那半角正是先蓄内劲、再借山风一刀断浪的破招法门！快上后山松崖对碑一试！」",
		"choices": [
			{
				"label": "请云舟用墨笔补全最后三处行气折线（理解 +3 · 剑术 +2 · 云舟情义 +10）",
				"reply": "三道墨线添完，整张剑碑气势豁然贯通，只差松崖实剑一试便可功成！",
				"effects": {"understanding": 3, "sword": 2, "affinity_yunzhou": 10},
				"set_flags": {"sq_stele_2_done": true, "yunzhou_met": true},
			},
			{
				"label": "依棋子走位在竹影间空手拆演三遍（剑术 +2 · 心情 +8 · 云舟情义 +12）",
				"reply": "竹叶随掌风飘落棋盘，云舟含笑收扇：「下一趟松崖，必有大收获！」",
				"effects": {"sword": 2, "mood": 8, "affinity_yunzhou": 12},
				"set_flags": {"sq_stele_2_done": true, "yunzhou_met": true},
			},
		],
	},
	{
		"id": "sq_stele_3",
		"quest_id": "sq_stele",
		"quest_stage": 3,
		"scene_id": "stroll_pine_cliff",
		"companion": "guantao",
		"speaker": "余观涛",
		"flag": "sq_stele_3_done",
		"req_flag": "sq_stele_2_done",
		"min_affinity": 0,
		"place": "后山松崖 · 古碑前平石",
		"line": "依拓片七星步站定松崖古碑前，长风裹云海迎面扑来，碑上三道旧剑痕竟与你腕间真气隐隐共鸣。余观涛抱臂点头：「好！劈开那股山风！」",
		"choices": [
			{
				"label": "合七星星位全力一式斜斩劈开云浪（解锁「断水斩浪刀」· 剑术 +4 · 感悟 +1）",
				"reply": "剑气横掠三丈松涛，古碑灰苔震落！「好啊！这路跨派横斩绝学「断水斩浪刀」已为你所用！」",
				"effects": {"sword": 4, "understanding": 2},
				"set_flags": {"sq_stele_3_done": true},
			},
			{
				"label": "沉气蓄势再三递进合击碑面虚影（解锁「断水斩浪刀」· 修为 +3 · 感悟 +1）",
				"reply": "收剑时掌心温热发亮，师叔大笑拍肩：「好小子，这下剑匣里多了一式镇场横斩！」",
				"effects": {"sword": 3, "cultivation": 3},
				"set_flags": {"sq_stele_3_done": true},
			},
		],
	},
	# ---- 支线 2：《山泉七药》（百草药圃 -> 山脚茶市 -> 百草药圃）----
	{
		"id": "sq_herb_1",
		"quest_id": "sq_herb",
		"quest_stage": 1,
		"scene_id": "stroll_herb_valley",
		"companion": "xiaotang",
		"speaker": "唐小棠",
		"flag": "sq_herb_1_done",
		"min_affinity": 0,
		"place": "百草药圃 · 泉眼阶旁",
		"line": "唐小棠蹲在石阶泉眼旁急得直晃药篓：「坏了！上游青苔石砂卡住竹槽，水变浑了，七叶青兰快枯啦！得去山脚茶市老药铺取一根净水竹筒才行。」",
		"beats": [
			{"side": "right", "speaker": "唐小棠", "text": "唐小棠蹲在泉眼边急得直呼：「不好了！碎石堵住竹槽，水发浑了，七叶青兰快枯啦！」", "hero_expr": "surprised", "hero_emote": "sweat", "npc_expr": "surprised", "npc_emote": "exclaim"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋挽起袖子：「先别急！把表层石砂清出来，再下山换根净水新竹筒可还来得及？」", "hero_expr": "serious", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "none"},
			{"side": "right", "speaker": "唐小棠", "text": "小棠连连点头：「师兄肯帮忙就太好了，山脚老药铺定有合适老竹！」", "hero_expr": "happy", "hero_emote": "sparkle", "npc_expr": "happy", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "先帮她挖开表层碎石记下竹槽口径（修为 +2 · 小棠情义 +10 · 推进山泉七药）",
				"reply": "小棠竖起一根指头轻声相告：「去山脚茶市找药铺掌柜挑空心老竹，越密实越好！」",
				"effects": {"cultivation": 2, "affinity_xiaotang": 10},
				"set_flags": {"sq_herb_1_done": true, "xiaotang_met": true},
			},
			{
				"label": "顺便辨清缺水发黄的七株紧要草药（理解 +2 · 小棠情义 +10 · 推进山泉七药）",
				"reply": "「记准这七味药名，回头买来竹筒引泉一淋，准能熬出青城良方！」",
				"effects": {"understanding": 2, "affinity_xiaotang": 10},
				"set_flags": {"sq_herb_1_done": true, "xiaotang_met": true},
			},
		],
	},
	{
		"id": "sq_herb_2",
		"quest_id": "sq_herb",
		"quest_stage": 2,
		"scene_id": "stroll_market_street",
		"companion": "guantao",
		"speaker": "老药铺掌柜 · 茶市",
		"flag": "sq_herb_2_done",
		"req_flag": "sq_herb_1_done",
		"min_affinity": 0,
		"place": "山脚茶市 · 药材门前",
		"line": "石街药铺木架上正摆着几根打磨得光滑透气的炭心细竹筒，掌柜擦手笑道：「救药圃七叶青兰？挑一根最结实的带回去，二十五文工本，或搭把手替我称十包药也行！」",
		"choices": [
			{
				"label": "干脆付钱买下双节净水竹筒赶回山门（钱文 -25 · 修为 +2 · 心情 +8）",
				"reply": "掌柜喜道快人快语，附送了一小包明目青草一并包好交给你。",
				"silver_cost": 25,
				"effects": {"cultivation": 2, "mood": 8},
				"set_flags": {"sq_herb_2_done": true},
			},
			{
				"label": "替老药铺分称十包清热药散折抵竹价（理解 +2 · 钱文 +15）",
				"reply": "秤杆走得稳当精准，掌柜竖指连连赞许并把细竹筒与余钱一并奉上。",
				"effects": {"understanding": 2, "silver": 15},
				"set_flags": {"sq_herb_2_done": true},
			},
		],
	},
	{
		"id": "sq_herb_3",
		"quest_id": "sq_herb",
		"quest_stage": 3,
		"scene_id": "stroll_herb_valley",
		"companion": "xiaotang",
		"speaker": "唐小棠",
		"flag": "sq_herb_3_done",
		"req_flag": "sq_herb_2_done",
		"min_affinity": 0,
		"place": "百草药圃 · 灵泉新亭",
		"line": "双节竹筒接上泉眼，一股清亮山泉涌入梯田！小棠趁兴架起药鼎熬出「青城七药方」，还抄出一卷护脉法诀给你：「连着喝完，气血和掌劲都能大涨！」",
		"choices": [
			{
				"label": "趁热炼药舒脉顺便照诀习演掌风（解锁「青城云掌」· 气血上限 +8 · 小棠情义 +20）",
				"reply": "一口药汤落腹暖透全身，再推掌出去竟隐隐带起和缓回震劲！已习得「青城云掌」！",
				"effects": {"cultivation": 3, "affinity_xiaotang": 20, "mood": 10},
				"set_flags": {"sq_herb_3_done": true},
			},
			{
				"label": "协力分装余药再细细推敲云掌破势点（解锁「青城云掌」· 气血上限 +8 · 理解 +3）",
				"reply": "「以后遇上爱蓄势硬拼的强敌，一记青城云掌直接把他震退两步破掉护身！」",
				"effects": {"understanding": 3, "affinity_xiaotang": 18, "silver": 30},
				"set_flags": {"sq_herb_3_done": true},
			},
		],
	},
	# ---- 支线 3：《茶市寻印》（山脚茶市 -> 墨竹棋亭 -> 听雨回廊）----
	{
		"id": "sq_market_1",
		"quest_id": "sq_market",
		"quest_stage": 1,
		"scene_id": "stroll_market_street",
		"companion": "yunzhou",
		"speaker": "山脚茶肆掌柜",
		"flag": "sq_market_1_done",
		"min_affinity": 0,
		"place": "山脚茶市 · 暖灯石街下",
		"line": "茶肆门口急得团团转，传家那方青松玉茶印昨夜不知去向，案边只留半片翠绿竹叶和两道黑墨印。围观路人直指像是朝竹亭石街方向落下的。",
		"choices": [
			{
				"label": "俯身细看泥印间距与竹叶折痕（理解 +2 · 心情 +6 · 推进茶市寻印）",
				"reply": "步距轻碎而不似常人脚步，再看墨迹来自顾云舟常用的松烟墨——往墨竹棋亭一问准见眉目！",
				"effects": {"understanding": 2, "mood": 6},
				"set_flags": {"sq_market_1_done": true},
			},
			{
				"label": "先稳住茶棚记下失印模样作凭证（钱文 +20 · 理解 +1 · 推进茶市寻印）",
				"reply": "掌柜塞来跑腿茶资连连拜托，线索直指向后山墨竹棋亭。",
				"effects": {"silver": 20, "understanding": 1},
				"set_flags": {"sq_market_1_done": true},
			},
		],
	},
	{
		"id": "sq_market_2",
		"quest_id": "sq_market",
		"quest_stage": 2,
		"scene_id": "stroll_bamboo_pavilion",
		"companion": "yunzhou",
		"speaker": "顾云舟",
		"flag": "sq_market_2_done",
		"req_flag": "sq_market_1_done",
		"min_affinity": 0,
		"place": "墨竹棋亭 · 八角石案",
		"line": "顾云舟指着石桌砚台边一串灰白爪印大笑：「巧了！刚那只爱抢亮光玩意儿的山中野猫才打翻我松烟墨盘，一路抓着红亮方物往听雨回廊屋檐跑去啦！」",
		"choices": [
			{
				"label": "与云舟核对竹枝折断方向定出回廊截停点（理解 +3 · 云舟情义 +12）",
				"reply": "他递出一柄练手折扇笑道：「听雨廊檐低柱多，待会儿正好用扇法巧劲护印！」",
				"effects": {"understanding": 3, "affinity_yunzhou": 12},
				"set_flags": {"sq_market_2_done": true, "yunzhou_met": true},
			},
			{
				"label": "讨一小包山林干果饼准备引猫换印（心情 +10 · 云舟情义 +15）",
				"reply": "「以食换印不伤山猫，果然仁侠风范！走，赶去听雨回廊寻它！」",
				"effects": {"mood": 10, "affinity_yunzhou": 15},
				"set_flags": {"sq_market_2_done": true, "yunzhou_met": true},
			},
		],
	},
	{
		"id": "sq_market_3",
		"quest_id": "sq_market",
		"quest_stage": 3,
		"scene_id": "stroll_corridor",
		"companion": "yunzhou",
		"speaker": "顾云舟",
		"flag": "sq_market_3_done",
		"req_flag": "sq_market_2_done",
		"min_affinity": 0,
		"place": "听雨回廊 · 红灯柱顶",
		"line": "果然见到野猫蹲在灯笼旁歇脚，爪底压着那枚青松茶印！顾云舟轻摇乌骨折扇虚晃一招护住飞梁去路，示意你上前引开野猫！",
		"choices": [
			{
				"label": "借折扇身法轻跃震落茶印稳稳接住（解锁「墨竹点穴扇」· 钱文 +80 · 云舟情义 +20）",
				"reply": "野猫轻叫一声抱了干果跳入竹林，茶印完好如初！茶肆掌柜送来八十文厚谢，云舟也将「墨竹点穴扇」口诀赠你！",
				"effects": {"silver": 80, "affinity_yunzhou": 20, "understanding": 2},
				"set_flags": {"sq_market_3_done": true},
			},
			{
				"label": "轻放脆果哄它松爪再随云舟练扇（解锁「墨竹点穴扇」· 钱文 +60 · 心情 +12）",
				"reply": "山猫欢喜地抱果跑去，青松茶印重归茶肆，顾云舟击节传你一套点穴高招！",
				"effects": {"silver": 60, "affinity_yunzhou": 22, "mood": 12},
				"set_flags": {"sq_market_3_done": true},
			},
		],
	},
	# ---- 支线 4：《听岚心结》（听雨回廊 -> 后山松崖 -> 山脚茶市）----
	{
		"id": "sq_tinglan_1",
		"quest_id": "sq_tinglan",
		"quest_stage": 1,
		"scene_id": "stroll_corridor",
		"companion": "tinglan",
		"speaker": "沈听岚",
		"flag": "sq_tinglan_1_done",
		"min_affinity": 0,
		"place": "听雨回廊 · 檐角石凳",
		"line": "雨声沙沙里，沈听岚难得走神了一拍，剑锋微偏停在半空。问及缘由才轻声答道：「晨起在后山松崖石灯边练完剑，回来才发现腰间那枚旧松纹木剑坠不见了。」",
		"beats": [
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋看她收势微偏，关切问道：「师姐今日剑意有些心浮，莫非出了什么难处？」", "hero_expr": "sweat", "hero_emote": "question", "npc_expr": "sweat", "npc_emote": "dots"},
			{"side": "right", "speaker": "沈听岚", "text": "沈听岚微微垂眼：「晨起在松崖石灯旁练剑时，腰间那枚旧木剑坠不知何时散落了。」", "hero_expr": "serious", "hero_emote": "none", "npc_expr": "shy", "npc_emote": "sweat"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋立刻应声：「那剑坠师姐向来宝贵，我陪你再去后山松崖细细找回！」", "hero_expr": "serious", "hero_emote": "sparkle", "npc_expr": "happy", "npc_emote": "heart"},
		],
		"choices": [
			{
				"label": "温言宽解她别急，陪她细想晨练落脚处（听岚情义 +12 · 心情 +6 · 推进听岚心结）",
				"reply": "她轻点头道：「嗯，多半挂在后山松崖那盏石灯旁，咱们下回往松崖去瞧瞧。」",
				"effects": {"affinity_tinglan": 12, "mood": 6},
				"set_flags": {"sq_tinglan_1_done": true, "rm_active": true, "rm_l2_a": false},
			},
			{
				"label": "先陪她练完收势稳住心神再约往松崖寻物（剑术 +2 · 听岚情义 +10 · 推进听岚心结）",
				"reply": "见你这样笃定沉稳，沈听岚眉梢松展了些许：「好，一言为定，后山松崖见。」",
				"effects": {"sword": 2, "affinity_tinglan": 10},
				"set_flags": {"sq_tinglan_1_done": true, "rm_active": true, "rm_l2_a": true},
			},
		],
	},
	{
		"id": "sq_tinglan_2",
		"quest_id": "sq_tinglan",
		"quest_stage": 2,
		"scene_id": "stroll_pine_cliff",
		"companion": "tinglan",
		"speaker": "沈听岚",
		"flag": "sq_tinglan_2_done",
		"req_flag": "sq_tinglan_1_done",
		"min_affinity": 0,
		"place": "后山松崖 · 石灯青苔缝",
		"line": "拨开崖边石灯底座一丛山苔，果然露出那枚刻着松针的小木坠，只是坠角震出了一道浅裂痕。沈听岚指尖轻轻摸过：「这是母亲留下的旧物，我想拿去山脚茶市补好。」",
		"choices": [
			{
				"label": "用素巾细心包紧裂木坠陪她下山修补（听岚情义 +15 · 修为 +2）",
				"reply": "「山脚茶市有一位老木匠素善金线嵌木，有你陪我去，心里安稳多了。」",
				"effects": {"affinity_tinglan": 15, "cultivation": 2},
				"set_flags": {"sq_tinglan_2_done": true},
			},
			{
				"label": "护她顺松崖小径稳稳收剑下坡（听岚情义 +15 · 理解 +2）",
				"reply": "她把剑收鞘望你一眼：「难得烦心事落定，山脚茶市灯火正暖，我们走吧。」",
				"effects": {"affinity_tinglan": 15, "understanding": 2},
				"set_flags": {"sq_tinglan_2_done": true},
			},
		],
	},
	{
		"id": "sq_tinglan_3",
		"quest_id": "sq_tinglan",
		"quest_stage": 3,
		"scene_id": "stroll_market_street",
		"companion": "tinglan",
		"speaker": "沈听岚",
		"flag": "sq_tinglan_3_done",
		"req_flag": "sq_tinglan_2_done",
		"min_affinity": 0,
		"place": "山脚茶市 · 暖色灯笼铺",
		"line": "老匠人用一缕极细的铜丝稳稳填合裂痕，重新抛亮松纹木坠。沈听岚接过木坠系回剑穗，在茶市灯笼暖光下轻声开口：「心结已了，这路「寒霜反击心法」，也正该授与你。」",
		"choices": [
			{
				"label": "替她系稳剑穗记下反击卸力法诀（解锁功体「寒霜反击心法」· 攻击 +1 · 听岚情义 +25）",
				"reply": "「记紧：受敌近身一击莫要急退，借霜气卸力反抽一剑！」自此「寒霜反击心法」完全敞开！",
				"effects": {"affinity_tinglan": 25, "sword": 2, "mood": 12},
				"set_flags": {"sq_tinglan_3_done": true},
			},
			{
				"label": "在灯影石阶与她共饮一杯暖茶互托心志（解锁功体「寒霜反击心法」· 攻击 +1 · 修为 +3）",
				"reply": "沈听岚难得真切展颜：「有你在身边，蜀山风雪再急也不觉寒了。」",
				"effects": {"affinity_tinglan": 25, "cultivation": 3, "mood": 12},
				"set_flags": {"sq_tinglan_3_done": true},
			},
		],
	},
	# ---- 支线 5：《茶肆假药案》（山脚茶市 -> 百草药圃 -> 墨竹棋亭）----
	{
		"id": "sq_fake_herb_1",
		"quest_id": "sq_fake_herb",
		"quest_stage": 1,
		"scene_id": "stroll_market_street",
		"companion": "guantao",
		"hero_expr": "angry",
		"hero_emote": "exclaim",
		"npc_expr": "angry",
		"npc_emote": "anger",
		"speaker": "支线 ·《茶肆假药案》（第 1/3 步）",
		"flag": "sq_fake_herb_1_done",
		"place": "山脚茶市 · 药摊旧篓",
		"line": "山脚茶棚外有行商正高声兜售那批「蜀中老三七」，几个买客却怨味苦难当。余观涛师叔蹲身捻起一截药根皱眉：「形相近，断面却染了青灰粉！」",
		"beats": [
			{"side": "right", "speaker": "余观涛", "text": "茶棚外行商正高声兜售「蜀中老三七」！余观涛师叔蹲身捻起药根断口，沉脸怒喝：「胡说，断面竟染了一层青灰粉！」", "hero_expr": "angry", "hero_emote": "exclaim", "npc_expr": "angry", "npc_emote": "anger"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋闻言一惊，立刻走上前：「莫非是黑心游商拿野根染粉充好药？难怪几个乡邻直喊苦味刺口！」", "hero_expr": "surprised", "hero_emote": "exclaim", "npc_expr": "angry", "npc_emote": "none"},
			{"side": "right", "speaker": "余观涛", "text": "师叔冷声压低话音：「莫惊动旁人！留下真凭实据带回百草药圃，教唐小棠细验一遭！」", "hero_expr": "serious", "hero_emote": "qi", "npc_expr": "serious", "npc_emote": "dots"},
		],
		"choices": [
			{
				"label": "取下一截样品收作证物追踪来路（理解 +2 · 推进茶肆假药案）",
				"reply": "师叔颔首：「快拿去百草药圃给唐小棠细验成分，定能查清何人暗中换货。」",
				"effects": {"understanding": 2, "mood": 6},
				"set_flags": {"sq_fake_herb_1_done": true},
			},
			{
				"label": "先拦住旁人莫买并抄记摊主落款印号（理解 +2 · 剑术 +1）",
				"reply": "那摊主见你抄了货号顿时心虚收摊。回药圃请小棠验样便能顺线捉拿来人。",
				"effects": {"understanding": 2, "sword": 1},
				"set_flags": {"sq_fake_herb_1_done": true},
			},
			{
				"label": "★ 当场以辨药技艺捻粉验出假灰令摊主认错（钱文 +40 · 理解 +3）",
				"req_flag": "art_herb_won",
				"reply": "余观涛拍掌称快！被当场揭穿造假的游商低头赔出四十文验药费留下账单离去。",
				"effects": {"silver": 40, "understanding": 3, "mood": 10},
				"set_flags": {"sq_fake_herb_1_done": true},
			},
		],
	},
	{
		"id": "sq_fake_herb_2",
		"quest_id": "sq_fake_herb",
		"quest_stage": 2,
		"scene_id": "stroll_herb_valley",
		"companion": "xiaotang",
		"speaker": "支线 ·《茶肆假药案》（第 2/3 步）",
		"flag": "sq_fake_herb_2_done",
		"req_flag": "sq_fake_herb_1_done",
		"place": "百草药圃 · 银泉验药石案",
		"line": "唐小棠把药根浸入山泉清露，水面顿时浮起一层青灰浮末！她又气又好笑：「这是山坡野根用木炭水染出来的，货印正指向城西旧栈！」",
		"choices": [
			{
				"label": "请小棠开具真假比对药签携往棋亭对账（理解 +2 · 小棠情义 +15）",
				"reply": "小棠一笔一画写满证签：「顾云舟对山脚各家货栈账册极熟，把证签拿给他立刻就能收网！」",
				"effects": {"understanding": 2, "affinity_xiaotang": 15, "mood": 8},
				"set_flags": {"sq_fake_herb_2_done": true},
			},
			{
				"label": "同小棠配好真三七解方再动身查账（修为 +2 · 小棠情义 +15）",
				"reply": "药签收稳在袖里，唐小棠轻声交代查完假药早些回来用晚饭。",
				"effects": {"cultivation": 2, "affinity_xiaotang": 15, "mood": 8},
				"set_flags": {"sq_fake_herb_2_done": true},
			},
		],
	},
	{
		"id": "sq_fake_herb_3",
		"quest_id": "sq_fake_herb",
		"quest_stage": 3,
		"scene_id": "stroll_bamboo_pavilion",
		"companion": "yunzhou",
		"speaker": "支线 ·《茶肆假药案》（第 3/3 步）",
		"flag": "sq_fake_herb_3_done",
		"req_flag": "sq_fake_herb_2_done",
		"place": "墨竹棋亭 · 竹案对簿",
		"line": "顾云舟接过药签翻了三页行栈薄册，折扇一合笑道：「果然是外乡游商私混！我已差人报与集镇街保扣下整批假货，还追回了百姓九十文退银与一册护身硬功札记。」",
		"choices": [
			{
				"label": "收下赏银并研习护体化劲卸力诀（钱文 +90 · 实战受击减伤 +1 · 理解 +3）",
				"reply": "茶肆假药风波全盘平息！你通晓护体卸劲法门，阵前受击减伤再添一层。",
				"effects": {"silver": 90, "understanding": 3, "affinity_yunzhou": 18, "mood": 12},
				"set_flags": {"sq_fake_herb_3_done": true},
			},
			{
				"label": "同云舟、小棠将赏金补入山门药房基金（钱文 +90 · 受击减伤 +1 · 全员情义 +10）",
				"reply": "集镇百姓连连称赞蜀山年轻弟子正直清白，名声远传山脚。",
				"effects": {"silver": 90, "affinity_tinglan": 10, "affinity_xiaotang": 12, "affinity_yunzhou": 15, "mood": 14},
				"set_flags": {"sq_fake_herb_3_done": true},
			},
		],
	},
	# ---- 支线 6：《酒剑老人》（墨竹棋亭 -> 山脚茶市 -> 后山松崖）----
	{
		"id": "sq_drunk_elder_1",
		"quest_id": "sq_drunk_elder",
		"quest_stage": 1,
		"scene_id": "stroll_bamboo_pavilion",
		"companion": "guantao",
		"hero_expr": "surprised",
		"hero_emote": "exclaim",
		"npc_expr": "happy",
		"npc_emote": "sparkle",
		"speaker": "支线 ·《酒剑老人》（第 1/3 步）",
		"flag": "sq_drunk_elder_1_done",
		"place": "墨竹棋亭 · 竹影阶前",
		"line": "一名背挂青芦酒壶的青衫老人歪坐在竹阶上，拿一截干竹枝连续三挑竟点落七片竹叶而茶碗纹丝不动！他斜眼瞧你：「年轻人想学连斩快剑？去山下茶市替我买一壶陈酒来。」",
		"beats": [
			{"side": "right", "speaker": "游剑老人", "text": "青衫老人拿干竹枝随意三挑，竟接连点落七片竹叶而石桌茶碗纹丝不动！", "hero_expr": "surprised", "hero_emote": "exclaim", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋看得大惊失色，连忙拱手：「前辈这手挑叶连剑好快！敢问前辈大名？」", "hero_expr": "surprised", "hero_emote": "question", "npc_expr": "happy", "npc_emote": "music"},
			{"side": "right", "speaker": "游剑老人", "text": "老人斜眼打量你大笑：「少问名号！想学这套连斩快剑，先下山到茶市替我抱一壶青城陈酒来！」", "hero_expr": "proud", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "拱手应下前往山脚茶市去买陈酒（剑术 +2 · 推进酒剑老人）",
				"reply": "老人哈哈大笑挥挥枯枝：「记住，只要茶市那家的青城陈酒，旁家水太淡！」",
				"effects": {"sword": 2, "mood": 6},
				"set_flags": {"sq_drunk_elder_1_done": true},
			},
			{
				"label": "先记下老人挑落竹叶的腕底连击节奏（理解 +2 · 剑术 +1）",
				"reply": "老人微眯老眼暗暗赞许，指尖往山下茶市一指，教你速去速回。",
				"effects": {"understanding": 2, "sword": 1},
				"set_flags": {"sq_drunk_elder_1_done": true},
			},
			{
				"label": "★ 随手截落两片飞叶还招讨得老人点拨（剑术 +4 · 钱文 +30）",
				"req_stat": {"key": "sword", "min": 6},
				"reply": "游剑老人睁眼笑赞：「好小子手底竟真有两下！」当即先多传你两记转腕要领！",
				"effects": {"sword": 4, "silver": 30, "mood": 12},
				"set_flags": {"sq_drunk_elder_1_done": true},
			},
		],
	},
	{
		"id": "sq_drunk_elder_2",
		"quest_id": "sq_drunk_elder",
		"quest_stage": 2,
		"scene_id": "stroll_market_street",
		"companion": "guantao",
		"speaker": "支线 ·《酒剑老人》（第 2/3 步）",
		"flag": "sq_drunk_elder_2_done",
		"req_flag": "sq_drunk_elder_1_done",
		"place": "山脚茶市 · 青城陈酒摊",
		"line": "你在青石老街尽头找见了青城老酒坛！余观涛师叔恰也走过街角，见你抱着酒坛挑眉一笑：「莫不是遇见那位行踪不定的游剑前辈了？去后山松崖，他此刻定在那里等酒。」",
		"choices": [
			{
				"label": "花 20 文买下陈酒带往后山松崖（钱文 -20 · 剑术 +2 · 推进酒剑老人）",
				"silver_cost": 20,
				"reply": "酒坛封泥还未开却酒香隐隐透出，余师叔教你留心记下老前辈的换步收剑式。",
				"effects": {"sword": 2, "mood": 8},
				"set_flags": {"sq_drunk_elder_2_done": true},
			},
			{
				"label": "替老摊主搬齐三坛老酒换得一壶新酒（修为 +2 · 心情 +8）",
				"reply": "摊主大方送你一壶上好陈酒，省下盘缠赶往后山松崖！",
				"effects": {"cultivation": 2, "mood": 8},
				"set_flags": {"sq_drunk_elder_2_done": true},
			},
		],
	},
	{
		"id": "sq_drunk_elder_3",
		"quest_id": "sq_drunk_elder",
		"quest_stage": 3,
		"scene_id": "stroll_pine_cliff",
		"companion": "guantao",
		"speaker": "支线 ·《酒剑老人》（第 3/3 步）",
		"flag": "sq_drunk_elder_3_done",
		"req_flag": "sq_drunk_elder_2_done",
		"place": "后山松崖 · 云海断石",
		"line": "老人拔开酒封连饮三口，身形立时化作一道疾风在松崖起落三回，每挥一剑皆带出急切破空后势：「看清楚了！击倒一人莫收力，借那口势直转下一剑，便是「疾风连斩诀」！」",
		"choices": [
			{
				"label": "按诀连斩松影领悟再动心法（解锁功体「疾风连斩诀」· 攻击 +1 · 剑术 +3）",
				"reply": "连出三剑一气贯通！「疾风连斩诀」心法自此完全开放，可随时在 [K] 剑心行囊启用！",
				"effects": {"sword": 3, "mood": 15, "understanding": 2},
				"set_flags": {"sq_drunk_elder_3_done": true},
			},
			{
				"label": "请教老人收剑养气稳住双动真气（解锁功体「疾风连斩诀」· 攻击 +1 · 修为 +3）",
				"reply": "老人抛空酒壶大笑飘然下崖，山谷只余「莫负好剑法」五字回音。",
				"effects": {"cultivation": 3, "sword": 2, "mood": 15},
				"set_flags": {"sq_drunk_elder_3_done": true},
			},
		],
	},
	# ---- 支线 7：《双城名剑录》（听雨回廊 -> 后山松崖 -> 山脚茶市）----
	{
		"id": "sq_dual_blade_1",
		"quest_id": "sq_dual_blade",
		"quest_stage": 1,
		"scene_id": "stroll_corridor",
		"companion": "yunzhou",
		"speaker": "支线 ·《双城名剑录》（第 1/3 步）",
		"flag": "sq_dual_blade_1_done",
		"place": "听雨回廊 · 旧书架箱",
		"line": "你与顾云舟在廊檐旧木箱中整理前人剑录，翻出半本残破画卷，封皮竟题着《锦官与钱塘双城名剑录》，内页详记江南西川两位前辈交手换招之法！",
		"choices": [
			{
				"label": "抄录序言残段带去松崖请师叔核验（理解 +2 · 云舟情义 +10）",
				"reply": "顾云舟眼睛微亮：「余观涛师叔年轻时曾游历锦官与临安，拿去松崖问他最妥当！」",
				"effects": {"understanding": 2, "affinity_yunzhou": 10},
				"set_flags": {"sq_dual_blade_1_done": true},
			},
			{
				"label": "细辨序中双剑呼吸运气图标记（修为 +2 · 理解 +1）",
				"reply": "卷中记着「出招蓄元、左右连击」六字总诀，令人神往。",
				"effects": {"cultivation": 2, "understanding": 1},
				"set_flags": {"sq_dual_blade_1_done": true},
			},
			{
				"label": "★ 以书画六艺考定水墨勾连补全序言残句（理解 +4 · 云舟情义 +18）",
				"req_flag": "art_calligraphy_won",
				"reply": "顾云舟惊赞：「行草笔意竟全对上了！」残序中还另夹着一道行功捷径。",
				"effects": {"understanding": 4, "cultivation": 2, "affinity_yunzhou": 18},
				"set_flags": {"sq_dual_blade_1_done": true},
			},
		],
	},
	{
		"id": "sq_dual_blade_2",
		"quest_id": "sq_dual_blade",
		"quest_stage": 2,
		"scene_id": "stroll_pine_cliff",
		"companion": "guantao",
		"speaker": "支线 ·《双城名剑录》（第 2/3 步）",
		"flag": "sq_dual_blade_2_done",
		"req_flag": "sq_dual_blade_1_done",
		"place": "后山松崖 · 观风石座",
		"line": "余观涛师叔接过半页残序轻叹一声：「这确是我三十年前赴杭州钱塘观潮时抄回的真本！下册前阵子教山脚旧书摊老板收去修补装帧了，你们快去取回。」",
		"choices": [
			{
				"label": "问明书摊摊主记号动身下山查收（剑术 +2 · 修为 +2）",
				"reply": "师叔教你提他名号前去拿取：「集齐上下双卷，里面藏着「苍玄化元神功」的运气门径。」",
				"effects": {"sword": 2, "cultivation": 2},
				"set_flags": {"sq_dual_blade_2_done": true},
			},
			{
				"label": "先演半式师叔所传起手吸气诀（修为 +3 · 心情 +8）",
				"reply": "气随剑起竟隐约有吸纳回流之势，越发想早日得见下册全篇！",
				"effects": {"cultivation": 3, "mood": 8},
				"set_flags": {"sq_dual_blade_2_done": true},
			},
		],
	},
	{
		"id": "sq_dual_blade_3",
		"quest_id": "sq_dual_blade",
		"quest_stage": 3,
		"scene_id": "stroll_market_street",
		"companion": "yunzhou",
		"speaker": "支线 ·《双城名剑录》（第 3/3 步）",
		"flag": "sq_dual_blade_3_done",
		"req_flag": "sq_dual_blade_2_done",
		"place": "山脚茶市 · 旧书墨摊",
		"line": "老书铺老板早把修补一新的《双城名剑录》下册收在青木匣中！顾云舟展开两册合对，纸页金线竟拼成一幅「苍玄化元行功周天全图」，光华清透！",
		"choices": [
			{
				"label": "按周天全图运功悟透化元吸血要诀（解锁「苍玄化元神功」· 感悟 +1 · 理解 +3）",
				"reply": "自此出招吸取 25% 气血、回气 +8 并可触发左右连击！「苍玄化元神功」已完全解锁！",
				"effects": {"understanding": 3, "affinity_yunzhou": 18, "mood": 14},
				"set_flags": {"sq_dual_blade_3_done": true},
			},
			{
				"label": "记下双城名剑传闻准备亲赴成都杭州印证（解锁「苍玄化元神功」· 感悟 +1 · 钱文 +40）",
				"reply": "双城画卷与功体法诀双双归入剑心行囊，下山游历更有十足底气！",
				"effects": {"silver": 40, "affinity_yunzhou": 18, "understanding": 2, "mood": 12},
				"set_flags": {"sq_dual_blade_3_done": true},
			},
		],
	},
	# ---- 支线 8：《百草义诊》（百草药圃 -> 听雨回廊 -> 山脚茶市）----
	{
		"id": "sq_plague_aid_1",
		"quest_id": "sq_plague_aid",
		"quest_stage": 1,
		"scene_id": "stroll_herb_valley",
		"companion": "xiaotang",
		"speaker": "支线 ·《百草义诊》（第 1/3 步）",
		"flag": "sq_plague_aid_1_done",
		"place": "百草药圃 · 大药鼎前",
		"line": "多日山雨湿寒，集镇与外院不少长者着凉咳嗽。唐小棠正急得团团转盯着三口大鼎熬生姜苏叶汤：「药汤煎好了，缺人端去听雨回廊一起分桶送上山门与街市！」",
		"choices": [
			{
				"label": "协助挑水添药煎足三大桶温热药汤（修为 +2 · 小棠情义 +12）",
				"reply": "热腾腾的姜苏药香满园飘开！快拎去听雨廊找沈听岚一同分送。",
				"effects": {"cultivation": 2, "affinity_xiaotang": 12, "mood": 8},
				"set_flags": {"sq_plague_aid_1_done": true},
			},
			{
				"label": "将药汤细分成十几个防漏小瓷瓶装筐（理解 +2 · 小棠情义 +12）",
				"reply": "小棠竖指称赞你想得周全，两人扛起药筐便往回廊赶去。",
				"effects": {"understanding": 2, "affinity_xiaotang": 12, "mood": 8},
				"set_flags": {"sq_plague_aid_1_done": true},
			},
		],
	},
	{
		"id": "sq_plague_aid_2",
		"quest_id": "sq_plague_aid",
		"quest_stage": 2,
		"scene_id": "stroll_corridor",
		"companion": "tinglan",
		"speaker": "支线 ·《百草义诊》（第 2/3 步）",
		"flag": "sq_plague_aid_2_done",
		"req_flag": "sq_plague_aid_1_done",
		"place": "听雨回廊 · 廊下长案",
		"line": "沈听岚二话不说放下剑鞘，披了雨蓑帮忙把药桶一一摆开：「外院师弟师妹我已先送过一轮，还剩山脚茶市那几户孤老街坊，咱们这就撑伞同送过去！」",
		"choices": [
			{
				"label": "与听岚肩挑药桶迎着山雨急行（听岚情义 +15 · 剑术 +1 · 心情 +8）",
				"reply": "听岚替你稳住肩担一边笑道：「习武之人，原就该先护得住身边烟火百姓。」",
				"effects": {"affinity_tinglan": 15, "sword": 1, "mood": 8},
				"set_flags": {"sq_plague_aid_2_done": true},
			},
			{
				"label": "调动山门同门轮流护桶往茶市义诊（听岚情义 +15 · 修为 +2）",
				"reply": "众人齐心协力下山，不过两刻钟便平安抵达山脚茶市牌坊！",
				"effects": {"affinity_tinglan": 15, "cultivation": 2, "mood": 8},
				"set_flags": {"sq_plague_aid_2_done": true},
			},
		],
	},
	{
		"id": "sq_plague_aid_3",
		"quest_id": "sq_plague_aid",
		"quest_stage": 3,
		"scene_id": "stroll_market_street",
		"companion": "xiaotang",
		"speaker": "支线 ·《百草义诊》（第 3/3 步）",
		"flag": "sq_plague_aid_3_done",
		"req_flag": "sq_plague_aid_2_done",
		"place": "山脚茶市 · 义诊长棚",
		"line": "三位同门齐在山脚茶棚熬汤施药，老幼接过热汤连连笑颜拱手道谢！唐小棠欢喜地将一瓶精炼养元回春草露与长寿诀一并交给你的行囊。",
		"choices": [
			{
				"label": "服下一碗固本草露同祝义诊圆满（气血上限 +12 · 回春草露 +1 · 全员情义 +15）",
				"reply": "药汤暖入心脉，气脉壮实了整整一大截！三位同门相视而笑，情义愈发深厚。",
				"effects": {"affinity_tinglan": 15, "affinity_xiaotang": 15, "affinity_yunzhou": 15, "cultivation": 3, "mood": 18},
				"set_flags": {"sq_plague_aid_3_done": true},
			},
			{
				"label": "立约每逢寒雨便来山脚茶棚义诊一回（气血 +12 · 回春草露 +1 · 钱文 +40）",
				"reply": "茶肆老板偷偷塞来一吊感谢钱与几斤甜点，山门侠名随暖意漫开。",
				"effects": {"silver": 40, "affinity_tinglan": 15, "affinity_xiaotang": 15, "affinity_yunzhou": 15, "mood": 18},
				"set_flags": {"sq_plague_aid_3_done": true},
			},
		],
	},
	# ---- 支线 9：《青城宿敌录》（后山松崖 -> 山脚茶市 -> 听雨回廊 -> 松崖宿敌决战）----
	{
		"id": "sq_rival_1",
		"quest_id": "sq_rival",
		"quest_stage": 1,
		"scene_id": "stroll_pine_cliff",
		"companion": "luchenzhou",
		"hero_expr": "serious",
		"hero_emote": "exclaim",
		"npc_expr": "serious",
		"npc_emote": "qi",
		"speaker": "青城陆沉舟",
		"flag": "sq_rival_1_done",
		"place": "后山松崖 · 试锋台前",
		"line": "青城山少主陆沉舟冷笑一声抱剑立在崖风里：「听闻蜀山新进了个使木剑的小师弟？别光躲在山门练花架子，敢接我一记松风贴招么？」",
		"beats": [
			{"side": "right", "speaker": "青城陆沉舟", "text": "陆沉舟抱剑立在松崖风口冷笑：「听闻蜀山新进了个练慢剑的江砚秋？敢不敢接我半招青城快剑试试成色？」", "hero_expr": "serious", "hero_emote": "exclaim", "npc_expr": "serious", "npc_emote": "qi"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋稳住剑柄直视过去：「蜀山弟子从不怕战，陆师兄既上门论剑，请先出招吧！」", "hero_expr": "proud", "hero_emote": "sparkle", "npc_expr": "serious", "npc_emote": "none"},
			{"side": "right", "speaker": "青城陆沉舟", "text": "他眼中闪过一丝兴味：「倒还有些胆色！我在山脚茶市留半日看你行事，别教我失望。」", "hero_expr": "serious", "hero_emote": "qi", "npc_expr": "serious", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "凝剑正步硬接他试探剑风三记（剑术 +2 · 推进青城宿敌录）",
				"reply": "双剑虚晃错开，陆沉舟收剑冷笑一声：「步法倒是稳得很，咱们山下见。」",
				"effects": {"sword": 2, "mood": 6},
				"set_flags": {"sq_rival_1_done": true},
			},
			{
				"label": "冷静看穿他快剑换步收力破绽（理解 +2 · 推进青城宿敌录）",
				"reply": "他斜看你一眼眉梢挑起：「眼神倒是准，竟看出我收势那一下虚招。」",
				"effects": {"understanding": 2, "sword": 1},
				"set_flags": {"sq_rival_1_done": true},
			},
			{
				"label": "★ 以硬碰硬当场反震木剑压下其锋（剑术 +4 · 钱文 +35）",
				"req_stat": {"key": "sword", "min": 5},
				"reply": "陆沉舟虎口微震退了半步，竟哈哈笑开：「大快人心！蜀山这回终于来个能打的！」",
				"effects": {"sword": 4, "silver": 35, "mood": 10},
				"set_flags": {"sq_rival_1_done": true},
			},
		],
	},
	{
		"id": "sq_rival_2",
		"quest_id": "sq_rival",
		"quest_stage": 2,
		"scene_id": "stroll_market_street",
		"companion": "luchenzhou",
		"hero_expr": "surprised",
		"hero_emote": "question",
		"npc_expr": "serious",
		"npc_emote": "sweat",
		"speaker": "青城陆沉舟",
		"flag": "sq_rival_2_done",
		"req_flag": "sq_rival_1_done",
		"place": "山脚茶市 · 巷口旧石阶",
		"line": "茶市偏巷竟见陆沉舟背对摊主，冷着脸把一袋碎银放在卖药阿婆箩筐里，自己转身正撞上你。他微顿一瞬别过脸去：「少多管闲事……药铺找零掉了算了。」",
		"beats": [
			{"side": "right", "speaker": "青城陆沉舟", "text": "陆沉舟冷脸把碎银放在老阿婆药筐里，一抬头撞见你顿时一惊：「看什么看？找零掉地下算了！」", "hero_expr": "surprised", "hero_emote": "question", "npc_expr": "serious", "npc_emote": "sweat"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋忍俊不禁拱手笑道：「陆师兄嘴冷心热，看来并非寻常孤高之辈。」", "hero_expr": "happy", "hero_emote": "sparkle", "npc_expr": "serious", "npc_emote": "anger"},
		],
		"choices": [
			{
				"label": "递去一盏粗茶默契不拆穿他（理解 +2 · 心情 +12 · 推进宿敌录）",
				"reply": "陆沉舟接茶一口饮尽，神色终于缓和几分：「回听雨回廊候着，正式战贴夜前送到。」",
				"effects": {"understanding": 2, "mood": 12},
				"set_flags": {"sq_rival_2_done": true},
			},
			{
				"label": "顺势同他约好公平切磋莫牵连外人（剑术 +2 · 修为 +2）",
				"reply": "他点头应下：「正合我意！江湖论剑只凭手里青锋说话。」",
				"effects": {"sword": 2, "cultivation": 2},
				"set_flags": {"sq_rival_2_done": true},
			},
			{
				"label": "★ 随口点破他剑穗同系蜀青旧结（理解 +3 · 钱文 +40）",
				"req_stat": {"key": "understanding", "min": 5},
				"reply": "陆沉舟一惊良久长叹一声：「原以为天下唯青城剑最真……你这双眼倒看得真切。」",
				"effects": {"understanding": 3, "silver": 40, "mood": 10},
				"set_flags": {"sq_rival_2_done": true},
			},
		],
	},
	{
		"id": "sq_rival_3",
		"quest_id": "sq_rival",
		"quest_stage": 3,
		"scene_id": "stroll_corridor",
		"companion": "luchenzhou",
		"hero_expr": "proud",
		"hero_emote": "qi",
		"npc_expr": "serious",
		"npc_emote": "sparkle",
		"speaker": "青城陆沉舟",
		"flag": "sq_rival_3_done",
		"req_flag": "sq_rival_2_done",
		"place": "听雨回廊 · 青石栏畔",
		"line": "细雨檐下插着一枚青铜战帖，陆沉舟立在柱影外抱拳致意：「三日松崖之约已定，我在后山试锋台候你真章。胜我一回，方算真有下山闯荡的份量！」",
		"choices": [
			{
				"label": "双手接下战帖约战后山松崖（开启「宿敌决战 · 松崖定锋」· 剑术 +3 · 心情 +12）",
				"reply": "自此可随时赴「后山松崖」或点「习武」面迎陆沉舟 3D 决战，首胜得 150 文、解锁天书「万剑归宗」！",
				"effects": {"sword": 3, "mood": 12, "cultivation": 2},
				"set_flags": {"sq_rival_3_done": true},
			},
			{
				"label": "请听岚同往松崖观战见证此约（开启「宿敌决战 · 松崖定锋」· 全员情义 +10）",
				"reply": "陆沉舟点头大笑：「好！便请蜀山同门一同作证！」松崖战台已全面开启！",
				"effects": {"sword": 2, "affinity_tinglan": 10, "affinity_yunzhou": 10, "mood": 12},
				"set_flags": {"sq_rival_3_done": true},
			},
		],
	},
	{
		"id": "bond_tinglan_40",
		"flag": "bond_tinglan_40_done",
		"bond_tier": true,
		"min_affinity": 40,
		"scene_id": "stroll_corridor",
		"companion": "tinglan",
		"hero_expr": "shy",
		"hero_emote": "heart",
		"npc_expr": "happy",
		"npc_emote": "heart",
		"speaker": "同门情义 · 沈听岚（情义 40）",
		"place": "听雨回廊 · 霜灯夜檐",
		"line": "晚雨将霁，沈听岚见你收剑入廊，递来一块温热干巾与两盏热茶：「近来你出剑比初入山门时稳多了。来，教你一招听雨廊护身化劲。」",
		"beats": [
			{"side": "right", "speaker": "沈听岚", "text": "晚雨将霁，沈听岚随手递来温热干巾与两盏热茶：「近来你出剑比初入山门时稳多了。」", "hero_expr": "shy", "hero_emote": "heart", "npc_expr": "happy", "npc_emote": "heart"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋接过茶盏心头一暖：「都是师姐连日陪我拆招指点之功。」", "hero_expr": "happy", "hero_emote": "sparkle", "npc_expr": "shy", "npc_emote": "heart"},
			{"side": "right", "speaker": "沈听岚", "text": "她望你一笑：「光嘴甜可不行，我把听雨廊沉肩化劲的法门一并授你，往后阵前相互照应！」", "hero_expr": "serious", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "依她指点练习沉肩卸剑之法（实战受击减伤 +1 · 初真气 +10）",
				"reply": "你依诀行气两周天，浑身护体真气越发凝实：「往后阵前护背，我自信得过你。」",
				"effects": {"cultivation": 2, "mood": 10, "affinity_tinglan": 8},
				"set_flags": {"bond_tinglan_40_done": true},
			},
			{
				"label": "陪她静坐檐下擦亮双剑叙旧（受击减伤 +1 · 剑术 +2）",
				"reply": "双剑并陈于竹案上，她眼尾笑意轻落：「这廊下的灯，往后总给你留一盏。」",
				"effects": {"sword": 2, "mood": 10, "affinity_tinglan": 10},
				"set_flags": {"bond_tinglan_40_done": true},
			},
		],
	},
	{
		"id": "bond_tinglan_60",
		"flag": "bond_tinglan_60_done",
		"req_flag": "bond_tinglan_40_done",
		"bond_tier": true,
		"min_affinity": 60,
		"scene_id": "stroll_pine_cliff",
		"companion": "tinglan",
		"speaker": "同门情义 · 沈听岚（情义 60）",
		"place": "后山松崖 · 云海剑坪",
		"line": "松崖山风劲吹，沈听岚并剑立于青石崖畔，回头望你：「你我的剑路已能相生互补。今日不必留手，与我同演一遍「霜雪穿云」双人合击！」",
		"choices": [
			{
				"label": "抢步交剑试演正面合击强袭（合击「霜雪穿云」倍率 +25% · 剑术 +3）",
				"reply": "双剑交鸣如清越松涛，风雪剑气贯穿半崖！自此听岚同行合击威力再上一层。",
				"effects": {"sword": 3, "mood": 10, "affinity_tinglan": 8},
				"set_flags": {"bond_tinglan_60_done": true, "stroll_combo_tinglan": true},
			},
			{
				"label": "侧翼掩护练习换位夹击步法（合击威力 +25% · 理解 +3）",
				"reply": "一攻一守全无半点阻难，沈听岚收剑微喘却笑得极欢：「江湖再大，有你合阵便无所退避。」",
				"effects": {"understanding": 3, "mood": 10, "affinity_tinglan": 8},
				"set_flags": {"bond_tinglan_60_done": true, "stroll_combo_tinglan": true},
			},
		],
	},
	{
		"id": "bond_tinglan_80",
		"flag": "bond_tinglan_80_done",
		"req_flag": "bond_tinglan_60_done",
		"bond_tier": true,
		"min_affinity": 80,
		"scene_id": "stroll_corridor",
		"companion": "tinglan",
		"speaker": "同门情义 · 沈听岚（情义 80）",
		"place": "听雨回廊 · 红灯旧案",
		"line": "夜深廊静，沈听岚取出一枚冰纹剑坠亲手系在你剑柄上，声音低却笃定：「这一路风霜同担，往后无论下山还是入蜀中江湖，你我剑心相连，生死相托。」",
		"choices": [
			{
				"label": "反手递出青松剑坠换礼定约（全剑招攻击 +2 · 气血上限 +6）",
				"reply": "冰纹剑坠轻叩剑柄，真气在周身流转充盈，战意静稳如松。",
				"effects": {"sword": 3, "cultivation": 3, "mood": 15, "affinity_tinglan": 10},
				"set_flags": {"bond_tinglan_80_done": true},
			},
			{
				"label": "立约定诺共护蜀山并试最终剑诀（全剑招攻击 +2 · 气血上限 +6）",
				"reply": "她轻握剑鞘颔首：「好。往后前路再险，我也陪你一剑破之。」",
				"effects": {"sword": 4, "mood": 15, "affinity_tinglan": 10},
				"set_flags": {"bond_tinglan_80_done": true},
			},
		],
	},
	{
		"id": "bond_xiaotang_40",
		"flag": "bond_xiaotang_40_done",
		"bond_tier": true,
		"min_affinity": 40,
		"scene_id": "stroll_herb_valley",
		"companion": "xiaotang",
		"speaker": "同门情义 · 唐小棠（情义 40）",
		"place": "百草药圃 · 银泉石鼎",
		"line": "唐小棠捧着两瓶刚熬好的翠绿露水朝你招手：「你天天替药圃帮忙跑腿，我新配了「随身回春露」，往后下阵打架尽管喊我同去，我用银针护着你！」",
		"choices": [
			{
				"label": "接过药露并与她对记穴位银针呼应（解锁小棠助战 · 回春草露 +1）",
				"reply": "唐小棠高兴得眉眼弯弯，往你行囊里稳稳塞进一大瓶随阵草露。",
				"effects": {"cultivation": 2, "mood": 10, "affinity_xiaotang": 10},
				"set_flags": {"bond_xiaotang_40_done": true, "companion_xiaotang": true},
			},
			{
				"label": "蹲在泉边替她分装新采百草（解锁小棠助战 · 回春草露 +1）",
				"reply": "药香沾衣，小棠顺手又给你塞了几颗甜梅：「记得阵上别只顾硬拼！」",
				"effects": {"understanding": 2, "mood": 12, "affinity_xiaotang": 10},
				"set_flags": {"bond_xiaotang_40_done": true, "companion_xiaotang": true},
			},
		],
	},
	{
		"id": "bond_xiaotang_60",
		"flag": "bond_xiaotang_60_done",
		"req_flag": "bond_xiaotang_40_done",
		"bond_tier": true,
		"min_affinity": 60,
		"scene_id": "stroll_market_street",
		"companion": "xiaotang",
		"speaker": "同门情义 · 唐小棠（情义 60）",
		"place": "山脚茶市 · 竹溪药棚",
		"line": "山脚市集刚收市，唐小棠拉你在老药铺门口研起新方子，神采飞扬：「把蜀山百草露配上破障散，战中「青囊回春」一口能救回更多人，你替我试成色！」",
		"choices": [
			{
				"label": "当场同调药方试定火候（合击治疗 +4 · 惊鸿破障散 +1）",
				"reply": "药汤清亮飘香，小棠拍掌叫好：「成了！今后阵上咱们再也不怕持久战！」",
				"effects": {"cultivation": 3, "mood": 12, "affinity_xiaotang": 8},
				"set_flags": {"bond_xiaotang_60_done": true, "stroll_combo_xiaotang": true},
			},
			{
				"label": "记下药材配伍要领备作随身急救（合击治疗 +4 · 破障散 +1）",
				"reply": "你在小本子上工整抄录完毕，小棠笑着往里面夹了张银针百草符。",
				"effects": {"understanding": 3, "mood": 12, "affinity_xiaotang": 8},
				"set_flags": {"bond_xiaotang_60_done": true, "stroll_combo_xiaotang": true},
			},
		],
	},
	{
		"id": "bond_xiaotang_80",
		"flag": "bond_xiaotang_80_done",
		"req_flag": "bond_xiaotang_60_done",
		"bond_tier": true,
		"min_affinity": 80,
		"scene_id": "stroll_herb_valley",
		"companion": "xiaotang",
		"speaker": "同门情义 · 唐小棠（情义 80）",
		"place": "百草药圃 · 灵泉花径",
		"line": "清晨阳光穿过药棚，唐小棠认真捧出师传绿玉药匣，塞进你怀里一部分好药灵散：「师姐说江湖险重，我这辈子最拿手的活命药散，全留一份替你压底。」",
		"choices": [
			{
				"label": "郑重收下灵药固本养元（气血上限 +10 · 服药效用 +25%）",
				"reply": "药力温润流转经脉，只觉周身气脉皆生出长久底气。",
				"effects": {"cultivation": 4, "mood": 15, "affinity_xiaotang": 10},
				"set_flags": {"bond_xiaotang_80_done": true},
			},
			{
				"label": "与她约定走遍蜀中悬壶采药（气血上限 +10 · 服药效用 +25%）",
				"reply": "唐小棠红着耳尖点点头：「说定了！下回下山去成都杭州，还一起逛药市！」",
				"effects": {"mood": 18, "cultivation": 3, "affinity_xiaotang": 10},
				"set_flags": {"bond_xiaotang_80_done": true},
			},
		],
	},
	{
		"id": "bond_yunzhou_40",
		"flag": "bond_yunzhou_40_done",
		"bond_tier": true,
		"min_affinity": 40,
		"scene_id": "stroll_bamboo_pavilion",
		"companion": "yunzhou",
		"speaker": "同门情义 · 顾云舟（情义 40）",
		"place": "墨竹棋亭 · 青石棋案",
		"line": "顾云舟用折扇压住棋谱一角，见你步入竹林便抬头一笑：「你的剑路已极锋锐，战棋换位还缺个观全局之人。从今日起，随你出阵点穴破招，算我一份！」",
		"choices": [
			{
				"label": "与他并肩复盘一局攻守棋阵（解锁云舟助战 · 周天感悟 +1）",
				"reply": "黑白棋子落案分明，顾云舟合扇起身：「往后战场破敌生门，由我替你寻出来。」",
				"effects": {"understanding": 3, "mood": 10, "affinity_yunzhou": 10},
				"set_flags": {"bond_yunzhou_40_done": true, "companion_yunzhou": true},
			},
			{
				"label": "借他墨笔记下几式二格破阵变招（解锁云舟助战 · 周天感悟 +1）",
				"reply": "墨香清润，顾云舟拱手笑道：「二格之内判笔点穴，绝不教外人近你衣角。」",
				"effects": {"understanding": 2, "sword": 2, "affinity_yunzhou": 10},
				"set_flags": {"bond_yunzhou_40_done": true, "companion_yunzhou": true},
			},
		],
	},
	{
		"id": "bond_yunzhou_60",
		"flag": "bond_yunzhou_60_done",
		"req_flag": "bond_yunzhou_40_done",
		"bond_tier": true,
		"min_affinity": 60,
		"scene_id": "stroll_bamboo_pavilion",
		"companion": "yunzhou",
		"speaker": "同门情义 · 顾云舟（情义 60）",
		"place": "墨竹棋亭 · 竹影风廊",
		"line": "林间落叶飞旋，顾云舟手腕轻抖，墨扇接连点中七片竹叶：「光靠硬拼太耗真气，不如由我先点破门户破绽，你顺势绕背出剑，「玄机墨阵」自当水到渠成！」",
		"choices": [
			{
				"label": "练熟「绕背切入+墨扇点星」连招（合击威力 +25% · 侧背袭 +10%）",
				"reply": "你一剑从竹影斜刺穿出，正契顾云舟扇风点穴方位，两人击掌称好！",
				"effects": {"understanding": 3, "sword": 2, "affinity_yunzhou": 8},
				"set_flags": {"bond_yunzhou_60_done": true, "stroll_combo_yunzhou": true},
			},
			{
				"label": "请他把破阵图要背批注在你行囊笺上（合击威力 +25% · 侧背袭 +10%）",
				"reply": "几行笔迹如剑意游走纸上，侧翼袭敌的门道顿时清亮如镜。",
				"effects": {"understanding": 4, "mood": 10, "affinity_yunzhou": 8},
				"set_flags": {"bond_yunzhou_60_done": true, "stroll_combo_yunzhou": true},
			},
		],
	},
	{
		"id": "bond_yunzhou_80",
		"flag": "bond_yunzhou_80_done",
		"req_flag": "bond_yunzhou_60_done",
		"bond_tier": true,
		"min_affinity": 80,
		"scene_id": "stroll_pine_cliff",
		"companion": "yunzhou",
		"speaker": "同门情义 · 顾云舟（情义 80）",
		"place": "后山松崖 · 星石观台",
		"line": "暮色四合，顾云舟将一卷亲笔批注满页的《松风星图剑录》郑重托付给你：「天下棋局易老，唯独知音难逢。这里头我补全了变招法门，能教你的大招更快回转。」",
		"choices": [
			{
				"label": "当即依星图转腕试演快速变招（所有剑招间隔 -1 · 初真气 +15）",
				"reply": "真气与招式转承之间再无空档，重剑绝招调息大减！",
				"effects": {"understanding": 4, "sword": 3, "mood": 15, "affinity_yunzhou": 10},
				"set_flags": {"bond_yunzhou_80_done": true},
			},
			{
				"label": "邀他往后并肩同记双城江湖见闻录（剑招间隔 -1 · 初真气 +15）",
				"reply": "顾云舟展扇笑叹：「一言为定，这天下棋局，你持剑、我执笔，一起走一遍！」",
				"effects": {"understanding": 4, "mood": 18, "affinity_yunzhou": 10},
				"set_flags": {"bond_yunzhou_80_done": true},
			},
		],
	},
	{
		"id": "dispatch_herb",
		"flag": "dispatch_herb_done",
		"dispatch": true,
		"scene_id": "stroll_herb_valley",
		"companion": "xiaotang",
		"speaker": "江湖传书 ·《药圃急寻清露》",
		"place": "百草药圃 · 晨露石池",
		"line": "唐小棠接过山门信管，喜笑颜开指着半池青叶：「今早几株清心草需以泉水赶在午时前洗净收露，幸亏你赶到了！」",
		"choices": [
			{
				"label": "挽袖用清泉细洗百叶并收齐灵露（钱文 +45 · 修为 +2 · 小棠情义 +12）",
				"reply": "小棠把装满绿露的瓷瓶收好，顺手塞给你一小袋山门补贴钱文与甜草。",
				"effects": {"silver": 45, "cultivation": 2, "affinity_xiaotang": 12, "mood": 8},
				"set_flags": {"dispatch_herb_done": true},
			},
			{
				"label": "替药鼎添柴掌火共煎半日药露（钱文 +45 · 理解 +2 · 小棠情义 +12）",
				"reply": "药气清润扑鼻，唐小棠连赞你火候稳当，连带着对药理也通透了些。",
				"effects": {"silver": 45, "understanding": 2, "affinity_xiaotang": 12, "mood": 8},
				"set_flags": {"dispatch_herb_done": true},
			},
		],
	},
	{
		"id": "dispatch_tea",
		"flag": "dispatch_tea_done",
		"dispatch": true,
		"scene_id": "stroll_market_street",
		"companion": "yunzhou",
		"speaker": "江湖传书 ·《茶肆辨陈茶》",
		"place": "山脚茶市 · 竹溪茶肆",
		"line": "茶肆掌柜正对着两篓干叶发愁，一旁喝茶的顾云舟朝你点头：「来得正好，这新茶混了隔年青叶，帮掌柜挑出来。」",
		"choices": [
			{
				"label": "依茶色叶脉当场辨明真茶与旧叶（钱文 +55 · 理解 +3 · 心情 +10）",
				"reply": "掌柜拍案称好，当场奉上谢金并留下一壶明前好茶请你与云舟品评。",
				"effects": {"silver": 55, "understanding": 3, "mood": 10, "affinity_yunzhou": 8},
				"set_flags": {"dispatch_tea_done": true},
			},
			{
				"label": "借泡茶试汤辨明水味偏沉所在（钱文 +55 · 修为 +2 · 心情 +12）",
				"reply": "一杯试茶汤落口，众人皆心服口服，掌柜喜笑颜开递上赏钱。",
				"effects": {"silver": 55, "cultivation": 2, "mood": 12, "affinity_yunzhou": 8},
				"set_flags": {"dispatch_tea_done": true},
			},
		],
	},
	{
		"id": "dispatch_cliff",
		"flag": "dispatch_cliff_done",
		"dispatch": true,
		"scene_id": "stroll_pine_cliff",
		"companion": "guantao",
		"speaker": "江湖传书 ·《松崖陪师叔试招》",
		"place": "后山松崖 · 云海试锋台",
		"line": "余观涛师叔提一柄青木重剑立在崖边：「刚改了一式老剑招的收手步法，正好找个身法轻灵的小辈陪我拆三十招。」",
		"choices": [
			{
				"label": "凝神接下师叔三十二式连环压剑（钱文 +45 · 剑术 +3 · 感悟 +1）",
				"reply": "师叔大笑收剑：「身手不错！这手步法破绽与补招法门，你且好生记在心里！」",
				"effects": {"silver": 45, "sword": 3, "understanding": 2, "mood": 8},
				"set_flags": {"dispatch_cliff_done": true},
			},
			{
				"label": "借松风走势侧避后反抽记下新意（钱文 +45 · 剑术 +3 · 感悟 +1）",
				"reply": "余观涛捋须点头，赏你一锭山门练功钱文，又在周天要诀上提点了两句。",
				"effects": {"silver": 45, "sword": 3, "cultivation": 2, "mood": 8},
				"set_flags": {"dispatch_cliff_done": true},
			},
		],
	},
	{
		"id": "dispatch_chess",
		"flag": "dispatch_chess_done",
		"dispatch": true,
		"scene_id": "stroll_bamboo_pavilion",
		"companion": "yunzhou",
		"speaker": "江湖传书 ·《棋亭解古残局》",
		"place": "墨竹棋亭 · 八角石桌",
		"line": "顾云舟指尖悬在一枚白子上久久未落，见你掀帘入亭顿时舒眉：「古谱这一手劫争我推了半日，快来帮我换个剑路眼光拆拆看！」",
		"choices": [
			{
				"label": "弃去一角实地以弃子换取全局制胜（钱文 +50 · 理解 +3 · 云舟情义 +12）",
				"reply": "黑子连破三线！顾云舟展扇赞叹：「难怪以剑入棋能破沉局！」",
				"effects": {"silver": 50, "understanding": 3, "affinity_yunzhou": 12, "mood": 10},
				"set_flags": {"dispatch_chess_done": true},
			},
			{
				"label": "循阵脚稳扎先保双活再争先手（钱文 +50 · 理解 +2 · 云舟情义 +15）",
				"reply": "步步为营竟也逼平古局！云舟含笑收好棋匣递来茶水与谢礼。",
				"effects": {"silver": 50, "understanding": 2, "affinity_yunzhou": 15, "mood": 10},
				"set_flags": {"dispatch_chess_done": true},
			},
		],
	},
	{
		"id": "dispatch_corridor",
		"flag": "dispatch_corridor_done",
		"dispatch": true,
		"scene_id": "stroll_corridor",
		"companion": "tinglan",
		"speaker": "江湖传书 ·《雨廊寻遗青穗》",
		"place": "听雨回廊 · 青石长阶",
		"line": "沈听岚沿着湿润柱脚细细张望，见你赶到微松了口气：「早上同师兄交手时不留神崩落了青松剑穗，雨大怕冲进石缝里。」",
		"choices": [
			{
				"label": "俯身沿排水石槽逐缝摸索寻回青穗（钱文 +40 · 听岚情义 +15 · 心情 +10）",
				"reply": "在石阶尽头青苔下终于拾起完好青穗！听岚眉眼含笑：「谢了，下次换我请你喝热茶。」",
				"effects": {"silver": 40, "affinity_tinglan": 15, "mood": 10},
				"set_flags": {"dispatch_corridor_done": true},
			},
			{
				"label": "拆下灯笼近照并重打一只松花结（钱文 +40 · 听岚情义 +15 · 剑术 +1）",
				"reply": "剑穗重新牢牢系回剑柄，听岚试甩两下微笑点头，塞给你一些茶市零钱。",
				"effects": {"silver": 40, "affinity_tinglan": 15, "sword": 1, "mood": 8},
				"set_flags": {"dispatch_corridor_done": true},
			},
		],
	},
	{
		"id": "dispatch_escort",
		"flag": "dispatch_escort_done",
		"dispatch": true,
		"scene_id": "stroll_market_street",
		"companion": "guantao",
		"speaker": "江湖传书 ·《茶市护送药商》",
		"place": "山脚茶市 · 青石坡道",
		"line": "老药商把三大筐贵重干药捆上板车，对赶来的蜀山弟子抱拳行礼：「山道今早常有游手好闲的流民挡道，请各位护着走到山门碑下！」",
		"choices": [
			{
				"label": "按剑护于车前镇住拦路流民安然入山（钱文 +65 · 剑术 +2 · 全员情义 +8）",
				"reply": "沿途一路无阻！药商欢天喜地结清护送赏金，连药圃与师门都记了你的好。",
				"effects": {"silver": 65, "sword": 2, "affinity_tinglan": 8, "affinity_xiaotang": 8, "affinity_yunzhou": 8},
				"set_flags": {"dispatch_escort_done": true},
			},
			{
				"label": "绕行山泉捷径兼替药商扛下一袋重药（钱文 +65 · 修为 +2 · 全员情义 +8）",
				"reply": "快了足足半个时辰进山！老药商多算了脚力银钱相谢。",
				"effects": {"silver": 65, "cultivation": 2, "affinity_tinglan": 8, "affinity_xiaotang": 8, "affinity_yunzhou": 8},
				"set_flags": {"dispatch_escort_done": true},
			},
		],
	},
	{
		"id": "tod_morning_cliff",
		"flag": "tod_enc_morning_cliff_done",
		"tod_req": "morning",
		"scene_id": "stroll_pine_cliff",
		"companion": "tinglan",
		"speaker": "天象机缘 · 晨雾松崖",
		"place": "后山松崖 · 卯辰云海",
		"line": "唯有卯辰晨雾未散时，松崖下方云海才会翻涌起七彩金光。沈听岚已收剑立于风口：「趁这半刻晨光难得，一起吐纳观日悟剑！」",
		"choices": [
			{
				"label": "迎朝阳吐纳晨气借势演一式穿云剑（感悟 +1 · 剑术 +3 · 听岚情义 +10）",
				"reply": "日光穿透晨雾落上剑脊，心头澄明万分，平白多悟出几分剑理！",
				"effects": {"sword": 3, "understanding": 2, "affinity_tinglan": 10, "mood": 12},
				"set_flags": {"tod_enc_morning_cliff_done": true},
			},
			{
				"label": "依石静坐以九息法收聚全身晨气（感悟 +1 · 修为 +3 · 心情 +12）",
				"reply": "山雾随呼吸徐徐出入气海，百脉顿生清润活力。",
				"effects": {"cultivation": 3, "affinity_tinglan": 8, "mood": 12},
				"set_flags": {"tod_enc_morning_cliff_done": true},
			},
		],
	},
	{
		"id": "tod_dusk_market",
		"flag": "tod_enc_dusk_market_done",
		"tod_req": "dusk",
		"scene_id": "stroll_market_street",
		"companion": "xiaotang",
		"hero_expr": "happy",
		"hero_emote": "sparkle",
		"npc_expr": "happy",
		"npc_emote": "music",
		"speaker": "天象机缘 · 暮灯茶市",
		"place": "山脚茶市 · 酉时灯街",
		"line": "酉时刚点亮檐下红灯，集街最热闹的食摊与说书先生同时开场，唐小棠拉着你钻进热气腾腾的豆花摊：「快趁刚出锅尝一口，再听段旧江湖！」",
		"beats": [
			{"side": "right", "speaker": "唐小棠", "text": "酉时红灯一亮，整条茶市飘满甜香！唐小棠拉着你的衣袖直轻跳：「师兄快闻闻，热豆花出锅啦！」", "hero_expr": "happy", "hero_emote": "sparkle", "npc_expr": "happy", "npc_emote": "music"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋苦笑不得却也跟着停下脚步：「好好好，先请你吃一碗，再去前头听段蜀中说书！」", "hero_expr": "sweat", "hero_emote": "heart", "npc_expr": "happy", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "请小棠吃热甜豆花并听满段蜀中剑话（钱文 -10 · 心情 +20 · 理解 +3 · 小棠情义 +15）",
				"silver_cost": 10,
				"reply": "甜香化在唇齿间，说书人正讲到前辈一剑破双阵，两人听得兴味正浓！",
				"effects": {"mood": 20, "understanding": 3, "affinity_xiaotang": 15},
				"set_flags": {"tod_enc_dusk_market_done": true},
			},
			{
				"label": "帮药铺掌柜收拾灯下药摊领些点心（钱文 +30 · 心情 +12 · 小棠情义 +10）",
				"reply": "掌柜塞给你们两串热甜果点与赏银，夜灯分外暖人。",
				"effects": {"silver": 30, "mood": 12, "affinity_xiaotang": 10},
				"set_flags": {"tod_enc_dusk_market_done": true},
			},
		],
	},
	{
		"id": "tod_night_corridor",
		"flag": "tod_enc_night_corridor_done",
		"tod_req": "night",
		"scene_id": "stroll_corridor",
		"companion": "tinglan",
		"speaker": "天象机缘 · 星霜夜廊",
		"place": "听雨回廊 · 深夜星影",
		"line": "夜半星霜落满青石长廊，四下无声。沈听岚披着青袍提灯经过檐角，意外见你还在加练：「夜深水寒，过来用一盏守夜暖参茶再运剑。」",
		"choices": [
			{
				"label": "趁夜静试演无声快剑步法（实战初真气 +12 · 剑术 +2 · 听岚情义 +12）",
				"reply": "黑夜之中只听见己身足步与剑风，出招蓄势更加沉稳圆熟。",
				"effects": {"sword": 2, "affinity_tinglan": 12, "mood": 12},
				"set_flags": {"tod_enc_night_corridor_done": true},
			},
			{
				"label": "对坐檐下共饮参茶护养深夜心神（初真气 +12 · 修为 +3 · 心情 +15）",
				"reply": "暖茶入内后气海温热如初，整夜乏累一扫而空！",
				"effects": {"cultivation": 3, "affinity_tinglan": 12, "mood": 15},
				"set_flags": {"tod_enc_night_corridor_done": true},
			},
		],
	},
	{
		"id": "stroll_tinglan_night_sword",
		"scene_id": "stroll_corridor",
		"tod_req": "night",
		"companion": "tinglan",
		"speaker": "沈听岚 · 夜雨问剑",
		"flag": "stroll_tinglan_night_sword_done",
		"min_affinity": 0,
		"place": "听雨回廊 · 夜灯檐下",
		"line": "夜雨渐密，走廊暖灯下只余檐水滴答。沈听岚提灯立在木柱旁，见你缓步走来便递出木剑：「夜间视物难清，正是练「听声换步」与护背转身的绝好时辰。」",
		"beats": [
			{"side": "right", "speaker": "沈听岚", "text": "夜色沉静，雨丝随风斜入回廊。沈听岚指间挑亮提灯：「夜里看不清招影，倒能练出凭风声辨敌手的本事。」", "hero_expr": "happy", "hero_emote": "none", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋稳住呼吸轻笑：「那便请听岚师姐出一式快剑，看我今夜能否稳接下三变！」", "hero_expr": "serious", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "随听岚拆练夜间换步护背三式（剑术 +2 · 听岚情义 +15 · 战前赠气联动）",
				"reply": "三合收剑后，沈听岚点头微笑：「极好！下回同入实战，我记着这手夜廊步法替你护气提劲。」",
				"effects": {"sword": 2, "affinity_tinglan": 15, "mood": 8},
				"set_flags": {"stroll_tinglan_night_sword_done": true},
			},
			{
				"label": "取干巾拭净两柄佩剑共听夜雨（心情 +12 · 听岚情义 +12 · 修为 +1）",
				"reply": "铜铃在夜风中轻响，二人并肩坐到雨势微歇，心境愈发沉稳通透。",
				"effects": {"mood": 12, "affinity_tinglan": 12, "cultivation": 1},
				"set_flags": {"stroll_tinglan_night_sword_done": true},
			},
		],
	},
	{
		"id": "stroll_tinglan_cliff_vow",
		"scene_id": "stroll_pine_cliff",
		"tod_req": "dusk",
		"companion": "tinglan",
		"speaker": "沈听岚 · 暮崖同望",
		"flag": "stroll_tinglan_cliff_vow_done",
		"min_affinity": 0,
		"place": "后山松崖 · 古碑石栏",
		"line": "夕照将后山云海染作金红，沈听岚立在铁索栏旁望向蜀道远山：「师父常说松崖古碑上的剑意需二人同心方能全见，今日夕光正好，陪我试一合剑气共鸣？」",
		"beats": [
			{"side": "right", "speaker": "沈听岚", "text": "暮云卷过松梢，沈听岚指向古碑刻痕：「看这两行斜贯的石纹，一正一侧，正好合你我剑路。」", "hero_expr": "proud", "hero_emote": "sparkle", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋挽剑上前与她并立石前：「既如此，我守左侧碑眼，师姐攻右翼，试它一记双剑合鸣！」", "hero_expr": "serious", "hero_emote": "qi", "npc_expr": "shy", "npc_emote": "heart"},
		],
		"choices": [
			{
				"label": "与她并肩向古碑同递合鸣一剑（剑术 +3 · 听岚情义 +18 · 理解 +1）",
				"reply": "双剑点石微鸣，暮风散去云雾！她轻轻收剑笑道：「有此心契在，后头不管什么硬阵咱们都压得住。」",
				"effects": {"sword": 3, "affinity_tinglan": 18, "understanding": 1, "mood": 10},
				"set_flags": {"stroll_tinglan_cliff_vow_done": true},
			},
			{
				"label": "临摹古碑刻纹后再赏落日云海（修为 +2 · 心情 +12 · 听岚情义 +14）",
				"reply": "晚霞映落眉梢，碑上古意与剑心互相印证，归院途中步履越发轻快。",
				"effects": {"cultivation": 2, "mood": 12, "affinity_tinglan": 14},
				"set_flags": {"stroll_tinglan_cliff_vow_done": true},
			},
		],
	},
	{
		"id": "stroll_xiaotang_alchemy",
		"scene_id": "stroll_herb_valley",
		"tod_req": "morning",
		"req_flag": "stroll_valley_spring_done",
		"companion": "xiaotang",
		"speaker": "唐小棠 · 晨露炼药",
		"flag": "stroll_xiaotang_alchemy_done",
		"min_affinity": 0,
		"place": "百草药圃 · 灵泉药鼎旁",
		"line": "清晨山露尚未散尽，唐小棠已在青铜药鼎前守着文火熬露，抬头见你即欢喜挥手：「正缺个眼明手稳的同门看火！这锅清气露若炼成了，往后开战每人都能多添一口真气！」",
		"beats": [
			{"side": "right", "speaker": "唐小棠", "text": "药鼎青烟轻升，唐小棠额角沾了一点草末：「火候到三分便下山参，七分落干姜——砚秋快来帮我扇风！」", "hero_expr": "happy", "hero_emote": "sparkle", "npc_expr": "happy", "npc_emote": "heart"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋接过蒲扇轻笑：「小棠师妹炼的药露向来最灵，我替你守着炉火准保一滴不糊！」", "hero_expr": "happy", "hero_emote": "none", "npc_expr": "happy", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "帮她看火投药炼成一壶清气灵露（修为 +2 · 小棠情义 +16 · 钱文 +30）",
				"reply": "药鼎清香四散！小棠挑了满满两小瓶塞进你袖中：「成啦！开打前分你一口，保准真气顺和不少！」",
				"effects": {"cultivation": 2, "affinity_xiaotang": 16, "silver": 30, "mood": 10},
				"set_flags": {"stroll_xiaotang_alchemy_done": true},
			},
			{
				"label": "随手采一篮晨露灵草细辨药性（理解 +2 · 小棠情义 +14 · 心情 +10）",
				"reply": "沿泉边认全十余味川蜀青草，唐小棠连赞你有药谷弟子半步灵心。",
				"effects": {"understanding": 2, "affinity_xiaotang": 14, "mood": 10},
				"set_flags": {"stroll_xiaotang_alchemy_done": true},
			},
		],
	},
	{
		"id": "stroll_xiaotang_tea_herb",
		"scene_id": "stroll_market_street",
		"tod_req": "noon",
		"companion": "xiaotang",
		"speaker": "唐小棠 · 茶肆配香",
		"flag": "stroll_xiaotang_tea_herb_done",
		"min_affinity": 0,
		"place": "山脚茶市 · 药坊茶摊前",
		"line": "午间茶市正热闹，唐小棠却蹲在药商青竹筐前细心挑拣薄荷与陈皮，转身眼睛发亮：「砚秋你看！拿集镇新到的山茶配陈皮缝成随身清神香囊，闻着连战前心浮都能压下去呢！」",
		"beats": [
			{"side": "right", "speaker": "唐小棠", "text": "唐小棠捧出一堆晒青菊芽与山茶叶：「这味配陈皮泡茶清心，配香草缝囊护气，快帮我挑挑色泽最好的！」", "hero_expr": "happy", "hero_emote": "none", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋弯腰与她并肩翻看竹篮：「左边那批带青香的留作香囊，右边厚叶正好留给咱们带回院里熬茶！」", "hero_expr": "proud", "hero_emote": "none", "npc_expr": "shy", "npc_emote": "heart"},
		],
		"choices": [
			{
				"label": "陪她分拣合香并合买一副护气香囊（小棠情义 +18 · 心情 +12 · 修为 +2）",
				"reply": "香囊才缝好便清香四起！她得意晃晃手腕：「这下再进战阵，咱们俩同心护体准能更稳！」",
				"effects": {"affinity_xiaotang": 18, "mood": 12, "cultivation": 2},
				"set_flags": {"stroll_xiaotang_tea_herb_done": true},
			},
			{
				"label": "请摊主用山泉煮一壶薄荷茶同饮午歇（心情 +15 · 小棠情义 +14 · 钱文 +25）",
				"reply": "市声温暖，茶气清凉，小棠笑得眉眼弯弯，连药商老伯都忍不住多赠了一小包甜梅果。",
				"effects": {"mood": 15, "affinity_xiaotang": 14, "silver": 25},
				"set_flags": {"stroll_xiaotang_tea_herb_done": true},
			},
		],
	},
	{
		"id": "stroll_yunzhou_go_rain",
		"scene_id": "stroll_bamboo_pavilion",
		"tod_req": "dusk",
		"companion": "yunzhou",
		"speaker": "顾云舟 · 暮竹棋谈",
		"flag": "stroll_yunzhou_go_rain_done",
		"min_affinity": 0,
		"place": "墨竹棋亭 · 西风石盘",
		"line": "申酉交替时暮色透过翠竹林斜照石桌，顾云舟手里捏着两枚黑白棋子微笑招手：「刚把十一处名景地形的阵眼都绘进棋盘里了，陪我下一局「借势占眼」如何？」",
		"beats": [
			{"side": "right", "speaker": "顾云舟", "text": "顾云舟轻折折扇指点石坪：「战棋犹如对局，先占棋眼、再封退路，哪怕兵力少也能以巧破力。」", "hero_expr": "serious", "hero_emote": "none", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋落下一枚黑子轻笑：「那我便先占棋心要冲，看看师兄如何接我这手逼退变阵！」", "hero_expr": "proud", "hero_emote": "sparkle", "npc_expr": "happy", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "与云舟复盘阵眼卡位与侧翼截击（理解 +3 · 云舟情义 +16 · 剑术 +1）",
				"reply": "收官一瞬棋风顿开！顾云舟合扇含笑：「好棋！日后同门并战，我替你算准头两拍生门并催动真气。」",
				"effects": {"understanding": 3, "affinity_yunzhou": 16, "sword": 1, "mood": 10},
				"set_flags": {"stroll_yunzhou_go_rain_done": true},
			},
			{
				"label": "执扇听风品茶一局静观竹影（心情 +12 · 云舟情义 +14 · 理解 +1）",
				"reply": "晚风穿竹如流水鸣弦，棋声清脆，心里几分心急全数平复下来。",
				"effects": {"mood": 12, "affinity_yunzhou": 14, "understanding": 1},
				"set_flags": {"stroll_yunzhou_go_rain_done": true},
			},
		],
	},
	{
		"id": "stroll_yunzhou_fan_moon",
		"scene_id": "stroll_pine_cliff",
		"tod_req": "night",
		"companion": "yunzhou",
		"speaker": "顾云舟 · 松崖扇月",
		"flag": "stroll_yunzhou_fan_moon_done",
		"min_affinity": 0,
		"place": "后山松崖 · 月照松坪",
		"line": "月白风清，松影如画。顾云舟独坐石台以扇风点落飘叶，闻声回首笑道：「夜间正好试演「墨竹点穴扇」收手那记虚实变招，砚秋可有兴致替我瞧瞧破绽所在？」",
		"beats": [
			{"side": "right", "speaker": "顾云舟", "text": "月色下扇骨翻飞如墨影，顾云舟收势挑眉：「我这一扇看似扫向左肩，实则余劲落在敌手下盘。」", "hero_expr": "serious", "hero_emote": "none", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋凝神端详两息笑道：「破绽就在收腕慢了半寸！若借我斜刺先压正面，你这一扇便全盘无解了！」", "hero_expr": "proud", "hero_emote": "sparkle", "npc_expr": "happy", "npc_emote": "heart"},
		],
		"choices": [
			{
				"label": "共试剑扇一正一侧双人夹击起手（剑术 +2 · 理解 +2 · 云舟情义 +18）",
				"reply": "剑影与扇风转瞬合拍！他从容大笑：「既已印证此阵，再临战阵我定赠真气与护体助你破重围！」",
				"effects": {"sword": 2, "understanding": 2, "affinity_yunzhou": 18, "mood": 10},
				"set_flags": {"stroll_yunzhou_fan_moon_done": true},
			},
			{
				"label": "月下并坐论及蜀道名山见闻（心情 +14 · 云舟情义 +14 · 修为 +2）",
				"reply": "山风拂袖，谈起成都茶肆与西湖月色，心中对未来下山行旅更添无限神往。",
				"effects": {"mood": 14, "affinity_yunzhou": 14, "cultivation": 2},
				"set_flags": {"stroll_yunzhou_fan_moon_done": true},
			},
		],
	},
]

const SCENE_REPEAT_ENCOUNTERS: Dictionary = {
	"stroll_corridor": {
		"id": "stroll_repeat_corridor",
		"scene_id": "stroll_corridor",
		"companion": "tinglan",
		"speaker": "山雨旧廊 · 沈听岚",
		"place": "听雨回廊 · 青石水镜",
		"line": "细雨沿屋檐垂成水帘，青石地面倒映着灯火微光。漫步其间，恰好能静心打磨剑招身步。",
		"choices": [
			{
				"label": "借檐声练习静心出剑半个时辰（剑术 +1 · 心情 +8）",
				"reply": "雨水落石，剑锋破雨，心中杂念清净了不少。",
				"effects": {"sword": 1, "mood": 8},
				"set_flags": {},
			},
			{
				"label": "靠栏听雨闭目调匀呼吸（修为 +1 · 心情 +10）",
				"reply": "凉润山风拂面而来，真气运行愈发平顺。",
				"effects": {"cultivation": 1, "mood": 10},
				"set_flags": {},
			},
		],
	},
	"stroll_pine_cliff": {
		"id": "stroll_repeat_pine_cliff",
		"scene_id": "stroll_pine_cliff",
		"companion": "guantao",
		"speaker": "云海孤松 · 余观涛",
		"place": "后山松崖 · 试剑平台",
		"line": "白雾随松风在脚下翻涌，余观涛师叔与早起弟子常在此间迎风吐纳，远望蜀山千峰。",
		"choices": [
			{
				"label": "迎着山风练完一遍松风剑起势（剑术 +2 · 心情 +6）",
				"reply": "在云海边收剑而立，衣袖轻扬，通体舒泰。",
				"effects": {"sword": 2, "mood": 6},
				"set_flags": {},
			},
			{
				"label": "坐在平石边依松吐纳养气（修为 +2 · 心情 +6）",
				"reply": "一口清气直落气海，顿感全身舒展轻快。",
				"effects": {"cultivation": 2, "mood": 6},
				"set_flags": {},
			},
		],
	},
	"stroll_herb_valley": {
		"id": "stroll_repeat_herb_valley",
		"scene_id": "stroll_herb_valley",
		"companion": "xiaotang",
		"speaker": "药香山泉 · 唐小棠",
		"place": "百草药圃 · 晾药竹架",
		"line": "园中草药沾露愈发翠绿，泉水叮咚流过石阶，空气里漫着安心温润的草木清香。",
		"choices": [
			{
				"label": "帮药房翻晒一架药草并分拣药袋（钱文 +25 · 心情 +8）",
				"reply": "管药师姐笑眯眯记了工分，塞来几枚清亮铜钱。",
				"effects": {"silver": 25, "mood": 8},
				"set_flags": {},
			},
			{
				"label": "在山泉边以清露轻洗掌心温养内息（修为 +1 · 心情 +10）",
				"reply": "泉意微凉清润，浑身顿感轻快许多。",
				"effects": {"cultivation": 1, "mood": 10},
				"set_flags": {},
			},
		],
	},
	"stroll_bamboo_pavilion": {
		"id": "stroll_repeat_bamboo_pavilion",
		"scene_id": "stroll_bamboo_pavilion",
		"companion": "yunzhou",
		"speaker": "翠竹棋声 · 顾云舟",
		"place": "墨竹棋亭 · 八角石桌",
		"line": "竹林深处清静安宁，石桌上总备着冷瓷茶壶与几道随手摆下的趣味死活题。",
		"choices": [
			{
				"label": "自摆黑白棋推演两手攻守互换（理解 +2 · 心情 +8）",
				"reply": "落子声脆，许多战棋走位灵感竟从棋局中涌了出来。",
				"effects": {"understanding": 2, "mood": 8},
				"set_flags": {},
			},
			{
				"label": "慢品清茶听竹叶沙响放空心神（心情 +12 · 修为 +1）",
				"reply": "林间日光点点洒在石阶上，整日闷气随风而散。",
				"effects": {"mood": 12, "cultivation": 1},
				"set_flags": {},
			},
		],
	},
	"stroll_market_street": {
		"id": "stroll_repeat_market_street",
		"scene_id": "stroll_market_street",
		"companion": "guantao",
		"speaker": "山脚茶市 · 街坊旧友",
		"place": "山脚茶市 · 灯笼石街",
		"line": "石街两侧灯火温暖，茶香与草药味交融在傍晚山雾里，最适合听些市井趣闻或跑趟小腿。",
		"choices": [
			{
				"label": "替药铺掌柜送两匣新药上山门（钱文 +30 · 心情 +6）",
				"reply": "掌柜喜出望外，多算了些脚力钱给你备作江湖盘缠。",
				"effects": {"silver": 30, "mood": 6},
				"set_flags": {},
			},
			{
				"label": "茶棚坐下歇脚听江湖客闲聊（理解 +1 · 心情 +10）",
				"reply": "几句看似闲聊的江湖八卦里，藏着不少实用的应对门道。",
				"effects": {"understanding": 1, "mood": 10},
				"set_flags": {},
			},
		],
	},
}

const SERENDIPITY_ENCOUNTERS: Array[Dictionary] = [
	{
		"id": "serendipity_cliff_sword",
		"flag": "relic_story_autumn_star_done",
		"scene_id": "stroll_pine_cliff",
		"fav_tod": "night",
		"companion": "guantao",
		"is_serendipity": true,
		"relic_slot": "sword",
		"relic_id": "sword_autumn_star",
		"speaker": "偶遇旧闻 · 星夜松崖",
		"place": "后山松崖 · 石缝剑鸣",
		"line": "松风忽然转急，老松深处的石缝竟传出清亮剑鸣！余观涛师叔举灯一照，惊喜轻叹：「这是三十年前先师随身的「秋水寒星剑」，认气不认人……」",
		"beats": [
			{"side": "right", "speaker": "余观涛", "text": "老松后方的石龛里嵌着一柄冷光微露的三尺长剑，夜雾一吹竟清鸣轻震。「此剑认气不认人，若剑心未成，硬拔只会震伤经脉。」", "hero_expr": "surprised", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋凝神望着石缝中的星点剑光，气海真气竟不知不觉与那股寒意呼应起来。", "hero_expr": "proud", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "以凝练剑气合引剑鸣，拔出极品名剑「秋水寒星剑」",
				"req_stat": {"key": "sword", "min": 8},
				"reply": "青光如星水出匣！寒星剑清鸣入手，剑脊冷月映照松崖，全套「太虚隐锋」已现其一！",
				"effects": {"mood": 18, "understanding": 2},
				"grant_equip": {"slot": "sword", "id": "sword_autumn_star"},
				"set_flags": {"relic_story_autumn_star_done": true},
			},
			{
				"label": "暂且记住老松石龛方位，待剑术精进后再来取剑（保留此机缘）",
				"reply": "你将松纹石龛的记号牢记在心，暂留古剑静待来日重逢。",
				"effects": {"sword": 2, "understanding": 2, "mood": 8},
				"set_flags": {},
			},
		],
	},
	{
		"id": "serendipity_valley_armor",
		"flag": "relic_story_ice_silk_done",
		"scene_id": "stroll_herb_valley",
		"fav_tod": "morning",
		"companion": "xiaotang",
		"is_serendipity": true,
		"relic_slot": "armor",
		"relic_id": "armor_ice_silk",
		"speaker": "偶遇旧闻 · 药谷雾深",
		"place": "后山药谷 · 青苔古匣",
		"line": "晨雨初歇，山泉冲刷开一块松动青苔石板，底下竟露出封存着半层薄霜的松木旧匣！唐小棠蹲身细看：「匣上药印写着「冰蚕云丝衣」……」",
		"beats": [
			{"side": "right", "speaker": "唐小棠", "text": "唐小棠小心地拂开泥苔：「师兄你看！木匣里绕着寒气，里面好像叠着老药王留下的寒蚕宝衣！」", "hero_expr": "surprised", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "那薄霜似以陈年真气锁扣着木舌，若硬力砸开多半会损伤宝衣灵性，须以稳厚内息温润化开。", "hero_expr": "neutral", "hero_emote": "none", "npc_expr": "happy", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "以稳厚修为护住松匣启开封霜，取得极品护甲「冰蚕云丝衣」",
				"req_stat": {"key": "cultivation", "min": 6},
				"reply": "暖气顺指尖化开千年寒锁，一袭轻若云烟却刀剑难透的「冰蚕云丝衣」安然入囊！",
				"effects": {"mood": 18, "affinity_xiaotang": 12},
				"grant_equip": {"slot": "armor", "id": "armor_ice_silk"},
				"set_flags": {"relic_story_ice_silk_done": true},
			},
			{
				"label": "先与小棠合土覆护木匣记下方位，待内功深厚后再启（保留此机缘）",
				"reply": "两人细心掩土遮住木匣记号，一路摘草辨香而归。",
				"effects": {"cultivation": 2, "affinity_xiaotang": 8, "mood": 8},
				"set_flags": {},
			},
		],
	},
	{
		"id": "serendipity_bamboo_mirror",
		"flag": "relic_story_taixu_mirror_done",
		"scene_id": "stroll_bamboo_pavilion",
		"fav_tod": "dusk",
		"companion": "yunzhou",
		"is_serendipity": true,
		"relic_slot": "charm",
		"relic_id": "charm_taixu_mirror",
		"speaker": "偶遇旧闻 · 竹亭听棋",
		"place": "蜀山竹亭 · 百年残局",
		"line": "细雨竹亭石桌上无人对坐，却静静摆着一盘白子已入死地的黑白残局，旁边一面古铜小镜压着纸条：「一子破劫者，古镜相赠。」",
		"beats": [
			{"side": "right", "speaker": "顾云舟", "text": "顾云舟摇扇轻笑：「这局「太虚劫」摆在此处三年了，看似黑棋满盘无路，实则天元一线还藏着半步先手。」", "hero_expr": "neutral", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "你凝视棋盘横竖十九道，忽觉这棋势与蜀山剑阵退步转身的理路竟隐隐相通。", "hero_expr": "proud", "hero_emote": "qi", "npc_expr": "surprised", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "落子天元一线破开百年残局，收下极品信物「太虚古镜」",
				"req_stat": {"key": "understanding", "min": 8},
				"reply": "黑子落地清脆一响，棋盘暗机轻弹，铜镜背面「太虚」二字亮起微光——全招冷却再减一回合！",
				"effects": {"mood": 18, "affinity_yunzhou": 12},
				"grant_equip": {"slot": "charm", "id": "charm_taixu_mirror"},
				"set_flags": {"relic_story_taixu_mirror_done": true},
			},
			{
				"label": "记下残局变化与云舟复盘探讨，改日再来破局（保留此机缘）",
				"reply": "你与顾云舟细细摹记下这手变化，悟得几分阵眼先机。",
				"effects": {"understanding": 2, "affinity_yunzhou": 8, "mood": 8},
				"set_flags": {},
			},
		],
	},
	{
		"id": "serendipity_corridor_seal",
		"flag": "relic_story_wentian_seal_done",
		"scene_id": "stroll_corridor",
		"fav_tod": "night",
		"companion": "tinglan",
		"is_serendipity": true,
		"relic_slot": "charm",
		"relic_id": "charm_wentian_seal",
		"speaker": "偶遇旧闻 · 听雨夜灯",
		"place": "听雨长廊 · 檐角旧匾",
		"line": "夜灯微摇，沈听岚抬头指向长廊檐角木匾后：「小时候我听师父提过，廊角旧匾暗格里藏着蜀山护山旧印，唯有持剑通明者方能启匣。」",
		"beats": [
			{"side": "right", "speaker": "沈听岚", "text": "沈听岚把油灯举高半分：「暗格机关是按蜀山剑势排的，需要两道稳准剑气齐推才打得开。」", "hero_expr": "happy", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "「那我以右翼剑劲相合，师姐居左压阵，试它一试！」", "hero_expr": "proud", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "与听岚双剑合劲启开檐角暗匣，得名器信物「问天剑印」",
				"req_stat": {"key": "sword", "min": 6},
				"reply": "暗格应声轻启，一枚温润古印静置红绸之上——问天归真套装再配一件！",
				"effects": {"mood": 16, "affinity_tinglan": 12},
				"grant_equip": {"slot": "charm", "id": "charm_wentian_seal"},
				"set_flags": {"relic_story_wentian_seal_done": true},
			},
			{
				"label": "暂且先听听岚细述旧印来历，备足剑意后再来合启（保留此机缘）",
				"reply": "听岚笑着把长廊前辈旧事一一道来，你心下更有几分笃定。",
				"effects": {"sword": 2, "affinity_tinglan": 8, "mood": 8},
				"set_flags": {},
			},
		],
	},
	{
		"id": "serendipity_market_mantle",
		"flag": "relic_story_wentian_mantle_done",
		"scene_id": "stroll_market_street",
		"fav_tod": "dusk",
		"companion": "xiaotang",
		"is_serendipity": true,
		"relic_slot": "armor",
		"relic_id": "armor_wentian_mantle",
		"speaker": "偶遇旧闻 · 茶市旧摊",
		"place": "山脚茶市 · 暮色旧肆",
		"line": "暮色灯影里，石街尽头多了一位收旧袍的老人，木筐角落压着一件边角磨损却隐绣金云暗纹的道袍，连摊主自己也没瞧出名堂。",
		"beats": [
			{"side": "right", "speaker": "老摊主", "text": "老人家摆手笑道：「这件旧道袍是前年帮山外过客垫茶钱留下的，水洗不褪色、风吹不沾尘，小哥若认得出它来历，白送与你也无妨！」", "hero_expr": "surprised", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋指尖轻拂过袖口暗绣的七星归真纹样，心中一动：这莫非正是剑坛早年失落的护山道袍？", "hero_expr": "proud", "hero_emote": "sparkle", "npc_expr": "happy", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "直言指明此是蜀山「归真道袍」旧传物，含笑承赠穿戴护身",
				"req_stat": {"key": "understanding", "min": 6},
				"reply": "老人拍掌大笑：「难得见这般有眼力又直率的少年少侠，宝物配名门，快收好！」名器「归真道袍」入手！",
				"effects": {"mood": 16, "affinity_xiaotang": 10},
				"grant_equip": {"slot": "armor", "id": "armor_wentian_mantle"},
				"set_flags": {"relic_story_wentian_mantle_done": true},
			},
			{
				"label": "先请老人喝盏热茶，记下这件旧袍线纹回家翻翻旧卷（保留此机缘）",
				"reply": "你给老人添了两碗热茶钱，记准了袖口云纹样式待查实后再来。",
				"effects": {"understanding": 2, "silver": 15, "mood": 8},
				"set_flags": {},
			},
		],
	},
	{
		"id": "serendipity_cliff_iron_armor",
		"flag": "relic_story_xuan_mail_done",
		"scene_id": "stroll_pine_cliff",
		"fav_tod": "noon",
		"companion": "guantao",
		"is_serendipity": true,
		"relic_slot": "armor",
		"relic_id": "armor_xuan_mail",
		"speaker": "偶遇旧闻 · 古炉余火",
		"place": "后山铁亭 · 尘封沉箱",
		"line": "日午时分经过破旧的古铁亭，余观涛师叔正拂去铁砧旁的灰尘，里头沉甸甸压着一副百炼细密的「玄铁护心甲」。",
		"beats": [
			{"side": "right", "speaker": "余观涛", "text": "余观涛敲了敲铁箱笑道：「沉甲护心不护虚花架子，若你能沉稳接我一记试桩劲风而不退，这副护心甲便是你的了。」", "hero_expr": "neutral", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋当即沉腰落马，气沉关元，静待师叔掌风压来。", "hero_expr": "proud", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "沉桩稳接一记劲风而不退半步，得上品护甲「玄铁护心甲」",
				"req_stat": {"key": "cultivation", "min": 6},
				"reply": "掌风散尽，你纹丝未动！余观涛点头称赞，亲手替你披上护心甲。",
				"effects": {"mood": 14, "sword": 1},
				"grant_equip": {"slot": "armor", "id": "armor_xuan_mail"},
				"set_flags": {"relic_story_xuan_mail_done": true},
			},
			{
				"label": "先请师叔指点桩功要诀，稳固根基再来试接（保留此机缘）",
				"reply": "余观涛替你摆正了双肩沉气架势，这一趟学得极为踏实。",
				"effects": {"cultivation": 2, "sword": 1, "mood": 8},
				"set_flags": {},
			},
		],
	},
]

const CITY_SERENDIPITY_ENCOUNTERS: Array[Dictionary] = [
	{
		"id": "city_story_cd_bridge",
		"city_id": "chengdu",
		"flag": "city_story_cd_bridge_done",
		"scene_id": "city_chengdu_bridge",
		"companion": "guantao",
		"is_serendipity": true,
		"speaker": "成都偶遇 · 万里桥夜话",
		"place": "成都 · 万里桥畔",
		"line": "锦江晚风拂过万里桥石栏，老船工正与余观涛师叔对饮：「当年蜀山前辈在江心留下一柄断浪宝剑，只待懂水势的剑客来取。」",
		"beats": [
			{"side": "right", "speaker": "余观涛", "text": "余观涛指着江面回转水纹笑道：「锦江水急处看似乱流，实则三转之后自有一线中流。能一剑劈开水线者，便可受此剑。」", "hero_expr": "neutral", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋按剑细望江涛起伏，屏息数着浪头合拢的间隙，手腕随之缓缓沉下。", "hero_expr": "proud", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "依水势一线劈开江浪，受赠名剑「锦江断流剑」",
				"req_stat": {"key": "sword", "min": 4},
				"reply": "剑气掠过江面划开一线清波！老船工高声喝彩，将锦布长剑匣稳稳递入你手中！",
				"effects": {"sword": 3, "silver": 50, "mood": 14},
				"grant_equip": {"slot": "sword", "id": "sword_jinjiang_wave"},
				"set_flags": {"city_story_cd_bridge_done": true},
			},
			{
				"label": "暂且先听老船工讲江面水纹，日后再来试剑（保留此机缘）",
				"reply": "你在桥头喝了两杯热茶，把锦江水势变化记在心里。",
				"effects": {"sword": 1, "silver": 25, "mood": 8},
				"set_flags": {},
			},
		],
	},
	{
		"id": "city_story_cd_brocade",
		"city_id": "chengdu",
		"flag": "city_story_cd_brocade_done",
		"scene_id": "city_chengdu_brocade",
		"companion": "tinglan",
		"is_serendipity": true,
		"relic_slot": "armor",
		"relic_id": "armor_shujin_cloud",
		"speaker": "成都偶遇 · 蜀锦古织坊",
		"place": "成都 · 锦官织坊",
		"line": "穿过五十四坊染巷，蜀锦古织坊老绣师正叹息一匹半成品云锦缺了真气揉丝：「织成这件「蜀锦云织袍」，须以深厚内息护梭走线。」",
		"beats": [
			{"side": "right", "speaker": "沈听岚", "text": "沈听岚走近织机细瞧：「金线里混着天蚕宝丝，穿起来轻若流风又能卸劲，只是最后三梭需要内功极稳的人替手引线。」", "hero_expr": "surprised", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "「既在成都坊间遇上这等巧工，我愿以平缓真气相助收梭。」", "hero_expr": "proud", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "heart"},
		],
		"choices": [
			{
				"label": "以平和真气护梭织成古袍，获赠名器「蜀锦云织袍」",
				"req_stat": {"key": "cultivation", "min": 5},
				"reply": "三梭银线稳稳合纹！老绣师喜不自胜，依坊间旧诺将这件轻身云锦名袍赠与你穿戴护身！",
				"effects": {"mood": 16, "affinity_tinglan": 12},
				"grant_equip": {"slot": "armor", "id": "armor_shujin_cloud"},
				"set_flags": {"city_story_cd_brocade_done": true},
			},
			{
				"label": "先替老绣师整理丝筐记下机杼门道，改日再来收梭（保留此机缘）",
				"reply": "老绣师教你辨了几样蜀锦染草，约定等你内息更厚实再来。",
				"effects": {"cultivation": 2, "affinity_tinglan": 8, "mood": 8},
				"set_flags": {},
			},
		],
	},
	{
		"id": "city_story_hz_plum",
		"city_id": "hangzhou",
		"flag": "city_story_hz_plum_done",
		"scene_id": "city_hangzhou_plum",
		"companion": "yunzhou",
		"is_serendipity": true,
		"relic_slot": "sword",
		"relic_id": "sword_xihu_plum",
		"speaker": "杭州偶遇 · 孤山梅亭残谱",
		"place": "杭州 · 孤山梅亭",
		"line": "孤山梅亭石案上落满冷梅暗香，顾云舟正对一幅缺了半首题词的梅影剑图出神：「图尾写着「破题合辙者，请取梅根古匣中剑」。」",
		"beats": [
			{"side": "right", "speaker": "顾云舟", "text": "顾云舟指着画卷留白笑道：「画上梅枝共二十四折，暗合二十四路梅花暗香剑势，只须看透眼位所在便能合谱。」", "hero_expr": "neutral", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋顺着墨枝转折处一一比划，忽见疏影错落正指亭后老梅树根。", "hero_expr": "proud", "hero_emote": "qi", "npc_expr": "surprised", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "点出画中剑眼补全梅亭题词，启匣取得名器「孤山梅影剑」",
				"req_stat": {"key": "understanding", "min": 6},
				"reply": "亭角老梅树根铜环应声轻开，一柄寒梅清香环绕的「孤山梅影剑」清亮出鞘！",
				"effects": {"mood": 18, "affinity_yunzhou": 12},
				"grant_equip": {"slot": "sword", "id": "sword_xihu_plum"},
				"set_flags": {"city_story_hz_plum_done": true},
			},
			{
				"label": "先与云舟抄录梅图剑势带回细看，下回再来启匣（保留此机缘）",
				"reply": "两人并肩在梅亭临摹半卷剑意，感悟大有进境。",
				"effects": {"understanding": 2, "affinity_yunzhou": 8, "mood": 8},
				"set_flags": {},
			},
		],
	},
	{
		"id": "city_story_hz_hupao",
		"city_id": "hangzhou",
		"flag": "city_story_hz_hupao_done",
		"scene_id": "city_hangzhou_hupao",
		"companion": "xiaotang",
		"is_serendipity": true,
		"relic_slot": "charm",
		"relic_id": "charm_hupao_spring",
		"speaker": "杭州偶遇 · 虎跑泉边论剑",
		"place": "杭州 · 虎跑清泉",
		"line": "虎跑清泉水气生凉，唐小棠刚用新采龙井汲水试泉，泉畔老隐士却捧出一枚碧翠温凉的古玉佩：「泉眼石台可试手眼定力，水满不洒者受此灵佩。」",
		"beats": [
			{"side": "right", "speaker": "唐小棠", "text": "唐小棠捧着泉杯浅笑看：「师兄你看，这泉水张力极巧，若运剑指轻引水流绕杯沿不洒半滴，就能换老前辈这枚虎跑灵泉佩呢！」", "hero_expr": "happy", "npc_expr": "happy", "npc_emote": "heart"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋双指并剑轻点泉面，水波微澜一圈旋即归于平静，碗沿清亮浑圆一滴未漏。", "hero_expr": "proud", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "以稳准剑指收住泉波试水胜出，得名器信物「虎跑灵泉佩」",
				"req_stat": {"key": "sword", "min": 6},
				"reply": "老隐士含笑赞叹「好一股清润定力」，亲手将「虎跑灵泉佩」系在你腰间！",
				"effects": {"mood": 18, "affinity_xiaotang": 12},
				"grant_equip": {"slot": "charm", "id": "charm_hupao_spring"},
				"set_flags": {"city_story_hz_hupao_done": true},
			},
			{
				"label": "先向小棠学几手试泉辨水之法，备足剑意再来一试（保留此机缘）",
				"reply": "你们在虎跑竹影里喝了两盏新茶，神清心定。",
				"effects": {"sword": 2, "affinity_xiaotang": 8, "mood": 8},
				"set_flags": {},
			},
		],
	},
]

const HEROINE_STORY_ENCOUNTERS: Array[Dictionary] = [
	{
		"id": "heroine_chuxi_1",
		"heroine_id": "chuxi",
		"act": 1,
		"city_id": "hangzhou",
		"flag": "heroine_chuxi_1_done",
		"scene_id": "city_hangzhou_plum",
		"companion": "chuxi",
		"speaker": "林楚汐 · 初识 · 伞下同舟",
		"place": "杭州 · 断桥烟雨",
		"line": "西湖断桥烟雨蒙蒙，淡青罗裙的少女正踮脚替一只流浪雨燕理好檐巢，被茶肆老板数落时只怯生生低着头，却悄悄递给你一方带有药草清香的干帕子。",
		"beats": [
			{"side": "right", "speaker": "林楚汐", "text": "「……外头雨急，少侠先擦擦剑柄和袖口吧。这方帕子薰过菖蒲草木灰，能去潮气……我只是旧书肆的抄书学徒，不打紧的。」", "hero_expr": "surprised", "npc_expr": "shy", "npc_emote": "heart"},
			{"side": "left", "speaker": "江砚秋", "text": "接过青伞一撑，指尖忽然一沉——这柄画着残荷的旧油纸伞竟沉重得远超寻常竹伞，伞柄处还磨出了深深的握痕。", "hero_expr": "thinking", "hero_emote": "question", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "right", "speaker": "林楚汐", "text": "你陪她沿着西湖拾回几页被风吹散的抄本，发觉上面隐约绘着晦涩古篆剑纹；骤雨忽紧时，她从荷边青石踏过，竟足不沾泥、裙摆不湿。", "hero_expr": "happy", "hero_emote": "none", "npc_expr": "happy", "npc_emote": "music"},
		],
		"choices": [
			{
				"label": "替她理齐西湖抄本、细数竹声雨意，收下她手织的「菖蒲香囊」",
				"reply": "林楚汐眼眸弯起一抹极轻的笑意，将那枚带着淡雅药草香的菖蒲香囊递到你掌心：「……西湖雨落，听得清风与竹漏，往后也常来看看我吧。」",
				"effects": {"affinity_chuxi": 25, "understanding": 2, "mood": 14},
				"grant_equip": {"slot": "charm", "id": "charm_chuxi_calamus"},
				"set_flags": {"heroine_chuxi_1_done": true, "equip_charm_chuxi_calamus": true},
			},
			{
				"label": "留心记下那页残卷里的古篆剑纹，约定下场雨再同访孤山书肆",
				"reply": "林楚汐轻声应下，把干帕子折好收进袖口，却不知自己为何频频回头看你。",
				"effects": {"affinity_chuxi": 12, "understanding": 1, "mood": 8},
				"set_flags": {},
			},
		],
	},
	{
		"id": "heroine_chuxi_2",
		"heroine_id": "chuxi",
		"act": 2,
		"city_id": "hangzhou",
		"req_flag": "heroine_chuxi_1_done",
		"flag": "heroine_chuxi_2_done",
		"scene_id": "city_hangzhou_hupao",
		"companion": "chuxi",
		"speaker": "林楚汐 · 渐知 · 听雨辨心",
		"place": "杭州 · 听雨阁夜雨",
		"line": "杭州城暗流涌动，各路探子正四下搜寻前朝失落的秘典。你在激斗后气血逆行、陷入迷惘之际退入听雨阁，檐下竟响起一缕清越幽微的玉竹长笛。",
		"beats": [
			{"side": "right", "speaker": "林楚汐", "text": "「……别运气强冲膻中穴，听着笛音缓一缓。」她首次在雨夜轻轻握住你微颤的手腕，随手吹奏的一段残曲，竟让你体内躁动逆行的真气瞬间归于平复！", "hero_expr": "sweat", "npc_expr": "worried", "npc_emote": "music"},
			{"side": "left", "speaker": "江砚秋", "text": "「楚汐姑娘，寻常抄书女怎会凭一曲笛音就理顺蜀山弟子内息？你案头那本残卷上的古篆剑纹……究竟从何而来？」", "hero_expr": "serious", "hero_emote": "question", "npc_expr": "shy", "npc_emote": "sweat"},
			{"side": "right", "speaker": "林楚汐", "text": "她指尖微微一凉，却没有抽回手，只是望进你眼底轻声叹息：「因为……我天生听得见每柄剑心底的悲欢。砚秋，你的剑意很痛，我想替它分担一点。」", "hero_expr": "surprised", "hero_emote": "heart", "npc_expr": "sad", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "握紧她的手护在身前：不论你守着什么秘辛，我都陪你听这场雨",
				"reply": "林楚汐微微颤了颤，终于不再躲闪你的目光。雨夜虽寒，两人掌心相贴之处却暖如春水。",
				"effects": {"affinity_chuxi": 25, "cultivation": 3, "mood": 16},
				"set_flags": {"heroine_chuxi_2_done": true, "rm_active": true, "rm_c2_a": false},
			},
			{
				"label": "先静心调匀气息记下笛音韵律，留心探查临安暗流",
				"reply": "她安静守在你身旁直至夜半风歇，临别前又轻声叮嘱你莫再独自涉险。",
				"effects": {"affinity_chuxi": 12, "cultivation": 1, "mood": 8},
				"set_flags": {"rm_active": true, "rm_c2_a": true},
			},
		],
	},
	{
		"id": "heroine_chuxi_3",
		"heroine_id": "chuxi",
		"act": 3,
		"city_id": "hangzhou",
		"req_flag": "heroine_chuxi_2_done",
		"flag": "heroine_chuxi_3_done",
		"scene_id": "city_hangzhou_plum",
		"companion": "chuxi",
		"speaker": "林楚汐 · 相恋 · 倾盖如故",
		"place": "杭州 · 破晓听雨阁",
		"line": "朝廷暗探与魔门爪牙终于循迹围攻听雨阁，寒芒直逼你心口！危急瞬息，一向怯生生的林楚汐突然反手旋开那柄沉重旧青伞——",
		"beats": [
			{"side": "right", "speaker": "林楚汐", "text": "「住手！不准伤他！」铮然龙吟清越如西湖破晓，一柄名为「清澜」的古剑自磨损伞骨中出鞘！碧荷清漪伞剑连环流转，将数十名刺客一招震退三丈！", "hero_expr": "surprised", "npc_expr": "serious", "npc_emote": "qi"},
			{"side": "right", "speaker": "林楚汐", "text": "尘埃落定，她收剑的手却抖得厉害，泪水滚落靠在你肩头：「……我一直最怕这一天到来。我爱上你了，可我的宿命只会给你带来数不清的追杀与灾难……」", "hero_expr": "worried", "npc_expr": "worried", "npc_emote": "heart"},
			{"side": "left", "speaker": "江砚秋", "text": "「那就让所有追杀和风雨一起冲我来。蜀山弟子的剑，本来就是为了护住想护之人而拔的！」", "hero_expr": "proud", "hero_emote": "heart", "npc_expr": "happy", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "拭去她的眼泪接过伞剑并肩而立，受赠名剑「碧荷清漪伞剑」",
				"reply": "她破涕为笑，把暗藏「清澜」古剑的碧荷清漪伞剑交到你手中——「从此伞在人在，再不躲藏。」",
				"effects": {"affinity_chuxi": 25, "sword": 4, "mood": 20},
				"grant_equip": {"slot": "sword", "id": "sword_chuxi_umbrella"},
				"set_flags": {"heroine_chuxi_3_done": true, "equip_sword_chuxi_umbrella": true},
			},
		],
	},
	{
		"id": "heroine_chuxi_4",
		"heroine_id": "chuxi",
		"act": 4,
		"city_id": "hangzhou",
		"req_flag": "heroine_chuxi_3_done",
		"flag": "heroine_chuxi_4_done",
		"scene_id": "city_hangzhou_hupao",
		"companion": "chuxi",
		"cg_path": "res://assets/art/ending_cgs/cg_story_six_heroes_alliance.webp",
		"speaker": "林楚汐 · 孤山秘室 · 执手共白头",
		"place": "杭州 · 孤山天心遗卷",
		"line": "风波暂平，林楚汐带你走入孤山旧书肆最深处的石室，指尖轻抚伞骨与泛黄古篆，终于将深藏二十年的家族宿命一字一句向你倾吐。",
		"beats": [
			{"side": "right", "speaker": "林楚汐", "text": "「我并不是寻常孤女，而是前朝被灭门清算的「天心阁」宗师林氏最后血脉。全家为护武林气运，将《天心剑谱》秘要刻进了我伴身的伞骨和记忆里。」", "hero_expr": "serious", "npc_expr": "serious", "npc_emote": "sparkle"},
			{"side": "right", "speaker": "林楚汐", "text": "「只因天生『剑心通明』，听得见刀光里万物悲欢，才一度害怕执剑，只敢躲在临安抄书补伞……直到你出现，我才知道原来被人护在伞下，可以这么安心。」", "hero_expr": "happy", "hero_emote": "heart", "npc_expr": "shy", "npc_emote": "heart"},
			{"side": "left", "speaker": "江砚秋", "text": "山门同门与锦官城故友闻讯赶至助阵合围，碧水天心诀化作满池澄澈剑光。待尘嚣尽散，她含笑望向你，伞剑合一：", "hero_expr": "proud", "hero_emote": "sparkle", "npc_expr": "happy", "npc_emote": "heart"},
		],
		"choices": [
			{
				"label": "与她立下白首之约：承下「天心剑意」，执伞一生、共御江湖风雨",
				"reply": "「西湖雨落，从前听不懂心音，如今……我终于等到了懂我的那个人。」林楚汐将碧水天心剑意尽数交托与你，身世迷雾全数揭晓！",
				"effects": {"affinity_chuxi": 25, "sword": 3, "cultivation": 3, "understanding": 3, "mood": 25},
				"set_flags": {"heroine_chuxi_4_done": true},
			},
		],
	},
	{
		"id": "heroine_hongying_1",
		"heroine_id": "hongying",
		"act": 1,
		"city_id": "chengdu",
		"flag": "heroine_hongying_1_done",
		"scene_id": "city_chengdu_bridge",
		"companion": "hongying",
		"speaker": "祝红缨 · 初识 · 痛饮狂歌",
		"place": "成都 · 锦里醉仙居",
		"line": "初入成都锦里，你在酒肆撞破江湖黑市交易惨遭围攻！忽见火红蜀锦短打的女子单脚踩在长凳上，大口灌下一碗辣酒，笑声如铃间双刀已出鞘——",
		"beats": [
			{"side": "right", "speaker": "祝红缨", "text": "「哟，蜀山的小师弟挺正气嘛？尝一盏辣酒，砍翻两桌恶徒！江砚秋，你若敢怂，姑奶奶可不带你玩！」", "hero_expr": "surprised", "npc_expr": "happy", "npc_emote": "qi"},
			{"side": "right", "speaker": "祝红缨", "text": "三两下把恶徒打得落花流水，她顺手捞起你按在红泥小炉边，哗啦塞过来一大碗滚烫的老灶火锅：「吃饱了再说！锦里这一亩三分地，姐罩着！」", "hero_expr": "shy", "hero_emote": "sweat", "npc_expr": "happy", "npc_emote": "music"},
			{"side": "left", "speaker": "江砚秋", "text": "只是酒过三巡，你无意瞥见她腰间挂着一块刻有古蜀图腾、质地极沉的青铜玄铁令——而街口乞儿、药贩与盲眼琴师看她的眼神，分明带着军纪般的敬畏。", "hero_expr": "thinking", "hero_emote": "question", "npc_expr": "happy", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "替她接下烫手辣酒、帮醉仙居与蜀南镖局顺手捉拿夜贼",
				"reply": "祝红缨拍着你肩膀大笑三声，眼底却闪过一丝赞许：「够义气！砚秋弟，往后锦里有事，尽管来醉仙居找我！」",
				"effects": {"affinity_hongying": 25, "sword": 2, "silver": 40, "mood": 15},
				"set_flags": {"heroine_hongying_1_done": true, "rm_active": true, "rm_h2_b": false},
			},
			{
				"label": "先陪她在锦里吃一碗老灶火锅，悄悄记住那枚青铜玄铁令图腾",
				"reply": "她笑骂了句「小子心还挺细」，又顺手替你添满一盏果子酒。",
				"effects": {"affinity_hongying": 12, "sword": 1, "mood": 8},
				"set_flags": {"rm_active": true, "rm_h2_b": true},
			},
		],
	},
	{
		"id": "heroine_hongying_2",
		"heroine_id": "hongying",
		"act": 2,
		"city_id": "chengdu",
		"req_flag": "heroine_hongying_1_done",
		"flag": "heroine_hongying_2_done",
		"scene_id": "city_chengdu_brocade",
		"companion": "hongying",
		"speaker": "祝红缨 · 渐知 · 烈火微寒",
		"place": "成都 · 月夜断石桥",
		"line": "你渐渐察觉，那个看似爱财市侩、八面玲珑的锦里女掌柜，竟暗中把客栈大半银钱送往蜀南边陲荒村。今夜锦里突遭暗夜偷袭，激战过后她在石桥下独自失踪。",
		"beats": [
			{"side": "left", "speaker": "江砚秋", "text": "循着石桥边淡淡血迹找去，却撞见月光下靠在银杏老树旁的祝红缨——她正咬着布条独自包扎深可见骨的刀伤，肩头竟微微发抖。", "hero_expr": "worried", "hero_emote": "exclaim", "npc_expr": "worried", "npc_emote": "sweat"},
			{"side": "right", "speaker": "祝红缨", "text": "被你撞见卸下防备的模样，她先想打个哈哈岔过去，话到嘴边却突然低了下来：「……当了太久大家的靠山，我都快忘了……被人护在身后的滋味了。」", "hero_expr": "serious", "hero_emote": "heart", "npc_expr": "sad", "npc_emote": "heart"},
			{"side": "right", "speaker": "祝红缨", "text": "沉默半晌，她解下腰间那枚古蜀青铜「赤卫玄铁令」按进你手里：「别声张。若有一天姐扛不住了，凭这块牌子能调动锦里所有暗桩。」", "hero_expr": "happy", "hero_emote": "none", "npc_expr": "shy", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "替她包扎好伤口并收下「赤卫玄铁令」，从此轮到我护你背后",
				"reply": "月光下祝红缨眼眶微红，却嘴硬偏过头去哼了一声：「少得意啊小子，包得还凑合！」",
				"effects": {"affinity_hongying": 25, "cultivation": 3, "mood": 18},
				"grant_equip": {"slot": "charm", "id": "charm_hongying_token"},
				"set_flags": {"heroine_hongying_2_done": true, "equip_charm_hongying_token": true},
			},
			{
				"label": "守在石桥外替她望风，留出片刻独处的喘息余地",
				"reply": "待她包扎妥当走出树影，拍拍你的袖子笑道：「够贴心，下回请你喝醉仙居十年陈。」",
				"effects": {"affinity_hongying": 12, "cultivation": 1, "mood": 8},
				"set_flags": {},
			},
		],
	},
	{
		"id": "heroine_hongying_3",
		"heroine_id": "hongying",
		"act": 3,
		"city_id": "chengdu",
		"req_flag": "heroine_hongying_2_done",
		"flag": "heroine_hongying_3_done",
		"scene_id": "city_chengdu_bridge",
		"companion": "hongying",
		"cg_path": "res://assets/art/ending_cgs/cg_story_hongying_ginkgo.webp",
		"speaker": "祝红缨 · 相恋 · 同生共死",
		"place": "成都 · 银杏血战",
		"line": "昔年朝廷鹰犬与宿敌重兵压境锦里，祝红缨为免连累蜀山与你，竟故意用辣酒支开所有人、独提双刀赴死！识破意图后，你不顾一切策马折返！",
		"beats": [
			{"side": "right", "speaker": "祝红缨", "text": "「江砚秋你这个疯小子！谁让你回来的！快走——」话音未落，你的青锋与她赤绸破阵双刃凌空交错，在漫天金黄银杏叶中撕开一条血路！", "hero_expr": "serious", "hero_emote": "qi", "npc_expr": "fierce", "npc_emote": "exclaim"},
			{"side": "left", "speaker": "江砚秋", "text": "双剑与双刀同鸣，烈火燎原刀气卷起满地金杏。重伤退入醉仙居密室那一瞬，一向骄傲泼辣的祝红缨猛地抱住你，泪水滚烫地落了下来。", "hero_expr": "worried", "hero_emote": "heart", "npc_expr": "worried", "npc_emote": "heart"},
			{"side": "right", "speaker": "祝红缨", "text": "她彻底放下了玩世不恭的伪装，仰头含泪回吻着你的额角：「……蠢货，以后不许丢下我自己跑回来，也不许死在我前面……」", "hero_expr": "happy", "hero_emote": "heart", "npc_expr": "shy", "npc_emote": "heart"},
		],
		"choices": [
			{
				"label": "与她十指相扣定下生死盟约，获赠定情名刃「双股斩风短刀」",
				"reply": "「这柄双股斩风短刀跟随我最久，从今往后，它们陪着你的蜀山青锋一齐出鞘！」",
				"effects": {"affinity_hongying": 25, "sword": 5, "mood": 22},
				"grant_equip": {"slot": "sword", "id": "sword_hongying_blades"},
				"set_flags": {"heroine_hongying_3_done": true, "equip_sword_hongying_blades": true},
			},
		],
	},
	{
		"id": "heroine_hongying_4",
		"heroine_id": "hongying",
		"act": 4,
		"city_id": "chengdu",
		"req_flag": "heroine_hongying_3_done",
		"flag": "heroine_hongying_4_done",
		"scene_id": "city_chengdu_brocade",
		"companion": "hongying",
		"cg_path": "res://assets/art/ending_cgs/cg_story_six_heroes_alliance.webp",
		"speaker": "祝红缨 · 九灯密室 · 烈火见真金",
		"place": "成都 · 蜀南赤卫密堂",
		"line": "危局既破，祝红缨亲手点亮醉仙居密室九盏长明铜灯——原来墙上密密麻麻挂着的，全是古蜀边军阵亡将士的名牌与军簿。",
		"beats": [
			{"side": "right", "speaker": "祝红缨", "text": "「实话告诉你吧：我不是什么俗气的老板娘，而是古蜀赤卫军最后一任统领的遗孤。这十几年拼命赚钱走镖、装成泼辣惹不起的模样，全是为了养活蜀南上千户遗孀孤儿。」", "hero_expr": "serious", "hero_emote": "sparkle", "npc_expr": "serious", "npc_emote": "sparkle"},
			{"side": "right", "speaker": "祝红缨", "text": "「把脾气磨得像辣酒一样冲，只是为了替地下赤卫暗网挡住黑白两道的暗箭……可如今，我有你了。」", "hero_expr": "happy", "hero_emote": "heart", "npc_expr": "happy", "npc_emote": "heart"},
			{"side": "left", "speaker": "江砚秋", "text": "青城与蜀山六侠并肩退敌之后，漫天霞光洒在锦里瓦檐。祝红缨收刀回鞘，向你展露出前所未有的坦荡温柔：", "hero_expr": "proud", "hero_emote": "sparkle", "npc_expr": "happy", "npc_emote": "heart"},
		],
		"choices": [
			{
				"label": "许诺同护蜀川苍生与赤卫旧部，铭记终局誓言「烈火见真金」",
				"reply": "「江砚秋，从今往后，我的刀护着这天下，而我的命……交给你了。」赤卫军统领遗孤身世彻底揭明，与你同生共死、携手江湖！",
				"effects": {"affinity_hongying": 25, "sword": 4, "cultivation": 3, "mood": 25},
				"set_flags": {"heroine_hongying_4_done": true},
			},
		],
	},
]

const CITY_REPEAT_ENCOUNTERS: Dictionary = {
	"chengdu": {
		"id": "city_repeat_cd",
		"city_id": "chengdu",
		"scene_id": "city_chengdu_bridge",
		"companion": "tinglan",
		"speaker": "锦官城漫游 · 坊市茶香",
		"place": "成都 · 万里桥街",
		"line": "成都两处偶遇传闻已皆入囊！你在万里桥边歇脚喝茶，耳畔皆是川蜀市井说书与铁匠打铁声。",
		"choices": [
			{"label": "小憩一盏盖碗花茶（剑术 +1 · 心情 +8）", "reply": "清香微苦却极提神，随手挥试两下剑意倍感轻快。", "effects": {"sword": 1, "mood": 8}, "set_flags": {}},
			{"label": "沿桥集市淘卖几样闲杂小件（钱文 +25）", "reply": "集市人声热闹，顺手换得些许盘缠碎银。", "effects": {"silver": 25, "mood": 4}, "set_flags": {}},
		],
	},
	"hangzhou": {
		"id": "city_repeat_hz",
		"city_id": "hangzhou",
		"scene_id": "city_hangzhou_plum",
		"companion": "yunzhou",
		"speaker": "临安西湖漫游 · 烟柳风晴",
		"place": "杭州 · 断桥湖畔",
		"line": "临安两处偶遇宝物已皆入囊！西湖烟波平远，远山如画，游人画舫在断桥边缓缓划过。",
		"choices": [
			{"label": "对湖品茶观波悟剑势（理解 +1 · 心情 +8）", "reply": "水光微亮最养心境，许多剑招转换处竟豁然明白。", "effects": {"understanding": 1, "mood": 8}, "set_flags": {}},
			{"label": "替湖畔书坊校几页旧诗笺（钱文 +25）", "reply": "书坊掌柜客客气气奉上润笔茶资。", "effects": {"silver": 25, "mood": 4}, "set_flags": {}},
		],
	},
}

const VILLAIN_STORY_ENCOUNTERS: Array[Dictionary] = [
	{
		"id": "villain_moxiaosheng_1",
		"villain_id": "moxiaosheng",
		"act": 1,
		"city_id": "chengdu",
		"flag": "villain_moxiaosheng_1_done",
		"scene_id": "city_chengdu_bridge",
		"companion": "moxiaosheng",
		"speaker": "莫笑生 · 第一层 · 初见表象（狂乱戏子）",
		"place": "成都 · 锦里古戏台夜雨",
		"line": "灯影晃动，锦里古戏台上丝竹骤歇。半旧紫墨戏袍的疯狂戏子指尖缠满绯红傀儡丝，拎着一张裂纹白瓷笑面踏柱而落，却先朝你抛来一卷写着今晚风波的工整戏本。",
		"beats": [
			{"side": "right", "speaker": "莫笑生", "text": "「好戏开锣了！江少侠，看你眉眼清正，先读读这出替台下诸位正道先生量身编的折子戏？银子莫某不爱，今夜只讨个满堂喝彩——拆两块虚名匾额！」", "hero_expr": "surprised", "npc_expr": "serious", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "拆台词字字如刀，竟把堂中素有贤名的长老十几年前私藏押镖遗孤抚济银的旧账抖落得干干净净，来客顿时大乱，莫笑生却在乱影里拎着白瓷笑面大笑抽身。", "hero_expr": "serious", "hero_emote": "question", "npc_expr": "happy", "npc_emote": "music"},
		],
		"choices": [
			{
				"label": "追出戏台记下他振袖换面的诡异步法，收好那卷署名「残戏客」的戏本",
				"reply": "巷尾残声渐远：「江砚秋，名门正派讲仁义，魔门恶徒讲快意——且看刀架颈上时，大伙儿撕下脸皮唱的是哪出戏！」",
				"effects": {"understanding": 2, "mood": 6},
				"set_flags": {"villain_moxiaosheng_1_done": true},
			},
			{
				"label": "先护住惊散茶客安顿席面，留意长老躲闪的神色",
				"reply": "人群散后，只见戏台梁柱上留着一道极利落的短刃刻痕，似川西正统快手手法。",
				"effects": {"understanding": 1, "mood": 4},
				"set_flags": {},
			},
		],
	},
	{
		"id": "villain_moxiaosheng_2",
		"villain_id": "moxiaosheng",
		"act": 2,
		"city_id": "shushan",
		"req_flag": "villain_moxiaosheng_1_done",
		"flag": "villain_moxiaosheng_2_done",
		"scene_id": "stroll_corridor",
		"companion": "moxiaosheng",
		"speaker": "莫笑生 · 第二层 · 暗藏疑点（青城旧筋骨）",
		"place": "蜀山听雨廊 · 杭州瓦舍传闻",
		"line": "杭州雨夜瓦舍又传名宿当众被揭短，更怪的是天心阁与赤卫军被密探锁定的消息竟也被无名戏本泄露给江湖各方。你回蜀山向恩师叶知闲呈报「残戏客」三字——",
		"beats": [
			{"side": "left", "speaker": "江砚秋", "text": "「师父，此人从不爱钱财也不伤无辜市井，专掀正道名宿遮掩十余年的旧事；他挥袖换面那记垫步旋身与袖中短刃发力，分明带着川西正统大派的筋骨！」", "hero_expr": "thinking", "hero_emote": "question", "npc_expr": "serious", "npc_emote": "none"},
			{"side": "right", "speaker": "莫笑生（戏本余音）", "text": "亭外檐雨如丝，一向温润平和的师父叶知闲听闻「残戏客」与换脸绝技，竟少见地握茶盏沉默良久，久到水凉才轻叹一声：「……可叹了那副灵气。」", "hero_expr": "surprised", "hero_emote": "sweat", "npc_expr": "worried", "npc_emote": "drop"},
		],
		"choices": [
			{
				"label": "顺着师父叹息与秘辛泄密线索，细究莫笑生与青城旧案、天衡暗流的牵连",
				"reply": "你隐隐察觉：莫笑生虽与天衡盟同处暗流，却处处用泄漏情报告警的方式拆萧止戈的整盘大棋。",
				"effects": {"understanding": 3, "cultivation": 1},
				"set_flags": {"villain_moxiaosheng_2_done": true},
			},
			{
				"label": "先默记他袖中短刃步法破绽，防备下次双城碰面",
				"reply": "叶知闲轻叩剑鞘提醒你：下次见那白瓷面具，先听他袖底起风之前的那半拍轻步。",
				"effects": {"sword": 1, "understanding": 1},
				"set_flags": {},
			},
		],
	},
	{
		"id": "villain_moxiaosheng_3",
		"villain_id": "moxiaosheng",
		"act": 3,
		"city_id": "hangzhou",
		"req_flag": "villain_moxiaosheng_2_done",
		"flag": "villain_moxiaosheng_3_done",
		"scene_id": "city_hangzhou_plum",
		"companion": "moxiaosheng",
		"speaker": "莫笑生 · 第三层 · 步步交锋（明牌直问）",
		"place": "杭州 · 断桥烟雨瓦舍",
		"line": "一封朱砂封印的戏本如约送到手中——莫笑生提前标出三名江湖暗探与受迫名门长老的所在，逼你在骤雨之中做一个无法两全的二选。",
		"beats": [
			{"side": "right", "speaker": "莫笑生", "text": "「保名门清名还是救眼前活人？护身边同行还是守虚无大义？江砚秋，莫某从不放冷箭！今儿把牌全亮桌面上，就想亲眼瞧瞧你那颗清澈剑心逼到绝处，会不会也长出第二张脸！」", "hero_expr": "fierce", "npc_expr": "serious", "npc_emote": "qi"},
			{"side": "left", "speaker": "江砚秋", "text": "你没有照戏本挑好的死局去选，而是反手斩断系在瓦舍梁柱上的绯红傀儡丝，迎着雨幕冲进险地先救活人：「名声本就外物！真剑之道，真能由你一张破戏本定生死的？」", "hero_expr": "proud", "hero_emote": "sword", "npc_expr": "surprised", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "撕碎明牌戏本约战终局：莫笑生，有本事来阵前正面见真章",
				"reply": "白瓷笑面后传出一声低笑，似冷笑又似动容：「好小子……那便留着这口骨气，来把我的面具砸碎瞧瞧！」",
				"effects": {"sword": 3, "mood": 12},
				"set_flags": {"villain_moxiaosheng_3_done": true},
			},
		],
	},
	{
		"id": "villain_moxiaosheng_4",
		"villain_id": "moxiaosheng",
		"act": 4,
		"city_id": "chengdu",
		"req_flag": "villain_moxiaosheng_3_done",
		"flag": "villain_moxiaosheng_4_done",
		"scene_id": "city_chengdu_brocade",
		"cg_path": "res://assets/art/ending_cgs/cg_story_qingcheng_fire.webp",
		"companion": "moxiaosheng",
		"speaker": "莫笑生 · 第四层 · 旧火卸面",
		"place": "银杏残台 · 碎面露真",
		"line": "合击剑芒震响铜锣，莫笑生脸上那张裂纹白瓷笑面终于脆响碎裂落地！月光与金杏交映之下，面具后并非极恶魔头，而是一张被清规堂旧火烧出伤痕的清俊苍白面孔。",
		"beats": [
			{"side": "right", "speaker": "莫笑生", "text": "「看清了么……当年青城长老为保名门颜面，暗中出卖依附门派的无辜同道给天衡盟，转头却端坐高堂谈玄论道。清规堂那夜冲天大火烧光我所有指望——我才彻悟，世上最上乘的功夫不是剑法，是换脸！」", "hero_expr": "worried", "npc_expr": "sad", "npc_emote": "drop"},
			{"side": "left", "speaker": "江砚秋", "text": "原是青城百年少见的正传剑才、原定掌门人选，却将松风快手融进川中变脸创出《青城幻相》，以一生疯狂向虚伪武林讨一场全员卸面。你缓缓收剑半寸：「世上有戴假面的长老，却也有林楚汐与祝红缨肯为活人挡风雨。你的怨我看见了，可毁掉一切换不来真脸。」", "hero_expr": "serious", "hero_emote": "heart", "npc_expr": "worried", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "拾起半片白瓷残面收作鉴规，誓言守住不染画皮的少年剑心",
				"reply": "莫笑生扯断指尖残余的绯红傀儡丝，倚柱闭目：「江砚秋……你这一局若能走到天衡绝顶，替莫某去看看萧止戈那张冰冷大义面具下头，究竟又藏着什么鬼。」",
				"effects": {"understanding": 4, "sword": 2, "mood": 14},
				"set_flags": {"villain_moxiaosheng_4_done": true},
			},
		],
	},
	{
		"id": "villain_xiaozhige_1",
		"villain_id": "xiaozhige",
		"act": 1,
		"city_id": "hangzhou",
		"flag": "villain_xiaozhige_1_done",
		"scene_id": "city_hangzhou_hupao",
		"companion": "xiaozhige",
		"speaker": "萧止戈 · 第一层 · 初见表象（铁血统领）",
		"place": "临安茶寮 · 禁武密令风声",
		"line": "江湖传闻「天衡盟」实掌人萧止戈高居云雾绝顶，暗联朝廷强推禁武令。杭州天心阁满门血案与成都古蜀赤卫军覆灭的密档暗线，桩桩件件皆指向他玄黑手下。",
		"beats": [
			{"side": "right", "speaker": "萧止戈（密令印象）", "text": "百斤玄铁重剑横陈高台，沉冷道袍纤尘不染；传言说此人要以铁腕收编天下宗门、令蜀山与江南诸阁尽数折剑封山。", "hero_expr": "serious", "npc_expr": "serious", "npc_emote": "qi"},
			{"side": "left", "speaker": "江砚秋", "text": "刚出蜀地便闻这般风声，你暗按归茶剑柄：无论天衡尊者有何所图，天心阁与赤卫军的旧债总须查个水落石出。", "hero_expr": "determined", "hero_emote": "sword", "npc_expr": "neutral", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "沿双城商栈与江湖密档追查「天衡盟」实情",
				"reply": "密卷墨迹刚干，传闻中的铁血统领竟留下一串令探子自己都摸不着头脑的怪异踪迹。",
				"effects": {"understanding": 2, "mood": 6},
				"set_flags": {"villain_xiaozhige_1_done": true},
			},
		],
	},
	{
		"id": "villain_xiaozhige_2",
		"villain_id": "xiaozhige",
		"act": 2,
		"city_id": "shushan",
		"req_flag": "villain_xiaozhige_1_done",
		"flag": "villain_xiaozhige_2_done",
		"scene_id": "stroll_pine_cliff",
		"companion": "xiaozhige",
		"speaker": "萧止戈 · 第二层 · 暗藏疑点（无锋重剑与悲怀）",
		"place": "松崖渡口 · 偶遇点剑",
		"line": "山风忽沉，一袭素雅玄黑铜纹道袍的身影竟独自站在松崖石阶前。走近细看，你却生出一股极度反差的敬畏——他账目清白如水，佩剑重逾百斤却将双刃彻底磨平！",
		"beats": [
			{"side": "right", "speaker": "萧止戈", "text": "过招两合，他只用平剑脊震开你腕力，连草叶也未伤半片，反平静开口：「你松风剑法第三折转肘慢了两分，第八式沉腕过浅——叶知闲若见着，又要叹气。」", "hero_expr": "surprised", "npc_expr": "serious", "npc_emote": "none"},
			{"side": "left", "speaker": "林楚汐 / 祝红缨直问", "text": "提及杭州天心阁与成都赤卫军父辈血仇时，萧止戈既无狂笑亦无强词推说；他眼底深处静静涌出的，竟是仿佛日夜烧痛自身的真实沉痛。", "hero_expr": "worried", "hero_emote": "question", "npc_expr": "sad", "npc_emote": "drop"},
		],
		"choices": [
			{
				"label": "记下「无锋重剑、清修无私、故友之礼」三处疑点，回问恩师",
				"reply": "这根本不像图私欲的乱世头目——究竟是什么样的痛楚，逼一个剑宗背着满身血债去磨平自己的剑锋？",
				"effects": {"sword": 2, "understanding": 2},
				"set_flags": {"villain_xiaozhige_2_done": true},
			},
		],
	},
	{
		"id": "villain_xiaozhige_3",
		"villain_id": "xiaozhige",
		"act": 3,
		"city_id": "chengdu",
		"req_flag": "villain_xiaozhige_2_done",
		"flag": "villain_xiaozhige_3_done",
		"scene_id": "stroll_market_street",
		"companion": "xiaozhige",
		"speaker": "萧止戈 · 第三层 · 步步交锋（止戈为武的铁血理想）",
		"place": "蜀川荒村 · 焦土残垣",
		"line": "萧止戈不再隐于云台，而是一步步带你走过被名门抢书烧毁的村落与帮派火并后的流民荒野，平静亮出他一生孤绝的底牌。",
		"beats": [
			{"side": "right", "speaker": "萧止戈", "text": "「止戈为武。你们练了一辈子剑，却忘了『武』字本意是为平息刀兵！只要世上仍存在高过律法的绝学与门派，百姓的血便流不干——武道本身，即是乱源！」", "hero_expr": "serious", "npc_expr": "fierce", "npc_emote": "qi"},
			{"side": "left", "speaker": "江砚秋", "text": "「所以我才强取《天心剑谱》与玄铁赤卫令——只为在天衡绝顶布下『归寂封剑大阵』，一举震碎半个武林真气根基，换天下百年无兵戈！」你握紧剑柄却无言片刻：这般章法严密到近乎无私的理想，该如何回答？", "hero_expr": "worried", "hero_emote": "question", "npc_expr": "serious", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "带回满心震动：以封尽万民侠骨换取太平，果真能守住苍生么？",
				"reply": "萧止戈颔首拂袖：「想明白之前，莫急着拔剑——去看看你身边那两位姑娘与双城百姓，再在天衡绝顶给我答复。」",
				"effects": {"understanding": 3, "cultivation": 2},
				"set_flags": {"villain_xiaozhige_3_done": true},
			},
		],
	},
	{
		"id": "villain_xiaozhige_4",
		"villain_id": "xiaozhige",
		"act": 4,
		"city_id": "shushan",
		"req_flag": "villain_xiaozhige_3_done",
		"flag": "villain_xiaozhige_4_done",
		"scene_id": "stroll_pine_cliff",
		"companion": "xiaozhige",
		"speaker": "萧止戈 · 第四层 · 终局揭露（千古骂名与绝境真相）",
		"place": "天衡绝顶 · 归寂封剑台",
		"line": "绝顶风雪大作，叶知闲携林楚汐、祝红缨赶至。直到大阵将启前的一纸遗书摊开，西南旧宗与山河危局的双重真相才令众人震颤失声。",
		"beats": [
			{"side": "right", "speaker": "萧止戈", "text": "原与叶知闲齐名西南的绝世剑宗，因至亲惨死于名门抢书混战而看尽焦土，早已写好功成自废武功、伏法领责的遗书——骂名由他独背，太平留与后人！可叶知闲却指向北方边陲急报沉痛开口……", "hero_expr": "worried", "npc_expr": "sad", "npc_emote": "drop"},
			{"side": "left", "speaker": "江砚秋 · 双煞镜像终问", "text": "「萧尊者，您算尽江湖私欲，唯独算漏了江湖的脊梁！您剪除赤卫军、覆灭天心阁，失去民间侠气制衡后，朝堂权贵坐大、塞外铁兵已在边关压境——您亲手拆掉百姓最后一道血性防线！莫笑生走向毁灭失序，您走向封剑绝世，可林楚汐听尽悲欢仍愿执伞、祝红缨背负血海仍敢出刀——剑从来不是粉饰太平或发泄毁灭之物，而是明知人间满是裂痕，仍愿替身后之人挡下风雨的担当！」", "hero_expr": "proud", "hero_emote": "sword", "npc_expr": "surprised", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "斩破归寂封剑阵眼，以青松剑心接过守望山河的重担",
				"reply": "百斤无锋重剑轰然插落青石。萧止戈望着北方风烟良久无言，终叹一句：「……原来毁了这身骨血，便连护境之刃也一并折尽。江砚秋，记住你今日这句话。」",
				"effects": {"sword": 4, "understanding": 4, "mood": 18},
				"set_flags": {"villain_xiaozhige_4_done": true},
			},
		],
	},
]

const CROSS_CITY_CHAIN_ENCOUNTERS: Array[Dictionary] = [
	{
		"id": "cross_city_1",
		"city_id": "chengdu",
		"flag": "cross_city_case_1_done",
		"req_flag": "",
		"scene_id": "city_chengdu_brocade",
		"companion": "tinglan",
		"is_cross_city": true,
		"speaker": "双城悬案（一） · 蜀锦暗记",
		"place": "成都 · 锦官织坊",
		"line": "老绣师从古布堆里翻出一角半旧云纹蜀锦，锦面竟织着临安西湖断桥的水印暗记：「当年杭州老商寄来的半幅锦书，只差临安对印。」",
		"beats": [
			{"side": "right", "speaker": "沈听岚", "text": "沈听岚接过蜀锦迎光一瞧：「角边盖着断桥梅纹水印，多半须往杭州找顾云舟那样的书坊行家才认得出真意。」", "hero_expr": "surprised", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "江砚秋把锦角妥善收进剑囊：「记下了！下次下临安杭州城，定去查个水落石出。」", "hero_expr": "proud", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "收下蜀锦残角并记住水印字样，约定携往杭州对印",
				"reply": "你细细折好锦角！线索已指向「杭州城」，入杭州点「★ 城中偶遇」即可接续第二幕。",
				"effects": {"understanding": 2, "silver": 30, "mood": 10},
				"set_flags": {"cross_city_case_1_done": true},
			},
			{
				"label": "先请织坊记下锦纹来历，稍后再接此案（保留此机缘）",
				"reply": "老绣师替你把锦角收在木匣中，待你随时来取。",
				"effects": {"mood": 6},
				"set_flags": {},
			},
		],
	},
	{
		"id": "cross_city_2",
		"city_id": "hangzhou",
		"flag": "cross_city_case_2_done",
		"req_flag": "cross_city_case_1_done",
		"scene_id": "city_hangzhou_plum",
		"companion": "yunzhou",
		"is_cross_city": true,
		"speaker": "双城悬案（二） · 临安对印",
		"place": "杭州 · 孤山梅亭",
		"line": "刚在杭州取出成都带回的半幅蜀锦，顾云舟眼前一亮，从袖中取出一枚西湖古书坊旧印合了上去——两半纹路丝丝合缝！",
		"beats": [
			{"side": "right", "speaker": "顾云舟", "text": "顾云舟含笑点头：「原来这是当年川蜀与江南两派共定的暗约信物！既已对上双印，回成都万里桥头交回旧书便算圆满。」", "hero_expr": "surprised", "npc_expr": "happy", "npc_emote": "sparkle"},
			{"side": "left", "speaker": "江砚秋", "text": "「好！这便带着临安对印回函，重返成都万里桥揭开全案！」", "hero_expr": "proud", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "none"},
		],
		"choices": [
			{
				"label": "录下临安古印拓片与回函，启程返成都万里桥结案",
				"reply": "双印相合清清楚楚！快回成都城点「★ 城中偶遇」，迎取双城悬案最终大礼！",
				"effects": {"understanding": 3, "affinity_yunzhou": 10, "mood": 12},
				"set_flags": {"cross_city_case_2_done": true},
			},
			{
				"label": "先留在杭州细观古印笔法片刻（保留此步进度）",
				"reply": "顾云舟为你细讲印章笔势，感悟增进两分。",
				"effects": {"understanding": 1, "mood": 6},
				"set_flags": {},
			},
		],
	},
	{
		"id": "cross_city_3",
		"city_id": "chengdu",
		"flag": "cross_city_case_3_done",
		"req_flag": "cross_city_case_2_done",
		"scene_id": "city_chengdu_bridge",
		"companion": "xiaotang",
		"is_cross_city": true,
		"speaker": "双城悬案（终） · 锦江合璧",
		"place": "成都 · 万里桥畔",
		"line": "重返成都万里桥，老绣师与书坊使者接过你携回的双城对印回函，满面含笑齐声拜谢：「二十年双城旧约今日重圆，这枚「双城合璧印」正合赠与少侠！」",
		"beats": [
			{"side": "right", "speaker": "唐小棠", "text": "唐小棠高兴得眉眼弯弯：「从成都到杭州再回万里桥，这枚「双城合璧印」可真算把两城偶遇全串起来了！」", "hero_expr": "happy", "npc_expr": "happy", "npc_emote": "heart"},
			{"side": "left", "speaker": "江砚秋", "text": "掌心玉印温润有力，似有蜀道江水与西湖清风齐汇经脉之中。", "hero_expr": "proud", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "sparkle"},
		],
		"choices": [
			{
				"label": "收下永久至宝「双城合璧印」（攻+2 · 血+8 · 初真气+15 · 全员情义+15）",
				"reply": "★ 《双城锦书案》圆满结案！获永久「双城合璧印」战力加成，钱文 +120，三位同门情义各 +15！",
				"effects": {"mood": 20, "silver": 120, "affinity_tinglan": 15, "affinity_xiaotang": 15, "affinity_yunzhou": 15},
				"set_flags": {"cross_city_case_3_done": true, "cross_city_seal_earned": true},
			},
		],
	},
]

const FALLBACK_ENCOUNTER: Dictionary = {
	"id": "stroll_pine_wind",
	"scene_id": "stroll_pine_cliff",
	"companion": "guantao",
	"speaker": "山间风物 · 余观涛",
	"place": "蜀山松径 · 云海观台",
	"line": "你在青石松径慢行散步，忽见云海翻涌如雪，余观涛师叔正负手在观台边笑看山色：「习武讲究有张有缓，忙里偷闲逛逛山门，心境自宽。」",
	"choices": [
		{
			"label": "凭栏吐纳听松涛（心情 +10 · 修为 +1）",
			"reply": "松风吹散眉间寒气，浑身气脉都跟着舒展轻快了不少。",
			"effects": {"mood": 10, "cultivation": 1},
			"set_flags": {},
		},
		{
			"label": "拾捡崖下山草药材交回药房（钱文 +25 · 心情 +6）",
			"reply": "集镇药铺按新药市价收下，还额外添了些散碎铜钱。",
			"effects": {"silver": 25, "mood": 6},
			"set_flags": {},
		},
	],
}

var _session: RefCounted
var _free: bool = false
var _preferred: String = ""
var _active_scene_id: String = "stroll_corridor"
var _enc: Dictionary = {}
var _resolved_text: String = ""
var _resolved_deltas: Array[String] = []
var _bubble_lbl: Label
var _speaker_lbl: Label
var _stroll_avatar_frame: PanelContainer
var _stroll_avatar_rect: TextureRect
var _stroll_mood_pill: PanelContainer
var _stroll_mood_lbl: Label
var _bubble_box: _StrollComicBubble
var _scroll_vbox: VBoxContainer
var _foot_row: HBoxContainer
var _next_beat_btn: Button
var _replay_voice_btn: Button
var _choices_row: HBoxContainer
var _close_btn: Button
var _stage_node: Control
var _bg_rect: TextureRect
var _left_actor: XiakeCharacterActor
var _right_actor: XiakeCharacterActor
var _beats: Array[Dictionary] = []
var _beat_idx: int = 0
var _active_beat_side: String = "right"
var _q_prefix: String = ""
var _place_text: String = "蜀山"
var _open_hero_expr: String = "neutral"
var _open_hero_emote: String = "none"
var _choice_resolved: bool = false
var _tw_elapsed := 0.0
var _tw_last := -1
var _tw_done := false
var _enter_t := 0.0
var _scenic_living: ScenicLivingLayer
var _stroll_scenic_mode: bool = false
var _stroll_hud_nodes: Array[Control] = []
var _stroll_exit_scenic_btn: Button


func _init() -> void:
	name = "XiakeStrollEncounters"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 1410
	var bd := StyleBoxFlat.new()
	bd.bg_color = Color(0.06, 0.05, 0.04, 0.94)
	add_theme_stylebox_override("panel", bd)


static func _flags_of(state: Dictionary, free_practice: bool) -> Dictionary:
	if free_practice or state.is_empty():
		return BuildSystem.get_sandbox_flags()
	return (state.get("flags", {}) as Dictionary)


static func get_scene_meta(scene_id: String) -> Dictionary:
	for s: Dictionary in STROLL_SCENES:
		if str(s["id"]) == scene_id:
			return s
	return STROLL_SCENES[0]


static func scene_texture(scene_id: String) -> Texture2D:
	match scene_id:
		"stroll_pine_cliff":
			return TEX_SCENE_PINE_CLIFF
		"stroll_herb_valley":
			return TEX_SCENE_HERB_VALLEY
		"stroll_bamboo_pavilion":
			return TEX_SCENE_BAMBOO_PAVILION
		"stroll_market_street":
			return TEX_SCENE_MARKET_STREET
		"city_chengdu_bridge":
			if ResourceLoader.exists("res://assets/art/chengdu_city_banks/jinjiang_bridge.webp"):
				return load("res://assets/art/chengdu_city_banks/jinjiang_bridge.webp") as Texture2D
			return TEX_SCENE_MARKET_STREET
		"city_chengdu_brocade":
			if ResourceLoader.exists("res://assets/art/chengdu_city_loops/market_bridge.webp"):
				return load("res://assets/art/chengdu_city_loops/market_bridge.webp") as Texture2D
			return TEX_SCENE_MARKET_STREET
		"city_hangzhou_plum":
			if ResourceLoader.exists("res://assets/art/hangzhou_gushan/plum-album.webp"):
				return load("res://assets/art/hangzhou_gushan/plum-album.webp") as Texture2D
			return TEX_SCENE_BAMBOO_PAVILION
		"city_hangzhou_hupao":
			if ResourceLoader.exists("res://assets/art/hangzhou_hupao/afternoon.webp"):
				return load("res://assets/art/hangzhou_hupao/afternoon.webp") as Texture2D
			return TEX_SCENE_HERB_VALLEY
	return TEX_SCENE_CORRIDOR


static func count_pending_in_scene(scene_id: String, state: Dictionary, free_practice: bool) -> int:
	var n := 0
	for enc: Dictionary in ENCOUNTERS:
		if str(enc.get("scene_id", "")) == scene_id and is_encounter_eligible(enc, state, free_practice):
			n += 1
	return n


static func is_encounter_eligible(enc: Dictionary, state: Dictionary, free_practice: bool) -> bool:
	var flags := _flags_of(state, free_practice)
	if bool(flags.get(str(enc.get("flag", "")), false)):
		return false
	var req := str(enc.get("req_flag", ""))
	if not req.is_empty() and not bool(flags.get(req, false)):
		return false
	var tod_req := str(enc.get("tod_req", ""))
	if not tod_req.is_empty() and active_tod_id(state, free_practice) != tod_req:
		return false
	var min_aff := int(enc.get("min_affinity", 0))
	if min_aff > 0:
		var cid := str(enc.get("companion", "tinglan"))
		var aff := BuildSystem.get_stat(state, BuildSystem.companion_affinity_key(cid), free_practice)
		if aff < min_aff:
			return false
	return true


static func find_encounter_by_id(enc_id: String) -> Dictionary:
	for enc: Dictionary in ENCOUNTERS:
		if str(enc.get("id", "")) == enc_id:
			return enc.duplicate(true)
	for s_enc: Dictionary in SERENDIPITY_ENCOUNTERS:
		if str(s_enc.get("id", "")) == enc_id:
			return s_enc.duplicate(true)
	for c_enc: Dictionary in CITY_SERENDIPITY_ENCOUNTERS:
		if str(c_enc.get("id", "")) == enc_id:
			return c_enc.duplicate(true)
	for h_enc: Dictionary in HEROINE_STORY_ENCOUNTERS:
		if str(h_enc.get("id", "")) == enc_id:
			return h_enc.duplicate(true)
	for v_enc: Dictionary in VILLAIN_STORY_ENCOUNTERS:
		if str(v_enc.get("id", "")) == enc_id:
			return v_enc.duplicate(true)
	for x_enc: Dictionary in CROSS_CITY_CHAIN_ENCOUNTERS:
		if str(x_enc.get("id", "")) == enc_id:
			return x_enc.duplicate(true)
	if enc_id == "city_repeat_cd":
		return (CITY_REPEAT_ENCOUNTERS["chengdu"] as Dictionary).duplicate(true)
	if enc_id == "city_repeat_hz":
		return (CITY_REPEAT_ENCOUNTERS["hangzhou"] as Dictionary).duplicate(true)
	return {}


static func pending_cross_city_in_city(city_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	var flags := _flags_of(state, free_practice)
	for x_enc: Dictionary in CROSS_CITY_CHAIN_ENCOUNTERS:
		if str(x_enc.get("city_id", "")) != city_id:
			continue
		var done_f := str(x_enc.get("flag", ""))
		if not done_f.is_empty() and bool(flags.get(done_f, false)):
			continue
		var req_f := str(x_enc.get("req_flag", ""))
		if not req_f.is_empty() and not bool(flags.get(req_f, false)):
			continue
		return x_enc.duplicate(true)
	return {}


static func pending_city_serendipity(city_id: String, state: Dictionary, free_practice: bool) -> Array[Dictionary]:
	var flags := _flags_of(state, free_practice)
	var out: Array[Dictionary] = []
	for c_enc: Dictionary in CITY_SERENDIPITY_ENCOUNTERS:
		if str(c_enc.get("city_id", "")) == city_id and not bool(flags.get(str(c_enc.get("flag", "")), false)):
			out.append(c_enc.duplicate(true))
	return out


static func pick_next_city_encounter(city_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	var h_target := "chuxi" if city_id == "hangzhou" else ("hongying" if city_id == "chengdu" else "")
	var h_cnt := int(heroine_progress(h_target, state, free_practice).get("completed", 0)) if not h_target.is_empty() else 0
	var v_cnt := _city_villain_completed_count(city_id, state, free_practice)
	var h_pending := pending_heroine_in_city(city_id, state, free_practice)
	var v_pending := pending_villain_in_city(city_id, state, free_practice)
	if not h_pending.is_empty() and (h_cnt <= v_cnt or v_pending.is_empty()):
		return h_pending
	if not v_pending.is_empty():
		return v_pending
	var pending := pending_city_serendipity(city_id, state, free_practice)
	if not pending.is_empty():
		return pending[0]
	var x_pending := pending_cross_city_in_city(city_id, state, free_practice)
	if not x_pending.is_empty():
		return x_pending
	if CITY_REPEAT_ENCOUNTERS.has(city_id):
		return (CITY_REPEAT_ENCOUNTERS[city_id] as Dictionary).duplicate(true)
	return FALLBACK_ENCOUNTER.duplicate(true)


static func heroine_progress(heroine_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	var flags := _flags_of(state, free_practice)
	var done_cnt := 0
	var next_enc: Dictionary = {}
	var last_enc: Dictionary = {}
	var total_acts := 0
	for h_enc: Dictionary in HEROINE_STORY_ENCOUNTERS:
		if str(h_enc.get("heroine_id", "")) != heroine_id:
			continue
		total_acts += 1
		last_enc = h_enc
		var is_done := bool(flags.get(str(h_enc.get("flag", "")), false))
		if is_done:
			done_cnt += 1
		elif next_enc.is_empty():
			var req_f := str(h_enc.get("req_flag", ""))
			if req_f.is_empty() or bool(flags.get(req_f, false)):
				next_enc = h_enc.duplicate(true)
	if next_enc.is_empty() and not last_enc.is_empty():
		next_enc = last_enc.duplicate(true)
	var aff := BuildSystem.get_stat(state, BuildSystem.companion_affinity_key(heroine_id), free_practice)
	return {
		"heroine_id": heroine_id,
		"completed": done_cnt,
		"total": maxi(1, total_acts),
		"truth_revealed": done_cnt >= maxi(1, total_acts),
		"next_enc": next_enc,
		"affinity": aff,
	}


static func villain_progress(villain_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	var flags := _flags_of(state, free_practice)
	var done_cnt := 0
	var next_enc: Dictionary = {}
	var last_enc: Dictionary = {}
	var total_acts := 0
	for v_enc: Dictionary in VILLAIN_STORY_ENCOUNTERS:
		if str(v_enc.get("villain_id", "")) != villain_id:
			continue
		total_acts += 1
		last_enc = v_enc
		var is_done := bool(flags.get(str(v_enc.get("flag", "")), false))
		if is_done:
			done_cnt += 1
		elif next_enc.is_empty():
			var req_f := str(v_enc.get("req_flag", ""))
			if req_f.is_empty() or bool(flags.get(req_f, false)):
				next_enc = v_enc.duplicate(true)
	if next_enc.is_empty() and not last_enc.is_empty():
		next_enc = last_enc.duplicate(true)
	return {
		"villain_id": villain_id,
		"completed": done_cnt,
		"total": maxi(1, total_acts),
		"truth_revealed": done_cnt >= maxi(1, total_acts),
		"next_enc": next_enc,
	}


static func pending_heroine_in_city(city_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	var target_hid := "chuxi" if city_id == "hangzhou" else ("hongying" if city_id == "chengdu" else "")
	if target_hid.is_empty():
		return {}
	var hp := heroine_progress(target_hid, state, free_practice)
	if bool(hp.get("truth_revealed", false)):
		return {}
	return (hp.get("next_enc", {}) as Dictionary).duplicate(true)


static func _city_villain_ids(city_id: String) -> Array[String]:
	var out: Array[String] = []
	for v_enc: Dictionary in VILLAIN_STORY_ENCOUNTERS:
		if str(v_enc.get("city_id", "")) == city_id:
			out.append(str(v_enc.get("id", "")))
	return out


static func _city_villain_completed_count(city_id: String, state: Dictionary, free_practice: bool) -> int:
	var flags := _flags_of(state, free_practice)
	var cnt := 0
	for eid: String in _city_villain_ids(city_id):
		var enc := find_encounter_by_id(eid)
		if not enc.is_empty() and bool(flags.get(str(enc.get("flag", "")), false)):
			cnt += 1
	return cnt


static func pending_villain_in_city(city_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	var flags := _flags_of(state, free_practice)
	for eid: String in _city_villain_ids(city_id):
		var enc := find_encounter_by_id(eid)
		if enc.is_empty():
			continue
		var flg := str(enc.get("flag", ""))
		if not flg.is_empty() and bool(flags.get(flg, false)):
			continue
		var req_f := str(enc.get("req_flag", ""))
		if req_f.is_empty() or bool(flags.get(req_f, false)):
			return enc.duplicate(true)
	return {}


static func pending_serendipity_all(state: Dictionary, free_practice: bool) -> Array[Dictionary]:
	var flags := _flags_of(state, free_practice)
	var out: Array[Dictionary] = []
	for s_enc: Dictionary in SERENDIPITY_ENCOUNTERS:
		var fkey := str(s_enc.get("flag", ""))
		if fkey.is_empty() or not bool(flags.get(fkey, false)):
			out.append(s_enc.duplicate(true))
	return out


static func pending_serendipity_in_scene(scene_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	var tod_now := active_tod_id(state, free_practice)
	var fallback := {}
	for s_enc: Dictionary in pending_serendipity_all(state, free_practice):
		if str(s_enc.get("scene_id", "")) == scene_id:
			if str(s_enc.get("fav_tod", "")) == tod_now:
				return s_enc
			if fallback.is_empty():
				fallback = s_enc
	return fallback


static func roll_serendipity_encounter(state: Dictionary, preferred_scene: String = "", free_practice: bool = false, force_proc: bool = false) -> Dictionary:
	var pool := pending_serendipity_all(state, free_practice)
	if pool.is_empty():
		return {}
	var flags := _flags_of(state, free_practice)
	var tod_now := active_tod_id(state, free_practice)
	var mood_v := BuildSystem.get_stat(state, "mood", free_practice)
	var has_map := bool(flags.get("shop_fair_secret_map_bought", false))
	var chance := 0.32 + (0.20 if has_map else 0.0) + (0.10 if mood_v >= 75 else 0.0)
	var favored: Array[Dictionary] = []
	for s_enc: Dictionary in pool:
		var match_s := (not preferred_scene.is_empty() and str(s_enc.get("scene_id", "")) == preferred_scene)
		var match_t := (str(s_enc.get("fav_tod", "")) == tod_now)
		if match_s or match_t:
			favored.append(s_enc)
	if not favored.is_empty():
		chance += 0.15
	chance = minf(0.85, chance)
	if not force_proc:
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		if rng.randf() > chance:
			return {}
	var pick_from := favored if not favored.is_empty() else pool
	var idx := 0
	if pick_from.size() > 1:
		var rng2 := RandomNumberGenerator.new()
		rng2.randomize()
		idx = rng2.randi_range(0, pick_from.size() - 1)
	var out := (pick_from[idx] as Dictionary).duplicate(true)
	out["serendipity_chance"] = chance
	return out


static func get_side_quest_progress(state: Dictionary, free_practice: bool) -> Array[Dictionary]:
	var flags := _flags_of(state, free_practice)
	var out: Array[Dictionary] = []
	for q: Dictionary in SIDE_QUESTS:
		var steps: Array = q.get("steps", []) as Array
		var done_cnt := 0
		var next_step := {}
		for s: Dictionary in steps:
			if bool(flags.get(str(s["flag"]), false)):
				done_cnt += 1
			elif next_step.is_empty():
				next_step = s
		var next_sid := str(next_step.get("scene_id", ""))
		var next_sname := str(get_scene_meta(next_sid).get("name", "山门")) if not next_sid.is_empty() else ""
		out.append({
			"id": str(q["id"]),
			"title": str(q["title"]),
			"reward_text": str(q["reward_text"]),
			"done_steps": done_cnt,
			"total_steps": steps.size(),
			"completed": done_cnt >= steps.size(),
			"active": done_cnt > 0 and done_cnt < steps.size(),
			"next_enc_id": str(next_step.get("enc_id", "")),
			"next_scene_id": next_sid,
			"next_scene_name": next_sname,
			"next_clue": str(next_step.get("clue", "已完成全篇")),
		})
	return out


static func pending_quest_in_scene(scene_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	for min_stage: int in [2, 1]:
		for enc: Dictionary in ENCOUNTERS:
			var qid := str(enc.get("quest_id", ""))
			if qid.is_empty():
				continue
			if str(enc.get("scene_id", "")) == scene_id and int(enc.get("quest_stage", 1)) >= min_stage and is_encounter_eligible(enc, state, free_practice):
				return enc.duplicate(true)
	return {}


static func _quest_title_for(qid: String) -> String:
	for q: Dictionary in SIDE_QUESTS:
		if str(q["id"]) == qid:
			return str(q["title"])
	return ""


static func get_companion_bond_progress(state: Dictionary, free_practice: bool) -> Array[Dictionary]:
	var flags := _flags_of(state, free_practice)
	var out: Array[Dictionary] = []
	for cb: Dictionary in COMPANION_BONDS:
		var cid := str(cb["id"])
		var aff := BuildSystem.get_stat(state, BuildSystem.companion_affinity_key(cid), free_practice)
		var tiers_cfg: Array = cb.get("tiers", []) as Array
		var done_cnt := 0
		var next_t := {}
		var tier_states: Array[Dictionary] = []
		for t: Dictionary in tiers_cfg:
			var is_done := bool(flags.get(str(t["flag"]), false))
			var thr := int(t["threshold"])
			if is_done:
				done_cnt += 1
			elif next_t.is_empty():
				next_t = t
			tier_states.append({"threshold": thr, "done": is_done, "unlocked": aff >= thr})
		var next_sid := str(next_t.get("scene_id", ""))
		var next_sname := str(get_scene_meta(next_sid).get("name", "山门")) if not next_sid.is_empty() else ""
		var next_thr := int(next_t.get("threshold", 0))
		out.append({
			"id": cid,
			"name": str(cb["name"]),
			"affinity": aff,
			"done_tiers": done_cnt,
			"total_tiers": tiers_cfg.size(),
			"completed": done_cnt >= tiers_cfg.size(),
			"ready": not next_t.is_empty() and aff >= next_thr,
			"next_threshold": next_thr,
			"next_title": str(next_t.get("title", "圆满相知")),
			"next_reward": str(next_t.get("reward", "")),
			"next_scene_id": next_sid,
			"next_scene_name": next_sname,
			"next_enc_id": str(next_t.get("enc_id", "")),
			"tiers": tier_states,
		})
	return out


static func pending_bond_in_scene(scene_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	for enc: Dictionary in ENCOUNTERS:
		if not bool(enc.get("bond_tier", false)):
			continue
		if str(enc.get("scene_id", "")) == scene_id and is_encounter_eligible(enc, state, free_practice):
			return enc.duplicate(true)
	return {}


static func active_tod_id(state: Dictionary, free_practice: bool = false) -> String:
	var flags := _flags_of(state, free_practice)
	for tid: String in TOD_CYCLE:
		if bool(flags.get("tod_override_" + tid, false)):
			return tid
	var idx := int(state.get("slot", state.get("slot_index", 0)))
	if idx <= 1:
		return "morning"
	if idx <= 3:
		return "noon"
	if idx == 4:
		return "dusk"
	return "night"


static func cycle_tod(state: Dictionary, free_practice: bool = false) -> String:
	var cur := active_tod_id(state, free_practice)
	var pos := TOD_CYCLE.find(cur)
	var nxt := TOD_CYCLE[(pos + 1) % TOD_CYCLE.size()]
	var flags := _flags_of(state, free_practice)
	for tid: String in TOD_CYCLE:
		flags["tod_override_" + tid] = (tid == nxt)
	return nxt


static func tod_meta_for(tod_id: String) -> Dictionary:
	match tod_id:
		"noon":
			return {"id": "noon", "tag": "午申·晴光", "short": "晴午", "tint": Color(0.06, 0.05, 0.04, 0.22)}
		"dusk":
			return {"id": "dusk", "tag": "酉时·暮灯", "short": "暮灯", "tint": Color(0.42, 0.22, 0.08, 0.24)}
		"night":
			return {"id": "night", "tag": "夜时·星霜", "short": "星夜", "tint": Color(0.05, 0.10, 0.22, 0.38)}
	return {"id": "morning", "tag": "卯辰·晨雾", "short": "晨雾", "tint": Color(0.95, 0.90, 0.76, 0.08)}


static func _time_of_day_meta(state: Dictionary, free_practice: bool = false) -> Dictionary:
	return tod_meta_for(active_tod_id(state, free_practice))


static func scene_schedule_text(scene_id: String, state: Dictionary, free_practice: bool = false) -> String:
	var tid := active_tod_id(state, free_practice)
	var sched: Dictionary = NPC_SCHEDULE.get(tid, {}) as Dictionary
	return str(sched.get(scene_id, "闲庭静观"))


static func get_dispatch_progress(state: Dictionary, free_practice: bool) -> Array[Dictionary]:
	var flags := _flags_of(state, free_practice)
	var out: Array[Dictionary] = []
	for d: Dictionary in DISPATCHES:
		var sid := str(d["scene_id"])
		out.append({
			"id": str(d["id"]),
			"title": str(d["title"]),
			"scene_id": sid,
			"scene_name": str(get_scene_meta(sid).get("name", "山门")),
			"reward_text": str(d["reward_text"]),
			"summary": str(d["summary"]),
			"completed": bool(flags.get(str(d["flag"]), false)),
		})
	return out


static func pending_dispatch_in_scene(scene_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	for enc: Dictionary in ENCOUNTERS:
		if bool(enc.get("dispatch", false)) and str(enc.get("scene_id", "")) == scene_id and is_encounter_eligible(enc, state, free_practice):
			return enc.duplicate(true)
	return {}


static func pending_tod_encounter_in_scene(scene_id: String, state: Dictionary, free_practice: bool) -> Dictionary:
	for enc: Dictionary in ENCOUNTERS:
		if not str(enc.get("tod_req", "")).is_empty() and str(enc.get("scene_id", "")) == scene_id and is_encounter_eligible(enc, state, free_practice):
			return enc.duplicate(true)
	return {}


static func pick_next_encounter(state: Dictionary, free_practice: bool = false, preferred_comp: String = "", scene_id: String = "", force_enc_id: String = "") -> Dictionary:
	if not force_enc_id.is_empty():
		var forced := find_encounter_by_id(force_enc_id)
		if not forced.is_empty() and (forced.has("city_id") or is_encounter_eligible(forced, state, free_practice)):
			return forced
	if not scene_id.is_empty():
		var tod_now := active_tod_id(state, free_practice)
		for enc_pref: Dictionary in ENCOUNTERS:
			var pref_t := str(enc_pref.get("tod_req", ""))
			if str(enc_pref.get("scene_id", "")) == scene_id and not pref_t.is_empty() and pref_t == tod_now and is_encounter_eligible(enc_pref, state, free_practice):
				return enc_pref.duplicate(true)
		for enc: Dictionary in ENCOUNTERS:
			if str(enc.get("scene_id", "")) == scene_id and is_encounter_eligible(enc, state, free_practice):
				return enc.duplicate(true)
		if SCENE_REPEAT_ENCOUNTERS.has(scene_id):
			return (SCENE_REPEAT_ENCOUNTERS[scene_id] as Dictionary).duplicate(true)
		return FALLBACK_ENCOUNTER.duplicate(true)

	if not preferred_comp.is_empty():
		for enc: Dictionary in ENCOUNTERS:
			if str(enc.get("companion", "")) == preferred_comp and is_encounter_eligible(enc, state, free_practice):
				return enc.duplicate(true)
	for enc: Dictionary in ENCOUNTERS:
		if is_encounter_eligible(enc, state, free_practice):
			return enc.duplicate(true)
	return FALLBACK_ENCOUNTER.duplicate(true)


static func evaluate_choice_check(ch: Dictionary, state: Dictionary, free_practice: bool = false) -> Dictionary:
	var stat_cn := {"sword": "剑术", "cultivation": "修为", "understanding": "理解", "mood": "心情"}
	var art_cn := {
		"art_herb_won": "辨药",
		"art_tea_won": "点茶",
		"art_sword_won": "拆招",
		"art_forge_won": "炼剑",
		"art_calligraphy_won": "书画",
		"art_fishing_won": "捕鲤",
	}
	var badges: Array[String] = []
	var fails: Array[String] = []
	var has_check := false
	var passed := true

	var req_stat_v: Variant = ch.get("req_stat", {})
	if req_stat_v is Dictionary and not (req_stat_v as Dictionary).is_empty():
		has_check = true
		var rs := req_stat_v as Dictionary
		var key := str(rs.get("key", "sword"))
		var min_v := int(rs.get("min", 1))
		var fl_chk := _flags_of(state, free_practice)
		var qiaoshou_on := (BuildSystem.active_talent_id(fl_chk) == "talent_qiaoshou")
		if qiaoshou_on and min_v > 1:
			min_v -= 1
		var cur_v := BuildSystem.get_stat(state, key, free_practice)
		var cname := str(stat_cn.get(key, key))
		if cur_v >= min_v:
			badges.append("★【%s ≥ %d%s · 已达成】" % [cname, min_v, ("(巧手)" if qiaoshou_on else "")])
		else:
			passed = false
			var miss := "【需%s %d · 当前 %d】" % [cname, min_v, cur_v]
			badges.append(miss)
			fails.append("%s（当前 %d/%d）" % [cname, cur_v, min_v])

	var req_flag := str(ch.get("req_flag", ""))
	if not req_flag.is_empty():
		has_check = true
		var fl := _flags_of(state, free_practice)
		var aname := str(art_cn.get(req_flag, req_flag))
		if bool(fl.get(req_flag, false)):
			badges.append("★【%s技艺 · 已通】" % aname)
		else:
			passed = false
			badges.append("【需通六艺 · %s】" % aname)
			fails.append("通晓六艺「%s」" % aname)

	var fail_reason := "暂未达成检定条件：%s。" % "、".join(fails) if not fails.is_empty() else ""
	return {
		"has_check": has_check,
		"passed": passed,
		"badge_text": " ".join(badges),
		"fail_reason": fail_reason,
	}


static func apply_choice(enc: Dictionary, choice_idx: int, state: Dictionary, free_practice: bool = false) -> Dictionary:
	var energy := BuildSystem.get_stat(state, "energy", free_practice)
	if energy < ENERGY_COST:
		return {"ok": false, "message": "精力不足 %d 点，先歇息片刻再出门闲逛。" % ENERGY_COST, "deltas": [], "bond_unlocked": false, "skill_check_passed": false}
	var choices: Array = enc.get("choices", []) as Array
	var idx := clampi(choice_idx, 0, maxi(0, choices.size() - 1))
	var ch: Dictionary = (choices[idx] as Dictionary) if not choices.is_empty() else {}
	var silver_cost := int(ch.get("silver_cost", 0))
	if silver_cost > 0 and BuildSystem.get_stat(state, "silver", free_practice) < silver_cost:
		return {"ok": false, "message": "随身钱文不足 %d 文，暂无法置办此物。" % silver_cost, "deltas": [], "bond_unlocked": false, "skill_check_passed": false}
	var check_info := evaluate_choice_check(ch, state, free_practice)
	var has_check := bool(check_info.get("has_check", false))
	var check_passed := bool(check_info.get("passed", true))
	if has_check and not check_passed:
		return {"ok": false, "message": str(check_info.get("fail_reason", "暂未满足修为技艺检定条件。")), "deltas": [], "bond_unlocked": false, "skill_check_passed": false}

	BuildSystem.add_stat(state, "energy", -ENERGY_COST, free_practice)
	var deltas: Array[String] = []
	if has_check and check_passed:
		deltas.append("★ 检定达成")
	deltas.append("精力 -%d" % ENERGY_COST)
	if silver_cost > 0:
		BuildSystem.add_stat(state, "silver", -silver_cost, free_practice)
		deltas.append("钱文 -%d" % silver_cost)

	var eff: Dictionary = ch.get("effects", {}) as Dictionary
	var stat_names := {
		"sword": "剑术",
		"cultivation": "修为",
		"understanding": "理解",
		"mood": "心情",
		"silver": "钱文",
		"affinity_tinglan": "听岚情义",
		"affinity_xiaotang": "小棠情义",
		"affinity_yunzhou": "云舟情义",
		"affinity_chuxi": "楚汐好感",
		"affinity_hongying": "红缨好感",
	}
	for k: Variant in eff.keys():
		var ks := str(k)
		var dv := int(eff[k])
		if dv == 0:
			continue
		BuildSystem.add_stat(state, ks, dv, free_practice)
		var cn: String = str(stat_names.get(ks, ks))
		deltas.append("%s %s%d" % [cn, "+" if dv > 0 else "", dv])

	var target_flags := _flags_of(state, free_practice)
	var bond_unlocked := false
	var sflags: Dictionary = ch.get("set_flags", {}) as Dictionary
	for fk: Variant in sflags.keys():
		var fks := str(fk)
		target_flags[fks] = bool(sflags[fk])
		if fks.begins_with("stroll_combo_") and bool(sflags[fk]):
			bond_unlocked = true

	var granted_equip := {}
	var ge_v: Variant = ch.get("grant_equip", {})
	if ge_v is Dictionary and not (ge_v as Dictionary).is_empty():
		var ge := ge_v as Dictionary
		var g_slot := str(ge.get("slot", "sword"))
		var g_id := str(ge.get("id", ""))
		var g_meta := BuildSystem.find_equipment_meta(g_slot, g_id)
		var g_rar := BuildSystem.rarity_meta(str(g_meta.get("rarity", "legendary")))
		var g_set := BuildSystem.set_meta_by_id(str(g_meta.get("set_id", "")))
		var g_name := str(g_meta.get("name", g_id))
		var r_lbl := str(g_rar.get("label", "名器"))
		deltas.append("★ 偶得【%s】%s" % [r_lbl, g_name])
		granted_equip = {
			"slot": g_slot,
			"id": g_id,
			"name": g_name,
			"rarity_label": r_lbl,
			"set_name": str(g_set.get("name", "")),
			"effect_desc": str(g_meta.get("effect_desc", "")),
		}

	# Note: Do NOT append raw strings to EngineSession.state["journal"] (validated against receipt sequence).
	var msg := str(ch.get("reply", "山间一遇，心境豁然安然。"))
	return {"ok": true, "message": msg, "deltas": deltas, "bond_unlocked": bond_unlocked, "skill_check_passed": (has_check and check_passed), "granted_equip": granted_equip}


func _current_state() -> Dictionary:
	if not _free and _session != null:
		var sv: Variant = _session.get("state")
		if sv is Dictionary:
			return sv as Dictionary
	return {}


func open(session_ref: RefCounted, free_practice: bool, theme_res: Theme = null, preferred_comp: String = "", scene_id: String = "", force_enc_id: String = "") -> void:
	_session = session_ref
	_free = free_practice
	_preferred = preferred_comp
	if theme_res != null:
		theme = theme_res
	var st := _current_state()
	_enc = pick_next_encounter(st, _free, _preferred, scene_id, force_enc_id)
	_active_scene_id = scene_id if not scene_id.is_empty() else str(_enc.get("scene_id", "stroll_corridor"))
	_build_ui(st)
	WuxiaUiSfx.play(self, "page_turn", -7.0)


func _switch_scene(new_sid: String, force_enc_id: String = "") -> void:
	if new_sid.is_empty():
		return
	WuxiaVoiceStreamer.stop_on(self)
	_preferred = ""
	_active_scene_id = new_sid
	var st := _current_state()
	_enc = pick_next_encounter(st, _free, "", new_sid, force_enc_id)
	_build_ui(st)
	WuxiaUiSfx.play(self, "page_turn", -6.0)


func _exit_tree() -> void:
	WuxiaVoiceStreamer.stop_on(self)


func _refresh_current_ui() -> void:
	_build_ui(_current_state())


func _give_companion_gift(cid: String, gift_flag: String = "") -> void:
	var st := _current_state()
	var res := BuildSystem.give_specific_gift(st, cid, gift_flag, _free)
	WuxiaUiSfx.play(self, "seal_stamp", -5.0)
	_resolved_text = str(res.get("message", ""))
	var reaction := str(res.get("reaction", "like"))
	if is_instance_valid(_bubble_lbl):
		var tag := "★ 投其所好！" if reaction == "love" else ("◇ 略有不合……" if reaction == "dislike" else "◆ 已收下好礼！")
		_bubble_lbl.text = "%s\n\n%s 可继续下方对话选择。" % [_resolved_text, tag]
		_bubble_lbl.visible_characters = -1
		_tw_done = true
	if is_instance_valid(_left_actor):
		_left_actor.set_speaking(true)
		_left_actor.trigger_burst("sweat" if reaction == "dislike" else "happy", "sweat" if reaction == "dislike" else "sparkle")
	if is_instance_valid(_right_actor):
		_right_actor.set_speaking(true)
		if reaction == "love":
			_right_actor.trigger_burst("shy", "heart")
			WuxiaUiSfx.play_for_emote(self, "heart", -5.0)
		elif reaction == "dislike":
			_right_actor.trigger_burst("sweat", "sweat")
			WuxiaUiSfx.play_for_emote(self, "sweat", -5.0)
		else:
			_right_actor.trigger_burst("happy", "sparkle")
			WuxiaUiSfx.play_for_emote(self, "sparkle", -5.0)
	var gbtn := find_child("StrollGiveGiftButton", true, false) as Button
	if gbtn != null:
		gbtn.visible = false
	for g_meta: Dictionary in BuildSystem.GIFTS:
		var gb_i := find_child("StrollGiftItem_" + str(g_meta["flag"]), true, false) as Button
		if gb_i != null:
			gb_i.visible = false
	encounter_finished.emit("gift_" + cid, {"ok": bool(res.get("ok", false)), "reaction": reaction, "message": _resolved_text, "deltas": []})


func _feast_companions_carp() -> void:
	var st := _current_state()
	var res := BuildSystem.feast_carp(st, _free)
	WuxiaUiSfx.play(self, "seal_stamp", -5.0)
	_resolved_text = str(res.get("message", ""))
	if is_instance_valid(_bubble_lbl):
		_bubble_lbl.text = "%s\n\n◆ 同门尽欢而归！可继续下方对话或换处再逛。" % _resolved_text
		_bubble_lbl.visible_characters = -1
		_tw_done = true
	if is_instance_valid(_left_actor):
		_left_actor.set_speaking(true)
		_left_actor.trigger_burst("happy", "music")
	if is_instance_valid(_right_actor):
		_right_actor.set_speaking(true)
		_right_actor.trigger_burst("happy", "heart")
	var fbtn := find_child("StrollFishFeastButton", true, false) as Button
	if fbtn != null:
		fbtn.visible = false
	encounter_finished.emit("feast_carp", {"ok": bool(res.get("ok", false)), "message": _resolved_text, "deltas": []})


func _portrait_for(cid: String) -> Texture2D:
	match cid:
		"xiaotang":
			return TEX_XIAOTANG
		"yunzhou":
			return TEX_YUNZHOU
		"guantao":
			return TEX_GUANTAO
		"luchenzhou":
			return TEX_LU_CHENZHOU
		"chuxi":
			return TEX_CHUXI
		"hongying":
			return TEX_HONGYING
	return TEX_TINGLAN


func _pill_style(bg: Color, brd: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = brd
	s.set_border_width_all(2)
	s.set_corner_radius_all(8)
	s.set_content_margin_all(10)
	return s


func _build_ui(state: Dictionary) -> void:
	for ch: Node in get_children():
		ch.queue_free()
	_stroll_hud_nodes.clear()
	_stroll_scenic_mode = false

	var stage := Control.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.clip_contents = true
	add_child(stage)
	_stage_node = stage

	var active_city_id := str(_enc.get("city_id", ""))
	var tod := _time_of_day_meta(state, _free)
	var tod_id_pre := str(tod.get("id", "morning"))
	var choices_pre: Array = _enc.get("choices", []) as Array
	var dock_h_pre := 248.0 if choices_pre.size() >= 3 else 232.0
	var env_sid_pre := active_city_id if not active_city_id.is_empty() else _active_scene_id
	var season_pre := SeasonalWeather.season_for_state(state)

	# Full-bleed Song watercolor scenic backdrop (or climax CG when specified)
	var cg_p := str(_enc.get("cg_path", ""))
	var bg_tex: Texture2D = null
	if not cg_p.is_empty() and ResourceLoader.exists(cg_p):
		bg_tex = load(cg_p) as Texture2D
	_bg_rect = TextureRect.new()
	_bg_rect.name = "StrollSceneBackdrop"
	_bg_rect.texture = bg_tex if bg_tex != null else scene_texture(_active_scene_id)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_bg_rect)

	var vignette := ColorRect.new()
	vignette.name = "StrollTimeTint"
	vignette.color = Color(0.08, 0.06, 0.05, 0.22) if bg_tex != null else (tod["tint"] as Color)
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(vignette)

	_scenic_living = ScenicLivingLayer.new()
	_scenic_living.name = "StrollScenicLivingLayer"
	_scenic_living.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scenic_living.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scenic_living.configure(env_sid_pre, season_pre, tod_id_pre, dock_h_pre)
	stage.add_child(_scenic_living)

	var seasonal_w := SeasonalWeather.new()
	seasonal_w.name = "StrollSeasonalWeatherLayer"
	seasonal_w.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	seasonal_w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seasonal_w.configure(season_pre, 0.68, false)
	stage.add_child(seasonal_w)

	var ambient := _StrollAmbientParticles.new()
	ambient.name = "StrollAmbientParticles"
	ambient.configure(_active_scene_id, str(tod.get("id", "morning")))
	ambient.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ambient.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(ambient)

	# Top-left scenic plaque + top-right 5-scene quick switcher
	var meta := get_scene_meta(_active_scene_id)
	var plaque := PanelContainer.new()
	plaque.name = "StrollLocationPlaque"
	plaque.anchor_left = 0.0
	plaque.anchor_top = 0.0
	plaque.offset_left = 24
	plaque.offset_top = 18
	plaque.offset_right = 342
	plaque.offset_bottom = 82
	plaque.add_theme_stylebox_override("panel", _pill_style(Color(0.14, 0.11, 0.09, 0.90), GOLD))
	stage.add_child(plaque)

	var pq_h := HBoxContainer.new()
	pq_h.add_theme_constant_override("separation", 10)
	plaque.add_child(pq_h)

	var bar := ColorRect.new()
	bar.custom_minimum_size = Vector2(5, 0)
	bar.color = CRIMSON
	pq_h.add_child(bar)

	var pq_v := VBoxContainer.new()
	pq_v.add_theme_constant_override("separation", 1)
	pq_h.add_child(pq_v)
	var pq_title := Label.new()
	if not active_city_id.is_empty():
		var city_cn := "成都" if active_city_id == "chengdu" else "杭州"
		var raw_place := str(_enc.get("place", "城中风物"))
		var prefix_c := city_cn + " · "
		if raw_place.begins_with(prefix_c):
			raw_place = raw_place.trim_prefix(prefix_c)
		pq_title.text = "%s · %s · %s" % [city_cn, raw_place, str(tod["tag"])]
	else:
		pq_title.text = "蜀山 · %s · %s" % [str(meta.get("name", "山门")), str(tod["tag"])]
	pq_title.add_theme_font_size_override("font_size", 17)
	pq_title.add_theme_color_override("font_color", Color("#fff4d8"))
	pq_v.add_child(pq_title)
	var pq_sub := Label.new()
	var pq_tod_id := str(tod.get("id", "morning"))
	var pq_env_sid := active_city_id if not active_city_id.is_empty() else _active_scene_id
	var pq_weather_id := _weather_for_stroll(pq_env_sid, pq_tod_id)
	var w_whisper := weather_tod_whisper(pq_env_sid, pq_tod_id, pq_weather_id, str(_enc.get("companion", "tinglan")))
	if not active_city_id.is_empty():
		pq_sub.text = "%s · %s" % [str(_enc.get("speaker", "")), w_whisper]
	else:
		pq_sub.text = w_whisper if not w_whisper.is_empty() else str(meta.get("subtitle", ""))
	pq_sub.clip_text = true
	pq_sub.add_theme_font_size_override("font_size", 13)
	pq_sub.add_theme_color_override("font_color", Color("#d8c8aa"))
	pq_v.add_child(pq_sub)

	# Left utility stack (in-scene quest/bond/dispatch/tod/shop/gift/feast/spar + ToD cycler)
	var util_row := VBoxContainer.new()
	util_row.name = "StrollUtilityRow"
	util_row.anchor_left = 0.0
	util_row.anchor_right = 0.22
	util_row.anchor_top = 0.0
	util_row.offset_left = 20
	util_row.offset_top = 92
	util_row.offset_right = -4
	util_row.offset_bottom = 480
	util_row.add_theme_constant_override("separation", 5)
	stage.add_child(util_row)

	var make_util := func(btn_name: String, label_txt: String, bg: Color, brd: Color, fn: Callable) -> void:
		var ub := Button.new()
		ub.name = btn_name
		ub.text = label_txt
		ub.tooltip_text = label_txt
		ub.clip_text = true
		ub.custom_minimum_size.y = 32
		ub.add_theme_font_size_override("font_size", 14)
		ub.add_theme_stylebox_override("normal", _pill_style(bg, brd))
		ub.add_theme_stylebox_override("hover", _pill_style(bg.lightened(0.10), Color("#ffe29a")))
		ub.add_theme_color_override("font_color", Color("#fff8e4"))
		ub.pressed.connect(fn)
		util_row.add_child(ub)

	var q_pending := pending_quest_in_scene(_active_scene_id, state, _free)
	if not q_pending.is_empty() and str(q_pending.get("id", "")) != str(_enc.get("id", "")):
		var qt := _quest_title_for(str(q_pending.get("quest_id", "")))
		var q_eid := str(q_pending["id"])
		make_util.call("StrollTriggerQuestBtn", "★ 推进支线：%s（第 %d 步）" % [qt, int(q_pending.get("quest_stage", 1))], CRIMSON, Color("#ffe29a"), func() -> void: _switch_scene(_active_scene_id, q_eid))

	var b_pending := pending_bond_in_scene(_active_scene_id, state, _free)
	if not b_pending.is_empty() and str(b_pending.get("id", "")) != str(_enc.get("id", "")):
		var b_eid := str(b_pending["id"])
		make_util.call("StrollTriggerBondBtn", "★ 同门相约：%s" % str(b_pending.get("speaker", "同门相约")), Color("#6b2d44"), Color("#ffe29a"), func() -> void: _switch_scene(_active_scene_id, b_eid))

	var d_pending := pending_dispatch_in_scene(_active_scene_id, state, _free)
	if not d_pending.is_empty() and str(d_pending.get("id", "")) != str(_enc.get("id", "")):
		var d_eid := str(d_pending["id"])
		make_util.call("StrollTriggerDispatchBtn", "★ 江湖委托：%s" % str(d_pending.get("speaker", "")).replace("江湖传书 ·", ""), Color("#2b4b63"), Color("#ffe29a"), func() -> void: _switch_scene(_active_scene_id, d_eid))

	var tod_pending := pending_tod_encounter_in_scene(_active_scene_id, state, _free)
	if not tod_pending.is_empty() and str(tod_pending.get("id", "")) != str(_enc.get("id", "")):
		var t_eid := str(tod_pending["id"])
		make_util.call("StrollTriggerTodBtn", "★ 天象机缘：%s" % str(tod_pending.get("speaker", "")).replace("天象机缘 · ", ""), Color("#3f5932"), Color("#ffe29a"), func() -> void: _switch_scene(_active_scene_id, t_eid))

	var ser_pending := pending_serendipity_in_scene(_active_scene_id, state, _free)
	if not ser_pending.is_empty() and str(ser_pending.get("id", "")) != str(_enc.get("id", "")):
		var s_eid := str(ser_pending["id"])
		make_util.call("StrollSeekSerendipityButton", "★ 偶感灵机 · 探查旧闻：%s" % str(ser_pending.get("place", "")), Color("#6e351e"), Color("#ffd87a"), func() -> void: _switch_scene(_active_scene_id, s_eid))

	if _active_scene_id == "stroll_market_street":
		make_util.call("StrollOpenMarketShopButton", "逛茶市铺面（茶礼/好物/卖物）", Color("#4c3219"), GOLD, func() -> void:
			WuxiaUiSfx.play(self, "page_turn", -6.0)
			open_shop_requested.emit("shushan_market")
		)

	var flags_now := _flags_of(state, _free)
	var cur_cid := str(_enc.get("companion", ""))
	var owned_g := BuildSystem.owned_gifts(flags_now)
	if cur_cid in ["tinglan", "xiaotang", "yunzhou"] and not owned_g.is_empty() and not bool(flags_now.get("gift_%s_given" % cur_cid, false)):
		make_util.call("StrollGiveGiftButton", "赠与最合心意好礼（情义大增）", JADE, Color("#ffe29a"), func() -> void: _give_companion_gift(cur_cid))
		if owned_g.size() > 1:
			for g_idx: int in mini(3, owned_g.size()):
				var g_row := owned_g[g_idx]
				var gf := str(g_row["flag"])
				var g_hint := "极喜" if str(g_row.get("fav", "")) == cur_cid else ("嫌弃" if str(g_row.get("dislike", "")) == cur_cid else "尚可")
				make_util.call("StrollGiftItem_" + gf, "自选赠礼：%s（%s）" % [str(g_row["name"]), g_hint], Color("#2d4f43"), GOLD, func() -> void: _give_companion_gift(cur_cid, gf))

	if _active_scene_id == "stroll_pine_cliff" and bool(flags_now.get("sq_rival_3_done", false)):
		var rv_won := bool(flags_now.get("spar_rival_duel_won", false))
		make_util.call("StrollRivalDuelBtn", "★ 宿敌决战：松崖定锋（陆沉舟）" + (" [已胜]" if rv_won else ""), Color("#782424"), Color("#ffe29a"), func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			spar_requested.emit("spar_rival_duel")
		)

	if cur_cid in ["tinglan", "xiaotang", "yunzhou"] and bool(flags_now.get("craft_carp_owned", false)):
		make_util.call("StrollFishFeastButton", "设青溪金鲤席（全员情义+20）", Color("#2d5a66"), Color("#ffe29a"), func() -> void: _feast_companions_carp())

	if SHUSHAN_SPARS.has(_active_scene_id):
		var sp_meta := SHUSHAN_SPARS[_active_scene_id] as Dictionary
		var sp_id := str(sp_meta["id"])
		var sp_won := bool(flags_now.get(str(sp_meta["flag"]), false))
		make_util.call("StrollSparBtn_" + sp_id, str(sp_meta["btn_label"]) + (" [已胜]" if sp_won else ""), Color("#5c261c"), GOLD, func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			spar_requested.emit(sp_id)
		)

	make_util.call("StrollCycleTodButton", "候时切换（当前：%s）" % str(tod["tag"]), Color("#2a2621"), GOLD, func() -> void:
		var nxt_tod := cycle_tod(state, _free)
		WuxiaUiSfx.play(self, "page_turn", -6.0)
		_refresh_current_ui()
		tod_changed.emit(nxt_tod)
	)

	if active_city_id.is_empty():
		var sb_flags := BuildSystem.get_sandbox_flags()
		var tod_id := active_tod_id(state, _free)
		var is_autumn := (tod_id in ["dusk", "night"]) or (_active_scene_id == "stroll_pine_cliff")
		var fest_kind := "festival_autumn_lantern" if is_autumn else "festival_frost_tea"
		var fest_done := bool(sb_flags.get("living_%s_done" % fest_kind, false))
		var fest_lbl := ("★ 蜀山秋节 · 中秋松崖放灯会" if is_autumn else "★ 蜀山岁时 · 霜降暖炉试新茶") + (" [已赏]" if fest_done else "")
		make_util.call("StrollFestivalBtn", fest_lbl, Color("#5f2820"), Color("#ffe29a"), func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			living_drama_requested.emit(fest_kind)
		)

		var tx_done := bool(sb_flags.get("living_duo_tinglan_xiaotang_done", false))
		make_util.call("StrollDuoBtn_tx", "◆ 双人同行 · 万里桥畔试甜茶" + (" [已赏]" if tx_done else ""), Color("#284a40"), GOLD, func() -> void:
			WuxiaUiSfx.play(self, "page_turn", -6.0)
			living_drama_requested.emit("duo_tinglan_xiaotang")
		)

		var yt_done := bool(sb_flags.get("living_duo_yunzhou_tinglan_done", false))
		make_util.call("StrollDuoBtn_yt", "◆ 双人同行 · 苏堤秋柳下快棋" + (" [已赏]" if yt_done else ""), Color("#2b3f54"), GOLD, func() -> void:
			WuxiaUiSfx.play(self, "page_turn", -6.0)
			living_drama_requested.emit("duo_yunzhou_tinglan")
		)

	var viewed_ens: Array = AchDir.load_records().get("theatre_scenes_viewed", []) as Array
	if active_city_id.is_empty() and _active_scene_id in ["stroll_pine_cliff", "stroll_corridor"]:
		var e1_seen := "story_ensemble_three_blades_night" in viewed_ens
		make_util.call("StrollEnsembleBtn_three_blades", "★ 松崖夜话 · 《松崖三剑之夜》" + (" [已赏]" if e1_seen else " [初遇]"), Color("#2c3f37"), Color("#ffe29a"), func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			living_drama_requested.emit("ensemble_three_blades")
		)
	if active_city_id == "hangzhou" or (active_city_id.is_empty() and _active_scene_id == "stroll_bamboo_pavilion"):
		var e2_seen := "story_ensemble_secret_keepers" in viewed_ens
		make_util.call("StrollEnsembleBtn_secret_keepers", "★ 暗斋夜话 · 《藏经斋夜捉暗手》" + (" [已赏]" if e2_seen else " [初遇]"), Color("#273c4d"), Color("#ffe29a"), func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			living_drama_requested.emit("ensemble_secret_keepers")
		)
	if active_city_id == "chengdu" or (active_city_id.is_empty() and _active_scene_id == "stroll_market_street"):
		var e3_seen := "story_ensemble_wanli_scabbard" in viewed_ens
		make_util.call("StrollEnsembleBtn_wanli_scabbard", "★ 锦里夜话 · 《万里桥典鞘换酒》" + (" [已赏]" if e3_seen else " [初遇]"), Color("#542823"), Color("#ffe29a"), func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			living_drama_requested.emit("ensemble_wanli_scabbard")
		)
	if active_city_id in ["hangzhou", "chengdu"] or (active_city_id.is_empty() and _active_scene_id == "stroll_herb_valley"):
		var e4_seen := "story_ensemble_umbrella_and_wine" in viewed_ens
		make_util.call("StrollEnsembleBtn_umbrella_and_wine", "★ 双姝夜话 · 《听雨伞与红缨酒》" + (" [已赏]" if e4_seen else " [初遇]"), Color("#4f273c"), Color("#ffe29a"), func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			living_drama_requested.emit("ensemble_umbrella_and_wine")
		)
	if active_city_id.is_empty() and _active_scene_id == "stroll_corridor":
		var e5_seen := "story_ensemble_qingcheng_embers" in viewed_ens
		make_util.call("StrollEnsembleBtn_qingcheng_embers", "★ 听雨夜话 · 《青城残火夜》" + (" [已赏]" if e5_seen else " [初遇]"), Color("#2c3846"), Color("#ffe29a"), func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			living_drama_requested.emit("ensemble_qingcheng_embers")
		)

	var switch_bar := HBoxContainer.new()
	switch_bar.name = "SceneSwitchBar"
	switch_bar.anchor_left = 1.0
	switch_bar.anchor_right = 1.0
	switch_bar.anchor_top = 0.0
	switch_bar.offset_left = -640
	switch_bar.offset_right = -24
	switch_bar.offset_top = 20
	switch_bar.offset_bottom = 60
	switch_bar.alignment = BoxContainer.ALIGNMENT_END
	switch_bar.add_theme_constant_override("separation", 6)
	stage.add_child(switch_bar)

	if not active_city_id.is_empty():
		for c_enc: Dictionary in CITY_SERENDIPITY_ENCOUNTERS:
			if str(c_enc.get("city_id", "")) != active_city_id:
				continue
			var ceid := str(c_enc["id"])
			var c_cur := (ceid == str(_enc.get("id", "")))
			var c_done := bool(flags_now.get(str(c_enc.get("flag", "")), false))
			var cbtn := Button.new()
			cbtn.name = "CityStorySwitchBtn_" + ceid
			cbtn.text = "%s%s" % [str(c_enc.get("place", "")).replace("成都 · ", "").replace("杭州 · ", ""), (" [已得]" if c_done else " ★")]
			cbtn.custom_minimum_size = Vector2(138, 36)
			cbtn.add_theme_font_size_override("font_size", 14)
			cbtn.add_theme_stylebox_override("normal", _pill_style(CRIMSON if c_cur else Color(0.16, 0.13, 0.10, 0.88), Color("#ffe29a") if c_cur else GOLD))
			cbtn.add_theme_stylebox_override("hover", _pill_style(CRIMSON.lightened(0.10) if c_cur else Color(0.25, 0.20, 0.15, 0.94), Color("#ffe29a")))
			cbtn.add_theme_color_override("font_color", Color("#fff8e4"))
			var c_sid := str(c_enc.get("scene_id", ""))
			cbtn.pressed.connect(func() -> void: _switch_scene(c_sid, ceid))
			switch_bar.add_child(cbtn)
		var h_id := "chuxi" if active_city_id == "hangzhou" else ("hongying" if active_city_id == "chengdu" else "")
		if not h_id.is_empty():
			var hp := heroine_progress(h_id, state, _free)
			var h_next := hp.get("next_enc", {}) as Dictionary
			var h_eid := str(h_next.get("id", ""))
			var h_done_n := int(hp.get("completed", 0))
			var h_tot_n := int(hp.get("total", 4))
			var h_is_cur := str(_enc.get("heroine_id", "")) == h_id
			var h_name_cn := "林楚汐" if h_id == "chuxi" else "祝红缨"
			var hbtn := Button.new()
			hbtn.name = "CityHeroineSwitchBtn_" + h_id
			hbtn.text = ("★ %s · 终局重温" % h_name_cn) if bool(hp.get("truth_revealed", false)) else ("★ %s · 第%d/%d幕" % [h_name_cn, mini(h_tot_n, h_done_n + 1), h_tot_n])
			hbtn.custom_minimum_size = Vector2(146, 36)
			hbtn.add_theme_font_size_override("font_size", 14)
			hbtn.add_theme_stylebox_override("normal", _pill_style(Color("#7a2e46") if h_is_cur else Color("#40212e"), Color("#ffe29a")))
			hbtn.add_theme_stylebox_override("hover", _pill_style(Color("#933855"), Color("#ffe29a")))
			hbtn.add_theme_color_override("font_color", Color("#fff8e4"))
			var h_sid := str(h_next.get("scene_id", ""))
			hbtn.pressed.connect(func() -> void: _switch_scene(h_sid, h_eid))
			switch_bar.add_child(hbtn)
		var x_cur := pending_cross_city_in_city(active_city_id, state, _free)
		if not x_cur.is_empty():
			var x_eid := str(x_cur["id"])
			var x_is_cur := (x_eid == str(_enc.get("id", "")))
			var xbtn := Button.new()
			xbtn.name = "CityStorySwitchBtn_" + x_eid
			xbtn.text = "双城悬案 ★"
			xbtn.custom_minimum_size = Vector2(118, 36)
			xbtn.add_theme_font_size_override("font_size", 14)
			xbtn.add_theme_stylebox_override("normal", _pill_style(Color("#6b2d44") if x_is_cur else Color("#36202a"), Color("#ffe29a")))
			xbtn.add_theme_stylebox_override("hover", _pill_style(Color("#823855"), Color("#ffe29a")))
			xbtn.add_theme_color_override("font_color", Color("#fff8e4"))
			var x_sid := str(x_cur.get("scene_id", ""))
			xbtn.pressed.connect(func() -> void: _switch_scene(x_sid, x_eid))
			switch_bar.add_child(xbtn)
		var sw_active := BuildSystem.active_sword_id(flags_now)
		var sw_rp := BuildSystem.relic_passive_for(sw_active)
		if not sw_rp.is_empty():
			var sw_meta := BuildSystem.find_equipment_meta("sword", sw_active)
			make_util.call("StrollCityRelicNotice", "★ 坊间注目：%s" % str(sw_meta.get("name", "")), Color("#2d3f38"), Color("#ffe29a"), func() -> void:
				if is_instance_valid(_bubble_lbl):
					_bubble_lbl.text = "路旁江湖客遥见你所佩神兵「%s」，低声赞叹蜀山少侠身手不凡！" % str(sw_meta.get("name", ""))
					_bubble_lbl.visible_characters = -1
					_tw_done = true
			)
	else:
		for sc: Dictionary in STROLL_SCENES:
			var sid := str(sc["id"])
			var is_cur := (sid == _active_scene_id)
			var pending := count_pending_in_scene(sid, state, _free)
			var sb := Button.new()
			sb.name = "SceneSwitchBtn_" + sid
			sb.text = "%s%s" % [str(sc["name"]), ("(%d)" % pending) if pending > 0 else ""]
			sb.custom_minimum_size = Vector2(96, 36)
			sb.add_theme_font_size_override("font_size", 14)
			sb.add_theme_stylebox_override("normal", _pill_style(CRIMSON if is_cur else Color(0.16, 0.13, 0.10, 0.88), Color("#ffe29a") if is_cur else GOLD))
			sb.add_theme_stylebox_override("hover", _pill_style(CRIMSON.lightened(0.10) if is_cur else Color(0.25, 0.20, 0.15, 0.94), Color("#ffe29a")))
			sb.add_theme_color_override("font_color", Color("#fff8e4"))
			sb.pressed.connect(func() -> void: _switch_scene(sid))
			switch_bar.add_child(sb)

	# Expressive animated foreground actors + multi-beat comic dialogue
	_choice_resolved = false
	_beats = build_dialogue_beats(_enc, state, _free)
	_beat_idx = 0
	var first_b: Dictionary = _beats[0] if not _beats.is_empty() else {}
	_open_hero_expr = str(first_b.get("hero_expr", "happy"))
	_open_hero_emote = str(first_b.get("hero_emote", "none"))
	var npc_cid := str(_enc.get("companion", "tinglan"))

	var tod_id := active_tod_id(state, _free)
	var choices: Array = _enc.get("choices", []) as Array
	var has_three := choices.size() >= 3
	var dock_h := 248.0 if has_three else 232.0

	var env_scene_id := active_city_id if not active_city_id.is_empty() else _active_scene_id
	var weather_id := _weather_for_stroll(env_scene_id, tod_id)

	# Depth-of-field bokeh blur right above background & ambient layers (strictly below top HUD pills & close-up actors)
	var dof_backdrop := XiakeCharacterActor.create_theater_dof_backdrop(env_scene_id, tod_id, weather_id)
	stage.add_child(dof_backdrop)
	var plaque_node := stage.get_node_or_null("StrollLocationPlaque")
	if plaque_node != null:
		stage.move_child(dof_backdrop, plaque_node.get_index())

	# Left foreground hero: Jiang Yanqiu (knee-up close-up flush with bottom scroll)
	_left_actor = XiakeCharacterActor.new()
	_left_actor.name = "StrollLeftActor"
	_left_actor.anchor_left = 0.22
	_left_actor.anchor_right = 0.48
	_left_actor.anchor_top = 0.0
	_left_actor.anchor_bottom = 1.0
	_left_actor.offset_top = 56.0
	_left_actor.offset_bottom = -(dock_h + 10.0)
	_left_actor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_left_actor.configure("jiang", TEX_JIANG, true)
	_left_actor.set_framing_mode("bust_closeup")
	_left_actor.set_environment_lighting(env_scene_id, tod_id, weather_id)
	stage.add_child(_left_actor)

	# Right foreground companion (knee-up close-up flush with bottom scroll)
	_right_actor = XiakeCharacterActor.new()
	_right_actor.name = "StrollRightActor"
	_right_actor.anchor_left = 0.54
	_right_actor.anchor_right = 0.80
	_right_actor.anchor_top = 0.0
	_right_actor.anchor_bottom = 1.0
	_right_actor.offset_top = 56.0
	_right_actor.offset_bottom = -(dock_h + 10.0)
	_right_actor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_right_actor.configure(npc_cid, _portrait_for(npc_cid), false)
	_right_actor.set_framing_mode("bust_closeup")
	_right_actor.set_environment_lighting(env_scene_id, tod_id, weather_id)
	stage.add_child(_right_actor)

	# Foreground atmospheric depth layer (ground ankle mist, foreground rain/petals, eaves lantern wash) passing IN FRONT of standing actors
	var fg_atmo := _StrollForegroundAtmosphere.new()
	fg_atmo.name = "StrollForegroundAtmosphere"
	fg_atmo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fg_atmo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fg_atmo.configure(env_scene_id, tod_id, weather_id, dock_h)
	stage.add_child(fg_atmo)

	# Extreme-margin foreground parallax occluders (eave pillars, pine boughs, willow vines) + interactive prop pulse VFX
	var px_layer := _StrollParallaxLayer.new()
	px_layer.name = "StrollParallaxLayer"
	px_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	px_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	px_layer.configure(env_scene_id, tod_id, dock_h)
	stage.add_child(px_layer)

	# Interactive scenic prop hotspot in open upper-center strip (zero overlap with plaque, scene switcher, or actors)
	var prop_spec := scene_prop_spec(env_scene_id, tod_id)
	var prop_btn := Button.new()
	prop_btn.name = "StrollPropHotspotBtn"
	prop_btn.text = "◆ 轻触 · %s" % str(prop_spec.get("label", "风物"))
	prop_btn.tooltip_text = "点触场景风物，引动微景并听取身旁同门回应"
	prop_btn.focus_mode = Control.FOCUS_NONE
	prop_btn.anchor_left = 0.0
	prop_btn.anchor_right = 0.0
	prop_btn.anchor_top = 0.0
	prop_btn.anchor_bottom = 0.0
	prop_btn.offset_left = 362.0
	prop_btn.offset_right = 548.0
	prop_btn.offset_top = 20.0
	prop_btn.offset_bottom = 54.0
	prop_btn.add_theme_font_size_override("font_size", 14)
	prop_btn.add_theme_stylebox_override("normal", _pill_style(Color(0.16, 0.13, 0.10, 0.86), GOLD))
	prop_btn.add_theme_stylebox_override("hover", _pill_style(Color(0.25, 0.20, 0.14, 0.94), Color("#ffe49e")))
	prop_btn.add_theme_color_override("font_color", Color("#fff4d8"))
	stage.add_child(prop_btn)

	var toast_panel := PanelContainer.new()
	toast_panel.name = "StrollPropReactionToast"
	toast_panel.visible = false
	toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_panel.anchor_left = 0.0
	toast_panel.anchor_right = 0.0
	toast_panel.anchor_top = 0.0
	toast_panel.anchor_bottom = 0.0
	toast_panel.offset_left = 362.0
	toast_panel.offset_right = 668.0
	toast_panel.offset_top = 60.0
	toast_panel.offset_bottom = 96.0
	toast_panel.add_theme_stylebox_override("panel", _pill_style(Color("#fbf5e6"), Color("#5d4224")))
	var toast_lbl := Label.new()
	toast_lbl.name = "StrollPropReactionLabel"
	toast_lbl.add_theme_font_size_override("font_size", 14)
	toast_lbl.add_theme_color_override("font_color", INK)
	toast_lbl.clip_text = true
	toast_panel.add_child(toast_lbl)
	stage.add_child(toast_panel)

	prop_btn.pressed.connect(func() -> void:
		WuxiaUiSfx.play_for_emote(self, str(prop_spec.get("sfx_emote", "sparkle")), -7.0)
		var lm_norm := ScenicLivingLayer.landmark_norm_for(env_scene_id)
		if is_instance_valid(_scenic_living):
			_scenic_living.trigger_burst(lm_norm, str(prop_spec.get("vfx_kind", "lantern")))
		if is_instance_valid(px_layer):
			px_layer.trigger_prop_pulse(str(prop_spec.get("vfx_kind", "lantern")), lm_norm)
		if is_instance_valid(_right_actor):
			_right_actor.trigger_burst(str(prop_spec.get("actor_expr", "happy")), str(prop_spec.get("actor_emote", "sparkle")), false)
		if is_instance_valid(_left_actor):
			_left_actor.set_expression("happy", "none", true, false)
		if is_instance_valid(toast_panel) and is_instance_valid(toast_lbl):
			toast_lbl.text = str(prop_spec.get("reaction_line", "微风拂过，景致愈显清静。"))
			toast_panel.visible = true
			toast_panel.modulate = Color(1, 1, 1, 1)
			var tw := toast_panel.create_tween()
			tw.tween_interval(2.6)
			tw.tween_property(toast_panel, "modulate:a", 0.0, 0.5)
			tw.tween_callback(Callable(toast_panel, "hide"))
	)

	var scenic_toggle_btn := Button.new()
	scenic_toggle_btn.name = "StrollScenicToggleBtn"
	scenic_toggle_btn.text = "赏景"
	scenic_toggle_btn.tooltip_text = "隐去文字与按钮，静赏五景动态画境"
	scenic_toggle_btn.focus_mode = Control.FOCUS_NONE
	scenic_toggle_btn.anchor_left = 1.0
	scenic_toggle_btn.anchor_right = 1.0
	scenic_toggle_btn.anchor_top = 0.0
	scenic_toggle_btn.anchor_bottom = 0.0
	scenic_toggle_btn.offset_left = -108.0
	scenic_toggle_btn.offset_right = -24.0
	scenic_toggle_btn.offset_top = 66.0
	scenic_toggle_btn.offset_bottom = 96.0
	scenic_toggle_btn.add_theme_font_size_override("font_size", 14)
	scenic_toggle_btn.add_theme_stylebox_override("normal", _pill_style(Color("#26342e"), GOLD))
	scenic_toggle_btn.add_theme_stylebox_override("hover", _pill_style(Color("#354a41"), Color("#ffe49e")))
	scenic_toggle_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	scenic_toggle_btn.pressed.connect(func() -> void: _toggle_stroll_scenic_mode(true))
	stage.add_child(scenic_toggle_btn)

	_stroll_exit_scenic_btn = Button.new()
	_stroll_exit_scenic_btn.name = "StrollExitScenicBtn"
	_stroll_exit_scenic_btn.text = "退出赏景"
	_stroll_exit_scenic_btn.visible = false
	_stroll_exit_scenic_btn.z_index = 60
	_stroll_exit_scenic_btn.anchor_left = 1.0
	_stroll_exit_scenic_btn.anchor_right = 1.0
	_stroll_exit_scenic_btn.anchor_top = 1.0
	_stroll_exit_scenic_btn.anchor_bottom = 1.0
	_stroll_exit_scenic_btn.offset_left = -132.0
	_stroll_exit_scenic_btn.offset_right = -24.0
	_stroll_exit_scenic_btn.offset_top = -54.0
	_stroll_exit_scenic_btn.offset_bottom = -18.0
	_stroll_exit_scenic_btn.add_theme_font_size_override("font_size", 14)
	_stroll_exit_scenic_btn.add_theme_stylebox_override("normal", _pill_style(Color(0.14, 0.11, 0.09, 0.90), Color("#ffe49e")))
	_stroll_exit_scenic_btn.add_theme_stylebox_override("hover", _pill_style(Color(0.24, 0.19, 0.14, 0.96), Color("#ffe49e")))
	_stroll_exit_scenic_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	_stroll_exit_scenic_btn.pressed.connect(func() -> void: _toggle_stroll_scenic_mode(false))
	stage.add_child(_stroll_exit_scenic_btn)

	# Bottom Song-paper scroll cleanly beneath both actors
	_bubble_box = _StrollComicBubble.new()
	_bubble_box.name = "StrollSpeechBubble"
	_bubble_box.anchor_left = 0.0
	_bubble_box.anchor_right = 1.0
	_bubble_box.anchor_top = 1.0
	_bubble_box.anchor_bottom = 1.0
	_bubble_box.offset_left = 52.0
	_bubble_box.offset_right = -52.0
	_bubble_box.offset_top = -(dock_h + 12.0)
	_bubble_box.offset_bottom = -12.0
	stage.add_child(_bubble_box)

	for hud_c: Control in [plaque, util_row, switch_bar, prop_btn, scenic_toggle_btn, _bubble_box]:
		if is_instance_valid(hud_c):
			_stroll_hud_nodes.append(hud_c)

	var bm := MarginContainer.new()
	bm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bm.mouse_filter = Control.MOUSE_FILTER_PASS
	bm.add_theme_constant_override("margin_left", 26)
	bm.add_theme_constant_override("margin_right", 26)
	bm.add_theme_constant_override("margin_top", 24)
	bm.add_theme_constant_override("margin_bottom", 12)
	_bubble_box.add_child(bm)

	var bv := VBoxContainer.new()
	_scroll_vbox = bv
	bv.add_theme_constant_override("separation", 5)
	bm.add_child(bv)

	var top_r := HBoxContainer.new()
	top_r.add_theme_constant_override("separation", 8)
	bv.add_child(top_r)
	_stroll_avatar_frame = PanelContainer.new()
	_stroll_avatar_frame.name = "StrollSpeakerAvatarFrame"
	_stroll_avatar_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var av_st := _pill_style(Color("#faf2e2"), GOLD)
	av_st.set_border_width_all(1)
	av_st.set_corner_radius_all(6)
	av_st.set_content_margin_all(2)
	_stroll_avatar_frame.add_theme_stylebox_override("panel", av_st)
	_stroll_avatar_rect = TextureRect.new()
	_stroll_avatar_rect.name = "StrollDialogueSpeakerAvatar"
	_stroll_avatar_rect.custom_minimum_size = Vector2(34, 34)
	_stroll_avatar_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_stroll_avatar_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_stroll_avatar_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stroll_avatar_frame.add_child(_stroll_avatar_rect)
	top_r.add_child(_stroll_avatar_frame)
	_speaker_lbl = Label.new()
	var qid_now := str(_enc.get("quest_id", ""))
	_q_prefix = ""
	if not qid_now.is_empty():
		_q_prefix = "【支线 · %s（第 %d/3 步）】" % [_quest_title_for(qid_now), int(_enc.get("quest_stage", 1))]
	_place_text = str(_enc.get("place", "蜀山"))
	_speaker_lbl.text = "%s%s  ·  %s" % [_q_prefix, str(_enc.get("speaker", "山门故知")), _place_text]
	_speaker_lbl.add_theme_font_size_override("font_size", 17)
	_speaker_lbl.add_theme_color_override("font_color", CRIMSON)
	_speaker_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_speaker_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_r.add_child(_speaker_lbl)

	_stroll_mood_pill = PanelContainer.new()
	_stroll_mood_pill.name = "StrollSpeakerMoodPill"
	_stroll_mood_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_stroll_mood_pill.add_theme_stylebox_override("panel", _pill_style(Color("#e6f2ec"), JADE))
	_stroll_mood_lbl = Label.new()
	_stroll_mood_lbl.name = "StrollSpeakerMoodLabel"
	_stroll_mood_lbl.text = "微笑"
	_stroll_mood_lbl.add_theme_font_size_override("font_size", 13)
	_stroll_mood_lbl.add_theme_color_override("font_color", JADE)
	_stroll_mood_pill.add_child(_stroll_mood_lbl)
	top_r.add_child(_stroll_mood_pill)

	var e_now := BuildSystem.get_stat(state, "energy", _free)
	var s_now := BuildSystem.get_stat(state, "silver", _free)
	var e_tag := Label.new()
	e_tag.text = "精力 %d (-%d) · 钱文 %d" % [e_now, ENERGY_COST, s_now]
	e_tag.add_theme_font_size_override("font_size", 15)
	e_tag.add_theme_color_override("font_color", JADE if e_now >= ENERGY_COST else CRIMSON)
	top_r.add_child(e_tag)

	var text_scroll := ScrollContainer.new()
	text_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	text_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	bv.add_child(text_scroll)

	_bubble_lbl = Label.new()
	_bubble_lbl.name = "StrollSpeechText"
	_bubble_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble_lbl.add_theme_font_size_override("font_size", 18)
	_bubble_lbl.add_theme_color_override("font_color", INK)
	_bubble_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bubble_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_scroll.add_child(_bubble_lbl)

	_choices_row = HBoxContainer.new()
	_choices_row.name = "StrollChoicesRow"
	_choices_row.custom_minimum_size.y = 52 if has_three else 44
	_choices_row.add_theme_constant_override("separation", 10 if has_three else 12)
	bv.add_child(_choices_row)

	var b_foot := HBoxContainer.new()
	_foot_row = b_foot
	b_foot.alignment = BoxContainer.ALIGNMENT_END
	b_foot.add_theme_constant_override("separation", 10)
	bv.add_child(b_foot)
	_replay_voice_btn = Button.new()
	_replay_voice_btn.name = "StrollReplayVoiceBtn"
	_replay_voice_btn.text = "重听对白"
	_replay_voice_btn.custom_minimum_size = Vector2(96, 30)
	_replay_voice_btn.add_theme_font_size_override("font_size", 14)
	_replay_voice_btn.add_theme_stylebox_override("normal", _pill_style(Color("#25372f"), GOLD))
	_replay_voice_btn.add_theme_stylebox_override("hover", _pill_style(JADE, Color("#ffe29a")))
	_replay_voice_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	_replay_voice_btn.visible = false
	_replay_voice_btn.pressed.connect(func() -> void:
		if is_instance_valid(_bubble_lbl):
			WuxiaVoiceStreamer.play_for_text(self, _bubble_lbl.text)
	)
	b_foot.add_child(_replay_voice_btn)

	_next_beat_btn = Button.new()
	_next_beat_btn.name = "StrollNextBeatButton"
	_next_beat_btn.custom_minimum_size = Vector2(146, 30)
	_next_beat_btn.add_theme_font_size_override("font_size", 14)
	_next_beat_btn.add_theme_stylebox_override("normal", _pill_style(Color("#4c3219"), GOLD))
	_next_beat_btn.add_theme_stylebox_override("hover", _pill_style(Color("#664422"), Color("#ffe29a")))
	_next_beat_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	_next_beat_btn.pressed.connect(func() -> void: _advance_beat())
	b_foot.add_child(_next_beat_btn)

	_close_btn = Button.new()
	_close_btn.name = "StrollCloseButton"
	_close_btn.text = "暂且告退 [Esc]"
	_close_btn.custom_minimum_size = Vector2(148, 30)
	_close_btn.add_theme_font_size_override("font_size", 15)
	_close_btn.add_theme_stylebox_override("normal", _pill_style(Color("#ebe0c8"), Color("#8e754f")))
	_close_btn.add_theme_stylebox_override("hover", _pill_style(Color("#f7eed8"), GOLD))
	_close_btn.add_theme_color_override("font_color", INK)
	_close_btn.pressed.connect(func() -> void:
		WuxiaVoiceStreamer.stop_on(self)
		closed.emit()
	)
	b_foot.add_child(_close_btn)

	_bubble_box.bubble_clicked.connect(func() -> void:
		if _choice_resolved:
			return
		if not _tw_done:
			_tw_done = true
			if is_instance_valid(_bubble_lbl):
				_bubble_lbl.visible_characters = -1
		elif _beats.size() > 1:
			_advance_beat()
	)

	_enter_t = 1.0 if DisplayServer.get_name() == "headless" else 0.0
	_apply_beat(0, false)

	for i: int in choices.size():
		var ch := choices[i] as Dictionary
		var need_silver := int(ch.get("silver_cost", 0))
		var cant_afford := (need_silver > 0 and s_now < need_silver)
		var chk := evaluate_choice_check(ch, state, _free)
		var chk_has := bool(chk.get("has_check", false))
		var chk_ok := bool(chk.get("passed", true))
		var badge_t := str(chk.get("badge_text", ""))
		var hover_meta := XiakeCharacterActor.infer_choice_hover(ch)
		var cb := Button.new()
		cb.name = "StrollChoiceBtn_%d" % i
		var raw_lbl := str(ch.get("label", "上前搭话"))
		if chk_has and not badge_t.is_empty():
			cb.text = "%s\n%s%s" % [badge_t, raw_lbl, ("（钱文不足）" if cant_afford else "")]
		else:
			cb.text = raw_lbl + ("（钱文不足）" if cant_afford else "")
		cb.disabled = (e_now < ENERGY_COST) or cant_afford or (chk_has and not chk_ok)
		cb.set_meta("skill_check_has", chk_has)
		cb.set_meta("skill_check_passed", chk_ok)
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cb.add_theme_font_size_override("font_size", 14 if has_three else 16)
		if chk_has:
			if chk_ok:
				cb.add_theme_stylebox_override("normal", _pill_style(Color("#78521a"), Color("#ffe082")))
				cb.add_theme_stylebox_override("hover", _pill_style(Color("#916420"), Color("#fff0a8")))
				cb.add_theme_color_override("font_color", Color("#fff8e4"))
			else:
				cb.add_theme_stylebox_override("normal", _pill_style(Color("#322d27"), Color("#786d5c")))
				cb.add_theme_stylebox_override("disabled", _pill_style(Color("#322d27"), Color("#786d5c")))
				cb.add_theme_color_override("font_disabled_color", Color("#c7bca8"))
		else:
			cb.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD))
			cb.add_theme_stylebox_override("hover", _pill_style(JADE.lightened(0.1), Color("#ffd87a")))
			cb.add_theme_color_override("font_color", Color("#fff8e4"))
		var h_expr := str(hover_meta.get("hero_expr", "happy"))
		var h_emote := str(hover_meta.get("hero_emote", "none"))
		if chk_has and chk_ok:
			h_expr = "proud"
			h_emote = "qi"
		cb.mouse_entered.connect(func() -> void:
			if not _choice_resolved and is_instance_valid(_left_actor):
				_left_actor.set_speaking(true)
				_left_actor.set_expression(h_expr, h_emote, true)
		)
		cb.mouse_exited.connect(func() -> void:
			if not _choice_resolved and is_instance_valid(_left_actor):
				_left_actor.set_expression(_open_hero_expr, _open_hero_emote, false)
		)
		cb.pressed.connect(_on_choice_pressed.bind(i))
		_choices_row.add_child(cb)


func _on_choice_pressed(choice_idx: int) -> void:
	WuxiaVoiceStreamer.stop_on(self)
	WuxiaUiSfx.play(self, "seal_stamp", -6.0)
	_choice_resolved = true
	var st := _current_state()
	var res := apply_choice(_enc, choice_idx, st, _free)
	var choices: Array = _enc.get("choices", []) as Array
	var ch: Dictionary = (choices[clampi(choice_idx, 0, maxi(0, choices.size() - 1))] as Dictionary) if not choices.is_empty() else {}
	var out_emos := XiakeCharacterActor.infer_choice_outcome(_enc, ch, res)
	var skill_ok := bool(res.get("skill_check_passed", false))
	if skill_ok:
		WuxiaUiSfx.play_for_emote(self, "qi", -6.0)
	if is_instance_valid(_left_actor):
		_left_actor.set_speaking(true)
		_left_actor.trigger_burst("proud" if skill_ok else str(out_emos.get("hero_expr", "happy")), "qi" if skill_ok else str(out_emos.get("hero_emote", "sparkle")))
	if is_instance_valid(_right_actor):
		_right_actor.set_speaking(true)
		_right_actor.trigger_burst("surprised" if skill_ok else str(out_emos.get("npc_expr", "happy")), "sparkle" if skill_ok else str(out_emos.get("npc_emote", "sparkle")))
	_update_stroll_speaker_avatar(str(_enc.get("companion", "tinglan")), "surprised" if skill_ok else str(out_emos.get("npc_expr", "happy")))
	_resolved_text = str(res.get("message", ""))
	_resolved_deltas = (res.get("deltas", []) as Array).duplicate()
	if is_instance_valid(_choices_row):
		_choices_row.visible = false
	if is_instance_valid(_next_beat_btn):
		_next_beat_btn.visible = false
	if is_instance_valid(_replay_voice_btn):
		_replay_voice_btn.visible = false
	if is_instance_valid(_bubble_box):
		_bubble_box.set_tail_side("right")
	if is_instance_valid(_bubble_lbl):
		var delta_str := "  |  ".join(_resolved_deltas)
		var bond_tag := "\n★ 已习得同门专属连携合击强化！" if bool(res.get("bond_unlocked", false)) else ""
		var check_tag := "\n★ 凭自身修为技艺圆满通过检定，额外获益！" if skill_ok else ""
		var nav_hint := "（可点右上切换另一处城中偶遇，或收下见闻返回）" if not str(_enc.get("city_id", "")).is_empty() else "（可点右上蜀山五景「换处再逛」，或收下见闻返回）"
		_bubble_lbl.text = "%s\n\n◆ %s%s%s\n%s" % [_resolved_text, delta_str, bond_tag, check_tag, nav_hint]
		_bubble_lbl.visible_characters = -1
		_tw_done = true
	if is_instance_valid(_close_btn):
		_close_btn.text = "收下见闻，继续游历"
		_close_btn.custom_minimum_size = Vector2(180, 32)
		_close_btn.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD))
		_close_btn.add_theme_color_override("font_color", Color("#fff8e4"))

	var granted: Dictionary = res.get("granted_equip", {}) as Dictionary
	if not granted.is_empty() and is_instance_valid(_scroll_vbox):
		WuxiaUiSfx.play(self, "style_awaken", -4.0)
		var r_card := PanelContainer.new()
		r_card.name = "RelicRewardBanner"
		r_card.add_theme_stylebox_override("panel", _pill_style(Color("#361d14"), Color("#ffd87a")))
		_scroll_vbox.add_child(r_card)
		if is_instance_valid(_foot_row):
			_scroll_vbox.move_child(r_card, _foot_row.get_index())

		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 12)
		r_card.add_child(rh)

		var r_vb := VBoxContainer.new()
		r_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r_vb.add_theme_constant_override("separation", 2)
		rh.add_child(r_vb)

		var set_n := str(granted.get("set_name", ""))
		var rt_lbl := Label.new()
		rt_lbl.text = "★ 偶遇得宝 · [%s] %s%s" % [
			str(granted.get("rarity_label", "名器")),
			str(granted.get("name", "")),
			("（%s套）" % set_n) if not set_n.is_empty() else ""
		]
		rt_lbl.add_theme_font_size_override("font_size", 17)
		rt_lbl.add_theme_color_override("font_color", Color("#ffe79b"))
		r_vb.add_child(rt_lbl)

		var re_lbl := Label.new()
		re_lbl.text = str(granted.get("effect_desc", ""))
		re_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		re_lbl.add_theme_font_size_override("font_size", 14)
		re_lbl.add_theme_color_override("font_color", Color("#f8eccf"))
		r_vb.add_child(re_lbl)

		var g_slot := str(granted.get("slot", "sword"))
		var g_id := str(granted.get("id", ""))
		var eq_btn := Button.new()
		eq_btn.name = "QuickEquipRelicButton"
		eq_btn.text = "★ 立即装备"
		eq_btn.custom_minimum_size = Vector2(128, 40)
		eq_btn.add_theme_font_size_override("font_size", 15)
		eq_btn.add_theme_stylebox_override("normal", _pill_style(Color("#24594a"), Color("#ffe082")))
		eq_btn.add_theme_stylebox_override("hover", _pill_style(Color("#2f705d"), Color("#fff2b3")))
		eq_btn.add_theme_color_override("font_color", Color("#fff9e6"))
		eq_btn.pressed.connect(func() -> void:
			var flags_eq := _flags_of(st, _free)
			var er := {}
			match g_slot:
				"sword":
					er = BuildSystem.equip_sword(flags_eq, st, g_id, _free)
				"armor":
					er = BuildSystem.equip_armor(flags_eq, st, g_id, _free)
				_:
					er = BuildSystem.equip_charm(flags_eq, st, g_id, _free)
			WuxiaUiSfx.play(self, "seal_stamp", -5.0)
			if bool(er.get("ok", false)):
				eq_btn.text = "★ 已装备入阵"
				eq_btn.disabled = true
				encounter_finished.emit("quick_equip_" + g_id, {"ok": true, "message": str(er.get("message", "")), "deltas": []})
		)
		rh.add_child(eq_btn)
	for sc: Dictionary in STROLL_SCENES:
		var sid := str(sc["id"])
		var sb := find_child("SceneSwitchBtn_" + sid, true, false) as Button
		if sb != null:
			var rem := count_pending_in_scene(sid, st, _free)
			sb.text = "%s%s" % [str(sc["name"]), ("(%d)" % rem) if rem > 0 else ""]
	for c_enc2: Dictionary in CITY_SERENDIPITY_ENCOUNTERS:
		var ceid2 := str(c_enc2["id"])
		var cb2 := find_child("CityStorySwitchBtn_" + ceid2, true, false) as Button
		if cb2 != null:
			var cdone2 := bool(_flags_of(st, _free).get(str(c_enc2.get("flag", "")), false))
			cb2.text = "%s%s" % [str(c_enc2.get("place", "")).replace("成都 · ", "").replace("杭州 · ", ""), (" [已得]" if cdone2 else " ★")]
	for hid_u: String in ["chuxi", "hongying"]:
		var hb2 := find_child("CityHeroineSwitchBtn_" + hid_u, true, false) as Button
		if hb2 != null:
			var hp2 := heroine_progress(hid_u, st, _free)
			var h_next2 := hp2.get("next_enc", {}) as Dictionary
			var h_name2 := "林楚汐" if hid_u == "chuxi" else "祝红缨"
			hb2.text = ("★ %s · 终局重温" % h_name2) if bool(hp2.get("truth_revealed", false)) else ("★ %s · 第%d/%d幕" % [h_name2, mini(int(hp2.get("total", 4)), int(hp2.get("completed", 0)) + 1), int(hp2.get("total", 4))])
	encounter_finished.emit(str(_enc.get("id", "")), res)


func _process(delta: float) -> void:
	if _enter_t < 1.0:
		_enter_t = minf(1.0, _enter_t + delta * 4.2)
		var s := sin(_enter_t * PI) * 14.0
		if is_instance_valid(_left_actor):
			_left_actor.offset_top = 84.0 + (1.0 - _enter_t) * 28.0 - s * 0.4
		if is_instance_valid(_right_actor):
			_right_actor.offset_top = 84.0 + (1.0 - _enter_t) * 28.0 - s * 0.4
	if is_instance_valid(_left_actor):
		_left_actor.set_talking(not _tw_done and not _choice_resolved and _active_beat_side == "left")
	if is_instance_valid(_right_actor):
		_right_actor.set_talking(not _tw_done and not _choice_resolved and _active_beat_side == "right")
	if _tw_done or not is_instance_valid(_bubble_lbl):
		return
	var total := _bubble_lbl.text.length()
	_tw_elapsed += delta
	var vis := mini(total, int(floor(_tw_elapsed * 42.0)))
	if vis != _tw_last:
		_tw_last = vis
		_bubble_lbl.visible_characters = vis
		if vis > 0 and vis % 4 == 0:
			WuxiaUiSfx.play(self, "type_tick", -17.0, 0.08)
	if vis >= total:
		_tw_done = true
		_bubble_lbl.visible_characters = -1


func _toggle_stroll_scenic_mode(enable: bool) -> void:
	_stroll_scenic_mode = enable
	WuxiaUiSfx.play(self, "page_turn", -6.0)
	for hc: Control in _stroll_hud_nodes:
		if is_instance_valid(hc):
			hc.visible = not enable
	if is_instance_valid(_stroll_exit_scenic_btn):
		_stroll_exit_scenic_btn.visible = enable


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		accept_event()
		if _stroll_scenic_mode:
			_toggle_stroll_scenic_mode(false)
		else:
			WuxiaVoiceStreamer.stop_on(self)
			closed.emit()


static func build_dialogue_beats(enc: Dictionary, state: Dictionary, free_practice: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var raw_beats: Variant = enc.get("beats", [])
	if raw_beats is Array and not (raw_beats as Array).is_empty():
		for b: Variant in (raw_beats as Array):
			if b is Dictionary:
				out.append((b as Dictionary).duplicate(true))
		if not out.is_empty():
			return out

	var open_emos := XiakeCharacterActor.infer_stroll_opening(enc, state, free_practice)
	var sp_name := str(enc.get("speaker", "山门故知"))
	var line_txt := str(enc.get("line", ""))
	out.append({
		"side": "right",
		"speaker": sp_name,
		"text": line_txt,
		"hero_expr": str(open_emos.get("hero_expr", "happy")),
		"hero_emote": str(open_emos.get("hero_emote", "none")),
		"npc_expr": str(open_emos.get("npc_expr", "happy")),
		"npc_emote": str(open_emos.get("npc_emote", "none")),
	})

	var npc_e := str(open_emos.get("npc_expr", "happy"))
	var hero_reply := "江砚秋颔首一笑：「既有这番机缘，咱们正可趁势详加应对！」"
	var reply_expr := "serious"
	var reply_emote := "sparkle"
	if npc_e == "shy":
		hero_reply = "江砚秋耳根微微一热：「多谢照应……有你在旁，确实安心不少。」"
		reply_expr = "shy"
		reply_emote = "heart"
	elif npc_e == "angry":
		hero_reply = "江砚秋按住剑柄：「此事竟如此古怪，让我先思量该如何处置！」"
		reply_expr = "angry"
		reply_emote = "exclaim"
	elif npc_e == "surprised":
		hero_reply = "江砚秋眼神一凝：「果真有此事？且让我细看清前因后果！」"
		reply_expr = "surprised"
		reply_emote = "question"
	elif bool(enc.get("bond_tier", false)):
		hero_reply = "江砚秋郑重拱手：「你我同门并肩至此，今日便再进一步！」"
		reply_expr = "proud"
		reply_emote = "qi"
	out.append({
		"side": "left",
		"speaker": "江砚秋",
		"text": hero_reply,
		"hero_expr": reply_expr,
		"hero_emote": reply_emote,
		"npc_expr": npc_e,
		"npc_emote": "none",
	})
	return out


func _update_stroll_speaker_avatar(cid: String, expr_id: String) -> void:
	var norm_id := XiakeCharacterActor.normalize_char_id(cid)
	var btex := XiakeCharacterActor.get_bust_expression_texture(norm_id, expr_id)
	if is_instance_valid(_stroll_avatar_rect) and is_instance_valid(_stroll_avatar_frame):
		_stroll_avatar_rect.texture = btex
		_stroll_avatar_frame.visible = (btex != null)
	if is_instance_valid(_stroll_mood_pill) and is_instance_valid(_stroll_mood_lbl):
		var e := expr_id.strip_edges().to_lower()
		var mk := "fierce" if e in ["serious", "angry", "determined", "fierce"] else ("worried" if e in ["sweat", "tired", "shy", "surprised", "surprise", "question", "sad", "worried"] else "smile")
		var m_lbl := "正色" if mk == "fierce" else ("微惊" if mk == "worried" else "微笑")
		var m_bg := Color("#f9e8e3") if mk == "fierce" else (Color("#f8f0df") if mk == "worried" else Color("#e6f2ec"))
		var m_col := CRIMSON if mk == "fierce" else (Color("#825517") if mk == "worried" else JADE)
		var st := _pill_style(m_bg, m_col)
		st.set_border_width_all(1)
		st.set_corner_radius_all(6)
		st.set_content_margin_all(3)
		st.content_margin_left = 7
		st.content_margin_right = 7
		_stroll_mood_pill.add_theme_stylebox_override("panel", st)
		_stroll_mood_lbl.text = m_lbl
		_stroll_mood_lbl.add_theme_color_override("font_color", m_col)
		_stroll_mood_pill.visible = (btex != null)


func _apply_beat(idx: int, play_sfx: bool) -> void:
	if _beats.is_empty():
		return
	_beat_idx = clampi(idx, 0, _beats.size() - 1)
	var b: Dictionary = _beats[_beat_idx]
	_active_beat_side = str(b.get("side", "right"))
	var h_expr := str(b.get("hero_expr", "happy"))
	var h_em := str(b.get("hero_emote", "none"))
	var n_expr := str(b.get("npc_expr", "happy"))
	var n_em := str(b.get("npc_emote", "none"))
	_open_hero_expr = h_expr
	_open_hero_emote = h_em

	if is_instance_valid(_left_actor):
		_left_actor.set_speaking(_active_beat_side == "left")
		_left_actor.set_expression(h_expr, h_em, play_sfx or _beat_idx > 0, false)
	if is_instance_valid(_right_actor):
		_right_actor.set_speaking(_active_beat_side == "right")
		_right_actor.set_expression(n_expr, n_em, play_sfx or _beat_idx > 0, false)
	if is_instance_valid(_bubble_box):
		_bubble_box.set_tail_side(_active_beat_side)
	if is_instance_valid(_speaker_lbl):
		var sp_txt := str(b.get("speaker", str(_enc.get("speaker", "山门故知"))))
		_speaker_lbl.text = "%s%s  ·  %s" % [_q_prefix, sp_txt, _place_text]
	var sp_cid := "jiang" if _active_beat_side == "left" else str(_enc.get("companion", "tinglan"))
	_update_stroll_speaker_avatar(sp_cid, h_expr if _active_beat_side == "left" else n_expr)
	if is_instance_valid(_bubble_lbl):
		_bubble_lbl.text = str(b.get("text", str(_enc.get("line", ""))))
		_tw_elapsed = 0.0
		_tw_last = -1
		_tw_done = (DisplayServer.get_name() == "headless")
		_bubble_lbl.visible_characters = -1 if _tw_done else 0
	if is_instance_valid(_next_beat_btn):
		if _beats.size() <= 1:
			_next_beat_btn.visible = false
		else:
			_next_beat_btn.visible = true
			if _beat_idx < _beats.size() - 1:
				_next_beat_btn.text = "下句对白 (%d/%d) ▶" % [_beat_idx + 1, _beats.size()]
			else:
				_next_beat_btn.text = "重看首句 (%d/%d)" % [_beat_idx + 1, _beats.size()]
	var voice_txt := _bubble_lbl.text if is_instance_valid(_bubble_lbl) else str(b.get("text", str(_enc.get("line", ""))))
	var has_voice := WuxiaVoiceStreamer.has_voice_for_text(voice_txt)
	if is_instance_valid(_replay_voice_btn):
		_replay_voice_btn.visible = has_voice
		if not has_voice and OS.has_feature("web") and not WuxiaVoiceStreamer.is_manifest_loaded():
			var self_ref: WeakRef = weakref(self)
			var cap_bidx := _beat_idx
			var cap_vtxt := voice_txt
			WuxiaVoiceStreamer.notify_when_manifest_ready(func() -> void:
				var inst := self_ref.get_ref() as XiakeStrollEncounters
				if inst == null or not is_instance_valid(inst) or not inst.is_inside_tree() or not inst.visible:
					return
				if inst._choice_resolved or inst._beat_idx != cap_bidx or not is_instance_valid(inst._replay_voice_btn):
					return
				inst._replay_voice_btn.visible = WuxiaVoiceStreamer.has_voice_for_text(cap_vtxt)
			)
	var voiced_now := WuxiaVoiceStreamer.play_for_text(self, voice_txt)
	if play_sfx and not voiced_now:
		var sfx_em := h_em if _active_beat_side == "left" else n_em
		if sfx_em.is_empty() or sfx_em == "none":
			sfx_em = n_em if not n_em.is_empty() and n_em != "none" else h_em
		WuxiaUiSfx.play_for_emote(self, sfx_em, -8.5)


func _advance_beat() -> void:
	if _beats.size() <= 1:
		return
	var nxt := (_beat_idx + 1) % _beats.size()
	_apply_beat(nxt, true)


class _StrollComicBubble extends Control:
	signal bubble_clicked
	var tail_side: String = "right"

	func set_tail_side(p_side: String) -> void:
		tail_side = "left" if p_side == "left" else "right"
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			bubble_clicked.emit()
			accept_event()

	func _draw() -> void:
		var w := size.x
		var top_y := 16.0
		var body_h := size.y - top_y - 4.0
		if w < 60.0 or body_h < 40.0:
			return
		# Subtle drop shadow under bottom Song-paper scroll
		var sh_st := StyleBoxFlat.new()
		sh_st.bg_color = Color(0.06, 0.05, 0.04, 0.30)
		sh_st.set_corner_radius_all(10)
		draw_style_box(sh_st, Rect2(8.0, top_y + 4.0, w - 12.0, body_h))
		# Main Xuan-paper bottom scroll card + gold inner hairline
		var body := Rect2(8.0, top_y, w - 16.0, body_h)
		var card_st := StyleBoxFlat.new()
		card_st.bg_color = Color("#f7efe0")
		card_st.border_color = Color("#2a221b")
		card_st.set_border_width_all(2)
		card_st.set_corner_radius_all(10)
		draw_style_box(card_st, body)
		draw_rect(Rect2(13.0, top_y + 5.0, w - 26.0, body_h - 10.0), Color(0.78, 0.60, 0.28, 0.40), false, 1.0)
		# Dark wood scroll-rod endcaps
		draw_rect(Rect2(1.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#4a321d"))
		draw_rect(Rect2(1.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#d7b56d"), false, 1.2)
		draw_rect(Rect2(w - 10.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#4a321d"))
		draw_rect(Rect2(w - 10.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#d7b56d"), false, 1.2)
		# Upward-pointing pointer on top edge pointing toward active speaker above
		var tx := w * (0.30 if tail_side == "left" else 0.70)
		var poly := PackedVector2Array([
			Vector2(tx - 15.0, top_y + 2.0),
			Vector2(tx + 15.0, top_y + 2.0),
			Vector2(tx, 2.0),
		])
		draw_colored_polygon(poly, Color("#f7efe0"))
		draw_line(poly[0], poly[2], Color("#2a221b"), 2.2, true)
		draw_line(poly[1], poly[2], Color("#2a221b"), 2.2, true)


class _StrollAmbientParticles extends Control:
	var scene_id: String = "stroll_corridor"
	var tod_id: String = "morning"
	var _t: float = 0.0
	var _pts: Array[Dictionary] = []

	func configure(p_scene_id: String, p_tod_id: String) -> void:
		scene_id = p_scene_id
		tod_id = p_tod_id
		_pts.clear()
		var rng := RandomNumberGenerator.new()
		rng.seed = (p_scene_id + "|" + p_tod_id).hash()
		var cnt := 28 if scene_id == "stroll_corridor" else 22
		for i: int in cnt:
			_pts.append({
				"x": rng.randf(),
				"y": rng.randf(),
				"spd": rng.randf_range(0.04, 0.14),
				"sz": rng.randf_range(0.75, 1.35),
				"ph": rng.randf_range(0.0, TAU),
				"row": i,
			})

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 60.0 or h < 60.0 or _pts.is_empty():
			return
		match scene_id:
			"stroll_corridor":
				# Gentle silver rain streaks & subtle splash rings near corridor stones
				for p: Dictionary in _pts:
					var sp := float(p["spd"]) * 3.8
					var py := fmod(float(p["y"]) + _t * sp, 1.0) * h
					var px := fmod(float(p["x"]) + _t * sp * 0.14 + 1.0, 1.0) * w
					var len_y := 18.0 * float(p["sz"])
					draw_line(Vector2(px, py), Vector2(px - len_y * 0.22, py + len_y), Color(0.84, 0.90, 0.96, 0.34), 1.3, true)
					if int(p["row"]) % 5 == 0:
						var rph := fmod(_t * 0.9 + float(p["ph"]), 1.0)
						var rx := float(p["x"]) * w
						var ry := h * (0.72 + fmod(float(p["y"]), 0.22))
						draw_arc(Vector2(rx, ry), 4.0 + rph * 14.0, 0.0, TAU, 16, Color(0.85, 0.92, 0.98, (1.0 - rph) * 0.24), 1.2)
			"stroll_pine_cliff":
				# Slow mountain cloud wisps + falling pine needles
				for p: Dictionary in _pts:
					if int(p["row"]) % 3 == 0:
						var mx := fmod(float(p["x"]) + _t * float(p["spd"]) * 0.18, 1.3) * w - w * 0.15
						var my := h * (0.34 + float(p["y"]) * 0.45)
						draw_circle(Vector2(mx, my), 64.0 * float(p["sz"]), Color(0.95, 0.97, 0.96, 0.055))
					else:
						var ny := fmod(float(p["y"]) + _t * float(p["spd"]) * 0.55, 1.0) * h
						var nx := fmod(float(p["x"]) + sin(_t * 0.9 + float(p["ph"])) * 0.04 + 1.0, 1.0) * w
						var ang := _t * 1.4 + float(p["ph"])
						var dir := Vector2(cos(ang), sin(ang)) * 7.5 * float(p["sz"])
						draw_line(Vector2(nx, ny) - dir, Vector2(nx, ny) + dir, Color(0.24, 0.46, 0.32, 0.48), 1.6, true)
			"stroll_herb_valley":
				# Drifting pale petals + warm firefly specks
				var night_boost := 1.45 if (tod_id == "dusk" or tod_id == "night") else 0.9
				for p: Dictionary in _pts:
					var fy := fmod(float(p["y"]) + _t * float(p["spd"]) * 0.32, 1.0) * h
					var fx := fmod(float(p["x"]) + sin(_t * 1.1 + float(p["ph"])) * 0.03 + 1.0, 1.0) * w
					if int(p["row"]) % 2 == 0:
						var ang := _t * 1.8 + float(p["ph"])
						draw_set_transform(Vector2(fx, fy), ang, Vector2(1.0, 0.55))
						draw_circle(Vector2.ZERO, 4.4 * float(p["sz"]), Color(0.97, 0.85, 0.86, 0.62))
						draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
					else:
						var glow := clampf((0.45 + 0.55 * sin(_t * 3.0 + float(p["ph"]))) * night_boost, 0.15, 0.92)
						draw_circle(Vector2(fx, h - fy), 4.6 * float(p["sz"]), Color(0.84, 0.98, 0.54, glow * 0.24))
						draw_circle(Vector2(fx, h - fy), 2.1 * float(p["sz"]), Color(0.96, 1.0, 0.72, glow))
			"stroll_bamboo_pavilion":
				# Ink-jade bamboo leaves gliding across pavilion
				for p: Dictionary in _pts:
					var by := fmod(float(p["y"]) + _t * float(p["spd"]) * 0.45, 1.0) * h
					var bx := fmod(float(p["x"]) + _t * float(p["spd"]) * 0.25 + sin(_t * 1.3 + float(p["ph"])) * 0.03, 1.0) * w
					var ang := sin(_t * 1.8 + float(p["ph"])) * 0.65 + 0.35
					draw_set_transform(Vector2(bx, by), ang, Vector2(1.6, 0.42))
					draw_circle(Vector2.ZERO, 5.2 * float(p["sz"]), Color(0.24, 0.44, 0.30, 0.52))
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_:
				# stroll_market_street: warm floating golden lantern dust & light tea vapor
				var dusk_gain := 1.4 if (tod_id == "dusk" or tod_id == "night") else 0.85
				for p: Dictionary in _pts:
					var cy := fmod(float(p["y"]) - _t * float(p["spd"]) * 0.28 + 2.0, 1.0) * h
					var cx := fmod(float(p["x"]) + sin(_t * 0.8 + float(p["ph"])) * 0.02 + 1.0, 1.0) * w
					var a := clampf((0.35 + 0.45 * sin(_t * 2.2 + float(p["ph"]))) * dusk_gain, 0.12, 0.85)
					draw_circle(Vector2(cx, cy), 4.8 * float(p["sz"]), Color(0.98, 0.78, 0.38, a * 0.22))
					draw_circle(Vector2(cx, cy), 2.0 * float(p["sz"]), Color(1.0, 0.90, 0.56, a * 0.78))


static func _weather_for_stroll(loc_id: String, tod_id: String) -> String:
	var sid := loc_id.strip_edges().to_lower()
	if "corridor" in sid or "hangzhou" in sid or "westlake" in sid:
		return "rain"
	if "market" in sid or "chengdu" in sid or tod_id == "dusk":
		return "maple"
	if tod_id == "night":
		return "frost"
	return ""


static func weather_tod_whisper(scene_id: String, tod_id: String, weather_id: String, _companion_id: String = "") -> String:
	var sid := scene_id.strip_edges().to_lower()
	if tod_id == "night" and (weather_id == "frost" or "cliff" in sid or "pine" in sid):
		return "夜深霜寒，吐气成雾"
	if "corridor" in sid or "tingyu" in sid:
		return "夜灯映袖，檐雨轻落" if tod_id in ["dusk", "night"] else "雨打青阶，檐灯映袖"
	if "pine" in sid or "cliff" in sid or "back_mountain" in sid:
		return "暮色沉崖，剑影拉长" if tod_id == "dusk" else "松涛云涌，山岚轻拂"
	if "bamboo" in sid:
		return "竹影摇风，绿叶拂阶"
	if "herb" in sid:
		return "晨露沾衣，药香浮动" if tod_id == "morning" else "药鼎清烟，草色入暮"
	if "hangzhou" in sid or "westlake" in sid:
		return "湖烟拂柳，水色微凉"
	if "market" in sid or "chengdu" in sid:
		return "华灯初暖，茶香渐浓" if tod_id in ["dusk", "night"] else "长街热闹，茶气微升"
	return "山风入袖，境随心静"


static func scene_prop_spec(scene_id: String, tod_id: String) -> Dictionary:
	var sid := scene_id.strip_edges().to_lower()
	if "corridor" in sid or "tingyu" in sid:
		return {
			"label": "檐下青灯",
			"sfx_emote": "music",
			"actor_expr": "shy" if tod_id in ["dusk", "night"] else "happy",
			"actor_emote": "sparkle",
			"vfx_kind": "lantern",
			"reaction_line": "「灯穗随雨风轻轻一晃，暖意正透到肩头。」",
		}
	if "pine" in sid or "cliff" in sid or "back_mountain" in sid:
		return {
			"label": "古碑剑纹",
			"sfx_emote": "qi",
			"actor_expr": "serious",
			"actor_emote": "qi",
			"vfx_kind": "stele",
			"reaction_line": "「古碑旧刻微振，前辈留下的松风剑意尚在。」",
		}
	if "bamboo" in sid:
		return {
			"label": "竹檐风铃",
			"sfx_emote": "music",
			"actor_expr": "happy",
			"actor_emote": "music",
			"vfx_kind": "bamboo",
			"reaction_line": "「风铃清响，惊起几片青竹叶轻轻飘落。」",
		}
	if "herb" in sid:
		return {
			"label": "药鼎清烟",
			"sfx_emote": "sparkle",
			"actor_expr": "happy",
			"actor_emote": "sparkle",
			"vfx_kind": "steam",
			"reaction_line": "「轻扇鼎炉，青草与松露混着晨露漫了开来。」",
		}
	if "hangzhou" in sid or "westlake" in sid:
		return {
			"label": "断桥水波",
			"sfx_emote": "sparkle",
			"actor_expr": "happy",
			"actor_emote": "heart",
			"vfx_kind": "ripple",
			"reaction_line": "「荷影随湖波一荡，水光正映着柳梢浮翠。」",
		}
	return {
		"label": "茶肆暖灯",
		"sfx_emote": "sparkle",
		"actor_expr": "happy",
		"actor_emote": "sparkle",
		"vfx_kind": "lantern",
		"reaction_line": "「灯影晃动间，茶摊新焙的桂花龙井又飘出甜香。」",
	}


## Foreground atmospheric depth overlay rendered IN FRONT of standing actors (ankle mist, close rain/petals, eaves lantern bloom)
class _StrollForegroundAtmosphere extends Control:
	var scene_id: String = "stroll_corridor"
	var tod_id: String = "morning"
	var weather_id: String = ""
	var dock_h: float = 232.0
	var _env_profile: Dictionary = {}
	var _t: float = 0.0
	var _fg_pts: Array[Dictionary] = []
	var _enable_mist: bool = true
	var _particle_scale: float = 1.0

	func configure(p_scene_id: String, p_tod_id: String, p_weather_id: String, p_dock_h: float) -> void:
		scene_id = p_scene_id
		tod_id = p_tod_id
		weather_id = p_weather_id
		dock_h = p_dock_h
		_env_profile = XiakeCharacterActor.environment_profile(scene_id, tod_id, weather_id)
		var gfx := SettingsStore.graphics_profile()
		_enable_mist = bool(gfx.get("enable_mist", true))
		_particle_scale = clampf(float(gfx.get("particle_scale", 1.0)), 0.1, 1.0)
		_fg_pts.clear()
		var rng := RandomNumberGenerator.new()
		rng.seed = (p_scene_id + "|fg|" + p_tod_id + "|" + p_weather_id).hash()
		var base_cnt := 14 if ("corridor" in scene_id or weather_id == "rain") else 10
		var cnt := maxi(2, int(round(float(base_cnt) * _particle_scale)))
		for i: int in cnt:
			_fg_pts.append({
				"x": rng.randf(),
				"y": rng.randf(),
				"spd": rng.randf_range(0.06, 0.16),
				"sz": rng.randf_range(0.85, 1.45),
				"ph": rng.randf_range(0.0, TAU),
				"row": i,
			})
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 80.0 or h < 80.0:
			return
		var floor_y := h - dock_h - 10.0
		var mist_col: Color = _env_profile.get("mist_color", Color(0.82, 0.86, 0.89)) as Color
		var mist_str := float(_env_profile.get("mist_strength", 0.14))
		var rim_col: Color = _env_profile.get("rim_color", Color("#ffcf80")) as Color

		# 1. Seamless feathered ankle-level ground mist + drifting cloud wisps (zero rectangular band seams)
		if _enable_mist:
			var mist_band_h := 112.0
			var steps := 8
			var band_h := mist_band_h / float(steps) + 1.0
			for bi: int in steps:
				var frac := float(bi + 1) / float(steps)
				var by := floor_y - mist_band_h + float(bi) * (mist_band_h / float(steps))
				draw_rect(
					Rect2(0.0, by, w, band_h),
					Color(mist_col.r, mist_col.g, mist_col.b, mist_str * pow(frac, 1.8) * 0.72)
				)
			for wi: int in 6:
				var wfrac := float(wi) / 5.0
				var wx := fmod(wfrac * 1.15 + _t * (0.018 + wfrac * 0.006), 1.3) * w - w * 0.15
				var wy := floor_y - 16.0 - sin(_t * 0.4 + float(wi) * 1.3) * 14.0
				draw_set_transform(Vector2(wx, wy), 0.0, Vector2(2.6, 0.42))
				draw_circle(Vector2.ZERO, 68.0, Color(mist_col.r, mist_col.g, mist_col.b, mist_str * 0.34))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 2. Warm eaves lantern bloom from the light side on corridor / market / night scenes
		var sid := scene_id.to_lower()
		if "corridor" in sid or "market" in sid or "town" in sid or "chengdu" in sid or tod_id in ["dusk", "night"]:
			var light_dir: Vector2 = _env_profile.get("light_dir", Vector2(-0.85, -0.45)) as Vector2
			var gx := w * (0.14 if light_dir.x <= 0.0 else 0.86)
			var gy := h * 0.26
			var bloom_a := 0.12 if tod_id in ["dusk", "night"] else 0.075
			draw_circle(Vector2(gx, gy), minf(w, h) * 0.34, Color(rim_col.r, rim_col.g, rim_col.b, bloom_a * 0.45))
			draw_circle(Vector2(gx, gy), minf(w, h) * 0.18, Color(rim_col.r, rim_col.g, rim_col.b, bloom_a))

		# 3. Sparse foreground atmospheric particles crossing in front of silhouettes
		if weather_id == "rain" or "corridor" in sid or "hangzhou" in sid:
			for p: Dictionary in _fg_pts:
				var sp := float(p["spd"]) * 4.4
				var py := fmod(float(p["y"]) + _t * sp, 1.0) * floor_y
				var px := fmod(float(p["x"]) + _t * sp * 0.12 + 1.0, 1.0) * w
				var len_y := 22.0 * float(p["sz"])
				draw_line(Vector2(px, py), Vector2(px - len_y * 0.22, py + len_y), Color(0.88, 0.94, 0.98, 0.22), 1.4, true)
		elif "pine" in sid or "cliff" in sid or "back_mountain" in sid:
			for p: Dictionary in _fg_pts:
				var sp := float(p["spd"]) * 0.35
				var cx := fmod(float(p["x"]) + _t * sp, 1.2) * w - w * 0.1
				var cy := floor_y * (0.48 + fmod(float(p["y"]), 0.46))
				draw_set_transform(Vector2(cx, cy), 0.0, Vector2(2.2, 0.55))
				draw_circle(Vector2.ZERO, 42.0 * float(p["sz"]), Color(mist_col.r, mist_col.g, mist_col.b, 0.08))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif "bamboo" in sid:
			for p: Dictionary in _fg_pts:
				var by := fmod(float(p["y"]) + _t * float(p["spd"]) * 0.42, 1.0) * floor_y
				var bx := fmod(float(p["x"]) + _t * float(p["spd"]) * 0.22 + sin(_t * 1.3 + float(p["ph"])) * 0.03, 1.0) * w
				var ang := sin(_t * 1.9 + float(p["ph"])) * 0.65 + 0.35
				draw_set_transform(Vector2(bx, by), ang, Vector2(1.7, 0.42))
				draw_circle(Vector2.ZERO, 4.8 * float(p["sz"]), Color(0.24, 0.44, 0.30, 0.36))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			var glow_a := 0.28 if tod_id in ["dusk", "night"] else 0.16
			for p: Dictionary in _fg_pts:
				var fy := fmod(float(p["y"]) - _t * float(p["spd"]) * 0.25 + 2.0, 1.0) * floor_y
				var fx := fmod(float(p["x"]) + sin(_t * 1.0 + float(p["ph"])) * 0.03 + 1.0, 1.0) * w
				draw_circle(Vector2(fx, fy), 4.2 * float(p["sz"]), Color(rim_col.r, rim_col.g, rim_col.b, glow_a * 0.45))
				draw_circle(Vector2(fx, fy), 1.8 * float(p["sz"]), Color(1.0, 0.96, 0.82, glow_a))


## Extreme-edge foreground parallax occluders (pillar, overhanging boughs, bamboo culms, willow) + prop interaction VFX
class _StrollParallaxLayer extends Control:
	var scene_id: String = "stroll_corridor"
	var tod_id: String = "morning"
	var dock_h: float = 232.0
	var _t: float = 0.0
	var _enable_parallax: bool = true
	var _parallax_offset: Vector2 = Vector2.ZERO
	var _pulse_timer: float = 0.0
	var _pulse_kind: String = "lantern"
	var _pulse_norm: Vector2 = Vector2(-1.0, -1.0)

	func configure(p_scene_id: String, p_tod_id: String, p_dock_h: float) -> void:
		scene_id = p_scene_id
		tod_id = p_tod_id
		dock_h = p_dock_h
		var gfx := SettingsStore.graphics_profile()
		_enable_parallax = bool(gfx.get("enable_parallax", true))
		queue_redraw()

	func trigger_prop_pulse(kind: String, norm_origin: Vector2 = Vector2(-1.0, -1.0)) -> void:
		_pulse_kind = kind
		_pulse_norm = norm_origin
		_pulse_timer = 1.6
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		if _pulse_timer > 0.0:
			_pulse_timer = maxf(0.0, _pulse_timer - delta)
		if _enable_parallax and size.x > 100.0 and size.y > 100.0:
			var vp_m := get_local_mouse_position()
			var norm_m := Vector2(clampf((vp_m.x / size.x) - 0.5, -0.5, 0.5), clampf((vp_m.y / size.y) - 0.5, -0.5, 0.5))
			var target_off := norm_m * Vector2(-18.0, -8.0)
			_parallax_offset = _parallax_offset.lerp(target_off, minf(1.0, delta * 5.0))
		else:
			_parallax_offset = Vector2.ZERO
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 100.0 or h < 100.0:
			return
		var floor_y := h - dock_h - 10.0
		var ox := _parallax_offset.x
		var oy := _parallax_offset.y
		var sway := sin(_t * 1.15) * 4.5
		var sid := scene_id.to_lower()

		if _enable_parallax:
			if "corridor" in sid or "tingyu" in sid:
				# Soft 5-step feathered warm-dark eave vignette on outer right edge + swaying silk lantern tassel
				var px_edge := w * 0.90 + ox * 0.8
				var eave_w := w - px_edge + 24.0
				for ei: int in 5:
					var ef := float(ei + 1) / 5.0
					var sx := px_edge + float(ei) * (eave_w / 5.0)
					draw_rect(Rect2(sx, 58.0 + oy * 0.4, eave_w - float(ei) * (eave_w / 5.0), floor_y - 58.0), Color(0.07, 0.09, 0.10, ef * 0.08))
				var lx := w * 0.925 + ox * 0.7 + sway * 0.55
				var ly := 134.0 + oy * 0.5
				draw_line(Vector2(lx, 58.0), Vector2(lx, ly), Color(0.20, 0.16, 0.12, 0.36), 1.4, true)
				draw_line(Vector2(lx, ly + 12.0), Vector2(lx + sway * 0.6, ly + 34.0), Color(0.76, 0.28, 0.22, 0.38), 1.5, true)
				draw_circle(Vector2(lx, ly + 6.0), 18.0, Color(0.98, 0.74, 0.34, 0.14))
				draw_circle(Vector2(lx, ly + 6.0), 7.5, Color(1.0, 0.88, 0.54, 0.38))
			elif "pine" in sid or "cliff" in sid or "back_mountain" in sid:
				# Tapered ink-wash pine branch & fanned pine-needle strokes + misty upper-right corner cloud
				var bx := w * 0.885 + ox
				var by := 88.0 + oy * 0.5 + sway * 0.35
				draw_line(Vector2(w + 12.0, by - 12.0), Vector2(bx, by + 18.0), Color(0.11, 0.13, 0.11, 0.32), 4.5, true)
				for ni: int in 3:
					var cluster_c := Vector2(bx + float(ni) * 28.0, by + 12.0 - float(ni) * 5.0)
					draw_circle(cluster_c, 20.0, Color(0.08, 0.14, 0.10, 0.10))
					for si: int in 7:
						var ang := -2.35 + float(si) * 0.26 + sin(_t * 1.4 + float(ni + si)) * 0.05
						var tip := cluster_c + Vector2(cos(ang), sin(ang)) * (16.0 + float(si % 2) * 5.0)
						draw_line(cluster_c, tip, Color(0.09, 0.17, 0.12, 0.36), 1.4, true)
			elif "bamboo" in sid:
				# Tapered ink-jade bamboo stems & thin tapered leaf strokes
				var sx := w * 0.94 + ox + sway * 0.45
				draw_line(Vector2(sx, floor_y), Vector2(sx - 10.0, 64.0 + oy), Color(0.10, 0.20, 0.14, 0.26), 6.0, true)
				draw_line(Vector2(sx + 20.0, floor_y), Vector2(sx + 14.0, 64.0 + oy), Color(0.08, 0.16, 0.11, 0.32), 4.5, true)
				for li: int in 5:
					var ly := 105.0 + float(li) * 28.0 + oy * 0.5
					var ltip := Vector2(sx - 24.0 + sway * 0.6, ly + 14.0)
					draw_line(Vector2(sx - 6.0, ly), ltip, Color(0.14, 0.28, 0.19, 0.30), 2.0, true)
			elif "hangzhou" in sid or "westlake" in sid:
				# Swaying outer-right willow vines with delicate leaf dashes
				for vi: int in 4:
					var vx := w * (0.90 + float(vi) * 0.022) + ox
					var tip_x := vx + sway * (1.1 + float(vi) * 0.18)
					draw_line(Vector2(vx, 60.0), Vector2(tip_x, 205.0 + oy), Color(0.14, 0.28, 0.20, 0.26), 1.6, true)
			else:
				# Market / herb valley subtle outer eave vignette
				for ei: int in 4:
					var ef := float(ei + 1) / 4.0
					var sx := w * 0.91 + ox + float(ei) * 24.0
					draw_rect(Rect2(sx, 62.0, w - sx + 24.0, floor_y - 62.0), Color(0.11, 0.08, 0.06, ef * 0.07))

		# Interactive Prop Activation Pulse (centered on painted landmark when provided)
		if _pulse_timer > 0.0:
			var p_prog := 1.0 - (_pulse_timer / 1.6)
			var alpha := sin(p_prog * PI)
			var origin := Vector2(_pulse_norm.x * w, _pulse_norm.y * h) if (_pulse_norm.x >= 0.0 and _pulse_norm.y >= 0.0) else Vector2(455.0, 74.0)
			var pcol := Color("#ffd97d")
			if _pulse_kind == "stele":
				pcol = Color("#76e4ff")
			elif _pulse_kind == "bamboo" or _pulse_kind == "steam":
				pcol = Color("#92ebb4")
			elif _pulse_kind == "ripple":
				pcol = Color("#8ee6f0")
			draw_arc(origin, 16.0 + p_prog * 74.0, 0.0, TAU, 32, Color(pcol.r, pcol.g, pcol.b, alpha * 0.68), 2.4, true)
			draw_arc(origin, 8.0 + p_prog * 44.0, 0.0, TAU, 24, Color(1.0, 0.98, 0.90, alpha * 0.55), 1.6, true)
			for i: int in 6:
				var ang := float(i) * (TAU / 6.0) + p_prog * 1.4
				var pt := origin + Vector2(cos(ang), sin(ang) * 0.65) * (14.0 + p_prog * 56.0)
				draw_circle(pt, 3.6 * (1.0 - p_prog * 0.5), Color(pcol.r, pcol.g, pcol.b, alpha * 0.85))
