extends RefCounted

## 第二章《出蜀入江湖》战局、剧情与真结局控制器：
##   - 成都 · 川蜀武林会 (ch2_chengdu_arena)
##   - 杭州 · 听剑楼十招约战 (ch2_hangzhou_pavilion)
##   - 江南 · 古剑坛终局 (ch2_ancient_altar)

const ENCOUNTERS_PATH := "res://games/shu_chapter1/chapter2_encounters.json"
const PROGRESS_PATH := "user://shu_chapter2_progress.json"
const CourtyardRules := preload("res://scripts/chapter1/courtyard_human_rules.gd")
const WentianRules := preload("res://scripts/chapter1/wentian_boss_rules.gd")
const WoodenSession := preload("res://scripts/formation_skirmish/wooden_formation_session.gd")
const Chapter1NgPlus := preload("res://scripts/chapter1/chapter1_ngplus.gd")
const MonthDirector := preload("res://scripts/chapter1/xiake_month_director.gd")

const STOPS := [
	{
		"id": "ch2_chengdu_arena",
		"title": "一 · 成都 · 川蜀武林会",
		"place": "锦官城 · 万里桥比武台",
		"boss": "西川刀主 · 陆沉舟",
		"reward_desc": "解锁「断水斩浪刀」与 150 钱文",
		"intro": "西川刀客门在万里桥旁广发江湖帖。刚到成都渡口，便闻武台鼓声雷动，陆沉舟正欲会一会蜀山剑法。",
		"pre_dialogue": [
			"陆沉舟（扶刀大笑）：「听闻蜀山弟子善使轻灵剑法，今日在锦官城先接我三记厚背大刀试试！」",
			"江砚秋（按剑回礼）：「晚辈江砚秋，请前辈与锦江神射手多多指教！」",
		],
		"post_dialogue": [
			"陆沉舟（收刀入鞘）：「稳扎稳打又能穿针引线，蜀山后辈果然名不虚传！」",
			"（解锁跨派刀法「断水斩浪刀」及赏格 150 钱文，已记入剑心行囊）",
		],
		"choices": [
			{"id": "boon_blade", "label": "观摩西川刀势后再登台（开战攻击 +1）", "boon": "atk"},
			{"id": "boon_qi", "label": "静心调息半刻登台（初始真气 +20）", "boon": "qi"},
		],
	},
	{
		"id": "ch2_hangzhou_pavilion",
		"title": "二 · 杭州 · 听剑楼十招约战",
		"place": "临安西湖 · 断桥烟雨廊",
		"boss": "听剑楼主 · 谢清秋",
		"reward_desc": "解锁「墨竹点穴扇」与 150 钱文",
		"intro": "画舫轻靠断桥，听剑楼主谢清秋早已凭栏相待，笑邀你以十招印证蜀山与江南武学之异。",
		"pre_dialogue": [
			"谢清秋（抬袖引剑）：「江南招法重快与连击，少侠若能在十合间稳住架势，此玉佩与扇谱便是你的。」",
			"江砚秋（凝神踏步）：「湖风微凉，刚好试剑，请楼主先出招！」",
		],
		"post_dialogue": [
			"谢清秋（含笑收剑）：「十招之内招式一点不差，江湖传闻果然未虚！」",
			"（解锁跨派扇法「墨竹点穴扇」及赏格 150 钱文，已记入剑心行囊）",
		],
		"choices": [
			{"id": "boon_qi", "label": "先饮一杯龙井清心定神（初始真气 +20）", "boon": "qi"},
			{"id": "boon_blade", "label": "以竹枝先试湖风破绽（开战攻击 +1）", "boon": "atk"},
		],
	},
	{
		"id": "ch2_ancient_altar",
		"title": "三 · 江南 · 古剑坛终局",
		"place": "江南名山 · 苍玄古剑坛",
		"boss": "苍玄剑主 · 剑灵（二阶段）",
		"reward_desc": "证道出蜀真结局 + 全流派武学大成",
		"intro": "怀中归茶旧剑轻轻作响，指向雾岚深处的古剑残坛。两座共鸣剑石正等待唤醒，打碎护罡，方见前辈真传！",
		"pre_dialogue": [
			"苍玄剑灵（声震石阶）：「携蜀山青松之剑而来者，须先经坛上二石雷鸣，方可接我万剑试炼！」",
			"江砚秋（持剑立阵）：「且同门随我率先击破剑石，破其护罡！」",
		],
		"post_dialogue": [
			"苍玄古剑清鸣一声归入坛心：「三关既破，川蜀与江南皆已闻你青松剑名。」",
			"（证道出蜀真结局并解锁全三系跨派武学，下山名录已收于风物志！）",
		],
		"choices": [
			{"id": "boon_blade", "label": "持归茶旧剑率先破石起势（开战攻击 +1）", "boon": "atk"},
			{"id": "boon_qi", "label": "携同门先入定聚齐真元（初始真气 +20）", "boon": "qi"},
		],
	},
]

const NGPLUS_STOP := {
	"id": "ch2_ngplus_guantao",
	"title": "★ 隐世切磋 · 余观涛青松试剑",
	"place": "蜀山松院 · 二周目 / 破关彩蛋",
	"boss": "师叔 · 余观涛",
	"reward_desc": "青松剑意印章 + 180 钱文",
	"intro": "通关周目或破开江湖任意一关后，师叔余观涛笑邀你回山再试十合，亲传青松古剑真味。",
	"pre_dialogue": [
		"余观涛（捋须微笑）：「在成都杭州闯过一轮回来，今日我可不让着你了，看剑！」",
	],
	"post_dialogue": [
		"余观涛（颔首收招）：「步法稳了三分，剑势也厚了两分，去闯更大的江湖吧！」",
	],
	"choices": [
		{"id": "boon_atk", "label": "以本门青松稳剑接招（开战攻击 +1）", "boon": "atk"},
		{"id": "boon_qi", "label": "先聚气海内息迎战（初始真气 +20）", "boon": "qi"},
	],
}

const HEROINE_DUET_STOPS: Array[Dictionary] = [
	{
		"id": "ch2_chengdu_hongying_duet",
		"title": "★ 成都红颜合战 · 锦里破相",
		"place": "成都锦里 · 银杏夜巷",
		"boss": "残戏客·莫笑生 × 青城暗卫",
		"companion_id": "hongying",
		"reward_desc": "解锁祝红缨同行 + 红缨双刃战意 + 150 钱文",
		"intro": "莫笑生携青城暗卫夜袭锦里！祝红缨踩凳拔双刀护在身前：「江砚秋，用咱们的双人合击砸碎他那张白瓷假面！」",
		"pre_dialogue": [
			"祝红缨（甩动红缨枪）：「这疯徒专掀名门旧事还暗透咱赤卫军的底，别被他戏言乱了心——合击一落，先把那张裂纹白瓷面砸碎！」",
			"莫笑生（掩袖轻笑）：「赤卫军旧部与蜀山小剑客？名门正派撕下画皮时，唱的不都是同一出荒唐戏！」",
		],
		"post_dialogue": [
			"祝红缨（收枪挑眉）：「痛快！这碎裂的假面，够咱们回醉仙居多饮两坛！」",
		],
		"choices": [
			{"id": "boon_blade", "label": "借祝红缨赤焰冲阵起手（开战攻击 +1）", "boon": "atk"},
			{"id": "boon_qi", "label": "共饮烈酒催动真元（初始真气 +20）", "boon": "qi"},
		],
	},
	{
		"id": "ch2_hangzhou_chuxi_duet",
		"title": "★ 杭州红颜合战 · 听雨破相",
		"place": "杭州西湖 · 听雨阁廊",
		"boss": "残戏客·莫笑生 × 天衡尊者·萧止戈",
		"companion_id": "chuxi",
		"reward_desc": "解锁林楚汐同行 + 天心伞剑协同 + 150 钱文",
		"intro": "天衡双煞合围听雨阁！林楚汐首度抽出伞中「清澜」古剑与你并肩立于雨幕之中：「这一次，我不再独自躲在伞下了。」",
		"pre_dialogue": [
			"林楚汐（轻展青荷折扇）：「萧止戈磨平了百斤玄铁剑刃却仍欲封尽江湖，莫笑生则只求全员卸面。今日有我在，不让两人抢取天心剑谱！」",
			"萧止戈（按无锋重剑叹息）：「止戈为武。交出天心剑卷吧，免得江湖再添亡魄。」",
		],
		"post_dialogue": [
			"林楚汐（拭去剑身雨水）：「西湖雨歇，原来有人一起执伞，风浪也没那么可怕了。」",
		],
		"choices": [
			{"id": "boon_qi", "label": "听玉竹笛音先聚真气（初始真气 +20）", "boon": "qi"},
			{"id": "boon_blade", "label": "伞剑合一率先破阵（开战攻击 +1）", "boon": "atk"},
		],
	},
]

const TIANHENG_SUMMIT_STOP := {
	"id": "ch2_tianheng_summit",
	"title": "★ 终局主线 · 天衡绝顶 · 归寂封剑",
	"place": "天衡绝顶 · 归寂封剑台",
	"boss": "天衡尊者·萧止戈 × 残戏客·莫笑生（双煞终战）",
	"reward_desc": "破除归寂封剑大阵 · 揭开双煞终局真相与 260 钱文",
	"intro": "走过成都锦里与杭州听雨阁的层层迷雾，莫笑生以戏本约期、萧止戈于天衡绝顶摆下「归寂封剑大阵」，欲一口气震碎天下武林真气根基！",
	"pre_dialogue": [
		"莫笑生（轻敲裂纹白瓷笑面）：「戏台搭在天衡绝顶了，小少侠——明门名宿、天心残卷、赤卫旧部，今天大伙儿齐齐卸面！」",
		"萧止戈（玄铁无锋重剑顿石）：「我早已立下遗书，封剑大阵成日便自废武功伏法领责。江砚秋，你若拦我，便接我这三十年止戈重剑！」",
	],
	"post_dialogue": [
		"莫笑生（望着碎裂白瓷面具叹笑）：「好……好一颗清澈到底的少年剑心。这场戏，我认服下台。」",
		"萧止戈（接过北方边陲急报长立雪风中）：「失却民间侠气制衡，朝堂权贵坐大、塞外铁兵已陈兵边境……竟是我一念执迷，险把山河推入绝境！」",
	],
	"choices": [
		{"id": "boon_shield", "label": "护人为先 · 持伞守阵（开战气血 +6 · 减伤 +1）", "boon": "shield"},
		{"id": "boon_blade", "label": "破相斩伪 · 锐进破防（开战攻击 +2）", "boon": "atk"},
		{"id": "boon_balance", "label": "剑心无偏 · 刚柔并济（攻击 +1 · 初始真气 +20）", "boon": "balance"},
	],
}


static func load_progress(path := PROGRESS_PATH) -> Dictionary:
	var out := {
		"chengdu_won": false,
		"hangzhou_won": false,
		"altar_won": false,
		"true_ending_seen": false,
	}
	if not FileAccess.file_exists(path):
		return out
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return out
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		for k: Variant in (parsed as Dictionary).keys():
			out[k] = parsed[k]
	return out


static func save_progress(prog: Dictionary, path := PROGRESS_PATH) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(prog, "\t"))
	f.close()


static func record_stop_win(stop_id: String, path := PROGRESS_PATH) -> Dictionary:
	var prog := load_progress(path)
	match stop_id:
		"ch2_chengdu_arena":
			prog["chengdu_won"] = true
		"ch2_hangzhou_pavilion":
			prog["hangzhou_won"] = true
		"ch2_ancient_altar":
			prog["altar_won"] = true
			prog["true_ending_seen"] = true
		"ch2_ngplus_guantao":
			prog["guantao_won"] = true
		"ch2_chengdu_hongying_duet":
			prog["hongying_duet_won"] = true
		"ch2_hangzhou_chuxi_duet":
			prog["chuxi_duet_won"] = true
		"ch2_tianheng_summit":
			prog["tianheng_summit_won"] = true
	save_progress(prog, path)
	return prog


static func cleared_count(prog: Dictionary) -> int:
	return (1 if bool(prog.get("chengdu_won", false)) else 0) + (1 if bool(prog.get("hangzhou_won", false)) else 0) + (1 if bool(prog.get("altar_won", false)) else 0)


static func is_stop_won(stop_id: String, prog: Dictionary) -> bool:
	match stop_id:
		"ch2_chengdu_arena":
			return bool(prog.get("chengdu_won", false))
		"ch2_hangzhou_pavilion":
			return bool(prog.get("hangzhou_won", false))
		"ch2_ancient_altar":
			return bool(prog.get("altar_won", false))
		"ch2_ngplus_guantao":
			return bool(prog.get("guantao_won", false))
		"ch2_chengdu_hongying_duet":
			return bool(prog.get("hongying_duet_won", false))
		"ch2_hangzhou_chuxi_duet":
			return bool(prog.get("chuxi_duet_won", false))
		"ch2_tianheng_summit":
			return bool(prog.get("tianheng_summit_won", false))
	return false


static func is_stop_unlocked(stop_id: String, prog: Dictionary, free_practice := true) -> bool:
	if stop_id == "ch2_ngplus_guantao":
		return is_guantao_duel_unlocked(prog)
	if stop_id in ["ch2_chengdu_hongying_duet", "ch2_hangzhou_chuxi_duet", "ch2_tianheng_summit"]:
		return true
	if free_practice or stop_id != "ch2_ancient_altar":
		return true
	return bool(prog.get("chengdu_won", false)) and bool(prog.get("hangzhou_won", false))


static func is_guantao_duel_unlocked(prog: Dictionary, legacy_path := Chapter1NgPlus.LEGACY_PATH) -> bool:
	var leg := Chapter1NgPlus.load_legacy(legacy_path)
	return int(leg.get("clears", 0)) >= 1 or cleared_count(prog) >= 1 or bool(leg.get("blade_unlocked", false)) or bool(leg.get("fan_unlocked", false))


static func city_item_boon_for(stop_id: String, flags: Dictionary) -> Dictionary:
	match stop_id:
		"ch2_chengdu_arena":
			var ok_cd := bool(flags.get("shop_cd_tassel_bought", false)) or bool(flags.get("shop_cd_mengding_bought", false))
			return {"unlocked": ok_cd, "id": "boon_city_cd", "label": "★ 携成都风物登台（攻击 +2 · 真气 +15）", "boon": "city_cd", "hint": "于成都城买下「青穗剑穗」或「竹叶青」可开启隐藏方略"}
		"ch2_hangzhou_pavilion":
			var ok_hz := bool(flags.get("shop_hz_longjing_bought", false)) or bool(flags.get("shop_hz_ink_bought", false))
			return {"unlocked": ok_hz, "id": "boon_city_hz", "label": "★ 奉杭州风物入席（真气 +30 · 护体减伤）", "boon": "city_hz", "hint": "于杭州城买下「雨前龙井」或「松烟墨」可开启隐藏方略"}
		"ch2_ancient_altar":
			var ok_al := bool(flags.get("shop_hz_manual_bought", false)) or bool(flags.get("shop_cd_herb_bought", false))
			return {"unlocked": ok_al, "id": "boon_city_altar", "label": "★ 融汇双城见闻破坛（攻击 +2 · 真气 +30 · 气血 +6）", "boon": "city_altar", "hint": "于双城买下「残卷剑谱」或「回春草露续备」可开启隐藏方略"}
	return {}


static func apply_stop_rewards(stop_id: String, session_ref: RefCounted, free_practice: bool, legacy_path := Chapter1NgPlus.LEGACY_PATH) -> String:
	var target_flags: Dictionary = Chapter1BuildSystem.get_sandbox_flags()
	if not free_practice and session_ref != null:
		var st: Variant = session_ref.get("state")
		if st is Dictionary and (st as Dictionary).get("flags") is Dictionary:
			target_flags = (st as Dictionary)["flags"]
	var leg := Chapter1NgPlus.load_legacy(legacy_path)
	match stop_id:
		"ch2_chengdu_arena":
			target_flags["ch2_chengdu_won"] = true
			target_flags["chengdu_escort_won"] = true
			target_flags["ngplus_blade_unlocked"] = true
			leg["blade_unlocked"] = true
			Chapter1NgPlus.save_legacy(leg, legacy_path)
			return "已解锁跨派刀法「断水斩浪刀」与 150 钱文，可在剑心行囊 [K] 立即装备！"
		"ch2_hangzhou_pavilion":
			target_flags["ch2_hangzhou_won"] = true
			target_flags["hangzhou_trial_won"] = true
			target_flags["ngplus_fan_unlocked"] = true
			leg["fan_unlocked"] = true
			Chapter1NgPlus.save_legacy(leg, legacy_path)
			return "已解锁跨派扇法「墨竹点穴扇」与 150 钱文，可在剑心行囊 [K] 立即装备！"
		"ch2_ancient_altar":
			target_flags["ch2_altar_won"] = true
			target_flags["ngplus_blade_unlocked"] = true
			target_flags["ngplus_palm_unlocked"] = true
			target_flags["ngplus_fan_unlocked"] = true
			leg["blade_unlocked"] = true
			leg["palm_unlocked"] = true
			leg["fan_unlocked"] = true
			Chapter1NgPlus.save_legacy(leg, legacy_path)
			return "已证道出蜀真结局并解锁全三系跨派武学与 150 钱文！"
		"ch2_ngplus_guantao":
			target_flags["ch2_guantao_won"] = true
			return "获余观涛倾囊相授「青松剑意」，赏格 180 钱文！"
		"ch2_chengdu_hongying_duet":
			target_flags["companion_hongying"] = true
			target_flags["heroine_hongying_3_done"] = true
			target_flags["heroine_hongying_weapon_blades"] = true
			target_flags["hongying_duet_won"] = true
			if not free_practice and session_ref != null:
				var st_h: Variant = session_ref.get("state")
				if st_h is Dictionary and (st_h as Dictionary).get("stats") is Dictionary:
					var st_stats: Dictionary = (st_h as Dictionary)["stats"]
					if st_stats.has("affinity_hongying"):
						st_stats["affinity_hongying"] = clampi(int(st_stats.get("affinity_hongying", 0)) + 15, 0, 100)
			return "锦里并肩破相大捷！祝红缨正式随行入队（好感 +15）并解锁「双刀×红缨枪」全战技！"
		"ch2_hangzhou_chuxi_duet":
			target_flags["companion_chuxi"] = true
			target_flags["heroine_chuxi_3_done"] = true
			target_flags["heroine_chuxi_weapon_umbrella"] = true
			target_flags["chuxi_duet_won"] = true
			if not free_practice and session_ref != null:
				var st_c: Variant = session_ref.get("state")
				if st_c is Dictionary and (st_c as Dictionary).get("stats") is Dictionary:
					var st_stats_c: Dictionary = (st_c as Dictionary)["stats"]
					if st_stats_c.has("affinity_chuxi"):
						st_stats_c["affinity_chuxi"] = clampi(int(st_stats_c.get("affinity_chuxi", 0)) + 15, 0, 100)
			return "西湖听雨破相大捷！林楚汐正式随行入队（好感 +15）并解锁「折扇×油纸伞」全战技！"
		"ch2_tianheng_summit":
			target_flags["ch2_tianheng_summit_won"] = true
			target_flags["ngplus_villain_allies_unlocked"] = true
			target_flags["villain_moxiaosheng_4_done"] = true
			target_flags["villain_xiaozhige_4_done"] = true
			target_flags["companion_chuxi"] = true
			target_flags["companion_hongying"] = true
			if not free_practice and session_ref != null:
				var st_t: Variant = session_ref.get("state")
				if st_t is Dictionary and (st_t as Dictionary).get("stats") is Dictionary:
					var st_stats_t: Dictionary = (st_t as Dictionary)["stats"]
					if st_stats_t.has("affinity_chuxi"):
						st_stats_t["affinity_chuxi"] = clampi(int(st_stats_t.get("affinity_chuxi", 0)) + 15, 0, 100)
					if st_stats_t.has("affinity_hongying"):
						st_stats_t["affinity_hongying"] = clampi(int(st_stats_t.get("affinity_hongying", 0)) + 15, 0, 100)
			return "天衡绝顶破阵大捷！《归寂封剑大阵》既破，双煞终局真相全数揭晓，楚汐与红缨情义各 +15！"
	return ""


static func find_stop(stop_id: String) -> Dictionary:
	if stop_id == "ch2_ngplus_guantao":
		return NGPLUS_STOP
	if stop_id == "ch2_tianheng_summit":
		return TIANHENG_SUMMIT_STOP
	for hd: Dictionary in HEROINE_DUET_STOPS:
		if str(hd.get("id", "")) == stop_id:
			return hd
	for st: Dictionary in STOPS:
		if str(st.get("id", "")) == stop_id:
			return st
	return {}


static func load_encounters() -> Dictionary:
	if not FileAccess.file_exists(ENCOUNTERS_PATH):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(ENCOUNTERS_PATH))
	return parsed as Dictionary if parsed is Dictionary else {}


static func year_carryover_summary(state: Dictionary) -> Dictionary:
	if state.is_empty():
		return {"active": false, "atk_bonus": 0, "qi_bonus": 0, "total_bonds": 0, "headline": "", "bonus_desc": "", "banter": {}}
	var flags := state.get("flags", {}) as Dictionary
	var is_year := MonthDirector.is_year_mode(state) or bool(flags.get("year_graduated", false))
	var total_bonds := 0
	for cid: String in ["tinglan", "xiaotang", "yunzhou"]:
		total_bonds += MonthDirector.completed_year_bond_count(state, cid)
	var active := is_year or total_bonds > 0 or bool(flags.get("month_graduated", false))
	if not active:
		return {"active": false, "atk_bonus": 0, "qi_bonus": 0, "total_bonds": 0, "headline": "", "bonus_desc": "", "banter": {}}
	var atk_bonus := 1 if (bool(flags.get("year_graduated", false)) or total_bonds >= 3) else 0
	var qi_bonus := 15
	var headline := "★ 蜀山一年四季修为承袭 · 出蜀入江湖" if is_year else "★ 蜀山同门历练承袭 · 出蜀入江湖"
	var bonus_desc := "实战加成：攻击 +%d · 起手真气 +%d · 已结同门四季情义 %d 幕" % [atk_bonus, qi_bonus, total_bonds]
	var banter := {
		"tinglan": "沈听岚轻按剑穗笑道：「自蜀山春雨走到冬雪，如今万里桥头，也该轮到江湖见见咱们的双剑合璧了。」",
		"xiaotang": "唐小棠背着百草药箱追近半步：「听雨廊那一碗姜茶我都还记在心里，下山遇风波也绝不落单！」",
		"yunzhou": "顾云舟轻摇竹扇吟道：「四季棋局都落定了，这蜀川与江南的新盘面，咱们一路拆解过去。」",
	}
	return {
		"active": true,
		"atk_bonus": atk_bonus,
		"qi_bonus": qi_bonus,
		"total_bonds": total_bonds,
		"headline": headline,
		"bonus_desc": bonus_desc,
		"banter": banter,
	}


static func make_ch2_board(stop_id: String, state: Dictionary, free_practice: bool, boon_id := "") -> WoodenSession.WoodenFormation:
	var all := load_encounters()
	if not all.has(stop_id):
		return null
	var def := (all[stop_id] as Dictionary).duplicate(true)
	if stop_id == "ch2_chengdu_arena":
		def["mechanisms"] = [
			{"id": "overhead_iron_lock", "name": "观台玄铁暗锁", "pos": [2, 1], "effect_kind": "iron_lock"},
		]
	var board: WoodenSession.WoodenFormation = WentianRules.new() if stop_id in ["ch2_chengdu_arena", "ch2_hangzhou_pavilion", "ch2_ancient_altar", "ch2_tianheng_summit"] else CourtyardRules.new()
	board.cover_available = true
	board.record_opening = true
	board.record_south_blocks = true
	board.record_review = true
	if not board.configure(def).ok:
		return null
	board.set_meta("spar_id", stop_id)
	if stop_id == "ch2_chengdu_arena":
		board.set_meta("chengdu_arena_trial", true)
		board.set_meta("sanctum_trial_kind", "chengdu_arena")
	elif stop_id == "ch2_hangzhou_pavilion":
		board.beat_limit = int(def.get("round_limit", 10))
		board.set_meta("sanctum_trial_kind", "hangzhou_pavilion")
	elif stop_id == "ch2_ancient_altar":
		board.set_meta("sanctum_trial_kind", "cangxuan_altar")
	elif stop_id == "ch2_tianheng_summit":
		board.set_meta("sanctum_trial_kind", "tianheng_summit")
	if stop_id in ["ch2_ancient_altar", "ch2_tianheng_summit"] and board.has_method("unlock_wentian_sword_art"):
		board.call("unlock_wentian_sword_art")
	var prof := Chapter1BuildSystem.compute_combat_profile(state, free_practice)
	if not free_practice:
		var yc := year_carryover_summary(state)
		if bool(yc.get("active", false)):
			prof["bonus_power"] = int(prof.get("bonus_power", 0)) + int(yc.get("atk_bonus", 0))
			prof["start_qi"] = mini(100, int(prof.get("start_qi", 65)) + int(yc.get("qi_bonus", 0)))
	if boon_id == "atk":
		prof["bonus_power"] = int(prof.get("bonus_power", 0)) + (2 if stop_id == "ch2_tianheng_summit" else 1)
	elif boon_id == "qi":
		prof["start_qi"] = mini(100, int(prof.get("start_qi", 65)) + 20)
	elif boon_id == "shield":
		prof["bonus_hp"] = int(prof.get("bonus_hp", 0)) + 6
		prof["damage_reduction"] = int(prof.get("damage_reduction", 0)) + 1
	elif boon_id == "balance":
		prof["bonus_power"] = int(prof.get("bonus_power", 0)) + 1
		prof["start_qi"] = mini(100, int(prof.get("start_qi", 65)) + 20)
	elif boon_id == "city_cd":
		prof["bonus_power"] = int(prof.get("bonus_power", 0)) + 2
		prof["start_qi"] = mini(100, int(prof.get("start_qi", 65)) + 15)
	elif boon_id == "city_hz":
		prof["bonus_power"] = int(prof.get("bonus_power", 0)) + 1
		prof["start_qi"] = mini(100, int(prof.get("start_qi", 65)) + 15)
		prof["damage_reduction"] = int(prof.get("damage_reduction", 0)) + 1
	elif boon_id == "prep_atk":
		prof["bonus_power"] = int(prof.get("bonus_power", 0)) + 1
	elif boon_id == "prep_qi":
		prof["start_qi"] = mini(100, int(prof.get("start_qi", 65)) + 25)
	elif boon_id == "city_altar":
		prof["bonus_power"] = int(prof.get("bonus_power", 0)) + 2
		prof["start_qi"] = mini(100, int(prof.get("start_qi", 65)) + 30)
		prof["bonus_hp"] = int(prof.get("bonus_hp", 0)) + 6
	if stop_id == "ch2_chengdu_hongying_duet":
		prof["companion_id"] = "hongying"
		prof["companion_unit_name"] = "祝红缨"
	elif stop_id == "ch2_hangzhou_chuxi_duet":
		prof["companion_id"] = "chuxi"
		prof["companion_unit_name"] = "林楚汐"
	Chapter1BuildSystem.apply_profile_to_board(board, prof)
	if stop_id == "ch2_tianheng_summit":
		board.set_meta("scenic_stage_id", "stage_tianheng_summit")
	return board


static func stop_presentation(stop_id: String) -> Dictionary:
	var all := load_encounters()
	if not all.has(stop_id):
		return {}
	return (all[stop_id] as Dictionary).get("presentation", {}) as Dictionary


static func stage_id_for_stop(stop_id: String) -> String:
	match stop_id:
		"ch2_chengdu_arena", "ch2_chengdu_hongying_duet":
			return "chengdu"
		"ch2_hangzhou_pavilion", "ch2_hangzhou_chuxi_duet":
			return "hangzhou"
		"ch2_ancient_altar":
			return "wentian"
		"ch2_tianheng_summit":
			return "tianheng"
		"ch2_ngplus_guantao":
			return "herb_valley"
	return "courtyard"


static func music_suite_for_stop(stop_id: String) -> String:
	match stop_id:
		"ch2_chengdu_arena", "ch2_chengdu_hongying_duet":
			return "chengdu_jinjiang_breeze"
		"ch2_hangzhou_pavilion", "ch2_hangzhou_chuxi_duet":
			return "hangzhou_westlake_rain"
		"ch2_ancient_altar":
			return "cangyuan_altar_duel"
		"ch2_tianheng_summit":
			return "tianheng_villains_duel"
	return "sword_skirmish"


static func companion_dialogue_note(stop_id: String, comp_id: String) -> String:
	match comp_id:
		"xiaotang":
			return "唐小棠整好药囊站在身侧：「%s这一战，我替你看住血线！」" % ("万里桥" if stop_id.begins_with("ch2_chengdu") else ("断桥" if stop_id.begins_with("ch2_hangzhou") else "古剑坛"))
		"yunzhou":
			return "顾云舟摇开折扇含笑：「对方招数灵巧，破绽我都看在眼里了。」"
		"chuxi":
			return "林楚汐撑开碧荷油纸伞轻声道：「砚秋兄在前破敌，风阵护盾与破招便交给我来衔接。」"
		"hongying":
			return "祝红缨横提红缨枪大笑：「还等什么？双刀开路、破阵穿刺，今天砸个痛快！」"
	return "沈听岚横剑微颔首：「我守你左翼与后背，尽管前冲。」"


static func true_ending_for(comp_id: String, prog: Dictionary) -> Dictionary:
	var n := cleared_count(prog)
	match comp_id:
		"xiaotang":
			return {
				"title": "出蜀真结局 · 悬壶问剑",
				"line": "连破川蜀与江南三关（%d/3）后，唐小棠将一囊新晒的江南灵草系上你剑柄：「医与剑本就同行，下一站去哪里，我都跟着你。」" % n,
			}
		"yunzhou":
			return {
				"title": "出蜀真结局 · 青简剑录",
				"line": "走过成都万里桥与杭州听剑楼（%d/3），顾云舟合上新写满的一卷《江湖纪》：「蜀山外头山海广阔，这卷画卷才刚刚展开。」" % n,
			}
		"chuxi":
			return {
				"title": "出蜀真结局 · 伞剑听雨",
				"line": "经历蜀川与西湖听雨诸战（%d/3），林楚汐将天心剑谱末卷交于你手，轻伞共撑：「往后无论晴雨，清澜剑光都愿随你左右。」" % n,
			}
		"hongying":
			return {
				"title": "出蜀真结局 · 赤焰同行",
				"line": "踏平川蜀与古坛试炼（%d/3）后，祝红缨卸下醉仙居尘事，并肩笑望金杏晚风：「我的枪护着天下旧部，而我的心早就交给你啦！」" % n,
			}
		"solo":
			return {
				"title": "出蜀真结局 · 独剑行云",
				"line": "独自持归茶旧剑踏遍锦官城与西子湖畔（%d/3），你在古剑坛前舒眉收剑，从此蜀山之外亦有青松之名。" % n,
			}
	return {
		"title": "出蜀真结局 · 霜剑并肩",
		"line": "从蜀山听雨廊到苍玄古剑坛（%d/3），沈听岚与你并肩收剑立于晚风之中：「从此江湖路远，你我仍互相看住后背。」" % n,
	}


static func relic_reaction(stop_id: String, profile: Dictionary) -> String:
	var sw := str(profile.get("sword_id", ""))
	var ar := str(profile.get("armor_id", ""))
	var ch := str(profile.get("charm_id", ""))
	if sw == "sword_wentian_old":
		match stop_id:
			"ch2_ancient_altar":
				return "★ 古剑感召 · 苍玄剑灵注视你手中「问天旧剑·归茶」：「原来归茶一脉仍存，坛上二石已鸣！」"
			"ch2_ngplus_guantao":
				return "★ 师叔识剑 · 余观涛笑道：「带着先师「问天旧剑」上场，今天这一战更见真章！」"
			_:
				return "★ 名器生威 · 怀中「问天旧剑·归茶」剑气隐隐鸣动，对手未交锋已先凝神严阵。"
	if sw == "sword_autumn_star":
		return "★ 寒星惊眼 · 场边剑客见你佩「秋水寒星剑」，低声惊叹：「星夜石龛神兵竟已认主！」"
	if sw == "sword_xihu_plum":
		if stop_id == "ch2_hangzhou_pavilion":
			return "★ 西湖故剑 · 谢清秋凝望「孤山梅影剑」微笑：「孤山梅亭旧物竟入你手，十招正好相印！」"
		return "★ 梅影暗香 · 你所携「孤山梅影剑」清香微动，刺击扇面可令强敌眼花失明。"
	if sw == "sword_jinjiang_wave" and stop_id == "ch2_chengdu_arena":
		return "★ 锦江旧名 · 陆沉舟望见「锦江断流剑」大笑：「好！在万里桥用锦江剑和我过招才快意！」"
	if ar == "armor_shujin_cloud":
		return "★ 锦袍入阵 · 观战众人连声称赞这件「蜀锦云织袍」做工沉稳轻捷，走位便可蓄气。"
	if ar == "armor_ice_silk":
		return "★ 寒蚕护身 · 周身隐现微凉丝光，「冰蚕云丝衣」可借近战来势反震伤敌。"
	if ch == "charm_taixu_mirror":
		return "★ 古镜照心 · 「太虚古镜」清光流转，入阵首回合便先聚真气立护盾。"
	if ch == "charm_hupao_spring":
		return "★ 清泉伴行 · 「虎跑灵泉佩」凉意透心，合战期间可源源润脉回血。"
	return ""


static func earned_honor_titles(prog: Dictionary, legacy: Dictionary) -> Array[String]:
	var titles: Array[String] = []
	if bool(prog.get("chengdu_won", false)):
		titles.append("川蜀破刀客")
	if bool(prog.get("hangzhou_won", false)):
		titles.append("西湖听剑客")
	if bool(prog.get("altar_won", false)):
		titles.append("苍玄证道者")
	if bool(prog.get("tianheng_summit_won", false)):
		titles.append("天衡破阵")
	if bool(prog.get("guantao_won", false)):
		titles.append("青松传承人")
	if int(legacy.get("tower_clears", 0)) > 0:
		titles.append("青城登顶侠")
	if int(legacy.get("tower_oath_clears", 0)) > 0:
		titles.append("青城破境剑")
	return titles


const SHUSHAN_SCENIC_CHAIN: Array[Dictionary] = [
	{"stage_id": "stage_shushan_cangjing", "short": "藏经松阁", "who": "司徒清墨×叶知闲", "flag": "spar_cangjing_pavilion_won"},
	{"stage_id": "stage_shushan_jianzhong", "short": "剑陵断崖", "who": "厉苍崖", "flag": "spar_jianzhong_cliff_won"},
	{"stage_id": "stage_shushan_waterfall", "short": "飞瀑洗剑", "who": "苍澜客", "flag": "spar_waterfall_pool_won"},
	{"stage_id": "stage_shushan_snow_peak", "short": "瑶雪观星", "who": "玄霄×余观涛", "flag": "spar_snow_stargaze_won"},
	{"stage_id": "stage_shushan_alchemy", "short": "丹霞炼炉", "who": "赤松子", "flag": "spar_alchemy_court_won"},
]

const CHENGDU_SCENIC_CHAIN: Array[Dictionary] = [
	{"stage_id": "stage_chengdu_brocade", "short": "蜀锦织坊", "who": "花千络", "flag": "bashu_view_brocade_guild_won"},
	{"stage_id": "stage_chengdu_wuhou", "short": "武侯祠", "who": "陆沉舟", "flag": "bashu_view_wuhou_shrine_won"},
	{"stage_id": "stage_chengdu_caotang", "short": "杜甫草堂", "who": "裴清辞", "flag": "bashu_view_dufu_caotang_won"},
	{"stage_id": "stage_chengdu_qingyang", "short": "青羊宫", "who": "玄霄", "flag": "bashu_view_qingyang_palace_won"},
	{"stage_id": "stage_chengdu_xuetao", "short": "薛涛竹汀", "who": "莫笑生", "flag": "bashu_view_xue_tao_river_won"},
]

const HANGZHOU_SCENIC_CHAIN: Array[Dictionary] = [
	{"stage_id": "stage_hangzhou_lotus_yard", "short": "曲院风荷", "who": "柳千盏", "flag": "westlake_view_lotus_yard_won"},
	{"stage_id": "stage_hangzhou_autumn_moon", "short": "平湖秋月", "who": "谢清秋", "flag": "westlake_view_autumn_moon_won"},
	{"stage_id": "stage_hangzhou_huagang", "short": "花港观鱼", "who": "沈秋水", "flag": "westlake_view_huagang_won"},
	{"stage_id": "stage_hangzhou_leifeng", "short": "雷峰夕照", "who": "萧止戈", "flag": "westlake_view_leifeng_won"},
	{"stage_id": "stage_hangzhou_three_pools", "short": "三潭印月", "who": "莫笑生", "flag": "westlake_view_three_pools_won"},
]


static func scenic_chain_for_stop(stop_id: String) -> Array[Dictionary]:
	match stop_id:
		"ch2_chengdu_arena", "ch2_chengdu_hongying_duet":
			return CHENGDU_SCENIC_CHAIN
		"ch2_hangzhou_pavilion", "ch2_hangzhou_chuxi_duet":
			return HANGZHOU_SCENIC_CHAIN
		"ch2_ngplus_guantao":
			return SHUSHAN_SCENIC_CHAIN
	return []
