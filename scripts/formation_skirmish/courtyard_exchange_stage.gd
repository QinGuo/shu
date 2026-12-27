extends "res://scripts/formation_skirmish/pine_shadow_courtyard_stage.gd"

const READOUT_PAPER := Color("#f2e6ca")
const READOUT_NOTE := Color("#ece3ca")

var _exchange_readout: Dictionary
var _readout_skin: StyleBoxFlat


func _init() -> void:
	live_attack_captions = false


func set_live_battle(active: bool, deployment_pose: Dictionary = {}) -> void:
	if active != _live_battle:
		_exchange_readout.clear()
	super.set_live_battle(active, deployment_pose)


func _begin_staged_attack(attack: Array[Dictionary], windup: bool) -> void:
	super._begin_staged_attack(attack, windup)
	if not _live_battle or is_replaying_review():
		return
	var lead := attack[0]
	var target := "来招指向 %s" % _battle.units[lead.target].short_name
	if attack.size() > 1:
		target = "横扫 %d 个落点" % attack.size()
	_set_exchange_readout(lead, FormationReview.attack_name(lead), target, CHARGE_INK)


func _land_staged_attack(attack: Array[Dictionary]) -> void:
	if not _live_battle or is_replaying_review():
		super._land_staged_attack(attack)
		return
	var before := {}
	for hit: Dictionary in attack:
		before[hit.target] = display_health(hit.target)
	super._land_staged_attack(attack)
	var lead := attack[0]
	var target: Dictionary = _battle.units[lead.target]
	var remaining := display_health(lead.target)
	var detail := "%s  %d → %d" % [target.short_name, before[lead.target], remaining]
	var ink := HIT_INK if target.team == 0 else FORM_LIGHT
	if before.size() > 1:
		var damage := 0
		for index: int in before:
			damage += before[index] - display_health(index)
		detail = "扫中 %d 个落点 · 共失 %d 点" % [before.size(), damage]
	else:
		var blocked := int(lead.get("guarded", 0))
		var cover: Dictionary = lead.get("cover", {})
		if blocked > 0:
			detail += " · %s挡 %d" % [lead.get("guard_label", "守势"), blocked]
			ink = GUARD_INK
		if not cover.is_empty():
			detail += " · %s挡 %d" % [cover.name, cover.amount]
			ink = GUARD_INK
		if remaining == 0:
			detail += " · 破栅" if target.get("cargo", false) else " · 退阵"
	_set_exchange_readout(lead, FormationReview.attack_name(lead), detail, ink)


func _settle_staged_push(shove: Dictionary) -> void:
	super._settle_staged_push(shove)
	if _exchange_readout.get("event", {}).get("push", {}) != shove:
		return
	var blocker := str(shove.get("blocker", ""))
	if not blocker.is_empty():
		_exchange_readout.detail += " · " + blocker
	elif shove.steps > 0:
		_exchange_readout.detail += " · 击退 %d 格" % shove.steps
	_strike_layer.queue_redraw()


func _record_contact(event: Dictionary, previous := 0, remaining := 0, sweep_label := "") -> void:
	super._record_contact(event, previous, remaining, sweep_label)
	if not _live_battle or is_replaying_review() or event.type != "hold":
		return
	match event.get("charge", ""):
		"prepare":
			_set_exchange_readout(event, "蓄势", "第 %d 拍冲入金色标记格" % (_battle.tick + 1), CHARGE_INK)
		"miss":
			_set_exchange_readout(event, "冲空", "原锁定格已空", STOP_INK)
		"cancel":
			_set_exchange_readout(event, "冲势被截", "木轮就地收势", GUARD_INK)


func _set_exchange_readout(event: Dictionary, move: String, detail: String, ink: Color) -> void:
	_exchange_readout = {"title": "%s · %s" % [_battle.units[event.index].short_name, move],
		"detail": detail, "ink": ink, "beat": _battle.tick, "event": event}
	_strike_layer.queue_redraw()


func _draw_contact_log(canvas: Control) -> void:
	if not _live_battle:
		super._draw_contact_log(canvas)


func _draw_strikes(canvas: Control) -> void:
	super._draw_strikes(canvas)
	if _live_battle and not is_replaying_review() and not _exchange_readout.is_empty():
		_draw_exchange_readout(canvas)


func _draw_exchange_readout(canvas: Control) -> void:
	if _readout_skin == null:
		_readout_skin = StyleBoxFlat.new()
		_readout_skin.bg_color = Color(0.97, 0.95, 0.91, 0.82)
		_readout_skin.border_color = Color(0.58, 0.66, 0.62, 0.68)
		_readout_skin.set_border_width_all(1)
		_readout_skin.set_corner_radius_all(10)
	var font := get_theme_default_font()
	var title: String = _exchange_readout.title
	var detail: String = _exchange_readout.detail
	var beat := "第 %d 拍" % _exchange_readout.beat
	var title_width := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x
	var detail_width := font.get_string_size(detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	var beat_width := font.get_string_size(beat, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	var width := maxf(322.0, maxf(detail_width, title_width + 19.0 + beat_width) + 36.0)
	var at := Vector2(canvas.size.x - width - 17.0, 14.0 + _caption_top_inset())
	var ink: Color = (_exchange_readout.ink as Color).darkened(0.38)
	canvas.draw_style_box(_readout_skin, Rect2(at, Vector2(width, 76.0)))
	canvas.draw_line(at + Vector2(8, 13), at + Vector2(8, 63), ink, 2.5)
	canvas.draw_string(font, at + Vector2(18, 31), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("#1e2521"))
	canvas.draw_string(font, at + Vector2(width - beat_width - 16, 29), beat, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, ink)
	canvas.draw_string(font, at + Vector2(18, 60), detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("#4a564f"))
