extends Node2D
## Foreground labels, after the opaque painting and actor passes.
var walker: Control
var font: Font

func _draw() -> void:
	if font==null:
		return
	for record: Array in [
		[Vector2(680,142), "市街方向 · 尚未开放", "district_gate_southgate_market"],
		[Vector2(1220,380), "坊巷方向 · 尚未开放", "district_gate_southgate_lanes"],
	]:
		if walker.definition.interactions.has(record[2]):
			continue
		var at: Vector2 = walker.logical_to_local(record[0])
		var text: String = record[1]
		var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
		var rect := Rect2(at-Vector2(width*0.5+8,20),Vector2(width+16,28))
		if Rect2(Vector2.ZERO,walker.size).encloses(rect):
			draw_style_box(_notice_style(),rect)
			draw_string(font,at-Vector2(width*0.5,0),text,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#514c3e"))
	if walker.life == null or not walker._current(): return
	for id: String in walker.life.citizens.people:
		var person: Dictionary = walker.life.citizens.people[id]
		var work: Dictionary = person.activity.get("work",{})
		if person.work_mode != "offer" or not work.get("sell",false): continue
		var citizen: Node3D = walker._stage.painted_citizens[id]
		var at: Vector2 = walker.logical_to_local(citizen.live_point-Vector2(0,62*float(citizen.profile.height)))
		var text := str(work.wares)
		var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
		var box := Rect2(at-Vector2(width*0.5+6,17),Vector2(width+12,23))
		if not Rect2(Vector2.ZERO,walker.size).encloses(box): continue
		draw_style_box(_notice_style(),box)
		draw_string(font,at-Vector2(width*0.5,1),text,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#645138"))

	var service: RefCounted = walker.life.citizens.noodle
	if service.valid and service.phase != "cooldown":
		var id := str(service.config.customer) if service.phase in ["eat","return_bowl"] else str(service.config.vendor)
		var citizen: Node3D = walker._stage.painted_citizens[id]
		var at: Vector2 = walker.logical_to_local(citizen.live_point-Vector2(0,62*float(citizen.profile.height)))
		var text := str(service.config.short_labels[service.phase])
		var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
		var box := Rect2(at-Vector2(width*0.5+6,17),Vector2(width+12,23))
		if Rect2(Vector2.ZERO,walker.size).encloses(box):
			draw_style_box(_notice_style(),box)
			draw_string(font,at-Vector2(width*0.5,1),text,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#645138"))

func _notice_style() -> StyleBoxFlat:
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color(0.97,0.94,0.86,0.92)
	paper.set_corner_radius_all(4)
	return paper
