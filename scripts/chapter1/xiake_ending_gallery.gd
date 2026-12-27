extends PanelContainer
class_name XiakeEndingGallery

## 《侠客风云传》风「下山前夜 · 同门围炉茶话 & 八大江湖多结局水墨画卷」
## - Tab 1: 下山前夜同门四人围炉茶话群像互动剧场（XiakeCharacterActor 四人同台 + 表情冒泡互动）
## - Tab 2: 基于养成路线 / 演武小比 / 宿敌决战 / 情义 / 六艺自动分流的八大结局画卷

signal closed
signal ensemble_replay_requested(scene_id: String)
signal promise_camp_preview_requested()

const AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")
const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const Ch2Dir := preload("res://scripts/chapter1/chapter2_director.gd")
const Ch3Dir := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
const RomanceStateCls := preload("res://scripts/chapter1/shu_romance_state.gd")
const VerdictGenCls := preload("res://scripts/chapter1/shu_verdict_generator.gd")
const PosterOverlayCls := preload("res://scripts/chapter1/wuxia_jianxin_poster_overlay.gd")

const ENSEMBLE_SEALS: Array[Dictionary] = [
	{"id": "three_blades", "seal": "松崖释剑", "scene_id": "story_ensemble_three_blades_night"},
	{"id": "secret_keepers", "seal": "暗斋交心", "scene_id": "story_ensemble_secret_keepers"},
	{"id": "wanli_scabbard", "seal": "桥畔停锋", "scene_id": "story_ensemble_wanli_scabbard"},
	{"id": "umbrella_and_wine", "seal": "雨伞红缨", "scene_id": "story_ensemble_umbrella_and_wine"},
	{"id": "qingcheng_embers", "seal": "青城残火", "scene_id": "story_ensemble_qingcheng_embers"},
]

const CLOSURE_EPILOGUES: Array[Dictionary] = [
	{"id": "ch7_three_eve", "label": "群芳雪夜三约", "scene_id": "story_ch7_three_heroines_eve"},
	{"id": "pre_tianheng_eve", "label": "天衡灯前拭剑", "scene_id": "story_pre_tianheng_eve"},
	{"id": "ch3_s4_knife", "label": "镇口缺耳刻刀", "scene_id": "story_ch3_s4_fengliu_knife"},
	{"id": "ch6_s3_old_fire", "label": "清规旧火私谈", "scene_id": "story_ch6_s3_old_fire_dialogue"},
	{"id": "ch6_l5_firepit", "label": "古坛雨夜火塘", "scene_id": "story_ch6_l5_rain_firepit"},
	{"id": "chuxi_umbrella", "label": "共执青荷伞", "scene_id": "story_epilogue_chuxi_umbrella"},
	{"id": "hongying_redguard", "label": "赤卫归乡簿", "scene_id": "story_epilogue_hongying_redguard"},
	{"id": "moxiaosheng_unmasked", "label": "青城雪卸面", "scene_id": "story_epilogue_moxiaosheng_unmasked"},
	{"id": "xiaozhige_broken_blade", "label": "无锋守北碑", "scene_id": "story_epilogue_xiaozhige_broken_blade"},
]
const NgPlus := preload("res://scripts/chapter1/chapter1_ngplus.gd")
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const XiakeCharacterActor := preload("res://scripts/chapter1/xiake_character_actor.gd")

const TEX_JIANG := preload("res://assets/art/chapter1_cast/jiang_standing.webp")
const TEX_TINGLAN := preload("res://assets/art/tinglan/back-mountain.webp")
const TEX_XIAOTANG := preload("res://assets/art/chapter1_cast/disciple_xiaotang.webp")
const TEX_YUNZHOU := preload("res://assets/art/chapter1_cast/disciple_yunzhou.webp")
const TEX_BG := preload("res://assets/art/stroll_scenes/stroll_corridor.webp")

const CG_SWORD_PEAK := "res://assets/art/ending_cgs/cg_ending_sword_peak.webp"
const CG_COMPANIONS := "res://assets/art/ending_cgs/cg_ending_companions.webp"
const CG_SIX_ARTS := "res://assets/art/ending_cgs/cg_ending_six_arts.webp"
const CG_JIANGHU_ROAD := "res://assets/art/ending_cgs/cg_ending_jianghu_road.webp"
const CG_STORY_BAISHI := "res://assets/art/ending_cgs/cg_story_baishi.webp"
const CG_STORY_QIUTAI := "res://assets/art/ending_cgs/cg_story_qiutai.webp"
const CG_VILLAINS_SHOWDOWN := "res://assets/art/ending_cgs/cg_story_villains_showdown.webp"
const CG_QINGCHENG_FIRE := "res://assets/art/ending_cgs/cg_story_qingcheng_fire.webp"
const CG_CHUXI_QINGLAN := "res://assets/art/ending_cgs/cg_story_chuxi_qinglan.webp"
const CG_NORTH_PASS_SNOW := "res://assets/art/ending_cgs/cg_story_north_pass_snow.webp"
const CG_CH0_TEAHOUSE_RAIN := "res://assets/art/ending_cgs/cg_story_ch0_teahouse_rain.webp"
const CG_CH4_WANLI_BRIDGE := "res://assets/art/ending_cgs/cg_story_ch4_wanli_bridge.webp"
const CG_CH9_NEW_BELL_BRIDGE := "res://assets/art/ending_cgs/cg_story_ch9_new_bell_bridge.webp"
const CG_CH5_TINGYU_FIRE := "res://assets/art/ending_cgs/cg_story_ch5_tingyu_fire.webp"
const CG_CH6_SLUICE_ALTAR := "res://assets/art/ending_cgs/cg_story_ch6_sluice_altar.webp"
const CG_CH9_DARK_IRON_TEA := "res://assets/art/ending_cgs/cg_story_ch9_dark_iron_tea.webp"
const CG_CH9_DARK_OPERA_STAGE := "res://assets/art/ending_cgs/cg_story_ch9_dark_opera_stage.webp"

const STORY_CG_GALLERY: Array[Dictionary] = [
	{
		"id": "cg_ch0_teahouse_rain",
		"title": "溪畔雨夜 · 剑鞘停锋",
		"seal": "雨夜",
		"path": CG_CH0_TEAHOUSE_RAIN,
		"poem": "「青石雨棚先挡棒，乌木未出鞘半分。」",
		"desc": "尚未学剑的江砚秋抄起木扁担挡在负伤的叶知闲身前，沈听岚自檐门跃入、仅凭剑鞘留半寸余地解围。",
		"unlock_flags": [],
	},
	{
		"id": "cg_baishi",
		"title": "听雨拜师 · 敬茶入道",
		"seal": "拜师",
		"path": CG_STORY_BAISHI,
		"poem": "「春雨檐前青灯暖，少年奉茶入蜀山。」",
		"desc": "叶知闲掌门笑接弟子奉茶，沈听岚持剑立于廊柱一侧，蜀山新篇由此开卷。",
		"unlock_flags": ["journey_initiated", "month_ev_open_done", "year_ev_01_done"],
	},
	{
		"id": "cg_qiutai",
		"title": "秋台演武 · 双剑交锋",
		"seal": "演武",
		"path": CG_STORY_QIUTAI,
		"poem": "「霜叶红枫映石台，青锋一振惊群侠。」",
		"desc": "金秋校场战鼓鸣动，江砚秋与沈听岚跃空试剑，青白剑弧破风而出。",
		"unlock_flags": ["courtyard_human_won", "month_ev_tourney_done", "year_ev_08_done"],
	},
	{
		"id": "cg_sword_peak",
		"title": "问天剑峰 · 云海承道",
		"seal": "问天",
		"path": CG_SWORD_PEAK,
		"poem": "「云海重剑定霜尘，山门一脉今朝承。」",
		"desc": "问天峰顶云海翻涌，弟子承继蜀山剑道正统。",
		"unlock_flags": ["wentian_boss_won"],
	},
	{
		"id": "cg_companions",
		"title": "同门并肩 · 江湖同行",
		"seal": "同行",
		"path": CG_COMPANIONS,
		"poem": "「长路遇险总并肩，四剑同心照山河。」",
		"desc": "江砚秋、沈听岚、唐小棠、顾云舟四人同行，剑药棋扇各展所长。",
		"unlock_flags": ["bond_oath_tinglan_done", "bond_oath_xiaotang_done", "bond_oath_yunzhou_done"],
	},
	{
		"id": "cg_six_arts",
		"title": "六艺清欢 · 听雨茶集",
		"seal": "六艺",
		"path": CG_SIX_ARTS,
		"poem": "「炼剑点茶兼手谈，人间烟火亦入道。」",
		"desc": "山门闲时煮茶对棋、辨药听琴，于烟火日常中悟得剑理。",
		"unlock_flags": [],
	},
	{
		"id": "cg_jianghu_road",
		"title": "青衫出蜀 · 万里江湖",
		"seal": "出蜀",
		"path": CG_JIANGHU_ROAD,
		"poem": "「一柄青锋出山门，锦官临安正逢春。」",
		"desc": "辞别蜀山石阶踏上官道，成都锦官与杭州西湖风云已在前方。",
		"unlock_flags": [],
	},
	{
		"id": "cg_ch4_wanli_bridge",
		"title": "万里夜雾 · 干姜暗铁",
		"seal": "万里桥",
		"path": CG_CH4_WANLI_BRIDGE,
		"poem": "「醉仙九灯映锦水，急药官铁两难封。」",
		"desc": "成都万里桥码头夜雾茫茫，干姜麻袋裂口露出私铸玄铁，祝红缨执红缨长枪与江砚秋并立江畔斟酌放船还是封埠。",
		"unlock_flags": ["chengdu_escort_won", "city_story_cd_bridge_done", "heroine_hongying_1_done"],
	},
	{
		"id": "cg_villains_showdown",
		"title": "天衡对峙 · 破相止戈",
		"seal": "天衡",
		"path": CG_VILLAINS_SHOWDOWN,
		"poem": "「裂瓷落台疯戏散，重剑北行守关霜。」",
		"desc": "天衡绝顶云台之上，莫笑生笑面碎裂、萧止戈读完北境急报独护山河，江砚秋与二女立于失序与严序之正中。",
		"unlock_flags": ["ch2_tianheng_summit_won", "villain_moxiaosheng_4_done", "villain_xiaozhige_4_done"],
	},
	{
		"id": "cg_qingcheng_fire",
		"title": "清规旧火 · 残面戏子",
		"seal": "清规",
		"path": CG_QINGCHENG_FIRE,
		"poem": "「火灭清规灰作墨，一袖换面笑荒唐。」",
		"desc": "那夜青城清规堂大火烧尽虚伪画皮，莫笑生提裂纹白瓷笑面走入川蜀夜雨。",
		"unlock_flags": ["villain_moxiaosheng_4_done", "ch2_tianheng_summit_won"],
	},
	{
		"id": "cg_chuxi_qinglan",
		"title": "断桥拔剑 · 碧荷清澜",
		"seal": "清澜",
		"path": CG_CHUXI_QINGLAN,
		"poem": "「油伞藏锋护知己，西湖骤雨落荷香。」",
		"desc": "听雨阁急雨中林楚汐首度自青伞抽出「清澜」古剑，从此不再独躲伞下。",
		"unlock_flags": ["heroine_chuxi_3_done", "chuxi_duet_won"],
	},
	{
		"id": "cg_north_pass_snow",
		"title": "雁门雪墙 · 五侠共守",
		"seal": "北关",
		"path": CG_NORTH_PASS_SNOW,
		"poem": "「风雪边关列五影，玄铁红缨护山河。」",
		"desc": "萧止戈、莫笑生与主角团并肩守定雁门北关，以热血铁剑挡住塞外风雪与铁兵。",
		"unlock_flags": ["ch3_north_pass_won"],
	},
	{
		"id": "cg_ch9_new_bell_bridge",
		"title": "山门新钟 · 溪桥茶暖",
		"seal": "归真",
		"path": CG_CH9_NEW_BELL_BRIDGE,
		"poem": "「新钟挂门迎百姓，后辈自修溪上桥。」",
		"desc": "蜀山新钟晨光初透，山下少年弟子与乡邻并手修起新桥；廊台木桌上，留着两道旧凹痕的剑鞘静靠在两盏热茶旁。",
		"unlock_flags": ["journey_completed", "ch8_north_pass_settled"],
	},
	{
		"id": "cg_ch5_tingyu_fire",
		"title": "听雨火夜 · 斩索托梁",
		"seal": "火夜",
		"path": CG_CH5_TINGYU_FIRE,
		"poem": "「裂瓷飞斩引火索，孤影重剑护遗编。」",
		"desc": "西湖听雨阁骤起大火，莫笑生凌空斩索抛下半卷《天衡暗账》，萧止戈暗影重剑独撑焦梁，林楚汐持伞守望门阶。",
		"unlock_flags": ["journey_hangzhou_cleared", "heroine_chuxi_1_done"],
	},
	{
		"id": "cg_ch6_sluice_altar",
		"title": "苍玄木闸 · 背面三楔",
		"seal": "苍玄",
		"path": CG_CH6_SLUICE_ALTAR,
		"poem": "「翻过木闸见暗楔，孤雁高飞急报北。」",
		"desc": "苍玄石坛暮色沉沉，江砚秋反转老榆木闸模型悟透背面三楔解锁法，纸包碎糖与赤卫铁令并置石阶。",
		"unlock_flags": ["ch6_letters_dispatched", "ch6_confession_read"],
	},
	{
		"id": "cg_ch9_dark_iron_tea",
		"title": "孤锋岔路 · 茶寮沉默",
		"seal": "冷茶",
		"path": CG_CH9_DARK_IRON_TEA,
		"poem": "「漏瓦尽补天无雪，满堂失声怯望卿。」",
		"desc": "黑化甲终幕：青石茶寮壁悬朱印禁令，门外卖炭翁跌倒泼炭，满屋茶客却无一人敢率先伸手。",
		"unlock_flags": ["rm_dark_iron"],
	},
	{
		"id": "cg_ch9_dark_opera_stage",
		"title": "焚戏岔路 · 雪夜戏台",
		"seal": "雪台",
		"path": CG_CH9_DARK_OPERA_STAGE,
		"poem": "「野台孩童问反派，半坛烧酒雪中寒。」",
		"desc": "黑化乙终幕：成都焦瓦残雪之夜，戏台纸面孩童齐指角落孤寡老匠，莫笑生递来半坛烧酒却再无人接。",
		"unlock_flags": ["rm_dark_opera"],
	},
]

const INK := Color("#2a221b")
const MUTED := Color("#665a4b")
const PAPER := Color("#f7efe0")
const JADE := Color("#2d6355")
const CRIMSON := Color("#9a3529")
const GOLD := Color("#c69a47")
const GOLD_BRIGHT := Color("#ffe082")

const ENDING_DEFS: Array[Dictionary] = [
	{
		"id": "ending_wentian_heir",
		"title": "问天剑传 · 蜀山正宗",
		"seal": "问天",
		"req_desc": "试剑问天峰并承继「问天归真剑」",
		"poem": "「云海重剑定霜尘，山门一脉今朝承。」",
		"epilogue": "你携问天古剑意下山入蜀川江南，凡见蜀山剑痕者无不拱手让路，名动武林。",
	},
	{
		"id": "ending_shushan_chief",
		"title": "蜀山剑首 · 群侠归心",
		"seal": "剑首",
		"req_desc": "胜出「蜀山演武小比 · 问天群侠榜」",
		"poem": "「演武台前鸣金鼓，少年持木作龙吟。」",
		"epilogue": "连克青城江南游侠稳居演武榜首，外院内院小辈皆齐声敬服，声名远扬蜀中。",
	},
	{
		"id": "ending_rival_equals",
		"title": "双城并肩 · 青松宿敌",
		"seal": "并肩",
		"req_desc": "完结《青城宿敌录》并于松崖胜出陆沉舟",
		"poem": "「松崖定锋见本心，江湖各有双剑影。」",
		"epilogue": "与青城少主陆沉舟以武相交，定下杭州成都高台重逢之约，共书当代江湖。",
	},
	{
		"id": "ending_tinglan_bond",
		"title": "霜剑同心 · 听雨归人",
		"seal": "霜心",
		"req_desc": "沈听岚情义 ≥ 70 或结成《听岚心结》",
		"poem": "「听雨廊下双影立，长夜霜重有寒锋。」",
		"epilogue": "沈听岚将亲手系回的青松剑坠佩于剑柄，从此过桥闯阵，她总稳稳站在你左翼三步内。",
	},
	{
		"id": "ending_xiaotang_bond",
		"title": "剑药同行 · 青囊回春",
		"seal": "青囊",
		"req_desc": "唐小棠情义 ≥ 70 或结成《山泉七药》",
		"poem": "「背药百草行万里，寒雨处处有清汤。」",
		"epilogue": "唐小棠提着绣满银针的百草药箱追上山门外大路：「师兄慢些走，热药茶还在飘热气呢！」",
	},
	{
		"id": "ending_yunzhou_bond",
		"title": "墨剑知音 · 星图山河",
		"seal": "知音",
		"req_desc": "顾云舟情义 ≥ 70 或结成《墨扇点星》",
		"poem": "「折扇一开定七星，天下棋局皆入墨。」",
		"epilogue": "顾云舟将补全的《星图剑谱》收入袖中笑道：「你持剑破前阵，我执笔写青史。」",
	},
	{
		"id": "ending_six_arts",
		"title": "六艺全才 · 琴剑名士",
		"seal": "六艺",
		"req_desc": "习得三门以上六艺且工坊有所大成",
		"poem": "「炼剑点茶兼捕鲤，市井风物皆入道。」",
		"epilogue": "茶肆掌柜、铁匠与老渔翁齐聚送行：原来能打通文之外，人间烟火才是蜀山真功夫。",
	},
	{
		"id": "ending_ngplus_saint",
		"title": "剑心归一 · 无双剑宗",
		"seal": "剑宗",
		"req_desc": "胜出二周目隐境「蜀山剑心问鼎」或携传承通关二周目",
		"poem": "「问天峰上云海平，剑心归一震四海。」",
		"epilogue": "携历战剑印与同门深契登顶问天，叶师剑影亦含笑化虹散去——蜀山百年以来，再立无双剑宗之名。",
	},
	{
		"id": "ending_tianheng_mirror",
		"title": "剑心破相 · 止戈守河",
		"seal": "破相",
		"req_desc": "破除天衡绝顶「归寂封剑大阵」或完成莫笑生·萧止戈四层剥茧真相",
		"poem": "「裂面清规灰未冷，独剑北行护边风。」",
		"epilogue": "裂纹白瓷落地，莫笑生卸面隐入蜀川烟市；萧止戈携百斤无锋重剑独护北关风雪，天下武林终得保住人间脊梁。",
	},
	{
		"id": "ending_chuxi_umbrella",
		"title": "听雨执伞 · 天心共白",
		"seal": "执伞",
		"req_desc": "林楚汐好感 ≥ 70 或完成《天心剑谱》四幕解密",
		"poem": "「西湖竹漏清风细，一柄荷伞共白头。」",
		"epilogue": "伞剑合一化去百年杀劫，林楚汐轻拢淡青罗裙立于断桥微雨间：「此生风雨再大，楚汐愿替你执伞同行。」",
	},
	{
		"id": "ending_hongying_blade",
		"title": "锦里烈焰 · 赤卫同归",
		"seal": "赤卫",
		"req_desc": "祝红缨好感 ≥ 70 或完成《古蜀赤卫》四幕解密",
		"poem": "「辣酒烈风燃杏叶，双刀红缨并肩行。」",
		"epilogue": "醉仙居灯火长明，古蜀旧部孤幼皆得安稳；祝红缨横枪斜笑挽起你手臂：「我的枪护百姓，我的命交给你！」",
	},
	{
		"id": "ending_north_pass_guardians",
		"title": "雁门并肩 · 山河脊梁",
		"seal": "脊梁",
		"req_desc": "胜出第三章终章合战「雁门北关赴援」",
		"poem": "「五侠同立飞雪壁，万里河山入青史。」",
		"epilogue": "归正守关的萧止戈与卸面助阵的莫笑生终随你共退塞外强敌——这人间满是裂痕，正有侠骨一寸寸替苍生守定。",
	},
	{
		"id": "ending_dual_city_chronicle",
		"title": "双城剑志 · 锦官临安",
		"seal": "双城",
		"req_desc": "成都与杭州主线各胜 ≥3 幕或双城二十景合破 ≥8 景",
		"poem": "「锦江灯影连西子，双城剑名入蜀山。」",
		"epilogue": "从万里桥头火舟夜战到西湖三潭明月镜阵，蜀山剑心不再独悬山顶，而是映进了人间万里烟火。",
	},
	{
		"id": "ending_confidants_hearth",
		"title": "红颜知己 · 听雨围炉",
		"seal": "知己",
		"req_desc": "第七章正线【承诺场】收回随身旧物、不立专约，诸位红颜皆为生平知己",
		"poem": "「三人围炉喝滚茶，各自长剑赴山河。」",
		"epilogue": "雪阶钟响后收回青石旧物，听岚掌蜀山、红缨守商栈、楚汐立义塾；十年后重逢听雨廊，仍是笑饮热茶的生死同道。",
	},
	{
		"id": "ending_parted_solitude",
		"title": "红颜散场 · 未尽独行",
		"seal": "独行",
		"req_desc": "前尘尚留未愈伤害或双错锁死，于第七章绝顶保持礼敬而别、独行远道",
		"poem": "「十步之外抱拳礼，雪满青衫独自归。」",
		"epilogue": "未补全的裂痕从不强作圆全，各自退居山河一角守住本分；江砚秋收好木剑独赴川西与北关余事。",
	},
	{
		"id": "ending_dark_iron_tyrant",
		"title": "孤锋镇世 · 剑冷山河",
		"seal": "黑甲",
		"req_desc": "蒙尘满 60 后于天衡绝顶选【岔路甲 · 抢令】（单卷锁死正线画卷）",
		"poem": "「北边无声天衡寒，茶坊独坐旧剑冷。」",
		"epilogue": "以铁令统合江湖却失尽旧友温度；青石镇窗边新令亲手写就，茶水渐冷而满堂失声。",
	},
	{
		"id": "ending_dark_crimson_opera",
		"title": "双面火戏 · 无主江湖",
		"seal": "黑二",
		"req_desc": "蒙尘满 60 后于天衡绝顶选【岔路二 · 接面】（单卷锁死正线画卷）",
		"poem": "「雪夜破檐演白瓷，半坛烧酒未曾接。」",
		"epilogue": "以碎面拆尽假规矩却陷无序夜雪；莫笑生对饮大笑，野台孩童学着指认台下人。",
	},
	{
		"id": "ending_depart_shu",
		"title": "青衫出蜀 · 初入江湖",
		"seal": "出蜀",
		"req_desc": "基础结局 · 三日学成辞别山门",
		"poem": "「青松木剑出山谷，万里江山正当时。」",
		"epilogue": "晨雾微开，背上行囊辞别听雨回廊与古松云台，年轻剑客的第一页江湖自此翻开。",
	},
]

var _session: RefCounted
var _free: bool = false
var _tab_id: String = "banter" # "banter" | "endings"
var _beat_idx: int = 0
var _selected_ending_id: String = ""
var _eval_data: Dictionary = {}
var _banter_beats: Array[Dictionary] = []

const BANTER_ACTOR_X: Dictionary = {
	"jiang": 0.15,
	"tinglan": 0.39,
	"xiaotang": 0.63,
	"yunzhou": 0.865,
}

var _tab_banter_btn: Button
var _tab_scroll_btn: Button
var _tab_cg_btn: Button
var _tab_verdict_btn: Button
var _banter_root: Control
var _scroll_root: Control
var _cg_gallery_root: Control
var _verdict_root: Control
var _verdict_data: Dictionary = {}
var _verdict_mbti_expanded: bool = false
var _verdict_mbti_lbl: Label
var _verdict_mbti_btn: Button
var _verdict_scroll: ScrollContainer
var _verdict_legacy_path: String = NgPlus.LEGACY_PATH
var _actor_nodes: Dictionary = {}
var _banter_scroll: _BanterBottomScroll
var _speaker_lbl: Label
var _banter_text_lbl: Label
var _next_beat_btn: Button
var _primary_card_lbl: Label
var _ending_cg_frame: PanelContainer
var _ending_cg_rect: TextureRect
var _ending_cg_lock_veil: ColorRect
var _ending_cg_seal_lbl: Label
var _ending_cg_tween: Tween
var _card_buttons: Dictionary = {}
var _selected_cg_id: String = "cg_baishi"
var _cg_main_rect: TextureRect
var _cg_main_veil: ColorRect
var _cg_main_title_lbl: Label
var _cg_main_desc_lbl: Label
var _cg_thumb_btns: Dictionary = {}
var _cg_lightbox: PanelContainer
var _cg_lightbox_rect: TextureRect
var _cg_lightbox_title: Label
var _cg_main_tween: Tween


## Maps every ending id in ENDING_DEFS to one of the four Song-watercolor ending CG scenes.
static func cg_path_for(ending_id: String) -> String:
	match ending_id:
		"ending_north_pass_guardians", "ending_confidants_hearth", "ending_parted_solitude":
			return CG_NORTH_PASS_SNOW
		"ending_tianheng_mirror", "ending_dark_iron_tyrant", "ending_dark_crimson_opera":
			return CG_VILLAINS_SHOWDOWN
		"ending_chuxi_umbrella":
			return CG_CHUXI_QINGLAN
		"ending_wentian_heir", "ending_shushan_chief", "ending_ngplus_saint":
			return CG_SWORD_PEAK
		"ending_rival_equals", "ending_tinglan_bond", "ending_xiaotang_bond", "ending_yunzhou_bond", "ending_hongying_blade":
			return CG_COMPANIONS
		"ending_six_arts":
			return CG_SIX_ARTS
		_:
			return CG_JIANGHU_ROAD


func _init() -> void:
	name = "XiakeEndingGallery"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 54
	var bd := StyleBoxFlat.new()
	bd.bg_color = Color(0.16, 0.19, 0.17, 0.56)
	add_theme_stylebox_override("panel", bd)


static func _flags_of(state: Dictionary, free_practice: bool) -> Dictionary:
	if free_practice or state.is_empty():
		return BuildSystem.get_sandbox_flags()
	return state.get("flags", {}) as Dictionary


static func _hero_title_from(state: Dictionary, flags: Dictionary, free_practice: bool) -> String:
	var sw := BuildSystem.get_stat(state, "sword", free_practice)
	var cult := BuildSystem.get_stat(state, "cultivation", free_practice)
	if bool(flags.get("wentian_boss_won", false)):
		return "问天剑传"
	if bool(flags.get("spar_duo_masters_won", false)):
		return "双璧破锋"
	if bool(flags.get("tourney_round_3_won", false)):
		return "蜀山剑首"
	if bool(flags.get("tourney_round_2_won", false)):
		return "松崖剑宗"
	if bool(flags.get("tourney_round_1_won", false)):
		return "听雨剑锐"
	if sw >= 10 or cult >= 10:
		return "松风剑侠"
	if bool(flags.get("morning_lesson_done", false)) or sw >= 4:
		return "青松剑徒"
	return "初入蜀山"


static func evaluate_endings(state: Dictionary, free_practice: bool) -> Dictionary:
	var flags := _flags_of(state, free_practice)
	var aff_t := BuildSystem.get_stat(state, "affinity_tinglan", free_practice)
	var aff_x := BuildSystem.get_stat(state, "affinity_xiaotang", free_practice)
	var aff_y := BuildSystem.get_stat(state, "affinity_yunzhou", free_practice)
	var aff_c := BuildSystem.get_stat(state, "affinity_chuxi", free_practice)
	var aff_h := BuildSystem.get_stat(state, "affinity_hongying", free_practice)

	var arts_won := 0
	for ak: String in ["herb", "tea", "sword", "forge", "calligraphy", "fishing"]:
		if bool(flags.get("art_%s_won" % ak, false)):
			arts_won += 1
	var workshop_cnt := 0
	for rec: Dictionary in BuildSystem.WORKSHOP_RECIPES:
		if bool(flags.get(str(rec["flag"]), false)):
			workshop_cnt += 1

	var sb_flags := BuildSystem.get_sandbox_flags()
	var ng_leg := NgPlus.load_legacy()
	var cd_cls := load("res://scripts/chapter1/chengdu_bashu_views_director.gd") as GDScript
	var hz_cls := load("res://scripts/chapter1/westlake_ten_views_director.gd") as GDScript
	var cd_sum: Dictionary = cd_cls.call("chengdu_quest_summary", flags) as Dictionary if cd_cls != null else {}
	var hz_sum: Dictionary = hz_cls.call("hangzhou_quest_summary", flags) as Dictionary if hz_cls != null else {}
	var cd_main := int(cd_sum.get("main_cleared", 0))
	var hz_main := int(hz_sum.get("main_cleared", 0))
	var cd_views := int(cd_sum.get("both_done", 0))
	var hz_views := int(hz_sum.get("both_done", 0))
	var unlocked_map := {
		"ending_wentian_heir": bool(flags.get("wentian_boss_won", false)) or bool(flags.get("wentian_sword_inherited", false)),
		"ending_shushan_chief": bool(flags.get("tourney_round_3_won", false)),
		"ending_rival_equals": bool(flags.get("spar_rival_duel_won", false)),
		"ending_tinglan_bond": aff_t >= 70 or (bool(flags.get("sq_tinglan_3_done", false)) and aff_t >= 50),
		"ending_xiaotang_bond": aff_x >= 70 or (bool(flags.get("sq_herb_3_done", false)) and aff_x >= 50),
		"ending_yunzhou_bond": aff_y >= 70 or (bool(flags.get("sq_market_3_done", false)) and aff_y >= 50),
		"ending_six_arts": arts_won >= 3 or (arts_won >= 2 and workshop_cnt >= 1),
		"ending_ngplus_saint": bool(flags.get("spar_ngplus_sword_saint_won", false)) or bool(sb_flags.get("spar_ngplus_sword_saint_won", false)) or (bool(flags.get("ngplus_inherited", false)) and bool(ng_leg.get("ch3_champion", false))),
		"ending_tianheng_mirror": bool(flags.get("ch2_tianheng_summit_won", false)) or (bool(flags.get("villain_moxiaosheng_4_done", false)) and bool(flags.get("villain_xiaozhige_4_done", false))),
		"ending_chuxi_umbrella": bool(flags.get("heroine_chuxi_4_done", false)) or aff_c >= 70 or hz_main >= 3,
		"ending_hongying_blade": bool(flags.get("heroine_hongying_4_done", false)) or aff_h >= 70 or cd_main >= 3,
		"ending_north_pass_guardians": bool(flags.get("ch3_north_pass_won", false)),
		"ending_dual_city_chronicle": (cd_main >= 3 and hz_main >= 3) or (cd_views + hz_views >= 8),
		"ending_confidants_hearth": false,
		"ending_parted_solitude": false,
		"ending_dark_iron_tyrant": false,
		"ending_dark_crimson_opera": false,
		"ending_depart_shu": true,
	}

	var rm_overrides := {}
	var force_primary_id := ""
	if RomanceStateCls.has_explicit_romance_state(state):
		var rs: RefCounted = (
			RomanceStateCls.from_dict(state["romance"] as Dictionary)
			if state.get("romance") is Dictionary
			else RomanceStateCls.from_flags(flags)
		)
		var rev: Dictionary = rs.call("evaluate") as Dictionary
		var eff_route := str(rev.get("effective_route", "righteous"))
		var p_target := str(rev.get("promise_target", "none"))
		var ch7_done := bool(rev.get("ch7_committed", false)) or p_target != "none" or state.has("romance")
		var rev_end: Dictionary = rev.get("ending", {}) as Dictionary
		var rev_end_id := str(rev_end.get("id", ""))
		if eff_route == "iron" or eff_route == "opera":
			for bid: Variant in (rev_end.get("blocked_ids", []) as Array):
				unlocked_map[str(bid)] = false
				rm_overrides[str(bid)] = {"req_desc": "已进入暗线单卷结局，本正线画卷闭锁"}
			unlocked_map[rev_end_id] = true
			rm_overrides[rev_end_id] = {
				"title": str(rev_end.get("short_title", rev_end.get("title", ""))),
				"epilogue": "%s\n%s\n%s" % [str(rev_end.get("body", "")), str(rev_end.get("others", "")), str(rev_end.get("blocked", ""))],
			}
			force_primary_id = rev_end_id
		elif ch7_done:
			unlocked_map["ending_tinglan_bond"] = p_target == "L"
			unlocked_map["ending_hongying_blade"] = p_target == "H"
			unlocked_map["ending_chuxi_umbrella"] = p_target == "C"
			unlocked_map["ending_confidants_hearth"] = rev_end_id == "ending_confidants_hearth"
			unlocked_map["ending_parted_solitude"] = rev_end_id == "ending_parted_solitude"
			if rev_end_id != "" and unlocked_map.has(rev_end_id):
				rm_overrides[rev_end_id] = {
					"title": str(rev_end.get("short_title", rev_end.get("title", ""))),
					"epilogue": "%s\n%s\n%s" % [str(rev_end.get("body", "")), str(rev_end.get("others", "")), str(rev_end.get("blocked", ""))],
				}
				if p_target != "none":
					force_primary_id = rev_end_id
			for bid2: Variant in (rev_end.get("blocked_ids", []) as Array):
				var b_str := str(bid2)
				unlocked_map[b_str] = false
				rm_overrides[b_str] = {"req_desc": "与已定之约不并立（一轮仅可专心许约一人或独行）"}

	var rows: Array[Dictionary] = []
	var primary: Dictionary = {}
	var unlocked_cnt := 0
	for d: Dictionary in ENDING_DEFS:
		var eid := str(d["id"])
		var on := bool(unlocked_map.get(eid, false))
		var copy := d.duplicate(true)
		if rm_overrides.has(eid):
			var ovd: Dictionary = rm_overrides[eid] as Dictionary
			for ok_k: Variant in ovd.keys():
				copy[ok_k] = ovd[ok_k]
		copy["unlocked"] = on
		if on:
			unlocked_cnt += 1
			if eid == force_primary_id or (force_primary_id.is_empty() and primary.is_empty()):
				primary = copy.duplicate(true)
		rows.append(copy)
	if primary.is_empty():
		primary = rows[rows.size() - 1].duplicate(true)

	var top_comp := "沈听岚"
	var top_v := aff_t
	if aff_x > top_v:
		top_v = aff_x
		top_comp = "唐小棠"
	if aff_y > top_v:
		top_comp = "顾云舟"

	var prof := BuildSystem.compute_combat_profile(state, free_practice)
	var badges: Array[String] = []
	for slot_pair: Array in [
		["sword_id", "sword_name"],
		["armor_id", "armor_name"],
		["charm_id", "charm_name"],
	]:
		var eq_id := str(prof.get(str(slot_pair[0]), ""))
		if not BuildSystem.relic_passive_for(eq_id).is_empty():
			badges.append("名器·" + str(prof.get(str(slot_pair[1]), eq_id)))
	var set_sum := str(prof.get("set_summary_text", ""))
	if not set_sum.is_empty() and set_sum != "未成套":
		badges.append("套装·" + set_sum)
	var has_seal := bool(flags.get("cross_city_seal_earned", false))
	if has_seal:
		badges.append("★ 双城合璧印")
	var has_80_bond := false
	for bp: Array in [
		["沈听岚", aff_t, "bond_tinglan_80_done"],
		["唐小棠", aff_x, "bond_xiaotang_80_done"],
		["顾云舟", aff_y, "bond_yunzhou_80_done"],
	]:
		if int(bp[1]) >= 80 or bool(flags.get(str(bp[2]), false)):
			badges.append("%s·情深80" % str(bp[0]))
			has_80_bond = true
	var ng := NgPlus.load_legacy()
	if int(ng.get("tower_oath_clears", 0)) > 0:
		badges.append("★ 青城破境剑")
	elif int(ng.get("tower_clears", 0)) > 0:
		badges.append("★ 青城登顶")

	return {
		"primary": primary,
		"endings": rows,
		"unlocked_count": unlocked_cnt,
		"hero_title": _hero_title_from(state, flags, free_practice),
		"talent_name": str(BuildSystem.active_talent_meta(flags).get("name", "武学通才")),
		"top_comp": top_comp,
		"arts_won": arts_won,
		"rival_won": bool(flags.get("spar_rival_duel_won", false)),
		"journey_badges": badges,
		"sword_name": str(prof.get("sword_name", "青松木剑")),
		"has_cross_city_seal": has_seal,
		"has_80_bond": has_80_bond,
	}


func open_gallery(session_ref: RefCounted, free_practice: bool, theme_res: Theme = null, start_tab: String = "banter") -> void:
	_session = session_ref
	_free = free_practice
	_tab_id = start_tab if start_tab in ["endings", "cgs", "verdict"] else "banter"
	_beat_idx = 0
	_verdict_mbti_expanded = false
	if theme_res != null:
		theme = theme_res
	var st := _current_state()
	var fl := _flags_of(st, _free)
	fl["ending_gallery_seen"] = true
	_eval_data = evaluate_endings(st, _free)
	var persona_ref: RefCounted = null
	var chronicle_ref: RefCounted = null
	if _session != null:
		var pv: Variant = _session.get("persona_state")
		if pv is RefCounted:
			persona_ref = pv as RefCounted
		var cv: Variant = _session.get("chronicle_ledger")
		if cv is RefCounted:
			chronicle_ref = cv as RefCounted
	_verdict_data = VerdictGenCls.generate(st, persona_ref, chronicle_ref)
	if not _free and (bool(fl.get("journey_completed", false)) or bool(fl.get("ch3_north_pass_won", false))):
		NgPlus.record_verdict(_verdict_data)
	_selected_ending_id = str((_eval_data.get("primary", {}) as Dictionary).get("id", "ending_depart_shu"))
	_banter_beats = _build_banter_beats(_eval_data)
	_build_ui()
	WuxiaUiSfx.play(self, "page_turn", -6.0)


func _current_state() -> Dictionary:
	if not _free and _session != null:
		var sv: Variant = _session.get("state")
		if sv is Dictionary:
			return sv as Dictionary
	return {}


func _open_jianxin_poster() -> void:
	var old_ov := get_node_or_null("WuxiaJianxinPosterOverlay")
	if is_instance_valid(old_ov):
		old_ov.queue_free()
	var persona_ref: RefCounted = null
	var chronicle_ref: RefCounted = null
	if _session != null:
		var pv: Variant = _session.get("persona_state")
		if pv is RefCounted:
			persona_ref = pv as RefCounted
		var cv: Variant = _session.get("chronicle_ledger")
		if cv is RefCounted:
			chronicle_ref = cv as RefCounted
	var pov := PosterOverlayCls.new()
	add_child(pov)
	pov.open_poster(_current_state(), persona_ref, chronicle_ref, theme)


func _build_banter_beats(ev: Dictionary) -> Array[Dictionary]:
	var htitle := str(ev.get("hero_title", "初入蜀山"))
	var tname := str(ev.get("talent_name", "武学通才"))
	var top_c := str(ev.get("top_comp", "沈听岚"))
	var rival_won := bool(ev.get("rival_won", false))
	var rival_line := "连青城陆沉舟都服了你的定锋剑，下山再无外敌敢小瞧咱们山门！" if rival_won else "明天过山门石阶之后，青城那小子迟早还会找来比剑，咱们随时迎战！"
	var beats: Array[Dictionary] = [
		{
			"who_id": "tinglan",
			"who_name": "沈听岚",
			"exprs": {"jiang": "happy", "tinglan": "shy", "xiaotang": "happy", "yunzhou": "happy"},
			"emotes": {"tinglan": "heart"},
			"text": "炉上夜茶温好了。这三日大家都在称呼「%s」了——眼见声名渐起，下山过险时可千万莫忘收手护步。" % htitle,
		},
		{
			"who_id": "xiaotang",
			"who_name": "唐小棠",
			"exprs": {"jiang": "happy", "tinglan": "happy", "xiaotang": "happy", "yunzhou": "happy"},
			"emotes": {"xiaotang": "music"},
			"text": "师兄有「%s」这番本领，练功炼药又稳又快！回春草露我都分装进大青瓶里塞进行囊啦！" % tname,
		},
		{
			"who_id": "yunzhou",
			"who_name": "顾云舟",
			"exprs": {"jiang": "proud", "tinglan": "serious", "xiaotang": "happy", "yunzhou": "happy"},
			"emotes": {"yunzhou": "sparkle"},
			"text": "锦官与钱塘渡口的路线图都备妥当了！%s，明日辰时三刻咱们便一同启程。" % rival_line,
		},
		{
			"who_id": "jiang",
			"who_name": "江砚秋",
			"exprs": {"jiang": "proud", "tinglan": "shy", "xiaotang": "happy", "yunzhou": "happy"},
			"emotes": {"jiang": "qi"},
			"text": "有听岚、小棠、云舟同行（最放心不下的是%s的托付），这一碗蜀山夜茶喝尽——明日天亮，咱们正式踏入江湖！" % top_c,
		},
	]
	var badges: Array = ev.get("journey_badges", []) as Array
	var has_seal := bool(ev.get("has_cross_city_seal", false))
	var has_bond80 := bool(ev.get("has_80_bond", false))
	if not badges.is_empty() or has_seal or has_bond80:
		var sw := str(ev.get("sword_name", "青松木剑"))
		var extra_parts: Array[String] = []
		if has_seal:
			extra_parts.append("又携「双城合璧印」串起成都杭州旧约")
		if has_bond80:
			extra_parts.append("与%s情深意笃早已破境相知" % top_c)
		if extra_parts.is_empty():
			extra_parts.append("行囊中已有 %d 枚神兵名号印记" % badges.size())
		beats.append({
			"who_id": "yunzhou",
			"who_name": "顾云舟",
			"exprs": {"jiang": "proud", "tinglan": "happy", "xiaotang": "happy", "yunzhou": "proud"},
			"emotes": {"jiang": "sparkle", "tinglan": "heart", "xiaotang": "music", "yunzhou": "sparkle"},
			"text": "顾云舟轻敲折扇笑道：「今晚桌上还摆着名剑「%s」，%s——这一趟出蜀入江湖，必是名动西南江南的盛事！」" % [sw, "，".join(extra_parts)],
		})
	var row_map := {}
	for er: Dictionary in ev.get("endings", []) as Array:
		row_map[str(er.get("id", ""))] = bool(er.get("unlocked", false))
	if bool(row_map.get("ending_tianheng_mirror", false)):
		beats.append({
			"who_id": "tinglan",
			"who_name": "沈听岚",
			"exprs": {"jiang": "proud", "tinglan": "happy", "xiaotang": "happy", "yunzhou": "proud"},
			"emotes": {"jiang": "qi", "tinglan": "sparkle", "xiaotang": "heart", "yunzhou": "sparkle"},
			"text": "天衡绝顶大阵已破、林祝二位姑娘的百年宿怨也算有了交代；哪怕世间尚有莫笑生与萧止戈那样的悲凉残影，咱们的剑依然只为守住眼前活人而出！",
		})
	return beats


func _pill_style(bg: Color, brd: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = brd
	s.set_border_width_all(2)
	s.set_corner_radius_all(8)
	s.set_content_margin_all(10)
	return s


func _build_ui() -> void:
	for ch: Node in get_children():
		ch.queue_free()
	_actor_nodes.clear()
	_card_buttons.clear()

	var stage := Control.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.clip_contents = true
	add_child(stage)

	var bg := TextureRect.new()
	bg.texture = TEX_BG
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(bg)

	var warm_tint := ColorRect.new()
	warm_tint.color = Color(0.14, 0.09, 0.05, 0.54)
	warm_tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	warm_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(warm_tint)

	var dof_bg := XiakeCharacterActor.create_theater_dof_backdrop("stroll_corridor", "night", "frost")
	stage.add_child(dof_bg)

	# Top Bar
	var top_bar := HBoxContainer.new()
	top_bar.anchor_left = 0.0
	top_bar.anchor_right = 1.0
	top_bar.offset_left = 28
	top_bar.offset_right = -28
	top_bar.offset_top = 18
	top_bar.offset_bottom = 60
	top_bar.add_theme_constant_override("separation", 10)
	stage.add_child(top_bar)

	var hdr_l := Label.new()
	hdr_l.text = "蜀山 · 下山前夜与江湖结局画卷（已解锁 %d / %d 结局）" % [int(_eval_data.get("unlocked_count", 1)), ENDING_DEFS.size()]
	hdr_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_l.clip_text = true
	hdr_l.add_theme_font_size_override("font_size", 18)
	hdr_l.add_theme_color_override("font_color", GOLD_BRIGHT)
	top_bar.add_child(hdr_l)

	_tab_banter_btn = Button.new()
	_tab_banter_btn.name = "EndingTabBanterBtn"
	_tab_banter_btn.text = "同门围炉茶话"
	_tab_banter_btn.custom_minimum_size = Vector2(132, 36)
	_tab_banter_btn.pressed.connect(func() -> void: _switch_tab("banter"))
	top_bar.add_child(_tab_banter_btn)

	_tab_scroll_btn = Button.new()
	_tab_scroll_btn.name = "EndingTabScrollBtn"
	_tab_scroll_btn.text = "八大江湖结局画卷"
	_tab_scroll_btn.custom_minimum_size = Vector2(146, 36)
	_tab_scroll_btn.pressed.connect(func() -> void: _switch_tab("endings"))
	top_bar.add_child(_tab_scroll_btn)

	_tab_cg_btn = Button.new()
	_tab_cg_btn.name = "EndingTabCgGalleryBtn"
	_tab_cg_btn.text = "江湖名画卷"
	_tab_cg_btn.custom_minimum_size = Vector2(118, 36)
	_tab_cg_btn.pressed.connect(func() -> void: _switch_tab("cgs"))
	top_bar.add_child(_tab_cg_btn)

	_tab_verdict_btn = Button.new()
	_tab_verdict_btn.name = "EndingTabVerdictBtn"
	_tab_verdict_btn.text = "江湖判词"
	_tab_verdict_btn.custom_minimum_size = Vector2(120, 36)
	_tab_verdict_btn.pressed.connect(func() -> void: _switch_tab("verdict"))
	top_bar.add_child(_tab_verdict_btn)

	var camp_btn := Button.new()
	camp_btn.name = "PreviewPromiseCampBtn"
	camp_btn.text = "第七章承诺场"
	camp_btn.custom_minimum_size = Vector2(124, 36)
	camp_btn.pressed.connect(func() -> void: promise_camp_preview_requested.emit())
	top_bar.add_child(camp_btn)

	var close_btn := Button.new()
	close_btn.name = "CloseEndingGalleryButton"
	close_btn.text = "收起画卷 [Esc]"
	close_btn.custom_minimum_size = Vector2(126, 36)
	close_btn.add_theme_stylebox_override("normal", _pill_style(CRIMSON, GOLD_BRIGHT))
	close_btn.add_theme_stylebox_override("hover", _pill_style(CRIMSON.lightened(0.1), GOLD_BRIGHT))
	close_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	close_btn.pressed.connect(func() -> void: closed.emit())
	top_bar.add_child(close_btn)

	# View 1: 4-Character Tea Banter Stage
	_banter_root = Control.new()
	_banter_root.name = "EndingBanterStage"
	_banter_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_banter_root.offset_top = 70
	_banter_root.mouse_filter = Control.MOUSE_FILTER_PASS
	stage.add_child(_banter_root)

	var cast_cfg := [
		["jiang", TEX_JIANG, true, 0.03, 0.27],
		["tinglan", TEX_TINGLAN, false, 0.27, 0.51],
		["xiaotang", TEX_XIAOTANG, false, 0.51, 0.75],
		["yunzhou", TEX_YUNZHOU, false, 0.75, 0.98],
	]
	for cc: Array in cast_cfg:
		var cid := str(cc[0])
		var act := XiakeCharacterActor.new()
		act.name = "EndingActor_" + cid
		act.anchor_left = float(cc[3])
		act.anchor_right = float(cc[4])
		act.anchor_top = 0.0
		act.anchor_bottom = 1.0
		act.offset_top = 6.0
		act.offset_bottom = -184.0
		act.mouse_filter = Control.MOUSE_FILTER_IGNORE
		act.configure(cid, cc[1] as Texture2D, bool(cc[2]))
		act.set_framing_mode("bust_closeup")
		act.set_environment_lighting("stroll_corridor", "night", "frost")
		_banter_root.add_child(act)
		_actor_nodes[cid] = act

	var bub := _BanterBottomScroll.new()
	_banter_scroll = bub
	bub.name = "EndingBanterBubble"
	bub.anchor_left = 0.0
	bub.anchor_right = 1.0
	bub.anchor_top = 1.0
	bub.anchor_bottom = 1.0
	bub.offset_left = 48.0
	bub.offset_right = -48.0
	bub.offset_top = -178.0
	bub.offset_bottom = -12.0
	bub.scroll_clicked.connect(_advance_banter)
	_banter_root.add_child(bub)

	var bm := MarginContainer.new()
	bm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bm.mouse_filter = Control.MOUSE_FILTER_PASS
	bm.add_theme_constant_override("margin_left", 28)
	bm.add_theme_constant_override("margin_right", 28)
	bm.add_theme_constant_override("margin_top", 24)
	bm.add_theme_constant_override("margin_bottom", 12)
	bub.add_child(bm)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 6)
	bm.add_child(bv)

	_speaker_lbl = Label.new()
	_speaker_lbl.add_theme_font_size_override("font_size", 18)
	_speaker_lbl.add_theme_color_override("font_color", CRIMSON)
	bv.add_child(_speaker_lbl)

	_banter_text_lbl = Label.new()
	_banter_text_lbl.name = "EndingBanterText"
	_banter_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banter_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_banter_text_lbl.add_theme_font_size_override("font_size", 19)
	_banter_text_lbl.add_theme_color_override("font_color", INK)
	bv.add_child(_banter_text_lbl)

	var bfoot := HBoxContainer.new()
	bfoot.alignment = BoxContainer.ALIGNMENT_END
	bfoot.add_theme_constant_override("separation", 10)
	bv.add_child(bfoot)

	_next_beat_btn = Button.new()
	_next_beat_btn.name = "EndingBanterNextBtn"
	_next_beat_btn.custom_minimum_size = Vector2(180, 32)
	_next_beat_btn.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD))
	_next_beat_btn.add_theme_stylebox_override("hover", _pill_style(JADE.lightened(0.08), GOLD_BRIGHT))
	_next_beat_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	_next_beat_btn.pressed.connect(func() -> void: _advance_banter())
	bfoot.add_child(_next_beat_btn)

	# View 2: 8-Ending Water-Ink Gallery
	_scroll_root = Control.new()
	_scroll_root.name = "EndingScrollGallery"
	_scroll_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scroll_root.offset_top = 74
	stage.add_child(_scroll_root)

	var sc_panel := PanelContainer.new()
	sc_panel.anchor_left = 0.04
	sc_panel.anchor_right = 0.96
	sc_panel.anchor_top = 0.02
	sc_panel.anchor_bottom = 0.96
	sc_panel.add_theme_stylebox_override("panel", _pill_style(Color(0.96, 0.93, 0.86, 0.97), Color("#8e754f")))
	_scroll_root.add_child(sc_panel)

	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 12)
	sc_panel.add_child(sv)

	var pri_box := PanelContainer.new()
	pri_box.name = "PrimaryEndingCard"
	pri_box.add_theme_stylebox_override("panel", _pill_style(Color("#e8dec8"), GOLD))
	sv.add_child(pri_box)

	var pri_row := HBoxContainer.new()
	pri_row.add_theme_constant_override("separation", 14)
	pri_box.add_child(pri_row)

	_ending_cg_frame = PanelContainer.new()
	_ending_cg_frame.name = "EndingCgFrame"
	var vp_gal := get_viewport_rect().size if is_inside_tree() else size
	_ending_cg_frame.custom_minimum_size = Vector2(240, 136) if (vp_gal.x > 0.0 and vp_gal.x < 900.0) else Vector2(320, 168)
	_ending_cg_frame.clip_contents = true
	var cg_style := StyleBoxFlat.new()
	cg_style.bg_color = Color("#241b13")
	cg_style.border_color = GOLD
	cg_style.set_border_width_all(2)
	cg_style.set_corner_radius_all(6)
	cg_style.set_content_margin_all(2)
	_ending_cg_frame.add_theme_stylebox_override("panel", cg_style)
	pri_row.add_child(_ending_cg_frame)

	var cg_canvas := Control.new()
	cg_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cg_canvas.clip_contents = true
	_ending_cg_frame.add_child(cg_canvas)

	_ending_cg_rect = TextureRect.new()
	_ending_cg_rect.name = "EndingCgArtRect"
	_ending_cg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ending_cg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_ending_cg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var init_cg_p := cg_path_for(_selected_ending_id)
	if not init_cg_p.is_empty() and ResourceLoader.exists(init_cg_p):
		_ending_cg_rect.texture = load(init_cg_p) as Texture2D
	cg_canvas.add_child(_ending_cg_rect)

	_ending_cg_lock_veil = ColorRect.new()
	_ending_cg_lock_veil.name = "EndingCgLockVeil"
	_ending_cg_lock_veil.color = Color(0.14, 0.11, 0.08, 0.56)
	_ending_cg_lock_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ending_cg_lock_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ending_cg_lock_veil.visible = false
	cg_canvas.add_child(_ending_cg_lock_veil)

	var seal_badge := PanelContainer.new()
	seal_badge.name = "EndingCgSealBadge"
	seal_badge.anchor_left = 1.0
	seal_badge.anchor_right = 1.0
	seal_badge.anchor_top = 1.0
	seal_badge.anchor_bottom = 1.0
	seal_badge.offset_left = -74
	seal_badge.offset_right = -8
	seal_badge.offset_top = -34
	seal_badge.offset_bottom = -8
	var seal_style := StyleBoxFlat.new()
	seal_style.bg_color = Color("#9a2f22")
	seal_style.border_color = Color("#f4cf7a")
	seal_style.set_border_width_all(1)
	seal_style.set_corner_radius_all(4)
	seal_style.set_content_margin_all(4)
	seal_badge.add_theme_stylebox_override("panel", seal_style)
	cg_canvas.add_child(seal_badge)

	_ending_cg_seal_lbl = Label.new()
	_ending_cg_seal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ending_cg_seal_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ending_cg_seal_lbl.add_theme_font_size_override("font_size", 15)
	_ending_cg_seal_lbl.add_theme_color_override("font_color", Color("#fff6e0"))
	seal_badge.add_child(_ending_cg_seal_lbl)

	_primary_card_lbl = Label.new()
	_primary_card_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_primary_card_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_primary_card_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_primary_card_lbl.add_theme_font_size_override("font_size", 18)
	_primary_card_lbl.add_theme_color_override("font_color", INK)
	pri_row.add_child(_primary_card_lbl)

	var badge_row := HFlowContainer.new()
	badge_row.name = "EndingJourneyBadgesBar"
	badge_row.add_theme_constant_override("h_separation", 8)
	badge_row.add_theme_constant_override("v_separation", 4)
	sv.add_child(badge_row)
	var j_badges: Array = _eval_data.get("journey_badges", []) as Array
	if j_badges.is_empty():
		var b_lbl0 := Label.new()
		b_lbl0.text = "行迹印记：初入江湖 · 行囊待添名器与双城印记"
		b_lbl0.add_theme_font_size_override("font_size", 14)
		b_lbl0.add_theme_color_override("font_color", MUTED)
		badge_row.add_child(b_lbl0)
	else:
		for jb: Variant in j_badges:
			var bp := PanelContainer.new()
			bp.add_theme_stylebox_override("panel", _pill_style(Color("#274d40"), GOLD))
			var bl := Label.new()
			bl.text = str(jb)
			bl.add_theme_font_size_override("font_size", 14)
			bl.add_theme_color_override("font_color", Color("#fff6da"))
			bp.add_child(bl)
			badge_row.add_child(bp)

	var ch2_p := Ch2Dir.load_progress()
	var ch3_p := Ch3Dir.load_progress()
	var ch2_n := Ch2Dir.cleared_count(ch2_p)
	var th_done := Ch2Dir.is_stop_won("ch2_tianheng_summit", ch2_p)
	var ch3_n := Ch3Dir.cleared_count(ch3_p)
	var np_done := Ch3Dir.is_stop_won(str(Ch3Dir.NORTH_PASS_FINALE_STOP["id"]), ch3_p)
	var st_gal: Dictionary = (_session.call("snapshot") as Dictionary) if (_session != null and _session.has_method("snapshot")) else {}
	var ach_sum := AchDir.evaluate_all(st_gal, _free)
	var comp_card := PanelContainer.new()
	comp_card.name = "EndingJourneyCompletionCard"
	comp_card.add_theme_stylebox_override("panel", _pill_style(Color("#e8efe8") if np_done else Color("#efe8da"), GOLD))
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 4)
	comp_card.add_child(cv)
	var chdr := Label.new()
	chdr.text = "全篇江湖完结总览：二章三关 %d/3 · 天衡绝顶 %s · 中原三阵 %d/%d · 雁门北关 %s · 成就 %d/%d" % [
		ch2_n,
		"已破" if th_done else "待破",
		ch3_n,
		Ch3Dir.STOPS.size(),
		"已守住" if np_done else "待战",
		int(ach_sum.get("unlocked_count", 0)),
		int(ach_sum.get("total", 0)),
	]
	chdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chdr.add_theme_font_size_override("font_size", 14)
	chdr.add_theme_color_override("font_color", JADE if np_done else INK)
	cv.add_child(chdr)
	var next_hint_txt := ""
	if ch2_n < 3:
		next_hint_txt = "下一步指引：先由主页「出蜀入江湖」完成成都、杭州、江南古剑坛三关（目前 %d/3）。" % ch2_n
	elif not th_done:
		next_hint_txt = "下一步指引：江湖三关已破！请前往第二章底部挑战「天衡绝顶 · 归寂封剑」终局战。"
	elif ch3_n < Ch3Dir.STOPS.size():
		next_hint_txt = "下一步指引：天衡绝顶既破，可进入「第三章 · 中原武林大会」连战三阵名宿（%d/%d）。" % [ch3_n, Ch3Dir.STOPS.size()]
	elif not np_done:
		next_hint_txt = "下一步指引：中原大会三阵已胜，请挑战第三章末「雁门北关赴援」四人并肩终战！"
	else:
		next_hint_txt = "全篇达成：从蜀山演武、双城历练、天衡绝顶至雁门北关已尽数破关，可点下方群像释怀印重温各幕演剧。"
	var next_hint := Label.new()
	next_hint.name = "EndingNextStepHintLabel"
	next_hint.text = next_hint_txt
	next_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	next_hint.add_theme_font_size_override("font_size", 13)
	next_hint.add_theme_color_override("font_color", CRIMSON if not np_done else JADE)
	cv.add_child(next_hint)
	sv.add_child(comp_card)

	var ens_row := HFlowContainer.new()
	ens_row.name = "EndingEnsembleSealRow"
	ens_row.add_theme_constant_override("h_separation", 8)
	ens_row.add_theme_constant_override("v_separation", 4)
	sv.add_child(ens_row)
	var ens_hdr := Label.new()
	ens_hdr.text = "群像释怀印："
	ens_hdr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ens_hdr.add_theme_font_size_override("font_size", 14)
	ens_hdr.add_theme_color_override("font_color", CRIMSON)
	ens_row.add_child(ens_hdr)
	var viewed_scenes: Array = AchDir.load_records().get("theatre_scenes_viewed", []) as Array
	for es_spec: Dictionary in ENSEMBLE_SEALS:
		var es_id := str(es_spec["id"])
		var sc_id := str(es_spec["scene_id"])
		var seen_ok := _free or (sc_id in viewed_scenes)
		var sbtn := Button.new()
		sbtn.name = "EndingEnsembleSealBtn_" + es_id
		sbtn.text = ("★ " if seen_ok else "◇ ") + str(es_spec["seal"]) + " ▶"
		sbtn.custom_minimum_size = Vector2(138, 28)
		sbtn.add_theme_font_size_override("font_size", 14)
		sbtn.add_theme_stylebox_override("normal", _pill_style(Color("#274d40") if seen_ok else Color("#352d24"), GOLD_BRIGHT if seen_ok else GOLD))
		sbtn.add_theme_stylebox_override("hover", _pill_style(Color("#326453"), GOLD_BRIGHT))
		sbtn.add_theme_color_override("font_color", Color("#fff6da") if seen_ok else Color("#d2c4a8"))
		sbtn.pressed.connect(func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			ensemble_replay_requested.emit(sc_id)
		)
		ens_row.add_child(sbtn)

	var clos_row := HFlowContainer.new()
	clos_row.name = "EndingClosureEpilogueRow"
	clos_row.add_theme_constant_override("h_separation", 8)
	clos_row.add_theme_constant_override("v_separation", 4)
	sv.add_child(clos_row)
	var clos_hdr := Label.new()
	clos_hdr.text = "收束尾声："
	clos_hdr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	clos_hdr.add_theme_font_size_override("font_size", 14)
	clos_hdr.add_theme_color_override("font_color", CRIMSON)
	clos_row.add_child(clos_hdr)
	for ce_d: Dictionary in CLOSURE_EPILOGUES:
		var ce_id := str(ce_d.get("id", ""))
		var ce_sc := str(ce_d.get("scene_id", ""))
		var ce_seen := _free or (ce_sc in viewed_scenes)
		var cbtn := Button.new()
		cbtn.name = "EndingClosureBtn_" + ce_id
		cbtn.text = ("★ " if ce_seen else "◆ ") + str(ce_d.get("label", "")) + " ▶"
		cbtn.custom_minimum_size = Vector2(146, 28)
		cbtn.add_theme_font_size_override("font_size", 14)
		cbtn.add_theme_stylebox_override("normal", _pill_style(Color("#4c2327") if ce_seen else Color("#3a2b24"), GOLD_BRIGHT if ce_seen else GOLD))
		cbtn.add_theme_stylebox_override("hover", _pill_style(Color("#662f34"), GOLD_BRIGHT))
		cbtn.add_theme_color_override("font_color", Color("#fff6da") if ce_seen else Color("#d2c4a8"))
		cbtn.pressed.connect(func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			ensemble_replay_requested.emit(ce_sc)
		)
		clos_row.add_child(cbtn)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	sv.add_child(grid)

	for row_d: Dictionary in (_eval_data.get("endings", []) as Array):
		var eid := str(row_d["id"])
		var unlocked := bool(row_d.get("unlocked", false))
		var cb := Button.new()
		cb.name = "EndingCard_" + eid
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cb.text = "【%s】%s\n\n%s\n%s" % [
			str(row_d["seal"]),
			str(row_d["title"]),
			("★ 已达成" if unlocked else "未解锁条件：" + str(row_d["req_desc"])),
			str(row_d["poem"]) if unlocked else "",
		]
		cb.add_theme_font_size_override("font_size", 15)
		cb.pressed.connect(func() -> void:
			_selected_ending_id = eid
			_refresh_endings_panel()
			WuxiaUiSfx.play(self, "page_turn", -7.0)
		)
		grid.add_child(cb)
		_card_buttons[eid] = cb

	_build_cg_gallery_tab(stage)
	_build_verdict_tab(stage)
	_switch_tab(_tab_id)
	_apply_banter_beat(0, false)
	_refresh_endings_panel()
	_refresh_cg_gallery()


func _is_story_cg_unlocked(spec: Dictionary) -> bool:
	if _free or _session == null:
		return true
	var uflags: Array = spec.get("unlock_flags", []) as Array
	if uflags.is_empty():
		return true
	var fl := _flags_of(_current_state(), false)
	for fk: Variant in uflags:
		if bool(fl.get(str(fk), false)):
			return true
	return false


func _build_cg_gallery_tab(stage: Control) -> void:
	_cg_gallery_root = Control.new()
	_cg_gallery_root.name = "EndingCgShowcaseGallery"
	_cg_gallery_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cg_gallery_root.offset_top = 74
	stage.add_child(_cg_gallery_root)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.04
	panel.anchor_right = 0.96
	panel.anchor_top = 0.02
	panel.anchor_bottom = 0.96
	panel.add_theme_stylebox_override("panel", _pill_style(Color(0.96, 0.93, 0.86, 0.97), Color("#8e754f")))
	_cg_gallery_root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var top_split := HBoxContainer.new()
	top_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	top_split.add_theme_constant_override("separation", 14)
	vbox.add_child(top_split)

	var preview_frame := PanelContainer.new()
	preview_frame.name = "CgShowcasePreviewFrame"
	preview_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_frame.clip_contents = true
	preview_frame.add_theme_stylebox_override("panel", _pill_style(Color("#1c1712"), GOLD))
	top_split.add_child(preview_frame)

	var pv_wrap := Control.new()
	pv_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pv_wrap.clip_contents = true
	preview_frame.add_child(pv_wrap)

	_cg_main_rect = TextureRect.new()
	_cg_main_rect.name = "CgShowcaseMainRect"
	_cg_main_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cg_main_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cg_main_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pv_wrap.add_child(_cg_main_rect)

	_cg_main_veil = ColorRect.new()
	_cg_main_veil.color = Color(0.10, 0.08, 0.06, 0.54)
	_cg_main_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cg_main_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cg_main_veil.visible = false
	pv_wrap.add_child(_cg_main_veil)

	var info_col := VBoxContainer.new()
	info_col.custom_minimum_size = Vector2(280, 0)
	info_col.add_theme_constant_override("separation", 10)
	top_split.add_child(info_col)

	_cg_main_title_lbl = Label.new()
	_cg_main_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cg_main_title_lbl.add_theme_font_size_override("font_size", 20)
	_cg_main_title_lbl.add_theme_color_override("font_color", INK)
	info_col.add_child(_cg_main_title_lbl)

	_cg_main_desc_lbl = Label.new()
	_cg_main_desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cg_main_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cg_main_desc_lbl.add_theme_font_size_override("font_size", 16)
	_cg_main_desc_lbl.add_theme_color_override("font_color", MUTED)
	info_col.add_child(_cg_main_desc_lbl)

	var fs_btn := Button.new()
	fs_btn.name = "CgFullscreenBtn"
	fs_btn.text = "全屏赏画"
	fs_btn.custom_minimum_size = Vector2(0, 40)
	fs_btn.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD_BRIGHT))
	fs_btn.add_theme_stylebox_override("hover", _pill_style(JADE.lightened(0.08), GOLD_BRIGHT))
	fs_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	fs_btn.pressed.connect(_open_cg_lightbox)
	info_col.add_child(fs_btn)

	var thumb_sc := ScrollContainer.new()
	thumb_sc.name = "CgThumbScroll"
	thumb_sc.custom_minimum_size = Vector2(0, 108)
	thumb_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	thumb_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vbox.add_child(thumb_sc)

	var thumb_row := HBoxContainer.new()
	thumb_row.custom_minimum_size = Vector2(0, 94)
	thumb_row.add_theme_constant_override("separation", 8)
	thumb_sc.add_child(thumb_row)
	_cg_thumb_btns.clear()
	for spec: Dictionary in STORY_CG_GALLERY:
		var cgid := str(spec["id"])
		var tb := Button.new()
		tb.name = "CgThumbBtn_" + cgid
		tb.custom_minimum_size = Vector2(92, 90)
		tb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tb.text = "【%s】\n%s" % [str(spec["seal"]), str(spec["title"]).split(" · ")[0]]
		tb.add_theme_font_size_override("font_size", 14)
		tb.pressed.connect(func() -> void:
			_selected_cg_id = cgid
			_refresh_cg_gallery()
			WuxiaUiSfx.play(self, "page_turn", -7.0)
		)
		thumb_row.add_child(tb)
		_cg_thumb_btns[cgid] = tb

	# Fullscreen lightbox overlay (hidden until CgFullscreenBtn pressed)
	_cg_lightbox = PanelContainer.new()
	_cg_lightbox.name = "CgLightboxOverlay"
	_cg_lightbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cg_lightbox.mouse_filter = Control.MOUSE_FILTER_STOP
	_cg_lightbox.z_index = 20
	_cg_lightbox.visible = false
	_cg_lightbox.add_theme_stylebox_override("panel", _pill_style(Color(0.03, 0.03, 0.03, 0.96), GOLD))
	stage.add_child(_cg_lightbox)

	var lb_box := Control.new()
	lb_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cg_lightbox.add_child(lb_box)

	_cg_lightbox_rect = TextureRect.new()
	_cg_lightbox_rect.name = "CgLightboxArtRect"
	_cg_lightbox_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cg_lightbox_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cg_lightbox_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lb_box.add_child(_cg_lightbox_rect)

	_cg_lightbox_title = Label.new()
	_cg_lightbox_title.anchor_left = 0.03
	_cg_lightbox_title.anchor_top = 0.03
	_cg_lightbox_title.add_theme_font_size_override("font_size", 20)
	_cg_lightbox_title.add_theme_color_override("font_color", GOLD_BRIGHT)
	lb_box.add_child(_cg_lightbox_title)

	var lb_cls := Button.new()
	lb_cls.name = "CgLightboxCloseBtn"
	lb_cls.text = "退出全屏 [Esc]"
	lb_cls.anchor_left = 1.0
	lb_cls.anchor_right = 1.0
	lb_cls.offset_left = -168
	lb_cls.offset_right = -24
	lb_cls.offset_top = 20
	lb_cls.offset_bottom = 58
	lb_cls.add_theme_stylebox_override("normal", _pill_style(CRIMSON, GOLD_BRIGHT))
	lb_cls.add_theme_color_override("font_color", Color("#fff8e4"))
	lb_cls.pressed.connect(_close_cg_lightbox)
	lb_box.add_child(lb_cls)


func _refresh_cg_gallery() -> void:
	var sel_spec := STORY_CG_GALLERY[0]
	for spec: Dictionary in STORY_CG_GALLERY:
		var cgid := str(spec["id"])
		var is_sel := (cgid == _selected_cg_id)
		var unlocked := _is_story_cg_unlocked(spec)
		if is_sel:
			sel_spec = spec
		var tb := _cg_thumb_btns.get(cgid) as Button
		if is_instance_valid(tb):
			var bg := Color("#235042") if is_sel else (Color("#e6efe9") if unlocked else Color("#dfd6c3"))
			var brd := GOLD_BRIGHT if is_sel else (JADE if unlocked else Color("#9e927c"))
			tb.add_theme_stylebox_override("normal", _pill_style(bg, brd))
			tb.add_theme_stylebox_override("hover", _pill_style(bg.lightened(0.06), GOLD_BRIGHT))
			tb.add_theme_color_override("font_color", Color("#fff8e4") if is_sel else (INK if unlocked else MUTED))
	var sel_unlocked := _is_story_cg_unlocked(sel_spec)
	var p := str(sel_spec.get("path", ""))
	if is_instance_valid(_cg_main_rect) and not p.is_empty() and ResourceLoader.exists(p):
		_cg_main_rect.texture = load(p) as Texture2D
		if is_inside_tree():
			if _cg_main_tween != null and _cg_main_tween.is_valid():
				_cg_main_tween.kill()
			_cg_main_rect.modulate.a = 0.35
			_cg_main_tween = create_tween()
			_cg_main_tween.tween_property(_cg_main_rect, "modulate:a", 1.0, 0.24)
	if is_instance_valid(_cg_main_veil):
		_cg_main_veil.visible = not sel_unlocked
	if is_instance_valid(_cg_main_title_lbl):
		_cg_main_title_lbl.text = str(sel_spec.get("title", "")) + ("" if sel_unlocked else "（未解锁）")
	if is_instance_valid(_cg_main_desc_lbl):
		_cg_main_desc_lbl.text = "%s\n\n%s" % [str(sel_spec.get("poem", "")), str(sel_spec.get("desc", ""))]


func _open_cg_lightbox() -> void:
	if not is_instance_valid(_cg_lightbox):
		return
	var sel_spec := STORY_CG_GALLERY[0]
	for spec: Dictionary in STORY_CG_GALLERY:
		if str(spec["id"]) == _selected_cg_id:
			sel_spec = spec
			break
	var p := str(sel_spec.get("path", ""))
	if is_instance_valid(_cg_lightbox_rect) and ResourceLoader.exists(p):
		_cg_lightbox_rect.texture = load(p) as Texture2D
	if is_instance_valid(_cg_lightbox_title):
		_cg_lightbox_title.text = str(sel_spec.get("title", ""))
	_cg_lightbox.visible = true
	WuxiaUiSfx.play(self, "page_turn", -6.0)


func _close_cg_lightbox() -> void:
	if is_instance_valid(_cg_lightbox):
		_cg_lightbox.visible = false


func _build_verdict_tab(stage: Control) -> void:
	_verdict_root = Control.new()
	_verdict_root.name = "EndingVerdictTabRoot"
	_verdict_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_verdict_root.offset_top = 74
	stage.add_child(_verdict_root)

	if _verdict_data.is_empty():
		_verdict_data = VerdictGenCls.generate(_current_state(), null, null)
	var is_cold := str(_verdict_data.get("theme_tone", "warm_gold")) == "cold_ink"
	var bg_col := Color(0.14, 0.16, 0.19, 0.97) if is_cold else Color(0.96, 0.93, 0.85, 0.97)
	var brd_col := Color("#8899aa") if is_cold else Color("#9e7936")
	var title_col := Color("#dfe8f2") if is_cold else CRIMSON
	var body_col := Color("#cfd8e2") if is_cold else INK
	var sub_col := Color("#9fb0c2") if is_cold else MUTED

	var outer := PanelContainer.new()
	outer.name = "VerdictScrollFrame"
	outer.anchor_left = 0.05
	outer.anchor_right = 0.95
	outer.anchor_top = 0.02
	outer.anchor_bottom = 0.96
	outer.add_theme_stylebox_override("panel", _pill_style(bg_col, brd_col))
	_verdict_root.add_child(outer)

	var sc := ScrollContainer.new()
	sc.name = "VerdictScrollContainer"
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(sc)
	_verdict_scroll = sc

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 10)
	sc.add_child(vb)

	var fin_d: Dictionary = _verdict_data.get("final_ending", {}) as Dictionary
	var per_d: Dictionary = _verdict_data.get("persona", {}) as Dictionary
	var orig_d: Dictionary = _verdict_data.get("origin", {}) as Dictionary
	var sw_d: Dictionary = _verdict_data.get("sword_heart", {}) as Dictionary
	var rom_d: Dictionary = _verdict_data.get("romance", {}) as Dictionary
	var harm_d: Dictionary = _verdict_data.get("harms_caused", {}) as Dictionary
	var saved_arr: Array = _verdict_data.get("saved_people", []) as Array
	var dec_arr: Array = _verdict_data.get("key_decisions", []) as Array
	var hl_arr: Array = _verdict_data.get("highlights", []) as Array

	var top_title := Label.new()
	top_title.name = "VerdictTopTitle"
	top_title.text = "【江湖判词】%s · %s" % [str(fin_d.get("title", "《剑心归真》")), str(per_d.get("title", "初入江湖客"))]
	top_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top_title.add_theme_font_size_override("font_size", 20)
	top_title.add_theme_color_override("font_color", title_col)
	vb.add_child(top_title)

	var poem_lbl := Label.new()
	poem_lbl.name = "VerdictPoemLbl"
	poem_lbl.text = str(_verdict_data.get("verdict_poem", ""))
	poem_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	poem_lbl.add_theme_font_size_override("font_size", 17)
	poem_lbl.add_theme_color_override("font_color", body_col)
	vb.add_child(poem_lbl)

	var poster_row := HBoxContainer.new()
	poster_row.add_theme_constant_override("separation", 10)
	vb.add_child(poster_row)
	var poster_btn := Button.new()
	poster_btn.name = "OpenJianxinPosterBtn"
	poster_btn.text = "★ 生成 3:4 剑心判词签（小红书晒图 PNG）"
	poster_btn.custom_minimum_size = Vector2(300, 40)
	poster_btn.focus_mode = Control.FOCUS_ALL
	poster_btn.add_theme_font_size_override("font_size", 15)
	poster_btn.add_theme_stylebox_override("normal", _pill_style(CRIMSON, GOLD_BRIGHT))
	poster_btn.add_theme_stylebox_override("hover", _pill_style(CRIMSON.lightened(0.08), GOLD_BRIGHT))
	for pck: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		poster_btn.add_theme_color_override(pck, Color("#fff8e4"))
	poster_btn.pressed.connect(_open_jianxin_poster)
	poster_row.add_child(poster_btn)

	var saved_txt := "、".join(saved_arr) if not saved_arr.is_empty() else "本局行迹尚短，尚未载入具名所救百姓。"
	var imp_d: Dictionary = _verdict_data.get("sword_imprints", {}) as Dictionary
	var imp_stamps: Array = imp_d.get("stamps", []) as Array
	var imp_body := str(imp_d.get("summary", "本局未录逐拍问剑印记，唯凭手中青锋走过山水。"))
	if not imp_stamps.is_empty():
		imp_body += "\n" + "\n".join(imp_stamps)
	var rows := [
		["一 · 凡人出身", str(orig_d.get("text", ""))],
		["二 · 武学经历", str(_verdict_data.get("martial_journey", ""))],
		["三 · 剑心立场", str(sw_d.get("text", ""))],
		["四 · 江湖人格与三期轨迹", "称号：【%s】\n%s" % [str(per_d.get("title", "")), str(per_d.get("phase_arc", ""))]],
		["五 · 重要决定（真实账本）", "\n".join(dec_arr)],
		["六 · 同伴关系与去向", str(_verdict_data.get("companions", ""))],
		["七 · 情缘归宿", str(rom_d.get("text", ""))],
		["八 · 所救之人", saved_txt],
		["九 · 曾经造成的伤害", str(harm_d.get("summary", ""))],
		["十 · 最大遗憾", str(_verdict_data.get("deepest_regret", ""))],
		["十一 · 人生高光", "\n".join(hl_arr)],
		["十二 · 此世剑印（实战成名剑风）", imp_body],
		["十三 · 最终结局", "%s（%s）\n%s" % [str(fin_d.get("title", "")), str(fin_d.get("badge", "")), str(fin_d.get("others", ""))]],
	]
	for pair: Array in rows:
		var card := PanelContainer.new()
		var c_bg := Color(0.20, 0.23, 0.27, 0.92) if is_cold else Color(0.99, 0.97, 0.92, 0.92)
		var c_st := _pill_style(c_bg, brd_col)
		c_st.set_border_width_all(1)
		card.add_theme_stylebox_override("panel", c_st)
		vb.add_child(card)
		var cb := VBoxContainer.new()
		cb.add_theme_constant_override("separation", 4)
		card.add_child(cb)
		var hl := Label.new()
		hl.text = str(pair[0])
		hl.add_theme_font_size_override("font_size", 16)
		hl.add_theme_color_override("font_color", title_col)
		cb.add_child(hl)
		var bl := Label.new()
		bl.text = str(pair[1])
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bl.add_theme_font_size_override("font_size", 15)
		bl.add_theme_color_override("font_color", body_col)
		cb.add_child(bl)

	var mbti_box := HBoxContainer.new()
	vb.add_child(mbti_box)
	_verdict_mbti_btn = Button.new()
	_verdict_mbti_btn.name = "VerdictMbtiToggleBtn"
	_verdict_mbti_btn.text = "展开江湖心性注脚（可选） ▼"
	_verdict_mbti_btn.custom_minimum_size = Vector2(260, 34)
	_verdict_mbti_btn.add_theme_stylebox_override("normal", _pill_style(Color("#2a4a3d") if not is_cold else Color("#2f3b48"), brd_col))
	_verdict_mbti_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	_verdict_mbti_btn.pressed.connect(func() -> void:
		_verdict_mbti_expanded = not _verdict_mbti_expanded
		if is_instance_valid(_verdict_mbti_lbl):
			_verdict_mbti_lbl.visible = _verdict_mbti_expanded
		if is_instance_valid(_verdict_mbti_btn):
			_verdict_mbti_btn.text = "收起江湖心性注脚 ▲" if _verdict_mbti_expanded else "展开江湖心性注脚（可选） ▼"
	)
	mbti_box.add_child(_verdict_mbti_btn)

	_verdict_mbti_lbl = Label.new()
	_verdict_mbti_lbl.name = "VerdictMbtiFootnoteLbl"
	_verdict_mbti_lbl.text = str(per_d.get("mbti_note", ""))
	_verdict_mbti_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_verdict_mbti_lbl.visible = false
	_verdict_mbti_lbl.add_theme_font_size_override("font_size", 15)
	_verdict_mbti_lbl.add_theme_color_override("font_color", sub_col)
	vb.add_child(_verdict_mbti_lbl)

	var hist_card := PanelContainer.new()
	hist_card.name = "VerdictHistoryCard"
	var h_bg := Color(0.20, 0.23, 0.27, 0.92) if is_cold else Color(0.99, 0.97, 0.92, 0.92)
	var h_st := _pill_style(h_bg, brd_col)
	h_st.set_border_width_all(1)
	hist_card.add_theme_stylebox_override("panel", h_st)
	vb.add_child(hist_card)
	var h_vb := VBoxContainer.new()
	h_vb.add_theme_constant_override("separation", 4)
	hist_card.add_child(h_vb)
	var h_hdr := Label.new()
	h_hdr.text = "十三 · 历次通关判词留档"
	h_hdr.add_theme_font_size_override("font_size", 16)
	h_hdr.add_theme_color_override("font_color", title_col)
	h_vb.add_child(h_hdr)
	var leg_d := NgPlus.load_legacy(_verdict_legacy_path if not _verdict_legacy_path.is_empty() else NgPlus.LEGACY_PATH)
	var v_hist: Array = leg_d.get("verdict_history", []) as Array
	var hist_lines: Array[String] = []
	var start_hi := v_hist.size() - 1
	var stop_hi := maxi(0, v_hist.size() - 5)
	for hi: int in range(start_hi, stop_hi - 1, -1):
		if hi >= 0 and hi < v_hist.size() and v_hist[hi] is Dictionary:
			var rec_h: Dictionary = v_hist[hi] as Dictionary
			var stance_s := str(rec_h.get("stance", ""))
			var rom_s := str(rec_h.get("romance_summary", ""))
			var extra_s := ""
			if not stance_s.is_empty():
				extra_s += " · 剑心[%s]" % stance_s
			if not rom_s.is_empty():
				extra_s += " · %s" % rom_s
			hist_lines.append("· 第%d次：%s · %s%s" % [
				int(rec_h.get("run_seq", hi + 1)),
				str(rec_h.get("ending_title", "")),
				str(rec_h.get("persona_title", "")),
				extra_s,
			])
	var h_lbl := Label.new()
	h_lbl.name = "VerdictHistoryTextLbl"
	h_lbl.text = "\n".join(hist_lines) if not hist_lines.is_empty() else "本局为初开卷轴，通关第八／九章后将自动留存历次通关判词以供回望对比。"
	h_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h_lbl.add_theme_font_size_override("font_size", 15)
	h_lbl.add_theme_color_override("font_color", body_col)
	h_vb.add_child(h_lbl)

	var insc_lbl := Label.new()
	insc_lbl.name = "VerdictClosingInscriptionLbl"
	insc_lbl.text = str(_verdict_data.get("closing_inscription", "这是江砚秋的一生。\n也是你吗？"))
	insc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	insc_lbl.add_theme_font_size_override("font_size", 20)
	insc_lbl.add_theme_color_override("font_color", title_col)
	vb.add_child(insc_lbl)


func _switch_tab(tid: String) -> void:
	_tab_id = tid if tid in ["endings", "cgs", "verdict"] else "banter"
	if is_instance_valid(_banter_root):
		_banter_root.visible = (_tab_id == "banter")
	if is_instance_valid(_scroll_root):
		_scroll_root.visible = (_tab_id == "endings")
	if is_instance_valid(_cg_gallery_root):
		_cg_gallery_root.visible = (_tab_id == "cgs")
	if is_instance_valid(_verdict_root):
		_verdict_root.visible = (_tab_id == "verdict")
	if is_instance_valid(_tab_banter_btn):
		var on := (_tab_id == "banter")
		_tab_banter_btn.add_theme_stylebox_override("normal", _pill_style(JADE if on else Color("#302820"), GOLD_BRIGHT if on else GOLD))
		_tab_banter_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	if is_instance_valid(_tab_scroll_btn):
		var on2 := (_tab_id == "endings")
		_tab_scroll_btn.add_theme_stylebox_override("normal", _pill_style(JADE if on2 else Color("#302820"), GOLD_BRIGHT if on2 else GOLD))
		_tab_scroll_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	if is_instance_valid(_tab_cg_btn):
		var on3 := (_tab_id == "cgs")
		_tab_cg_btn.add_theme_stylebox_override("normal", _pill_style(JADE if on3 else Color("#302820"), GOLD_BRIGHT if on3 else GOLD))
		_tab_cg_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	if is_instance_valid(_tab_verdict_btn):
		var on4 := (_tab_id == "verdict")
		_tab_verdict_btn.add_theme_stylebox_override("normal", _pill_style(JADE if on4 else Color("#302820"), GOLD_BRIGHT if on4 else GOLD))
		_tab_verdict_btn.add_theme_color_override("font_color", Color("#fff8e4"))
	WuxiaUiSfx.play(self, "page_turn", -7.0)


func _apply_banter_beat(idx: int, play_sfx: bool) -> void:
	if _banter_beats.is_empty():
		return
	_beat_idx = clampi(idx, 0, _banter_beats.size() - 1)
	var b: Dictionary = _banter_beats[_beat_idx]
	var who_id := str(b.get("who_id", "jiang"))
	var exprs := b.get("exprs", {}) as Dictionary
	var emotes := b.get("emotes", {}) as Dictionary
	for cid: String in _actor_nodes.keys():
		var act := _actor_nodes[cid] as XiakeCharacterActor
		if act != null:
			act.set_speaking(cid == who_id)
			act.set_expression(str(exprs.get(cid, "happy")), str(emotes.get(cid, "none")), play_sfx or _beat_idx > 0, false)
	if is_instance_valid(_banter_scroll):
		_banter_scroll.tail_x_frac = float(BANTER_ACTOR_X.get(who_id, 0.50))
		_banter_scroll.queue_redraw()
	if is_instance_valid(_speaker_lbl):
		_speaker_lbl.text = "下山前夜 · 听雨回廊夜茶  —  %s（%d / %d）" % [str(b.get("who_name", "江砚秋")), _beat_idx + 1, _banter_beats.size()]
	if is_instance_valid(_banter_text_lbl):
		_banter_text_lbl.text = str(b.get("text", ""))
	if is_instance_valid(_next_beat_btn):
		_next_beat_btn.text = ("下一位同门说话 (%d/%d) ▶" % [_beat_idx + 1, _banter_beats.size()]) if _beat_idx < _banter_beats.size() - 1 else "转看「八大结局画卷」 ▶"
	if play_sfx:
		var em_s := str(emotes.get(who_id, "sparkle"))
		WuxiaUiSfx.play_for_emote(self, em_s, -7.0)


func _advance_banter() -> void:
	if _beat_idx < _banter_beats.size() - 1:
		_apply_banter_beat(_beat_idx + 1, true)
	else:
		_switch_tab("endings")


func _refresh_endings_panel() -> void:
	var selected := {}
	var pri_id := str((_eval_data.get("primary", {}) as Dictionary).get("id", "ending_depart_shu"))
	for row_d: Dictionary in (_eval_data.get("endings", []) as Array):
		var eid := str(row_d["id"])
		var unlocked := bool(row_d.get("unlocked", false))
		var is_sel := (eid == _selected_ending_id)
		if is_sel:
			selected = row_d
		var cb := _card_buttons.get(eid) as Button
		if cb != null:
			var bg := Color("#235042") if is_sel else (Color("#e6efe9") if unlocked else Color("#dfd6c3"))
			var brd := GOLD_BRIGHT if is_sel else (JADE if unlocked else Color("#9e927c"))
			cb.add_theme_stylebox_override("normal", _pill_style(bg, brd))
			cb.add_theme_stylebox_override("hover", _pill_style(bg.lightened(0.06), GOLD_BRIGHT))
			cb.add_theme_color_override("font_color", Color("#fff8e4") if is_sel else (INK if unlocked else MUTED))
	if not selected.is_empty() and is_instance_valid(_primary_card_lbl):
		var unlocked_sel := bool(selected.get("unlocked", false))
		var pri_tag := "【本周目主线归宿】" if str(selected["id"]) == pri_id else ("【已达成结局分卷】" if unlocked_sel else "【未解锁结局分卷】")
		_primary_card_lbl.text = "%s %s    %s\n%s\n（解锁途径：%s）" % [
			pri_tag,
			str(selected["title"]),
			str(selected["poem"]),
			str(selected["epilogue"]),
			str(selected["req_desc"]),
		]
		if is_instance_valid(_ending_cg_rect):
			var cg_p := cg_path_for(str(selected["id"]))
			var cg_res: Texture2D = (load(cg_p) as Texture2D) if (not cg_p.is_empty() and ResourceLoader.exists(cg_p)) else null
			if cg_res != null:
				_ending_cg_rect.texture = cg_res
		if is_instance_valid(_ending_cg_lock_veil):
			_ending_cg_lock_veil.visible = not unlocked_sel
		if is_instance_valid(_ending_cg_seal_lbl):
			_ending_cg_seal_lbl.text = str(selected.get("seal", "蜀山"))
		if is_instance_valid(_ending_cg_frame) and is_inside_tree():
			if _ending_cg_tween != null and _ending_cg_tween.is_valid():
				_ending_cg_tween.kill()
			_ending_cg_frame.pivot_offset = _ending_cg_frame.size * 0.5
			_ending_cg_frame.modulate.a = 0.35
			_ending_cg_frame.scale = Vector2(0.96, 0.96)
			_ending_cg_tween = create_tween()
			_ending_cg_tween.set_parallel(true)
			_ending_cg_tween.tween_property(_ending_cg_frame, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			_ending_cg_tween.tween_property(_ending_cg_frame, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode == KEY_ESCAPE:
			accept_event()
			if is_instance_valid(_cg_lightbox) and _cg_lightbox.visible:
				_close_cg_lightbox()
			else:
				closed.emit()
		elif ke.keycode in [KEY_TAB, KEY_E, KEY_Q]:
			if _tab_id == "banter":
				_switch_tab("endings")
			elif _tab_id == "endings":
				_switch_tab("cgs")
			elif _tab_id == "cgs":
				_switch_tab("verdict")
			else:
				_switch_tab("banter")
			accept_event()
		elif _tab_id == "verdict" and is_instance_valid(_verdict_scroll):
			var delta := 0
			if ke.keycode == KEY_DOWN:
				delta = 96
			elif ke.keycode == KEY_UP:
				delta = -96
			elif ke.keycode == KEY_PAGEDOWN:
				delta = 320
			elif ke.keycode == KEY_PAGEUP:
				delta = -320
			elif ke.keycode == KEY_HOME:
				_verdict_scroll.scroll_vertical = 0
				accept_event()
				return
			elif ke.keycode == KEY_END:
				_verdict_scroll.scroll_vertical = 99999
				accept_event()
				return
			if delta != 0:
				_verdict_scroll.scroll_vertical = maxi(0, _verdict_scroll.scroll_vertical + delta)
				accept_event()


class _BanterBottomScroll extends Control:
	signal scroll_clicked
	var tail_x_frac: float = 0.15
	var _t: float = 0.0

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			scroll_clicked.emit()
			accept_event()

	func _draw() -> void:
		var w := size.x
		var top_y := 16.0
		var body_h := size.y - top_y - 4.0
		if w < 80.0 or body_h < 40.0:
			return
		var sh_st := StyleBoxFlat.new()
		sh_st.bg_color = Color(0.06, 0.05, 0.03, 0.30)
		sh_st.set_corner_radius_all(10)
		draw_style_box(sh_st, Rect2(8.0, top_y + 4.0, w - 12.0, body_h))
		var bub_st := StyleBoxFlat.new()
		bub_st.bg_color = Color("#fdfaf2")
		bub_st.border_color = Color("#241c16")
		bub_st.set_border_width_all(2)
		bub_st.set_corner_radius_all(10)
		draw_style_box(bub_st, Rect2(8.0, top_y, w - 16.0, body_h))
		draw_rect(Rect2(13.0, top_y + 5.0, w - 26.0, body_h - 10.0), Color(0.78, 0.60, 0.28, 0.42), false, 1.0)
		draw_rect(Rect2(1.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#4a321d"))
		draw_rect(Rect2(1.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#d7b56d"), false, 1.2)
		draw_rect(Rect2(w - 10.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#4a321d"))
		draw_rect(Rect2(w - 10.0, top_y + 8.0, 9.0, body_h - 16.0), Color("#d7b56d"), false, 1.2)
		var tx := clampf(w * tail_x_frac, 64.0, w - 64.0)
		var poly := PackedVector2Array([
			Vector2(tx - 14.0, top_y + 2.0),
			Vector2(tx + 14.0, top_y + 2.0),
			Vector2(tx, 2.0),
		])
		draw_colored_polygon(poly, Color("#fdfaf2"))
		draw_line(poly[0], poly[2], Color("#241c16"), 2.2, true)
		draw_line(poly[1], poly[2], Color("#241c16"), 2.2, true)
		var dy := sin(_t * 5.0) * 2.4
		var dc := Vector2(w - 28.0, top_y + body_h - 16.0 + dy)
		var dpts := PackedVector2Array([
			dc + Vector2(0, -6.0), dc + Vector2(5.0, 0), dc + Vector2(0, 6.0), dc + Vector2(-5.0, 0),
		])
		draw_colored_polygon(dpts, Color("#4ea8c8"))
		draw_polyline(dpts + PackedVector2Array([dpts[0]]), Color("#22566b"), 1.3, true)
