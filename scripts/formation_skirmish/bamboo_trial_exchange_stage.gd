extends "res://scripts/formation_skirmish/bamboo_trial_stage.gd"

# Ram poses carry torso pitch, body travel, bar extension, and arm pitch.
const RAM_LOAD := Vector4(-0.22, -0.15, -0.08, -0.20)
const RAM_IMPACT := Vector4(0.36, 0.42, 0.17, 0.22)
# Sweep poses carry torso yaw, arm yaw, and arm pitch.
const SWEEP_LOAD := Vector4(0.57, 0.46, -0.27, 0.0)
const SWEEP_IMPACT := Vector4(-0.45, -0.72, 0.04, 0.0)
const SWEEP_FOLLOW_THROUGH := Vector4(-0.97, -0.94, 0.32, 0.0)

var _ram_bars: Dictionary[int, Node3D] = {}
var _reviewing_puppet := -1


func _build_wooden_puppet(figure: Node3D, index: int, id: String) -> void:
	super._build_wooden_puppet(figure, index, id)
	if id != "ram":
		return
	var torso: Node3D = _puppet_torsos[index]
	var bar := _puppet_tips[index].get_parent() as Node3D
	_ram_bars[index] = bar
	for x: float in [-0.17, 0.17]:
		var mount := _box(torso, Vector3(0.093, 0.105, 0.24), Vector3(x, 0.105, 0.20), Color("#604b36"))
		mount.name = "RamGuide"
		var rail := _box(bar, Vector3(0.062, 0.069, 0.28), Vector3(x, 0.0, -0.13), Color("#ae884f"))
		rail.name = "SlidingRamRail"


func _attack_has_windup(lead: Dictionary) -> bool:
	return _is_wooden_exchange(lead) or super._attack_has_windup(lead)


func _brace_for_attack(lead: Dictionary) -> void:
	if not _is_wooden_exchange(lead):
		super._brace_for_attack(lead)
		return
	var index: int = lead.index
	var motion := _presentation_tween()
	motion.tween_method(_pose_puppet.bind(index), Vector4.ZERO, _loaded_pose(index), EXCHANGE_WINDUP * 0.76) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _strike(event: Dictionary) -> void:
	if not _is_wooden_exchange(event):
		super._strike(event)
		return
	var index: int = event.index
	_face(_actors[index], _world_position(event.to) - _world_position(event.from))
	var loaded := _loaded_pose(index)
	_pose_puppet(loaded, index)
	var motion := _presentation_tween()
	motion.tween_method(_pose_puppet.bind(index), loaded, _impact_pose(index), PUSH_CONTACT - 0.014) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _land_staged_attack(attack: Array[Dictionary]) -> void:
	var lead := attack[0]
	if _is_wooden_exchange(lead):
		var index: int = lead.index
		var impact := _impact_pose(index)
		_pose_puppet(impact, index)
		var motion := _presentation_tween()
		if _ram_bars.has(index):
			motion.tween_method(_pose_puppet.bind(index), impact, Vector4.ZERO, 0.20) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		else:
			motion.tween_method(_pose_puppet.bind(index), impact, SWEEP_FOLLOW_THROUGH, 0.070).set_trans(Tween.TRANS_SINE)
			motion.tween_method(_pose_puppet.bind(index), SWEEP_FOLLOW_THROUGH, Vector4.ZERO, 0.14).set_trans(Tween.TRANS_SINE)
	super._land_staged_attack(attack)


func _is_wooden_exchange(event: Dictionary) -> bool:
	var index := int(event.get("index", -1))
	return _puppet_tips.has(index) and _battle.units[index].id in ["ram", "sweep"]


func _loaded_pose(index: int) -> Vector4:
	return RAM_LOAD if _ram_bars.has(index) else SWEEP_LOAD


func _impact_pose(index: int) -> Vector4:
	return RAM_IMPACT if _ram_bars.has(index) else SWEEP_IMPACT


func _pose_puppet(pose: Vector4, index: int) -> void:
	var torso: Node3D = _puppet_torsos[index]
	var arm: Node3D = _puppet_arms[index]
	if _ram_bars.has(index):
		torso.rotation.x = pose.x
		_figures[index].position.z = pose.y
		_ram_bars[index].position.z = 0.33 + pose.z
		arm.rotation.x = pose.w
	else:
		torso.rotation.y = pose.x
		arm.rotation.y = pose.y
		arm.rotation.x = pose.z


func _update_review_pose() -> void:
	if _reviewing_puppet >= 0:
		_pose_puppet(Vector4.ZERO, _reviewing_puppet)
		_reviewing_puppet = -1
	super._update_review_pose()
	var event: Dictionary = _review_frame.get("action", {})
	if _review_close_up and not is_replaying_review() and event.get("type") == "hit" and _is_wooden_exchange(event):
		_reviewing_puppet = event.index
		_pose_puppet(_loaded_pose(_reviewing_puppet), _reviewing_puppet)


func _draw_basic_attack(canvas: Control, from: Vector2, to: Vector2, elapsed: float, blade: Color, effect: String) -> void:
	# The moving bar already shows the ram's path in the 3D scene.
	if _strike_marks.is_empty() or not _ram_bars.has(_strike_marks[0].index):
		super._draw_basic_attack(canvas, from, to, elapsed, blade, effect)


func _contact_effect(hit: Dictionary, form: String, remaining: int) -> Dictionary:
	var cue := super._contact_effect(hit, form, remaining)
	if not cue.is_empty() and _ram_bars.has(hit.index):
		var tip := _puppet_tips[hit.index].global_position
		var origin := Vector3(tip.x, 0.0, tip.z)
		if cue.landing == cue.origin:
			cue.landing = origin
		cue.origin = origin
		cue.height = tip.y
	return cue
