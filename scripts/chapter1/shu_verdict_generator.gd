extends RefCounted
class_name ShuVerdictGenerator

## 《江湖判词》确定性零幻觉生成器：
## 严格仅依据 ShuRomanceState、ShuPersonaState 与 ShuChronicleLedger 实际已发生记录生成 13 项总结，
## 绝不编造未经历的剧情或未救助的人物；终幕固定收束：「这是江砚秋的一生。\n也是你吗？」。

const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const RomanceStateCls := preload("res://scripts/chapter1/shu_romance_state.gd")
const PersonaStateCls := preload("res://scripts/chapter1/shu_persona_state.gd")

const CLOSING_INSCRIPTION := "这是江砚秋的一生。\n也是你吗？"


static func _entries_of(chronicle: RefCounted) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if chronicle == null:
		return out
	var raw: Variant = chronicle.get("entries")
	if raw is Array:
		for item: Variant in (raw as Array):
			if item is Dictionary:
				out.append((item as Dictionary).duplicate(true))
	return out


static func _has_chronicle(entries: Array[Dictionary], eid: String) -> bool:
	for e: Dictionary in entries:
		if str(e.get("event_id", "")) == eid:
			return true
	return false


static func _phase_axis_code(phase_dict: Dictionary) -> String:
	if phase_dict.is_empty():
		return "未定"
	var axes: Dictionary = phase_dict.get("axes", {}) as Dictionary
	var counts: Dictionary = phase_dict.get("counts", {}) as Dictionary
	var code := ""
	for ak: String in ["EI", "SN", "TF", "JP"]:
		var sc := int(axes.get(ak, 0))
		var oc := int(counts.get(ak, 0))
		if oc <= 0 or sc == 0:
			code += "·"
		else:
			code += ak.substr(0, 1) if sc > 0 else ak.substr(1, 1)
	var clean_cnt := 4 - code.count("·")
	if clean_cnt == 0:
		return "初态未明"
	return "%s（%d 节点）" % [code, int(phase_dict.get("obs_count", 0))]


static func _build_persona_section(persona: RefCounted) -> Dictionary:
	var p_obj: RefCounted = persona
	if p_obj == null:
		p_obj = PersonaStateCls.new()
	var eval_p: Dictionary = p_obj.call("evaluate") as Dictionary
	var ph: Dictionary = eval_p.get("phases", {}) as Dictionary
	var p1_snap := _phase_axis_code(ph.get("p1", {}) as Dictionary)
	var p2_snap := _phase_axis_code(ph.get("p2", {}) as Dictionary)
	var p3_snap := _phase_axis_code(ph.get("p3", {}) as Dictionary)
	var code := str(eval_p.get("code", "XXXX"))
	var title := str(eval_p.get("title", "初入江湖客"))
	var axes_d: Dictionary = eval_p.get("axes", {}) as Dictionary
	var dim_parts: Array[String] = []
	var dim_names := {
		"EI": ["E 群行聚义", "I 独行沉潜"],
		"SN": ["S 察物实证", "N 悟势洞察"],
		"TF": ["T 逻辑权衡", "F 情理体察"],
		"JP": ["J 守章定策", "P 临机应变"],
	}
	for ak: String in ["EI", "SN", "TF", "JP"]:
		var ad: Dictionary = axes_d.get(ak, {}) as Dictionary
		var conf := str(ad.get("confidence", "undetermined"))
		var sc := int(ad.get("score", 0))
		var pair: Array = dim_names[ak]
		var desc := "证据不足"
		if conf == "mixed":
			desc = "刚柔兼顾（混合平衡）"
		elif conf == "clear" or conf == "mild":
			desc = pair[0] if sc > 0 else pair[1]
		dim_parts.append("%s：%s（累计%d）" % [ak, desc, int(ad.get("obs_count", 0))])
	return {
		"code": code,
		"title": title,
		"observed_count": int(eval_p.get("observed_count", 0)),
		"is_mixed": bool(eval_p.get("is_mixed", false)),
		"is_undetermined": bool(eval_p.get("is_undetermined", true)),
		"phase_arc": "初入蜀山（Ch0–3）：%s → 行走江湖（Ch4–6）：%s → 剑心归真（Ch7–9）：%s" % [p1_snap, p2_snap, p3_snap],
		"p1": p1_snap,
		"p2": p2_snap,
		"p3": p3_snap,
		"mbti_note": "江湖心性注脚（仅录本局行迹，不测人心）：[%s] · %s" % [code, " ｜ ".join(dim_parts)],
	}


static func generate(state: Dictionary, persona: RefCounted = null, chronicle: RefCounted = null) -> Dictionary:
	var flags: Dictionary = (state.get("flags", {}) as Dictionary) if state.get("flags") is Dictionary else {}
	var entries := _entries_of(chronicle)
	var rs: RefCounted = RomanceStateCls.from_flags(flags)
	var ev: Dictionary = rs.call("evaluate") as Dictionary

	var orig_id := str(ev.get("origin", "tea"))
	var orig_meta: Dictionary = RomanceStateCls.ORIGINS.get(orig_id, RomanceStateCls.ORIGINS["tea"]) as Dictionary
	var orig_label := str(orig_meta.get("label", "山脚茶坊跑堂"))
	var orig_relic := str(orig_meta.get("relic", "旧粗瓷茶盏"))
	var eff_route := str(ev.get("effective_route", "righteous"))
	var p_target := str(ev.get("promise_target", "none"))

	var relic_fate := "仍贴身收在行囊旧布袋里"
	if eff_route == "righteous" and p_target in ["L", "H", "C"]:
		relic_fate = "已于天衡山脚【承诺场】亲手交予%s保管" % str(RomanceStateCls.HEROINE_NAMES.get(p_target, "挚爱"))
	elif eff_route in ["iron", "opera"]:
		relic_fate = "风雪独行间始终未曾交出，仍独自带在身边"
	var sec_origin := {
		"id": orig_id,
		"label": orig_label,
		"relic": orig_relic,
		"text": "%s出身，伴身青石旧物为「%s」（%s）。" % [orig_label, orig_relic, relic_fate],
	}

	# 2. Martial journey
	var tmeta := BuildSystem.active_talent_meta(flags)
	var tname := str(tmeta.get("name", "未定命格"))
	var sword_base := "守正分寸"
	if bool(flags.get("ch1_sword_heavy", false)):
		sword_base = "沉劲护阵"
	elif bool(flags.get("ch1_sword_arts", false)):
		sword_base = "游侠灵变"
	var arts: Array[String] = []
	if bool(flags.get("ch2_chengdu_won", false)) or _has_chronicle(entries, "ev_ch4_lu_reversal"):
		arts.append("《断水斩浪刀》")
	if bool(flags.get("ch2_hangzhou_won", false)) or _has_chronicle(entries, "ev_ch5_lamp_deduction"):
		arts.append("《墨竹点穴扇》")
	if bool(flags.get("ch8_north_pass_settled", false)) and eff_route == "righteous":
		arts.append("《天心剑谱》（公抄传世）")
	var arts_str := "、".join(arts) if not arts.is_empty() else "青松入门剑基"
	var sec_martial := "初以「%s」入蜀山门墙，禀赋显为【%s】；历练所得包括：%s。" % [sword_base, tname, arts_str]
	if eff_route == "iron":
		sec_martial += " 后期以天衡令强令独剑镇关，终将青松剑鞘震断。"
	elif eff_route == "opera":
		sec_martial += " 后期合演双面红丝奇袭，却终因焚契丢了辨明人心的分寸。"

	# 3. Sword Heart Stance comparison
	var oath_id := str(ev.get("prologue_oath", "protect_folk"))
	var oath_lbl := str((RomanceStateCls.OATHS.get(oath_id, {}) as Dictionary).get("label", "护人"))
	var stance_id := str(ev.get("sword_heart_stance", ""))
	var stance_lbl := str(RomanceStateCls.STANCE_LABELS.get(stance_id, "未赴天衡"))
	var stance_tag := "尚在途程"
	if eff_route == "iron":
		stance_lbl = "孤锋镇世 · 夺天衡令"
		stance_tag = "剑心蒙尘"
	elif eff_route == "opera":
		stance_lbl = "双面焚戏 · 接白瓷面"
		stance_tag = "剑心蒙尘"
	elif not stance_id.is_empty():
		stance_tag = "一以贯之" if bool(ev.get("oath_matches_stance", false)) else "历劫蜕变"
	var sec_sword_heart := {
		"prologue_oath": oath_lbl,
		"sword_heart_stance": stance_lbl,
		"relation": stance_tag,
		"text": "Ch0 茶寮初心【%s】 → Ch7 天衡归宿【%s】（%s · 蒙尘累计 %d）。" % [oath_lbl, stance_lbl, stance_tag, int(ev.get("shadow_heart", 0))],
	}

	# 4. Persona
	var sec_persona := _build_persona_section(persona)

	# 5. Key decisions (provenance-first)
	var sec_decisions: Array[String] = []
	for e: Dictionary in entries:
		var ch_n := int(e.get("chapter", 0))
		var tag := str(e.get("tag", "行迹"))
		var summ := str(e.get("summary", ""))
		if not summ.is_empty() and sec_decisions.size() < 6:
			sec_decisions.append("Ch%d【%s】%s" % [ch_n, tag, summ])
	if sec_decisions.is_empty():
		sec_decisions.append("茶寮雨夜：以「%s」与「%s」立定初心。" % [orig_label, oath_lbl])

	# 6. Companions
	var sec_companions := ""
	if eff_route == "iron":
		sec_companions = "沈听岚护老卒断鞘收正印退守蜀山；祝红缨横枪分道拆散商栈；林楚汐藏卷远走荒村；周师傅得救却闭口不言，冯六被押大牢；萧止戈退为无名守卒，莫笑生戏折沉入地下。"
	elif eff_route == "opera":
		sec_companions = "沈听岚握掌门正印急调江南川西分坛移人；祝红缨烧车堵口守住米道；林楚汐拾半页焦契撑伞独行；唐小棠顾云舟各护乡邻；唯有莫笑生坐上雪夜屋檐递过半坛未接的酒。"
	else:
		sec_companions = "叶知闲卸任背草鞋沿村还证认错；沈听岚留双痕剑鞘掌蜀山立新钟规；祝红缨重亮九灯醉仙居；林楚汐孤山开办听雨义塾；唐小棠巡诊边村、顾云舟留白补图；周师傅春后随冯六沿河补完最后近桥；萧止戈刻石北碑、莫笑生青城雪下卸面说书。"

	# 7. Romance
	var end_info: Dictionary = ev.get("ending", {}) as Dictionary
	var sec_romance := {
		"promise_target": p_target,
		"ending_title": str(end_info.get("short_title", "《五侠守关 · 独行远道》")),
		"text": "%s：%s" % [str(end_info.get("short_title", "")), str(end_info.get("body", ""))],
	}

	# 8. Saved people (ZERO-HALLUCINATION PROVENANCE)
	var saved: Array[String] = []
	if _has_chronicle(entries, "ev_ch0_skirmish_won") or bool(flags.get("ch0_skirmish_done", false)) or bool(flags.get("ch0_completed", false)):
		saved.append("青石镇老木匠周师傅")
	if _has_chronicle(entries, "ev_ch4_h4_release") or ((bool(flags.get("ch2_chengdu_won", false)) or bool(flags.get("journey_chengdu_cleared", false))) and not bool(flags.get("rm_h4_seal", false))):
		saved.append("川西七家医馆候药百姓")
	if _has_chronicle(entries, "ev_ch4_xiaotang_clinic") or bool(flags.get("ch4_xiaotang_clinic_done", false)):
		saved.append("锦官夜市染瘴脚夫（与唐小棠协力救治）")
	if _has_chronicle(entries, "ev_ch5_c4_shield") or ((bool(flags.get("ch2_hangzhou_won", false)) or bool(flags.get("journey_hangzhou_cleared", false))) and not bool(flags.get("rm_c4_post", false))):
		saved.append("临安柳巷陈裁缝")
		saved.append("竹篱井孤独阿婆（火前护离）")
	if _has_chronicle(entries, "ev_ch8_pull_wedges") or bool(flags.get("ch3_north_pass_won", false)):
		if eff_route == "righteous":
			saved.append("西便门引路人冯六")
			saved.append("雁门守卒、水闸工匠与开闸百姓")
			saved.append("北关弃械降卒")
		elif eff_route == "opera":
			saved.append("沈听岚正印飞鸽转移之江南川西百姓")
		elif eff_route == "iron":
			saved.append("雁门北关城内民夫（以重兵强抢保城）")

	# 9. Harms caused (ZERO-HALLUCINATION — no fake guilt if spotless!)
	var harms: Array[String] = []
	if oath_id == "show_force":
		harms.append("第零章雨夜因「拳头重才算规矩」动念，令沈听岚初次忧心收手分寸（+10 蒙尘）。")
	if _has_chronicle(entries, "ev_ch4_h4_seal") or bool(flags.get("rm_h4_seal", false)):
		harms.append("第四章强封万里桥码头，拖坏整船川西鲜药材，害祝红缨商栈担责（+25 蒙尘）。")
	if _has_chronicle(entries, "ev_ch5_c4_expose") or bool(flags.get("rm_c4_post", false)):
		harms.append("第五章原页照贴《天衡暗账》，致使竹篱井阿婆葬身火海、陈裁缝断臂（+25 蒙尘）。")
	if _has_chronicle(entries, "ev_ch6_c5_miasma") or bool(flags.get("rm_c5_swallow", false)):
		harms.append("第六章古坛独吞三道剑煞震回清澜剑，在林楚汐心上留下一道寒痕（+30 蒙尘）。")
	if _has_chronicle(entries, "ev_ch6_l5_grab_scroll") or bool(flags.get("rm_l5_a", false)):
		harms.append("第六章古坛雨夜坚持替沈听岚代念师父自陈，伤及她作为蜀山大弟子的担当。")
	if eff_route == "iron":
		harms.append("第七至九章夺天衡令杀尽雁门降卒、押冯六入狱、挥剑震断青松剑鞘，终令山脚禁授匠术、茶客见你噤声。")
	elif eff_route == "opera":
		harms.append("第七至九章揭面掀台并弃守匠队侧翼，逼祝红缨烧车堵口，一把火连官府退田还民契一同烧成灰烬。")
	var no_harm := harms.is_empty()
	var sec_harms := {
		"no_harm_record": no_harm,
		"items": harms,
		"summary": (
			"这一路你守住了手里的剑，也守住了身边人的决定，未曾拿「为你好」或快意私仇伤过故交与无辜百姓。"
			if no_harm
			else "\n".join(harms)
		),
	}

	# 10. Deepest regret
	var regret := "二十年迟来的旧账与春审名册末页烧失的七户孤儿本名——即便胜了雁门，那七行空白仍需一春一春慢慢寻访。"
	if eff_route == "iron":
		regret = "护住了天下，却把并肩挡雨的故人一个不剩推到门外，茶凉凝垢仍无人敢坐到你对面。"
	elif eff_route == "opera":
		regret = "终于砸烂虚伪体面，却看清坏人换了一副自己曾戴上的白瓷笑面，连莫笑生递来的酒都再难举杯。"
	elif str(ev.get("harm_state", {}).get("L", "")) == "unhealed" or str(ev.get("harm_state", {}).get("H", "")) == "unhealed" or str(ev.get("harm_state", {}).get("C", "")) == "unhealed":
		regret = "有些裂缝没在天衡风雪前弯下腰来亲口弥补，战后只能在十步之外拱手作别。"

	# 11. Highlights (from actual chronicle entries)
	var highlights: Array[String] = []
	var hl_priority := [
		"ev_ch8_pull_wedges",
		"ev_ch7_summit_witness",
		"ev_ch6_sluice_model",
		"ev_ch5_lamp_deduction",
		"ev_ch4_lu_reversal",
		"ev_ch0_skirmish_won",
	]
	for hid: String in hl_priority:
		for e: Dictionary in entries:
			if str(e.get("event_id", "")) == hid and highlights.size() < 2:
				highlights.append("【%s】%s" % [str(e.get("tag", "")), str(e.get("summary", ""))])
	if _has_chronicle(entries, "ev_ch2_workshop_duel_won") or bool(flags.get("ch2_workshop_duel_won", false)):
		highlights.append("第二章 · 夜探青石封坊当街拔剑退敌，亲手护回周师傅半筐老梨木凿。")
	if (_has_chronicle(entries, "ev_ch4_h2_nine_lamps") or bool(flags.get("ch4_h2_nine_lamps_done", false))) and not bool(flags.get("rm_h2_b", false)):
		highlights.append("第四章 · 醉仙居核清三文账并共点银杏夜巷九盏长明灯，记住江湖烟火本色。")
	if _has_chronicle(entries, "ev_ch4_xiaotang_clinic") or bool(flags.get("ch4_xiaotang_clinic_done", false)):
		highlights.append("第四章 · 与唐小棠于锦官夜市烟火中稳脉救疫，安抚满街脚夫。")
	if _has_chronicle(entries, "ev_ch5_yunzhou_map") or bool(flags.get("ch5_yunzhou_map_done", false)):
		highlights.append("第五章 · 随顾云舟于西湖烟雨中实勘留白山图，揭破官军接防空壳。")
	if _has_chronicle(entries, "ev_ch3_fengliu_knife") or bool(flags.get("ch3_fengliu_knife_found", false)):
		highlights.append("第三章 · 镇口茶棚识出周师傅旧木刻刀与缺耳身影，早早埋下雁门回头伏笔。")
	if _has_chronicle(entries, "ev_ch6_s3_old_fire") or bool(flags.get("ch6_s3_old_fire_seen", false)):
		highlights.append("第六章 · 于苍玄暗廊旁听萧止戈与莫笑生清规旧火私谈，洞悉二人执念同源。")
	if highlights.is_empty():
		highlights.append("尚未录得重大节点战绩，行迹仍在青石山道展开。")

	# 11.5 Sword Imprints (strictly zero-hallucination from authentic battle-beat chronicle facts)
	var sword_imprints := _build_sword_imprints(entries)

	# 12. Final ending
	var sec_final_ending := {
		"id": str(end_info.get("id", "ending_north_pass_guardians")),
		"title": str(end_info.get("title", "《剑心归真 · 山门新钟》")),
		"badge": str(end_info.get("badge", "正线归真")),
		"others": str(end_info.get("others", "")),
	}

	# 13. Personalized Verdict Poem (4-part synthesis + authentic combat signature when recorded)
	var p_title := str(sec_persona["title"])
	var route_tail := (
		"独坐补瓦茶寮，满座噤声无语；纵保疆土周全，身畔已无一盏热茶。"
		if eff_route == "iron"
		else (
			"雪檐笑声卡喉，半坛烧酒未接；旧枷虽碎火中，新恶却又借面再生。"
			if eff_route == "opera"
			else (
				"战罢一文归茶，双痕长留青松鞘；多年溪桥暖茶前，终可放心让后来少年自行拔楔护桥。"
			)
		)
	)
	var imprint_line := ""
	if bool(sword_imprints.get("has_imprints", false)):
		imprint_line = "此世成名剑风：【%s】（实录 %d 战关键拍）；" % [
			str(sword_imprints.get("style_title", "")),
			int((sword_imprints.get("stamps", []) as Array).size()),
		]
	var sec_poem := "%s行迹渐明（%s）；%s自茶寮【%s】起念，历蜀道烟火而至于天衡【%s】；归宿落在%s；%s" % [
		p_title,
		str(sec_persona["phase_arc"]),
		imprint_line,
		oath_lbl.split("（")[0],
		stance_lbl,
		str(end_info.get("short_title", "同行江湖")),
		route_tail,
	]

	return {
		"origin": sec_origin,
		"martial_journey": sec_martial,
		"sword_heart": sec_sword_heart,
		"persona": sec_persona,
		"key_decisions": sec_decisions,
		"companions": sec_companions,
		"romance": sec_romance,
		"saved_people": saved,
		"harms_caused": sec_harms,
		"deepest_regret": regret,
		"highlights": highlights,
		"sword_imprints": sword_imprints,
		"final_ending": sec_final_ending,
		"verdict_poem": sec_poem,
		"closing_inscription": CLOSING_INSCRIPTION,
		"theme_tone": "cold_ink" if eff_route in ["iron", "opera"] else "warm_gold",
	}


static func _build_sword_imprints(entries: Array[Dictionary]) -> Dictionary:
	const DUEL_WITNESS_DEFS := [
		["ev_courtyard_mentor", "松院试锋"],
		["ev_wentian_witness", "问天剑坛"],
		["ev_chengdu_arena_witness", "锦官夜战"],
		["ev_hangzhou_pavilion_witness", "西湖听剑"],
		["ev_cangxuan_altar_witness", "苍玄古坛"],
		["ev_tianheng_summit_witness", "天衡绝顶"],
		["ev_north_pass_witness", "雁门北关"],
	]
	const KIND_LABELS := {
		"stone_break": "借物断招",
		"stone": "借物破罡",
		"gate": "破栅借势",
		"friendly_fire": "借刀反制",
		"guarded": "并肩接锋",
		"together": "并肩合击",
		"guard": "护翼守阵",
		"dodged": "让锋落空",
		"dodge": "慢半步避招",
		"break": "迎锋截势",
		"flank": "绕背夹击",
		"hit": "正面硬撼",
	}
	var buckets := {"mechanism": 0, "guard": 0, "dodge": 0, "direct": 0}
	var stamps: Array[String] = []
	for ddef: Array in DUEL_WITNESS_DEFS:
		var ev_id := str(ddef[0])
		var duel_lbl := str(ddef[1])
		for e: Dictionary in entries:
			if str(e.get("event_id", "")) != ev_id:
				continue
			var args: Dictionary = e.get("args", {}) as Dictionary
			var beat := int(args.get("beat", 0))
			if beat <= 0:
				continue
			var kind := str(args.get("kind", "hit"))
			var k_lbl := str(KIND_LABELS.get(kind, "正面交锋"))
			if kind in ["stone_break", "stone", "gate", "friendly_fire"]:
				buckets["mechanism"] = int(buckets["mechanism"]) + 1
			elif kind in ["guarded", "together", "guard"]:
				buckets["guard"] = int(buckets["guard"]) + 1
			elif kind in ["dodged", "dodge"]:
				buckets["dodge"] = int(buckets["dodge"]) + 1
			else:
				buckets["direct"] = int(buckets["direct"]) + 1
			stamps.append("【%s】第 %d 拍 · %s" % [duel_lbl, beat, k_lbl])
			break
	if stamps.is_empty():
		return {
			"has_imprints": false,
			"style_title": "青锋留白",
			"summary": "本局未录逐拍问剑印记，唯凭手中青锋走过山水。",
			"stamps": [],
			"counts": buckets,
		}
	var style_title := "迎锋截势·快剑断浪"
	var best_val := int(buckets["direct"])
	if int(buckets["mechanism"]) >= best_val and int(buckets["mechanism"]) > 0:
		style_title = "借物破局·机巧入剑"
		best_val = int(buckets["mechanism"])
	if int(buckets["guard"]) > best_val:
		style_title = "并肩护人·同袍共担"
		best_val = int(buckets["guard"])
	if int(buckets["dodge"]) > best_val:
		style_title = "让锋避格·慢半步制敌"
	return {
		"has_imprints": true,
		"style_title": style_title,
		"summary": "成名剑风：【%s】（共录 %d 战关键拍）" % [style_title, stamps.size()],
		"stamps": stamps,
		"counts": buckets,
	}
