extends "res://addons/cultivation_mode/first_chapter_mode_view.gd"


func _fill_journal_leads(content: VBoxContainer, state: Dictionary) -> void:
	super._fill_journal_leads(content, state)
	if not _has_case() or not _town_scene() or not _asked_to_look(state):
		return
	var window: Dictionary = _encounter().event_window
	if state.flags[window.resolved_flag] or _route_walks.window_position(state, window) != WalksContract.WindowPosition.OPEN:
		return
	var general := content.get_node_or_null("JourneyLeadTown")
	if general != null:
		content.remove_child(general)
		general.queue_free()
	var closing := _clock_position_text({"day": int(window.day), "slot": int(window.last_slot)}, true)
	var card := _journal_entry(content, "午时验货", "药铺收货至%s。所见可带回药铺对照。" % closing, "NoonJournalPending")
	content.move_child(card, 0)
	if _fill_noon_evidence(card, state, true):
		var needed := _required_understanding()
		if int(state.stats.understanding) < needed:
			if _book_fits(state, window, needed):
				_add_journal_route(card, "liu_zhiheng", "去书铺校记", state)
			else:
				card.add_child(_make_label("校记已赶不上收簿，可回药铺逐匾复核。", 15, MUTED_INK, true, "NoonJournalDeadline"))
	_add_journal_route(card, "su_ahe", "回药铺找苏阿禾", state)


func _fill_journal_records(content: VBoxContainer, state: Dictionary) -> void:
	super._fill_journal_records(content, state)
	if not _has_case():
		return
	var receipts := _case_receipts(state)
	var receipt: Dictionary = receipts.get(SORT_ACTION, receipts.get(REVIEW_ACTION, {}))
	var window: Dictionary = _encounter().event_window
	var missed := _asked_to_look(state) and _route_walks.window_position(state, window) == WalksContract.WindowPosition.AFTER
	if receipt.is_empty() and not missed:
		return
	# Replace the empty-page note if the town receipt is the first record in the journal.
	if content.get_child_count() == 1 and content.get_child(0) is Label:
		content.get_child(0).queue_free()
	var title := "午时验货 · 已收簿" if receipt.is_empty() else "午时验货 · " + str(receipt.action_label)
	var detail := "验货未办完，药铺已经收簿。" if receipt.is_empty() else (
		_clock_position_text(receipt.after, true) + "\n" + str(receipt.message))
	var card := _journal_entry(content, title, detail, "NoonJournalRecord")
	_fill_noon_evidence(card, state, false)
	if not state.flags.escort_resolved and not receipt.is_empty() and receipts.has("read_bridge_post"):
		card.add_child(_make_label((_session as SparringSession).escort_briefing(), 15, TEAL, true, "NoonJournalDispatch"))


func _fill_noon_evidence(card: VBoxContainer, state: Dictionary, pending: bool) -> bool:
	var complete := true
	var receipts := _case_receipts(state)
	for clue: Dictionary in _journal_content.clues:
		var id: String = clue.marker
		var marker := _route_walks.interaction(_current_pack(), id)
		var reading := _read_clue(marker, clue, receipts)
		if reading.is_empty():
			complete = false
			if pending:
				var lead: Dictionary = CLUE_LEADS[id]
				card.add_child(_make_label(lead.empty, 15, MUTED_INK, true, "NoonJournalUnread_" + id))
				_add_journal_route(card, id, lead.route, state)
		else:
			card.add_child(_make_label(str(marker.label) + " · " + reading, 15, INK, true, "NoonJournalEvidence_" + id))
	if complete and pending:
		card.add_child(_make_label(_journal_content.labels.inference_text, 15, TEAL, true, "NoonJournalInference"))
	return complete
