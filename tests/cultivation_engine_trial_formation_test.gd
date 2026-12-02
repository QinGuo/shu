extends "res://tests/cultivation_engine_duel_formation_test.gd"

const Earlier := preload("res://scripts/formation_skirmish/wooden_formation_session.gd")
const TrialRun := preload("res://scripts/formation_skirmish/trial_formation_session.gd")
const Planner := preload("res://addons/cultivation_mode/day_plan.gd")
const START := SparringSession.START


func _run() -> void:
	var loaded := PartnerLoader.new().load_pack(PartnerLoader.PARTNER_MANIFEST)
	check(loaded.ok, "load the chapter")
	if loaded.ok:
		_test_trial(loaded.pack)
		_test_free_practice(loaded.pack)
		_test_corridor_study(loaded.pack)
		_test_morning_trial(loaded.pack)
	_test_support()
	_test_knot_forecast()
	_test_intent_forecast()
	_test_push_events()
	_test_opening_forecast()
	_test_basket_orders()
	print("CULTIVATION_ENGINE_TRIAL_FORMATION: %d checks, %d failures" % [checks, failures])
	quit(int(failures > 0))


func _test_morning_trial(pack: Dictionary) -> void:
	var run := TrialRun.new()
	run.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	if not (run.configure(pack).ok and _reach_mountain(run) and run.select_action("return_to_corridor").ok
			and run.acknowledge_result().ok and _visit_late(run, false)):
		check(false, "reach the morning trial through a real completed journey")
		return
	if int(run.state.day) < run.lesson_day():
		if not (run.rest_to_dawn(run.state.run_id, run.state.revision).ok and run.acknowledge_result().ok):
			check(false, "advance to the actual lesson date")
			return
	var morning := run.snapshot()
	for rooted: bool in [true, false]:
		if not (run.restore(morning).ok and run.select_action(TrialRun.OPEN_LESSON).ok):
			check(false, "open the unaltered mentor choice")
			return
		var choice := run.snapshot()
		var lesson := TrialRun.ROOTED if rooted else TrialRun.STRIDE
		var stand := "near" if rooted else "far"
		var preview := run.make_morning_trial(lesson, stand)
		if preview == null:
			check(false, "build the real trial in the fixed example formation")
			return
		var events := preview.advance()
		check(run.snapshot() == choice and (preview.guard_absorbed == 3 if rooted else preview.stride_used),
			"first-beat practice reads the original rule and leaves the live conversation untouched")
		if not (run.choose("choose_root" if rooted else "choose_stride").ok and run.continue_event().ok
				and run.acknowledge_result().ok and run.select_action("go_to_mountain").ok):
			check(false, "resolve the real lesson and walk to its real arrival")
			return
		var arrival := run.snapshot()
		check(run.morning_trial_arrival() == lesson
			and not run.trial_from_morning_arrival(arrival.run_id, int(arrival.revision) - 1).ok
			and run.snapshot() == arrival, "the arrival accepts only its current revision")
		if not run.trial_from_morning_arrival(arrival.run_id, int(arrival.revision)).ok:
			check(false, "open the formal trial from its legitimate arrival")
			return
		var actual := run.duel_formation as TrialRun.TrialFormation
		actual.enable_basket_orders = true
		check(not run.trial_from_morning_arrival(arrival.run_id, int(arrival.revision)).ok
			and actual.advance() == events, "only one trial starts and its first beat matches the preview")
		_play_out(actual)
		var receipt := run.finish_sparring(arrival.run_id, run.battle_operation)
		check(receipt.ok and receipt.delta.slots == 1 and run.state.counts.get(lesson, 0) == 1,
			"the ordinary receipt pays once and preserves the original lesson")


func _test_knot_forecast() -> void:
	var definition: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SparringSession.ENCOUNTER_PATH))
	definition.skills.append(Knot.KNOT_SKILL.duplicate())
	for learned: bool in [false, true]:
		var entry := definition.duplicate(true)
		if learned:
			entry.units[0].skills.append("tighten")
		var board := TrialRun.TrialFormation.new()
		board.configure(entry)
		board.enable_basket_orders = true
		board.deploy(0, Vector2i(1, 2))
		board.deploy(1, Vector2i(1, 4))
		var ready := board.settlement()
		var prediction := board.forecast_knot()
		if learned:
			check(prediction.get("hp") == 4 and prediction.get("repair", {}).get("beat") == 3
				and board.settlement() == ready and board.knot_repaired == 0,
				"the original formation predicts the real third beat without changing battle state")
			for beat in range(1, 4):
				var units := board.units.duplicate(true)
				var events := board.advance()
				if beat == 3:
					check(prediction.repair.before == units and prediction.repair.events == events
						and events[0].type == "repair" and events[0].amount == 4,
						"the forecast uses the real formation and actual repair event")
		else:
			check(prediction.is_empty(), "a disciple without the city lesson cannot forecast or perform a repair")
		_play_out(board)
		check(board.basket.hp == (4 if learned else 0) and board.knot_repaired == (4 if learned else 0)
			and board.forecast_knot().is_empty(), "the same positions survive only with the learned repair")


func _test_intent_forecast() -> void:
	var definition: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SparringSession.ENCOUNTER_PATH))
	var untrained := TrialRun.TrialFormation.new()
	if not untrained.configure(definition).ok:
		check(false, "configure the original formation")
		return
	check(untrained.forecast_read_intent().is_empty(), "untrained units cannot forecast the learned skill")
	definition.skills.append(TrialRun.INSIGHT.duplicate())
	definition.units[0].skills.append(TrialRun.INSIGHT.id)
	for cell: Vector2i in [Vector2i(2, 3), Vector2i(2, 1)]:
		var board := TrialRun.TrialFormation.new()
		if not (board.configure(definition).ok and board.deploy(0, cell)):
			check(false, "configure the original opening with the learned skill")
			return
		board.enable_basket_orders = true
		var before := board.settlement()
		var preview := board.forecast_read_intent()
		check(preview.beat == 1 and preview.learned.events[0].type == TrialRun.TrialFormation.READ_INTENT
			and preview.ordinary_hp == (12 if cell.y == 3 else 0) and board.settlement() == before,
			"comparing the skill changes nothing, and the ordinary outcomes reflect both formations")
		check(board.advance() == preview.learned.events, "the real opening matches the exact preview")
		_play_out(board)
		check(board.basket.hp == preview.learned_hp and board.basket.hp == 6,
			"the preview reports the actual learned result")


func _test_corridor_study(pack: Dictionary) -> void:
	var run := TrialRun.new()
	run.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	run.enable_trial_study = true
	var entered: bool = run.configure(pack).ok and _reach_mountain(run) and run.select_action("pine_wind").ok
	if entered:
		var clip := run.pending_presentation()
		entered = run.finish_presentation(clip.run_id, clip.operation_id).ok
	var before := run.snapshot()
	if not entered or not run.trial_from_practice(before.run_id, before.revision).ok:
		check(false, "prepare the campaign trial from a real lesson")
		return
	var trial := run.duel_formation as TrialRun.TrialFormation
	trial.enable_basket_orders = true
	check(trial.deploy(1, Vector2i(2, 1)) and trial.choose_form("strike"), "place the actual formal opening")
	var comparisons := trial.compare_guard_orders()
	var original := trial.units.duplicate(true)
	var repertoire := trial.learned_forms.duplicate(true)
	_play_out(trial)
	var receipt := run.finish_sparring(before.run_id, run.battle_operation)
	check(receipt.get(TrialRun.STUDY, {}).get("opening") == {"cells": [[2, 3], [2, 1]], "form": "strike", "guard": false}
		and receipt.get(TrialRun.STUDY, {}).get("hp") == trial.basket.hp and receipt.delta.slots == 1,
		"the formal receipt records the actual opening and the original one-slot cost")
	if not (run.acknowledge_result().ok and run.select_action("return_to_corridor").ok and run.acknowledge_result().ok
			and run.select_action(TrialRun.STUDY_REPORT).ok):
		check(false, "return to the real report at the corridor")
		return
	check(run.trial_study().hp == trial.basket.hp and run.make_study_trial() == null,
		"the report can read the true result during dialogue")
	if not (run.choose("later").ok and run.continue_event().ok and run.make_study_trial() == null
			and run.acknowledge_result().ok and run.select_action(TrialRun.STUDY_REPORT).ok and run.choose("self_practice").ok):
		check(false, "defer without enabling practice, then return to the same event")
		return
	for _line in 3:
		if not run.continue_event().ok:
			check(false, "complete the original lesson report")
			return
	var report := run.snapshot()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/trial-study-%d" % OS.get_process_id()
	var resumed := TrialRun.new()
	resumed.swordbook_training = run.swordbook_training
	resumed.enable_trial_study = true
	if not (resumed.configure(pack).ok and store.save_session(run).ok and store.load_session(resumed).ok):
		check(false, "round trip the study and ordinary report through an actual checkpoint")
		return
	check(resumed.snapshot() == report, "loading keeps the exact report and historical opening")
	var practice := resumed.make_study_trial()
	if practice == null:
		check(false, "the completed mentor report opens a real rehearsal")
		return
	check(practice.units == original and practice.chosen == "strike" and practice.basket_guard and practice.learned_forms == repertoire
		and practice.form("push").is_empty(), "rehearsal reverses the command with the original positions and learned skills")
	_play_out(practice)
	check(practice.basket.hp == comparisons[1].durability[-1] and resumed.snapshot() == report,
		"rehearsal matches the actual opposite-order forecast and leaves the live run unchanged")
	check(resumed.make_study_trial({"cells": [Vector2i(2, 3), Vector2i(2, 1)], "form": "push", "guard": true}) == null,
		"the corridor rehearsal cannot borrow an unlearned sword")


func _test_free_practice(pack: Dictionary) -> void:
	var source := TrialRun.new()
	source.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	var upper := source.make_trial_practice(pack, "upper")
	var lower := source.make_trial_practice(pack, "lower")
	check(upper != null and lower != null, "both practice layouts load the real trial encounter")
	if upper == null or lower == null:
		return
	check(upper.units[1].cell == Vector2i(2, 1) and upper.chosen == "strike" and upper.basket_guard,
		"the upper preset uses the authentic near guard opening")
	check(lower.units[1].cell == Vector2i(1, 3) and lower.chosen == "push" and not lower.basket_guard,
		"the lower preset lends the existing counter-sword and meets the enemy")
	for board: TrialRun.TrialFormation in [upper, lower]:
		var orders := board.compare_guard_orders()
		var health: Array = [orders[0].durability[-1], orders[1].durability[-1]]
		check(health == ([0, 12] if board == upper else [12, 0]), "the two presets illustrate opposite tactical payoffs")
		_play_out(board)
		check(board.basket.hp == 12 and board.outcome == "胜", "the default practiced command really keeps the basket")
	var plan := {"cells": [Vector2i(3, 3), Vector2i(0, 0)], "form": "push", "guard": true}
	var retry := source.make_trial_practice(pack, "upper", plan)
	check(retry != null and retry.tick == 0 and retry.basket.hp == 12 and retry.basket_guard
		and retry.chosen == plan.form and [retry.units[0].cell, retry.units[1].cell] == plan.cells,
		"retry restores the selected formation and a fresh independent battle")
	check(source.make_trial_practice(pack, "upper", {"cells": [Vector2i.ZERO, Vector2i.ZERO]}) == null
		and source.make_trial_practice(pack, "upper", {"cells": [Vector2i.ZERO, upper.basket.cell]}) == null,
		"retry rejects occupied or overlapping starting cells")
	check(source.make_trial_practice(pack, "missing") == null
		and source.make_trial_practice(pack, "upper", {"cells": plan.cells, "form": "pierce"}) == null,
		"a free start needs a real preset and a permitted sword form")
	var reached: bool = _reach_mountain(source) and source.select_action("pine_wind").ok
	if reached:
		var clip := source.pending_presentation()
		reached = source.finish_presentation(clip.run_id, clip.operation_id).ok
	var progress := source.snapshot()
	check(reached and source.trial_from_practice(progress.run_id, progress.revision).ok
		and source.duel_formation.form("push").is_empty(), "the free sword never enters the campaign's learned repertoire")


func _test_trial(pack: Dictionary) -> void:
	var previous := Earlier.new()
	previous.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	if not (previous.configure(pack).ok and _reach_mountain(previous) and previous.select_action("returning_tide").ok):
		check(false, "learn in the previous edition")
		return
	var clip := previous.pending_presentation()
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/trial-formation-%d" % OS.get_process_id()
	var run := TrialRun.new()
	run.swordbook_training = previous.swordbook_training
	if not (previous.finish_presentation(clip.run_id, clip.operation_id).ok and store.save_session(previous).ok
			and run.configure(pack).ok and store.load_session(run).ok):
		check(false, "continue the first practice receipt from the previous edition")
		return
	var before := run.snapshot()
	check(before == previous.snapshot() and run.first_practice().get("id") == "push", "the real first practice and unrestored cost match")
	_rejected(run, run.trial_from_practice(before.run_id, before.revision - 1), before, "stale practice")
	if not run.trial_from_practice(before.run_id, before.revision).ok:
		check(false, "open from the first practice")
		return
	var board := run.duel_formation as TrialRun.TrialFormation
	check(board != null and run.battle == null and board.chosen == "push" and board.form("pierce").is_empty(),
		"the just-learned sword is selected and unlearned swords are absent")
	if board == null:
		return
	var active := run.snapshot()
	check(active.slot == before.slot and active.stats == before.stats and not run.can_save(), "opening is free and combat cannot be saved")
	_rejected(run, run.finish_sparring(before.run_id, run.battle_operation), active, "live trial")
	_rejected(run, run.abandon_sparring(before.run_id, "old-operation"), active, "foreign withdrawal")
	check(not board.deploy(0, board.basket.cell) and not board.deploy(1, Vector2i(3, 1)), "basket and mountain rocks occupy real cells")
	_play_out(board)
	check(board.outcome == "胜" and board.basket.hp == 12 and board.first_form_used == "push" and board.tick == 6,
		"the authored opening puts the actual new sword into play and protects the basket")
	check(not board.choose_form("strike") and not board.deploy(0, Vector2i.ZERO), "completed deployment is locked")
	var operation := run.battle_operation
	var receipt := run.finish_sparring(before.run_id, operation)
	check(receipt.get("action_id") == SparringSession.PASS and receipt.get("delta", {}).get("slots") == 1
		and "药篓耐久 12/12" in receipt.get("message", "") and "回澜剑 1 次" in receipt.get("message", ""),
		"the original success receipt records one hour, the actual durability and the cast")
	var won := run.snapshot()
	check(run.finish_sparring(before.run_id, operation).ok and run.snapshot() == won, "settlement replay charges nothing")
	check(store.save_session(run).ok and store.load_session(previous).ok and previous.snapshot() == won,
		"the previous edition can read the exact new victory")
	if not run.acknowledge_result().ok:
		check(false, "acknowledge the battle receipt")
		return
	_test_direct_entry(run)


func _test_direct_entry(run: TrialRun) -> void:
	var before := run.snapshot()
	var planner := Planner.new()
	planner.offer_sparring = true
	var trial := planner.forecast(run, [START])
	check(trial.get("rows", []).size() == 1 and trial.rows[0].receipt.action_id == SparringSession.CLOSE
		and trial.rows[0].receipt.delta.slots == 1 and run.snapshot() == before,
		"the day plan prices the trial on a fork without changing live state")
	if not run.select_action(START, "direct-trial").ok:
		check(false, "the normal back mountain action opens the same new trial")
		return
	var board := run.duel_formation as TrialRun.TrialFormation
	check(board.chosen == "strike" and board.deploy(0, Vector2i.ZERO) and board.deploy(1, Vector2i.RIGHT),
		"both disciples can take a weaker deployment in the normal action")
	_play_out(board)
	var loss := run.finish_sparring(before.run_id, "direct-trial")
	check(board.outcome == "败" and board.basket.hp == 0 and loss.get("action_id") == SparringSession.CLOSE
		and loss.get("delta", {}).get("slots") == 1 and run.state.flags.sparring_passed,
		"poor placement loses the basket and spends an hour without undoing a previous win")


func _test_support() -> void:
	var definition: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SparringSession.ENCOUNTER_PATH))
	definition.skills.append_array([Intent.INSIGHT.duplicate(), Knot.KNOT_SKILL.duplicate(),
		{"id": "swap", "effect": "swap"}, {"id": "cover", "effect": "cover", "reduction": 3}])
	definition.units[0].skills.append_array(["tighten", "read_intent", "swap"])
	definition.units[1].skills.append("cover")
	var board := TrialRun.TrialFormation.new()
	board.configure(definition)
	board.advance()
	check(board.units[2].cell == Vector2i(4, 2) and board.settlement().skill_uses.jiang == {"read_intent": 1},
		"recognizing intent prevents the real charge step and records the use")
	board.basket.hp = 6
	board.units[0].cell = Vector2i(2, 3)
	board.advance()
	check(board.basket.hp == 10 and board.settlement().skill_uses.jiang.tighten == 1,
		"an adjacent disciple fixes the damaged basket once")

	definition.units[0].skills.erase("read_intent")
	var partners := TrialRun.TrialFormation.new()
	partners.configure(definition)
	partners.deploy(0, Vector2i(2, 0))
	partners.deploy(1, Vector2i(2, 1))
	partners.units[1].hp = 7
	partners.advance()
	check(partners.units[0].cell == Vector2i(2, 1) and partners.settlement().skill_uses.jiang == {"swap": 1},
		"learned teamwork swaps with the wounded disciple to take the closer position")
	var cover := TrialRun.TrialFormation.new()
	cover.configure(definition)
	cover.units[1].cell = Vector2i(1, 2)
	cover.units[2].cell = Vector2i(3, 2)
	cover.deploy(0, Vector2i.ZERO)
	cover.advance()
	check(cover.cover_used_by == "tinglan" and cover.basket.hp == 9 and cover.settlement().skill_uses.tinglan.cover == 1,
		"learned cover actually reduces a hit when the disciple stands beside the basket")


func _test_push_events() -> void:
	var definition: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SparringSession.ENCOUNTER_PATH))
	definition.units[0].skills.append("push")
	_check_push(definition, Vector2i(2, 3), Vector2i(3, 4), Vector2i(2, 0), 2, "", Vector2i.ZERO)
	_check_push(definition, Vector2i(0, 0), Vector2i(1, 2), Vector2i(3, 3), 1, "山石挡路", Vector2i(4, 4))
	_check_push(definition, Vector2i(2, 1), Vector2i(0, 0), Vector2i(3, 3), 0, "山石挡路", Vector2i(4, 4))
	_check_push(definition, Vector2i(2, 3), Vector2i(1, 0), Vector2i(2, 1), 1, "退路被占", Vector2i(2, 0))
	_check_push(definition, Vector2i(3, 0), Vector2i(3, 3), Vector2i(5, 4), 0, "场边挡路", Vector2i(5, 5))


func _check_push(definition: Dictionary, jiang: Vector2i, tinglan: Vector2i, landing: Vector2i,
		steps: int, blocker: String, blocked_cell: Vector2i) -> void:
	var board := TrialRun.TrialFormation.new()
	board.configure(definition)
	board.choose_form("push")
	board.deploy(0, jiang)
	board.deploy(1, tinglan)
	while board.outcome.is_empty():
		var exchange: Array[Dictionary] = board.advance()
		for hit: Dictionary in exchange:
			if not hit.has("push"):
				continue
			var push: Dictionary = hit.push
			var subsequent_step := exchange.any(func(event: Dictionary) -> bool:
				return event.type == "move" and event.index == hit.target)
			check(hit.form == "回澜剑" and hit.damage == 2 and (subsequent_step or board.units[hit.target].cell == landing)
				and push.landing == landing and push.steps == steps and board.distance(hit.to, landing) == steps,
				"the push cue describes the actual hit and legal displacement")
			check(push.blocker == blocker and (not push.has("blocked_cell") if blocker.is_empty() else
				push.blocked_cell == blocked_cell and blocker in board.performed_form_text()),
				"the obstacle cue and report come from the real blocked cell")
			check((board.units[hit.target].get("interrupted_beat", -1) == board.tick) == (steps > 0),
				"the original interruption still depends on a successful push")
			return
	check(false, "the authored placement must actually perform the push")


func _test_opening_forecast() -> void:
	var definition: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SparringSession.ENCOUNTER_PATH))
	definition.units[0].skills.append("push")
	var board := TrialRun.TrialFormation.new()
	board.configure(definition)
	var initial := board.settlement()
	var original := board.opening_forecast()
	check(original.size() == 2 and original[0].actions[0].from == Vector2i(4, 2)
		and original[0].actions[0].to == Vector2i(3, 2) and board.units[original[0].actions[0].target].id == "basket",
		"the first beat names the actual step and the actual objective")
	check(original[1].after == 12 and "撞阵木人" in original[1].stopped and board.settlement() == initial,
		"the default ally intercept and durability preview do not advance the real board")
	check(board.deploy(1, Vector2i.ZERO), "move the second disciple off the charge route")
	var danger := board.opening_forecast()
	check(danger[1].before == 12 and danger[1].after == 6 and danger[1].actions[0].type == "hit"
		and danger[1].actions[0].to == board.basket.cell, "the second beat predicts a hit on the real basket cell")
	var basic := board.forecast_first_strike()
	check(not basic.is_empty() and not basic.events[basic.hit].has("form") and board.tick == 0,
		"basic first-strike forecast reports an actual attack and continues simulation through settlement")
	check(board.choose_form("push"), "choose the learned counter from the same deployment")
	var counter := board.opening_forecast()
	var strike := board.forecast_first_strike()
	check(not strike.is_empty() and strike.events[strike.hit].form == "回澜剑"
		and strike.events[strike.hit].push.steps == 2 and board.first_form_used.is_empty(),
		"first-strike forecast selects the actual taught form without spending it")
	check(counter[1].after == 12 and "撞阵木人" in counter[1].stopped and board.first_form_used.is_empty()
		and board.tick == 0 and board.basket.hp == 12, "the alternate setup predicts a real push without spending the live sword form")
	for row: Dictionary in counter:
		var before := board.units.duplicate(true)
		var events := board.advance()
		if row.beat == strike.get("beat"):
			check(strike.before == before and strike.events == events, "the projected first cast is the actual recorded event")
		var actual := events.filter(func(event: Dictionary) -> bool:
			return board.units[event.index].team == 1)
		check(actual == row.actions and board.basket.hp == row.after, "the projected enemy actions match the actual timed beat")
	check(board.opening_forecast().is_empty() and board.forecast_first_strike().is_empty(), "both planning views belong to deployment")
	_play_out(board)
	check(board.basket.hp == strike.get("hp"), "the forecast durability agrees with full settled combat")


func _test_basket_orders() -> void:
	var definition: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SparringSession.ENCOUNTER_PATH))
	definition.units[0].skills.append("push")
	for scenario: Dictionary in [
			{"cell": Vector2i(2, 1), "form": "strike", "end": [0, 12]},
			{"cell": Vector2i(1, 3), "form": "push", "end": [12, 0]},
			{"cell": Vector2i(3, 0), "form": "strike", "end": [6, 12]}]:
		for guard: bool in [false, true]:
			var board := TrialRun.TrialFormation.new()
			board.configure(definition)
			check(board.compare_guard_orders().is_empty() and not board.set_basket_guard(true),
				"older trials have no guard command")
			board.enable_basket_orders = true
			board.deploy(1, scenario.cell)
			board.choose_form(scenario.form)
			check(board.set_basket_guard(guard), "set a legal command before battle")
			var before := board.settlement()
			var choices := board.compare_guard_orders()
			var reviewed := board.compare_guard_orders(true)
			var opening := board.opening_forecast()
			check(board.basket_guard == guard and board.settlement() == before and choices.size() == 2
				and [choices[0].durability[-1], choices[1].durability[-1]] == scenario.end,
				"the two commands use the identical selected start and can favor either choice")
			var actual_health := PackedInt32Array([board.basket.hp])
			var returned := false
			while board.outcome.is_empty():
				var lineup := board.units.duplicate(true)
				var events := board.advance()
				var frame: Dictionary = reviewed[int(guard)].beats[board.tick - 1]
				check(frame.beat == board.tick and frame.before == lineup and frame.events == events,
					"order detail shows the actual starting units and exchanges of each beat")
				actual_health.append(board.basket.hp)
				for event: Dictionary in events:
					returned = returned or bool(event.get("approach_basket", false))
				if board.tick <= opening.size():
					var visible := events.filter(func(event: Dictionary) -> bool:
						return event.index == 1 or board.units[event.index].team == 1)
					check(visible == opening[board.tick - 1].actions, "preview displays the actual guard or attack route")
					check(not board.set_basket_guard(not guard), "the live encounter locks the choice")
			var chosen := choices[int(guard)]
			check(chosen.durability == actual_health and chosen.health == board.units[1].hp
				and chosen.won == (board.outcome == "胜") and board.compare_guard_orders().is_empty(),
				"the selected order matches the entire real trial and closes the comparison")
			if scenario.cell == Vector2i(3, 0):
				check(returned == guard, "only the guard order moves the distant guard toward the basket")
