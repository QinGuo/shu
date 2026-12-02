extends RefCounted

const Rules := preload("res://addons/cultivation_mode/sparring_rules.gd")
const EXAMPLES_PATH := "res://games/shu_sword_manual/examples.json"

var data: Dictionary = {}


func _init() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(EXAMPLES_PATH))
	if parsed is Dictionary:
		data = parsed


func show_example(practice_id: String, skill: Dictionary, blocked: bool) -> Dictionary:
	var setup := make_board(practice_id, skill, blocked)
	if setup.is_empty():
		return {}
	return describe(setup, skill.id, setup.aim)


func make_board(practice_id: String, skill: Dictionary, blocked: bool) -> Dictionary:
	var example: Dictionary = data.get("examples", {}).get(practice_id, {})
	if example.is_empty():
		return {}
	var rock: Array = example.get("rock", [])
	var stone := _cell(rock) if blocked and not rock.is_empty() else []
	var actor: Dictionary = data.actor.duplicate(true)
	actor.skills = [skill.id]
	var units := [actor]
	for placement: Array in example.dummies:
		var cell := _cell(placement)
		if cell == stone:
			continue
		var dummy: Dictionary = data.dummy.duplicate(true)
		dummy["id"] = "dummy_%d" % units.size()
		dummy["name"] = "木人"
		dummy["pos"] = cell
		units.append(dummy)
	var board := Rules.new()
	var ready := board.configure({
		"width": data.width, "height": data.height, "round_limit": data.round_limit,
		"obstacles": [] if stone.is_empty() else [stone], "units": units, "skills": [skill],
	})
	if not ready.ok:
		return {}
	return {"rules": board, "actor_id": actor.id, "aim": _cell(example.aim),
		"stone": stone, "has_stone": example.has("rock"),
		"size": Vector2i(int(data.width), int(data.height))}


func describe(setup: Dictionary, skill_id: String, aim: Array) -> Dictionary:
	var board: Rules = setup.rules
	var actor_id: String = setup.actor_id
	var preview := board.preview(actor_id, skill_id, aim)
	var resolved := board.forecast_round(actor_id, skill_id, aim)
	if not preview.ok or not resolved.ok:
		return {}
	var before := board.forecast_round()
	var damage_by_target := {}
	for event: Dictionary in resolved.action_events:
		if event.type == "damage":
			damage_by_target[event.target_id] = int(event.amount)
	return {
		"size": setup.size, "board": board.snapshot(), "stone": setup.stone,
		"has_stone": setup.has_stone, "cells": preview.cells,
		"events": resolved.action_events, "incoming": int(before.damage.get(actor_id, 0)),
		"after": int(resolved.damage.get(actor_id, 0)), "damage_by_target": damage_by_target,
	}


func _cell(value: Array) -> Array:
	return [int(value[0]), int(value[1])]
