extends SceneTree

## Use a fresh XDG_DATA_HOME. No player data or real browser storage is needed.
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


func _facts() -> void:
	var units: Array[Dictionary] = [{"short_name": "砚秋", "hp": 9}, {"short_name": "听岚", "hp": 14}, {"short_name": "玄霄", "hp": 38}]
	var row := {"before": units, "beat": 2, "events": [
		{"index": 2, "target": 0, "type": "wait", "wentian": "dodge", "locked_target": 0},
		{"index": 2, "target": 0, "type": "hit", "wentian": "guard", "partner_index": 1, "damage": 8},
		{"index": 0, "target": 2, "type": "hit", "wentian": "stone", "damage": 5, "heals": {0: 3, 1: 1}},
		{"index": 0, "target": 2, "type": "hit", "damage": 4},
	]}
	var rows: Array[Dictionary] = [row]
	_check(Review.wentian_moment(rows) == Vector2i(0, 1), "last actual counter takes priority over unrelated hit")
	_check(Review.wentian_fact(row, 0).actor == "砚秋" and Review.wentian_fact(row, 0).target == "玄霄", "dodge credited to defender")
	_check(Review.wentian_fact(row, 1).actor == "听岚" and Review.wentian_fact(row, 1).damage == 8, "guard credits ally and uses net damage")
	_check(Review.wentian_fact(row, 3).is_empty() and Review.wentian_fact(row, -1).is_empty(), "no invented counter")
	var frames := Review.frames(row)
	_check(frames[3].units[0].hp == 4 and frames[3].units[1].hp == 15 and frames[3].units[2].hp == 33, "review heals only actual amount")
	_check("落空" in frames[0].title and "听岚并肩" in frames[1].title and "听岚气血+1" in frames[2].title, "replay shows who and how much")
	rows.clear()
	_check(Review.wentian_moment(rows).x == -1, "no memory for an empty timeline")


func _input_ready(ctrl) -> void:
	for i in 120:
		if ctrl.turn_phase() == "player_input":
			return
		await create_timer(0.05).timeout
	_check(false, "player input timeout")


func _battle(view) -> void:
	view._perform_launch(0, "new")
	var s = view._session
	s.enable_journey_mode()
	s.state.flags.journey_initiated = true
	s.state.flags.courtyard_human_won = true
	s.state.scene = "mountain_gate"
	s.chronicle_ledger.record("ev_courtyard_mentor", 2, "松院问剑", "避招", {"kind": "dodge", "beat": 2})
	var start: Dictionary = s.select_action("begin_wentian_boss_trial")
	_check(start.ok, str(start))
	if not start.ok:
		return
	var board = s.wentian_boss_board
	view._open_wentian_boss_view(board, true)
	await process_frame
	await process_frame
	var form = view._formation
	var ctrl = form.get_node("Hd2dManualTacticsController")
	_check("松院" in form.court_dialogue.opening and "让开" in form.court_dialogue.opening, "actual courtyard lesson recalled at deployment")
	form._start.pressed.emit()
	await _input_ready(ctrl)
	ctrl.set_battle_speed(2.0)
	await process_frame
	var tip := form.find_child("WentianSwordHint", true, false) as Label
	_check(tip != null and tip.is_visible_in_tree() and "红格12伤" in tip.text and "减4" in tip.text and "余2" in tip.text, "lock, risk and finite stones visible")
	_check(tip != null and root.get_visible_rect().encloses(tip.get_global_rect()), "warning inside viewport")
	var hud = form._field.get_node("WuxiaBattleHud")
	for effect in ["inner", "blind", "wet_slow"]:
		ctrl.add_status(2, effect, 2)
		hud.refresh()
		var damage := int(ctrl.predict_enemy_intent(2).est_damage)
		_check(damage == int(ctrl.hud_state().wentian.damage) and "红格%d伤" % damage in tip.text, "lock labels agree under " + effect)
		_check(damage == {"inner": 10, "blind": 6, "wet_slow": 11}[effect], "exact reduction " + effect)
		ctrl._consume_status(2, effect)
	hud.refresh()
	hud.show_turn_banner("回合")
	hud.show_battle_banter_bubble("jiang", "砚秋", "接剑")
	hud.show_dramatic_cutin("ultimate_art", "jiang", "问天归真剑", "传承")
	hud.show_break_stamp("both", "玄霄", "断招")
	_check(not hud._turn_banner.visible and not hud._banter_bubble.visible and hud._dramatic_panel.visible and not hud._break_stamp.visible and "断招" in hud._dramatic_sub_lbl.text, "break and ultimate share one caption")
	var cell := Vector2i(2, 1)
	_check(cell in ctrl.reachable_cells(), "northern stone accessible")
	ctrl.execute_cell_click(cell)
	await _input_ready(ctrl)
	await process_frame
	_check(form.wentian_review_fact().get("kind") == "stone_break" and form._field._monolith_nodes[cell].activated, "stone turns gold and interrupts a real telegraph")
	_check(ctrl.undo_turn_snapshot(), "undo opening stone")
	await process_frame
	_check(form.wentian_review_fact().is_empty() and not form._field._monolith_nodes[cell].activated and not form._field._banner_panel.visible, "undo clears fact, light and toast")
	_check(tip != null and "红格12伤" in tip.text and "余2" in tip.text, "undo restores exact warning")
	ctrl.set_auto_pilot(true)
	for i in 240:
		await create_timer(0.2).timeout
		if ctrl.turn_phase() == "idle":
			break
	_check(board.outcome == "胜", "natural battle victory")
	var fact: Dictionary = form.wentian_review_fact()
	var jump := form.find_child("SettlementKeyBeat", true, false) as Button
	_check(not fact.is_empty() and jump != null and jump.is_visible_in_tree() and str(fact.beat) in jump.text, "settlement links to live moment")
	_check(tip != null and not tip.is_visible_in_tree(), "battle warning retired")
	if fact.is_empty() or jump == null:
		return
	jump.pressed.emit()
	await process_frame
	await process_frame
	var at: Vector2i = Review.wentian_moment(form._review_rows)
	_check(form._review_footer.is_visible_in_tree() and form._review_beat_index == at.x and form._review_actions.get_selected_items()[0] == at.y, "exact hit selected")
	_check(form._field._review_frame.action.wentian == fact.kind and form.find_child("MentorPickBeat", true, false) == null, "no duplicate mentor selection")
	form._close_review()
	var rounds := int(ctrl.get_battle_report().rounds)
	form._start.pressed.emit()
	await process_frame
	await process_frame
	_check(s.wentian_review_fact() == fact and s.state.flags.wentian_boss_won, "win persists actual fact")
	var loaded := Session.new()
	loaded.configure(s.pack)
	_check(view._store.load_session(loaded).ok and loaded.wentian_review_fact().get("kind") == fact.kind and int(loaded.wentian_review_fact().get("beat", 0)) == fact.beat, "reload retains the same moment")
	_check(loaded.courtyard_review_fact().get("kind") == "dodge", "courtyard event still present")
	_check(not s.finish_wentian_boss("", {"beat": 99}).ok and s.wentian_review_fact() == fact, "duplicate settlement cannot replace the memory")
	print("Witness: ", fact, " • rounds ", rounds)
	view._close_story_theatre()


func _run() -> void:
	_facts()
	var view = load("res://scenes/chapter1.tscn").instantiate()
	view.save_base_dir = "user://test_runs/wentian-review"
	view.save_slots_dir = view.save_base_dir + "/slots"
	root.add_child(view)
	await process_frame
	await _battle(view)
	view.queue_free()
	await process_frame
	await process_frame
	print("WENTIAN_REVIEW checks=", checks, " failures=", failures)
	quit(0 if failures == 0 else 1)
