extends "res://addons/cultivation_mode/knot_practice_mode_view.gd"

const RosterSession := preload("res://addons/cultivation_mode/skill_roster_session.gd")
const ROSTER_BUTTON := "SwordManualRoster"
const GO_TO_MOUNTAIN := "go_to_mountain"
const OPEN_DRILLS := "open_companion_drills"

var _roster_open := false
var _roster_encounter := SparringSession.START


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("bridge_reflection"):
		return super._create_session(pack)
	var session := RosterSession.new()
	session.swordbook_training = _swordbook
	return session


func _manual_title() -> String:
	return "招式名册" if _roster_open else super._manual_title()


func _add_manual_page_links(heading: HBoxContainer) -> void:
	if not _session is RosterSession or _in_trial or _snapshot().phase != "ready":
		return
	var button := _make_button("回剑式" if _roster_open else "招式名册", ROSTER_BUTTON, _toggle_roster)
	button.custom_minimum_size = Vector2(136, 48)
	button.focus_mode = Control.FOCUS_ALL
	heading.add_child(button)


func _toggle_roster() -> void:
	_roster_open = not _roster_open
	_draw_manual(ROSTER_BUTTON)


func _close_manual(restore_focus: bool = true) -> void:
	_roster_open = false
	_roster_encounter = SparringSession.START
	super._close_manual(restore_focus)


func _build_manual_body(page: VBoxContainer) -> void:
	if not _roster_open:
		super._build_manual_body(page)
		return
	var roster := (_session as RosterSession).skill_roster()
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 10)
	page.add_child(tabs)
	var active: Dictionary = roster[0]
	for field: Dictionary in roster:
		var tab := _make_button(field.title, "Roster_" + field.id, _select_roster_encounter.bind(field.id))
		tab.custom_minimum_size = Vector2(120, 46)
		tab.focus_mode = Control.FOCUS_ALL
		tabs.add_child(tab)
		if field.id == _roster_encounter:
			active = field
			tab.add_theme_stylebox_override("normal", _panel_style(Color("#dfe8dc"), TEAL, 6, 2))
	page.add_child(_make_label(active.goal, 16, MUTED_INK, true))
	var lineup := HBoxContainer.new()
	lineup.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lineup.add_theme_constant_override("separation", 16)
	page.add_child(lineup)
	var available := {}
	for action: Dictionary in _session.available_actions():
		available[action.id] = action
	for member: Dictionary in active.members:
		lineup.add_child(_roster_member(member, available))
	_add_roster_action(page, available.get(GO_TO_MOUNTAIN, {}), "RosterGoMountain")


func _roster_member(member: Dictionary, available: Dictionary) -> Control:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _panel_style(Color("#ede7d4"), Color("#b7ab8f"), 6, 1, 16))
	var details := VBoxContainer.new()
	details.add_theme_constant_override("separation", 9)
	card.add_child(details)
	details.add_child(_make_label(member.name, 23, INK, false))
	details.add_child(_make_label("上阵招式 · " + "、".join(member.known), 17, TEAL, true, "RosterKnown_" + member.id))
	if member.lessons.is_empty():
		return card
	details.add_child(_make_label("待习", 15, MUTED_INK, false))
	var drills := false
	for lesson: Dictionary in member.lessons:
		var cost := "%s · %d%s" % [_stat_changes_text(lesson.costs, false), lesson.duration, _clock_unit()]
		var text := "%s · %s" % [lesson.label, cost]
		if lesson.id in PRACTICES:
			var button := _make_button(text, "RosterLesson_" + lesson.id, _open_roster_lesson.bind(lesson.id))
			button.custom_minimum_size.y = 40
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.focus_mode = Control.FOCUS_ALL
			details.add_child(button)
		else:
			drills = true
			details.add_child(_make_label(text + "\n" + lesson.description, 16, INK, true, "RosterLesson_" + lesson.id))
	if drills and _snapshot().scene == "back_mountain":
		_add_roster_action(details, available.get(OPEN_DRILLS, {}), "RosterCompanionDrills")
	return card


func _add_roster_action(parent: VBoxContainer, action: Dictionary, control_id: String) -> void:
	if action.is_empty():
		return
	var button := _make_button(action.label, control_id, _run_roster_action.bind(action.id), not action.enabled)
	button.custom_minimum_size.y = 44
	button.focus_mode = Control.FOCUS_ALL
	parent.add_child(button)
	if not action.enabled:
		parent.add_child(_make_label(action.reason, 15, CINNABAR, true))


func _select_roster_encounter(encounter: String) -> void:
	_roster_encounter = encounter
	_draw_manual("Roster_" + encounter)


func _open_roster_lesson(practice: String) -> void:
	_roster_open = false
	_select_practice(practice)


func _run_roster_action(id: String) -> void:
	if _roster_open and is_instance_valid(_manual) and not _input_busy and _confirmation.is_empty():
		for action: Dictionary in _session.available_actions():
			if action.id == id and action.enabled:
				_run_action(id)
				return
