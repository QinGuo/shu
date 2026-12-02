extends "res://scripts/formation_skirmish/bridge_arch_stage.gd"


func _init() -> void:
	show_ground_actions = true


func _show_step_ground(index: int, cell: Vector2i) -> void:
	_basket_contact.clear()
	_show_step_arrow(index, cell, _step_ink(index))


func _begin_staged_attack(attack: Array[Dictionary], windup: bool) -> void:
	_basket_contact.clear()
	super._begin_staged_attack(attack, windup)
	if not _basket_contact.is_empty():
		var hit: Dictionary = _basket_contact.hit
		var incoming: Array[Dictionary] = [hit]
		_set_ground_action({hit.to: BLOCK_LIGHT}, incoming)


func _begin_support(event: Dictionary) -> void:
	_basket_contact.clear()
	super._begin_support(event)


func _land_staged_attack(attack: Array[Dictionary]) -> void:
	super._land_staged_attack(attack)
	if _basket_contact.is_empty() or not _basket_contact.landed:
		return
	var hit: Dictionary = _basket_contact.hit
	var guard_cell: Vector2i = _basket_contact.guard_cell
	var markers := {hit.to: HIT_INK if hit.damage > 0 else GUARD_INK}
	if guard_cell != NO_CELL:
		markers[guard_cell] = GUARD_INK
	_set_ground_action(markers)
	if guard_cell != NO_CELL:
		_append_ground_arrow(_world_position(guard_cell), _world_position(hit.to), GUARD_INK)


func _draw_cargo_rim(canvas: Control, cargo: Dictionary) -> void:
	if _basket_contact.is_empty() or not (_live_battle or is_replaying_review()):
		super._draw_cargo_rim(canvas, cargo)


func _draw_basket_contact(canvas: Control, hit: Dictionary, before: int, landed: bool, guard_cell: Vector2i) -> void:
	if not (_live_battle or is_replaying_review()):
		super._draw_basket_contact(canvas, hit, before, landed, guard_cell)
		return
	if not landed:
		_draw_tile_caption(canvas, hit.to, "%s · 袭篓" % _battle.units[hit.index].short_name, BLOCK_LIGHT, true)
		return
	var after := before - int(hit.damage)
	var change := "药篓 %d→%d" % [before, after]
	if after == 0:
		change += " · 失守"
	_draw_tile_caption(canvas, hit.to, change, HIT_INK if after < before else GUARD_INK)
	if guard_cell != NO_CELL:
		_draw_tile_caption(canvas, guard_cell, "%s挡 %d" % [hit.cover.name, hit.cover.amount], GUARD_INK, true)
