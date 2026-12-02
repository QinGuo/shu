extends "res://addons/cultivation_mode/save_store.gd"

const Loader = preload("res://addons/cultivation_mode/tray_mark_pack_loader.gd")
const SparringSession = preload("res://addons/cultivation_mode/sparring_session.gd")
const JourneySession = preload("res://addons/cultivation_mode/journey_home_session.gd")
const EscortCoverSession = preload("res://addons/cultivation_mode/escort_cover_session.gd")
const BridgeReflectionSession = preload("res://addons/cultivation_mode/bridge_reflection_session.gd")
const MorningLessonSession = preload("res://addons/cultivation_mode/morning_lesson_session.gd")
const RiverTagSession = preload("res://addons/cultivation_mode/river_tag_session.gd")
const CompanionHandoffSession = preload("res://addons/cultivation_mode/companion_handoff_session.gd")
const TrayMarkSession = preload("res://addons/cultivation_mode/tray_mark_session.gd")
const PREVIOUS_MANIFEST := "res://games/shu_bridge_escort/game.json"
const RELAY_MANIFEST := "res://games/shu_bridge_relay/game.json"
const COMPANION_MANIFEST := "res://games/shu_companion_drill/game.json"
const BOOKSTALL_MANIFEST := "res://games/shu_bookstall_notes/game.json"
const DUEL_MANIFEST := "res://games/shu_mountain_duel/game.json"
const FOLLOWUP_MANIFEST := "res://games/shu_delivery_followup/game.json"
const FORMATION_MANIFEST := "res://games/shu_formation_trial/game.json"
const DEBRIEF_MANIFEST := "res://games/shu_formation_debrief/game.json"
const EVENING_MANIFEST := "res://games/shu_evening_tray/game.json"
const JOURNEY_MANIFEST := "res://games/shu_journey_home/game.json"
const COVER_MANIFEST := "res://games/shu_escort_cover/game.json"
const BRIDGE_REFLECTION_MANIFEST := "res://games/shu_bridge_reflection/game.json"

var _loaded_packs: Dictionary = {}


func describe(pack: Dictionary) -> Dictionary:
	var current := super.describe(pack)
	if current.available:
		return current
	var source := _import_source(pack)
	if source.is_empty():
		return current
	return {"available": true, "generation": source.generation, "message": "可从《%s》续入" % source.pack.title}


func load_session(session: RefCounted) -> Dictionary:
	var source := _import_source(session.pack)
	if source.is_empty():
		return super.load_session(session)
	var previous: SparringSession
	if source.pack.has("tray_mark"):
		previous = TrayMarkSession.new()
	elif source.pack.has("companion_handoff"):
		previous = CompanionHandoffSession.new()
	elif source.pack.has("river_tag"):
		previous = RiverTagSession.new()
	elif source.pack.has("morning_lesson"):
		previous = MorningLessonSession.new()
	elif source.pack.has("bridge_reflection"):
		previous = BridgeReflectionSession.new()
	elif source.pack.has("escort_cover_training"):
		previous = EscortCoverSession.new()
	elif source.pack.has("journey_home"):
		previous = JourneySession.new()
	else:
		previous = SparringSession.new()
	if source.pack.has("journey_home"):
		previous.swordbook_training = session.swordbook_training
	var setup := previous.configure(source.pack)
	if not setup.ok:
		return _fail(str(setup.reason))
	var loaded := super.load_session(previous)
	if not loaded.ok:
		return loaded
	var migrated := previous.snapshot()
	for flag: String in session.pack.initial_flags:
		if not migrated.flags.has(flag):
			migrated.flags[flag] = session.pack.initial_flags[flag]
	var restored: Dictionary = session.restore(migrated)
	if not restored.ok:
		return _fail(str(restored.reason))
	return {"ok": true, "generation": loaded.generation, "recovered": loaded.recovered,
		"message": "已从《%s》续入 · 新版另行存档" % source.pack.title}


func _import_source(pack: Dictionary) -> Dictionary:
	if not pack.has("bridge_relay") or _scan(pack).any(func(item: Dictionary) -> bool: return item.exists):
		return {}
	var manifests := [RELAY_MANIFEST, PREVIOUS_MANIFEST] if pack.has("companion_training") else [PREVIOUS_MANIFEST]
	if pack.has("bookstall_notes"):
		manifests.push_front(COMPANION_MANIFEST)
	if pack.has("mountain_duel"):
		manifests.push_front(BOOKSTALL_MANIFEST)
	if pack.has("delivery_followup"):
		manifests.push_front(DUEL_MANIFEST)
	if pack.has("formation_trial"):
		manifests.push_front(FOLLOWUP_MANIFEST)
	if pack.has("formation_debrief"):
		manifests.push_front(FORMATION_MANIFEST)
	if pack.has("evening_tray"):
		manifests.push_front(DEBRIEF_MANIFEST)
	if pack.has("journey_home"):
		manifests.push_front(EVENING_MANIFEST)
	if pack.has("escort_cover_training"):
		manifests.push_front(JOURNEY_MANIFEST)
	if pack.has("bridge_reflection"):
		manifests.push_front(COVER_MANIFEST)
	if pack.has("morning_lesson"):
		manifests.push_front(BRIDGE_REFLECTION_MANIFEST)
	if pack.has("river_tag"):
		manifests.push_front(Loader.MANIFEST)
	if pack.has("companion_handoff"):
		manifests.push_front(Loader.RIVER_MANIFEST)
	if pack.has("tray_mark"):
		manifests.push_front(Loader.HANDOFF_MANIFEST)
	if pack.has("partner_opening"):
		manifests.push_front(Loader.TRAY_MARK_MANIFEST)
	for manifest: String in manifests:
		if not _loaded_packs.has(manifest):
			var loaded := Loader.new().load_pack(manifest)
			_loaded_packs[manifest] = loaded.pack if loaded.ok else {}
		var previous: Dictionary = _loaded_packs[manifest]
		var available := super.describe(previous)
		if available.available:
			return {"pack": previous, "generation": available.generation}
	return {}
