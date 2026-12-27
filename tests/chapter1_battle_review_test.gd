extends SceneTree

## Isolate saves, achievements and settings on Linux:
## XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . --script tests/chapter1_battle_review_test.gd
const Journey := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const Build := preload("res://scripts/chapter1/chapter1_build_system.gd")
const Review := preload("res://scripts/formation_skirmish/formation_review.gd")
const Session := preload("res://scripts/chapter1/chapter1_session.gd")
var checks := 0
var failures := 0


func _init() -> void:
	call_deferred("_run")


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _await_input(ctrl: Node) -> void:
	for i in 120:
		if ctrl.turn_phase() == "player_input":
			return
		await create_timer(0.05).timeout
	_check(false, "timed out waiting for hero input")


func _check_lesson_cases(board, ctrl) -> void:
	var enemy: int = board.units.find_custom(func(u: Dictionary) -> bool: return u.id == "staff_disciple")
	var rival: int = board.units.find_custom(func(u: Dictionary) -> bool: return u.id == "blade_disciple")
	_check(enemy >= 0 and rival >= 0, "two courtyard opponents")
	if enemy < 0 or rival < 0:
		return
	for kind in ["guard", "friendly_fire", "dodge"]:
		ctrl.capture_turn_snapshot()
		var before: Array = board.units.duplicate(true)
		var cell: Vector2i = before[0].cell if kind == "guard" else (before[rival].cell if kind == "friendly_fire" else Vector2i(5, 0))
		var events: Array[Dictionary] = []
		ctrl._execute_single_locked_enemy_strike(enemy, {"cells": [cell], "target_idx": 0, "damage": 7}, events)
		var fact := Review.mentor_fact({"beat": 3, "events": events, "before": before}, 0)
		_check(fact.get("kind") == kind and fact.get("beat") == 3, "real locked event: %s" % kind)
		if kind == "guard":
			_check(fact.get("actor") == before[1].short_name and fact.get("target") == before[0].short_name and fact.get("damage") == before[0].hp - board.units[0].hp, "guard credits the actual companion")
		elif kind == "dodge":
			_check(fact.get("target") == before[0].short_name and fact.get("damage") == 0, "dodge names intended target, not the attacker")
		else:
			_check(fact.get("target") == before[rival].short_name and fact.get("damage") == 7, "friendly fire victim and damage")
		ctrl._turn_snapshot_dirty = true
		_check(ctrl.undo_turn_snapshot(), "restore before the next locked-event test")


func _check_defeat_and_retry(view, with_build: bool) -> bool:
	var session = view._session
	var form = view._formation
	var board = session.courtyard_human_board
	var before: Dictionary = session.state.duplicate(true)
	var ctrl = form.get_node("Hd2dManualTacticsController")
	_check(board.deploy(1, Vector2i(0, 0)), "place companion away from the opening strike")
	form._start.pressed.emit()
	await _await_input(ctrl)
	ctrl.set_battle_speed(2.0)
	ctrl.select_skill("songfeng_pierce")
	ctrl.execute_cell_click(board.gate.cell)
	await _await_input(ctrl)
	var gate_fact: Dictionary = form.mentor_review_fact()
	_check(gate_fact.kind == "gate" and gate_fact.beat == 1 and gate_fact.target == "松木栅" and gate_fact.partner.is_empty(), "solo gate strike has no invented partner: %s (gate left %d)" % [gate_fact, board.gate.hp])
	var scene := Journey.get_story_scene("story_ch2_mentor_review", {"_mentor_fact": gate_fact})
	var words := str(scene.beats[1].text)
	_check("第1拍" in words and gate_fact.actor in words and "破开了木栅" in words and "听岚" not in words, "seven chapter gate lesson describes breaking cover")
	# Controlled loss: one real locked strike against two weakened disciples.
	var enemy: int = board.units.find_custom(func(u: Dictionary) -> bool: return u.id == "staff_disciple")
	board.units[0].hp = 1
	board.units[1].hp = 1
	var events: Array[Dictionary] = []
	ctrl._execute_single_locked_enemy_strike(enemy, {"cells": [board.units[0].cell, board.units[1].cell], "damage": 18}, events)
	board.outcome = board._outcome()
	_check(board.outcome == "败", "locked strike produces defeat")
	ctrl._finish_manual_session_if_ended()
	await process_frame
	var button := form.find_child("SettlementBuildRematchBtn" if with_build else "SettlementRematchBtn", true, false) as Button
	_check(button != null and button.is_visible_in_tree(), "visible defeat retry control")
	form._open_review()
	_check(form.find_child("MentorPickBeat", true, false) == null, "defeat cannot be carried back as a win")
	form._close_review()
	button.pressed.emit()
	if with_build:
		await process_frame
		_check(not session.is_courtyard_human_active() and is_instance_valid(view._build_overlay), "loadout retry releases the defeated board first")
		if not is_instance_valid(view._build_overlay):
			return false
		view._build_overlay.find_child("CloseBuildOverlayButton", true, false).pressed.emit()
	for i in 15:
		await process_frame
		if is_instance_valid(view._formation) and view._formation != form:
			break
	var ok: bool = view._session == session and session.is_courtyard_human_active() and is_instance_valid(view._formation) and session.courtyard_human_board != board and view._formation._battle == session.courtyard_human_board
	_check(ok, "retry replaces the board inside the same active session, build=%s" % with_build)
	if not ok:
		return false
	_check(view._formation.get_meta("mentor_review_enabled", false) and not view._last_battle_launch.is_free, "retry remains a formal first encounter")
	_check(view._formation._review_rows.is_empty() and view._formation.mentor_review_fact().beat == 0 and session.courtyard_human_board.gate.hp == 6, "new attempt has no old beat or gate damage")
	_check(session.state.slot == before.slot and session.state.day == before.day and session.state.stats == before.stats and not session.state.flags.courtyard_human_tried and not session.state.flags.courtyard_human_won and session.courtyard_review_fact().is_empty(), "retry grants no rewards, time, flags or chronicle entry")
	return true


func _check_practice_isolated(view) -> void:
	var session = view._session
	var before: Dictionary = session.state.duplicate(true)
	var fact: Dictionary = session.courtyard_review_fact().duplicate(true)
	var board = Session.new().make_courtyard_human_practice(view._featured_pack())
	view._open_courtyard_human_view(board, false, false)
	await process_frame
	var form = view._formation
	form.get_node("Hd2dManualTacticsController").request_rematch_battle(false)
	await process_frame
	await process_frame
	var practice = view._formation
	_check(is_instance_valid(practice) and practice._battle != board and view._last_battle_launch.is_free and not practice.get_meta("mentor_review_enabled", false), "practice retry remains free")
	practice._leave.pressed.emit()
	await process_frame
	_check(not session.is_courtyard_human_active() and session.state == before and session.courtyard_review_fact() == fact, "practice retry and exit leave journey save and chosen beat unchanged")


func _check_review_opponents(field, opening: bool) -> void:
	var frame: Dictionary = field._review_frame
	var living := 0
	for i: int in field._standees:
		var unit: Dictionary = frame.units[i]
		if int(unit.team) != 1:
			continue
		var standing := int(unit.hp) > 0
		_check(field._actors[i].visible == standing, "review visibility follows recorded HP for %s" % unit.id)
		if not standing:
			continue
		living += 1
		var card = field._standees[i]
		_check(not card._defeated and not card._is_attack_pose and card._tilt_pivot.rotation.is_zero_approx() and card._tilt_pivot.position.is_zero_approx() and card._material.get_shader_parameter("tint") == card._base_tint, "review clears fallen pose and tint for %s" % unit.id)
	if opening:
		_check(living == 2, "both opponents stand at the opening even after settlement")
	else:
		_check(living > 0 and int(frame.units[frame.action.target].hp) > 0, "last strike shows its victim before impact")


func _check_journey_review(view) -> void:
	view._perform_launch(0, "new")
	var session = view._session
	session.enable_journey_mode()
	session.state.flags.journey_initiated = true
	session.state.flags.mentor_lesson_heard = true
	session.state.flags.talent_qinggong = true
	session.state.flags.equip_temper_sword_1 = true
	session.state.scene = "back_mountain"
	_check(session.select_action("begin_courtyard_human_duel").ok, "journey encounter begins")
	var board = session.courtyard_human_board
	view._open_courtyard_human_view(board, true, false)
	await process_frame
	await process_frame
	for with_build in [false, true]:
		if not await _check_defeat_and_retry(view, with_build):
			return
		await process_frame
	board = session.courtyard_human_board
	var form = view._formation
	var ctrl = form.get_node("Hd2dManualTacticsController")
	_check(form.get_meta("mentor_review_enabled", false), "formal courtyard enables mentor links")
	var receipt := form.find_child("CourtyardQiReceipt", true, false) as Label
	if receipt == null:
		_check(false, "journey qi receipt mounted")
		return
	form._start.pressed.emit()
	await _await_input(ctrl)
	ctrl.set_battle_speed(2.0)
	_check("相邻" in receipt.text, "opening gives a positioning choice")
	ctrl._unit_qi[0] = 20
	ctrl.select_skill("songfeng_pierce")
	ctrl.execute_cell_click(board.gate.cell)
	await _await_input(ctrl)
	_check("砚秋真气 20→13" in receipt.text and "耗15" in receipt.text and "并肩+8" in receipt.text, "same actor qi visible after handoff")
	_check(ctrl.undo_turn_snapshot() and form.mentor_review_fact().beat == 0 and "相邻" in receipt.text, "retracted facts and receipts disappear")
	ctrl.select_skill("songfeng_pierce")
	ctrl.execute_cell_click(board.gate.cell)
	await _await_input(ctrl)
	ctrl.set_auto_pilot(true)
	for i in 180:
		await create_timer(0.2).timeout
		if ctrl.turn_phase() == "idle":
			break
	var jump := form.find_child("SettlementKeyBeat", true, false) as Button
	var tip: Dictionary = form.mentor_review_fact()
	_check(tip.beat > 0 and jump != null and jump.is_visible_in_tree(), "automatic recommendation and visible shortcut")
	var decoded: Dictionary = JSON.parse_string(JSON.stringify(tip))
	_check(decoded.kind == tip.kind and decoded.actor == tip.actor and decoded.partner == tip.partner and decoded.target == tip.target and int(decoded.beat) == tip.beat and int(decoded.damage) == tip.damage, "lesson snapshot serializable")
	if jump == null:
		return
	jump.pressed.emit()
	await process_frame
	await process_frame
	_check(form._review_beat_index + 1 == tip.beat and form._review_footer.is_visible_in_tree(), "settlement goes directly to selected beat")
	var pick := form.find_child("MentorPickBeat", true, false) as Button
	var links := form.find_child("MentorContactLinks", true, false) as VBoxContainer
	_check(pick != null and links != null, "win offers ask-mentor action and linked report")
	if pick == null or links == null:
		return
	_check(root.get_visible_rect().encloses(pick.get_global_rect()), "mentor choice within viewport")
	form._close_review()
	await process_frame
	_check(links.is_visible_in_tree() and links.get_child_count() > 0, "report links visible on return")
	links.get_child(0).pressed.emit()
	var contact: Dictionary = form._field.contact_snapshot().front()
	_check(form._review_beat_index + 1 == contact.beat and form._review_actions.get_selected_items()[0] == contact.action, "contact opens exact action")
	_check(not pick.disabled, "last hit is selectable")
	_check_review_opponents(form._field, false)
	pick.pressed.emit()
	form._select_review_beat(0)
	_check_review_opponents(form._field, true)
	_check(form.mentor_review_fact().beat == contact.beat and form.mentor_review_fact().damage > 0, "viewing another beat preserves chosen last hit")
	pick.pressed.emit()
	_check(form.mentor_review_fact().beat == 1 and form.mentor_review_fact().target == "松木栅", "can replace chosen hit with opening")
	form._close_review()
	var chosen: Dictionary = form.mentor_review_fact()
	form._start.pressed.emit()
	await process_frame
	await process_frame
	_check(session.courtyard_review_fact() == chosen and session.state.flags.courtyard_review_pending, "formal result transfers exactly the chosen action")
	var theatre = view._story_theatre_overlay
	_check(is_instance_valid(theatre) and theatre._scene_id == "story_ch2_mentor_review" and "第1拍" in theatre._beats[1].text and chosen.actor in theatre._beats[1].text, "mentor speaks about the actual first hit")
	_check(chosen.kind == "together" and chosen.partner == "听岚" and "听岚" in theatre._beats[1].text and "木栅" not in theatre._beats[1].text, "adjacent attack lesson names the real ally and prioritizes teamwork")
	view._close_story_theatre()
	await process_frame
	await _check_practice_isolated(view)


func _run() -> void:
	var full := Build.compute_combat_profile({"flags": {}}, false)
	var discounted := Build.compute_combat_profile({"flags": {"talent_qinggong": true}}, false)
	var basic: Dictionary = full.equipped_skills.front()
	var skill: Dictionary = discounted.equipped_skills.front()
	_check(basic.qi == 20 and "20真气" in basic.desc, "base cost")
	_check(skill.qi == 15 and "15真气" in skill.desc and "身轻如燕减5" in skill.desc, skill.desc)
	_check(Review.attack_name({"form": "strike_a_fast", "form_label": "借刀误伤"}) == "借刀误伤", "named attack")
	_check(Review.attack_name({"form": "strike_a"}) == "普通攻击", "unnamed attack")
	var view = load("res://scenes/chapter1.tscn").instantiate()
	view.save_base_dir = "user://test_runs/battle-review"
	view.save_slots_dir = "user://test_runs/battle-review/slots"
	root.add_child(view)
	await process_frame
	var board := Session.new().make_courtyard_human_practice(view._featured_pack())
	view._open_courtyard_human_view(board, false, false)
	await process_frame
	await process_frame
	var form = view._formation
	var ctrl = form.get_node("Hd2dManualTacticsController")
	form._start.pressed.emit()
	await _await_input(ctrl)
	for n in 4:
		await process_frame
	ctrl.set_battle_speed(2.0)
	ctrl._build_profile = discounted
	var facing := form.find_child("HudFacingButton", true, false) as Button
	_check(facing.is_visible_in_tree() and root.get_visible_rect().encloses(facing.get_global_rect()), "turn button within viewport")
	for amount in [14, 15, 19, 20]:
		ctrl._unit_qi[0] = amount
		var row: Dictionary = ctrl.hud_state().skills[1]
		_check(row.usable == (amount >= 15) and row.cost == 15 and "15真气" in row.desc, "qi threshold %d" % amount)
	var gate := board.units.find_custom(func(unit: Dictionary) -> bool: return unit.id == "wooden_gate")
	_check(gate >= 0, "opening barricade present")
	var initial_hp := int(board.units[gate].hp)
	_check_lesson_cases(board, ctrl)
	ctrl.execute_cell_click(ctrl.reachable_cells().front())
	await _await_input(ctrl)
	_check(ctrl.undo_hero_move() and form._review_rows.is_empty(), "undo removes move")
	for amount in [15, 19, 20]:
		ctrl._unit_qi[0] = amount
		ctrl.select_skill("songfeng_pierce")
		ctrl.execute_cell_click(board.units[gate].cell)
		_check(ctrl._unit_qi[0] == amount - 15 + 8, "%d qi - 15 cast + 8 from adjacent companion" % amount)
		_check(ctrl.hud_state().round == 1 and "第 0" not in form._status.text, "first cast shows round one")
		var first: Dictionary = form._review_rows.front()
		var qi_line := Review.qi_receipt(first.events[0], first.before)
		_check(("真气 %d→%d" % [amount, amount - 15 + 8]) in qi_line and "耗15" in qi_line and "并肩+8" in qi_line, "qi ledger for %d" % amount)
		_check(Review.mentor_fact(first, 0).kind == "together", "actual adjacent partner tagged on cast")
		_check(first.before[gate].hp == initial_hp and first.after[gate].hp == 0, "initial HP recorded before damage")
		_check("松木栅 6→0" in Review.totals(first) and "松木栅 6→0 · 破栅" in Review.frames(first).front().title, "gate totals and event agree")
		await _await_input(ctrl)
		_check(ctrl.undo_turn_snapshot() and form._review_rows.is_empty() and form._field.contact_snapshot().is_empty() and board.gate.hp == initial_hp, "turn reset restores both logs and gate")
	ctrl.select_skill("songfeng_pierce")
	ctrl.execute_cell_click(board.units[gate].cell)
	await _await_input(ctrl)
	ctrl.set_auto_pilot(true)
	for i in 150:
		await create_timer(0.2).timeout
		if ctrl.turn_phase() == "idle":
			break
	_check(ctrl.turn_phase() == "idle" and not board.outcome.is_empty(), "auto settlement")
	var banner := form.find_child("FirstBattleCoachBanner", true, false) as Control
	_check(not banner.is_visible_in_tree(), "coach remains hidden after combat")
	var rows: Array = form._review_rows
	var last: Dictionary = rows.back()
	_check(ctrl.build_settlement_summary().rounds == last.manual_round and ctrl.get_battle_report().rounds == last.manual_round, "settlement and report agree")
	_check("共 %d 回合 · %d 拍" % [last.manual_round, rows.size()] in form._status.text, form._status.text)
	var contacts: Array = form._field.contact_snapshot()
	_check(not contacts.is_empty() and contacts.front().text.begins_with("第 %d 拍" % last.beat), "final hit matches review index")
	form._open_review()
	await process_frame
	await process_frame
	for i in rows.size():
		var row: Dictionary = rows[i]
		if i > 0:
			form._review_next.pressed.emit()
		var actions := PackedStringArray()
		for frame in Review.frames(row):
			actions.append(frame.title)
		var desc := " / ".join(actions)
		_check(row.beat == i + 1 and form._review_tabs[i].button_pressed and "第 %d 拍" % (i + 1) in form._status.text and not "strike_" in desc, "row %d %s" % [row.beat, desc])
	for i in range(rows.size() - 2, -1, -1):
		form._review_previous.pressed.emit()
		_check(form._review_beat_index == i and form._review_tabs[i].button_pressed, "reverse review beat %d" % (i + 1))
	var close := form.find_child("CloseFormationReview", true, false) as Button
	_check(root.get_visible_rect().encloses(close.get_global_rect()), "review exit within viewport")
	form._close_review()
	for i in 6:
		await process_frame
	_check(root.get_visible_rect().encloses(form._start.get_global_rect()), "settlement button within viewport")
	_check(form.find_child("MentorPickBeat", true, false) == null and form.mentor_review_fact().beat == 0, "practice never offers a lesson")
	view._close_formation()
	await process_frame
	await _check_journey_review(view)
	view.queue_free()
	await process_frame
	await process_frame
	print("SHU_BATTLE_REVIEW: %d checks, %d failures" % [checks, failures])
	quit(int(failures > 0))
