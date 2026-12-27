extends "res://scripts/formation_skirmish/wooden_formation_rules.gd"

## Expanded martial-arts combat rules for Pine Courtyard 2v2 real-human skirmishes.
## Features:
##  - Smart Tactical Auto-Combo Rotation (`auto_cycle_forms = true` by default!):
##    Jiang Yanqiu, Shen Tinglan, and both martial rivals automatically weave through
##    diverse distance/context-aware sword & weapon techniques on EVERY beat instead of
##    repeating a single attack!
##  - Live player override: clicking any move pill mid-battle queues that exact move next
##    (or locks onto a single move if `auto_cycle_forms` is toggled off).

signal unit_charging_started(unit_index: int, skill_label: String)
signal unit_charge_broken(unit_index: int)

var companion_forms: Array[Dictionary] = []
var chosen_companion := "tinglan_frost_blossom"
var auto_cycle_forms := true
var _forced_next_jiang := ""
var _forced_next_companion := ""
var _forced_next_enemy: Dictionary = {}
var _enemy_arsenals: Dictionary = {}


func apply_companion_roster(comp_id: String) -> void:
	companion_forms.clear()
	match comp_id:
		"xiaotang":
			companion_forms = [
				{"id": "xiaotang_strike", "label": "银针渡穴", "effect": "strike", "range": 2, "damage": 4, "cooldown": 0, "description": "二格银针破风牵制。"},
				{"id": "xiaotang_needle_pierce", "label": "飞针辨脉", "effect": "pierce", "range": 3, "damage": 5, "cooldown": 1, "description": "三格飞针穿刺，远距克制弓手与火器。"},
				{"id": "xiaotang_herb_mend", "label": "青囊回春", "effect": "heal", "range": 2, "damage": 3, "heal_amount": 5, "heal_ally": true, "cooldown": 2, "description": "以百草灵药同时滋养己方最伤侠客 +5 气血。"},
				{"id": "xiaotang_mist_blossom", "label": "百草雾阵", "effect": "frost_blossom", "range": 3, "damage": 4, "aoe_all": true, "cooldown": 3, "description": "挥洒青囊药雾笼罩全场敌手。"},
			]
			chosen_companion = "xiaotang_herb_mend"
		"yunzhou":
			companion_forms = [
				{"id": "yunzhou_strike", "label": "判笔点穴", "effect": "strike", "range": 2, "damage": 4, "cooldown": 0, "description": "二格铁划银钩点穴制敌。"},
				{"id": "yunzhou_brush_pierce", "label": "竹简破势", "effect": "pierce", "range": 2, "damage": 5, "break_guard": true, "cooldown": 1, "description": "识破破绽直线点穴，兼可打断敌方蓄势。"},
				{"id": "yunzhou_shatter_push", "label": "推演生门", "effect": "push", "range": 1, "damage": 5, "push_distance": 1, "break_guard": true, "cooldown": 2, "description": "震退敌手并破除护势与蓄势。"},
				{"id": "yunzhou_ink_array", "label": "墨阵封门", "effect": "thunder_fall", "range": 3, "damage": 6, "break_guard": true, "cooldown": 3, "description": "三格玄机墨阵压落破招！"},
			]
			chosen_companion = "yunzhou_brush_pierce"
		"chuxi":
			companion_forms = [
				{"id": "chuxi_fan_fuhe", "label": "拂荷", "effect": "push", "range": 1, "damage": 4, "push_distance": 1, "cooldown": 0, "description": "【拂荷】展扇轻挥，以柔和风劲击退身前之敌，恢复 25 点真气。"},
				{"id": "chuxi_fan_qinglian", "label": "清涟叠浪", "effect": "sweep", "range": 1, "damage": 5, "push_distance": 1, "cooldown": 1, "description": "【清涟叠浪】扬扇卷起西湖清风，对前方扇形范围造成伤害并附加 1 格震退。"},
				{"id": "chuxi_umb_qinglan", "label": "听雨擎澜", "effect": "uppercut", "range": 2, "damage": 5, "break_guard": true, "cooldown": 1, "description": "【听雨擎澜】撑伞上挑掀起水墨清澜，打击直线目标并打断其蓄势意图。"},
				{"id": "chuxi_umb_yanyu", "label": "烟雨归荷", "effect": "heal", "range": 2, "damage": 4, "heal_amount": 4, "heal_ally": true, "cooldown": 2, "description": "【烟雨归荷】跃空旋伞引动烟雨莲阵，震伤周身敌军并赋予自身与邻格友方护盾。"},
			]
			chosen_companion = "chuxi_umb_yanyu"
		"hongying":
			companion_forms = [
				{"id": "hongying_spear_zhanfeng", "label": "双刀·斩风", "effect": "strike", "range": 1, "damage": 4, "cooldown": 0, "description": "【双刀·斩风】疾步掠身平挥双刀，迅捷斩击近身之敌，恢复 25 点真气。"},
				{"id": "hongying_spear_pozhen", "label": "红缨·破阵", "effect": "pierce", "range": 2, "damage": 6, "break_guard": true, "cooldown": 1, "description": "【红缨·破阵】挺枪突刺穿透直线两格敌军，无视部分减伤并附带破防。"},
				{"id": "hongying_blades_zhuofeng", "label": "灼锋上挑", "effect": "uppercut", "range": 1, "damage": 6, "break_guard": true, "cooldown": 1, "description": "【灼锋上挑】贴身跃步自下而上挥出炽烈双刀弧光，打出高额单体破防。"},
				{"id": "hongying_spear_chihuang", "label": "炽凰裂阵", "effect": "finisher_aoe", "range": 2, "damage": 6, "push_distance": 1, "break_guard": true, "aoe_all": true, "cooldown": 2, "description": "【炽凰裂阵】跃空施展枪刀合击，赤焰旋风重创范围内敌军并造成 1 格震退。"},
			]
			chosen_companion = "hongying_spear_pozhen"
		"ally_xiaozhige":
			companion_forms = [
				{"id": "xiao_ally_guard", "label": "止戈横剑", "effect": "guard_strike", "range": 1, "damage": 5, "guard_after": true, "cooldown": 0, "description": "【止戈横剑】无锋重剑沉击稳守，造 5 伤并立重剑护盾。"},
				{"id": "xiao_ally_push", "label": "天衡压锋", "effect": "push", "range": 1, "damage": 6, "push_distance": 1, "break_guard": true, "cooldown": 1, "description": "【天衡压锋】百斤玄铁重剑震退敌军 1 格并破其守势。"},
				{"id": "xiao_ally_seal", "label": "归寂镇阵", "effect": "finisher_aoe", "range": 2, "damage": 6, "break_guard": true, "aoe_all": true, "cooldown": 2, "description": "【归寂镇阵】以止戈剑意震荡全阵，压制群敌。"},
			]
			chosen_companion = "xiao_ally_push"
		"ally_moxiaosheng":
			companion_forms = [
				{"id": "mo_ally_silk", "label": "绯丝牵丝", "effect": "pierce", "range": 2, "damage": 5, "cooldown": 0, "description": "【绯丝牵丝】二格傀儡红丝疾刺点破来锋。"},
				{"id": "mo_ally_break", "label": "赤面断招", "effect": "uppercut", "range": 1, "damage": 6, "break_guard": true, "cooldown": 1, "description": "【赤面断招】青城短刃瞬袭破防，打断蓄势。"},
				{"id": "mo_ally_phantom", "label": "青城幻相", "effect": "finisher_aoe", "range": 2, "damage": 6, "aoe_all": true, "cooldown": 2, "description": "【青城幻相】三面残影齐出，横扫全场敌手。"},
			]
			chosen_companion = "mo_ally_break"
		"ally_situ_qingmo":
			companion_forms = [
				{"id": "situ_ally_ink", "label": "判笔点墨", "effect": "pierce", "range": 2, "damage": 4, "cooldown": 0, "description": "【判笔点墨】二格清墨笔锋点破来势并回气。"},
				{"id": "situ_ally_seal", "label": "藏经封招", "effect": "uppercut", "range": 2, "damage": 5, "break_guard": true, "cooldown": 1, "description": "【藏经封招】墨简横封打断敌方蓄势。"},
				{"id": "situ_ally_scroll", "label": "万卷墨潮", "effect": "finisher_aoe", "range": 2, "damage": 6, "aoe_all": true, "cooldown": 2, "description": "【万卷墨潮】书卷罡风席卷敌阵。"},
			]
			chosen_companion = "situ_ally_seal"
		"ally_canglan_ke":
			companion_forms = [
				{"id": "canglan_ally_wave", "label": "叠浪阔斩", "effect": "strike", "range": 1, "damage": 5, "cooldown": 0, "description": "【叠浪阔斩】阔刀怒涛近身重劈并回气。"},
				{"id": "canglan_ally_push", "label": "惊涛震岸", "effect": "push", "range": 1, "damage": 6, "push_distance": 1, "break_guard": true, "cooldown": 1, "description": "【惊涛震岸】重刀震退 1 格并借湿石加伤。"},
				{"id": "canglan_ally_tide", "label": "三峡怒潮", "effect": "finisher_aoe", "range": 2, "damage": 6, "push_distance": 1, "aoe_all": true, "cooldown": 2, "description": "【三峡怒潮】刀气如浪席卷四周敌手。"},
			]
			chosen_companion = "canglan_ally_push"
		"ally_hua_qianluo":
			companion_forms = [
				{"id": "hua_ally_needle", "label": "金梭飞针", "effect": "pierce", "range": 2, "damage": 4, "cooldown": 0, "description": "【金梭飞针】二格朱丝银针点穴穿刺。"},
				{"id": "hua_ally_weave", "label": "蜀锦缚势", "effect": "uppercut", "range": 2, "damage": 5, "break_guard": true, "cooldown": 1, "description": "【蜀锦缚势】彩丝绞刃破防断蓄。"},
				{"id": "hua_ally_brocade", "label": "天锦穿云", "effect": "finisher_aoe", "range": 2, "damage": 6, "aoe_all": true, "cooldown": 2, "description": "【天锦穿云】百道飞针织成杀阵覆盖敌群。"},
			]
			chosen_companion = "hua_ally_weave"
		"ally_shen_qiushui":
			companion_forms = [
				{"id": "shen_ally_maple", "label": "丹枫轻掠", "effect": "strike", "range": 1, "damage": 5, "cooldown": 0, "description": "【丹枫轻掠】细剑疾掠侧袭并回气。"},
				{"id": "shen_ally_ripples", "label": "花港惊澜", "effect": "guard_strike", "range": 1, "damage": 5, "guard_after": true, "break_guard": true, "cooldown": 1, "description": "【花港惊澜】清波剑势破招并凝护体。"},
				{"id": "shen_ally_autumn", "label": "秋水映枫", "effect": "finisher_aoe", "range": 2, "damage": 6, "aoe_all": true, "cooldown": 2, "description": "【秋水映枫】剑气若落枫飞舞扫荡敌阵。"},
			]
			chosen_companion = "shen_ally_ripples"
		"ally_li_cangya":
			companion_forms = [
				{"id": "li_ally_heavy", "label": "断崖沉劈", "effect": "guard_strike", "range": 1, "damage": 5, "guard_after": true, "cooldown": 0, "description": "【断崖沉劈】古剑重击并固守前阵。"},
				{"id": "li_ally_shatter", "label": "剑冢碎甲", "effect": "push", "range": 1, "damage": 6, "push_distance": 1, "break_guard": true, "cooldown": 1, "description": "【剑冢碎甲】碎盾破蓄并震退敌人。"},
				{"id": "li_ally_roar", "label": "万剑齐鸣", "effect": "finisher_aoe", "range": 2, "damage": 7, "break_guard": true, "aoe_all": true, "cooldown": 2, "description": "【万剑齐鸣】剑冢古意全阵横扫。"},
			]
			chosen_companion = "li_ally_shatter"
		_:
			companion_forms = [
				{"id": "tinglan_strike", "label": "青锋直刺", "effect": "strike", "range": 1, "damage": 4, "cooldown": 0, "description": "踏格凝霜弓步平刺。"},
				{"id": "tinglan_guard_counter", "label": "听岚护剑", "effect": "guard_strike", "range": 1, "damage": 4, "guard_after": true, "cooldown": 1, "description": "刺挑退守并凝霜护身。"},
				{"id": "tinglan_interrupt", "label": "截风点穴", "effect": "uppercut", "range": 1, "damage": 5, "break_guard": true, "cooldown": 1, "description": "无视守势并打断敌方蓄势。"},
				{"id": "tinglan_flurry", "label": "流云连携", "effect": "flurry", "range": 1, "damage": 3, "followup_damage": 2, "cooldown": 1, "description": "前刺接跃背双击。"},
				{"id": "tinglan_mend", "label": "回春拂袖", "effect": "heal", "range": 1, "damage": 3, "heal_amount": 3, "heal_ally": true, "cooldown": 2, "description": "灵泉滋养友方 +3 气血。"},
				{"id": "tinglan_frost_blossom", "label": "寒江映雪剑", "effect": "frost_blossom", "range": 3, "damage": 5, "aoe_all": true, "cooldown": 3, "description": "三格寒魄飞剑压阵。"},
			]
			chosen_companion = "tinglan_frost_blossom"
	if units.size() > 1 and int(units[1].get("team", 1)) == 0:
		var ids: Array[String] = []
		for cf: Dictionary in companion_forms:
			ids.append(str(cf.get("id", "")))
		units[1]["skills"] = ids


func configure(definition: Dictionary) -> Dictionary:
	var prepared := super.configure(definition)
	if not prepared.ok:
		return prepared

	companion_forms.clear()
	_enemy_arsenals.clear()
	var comp_list: Array = definition.get("companion_skills", [])
	var tinglan_allowed: Array = []
	if definition.units.size() > 1:
		tinglan_allowed = definition.units[1].get("skills", [])
	for raw_skill: Variant in comp_list:
		if raw_skill is Dictionary:
			var sk := (raw_skill as Dictionary).duplicate(true)
			if tinglan_allowed.is_empty() or sk.id in tinglan_allowed:
				companion_forms.append(sk)
	if companion_form(chosen_companion).is_empty() and not companion_forms.is_empty():
		chosen_companion = str(companion_forms.back().id)

	for member: Dictionary in definition.units:
		var uid := str(member.id)
		var ars: Array = []
		if member.has("arsenal") and member.arsenal is Array:
			for entry: Variant in member.arsenal:
				if entry is Dictionary:
					ars.append((entry as Dictionary).duplicate(true))
		elif member.has("signature_skill") and member.signature_skill is Dictionary:
			ars.append((member.signature_skill as Dictionary).duplicate(true))
		if not ars.is_empty():
			_enemy_arsenals[uid] = ars

	for unit: Dictionary in units:
		unit["skill_ready_beat"] = 1
		unit["form_cooldowns"] = {}
		unit["last_form_id"] = ""
		unit["combo_step"] = 0
		unit["facing_vec"] = Vector2(1.0, 0.0) if int(unit.get("team", 0)) == 0 else Vector2(-1.0, 0.0)
		unit["parry_ready_beat"] = 1

	if chosen == BASIC:
		for preferred: String in ["startled_swan_lunge", "azure_lotus_flurry", "pine_wind_strike"]:
			if not form(preferred).is_empty():
				chosen = preferred
				break

	return prepared


func set_auto_cycle_forms(enabled: bool) -> void:
	auto_cycle_forms = enabled


## Switch or prioritize Jiang's move at ANY time (during deployment OR mid-battle!).
func choose_form(id: String) -> bool:
	if not outcome.is_empty() or form(id).is_empty():
		return false
	chosen = id
	_forced_next_jiang = id
	if tick > 0 and not units.is_empty():
		units[0]["skill_ready_beat"] = tick
		var cds: Dictionary = units[0].get("form_cooldowns", {})
		cds.erase(id)
	return true


func companion_form(id: String) -> Dictionary:
	for sk: Dictionary in companion_forms:
		if str(sk.get("id", "")) == id:
			return sk
	return {}


## Switch or prioritize Tinglan's move at ANY time (during deployment OR mid-battle!).
func choose_companion_form(id: String) -> bool:
	if not outcome.is_empty() or companion_form(id).is_empty():
		return false
	chosen_companion = id
	_forced_next_companion = id
	if tick > 0 and units.size() > 1:
		units[1]["skill_ready_beat"] = tick
		var cds: Dictionary = units[1].get("form_cooldowns", {})
		cds.erase(id)
	return true


func _copy_opening() -> RefCounted:
	var trial := super._copy_opening()
	if trial.has_method("choose_companion_form"):
		trial.choose_companion_form(chosen_companion)
	if trial.has_method("set_auto_cycle_forms"):
		trial.set_auto_cycle_forms(auto_cycle_forms)
	return trial


func _is_skill_off_cooldown(actor: Dictionary, skill_id: String, current_beat: int) -> bool:
	var cds: Dictionary = actor.get("form_cooldowns", {})
	return current_beat >= int(cds.get(skill_id, 1))


func _skill_can_hit(actor: Dictionary, skill: Dictionary, from: Vector2i, target_cell: Vector2i) -> bool:
	var reach := int(skill.get("range", actor.reach))
	var effect := str(skill.get("effect", ""))
	var interval := distance(from, target_cell)
	if interval <= 0 or interval > reach:
		return false
	if effect in ["thunder_fall", "myriad_swords", "frost_blossom", "dual_taiji"]:
		return true
	if interval == 2:
		if effect == "lunge":
			var mid := _two_hex_midpoint(from, target_cell)
			return mid.x >= 0 and _is_open_dash_cell(mid)
		return _two_hex_line_open(from, target_cell)
	return true


func _pick_smart_jiang_form(actor: Dictionary, target_cell: Vector2i, current_beat: int) -> Dictionary:
	# If player explicitly clicked a move, prioritize it once as soon as it can reach!
	if not _forced_next_jiang.is_empty() and _forced_next_jiang != BASIC:
		var forced := form(_forced_next_jiang)
		if not forced.is_empty() and _skill_can_hit(actor, forced, actor.cell, target_cell):
			return forced

	var last_id := str(actor.get("last_form_id", ""))
	var step := int(actor.get("combo_step", 0))
	var dist := distance(actor.cell, target_cell)
	var is_gate := false
	var tid := unit_at(target_cell)
	if tid >= 0 and bool(units[tid].get("cargo", false)):
		is_gate = true

	# Against wooden gate, use brisk sword forms rather than wasting grand ultimates!
	var priority: Array[String] = []
	if is_gate:
		priority = [
			"azure_lotus_flurry",
			"rising_peak_uppercut",
			"pine_wind_strike",
			"swift_swallow_sweep",
			"startled_swan_lunge",
			"listening_rain_pierce",
		]
	elif dist >= 3:
		# Rotate long-range sword arts so even opening salvos vary!
		var ranged_pool: Array[String] = ["nine_heavens_thunder", "myriad_swords_return", "dual_taiji_array"]
		for k in ranged_pool.size():
			priority.append(ranged_pool[(step + k) % ranged_pool.size()])
	elif dist == 2:
		var mid_pool: Array[String] = ["startled_swan_lunge", "listening_rain_pierce", "nine_heavens_thunder", "myriad_swords_return"]
		for k in mid_pool.size():
			priority.append(mid_pool[(step + k) % mid_pool.size()])
	else:
		# Close melee: weave healing if hurt, sweep if multiple adjacent enemies, and rotate all melee/ultimate forms!
		if int(actor.hp) <= int(actor.max_hp) * 65 / 100:
			priority.append("returning_origin_heal")
		if _team_sweep_wings(int(actor.team), actor.cell, target_cell).size() > 0:
			priority.append("swift_swallow_sweep")
		var melee_cycle: Array[String] = [
			"azure_lotus_flurry",
			"rising_peak_uppercut",
			"returning_tide_push",
			"pine_wind_strike",
			"nine_heavens_thunder",
			"swift_swallow_sweep",
			"myriad_swords_return",
			"dual_taiji_array",
			"returning_origin_heal",
		]
		for k in melee_cycle.size():
			var cid := melee_cycle[(step + k) % melee_cycle.size()]
			if cid not in priority:
				priority.append(cid)

	# Pass 1: pick highest-priority learned form that is off cooldown, reaches target, and differs from last_id!
	for fid: String in priority:
		if fid == last_id:
			continue
		var sk := form(fid)
		if sk.is_empty():
			continue
		if _is_skill_off_cooldown(actor, fid, current_beat) and _skill_can_hit(actor, sk, actor.cell, target_cell):
			return sk

	# Pass 2: allow any learned special form that reaches target (even if on soft cooldown, except back-to-back Ultimates)
	for skill: Dictionary in learned_forms:
		var sid := str(skill.id)
		if sid == BASIC or sid == last_id:
			continue
		if _is_skill_off_cooldown(actor, sid, current_beat) and _skill_can_hit(actor, skill, actor.cell, target_cell):
			return skill

	return {}


func _pick_smart_tinglan_form(actor: Dictionary, target_cell: Vector2i, current_beat: int) -> Dictionary:
	var uid := str(actor.get("id", "tinglan"))
	var basic_id := "xiaotang_strike" if uid == "xiaotang" else ("yunzhou_strike" if uid == "yunzhou" else "tinglan_strike")
	if not _forced_next_companion.is_empty() and _forced_next_companion != basic_id:
		var forced := companion_form(_forced_next_companion)
		if not forced.is_empty() and _skill_can_hit(actor, forced, actor.cell, target_cell):
			return forced

	var last_id := str(actor.get("last_form_id", ""))
	var step := int(actor.get("combo_step", 0))
	var dist := distance(actor.cell, target_cell)
	var priority: Array[String] = []

	var ally_hurt := false
	for a_idx in deploy_count:
		if int(units[a_idx].hp) > 0 and int(units[a_idx].hp) <= int(units[a_idx].max_hp) * 72 / 100:
			ally_hurt = true
			break
	var tid := unit_at(target_cell)
	var enemy_charging := tid >= 0 and bool(units[tid].get("charging", false))

	if uid == "xiaotang":
		if ally_hurt:
			priority.append("xiaotang_herb_mend")
		var cycle_x: Array[String] = ["xiaotang_mist_blossom", "xiaotang_needle_pierce", "xiaotang_herb_mend", "xiaotang_strike"]
		for k in cycle_x.size():
			var cid := cycle_x[(step + k) % cycle_x.size()]
			if cid not in priority:
				priority.append(cid)
	elif uid == "yunzhou":
		if enemy_charging:
			priority.append("yunzhou_brush_pierce")
			priority.append("yunzhou_ink_array")
		var cycle_y: Array[String] = ["yunzhou_ink_array", "yunzhou_brush_pierce", "yunzhou_shatter_push", "yunzhou_strike"]
		for k in cycle_y.size():
			var cid := cycle_y[(step + k) % cycle_y.size()]
			if cid not in priority:
				priority.append(cid)
	else:
		if dist >= 2:
			priority.append("tinglan_frost_blossom")
		else:
			if ally_hurt:
				priority.append("tinglan_mend")
			var cycle: Array[String] = [
				"tinglan_flurry",
				"tinglan_interrupt",
				"tinglan_guard_counter",
				"tinglan_frost_blossom",
				"tinglan_mend",
			]
			for k in cycle.size():
				var cid := cycle[(step + k) % cycle.size()]
				if cid not in priority:
					priority.append(cid)

	for cid: String in priority:
		if cid == last_id:
			continue
		var sk := companion_form(cid)
		if sk.is_empty():
			continue
		if _is_skill_off_cooldown(actor, cid, current_beat) and _skill_can_hit(actor, sk, actor.cell, target_cell):
			return sk

	for cskill: Dictionary in companion_forms:
		var sid := str(cskill.id)
		if sid == basic_id or sid == last_id:
			continue
		if _is_skill_off_cooldown(actor, sid, current_beat) and _skill_can_hit(actor, cskill, actor.cell, target_cell):
			return cskill

	return {}


func choose_enemy_form(id: String) -> bool:
	if not outcome.is_empty():
		return false
	for u_idx in range(units.size()):
		var uid := str(units[u_idx].get("id", ""))
		if _enemy_arsenals.has(uid):
			for sk: Dictionary in _enemy_arsenals[uid]:
				if str(sk.get("id", "")) == id:
					_forced_next_enemy[uid] = id
					if tick > 0:
						var cds: Dictionary = units[u_idx].get("form_cooldowns", {})
						cds.erase(id)
					return true
	return false


func _pick_smart_enemy_form(actor: Dictionary, target_cell: Vector2i, current_beat: int) -> Dictionary:
	var uid := str(actor.id)
	if not _enemy_arsenals.has(uid):
		return {}
	var tid := unit_at(target_cell)
	if tid >= 0 and bool(units[tid].get("cargo", false)):
		return {}
	var ars: Array = _enemy_arsenals[uid]
	var forced_id := str(_forced_next_enemy.get(uid, ""))
	if not forced_id.is_empty():
		for fsk: Dictionary in ars:
			if str(fsk.get("id", "")) == forced_id and _skill_can_hit(actor, fsk, actor.cell, target_cell):
				return fsk
	var last_id := str(actor.get("last_form_id", ""))
	var step := int(actor.get("combo_step", 0))
	for k in ars.size():
		var sk: Dictionary = ars[(step + k) % ars.size()]
		var sid := str(sk.get("id", ""))
		if sid == last_id and ars.size() > 1:
			continue
		if _is_skill_off_cooldown(actor, sid, current_beat) and _skill_can_hit(actor, sk, actor.cell, target_cell):
			return sk
	return {}


func _queued_form(actor: Dictionary, target_cell: Vector2i) -> Dictionary:
	var current_beat := maxi(1, tick)
	var uid := str(actor.id)

	if uid == "jiang":
		if auto_cycle_forms:
			return _pick_smart_jiang_form(actor, target_cell, current_beat)
		if chosen == BASIC or current_beat < int(actor.get("skill_ready_beat", 1)):
			return {}
		return form(chosen)

	if uid in ["tinglan", "xiaotang", "yunzhou"]:
		var basic_id := "xiaotang_strike" if uid == "xiaotang" else ("yunzhou_strike" if uid == "yunzhou" else "tinglan_strike")
		if auto_cycle_forms:
			return _pick_smart_tinglan_form(actor, target_cell, current_beat)
		if chosen_companion == basic_id or chosen_companion.is_empty() or current_beat < int(actor.get("skill_ready_beat", 1)):
			return {}
		return companion_form(chosen_companion)

	return _pick_smart_enemy_form(actor, target_cell, current_beat)


func _in_reach(actor: Dictionary, from: Vector2i, target: Vector2i) -> bool:
	var skill := _queued_form(actor, target)
	if not skill.is_empty():
		return _skill_can_hit(actor, skill, from, target)
	var interval := distance(from, target)
	return interval > 0 and interval <= int(actor.reach)


func _is_open_dash_cell(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= board_size.x or cell.y >= board_size.y:
		return false
	if cell in obstacles:
		return false
	return unit_at(cell) < 0


func _cell_vec2(c: Vector2i) -> Vector2:
	return Vector2(float(c.x) + float(c.y % 2) * 0.5, float(c.y) * 0.866)


func _is_rear_flank(from_cell: Vector2i, target: Dictionary, effect: String) -> bool:
	if bool(target.get("cargo", false)):
		return false
	if effect == "lunge":
		return true
	var atk_v := _cell_vec2(target.cell) - _cell_vec2(from_cell)
	if atk_v.length_squared() < 0.001:
		return false
	var tf: Vector2 = target.get("facing_vec", Vector2(-1.0, 0.0))
	return atk_v.normalized().dot(tf.normalized()) > 0.22


func _strike_damage(actor: Dictionary, target: Dictionary) -> int:
	var skill := _queued_form(actor, target.cell)
	var effect := str(skill.get("effect", ""))
	var damage := int(skill.get("damage", actor.power))
	var rear := _is_rear_flank(actor.cell, target, effect)
	if rear:
		# Rear Backstab (背袭破防): pierces frontal guard & deals +1 critical bonus!
		return damage + 1
	if not bool(skill.get("break_guard", false)) and tick == int(target.guard_beat):
		var reduced := maxi(0, damage - 3)
		guard_absorbed += mini(damage, int(target.hp)) - mini(reduced, int(target.hp))
		return reduced
	if actor.team == 1 and target == units[0] and _cover_pending() and units[1].hp > 0 \
			and distance(units[1].cell, target.cell) == 1:
		var reduced_cover := maxi(0, damage - COVER_LIMIT)
		cover_amount = mini(target.hp, damage) - mini(target.hp, reduced_cover)
		if cover_amount > 0:
			cover_beat = tick
			return reduced_cover
	return damage


func _can_sweep(actor: Dictionary) -> bool:
	if actor.id == "jiang":
		var sk := _queued_form(actor, actor.cell)
		return str(sk.get("effect", "")) == "sweep"
	return false


func _team_sweep_wings(attacker_team: int, from: Vector2i, target: Vector2i) -> Array[Dictionary]:
	var wings: Array[Dictionary] = []
	var center := _axial(target)
	var direction := AXIAL_NEIGHBORS.find(center - _axial(from))
	if direction < 0:
		return wings
	for wing: int in [-1, 1]:
		var cell := _offset(center + AXIAL_NEIGHBORS[posmod(direction + wing, AXIAL_NEIGHBORS.size())])
		var idx := unit_at(cell)
		if idx >= 0 and int(units[idx].team) != attacker_team and int(units[idx].hp) > 0 and not bool(units[idx].get("cargo", false)):
			wings.append(units[idx])
	return wings


func _resolve_hit(index: int, target: Dictionary, events: Array[Dictionary]) -> void:
	var actor := units[index]
	var skill := _queued_form(actor, target.cell)
	var effect := str(skill.get("effect", ""))

	# Prefer striking real martial rivals instead of wooden gate when casting ranged arts!
	if bool(skill.get("aoe_all", false)) or effect in ["thunder_fall", "pierce", "lunge"]:
		if target.get("cargo", false):
			for candidate: Dictionary in units:
				if candidate.team == 1 and candidate.hp > 0 and not candidate.get("cargo", false) \
						and _skill_can_hit(actor, skill, actor.cell, candidate.cell):
					target = candidate
					break

	if effect == "lunge" and distance(actor.cell, target.cell) == 2:
		var mid := _two_hex_midpoint(actor.cell, target.cell)
		if mid.x >= 0 and _is_open_dash_cell(mid):
			var dash_from: Vector2i = actor.cell
			actor.cell = mid
			events.append({
				"type": "move",
				"index": index,
				"target": units.find(target),
				"from": dash_from,
				"to": mid,
				"lunge_dash": true,
			})

	var wings: Array[Dictionary] = []
	if effect == "sweep":
		wings = _team_sweep_wings(int(actor.team), actor.cell, target.cell)

	var first := events.size()
	var previous_cover := cover_beat
	var previous_guard := guard_absorbed
	var is_backstab := _is_rear_flank(actor.cell, target, effect)
	var atk_vec := _cell_vec2(target.cell) - _cell_vec2(actor.cell)
	if atk_vec.length_squared() > 0.001:
		actor["facing_vec"] = atk_vec.normalized()

	var dmg := _strike_damage(actor, target)
	var is_parried := false
	if not is_backstab and not bool(target.get("cargo", false)) and not bool(skill.get("break_guard", false)):
		var tf_cur: Vector2 = target.get("facing_vec", Vector2(-1.0, 0.0))
		var frontal := atk_vec.length_squared() > 0.001 and atk_vec.normalized().dot(tf_cur.normalized()) < -0.20
		if guard_absorbed > previous_guard:
			is_parried = true
		elif frontal and effect in ["", "strike", "guard_strike"] and tick >= int(target.get("parry_ready_beat", 1)) and dmg > 1:
			is_parried = true
			dmg = maxi(1, dmg - 1)
			target["parry_ready_beat"] = tick + 2

	var broke_enemy_charge := false
	if int(actor.get("team", 1)) == 0 and bool(target.get("charging", false)) and (bool(skill.get("break_guard", false)) or is_backstab):
		target["charging"] = false
		target["interrupted_beat"] = tick + 1
		dmg += 2
		broke_enemy_charge = true
		unit_charge_broken.emit(units.find(target))

	if int(target.get("_damage_reduction", 0)) > 0 and dmg > 1:
		dmg = maxi(1, dmg - int(target.get("_damage_reduction", 0)))

	_apply_hit(index, target, dmg, events)
	var hit: Dictionary = events[first]
	if broke_enemy_charge:
		hit["interrupted"] = true
		hit["broke_charge"] = true
	if int(target.get("team", 1)) == 0 and int(target.get("hp", 0)) > 0 and int(target.get("hp", 0)) <= int(target.get("max_hp", 10)) * 45 / 100 and bool(target.get("_auto_elixir_ready", false)):
		target["_auto_elixir_ready"] = false
		var auto_heal := mini(12, int(target["max_hp"]) - int(target["hp"]))
		if auto_heal > 0:
			target["hp"] = int(target["hp"]) + auto_heal
			hit["healed"] = {
				"index": units.find(target),
				"name": target.short_name,
				"amount": auto_heal,
				"raw": 12,
			}
	hit["basic_attack"] = _basic_attacks[index]
	if is_backstab:
		hit["backstab"] = true
	if is_parried:
		hit["parried"] = true
	if guard_absorbed > previous_guard:
		hit["guarded"] = guard_absorbed - previous_guard
		hit["guard_label"] = "招架"
	if cover_beat != previous_cover:
		hit["cover"] = {
			"name": units[1].short_name,
			"label": "接应",
			"amount": cover_amount,
			"cell": units[1].cell,
		}
	if first_wound.is_empty() and hit.target == 0 and hit.damage > 0:
		var atk_name: String = hit.basic_attack.label if skill.is_empty() else str(skill.label)
		first_wound = {"beat": tick, "attack": atk_name, "before": target.hp + hit.damage, "after": target.hp}
	if target == gate and gate.hp == 0:
		broken_by = actor.short_name
		gate_broken_beat = tick
	elif index == 0 and target != gate and opening_hit.is_empty():
		opening_hit = {"id": target.id, "name": target.short_name, "beat": tick, "damage": int(hit.damage)}

	if skill.is_empty():
		return

	var sid := str(skill.get("id", ""))
	_label_form(hit, skill)
	hit["form_id"] = sid

	# Record per-skill cooldown + advance smart combo step so next beat rotates to a fresh move!
	var cd := maxi(1, int(skill.get("cooldown", 1)))
	var cds: Dictionary = actor.get("form_cooldowns", {})
	cds[sid] = tick + cd
	actor["form_cooldowns"] = cds
	actor["skill_ready_beat"] = tick + cd
	actor["last_form_id"] = sid
	actor["combo_step"] = int(actor.get("combo_step", 0)) + 1

	if actor.id == "jiang":
		chosen = sid
		if _forced_next_jiang == sid:
			_forced_next_jiang = ""
		if first_form_used.is_empty():
			first_form_used = sid
			first_form_damage = int(hit.damage)
	elif actor.id in ["tinglan", "xiaotang", "yunzhou"]:
		chosen_companion = sid
		if _forced_next_companion == sid:
			_forced_next_companion = ""
	elif _forced_next_enemy.get(str(actor.id), "") == sid:
		_forced_next_enemy.erase(str(actor.id))

	if bool(skill.get("guard_after", false)) and actor.hp > 0:
		actor.guard_beat = tick
		hit["guard_after"] = true

	if bool(skill.get("aoe_all", false)):
		for rival: Dictionary in units:
			if rival == target or rival.team != 1 or rival.hp <= 0:
				continue
			_apply_hit(index, rival, int(skill.damage), events)
			var aoe_hit: Dictionary = events.back()
			aoe_hit["basic_attack"] = _basic_attacks[index]
			aoe_hit["sweep_followup"] = true
			aoe_hit["form"] = skill.label
			aoe_hit["form_id"] = sid
			aoe_hit["effect"] = effect
			if rival == gate and gate.hp == 0:
				broken_by = actor.short_name
				gate_broken_beat = tick
		_label_sweep(events, first, skill)

	match effect:
		"push":
			if target.hp > 0:
				var dist_p := int(skill.get("push_distance", 1))
				var shove := _push(actor.cell, target, dist_p)
				hit["push"] = shove
				if actor.id == "jiang":
					pushed_hexes = int(shove.steps)
					push_blocker = str(shove.blocker)
				if int(shove.steps) > 0:
					target["interrupted_beat"] = tick
		"uppercut", "interrupt", "thunder_fall":
			if target.hp > 0 and not target.get("cargo", false):
				target["interrupted_beat"] = tick
				hit["interrupted"] = true
				if actor.id == "jiang":
					interrupted = true
		"sweep":
			sweep_strikes += 1
			sweep_targets[target.id] = true
			sweep_damage += int(hit.damage)
			for rival: Dictionary in wings:
				_apply_hit(index, rival, int(skill.damage), events)
				sweep_targets[rival.id] = true
				sweep_damage += int(events.back().damage)
			_label_sweep(events, first, skill)
		"flurry":
			if target.hp > 0:
				var follow_dmg := int(skill.get("followup_damage", 2))
				if tick == int(target.guard_beat):
					follow_dmg = maxi(1, follow_dmg - 1)
				_apply_hit(index, target, follow_dmg, events)
				var second_hit: Dictionary = events.back()
				second_hit["basic_attack"] = _basic_attacks[index]
				second_hit["sweep_followup"] = true
				second_hit["flurry_followup"] = true
				second_hit["backstab"] = not bool(target.get("cargo", false))
				second_hit["form"] = skill.label
				second_hit["form_id"] = sid
				second_hit["effect"] = "flurry"
				if target == gate and gate.hp == 0:
					broken_by = actor.short_name
					gate_broken_beat = tick

	if int(skill.get("heal_amount", 0)) > 0:
		var heal_amt := int(skill.get("heal_amount", 3))
		var patient_idx := index
		if bool(skill.get("heal_ally", false)):
			var best_ratio := 2.0
			for ally_idx in deploy_count:
				var ally := units[ally_idx]
				if ally.hp > 0:
					var ratio := float(ally.hp) / maxf(1.0, float(ally.max_hp))
					if ratio < best_ratio:
						best_ratio = ratio
						patient_idx = ally_idx
		var patient := units[patient_idx]
		if patient.hp > 0:
			var actual := mini(heal_amt, int(patient.max_hp) - int(patient.hp))
			patient.hp = int(patient.hp) + actual
			hit["healed"] = {
				"index": patient_idx,
				"name": patient.short_name,
				"amount": actual,
				"raw": heal_amt,
			}


func _take_turn(index: int, events: Array[Dictionary]) -> void:
	var actor := units[index]
	if int(actor.get("team", 0)) == 1 and bool(actor.get("charging", false)):
		actor["charging"] = false
		if int(actor.get("interrupted_beat", -1)) >= tick:
			events.append({"type": "hold", "index": index, "target": index, "from": actor.cell, "to": actor.cell, "label": "蓄势已被破招打断"})
			return
		for hi in units.size():
			var hu := units[hi]
			if int(hu.get("team", 1)) == 0 and int(hu.get("hp", 0)) > 0 and distance(actor.cell, hu.cell) <= 2:
				var bdmg := mini(int(hu.hp), 6)
				hu["hp"] = int(hu.hp) - bdmg
				if int(hu.hp) <= 0:
					defeats.append(str(hu.get("name", "侠客")))
				events.append({
					"type": "hit",
					"index": index,
					"target": hi,
					"damage": bdmg,
					"from": actor.cell,
					"to": hu.cell,
					"form": "staff_sky_crack",
					"form_label": str(actor.get("charging_label", "轰天火雷")),
				})
		return

	if int(actor.get("team", 0)) == 1 and str(actor.get("role", "")) == "bombardier" and not bool(actor.get("charging", false)):
		var uid_b := str(actor.get("id", ""))
		if _enemy_arsenals.has(uid_b) and tick % 3 == 2:
			for bsk: Dictionary in _enemy_arsenals[uid_b]:
				if bool(bsk.get("windup", false)) and _is_skill_off_cooldown(actor, str(bsk.get("id", "")), maxi(1, tick)):
					actor["charging"] = true
					var blbl := str(bsk.get("label", "轰天火雷"))
					actor["charging_label"] = blbl
					var cds_b: Dictionary = actor.get("form_cooldowns", {})
					cds_b[str(bsk.get("id", ""))] = tick + maxi(2, int(bsk.get("cooldown", 2)))
					actor["form_cooldowns"] = cds_b
					unit_charging_started.emit(index, blbl)
					events.append({"type": "hold", "index": index, "target": index, "from": actor.cell, "to": actor.cell, "label": "蓄势·" + blbl})
					return

	if int(actor.get("team", 0)) == 1 and str(actor.get("role", "")) == "ranged":
		var nearest := super._nearest_enemy(actor)
		if not nearest.is_empty():
			var n_cell: Vector2i = nearest.cell
			var f_cell: Vector2i = actor.cell
			var dist_n := distance(f_cell, n_cell)
			if dist_n == 1:
				var best_back: Vector2i = f_cell
				var center := _axial(f_cell)
				for step_v: Vector2i in AXIAL_NEIGHBORS:
					var nb := _offset(center + step_v)
					if _is_open_dash_cell(nb) and distance(nb, n_cell) >= 2:
						best_back = nb
						break
				if best_back != f_cell:
					actor.cell = best_back
					events.append({"type": "move", "index": index, "target": units.find(nearest), "from": f_cell, "to": best_back})
			if _in_reach(actor, actor.cell, n_cell):
				_resolve_hit(index, nearest, events)
				return

	super._take_turn(index, events)
