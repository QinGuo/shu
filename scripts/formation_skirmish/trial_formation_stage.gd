extends "res://scripts/formation_skirmish/wooden_puppet_stage.gd"

const BASKET_SPRITES := "res://assets/art/shanxia_stone_bridge/token-source.json"
const Trial := preload("res://scripts/formation_skirmish/trial_formation_rules.gd")
const RAM_APPROACH_INK := Color("#efc98e")

var _basket_sprite: Dictionary
var basket_token: AtlasTexture
var _basket_approach: Array[Dictionary] = []


func _ready() -> void:
	_basket_sprite = JSON.parse_string(FileAccess.get_file_as_string(BASKET_SPRITES)).sprites.objective
	super._ready()


func _build_other_fighter(figure: Node3D, index: int, side: Color) -> void:
	var unit: Dictionary = _battle.units[index]
	if unit.id == "tinglan":
		super._build_other_fighter(figure, index, side)
	elif unit.get("cargo", false):
		basket_token = _build_basket_figure(figure, index, _basket_sprite, 0.72)
	elif solid_wooden_figures:
		_build_wooden_puppet(figure, index, unit.id)
	else:
		_add_atlas_figure(figure, _wooden_sprites[unit.id], 1.35)


func _draw_strikes(canvas: Control) -> void:
	_draw_cargo_rim(canvas, (_battle as Trial).basket)
	if _deploying and _opening.is_empty() and not _basket_approach.is_empty():
		_draw_field_caption(canvas, Vector2(26, 35), "撞阵来路", RAM_APPROACH_INK)
		for act: Dictionary in _basket_approach:
			_draw_forecast_arrow(canvas, act.from, act.to, RAM_APPROACH_INK if act.type == "move" else HIT_INK,
				act.type == "move")
	super._draw_strikes(canvas)


func show_basket_approach(rows: Array[Dictionary]) -> void:
	_basket_approach.clear()
	var cargo: int = _battle.units.find((_battle as Trial).basket)
	for row: Dictionary in rows:
		for act: Dictionary in row.actions:
			if act.target == cargo and act.type in ["move", "hit"] and _battle.units[act.index].team == 1:
				_basket_approach.append(act)
	_strike_layer.queue_redraw()
