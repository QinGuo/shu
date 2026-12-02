extends RefCounted

const Run := preload("res://addons/cultivation_mode/bridge_reflection_session.gd")
const Combat := preload("res://addons/cultivation_mode/sparring_session.gd")
const Morning := preload("res://addons/cultivation_mode/morning_lesson_session.gd")
const Partner := preload("res://addons/cultivation_mode/partner_opening_session.gd")
const LIMIT := 4
const OPEN_DRILLS := "open_companion_drills"
const ACTIONS := ["rest_practice", "go_to_mountain", "return_to_corridor", "go_to_town",
	"listening_rain", "returning_tide", "pine_wind", "rising_peak", "swift_swallow",
	"drill_with_tinglan", "drill_basket_cover"]

var offer_sparring := false
var offer_opening_lessons := false


func forecast(source: Run, steps: Array[String], keep_valid_prefix: bool = false) -> Dictionary:
	if source.state.get("phase") != "ready" or source.state.get("scene") not in ["tingyu_corridor", "back_mountain"]:
		return {}
	var branch := _fork(source)
	return _forecast(branch, steps, keep_valid_prefix) if branch != null else {}


func forecast_after_result(source: Run, steps: Array[String]) -> Dictionary:
	if source.state.get("phase") != "result" or source.state.get("scene") not in ["tingyu_corridor", "back_mountain"]:
		return {}
	var branch := _fork(source)
	if branch == null or not branch.acknowledge_result().ok:
		return {}
	return _forecast(branch, steps, false)


func rehearsal_after_plan(source: Run, steps: Array[String], encounter: String, build_rehearsal: Callable = Callable()) -> Dictionary:
	if encounter not in source.bridge_rehearsal_options():
		return {}
	var branch := _fork(source)
	if branch == null:
		return {}
	if branch.state.phase == "result" and not branch.acknowledge_result().ok:
		return {}
	var plan := _forecast(branch, steps, false)
	if plan.is_empty():
		return {}
	var rehearsal: RefCounted = build_rehearsal.call(branch, encounter) if build_rehearsal.is_valid() else branch.make_bridge_rehearsal(encounter)
	return {"battle": rehearsal, "rows": plan.rows} if rehearsal != null else {}


func _fork(source: Run) -> Run:
	var branch := source.get_script().new() as Run
	branch.swordbook_training = source.swordbook_training
	return branch if branch.configure(source.pack).ok and branch.restore(source.snapshot()).ok else null


func _forecast(branch: Run, steps: Array[String], keep_valid_prefix: bool) -> Dictionary:
	if steps.size() > LIMIT:
		return {}
	var options := _options(branch)
	var rows: Array[Dictionary] = []
	var blocked := ""
	for id: String in steps:
		if not options.has(id):
			if not keep_valid_prefix:
				return {}
			blocked = id
			break
		var option: Dictionary = options[id]
		var result := _apply(branch, option)
		if result.is_empty():
			return {}
		rows.append({"id": id, "menu": option.menu, "choice": option.choice,
			"label": option.label, "receipt": result, "energy": branch.state.stats.energy,
			"referral": option.get("referral", ""), "lesson_effect": option.get("lesson_effect", "")})
		options = _options(branch)
	var state := branch.state
	return {"rows": rows, "options": options, "blocked": blocked,
		"position": {"day": state.day, "slot": state.slot, "scene": state.scene},
		"energy": state.stats.energy}


func _options(run: Run) -> Dictionary:
	# Street errands have their own walking and dialogue choices.
	if run.state.scene == "shanxia_town":
		return {}
	var options := {}
	for action: Dictionary in run.available_actions(true):
		if not action.enabled:
			continue
		var id: String = action.id
		if id in ACTIONS or (offer_sparring and id == Combat.START and _fixed_trial_cost(run.pack.actions)):
			options[id] = {"id": id, "menu": id, "choice": "",
				"label": action.label, "duration": action.duration, "forecast": action.forecast}
		elif id == OPEN_DRILLS or (offer_opening_lessons and id in [Morning.OPEN_LESSON, Partner.PARTNER_OPEN]):
			if not _add_dialogue_options(run, id, options):
				return {}
	return options


func _add_dialogue_options(run: Run, menu: String, options: Dictionary) -> bool:
	var before := run.snapshot()
	if not run.select_action(menu).ok:
		return true
	var choices: Array = run.event_view().get("options", [])
	if not run.restore(before).ok:
		return false
	var known := ACTIONS if menu == OPEN_DRILLS else [Morning.ROOTED, Morning.STRIDE, Partner.PARTNER_LEARN]
	for choice: Dictionary in choices:
		if not choice.enabled or choice.action not in known:
			continue
		var id: String = choice.action
		var lesson: Dictionary = run.pack.actions[id]
		var option := {"id": id, "menu": menu, "choice": choice.id,
			"label": str(choice.label).get_slice(" · ", 0), "duration": lesson.duration,
			"forecast": choice.forecast}
		if menu == Morning.OPEN_LESSON:
			option.referral = "去找" + str(run.pack.characters[run.pack.actions[menu].character].name)
			option.lesson_effect = Morning.ROOT_EFFECT if id == Morning.ROOTED else Morning.STRIDE_EFFECT
		elif menu == Partner.PARTNER_OPEN:
			var stance: String = (run as Partner).partner_stance()
			option.label = "听岚练" + stance.get_slice(" · ", 0)
			option.lesson_effect = stance.get_slice(" · ", 1)
		options[id] = option
	return true


func _fixed_trial_cost(actions: Dictionary) -> bool:
	var win: Dictionary = actions[Combat.PASS]
	var leave: Dictionary = actions[Combat.CLOSE]
	for field: String in ["duration", "costs", "gains", "bonuses", "target_scene"]:
		if win[field] != leave[field] or win[field] != actions[Combat.START][field]:
			return false
	return true


func _apply(run: Run, option: Dictionary) -> Dictionary:
	var result := run.select_action(option.menu)
	if not result.ok:
		return {}
	if option.id == Combat.START:
		if not run.abandon_sparring(run.state.run_id, run.battle_operation).ok:
			return {}
	if not str(option.choice).is_empty():
		result = run.choose(option.choice)
		if not result.ok or not run.continue_event().ok:
			return {}
	var motion := run.pending_presentation()
	if not motion.is_empty() and not run.finish_presentation(motion.run_id, motion.operation_id).ok:
		return {}
	var receipt: Dictionary = run.state.last_result.duplicate(true)
	return receipt if run.acknowledge_result().ok else {}
