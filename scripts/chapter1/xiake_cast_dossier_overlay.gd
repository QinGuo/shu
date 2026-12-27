extends PanelContainer
class_name XiakeCastDossierOverlay

## 宋韵宣纸「蜀山人物志」群像立绘列传图鉴：
##   - 收录蜀山师门（8 位）、双城红颜（2 位）、江湖名宿劲敌（14 位）、山野故旧（4 位）共 28 位人物
##   - 展示高清立绘 / 篆印徽章、剑路兵刃、名言警句、实时同门情义（山门/四季/合击）、红颜身世解密档案与动态解锁生平轶事

signal closed()
signal heroine_encounter_requested(heroine_id: String, scene_id: String, enc_id: String)
signal villain_encounter_requested(villain_id: String, scene_id: String, enc_id: String)
signal ensemble_scene_requested(scene_id: String)

const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const Chapter2Director := preload("res://scripts/chapter1/chapter2_director.gd")
const MonthDirector := preload("res://scripts/chapter1/xiake_month_director.gd")
const EndingGallery := preload("res://scripts/chapter1/xiake_ending_gallery.gd")
const StrollEncounters := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
const VisualWidgets := preload("res://scripts/chapter1/wuxia_visual_widgets.gd")
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const CityPackStreamer := preload("res://scripts/chapter1/city_pack_streamer.gd")

const INK := Color("#1e2521")
const MUTED := Color("#546058")
const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const CARD_BG := Color(0.98, 0.96, 0.92, 0.78)
const CARD_SEL := Color(0.86, 0.94, 0.90, 0.90)
const BORDER := Color(0.60, 0.67, 0.63, 0.62)
const JADE := Color("#1d5a48")
const JADE_LIGHT := Color("#2a755f")
const CRIMSON := Color("#943023")
const GOLD := Color("#c49746")
const GOLD_BRIGHT := Color("#b88d3a")

const BUST_EXPR_MAP := {
	"jiang_smile": "res://assets/art/chapter1_cast/busts/jiang_smile.webp",
	"jiang_fierce": "res://assets/art/chapter1_cast/busts/jiang_fierce.webp",
	"jiang_worried": "res://assets/art/chapter1_cast/busts/jiang_worried.webp",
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
	"ye_zhixian_smile": "res://assets/art/chapter1_cast/busts/yezhixian_smile.webp",
	"ye_zhixian_fierce": "res://assets/art/chapter1_cast/busts/yezhixian_fierce.webp",
	"ye_zhixian_worried": "res://assets/art/chapter1_cast/busts/yezhixian_worried.webp",
	"uncle_guantao_smile": "res://assets/art/chapter1_cast/busts/guantao_smile.webp",
	"uncle_guantao_fierce": "res://assets/art/chapter1_cast/busts/guantao_fierce.webp",
	"uncle_guantao_worried": "res://assets/art/chapter1_cast/busts/guantao_worried.webp",
	"lu_chenzhou_smile": "res://assets/art/chapter1_cast/busts/luchenzhou_smile.webp",
	"lu_chenzhou_fierce": "res://assets/art/chapter1_cast/busts/luchenzhou_fierce.webp",
	"lu_chenzhou_worried": "res://assets/art/chapter1_cast/busts/luchenzhou_worried.webp",
	"xie_qingqiu_smile": "res://assets/art/chapter1_cast/busts/xieqingqiu_smile.webp",
	"xie_qingqiu_fierce": "res://assets/art/chapter1_cast/busts/xieqingqiu_fierce.webp",
	"xie_qingqiu_worried": "res://assets/art/chapter1_cast/busts/xieqingqiu_worried.webp",
	"boss_xuanxiao_smile": "res://assets/art/chapter1_cast/busts/xuanxiao_smile.webp",
	"boss_xuanxiao_fierce": "res://assets/art/chapter1_cast/busts/xuanxiao_fierce.webp",
	"boss_xuanxiao_worried": "res://assets/art/chapter1_cast/busts/xuanxiao_worried.webp",
	"boss_cangyuan_smile": "res://assets/art/chapter1_cast/busts/cangyuan_smile.webp",
	"boss_cangyuan_fierce": "res://assets/art/chapter1_cast/busts/cangyuan_fierce.webp",
	"boss_cangyuan_worried": "res://assets/art/chapter1_cast/busts/cangyuan_worried.webp",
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
	"situ_qingmo_smile": "res://assets/art/chapter1_cast/busts/situ_qingmo_smile.webp",
	"situ_qingmo_fierce": "res://assets/art/chapter1_cast/busts/situ_qingmo_fierce.webp",
	"situ_qingmo_worried": "res://assets/art/chapter1_cast/busts/situ_qingmo_worried.webp",
	"li_cangya_smile": "res://assets/art/chapter1_cast/busts/li_cangya_smile.webp",
	"li_cangya_fierce": "res://assets/art/chapter1_cast/busts/li_cangya_fierce.webp",
	"li_cangya_worried": "res://assets/art/chapter1_cast/busts/li_cangya_worried.webp",
	"canglan_ke_smile": "res://assets/art/chapter1_cast/busts/canglan_ke_smile.webp",
	"canglan_ke_fierce": "res://assets/art/chapter1_cast/busts/canglan_ke_fierce.webp",
	"canglan_ke_worried": "res://assets/art/chapter1_cast/busts/canglan_ke_worried.webp",
	"chisong_zi_smile": "res://assets/art/chapter1_cast/busts/chisong_zi_smile.webp",
	"chisong_zi_fierce": "res://assets/art/chapter1_cast/busts/chisong_zi_fierce.webp",
	"chisong_zi_worried": "res://assets/art/chapter1_cast/busts/chisong_zi_worried.webp",
	"hua_qianluo_smile": "res://assets/art/chapter1_cast/busts/hua_qianluo_smile.webp",
	"hua_qianluo_fierce": "res://assets/art/chapter1_cast/busts/hua_qianluo_fierce.webp",
	"hua_qianluo_worried": "res://assets/art/chapter1_cast/busts/hua_qianluo_worried.webp",
	"pei_qingci_smile": "res://assets/art/chapter1_cast/busts/pei_qingci_smile.webp",
	"pei_qingci_fierce": "res://assets/art/chapter1_cast/busts/pei_qingci_fierce.webp",
	"pei_qingci_worried": "res://assets/art/chapter1_cast/busts/pei_qingci_worried.webp",
	"liu_qianshang_smile": "res://assets/art/chapter1_cast/busts/liu_qianshang_smile.webp",
	"liu_qianshang_fierce": "res://assets/art/chapter1_cast/busts/liu_qianshang_fierce.webp",
	"liu_qianshang_worried": "res://assets/art/chapter1_cast/busts/liu_qianshang_worried.webp",
	"shen_qiushui_smile": "res://assets/art/chapter1_cast/busts/shen_qiushui_smile.webp",
	"shen_qiushui_fierce": "res://assets/art/chapter1_cast/busts/shen_qiushui_fierce.webp",
	"shen_qiushui_worried": "res://assets/art/chapter1_cast/busts/shen_qiushui_worried.webp",
}

const CHARACTERS: Array[Dictionary] = [
	{
		"id": "jiang",
		"name": "江砚秋",
		"title": "蜀山少侠 · 听雨弟子",
		"seal": "砚秋",
		"group": "sect",
		"faction": "蜀山剑门 · 听雨廊",
		"weapon": "青松木剑 / 问天古剑",
		"signature": "松风正剑 · 问天归真剑",
		"portrait": "res://assets/art/chapter1_cast/busts/jiang_smile.webp",
		"accent": Color("#2d6355"),
		"quote": "「一剑出蜀，不在声势之盛，而在生死之间护得住并肩之人。」",
		"bio": "拜入蜀山听雨廊的年轻弟子，眉眼清清，性情笃实沉静。每日晨昏随叶师练活步与定桩之法，又常在山门六艺与同门切磋中渐悟「沉稳相承、后发破势」的蜀山剑意。",
		"lore_beats": [
			{"flag": "", "title": "蜀山初程", "text": "手执青松木剑立于听雨廊檐下，于春雨初霁之时定下问道江湖之志。"},
			{"flag": "year_graduated", "title": "四季出山", "text": "历蜀山春夏秋冬十二月大考而不断，携四季修为与同门深契下山入世。"},
			{"flag": "ch2_altar_won", "title": "出蜀证道", "text": "于江南苍玄古剑坛连破护体剑罡，名动蜀川江南两道。"},
		],
		"depth_profile": {
			"surface": "山门晨昏练活步的沉静少侠，看似最依规矩而行、对世故近乎纯直。",
			"secret": "并非天生绝顶奇才，只靠每夜自加百遍青石定桩，才将最平凡的松风剑打磨得水泼不进。",
			"beauty": "人前少言，却会记住同门每件微小难处，关键半步总替身侧之人挡风。",
			"shadow": "骨子里藏着极硬气的「不肯认败」，只要心底认定不公，哪怕拼至力竭也不肯退半寸。",
			"peer_quote": "叶知闲：「这孩子看似实在慢半拍，其实剑锋一指便再不回头，最象我年轻那年。」",
		},
		"ensemble_scene_id": "story_ensemble_three_blades_night",
		"ensemble_scene_label": "▶ 合演剧场 · 《松崖三剑之夜》",
	},
	{
		"id": "ye_zhixian",
		"name": "叶知闲",
		"title": "听雨剑师 · 蜀山掌门",
		"seal": "知闲",
		"group": "sect",
		"faction": "蜀山剑门 · 掌门一脉",
		"weapon": "青松古木 · 问天真传",
		"signature": "平心定桩 · 万剑归真",
		"portrait": "res://assets/art/chapter1_cast/busts/yezhixian_smile.webp",
		"accent": Color("#386655"),
		"quote": "「剑势最怕心浮气急；先守住脚下青石三寸，天下快剑自无可乘之机。」",
		"bio": "蜀山听雨廊掌门恩师，白须垂胸而笑意常在。昔年曾随前代掌门问剑天下，晚岁归隐听雨廊专意授徒，最看重弟子「守本心、知进退」，亦藏有一手深不可测的问天古剑印。",
		"lore_beats": [
			{"flag": "", "title": "听雨授剑", "text": "晨昏于听雨廊下亲自点拨活步与拆招要诀，言词温厚却处处切中剑理要害。"},
			{"flag": "wentian_boss_won", "title": "问天印许", "text": "见弟子亲破问天剑坛守坛剑灵玄霄，轻按长须微笑点头，将「问天归真剑」真传交付。"},
			{"flag": "spar_ngplus_sword_saint_won", "title": "剑影化虹", "text": "于二周目隐境亲试弟子剑心，见一代剑宗已成，便含笑负手隐入蜀山云海。"},
		],
		"depth_profile": {
			"surface": "白须含笑、温厚讲理的听雨廊老掌门，终日只教门人练基本步法与心境。",
			"secret": "昔年西南剑宗失和与青城清规堂火灾的旧账里，他暗中保住了莫笑生最后一口活命之气。",
			"beauty": "宁愿自己挨江湖骂名「老朽守旧」，也要替弟子撑起最后一段安稳长大的少年时光。",
			"shadow": "对故友萧止戈怀着半生说不出口的沉重挂念，总疑心当年若早半步出手，或许不会逼出天衡盟。",
			"peer_quote": "萧止戈：「知闲师弟看似万事让三分，心里其实比任何人都守得死那根正道骨。」",
		},
		"ensemble_scene_id": "story_ensemble_qingcheng_embers",
		"ensemble_scene_label": "▶ 合演剧场 · 《青城残火夜》",
	},
	{
		"id": "tinglan",
		"name": "沈听岚",
		"title": "寒霜剑女 · 同行师姐",
		"seal": "听岚",
		"group": "sect",
		"faction": "蜀山剑门 · 后山松崖",
		"weapon": "听雪寒霜剑",
		"signature": "寒江映雪剑 · 霜剑同心",
		"portrait": "res://assets/art/chapter1_cast/busts/tinglan_smile.webp",
		"accent": Color("#2d6355"),
		"companion_id": "tinglan",
		"gifts": ["雨前龙井", "青穗剑穗", "蜀山手焙茶"],
		"quote": "「长路遇险时莫独自硬撑——你左翼三步之外，总有我的寒霜剑。」",
		"bio": "清冷清冷而外冷内热的同行师姐，常独坐后山松崖练剑至星月西沉。剑招沉稳周密、精于护剑挡伤与换位协防；每当认定同伴，便会默默系好松穗、一路护持左右。",
		"lore_beats": [
			{"flag": "", "title": "松崖试霜", "text": "初同行时话语简短，唯有交锋瞬息间总能抢先半拍补位解围。"},
			{"flag": "stroll_tinglan_night_sword_done", "title": "夜剑论锋", "text": "夜月之下与你并肩试招百余合，首次道出早年练剑遇折却不肯低头的旧事。"},
			{"flag": "bond_oath_tinglan_done", "title": "听岚心结", "text": "接过青松剑穗系回剑柄，立约无论入蜀还是下江南皆背靠背同行。"},
		],
		"depth_profile": {
			"surface": "少言寡笑、规矩严正的松崖冷面师姐，交手从不让人半寸。",
			"secret": "早年曾因一念急功差点折剑断腕，至今右腕落霜天仍会酸痛，却从不在师弟眼前示弱。",
			"beauty": "嘴上嫌弃旁人手脚慢，真遇险时永远先一步跨进对方左翼三步替人挡刃。",
			"shadow": "太习惯一个人把责备收进心底，偶遇莫笑生那类疯徒时最怕自己也变成那样。",
			"peer_quote": "唐小棠：「听岚师姐严厉起来像冰块，其实连师兄剑穗断了一根都要偷熬通夜重编！」",
		},
		"ensemble_scene_id": "story_ensemble_three_blades_night",
		"ensemble_scene_label": "▶ 合演剧场 · 《松崖三剑之夜》",
	},
	{
		"id": "xiaotang",
		"name": "唐小棠",
		"title": "青囊小药师 · 百草同门",
		"seal": "小棠",
		"group": "sect",
		"faction": "蜀山百草园",
		"weapon": "百草银针 · 药囊青瓶",
		"signature": "青囊回春 · 剑药合璧",
		"portrait": "res://assets/art/chapter1_cast/busts/xiaotang_smile.webp",
		"accent": Color("#387259"),
		"companion_id": "xiaotang",
		"gifts": ["回春草露", "蜀山手焙茶", "青溪金鲤"],
		"quote": "「只要我还背着这只百草药箱，就没人能在我面前倒下！」",
		"bio": "终日穿梭于百草药圃与安和药铺之间的灵动姑娘，精熟「山草辨潮」独门手法。战阵上进可二格银针破绽牵制，退能替同门稳住气血经脉，是山门中最明亮暖心的火炉。",
		"lore_beats": [
			{"flag": "companion_xiaotang_unlocked", "title": "百草辨微", "text": "于药圃与集镇药铺之中一望便知药材干湿真假，热心为师兄分装回春草露。"},
			{"flag": "stroll_xiaotang_alchemy_done", "title": "山泉七药", "text": "共炼山泉草露熬过雨夜寒湿，笑称要把蜀山药方带去中原南北。"},
			{"flag": "bond_oath_xiaotang_done", "title": "青囊同行", "text": "认真替你理妥随身急救药散，约好下山后见山寻草、见伤必救。"},
		],
		"depth_profile": {
			"surface": "爱笑爱闹、总把药箱当百宝箱摆弄的百草园小师妹。",
			"secret": "早年随散医父兄跑过关外战地，偷偷把军镇止血散改方分给蜀南流民与孤苦百姓。",
			"beauty": "哪怕在众人争论大义最胶着时，她永远先蹲下去替受伤的人洗干净袖口血泥。",
			"shadow": "笑声越大，心里越怕看着身边熟人再度倒在眼前而束手无策。",
			"peer_quote": "顾云舟：「小棠看似马大哈，真翻她药账时才会发现半数草药都白贴进了山外。」",
		},
		"ensemble_scene_id": "story_ensemble_secret_keepers",
		"ensemble_scene_label": "▶ 合演剧场 · 《藏经斋夜捉暗手》",
	},
	{
		"id": "yunzhou",
		"name": "顾云舟",
		"title": "墨扇书生 · 藏经同门",
		"seal": "云舟",
		"group": "sect",
		"faction": "蜀山竹亭 · 藏经斋",
		"weapon": "玄机判笔 · 墨竹折扇",
		"signature": "墨阵封门 · 太极墨阵",
		"portrait": "res://assets/art/chapter1_cast/busts/yunzhou_smile.webp",
		"accent": Color("#385874"),
		"companion_id": "yunzhou",
		"gifts": ["松烟墨", "残卷剑谱", "竹叶青"],
		"quote": "「天下棋局与剑阵同源——先算出对方的生门死位，落笔便是破绽。」",
		"bio": "青衫戴镜、袖常染墨的蜀山清静书生，好对旧簿、精棋理，亦爱茶市听风掌故。临战时折扇轻摇便能看破敌阵聚气蓄势，以判笔与竹简点穴破势、化险为夷。",
		"lore_beats": [
			{"flag": "companion_yunzhou_unlocked", "title": "对册辨微", "text": "借残墨与旧账纸迹推算出风波来龙去脉，从此常伴棋亭与渡口之间。"},
			{"flag": "stroll_yunzhou_go_rain_done", "title": "墨扇点星", "text": "竹亭听雨手谈一局定星图阵势，将七星步法与破招剑意融为一体。"},
			{"flag": "bond_oath_yunzhou_done", "title": "星图山河", "text": "把补全的《星图剑谱》折入袖中，笑言「你持剑破前阵，我执笔定风云」。"},
		],
		"depth_profile": {
			"surface": "清静守礼、整日盘算星图与旧账的蜀山书卷剑客。",
			"secret": "早已察觉萧止戈禁武账目里分文未私，却因不肯轻信任何单方口实而暗自留后手。",
			"beauty": "愿把最费心力的推演苦差全接过去，只让并肩同行的人放心挥出最直的一剑。",
			"shadow": "事事习惯先算三步得失，偶尔连自己心底真实喜怒也要压在棋谱与账本后面。",
			"peer_quote": "江砚秋：「只要云舟在侧摇开墨扇，再乱的战局也仿佛忽然有了退路。」",
		},
		"ensemble_scene_id": "story_ensemble_three_blades_night",
		"ensemble_scene_label": "▶ 合演剧场 · 《松崖三剑之夜》",
	},
	{
		"id": "uncle_guantao",
		"name": "余观涛",
		"title": "青松剑叔 · 蜀山长辈",
		"seal": "观涛",
		"group": "sect",
		"faction": "蜀山外院 · 松门旧辈",
		"weapon": "青松长剑",
		"signature": "青松沉劲 · 老剑压锋",
		"portrait": "res://assets/art/chapter1_cast/busts/guantao_smile.webp",
		"accent": Color("#8b6a35"),
		"quote": "「规矩是死人立的，可守住山门体统与人心温度，靠的是活着的人一寸寸扛。」",
		"bio": "常着青布长衫现身山门与松崖的蜀山宿老，外表豁达随和，论道时却专挑「守规矩」与「察人心」的紧要关节发问。年轻时剑走江湖，如今回山默默看顾后辈成长。",
		"lore_beats": [
			{"flag": "uncle_guantao_met", "title": "山门论道", "text": "次日山门石阶偶遇，一席「规矩与人心」之问令弟子受益良深。"},
			{"flag": "ch2_guantao_won", "title": "青松倾授", "text": "于百草谷底以全力过招指点，将半生沉沉的「青松剑意」半无保留相授。"},
		],
		"depth_profile": {
			"surface": "在山门与锦里之间闲逛、专爱碎念晚辈不懂规矩的老剑叔。",
			"secret": "早年曾随赤卫军旧部并肩御边，伤了一条旧腿退回山门替后辈和成都暗哨放哨看门。",
			"beauty": "宁愿被人嫌枯燥古板，也要一遍遍替年轻人盯紧生死门户里最后一条退路。",
			"shadow": "嘴上从不认败，其实夜深腿痛时总叹息当年没能亲手多拉回几个青城与赤卫故人。",
			"peer_quote": "祝红缨：「老掌柜看似爱计较挑毛病，其实锦里夜里谁家的炉子亮着他门儿清。」",
		},
		"ensemble_scene_id": "story_ensemble_wanli_scabbard",
		"ensemble_scene_label": "▶ 合演剧场 · 《万里桥典鞘换酒》",
	},
	{
		"id": "lu_chenzhou",
		"name": "陆沉舟",
		"title": "西川刀主 · 青城宿敌",
		"seal": "沉舟",
		"group": "rivals",
		"faction": "西川刀客门 · 万里桥",
		"weapon": "厚背冷铁大刀",
		"signature": "断水斩浪刀 · 三重劈浪",
		"portrait": "res://assets/art/chapter1_cast/busts/luchenzhou_fierce.webp",
		"accent": Color("#8a3529"),
		"quote": "「蜀山剑法好轻灵，倒先来接稳我西川三记厚背大刀再说江湖名声！」",
		"bio": "稳守西川的年轻少主与刀门主将，性情直快率真，不喜虚礼，最敬手中实打实胜过他的对手。无论松崖交锋还是成都万里桥立台，皆以沉厚劈浪刀势威震巴蜀。",
		"lore_beats": [
			{"flag": "spar_rival_duel_won", "title": "松崖定锋", "text": "于蜀山后山松崖立约较剑，即便落败仍抱拳敬礼约好成都重逢。"},
			{"flag": "ch2_chengdu_won", "title": "万里收刀", "text": "在锦官城万里桥比武台正面迎战败服，乐意授出跨派刀谱「断水斩浪刀」。"},
		],
		"depth_profile": {
			"surface": "性子直烈、逢人必讨三刀高下的西川少刀主。",
			"secret": "其实最早在暗中替锦里孤寡镖队护米解围，只觉得嘴上承认软话有失刀门威风。",
			"beauty": "胜了绝不踩人，败了干脆认账还直接递上自家刀谱，坦荡得像秋日川西风。",
			"shadow": "生性痛绝川西长老们拐弯抹角的权算，被青城旧案激怒时容易独自硬撞圈套。",
			"peer_quote": "江砚秋：「与陆兄交手最痛快——你出几分真力，他便回几分热刀，从不藏刀。」",
		},
		"ensemble_scene_id": "story_ensemble_wanli_scabbard",
		"ensemble_scene_label": "▶ 合演剧场 · 《万里桥典鞘换酒》",
	},
	{
		"id": "xie_qingqiu",
		"name": "谢清秋",
		"title": "听剑楼主 · 江南名宿",
		"seal": "清秋",
		"group": "rivals",
		"faction": "临安 · 西湖听剑楼",
		"weapon": "墨竹铁骨折扇",
		"signature": "墨竹点穴扇 · 听剑十招",
		"portrait": "res://assets/art/chapter1_cast/busts/xieqingqiu_smile.webp",
		"accent": Color("#243f54"),
		"quote": "「十招之内若能破我江南竹扇虚实，这湖畔听剑楼便是你的垫脚青石。」",
		"bio": "临安西湖畔听剑楼主人，举止从容而剑扇双绝，以十招约战考校天下剑客著称江湖。招式看似闲庭信步，实则点穴封脉步步生风。",
		"lore_beats": [
			{"flag": "hangzhou_trial_won", "title": "断桥初会", "text": "在烟柳西湖边观过你的身法，便立下「十招约战」之请帖。"},
			{"flag": "ch2_hangzhou_won", "title": "墨竹传扇", "text": "于听剑楼前从容认负一笑，将佩用「墨竹点穴扇」相赠以示敬重。"},
		],
		"depth_profile": {
			"surface": "孤高雅洁、立下「十招试剑」清规考校四方侠客的江南楼主。",
			"secret": "暗中收留并抄录天下门人病案与孤本残卷，只为防止天心阁血案后真正断代。",
			"beauty": "看似处处设卡难为人，实则把真正能过关的年轻剑客当作自己半个门徒护在雨楼之下。",
			"shadow": "在杭州见过太多名门在强权前的低头沉默，偶有几分冷眼旁观世道的孤凉。",
			"peer_quote": "林楚汐：「外人怕谢楼主点穴挑错，其实断桥下雨那晚是她悄悄留了干伞给我。」",
		},
		"ensemble_scene_id": "story_ensemble_secret_keepers",
		"ensemble_scene_label": "▶ 合演剧场 · 《藏经斋夜捉暗手》",
	},
	{
		"id": "boss_xuanxiao",
		"name": "玄霄",
		"title": "守坛剑灵 · 问天古魄",
		"seal": "玄霄",
		"group": "rivals",
		"faction": "蜀山禁境 · 问天剑坛",
		"weapon": "古坛星铁重剑",
		"signature": "万剑剑罡 · 裂天重斩",
		"portrait": "res://assets/art/chapter1_cast/busts/xuanxiao_fierce.webp",
		"accent": Color("#8a3529"),
		"quote": "「凡欲承蜀山问天重剑者，先于万剑剑罡之下立稳脊梁！」",
		"bio": "镇守蜀山最高处「问天剑坛」数百年的古剑灵魄，唯历代最出众之弟子登临北辰、南明双剑石坛时才会苏醒现形，以二阶段「万剑剑罡」考验来者剑心。",
		"lore_beats": [
			{"flag": "wentian_boss_tried", "title": "问天启阵", "text": "剑坛双石鸣响之时现身重云之间，重剑挥落令坛台生裂。"},
			{"flag": "wentian_boss_won", "title": "承剑化虹", "text": "见弟子亲破万剑罡气，剑意归真而散，将「问天归真剑」留于世间。"},
		],
		"depth_profile": {
			"surface": "镇守蜀山问天剑坛数百年的冷峻古剑灵，只认手中实打实过招的剑脊。",
			"secret": "实由蜀山初代求道宗师临终一念凝成，最望后辈弟子能青出于蓝胜过旧规。",
			"beauty": "只要见弟子在绝境里破开万剑罡气而不退，便尽数全无保留将问天归真剑相承。",
			"shadow": "守坛太久，早已忘却人间烟火温度，偶有几分唯论强弱而不问来由的孤寒。",
			"peer_quote": "叶知闲：「老祖留下的不是冷冰石像，而是一道专等后来者推开的门。」",
		},
		"ensemble_scene_id": "story_ensemble_twin_altars_resonance",
		"ensemble_scene_label": "▶ 合演剧场 · 《双坛剑魄共鸣》",
	},
	{
		"id": "boss_cangyuan",
		"name": "苍玄剑主",
		"title": "古坛宗师 · 江南终试",
		"seal": "苍玄",
		"group": "rivals",
		"faction": "江南 · 苍玄古剑坛",
		"weapon": "苍玄无相剑",
		"signature": "苍玄剑界 · 双罡镇岳",
		"portrait": "res://assets/art/chapter1_cast/busts/cangyuan_fierce.webp",
		"accent": Color("#752b22"),
		"quote": "「蜀山一处已装不下你的剑势；既敢出蜀，便接住这江南百年剑意！」",
		"bio": "镇守江南古剑坛的传异剑灵宗师，剑罡之厚、招势之沉皆属第二章绝顶之试炼。唯有引动共鸣剑石、与同门合击破招者，方可从容证道出蜀真结局。",
		"lore_beats": [
			{"flag": "ch2_altar_won", "title": "古坛证道", "text": "亲破苍玄古坛双阶段剑境，为蜀山年轻一辈立下出蜀扬名之首功。"},
		],
		"depth_profile": {
			"surface": "坐镇江南苍玄古剑坛、凭两重厚罡压服天下群侠的百年剑主。",
			"secret": "早岁曾入巴蜀观战天心阁前辈试剑，刻意摆出高关历练蜀川与江南两地后起英才。",
			"beauty": "绝不靠暗招伤人，凡见合击破阵之义心同门，必敞开剑界正门堂堂印可。",
			"shadow": "最叹江湖后辈常陷门户小争，宁愿化作百年恶关也要逼出真材实料。",
			"peer_quote": "谢清秋：「能令苍玄古坛双石同时起鸣的少年，这二十年来只出了江砚秋一人。」",
		},
		"ensemble_scene_id": "story_ensemble_twin_altars_resonance",
		"ensemble_scene_label": "▶ 合演剧场 · 《双坛剑魄共鸣》",
	},
	{
		"id": "jinjiang_archer",
		"name": "锦江神射手",
		"title": "蜀川弓客 · 渡口游击",
		"seal": "连珠",
		"group": "rivals",
		"faction": "成都 · 锦江渡口",
		"weapon": "穿云硬弓",
		"signature": "连珠穿云箭 · 退步点射",
		"portrait": "res://assets/art/chapter1_cast/busts/jinjiang_archer_fierce.webp",
		"accent": Color("#26434a"),
		"quote": "「三步之外皆在弦上，别怪我冷箭不留情面！」",
		"bio": "出没于成都万里桥与锦江货栈一带的川蜀硬弓好手，惯于退步拉开距离后连发穿云冷箭，专克只顾正面硬冲的迟缓拳脚客。",
		"lore_beats": [
			{"flag": "chengdu_escort_won", "title": "夜雨护船", "text": "夜雨万里桥畔截击商船失利，反服于蜀山弟子瞬步贴身破箭之快剑。"},
		],
		"depth_profile": {
			"surface": "隐身锦江货栈暗处连发冷箭、只认银钱接单的江湖游击弓手。",
			"secret": "箭囊最底层藏着半块川军旧木牌，收单从不取孤儿寡妇过路商船的货银。",
			"beauty": "败服之后便彻底认账停手，反倒把川蜀渡口夜雾险滩图悄悄留给护镖人。",
			"shadow": "总觉得乱世之中独身靠冷箭求活最保险，轻易不愿向人交出后背与行踪。",
			"peer_quote": "祝红缨：「那小子嘴上硬，箭尾其实刻意留了半寸风声——成心让人闪避！」",
		},
		"ensemble_scene_id": "story_ensemble_jinjiang_herb_night",
		"ensemble_scene_label": "▶ 合演剧场 · 《锦江夜验百草箱》",
	},
	{
		"id": "xihu_musician",
		"name": "西湖琴剑客",
		"title": "湖山琴客 · 断桥弦锋",
		"seal": "琴剑",
		"group": "rivals",
		"faction": "杭州 · 断桥西湖",
		"weapon": "古木长琴 · 藏锋细剑",
		"signature": "清音散水 · 断桥松风",
		"portrait": "res://assets/art/chapter1_cast/busts/xihu_musician_smile.webp",
		"accent": Color("#243f54"),
		"quote": "「烟柳断桥原该弹琴，只是少侠剑气太急，只好以弦声代剑相候。」",
		"bio": "随听剑楼主谢清秋镇守西湖的江南琴剑双修名士，常于烟雨之中拨弦催动无形剑气遥击数格之外，行止从容却极难近身。",
		"lore_beats": [
			{"flag": "hangzhou_trial_won", "title": "曲终收弦", "text": "在西湖烟柳试剑席间奏吧收剑，含笑致意：「好一记破弦绝斩。」"},
		],
		"depth_profile": {
			"surface": "烟柳岸畔以古琴音律暗藏剑气的闲雅名士，看似置身世外风波。",
			"secret": "与临安旧书肆林楚汐早有半师半友交情，琴音暗中也在帮听雨阁调息稳心。",
			"beauty": "哪怕奉命试剑拦路，出音依旧守正清雅，最重对弈一般干净利落的分寸。",
			"shadow": "常将真正心事全揉进弦声之后，逢重大变故总慢一拍才肯亮出琴中细剑。",
			"peer_quote": "林楚汐：「西湖雨夜只有他的琴音能替我盖住竹林四周探子的脚步。」",
		},
		"ensemble_scene_id": "story_ensemble_westlake_tea_scroll",
		"ensemble_scene_label": "▶ 合演剧场 · 《断桥茶烟护残卷》",
	},
	{
		"id": "moxiaosheng",
		"villain_id": "moxiaosheng",
		"name": "莫笑生",
		"title": "残戏客 · 锦里与瓦舍",
		"true_title": "青城弃徒 · 《青城幻相》",
		"seal": "莫笑",
		"group": "rivals",
		"region": "成都锦里古戏台 / 杭州雨夜瓦舍",
		"faction": "锦里散班疯狂戏子 · 幻戏残客",
		"true_identity": "青城派百年正传剑才 · 原定下任掌门人选（火烧清规堂出走师门）",
		"weapon": "青城短刃 · 绯红傀儡丝 · 裂纹白瓷笑面",
		"signature": "一袖换面 · 《青城幻相》",
		"portrait": "res://assets/art/chapter1_cast/busts/moxiaosheng_smile.webp",
		"accent": Color("#8e252e"),
		"quote": "「名门正派讲仁义，魔门恶徒讲快意——可只要一把悬在颈上的刀，大伙儿撕下脸皮时，唱的不都是同一出荒唐戏？」",
		"bio": "游走于成都锦里古戏台与杭州雨夜瓦舍的神秘疯徒，披着半旧紫墨戏袍、指尖缠满绯红傀儡丝，句句不离杂剧行话。他从不爱钱财，也不屑施冷箭，总爱把自己的局写成戏本提前寄给江砚秋，专挑名宿当众拆台揭短；直到面具碎裂方知，那疯狂背后全是青城长老出卖同门与清规堂冲天大火烧剩的一地冷灰。",
		"mystery_clues": [
			"身法出处难解：振袖换面间的垫步旋身与袖中短刃发力，竟透着川西正统大派松风快手的筋骨；",
			"作案动机诡异：从不爱钱财也不乱杀百姓，专掀素有贤名的名宿遮掩十余年的旧事；",
			"蜀山师父失态：叶知闲听闻「残戏客」与换脸绝技时竟少见沉默良久，只轻叹一声「可叹了那副灵气」；",
			"敌友难辨推手：看似与萧止戈同处暗流，却屡次泄露天心阁与赤卫军秘辛打乱整盘大棋。",
		],
		"truth_detail": "莫笑生本是青城派百年少见的正传剑才、原定掌门人选。当年萧止戈暗中施压蜀中时，青城长老为保全宗门颜面，暗中出卖依附青城的无辜同道，事后仍端坐高堂讲道论德。撞破真相的他于清规堂冲天大火中彻悟「武林正道不过画皮」，将青城快手融进川中变脸创出《青城幻相》，以一生疯狂追逼江砚秋在绝境二选，只为讨一场全员卸面的大戏。",
		"mirror_theme": "【双煞镜像 · 极致的失序】既然规矩与名门皆是虚伪戏台，他便用狂乱与真相一把火烧个痛快；唯林楚汐、祝红缨与江砚秋立于中间，证明剑可替活人挡风遮雨。",
		"cg_gallery": [
			{"path": "res://assets/art/ending_cgs/cg_story_qingcheng_fire.webp", "caption": "清规堂旧火 · 青城弃徒手持裂瓷笑面与绯红傀儡丝"},
			{"path": "res://assets/art/ending_cgs/cg_story_villains_showdown.webp", "caption": "天衡对峙 · 蜀山群侠决战莫笑生与萧止戈"},
		],
		"lore_beats": [
			{"flag": "villain_moxiaosheng_1_done", "title": "第一层 · 表象疯狂戏子", "text": "成都锦里古戏台初现，紫墨戏袍配绯红傀儡丝，提前寄出戏本，当众抖落长老私藏抚济旧账。"},
			{"flag": "villain_moxiaosheng_2_done", "title": "第二层 · 川西旧筋骨", "text": "连叶知闲听闻「残戏客」三字都沉默轻叹，而他却总在暗中泄露情报拆解天衡盟布下的大棋。"},
			{"flag": "villain_moxiaosheng_3_done", "title": "第三层 · 明牌戏本直问", "text": "杭州瓦舍摆下保清名或救活人的绝情二选，逼问少年剑心可会露出虚伪的另一张脸。"},
			{"flag": "villain_moxiaosheng_4_done", "title": "第四层 · 裂面青城真相", "text": "击碎裂纹白瓷笑面，方见清规堂旧火伤痕——反出青城只为向虚伪武林讨一场全员卸面。"},
		],
		"depth_profile": {
			"surface": "狂笑唱戏、专在节骨眼撕开名门体面伤疤的江湖疯子。",
			"secret": "出身青城最端方正派的亲传剑脉，却因撞破宗门卖友而亲手放火毁掉自己的道心。",
			"beauty": "哪怕疯狂半生，也从未拿无辜百姓出气，甚至暗中多次放水给祝红缨和林楚汐递线报。",
			"shadow": "把所有温热期待全用白瓷笑面冻在外面，只因太怕自己真心信重的人再次变成伪徒。",
			"peer_quote": "叶知闲：「可叹了那副通透剑灵……当年烧掉清规堂时，他最先烧伤的是自己手腕。」",
		},
		"ensemble_scene_id": "story_ensemble_wanli_scabbard",
		"ensemble_scene_label": "▶ 合演剧场 · 《万里桥典鞘换酒》",
		"ensemble_scene_id_2": "story_ensemble_qingcheng_embers",
		"ensemble_scene_label_2": "▶ 合演剧场 · 《青城残火夜》",
	},
	{
		"id": "xiaozhige",
		"villain_id": "xiaozhige",
		"name": "萧止戈",
		"title": "天衡尊者 · 禁武高台",
		"true_title": "西南古剑宗 · 悲怀孤客",
		"seal": "止戈",
		"group": "rivals",
		"region": "天衡绝顶 · 归寂封剑台",
		"faction": "「天衡盟」实际执掌者 · 暗联朝廷禁武",
		"true_identity": "昔年与叶知闲齐名的西南绝世剑宗 · 自誓以身终结武林的「归寂苦修」",
		"weapon": "百斤玄铁无锋重剑（双刃磨平）",
		"signature": "止戈为武 · 《归寂封剑大阵》",
		"portrait": "res://assets/art/chapter1_cast/busts/xiaozhige_fierce.webp",
		"accent": Color("#6e5329"),
		"quote": "「止戈为武。你们练了一辈子剑，却忘了『武』字本意是为了平息刀兵。既然江湖自己停不下来，便由我来替这天下……收剑。」",
		"bio": "前期传闻里冰冷铁腕、推动禁武令并牵涉天心阁与赤卫军血案的「天衡盟」幕后统领；可当真正走近这位身着玄黑铜纹道袍的执剑人，却见他清修克己、账目分文未动、随身百斤玄铁重剑竟将双刃磨平。直到天衡绝顶一纸遗书摊开，方见那份以千古骂名换百年太平、却不料拆空山河血性防线的苍凉悲剧。",
		"mystery_clues": [
			"无锋之剑：百斤玄铁重剑刻意磨平双刃，交手只震退卸兵而极少伤命，甚至平静点破松风剑两处破绽；",
			"并无私欲：衣食极简、不恋权势、账目未曾私取分文，对蜀山叶知闲亦始终执故友之礼；",
			"直面血案悲怀：遭林楚汐与祝红缨直问父辈血仇时绝无狂笑推说，眼底流露出近乎真实的沉痛；",
			"偏执求道：强取《天心剑谱》与玄铁赤卫令，只为布下「归寂封剑大阵」震碎武林真气根基。",
		],
		"truth_detail": "早年曾与叶知闲齐名西南，只因至亲惨死于名门争抢奇书混战、看尽「侠以武乱法」的焦土白骨，便笃信武道本身即是乱源。他早立下遗书：封剑大阵功成之日便自废武功伏法领责，独背骂名把太平留给后人。可他算尽江湖私欲，唯独算漏江湖骨气——剪除赤卫军与天心阁抽空侠气后，朝堂权贵坐大、塞外铁兵陈兵压境，孤高救世念反把山河推入任人欺凌的绝境。",
		"mirror_theme": "【双煞镜像 · 极致的严序】他欲折断天下所有锋芒换死水安宁；而主角团以行动给出答案——剑不是粉饰太平之器，而是明知人间满是裂痕，仍愿替身后之人挡下风雨的担当。",
		"cg_gallery": [
			{"path": "res://assets/art/ending_cgs/cg_story_villains_showdown.webp", "caption": "天衡绝顶 · 玄铁重剑横陈归寂封剑台"},
			{"path": "res://assets/art/ending_cgs/cg_story_north_pass_snow.webp", "caption": "雁门风雪 · 独负玄铁重剑镇守北关"},
		],
		"lore_beats": [
			{"flag": "villain_xiaozhige_1_done", "title": "第一层 · 铁血禁武风声", "text": "天衡盟推动禁武令，天心阁满门与赤卫军覆灭暗线全指向这位高居云雾台的玄黑执掌者。"},
			{"flag": "villain_xiaozhige_2_done", "title": "第二层 · 无锋重剑反常", "text": "磨平重剑双刃点破江砚秋剑招，账目清白如水，受二女直问血仇时眼中却满是深沉痛楚。"},
			{"flag": "villain_xiaozhige_3_done", "title": "第三层 · 焦土止戈理想", "text": "亮出抢取双宝真相：欲借「归寂封剑大阵」震散武林真气，以一己过错换百年民间无兵戈。"},
			{"flag": "villain_xiaozhige_4_done", "title": "第四层 · 封剑绝境之悲", "text": "功成自废遗书现世，方知失去民间侠气后权贵坐大、外敌压境，救世孤念终悟剑心担当。"},
		],
		"depth_profile": {
			"surface": "高坐云台之上推动禁武令、背负天下怨声的天衡铁腕盟主。",
			"secret": "百斤重剑双刃全被亲自磨平，早备好自废武功遗书，只打算由一人独担千古血债换太平。",
			"beauty": "账目干净到清苦自持，深夜曾独上蜀山松崖借月光指点晚辈免她折腕，却一字不邀功。",
			"shadow": "把天下众生当成永远需要他来替天「收剑」的后辈，算尽私欲却险些断送民间脊梁。",
			"peer_quote": "沈听岚：「江湖传他冷血无双……可他点开我重剑破绽那夜，连一片松叶都没惊动。」",
		},
		"ensemble_scene_id": "story_ensemble_three_blades_night",
		"ensemble_scene_label": "▶ 合演剧场 · 《松崖三剑之夜》",
		"ensemble_scene_id_2": "story_epilogue_xiaozhige_broken_blade",
		"ensemble_scene_label_2": "▶ 人物收束 · 《无锋守北碑》",
	},
	{
		"id": "su_ahe",
		"name": "苏阿禾",
		"title": "安和掌柜 · 山下集镇",
		"seal": "安和",
		"group": "folk",
		"faction": "山下集镇 · 安和药铺",
		"weapon": "药秤算盘",
		"signature": "九味验药",
		"portrait": "res://assets/art/chapter1_cast/busts/su_ahe_smile.webp",
		"accent": Color("#386655"),
		"quote": "「药材好坏看纹路也闻香气，就像人心真假，多在急雨夜里见分晓。」",
		"bio": "山下集镇安和药铺当家掌柜，手脚麻利、言辞利落。不仅经手山门与渡口大宗药单交接，亦常指点蜀山弟子识得九味药方常理。",
		"lore_beats": [
			{"flag": "herb_delivery_done", "title": "安和核药", "text": "当面查验干姜与草药成色，留下一份手写药单成为日后破案关键线索。"},
		],
		"depth_profile": {
			"surface": "精打细算、对每钱银子和干姜成色都盯得死紧的山镇药铺女掌柜。",
			"secret": "早年因欠边药商行救命之恩，至今仍定期按成本甚至赊账寄药入蜀南荒村。",
			"beauty": "嘴再严厉，每逢急病寒夜赶来的清苦山民都先抓药再算账，从未拦人于门外。",
			"shadow": "怕账簿出差错牵连全铺伙计，偶尔对外来侠客与生面孔显得过于多疑。",
			"peer_quote": "唐小棠：「阿禾姐算盘打得响，其实暗格里总多装了两份白送的伤药。」",
		},
		"ensemble_scene_id": "story_ensemble_jinjiang_herb_night",
		"ensemble_scene_label": "▶ 合演剧场 · 《锦江夜验百草箱》",
	},
	{
		"id": "luo_songnian",
		"name": "罗松年",
		"title": "百草老手 · 集镇药市",
		"seal": "松年",
		"group": "folk",
		"faction": "山下集镇 · 药材老号",
		"weapon": "铜烟杆",
		"signature": "嗅湿辨方",
		"portrait": "res://assets/art/chapter1_cast/busts/luo_songnian_smile.webp",
		"accent": Color("#5c4a32"),
		"quote": "「受了潮的药包闻一闻就知道是从江风船舱里扛出来的，瞒不过老夫半辈子鼻子。」",
		"bio": "在蜀山下收药行商数十载的老药客，熟悉船运时辰与库房干湿之道。渡口风波兴起之时，他口中那半句旧闻往往直指核心。",
		"lore_beats": [
			{"flag": "ferry_clue_herbs", "title": "渡口药踪", "text": "一眼辨出湿潮药包根由，帮年轻弟子循迹查访查清渡口账簿隐情。"},
		],
		"depth_profile": {
			"surface": "蹲在药铺门槛抽旱烟、只爱跟码头船工聊些陈年药市杂闻的老行商。",
			"secret": "年轻时跑遍蜀道水陆要道，曾暗中记下各帮派私运禁药与铁料的水路密号。",
			"beauty": "看破不说破，总会在正道小辈走入雾区前点拨最关键的那半句码头风向。",
			"shadow": "岁数大了不敢亲身入险，只守着一份陈旧行船礼数求个安稳收尾。",
			"peer_quote": "顾云舟：「罗老先生看似随口闲谈，实则半条锦江的船货流水全记在心里。」",
		},
		"ensemble_scene_id": "story_ensemble_jinjiang_herb_night",
		"ensemble_scene_label": "▶ 合演剧场 · 《锦江夜验百草箱》",
	},
	{
		"id": "uncle_liu",
		"name": "柳叔",
		"title": "书铺掌柜 · 柳记旧摊",
		"seal": "柳记",
		"group": "folk",
		"faction": "山下集镇 · 柳记书铺",
		"weapon": "古墨旧册",
		"signature": "残卷识迹",
		"portrait": "res://assets/art/chapter1_cast/busts/uncle_liu_smile.webp",
		"accent": Color("#5c4a32"),
		"quote": "「书页边角折了几回、墨色深了几分，都是昔年剑客走过的路啊。」",
		"bio": "守着半间青瓦书铺的温和老者，铺子里除了经史旧帖，还压箱底收着几页蜀山前辈流落的剑谱与题扇残笺。",
		"lore_beats": [
			{"flag": "bookstall_studied", "title": "书铺旧笺", "text": "把压柜角的旧簿与先辈手迹悉心借给翻阅，令弟子理解更进一层。"},
		],
		"depth_profile": {
			"surface": "终日在旧书堆里晒太阳、连卖出一本旧诗都舍不得降价的温和老先生。",
			"secret": "柳记旧摊最里层暗匣中，至今收着青城清规堂大火前寄出的最后一封手书抄本。",
			"beauty": "逢着真正肯坐下来读书明理的年轻人，反手就把镇店旧帖尽数免费借走研习。",
			"shadow": "一辈子躲在纸墨故堆之中，常挂心战火一起连最后几箱孤本也保不住。",
			"peer_quote": "江砚秋：「柳叔总说书比刀剑重——走过成都杭州后，我才真懂他那句话。」",
		},
		"ensemble_scene_id": "story_ensemble_westlake_tea_scroll",
		"ensemble_scene_label": "▶ 合演剧场 · 《断桥茶烟护残卷》",
	},
	{
		"id": "tea_doctor",
		"name": "清溪茶博士",
		"title": "石桥茶客 · 舟期通",
		"seal": "清溪",
		"group": "folk",
		"faction": "山道清溪茶摊",
		"weapon": "长嘴铜壶",
		"signature": "点茶听风",
		"portrait": "res://assets/art/chapter1_cast/busts/tea_doctor_smile.webp",
		"accent": Color("#2f6356"),
		"quote": "「一壶滚水冲三遍，听风赏茶之间，半个蜀川到江南的舟期消息都在盏里头啦！」",
		"bio": "摆摊守在青石小桥畔的长嘴壶老茶博士，整日笑盈盈地给往来剑客商旅添热茶，顺道播报着锦官城与钱塘西湖的即时风闻。",
		"lore_beats": [
			{"flag": "town_tea_greeted", "title": "桥畔听风", "text": "一碗热茶入怀，把江面雾期与成都、杭州两城船运路线讲得清清楚楚。"},
		],
		"depth_profile": {
			"surface": "石桥边舞着长嘴铜壶迎候客人、满口江南蜀川新闻的快活老茶客。",
			"secret": "当年走南闯北跑过水帮与官渡，茶摊其实悄悄兼着各地侠客互报平安的风信渡口。",
			"beauty": "无论名宿大侠还是落魄行商，坐下都能喝到一碗不掺凉水的滚烫好茶。",
			"shadow": "把太多世道起落当成茶资笑谈讲完，夜深收摊时其实也记挂每位出门未归的熟客。",
			"peer_quote": "余观涛：「这半条山路谁过谁留，茶博士比城门巡兵还多知道两分。」",
		},
		"ensemble_scene_id": "story_ensemble_westlake_tea_scroll",
		"ensemble_scene_label": "▶ 合演剧场 · 《断桥茶烟护残卷》",
	},
	{
		"id": "chuxi",
		"heroine_id": "chuxi",
		"city_id": "hangzhou",
		"name": "林楚汐",
		"title": "西湖执伞客 · 听雨寻幽",
		"true_title": "天心末代守卷人",
		"seal": "楚汐",
		"group": "heroines",
		"birthday": "谷雨 / 双鱼座（INFP · 调停者）",
		"region": "杭州府 · 西湖听雨阁 / 孤山旧书肆",
		"faction": "临安旧书肆抄书女 · 听雨阁制伞学徒",
		"true_identity": "隐世奇书《天心剑谱》末代守卷人 · 前朝「天心阁」宗师林氏唯一血脉",
		"weapon": "碧荷清漪伞剑（暗藏清澜古剑）、玉竹长笛",
		"signature": "碧水天心诀 · 音律剑意（辅助与剑阵守护）",
		"portrait": "res://assets/art/chapter1_cast/busts/chuxi_smile.webp",
		"accent": Color("#2d6e60"),
		"gifts": ["菖蒲香囊", "雨前龙井", "残卷剑谱"],
		"quote": "「西湖雨落，听得清风，听得竹漏，却不知可听得懂……我的心音？」",
		"bio": "初遇于西湖断桥烟雨中的淡青罗裙少女，常撑一柄绘有残荷的旧油纸伞，在雨中为流浪雨燕筑巢，或静坐孤山古树下抄录残卷。性情怯生生、说话轻声局促，却会在你困于骤雨时默默递上一方薰过药草清香的干帕子。",
		"mystery_clues": [
			"常年撑着的那柄青伞，伞柄磨损痕迹极深，沉重程度远超寻常竹伞；",
			"看似柔弱不通武艺，却能在西湖骤雨群侠疾行时，足不沾泥、裙摆不湿；",
			"随手吹奏的玉竹笛残曲，竟能令蜀山弟子逆行躁动的气血瞬间平复；",
			"临安各路暗探正搜寻前朝失落秘典，而她抄录的残本总有晦涩古篆剑纹。",
		],
		"truth_detail": "楚汐并非寻常孤女，而是前朝被灭门清算的「天心阁」剑道宗师林氏唯一血脉。当年全家为护卫武林气运，将不传之秘《天心剑谱》刻于她自幼相伴的伞骨与记忆之中。她隐姓埋名于杭州，只因天生「剑心通明」，听得见万物悲欢而厌恶杀戮。",
		"final_oath": "唯有江砚秋的真情能驱散她的自卑与恐惧。她甘愿将天心剑意彻底交托，伞剑合一，为你执伞一生、共御风雨。",
		"cg_gallery": [
			{"path": "res://assets/art/ending_cgs/cg_story_chuxi_qinglan.webp", "caption": "断桥雨夜 · 伞柄首度抽出「清澜」古剑"},
			{"path": "res://assets/art/ending_cgs/cg_story_heroines_duo.webp", "caption": "双姝初逢 · 杭州林楚汐与成都祝红缨"},
			{"path": "res://assets/art/ending_cgs/cg_story_six_heroes_alliance.webp", "caption": "群侠并肩 · 碧水天心决破围"},
		],
		"lore_beats": [
			{"flag": "heroine_chuxi_1_done", "title": "第 1 幕 · 初识 · 伞下同舟", "text": "断桥烟雨寻回西湖散落抄本，细数草木雨声，她从怯弱躲闪到雨中相视一笑，亲手赠予你一枚菖蒲香囊。"},
			{"flag": "heroine_chuxi_2_done", "title": "第 2 幕 · 渐知 · 听雨辨心", "text": "听雨阁重伤气血逆行之际，她雨夜握住你的手以玉竹笛音梳理剑气，露出了能洞察剑意流动的惊人天赋。"},
			{"flag": "heroine_chuxi_3_done", "title": "第 3 幕 · 相恋 · 倾盖如故", "text": "朝廷暗探与魔门爪牙围攻听雨阁，她首次抽出伞中「清澜」古剑救你于危急，靠在你肩头坦承心意与畏惧。"},
			{"flag": "heroine_chuxi_4_done", "title": "第 4 幕 · 终局揭秘 · 执手共白头", "text": "孤山秘室揭开天心阁守卷人宿命，《天心剑谱》与碧荷清漪伞剑彻底交托，立约一生共御风雨。"},
		],
		"depth_profile": {
			"surface": "临安旧书肆里怯生生低头抄书、被人数落只会轻咬嘴唇的小姑娘。",
			"secret": "《天心剑谱》末代守卷人，青伞伞骨全用前朝古剑重打炼心，一伞可定江潮雨阵。",
			"beauty": "天生「剑心通明」让她厌恶一切刀兵争杀，却会在旁人急需护卫时立刻拔剑站在阵眼。",
			"shadow": "常年把灭门悲灾疑心成自己的灾劫宿命，越是在乎身边之人，越下意识先把对方推远。",
			"peer_quote": "祝红缨：「起初我还当林姑娘风一吹就倒，直到见她提伞挡开十支冷箭都没湿袖角！」",
		},
		"ensemble_scene_id": "story_ensemble_secret_keepers",
		"ensemble_scene_label": "▶ 合演剧场 · 《藏经斋夜捉暗手》",
		"ensemble_scene_id_2": "story_ensemble_umbrella_and_wine",
		"ensemble_scene_label_2": "▶ 合演剧场 · 《听雨伞与红缨酒》",
	},
	{
		"id": "hongying",
		"heroine_id": "hongying",
		"city_id": "chengdu",
		"name": "祝红缨",
		"title": "锦里火红刃 · 烈酒热肠",
		"true_title": "赤卫军遗孤统领",
		"seal": "红缨",
		"group": "heroines",
		"birthday": "夏至 / 狮子座（ENFJ · 主人公）",
		"region": "成都府 · 锦里醉仙居 / 蜀南大镖局",
		"faction": "锦里醉仙居爽辣女掌柜 · 蜀南镖局少东家",
		"true_identity": "古蜀前朝暗卫「赤卫军」最后一任统领遗孤 · 千户将士遗孀孤儿的守护人",
		"weapon": "双股斩风短刀、流火飞星镖",
		"signature": "烈火燎原双刃 · 赤绸破阵刀（爆发与突击）",
		"portrait": "res://assets/art/chapter1_cast/busts/hongying_smile.webp",
		"accent": Color("#a83424"),
		"gifts": ["竹叶青", "青穗剑穗", "川蜀辣酒"],
		"quote": "「尝一盏辣酒，砍翻两桌恶徒。江砚秋，你若敢怂，姑奶奶可不带你玩！」",
		"bio": "一袭火红蜀锦短打现身锦里醉仙居的飒爽女子，能踩着长凳大口灌酒、笑声如铃间双刀劈退恶徒，还顺手给你塞来一大碗老灶火锅。大大咧咧、黑白两道呼风唤雨，总打趣叫你「砚秋弟」，眼底却藏着极少让人察觉的寂寥与警惕。",
		"mystery_clues": [
			"区区客栈老板娘，腰间却挂着一块刻有古蜀图腾的青铜玄铁令；",
			"锦里街巷里的乞儿、小贩与盲眼琴师见到她时，眼神竟带着军纪般的敬畏；",
			"看似爱财泼辣，却暗中将客栈大笔银钱送往蜀南荒村，且常在深夜独自包扎深可见骨的刀伤；",
			"每当被问起身上的旧疤与过往，她总用一碗辣酒把人灌醉，眼底闪过一丝孤寂。",
		],
		"truth_detail": "祝红缨根本不是寻常镖头，而是古蜀遗脉、镇守边关的「赤卫军」最后一任统领遗孤。她身后背负着上千名战死将士遗孀与孤儿的生计，所谓泼辣八面玲珑，只是她撑起地下暗卫网络、对抗朝廷鹰犬的保护色。",
		"final_oath": "「江砚秋，从今往后，我的刀护着这天下，而我的命……交给你了。」定情之后，她展露出最坦荡深沉的温柔，成为同生共死的并肩至伴。",
		"cg_gallery": [
			{"path": "res://assets/art/ending_cgs/cg_story_heroines_duo.webp", "caption": "双姝风姿 · 成都祝红缨与杭州林楚汐"},
			{"path": "res://assets/art/ending_cgs/cg_story_hongying_ginkgo.webp", "caption": "银杏血战 · 剑刃双飞破锦里重围"},
			{"path": "res://assets/art/ending_cgs/cg_story_six_heroes_alliance.webp", "caption": "烈火见真金 · 蜀山六侠护川南"},
		],
		"lore_beats": [
			{"flag": "heroine_hongying_1_done", "title": "第 1 幕 · 初识 · 痛饮狂歌", "text": "锦里醉仙居双刀解围塞上老灶火锅，陪她押镖捉贼，在市井灯火里初瞥那枚古蜀青铜玄铁令。"},
			{"flag": "heroine_hongying_2_done", "title": "第 2 幕 · 渐知 · 烈火微寒", "text": "锦里夜袭后撞见她在月下断石桥旁独自包扎刀伤，首次卸下防备坦吐「想被人护在身后」，并交付赤卫玄铁令。"},
			{"flag": "heroine_hongying_3_done", "title": "第 3 幕 · 相恋 · 同生共死", "text": "宿敌追杀锦里她欲独赴死劫，你策马折返在漫天金黄银杏叶中与她双剑双刀血战突围，密室落泪回吻定情。"},
			{"flag": "heroine_hongying_4_done", "title": "第 4 幕 · 终局揭秘 · 烈火见真金", "text": "醉仙居九灯密室揭晓古蜀「赤卫军」统领遗孤真相与千户孤孀旧簿，立下同生共死江湖誓言。"},
		],
		"depth_profile": {
			"surface": "爱财泼辣、踩长凳大口喝辣酒的锦里醉仙居爽辣老板娘。",
			"secret": "统领赤卫军遗孤地下联络网，把客栈与镖局大部分收益偷偷寄往蜀南边关荒村孤寡。",
			"beauty": "哪怕自己刀伤深可见骨也要笑嘻嘻塞给别人一碗滚烫火锅，从不肯把苦字递给同行者。",
			"shadow": "习惯了当所有人的顶梁柱，死局压境时第一反应总是推开同伴独自冲进火海挡刀。",
			"peer_quote": "莫笑生：「锦里最会演戏的不是我——那位老板娘拿算盘声盖住了多少年深夜剪纱布声！」",
		},
		"ensemble_scene_id": "story_ensemble_wanli_scabbard",
		"ensemble_scene_label": "▶ 合演剧场 · 《万里桥典鞘换酒》",
		"ensemble_scene_id_2": "story_ensemble_umbrella_and_wine",
		"ensemble_scene_label_2": "▶ 合演剧场 · 《听雨伞与红缨酒》",
	},
	{
		"id": "situ_qingmo",
		"name": "司徒清墨",
		"title": "藏经宿老 · 守阁执简",
		"seal": "清墨",
		"group": "sect",
		"faction": "蜀山剑门 · 藏经阁",
		"weapon": "古竹简 · 守阁青铜长剑",
		"signature": "墨简穿云 · 古谱封穴",
		"portrait": "res://assets/art/chapter1_cast/busts/situ_qingmo_smile.webp",
		"accent": Color("#4a6661"),
		"quote": "「纸上剑理终归是墨痕；能于青石坪上接住三行残谱，才算读活了蜀山古卷。」",
		"bio": "守候蜀山藏经阁数十载的雅致宿老，终日与泛黄竹简、历代剑谱校注为伴。与掌门叶知闲相交半生，平日少离阁门，一旦出手便以静制躁、专锁后辈急功浮气。",
		"lore_beats": [
			{"flag": "", "title": "阁前墨香", "text": "晨光穿银杏洒满藏经阁石坪，常与叶知闲对坐校勘《蜀道残谱》。"},
			{"flag": "spar_cangjing_pavilion_won", "title": "青石证谱", "text": "于藏经阁前青石坪亲自考校定桩与变招，见后辈踏稳墨韵方才含笑收简。"},
		],
		"depth_profile": {
			"surface": "捧着古竹简、言辞温润慢缓的藏经阁白发老学究。",
			"secret": "早年曾将数卷易致走火入魔的险谱亲手封入夹壁，只留中正平和之本予门下弟子。",
			"beauty": "哪怕面对急切求胜的少年，也总愿多留半盏茶的耐心，把破绽拆成几句平实话点透。",
			"shadow": "常自责当年未能拦住离山旧友，生怕自己守住了一屋书卷却守不住活生生的人心。",
			"peer_quote": "叶知闲：「清墨师兄看着只在翻书，真若动起守阁剑来，山门里没几个接得稳。」",
		},
		"ensemble_scene_id": "story_ensemble_secret_keepers",
		"ensemble_scene_label": "▶ 合演剧场 · 《藏经斋夜捉暗手》",
	},
	{
		"id": "chisong_zi",
		"name": "赤松子",
		"title": "丹霞炼师 · 护炉老道",
		"seal": "赤松",
		"group": "sect",
		"faction": "蜀山外院 · 丹霞炼炉坪",
		"weapon": "火纹青铜重药杖",
		"signature": "九转丹火劈 · 药气归元",
		"portrait": "res://assets/art/chapter1_cast/busts/chisong_zi_fierce.webp",
		"accent": Color("#9c4d2e"),
		"quote": "「炉火讲个烈字，药性讲个诚字！若心浮手抖，再好的灵露也熬成一锅苦灰！」",
		"bio": "长驻蜀山丹霞炼炉坪的爽朗老道，红棕长须常沾炉灰，扛一柄沉甸甸的青铜重药杖。嘴上总嫌百草园小辈乱改方子，背地里却最护短，每逢下山必往弟子包里多塞几丸保命丹。",
		"lore_beats": [
			{"flag": "", "title": "炉坪火光", "text": "申时丹霞映红青铜大丹炉，炼药之余常以重药杖考校门人筋骨气血。"},
			{"flag": "spar_alchemy_court_won", "title": "丹火印许", "text": "见江砚秋护住小棠连破丹火烈锋，哈哈大笑赠出秘炼九转甘露散。"},
		],
		"depth_profile": {
			"surface": "脾气火暴、动不动吹胡子怒目的炼丹坪大嗓门老道。",
			"secret": "唐小棠改出的几张平民止血散方子，其实都是他深夜偷偷替着补齐君臣药引。",
			"beauty": "嘴硬心软，凡有门人远行赴险，连夜不睡也要守着炉火多炼两丸护心丹。",
			"shadow": "早年曾有一炉急火误药险些伤及同门，从此立誓再不许半点浮躁靠近丹炉。",
			"peer_quote": "唐小棠：「赤松师叔骂人嗓门大得像打雷，可每次我手划破了，第一个冲过来包扎的就是他！」",
		},
		"ensemble_scene_id": "story_ensemble_jinjiang_herb_night",
		"ensemble_scene_label": "▶ 合演剧场 · 《锦江夜验百草箱》",
	},
	{
		"id": "li_cangya",
		"name": "厉苍崖",
		"title": "剑陵狂客 · 守碑孤刃",
		"seal": "苍崖",
		"group": "rivals",
		"faction": "蜀山后崖 · 残剑云台",
		"weapon": "断崖玄铁阔刃",
		"signature": "断崖裂云斩 · 残锋问骨",
		"portrait": "res://assets/art/chapter1_cast/busts/li_cangya_fierce.webp",
		"accent": Color("#5c6368"),
		"quote": "「葬在这片崖上的前辈，哪个当年不曾骄傲？说！你练剑是为青史虚名，还是敢替身后人挡刃！」",
		"bio": "独坐蜀山后崖残剑云台的孤绝剑客，灰白长发束于脑后，披风历风雪而不换。他替数十柄无主古剑守陵十年，只愿向每一位登崖试剑的后来者讨一个不虚伪的回答。",
		"lore_beats": [
			{"flag": "", "title": "残碑孤影", "text": "暮霞染金残剑云台，数十柄无主古剑随山风齐鸣，他独坐碑下擦拭玄铁阔刃。"},
			{"flag": "spar_jianzhong_cliff_won", "title": "剑骨相托", "text": "于古剑共鸣格正面接下江砚秋剑锋后，难得舒眉一笑，认可其护人之心。"},
		],
		"depth_profile": {
			"surface": "言语锐利、浑身带着风霜冷硬气的后崖守陵狂客。",
			"secret": "崖上插着的无主断剑里，有一半是他当年亲手送葬的昔日同行旧友遗兵。",
			"beauty": "绝不向名头低头，却肯替从未相识的小辈死守一段不讨好、不弯腰的真剑骨。",
			"shadow": "长年困在故人离去的遗憾里，总怀疑天下真侠早随那一代人埋进了云雾。",
			"peer_quote": "余观涛：「苍崖性子硬得像块生铁，可若叫他挑一个值得托付后背的人，眼力比谁都准。」",
		},
		"ensemble_scene_id": "story_ensemble_twin_altars_resonance",
		"ensemble_scene_label": "▶ 合演剧场 · 《双坛剑魄共鸣》",
	},
	{
		"id": "canglan_ke",
		"name": "苍澜客",
		"title": "三峡水剑 · 逐浪侠士",
		"seal": "苍澜",
		"group": "rivals",
		"faction": "川江三峡 · 水剑一脉",
		"weapon": "青江浪锋剑",
		"signature": "三峡推浪 · 逆水截锋",
		"portrait": "res://assets/art/chapter1_cast/busts/canglan_ke_smile.webp",
		"accent": Color("#2e6688"),
		"quote": "「三峡急流教会我一件事——剑若跟着水势走，便无坚不克，无滞不破！」",
		"bio": "逆川江急流而上的爽朗青年剑客，一袭蓝白水波交领衣衫，笑意清朗坦荡。平生最爱寻各地激流瀑布试剑，闻蜀山洗剑潭水势灵动，特来拜会切磋。",
		"lore_beats": [
			{"flag": "", "title": "逆流而来", "text": "携青江锋刃自三峡乘舟入川，于飞瀑水雾间独自演练推浪剑步。"},
			{"flag": "spar_waterfall_pool_won", "title": "洗剑知己", "text": "与江砚秋在水岸青石激战数合，欢喜互换川江水道消息与破浪心得。"},
		],
		"depth_profile": {
			"surface": "笑容爽利、爱找急流瀑布比试身手的江湖自在少年剑客。",
			"secret": "早年曾是三峡纤夫之子，靠一根竹竿借水势卸力悟出了如今名动江上的推浪剑。",
			"beauty": "直爽重义，遇上船帮遇险或河道塞船，往往收起长剑先跳水帮忙拉绳。",
			"shadow": "过于迷信顺势快变，偶尔遇到死守不退的硬阵时容易急于求变而露出破绽。",
			"peer_quote": "陆沉舟：「这小子剑法像三峡春汛，轻快凶猛，偏偏心里还留着江边纤夫那股实在劲！」",
		},
		"ensemble_scene_id": "story_ensemble_wanli_scabbard",
		"ensemble_scene_label": "▶ 合演剧场 · 《万里桥典鞘换酒》",
	},
	{
		"id": "hua_qianluo",
		"name": "花千络",
		"title": "锦官绣刃 · 金梭堂主",
		"seal": "千络",
		"group": "rivals",
		"faction": "成都府 · 金梭堂",
		"weapon": "夺丝金梭刃 · 赤锦丝",
		"signature": "飞锦夺丝 · 朱线锁步",
		"portrait": "res://assets/art/chapter1_cast/busts/hua_qianluo_fierce.webp",
		"accent": Color("#a8342b"),
		"quote": "「锦官织坊的头批金丝，凭什么只供世家作华衣？我金梭堂出的价，每一文都落进绣娘口袋！」",
		"bio": "高马尾赤发带、着朱红金纹蜀锦短衣的干练女堂主，指间牵着细密如剑的赤红锦线，另一手暗扣金梭短刃。在成都盐帮与织坊之间行事果断凌厉，人称锦官绣刃。",
		"lore_beats": [
			{"flag": "", "title": "蜀锦争锋", "text": "朱霞垂锦间现身蜀锦织坊，欲拦下北运天蚕丝为堂中绣坊争活路。"},
			{"flag": "bashu_view_brocade_guild_won", "title": "知止同心", "text": "听明北境军士冬甲急用后干脆收梭让路，与蜀山同门化敌为友。"},
		],
		"depth_profile": {
			"surface": "出手冷辣、算计分毫必争的盐帮金梭堂女堂主。",
			"secret": "她争高价抢丝，只为保住织坊里数十户失去青壮的老幼绣娘不被恶商压低工钱。",
			"beauty": "一旦听明白事情轻重关乎边关寒士，毫不迟疑舍弃重金承诺，亲手放行头批金丝。",
			"shadow": "多年独撑堂口，对官商门派天生带着十成戒心，绝不肯轻信任何空口许诺。",
			"peer_quote": "祝红缨：「别看花堂主眼神利得像刀子，锦里城南好几家织娘孤儿，都是她暗里照应的！」",
		},
		"ensemble_scene_id": "story_ensemble_umbrella_and_wine",
		"ensemble_scene_label": "▶ 合演剧场 · 《听雨伞与红缨酒》",
	},
	{
		"id": "pei_qingci",
		"name": "裴清辞",
		"title": "浣花诗剑 · 草堂隐士",
		"seal": "清辞",
		"group": "rivals",
		"faction": "成都府 · 杜甫草堂",
		"weapon": "素玉竹诗剑",
		"signature": "秋风破茅剑 · 竹露清心",
		"portrait": "res://assets/art/chapter1_cast/busts/pei_qingci_smile.webp",
		"accent": Color("#467568"),
		"quote": "「安得广屋千万间——工部诗有大仁，江湖剑亦当如此。今日不伤一竹一叶，以剑代诗请教！」",
		"bio": "长发玉簪、一袭淡青竹纹长衫的成都草堂隐士，日常捧诗卷伴修竹清露，腰畔却佩着一柄温润素玉剑。不争江湖虚名，唯敬胸怀民生的仁者之剑。",
		"lore_beats": [
			{"flag": "", "title": "竹径吟风", "text": "晨光斜落杜甫草堂茅檐，合上诗卷笑迎前来拜会的蜀山弟子。"},
			{"flag": "bashu_view_dufu_caotang_won", "title": "以诗证剑", "text": "与江砚秋、顾云舟于修竹间点到为止过招，赞其剑意中正有草堂风骨。"},
		],
		"depth_profile": {
			"surface": "超然物外、只与诗卷清竹作伴的草堂淡雅文士。",
			"secret": "每逢川西水患秋荒，他总会默默抄书换银，暗中送到草堂外的施粥棚与茅舍。",
			"beauty": "哪怕动剑相试，也绝不踩折一枝新竹、不惊飞一只林鸟，风骨清朗如玉。",
			"shadow": "常在入世济民与避世清修之间反复自省，最怕清谈文字救不了眼前寒苦之人。",
			"peer_quote": "顾云舟：「与裴兄对剑恰似品雨前清茶，看似无声无息，却句句直叩剑心根本。」",
		},
		"ensemble_scene_id": "story_ensemble_three_blades_night",
		"ensemble_scene_label": "▶ 合演剧场 · 《松崖三剑之夜》",
	},
	{
		"id": "liu_qianshang",
		"name": "柳千盏",
		"title": "醉荷狂客 · 酒剑散仙",
		"seal": "千盏",
		"group": "rivals",
		"faction": "临安府 · 曲院风荷",
		"weapon": "秋水阔剑 · 青瓷酒碗",
		"signature": "醉踏风荷 · 荷香剑旋",
		"portrait": "res://assets/art/chapter1_cast/busts/liu_qianshang_smile.webp",
		"accent": Color("#3b7365"),
		"quote": "「想讨坊里压箱底的十年荷花酒？先接老夫三招醉步踏荷！谁溅湿酒坛半滴就算败！」",
		"bio": "碧荷敞领长衫、红布束腰的西湖自在酒剑客，左手总托一只青瓷酒碗，右肩斜靠秋水阔剑。终日醉倚曲院风荷廊桥，看似散漫不羁，脚下步法却稳如巨石、滴酒不洒。",
		"lore_beats": [
			{"flag": "", "title": "醉倚荷廊", "text": "曲院酒香扑鼻，仰头饮尽半碗荷花酒笑拦求酒访客。"},
			{"flag": "westlake_view_lotus_yard_won", "title": "醇酒论交", "text": "护住酒坛未洒半滴后痛快开坛，邀江砚秋与唐小棠共饮并授醉步卸力法门。"},
		],
		"depth_profile": {
			"surface": "爱酒如命、爱拿陈年酒坛考校后辈的曲院醉汉狂客。",
			"secret": "早年曾是北境军中探路剑手，厌烦了同袍虚耗后归隐西湖，拿酒香盖住旧日风雪梦。",
			"beauty": "洒脱痛快、重情重诺，只要认可了对方的侠心，压箱底的好酒说开就开。",
			"shadow": "嘴上说再不管天下是非，每闻雁门北关传信时，手指总下意识按紧阔剑剑柄。",
			"peer_quote": "谢清秋：「柳先生看似醉得连路都走不直，可西湖边三年来没人能震洒他碗里半滴酒。」",
		},
		"ensemble_scene_id": "story_ensemble_westlake_tea_scroll",
		"ensemble_scene_label": "▶ 合演剧场 · 《断桥茶烟护残卷》",
	},
	{
		"id": "shen_qiushui",
		"name": "沈秋水",
		"title": "丹枫剑隐 · 花港园主",
		"seal": "秋水",
		"group": "rivals",
		"faction": "临安府 · 花港观鱼",
		"weapon": "秋水细剑",
		"signature": "红鲤穿波 · 惊澜不染",
		"portrait": "res://assets/art/chapter1_cast/busts/shen_qiushui_smile.webp",
		"accent": Color("#9c4237"),
		"quote": "「观这池锦鲤『游而不惊水纹』，剑亦如是——至快至灵之招，往往落地无声。」",
		"bio": "素白剑衣外披丹枫披帛的西湖花港园主，黑发白带簪朱珠，神情静如秋水。平日倚栏观鱼赏枫，出手却迅疾轻灵如红鲤穿波，是西湖鲜为人知的快剑剑隐。",
		"lore_beats": [
			{"flag": "", "title": "枫桥观鲤", "text": "红枫飘落清池锦鲤之间，倚栏微笑静候江南传闻里的轻灵剑客。"},
			{"flag": "westlake_view_huagang_won", "title": "无声印剑", "text": "与江砚秋、顾云舟试招罢，微笑赠出丹枫剑穗，称其步法已得几分静气。"},
		],
		"depth_profile": {
			"surface": "淡泊清冷、终日倚在花港枫桥边安静观鱼的女园主。",
			"secret": "早年曾一剑逼退闹市恶霸护下整座鱼港，收剑后便再不与外人提自己过往名号。",
			"beauty": "极爱护寻常安宁与草木生机，纵然比武切磋也力求不惊扰水下锦鲤与落枫。",
			"shadow": "性情过于内向疏离，习惯独自立在热闹之外，少有人能走近她平静表象后的心事。",
			"peer_quote": "林楚汐：「秋水姐的步法像枫叶落进湖心，连听剑楼师姐都常去向她请教起势呢。」",
		},
		"ensemble_scene_id": "story_ensemble_westlake_tea_scroll",
		"ensemble_scene_label": "▶ 合演剧场 · 《断桥茶烟护残卷》",
	},
]

var _state: Dictionary = {}
var _sandbox: bool = true
var _filter_group: String = "all"
var _selected_id: String = "jiang"
var _reveal_heroine_spoiler: bool = false
var _reveal_villain_spoiler: bool = false

var _frame: PanelContainer
var _filter_buttons: Dictionary = {}
var _list_vbox: VBoxContainer
var _entry_buttons: Dictionary = {}
var _met_lbl: Label
var _portrait_frame: PanelContainer
var _portrait_rect: TextureRect
var _emblem_card: Control
var _emblem_lbl: Label
var _seal_lbl: Label
var _portrait_tween: Tween
var _detail_vbox: VBoxContainer
var _portrait_expr: String = "smile"
var _expr_bar: HBoxContainer
var _expr_btns: Dictionary = {}
var _layout_mode: String = ""


func _init() -> void:
	name = "XiakeCastDossierOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 1400
	var bd := StyleBoxFlat.new()
	bd.bg_color = Color(0.16, 0.19, 0.17, 0.36)
	add_theme_stylebox_override("panel", bd)


func _ready() -> void:
	if not resized.is_connected(_sync_responsive_size):
		resized.connect(_sync_responsive_size)
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_sync_responsive_size):
		get_viewport().size_changed.connect(_sync_responsive_size)


func _resolved_viewport_size() -> Vector2:
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2.ZERO
	if vp.x <= 10.0 or vp.y <= 10.0:
		vp = size if (size.x > 10.0 and size.y > 10.0) else Vector2(1440.0, 900.0)
	return vp


func _compute_layout_mode(vp: Vector2) -> String:
	if vp.y > 0.0 and vp.y <= 460.0 and vp.x > vp.y:
		return "compact_land"
	elif vp.x > 0.0 and vp.x <= 560.0:
		return "narrow_port"
	return "desktop"


func _sync_responsive_size() -> void:
	if not is_instance_valid(_frame):
		return
	var vp := _resolved_viewport_size()
	var mode := _compute_layout_mode(vp)
	_frame.custom_minimum_size = Vector2(minf(1140.0, maxf(300.0, vp.x - 16.0)), minf(760.0, maxf(320.0, vp.y - 16.0)))
	if mode != _layout_mode:
		_rebuild_ui()


static func find_character(char_id: String) -> Dictionary:
	for c: Dictionary in CHARACTERS:
		if str(c.get("id", "")) == char_id:
			return c
	return CHARACTERS[0]


static func is_character_met(spec: Dictionary, state: Dictionary, sandbox: bool) -> bool:
	if sandbox or state.is_empty():
		return true
	var cid := str(spec.get("id", ""))
	if cid in ["jiang", "ye_zhixian", "tinglan"]:
		return true
	var flags := state.get("flags", {}) as Dictionary
	var ch2_prog := Chapter2Director.load_progress()
	match cid:
		"xiaotang":
			return BuildSystem.is_companion_unlocked("xiaotang", state, false)
		"yunzhou":
			return BuildSystem.is_companion_unlocked("yunzhou", state, false)
		"uncle_guantao":
			return bool(flags.get("uncle_guantao_met", false)) or bool(ch2_prog.get("guantao_won", false))
		"lu_chenzhou":
			return bool(flags.get("spar_rival_duel_won", false)) or bool(flags.get("ch2_chengdu_won", false)) or bool(ch2_prog.get("chengdu_won", false))
		"xie_qingqiu", "xihu_musician":
			return bool(flags.get("hangzhou_trial_won", false)) or bool(flags.get("ch2_hangzhou_won", false)) or bool(ch2_prog.get("hangzhou_won", false))
		"boss_xuanxiao":
			return bool(flags.get("wentian_boss_tried", false)) or bool(flags.get("wentian_boss_won", false))
		"boss_cangyuan":
			return bool(flags.get("ch2_altar_won", false)) or bool(ch2_prog.get("altar_won", false))
		"moxiaosheng":
			return bool(flags.get("ch2_chengdu_won", false)) or bool(flags.get("ch2_altar_won", false)) or bool(ch2_prog.get("chengdu_won", false))
		"xiaozhige":
			return bool(flags.get("ch2_altar_won", false)) or bool(ch2_prog.get("altar_won", false)) or bool(flags.get("wentian_boss_won", false))
		"jinjiang_archer":
			return bool(flags.get("chengdu_escort_won", false)) or bool(flags.get("chengdu_visited", false)) or bool(ch2_prog.get("chengdu_won", false))
		"su_ahe":
			return bool(flags.get("herb_delivery_done", false)) or bool(flags.get("escort_delivered", false))
		"luo_songnian":
			return bool(flags.get("ferry_clue_herbs", false)) or bool(flags.get("empty_tray_returned", false))
		"uncle_liu":
			return bool(flags.get("bookstall_studied", false))
		"tea_doctor":
			return bool(flags.get("town_tea_greeted", false))
		"chuxi":
			return bool(flags.get("heroine_chuxi_1_done", false)) or bool(flags.get("hangzhou_visited", false)) or int((state.get("stats", {}) as Dictionary).get("affinity_chuxi", 0)) > 0
		"hongying":
			return bool(flags.get("heroine_hongying_1_done", false)) or bool(flags.get("chengdu_visited", false)) or int((state.get("stats", {}) as Dictionary).get("affinity_hongying", 0)) > 0
		"situ_qingmo":
			return bool(flags.get("spar_cangjing_pavilion_won", false))
		"chisong_zi":
			return bool(flags.get("spar_alchemy_court_won", false))
		"li_cangya":
			return bool(flags.get("spar_jianzhong_cliff_won", false))
		"canglan_ke":
			return bool(flags.get("spar_waterfall_pool_won", false))
		"hua_qianluo":
			return bool(flags.get("bashu_view_brocade_guild_won", false))
		"pei_qingci":
			return bool(flags.get("bashu_view_dufu_caotang_won", false))
		"liu_qianshang":
			return bool(flags.get("westlake_view_lotus_yard_won", false))
		"shen_qiushui":
			return bool(flags.get("westlake_view_huagang_won", false))
	return false


func open_dossier(state_dict: Dictionary, is_sandbox: bool, theme_res: Theme = null, initial_char_id := "") -> void:
	_state = state_dict.duplicate(true)
	_sandbox = is_sandbox
	if not initial_char_id.is_empty():
		_selected_id = initial_char_id
	elif _selected_id.is_empty():
		_selected_id = "jiang"
	if theme_res != null:
		theme = theme_res
	_rebuild_ui()
	if OS.has_feature("web") and not CityPackStreamer.is_sword_arts_ready():
		CityPackStreamer.ensure_sword_arts_loaded(self, func() -> void:
			if is_instance_valid(self):
				_refresh_detail()
		)
	WuxiaUiSfx.play(self, "page_turn", -6.0)


func _style_box(bg: Color, border: Color, bw := 1, rad := 7, pad := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(rad)
	s.set_content_margin_all(pad)
	return s


func _lbl(txt: String, fs: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _make_fact_chip(fact_t: String) -> PanelContainer:
	var fp := PanelContainer.new()
	fp.add_theme_stylebox_override("panel", _style_box(CARD_BG, BORDER, 1, 5, 5))
	fp.add_child(_lbl(fact_t, 14, INK))
	return fp


func _style_btn(btn: Button, active: bool) -> void:
	var bg := Color(0.86, 0.94, 0.90, 0.88) if active else Color(0.97, 0.95, 0.91, 0.80)
	var br := Color("#3f7865") if active else BORDER
	var fg := Color("#143d30") if active else INK
	btn.add_theme_stylebox_override("normal", _style_box(bg, br, 1, 8, 7))
	btn.add_theme_stylebox_override("hover", _style_box(Color(0.80, 0.91, 0.86, 0.95) if active else Color(0.91, 0.96, 0.93, 0.90), GOLD_BRIGHT, 1, 8, 7))
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", fg)


func _filtered_characters() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Dictionary in CHARACTERS:
		if _filter_group == "all" or str(c.get("group", "")) == _filter_group:
			out.append(c)
	return out


func _rebuild_ui() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_filter_buttons.clear()
	_entry_buttons.clear()

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.name = "CastDossierCard"
	_frame = card
	var vp := _resolved_viewport_size()
	var mode := _compute_layout_mode(vp)
	_layout_mode = mode
	var is_compact_land := (mode == "compact_land")
	var is_narrow_port := (mode == "narrow_port")
	var compact := (mode != "desktop")
	card.custom_minimum_size = Vector2(minf(1140.0, maxf(300.0, vp.x - 16.0)), minf(760.0, maxf(320.0, vp.y - 16.0)))
	card.add_theme_stylebox_override("panel", _style_box(PAPER, Color(0.66, 0.63, 0.52, 0.72), 1, 12, 8 if compact else 18))
	center.add_child(card)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 6 if compact else 10)
	card.add_child(root_v)

	# Header Row
	var hdr: Container = VBoxContainer.new() if is_narrow_port else HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6 if compact else 8)
	root_v.add_child(hdr)

	var title_lbl := _lbl("蜀山江湖 · 人物志", 18 if compact else 26, INK)
	hdr.add_child(title_lbl)

	var f_row: Container = HFlowContainer.new() if is_narrow_port else HBoxContainer.new()
	f_row.add_theme_constant_override("separation" if not is_narrow_port else "h_separation", 4 if compact else 6)
	if is_narrow_port:
		f_row.add_theme_constant_override("v_separation", 4)
	hdr.add_child(f_row)

	for pair: Array in [
		["all", "全部人物"],
		["sect", "蜀山师门"],
		["heroines", "双城红颜"],
		["rivals", "江湖名宿"],
		["folk", "山野故旧"],
	]:
		var gid := str(pair[0])
		var fb := Button.new()
		fb.name = "CastFilter_" + gid
		fb.text = str(pair[1])
		fb.custom_minimum_size = Vector2(68.0 if compact else 88.0, 26.0 if compact else 32.0)
		if compact:
			fb.add_theme_font_size_override("font_size", 13)
		fb.pressed.connect(func() -> void: _select_filter(gid))
		f_row.add_child(fb)
		_filter_buttons[gid] = fb

	if not is_narrow_port:
		var sp := Control.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hdr.add_child(sp)

	var met_cnt := 0
	for c_m: Dictionary in CHARACTERS:
		if is_character_met(c_m, _state, _sandbox):
			met_cnt += 1
	_met_lbl = _lbl("已结识 %d / %d 位" % [met_cnt, CHARACTERS.size()], 11 if compact else 13, JADE)
	_met_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_met_lbl)

	var cls_b := Button.new()
	cls_b.name = "CloseCastDossierButton"
	cls_b.text = "合上 [Esc/P]"
	cls_b.custom_minimum_size = Vector2(88.0 if compact else 106.0, 26.0 if compact else 32.0)
	if compact:
		cls_b.add_theme_font_size_override("font_size", 13)
	_style_btn(cls_b, false)
	cls_b.pressed.connect(func() -> void: closed.emit())
	hdr.add_child(cls_b)

	root_v.add_child(HSeparator.new())

	# Main Two-Pane Body
	var body: Container = VBoxContainer.new() if is_narrow_port else HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8 if compact else 12)
	root_v.add_child(body)

	# Left Character Roster
	var left_panel := PanelContainer.new()
	left_panel.custom_minimum_size = Vector2(0, 124) if is_narrow_port else (Vector2(186, 0) if is_compact_land else Vector2(286, 0))
	left_panel.add_theme_stylebox_override("panel", _style_box(Color(0.95, 0.94, 0.90, 0.80), BORDER, 1, 10, 6 if compact else 8))
	body.add_child(left_panel)

	var left_scroll := ScrollContainer.new()
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_panel.add_child(left_scroll)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 6)
	left_scroll.add_child(_list_vbox)

	# Right Character Dossier Panel
	var right_panel := PanelContainer.new()
	right_panel.name = "CastDetailPanel"
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override("panel", _style_box(Color(0.98, 0.97, 0.94, 0.82), GOLD, 1, 10, 8 if compact else 14))
	body.add_child(right_panel)

	var right_split: Container = VBoxContainer.new() if is_narrow_port else HBoxContainer.new()
	right_split.add_theme_constant_override("separation", 8 if compact else 16)
	right_panel.add_child(right_split)

	# Left portrait showcase inside detail panel
	_portrait_frame = PanelContainer.new()
	_portrait_frame.name = "CastPortraitFrame"
	_portrait_frame.custom_minimum_size = Vector2(0, 146) if is_narrow_port else (Vector2(154, 190) if is_compact_land else Vector2(268, 360))
	_portrait_frame.clip_contents = true
	_portrait_frame.add_theme_stylebox_override("panel", _style_box(Color(0.93, 0.92, 0.88, 0.85), GOLD, 1, 10, 2))
	right_split.add_child(_portrait_frame)

	var p_holder := Control.new()
	p_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p_holder.clip_contents = true
	_portrait_frame.add_child(p_holder)

	_portrait_rect = TextureRect.new()
	_portrait_rect.name = "CastPortraitRect"
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p_holder.add_child(_portrait_rect)

	_emblem_card = CenterContainer.new()
	_emblem_card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_emblem_card.visible = false
	p_holder.add_child(_emblem_card)
	_emblem_lbl = _lbl("故旧", 44, GOLD_BRIGHT)
	_emblem_card.add_child(_emblem_lbl)

	var seal_box := PanelContainer.new()
	seal_box.name = "CastSealBadge"
	seal_box.anchor_left = 1.0
	seal_box.anchor_right = 1.0
	if compact:
		seal_box.anchor_top = 0.0
		seal_box.anchor_bottom = 0.0
		seal_box.offset_left = -60
		seal_box.offset_right = -8
		seal_box.offset_top = 8
		seal_box.offset_bottom = 32
	else:
		seal_box.anchor_top = 1.0
		seal_box.anchor_bottom = 1.0
		seal_box.offset_left = -74
		seal_box.offset_right = -10
		seal_box.offset_top = -38
		seal_box.offset_bottom = -10
	seal_box.add_theme_stylebox_override("panel", _style_box(CRIMSON, Color("#f4cf7a"), 1, 4, 3 if compact else 4))
	p_holder.add_child(seal_box)
	_seal_lbl = Label.new()
	_seal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_seal_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_seal_lbl.add_theme_font_size_override("font_size", 13 if compact else 16)
	_seal_lbl.add_theme_color_override("font_color", Color("#fff6e0"))
	seal_box.add_child(_seal_lbl)

	_expr_bar = HBoxContainer.new()
	_expr_bar.name = "CastExprBar"
	_expr_bar.anchor_left = 0.0
	_expr_bar.anchor_right = 0.0
	_expr_bar.anchor_top = 1.0
	_expr_bar.anchor_bottom = 1.0
	_expr_bar.offset_left = 6 if compact else 8
	_expr_bar.offset_right = 148 if compact else 172
	_expr_bar.offset_top = -30 if compact else -38
	_expr_bar.offset_bottom = -6 if compact else -10
	_expr_bar.add_theme_constant_override("separation", 3 if compact else 4)
	_expr_bar.visible = false
	p_holder.add_child(_expr_bar)
	_expr_btns.clear()
	for ep: Array in [["smile", "微笑"], ["fierce", "正色"], ["worried", "微惊"]]:
		var ekey := str(ep[0])
		var eb := Button.new()
		eb.name = "CastExprBtn_" + ekey
		eb.text = str(ep[1])
		eb.focus_mode = Control.FOCUS_NONE
		eb.custom_minimum_size = Vector2(40 if compact else 46, 22 if compact else 26)
		eb.add_theme_font_size_override("font_size", 12 if compact else 13)
		eb.pressed.connect(func() -> void:
			_portrait_expr = ekey
			_refresh_portrait_expression()
			WuxiaUiSfx.play(self, "page_turn", -8.0)
		)
		_expr_bar.add_child(eb)
		_expr_btns[ekey] = eb

	# Right scrollable bio column
	var bio_scroll := ScrollContainer.new()
	bio_scroll.name = "CastBioScroll"
	bio_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bio_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bio_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_split.add_child(bio_scroll)

	_detail_vbox = VBoxContainer.new()
	_detail_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_vbox.add_theme_constant_override("separation", 10)
	bio_scroll.add_child(_detail_vbox)

	_refresh_filter_buttons()
	_populate_roster()
	_refresh_detail()


func _select_filter(gid: String) -> void:
	_filter_group = gid
	_refresh_filter_buttons()
	_populate_roster()
	var vis := _filtered_characters()
	var found := false
	for c: Dictionary in vis:
		if str(c.get("id", "")) == _selected_id:
			found = true
			break
	if not found and not vis.is_empty():
		_selected_id = str(vis[0].get("id", "jiang"))
	_refresh_roster_highlight()
	_refresh_detail()
	WuxiaUiSfx.play(self, "page_turn", -7.0)


func _refresh_filter_buttons() -> void:
	for k: Variant in _filter_buttons.keys():
		var b := _filter_buttons[k] as Button
		if is_instance_valid(b):
			_style_btn(b, str(k) == _filter_group)


func _populate_roster() -> void:
	for ch: Node in _list_vbox.get_children():
		_list_vbox.remove_child(ch)
		ch.queue_free()
	_entry_buttons.clear()
	for spec: Dictionary in _filtered_characters():
		var cid := str(spec.get("id", ""))
		var met := is_character_met(spec, _state, _sandbox)
		var b := Button.new()
		b.name = "CastEntryBtn_" + cid
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 50)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var mark := "★" if met else "◇"
		b.text = "%s %s\n   %s" % [mark, str(spec.get("name", "")), str(spec.get("title", ""))]
		b.add_theme_font_size_override("font_size", 15)
		b.pressed.connect(func() -> void:
			_selected_id = cid
			_refresh_roster_highlight()
			_refresh_detail()
			WuxiaUiSfx.play(self, "page_turn", -7.0)
		)
		_list_vbox.add_child(b)
		_entry_buttons[cid] = b
	_refresh_roster_highlight()


func _refresh_roster_highlight() -> void:
	for cid: Variant in _entry_buttons.keys():
		var b := _entry_buttons[cid] as Button
		if not is_instance_valid(b):
			continue
		var sel := (str(cid) == _selected_id)
		var met := is_character_met(find_character(str(cid)), _state, _sandbox)
		var bg := CARD_SEL if sel else (Color(0.98, 0.96, 0.92, 0.85) if met else Color(0.92, 0.90, 0.86, 0.65))
		var brd := GOLD if sel else (Color(0.45, 0.64, 0.56, 0.65) if met else BORDER)
		b.add_theme_stylebox_override("normal", _style_box(bg, brd, 2 if sel else 1, 8, 6))
		b.add_theme_stylebox_override("hover", _style_box(Color(0.83, 0.92, 0.87, 0.92) if sel else Color(0.93, 0.96, 0.94, 0.90), GOLD_BRIGHT, 2 if sel else 1, 8, 6))
		var fg := Color("#143d30") if sel else (INK if met else MUTED)
		b.add_theme_color_override("font_color", fg)
		b.add_theme_color_override("font_hover_color", fg)


func _refresh_portrait_expression() -> void:
	var cid := _selected_id
	var has_bust := BUST_EXPR_MAP.has("%s_smile" % cid)
	if is_instance_valid(_expr_bar):
		_expr_bar.visible = has_bust
	if has_bust:
		for ekey: Variant in _expr_btns.keys():
			var eb := _expr_btns[ekey] as Button
			if is_instance_valid(eb):
				_style_btn(eb, str(ekey) == _portrait_expr)
		var b_path := str(BUST_EXPR_MAP.get("%s_%s" % [cid, _portrait_expr], ""))
		if b_path.is_empty() or not ResourceLoader.exists(b_path):
			for alt_m: String in ["smile", "fierce", "worried"]:
				var ap := str(BUST_EXPR_MAP.get("%s_%s" % [cid, alt_m], ""))
				if not ap.is_empty() and ResourceLoader.exists(ap):
					b_path = ap
					break
		if is_instance_valid(_portrait_rect) and not b_path.is_empty() and ResourceLoader.exists(b_path):
			_portrait_rect.texture = load(b_path) as Texture2D


func _refresh_detail() -> void:
	var spec := find_character(_selected_id)
	var cid := str(spec.get("id", "jiang"))
	var met := is_character_met(spec, _state, _sandbox)
	var p_path := str(spec.get("portrait", ""))
	if BUST_EXPR_MAP.has("%s_smile" % cid):
		var b_path := str(BUST_EXPR_MAP.get("%s_%s" % [cid, _portrait_expr], ""))
		if not b_path.is_empty() and ResourceLoader.exists(b_path):
			p_path = b_path
		else:
			for alt_m: String in ["smile", "fierce", "worried"]:
				var ap := str(BUST_EXPR_MAP.get("%s_%s" % [cid, alt_m], ""))
				if not ap.is_empty() and ResourceLoader.exists(ap):
					p_path = ap
					break
	if is_instance_valid(_portrait_rect) and is_instance_valid(_emblem_card):
		if not p_path.is_empty() and ResourceLoader.exists(p_path):
			_portrait_rect.texture = load(p_path) as Texture2D
			_portrait_rect.visible = true
			_portrait_rect.modulate = Color(1, 1, 1, 1) if met else Color(0.55, 0.52, 0.48, 0.85)
			_emblem_card.visible = false
		else:
			_portrait_rect.texture = null
			_portrait_rect.visible = false
			_emblem_card.visible = true
			_emblem_lbl.text = str(spec.get("seal", "故旧"))
	_refresh_portrait_expression()
	if is_instance_valid(_seal_lbl):
		_seal_lbl.text = str(spec.get("seal", "蜀山"))
	if is_instance_valid(_portrait_frame) and is_inside_tree():
		if _portrait_tween != null and _portrait_tween.is_valid():
			_portrait_tween.kill()
		_portrait_frame.modulate.a = 0.45
		_portrait_tween = create_tween()
		_portrait_tween.tween_property(_portrait_frame, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	for ch: Node in _detail_vbox.get_children():
		_detail_vbox.remove_child(ch)
		ch.queue_free()

	var hdr_r := HBoxContainer.new()
	hdr_r.add_theme_constant_override("separation", 10)
	_detail_vbox.add_child(hdr_r)
	var name_l := _lbl("%s · %s" % [str(spec.get("name", "")), str(spec.get("title", ""))], 22, INK)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_r.add_child(name_l)
	var met_chip := PanelContainer.new()
	met_chip.add_theme_stylebox_override("panel", _style_box(JADE if met else Color("#d6cab2"), GOLD if met else BORDER, 1, 5, 5))
	met_chip.add_child(_lbl("已结识" if met else "江湖待逢", 14, Color("#fff8e4") if met else MUTED))
	hdr_r.add_child(met_chip)

	# Fact pills row
	var meta_row := HFlowContainer.new()
	meta_row.add_theme_constant_override("h_separation", 8)
	meta_row.add_theme_constant_override("v_separation", 4)
	_detail_vbox.add_child(meta_row)
	for fact_t: String in [
		"门庭：" + str(spec.get("faction", "")),
		"兵刃：" + str(spec.get("weapon", "")),
		"代表招数：" + str(spec.get("signature", "")),
	]:
		var fp := PanelContainer.new()
		fp.add_theme_stylebox_override("panel", _style_box(CARD_BG, BORDER, 1, 5, 5))
		fp.add_child(_lbl(fact_t, 14, INK))
		meta_row.add_child(fp)

	# Quote Box
	var q_box := PanelContainer.new()
	q_box.name = "CastQuoteBox"
	q_box.add_theme_stylebox_override("panel", _style_box(Color("#e8dec8"), GOLD, 1, 6, 10))
	q_box.add_child(_lbl(str(spec.get("quote", "")), 16, CRIMSON, true))
	_detail_vbox.add_child(q_box)

	# Dynamic Relationship / Growth Box
	var dyn_box := PanelContainer.new()
	dyn_box.name = "CastDynamicStatsBox"
	dyn_box.add_theme_stylebox_override("panel", _style_box(Color("#e5efe8"), JADE, 1, 6, 10))
	var dyn_v := VBoxContainer.new()
	dyn_v.add_theme_constant_override("separation", 4)
	dyn_box.add_child(dyn_v)
	var flags: Dictionary = BuildSystem.get_sandbox_flags() if (_sandbox or _state.is_empty()) else (_state.get("flags", {}) as Dictionary)
	var stats: Dictionary = _state.get("stats", {}) as Dictionary
	var comp_key := str(spec.get("companion_id", ""))
	var is_heroine := str(spec.get("group", "")) == "heroines"
	var villain_id := str(spec.get("villain_id", ""))
	var is_villain := not villain_id.is_empty()
	var h_prog := StrollEncounters.heroine_progress(cid, _state, _sandbox) if is_heroine else {}
	var v_prog := StrollEncounters.villain_progress(villain_id, _state, _sandbox) if is_villain else {}
	var h_revealed := bool(h_prog.get("truth_revealed", false)) or (_sandbox and _reveal_heroine_spoiler)
	var v_revealed := bool(v_prog.get("truth_revealed", false)) or (_sandbox and _reveal_villain_spoiler)
	var arc_revealed := h_revealed if is_heroine else (v_revealed if is_villain else false)
	if is_heroine or is_villain:
		if is_heroine:
			meta_row.add_child(_make_fact_chip("生辰/性格：" + str(spec.get("birthday", ""))))
		meta_row.add_child(_make_fact_chip("区域：" + str(spec.get("region", ""))))
		var mask_hint := "→（宿命真相待第4幕揭晓）" if is_villain else "→（身世迷雾待第4幕揭晓）"
		var id_txt := str(spec.get("true_identity", "")) if arc_revealed else "【表象身份】" + str(spec.get("faction", "")) + mask_hint
		meta_row.add_child(_make_fact_chip(id_txt))
		if arc_revealed:
			name_l.text = "%s · %s（%s）" % [str(spec.get("name", "")), str(spec.get("title", "")), str(spec.get("true_title", ""))]
	if cid == "jiang":
		var prof := BuildSystem.compute_combat_profile(_state, _sandbox)
		var ev_d := EndingGallery.evaluate_endings(_state, _sandbox)
		dyn_v.add_child(_lbl("◆ 侠客实时修为与剑道总览", 15, JADE))
		dyn_v.add_child(_lbl("剑路「%s」 · 佩剑「%s」 · 剑术 %d · 修为 %d · 理解 %d · 已解锁结局 %d / %d" % [
			str(prof.get("style_name", "松风正剑")),
			str(prof.get("sword_name", "青松木剑")),
			int(stats.get("sword", 8 if _sandbox else 0)),
			int(stats.get("cultivation", 8 if _sandbox else 0)),
			int(stats.get("understanding", 6 if _sandbox else 0)),
			int(ev_d.get("unlocked_count", 1)),
			EndingGallery.ENDING_DEFS.size(),
		], 13, INK, true))
	elif is_heroine:
		var h_done := int(h_prog.get("completed", 0))
		var h_tot := int(h_prog.get("total", 4))
		var h_aff := int(h_prog.get("affinity", 0))
		var gifts_h: Array = spec.get("gifts", []) as Array
		dyn_v.add_child(_lbl("◆ 红颜羁绊与身世解密档案", 15, CRIMSON))
		dyn_v.add_child(_lbl("当前好感度 %d / 100 · 支线解密进度 %d / %d 幕 · 宿命真相：%s" % [
			h_aff,
			h_done,
			h_tot,
			"已完全揭晓" if bool(h_prog.get("truth_revealed", false)) else "层层迷雾待解",
		], 13, INK, true))
		if not gifts_h.is_empty():
			dyn_v.add_child(_lbl("偏爱信物与风物：%s" % "、".join(gifts_h), 14, MUTED, true))
		var h_btn_row := HBoxContainer.new()
		h_btn_row.add_theme_constant_override("separation", 8)
		dyn_v.add_child(h_btn_row)
		var next_enc := h_prog.get("next_enc", {}) as Dictionary
		var cta := Button.new()
		cta.name = "CastHeroineStoryBtn"
		cta.custom_minimum_size = Vector2(218, 32)
		cta.text = "★ 重温终局誓言与羁绊 ▶" if bool(h_prog.get("truth_revealed", false)) else ("★ 前往邂逅 · 开启第 %d 幕解密 ▶" % mini(h_tot, h_done + 1))
		_style_btn(cta, true)
		cta.pressed.connect(func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -6.0)
			heroine_encounter_requested.emit(cid, str(next_enc.get("scene_id", "")), str(next_enc.get("id", "")))
		)
		h_btn_row.add_child(cta)
		if _sandbox and not bool(h_prog.get("truth_revealed", false)):
			var sp_btn := Button.new()
			sp_btn.name = "CastHeroineSpoilerToggle"
			sp_btn.custom_minimum_size = Vector2(146, 32)
			sp_btn.text = "隐藏剧透（迷雾视角）" if _reveal_heroine_spoiler else "预览终局身世剧透"
			_style_btn(sp_btn, _reveal_heroine_spoiler)
			sp_btn.pressed.connect(func() -> void:
				_reveal_heroine_spoiler = not _reveal_heroine_spoiler
				_refresh_detail()
			)
			h_btn_row.add_child(sp_btn)
	elif not comp_key.is_empty():
		var aff_k := BuildSystem.companion_affinity_key(comp_key)
		var aff_v := int(stats.get(aff_k, 80 if _sandbox else 20))
		var yr_cnt := MonthDirector.completed_year_bond_count({"flags": flags}, comp_key)
		var oath_ok := bool(flags.get("bond_oath_%s_done" % comp_key, false))
		var gifts_arr: Array = spec.get("gifts", []) as Array
		dyn_v.add_child(_lbl("◆ 同门实时情义档案", 15, JADE))
		dyn_v.add_child(_lbl("当前情义 %d / 100 · 四季情义已成 %d / 4 幕 · 二阶同心合击：%s" % [
			aff_v,
			yr_cnt,
			"已觉醒" if oath_ok else "待结契觉醒",
		], 13, INK, true))
		if not gifts_arr.is_empty():
			dyn_v.add_child(_lbl("偏爱风物赠礼：%s" % "、".join(gifts_arr), 14, MUTED, true))
	else:
		if is_villain:
			var v_done := int(v_prog.get("completed", 0))
			var v_tot := int(v_prog.get("total", 4))
			dyn_v.add_child(_lbl("◆ 双煞暗线 · 四层剥茧解密档案", 15, CRIMSON))
			dyn_v.add_child(_lbl("当前查案进度 %d / %d 层 · 终局反转：%s" % [
				v_done,
				v_tot,
				"已彻底揭露" if bool(v_prog.get("truth_revealed", false)) else "表象迷雾尚存",
			], 13, INK, true))
			var v_btn_row := HBoxContainer.new()
			v_btn_row.add_theme_constant_override("separation", 8)
			dyn_v.add_child(v_btn_row)
			var next_venc := v_prog.get("next_enc", {}) as Dictionary
			var v_cta := Button.new()
			v_cta.name = "CastVillainStoryBtn"
			v_cta.custom_minimum_size = Vector2(226, 32)
			v_cta.text = "★ 重温第四层终局揭露 ▶" if bool(v_prog.get("truth_revealed", false)) else ("★ 追查暗线 · 开启第 %d 层卷宗 ▶" % mini(v_tot, v_done + 1))
			_style_btn(v_cta, true)
			v_cta.pressed.connect(func() -> void:
				WuxiaUiSfx.play(self, "seal_stamp", -6.0)
				villain_encounter_requested.emit(villain_id, str(next_venc.get("scene_id", "")), str(next_venc.get("id", "")))
			)
			v_btn_row.add_child(v_cta)
			if _sandbox and not bool(v_prog.get("truth_revealed", false)):
				var v_sp := Button.new()
				v_sp.name = "CastVillainSpoilerToggle"
				v_sp.custom_minimum_size = Vector2(146, 32)
				v_sp.text = "隐藏反转（迷雾视角）" if _reveal_villain_spoiler else "预览终局反转剧透"
				_style_btn(v_sp, _reveal_villain_spoiler)
				v_sp.pressed.connect(func() -> void:
					_reveal_villain_spoiler = not _reveal_villain_spoiler
					_refresh_detail()
				)
				v_btn_row.add_child(v_sp)
		else:
			var st_grp := str(spec.get("group", "rivals"))
			dyn_v.add_child(_lbl("◆ 江湖际遇记录" if st_grp == "rivals" else "◆ 集镇故旧传闻", 15, JADE))
			dyn_v.add_child(_lbl("当前状态：%s" % ("已于江湖或山门之中相逢留名" if met else "尚待后续行程之中相遇结识"), 15, INK, true))
	_detail_vbox.add_child(dyn_box)

	if is_villain:
		var vmyst_box := PanelContainer.new()
		vmyst_box.name = "CastVillainMysteryBox"
		vmyst_box.add_theme_stylebox_override("panel", _style_box(Color("#f7efe6"), Color("#9a6d56"), 1, 6, 10))
		var vmyst_v := VBoxContainer.new()
		vmyst_v.add_theme_constant_override("separation", 5)
		vmyst_box.add_child(vmyst_v)
		vmyst_v.add_child(_lbl("◆ 四层剥茧推演台（表象 → 疑点 → 交锋 → 反转）", 15, CRIMSON))
		var v_clues: Array = spec.get("mystery_clues", []) as Array
		var v_done_cnt := int(v_prog.get("completed", 0))
		for ci in v_clues.size():
			var act_v := ci + 1
			var vflag := "villain_%s_%d_done" % [villain_id, act_v]
			var v_open := v_revealed or bool(flags.get(vflag, false)) or act_v <= v_done_cnt
			var vtag := "[已查明]" if v_open else "[疑点未破]"
			var vcol := JADE if v_open else MUTED
			vmyst_v.add_child(_lbl("%s 伏笔%d：%s" % [vtag, act_v, str(v_clues[ci])], 14, vcol, true))
		var v_act_row := HBoxContainer.new()
		v_act_row.add_theme_constant_override("separation", 6)
		vmyst_v.add_child(v_act_row)
		var v_act_titles := ["一·表象", "二·疑点", "三·交锋", "四·反转"]
		for act_idx in range(1, 5):
			var venc_id := "villain_%s_%d" % [villain_id, act_idx]
			var venc_a := StrollEncounters.find_encounter_by_id(venc_id)
			var vdone_a := bool(flags.get(venc_id + "_done", false))
			var vavail := _sandbox or vdone_a or (act_idx <= v_done_cnt + 1)
			var vabtn := Button.new()
			vabtn.name = "CastVillainActBtn_%d" % act_idx
			vabtn.custom_minimum_size = Vector2(92, 28)
			vabtn.add_theme_font_size_override("font_size", 13)
			vabtn.text = ("★ " if vdone_a else "") + v_act_titles[act_idx - 1]
			vabtn.disabled = not vavail
			_style_btn(vabtn, act_idx == mini(4, v_done_cnt + 1))
			var vsc := str(venc_a.get("scene_id", ""))
			vabtn.pressed.connect(func() -> void:
				WuxiaUiSfx.play(self, "seal_stamp", -6.0)
				villain_encounter_requested.emit(villain_id, vsc, venc_id)
			)
			v_act_row.add_child(vabtn)
		_detail_vbox.add_child(vmyst_box)

	if is_heroine:
		var myst_box := PanelContainer.new()
		myst_box.name = "CastHeroineMysteryBox"
		myst_box.add_theme_stylebox_override("panel", _style_box(Color("#f7efe6"), Color("#c48f76"), 1, 6, 10))
		var myst_v := VBoxContainer.new()
		myst_v.add_theme_constant_override("separation", 5)
		myst_box.add_child(myst_v)
		myst_v.add_child(_lbl("◆ 红颜身世推演台 · 四重悬念与四幕羁绊", 15, CRIMSON))
		var h_clues: Array = spec.get("mystery_clues", []) as Array
		var h_done_cnt := int(h_prog.get("completed", 0))
		for ci in h_clues.size():
			var act_i := ci + 1
			var clue_flag := "heroine_%s_%d_done" % [cid, act_i]
			var clue_open := h_revealed or bool(flags.get(clue_flag, false)) or act_i <= h_done_cnt
			var tag := "[已破解]" if clue_open else "[待探查]"
			var c_col := JADE if clue_open else MUTED
			myst_v.add_child(_lbl("%s 线索%d：%s" % [tag, act_i, str(h_clues[ci])], 14, c_col, true))
		var act_row := HBoxContainer.new()
		act_row.add_theme_constant_override("separation", 6)
		myst_v.add_child(act_row)
		var act_titles := ["一·初识", "二·渐知", "三·相恋", "四·真相"]
		for act_idx in range(1, 5):
			var enc_id_a := "heroine_%s_%d" % [cid, act_idx]
			var enc_a := StrollEncounters.find_encounter_by_id(enc_id_a)
			var done_a := bool(flags.get(enc_id_a + "_done", false))
			var avail_a := _sandbox or done_a or (act_idx <= h_done_cnt + 1)
			var abtn := Button.new()
			abtn.name = "CastHeroineActBtn_%d" % act_idx
			abtn.custom_minimum_size = Vector2(92, 28)
			abtn.add_theme_font_size_override("font_size", 13)
			abtn.text = ("★ " if done_a else "") + act_titles[act_idx - 1]
			abtn.disabled = not avail_a
			_style_btn(abtn, act_idx == mini(4, h_done_cnt + 1))
			var sc_a := str(enc_a.get("scene_id", ""))
			abtn.pressed.connect(func() -> void:
				WuxiaUiSfx.play(self, "seal_stamp", -6.0)
				heroine_encounter_requested.emit(cid, sc_a, enc_id_a)
			)
			act_row.add_child(abtn)
		_detail_vbox.add_child(myst_box)

	# Depth Profile Card (Surface / Secret / Beauty / Shadow / Peer Quote) + Direct Ensemble Replay
	var dp: Dictionary = spec.get("depth_profile", {}) as Dictionary
	if not dp.is_empty():
		var dp_card := PanelContainer.new()
		dp_card.name = "CastDepthProfileCard"
		dp_card.add_theme_stylebox_override("panel", _style_box(Color("#f6f0e3"), GOLD, 1, 8, 12))
		var dp_v := VBoxContainer.new()
		dp_v.add_theme_constant_override("separation", 5)
		dp_card.add_child(dp_v)
		dp_v.add_child(_lbl("◆ 角色深层档案 · 里外四象", 16, CRIMSON))
		dp_v.add_child(_lbl("【表象】" + str(dp.get("surface", "")), 14, Color("#3a3127"), true))
		var show_secret := _sandbox or not (is_heroine or is_villain) or arc_revealed
		if show_secret:
			dp_v.add_child(_lbl("【隐秘】" + str(dp.get("secret", "")), 14, Color("#6e3b24"), true))
		else:
			dp_v.add_child(_lbl("【隐秘】◇ 随主线推进或点击上方「先行剧透档案」揭晓", 14, MUTED, true))
		dp_v.add_child(_lbl("【柔光】" + str(dp.get("beauty", "")), 14, JADE, true))
		dp_v.add_child(_lbl("【暗影】" + str(dp.get("shadow", "")), 14, Color("#51453c"), true))
		dp_v.add_child(_lbl("「同门/敌手旁观」" + str(dp.get("peer_quote", "")), 14, Color("#243f54"), true))
		var ens_id := str(spec.get("ensemble_scene_id", ""))
		var ens_id_2 := str(spec.get("ensemble_scene_id_2", ""))
		if not ens_id.is_empty() or not ens_id_2.is_empty():
			var ens_flow := HFlowContainer.new()
			ens_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ens_flow.add_theme_constant_override("h_separation", 8)
			ens_flow.add_theme_constant_override("v_separation", 6)
			dp_v.add_child(ens_flow)
			if not ens_id.is_empty():
				var ebtn := Button.new()
				ebtn.name = "CastEnsembleSceneBtn"
				ebtn.text = str(spec.get("ensemble_scene_label", "▶ 回放群像合演剧场"))
				ebtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				ebtn.custom_minimum_size = Vector2(180 if _layout_mode != "desktop" else 230, 32)
				ebtn.add_theme_font_size_override("font_size", 14)
				_style_btn(ebtn, true)
				ebtn.pressed.connect(func() -> void:
					WuxiaUiSfx.play(self, "seal_stamp", -6.0)
					ensemble_scene_requested.emit(ens_id)
				)
				ens_flow.add_child(ebtn)
			if not ens_id_2.is_empty():
				var ebtn2 := Button.new()
				ebtn2.name = "CastEnsembleSceneBtn2"
				ebtn2.text = str(spec.get("ensemble_scene_label_2", "▶ 回放群像合演剧场"))
				ebtn2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				ebtn2.custom_minimum_size = Vector2(180 if _layout_mode != "desktop" else 230, 32)
				ebtn2.add_theme_font_size_override("font_size", 14)
				_style_btn(ebtn2, false)
				ebtn2.pressed.connect(func() -> void:
					WuxiaUiSfx.play(self, "seal_stamp", -6.0)
					ensemble_scene_requested.emit(ens_id_2)
				)
				ens_flow.add_child(ebtn2)
		_detail_vbox.add_child(dp_card)

	# Biography
	_detail_vbox.add_child(_lbl("一、初见印象与人物小传", 17, INK))
	_detail_vbox.add_child(_lbl(str(spec.get("bio", "")), 16, Color("#3a3127"), true))

	# Mystery clues for heroines / villains
	var clues: Array = spec.get("mystery_clues", []) as Array
	if (is_heroine or is_villain) and not clues.is_empty():
		_detail_vbox.add_child(_lbl("二、暗藏疑点 · 层层反常伏笔" if is_villain else "二、悬念留白 · 不合常理的细节", 17, CRIMSON))
		var cl_box := PanelContainer.new()
		cl_box.name = "CastVillainCluesBox" if is_villain else "CastHeroineCluesBox"
		cl_box.add_theme_stylebox_override("panel", _style_box(Color("#f4ece2"), Color("#b88672"), 1, 6, 10))
		var cl_v := VBoxContainer.new()
		cl_v.add_theme_constant_override("separation", 4)
		cl_box.add_child(cl_v)
		for ci in clues.size():
			cl_v.add_child(_lbl("%d. %s" % [ci + 1, str(clues[ci])], 15, Color("#3b2923"), true))
		_detail_vbox.add_child(cl_box)

	# Lore Beats
	var beats: Array = spec.get("lore_beats", []) as Array
	if not beats.is_empty():
		var beats_hdr := "三、四层剥茧 · 暗线推进卷宗" if is_villain else ("三、步步相知 · 情感羁绊与解密" if is_heroine else "二、行旅往事与传闻")
		_detail_vbox.add_child(_lbl(beats_hdr, 17, INK))
		for bt: Dictionary in beats:
			var b_flag := str(bt.get("flag", ""))
			var b_open := b_flag.is_empty() or (arc_revealed if (is_heroine or is_villain) else _sandbox) or bool(flags.get(b_flag, false)) or bool(Chapter2Director.load_progress().get(b_flag.replace("ch2_", ""), false))
			var bp := PanelContainer.new()
			bp.add_theme_stylebox_override("panel", _style_box(Color("#e8f0e7") if b_open else CARD_BG, JADE if b_open else BORDER, 1, 6, 8))
			var bv := VBoxContainer.new()
			bv.add_theme_constant_override("separation", 2)
			bp.add_child(bv)
			bv.add_child(_lbl(("★ " if b_open else "◇ 迷雾未启 · ") + str(bt.get("title", "")), 15, JADE if b_open else MUTED))
			var hidden_hint := "随主线双城交锋与四层暗线查探推进，层层揭开真相。" if is_villain else ("随好感度提升与对应城中邂逅推进，层层剥开这一幕过往。" if is_heroine else "待对应剧情或战局达成后收录这段往事。")
			bv.add_child(_lbl(str(bt.get("text", "")) if b_open else hidden_hint, 14, INK if b_open else MUTED, true))
			_detail_vbox.add_child(bp)

	# Truth Reveal & Oath / Mirror Theme + CG Gallery
	if is_heroine or is_villain:
		_detail_vbox.add_child(_lbl("四、终局反转揭露与双煞剑心终问" if is_villain else "四、身世深层揭秘与终局誓言", 17, CRIMSON))
		var tr_box := PanelContainer.new()
		tr_box.name = "CastVillainTruthBox" if is_villain else "CastHeroineTruthBox"
		tr_box.add_theme_stylebox_override("panel", _style_box(Color("#efe4e6") if arc_revealed else CARD_BG, CRIMSON if arc_revealed else BORDER, 1, 6, 10))
		var tr_v := VBoxContainer.new()
		tr_v.add_theme_constant_override("separation", 5)
		tr_box.add_child(tr_v)
		if arc_revealed:
			tr_v.add_child(_lbl("★ 真实身份：" + str(spec.get("true_identity", "")), 15, CRIMSON, true))
			tr_v.add_child(_lbl(str(spec.get("truth_detail", "")), 15, INK, true))
			if is_villain:
				tr_v.add_child(_lbl(str(spec.get("mirror_theme", "")), 15, JADE, true))
			else:
				tr_v.add_child(_lbl("◆ 终局誓言：" + str(spec.get("final_oath", "")), 15, JADE, true))
		else:
			var prog_d := v_prog if is_villain else h_prog
			tr_v.add_child(_lbl("◇ %s尚未散尽（已完成 %d / %d 层）" % ["双煞真相迷雾" if is_villain else "身世迷雾", int(prog_d.get("completed", 0)), int(prog_d.get("total", 4))], 15, MUTED))
			var lock_txt := "需完成全部 4 层渐进查案或终局破面/封剑交锋，方能看清面具与铁剑下的真正面目。" if is_villain else "需在对应城市完成全部 4 幕渐进解密邂逅，方能层层剥开表象市井下的江湖宿命与终局誓言。"
			tr_v.add_child(_lbl(lock_txt, 14, MUTED, true))
		_detail_vbox.add_child(tr_box)

		var cgs: Array = spec.get("cg_gallery", []) as Array
		if not cgs.is_empty():
			_detail_vbox.add_child(_lbl("五、天衡对峙水墨画卷 CG" if is_villain else "五、双姝风物画卷 CG", 17, INK))
			var cg_row := HBoxContainer.new()
			cg_row.add_theme_constant_override("separation", 8)
			_detail_vbox.add_child(cg_row)
			for cg_d: Variant in cgs:
				if not (cg_d is Dictionary):
					continue
				var cgd := cg_d as Dictionary
				var cgp := str(cgd.get("path", ""))
				if not ResourceLoader.exists(cgp):
					continue
				var card_c := PanelContainer.new()
				card_c.add_theme_stylebox_override("panel", _style_box(CARD_BG, GOLD, 1, 6, 4))
				var cv := VBoxContainer.new()
				cv.add_theme_constant_override("separation", 3)
				card_c.add_child(cv)
				var tr_img := TextureRect.new()
				tr_img.texture = load(cgp) as Texture2D
				tr_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				tr_img.custom_minimum_size = Vector2(210, 118)
				cv.add_child(tr_img)
				cv.add_child(_lbl(str(cgd.get("caption", "")), 13, MUTED, true))
				cg_row.add_child(card_c)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode in [KEY_ESCAPE, KEY_P]:
			accept_event()
			closed.emit()
		elif ke.keycode in [KEY_UP, KEY_DOWN]:
			var vis := _filtered_characters()
			if vis.is_empty():
				return
			var idx := 0
			for i in vis.size():
				if str(vis[i].get("id", "")) == _selected_id:
					idx = i
					break
			var next_i := (idx + (1 if ke.keycode == KEY_DOWN else -1) + vis.size()) % vis.size()
			_selected_id = str(vis[next_i].get("id", "jiang"))
			_refresh_roster_highlight()
			_refresh_detail()
			accept_event()
