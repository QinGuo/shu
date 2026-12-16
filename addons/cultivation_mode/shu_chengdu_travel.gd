extends RefCounted
## Shared map destinations for the release city. Their points stay in world space.

const SCENE := "chengdu_southgate"
const LAYOUT := "res://assets/data/chengdu-first-street-layout.json"
const VISITED_PREFIX := "chengdu_visited_"
const DISCOVERY_RANGE := 62.0
const LANDMARKS := [
	{"id": "bench", "interaction": "opera_bench"},
	{"id": "herb", "interaction": "street_herb_apprentice"},
]
const RECEIPT_STOPS := {
	"dock_exit": "bridge", "opera_goods": "bridge", "dock_keeper": "tea",
	"opera_bench": "bench", "street_herb_apprentice": "herb",
	"street_book_seller": "street", "opera_door": "junction",
}


static func stops(pack: Dictionary) -> Dictionary:
	var city: Dictionary = pack.get("walks", {}).get("scenes", {}).get(SCENE, {})
	var interactions: Dictionary = city.get("interactions", {})
	if not interactions.has("opera_bench"):
		return {}
	var layout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT))
	var result := {}
	for item: Dictionary in layout.stops:
		result[item.id] = item.duplicate()
	for landmark: Dictionary in LANDMARKS:
		var item: Dictionary = interactions.get(landmark.interaction, {})
		if not item.is_empty():
			result[landmark.id] = {"id": landmark.id, "label": item.label, "point": item.position}
	return result


static func point(at: Array) -> Vector2:
	return Vector2(float(at[0]), float(at[1]))


static func visit_key(id: String) -> String:
	return VISITED_PREFIX + id


static func nearby(at: Vector2, stop: Dictionary, navigation: RefCounted) -> bool:
	var target := point(stop.point)
	return at.distance_squared_to(target) <= DISCOVERY_RANGE * DISCOVERY_RANGE and navigation.clear_segment(at, target)


static func visited(snapshot: Dictionary, destinations: Dictionary, navigation: RefCounted) -> Dictionary:
	var result := {}
	var flags: Dictionary = snapshot.flags
	var at := point(snapshot.exploration.positions[SCENE])
	for id: String in destinations:
		if flags.get(visit_key(id), false) or nearby(at, destinations[id], navigation):
			result[id] = true
	# Old checkpoints already carry evidence of specific interactions and entries.
	for receipt: Dictionary in snapshot.receipts.values():
		var id := str(RECEIPT_STOPS.get(receipt.get("interaction_id", ""), ""))
		if id.is_empty():
			if receipt.get("action_id", "") == "opera_back":
				id = "junction"
			elif receipt.get("action_id", "") in ["visit_chengdu", "quay_to_city", "ferry_leave"]:
				id = "bridge"
		if destinations.has(id):
			result[id] = true
	return result
