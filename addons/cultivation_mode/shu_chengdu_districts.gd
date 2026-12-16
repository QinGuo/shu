extends RefCounted
## The release city's walkable districts and their authored gateway connections.

const SOUTHGATE := "chengdu_southgate"
const DATA := "res://assets/data/chengdu-districts.json"
const LIFE := "res://assets/data/chengdu-district-life.json"

static var _layout: Dictionary
static var _life: Dictionary

static func layout() -> Dictionary:
	if _layout.is_empty():
		_layout = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	return _layout

static func contains(scene_id: String) -> bool:
	return scene_id == SOUTHGATE or layout().districts.has(scene_id)

static func life_at(scene_id: String) -> Dictionary:
	if _life.is_empty():
		_life = JSON.parse_string(FileAccess.get_file_as_string(LIFE))
	return _life.get(scene_id, {})

static func life_event(scene_id: String) -> String:
	return "district_life_" + scene_id.trim_prefix("chengdu_")

static func life_spot(scene_id: String) -> String:
	return "district_life_open_" + scene_id.trim_prefix("chengdu_")

static func life_point(scene_id: String, values: Array) -> Vector2:
	return Vector2(float(values[0]), float(values[1])) * (1.0 if scene_id == SOUTHGATE else 2.0)

static func gates_for(scene_id: String) -> Array[Dictionary]:
	var gates: Array[Dictionary] = []
	for connection: Dictionary in layout().connections:
		if connection.from == scene_id:
			gates.append({"id": connection.forward, "target": connection.to})
		elif connection.to == scene_id:
			gates.append({"id": connection.back, "target": connection.from})
	return gates


static func path_between(start: String, destination: String) -> Array[String]:
	if not contains(start) or not contains(destination):
		return []
	var pending: Array[String] = [start]
	var previous := {start: ""}
	while not pending.is_empty():
		var district: String = pending.pop_front()
		if district == destination:
			var path: Array[String] = []
			var step := destination
			while not step.is_empty():
				path.push_front(step)
				step = previous[step]
			return path
		for gate: Dictionary in gates_for(district):
			if not previous.has(gate.target):
				previous[gate.target] = district
				pending.append(gate.target)
	return []
