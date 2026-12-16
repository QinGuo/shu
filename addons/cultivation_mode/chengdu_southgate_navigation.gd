extends "res://addons/cultivation_mode/town_navigation.gd"
## Keep the host's collision geometry; discard grid steps with clear sightlines.

func configure(definition: Dictionary, build_grid: bool = true) -> void:
	super.configure(definition,false)
	if not _configured or not build_grid:
		return
	grid.solid_boxes = buildings.duplicate()
	grid.region = Rect2i(Vector2i.ZERO,Vector2i(ceili(floor_rect.size.x/cell_size),ceili(floor_rect.size.y/cell_size)))
	grid.cell_size = Vector2.ONE*cell_size
	grid.offset = floor_rect.position+Vector2.ONE*cell_size*0.5
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	grid.update()
	grid.prepare_edge_cache()
	# Fine painted boundaries need a denser grid. Stamp rectangle ranges in the
	# native grid rather than testing every cell against every wall in GDScript.
	for box: Rect2 in buildings:
		var first := Vector2i(ceili((box.position.x-grid.offset.x)/cell_size),ceili((box.position.y-grid.offset.y)/cell_size))
		var last := Vector2i(floori((box.end.x-grid.offset.x)/cell_size),floori((box.end.y-grid.offset.y)/cell_size))
		var cells := Rect2i(first,last-first+Vector2i.ONE).intersection(grid.region)
		if cells.has_area():
			grid.fill_solid_region(cells,true)
	var end := grid.region.size-Vector2i.ONE
	if center(end).x>=floor_rect.end.x:
		grid.fill_solid_region(Rect2i(end.x,0,1,grid.region.size.y),true)
	if center(end).y>=floor_rect.end.y:
		grid.fill_solid_region(Rect2i(0,end.y,grid.region.size.x,1),true)
	_grid_ready = true

func route(from: Vector2, target: Vector2, interaction_radius: float = 0.0) -> Array[Vector2]:
	var steps := super.route(from,target,interaction_radius)
	var result: Array[Vector2] = []
	var anchor := from
	var first := 0
	while first < steps.size():
		var last := steps.size()-1
		while last > first and not _shortcut_clear(anchor,steps[last]):
			last -= 1
		var point := steps[last]
		if not point.is_equal_approx(anchor):
			result.append(point)
		anchor = point
		first = last+1
	# An already-reached interaction still needs its normal arrival notification.
	if result.is_empty() and not steps.is_empty():
		result.append(steps[-1])
	return result

func _shortcut_clear(from: Vector2, to: Vector2) -> bool:
	if not clear_segment(from,to):
		return false
	# Host saves integer feet; reserve clearance for rounding the live position.
	for box: Rect2 in buildings:
		if CollisionGrid.segment_hits_rect(from,to,box.grow(0.75)):
			return false
	return true
