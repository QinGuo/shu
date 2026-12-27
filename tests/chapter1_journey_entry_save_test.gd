extends SceneTree

## Linux: XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . --script tests/chapter1_journey_entry_save_test.gd
const Guide := preload("res://scripts/chapter1/chapter1_home_guide_overlay.gd")
const Title := preload("res://scripts/chapter1/xiake_release_title_screen.gd")
const Book := preload("res://scripts/chapter1/chapter1_save_overlay.gd")


class SampleBook extends Book:
	var records: Dictionary = {}

	func _ensure_slots_dir() -> void:
		pass

	func read_slot(idx: int) -> Dictionary:
		return records.get(idx, {})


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
	for i in 4:
		await process_frame


func _press(node: Node, key: String) -> void:
	var button := node.find_child(key, true, false) as Button
	_check(is_instance_valid(button) and button.is_visible_in_tree() and not button.disabled, key)
	if is_instance_valid(button):
		button.pressed.emit()


func _run() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1440, 900)
	root.add_child(viewport)
	var launches: Array[String] = []
	var title := Title.new()
	viewport.add_child(title)
	title.setup({
		"on_start_prologue": func() -> void: launches.append("prologue_slice"),
		"on_start_journey": func() -> void: launches.append("journey"),
		"on_start_year": func() -> void: launches.append("year"),
	})
	await _settle()
	_press(title, "ReleaseNewJourneyBtn")
	_press(title, "OnboardConfirmStartBtn")
	_press(title, "ReleaseNewJourneyBtn")
	_press(title, "OnboardStartPrologueBtn")
	_press(title, "ReleaseNewJourneyBtn")
	_press(title, "OnboardModeYearBtn")
	_press(title, "OnboardConfirmStartBtn")
	_check(launches == ["prologue_slice", "journey", "year"], "title launch callbacks")
	title.queue_free()
	await _settle()
	for dims: Vector2i in [Vector2i(1440, 900), Vector2i(960, 600), Vector2i(390, 844)]:
		viewport.size = dims
		launches.clear()
		var guide := Guide.new()
		viewport.add_child(guide)
		guide.launch_requested.connect(func(mode: String) -> void: launches.append(mode))
		guide.open_guide()
		await _settle()
		var chapters := guide.find_child("GuideTenChapters", true, false)
		_check(chapters != null and chapters.get_child_count() == 10, "guide ten chapter map")
		for key: String in ["GuideQuickStartJourneyButton", "GuideQuickStartSevenButton"]:
			var button := guide.find_child(key, true, false) as Button
			_check(viewport.get_visible_rect().encloses(button.get_global_rect()), "%s outside %s" % [key, dims])
			_press(guide, key)
		_check(launches == ["prologue_slice", "journey"], "guide launch callbacks")
		guide.queue_free()
		await _settle()

	var book := SampleBook.new()
	var before := {"scene": "tingyu_corridor", "stats": {"silver": 130, "sword": 2}, "flags": {"journey_mode": true, "journey_initiated": true}}
	var after := before.duplicate(true)
	after.stats.silver = 190
	after.scene = "back_mountain"
	after.flags.courtyard_human_won = true
	var ten := after.duplicate(true)
	ten.flags.campaign_ten_chapter = true
	ten.flags.ch0_completed = true
	book.records = {1: {"snapshot": before}, 2: {"snapshot": after}, 3: {"snapshot": ten}}
	var saved := book.records.duplicate(true)
	viewport.add_child(book)
	book.open_with_context(null, {"scenes": {"tingyu_corridor": {"label": "听雨廊"}, "back_mountain": {"label": "后山"}}})
	book._code_input.text = "draft"
	for dims: Vector2i in [Vector2i(390, 844), Vector2i(844, 390), Vector2i(1152, 720), Vector2i(390, 844)]:
		viewport.size = dims
		await _settle()
		_check(book._code_input.text == "draft", "typed code survives rotation")
		var card := book.find_child("SaveBookCard", true, false) as Control
		_check(viewport.get_visible_rect().encloses(card.get_global_rect()), "save book outside %s: %s" % [dims, card.get_global_rect()])
		for i: int in [1, 2, 3]:
			var summary := book.find_child("SaveSlotSummary_%d" % i, true, false) as Label
			var load_btn := book.find_child("LoadSlotBtn_%d" % i, true, false) as Button
			_check(summary.get_global_rect().end.x <= dims.x and load_btn.get_global_rect().end.x <= dims.x and not summary.get_global_rect().intersects(load_btn.get_global_rect()), "slot %d layout at %s" % [i, dims])
			var expected: Array = [[], ["七章速通", "第二章", "听雨廊", "松院", "130 文"], ["七章速通", "第三章", "后山", "问天剑坛", "190 文"], ["十章主线", "第二章", "后山", "青石封坊", "190 文"]][i]
			for part: String in expected:
				_check(part in summary.text, "slot %d missing %s: %s" % [i, part, summary.text])
	_check(saved == book.records, "summaries must not modify snapshots")
	_check("溪畔夜雨" in book._slot_summary({"snapshot": {"flags": {"campaign_ten_chapter": true}}}), "ten chapter start")
	_check("蜀山一年" in book._slot_summary({"snapshot": {"flags": {"year_mode_active": true, "month_mode_active": true}}}), "year")
	_check("蜀山一月" in book._slot_summary({"snapshot": {"flags": {"month_mode_active": true}}}), "month")
	_check("剑心录切片" in book._slot_summary({"snapshot": {"flags": {"slice_mode": true}}}), "slice")
	_check("正篇三日" in book._slot_summary({"snapshot": {"scene": "tingyu_corridor"}}), "legacy")
	_check("空卷" in book._slot_summary({}), "empty")
	viewport.queue_free()
	await _settle()
	print("SHU_JOURNEY_ENTRY_SAVE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
