extends RefCounted

const DawnRest := preload("res://addons/cultivation_mode/dawn_rest_session.gd")
const Combat := preload("res://addons/cultivation_mode/sparring_session.gd")
const Morning := preload("res://addons/cultivation_mode/morning_lesson_session.gd")
const STANCES := [Morning.ROOTED, Morning.STRIDE]

var remaining: Array[String] = []
var total := 0
var lesson_revised := false
var _owner := 0
var _run_id := ""
var _reviewed := 0


func begin(session: RefCounted, steps: Array[String]) -> void:
	_owner = session.get_instance_id()
	_run_id = str(session.state.run_id)
	_reviewed = int(session.state.sequence)
	remaining.assign(steps)
	total = steps.size()
	lesson_revised = false


func clear() -> void:
	_owner = 0
	_run_id = ""
	_reviewed = 0
	remaining.clear()
	total = 0
	lesson_revised = false


func reconcile(session: RefCounted) -> void:
	if total == 0:
		return
	if session == null or session.get_instance_id() != _owner:
		clear()
		return
	var state: Dictionary = session.state
	if state.run_id != _run_id or int(state.sequence) < _reviewed:
		clear()
		return
	if state.phase not in ["result", "ready"]:
		return
	for index in range(_reviewed, state.journal.size()):
		var entry: Dictionary = state.journal[index]
		if str(entry.operation_id).begins_with(DawnRest.DAWN_PREFIX):
			continue
		var completed: String = Combat.START if entry.action_id in [Combat.PASS, Combat.CLOSE] else entry.action_id
		if remaining.is_empty():
			break
		var expected: String = remaining.front()
		if completed == expected:
			remaining.pop_front()
		elif completed in STANCES and expected in STANCES:
			lesson_revised = true
			remaining.pop_front()
	_reviewed = int(state.sequence)
	if remaining.is_empty() and state.phase == "ready":
		clear()
