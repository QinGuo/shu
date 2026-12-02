extends "res://scripts/formation_skirmish/bridge_formation_session.gd"

const RELAY_LINEUP := "relay_lineup"
var _remembered_lineup: Array[Vector2i] = []


func start_new() -> Dictionary:
	var result := super.start_new()
	if result.ok:
		_remembered_lineup.clear()
	return result


func relay_lineup() -> Array[Vector2i]:
	if _remembered_lineup.is_empty() or relay_status(int(state.day)) not in ["wait_day", "ready"]:
		return []
	return _remembered_lineup.duplicate()


func remember_relay_lineup(placement: Array[Vector2i]) -> bool:
	if relay_status(int(state.day)) not in ["wait_day", "ready"] or not can_save():
		return false
	var encoded := _encode_relay_lineup(placement)
	if _decode_relay_lineup(encoded).is_empty():
		return false
	_remembered_lineup = placement.duplicate()
	return true


func snapshot() -> Dictionary:
	var result := super.snapshot()
	var placement := relay_lineup()
	if not placement.is_empty():
		result[RELAY_LINEUP] = _encode_relay_lineup(placement)
	return result


func restore(candidate: Dictionary) -> Dictionary:
	var placement: Array[Vector2i] = []
	var saved := candidate
	if candidate.has(RELAY_LINEUP):
		placement = _decode_relay_lineup(candidate[RELAY_LINEUP])
		if placement.is_empty():
			return _failure("补运记阵的落点无效。", "invalid_snapshot")
		saved = candidate.duplicate()
		saved.erase(RELAY_LINEUP)
	var result := super.restore(saved)
	if result.ok:
		_remembered_lineup = placement
	return result


func _encode_relay_lineup(placement: Array[Vector2i]) -> Array:
	var encoded := []
	for cell: Vector2i in placement:
		encoded.append([cell.x, cell.y])
	return encoded


func _decode_relay_lineup(value: Variant) -> Array[Vector2i]:
	if not value is Array or value.size() != 2 or not _encounters.has(RELAY_START):
		return []
	var definition: Dictionary = _encounters[RELAY_START].definition
	var placement: Array[Vector2i] = []
	for pair: Variant in value:
		if not pair is Array or pair.size() != 2 or not _is_integer(pair[0]) or not _is_integer(pair[1]):
			return []
		if pair[0] < 0 or pair[1] < 0 or pair[0] >= definition.width or pair[1] >= definition.height:
			return []
		var cell := Vector2i(int(pair[0]), int(pair[1]))
		if cell in placement:
			return []
		placement.append(cell)
	return placement


func _uses_formation(action_id: String) -> bool:
	return action_id in [ESCORT_START, RELAY_START]


func make_formation_rehearsal(encounter: String) -> BridgeFormation:
	if encounter not in bridge_rehearsal_options():
		return null
	var rehearsal := BridgeFormation.new()
	return rehearsal if rehearsal.configure(_battle_party_definition(encounter)).ok else null


func make_title_bridge_rehearsal(chapter: Dictionary, encounter: String) -> BridgeFormation:
	var loaded: Dictionary
	match encounter:
		ESCORT_START:
			loaded = _load_encounter(chapter, "bridge_escort", ESCORT_PATH, ESCORT_START, ESCORT_PASS, ESCORT_CLOSE)
		RELAY_START:
			loaded = _load_encounter(chapter, "bridge_relay", RELAY_PATH, RELAY_START, RELAY_PASS, RELAY_CLOSE)
		_:
			return null
	if not loaded.ok:
		return null
	var definition: Dictionary = loaded.profile.definition
	for member: Dictionary in definition.units:
		if member.id == "jiang":
			member.skills.append("push")
			break
	var rehearsal := BridgeFormation.new()
	return rehearsal if rehearsal.configure(definition).ok else null
