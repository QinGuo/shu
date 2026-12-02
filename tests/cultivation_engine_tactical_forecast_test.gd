extends "res://tests/cultivation_engine_sparring_test.gd"


func _run() -> void:
	var loaded: Dictionary = LoaderScript.new().load_pack("res://games/shu_sparring/game.json")
	check(loaded.ok, "the retained encounter loads")
	if loaded.ok:
		town = loaded.pack
		_test_walk_projection()
		_test_skill_projection()
	_finish()


func _test_walk_projection() -> void:
	var session := _mountain()
	check(session.select_action(SparringSession.START).ok, "open a regular training encounter")
	var battle := session.battle
	var initial := battle.snapshot()
	var baseline := battle.forecast_round()
	check(baseline.ok and baseline.objective_hp == 6 and baseline.damage.objective == 6, "the initial threat forecasts actual basket damage")
	var step := battle.forecast_round("jiang", "move", [3, 2])
	check(step.ok and step.objective_hp == 12 and step.damage.get("jiang", 0) > 0, "blocking trades risk to Jiang for the basket")
	check(step.action_events[0].path.back() == [3, 2] and step.plans[0].path.size() < baseline.plans[0].path.size(),
		"the forecast includes the chosen route and the opponent's shortened path")
	check(not battle.forecast_round("jiang", "move", [3, 1]).ok and battle.snapshot() == initial,
		"successful and refused forecasts leave the entire live state unchanged")
	check(battle.move_unit("jiang", [3, 2]).ok and battle.snapshot().plans == step.plans,
		"the applied move uses the exact previewed paths and cells")
	_compare_round(battle, step)


func _test_skill_projection() -> void:
	var session := _mountain()
	check(session.select_action("returning_tide").ok, "start the registered pushing practice")
	var cue := session.pending_presentation()
	check(session.finish_presentation(cue.run_id, cue.operation_id).ok and session.acknowledge_result().ok, "finish the registered pushing practice")
	check(session.select_action(SparringSession.START).ok, "open the trained encounter")
	var battle := session.battle
	check(battle.move_unit("jiang", [3, 2]).ok, "stand beside the blocking opponent")
	var before := battle.snapshot()
	var push := battle.forecast_round("jiang", "push", [4, 2])
	var shift: Array = push.action_events.filter(func(event: Dictionary) -> bool: return event.type == "push")
	check(push.ok and shift.size() == 1 and shift[0].to == [6, 2], "preview the applied two-cell displacement")
	check(push.plans[0].origin == [6, 2] and push.plans[0].path == [[6, 2]], "displacement also updates the next attack plan")
	check(battle.snapshot() == before, "preview does not spend the skill or change revision")
	check(battle.use_skill("jiang", "push", [4, 2]).ok and battle.snapshot().plans == push.plans,
		"actual push gives the exact enemy plans seen in the forecast")
	_compare_round(battle, push)
	var last_round := battle.forecast_round()
	_compare_round(battle, last_round)
	check(not battle.forecast_round().ok, "the forecast closes with the encounter")


func _compare_round(battle: RefCounted, forecast: Dictionary) -> void:
	var resolved: Dictionary = battle.end_round()
	var after: Dictionary = battle.snapshot()
	var damage := {}
	for event: Dictionary in resolved.events:
		if event.type == "damage":
			var id: String = event.target_id
			damage[id] = int(damage.get(id, 0)) + int(event.amount)
	check(resolved.ok and after.objective.hp == forecast.objective_hp and damage == forecast.damage and after.outcome == forecast.outcome,
		"round damage, basket endurance and terminal outcome match the visible forecast")


func _finish() -> void:
	print("CULTIVATION_ENGINE_TACTICAL_FORECAST_TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
