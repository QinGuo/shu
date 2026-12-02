extends "res://addons/cultivation_mode/combat_status_mode_view.gd"


func _init() -> void:
	super._init()
	_planner.offer_opening_lessons = true


func _add_plan_arrival(column: VBoxContainer, position: Dictionary) -> void:
	if not _snapshot().flags.get("journey_home_recorded", false):
		super._add_plan_arrival(column, position)


func _route_arrival(content: VBoxContainer, state: Dictionary, at: Dictionary, label: String) -> Label:
	if state.flags.get("journey_home_recorded", false):
		return null
	return super._route_arrival(content, state, at, label)


func _build_result_content(parent: VBoxContainer, state: Dictionary) -> void:
	super._build_result_content(parent, state)
	if _route.lesson_revised and state.last_result.get("action_id") in DayRoute.STANCES:
		var note := _make_label("随行笺已按这次所学重排后续功课。", 15, TEAL, true, "DayRouteLessonRevised")
		parent.add_child(note)
		parent.move_child(note, parent.get_node("ResultContinueButton").get_index())
