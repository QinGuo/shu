extends "res://tests/cultivation_engine_duel_rematch_test.gd"

const DuelRun := preload("res://scripts/formation_skirmish/duel_formation_session.gd")
const OldChapter := preload("res://scripts/formation_skirmish/relay_formation_session.gd")
const DUEL_ACTION := SparringSession.DUEL_START
const FIRST := "hex-duel-first"
const SECOND := "hex-duel-rematch"


func _run() -> void:
	var loaded := PartnerLoader.new().load_pack(PartnerLoader.PARTNER_MANIFEST)
	check(loaded.ok, "the shared chapter still loads")
	if loaded.ok:
		_first_win(loaded.pack)
		_rematch_with_lesson(loaded.pack, true)
		_rematch_with_lesson(loaded.pack, false)
		_other_sword_forms(loaded.pack)
		_landing_forecast(loaded.pack)
		_opening_orders(loaded.pack)
	print("CULTIVATION_ENGINE_DUEL_FORMATION: %d checks, %d failures" % [checks, failures])
	quit(int(failures > 0))


func _opening_orders(pack: Dictionary) -> void:
	var source := DuelRun.new()
	source.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	var board := source.make_duel_practice(pack, false, true)
	if board == null:
		check(false, "open the original courtyard practice for fresh opening orders")
		return
	var cell := Vector2i(1, 2)
	check(board.choose_form("strike") and board.deploy(0, cell) and not board.opening_hold, "advancing remains the default")
	var start := board.settlement()
	var advance := board.preview_opening_order(false)
	var hold := board.preview_opening_order(true)
	check(advance.outcome == "败" and advance.health == Vector2i(4, 10)
		and hold.outcome == "胜" and hold.health == Vector2i(10, 10)
		and board.settlement() == start and not board.opening_hold, "same cell and sword produce different real forecasts without changing the board")
	check(advance.rows[0].actions[0].type == "move" and hold.rows[0].actions[0].type == "hold"
		and hold.rows[0].actions[0].from == cell and hold.rows[0].actions[0].to == cell,
		"the selected order changes the actual first approach")
	board.set_opening_hold(true)
	check(board.opening_forecast() == hold.rows, "the existing forecast follows the selected approach")
	check(board.advance() == hold.rows[0].actions and board.held_opening and board.units[0].cell == cell
		and not board.set_opening_hold(false) and board.preview_opening_order(false).is_empty(),
		"the first beat holds the original hex and locks the order")
	check(board.advance() == hold.rows[1].actions and board.units[0].hp == hold.health.x,
		"the second beat resumes ordinary autonomous play and has no extra reduction")
	_play_out(board)
	check(board.outcome == hold.outcome and board.units[0].hp == 4, "the ordinary battle reaches the forecast conclusion")
	var upper := source.make_duel_practice(pack, true, true)
	if upper == null or not upper.choose_form("strike") or not upper.deploy(0, cell):
		check(false, "open the upper-lane version of the same cell and sword")
		return
	check(upper.preview_opening_order(false).outcome == "胜" and upper.preview_opening_order(true).outcome == "败",
		"waiting in the same hex is the worse choice in the other lane")
	upper.deploy(0, Vector2i(2, 1))
	upper.choose_form("pierce")
	upper.set_opening_hold(true)
	var strike := upper.advance()
	check(not upper.held_opening and strike[0].get("form") == "穿云剑" and strike[0].damage == 4,
		"an in-range sword still strikes immediately under a hold order")


func _run_on_terrace(pack: Dictionary) -> DuelRun:
	var run := DuelRun.new()
	run.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	if run.configure(pack).ok and _reach_mountain(run):
		return run
	check(false, "reach the normal sword terrace through the original mentor dialogue")
	return null


func _first_win(pack: Dictionary) -> void:
	var run := _run_on_terrace(pack)
	if run == null or not run.select_action(DUEL_ACTION, FIRST).ok:
		check(false, "enter the formal first duel")
		return
	var board := run.duel_formation
	var active := run.snapshot()
	check(board.units[1].cell == Vector2i(4, 2) and board.learned_forms.size() == 1
		and board.learned_forms[0].id == "strike" and run.battle == null, "first duel has the actual opponent and basic technique")
	check(not board.choose_form("pierce") and not board.deploy(1, Vector2i(2, 2)) and not board.deploy(0, Vector2i(3, 3)),
		"unlearned moves, enemy placement and stone cells are rejected")
	_rejected(run, run.finish_sparring(active.run_id, FIRST), active, "early settlement")
	check(not run.can_save(), "do not save an active arrangement")
	var formation_before := board.settlement()
	var forecast := board.opening_forecast()
	check(forecast.size() == 2 and board.opening_forecast() == forecast
		and board.settlement() == formation_before and run.snapshot() == active,
		"opening forecasts leave the live board and campaign unchanged")
	var first_tick := board.advance()
	check(not first_tick.is_empty() and not board.choose_form("strike") and not board.deploy(0,Vector2i(2,2)),
		"combat locks the setup and runs its own moves")
	var second_tick := board.advance()
	check(forecast.size() == 2 and forecast[0].actions == first_tick and forecast[1].actions == second_tick
		and board.opening_forecast().is_empty(), "both displayed openers match the actual action order")
	_play_out(board)
	var settled := run.finish_sparring(active.run_id, FIRST)
	check(board.outcome == "胜" and settled.get("action_id") == SparringSession.DUEL_PASS
		and settled.get("delta", {}).get("slots") == 1 and run.state.stats.sword == active.stats.sword + 6,
		"the first auto win earns six points and spends one hour")
	check(run.state.flags.mountain_duel_won and run.state.counts.get(SparringSession.DUEL_PASS, 0) == 1
		and run.acknowledge_result().ok, "the original campaign captures the first win")
	check(run.available_actions(true).any(func(action: Dictionary) -> bool: return action.id == SparringSession.FORMATION_START and action.enabled),
		"the first 'break formation' offer opens through its original gate")
	var won := run.snapshot()
	var old := OldChapter.new()
	old.swordbook_training = run.swordbook_training
	var store := RelayStore.new()
	store.base_dir = "user://test_runs/hex-duel-%d" % OS.get_process_id()
	check(old.configure(pack).ok and store.save_session(run).ok and store.load_session(old).ok and old.snapshot() == won,
		"the former edition can read the first auto win byte for byte")


func _rematch_with_lesson(pack: Dictionary, rooted: bool) -> void:
	var old := OldChapter.new()
	old.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	var run := DuelRun.new()
	run.swordbook_training = old.swordbook_training
	if not (old.configure(pack).ok and run.configure(pack).ok and _reach_mountain(old) and _win_duel(old)
			and old.select_action("return_to_corridor").ok and old.acknowledge_result().ok and _visit_late(old, false)
			and old.rest_to_dawn(old.state.run_id, old.state.revision).ok and old.acknowledge_result().ok
			and run.restore(old.snapshot()).ok):
		check(false, "continue a real old manual victory into morning study")
		return
	if not (run.select_action(Lesson.OPEN_LESSON).ok and run.choose("choose_root" if rooted else "choose_stride").ok
			and run.continue_event().ok and run.acknowledge_result().ok and run.select_action("go_to_mountain").ok
			and run.acknowledge_result().ok and _train_sword(run, "returning_tide" if rooted else "listening_rain", 3 if rooted else 1)):
		check(false, "learn the actual stance and sword form")
		return
	var before := run.snapshot()
	if not run.select_action(DUEL_ACTION, SECOND).ok:
		check(false, "the old victory unlocks the auto rematch")
		return
	var board := run.duel_formation
	var choice := "push" if rooted else "pierce"
	check(board.units[1].cell == Vector2i(4, 1) and board.choose_form(choice)
		and board.units[0].guard_beat == int(rooted) and board.units[0].opening_steps == int(not rooted),
		"the rematch reads its opponent lane, trained form and earned stance")
	if rooted:
		check(board.deploy(0, Vector2i(3, 2)), "choose an open direction for the push")
		_play_out(board)
		check(board.outcome == "胜" and board.pushed_hexes == 1 and board.units[0].familiar_used,
			"the rooted rematch wins with a real displacement and follow-up")
	else:
		check(board.deploy(0, Vector2i(2, 1)) and board.opening_reaches(), "line up two hexes for the earned thrust")
		board.advance()
		check(board.first_form_used == "pierce" and board.units[1].hp == 6 and board.units[0].cell == Vector2i(2, 1),
			"the thrust really lands before either fighter moves")
		board.abandon()
	var receipt := run.finish_sparring(before.run_id, SECOND)
	check(receipt.get("action_id") == SparringSession.DUEL_CLOSE and receipt.get("delta", {}).get("slots") == 1
		and run.state.stats == before.stats and run.state.counts.get(SparringSession.DUEL_PASS, 0) == 1,
		"winning or ending a rematch cannot award another first-victory bonus")
	check(receipt.get("message", "").contains("回澜剑命中" if rooted else "穿云剑命中")
		and (("这回复试得胜" in receipt.get("message", "")) == rooted), "receipt states the move that actually landed and the outcome")
	var settled := run.snapshot()
	check(run.finish_sparring(before.run_id, SECOND).get("duplicate", false) and run.snapshot() == settled
		and old.restore(settled).ok and old.snapshot() == settled, "duplicate protection and older saves hold")
	if not rooted:
		check(run.acknowledge_result().ok and run.select_action(DUEL_ACTION).ok, "another rematch remains open")
		var stride := run.duel_formation
		check(stride.deploy(0, Vector2i(0, 4)), "pick a rear hex to test actual opening stride")
		stride.advance()
		check(stride.stride_used, "the earned opening stride moves twice when there is room")


func _other_sword_forms(pack: Dictionary) -> void:
	var run := _run_on_terrace(pack)
	if run == null:
		return
	var definition := run._battle_party_definition(DUEL_ACTION)
	# Check the rule effects in isolation with the actual technique definitions.
	for id: String in ["pine_wind_strike", "rising_peak_interrupt", "swift_swallow_sweep"]:
		definition.units[0].skills.append(id)
		var board := DuelRun.DuelFormation.new()
		check(board.configure(definition).ok and board.choose_form(id) and board.deploy(0, Vector2i(3, 2)),
			"set up the original technique definition: " + id)
		var strikes := board.advance()
		match id:
			"pine_wind_strike":
				check(board.guard_absorbed == 3 and board.units[0].hp == 13 and board.units[1].hp == 6, "pine wind really guards after striking")
				check(strikes[0].form == "松风剑" and strikes[0].guard_after and strikes[1].guarded == 3
					and strikes[1].guard_label == "守势", "the visual guard and the reduced hit follow the actual exchange")
			"rising_peak_interrupt":
				check(board.interrupted and board.units[0].hp == 16 and board.units[1].hp == 8, "rising peak cancels the reply")
				check(strikes.size() == 1 and strikes[0].interrupted and strikes[0].form == "挑月剑", "a cut-off reply has no enemy hit to animate")
			"swift_swallow_sweep":
				check(board.units[1].hp == 6 and board.first_form_used == id, "the sweep hits the single opponent")
				check(strikes[0].sweep_cells == [board.units[1].cell], "single combat marks only the opponent's real cell")
	var results := PackedStringArray()
	for id: String in ["strike", "pine_wind_strike"]:
		var same_tile := DuelRun.DuelFormation.new()
		check(same_tile.configure(definition).ok and same_tile.choose_form(id) and same_tile.deploy(0, Vector2i(1, 2)),
			"compare the same starting hex")
		_play_out(same_tile)
		results.append(same_tile.outcome)
	check(results == PackedStringArray(["败", "胜"]), "the earned guard turns a losing placement into a victory")
	var defended := DuelRun.DuelFormation.new()
	definition.units[0].skills.append("pierce")
	definition.obstacles.append([3, 2])
	check(defended.configure(definition).ok and defended.choose_form("pierce") and not defended.opening_reaches(),
		"the intervening stone cuts the two-hex sword line")
	check(not defended.advance().any(func(event: Dictionary) -> bool: return event.get("effect") == "pierce"),
		"a blocked line has no false thrust cue")
	var patient := DuelRun.DuelFormation.new()
	definition.obstacles.pop_back()
	var direct := DuelRun.DuelFormation.new()
	check(direct.configure(definition).ok and direct.choose_form("pierce") and direct.deploy(0, Vector2i(2, 2)),
		"set the genuine two-hex thrust")
	var lance := direct.advance()
	check(lance[0].form == "穿云剑" and lance[0].effect == "pierce"
		and direct.distance(lance[0].from, lance[0].to) == 2 and lance[0].damage == 4,
		"the real piercing cue uses its actual two-hex line and damage")
	check(patient.configure(definition).ok and patient.deploy(0, Vector2i(0, 0)), "set a real distant start")
	_play_out(patient)
	check(patient.settlement().outcome == "timeout" and patient.tick == 4, "four beats expire without inventing a first win")


func _landing_forecast(pack: Dictionary) -> void:
	var run := DuelRun.new()
	run.swordbook_training = JSON.parse_string(FileAccess.get_file_as_string(TRAINING_PATH))
	for upper: bool in [false, true]:
		var board := run.make_duel_practice(pack, upper, true)
		if board == null:
			check(false, "open each free duel layout to check the landing map")
			return
		var near := Vector2i(3, 1 if upper else 2)
		var before := board.settlement()
		var adjacent_losses := []
		for skill: Dictionary in board.learned_forms:
			board.choose_form(skill.id)
			var cells := board.preview_first_beat_landings()
			adjacent_losses.append(cells.get(near, {}).get("damage", -1))
			for row in board.board_size.y:
				for column in board.board_size.x:
					var cell := Vector2i(column, row)
					if not board.can_deploy(cell):
						check(not cells.has(cell), "occupied and forbidden tiles are omitted: %s" % cell)
						continue
					var actual := DuelRun.DuelFormation.new()
					actual.configure(board._opening_definition)
					actual.choose_form(skill.id)
					actual.deploy(0, cell)
					var hp: int = actual.units[0].hp
					actual.advance()
					check(cells.get(cell) == {"damage": hp - int(actual.units[0].hp), "guarded": actual.guard_absorbed},
						"the %s landing %s agrees with a separately played first beat" % [skill.id, cell])
			check(board.settlement() == before and board.chosen == skill.id, "scanning legal starts leaves the real board intact")
		check(adjacent_losses == ([6, 6, 6, 3] if upper else [6, 6, 0, 3]),
			"guard cuts real damage and the stone denies the push interruption on the upper lane")
		board.advance()
		check(board.preview_first_beat_landings().is_empty(), "no landing forecast after the board has started")


func _play_out(board: DuelRun.DuelFormation) -> void:
	for _beat in board.beat_limit:
		if not board.outcome.is_empty():
			break
		board.advance()
