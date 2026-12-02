extends "res://scripts/formation_skirmish/hybrid_formation_mode_view.gd"

const EscortSession := preload("res://scripts/formation_skirmish/bridge_formation_session.gd")
const EscortView := preload("res://scripts/formation_skirmish/bridge_formation_view.gd")
const GuardRehearsal := preload("res://scripts/formation_skirmish/bridge_guard_rehearsal_view.gd")
const BRIDGE_EXCHANGE := "res://trunk/stone-bridge-exchange.json"

@export var bridge_opening_forecast := false
@export var staged_guard_battles := false
@export var duel_sound_effects := false
@export var bridge_bandit_models := false
@export var formal_battle_review := false
@export var formation_review_close_up := false
@export var formation_review_attack_replay := false
@export var bridge_guard_order := false
@export var bridge_guard_comparison := false
@export var bridge_basket_contact := false
@export var formal_playback_controls := false
@export var formation_beat_step := false
@export var formation_paused_beat_summary := false
@export var bridge_dialogue := false
@export var bridge_returning_tide := false
@export var bridge_placement_trial := false
@export var bridge_site_lighting := false
@export var court_illustration: Texture2D
@export var bridge_deployment_drag := false
@export var formation_native_deployment_touch := false
@export var formation_keyboard_deployment := false
@export var formal_contact_log := false
@export var formal_contact_effects := false
@export var formal_impact_feedback := false
@export var formal_companion_guard := false
@export var jiang_combat_motion := false
@export var jiang_battle_model: PackedScene
@export var bridge_combat_focus := false
@export var full_field_battles := false
@export var formation_entrance_camera := false
@export var compact_bridge_deployment := false
@export var show_guard_difference_board := false
@export var deployment_preview_picker := false
@export var bridge_push_landings := false
@export var bridge_result_highlights := false
@export var formation_live_exchange_cues := false
@export var escort_focus_nameplates := false
@export var solid_escort_basket := false
@export var bridge_opening_scene := false
@export var bridge_arrival_scene := false
@export var bridge_arrival_orders := false
@export var bridge_aftermath := false
@export var bridge_retreat_motion := false
@export var bridge_compare_retreats := false
@export var bridge_guard_result_comparison := false
@export var bridge_grounded_steps := false
@export var articulated_bandit_attacks := false
@export var bridge_cargo_history := false
@export var bridge_guard_rehearsal := false
@export var bridge_stage: Script = EscortView.BridgeStage

var _battle_audio_enabled := true


func _create_session(pack: Dictionary) -> RefCounted:
	if pack.get("id") != CHAPTER_PACK:
		return super._create_session(pack)
	var session := EscortSession.new()
	session.swordbook_training = _swordbook
	return session


func _bridge_offer(state: Dictionary) -> Dictionary:
	var offer := super._bridge_offer(state)
	if offer.get("action") == SparringSession.ESCORT_START:
		offer.label = "上桥布阵 · 1 时辰"
	return offer


func _render() -> void:
	var session := _session as EscortSession
	if session == null or session.bridge_formation == null:
		super._render()
		return
	if is_instance_valid(_formation):
		return
	var view := EscortView.new()
	_configure_bridge_view(view)
	view.enable_placement_trial = bridge_placement_trial
	view.setup(session.bridge_formation)
	view.show_bridge_approach = bridge_opening_scene and session._active_encounter == session.ESCORT_START
	if bridge_dialogue:
		view.show_bridge_arrival = bridge_arrival_scene
		var site := "center"
		if session._active_encounter == session.RELAY_START:
			site = "relay"
		elif session.state.flags.get("herb_delivery_sorted", false):
			site = "near_bank"
		_set_bridge_dialogue(view, site)
	_open_formal_formation(view, "BridgeFormation", session, session.bridge_formation)


func _set_bridge_dialogue(view: EscortView, site: String) -> void:
	var lines := _read_formation_lines(BRIDGE_EXCHANGE)
	var openings: Dictionary = lines.get("openings", {})
	var arrival_orders: Dictionary = lines.get("arrival_orders", {})
	view.court_speaker = str(lines.get("speaker", ""))
	view.court_dialogue = {"opening": str(openings.get(site, "")), "endings": lines.get("endings", {}),
		"arrival_order": str(arrival_orders.get(site, ""))}
	view.court_in_foreground = view.show_bridge_approach or view.show_bridge_arrival
	view.ask_arrival_order = view.show_bridge_arrival and bridge_arrival_orders


func _configure_bridge_view(view: EscortView) -> void:
	view.stage_script = bridge_stage
	view.bridge_aftermath = bridge_aftermath
	view.bridge_retreat_motion = bridge_retreat_motion
	view.show_guard_retreats = bridge_compare_retreats
	view.show_actual_guard_comparison = bridge_guard_result_comparison
	view.enable_opening_forecast = bridge_opening_forecast
	view.staged_exchanges = staged_guard_battles
	view.use_tinglan_model = staged_guard_battles
	view.connected_bridgehead = staged_guard_battles
	view.use_bandit_models = bridge_bandit_models
	view.articulated_bandit_attacks = articulated_bandit_attacks
	view.bridge_grounded_steps = bridge_grounded_steps
	view.enable_guard_order = bridge_guard_order
	view.show_guard_comparison = bridge_guard_comparison
	view.show_guard_difference_board = show_guard_difference_board
	view.compact_bridge_deployment = compact_bridge_deployment
	view.show_basket_contact = bridge_basket_contact
	view.focus_exchange_nameplates = escort_focus_nameplates
	view.solid_basket = solid_escort_basket
	view.enable_returning_tide = bridge_returning_tide
	view.show_push_landings = bridge_push_landings
	view.show_result_highlights = bridge_result_highlights
	view.show_cargo_history = bridge_cargo_history
	if bridge_guard_rehearsal and not view is GuardRehearsal:
		view.enable_guard_rehearsal = true
		view.guard_rehearsal_requested.connect(_open_guard_rehearsal.bind(view))
	view.enable_deployment_drag = bridge_deployment_drag
	view.focus_battlefield = bridge_combat_focus
	view.combine_deployment_previews = deployment_preview_picker
	if bridge_site_lighting:
		view.bridge_hour = _clock_position_text(_snapshot(), false)


func _open_guard_rehearsal(board: EscortView.Escort, original_result: Dictionary, source: EscortView) -> void:
	if _formation != source:
		return
	var rehearsal := GuardRehearsal.new()
	rehearsal.name = "BridgeOrderRehearsal"
	_configure_bridge_view(rehearsal)
	_configure_formation_presentation(rehearsal)
	rehearsal.bridge_hour = source.bridge_hour
	rehearsal.enable_opening_forecast = false
	rehearsal.enable_guard_order = false
	rehearsal.enable_returning_tide = false
	rehearsal.original = original_result
	if bridge_aftermath and bridge_dialogue:
		rehearsal.court_dialogue = source.court_dialogue
		rehearsal.court_speaker = source.court_speaker
		rehearsal.court_in_foreground = source.court_in_foreground
	rehearsal.setup(board)
	rehearsal.closed.connect(_return_from_guard_rehearsal.bind(rehearsal, source))
	rehearsal.original_review_requested.connect(_open_guard_source_review.bind(rehearsal, source))
	source.hide()
	source.process_mode = Node.PROCESS_MODE_DISABLED
	_formation = rehearsal
	add_child(rehearsal)


func _return_from_guard_rehearsal(rehearsal: GuardRehearsal, source: EscortView) -> void:
	if _formation != rehearsal:
		return
	remove_child(rehearsal)
	rehearsal.queue_free()
	_formation = source
	source.process_mode = Node.PROCESS_MODE_INHERIT
	source.restore_guard_rehearsal_launcher(_battle_audio_enabled)


func _open_guard_source_review(moment: Vector2i, rehearsal: GuardRehearsal, source: EscortView) -> void:
	if _formation != rehearsal:
		return
	rehearsal.hide()
	rehearsal.process_mode = Node.PROCESS_MODE_DISABLED
	_formation = source
	source.process_mode = Node.PROCESS_MODE_INHERIT
	source.restore_guard_rehearsal_launcher(_battle_audio_enabled)
	source.guard_comparison_review_closed.connect(_resume_guard_comparison.bind(rehearsal, source), CONNECT_ONE_SHOT)
	source.open_guard_comparison_review(moment)


func _resume_guard_comparison(rehearsal: GuardRehearsal, source: EscortView) -> void:
	source.hide()
	source.process_mode = Node.PROCESS_MODE_DISABLED
	_formation = rehearsal
	rehearsal.process_mode = Node.PROCESS_MODE_INHERIT
	rehearsal.restore_comparison(_battle_audio_enabled)


func _read_formation_lines(path: String) -> Dictionary:
	var lines: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return lines if lines is Dictionary else {}


func _open_formal_formation(view: FormationView, encounter: String, session: SparringSession, board: RefCounted) -> void:
	_formation = view
	view.name = encounter
	_configure_formation_presentation(view)
	view.closed.connect(_settle_formation.bind(session, board, str(_snapshot().run_id), session.battle_operation))
	_screen.hide()
	add_child(view)


func _configure_formation_presentation(view: FormationView) -> void:
	view.theme = _theme_resource
	if full_field_battles and view.focus_battlefield:
		view.battlefield_edge_hud = true
		view.thin_battle_frame = true
		view.animate_battle_entrance = formation_entrance_camera
	view.court_illustration = court_illustration
	view.enable_battle_review = formal_battle_review and view.staged_exchanges
	view.enable_review_close_up = formation_review_close_up
	view.enable_review_attack_replay = formation_review_attack_replay
	view.enable_native_deployment_touch = formation_native_deployment_touch
	view.enable_keyboard_deployment = formation_keyboard_deployment
	view.enable_playback_controls = formal_playback_controls and view.staged_exchanges
	view.enable_beat_step = formation_beat_step
	view.enable_paused_beat_summary = formation_paused_beat_summary
	view.enable_contact_log = formal_contact_log
	view.show_contact_effects = formal_contact_effects
	view.impact_feedback = formal_impact_feedback
	view.live_exchange_cues = formation_live_exchange_cues
	view.animate_companion_guard = formal_companion_guard
	view.use_jiang_motion = jiang_combat_motion and view.staged_exchanges
	view.jiang_battle_model = jiang_battle_model
	if view.staged_exchanges and duel_sound_effects:
		view.use_battle_audio = true
		view.battle_audio_enabled = _battle_audio_enabled
		view.battle_audio_toggled.connect(_set_battle_audio)


func _set_battle_audio(enabled: bool) -> void:
	_battle_audio_enabled = enabled


func _input(event: InputEvent) -> void:
	var session := _session as EscortSession
	if _formation is EscortView or (is_instance_valid(_formation) and session != null and session._battle_active()):
		# Only the visible withdrawal button can close a live escort.
		if event is InputEventKey and event.keycode == KEY_ESCAPE:
			if event.pressed:
				_formation.cancel_deployment_drag()
			get_viewport().set_input_as_handled()
		return
	super._input(event)


func _settle_formation(session: SparringSession, board: RefCounted, run_id: String, operation: String) -> void:
	if not is_instance_valid(_formation) or _session != session or session.battle_operation != operation or _snapshot().run_id != run_id:
		return
	board.abandon()
	var result := session.finish_sparring(run_id, operation)
	if not result.ok:
		_formation.show_settlement_error(str(result.reason))
		return
	_close_formation()
	_set_status(str(result.message))
	_render()
