class_name ShuRomanceState
extends RefCounted
## Authoritative 10-chapter romance & dark-route state machine for Shu.
## Aligns strictly with docs/storyline_plan_a/review_romance (ShuRomanceEngine).

const SCHEMA_VERSION := 1

const ORIGINS := {
	"tea": {
		"label": "山脚茶坊跑堂",
		"relic": "旧粗瓷茶盏",
		"egg": "Ch4/5 与茶博士论长嘴铜壶点茶；Ch8 听出闸底水压沸响",
	},
	"escort": {
		"label": "蜀道镖局伙计",
		"relic": "粗布缠手护腕",
		"egg": "Ch4 醉仙居与祝红缨触发川西押镖行话共鸣；Ch8 摸出铁锁松套活结",
	},
	"scribe": {
		"label": "寒窗抄书学徒",
		"relic": "半卷残墨册",
		"egg": "Ch5 孤山一眼认出林楚汐古篆笔迹；Ch8 辨出反刻古篆开闸小字",
	},
	"herb": {
		"label": "川西走山采药客",
		"relic": "麻绳轻履",
		"egg": "Ch1–3 百草药圃与唐小棠辨药投缘；Ch8 踩稳湿石落脚凸点",
	},
}

const BREAKOUTS := {
	"block": {"label": "硬挡到底（扁担护人）"},
	"evade": {"label": "巧身脱困（热茶拉人）"},
	"wit": {"label": "开口巧解（点破无县印）"},
}

const TALENT_IDS := {
	"block:escort": "talent_boji",
	"block:herb": "talent_boji",
	"block:tea": "talent_jixia",
	"block:scribe": "talent_jixia",
	"evade:herb": "talent_qinggong",
	"evade:escort": "talent_qinggong",
	"evade:tea": "talent_qiaoshou",
	"evade:scribe": "talent_qiaoshou",
	"wit:scribe": "talent_wuxue",
	"wit:herb": "talent_wuxue",
	"wit:tea": "talent_fengliu",
	"wit:escort": "talent_fengliu",
}

const TALENT_LABELS := {
	"talent_boji": "拳掌名师（talent_boji）",
	"talent_jixia": "侠义热心（talent_jixia）",
	"talent_qinggong": "身轻如燕（talent_qinggong）",
	"talent_qiaoshou": "巧手匠心（talent_qiaoshou）",
	"talent_wuxue": "武学通才（talent_wuxue）",
	"talent_fengliu": "风流名士（talent_fengliu）",
}

const OATHS := {
	"protect_folk": {
		"label": "护人（不能叫弱的替强的挨刀）",
		"shadow": 0,
		"ch8_opera": "「说躲开了老人就没处躲」",
	},
	"break_hypocrisy": {
		"label": "破伪（总得有人先撕破假体面）",
		"shadow": 0,
		"ch8_opera": "「说要撕破那层假体面」",
	},
	"middle_way": {
		"label": "并济（拖住一息找两全救人法子）",
		"shadow": 0,
		"ch8_opera": "「说要撑一息找两全法」",
	},
	"show_force": {
		"label": "争强（拳头重才算规矩 · +10蒙尘）",
		"shadow": 10,
		"ch8_opera": "「早该听出你那夜说『拳头重才算规矩』的冷话……是我没拦住」",
	},
}

const STANCES := ["protect_folk", "break_hypocrisy", "middle_way"]

const STANCE_LABELS := {
	"protect_folk": "护人心意",
	"break_hypocrisy": "破伪担当",
	"middle_way": "并济中道",
}

const HEROINE_NAMES := {
	"L": "沈听岚",
	"H": "祝红缨",
	"C": "林楚汐",
}

const HEROINE_ENDING_IDS := {
	"L": "ending_tinglan_bond",
	"H": "ending_hongying_blade",
	"C": "ending_chuxi_umbrella",
}

const ALL_ROMANCE_FLAG_KEYS: Array[String] = [
	"rm_active",
	"rm_ch7_committed",
	"rm_three_eve_done",
	"rm_origin_escort",
	"rm_origin_scribe",
	"rm_origin_herb",
	"rm_break_evade",
	"rm_break_wit",
	"rm_oath_hypocrisy",
	"rm_oath_middle",
	"rm_oath_force",
	"rm_l2_a",
	"rm_l4_official",
	"rm_l5_a",
	"rm_h2_b",
	"rm_h4_seal",
	"rm_h5_official",
	"rm_c2_a",
	"rm_c4_post",
	"rm_c5_swallow",
	"rm_dark_iron",
	"rm_dark_opera",
	"rm_patch_l",
	"rm_patch_h",
	"rm_patch_c",
	"rm_patch_c_confess",
	"rm_promise_l",
	"rm_promise_h",
	"rm_promise_c",
]

# Input choices (exact defaults of ShuRomanceEngine.defaultChoices)
var origin: String = "tea"
var breakout: String = "block"
var prologue_oath: String = "protect_folk"
var sword_heart_stance: String = ""
var l2_choice: String = "B"
var l4_reply: String = "private"
var l5_choice: String = "B"
var h2_choice: String = "A"
var h4_choice: String = "release"
var h5_reply: String = "private"
var c2_choice: String = "B"
var c4_choice: String = "mask"
var c5_choice: String = "share"
var ch7_route: String = "righteous"
var patch_l: bool = false
var patch_h: bool = false
var patch_c: bool = false
var patch_c_confess: bool = false
var promise_choice: String = "none"
var ch7_committed: bool = false
var three_eve_done: bool = false
var active: bool = false

# Evaluated derived state (populated by evaluate())
var shadow_heart: int = 0
var dark_unlocked: bool = false
var effective_route: String = "righteous"
var dark_route: String = "none"
var trust: Dictionary = {"L": 0, "H": 0, "C": 0}
var affection: Dictionary = {"L": 0, "H": 0, "C": 0}
var harm_pre: Dictionary = {"L": "none", "H": "none", "C": "none"}
var harm_post: Dictionary = {"L": "none", "H": "none", "C": "none"}
var harm_state: Dictionary = {"L": "none", "H": "none", "C": "none"}
var c_harm_cause: String = "none"
var c_c2_replied: bool = false
var c_confessed_dark_thought: bool = false
var spare_key_holder: String = "Hongying"
var ch7_cut_by_yanqiu: bool = false
var eligible: Dictionary = {"L": false, "H": false, "C": false}
var promise_target: String = "none"
var dark_high: Dictionary = {"L": false, "H": false, "C": false}
var oath_matches_stance: bool = false


func _init(initial_choices: Dictionary = {}) -> void:
	if not initial_choices.is_empty():
		apply_choices(initial_choices)
	evaluate()


func apply_choices(patch: Dictionary) -> void:
	## Apply sanitized choice updates matching either engine or model field names.
	if patch.has("origin"):
		origin = _sanitize_origin(str(patch.get("origin", "tea")))
	if patch.has("breakout"):
		breakout = _sanitize_breakout(str(patch.get("breakout", "block")))
	if patch.has("prologue_oath"):
		prologue_oath = _sanitize_oath(str(patch.get("prologue_oath", "protect_folk")))
	if patch.has("sword_heart_stance"):
		sword_heart_stance = _sanitize_stance(str(patch.get("sword_heart_stance", "")))
	if patch.has("l2_choice"):
		l2_choice = "A" if str(patch.get("l2_choice", "B")) == "A" else "B"
	if patch.has("l4_reply"):
		l4_reply = "official" if str(patch.get("l4_reply", "private")) == "official" else "private"
	if patch.has("l5_choice"):
		l5_choice = "A" if str(patch.get("l5_choice", "B")) == "A" else "B"
	if patch.has("h2_choice"):
		h2_choice = "B" if str(patch.get("h2_choice", "A")) == "B" else "A"
	if patch.has("h4_choice"):
		h4_choice = "seal" if str(patch.get("h4_choice", "release")) == "seal" else "release"
	if patch.has("h5_reply"):
		h5_reply = "official" if str(patch.get("h5_reply", "private")) == "official" else "private"
	if patch.has("c2_choice"):
		c2_choice = "A" if str(patch.get("c2_choice", "B")) == "A" else "B"
	if patch.has("c4_choice"):
		c4_choice = "post" if str(patch.get("c4_choice", "mask")) == "post" else "mask"
	if patch.has("c5_choice"):
		c5_choice = "swallow" if str(patch.get("c5_choice", "share")) == "swallow" else "share"
	if patch.has("ch7_route"):
		ch7_route = _sanitize_ch7_route(str(patch.get("ch7_route", "righteous")))
	elif patch.has("dark_route"):
		var dr := str(patch.get("dark_route", "none"))
		ch7_route = dr if (dr == "iron" or dr == "opera") else "righteous"
	if patch.has("patch_l") or patch.has("ch7_patch_l"):
		patch_l = bool(patch.get("patch_l", patch.get("ch7_patch_l", patch_l)))
	if patch.has("patch_h") or patch.has("ch7_patch_h"):
		patch_h = bool(patch.get("patch_h", patch.get("ch7_patch_h", patch_h)))
	if patch.has("patch_c") or patch.has("ch7_patch_c"):
		patch_c = bool(patch.get("patch_c", patch.get("ch7_patch_c", patch_c)))
	if patch.has("patch_c_confess") or patch.has("ch7_patch_c_confess"):
		patch_c_confess = bool(patch.get("patch_c_confess", patch.get("ch7_patch_c_confess", patch_c_confess)))
	if patch.has("promise_target"):
		promise_choice = _sanitize_promise(str(patch.get("promise_target", "none")))
	elif patch.has("promise_choice"):
		promise_choice = _sanitize_promise(str(patch.get("promise_choice", "none")))
	if patch.has("ch7_committed"):
		ch7_committed = bool(patch.get("ch7_committed", false))
	if patch.has("three_eve_done"):
		three_eve_done = bool(patch.get("three_eve_done", false))
	if patch.has("active"):
		active = bool(patch.get("active", false))


func evaluate() -> Dictionary:
	## Compute full derived progression, eligibility, dark-route locks and scene previews.
	var c_origin := _sanitize_origin(origin)
	var c_breakout := _sanitize_breakout(breakout)
	var c_oath := _sanitize_oath(prologue_oath)
	var c_stance := _sanitize_stance(sword_heart_stance)
	var c_route := _sanitize_ch7_route(ch7_route)
	var c_promise := _sanitize_promise(promise_choice)

	var t_map := {"L": 0, "H": 0, "C": 0}
	var a_map := {"L": 0, "H": 0, "C": 0}
	var h_pre := {"L": "none", "H": "none", "C": "none"}
	var sh := 0

	# Ch0 oath
	if c_oath == "show_force":
		sh += 10

	# Shen Tinglan (L)
	if l2_choice == "B":
		t_map["L"] = int(t_map["L"]) + 1
		a_map["L"] = int(a_map["L"]) + 1
	t_map["L"] = int(t_map["L"]) + 1 # L3 out-of-mountain always +1 trust
	if l4_reply == "private":
		a_map["L"] = int(a_map["L"]) + 1
	if l5_choice == "B":
		t_map["L"] = int(t_map["L"]) + 1
		a_map["L"] = int(a_map["L"]) + 1
	else:
		h_pre["L"] = "unhealed"

	# Zhu Hongying (H)
	t_map["H"] = int(t_map["H"]) + 1 # H2 always +1 trust
	if h2_choice == "A":
		a_map["H"] = int(a_map["H"]) + 1
	var holder := "Hongying"
	if h4_choice == "seal":
		sh += 25
		h_pre["H"] = "unhealed"
		holder = "Hongying"
	else:
		t_map["H"] = int(t_map["H"]) + 1
		if int(a_map["H"]) >= 1:
			a_map["H"] = int(a_map["H"]) + 1
			holder = "Yanqiu"
	if h5_reply == "private":
		t_map["H"] = int(t_map["H"]) + 1
		a_map["H"] = int(a_map["H"]) + 1

	# Lin Chuxi (C)
	var c2_rep := false
	if c2_choice == "B":
		t_map["C"] = int(t_map["C"]) + 1
		a_map["C"] = int(a_map["C"]) + 1
		c2_rep = true
	var c_cause := "none"
	if c4_choice == "post":
		sh += 25
		h_pre["C"] = "unhealed"
		c_cause = "ledger"
	else:
		t_map["C"] = int(t_map["C"]) + 1
	var c_conf := false
	if c5_choice == "share":
		t_map["C"] = int(t_map["C"]) + 1
		a_map["C"] = int(a_map["C"]) + 1
		c_conf = true
	else:
		sh += 30
		h_pre["C"] = "unhealed"
		c_cause = "both" if c_cause == "ledger" else "miasma"

	sh = clampi(sh, 0, 90)
	var d_unlocked := sh >= 60
	var eff_route := c_route if (d_unlocked and (c_route == "iron" or c_route == "opera")) else "righteous"
	var d_route := eff_route if eff_route != "righteous" else "none"
	var eff_stance := c_stance if eff_route == "righteous" else ""
	var oath_match := (not eff_stance.is_empty()) and (c_oath == eff_stance)

	# Ch7 righteous-only patches
	var h_post := h_pre.duplicate()
	var yanqiu_cut := false
	if eff_route == "righteous":
		if str(h_post["L"]) == "unhealed" and patch_l:
			h_post["L"] = "patched"
		if str(h_post["H"]) == "unhealed" and patch_h:
			h_post["H"] = "patched"
			holder = "Hongying"
		if str(h_post["C"]) == "unhealed" and patch_c and c_cause != "both":
			h_post["C"] = "patched"
			if c_cause == "ledger":
				yanqiu_cut = true
			elif c_cause == "miasma" and patch_c_confess:
				a_map["C"] = int(a_map["C"]) + 1

	for hk: String in ["L", "H", "C"]:
		t_map[hk] = clampi(int(t_map[hk]), 0, 3)
		a_map[hk] = clampi(int(a_map[hk]), 0, 3)

	var elig := {
		"L": eff_route == "righteous" and int(t_map["L"]) >= 2 and int(a_map["L"]) >= 2 and str(h_post["L"]) != "unhealed",
		"H": eff_route == "righteous" and int(t_map["H"]) >= 2 and int(a_map["H"]) >= 2 and str(h_post["H"]) != "unhealed",
		"C": eff_route == "righteous" and int(t_map["C"]) >= 2 and int(a_map["C"]) >= 2 and str(h_post["C"]) != "unhealed",
	}

	var p_target := "none"
	if eff_route == "righteous" and c_promise != "none" and bool(elig.get(c_promise, false)):
		p_target = c_promise

	# Dark-route high affection checks (evaluated strictly BEFORE Ch7 patch)
	var d_high := {
		"L": (int(t_map["L"]) >= 2 or int(a_map["L"]) >= 2) and str(h_pre["L"]) != "unhealed",
		"H": (int(t_map["H"]) >= 2 or int(a_map["H"]) >= 2) and str(h_pre["H"]) != "unhealed",
		"C": c2_rep and c_conf,
	}

	# Sync cached properties
	shadow_heart = sh
	dark_unlocked = d_unlocked
	effective_route = eff_route
	dark_route = d_route
	trust = t_map
	affection = a_map
	harm_pre = h_pre
	harm_post = h_post
	harm_state = h_post.duplicate()
	c_harm_cause = c_cause
	c_c2_replied = c2_rep
	c_confessed_dark_thought = c_conf
	spare_key_holder = holder
	ch7_cut_by_yanqiu = yanqiu_cut
	eligible = elig
	promise_target = p_target
	dark_high = d_high
	oath_matches_stance = oath_match

	var l5_lines: Array[String] = []
	if str(h_pre["H"]) == "unhealed":
		l5_lines.append("「在成都你不问青红就封了祝掌柜的码头；」")
	if c_cause == "ledger" or c_cause == "both":
		l5_lines.append("「在临安你不顾活人把街坊门牌贴上了长街；」")
	if c_cause == "miasma":
		l5_lines.append("「方才她的剑才拔了一半，你问过她，愿不愿意让你替她担吗？」")
	var l5_text := (
		" ".join(l5_lines) + " -> 接续：「现在连我蜀山二十年的账，你也要一肩担过去？」"
		if not l5_lines.is_empty()
		else "未触发未愈伤害追问：直接接「你问过我，想不想把这几页纸交给你吗？……连问都不问一句，就要把蜀山二十年的账替我担过去？」"
	)

	var ch5_end_text := (
		"【贴址疏离版】已冷冷还回旧伞，屋里无私话；夜雨独自伏案写完给红缨的信（不请他代笔），取出《苍玄》夹页只交谢清秋核对。"
		if c_cause == "ledger"
		else "【遮址共担版】用青丝穗替他修好破伞，提笔写信请他代笔两行又抽回亲写祝父最后一句，取出《苍玄》夹页准备会师古坛。"
	)

	var ch7_address_text := ""
	if eff_route != "righteous":
		ch7_address_text = (
			"【岔路甲 · 抢令】挑落天衡令，战火强征军草；未走正线割卷，亦不触发【承诺场】。"
			if eff_route == "iron"
			else "【岔路二 · 接面】戴上第二张白瓷笑面，当众抖出带活人门牌原卷，林楚汐立刻转往接应证人；不触发【承诺场】。"
		)
	else:
		var cut_part := (
			"江砚秋硬受悬剑与红丝反伤，抢先一剑割下原卷住址栏，莫笑生接过纸条投入火盆烧毁。"
			if yanqiu_cut
			else "莫笑生亲自挥剑将原卷活人住址栏整齐割下投入火盆（同一张住址栏只处理一次）。"
		)
		var turn_back := (
			"【满 60 达标回头】亲手拆下底层阵锁，先将第一把遭扣农具铁锤递还工匠。"
			if sh >= 60
			else ""
		)
		ch7_address_text = cut_part + " 两路汇合后，回飞剑气划裂白瓷笑面，半片瓷壳落雪未捡。" + (" " + turn_back if not turn_back.is_empty() else "")

	var ch8_text := ""
	if eff_route == "righteous":
		if p_target == "L":
			ch8_text = (
				"【L6 · 带疤恋人版】青松剑鞘慢半寸挡箭护冯六（崩出第二道凹痕）。「左边给你留着呢。」她碰他领口，特意按过他第二次登台挡箭落疤的右肩叮嘱少强撑。"
				if str(h_post["L"]) == "patched"
				else "【L6 · 常规恋人版】青松剑鞘慢半寸挡箭护冯六（崩出第二道凹痕）。「左边给你留着呢。」她手指轻触他左袖冰霜，轻叹回去欠了两回左手茶。"
			)
		elif str(h_post["L"]) == "unhealed":
			ch8_text = "【L6 · 未愈伤害版】仍以青松剑鞘慢半寸救下冯六（主线无门槛），收鞘后止步礼节颔首：「冯六带进去，各司其职，莫误军机。」"
		else:
			ch8_text = "【L6 · 生死师姐弟版】青松剑鞘慢半寸挡箭护冯六。「左边给你留着呢。」她利落把水囊干茶抛进他怀里，叮嘱留神背后湿石后转护伤兵。"
	elif eff_route == "iron":
		var iron_parts: Array[String] = [
			"【黑甲 · 听岚《断鞘》】" + (
				"高情义版：断鞘口留青石镇挡第二刀的旧凹痕，痛问左手茶冷。"
				if bool(d_high["L"])
				else "普通同伴版：断鞘护降兵冷喝比萧止戈更重。"
			) + " 均带人退守蜀山。",
			"【黑甲 · 红缨《分道》】" + (
				(
					"高情义版：扯腰间备用铜匙抛入血泥。"
					if holder == "Hongying"
					else "高情义版：枪断红发带落入血泥，喝称醉仙居早换锁。"
				)
				if bool(d_high["H"])
				else "普通同伴版：枪指阵前当场决裂。"
			) + " 均率赤卫离阵拆铺。",
			"【黑甲 · 楚汐《藏卷》】" + (
				"高情义版：回忆古坛坦白恶念，扯断补伞蜡线。"
				if bool(d_high["C"])
				else "普通同伴版：合伞冷退。"
			) + " 均携副本入荒村藏书。",
		]
		ch8_text = " ｜ ".join(iron_parts)
	else:
		var opera_parts: Array[String] = [
			"【黑二 · 听岚《移人》】" + (
				"高情义版：太行山脚手握蜀山掌门正印，回忆茶坊手无寸铁挨刀不退，回放" + str((OATHS[c_oath] as Dictionary).get("ch8_opera", "")) + "；传信急调江南/川西分坛按林楚汐名册疏散，自护太行周边百姓。"
				if bool(d_high["L"])
				else "普通同伴版：握紧蜀山掌门正印传信急调各分坛按名册疏散，宣布不再为蜀山之人。"
			) + " 均护太行百姓入谷避难。",
			"【黑二 · 红缨《烧车堵口》】" + (
				"高情义版：洒酒烧车追念银杏夜巷护孤。"
				if bool(d_high["H"])
				else "普通同伴版：断轴堵门。"
			) + " 均死守川北米道。",
			"【黑二 · 楚汐《半页余灰》】" + (
				"高情义版：雪泥拾半页退田契回忆虎口包扎。"
				if bool(d_high["C"])
				else "普通同伴版：冷言明年谁算地契。"
			) + " 均撑碧荷伞入雪。",
		]
		ch8_text = " ｜ ".join(opera_parts)

	var ending := _evaluate_ending(eff_route, p_target, h_post, c_cause, elig)
	var talent_key := c_breakout + ":" + c_origin
	var talent_id := str(TALENT_IDS.get(talent_key, "talent_jixia"))
	var origin_info: Dictionary = ORIGINS.get(c_origin, ORIGINS["tea"]) as Dictionary
	var oath_info: Dictionary = OATHS.get(c_oath, OATHS["protect_folk"]) as Dictionary

	return {
		"choices": get_choices_dict(),
		"talent_id": talent_id,
		"talent": str(TALENT_LABELS.get(talent_id, "侠义热心（talent_jixia）")),
		"relic": str(origin_info.get("relic", "旧粗瓷茶盏")),
		"origin_egg": str(origin_info.get("egg", "")),
		"oath_label": str(oath_info.get("label", "")),
		"sword_heart_stance": eff_stance,
		"oath_matches_stance": oath_match,
		"shadow_heart": sh,
		"shadow": sh,
		"dark_unlocked": d_unlocked,
		"effective_route": eff_route,
		"dark_route": d_route,
		"trust": t_map.duplicate(),
		"affection": a_map.duplicate(),
		"harm_pre": h_pre.duplicate(),
		"harm_post": h_post.duplicate(),
		"harm_state": h_post.duplicate(),
		"c_harm_cause": c_cause,
		"c_c2_replied": c2_rep,
		"c_confessed_dark_thought": c_conf,
		"spare_key_holder": holder,
		"ch7_cut_by_yanqiu": yanqiu_cut,
		"eligible": elig.duplicate(),
		"promise_target": p_target,
		"ch7_committed": ch7_committed,
		"three_eve_done": three_eve_done,
		"active": active,
		"dark_high": d_high.duplicate(),
		"l5_lines": l5_lines,
		"l5_text": l5_text,
		"ch5_end_text": ch5_end_text,
		"ch7_address_text": ch7_address_text,
		"ch8_text": ch8_text,
		"ending": ending,
	}


func _evaluate_ending(
	eff_route: String,
	p_target: String,
	h_post: Dictionary,
	c_cause: String,
	elig: Dictionary
) -> Dictionary:
	if eff_route == "iron":
		return {
			"id": "ending_dark_iron_tyrant",
			"title": "《孤锋镇世 · 剑冷山河》（ending_dark_iron_tyrant）",
			"short_title": "《孤锋镇世 · 剑冷山河》",
			"kind": "dark",
			"badge": "岔路甲 · 单卷锁死",
			"body": "北边永定、江湖无声；天衡令禁止私传匠术。江砚秋独坐青石镇茶坊临窗至茶冷，墙上新令系他亲笔所书，满堂数十双眼惊恐看他。",
			"others": "听岚打开蜀山后廊收留被禁学徒；红缨拆三十二商栈为小铺；楚汐荒村土屋墙缝藏书；萧止戈北关作无名守兵，莫笑生戏折转入地下。",
			"blocked": "严禁开启全部正线画卷（群侠归心 / 无锋守北碑 / 青城雪卸面）、三线专属归宿及岔路二。",
			"blocked_ids": [
				"ending_tinglan_bond",
				"ending_hongying_blade",
				"ending_chuxi_umbrella",
				"ending_confidants_hearth",
				"ending_parted_solitude",
				"ending_dark_crimson_opera",
				"ending_tianheng_mirror",
				"ending_north_pass_guardians",
				"ending_shushan_chief",
				"ending_dual_city_chronicle",
			],
		}
	if eff_route == "opera":
		return {
			"id": "ending_dark_crimson_opera",
			"title": "《双面火戏 · 无主江湖》（ending_dark_crimson_opera）",
			"short_title": "《双面火戏 · 无主江湖》",
			"kind": "dark",
			"badge": "岔路二 · 单卷锁死",
			"body": "雪夜破檐，江砚秋与莫笑生对饮大笑。街心野戏台孩童演笑面大侠，台上发问「坏人谁来演」，人群指住不肯交钱的老匠人；莫笑生递来半坛烧酒，砚秋垂头久久未接。",
			"others": "听岚护证人避灾；红缨拎枪守仅剩两条米道；楚汐沿村拾荒寻回被烧姓名；萧止戈交供状留北地候审。",
			"blocked": "严禁开启全部正线画卷（群侠归心 / 无锋守北碑 / 青城雪卸面）、三线专属归宿及岔路甲。",
			"blocked_ids": [
				"ending_tinglan_bond",
				"ending_hongying_blade",
				"ending_chuxi_umbrella",
				"ending_confidants_hearth",
				"ending_parted_solitude",
				"ending_dark_iron_tyrant",
				"ending_tianheng_mirror",
				"ending_north_pass_guardians",
				"ending_shushan_chief",
				"ending_dual_city_chronicle",
			],
		}
	if p_target == "L":
		var is_patched := str(h_post["L"]) == "patched"
		var mix_l := _mixed_unhealed_note("L", h_post)
		return {
			"id": "ending_tinglan_bond",
			"title": "《霜剑同心 · 带疤相守》" if is_patched else "《霜剑同心 · 专属归宿》",
			"short_title": "《霜剑同心 · 带疤相守》" if is_patched else "《霜剑同心》",
			"kind": "romance",
			"badge": "R7-B 补救相守" if is_patched else "正线专属",
			"body": (
				"青石阶新挂申冤铜钟。江砚秋先退三步问「师姐，这头一课怎么定规矩」，再不擅自先代决定；沈听岚拨过双痕剑鞘，端起左手边热茶，约定第一课先教弟子把话问明白。"
				if is_patched
				else "青石阶新挂申冤铜钟，沈听岚亲手把新刻青松木牌递给淋雨小童，回头笑问谁教第一课；两人并肩站定，他自觉往右移半寸，左手边一直空着给她。"
			),
			"others": "祝红缨重张九灯醉仙居与三十二家商栈；林楚汐孤山开办听雨琴剑义塾；萧止戈北关刻碑（不言宽容），莫笑生青城雪卸面。" + mix_l,
			"blocked": "不并立：祝红缨归宿、林楚汐归宿及两条暗线单卷。主线画卷《蜀山剑首》《无锋守北碑》《青城雪卸面》照常点亮。",
			"blocked_ids": [
				"ending_hongying_blade",
				"ending_chuxi_umbrella",
				"ending_confidants_hearth",
				"ending_parted_solitude",
				"ending_dark_iron_tyrant",
				"ending_dark_crimson_opera",
			],
		}
	if p_target == "H":
		var is_patched_h := str(h_post["H"]) == "patched"
		var mix_h := _mixed_unhealed_note("H", h_post)
		return {
			"id": "ending_hongying_blade",
			"title": "《赤卫归乡 · 带疤相守》" if is_patched_h else "《赤卫归乡 · 专属归宿》",
			"short_title": "《赤卫归乡 · 带疤相守》" if is_patched_h else "《赤卫归乡》",
			"kind": "romance",
			"badge": "R7-B 补救相守" if is_patched_h else "正线专属",
			"body": (
				"醉仙居九灯重亮。祝红缨把遗属名册库房备用铜匙继续扣在自己腰间「先看三年规矩」，只交前堂小铜匙给他盯三天；扫墓回来照样拉住他算错的三文钱丢过糖块。"
				if is_patched_h
				else "醉仙居九灯重亮。祝红缨将商栈备用铜匙抛给他盯铺三天，自己去给父亲扫墓；回来复账笑开——雁门剑首坐镇三天，竟把一笔药钱算错了三文。"
			),
			"others": "沈听岚代掌蜀山立敲钟新规；林楚汐孤山办义塾；萧止戈北关刻碑（每年只寄亡者名单与工钱，不言宽容）。" + mix_h,
			"blocked": "不并立：沈听岚归宿、林楚汐归宿及两条暗线单卷。",
			"blocked_ids": [
				"ending_tinglan_bond",
				"ending_chuxi_umbrella",
				"ending_confidants_hearth",
				"ending_parted_solitude",
				"ending_dark_iron_tyrant",
				"ending_dark_crimson_opera",
			],
		}
	if p_target == "C":
		var is_patched_c := str(h_post["C"]) == "patched"
		var mix_c := _mixed_unhealed_note("C", h_post)
		var prelude := ""
		if is_patched_c and c_cause == "ledger":
			prelude = "【贴址带疤前奏】上断桥前先共赴城西柳巷，替独臂陈裁缝修好木门框，再去竹篱井为孤独阿婆烧完三支香，此后每年清明同走这一趟。"
		elif is_patched_c and c_cause == "miasma":
			prelude = "【饮煞带疤前奏】散学后留义塾后院，孩子练剑手腕歪了，江砚秋伸手停在半寸外改口先问「你想我教你，还是替你扶着靶子？」林楚汐听见后拎伞同赴断桥。"
		return {
			"id": "ending_chuxi_umbrella",
			"title": "《断桥共伞 · 带疤相守》" if is_patched_c else "《断桥共伞 · 专属归宿》",
			"short_title": "《断桥共伞 · 带疤相守》" if is_patched_c else "《断桥共伞》",
			"kind": "romance",
			"badge": "R7-B 补救相守" if is_patched_c else "正线专属",
			"body": (prelude + " -> " if not prelude.is_empty() else "") + "听雨琴剑义塾教遗属后代正书抄回本名；断桥微雨中，他拎着松子糖撑大伞，林楚汐解开束带静静收起碧荷伞，站到他油纸伞檐下。",
			"others": "沈听岚掌蜀山立新规；祝红缨把锦官药栈开到钱塘畔，隔三差五登门喝热汤。" + mix_c,
			"blocked": "不并立：沈听岚归宿、祝红缨归宿及两条暗线单卷。",
			"blocked_ids": [
				"ending_tinglan_bond",
				"ending_hongying_blade",
				"ending_confidants_hearth",
				"ending_parted_solitude",
				"ending_dark_iron_tyrant",
				"ending_dark_crimson_opera",
			],
		}

	var has_any_unhealed := (
		str(h_post["L"]) == "unhealed"
		or str(h_post["H"]) == "unhealed"
		or str(h_post["C"]) == "unhealed"
	)
	var any_eligible := bool(elig["L"]) or bool(elig["H"]) or bool(elig["C"])
	var solo_id := "ending_parted_solitude" if has_any_unhealed else (
		"ending_confidants_hearth" if any_eligible else "ending_north_pass_guardians"
	)
	var label := (
		"《红颜散场 · 未尽与独行》"
		if has_any_unhealed
		else ("《红颜知己 · 听雨围炉》" if any_eligible else "《五侠守关 · 独行远道》")
	)
	var harm_names: Array[String] = []
	for hk: String in ["L", "H", "C"]:
		if str(h_post[hk]) == "unhealed":
			harm_names.append(str(HEROINE_NAMES[hk]))
	var harm_who := "、".join(harm_names)
	var solo_body := (
		"与 %s 因伤害未补救（或双错锁死）保留十步外持礼抱拳、绝不强行改配她人；" % harm_who
		if not harm_who.is_empty()
		else "三人豁达围坐听雨廊喝完滚茶后各自赴往山河；"
	) + "江砚秋可随唐小棠川西巡诊、随顾云舟补绘空白山图，或提木剑回青石镇陪周师傅去看下一座待修的木桥。"
	var blocked_solo: Array[String] = [
		"ending_tinglan_bond",
		"ending_hongying_blade",
		"ending_chuxi_umbrella",
		"ending_dark_iron_tyrant",
		"ending_dark_crimson_opera",
	]
	if solo_id == "ending_parted_solitude":
		blocked_solo.append("ending_confidants_hearth")
	elif solo_id == "ending_confidants_hearth":
		blocked_solo.append("ending_parted_solitude")
	else:
		blocked_solo.append("ending_confidants_hearth")
		blocked_solo.append("ending_parted_solitude")
	return {
		"id": solo_id,
		"title": label,
		"short_title": label,
		"kind": "solo",
		"badge": "含未补救/双错锁死" if has_any_unhealed else ("R6 主动独行" if any_eligible else "R1 无情约正线"),
		"body": solo_body,
		"others": "听岚代掌蜀山立敲钟规；红缨重开九灯商栈；楚汐孤山义塾留白续查七户名字。萧止戈守北碑，莫笑生卸面说戏。",
		"blocked": "未立情约，严禁开启三线专属归宿与两条暗线单卷。",
		"blocked_ids": blocked_solo,
	}


func get_choices_dict() -> Dictionary:
	return {
		"origin": origin,
		"breakout": breakout,
		"prologue_oath": prologue_oath,
		"sword_heart_stance": sword_heart_stance,
		"l2_choice": l2_choice,
		"l4_reply": l4_reply,
		"l5_choice": l5_choice,
		"h2_choice": h2_choice,
		"h4_choice": h4_choice,
		"h5_reply": h5_reply,
		"c2_choice": c2_choice,
		"c4_choice": c4_choice,
		"c5_choice": c5_choice,
		"ch7_route": ch7_route,
		"patch_l": patch_l,
		"patch_h": patch_h,
		"patch_c": patch_c,
		"patch_c_confess": patch_c_confess,
		"promise_target": promise_choice,
		"ch7_committed": ch7_committed,
		"three_eve_done": three_eve_done,
		"active": active,
	}


func to_dict() -> Dictionary:
	var ev := evaluate()
	var d := get_choices_dict()
	d["schema_version"] = SCHEMA_VERSION
	d["sword_heart_stance"] = str(ev["sword_heart_stance"])
	d["oath_matches_stance"] = bool(ev["oath_matches_stance"])
	d["shadow_heart"] = int(ev["shadow_heart"])
	d["dark_route"] = str(ev["dark_route"])
	d["effective_route"] = str(ev["effective_route"])
	d["trust"] = (ev["trust"] as Dictionary).duplicate()
	d["affection"] = (ev["affection"] as Dictionary).duplicate()
	d["harm_pre"] = (ev["harm_pre"] as Dictionary).duplicate()
	d["harm_state"] = (ev["harm_state"] as Dictionary).duplicate()
	d["c_harm_cause"] = str(ev["c_harm_cause"])
	d["c_c2_replied"] = bool(ev["c_c2_replied"])
	d["c_confessed_dark_thought"] = bool(ev["c_confessed_dark_thought"])
	d["spare_key_holder"] = str(ev["spare_key_holder"])
	d["promise_target"] = str(ev["promise_target"])
	d["eligible"] = (ev["eligible"] as Dictionary).duplicate()
	d["dark_high"] = (ev["dark_high"] as Dictionary).duplicate()
	d["ending_id"] = str((ev["ending"] as Dictionary).get("id", ""))
	return d


func to_json_string() -> String:
	return JSON.stringify(to_dict())


static func from_dict(data: Dictionary) -> RefCounted:
	var st: RefCounted = new()
	if data is Dictionary and not data.is_empty():
		st.call("apply_choices", data)
		# Backward-compatible migration if older dict stored choice under nested "choices"
		if data.get("choices") is Dictionary:
			st.call("apply_choices", data["choices"] as Dictionary)
	st.call("evaluate")
	return st


static func from_json_string(raw: String) -> RefCounted:
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		return from_dict(parsed as Dictionary)
	return new()


func write_to_flags(flags: Dictionary, mark_active: bool = true) -> Dictionary:
	## Encode all romance choice state deterministically into engine-validated bool flags.
	evaluate()
	for k: String in ALL_ROMANCE_FLAG_KEYS:
		flags[k] = false
	active = mark_active or active
	flags["rm_active"] = active
	flags["rm_ch7_committed"] = ch7_committed
	flags["rm_three_eve_done"] = three_eve_done
	if origin == "escort":
		flags["rm_origin_escort"] = true
	elif origin == "scribe":
		flags["rm_origin_scribe"] = true
	elif origin == "herb":
		flags["rm_origin_herb"] = true
	if breakout == "evade":
		flags["rm_break_evade"] = true
	elif breakout == "wit":
		flags["rm_break_wit"] = true
	if prologue_oath == "break_hypocrisy":
		flags["rm_oath_hypocrisy"] = true
	elif prologue_oath == "middle_way":
		flags["rm_oath_middle"] = true
	elif prologue_oath == "show_force":
		flags["rm_oath_force"] = true
	flags["rm_l2_a"] = l2_choice == "A"
	flags["rm_l4_official"] = l4_reply == "official"
	flags["rm_l5_a"] = l5_choice == "A"
	flags["rm_h2_b"] = h2_choice == "B"
	flags["rm_h4_seal"] = h4_choice == "seal"
	flags["rm_h5_official"] = h5_reply == "official"
	flags["rm_c2_a"] = c2_choice == "A"
	flags["rm_c4_post"] = c4_choice == "post"
	flags["rm_c5_swallow"] = c5_choice == "swallow"
	flags["rm_dark_iron"] = ch7_route == "iron"
	flags["rm_dark_opera"] = ch7_route == "opera"
	flags["rm_patch_l"] = patch_l
	flags["rm_patch_h"] = patch_h
	flags["rm_patch_c"] = patch_c
	flags["rm_patch_c_confess"] = patch_c_confess
	if promise_target == "L":
		flags["rm_promise_l"] = true
	elif promise_target == "H":
		flags["rm_promise_h"] = true
	elif promise_target == "C":
		flags["rm_promise_c"] = true
	var c_stance := _sanitize_stance(sword_heart_stance)
	if not c_stance.is_empty():
		flags["jianxin_choice_shield"] = (c_stance == "protect_folk")
		flags["jianxin_choice_blade"] = (c_stance == "break_hypocrisy")
		flags["jianxin_choice_balance"] = (c_stance == "middle_way")
	return flags


static func from_flags(flags: Dictionary) -> RefCounted:
	## Reconstruct romance state from EngineSession/Story flags, with legacy save fallback.
	var st: Variant = new()
	if not (flags is Dictionary) or flags.is_empty():
		st.evaluate()
		return st

	var st_active := bool(flags.get("rm_active", false))
	st.active = st_active
	st.ch7_committed = bool(flags.get("rm_ch7_committed", false))
	st.three_eve_done = bool(flags.get("rm_three_eve_done", false))

	# Origin + breakout (direct rm flags or infer from legacy talent_* flags)
	if bool(flags.get("rm_origin_escort", false)):
		st.origin = "escort"
	elif bool(flags.get("rm_origin_scribe", false)):
		st.origin = "scribe"
	elif bool(flags.get("rm_origin_herb", false)):
		st.origin = "herb"
	else:
		st.origin = "tea"

	if bool(flags.get("rm_break_evade", false)):
		st.breakout = "evade"
	elif bool(flags.get("rm_break_wit", false)):
		st.breakout = "wit"
	else:
		st.breakout = "block"

	var has_rm_origin := (
		bool(flags.get("rm_origin_escort", false))
		or bool(flags.get("rm_origin_scribe", false))
		or bool(flags.get("rm_origin_herb", false))
		or bool(flags.get("rm_break_evade", false))
		or bool(flags.get("rm_break_wit", false))
		or st_active
	)
	if not has_rm_origin:
		var inferred := _infer_origin_breakout_from_talents(flags)
		st.origin = str(inferred["origin"])
		st.breakout = str(inferred["breakout"])

	# Prologue oath (strictly separated from Ch7 sword_heart_stance when rm_active or rm_oath_* is present)
	var has_rm_oath := (
		bool(flags.get("rm_oath_force", false))
		or bool(flags.get("rm_oath_hypocrisy", false))
		or bool(flags.get("rm_oath_middle", false))
	)
	if bool(flags.get("rm_oath_force", false)):
		st.prologue_oath = "show_force"
	elif bool(flags.get("rm_oath_hypocrisy", false)):
		st.prologue_oath = "break_hypocrisy"
	elif bool(flags.get("rm_oath_middle", false)):
		st.prologue_oath = "middle_way"
	elif st_active:
		st.prologue_oath = "protect_folk"
	else:
		var leg_stance := str(flags.get("sword_heart_stance", ""))
		if leg_stance == "break_hypocrisy" or bool(flags.get("jianxin_choice_blade", false)):
			st.prologue_oath = "break_hypocrisy"
		elif leg_stance == "middle_way" or bool(flags.get("jianxin_choice_balance", false)):
			st.prologue_oath = "middle_way"
		elif leg_stance == "show_force":
			st.prologue_oath = "show_force"
		else:
			st.prologue_oath = "protect_folk"

	# Ch7 sword_heart_stance (independent from Ch0 prologue_oath)
	var raw_stance := str(flags.get("sword_heart_stance", ""))
	if not _sanitize_stance(raw_stance).is_empty():
		st.sword_heart_stance = _sanitize_stance(raw_stance)
	elif bool(flags.get("jianxin_choice_blade", false)):
		st.sword_heart_stance = "break_hypocrisy"
	elif bool(flags.get("jianxin_choice_balance", false)):
		st.sword_heart_stance = "middle_way"
	elif bool(flags.get("jianxin_choice_shield", false)):
		st.sword_heart_stance = "protect_folk"
	else:
		st.sword_heart_stance = ""
	if has_rm_oath and st.prologue_oath == "protect_folk":
		st.prologue_oath = "protect_folk"

	st.l2_choice = "A" if bool(flags.get("rm_l2_a", false)) else "B"
	st.l4_reply = "official" if bool(flags.get("rm_l4_official", false)) else "private"
	st.l5_choice = "A" if bool(flags.get("rm_l5_a", false)) else "B"
	st.h2_choice = "B" if bool(flags.get("rm_h2_b", false)) else "A"
	st.h4_choice = "seal" if bool(flags.get("rm_h4_seal", false)) else "release"
	st.h5_reply = "official" if bool(flags.get("rm_h5_official", false)) else "private"
	st.c2_choice = "A" if bool(flags.get("rm_c2_a", false)) else "B"
	st.c4_choice = "post" if bool(flags.get("rm_c4_post", false)) else "mask"
	st.c5_choice = "swallow" if bool(flags.get("rm_c5_swallow", false)) else "share"

	if bool(flags.get("rm_dark_iron", false)):
		st.ch7_route = "iron"
	elif bool(flags.get("rm_dark_opera", false)):
		st.ch7_route = "opera"
	else:
		st.ch7_route = "righteous"

	st.patch_l = bool(flags.get("rm_patch_l", false))
	st.patch_h = bool(flags.get("rm_patch_h", false))
	st.patch_c = bool(flags.get("rm_patch_c", false))
	st.patch_c_confess = bool(flags.get("rm_patch_c_confess", false))

	if bool(flags.get("rm_promise_l", false)):
		st.promise_choice = "L"
	elif bool(flags.get("rm_promise_h", false)):
		st.promise_choice = "H"
	elif bool(flags.get("rm_promise_c", false)):
		st.promise_choice = "C"
	else:
		st.promise_choice = "none"

	st.evaluate()
	return st


static func has_explicit_romance_state(state: Dictionary) -> bool:
	## True when the state uses the 10-chapter romance/dark-route state machine
	## rather than bare legacy Ch1-Ch3 mock test dictionaries.
	if state.get("romance") is Dictionary:
		return true
	var flags: Dictionary = state.get("flags", {}) as Dictionary
	for k: String in [
		"rm_active",
		"rm_ch7_committed",
		"rm_dark_iron",
		"rm_dark_opera",
		"rm_promise_l",
		"rm_promise_h",
		"rm_promise_c",
	]:
		if bool(flags.get(k, false)):
			return true
	return false


static func evaluate_choices(raw_choices: Dictionary) -> Dictionary:
	var st: Variant = new(raw_choices)
	return st.evaluate()


static func _infer_origin_breakout_from_talents(flags: Dictionary) -> Dictionary:
	if bool(flags.get("talent_boji", false)):
		return {"origin": "escort", "breakout": "block"}
	if bool(flags.get("talent_qinggong", false)):
		return {"origin": "herb", "breakout": "evade"}
	if bool(flags.get("talent_qiaoshou", false)):
		return {"origin": "tea", "breakout": "evade"}
	if bool(flags.get("talent_wuxue", false)):
		return {"origin": "scribe", "breakout": "wit"}
	if bool(flags.get("talent_fengliu", false)):
		return {"origin": "tea", "breakout": "wit"}
	return {"origin": "tea", "breakout": "block"}


static func _sanitize_origin(v: String) -> String:
	return v if ORIGINS.has(v) else "tea"


static func _sanitize_breakout(v: String) -> String:
	return v if BREAKOUTS.has(v) else "block"


static func _sanitize_oath(v: String) -> String:
	return v if OATHS.has(v) else "protect_folk"


static func _sanitize_ch7_route(v: String) -> String:
	if v == "iron" or v == "opera":
		return v
	return "righteous"


static func _sanitize_promise(v: String) -> String:
	if v == "L" or v == "H" or v == "C":
		return v
	return "none"


static func _sanitize_stance(v: String) -> String:
	if v in STANCES:
		return v
	return ""


static func _mixed_unhealed_note(chosen: String, h_post: Dictionary) -> String:
	var names: Array[String] = []
	for hk: String in ["L", "H", "C"]:
		if hk != chosen and str(h_post.get(hk, "none")) == "unhealed":
			names.append(str(HEROINE_NAMES[hk]))
	if names.is_empty():
		return ""
	return "（混合尾声：%s因伤未愈保持十步外敬礼距离，互不抵消）" % "、".join(names)
