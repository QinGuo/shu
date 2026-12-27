extends SceneTree

## Run with an isolated XDG_DATA_HOME. These are actual encounter boards and controller turns.
const Rules := preload("res://scripts/chapter1/wentian_boss_rules.gd")
const Review := preload("res://scripts/formation_skirmish/formation_review.gd")
var checks := 0
var failures := 0
var view
var session
var form
var board
var ctrl


func _init() -> void:
	call_deferred("_run")


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _until_input() -> void:
	for i in 200:
		await create_timer(0.04).timeout
		if ctrl.turn_phase() == "player_input":
			return
	_check(false, "player turn did not start")


func _begin(separate := false, advanced := false) -> void:
	session.state.day = 2
	session.state.scene = "mountain_gate"
	if advanced:
		session.state.stats.sword = 18
		session.state.flags.equip_temper_sword_3 = true
		session.state.flags.month_style_tingyu_unlocked = true
		session.state.flags.equip_style_tingyu = true
	_check(session.select_action("begin_wentian_boss_trial").ok, "start formal altar battle")
	board = session.wentian_boss_board
	view._open_wentian_boss_view(board, true)
	await process_frame
	await process_frame
	form = view._formation
	ctrl = form.get_node("Hd2dManualTacticsController")
	if separate:
		_check(board.deploy(1, Vector2i.ZERO), "companion deploys away from the target")
	if advanced:
		_check(board.deploy(0, Vector2i(2, 1)), "can start near the northern sword stone")
	_check(board.activated_cells.is_empty() and not board.sanctum_active, "deployment neither starts nor consumes the mechanism")
	form._start.pressed.emit()
	await _until_input()
	ctrl.set_battle_speed(2.0)
	var h: Dictionary = ctrl.hud_state().wentian
	_check(h.phase == 1 and h.stones == 2 and h.locked and h.damage == 12 and h.protected, "opening threat, two stones and stance")
	_check(h.target == 0 and h.cells == [board.units[0].cell] and h.in_danger, "lock follows final deployment, not a hard-coded coordinate")
	_check(ctrl.predict_enemy_intent(h.boss).cells == h.cells and ctrl.compute_enemy_threat_cells(h.boss) == h.cells and ctrl._tactical_grid().get_locked_cells() == h.cells, "forecast and board agree")
	_check(board.tick == 0 and form._review_rows.is_empty() and ctrl.active_hero_index() == 0, "players can act before execution")


func _leave() -> void:
	session.cancel_wentian_boss()
	view._close_formation()
	await process_frame
	await process_frame


func _events(kind: String) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for row in form._review_rows:
		for ev in row.events:
			if ev.get("wentian", "") == kind:
				found.append(ev)
	return found


func _resolve_round() -> void:
	ctrl.end_hero_turn_with_meditation()
	_check(ctrl.active_hero_index() == 1 and board.tick == 0, "second disciple can still react")
	ctrl.end_hero_turn_with_meditation()
	await _until_input()
	_check(board.tick == 1, "only one enemy phase")


func _check_guard_or_hit(separate: bool) -> int:
	await _begin(separate)
	_check(ctrl.hud_state().wentian.guarded != separate, "adjacent support matches deployment")
	await _resolve_round()
	var strikes := _events("hit" if separate else "guard")
	_check(strikes.size() == 1, "exactly one strike resolves the red tile")
	var damage := -1
	if not strikes.is_empty():
		var e: Dictionary = strikes[0]
		damage = e.damage
		_check(e.index == 2 and e.target == 0 and e.locked_target == 0 and e.locked_cells == [e.to] and e.lock_damage == 12, "actual victim and impact match warning")
		_check(e.get("partner_index", -1) == (-1 if separate else 1), "guard is credited to the actual companion")
		_check(e.get("guarded", 0) == (0 if separate else 4), "guard amount in review")
	_check(not ctrl.hud_state().wentian.locked and ctrl.get_all_locked_danger_cells().is_empty(), "no duplicate charge on turn two")
	for row in form._review_rows:
		for ev in row.events:
			if ev.index == 2:
				_check(ev.has("wentian"), "boss cannot take a substitute action")
	await _leave()
	return damage


func _check_manipulation() -> void:
	await _begin()
	var opening: Dictionary = ctrl.hud_state().wentian
	var origin: Vector2i = board.units[0].cell
	var safe := Vector2i(0, 2)
	var by_stone := Vector2i(1, 1)
	_check(safe in ctrl.reachable_cells() and by_stone in ctrl.reachable_cells(), "both retreat and stone route are reachable")
	_check(ctrl.execute_cell_click(safe), "step off the locked tile")
	await _until_input()
	var moved: Dictionary = ctrl.hud_state().wentian
	_check(moved.cells == [origin] and not moved.in_danger and moved.occupant == -1, "fixed telegraph does not chase")
	_check(ctrl._tactical_grid().get_locked_cells() == [origin] and ctrl.undo_hero_move(), "movement undo while original tile stays red")
	_check(ctrl.hud_state().wentian == opening and form._review_rows.is_empty(), "movement undo restores danger")
	# Check capped healing on a known, partially injured pair.
	board.units[0].hp -= 1
	board.units[1].hp -= 6
	ctrl.capture_turn_snapshot()
	var before: Array = board.units.duplicate(true)
	for i in 2:
		_check(ctrl.execute_cell_click(by_stone), "trigger northern stone from adjacent tile")
		await _until_input()
		var stones := _events("stone_break")
		_check(stones.size() == 1 and stones[0].heals == {0: 1, 1: 3} and stones[0].damage == 5, "stone event records capped HP gained and actual damage")
		_check(board.units[0].hp == before[0].hp + 1 and board.units[1].hp == before[1].hp + 3 and board.units[2].hp == before[2].hp - 5, "stone event and rules agree")
		_check(ctrl.hud_state().wentian.stones == 1 and not ctrl.hud_state().wentian.locked and ctrl._tactical_grid().get_locked_cells().is_empty(), "stone consumes exactly one warning")
		var repeats: Array[Dictionary] = []
		_check(not board.trigger_arena_mechanism(Vector2i(2, 1), 0, repeats) and repeats.is_empty(), "each stone is single use")
		_check(not ctrl.undo_hero_move() and ctrl.undo_turn_snapshot(), "stone requires a full turn undo")
		_check(ctrl.hud_state().wentian == opening and board.units == before and board.activated_cells.is_empty(), "undo restores stone, HP, guards and telegraph")
		_check(form._review_rows.is_empty() and ctrl.get_battle_report().charge_breaks == 0 and ctrl._tactical_grid().get_locked_cells() == [origin], "undo clears spent action, recoveries and break count")
	_check(ctrl.execute_cell_click(safe), "commit to getting clear")
	await _until_input()
	await _resolve_round()
	var misses := _events("dodge")
	_check(misses.size() == 1 and misses[0].locked_target == 0 and misses[0].to == origin and misses[0].index == 2, "dodge recorded at original, now empty tile")
	_check(ctrl.has_status(2, "flaw") and ctrl.get_battle_report().lock_dodges == 1, "an evaded charge actually exposes the boss")
	_check(ctrl.hud_state().wentian.result == "dodge", "HUD remembers the resolved action")
	await _leave()


func _check_automatic(advanced: bool) -> void:
	await _begin(false, advanced)
	if advanced:
		var initial: Array = board.units.duplicate(true)
		var h: Dictionary = ctrl.hud_state().wentian
		_check(ctrl.hud_state().style_id == "style_tingyu", "advanced loadout uses Tingyu")
		ctrl.select_skill("sig_tingyu_flurry")
		_check(ctrl.execute_cell_click(board.units[2].cell), "high-power opener targets the boss")
		await _until_input()
		_check(board.boss_phase == 2 and board.units[2].hp == h.floor_hp and board.wentian_unlocked, "high burst cannot skip the second stance")
		_check(_events("break").size() == 1 and ctrl.get_battle_report().charge_breaks == 1, "flank interrupts this warning exactly once")
		_check(ctrl.undo_turn_snapshot() and board.units == initial and ctrl.hud_state().wentian == h, "undo restores exact pre-awakening units and marker")
		_check(board.boss_phase == 1 and not board.wentian_unlocked and board.form("wentian_sever_illusion").is_empty() and not ctrl.wentian_sword_unlocked, "undo removes only the art acquired in that turn")
	ctrl.set_auto_pilot(true)
	for i in 280:
		await create_timer(0.2).timeout
		if ctrl.turn_phase() == "idle":
			break
	print("WENTIAN_AUTO advanced=%s outcome=%s rounds=%d beats=%d" % [advanced, board.outcome, ctrl._manual_round, form._review_rows.size()])
	_check(board.outcome == "胜" and ctrl.turn_phase() == "idle", "auto pilot can win using this loadout")
	_check(board.boss_phase == 2 and board.wentian_unlocked, "automatic victory passes the awakening")
	var phases := {}
	for row in form._review_rows:
		var frames := Review.frames(row)
		for frame in frames:
			var ev: Dictionary = frame.action
			if ev.has("lock_phase"):
				_check(not phases.has(ev.lock_phase) or phases[ev.lock_phase] != row.manual_round, "one resolution per round")
				phases[ev.lock_phase] = row.manual_round
			if ev.get("wentian") in ["break", "stone_break"]:
				_check(ev.index in [0, 1] and ev.target == 2, "break credited to the real actor")
			if ev.index == 2 and ev.type == "hit":
				_check(phases.get(ev.get("lock_phase", 0), 0) == row.manual_round or not ev.has("lock_phase"), "no unannounced charge")
		if row.manual_round == 1:
			_check(row.after[2].hp >= int(row.after[2].max_hp) / 2, "opening phase survives all strikes and stones")
	_check(phases.has(1) and phases.has(2) and phases[1] < phases[2], "both phases allow a response before victory")
	_check(ctrl.get_all_locked_danger_cells().is_empty(), "no red tiles at settlement")
	await _leave()


func _run() -> void:
	view = load("res://scenes/chapter1.tscn").instantiate()
	view.save_base_dir = "user://test_runs/wentian"
	view.save_slots_dir = view.save_base_dir + "/slots"
	root.add_child(view)
	await process_frame
	view._perform_launch(0, "new")
	session = view._session
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://games/shu_chapter1/wentian_boss_encounter.json"))
	raw.id = "another_trial"
	var other := Rules.new()
	_check(other.configure(raw).ok and other.sanctum_boss == -1 and not other.sanctum_protected(), "same enemy in unrelated scenarios receives no altar rules")
	await _check_manipulation()
	var guarded := await _check_guard_or_hit(false)
	var unguarded := await _check_guard_or_hit(true)
	_check(guarded > 0 and unguarded - guarded == 4, "identical charge deals four less damage when adjacent")
	await _check_automatic(false)
	await _check_automatic(true)
	view.queue_free()
	await process_frame
	await process_frame
	print("SHU_WENTIAN_TACTICS: %d checks, %d failures" % [checks, failures])
	quit(int(failures > 0))
