extends RefCounted

const TILE_WIDTH := 0.228
const TILE_LENGTH := 0.263
# Rise at the joint between the shallow pans of adjacent tiles.
const TILE_CROWN := [0.039, 0.023, 0.007, 0.003, 0.007, 0.023, 0.039]


static func build(parent: Node3D, ridge: Vector3, width: float, span: float, drop: float,
		tile := Color("#3e6159")) -> void:
	var roof := Node3D.new()
	roof.name = "ClayRoof"
	roof.position = ridge
	parent.add_child(roof)
	var deck := SurfaceTool.new()
	deck.begin(Mesh.PRIMITIVE_TRIANGLES)
	var clay := SurfaceTool.new()
	clay.begin(Mesh.PRIMITIVE_TRIANGLES)
	var columns := maxi(6, roundi(width / TILE_WIDTH))
	var rows := maxi(3, ceili(span / TILE_LENGTH))
	var pitch := width / columns
	var rng := RandomNumberGenerator.new()
	rng.seed = roundi(width * 1000.0)
	for side: float in [-1.0, 1.0]:
		for row in rows:
			var high := float(row) / rows
			var low := float(row + 1) / rows
			for column in columns:
				var left := column * pitch - width * 0.5
				var right := left + pitch
				var base := tile.darkened(0.46)
				_roof_quad(deck, _roof_point(left, high, side, span, drop, width),
					_roof_point(right, high, side, span, drop, width),
					_roof_point(right, low, side, span, drop, width),
					_roof_point(left, low, side, span, drop, width), base, side)
				var tint := tile.lerp(Color("#4d7d70"), 0.35)
				tint = tint.lightened(rng.randf_range(-0.12, 0.21))
				if rng.randf() < 0.12:
					tint = tint.lerp(Color("#8b9486"), 0.28)
				_lay_clay_tile(clay, left, pitch, high, low, side, span, drop, width, tint)
	_roof_surface(roof, "RoofDeck", deck, 0.94)
	_roof_surface(roof, "GlazedTiles", clay, 0.72)
	_ridge_course(roof, Vector3(width + 0.14, 0.092, 0.13), Vector3.UP * 0.070, tile.darkened(0.28))
	_ridge_course(roof, Vector3(width + 0.20, 0.044, 0.091), Vector3.UP * 0.129, tile.lightened(0.04))


static func _roof_point(x: float, slope: float, side: float, span: float, drop: float, width: float) -> Vector3:
	var corner := pow(absf(2.0 * x / width), 4.0)
	var lift := minf(span * 0.12, 0.16) * corner * slope * slope
	return Vector3(x, -drop * sin(slope * 1.39) + lift, side * slope * span)


static func _lay_clay_tile(surface: SurfaceTool, left: float, pitch: float, high: float, low: float,
		side: float, span: float, drop: float, width: float, tint: Color) -> void:
	# The trailing course sheds water over the nose of the lower one.
	var nose := low + 0.033 / span
	for segment in TILE_CROWN.size() - 1:
		var a := left + pitch * float(segment) / (TILE_CROWN.size() - 1)
		var b := a + pitch / (TILE_CROWN.size() - 1)
		var crown_a := float(TILE_CROWN[segment])
		var crown_b := float(TILE_CROWN[segment + 1])
		var top_a := _roof_point(a, high, side, span, drop, width) + Vector3.UP * (0.012 + crown_a)
		var top_b := _roof_point(b, high, side, span, drop, width) + Vector3.UP * (0.012 + crown_b)
		var lip_a := _roof_point(a, nose, side, span, drop, width) + Vector3.UP * (0.045 + crown_a)
		var lip_b := _roof_point(b, nose, side, span, drop, width) + Vector3.UP * (0.045 + crown_b)
		_roof_quad(surface, top_a, top_b, lip_b, lip_a, tint, side)
		_roof_quad(surface, lip_a, lip_b, lip_b - Vector3.UP * 0.025, lip_a - Vector3.UP * 0.025,
			tint.darkened(0.19), side)


static func _roof_quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		tint: Color, side: float) -> void:
	var vertices := [a, b, c, a, c, d] if side > 0 else [a, c, b, a, d, c]
	for vertex: Vector3 in vertices:
		surface.set_color(tint)
		surface.add_vertex(vertex)


static func _roof_surface(parent: Node3D, title: String, surface: SurfaceTool, roughness: float) -> void:
	surface.index()
	surface.generate_normals()
	var material := StandardMaterial3D.new()
	material.roughness = roughness
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	var part := MeshInstance3D.new()
	part.name = title
	part.mesh = surface.commit()
	part.material_override = material
	parent.add_child(part)

static func _ridge_course(parent: Node3D, dimensions: Vector3, at: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.93
	var course := MeshInstance3D.new()
	course.mesh = mesh
	course.material_override = material
	course.position = at
	parent.add_child(course)
