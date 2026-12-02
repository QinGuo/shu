extends "res://addons/cultivation_mode/knot_practice_session.gd"


func skill_roster() -> Array[Dictionary]:
	var roster: Array[Dictionary] = []
	for encounter: String in [START, ESCORT_START, DUEL_START, FORMATION_START, RELAY_START]:
		if not _encounters.has(encounter):
			continue
		if encounter == FORMATION_START and not state.flags.get("mountain_duel_won", false):
			continue
		if encounter == RELAY_START and relay_day() == 0:
			continue
		var profile: Dictionary = _encounters[encounter]
		var definition := _battle_party_definition(encounter)
		var action: Dictionary = pack.actions[encounter]
		var presentation: Dictionary = definition.get("presentation", {})
		var page := {"id": encounter, "title": presentation.get("title", action.label),
			"goal": presentation.get("goal", action.description), "members": []}
		for unit: Dictionary in definition.units:
			if unit.team != "player":
				continue
			var practices := {}
			for study: Dictionary in profile.training:
				if study.actor == unit.id:
					practices.merge(study.unlocks)
			var member := {"id": unit.id, "name": unit.name, "known": [], "lessons": []}
			for skill: Dictionary in definition.skills:
				if skill.id in unit.skills:
					member.known.append(skill.label)
				elif practices.has(skill.id) and definition.training_requirements[skill.id].actor == unit.id:
					var practice: String = practices[skill.id]
					member.lessons.append({"id": practice, "label": skill.label, "description": skill.description,
						"costs": pack.actions[practice].costs.duplicate(), "duration": int(pack.actions[practice].duration)})
			page.members.append(member)
		roster.append(page)
	return roster
