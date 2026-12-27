extends "res://scripts/chapter1/courtyard_human_rules.gd"
class_name WentianBossRules

## Multi-Phase Climax Boss Rules for `问天剑坛 · 守坛剑灵玄霄`:
##   - Phase 1 (`玄铁重剑势`) -> Phase 2 (`HP <= 50% · 万剑剑罡觉醒 + 领悟「问天归真剑」`)
##   - Telegraphed Boss Charge-Up (`蓄势 · 裂天重剑`) breakable via `挑月剑` / `截风点穴` / `问天归真剑` / `共鸣剑石`
##   - Interactive Arena Sword-Monoliths (`北辰共鸣剑石` & `南明共鸣剑石`): stepping adjacent or striking
##     triggers `剑石共鸣 · 破罡雷落`, shattering Boss shield, dealing 5 resonance damage & healing allies +3 HP!

signal boss_phase_awakened(phase_num: int, phase_title: String)
signal boss_charging_started(skill_label: String)
signal mechanism_triggered(cell: Vector2i, label: String)
signal wentian_art_unlocked()
signal wentian_snapshot_restored()

# Several other encounters reuse this class, including the dual masters.
# Only the actual altar starts this manual lock cycle.
var sanctum_kind := ""
var sanctum_boss := -1
var sanctum_active := false
var sanctum_result := ""
var sanctum_lock: Dictionary = {}

var boss_phase: int = 1
var wentian_unlocked: bool = false
var mechanisms: Array[Dictionary] = []
var activated_cells: Array[Vector2i] = []
var _all_defined_skills: Dictionary = {}


func configure(definition: Dictionary) -> Dictionary:
	_all_defined_skills.clear()
	for raw_sk: Variant in definition.get("skills", []):
		if raw_sk is Dictionary:
			var d := (raw_sk as Dictionary).duplicate(true)
			_all_defined_skills[str(d.get("id", ""))] = d

	mechanisms.clear()
	for raw_m: Variant in definition.get("mechanisms", []):
		if raw_m is Dictionary:
			var md := raw_m as Dictionary
			var p: Array = md.get("pos", [2, 1])
			mechanisms.append({
				"id": str(md.get("id", "monolith")),
				"name": str(md.get("name", "共鸣剑石")),
				"cell": Vector2i(int(p[0]), int(p[1])),
				"effect_kind": str(md.get("effect_kind", "standard")),
			})

	var res := super.configure(definition)
	if not res.ok:
		return res
	var def_id := str(definition.get("id", ""))
	if def_id == "wentian_boss_sanctum":
		sanctum_kind = "wentian"
		sanctum_boss = _unit_index_by_id("boss_xuanxiao")
	elif def_id == "ch2_chengdu_arena":
		sanctum_kind = "chengdu_arena"
		sanctum_boss = _unit_index_by_id("ch2_lu_chenzhou")
	else:
		sanctum_kind = ""
		sanctum_boss = -1
	_reset_boss_mechanics()
	return res


func reset() -> void:
	super.reset()
	_reset_boss_mechanics()


func _reset_boss_mechanics() -> void:
	boss_phase = 1
	sanctum_active = false
	sanctum_result = ""
	sanctum_lock = {}
	activated_cells.clear()
	var boss_i := _boss_index()
	if boss_i >= 0:
		units[boss_i]["sword_shield"] = 0
		units[boss_i]["charging"] = false


func start_sanctum_round() -> Dictionary:
	var boss: Dictionary = units[sanctum_boss]
	sanctum_lock = {}
	if int(boss.hp) <= 0:
		return {}
	if int(boss.get("interrupted_beat", -1)) <= tick:
		boss.erase("interrupted_beat")
	# Always give both sides a turn at each transition. Later casts are three rounds apart.
	if int(boss.get("telegraphed_phase", 0)) == boss_phase and tick - int(boss.get("last_telegraph", 0)) < 3:
		return {}
	var target := 0 if int(units[0].hp) > 0 else 1
	var cells: Array[Vector2i] = [units[target].cell]
	var label := "裂天重剑" if boss_phase == 1 else "万剑归一"
	var dmg := 12 if boss_phase == 1 else 15
	if sanctum_kind == "chengdu_arena":
		label = "初刀·西川开山斩" if boss_phase == 1 else "第三刀·断浪裂台斩"
		dmg = 10 if boss_phase == 1 else 13
		if boss_phase >= 2:
			var t_cell: Vector2i = units[target].cell
			var extra_cell := Vector2i(-1, -1)
			var best_score := 999
			var other_ally_cell := Vector2i(-1, -1)
			for ai: int in units.size():
				if ai != target and int(units[ai].get("team", 1)) == 0 and int(units[ai].get("hp", 0)) > 0:
					other_ally_cell = units[ai].cell
					break
			var t_ax := _axial(t_cell)
			for d_ax: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
				var nb := _offset(t_ax + d_ax)
				if nb.x < 0 or nb.y < 0 or nb.x >= board_size.x or nb.y >= board_size.y:
					continue
				if nb in obstacles or nb == boss.cell:
					continue
				var sc := distance(nb, other_ally_cell) if other_ally_cell.x >= 0 else distance(nb, boss.cell)
				if sc < best_score:
					best_score = sc
					extra_cell = nb
			if extra_cell.x >= 0:
				cells.append(extra_cell)
	boss["charging"] = true
	boss["charging_label"] = label
	boss["last_telegraph"] = tick
	boss["telegraphed_phase"] = boss_phase
	sanctum_lock = {
		"cells": cells, "label": label, "damage": dmg,
		"target_idx": target, "target_name": str(units[target].short_name),
		"range": distance(boss.cell, cells[0]), "phase": boss_phase,
	}
	return sanctum_lock


func sanctum_protected() -> bool:
	return sanctum_active and int(units[sanctum_boss].get("telegraphed_phase", 0)) < 2


func damage_capacity(unit: Dictionary) -> int:
	# Stop at the stance change for the rest of this player round, including follow-ups.
	if str(unit.get("id", "")) in ["boss_xuanxiao", "ch2_lu_chenzhou"] and sanctum_protected():
		return maxi(0, int(unit.hp) - int(unit.max_hp) / 2)
	return int(unit.hp)


func resolve_sanctum_lock(event: Dictionary, kind: String) -> void:
	if sanctum_lock.is_empty():
		return
	event["wentian"] = kind
	event["locked_target"] = sanctum_lock.target_idx
	event["locked_cells"] = sanctum_lock.cells.duplicate()
	event["lock_phase"] = sanctum_lock.phase
	event["lock_damage"] = sanctum_lock.damage
	if not event.has("aoe_cells"):
		event["aoe_cells"] = sanctum_lock.cells.duplicate()
	units[sanctum_boss]["charging"] = false
	sanctum_lock = {}
	sanctum_result = kind


func sanctum_snapshot() -> Dictionary:
	return {
		"activated": activated_cells.duplicate(), "phase": boss_phase,
		"result": sanctum_result, "lock": sanctum_lock.duplicate(true), "unlocked": wentian_unlocked,
		"forms": learned_forms.duplicate(true), "chosen": chosen, "forced": _forced_next_jiang,
	}


func restore_sanctum_snapshot(saved: Dictionary) -> void:
	activated_cells.assign(saved.activated)
	boss_phase = saved.phase
	sanctum_result = saved.result
	sanctum_lock = saved.lock.duplicate(true)
	wentian_unlocked = saved.unlocked
	learned_forms.assign(saved.forms.duplicate(true))
	chosen = saved.chosen
	_forced_next_jiang = saved.forced
	wentian_snapshot_restored.emit()


func _boss_index() -> int:
	for i in units.size():
		var uid := str(units[i].get("id", ""))
		if uid == "boss_xuanxiao" or uid == "ch2_cangyuan_boss" or uid == "ch2_lu_chenzhou":
			return i
	return 2 if units.size() > 2 else -1


func _unit_index_by_id(uid: String) -> int:
	for i in units.size():
		if str(units[i].get("id", "")) == uid:
			return i
	return -1


func get_mechanism_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for m: Dictionary in mechanisms:
		var c: Vector2i = m["cell"]
		if c not in activated_cells:
			out.append(c)
	return out


func unlock_wentian_sword_art() -> void:
	if wentian_unlocked:
		return
	wentian_unlocked = true
	if _all_defined_skills.has("wentian_sever_illusion") and form("wentian_sever_illusion").is_empty():
		learned_forms.append(_all_defined_skills["wentian_sever_illusion"].duplicate(true))
	if not form("wentian_sever_illusion").is_empty():
		chosen = "wentian_sever_illusion"
		_forced_next_jiang = "wentian_sever_illusion"
	wentian_art_unlocked.emit()


func trigger_arena_mechanism(mech_cell: Vector2i, actor_index: int, events: Array[Dictionary]) -> bool:
	if mech_cell in activated_cells:
		return false
	var m_entry: Dictionary = {}
	for m: Dictionary in mechanisms:
		if (m["cell"] as Vector2i) == mech_cell:
			m_entry = m
			break
	if m_entry.is_empty():
		return false

	activated_cells.append(mech_cell)
	var m_name := str(m_entry.get("name", "共鸣剑石"))
	var eff_kind := str(m_entry.get("effect_kind", "standard"))
	var heal_amt := 5 if eff_kind == "nanming" else (4 if eff_kind == "silk_anchor" else 3)
	var strike_label := m_name + "·破罡雷落"
	if eff_kind == "beichen":
		strike_label = "北辰星石·截流破罡"
	elif eff_kind == "nanming":
		strike_label = "南明星石·点星回春"
	elif eff_kind == "guicha_lock":
		strike_label = "归茶嵌扣·归寂阵滞"
	elif eff_kind == "silk_anchor":
		strike_label = "断丝落剑·破相夺势"
	elif eff_kind == "iron_lock":
		strike_label = "斩缆断锁·悬梁反震"

	# Ally buffs / heals by monolith star kind
	var heals := {}
	for i in units.size():
		if int(units[i].get("team", 1)) == 0 and int(units[i].get("hp", 0)) > 0:
			var previous := int(units[i]["hp"])
			units[i]["hp"] = mini(int(units[i].get("max_hp", 28)), previous + heal_amt)
			if sanctum_active and int(units[i].hp) > previous:
				heals[i] = int(units[i].hp) - previous
			if eff_kind == "beichen":
				units[i]["power"] = int(units[i].get("power", 5)) + 1
				units[i]["sword_shield"] = maxi(int(units[i].get("sword_shield", 0)), 1)
			elif eff_kind == "guicha_lock":
				units[i]["sword_shield"] = maxi(int(units[i].get("sword_shield", 0)), 1)
			elif eff_kind == "nanming" and units[i].has("qi"):
				units[i]["qi"] = mini(100, int(units[i].get("qi", 0)) + 20)
			elif eff_kind == "iron_lock" and units[i].has("qi"):
				units[i]["qi"] = mini(100, int(units[i].get("qi", 0)) + 15)

	# Target Boss for this monolith
	var bi := _boss_index()
	if eff_kind == "guicha_lock":
		var x_i := _unit_index_by_id("boss_xiaozhige")
		if x_i >= 0:
			bi = x_i
	elif eff_kind == "silk_anchor":
		var m_i := _unit_index_by_id("boss_moxiaosheng")
		if m_i >= 0:
			bi = m_i
	if bi >= 0 and int(units[bi].get("hp", 0)) > 0:
		units[bi]["sword_shield"] = 0
		if eff_kind in ["guicha_lock", "silk_anchor"]:
			units[bi]["shield"] = 0
		units[bi]["charging"] = false
		units[bi]["interrupted_beat"] = tick + 1
		var dmg := mini(damage_capacity(units[bi]), 5)
		units[bi]["hp"] = int(units[bi]["hp"]) - dmg
		if int(units[bi]["hp"]) <= 0:
			defeats.append(str(units[bi].get("name", "守坛剑灵·玄霄")))
		var strike_ev := {
			"type": "hit",
			"index": maxi(0, actor_index),
			"target": bi,
			"damage": dmg,
			"from": mech_cell,
			"to": units[bi]["cell"],
			"form": "nine_heavens_thunder",
			"form_label": strike_label,
		}
		if eff_kind == "nanming":
			strike_ev["qi_bonus"] = 20
		elif eff_kind == "iron_lock":
			strike_ev["qi_bonus"] = 15
		if sanctum_active:
			strike_ev["wentian"] = "stone"
			strike_ev["stone_id"] = m_entry.id
			strike_ev["heals"] = heals
			if not sanctum_lock.is_empty():
				resolve_sanctum_lock(strike_ev, "stone_break")
				strike_ev.form_label += "·断招"
		events.append(strike_ev)
		_check_phase_transition()

	mechanism_triggered.emit(mech_cell, m_name)

	# Dual-Star / Twin-Pillar Grand Resonance when all monoliths are activated
	var has_star_monolith := false
	var has_summit_pillar := false
	for m: Dictionary in mechanisms:
		var mk := str(m.get("effect_kind", ""))
		if mk in ["beichen", "nanming"]:
			has_star_monolith = true
		elif mk in ["guicha_lock", "silk_anchor"]:
			has_summit_pillar = true
	if has_star_monolith and mechanisms.size() >= 2 and activated_cells.size() >= mechanisms.size():
		if bi >= 0 and int(units[bi].get("hp", 0)) > 0:
			var bonus_dmg := mini(int(units[bi]["hp"]), 4)
			units[bi]["hp"] = int(units[bi]["hp"]) - bonus_dmg
			if int(units[bi]["hp"]) <= 0:
				defeats.append(str(units[bi].get("name", "苍玄古剑主·沉元")))
			events.append({
				"type": "hit",
				"index": maxi(0, actor_index),
				"target": bi,
				"damage": bonus_dmg,
				"from": mech_cell,
				"to": units[bi]["cell"],
				"form": "nine_heavens_thunder",
				"form_label": "星宿双石合鸣·护门破阵",
			})
			_check_phase_transition()
		mechanism_triggered.emit(mech_cell, "星宿双石合鸣·双门影散")
	elif has_summit_pillar and mechanisms.size() >= 2 and activated_cells.size() >= mechanisms.size():
		for i in units.size():
			if int(units[i].get("team", 1)) == 0 and int(units[i].get("hp", 0)) > 0:
				units[i]["power"] = int(units[i].get("power", 5)) + 1
		for target_uid: String in ["boss_xiaozhige", "boss_moxiaosheng"]:
			var ti := _unit_index_by_id(target_uid)
			if ti >= 0 and int(units[ti].get("hp", 0)) > 0:
				units[ti]["shield"] = 0
				units[ti]["sword_shield"] = 0
				units[ti]["charging"] = false
				var b_dmg := mini(int(units[ti]["hp"]), 4)
				units[ti]["hp"] = int(units[ti]["hp"]) - b_dmg
				if int(units[ti]["hp"]) <= 0:
					defeats.append(str(units[ti].get("name", target_uid)))
				events.append({
					"type": "hit",
					"index": maxi(0, actor_index),
					"target": ti,
					"damage": b_dmg,
					"from": mech_cell,
					"to": units[ti]["cell"],
					"form": "nine_heavens_thunder",
					"form_label": "双柱齐破·三女按剑护众",
				})
		_check_phase_transition()
		mechanism_triggered.emit(mech_cell, "双柱齐破·三女合按剑柄")
	return true


func check_step_mechanism(actor_index: int, new_cell: Vector2i, events: Array[Dictionary]) -> void:
	for m: Dictionary in mechanisms:
		var mc: Vector2i = m["cell"]
		if mc not in activated_cells and distance(new_cell, mc) <= 1:
			trigger_arena_mechanism(mc, actor_index, events)
			break


func on_manual_player_events(_events: Array[Dictionary]) -> void:
	_check_phase_transition()


func _check_phase_transition() -> void:
	var bi := _boss_index()
	if bi < 0:
		return
	var boss_u: Dictionary = units[bi]
	var hp_now := int(boss_u.get("hp", 0))
	var hp_max := maxi(1, int(boss_u.get("max_hp", 38)))
	if boss_phase == 1 and hp_now > 0 and hp_now <= hp_max / 2:
		boss_phase = 2
		boss_u["sword_shield"] = 2
		boss_u["power"] = int(boss_u.get("power", 5)) + 1
		if sanctum_kind == "chengdu_arena":
			boss_phase_awakened.emit(2, "西川三刀·断浪裂台势")
		else:
			unlock_wentian_sword_art()
			boss_phase_awakened.emit(2, "万剑剑罡觉醒")


func advance() -> Array[Dictionary]:
	var events := super.advance()
	# Check auto-step resonance on mechanisms & Boss Phase 2 transition + charge cycle!
	for ev: Dictionary in events.duplicate():
		var a_idx := int(ev.get("index", -1))
		if a_idx >= 0 and a_idx < units.size() and int(units[a_idx].get("team", 1)) == 0:
			if str(ev.get("type", "")) == "move":
				check_step_mechanism(a_idx, ev.get("to", units[a_idx]["cell"]), events)
			elif str(ev.get("type", "")) == "hit" and str(ev.get("form", "")) == "wentian_sever_illusion":
				var bi0 := _boss_index()
				if bi0 >= 0:
					units[bi0]["sword_shield"] = 0
					units[bi0]["charging"] = false
	_check_phase_transition()
	_update_boss_charge_cycle()
	outcome = _outcome()
	return events


func advance_enemy_phase_only(_hero_facings: Dictionary = {}) -> Array[Dictionary]:
	var enemy_events: Array[Dictionary] = []
	for idx in units.size():
		var actor: Dictionary = units[idx]
		if int(actor.get("hp", 0)) <= 0 or int(actor.get("team", 0)) != 1:
			continue
		if sanctum_active and bool(actor.get("cargo", false)):
			continue
		if int(actor.get("_locked_fired_tick", -1)) == tick:
			continue
		if sanctum_active and idx == sanctum_boss and int(actor.get("interrupted_beat", -1)) >= tick:
			# A broken telegraph spends the boss action. Do not substitute a normal attack.
			continue
		if idx == _boss_index() and bool(actor.get("charging", false)):
			# Unleash charged AoE strike if not interrupted!
			actor["charging"] = false
			for hi in units.size():
				var hu: Dictionary = units[hi]
				if int(hu.get("team", 1)) == 0 and int(hu.get("hp", 0)) > 0 and distance(actor["cell"], hu["cell"]) <= 2:
					var dmg := mini(int(hu["hp"]), 6)
					hu["hp"] = int(hu["hp"]) - dmg
					if int(hu["hp"]) <= 0:
						defeats.append(str(hu.get("name", "侠客")))
					enemy_events.append({
						"type": "hit",
						"index": idx,
						"target": hi,
						"damage": dmg,
						"from": actor["cell"],
						"to": hu["cell"],
						"form": "staff_sky_crack",
						"form_label": "裂天重剑大式",
					})
		else:
			_take_turn(idx, enemy_events)
		outcome = _outcome()
		if not outcome.is_empty():
			break
	_check_phase_transition()
	_update_boss_charge_cycle()
	if outcome.is_empty() and tick >= beat_limit:
		outcome = "和"
	return enemy_events


func _update_boss_charge_cycle() -> void:
	if sanctum_active:
		return
	var bi := _boss_index()
	if bi < 0 or int(units[bi].get("hp", 0)) <= 0 or not outcome.is_empty():
		return
	if tick in [2, 5, 8] and int(units[bi].get("interrupted_beat", -1)) < tick:
		units[bi]["charging"] = true
		boss_charging_started.emit("蓄势·裂天重剑（可用挑月/截风/背袭/剑石打断！）")
