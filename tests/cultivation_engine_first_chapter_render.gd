extends "res://tests/cultivation_engine_first_journey_review_render.gd"

const ChapterScene := preload("res://scenes/demos/cultivation_engine_v58_first_chapter.tscn")
const MORNING := "FirstChapterMorningOpen"


func _run() -> void:
	output_dir = "res://.local/qa/cultivation-engine-first-chapter"
	_parse_user_args()
	root.mode = Window.MODE_WINDOWED
	root.size = qa_size
	Engine.max_fps = 60
	DirAccess.make_dir_recursive_absolute(_absolute_output_dir())
	check(DisplayServer.get_name() != "headless", "the chapter gets a native title screen")
	test_store_dir = _allocate_store_dir()
	app = ChapterScene.instantiate()
	app.set("save_base_dir", test_store_dir)
	root.add_child(app)
	await process_frame
	await process_frame
	var late := qa_size.x < 1000
	if await _start_first_chapter() and await _first_outing_mentor(late) and await _click_sequence(["ActionButton_go_to_mountain", DONE]):
		check(await _compare_outings(late) and await _travel_planned_outing(late) and await _return_from_first_trip(late)
			and await _keep_reading(late), "the title, player-run trip, preserved record and next lesson form one playable chapter")
	else:
		check(false, "open the chapter and reach the mountain")
	_finish()


func _start_first_chapter() -> bool:
	check(not _has_control("PackContinueButton_0") and not _has_control("LibraryIntro")
		and root.gui_get_focus_owner() == app.call("ui_control", "PackStartButton_0"), "the empty title focuses new game without a false continue option")
	await _check_layout("chapter opening", ["FirstChapterTitle", "FirstChapterCover", "FirstChapterActions", "PackStartButton_0", "FirstChapterCatalog"])
	await _capture("00-title.png", "the first chapter has a full-width introduction")
	if not await _click_sequence(["FirstChapterCatalog", "PackStartButton_1"]):
		return false
	check(_audit().pack_id == "stream_study" and not _has_control(MORNING), "the alternate chapter still opens with independent state")
	if not await _click_sequence(["SwitchPackButton", "FirstChapterCatalog", "ReturnToFirstChapter", "PackStartButton_0"]):
		return false
	check(_state().day == 1 and _state().slot == 0 and _audit().pack_id == "shu_partner_opening"
		and _intent_text("HeaderTitle", "蜀 · 初次下山"), "a fresh journey arrives at the actual unmodified starting state")
	return await _click("JourneyJournalOpen") and not _has_control("FirstChapterMorningText") and await _click("JourneyJournalClose")


func _keep_reading(late: bool) -> bool:
	var arrival := "申时 · 药铺已收簿" if late else "午时 · 仍可验货"
	var route := "街西还匾" if late else "石桥交割"
	var before := _state()
	if not await _click_sequence(["ActorButton_mentor_zhixian", "ChoiceButton_write_journey_entry", "DialogContinueButton"]):
		return false
	var written := _state()
	check(_intent_text("JourneyHomeResultTitle", "初次下山 · 已记入江湖志")
		and _intent_text("JourneyHomeResultDetail", arrival) and _intent_text("JourneyHomeResultRoute", route)
		and before.stats == written.stats and before.slot == written.slot, "both branches close on their actual record without spending anything")
	await _capture("03-chapter-record.png", "one town trip ends on the named chapter record")
	if not await _click("JourneyJournalOpen"):
		return false
	check(_intent_text("JourneyReceiptHomeText", arrival) and _intent_text("FirstChapterMorningText", "第 %d 日起" % (int(written.day) + 1))
		and not _has_control(MORNING) and _state() == written, "same record and future date can be read before the lesson opens")
	await _capture("04-next-day-note.png", "history and tomorrow's opportunity share the journal")
	if not await _click_sequence(["JourneyJournalClose", "SaveButton", "SwitchPackButton"]):
		return false
	check(_intent_text("FirstChapterSave", "已有本机存档") and _has_control("PackContinueButton_0"),
		"the title now offers a real checkpoint")
	await _capture("05-continue.png", "continue has priority when the chapter is saved")
	if not await _click_sequence(["PackContinueButton_0", "ConfirmAcceptButton"]):
		return false
	check(await _wait_for_snapshot(written, 90), "continuing from the title preserves the exact inscription")
	if not await _click_sequence([DONE, DAWN, "ConfirmCancelButton", "JourneyJournalOpen"]):
		return false
	check(_state().day == written.day and not _has_control(MORNING), "canceling rest does not open tomorrow's lesson early")
	if not await _click_sequence(["JourneyJournalClose", DAWN, "ConfirmAcceptButton", DONE, "JourneyJournalOpen"]):
		return false
	var morning := _state()
	check(int(morning.day) == int(written.day) + 1 and _state().slot == 0 and _has_control(MORNING), "the actual new day opens the original mentor interaction")
	await _check_layout("actionable dawn note", ["FirstChapterMorningText", MORNING, "JourneyJournalClose"])
	await _capture("06-morning-available.png", "the journal offers direct entry into the newly available lesson")
	if not await _click(MORNING):
		return false
	check(_state().event.id == "morning_lesson" and _state().stats == morning.stats and _state().slot == morning.slot,
		"the journal opens the existing choice without charging")
	var choice := "ChoiceButton_choose_stride" if late else "ChoiceButton_choose_root"
	if not await _click_sequence([choice, "DialogContinueButton", DONE, "JourneyJournalOpen"]):
		return false
	check(_state().stats.energy == morning.stats.energy - 8 and _state().slot == 1
		and _state().flags.morning_lesson_done and not _has_control("FirstChapterMorningText")
		and _intent_text("JourneyReceiptHomeText", arrival), "the settled lesson clears its lead while the real trip remains readable")
	if not await _click_sequence(["JourneyJournalClose", "ActionButton_go_to_mountain", DONE, "ActionButton_begin_sparring"]):
		return false
	var board: Dictionary = _audit().sparring
	check(board.units[0].guarded == not late and ("活步" if late else "定桩") in board.log.back(),
		"the original lesson affects a new battle")
	return (await _click_sequence(["SparringLeave", DONE, "NewRunButton", "ConfirmAcceptButton", "JourneyJournalOpen"])
		and not _has_control("JourneyReceiptHomeText"))
