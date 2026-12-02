extends "res://addons/cultivation_mode/first_trial_mode_view.gd"

const MorningLoader := preload("res://addons/cultivation_mode/morning_lesson_pack_loader.gd")
const MorningLessonSession := preload("res://addons/cultivation_mode/morning_lesson_session.gd")


func _load_catalog() -> void:
	_loader = _chapter_loader()
	super._load_catalog()


func _chapter_loader() -> RefCounted:
	return MorningLoader.new()


func _create_session(pack: Dictionary) -> RefCounted:
	if not pack.has("morning_lesson"):
		return super._create_session(pack)
	var session := MorningLessonSession.new()
	session.swordbook_training = _swordbook
	return session


func _build_goals_panel() -> PanelContainer:
	var panel := super._build_goals_panel()
	var session := _session as MorningLessonSession
	if session == null or _town_scene():
		return panel
	var day := session.lesson_day()
	if day == 0:
		return panel
	var summary := session.opening_stance()
	if summary.is_empty():
		summary = "第 %d 日起 · 回廊学晨课" % day if int(_snapshot().day) < day else "次日晨课 · 可向叶知闲请教"
	_panel_body(panel).add_child(_make_label(summary, 14, TEAL, true, "MorningLessonStatus"))
	return panel


func _build_scene_column() -> Control:
	var column := super._build_scene_column()
	var session := _session as MorningLessonSession
	if session != null and _snapshot().scene == "tingyu_corridor" and session.lesson_day() > 0:
		_scene_description.text = "叶知闲在听雨廊。循石阶下山要一时辰。"
	return column


func _choice_option_label(option: Dictionary) -> String:
	var label := super._choice_option_label(option)
	match option.action:
		MorningLessonSession.ROOTED:
			return label + "\n" + MorningLessonSession.ROOT_EFFECT
		MorningLessonSession.STRIDE:
			return label + "\n" + MorningLessonSession.STRIDE_EFFECT
	return label


func _show_choice_cancel(event_view: Dictionary) -> bool:
	return event_view.get("event_id") != MorningLessonSession.EVENT and super._show_choice_cancel(event_view)


func _build_choice_prompt(parent: VBoxContainer, event_view: Dictionary) -> void:
	super._build_choice_prompt(parent, event_view)
	if event_view.get("event_id") == MorningLessonSession.EVENT:
		parent.add_child(_make_label("只选一门，之后每场后山试剑或破阵都可用。", 14, TEAL, true, "MorningLessonScope"))
