extends "res://scripts/formation_skirmish/bridge_formation_stage.gd"

const RIVER_SHADER := preload("res://scripts/formation_skirmish/bridge_river.gdshader")
const SHORE_SHADER := preload("res://scripts/formation_skirmish/bridge_bank.gdshader")
const BANK_COLORS := [Color("#526050"), Color("#696654"), Color("#817e60"), Color("#8b8465"), Color("#858466")]
const BANK_WIDTHS := [0.0, 0.34, 0.77, 1.73, 4.7]
const BANK_HEIGHTS := [-0.94, -0.76, -0.57, -0.54, -0.54]

var _river_ink: ShaderMaterial
var _river_time := 0.0


func _configure_backdrop(painting: TextureRect) -> void:
	painting.name = "RiverPainting"
	_river_ink = ShaderMaterial.new()
	_river_ink.shader = RIVER_SHADER
	painting.material = _river_ink


func _process(delta: float) -> void:
	super._process(delta)
	if _playback_paused or _holding_impact or not _review_frame.is_empty():
		return
	_river_time += delta
	_river_ink.set_shader_parameter("river_time", _river_time)


func _build_courtyard() -> void:
	super._build_courtyard()
	_build_river_footings()


func _build_river_footings() -> void:
	var bed := Node3D.new()
	bed.name = "BridgeFootings"
	_world.add_child(bed)
	var stone := ShaderMaterial.new()
	stone.shader = STONE_SHADER
	stone.set_shader_parameter("stone", Color("#777565"))
	for x: float in [-3.67, 0.0, 3.67]:
		for tier in 3:
			var width := 1.0 - tier * 0.11
			var base := _box(bed, Vector3(width, 0.12, 0.97 - tier * 0.13),
				Vector3(x + 0.038 * sin(x + tier), -0.90 + tier * 0.135, 3.05 + tier * 0.01), Color.WHITE)
			base.material_override = stone


func _build_bridge_approach(direction: float, stones: Array[ShaderMaterial]) -> void:
	var bank := Node3D.new()
	bank.name = "WestBank" if direction < 0.0 else "EastBank"
	_world.add_child(bank)
	_build_shore(bank, direction)
	_build_shore_stones(bank, direction, stones)
	_build_rushes(bank, direction)
	_build_bridge_steps(direction, stones)


func _build_shore(bank: Node3D, direction: float) -> void:
	var bed := SurfaceTool.new()
	bed.begin(Mesh.PRIMITIVE_TRIANGLES)
	for station in 14:
		for strip in BANK_WIDTHS.size() - 1:
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0),
					Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				var band := strip + corner.y
				var z := -4.85 + (station + corner.x) * 0.74
				var edge := _shore_x(z, direction)
				var relief := (sin(z * 2.9 + band * 1.47) + cos(z * 1.02 + band * 2.33)) * 0.027
				var grass: Color = BANK_COLORS[band]
				bed.set_color(grass.lightened(relief))
				bed.add_vertex(Vector3(direction * (edge + BANK_WIDTHS[band]), BANK_HEIGHTS[band] + relief, z))
	bed.index()
	bed.generate_normals(direction < 0.0)
	var shore := MeshInstance3D.new()
	shore.name = "ShoreSlope"
	shore.mesh = bed.commit()
	var loam := ShaderMaterial.new()
	loam.shader = SHORE_SHADER
	shore.material_override = loam
	bank.add_child(shore)


func _shore_x(z: float, direction: float) -> float:
	return 6.38 + sin(z * 1.17 + direction * 0.62) * 0.26 + cos(z * 1.91) * 0.16


func _build_shore_stones(bank: Node3D, direction: float, stones: Array[ShaderMaterial]) -> void:
	var shard := SphereMesh.new()
	shard.radial_segments = 7
	shard.rings = 3
	for index in 13:
		var z := -4.42 + index * 0.78 + sin(index * 5.7) * 0.23
		var x := direction * (_shore_x(z, direction) + 0.15 + sin(index * 1.9) * 0.33)
		var rock := _part(bank, shard, Vector3(x, -0.78, z), Color.WHITE)
		rock.rotation = Vector3(0.11 * sin(index), index * 1.46, 0.22 * cos(index * 0.7))
		rock.scale = Vector3(0.76 + 0.35 * absf(sin(index * 1.9)), 0.36 + 0.23 * absf(cos(index * 1.8)), 0.66)
		rock.material_override = stones[(index + 2) % stones.size()]


func _build_rushes(bank: Node3D, direction: float) -> void:
	var reeds := ImmediateMesh.new()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 1.0
	reeds.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
	for z: float in [-4.16, -3.46, 2.38, 3.16, 3.88, 4.46]:
		var clump := Vector3(direction * (_shore_x(z, direction) + 0.86), -0.58, z)
		for blade in 11:
			var angle := blade * 2.39996 + z
			var sway := Vector3(cos(angle), 0, sin(angle))
			var width := Vector3(sway.z, 0, -sway.x) * 0.035
			var root := clump + sway * 0.18
			var length := 0.33 + absf(sin(angle * 1.7)) * 0.37
			var bend := root + Vector3.UP * length * 0.67 + sway * 0.13
			var tip := root + Vector3.UP * length + sway * 0.36
			for point: Vector3 in [root - width, root + width, bend + width * 0.55,
					root - width, bend + width * 0.55, bend - width * 0.55,
					bend - width * 0.55, bend + width * 0.55, tip]:
				reeds.surface_set_color(Color("#777f4f").lightened((point.y - root.y) * 0.22))
				reeds.surface_set_normal(Vector3.UP)
				reeds.surface_add_vertex(point)
	reeds.surface_end()
	var patch := MeshInstance3D.new()
	patch.name = "Rushes"
	patch.mesh = reeds
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bank.add_child(patch)
