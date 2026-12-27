extends SceneTree

## XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . --script tests/chapter1_mentor_entry_test.gd
const Main := preload("res://scenes/chapter1.tscn")
const Book := preload("res://scripts/chapter1/chapter1_save_overlay.gd")
const Session := preload("res://scripts/chapter1/chapter1_session.gd")
const Store := preload("res://addons/cultivation_mode/save_store.gd")
const LEGACY_FINGERPRINT := "7ade9c7912b37342e14818e7ecac6d4ac9505ac9423720c1293fcbc34a6ee974"
var checks := 0
var failures := 0


func _init() -> void:
	call_deferred("_run")


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func _settle() -> void:
	for i in 5:
		await process_frame


func _click(button: Button) -> void:
	var point := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	root.push_input(motion, true)
	await process_frame
	var target := root.gui_get_hovered_control()
	_check(target == button, "expected %s at %s but hit %s" % [button.name, point, target])
	for held: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = point
		click.global_position = point
		click.pressed = held
		root.push_input(click, true)
		await process_frame
	await _settle()


func _test_launch(route: String) -> void:
	var ten := route == "ten"
	var view = Main.instantiate()
	var dir := "user://test_runs/mentor_%s_%d" % [route, Time.get_ticks_usec()]
	view.save_base_dir = dir
	view.save_slots_dir = dir + "/slots"
	view.city_save_prefix = dir + "/city"
	view.legacy_path = dir + "/legacy.json"
	root.add_child(view)
	await _settle()
	view._open_home_guide(0)
	await _settle()
	var key := "GuideQuickStartJourneyButton" if ten else "GuideQuickStartSevenButton"
	var launch := view._home_guide_overlay.find_child(key, true, false) as Button
	await _click(launch)
	var story = view._story_theatre_overlay
	var expected := "story_ch0_teahouse_open" if ten else "story_shushan_initiation"
	_check(is_instance_valid(story) and story._scene_id == expected, "guide must open " + expected)
	if not is_instance_valid(story):
		view.queue_free()
		await _settle()
		return
	_check(view._session.is_journey_mode() and bool(view._session.state.flags.campaign_ten_chapter) == ten, "route flag")
	if not ten:
		for step in 20:
			if story._typing_done and story._beat_idx == story._beats.size() - 1:
				break
			story._advance_or_finish_typing()
		await _settle()
		var choice := story.find_child("StoryChoiceBtn_3", true, false) as Button
		_check(is_instance_valid(choice) and choice.visible and not choice.disabled, "herbalist choice")
		if is_instance_valid(choice):
			choice.pressed.emit()
		await _settle()
		var before: Dictionary = view._snapshot()
		_check(before.flags.journey_initiated and before.flags.mentor_lesson_heard and before.scene == "tingyu_corridor", "after initiation")
		var actor := view.find_child("ActorButton_mentor_zhixian", true, false) as Button
		_check(is_instance_valid(actor) and actor.is_visible_in_tree() and not actor.disabled, "mentor must be clickable")
		var action: Dictionary = view._character_action("mentor_zhixian")
		_check(action.get("id") == "journey_mentor_tip" and action.get("enabled", false), "mentor action: %s" % action)
		if route == "actor":
			_check_legacy(view._current_pack(), before, dir)
			if is_instance_valid(actor):
				await _click(actor)
		else:
			# Drive the movement layer to the actor, then send E through the viewport.
			var walker = view.find_child("XiakeScenicWalkerLayer", true, false)
			walker._start_walk_to_screen(actor.get_global_rect().get_center())
			for step in 160:
				if walker._prompt_pill.visible:
					break
				await create_timer(0.025).timeout
			_check(walker._prompt_pill.is_visible_in_tree() and "叶知闲" in walker._prompt_pill.text, "nearby mentor prompt")
			var key_event := InputEventKey.new()
			key_event.keycode = KEY_E
			key_event.pressed = true
			root.push_input(key_event, true)
			await _settle()
		var after: Dictionary = view._snapshot()
		_check(after.phase == "event" and after.event.get("id") == "mentor_tip", "%s opens mentor_tip, got %s / %s" % [route, after.phase, after.event])
		_check(after.counts.get("journey_mentor_tip", 0) == 1 and before.stats == after.stats and before.slot == after.slot, "one free approach")
	view.queue_free()
	await _settle()


func _check_legacy(pack: Dictionary, snapshot: Dictionary, dir: String) -> void:
	# A synthetic prior-version snapshot, with no new lesson or review flags.
	var old := snapshot.duplicate(true)
	for key: String in ["journey_mentor_seen", "courtyard_review_pending", "courtyard_story_pending", "courtyard_workshop_duel_pending", "courtyard_story_complete"]:
		old.flags.erase(key)
	var expected := old.duplicate(true)
	var legacy := Session.new()
	legacy.configure(pack)
	legacy.pack = legacy.pack.duplicate(true)
	legacy.pack._fingerprint = LEGACY_FINGERPRINT
	legacy.state = old.duplicate(true)
	var store := Store.new()
	store.base_dir = dir + "/legacy-checkpoint"
	var fresh := Session.new()
	fresh.configure(pack)
	_check(store.save_session(legacy).ok and store.load_session(fresh).ok, "load previous checkpoint fingerprint")
	_check(fresh.state == snapshot, "checkpoint only adds default flags")
	var bundle := Book.export_dual_city_bundle(legacy)
	var code := Book.encode_save_code(old, bundle)
	var decoded := Book.decode_save_code(code, pack)
	# Godot JSON turns all numbers into floats. Compare encoded data in JSON space,
	# then verify the session restores integral values as well as the missing flags.
	var serialized_snapshot: Dictionary = JSON.parse_string(JSON.stringify(old))
	var serialized_bundle: Dictionary = JSON.parse_string(JSON.stringify(bundle))
	_check(decoded.ok and decoded.snapshot == serialized_snapshot, "SHU1 snapshot")
	_check(decoded.ok and decoded.chronicles == serialized_bundle, "SHU1 chronicles")
	_check(decoded.ok and fresh.restore(decoded.snapshot).ok and fresh.state == snapshot, "SHU1 restored state")
	var book := Book.new()
	book.save_slots_dir = dir + "/legacy-volume"
	book._pack = pack
	var selected: Array[Dictionary] = []
	book.snapshot_restored.connect(func(snap: Dictionary, _label: String) -> void: selected.append(snap))
	_check(book.write_slot(1, old, bundle).ok, "volume write")
	book._on_load_slot(1)
	_check(selected.size() == 1 and selected.front() == serialized_snapshot, "legacy volume contents")
	_check(book.last_restored_chronicles == serialized_bundle, "legacy volume chronicles")
	_check(selected.size() == 1 and fresh.restore(selected.front()).ok and fresh.state == snapshot, "volume restored state")
	_check(old == expected, "legacy source unchanged")
	book.free()


func _run() -> void:
	for route: String in ["ten", "actor", "nearby"]:
		await _test_launch(route)
	print("SHU_MENTOR_ENTRY: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
