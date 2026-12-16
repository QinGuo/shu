extends Node3D
class_name CourtyardRealismEnhancer

## Upgrades the 3D Pine Courtyard from flat primitive geometry into an atmospheric, tactile
## wuxia sanctuary inspired by 《侠客风云传》(Tale of Wuxia):
##  1. Chiseled Bluestone Paving + Flush Mortar & Moss Bedding: real view-space relief normals,
##     sandy-mossy flush joints (no harsh black waffle trenches), foot-worn central sheen,
##     dappled overhead pine-canopy shadows, and architectural contact AO.
##  2. Glazed Celadon-Turquoise Barrel-Tile Roof Shader (琉璃翠青筒瓦): preserves ClayRoof 3D tile
##     geometry & per-tile variation while adding rich turquoise-jade kiln glaze, deep valley AO,
##     and glossy ceramic specular highlights.
##  3. Weathered Shu Lime-Plaster + Grey-Brick Wainscot Wall Shader (青砖勒脚白灰墙), warm backlit
##     mulberry rice-paper lattice windows (暖光宣纸格扇窗), & lacquered crimson-chestnut wood grain.
##  4. Authentic 3D Courtyard Landmarks & Botanical Foliage:
##     - Three-Legged Bronze Incense Cauldron (三足双耳青铜香炉鼎) + glowing joss sticks + curling smoke
##     - Rosewood Martial Weapon Rack (演武兵器架) + carved stone training lock (练功石锁)
##     - Carved Bluestone Courtyard Table & Drum Stools + Celadon Tea Set
##     - Twin Carved Drum Plinths (抱鼓石) + East Corner Bound Wooden Crates & Red-Cloth Wine Jars
##     - Ashlar Stone Planters with Golden-Osmanthus / Jade Shrubbery + Lanceolate Emerald Bamboo sprays.

const GLB_ROOFS := preload("res://assets/art/courtyard_3d/courtyard_roofs.glb")
const GLB_STONEWORK := preload("res://assets/art/courtyard_3d/courtyard_stonework.glb")
const GLB_BOTANICALS := preload("res://assets/art/courtyard_3d/courtyard_botanicals.glb")
const GLB_ARCH_PROPS := preload("res://assets/art/courtyard_3d/courtyard_architecture_props.glb")

const TEX_BLUESTONE_ALBEDO := preload("res://assets/art/courtyard_3d/bluestone_albedo.webp")
const TEX_BLUESTONE_NORMAL := preload("res://assets/art/courtyard_3d/bluestone_normal.png")
const TEX_CLOUD_ALBEDO := preload("res://assets/art/courtyard_3d/cloud_relief_albedo.webp")
const TEX_CLOUD_NORMAL := preload("res://assets/art/courtyard_3d/cloud_relief_normal.png")
const TEX_CELADON_ALBEDO := preload("res://assets/art/courtyard_3d/celadon_tile_albedo.webp")
const TEX_CELADON_NORMAL := preload("res://assets/art/courtyard_3d/celadon_tile_normal.png")
const TEX_FLORA_ATLAS := preload("res://assets/art/courtyard_3d/wuxia_flora_atlas.webp")
const TEX_CANOPY_ATLAS := preload("res://assets/art/courtyard_3d/wuxia_canopy_atlas.webp")
const TEX_PLAQUE_ALBEDO := preload("res://assets/art/courtyard_3d/plaque_tingsong.webp")
const TEX_PLAQUE_NORMAL := preload("res://assets/art/courtyard_3d/plaque_tingsong_normal.png")

var _world: Node3D
var _sun: DirectionalLight3D
var _env: Environment

var _smoke_wisps: Array[Dictionary] = []
var _falling_leaves: Array[Dictionary] = []
var _dust_motes: Array[Dictionary] = []
var _butterflies: Array[Dictionary] = []
var _soaring_cranes: Array[Dictionary] = []
var _eave_drips: Array[Dictionary] = []
var _fireflies: Array[Dictionary] = []
var _gust_leaves: Array[Dictionary] = []
var _crate_debris: Array[Dictionary] = []
var _battle_scars: Array[Node3D] = []
var _stone_materials: Array[ShaderMaterial] = []
var _roof_and_wall_materials: Array[ShaderMaterial] = []
var _foliage_materials: Array[ShaderMaterial] = []
var _vista_materials: Array[ShaderMaterial] = []
var _cloud_sea_mat: ShaderMaterial
var _mortar_bed_mat: ShaderMaterial
var _sunbeam_mat: ShaderMaterial
var _sunbeam_root: Node3D
var _hall_interior_mat: StandardMaterial3D
var _hall_interior_light: OmniLight3D
var _window_paper_mat: StandardMaterial3D
var _lantern_silk_mat: ShaderMaterial
var _eaves_lights: Array[OmniLight3D] = []
var _eaves_light_bases: Array[Vector3] = []
var _lantern_pendulums: Array[Dictionary] = []
var _weapon_rack_root: Node3D
var _weapon_rack_base_rot := -18.0
var _weapon_rack_shake := 0.0
var _corner_crates_root: Node3D
var _crates_shattered := false
var _scars_root: Node3D
var _rain_multimesh_inst: MultiMeshInstance3D
var _rain_multimesh: MultiMesh
var _rain_drops: Array[Vector3] = []
var _weather_preset := "morning_clear"
var _smoke_gust_vel := Vector3.ZERO
var _base_sun_energy := 1.34
var _wind_gust := 0.35
var _qi_gust_origin := Vector3.ZERO
var _qi_gust_push := Vector3.ZERO
var _time := 0.0
var _arena_mode := "courtyard"
var _shared_mats: Dictionary = {}

static var _stone_paver_shader: Shader
static var _mountain_river_shader: Shader
static var _pbr_bluestone_shader: Shader
static var _pbr_celadon_roof_shader: Shader
static var _wind_grass_shader: Shader
static var _painterly_flora_shader: Shader
static var _painterly_tree_canopy_shader: Shader
static var _vista_mountain_shader: Shader
static var _cloud_sea_shader: Shader
static var _splash_ring_shader: Shader
static var _bamboo_culm_shader: Shader
static var _bamboo_leaf_shader: Shader
static var _mossy_boulder_shader: Shader
static var _mortar_bed_shader: Shader
static var _clay_glaze_shader: Shader
static var _glazed_roof_shader: Shader
static var _plaster_wall_shader: Shader
static var _lacquer_wood_shader: Shader
static var _carved_granite_shader: Shader
static var _foliage_canopy_shader: Shader
static var _gnarled_bark_shader: Shader
static var _mountain_turf_shader: Shader
static var _lantern_silk_shader: Shader
static var _sunbeam_shader: Shader
static var _smoke_shader: Shader
static var _scar_decal_shader: Shader


func setup(world: Node3D, battle: RefCounted, cell_to_world_fn: Callable) -> void:
	setup_arena(world, battle, cell_to_world_fn, "courtyard")


func setup_arena(world: Node3D, battle: RefCounted, cell_to_world_fn: Callable, arena_mode := "courtyard") -> void:
	_world = world
	_arena_mode = arena_mode
	_ensure_shaders()
	_upgrade_lighting()
	match arena_mode:
		"sword_terrace":
			_setup_sword_terrace_arena(battle, cell_to_world_fn)
		"stone_bridge":
			_setup_stone_bridge_arena(battle, cell_to_world_fn)
		"bamboo_ravine":
			_setup_bamboo_ravine_arena(battle, cell_to_world_fn)
		"custom_sanctuary":
			_shared_mats = _init_shared_arena_materials()
			_build_volumetric_sunbeams_and_motes()
			_spawn_drifting_leaves_only()
			_build_rain_curtain_and_scars_root()
		_:
			_build_courtyard_mortar_bed()
			_upgrade_existing_courtyard_materials()
			_replace_blocky_obstacles_and_planters(battle, cell_to_world_fn)
			_install_blender_courtyard_craft()
			_build_architectural_details()
			_build_upper_left_mountain_framing()
			_build_volumetric_sunbeams_and_motes()
			_spawn_incense_and_drifting_leaves(cell_to_world_fn, battle)
			_build_rain_curtain_and_scars_root()
	set_weather_preset(_weather_preset)


static func _ensure_shaders() -> void:
	if _stone_paver_shader == null:
		_stone_paver_shader = Shader.new()
		_stone_paver_shader.code = """
shader_type spatial;

uniform vec4 base_stone : source_color = vec4(0.54, 0.54, 0.51, 1.0);
uniform float wind_time = 0.0;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec2 sun_shift = vec2(1.08, 0.76);
uniform vec3 sun_warm = vec3(1.12, 1.03, 0.89);
uniform vec3 sky_cool = vec3(0.45, 0.56, 0.72);
uniform float lantern_strength = 0.68;
uniform float arch_shadow_mask = 1.0;

varying vec3 v_world;
varying vec3 v_local;

float h21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(
		mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x),
		mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

float fbm(vec2 p) {
	return vnoise(p) * 0.55 + vnoise(p * 2.3 + vec2(5.2, 1.3)) * 0.30 + vnoise(p * 5.7) * 0.15;
}

float stone_height(vec2 wp, vec2 lp) {
	float edge_x = 0.5 - abs(lp.x);
	float edge_z = 0.5 - abs(lp.y);
	float bevel = smoothstep(0.0, 0.055, min(edge_x, edge_z));
	float macro = fbm(wp * 2.8);
	float chisel = vnoise(wp * vec2(22.0, 8.5) + macro * 1.4) * 0.36 + vnoise(wp * 38.0) * 0.22;
	return bevel * 0.58 + macro * 0.26 + chisel * 0.16;
}

float rain_ripple(vec2 wp, float t) {
	vec2 cell = floor(wp * 1.65);
	float rnd = h21(cell);
	float cyc = fract(t * 1.35 + rnd * 7.13);
	vec2 center = (cell + vec2(0.25 + 0.5 * rnd, 0.25 + 0.5 * h21(cell + vec2(3.1, 1.7)))) / 1.65;
	float r = length(wp - center);
	return smoothstep(0.045, 0.0, abs(r - cyc * 0.34)) * (1.0 - cyc);
}

float soft_rect_shadow(vec2 p, vec2 center, vec2 half_ext, float penumbra) {
	vec2 d = abs(p - center) - half_ext;
	float sdf = length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0);
	return 1.0 - smoothstep(-penumbra * 0.35, penumbra * 0.65, sdf);
}

float box_ao(vec2 p, vec2 center, vec2 half_ext, float falloff) {
	vec2 d = abs(p - center) - half_ext;
	float dist = length(max(d, vec2(0.0)));
	return 1.0 - 0.44 * (1.0 - smoothstep(0.0, falloff, dist));
}

float canopy_gobo_field(vec2 wp, vec2 s_shift, float t) {
	vec2 sway = vec2(sin(t * 0.72) * 0.10, cos(t * 0.58) * 0.08);
	vec2 canopy_uv = wp - s_shift * 2.45 + sway;
	float clumps = smoothstep(0.43, 0.71, fbm(canopy_uv * 1.42)) * 0.65
		+ smoothstep(0.47, 0.75, vnoise(canopy_uv * 3.85 + sway * 1.6)) * 0.35;
	// Overhanging pine & bamboo groves framing NW, West, NE, and SE edges while keeping central arena sunlit!
	float nw_pine = 1.0 - smoothstep(1.8, 4.9, length(wp - vec2(-3.8, -2.3)));
	float ne_pine = 1.0 - smoothstep(1.9, 5.2, length(wp - vec2(4.4, -2.6)));
	float sw_bough = 1.0 - smoothstep(1.6, 4.3, length(wp - vec2(-4.4, 2.9)));
	float se_bamboo = 1.0 - smoothstep(1.5, 4.1, length(wp - vec2(4.8, 2.5)));
	float grove_env = clamp(nw_pine * 0.92 + ne_pine * 0.88 + sw_bough * 0.80 + se_bamboo * 0.82, 0.0, 1.0);
	return clamp(clumps * grove_env * 1.18, 0.0, 0.92);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_local = VERTEX;
}

void fragment() {
	vec2 wp = v_world.xz;
	vec2 lp = v_local.xz;
	float eps = 0.020;
	float h0 = stone_height(wp, lp);
	float hx = stone_height(wp + vec2(eps, 0.0), lp + vec2(eps, 0.0));
	float hz = stone_height(wp + vec2(0.0, eps), lp + vec2(0.0, eps));
	vec3 grad_w = vec3((hx - h0) / eps, 0.0, (hz - h0) / eps);
	NORMAL = normalize(NORMAL - (VIEW_MATRIX * vec4(grad_w, 0.0)).xyz * (0.42 - wetness * 0.12));

	float edge = min(0.5 - abs(lp.x), 0.5 - abs(lp.y));
	float bevel_rim = smoothstep(0.0, 0.052, edge);
	float lip_highlight = smoothstep(0.016, 0.052, edge) * (1.0 - smoothstep(0.052, 0.115, edge));

	// Per-slab quarried mineral variation (cool青石 slate + warm iron-ochre sandstone veins)
	vec2 slab_cell = floor((wp + vec2(6.35, 3.88)) / vec2(0.78, 0.58));
	float slab_hash = h21(slab_cell);
	float macro = fbm(wp * 1.35);
	float slab_var = clamp(fbm(wp * 0.58 + vec2(3.7, -2.1)) * 0.65 + slab_hash * 0.35, 0.0, 1.0);
	float fine = vnoise(wp * 28.0);
	float moss_mask = smoothstep(0.53, 0.76, fbm(wp * 0.92 + vec2(2.1, -1.4))) * (1.0 - smoothstep(0.02, 0.16, edge) * 0.55);
	float center_wear = 1.0 - smoothstep(1.3, 4.4, length(wp - vec2(0.1, 0.15)));

	vec3 cool_bluestone = base_stone.rgb * vec3(0.86, 0.93, 0.99);
	vec3 warm_sandstone = base_stone.rgb * vec3(1.08, 1.01, 0.89);
	vec3 col = mix(cool_bluestone, warm_sandstone, smoothstep(0.24, 0.76, slab_var));
	col *= 0.84 + 0.22 * macro + 0.10 * fine + (slab_hash - 0.5) * 0.08;
	col += vec3(0.052, 0.048, 0.040) * lip_highlight;
	col = mix(vec3(0.36, 0.38, 0.34), col, 0.50 + 0.50 * bevel_rim);
	col = mix(col, vec3(0.24, 0.33, 0.20), moss_mask * (1.0 - center_wear * 0.72) * 0.56);

	// Soft Distance-Hardening Penumbra Shadows from Roof Eaves, Colonnade, Walls & Landmarks!
	float sh_hall = soft_rect_shadow(wp, vec2(-2.66, -4.53) + sun_shift * 2.05, vec2(3.84, 1.45), 0.88);
	float sh_west = soft_rect_shadow(wp, vec2(-5.57, -0.22) + sun_shift * 1.85, vec2(0.96, 3.72), 0.82);
	float sh_wall = soft_rect_shadow(wp, vec2(4.78, -4.58) + sun_shift * 1.45, vec2(3.92, 0.34), 0.65);
	float sh_bed1 = soft_rect_shadow(wp, vec2(-3.85, 3.42) + sun_shift * 0.42, vec2(1.30, 0.38), 0.42);
	float sh_bed2 = soft_rect_shadow(wp, vec2(3.00, 3.46) + sun_shift * 0.42, vec2(1.22, 0.38), 0.42);
	float sh_crate = soft_rect_shadow(wp, vec2(5.05, 2.05) + sun_shift * 0.38, vec2(0.46, 0.42), 0.38);
	float arch_shade = max(max(sh_hall, sh_west), max(max(sh_wall, sh_crate), max(sh_bed1, sh_bed2) * 0.75)) * arch_shadow_mask;

	// Swaying Pine & Bamboo Dappled Canopy Gobo!
	float dapple_shade = canopy_gobo_field(wp, sun_shift, wind_time);
	float total_shade = clamp(max(arch_shade * 0.78, dapple_shade * 0.68), 0.0, 0.84) * (1.0 - wetness * 0.52);

	// True GI Color Temperature Split: Warm Golden Sunlight vs Cool Mountain-Sky Indigo Shadow!
	vec3 gi_light = mix(sun_warm, sky_cool, total_shade);
	col *= gi_light;

	// Architectural Contact Ambient Occlusion around Hall, Galleries, Rail, Planters & Crates!
	float ao = 1.0;
	ao *= box_ao(wp, vec2(-2.66, -4.35), vec2(3.6, 1.25), 0.88);
	ao *= box_ao(wp, vec2(-5.55, -0.25), vec2(0.68, 3.65), 0.78);
	ao *= box_ao(wp, vec2(-3.85, 3.42), vec2(1.32, 0.40), 0.62);
	ao *= box_ao(wp, vec2(3.00, 3.46), vec2(1.24, 0.40), 0.62);
	ao *= box_ao(wp, vec2(5.82, -1.74), vec2(0.28, 1.85), 0.58);
	ao *= box_ao(wp, vec2(5.05, 2.05), vec2(0.48, 0.42), 0.52);
	col *= mix(1.0, ao, arch_shadow_mask);

	// Warm Palace Lantern & Candlelit Hall Radiosity Bounce (glows inside cool eaves shadows & rain puddles!)
	float l1 = exp(-length(wp - vec2(-4.65, -2.05)) * 0.76);
	float l2 = exp(-length(wp - vec2(-4.65, 1.85)) * 0.76);
	float l3 = exp(-length(wp - vec2(-2.66, -3.35)) * 0.70);
	float l4 = exp(-length(wp - vec2(-4.80, -3.60)) * 0.88) + exp(-length(wp - vec2(-0.52, -3.60)) * 0.88);
	float warm_pool = l1 + l2 + l3 * 1.15 + l4 * 0.55;
	vec3 lantern_gi = vec3(1.0, 0.50, 0.19) * (warm_pool * lantern_strength * (0.20 + 0.22 * total_shade));
	col += lantern_gi * (1.0 - wetness * 0.4);

	// Night-Rain Wet Porous Darkening + Shimmering Red Palace Lantern Puddle Reflections + Subtle Rain Ripples!
	float puddle = smoothstep(0.38, 0.70, macro) * wetness;
	col *= mix(1.0, 0.66, wetness);
	float rip = (rain_ripple(wp * 0.85, wind_time) * 0.75 + rain_ripple(wp * 1.18 + vec2(2.4, -1.8), wind_time * 1.13) * 0.55) * wetness;
	vec3 wet_refl = vec3(1.0, 0.46, 0.19) * (warm_pool * (0.36 + 0.38 * puddle) * wetness);
	wet_refl += vec3(0.56, 0.74, 0.98) * (rip * 0.20 + puddle * 0.07);

	ALBEDO = col;
	EMISSION = wet_refl + lantern_gi * 0.28;
	float dry_rough = mix(0.78, 0.40, center_wear * 0.65 + (1.0 - bevel_rim) * 0.18);
	ROUGHNESS = mix(dry_rough, mix(0.22, 0.09, puddle), wetness);
	SPECULAR = mix(0.48, 0.92, wetness);
}
"""
	if _mortar_bed_shader == null:
		_mortar_bed_shader = Shader.new()
		_mortar_bed_shader.code = """
shader_type spatial;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec2 sun_shift = vec2(1.08, 0.76);
uniform vec3 sun_warm = vec3(1.08, 1.00, 0.88);
uniform vec3 sky_cool = vec3(0.45, 0.56, 0.72);
uniform float arch_shadow_mask = 1.0;
varying vec3 v_world;
float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
float soft_rect_shadow(vec2 p, vec2 center, vec2 half_ext, float penumbra) {
	vec2 d = abs(p - center) - half_ext;
	float sdf = length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0);
	return 1.0 - smoothstep(-penumbra * 0.35, penumbra * 0.65, sdf);
}
void vertex() { v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 wp = v_world.xz;
	float n = vnoise(wp * 4.5) * 0.6 + vnoise(wp * 16.0) * 0.4;
	float moss = smoothstep(0.48, 0.76, vnoise(wp * 1.2 + vec2(3.1, -1.7)));
	float center_wear = 1.0 - smoothstep(1.2, 4.2, length(wp));
	vec3 sandy_mortar = vec3(0.36, 0.35, 0.31) * (0.84 + 0.28 * n);
	vec3 mossy_joint = vec3(0.21, 0.30, 0.18);
	vec3 col = mix(sandy_mortar, mossy_joint, moss * (1.0 - center_wear * 0.65) * 0.72);
	float sh = max(
		soft_rect_shadow(wp, vec2(-2.66, -4.53) + sun_shift * 2.05, vec2(3.84, 1.45), 0.88),
		soft_rect_shadow(wp, vec2(-5.57, -0.22) + sun_shift * 1.85, vec2(0.96, 3.72), 0.82)
	) * 0.78 * (1.0 - wetness * 0.5) * arch_shadow_mask;
	col *= mix(sun_warm, sky_cool, sh);
	ALBEDO = col * mix(1.0, 0.54, wetness);
	ROUGHNESS = mix(0.92, 0.20, wetness);
	SPECULAR = mix(0.22, 0.82, wetness);
}
"""
	if _scar_decal_shader == null:
		_scar_decal_shader = Shader.new()
		_scar_decal_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform int scar_mode = 0; // 0: crater, 1: frost, 2: scorch_thunder
uniform vec4 tint : source_color = vec4(0.2, 0.2, 0.2, 0.85);
void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float r = length(p);
	if (r > 1.0) { discard; }
	float ang = atan(p.y, p.x);
	float spokes = abs(sin(ang * 5.0 + r * 4.0)) * abs(cos(ang * 3.0 - r * 2.5));
	if (scar_mode == 0) {
		float crack = smoothstep(0.18, 0.02, spokes * r) * (1.0 - smoothstep(0.55, 0.98, r));
		float pit = 1.0 - smoothstep(0.0, 0.42, r);
		float a = clamp(pit * 0.78 + crack * 0.85, 0.0, 0.92) * tint.a;
		ALBEDO = mix(vec3(0.11, 0.10, 0.09), vec3(0.28, 0.26, 0.22), crack);
		ALPHA = a;
	} else if (scar_mode == 1) {
		float crystal = smoothstep(0.32, 0.04, abs(sin(ang * 6.0)) * r);
		float sheet = (1.0 - smoothstep(0.35, 0.96, r)) * 0.58 + crystal * 0.52;
		ALBEDO = mix(vec3(0.52, 0.88, 0.98), vec3(0.92, 0.99, 1.0), crystal);
		ALPHA = clamp(sheet, 0.0, 0.78) * tint.a;
	} else {
		float bolt = smoothstep(0.14, 0.01, spokes * r) * (1.0 - smoothstep(0.50, 0.98, r));
		float char_pit = 1.0 - smoothstep(0.0, 0.52, r);
		ALBEDO = mix(vec3(0.07, 0.05, 0.09), vec3(0.82, 0.52, 1.0), bolt * 0.85);
		ALPHA = clamp(char_pit * 0.76 + bolt * 0.88, 0.0, 0.90) * tint.a;
	}
}
"""
	if _clay_glaze_shader == null:
		_clay_glaze_shader = Shader.new()
		_clay_glaze_shader.code = """
shader_type spatial;

uniform vec4 glaze_boost : source_color = vec4(0.16, 0.56, 0.53, 1.0);
uniform float wind_time = 0.0;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
varying vec3 v_local;
varying vec3 v_world;

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_local = VERTEX;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float pitch = 0.228;
	float u_tile = fract((v_local.x + 12.0) / pitch) * 2.0 - 1.0;
	float course_u = fract(abs(v_local.z) / 0.263);

	float ridge = 1.0 - smoothstep(0.30, 0.74, abs(u_tile));
	float nx = sin(u_tile * 3.14159) * 0.54;
	float nz = smoothstep(0.82, 1.0, course_u) * 0.38;
	vec3 world_pert = (MODEL_MATRIX * vec4(nx, 0.0, nz, 0.0)).xyz;
	NORMAL = normalize(NORMAL - (VIEW_MATRIX * vec4(world_pert, 0.0)).xyz * 0.56);

	float lum = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	vec3 deep_teal = vec3(0.07, 0.26, 0.29);
	vec3 bright_celadon = vec3(0.26, 0.68, 0.62);
	vec3 glaze = mix(deep_teal, bright_celadon, clamp((lum - 0.16) * 1.90, 0.0, 1.0));
	glaze = mix(glaze, COLOR.rgb * vec3(0.70, 1.24, 1.18), 0.36);

	// Concave pan-valley moss/soot AO + overlapping drip-lip shadow + swaying tree-bough dapple on roof!
	float valley_ao = mix(0.50, 1.14, ridge);
	float lip_ao = 1.0 - 0.32 * smoothstep(0.80, 0.98, course_u);
	vec2 sway = vec2(sin(wind_time * 0.7) * 0.09, cos(wind_time * 0.55) * 0.07);
	float roof_dapple = smoothstep(0.48, 0.76, vnoise((v_world.xz + sway) * 1.55)) * 0.34;
	glaze *= valley_ao * lip_ao * (1.0 - roof_dapple);
	glaze += vec3(0.10, 0.19, 0.17) * pow(max(0.0, ridge), 2.8) * (1.0 - roof_dapple);

	ALBEDO = glaze * mix(1.0, 0.78, wetness);
	ROUGHNESS = mix(mix(0.38, 0.14, ridge), 0.08, wetness);
	SPECULAR = mix(0.86, 0.96, wetness);
	METALLIC = 0.10;
}
"""
	if _glazed_roof_shader == null:
		_glazed_roof_shader = Shader.new()
		_glazed_roof_shader.code = """
shader_type spatial;

uniform vec4 glaze_color : source_color = vec4(0.16, 0.48, 0.45, 1.0);
uniform float wind_time = 0.0;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
varying vec3 v_local;
varying vec3 v_world;

float hash1(float n) {
	return fract(sin(n * 91.3458) * 47453.5453);
}
float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_local = VERTEX;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float pitch = 0.22;
	float col_id = floor(v_local.x / pitch);
	float u_tile = fract(v_local.x / pitch) * 2.0 - 1.0;
	float is_ridge = 1.0 - smoothstep(0.38, 0.62, abs(u_tile));
	float nx = sin(u_tile * 3.14159) * 0.58;
	vec3 world_pert = (MODEL_MATRIX * vec4(nx, 0.0, 0.0, 0.0)).xyz;
	NORMAL = normalize(NORMAL - (VIEW_MATRIX * vec4(world_pert, 0.0)).xyz * 0.58);

	float tile_var = hash1(col_id + floor(v_local.z / 0.28) * 19.0);
	vec3 col = mix(glaze_color.rgb * vec3(0.76, 1.08, 1.06), glaze_color.rgb * vec3(1.14, 1.04, 0.92), tile_var * 0.55);
	vec2 sway = vec2(sin(wind_time * 0.7) * 0.09, cos(wind_time * 0.55) * 0.07);
	float dapple = smoothstep(0.48, 0.76, vnoise((v_world.xz + sway) * 1.55)) * 0.32;
	col *= mix(0.50, 1.14, is_ridge) * (1.0 - dapple);
	col += vec3(0.07, 0.14, 0.13) * pow(max(0.0, is_ridge), 2.6);
	ALBEDO = col * mix(1.0, 0.78, wetness);
	ROUGHNESS = mix(mix(0.40, 0.15, is_ridge), 0.08, wetness);
	SPECULAR = 0.84;
}
"""
	if _plaster_wall_shader == null:
		_plaster_wall_shader = Shader.new()
		_plaster_wall_shader.code = """
shader_type spatial;

uniform vec4 wall_tint : source_color = vec4(0.75, 0.72, 0.65, 1.0);
uniform float wind_time = 0.0;
uniform float wind_gust = 0.40;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
varying vec3 v_world;

float h21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float coord_h = v_world.x + v_world.z;
	float y = v_world.y;
	float is_wainscot = 1.0 - smoothstep(0.90, 0.96, y);
	float row = floor(y / 0.115);
	float bx = fract((coord_h + mod(row, 2.0) * 0.14) / 0.28);
	float by = fract(y / 0.115);
	float mortar = (1.0 - smoothstep(0.0, 0.08, min(bx, 1.0 - bx))) + (1.0 - smoothstep(0.0, 0.12, min(by, 1.0 - by)));
	mortar = clamp(mortar, 0.0, 1.0);

	float stucco = vnoise(vec2(coord_h, y) * 5.5) * 0.62 + vnoise(vec2(coord_h, y) * 19.0) * 0.38;
	vec3 plaster_col = wall_tint.rgb * (0.84 + 0.22 * stucco);
	float drip = vnoise(vec2(coord_h * 9.5, y * 1.2));
	float damp = (1.0 - smoothstep(0.25, 0.78, y)) * 0.42;
	float eaves_ao = smoothstep(1.32, 2.12, y) * (0.44 + 0.14 * drip);

	// Poetic Swaying Bamboo & Pine Silhouette Shadows on White Plaster Wall (粉墙竹影随风摇曳)!
	float sway_amp = 0.16 + 0.28 * wind_gust;
	float wall_sway = sin(wind_time * 1.65 + coord_h * 0.65) * sway_amp * clamp(y * 0.55, 0.1, 1.0)
		+ sin(wind_time * 3.10 - y * 1.4) * 0.06 * wind_gust;
	vec2 b_uv = vec2(coord_h + wall_sway, y * 1.15);
	float culm_shadow = smoothstep(0.62, 0.84, vnoise(vec2(b_uv.x * 2.6, b_uv.y * 0.45)))
		* smoothstep(0.42, 0.76, vnoise(b_uv * vec2(4.2, 5.4) + vec2(wall_sway * 1.8, 0.0)));
	float sun_gap = smoothstep(0.70, 0.92, vnoise(b_uv * 2.8 - vec2(wind_time * 0.18, 0.0))) * (1.0 - wetness * 0.7);
	plaster_col = mix(plaster_col, plaster_col * vec3(0.56, 0.63, 0.74), culm_shadow * 0.48 * (1.0 - wetness * 0.45));
	plaster_col += vec3(0.11, 0.09, 0.05) * sun_gap * (1.0 - eaves_ao);

	plaster_col = mix(plaster_col, vec3(0.25, 0.31, 0.22), damp * vnoise(vec2(coord_h * 3.2, y * 4.0)));
	plaster_col = mix(plaster_col, plaster_col * vec3(0.42, 0.48, 0.58), eaves_ao);

	vec3 brick_col = mix(vec3(0.26, 0.30, 0.33) * (0.82 + 0.30 * stucco), vec3(0.46, 0.45, 0.41), mortar * 0.58);
	brick_col = mix(brick_col, vec3(0.18, 0.25, 0.16), damp * 0.72);

	vec3 out_col = mix(plaster_col, brick_col, is_wainscot);
	ALBEDO = out_col * mix(1.0, 0.72, wetness);
	ROUGHNESS = mix(mix(0.88, 0.74, is_wainscot), 0.38, wetness);
}
"""
	if _foliage_canopy_shader == null:
		_foliage_canopy_shader = Shader.new()
		_foliage_canopy_shader.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;

uniform float wind_time = 0.0;
uniform float wind_gust = 0.40;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sun_warm = vec3(1.10, 1.02, 0.89);
uniform vec3 qi_origin = vec3(0.0);
uniform vec3 qi_push = vec3(0.0);

varying vec3 v_world;
varying float v_sun_glint;

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 world_to_local_disp(mat4 m, vec3 wd) {
	vec3 c0 = m[0].xyz;
	vec3 c1 = m[1].xyz;
	vec3 c2 = m[2].xyz;
	return vec3(
		dot(wd, c0) / max(0.0001, dot(c0, c0)),
		dot(wd, c1) / max(0.0001, dot(c1, c1)),
		dot(wd, c2) / max(0.0001, dot(c2, c2))
	);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h_flex = clamp(max((wp.y - 0.25) / 3.4, 1.0 - UV.y), 0.0, 1.15);
	float flutter_w = max(0.28, clamp(UV.x, 0.0, 1.0));
	float phase = wp.x * 0.62 + wp.z * 0.48;

	// 1. Macro Mountain Breeze & Gust Roll (NW -> SE) + Secondary Bough Bob + Needle Flutter!
	float amp = (0.15 + 0.24 * wind_gust) * pow(h_flex, 1.32);
	float primary = sin(wind_time * 1.65 - phase) * 0.68 + sin(wind_time * 0.92 - phase * 0.55) * 0.32;
	float flutter = sin(wind_time * 5.8 + wp.x * 3.8 - wp.z * 3.1 + wp.y * 2.4) * (0.026 + 0.042 * wind_gust) * flutter_w * h_flex;
	vec2 qi_d = qi_push.xz * exp(-length(wp.xz - qi_origin.xz) * 0.34) * h_flex * 0.44;

	vec3 w_disp = vec3(
		primary * amp * 0.84 + flutter + qi_d.x,
		-abs(primary) * amp * 0.22 + flutter * 0.45,
		primary * amp * 0.54 - flutter * 0.65 + qi_d.y
	);
	VERTEX += world_to_local_disp(MODEL_MATRIX, w_disp);

	// Smooth rounded cloud-canopy normals + dynamic wind-tilted sunlight shimmer!
	vec3 cloud_nrm = normalize(mix(NORMAL, normalize(vec3(VERTEX.x * 0.25, 1.0, VERTEX.z * 0.25)), 0.74));
	NORMAL = normalize(cloud_nrm + vec3(w_disp.x * 1.25, 0.0, w_disp.z * 1.25));
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_sun_glint = clamp(primary * 0.5 + 0.5 + flutter * 6.0, 0.0, 1.0) * (0.35 + 0.65 * wind_gust);
}

void fragment() {
	float micro = vnoise(v_world.xz * 14.0 + v_world.y * 8.0);
	float height_sun = clamp((v_world.y - 0.3) / 3.2, 0.0, 1.0);
	// Match linear-space ancient Shu pine needle albedo across both SurfaceTool & glTF meshes!
	float ao_shade = clamp(dot(COLOR.rgb, vec3(0.25, 0.55, 0.20)) / 0.26, 0.38, 1.18);
	vec3 base_c = vec3(0.068, 0.138, 0.082) * ao_shade;
	vec3 deep_bough = base_c * vec3(0.50, 0.66, 0.72);
	vec3 sunlit_crown = base_c * vec3(1.28, 1.24, 0.88) + vec3(0.022, 0.034, 0.010);
	vec3 col = mix(deep_bough, sunlit_crown, smoothstep(0.14, 0.86, height_sun * 0.68 + micro * 0.42));
	// Dynamic wind-turned leaf glint: boughs tilting into sunlight catch warm golden-emerald shimmer!
	col += sun_warm * vec3(0.055, 0.072, 0.024) * v_sun_glint * height_sun * (1.0 - wetness * 0.55);
	col *= mix(1.0, 0.70, wetness);
	ALBEDO = col;
	EMISSION = col * (0.04 + 0.05 * v_sun_glint) * height_sun;
	ROUGHNESS = mix(0.74, 0.32, wetness);
	SPECULAR = mix(0.20, 0.58, wetness);
}
"""
	if _gnarled_bark_shader == null:
		_gnarled_bark_shader = Shader.new()
		_gnarled_bark_shader.code = """
shader_type spatial;

uniform float wind_time = 0.0;
uniform float wind_gust = 0.40;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec3 qi_origin = vec3(0.0);
uniform vec3 qi_push = vec3(0.0);

varying vec3 v_world;

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 world_to_local_disp(mat4 m, vec3 wd) {
	vec3 c0 = m[0].xyz;
	vec3 c1 = m[1].xyz;
	vec3 c2 = m[2].xyz;
	return vec3(
		dot(wd, c0) / max(0.0001, dot(c0, c0)),
		dot(wd, c1) / max(0.0001, dot(c1, c1)),
		dot(wd, c2) / max(0.0001, dot(c2, c2))
	);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h_flex = clamp((wp.y - 0.25) / 3.4, 0.0, 1.15);
	float phase = wp.x * 0.62 + wp.z * 0.48;
	float amp = (0.15 + 0.24 * wind_gust) * pow(h_flex, 1.32);
	float primary = sin(wind_time * 1.65 - phase) * 0.68 + sin(wind_time * 0.92 - phase * 0.55) * 0.32;
	vec2 qi_d = qi_push.xz * exp(-length(wp.xz - qi_origin.xz) * 0.34) * h_flex * 0.44;
	vec3 w_disp = vec3(primary * amp * 0.84 + qi_d.x, -abs(primary) * amp * 0.22, primary * amp * 0.54 + qi_d.y);
	VERTEX += world_to_local_disp(MODEL_MATRIX, w_disp);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float scales = vnoise(vec2((v_world.x - v_world.z) * 16.0, v_world.y * 6.5));
	float fissures = smoothstep(0.28, 0.72, scales);
	float root_moss = (1.0 - smoothstep(0.05, 0.75, v_world.y)) * vnoise(v_world.xz * 5.0);
	vec3 furrow = vec3(0.14, 0.10, 0.08);
	vec3 plate = vec3(0.34, 0.23, 0.17);
	vec3 col = mix(furrow, plate, fissures);
	col = mix(col, vec3(0.18, 0.27, 0.16), root_moss * 0.65);
	// Dappled sunlight moving along the pine trunk!
	float sun_dapple = smoothstep(0.58, 0.85, vnoise(v_world.xz * 2.4 + vec2(sin(wind_time * 1.4) * 0.22, v_world.y * 0.6)));
	col *= 0.88 + 0.28 * sun_dapple;
	ALBEDO = col * mix(1.0, 0.68, wetness);
	ROUGHNESS = mix(0.88, 0.42, wetness);
	SPECULAR = 0.18;
}
"""
	if _bamboo_culm_shader == null:
		_bamboo_culm_shader = Shader.new()
		_bamboo_culm_shader.code = """
shader_type spatial;

uniform float wind_time = 0.0;
uniform float wind_gust = 0.40;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec3 qi_origin = vec3(0.0);
uniform vec3 qi_push = vec3(0.0);

vec3 world_to_local_disp(mat4 m, vec3 wd) {
	vec3 c0 = m[0].xyz;
	vec3 c1 = m[1].xyz;
	vec3 c2 = m[2].xyz;
	return vec3(
		dot(wd, c0) / max(0.0001, dot(c0, c0)),
		dot(wd, c1) / max(0.0001, dot(c1, c1)),
		dot(wd, c2) / max(0.0001, dot(c2, c2))
	);
}

void vertex() {
	vec3 inst_w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float h_n = clamp(1.0 - UV.y, 0.0, 1.0);
	float cant = pow(h_n, 1.65);
	float ph = inst_w.x * 0.75 + inst_w.z * 0.55;
	float sway = sin(wind_time * 1.95 - ph) * 0.68 + sin(wind_time * 3.25 - ph * 1.3) * 0.32;
	float amp = (0.20 + 0.30 * wind_gust) * cant;
	vec2 qi_d = qi_push.xz * exp(-length(inst_w.xz - qi_origin.xz) * 0.38) * cant * 0.56;
	vec3 wd = vec3(sway * amp * 0.85 + qi_d.x, -abs(sway) * amp * 0.20, sway * amp * 0.52 + qi_d.y);
	VERTEX += world_to_local_disp(MODEL_MATRIX, wd);
}

void fragment() {
	vec3 jade_culm = vec3(0.24, 0.44, 0.22) * COLOR.rgb;
	ALBEDO = jade_culm * mix(1.0, 0.72, wetness);
	ROUGHNESS = mix(0.34, 0.14, wetness);
	SPECULAR = mix(0.62, 0.88, wetness);
}
"""
	if _bamboo_leaf_shader == null:
		_bamboo_leaf_shader = Shader.new()
		_bamboo_leaf_shader.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;

uniform float wind_time = 0.0;
uniform float wind_gust = 0.40;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sun_warm = vec3(1.10, 1.02, 0.89);
uniform vec3 qi_origin = vec3(0.0);
uniform vec3 qi_push = vec3(0.0);

varying float v_shimmer;
varying float v_hue;

vec3 world_to_local_disp(mat4 m, vec3 wd) {
	vec3 c0 = m[0].xyz;
	vec3 c1 = m[1].xyz;
	vec3 c2 = m[2].xyz;
	return vec3(
		dot(wd, c0) / max(0.0001, dot(c0, c0)),
		dot(wd, c1) / max(0.0001, dot(c1, c1)),
		dot(wd, c2) / max(0.0001, dot(c2, c2))
	);
}

void vertex() {
	vec3 inst_w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h_n = clamp(1.0 - UV.y, 0.0, 1.0);
	float leaf_t = clamp(UV.x, 0.0, 1.0);
	float cant = pow(h_n, 1.65);
	float ph = inst_w.x * 0.75 + inst_w.z * 0.55;

	// Exact culm displacement + crisp high-frequency lanceolate bamboo leaf flutter!
	float sway = sin(wind_time * 1.95 - ph) * 0.68 + sin(wind_time * 3.25 - ph * 1.3) * 0.32;
	float amp = (0.20 + 0.30 * wind_gust) * cant;
	float rustle = sin(wind_time * 7.6 + wp.x * 6.5 - wp.z * 5.2 + wp.y * 4.0) * (0.036 + 0.058 * wind_gust) * leaf_t;
	vec2 qi_d = qi_push.xz * exp(-length(inst_w.xz - qi_origin.xz) * 0.38) * (cant * 0.56 + leaf_t * 0.18);

	vec3 wd = vec3(
		sway * amp * 0.85 + rustle + qi_d.x,
		-abs(sway) * amp * 0.20 + rustle * 0.55,
		sway * amp * 0.52 - rustle * 0.70 + qi_d.y
	);
	VERTEX += world_to_local_disp(MODEL_MATRIX, wd);
	NORMAL = normalize(NORMAL + vec3(wd.x * 2.2, 0.45, wd.z * 2.2));
	v_shimmer = clamp(sway * 0.5 + 0.5 + rustle * 8.0, 0.0, 1.0) * leaf_t;
	v_hue = clamp(COLOR.g, 0.0, 1.0);
}

void fragment() {
	vec3 deep_leaf = mix(vec3(0.12, 0.28, 0.14), vec3(0.18, 0.36, 0.17), v_hue);
	vec3 sunlit_jade = mix(vec3(0.28, 0.52, 0.22), vec3(0.38, 0.58, 0.24), v_hue);
	vec3 col = mix(deep_leaf, sunlit_jade, clamp(COLOR.b * 0.65 + v_shimmer * 0.45, 0.0, 1.0));
	col += sun_warm * vec3(0.14, 0.18, 0.06) * v_shimmer * (1.0 - wetness * 0.5);
	col *= mix(1.0, 0.68, wetness);
	ALBEDO = col;
	EMISSION = col * (0.06 + 0.08 * v_shimmer);
	ROUGHNESS = mix(0.56, 0.22, wetness);
	SPECULAR = mix(0.38, 0.78, wetness);
}
"""
	if _mountain_turf_shader == null:
		_mountain_turf_shader = Shader.new()
		_mountain_turf_shader.code = """
shader_type spatial;

uniform float wetness : hint_range(0.0, 1.0) = 0.0;
varying vec3 v_world;

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 wp = v_world.xz;
	float m1 = vnoise(wp * 1.45);
	float m2 = vnoise(wp * 5.8 + vec2(2.3, -1.7));
	float fine_needles = vnoise(wp * 22.0);
	vec3 dark_loam = vec3(0.16, 0.18, 0.14);
	vec3 lush_moss = vec3(0.21, 0.30, 0.18);
	vec3 fallen_pine = vec3(0.34, 0.27, 0.17);
	vec3 col = mix(dark_loam, lush_moss, smoothstep(0.28, 0.72, m1));
	col = mix(col, fallen_pine, smoothstep(0.62, 0.88, m2) * 0.55);
	col *= 0.82 + 0.32 * fine_needles;
	// Subtle mountain mist aerial perspective at far perimeter
	float dist_mist = smoothstep(6.2, 11.5, length(wp));
	col = mix(col, vec3(0.32, 0.40, 0.46), dist_mist * 0.38);
	ALBEDO = col * mix(1.0, 0.62, wetness);
	ROUGHNESS = mix(0.92, 0.36, wetness);
}
"""
	if _lantern_silk_shader == null:
		_lantern_silk_shader = Shader.new()
		_lantern_silk_shader.code = """
shader_type spatial;

uniform float glow_power = 1.0;

void fragment() {
	float ribs = abs(sin(UV.x * 3.14159265 * 10.0));
	float core_vert = sin(UV.y * 3.14159265);
	vec3 crimson_silk = mix(vec3(0.58, 0.11, 0.08), vec3(0.92, 0.24, 0.14), ribs * 0.7 + 0.3);
	vec3 candle_heart = vec3(1.0, 0.76, 0.34) * pow(max(0.0, core_vert), 1.6);
	ALBEDO = crimson_silk;
	EMISSION = (crimson_silk * 0.55 + candle_heart * 0.95) * glow_power;
	ROUGHNESS = 0.48;
}
"""
	if _sunbeam_shader == null:
		_sunbeam_shader = Shader.new()
		_sunbeam_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;

uniform vec4 beam_color : source_color = vec4(1.0, 0.90, 0.68, 0.11);
uniform float wind_time = 0.0;
uniform float wind_gust = 0.40;

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float across = pow(sin(clamp(UV.x, 0.0, 1.0) * 3.14159265), 2.2);
	float along = smoothstep(0.0, 0.28, UV.y) * (1.0 - smoothstep(0.58, 1.0, UV.y));
	// Overhanging pine-bough shutters slice & shimmer dynamically across the Tyndall sunbeams!
	float bough_sway = sin(wind_time * 1.48) * (0.28 + 0.35 * wind_gust);
	float shutter = 0.48 + 0.52 * smoothstep(0.28, 0.78, vnoise(vec2(UV.x * 7.2 + bough_sway, UV.y * 1.8 - wind_time * 0.09)));
	float fine_rays = 0.72 + 0.28 * sin(UV.x * 26.0 + bough_sway * 5.0);
	float view_fade = smoothstep(0.08, 0.52, abs(dot(NORMAL, VIEW)));
	float a = across * along * shutter * fine_rays * view_fade * beam_color.a;
	if (a < 0.002) {
		discard;
	}
	ALBEDO = beam_color.rgb * a;
}
"""
	if _pbr_bluestone_shader == null:
		_pbr_bluestone_shader = Shader.new()
		_pbr_bluestone_shader.code = """
shader_type spatial;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : filter_linear_mipmap, repeat_enable;
uniform float normal_strength : hint_range(0.0, 2.0) = 0.72;
uniform float wind_time = 0.0;
uniform float wind_gust = 0.40;
uniform vec2 lantern_sway = vec2(0.0, 0.0);
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec2 sun_shift = vec2(1.08, 0.76);
uniform vec3 sun_warm = vec3(1.12, 1.03, 0.89);
uniform vec3 sky_cool = vec3(0.45, 0.56, 0.72);
uniform float lantern_strength = 0.68;
uniform float arch_shadow_mask = 1.0;

varying vec3 v_world;

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	return vnoise(p) * 0.55 + vnoise(p * 2.3 + vec2(5.2, 1.3)) * 0.30 + vnoise(p * 5.7) * 0.15;
}
float rain_ripple(vec2 wp, float t) {
	vec2 cell = floor(wp * 1.65);
	float rnd = h21(cell);
	float cyc = fract(t * 1.35 + rnd * 7.13);
	vec2 center = (cell + vec2(0.25 + 0.5 * rnd, 0.25 + 0.5 * h21(cell + vec2(3.1, 1.7)))) / 1.65;
	return smoothstep(0.045, 0.0, abs(length(wp - center) - cyc * 0.34)) * (1.0 - cyc);
}
float soft_rect_shadow(vec2 p, vec2 center, vec2 half_ext, float penumbra) {
	vec2 d = abs(p - center) - half_ext;
	float sdf = length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0);
	return 1.0 - smoothstep(-penumbra * 0.35, penumbra * 0.65, sdf);
}
float box_ao(vec2 p, vec2 center, vec2 half_ext, float falloff) {
	vec2 d = abs(p - center) - half_ext;
	return 1.0 - 0.44 * (1.0 - smoothstep(0.0, falloff, length(max(d, vec2(0.0)))));
}
vec2 canopy_light_shadow(vec2 wp, vec2 s_shift, float t, float gust) {
	// Returns vec2(swaying_foliage_shadow, dancing_sun_fleck) synchronized with NW->SE wind gusts!
	float amp = 0.28 + 0.42 * gust;
	vec2 sway = vec2(
		sin(t * 1.65 - wp.x * 0.38 - wp.y * 0.28) * amp + sin(t * 3.15 + wp.y * 0.85) * 0.08 * gust,
		cos(t * 1.32 - wp.x * 0.30 - wp.y * 0.24) * (amp * 0.68)
	);
	vec2 canopy_uv = wp - s_shift * 2.35 + sway;
	float boughs = smoothstep(0.39, 0.67, fbm(canopy_uv * 1.56)) * 0.60
		+ smoothstep(0.44, 0.72, vnoise(canopy_uv * 4.4 + sway * 2.2)) * 0.40;
	float nw_pine = 1.0 - smoothstep(1.9, 5.8, length(wp - vec2(-3.6, -2.1)));
	float ne_bamboo = 1.0 - smoothstep(1.8, 5.6, length(wp - vec2(3.4, -2.4)));
	float sw_bough = 1.0 - smoothstep(1.6, 4.9, length(wp - vec2(-4.2, 2.7)));
	float se_bamboo = 1.0 - smoothstep(1.6, 4.8, length(wp - vec2(4.5, 2.3)));
	float grove_env = clamp(nw_pine * 0.96 + ne_bamboo * 0.92 + sw_bough * 0.88 + se_bamboo * 0.88 + 0.18, 0.0, 1.0);
	float shade = clamp(boughs * grove_env * 1.22, 0.0, 0.90);
	float gap_fleck = smoothstep(0.60, 0.86, vnoise(canopy_uv * 3.5 - sway * 1.6)) * (1.0 - boughs) * grove_env;
	return vec2(shade, clamp(gap_fleck * 1.55, 0.0, 1.0));
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 wp = v_world.xz;
	vec3 tex_col = texture(albedo_tex, UV).rgb;
	vec3 n_sample = texture(normal_tex, UV).rgb * 2.0 - 1.0;
	vec3 world_pert = vec3(n_sample.x, 0.0, n_sample.y);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(world_pert, 0.0)).xyz * (normal_strength * (1.0 - wetness * 0.30)));

	float macro = fbm(wp * 1.35);
	float center_wear = 1.0 - smoothstep(1.3, 4.4, length(wp - vec2(0.1, 0.15)));
	vec3 slab_var = mix(vec3(1.0), COLOR.rgb, 0.42);
	vec3 col = tex_col * slab_var * 1.04;

	// Damp mossy patina near planters & perimeter joints
	float moss_zone = smoothstep(0.54, 0.78, fbm(wp * 0.88 + vec2(2.1, -1.4))) * (1.0 - center_wear * 0.78);
	col = mix(col, vec3(0.22, 0.32, 0.19), moss_zone * 0.42);

	// Soft Penumbra Architectural Shadows + Swaying Pine/Bamboo Canopy Gobo + Passing Cloud Wave!
	float sh_hall = soft_rect_shadow(wp, vec2(-2.66, -4.53) + sun_shift * 2.05, vec2(3.84, 1.45), 0.88);
	float sh_west = soft_rect_shadow(wp, vec2(-5.57, -0.22) + sun_shift * 1.85, vec2(0.96, 3.72), 0.82);
	float sh_wall = soft_rect_shadow(wp, vec2(4.78, -4.58) + sun_shift * 1.45, vec2(3.92, 0.34), 0.65);
	float sh_bed1 = soft_rect_shadow(wp, vec2(-3.85, 3.42) + sun_shift * 0.42, vec2(1.30, 0.38), 0.42);
	float sh_bed2 = soft_rect_shadow(wp, vec2(3.00, 3.46) + sun_shift * 0.42, vec2(1.22, 0.38), 0.42);
	float sh_crate = soft_rect_shadow(wp, vec2(5.05, 2.05) + sun_shift * 0.38, vec2(0.46, 0.42), 0.38);
	float arch_shade = max(max(sh_hall, sh_west), max(max(sh_wall, sh_crate), max(sh_bed1, sh_bed2) * 0.75)) * arch_shadow_mask;

	vec2 c_ls = canopy_light_shadow(wp, sun_shift, wind_time, wind_gust);
	float dapple_shade = c_ls.x;
	float sun_fleck = c_ls.y * (1.0 - arch_shade * 0.85) * (1.0 - wetness * 0.65);

	// Drifting mountain cloud-band slowly gliding NW -> SE across the sunlit courtyard!
	float cloud_drift = 0.90 + 0.18 * smoothstep(0.28, 0.76, vnoise(wp * 0.22 - vec2(wind_time * 0.085, wind_time * 0.055)));
	float total_shade = clamp(max(arch_shade * 0.78, dapple_shade * 0.72), 0.0, 0.85) * (1.0 - wetness * 0.52);

	col *= mix(sun_warm * cloud_drift, sky_cool, total_shade);
	// Shimmering warm golden sun-flecks peeking between swaying boughs!
	col += sun_warm * vec3(0.11, 0.095, 0.055) * sun_fleck;

	float ao = 1.0;
	ao *= box_ao(wp, vec2(-2.66, -4.35), vec2(3.6, 1.25), 0.88);
	ao *= box_ao(wp, vec2(-5.55, -0.25), vec2(0.68, 3.65), 0.78);
	ao *= box_ao(wp, vec2(-3.85, 3.42), vec2(1.32, 0.40), 0.62);
	ao *= box_ao(wp, vec2(3.00, 3.46), vec2(1.24, 0.40), 0.62);
	ao *= box_ao(wp, vec2(5.82, -1.74), vec2(0.28, 1.85), 0.58);
	ao *= box_ao(wp, vec2(5.05, 2.05), vec2(0.48, 0.42), 0.52);
	col *= mix(1.0, ao, arch_shadow_mask);

	// Pendulum-swinging Palace Lantern warm radiosity pools + gentle candle flame breath!
	float flicker = 0.94 + 0.06 * sin(wind_time * 6.4) * cos(wind_time * 4.1 + 0.7);
	float l1 = exp(-length(wp - (vec2(-4.65, -2.05) + lantern_sway)) * 0.76);
	float l2 = exp(-length(wp - (vec2(-4.65, 1.85) - lantern_sway * 0.85)) * 0.76);
	float l3 = exp(-length(wp - vec2(-2.66, -3.35)) * 0.70);
	float l4 = exp(-length(wp - (vec2(-4.80, -3.60) + lantern_sway * 0.7)) * 0.88)
		+ exp(-length(wp - (vec2(-0.52, -3.60) + lantern_sway * 0.7)) * 0.88);
	float warm_pool = (l1 + l2 + l3 * 1.15 + l4 * 0.55) * flicker;
	vec3 lantern_gi = vec3(1.0, 0.50, 0.19) * (warm_pool * lantern_strength * (0.20 + 0.22 * total_shade));
	col += lantern_gi * (1.0 - wetness * 0.4);

	float puddle = smoothstep(0.38, 0.70, macro) * wetness;
	col *= mix(1.0, 0.66, wetness);
	float rip = (rain_ripple(wp * 0.85, wind_time) * 0.75 + rain_ripple(wp * 1.18 + vec2(2.4, -1.8), wind_time * 1.13) * 0.55) * wetness;
	vec3 wet_refl = vec3(1.0, 0.48, 0.20) * (warm_pool * (0.28 + 0.32 * puddle) * wetness);
	wet_refl += vec3(0.56, 0.74, 0.98) * (rip * 0.22 + puddle * 0.07);

	ALBEDO = col;
	EMISSION = wet_refl + lantern_gi * 0.24;
	ROUGHNESS = mix(mix(0.76, 0.42, center_wear * 0.65), mix(0.34, 0.19, puddle), wetness);
	SPECULAR = mix(0.46, 0.68, wetness);
}
"""
	if _pbr_celadon_roof_shader == null:
		_pbr_celadon_roof_shader = Shader.new()
		_pbr_celadon_roof_shader.code = """
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 tint_mult : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float wind_time = 0.0;
uniform float wind_gust = 0.40;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_world;
varying vec3 v_world_nrm;

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 tex_c = texture(albedo_tex, UV * vec2(1.0, 1.2)).rgb;
	vec3 n_s = texture(normal_tex, UV * vec2(1.0, 1.2)).rgb * 2.0 - 1.0;
	vec3 world_pert = (MODEL_MATRIX * vec4(n_s.x, 0.0, n_s.y, 0.0)).xyz;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(world_pert, 0.0)).xyz * 0.58);

	// Swaying pine-bough shadows & shimmering sunlit glaze flecks sweeping across the celadon tiles!
	float amp = 0.16 + 0.28 * wind_gust;
	vec2 sway = vec2(
		sin(wind_time * 1.48 - v_world.x * 0.32) * amp,
		cos(wind_time * 1.18 - v_world.z * 0.28) * (amp * 0.65)
	);
	float roof_dapple = smoothstep(0.46, 0.76, vnoise((v_world.xz + sway) * 1.65)) * 0.34;
	float sun_glint = smoothstep(0.68, 0.90, vnoise((v_world.xz - sway * 1.3) * 2.8)) * (1.0 - roof_dapple) * (1.0 - wetness * 0.5);
	float moss_fleck = smoothstep(0.72, 0.90, vnoise(v_world.xz * 3.8 + vec2(1.7, -2.3))) * 0.22;

	float crown_ao = mix(0.62, 1.12, clamp(COLOR.g, 0.0, 1.0));
	float sky_up = clamp(v_world_nrm.y, 0.0, 1.0);
	vec3 glaze = tex_c * tint_mult.rgb * crown_ao * (1.0 - roof_dapple);
	glaze += vec3(0.06, 0.20, 0.19) * pow(sky_up, 2.2) * tint_mult.g;
	glaze += vec3(0.10, 0.15, 0.11) * sun_glint * crown_ao;
	glaze = mix(glaze, vec3(0.16, 0.30, 0.17), moss_fleck);
	ALBEDO = glaze * mix(1.0, 0.80, wetness);
	EMISSION = glaze * (0.05 + 0.07 * wetness + 0.04 * sun_glint) * pow(sky_up, 2.0);
	ROUGHNESS = mix(0.17, 0.07, wetness);
	SPECULAR = mix(0.90, 0.98, wetness);
	METALLIC = 0.08;
}
"""
	if _wind_grass_shader == null:
		_wind_grass_shader = Shader.new()
		_wind_grass_shader.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;

uniform float wind_time = 0.0;
uniform float wind_gust = 0.40;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sun_warm = vec3(1.06, 1.00, 0.90);
uniform vec3 qi_origin = vec3(0.0);
uniform vec3 qi_push = vec3(0.0);

varying float v_tip;
varying float v_hue;
varying float v_wave_crest;
varying vec3 v_wp;

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 world_to_local_disp(mat4 m, vec3 wd) {
	vec3 c0 = m[0].xyz;
	vec3 c1 = m[1].xyz;
	vec3 c2 = m[2].xyz;
	return vec3(
		dot(wd, c0) / max(0.0001, dot(c0, c0)),
		dot(wd, c1) / max(0.0001, dot(c1, c1)),
		dot(wd, c2) / max(0.0001, dot(c2, c2))
	);
}

void vertex() {
	vec3 inst_world = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float tip = clamp(1.0 - UV.y, 0.0, 1.0);
	float flex = pow(tip, 1.55);

	// Coherent NW -> SE traveling wind waves across ALL randomly-rotated grass clumps!
	float travel = inst_world.x * 0.82 + inst_world.z * 0.62;
	float swell = sin(wind_time * 2.45 - travel) * 0.68
		+ sin(wind_time * 4.25 - travel * 1.7 + inst_world.z * 0.9) * 0.32;
	float amp = (0.115 + 0.165 * wind_gust) * flex;
	vec2 qi_d = qi_push.xz * exp(-length(inst_world.xz - qi_origin.xz) * 0.42) * flex * 0.46;

	vec3 wd = vec3(
		swell * amp * 0.84 + qi_d.x,
		-abs(swell) * amp * 0.28,
		swell * amp * 0.54 + qi_d.y
	);
	VERTEX += world_to_local_disp(MODEL_MATRIX, wd);
	NORMAL = normalize(NORMAL + vec3(wd.x * 2.4, 0.55, wd.z * 2.4));
	v_tip = tip;
	v_hue = clamp(COLOR.g, 0.0, 1.0);
	v_wave_crest = clamp(swell * 0.5 + 0.5, 0.0, 1.0) * (0.35 + 0.65 * wind_gust);
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 root_ao = vec3(0.045, 0.095, 0.055);
	vec3 mid_herb = mix(vec3(0.11, 0.24, 0.12), vec3(0.15, 0.29, 0.14), v_hue);
	vec3 tip_sage = mix(vec3(0.24, 0.41, 0.18), vec3(0.32, 0.45, 0.20), v_hue);
	vec3 blade_col = mix(root_ao, mid_herb, smoothstep(0.0, 0.46, v_tip));
	blade_col = mix(blade_col, tip_sage, smoothstep(0.44, 1.0, v_tip));

	// Traveling wind-wave sunlit crest shimmer + rolling overhead tree/cloud dapple!
	float cloud_patch = 0.78 + 0.34 * vnoise(v_wp.xz * 0.92 - vec2(wind_time * 0.22, wind_time * 0.14));
	blade_col += vec3(0.07, 0.10, 0.03) * v_wave_crest * v_tip * (1.0 - wetness * 0.6);
	blade_col *= cloud_patch * mix(vec3(1.0), sun_warm, 0.45) * mix(1.0, 0.62, wetness);
	ALBEDO = blade_col;
	ROUGHNESS = mix(0.80, 0.50, wetness);
	SPECULAR = mix(0.16, 0.28, wetness);
}
"""
	if _painterly_flora_shader == null:
		_painterly_flora_shader = Shader.new()
		_painterly_flora_shader.code = """
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_lambert_wrap;

uniform sampler2D flora_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float wind_time = 0.0;
uniform float wind_gust = 0.40;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sun_warm = vec3(1.08, 1.02, 0.90);
uniform vec3 qi_origin = vec3(0.0);
uniform vec3 qi_push = vec3(0.0);

varying float v_shimmer;

vec3 world_to_local_disp(mat4 m, vec3 wd) {
	vec3 c0 = m[0].xyz;
	vec3 c1 = m[1].xyz;
	vec3 c2 = m[2].xyz;
	return vec3(
		dot(wd, c0) / max(0.0001, dot(c0, c0)),
		dot(wd, c1) / max(0.0001, dot(c1, c1)),
		dot(wd, c2) / max(0.0001, dot(c2, c2))
	);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h_f = clamp(VERTEX.y * 1.85, 0.0, 1.0);
	float ph = wp.x * 0.85 + wp.z * 0.65;
	float sway = sin(wind_time * 1.95 - ph) * 0.65 + sin(wind_time * 4.2 + wp.x * 2.8) * 0.35;
	float amp = (0.048 + 0.075 * wind_gust) * pow(h_f, 1.35);
	vec2 qi_d = qi_push.xz * exp(-length(wp.xz - qi_origin.xz) * 0.42) * h_f * 0.32;
	vec3 wd = vec3(sway * amp * 0.85 + qi_d.x, -abs(sway) * amp * 0.18, sway * amp * 0.52 + qi_d.y);
	VERTEX += world_to_local_disp(MODEL_MATRIX, wd);
	NORMAL = normalize(vec3(wd.x * 2.2, 0.95, wd.z * 2.2));
	v_shimmer = clamp(sway * 0.5 + 0.5, 0.0, 1.0) * h_f * (0.35 + 0.65 * wind_gust);
}

void fragment() {
	vec4 tex = texture(flora_tex, UV);
	if (tex.a < 0.36) {
		discard;
	}
	vec3 col = tex.rgb * (1.0 + 0.14 * v_shimmer * (1.0 - wetness * 0.5)) * mix(1.0, 0.78, wetness);
	ALBEDO = col;
	EMISSION = col * (0.04 + 0.05 * v_shimmer) * (1.0 - wetness * 0.45);
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = 0.36;
	ROUGHNESS = mix(0.76, 0.58, wetness);
	SPECULAR = 0.14;
}
"""
	if _mossy_boulder_shader == null:
		_mossy_boulder_shader = Shader.new()
		_mossy_boulder_shader.code = """
shader_type spatial;

uniform sampler2D stone_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : filter_linear_mipmap, repeat_enable;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
varying vec3 v_world;

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 st = texture(stone_tex, v_world.xz * 0.95).rgb * 1.08;
	vec3 ns = texture(normal_tex, v_world.xz * 0.95).rgb * 2.0 - 1.0;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(ns.x, 0.0, ns.y, 0.0)).xyz * 0.65);
	float moss_cap = clamp(COLOR.r * 0.56 + vnoise(v_world.xz * 4.2) * 0.26 - 0.20, 0.0, 0.64);
	vec3 moss_velvet = mix(vec3(0.18, 0.31, 0.16), vec3(0.30, 0.46, 0.22), vnoise(v_world.xz * 12.0));
	vec3 col = mix(st, moss_velvet, moss_cap);
	col *= smoothstep(-0.04, 0.24, v_world.y + 0.22) * 0.34 + 0.72;
	ALBEDO = col * mix(1.0, 0.68, wetness);
	ROUGHNESS = mix(mix(0.72, 0.86, moss_cap), 0.24, wetness);
	SPECULAR = mix(0.38, 0.82, wetness);
}
"""
	if _lacquer_wood_shader == null:
		_lacquer_wood_shader = Shader.new()
		_lacquer_wood_shader.code = """
shader_type spatial;

uniform vec4 wood_tint : source_color = vec4(0.35, 0.16, 0.13, 1.0);
varying vec3 v_world;

float h21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float grain = vnoise(vec2((v_world.x + v_world.z) * 18.0, v_world.y * 3.5));
	float base_ao = smoothstep(0.0, 0.35, v_world.y) * 0.22 + 0.78;
	ALBEDO = wood_tint.rgb * (0.84 + 0.30 * grain) * base_ao;
	ROUGHNESS = 0.42 + 0.16 * grain;
	SPECULAR = 0.50;
}
"""
	if _carved_granite_shader == null:
		_carved_granite_shader = Shader.new()
		_carved_granite_shader.code = """
shader_type spatial;

uniform vec4 granite_tint : source_color = vec4(0.48, 0.50, 0.47, 1.0);
varying vec3 v_world;

float h21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float sp = vnoise(vec2(v_world.x + v_world.y, v_world.z - v_world.y) * 24.0);
	float moss = (1.0 - smoothstep(0.02, 0.28, v_world.y)) * vnoise(v_world.xz * 4.5);
	vec3 col = granite_tint.rgb * (0.82 + 0.32 * sp);
	col = mix(col, vec3(0.22, 0.28, 0.18), moss * 0.55);
	ALBEDO = col;
	ROUGHNESS = 0.72;
	SPECULAR = 0.35;
}
"""
	if _smoke_shader == null:
		_smoke_shader = Shader.new()
		_smoke_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 smoke_col : source_color = vec4(0.88, 0.92, 0.95, 0.32);
void fragment() {
	vec2 d = (UV - vec2(0.5)) * 2.0;
	float r2 = dot(d, d);
	float a = smoothstep(1.0, 0.08, r2) * smoke_col.a;
	ALBEDO = smoke_col.rgb;
	ALPHA = a;
}
"""
	if _painterly_tree_canopy_shader == null:
		_painterly_tree_canopy_shader = Shader.new()
		_painterly_tree_canopy_shader.code = """
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_lambert_wrap;

uniform sampler2D canopy_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float wind_time = 0.0;
uniform float wind_gust = 0.40;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sun_warm = vec3(1.10, 1.02, 0.89);
uniform vec3 qi_origin = vec3(0.0);
uniform vec3 qi_push = vec3(0.0);

varying float v_sun_glint;
varying float v_ao;

vec3 world_to_local_disp(mat4 m, vec3 wd) {
	vec3 c0 = m[0].xyz;
	vec3 c1 = m[1].xyz;
	vec3 c2 = m[2].xyz;
	return vec3(
		dot(wd, c0) / max(0.0001, dot(c0, c0)),
		dot(wd, c1) / max(0.0001, dot(c1, c1)),
		dot(wd, c2) / max(0.0001, dot(c2, c2))
	);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Exact trunk/bough macro bend formula so canopy pads stay 100% attached to gnarled limbs!
	float h_flex = clamp((wp.y - 0.25) / 3.4, 0.0, 1.15);
	float tip_flutter = clamp(COLOR.r, 0.0, 1.0);
	float phase = wp.x * 0.62 + wp.z * 0.48;
	float amp = (0.15 + 0.24 * wind_gust) * pow(h_flex, 1.32);
	float primary = sin(wind_time * 1.65 - phase) * 0.68 + sin(wind_time * 0.92 - phase * 0.55) * 0.32;
	float needle_shimmer = sin(wind_time * 6.2 + wp.x * 4.4 - wp.z * 3.6 + wp.y * 2.8) * (0.028 + 0.048 * wind_gust) * tip_flutter;
	vec2 qi_d = qi_push.xz * exp(-length(wp.xz - qi_origin.xz) * 0.34) * (h_flex * 0.44 + tip_flutter * 0.16);

	vec3 wd = vec3(
		primary * amp * 0.84 + needle_shimmer + qi_d.x,
		-abs(primary) * amp * 0.22 + needle_shimmer * 0.40,
		primary * amp * 0.54 - needle_shimmer * 0.65 + qi_d.y
	);
	VERTEX += world_to_local_disp(MODEL_MATRIX, wd);
	NORMAL = normalize(mix(NORMAL, vec3(wd.x * 1.8, 0.95, wd.z * 1.8), 0.68));
	v_sun_glint = clamp(primary * 0.5 + 0.5 + needle_shimmer * 7.0, 0.0, 1.0) * tip_flutter * (0.35 + 0.65 * wind_gust);
	v_ao = mix(0.72, 1.08, clamp(COLOR.b, 0.0, 1.0));
}

void fragment() {
	vec4 tex = texture(canopy_tex, UV);
	if (tex.a < 0.34) {
		discard;
	}
	vec3 col = tex.rgb * v_ao * mix(vec3(1.0), sun_warm, 0.38);
	col += sun_warm * vec3(0.11, 0.12, 0.05) * v_sun_glint * (1.0 - wetness * 0.55);
	col *= mix(1.0, 0.72, wetness);
	ALBEDO = col;
	EMISSION = col * (0.05 + 0.07 * v_sun_glint);
	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = 0.34;
	ROUGHNESS = mix(0.68, 0.28, wetness);
	SPECULAR = mix(0.24, 0.65, wetness);
}
"""
	if _vista_mountain_shader == null:
		_vista_mountain_shader = Shader.new()
		_vista_mountain_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform sampler2D canopy_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 vista_tint : source_color = vec4(0.95, 1.0, 1.02, 0.92);
uniform float wind_time = 0.0;

void fragment() {
	vec4 tex = texture(canopy_tex, UV);
	// Remap Q2 UV [0.010..0.492, 0.510..0.992] -> [0..1, 0..1] for seamless mist fade on all edges!
	float u_loc = clamp((UV.x - 0.010) / 0.482, 0.0, 1.0);
	float v_loc = clamp((UV.y - 0.510) / 0.482, 0.0, 1.0);
	float base_fade = smoothstep(0.92, 0.44, v_loc);
	float side_fade = smoothstep(0.0, 0.16, u_loc) * smoothstep(1.0, 0.84, u_loc);
	float a = tex.a * vista_tint.a * base_fade * side_fade;
	if (a < 0.012) {
		discard;
	}
	float mist_wave = 0.92 + 0.08 * sin(u_loc * 6.28 + wind_time * 0.35);
	vec3 misty_peak = mix(tex.rgb * vista_tint.rgb * mist_wave, vec3(0.78, 0.86, 0.88) * vista_tint.rgb, smoothstep(0.32, 0.85, v_loc) * 0.55);
	ALBEDO = misty_peak;
	ALPHA = a;
}
"""
	if _cloud_sea_shader == null:
		_cloud_sea_shader = Shader.new()
		_cloud_sea_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform vec4 cloud_tint : source_color = vec4(0.92, 0.96, 0.98, 0.42);
uniform float wind_time = 0.0;

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	return vnoise(p) * 0.56 + vnoise(p * 2.15 + vec2(3.1, -1.7)) * 0.29 + vnoise(p * 4.6) * 0.15;
}

void fragment() {
	vec2 d = (UV - vec2(0.5)) * 2.0;
	float edge_fade = smoothstep(1.0, 0.18, dot(d, d));
	if (edge_fade < 0.01) {
		discard;
	}
	vec2 flow1 = UV * vec2(3.4, 2.2) - vec2(wind_time * 0.055, wind_time * 0.022);
	vec2 flow2 = UV * vec2(6.2, 4.0) - vec2(wind_time * 0.095, -wind_time * 0.030);
	float billow = smoothstep(0.28, 0.84, fbm(flow1) * 0.68 + vnoise(flow2) * 0.32);
	vec3 sunlit_crest = cloud_tint.rgb * (0.86 + 0.28 * billow);
	ALBEDO = sunlit_crest;
	ALPHA = edge_fade * billow * cloud_tint.a;
}
"""
	if _splash_ring_shader == null:
		_splash_ring_shader = Shader.new()
		_splash_ring_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;

uniform vec4 ring_col : source_color = vec4(0.72, 0.88, 1.0, 0.65);
uniform float ring_prog : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float r = length(p);
	float rad = mix(0.12, 0.94, ring_prog);
	float band = smoothstep(0.14, 0.0, abs(r - rad));
	float inner = smoothstep(0.11, 0.0, abs(r - rad * 0.58)) * 0.45;
	float fade = pow(max(0.0, 1.0 - ring_prog), 1.25);
	float a = (band + inner) * fade * ring_col.a;
	if (a < 0.005) {
		discard;
	}
	ALBEDO = ring_col.rgb * a;
}
"""
	if _mountain_river_shader == null:
		_mountain_river_shader = Shader.new()
		_mountain_river_shader.code = """
shader_type spatial;
render_mode cull_disabled;

uniform float wind_time = 0.0;
uniform float wind_gust = 0.40;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform vec2 sun_shift = vec2(1.08, 0.76);
uniform vec3 sun_warm = vec3(1.12, 1.03, 0.89);
uniform vec3 sky_cool = vec3(0.45, 0.56, 0.72);
uniform float lantern_strength = 0.68;

varying vec3 v_world;

float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	return vnoise(p) * 0.55 + vnoise(p * 2.25 + vec2(4.1, -1.9)) * 0.30 + vnoise(p * 5.2) * 0.15;
}
float rain_ring(vec2 wp, float t) {
	vec2 cell = floor(wp * 1.45);
	float rnd = h21(cell);
	float cyc = fract(t * 1.55 + rnd * 6.73);
	vec2 c = (cell + vec2(0.25 + 0.5 * rnd, 0.25 + 0.5 * h21(cell + vec2(2.7, 4.1)))) / 1.45;
	return smoothstep(0.055, 0.0, abs(length(wp - c) - cyc * 0.42)) * (1.0 - cyc);
}
float pier_wake(vec2 wp, float px, float t) {
	vec2 d = wp - vec2(px, 0.42);
	vec2 box_d = abs(d) - vec2(0.38, 2.86);
	float dist = length(max(box_d, vec2(0.0)));
	float collar = smoothstep(0.48, 0.02, dist) * (0.65 + 0.35 * fbm(wp * 4.5 - vec2(0.0, t * 2.4)));
	float trail_z = clamp((wp.y - 3.10) / 3.8, 0.0, 1.0);
	float v_spread = abs(wp.x - px) - (0.34 + trail_z * 0.95);
	float wake_tail = (1.0 - smoothstep(-0.18, 0.28, v_spread)) * (1.0 - trail_z) * step(3.05, wp.y)
		* smoothstep(0.34, 0.72, fbm(vec2(wp.x * 3.8, wp.y * 2.2 - t * 2.8)));
	return clamp(collar + wake_tail * 0.85, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float wave = sin(wp.x * 1.45 + wp.z * 1.85 - wind_time * 2.35) * 0.026
		+ cos(wp.x * 2.7 - wp.z * 2.1 + wind_time * 3.1) * 0.014 * (0.6 + 0.5 * wind_gust);
	VERTEX.y += wave;
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 wp = v_world.xz;
	// Downstream mountain river flow (+Z with slight canyon curl)
	vec2 flow_a = wp * vec2(1.35, 0.95) - vec2(wind_time * 0.12, wind_time * 0.62);
	vec2 flow_b = wp * vec2(3.10, 2.25) + vec2(wind_time * 0.20, -wind_time * 1.05);
	float h0 = fbm(flow_a) * 0.62 + vnoise(flow_b) * 0.38;
	float hx = fbm(flow_a + vec2(0.06, 0.0)) * 0.62 + vnoise(flow_b + vec2(0.12, 0.0)) * 0.38;
	float hz = fbm(flow_a + vec2(0.0, 0.06)) * 0.62 + vnoise(flow_b + vec2(0.0, 0.12)) * 0.38;
	float rip = (rain_ring(wp, wind_time) + rain_ring(wp * 1.32 + vec2(3.1, -1.7), wind_time * 1.18) * 0.7) * wetness;
	vec3 grad_w = vec3((hx - h0) * 5.2, 0.0, (hz - h0) * 5.2);
	NORMAL = normalize(NORMAL - (VIEW_MATRIX * vec4(grad_w, 0.0)).xyz * (0.48 + 0.18 * wind_gust));

	// Depth gradient: deep emerald-teal canyon channel in center vs sunlit jade cobble shallows near banks (|x| > 5.4)
	float bank_shallow = smoothstep(4.8, 7.2, abs(wp.x));
	vec3 deep_jade = vec3(0.045, 0.205, 0.215);
	vec3 mid_emerald = vec3(0.095, 0.345, 0.325);
	vec3 bank_pebble = mix(vec3(0.19, 0.36, 0.29), vec3(0.32, 0.36, 0.28), vnoise(wp * 4.8));
	vec3 water_col = mix(mix(deep_jade, mid_emerald, smoothstep(0.28, 0.76, h0)), bank_pebble, bank_shallow * 0.68);

	// Sunlit underwater caustics outside the stone bridge deck shadow (|z| > 3.25)
	float bridge_under_shadow = (1.0 - smoothstep(2.95, 3.65, abs(wp.y))) * (1.0 - smoothstep(5.2, 6.2, abs(wp.x)));
	float caustic = smoothstep(0.58, 0.86, vnoise(flow_b * 1.65 + vec2(h0 * 2.2))) * (1.0 - bridge_under_shadow * 0.85) * (1.0 - wetness * 0.55);
	water_col += sun_warm * vec3(0.10, 0.15, 0.12) * caustic;
	water_col *= mix(sun_warm * 0.96, sky_cool * 0.74, clamp(bridge_under_shadow * 0.82 + wetness * 0.28, 0.0, 0.88));

	// Whitewater foam wakes around the 3 stone bridge piers & riverbanks!
	float foam = max(pier_wake(wp, -3.67, wind_time), max(pier_wake(wp, 0.0, wind_time), pier_wake(wp, 3.67, wind_time)));
	float shore_foam = smoothstep(0.32, 0.0, abs(abs(wp.x) - 6.55 + sin(wp.y * 1.4 + wind_time * 1.8) * 0.18))
		* smoothstep(0.35, 0.72, fbm(wp * 3.4 - vec2(0.0, wind_time * 1.5)));
	float total_foam = clamp(foam + shore_foam * 0.65 + rip * 0.55, 0.0, 1.0);
	vec3 foam_col = mix(vec3(0.78, 0.88, 0.89), sun_warm * 0.95, 0.35) * mix(1.0, 0.75, wetness);
	water_col = mix(water_col, foam_col, total_foam * 0.82);

	// Shimmering bridgehead & pavilion palace-lantern reflections dancing on river ripples!
	float l_west = exp(-length(wp - vec2(-5.35, -3.10)) * 0.42) + exp(-length(wp - vec2(-7.10, -1.95)) * 0.45);
	float l_east = exp(-length(wp - vec2(5.35, -3.10)) * 0.42);
	float wave_glint = 0.55 + 0.45 * sin(wp.y * 9.5 - wind_time * 5.2 + h0 * 6.0);
	vec3 lantern_refl = vec3(1.0, 0.50, 0.18) * ((l_west + l_east) * wave_glint * lantern_strength * (0.26 + 0.42 * wetness));
	vec3 sky_spec = sky_cool * (pow(clamp(h0, 0.0, 1.0), 3.0) * 0.14 + rip * 0.22);

	ALBEDO = water_col;
	EMISSION = lantern_refl + sky_spec;
	ROUGHNESS = mix(0.11, 0.58, total_foam * 0.75);
	SPECULAR = 0.92;
	METALLIC = 0.06;
}
"""


func _upgrade_lighting() -> void:
	for child in _world.get_children():
		if child is DirectionalLight3D and _sun == null:
			_sun = child as DirectionalLight3D
		elif child is WorldEnvironment and _env == null:
			_env = (child as WorldEnvironment).environment

	if _sun != null:
		# Cross-courtyard NW -> SE dramatic directional sunlight + crisp 4096px orthogonal shadow frustum!
		_sun.rotation_degrees = Vector3(-36.0, -125.0, 0.0)
		_sun.light_color = Color("#ffebd0")
		_sun.light_energy = 1.34
		_sun.shadow_enabled = true
		_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		_sun.directional_shadow_max_distance = 19.5
		_sun.shadow_bias = 0.005
		_sun.shadow_normal_bias = 0.42
		_sun.shadow_opacity = 0.86

	if _env != null:
		# Filmic S-curve tonemapping + cool mountain-sky indigo shadow fill so warm sunlit bluestone & turquoise roofs pop!
		_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		_env.tonemap_exposure = 1.05
		_env.tonemap_white = 4.6
		_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		_env.ambient_light_color = Color("#6f86a3")
		_env.ambient_light_energy = 0.36


func _build_courtyard_mortar_bed() -> void:
	_mortar_bed_mat = ShaderMaterial.new()
	_mortar_bed_mat.shader = _mortar_bed_shader
	var bed := _add_box(_world, Vector3(12.34, 0.02, 7.60), _mortar_bed_mat, Vector3(-0.15, -0.023, -0.05))
	bed.name = "CourtyardMortarBed"
	bed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _upgrade_existing_courtyard_materials() -> void:
	var clay_glaze_mat := ShaderMaterial.new()
	clay_glaze_mat.shader = _clay_glaze_shader

	var roof_deck_mat := StandardMaterial3D.new()
	roof_deck_mat.albedo_color = Color("#152624")
	roof_deck_mat.roughness = 0.85

	var roof_mat := ShaderMaterial.new()
	roof_mat.shader = _glazed_roof_shader
	roof_mat.set_shader_parameter("glaze_color", Color("#226b64"))

	var wall_mat := ShaderMaterial.new()
	wall_mat.shader = _plaster_wall_shader
	wall_mat.set_shader_parameter("wall_tint", Color("#d2cbb8"))

	_roof_and_wall_materials = [clay_glaze_mat, roof_mat, wall_mat]

	var wood_mat := ShaderMaterial.new()
	wood_mat.shader = _lacquer_wood_shader
	wood_mat.set_shader_parameter("wood_tint", Color("#4f221a"))

	var granite_mat := ShaderMaterial.new()
	granite_mat.shader = _carved_granite_shader
	granite_mat.set_shader_parameter("granite_tint", Color("#6c706a"))

	var bark_mat := ShaderMaterial.new()
	bark_mat.shader = _gnarled_bark_shader
	_roof_and_wall_materials.append(bark_mat)

	var turf_mat := ShaderMaterial.new()
	turf_mat.shader = _mountain_turf_shader
	_roof_and_wall_materials.append(turf_mat)

	var foliage_mat := ShaderMaterial.new()
	foliage_mat.shader = _foliage_canopy_shader
	_foliage_materials = [foliage_mat, bark_mat]
	_roof_and_wall_materials.append(foliage_mat)

	_window_paper_mat = StandardMaterial3D.new()
	_window_paper_mat.albedo_color = Color("#e3d2af")
	_window_paper_mat.emission_enabled = true
	_window_paper_mat.emission = Color("#ffc478")
	_window_paper_mat.emission_energy_multiplier = 0.42
	_window_paper_mat.roughness = 0.72

	_lantern_silk_mat = ShaderMaterial.new()
	_lantern_silk_mat.shader = _lantern_silk_shader
	_lantern_silk_mat.set_shader_parameter("glow_power", 0.95)

	# 1. Upgrade MultiMesh courtyard flagstones to normal-mapped chiseled Shu bluestone (receiving crisp shadows)!
	var stone_tones := [Color("#868a84"), Color("#7c8380"), Color("#918b7e"), Color("#89857a")]
	_stone_materials.clear()
	var mm_idx := 0
	for child in _world.get_children():
		if child is MultiMeshInstance3D:
			var mmi := child as MultiMeshInstance3D
			# Hide old uniform 0.78x0.58 waffle pavers inside the terrace (replaced by Blender 3D Ashlar & Cloud Inlay!);
			# keep distant curved SouthWalk path stones upgraded!
			var keep_south_walk := false
			if mmi.multimesh != null and mmi.multimesh.instance_count > 0:
				var p0 := mmi.multimesh.get_instance_transform(0).origin
				if p0.z > 4.5:
					keep_south_walk = true
			if not keep_south_walk:
				mmi.visible = false
			else:
				var sm := ShaderMaterial.new()
				sm.shader = _stone_paver_shader
				sm.set_shader_parameter("base_stone", stone_tones[mm_idx % stone_tones.size()])
				mmi.material_override = sm
				mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				_stone_materials.append(sm)
			mm_idx += 1
		elif child is MeshInstance3D:
			var wmi := child as MeshInstance3D
			# Hide tiny 4-stick BoxMesh `_grass` blades AND static square BoxMesh bamboo poles (replaced by Blender 3D Segmented Bamboo Groves!);
			if wmi.mesh is BoxMesh and (wmi.mesh as BoxMesh).size.x < 0.045 and (wmi.mesh as BoxMesh).size.z < 0.045 and (wmi.mesh as BoxMesh).size.y < 3.2:
				wmi.visible = false
			elif wmi.name == "PineNeedles":
				wmi.material_override = foliage_mat
				wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			elif wmi.mesh is BoxMesh and wmi.position.y < -0.05 and (wmi.mesh as BoxMesh).size.x > 4.0:
				wmi.material_override = turf_mat
				wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			elif wmi.mesh is CylinderMesh:
				wmi.material_override = bark_mat
				wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	# 2. Walk architectural structures and upgrade ClayRoof 3D tiles, walls, window paper, timbers, turf & lanterns!
	_lantern_pendulums.clear()
	for struct_name in ["TrainingHall", "WestGallery", "WestGalleryApproach", "GardenWall", "OuterGarden", "TrainingTerrace", "EastGardenRail", "SouthApproach", "GardenGateWalk"]:
		var node := _world.get_node_or_null(struct_name)
		if node != null:
			_upgrade_subtree_meshes(node, clay_glaze_mat, roof_deck_mat, roof_mat, wall_mat, wood_mat, granite_mat, turf_mat, foliage_mat, _window_paper_mat, _lantern_silk_mat)
			var gal_lantern := node.get_node_or_null("GalleryPaperLantern") as Node3D
			if gal_lantern != null:
				_lantern_pendulums.append({
					"node": gal_lantern,
					"base_pos": gal_lantern.position,
					"phase": float(_lantern_pendulums.size()) * 1.85,
				})

	# Warm palace lantern & temple doorway bounce lights under WestGallery & TrainingHall eaves!
	_eaves_lights.clear()
	_eaves_light_bases.clear()
	for lpos: Vector3 in [Vector3(-4.85, 1.52, -2.55), Vector3(-4.85, 1.52, 2.15), Vector3(-2.66, 1.65, -3.55)]:
		var glow := OmniLight3D.new()
		glow.light_color = Color("#ff9248")
		glow.light_energy = 0.92
		glow.omni_range = 4.2
		glow.omni_attenuation = 1.35
		glow.position = lpos
		_world.add_child(glow)
		_eaves_lights.append(glow)
		_eaves_light_bases.append(lpos)


func _upgrade_subtree_meshes(
	root_node: Node,
	clay_glaze_mat: Material,
	roof_deck_mat: Material,
	roof_mat: Material,
	wall_mat: Material,
	wood_mat: Material,
	granite_mat: Material,
	turf_mat: Material,
	foliage_mat: Material,
	window_paper_mat: Material,
	lantern_mat: Material
) -> void:
	for child in root_node.get_children():
		if child is MeshInstance3D:
			var mi := child as MeshInstance3D
			var parent_name: String = str(mi.get_parent().name) if mi.get_parent() != null else ""
			if mi.name == "GlazedTiles":
				mi.material_override = clay_glaze_mat
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			elif mi.name == "RoofDeck":
				mi.material_override = roof_deck_mat
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			elif parent_name == "ClayRoof":
				mi.material_override = roof_mat
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			elif mi.name == "PineNeedles":
				mi.material_override = foliage_mat
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			elif mi.mesh is CylinderMesh and ("Lantern" in parent_name or "Hall" in parent_name):
				mi.material_override = lantern_mat
			elif parent_name == "OuterGarden" and mi.mesh is BoxMesh and (mi.mesh as BoxMesh).size.x > 4.0:
				mi.material_override = turf_mat
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			elif mi.material_override is StandardMaterial3D:
				var std := mi.material_override as StandardMaterial3D
				var c := std.albedo_color
				if std.vertex_color_use_as_albedo:
					mi.material_override = foliage_mat
				elif c.g > c.r * 1.10 and c.b > c.r * 1.02:
					mi.material_override = roof_mat
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				elif parent_name == "TrainingHall" and mi.mesh is BoxMesh and absf((mi.mesh as BoxMesh).size.x - 1.24) < 0.05 and absf((mi.mesh as BoxMesh).size.y - 0.76) < 0.05:
					mi.material_override = window_paper_mat
				elif c.r > 0.54 and c.g > 0.50 and absf(c.r - c.b) < 0.26 and mi.mesh is BoxMesh and (mi.mesh as BoxMesh).size.y > 0.82:
					mi.material_override = wall_mat
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				elif c.r > c.b * 1.20 and c.r < 0.70:
					mi.material_override = wood_mat
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				elif absf(c.r - c.g) < 0.12 and c.r > 0.34:
					mi.material_override = granite_mat
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_upgrade_subtree_meshes(child, clay_glaze_mat, roof_deck_mat, roof_mat, wall_mat, wood_mat, granite_mat, turf_mat, foliage_mat, window_paper_mat, lantern_mat)


func _replace_blocky_obstacles_and_planters(battle: RefCounted, cell_to_world_fn: Callable) -> void:
	var bamboo_plume_positions: Array[Vector3] = []

	# 1. Hide primitive BlockedWall_* boxes, stray north grey blocks, green ping-pong SphereMeshes,
	#    and flattened 5-segment bamboo pancake discs!
	for child in _world.get_children():
		if child.name.begins_with("BlockedWall_"):
			(child as Node3D).visible = false
		elif child is MeshInstance3D:
			var mi := child as MeshInstance3D
			if mi.mesh is SphereMesh:
				var sm := mi.mesh as SphereMesh
				# Flattened 5-segment bamboo pancake discs on courtyard edges
				if sm.radial_segments == 5 and sm.rings == 2:
					bamboo_plume_positions.append(mi.position)
					mi.visible = false
				# Green ping-pong balls on the two foreground planting beds
				elif mi.position.z > 3.1 and mi.position.z < 3.8 and mi.position.y > 0.24:
					mi.visible = false
			# Stray grey rectangular blocks in front of the hall steps (including joint at z=-1.78!)
			elif mi.mesh is BoxMesh and mi.position.z > -3.6 and mi.position.z < -1.3 and absf(mi.position.x) < 1.25 and mi.position.y > 0.12 and mi.position.y < 0.62:
				mi.visible = false
			# Old plain BoxMesh flowerbed walls at z ~ 3.42..3.46 (replaced by Blender 3D Stacked Ashlar Planter Curbs!)
			elif mi.mesh is BoxMesh and mi.position.z > 2.95 and mi.position.z < 3.92 and mi.position.y > 0.04 and mi.position.y < 0.36 and (absf(mi.position.x - (-3.85)) < 1.45 or absf(mi.position.x - 3.00) < 1.40):
				mi.visible = false

	# 2. Build Authentic Wuxia Props on obstacle cells + architectural courtyard accents!
	var props_root := Node3D.new()
	props_root.name = "CourtyardWuxiaLandmarks"
	_world.add_child(props_root)

	if battle != null and battle.get("obstacles") != null:
		var obs: Array = battle.obstacles
		if obs.size() > 0:
			_build_bronze_incense_cauldron(props_root, cell_to_world_fn.call(obs[0]))
		if obs.size() > 1:
			_build_martial_weapon_rack(props_root, cell_to_world_fn.call(obs[1]))
		if obs.size() > 2:
			_build_carved_stone_tea_table(props_root, cell_to_world_fn.call(obs[2]))

	# Twin carved bluestone drum plinths (抱鼓石) flanking the TrainingHall steps!
	_build_hall_drum_plinths(props_root)

	# Stacked bound wooden crates & red-cloth-sealed ceramic wine jars in the east courtyard corner
	# (outside all combat hexes, echoing the lived-in courtyard corner of 《侠客风云传》)!
	_build_east_corner_crates_and_jars(props_root, Vector3(5.05, 0.0, 2.05))

	# 3. Upgrade foreground planters with mulched soil beds (populated with Blender 3D flora & rocks)!
	_populate_realistic_planter(props_root, Vector3(-3.85, 0.0, 3.42), 2.55, 701)
	_populate_realistic_planter(props_root, Vector3(3.00, 0.0, 3.46), 2.40, 907)


## Landmark 1: Three-Legged Bronze Incense Cauldron (三足双耳青铜香炉鼎 + 燃香与轻烟)
func _build_bronze_incense_cauldron(parent: Node3D, pos: Vector3) -> void:
	var root := Node3D.new()
	root.name = "BronzeIncenseCauldron"
	root.position = pos + Vector3(-0.10, 0.0, -0.14)
	parent.add_child(root)

	var granite := ShaderMaterial.new()
	granite.shader = _carved_granite_shader
	granite.set_shader_parameter("granite_tint", Color("#6a6f6b"))

	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color("#2f3d37")
	bronze.metallic = 0.72
	bronze.roughness = 0.34

	var antique_patina := StandardMaterial3D.new()
	antique_patina.albedo_color = Color("#4c6458")
	antique_patina.metallic = 0.55
	antique_patina.roughness = 0.42

	var gilt := StandardMaterial3D.new()
	gilt.albedo_color = Color("#8f723e")
	gilt.metallic = 0.76
	gilt.roughness = 0.30

	# Carved octagonal bluestone pedestal
	var ped := CylinderMesh.new()
	ped.top_radius = 0.45
	ped.bottom_radius = 0.52
	ped.height = 0.14
	ped.radial_segments = 8
	_add_mesh(root, ped, granite, Vector3(0, 0.07, 0))

	# Three sturdy curved bronze tripod legs
	var leg_mesh := CylinderMesh.new()
	leg_mesh.top_radius = 0.070
	leg_mesh.bottom_radius = 0.048
	leg_mesh.height = 0.44
	leg_mesh.radial_segments = 8
	for i in 3:
		var ang := TAU * float(i) / 3.0 + 0.52
		var leg := _add_mesh(root, leg_mesh, bronze, Vector3(cos(ang) * 0.26, 0.32, sin(ang) * 0.26))
		leg.rotation = Vector3(-sin(ang) * 0.16, 0.0, cos(ang) * 0.16)

	# Rounded bronze cauldron belly + relief patina waist band
	var belly := SphereMesh.new()
	belly.radius = 0.40
	belly.height = 0.54
	belly.radial_segments = 16
	belly.rings = 8
	_add_mesh(root, belly, bronze, Vector3(0, 0.63, 0))

	var waist_ring := TorusMesh.new()
	waist_ring.inner_radius = 0.36
	waist_ring.outer_radius = 0.41
	waist_ring.rings = 14
	waist_ring.ring_segments = 6
	_add_mesh(root, waist_ring, antique_patina, Vector3(0, 0.65, 0))

	# Thick bronze mouth rim collar + dark charcoal incense ash bed inside
	var mouth_rim := TorusMesh.new()
	mouth_rim.inner_radius = 0.27
	mouth_rim.outer_radius = 0.36
	mouth_rim.rings = 14
	mouth_rim.ring_segments = 8
	_add_mesh(root, mouth_rim, gilt, Vector3(0, 0.90, 0))

	var ash := CylinderMesh.new()
	ash.top_radius = 0.29
	ash.bottom_radius = 0.29
	ash.height = 0.04
	var ash_mat := StandardMaterial3D.new()
	ash_mat.albedo_color = Color("#3a3733")
	ash_mat.roughness = 0.95
	_add_mesh(root, ash, ash_mat, Vector3(0, 0.88, 0))

	# Bundle of 9 crimson-stemmed burning joss sticks with glowing ember tips (一束燃香)!
	var stick_mat := StandardMaterial3D.new()
	stick_mat.albedo_color = Color("#8f3428")
	var ember_mat := StandardMaterial3D.new()
	ember_mat.albedo_color = Color("#ff5a24")
	ember_mat.emission_enabled = true
	ember_mat.emission = Color("#ff7b32")
	ember_mat.emission_energy_multiplier = 2.2

	var stick_mesh := CylinderMesh.new()
	stick_mesh.top_radius = 0.008
	stick_mesh.bottom_radius = 0.009
	stick_mesh.height = 0.24
	var ember_mesh := SphereMesh.new()
	ember_mesh.radius = 0.013
	ember_mesh.height = 0.026

	for j in 9:
		var a := TAU * float(j) / 9.0
		var r := 0.035 if j > 0 else 0.0
		var tilt := 0.14 if j > 0 else 0.0
		var st_node := _add_mesh(root, stick_mesh, stick_mat, Vector3(cos(a) * r, 0.99, sin(a) * r))
		st_node.rotation = Vector3(sin(a) * tilt, 0.0, -cos(a) * tilt)
		st_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var tip := _add_mesh(root, ember_mesh, ember_mat, Vector3(cos(a) * (r + tilt * 0.11), 1.11, sin(a) * (r + tilt * 0.11)))
		tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Twin upright S-curved bronze ear-handles (立耳) on left & right!
	var ear_mesh := TorusMesh.new()
	ear_mesh.inner_radius = 0.09
	ear_mesh.outer_radius = 0.135
	ear_mesh.rings = 10
	ear_mesh.ring_segments = 6
	for side: float in [-1.0, 1.0]:
		var ear := _add_mesh(root, ear_mesh, bronze, Vector3(side * 0.39, 0.96, 0.0))
		ear.rotation_degrees = Vector3(0.0, 0.0, side * -72.0)
		ear.scale = Vector3(1.25, 0.92, 0.65)


## Landmark 2: Shushan Rosewood Martial Weapon Rack (演武兵器架 + 练功石锁)
func _build_martial_weapon_rack(parent: Node3D, pos: Vector3) -> void:
	var root := Node3D.new()
	root.name = "CourtyardWeaponRack"
	root.position = pos + Vector3(0.08, 0.0, -0.10)
	root.rotation_degrees.y = _weapon_rack_base_rot
	parent.add_child(root)
	_weapon_rack_root = root

	var wood := ShaderMaterial.new()
	wood.shader = _lacquer_wood_shader
	wood.set_shader_parameter("wood_tint", Color("#4a2219"))

	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color("#d4dde4")
	steel.metallic = 0.86
	steel.roughness = 0.20

	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color("#cca04e")
	brass.metallic = 0.78
	brass.roughness = 0.28

	for sx: float in [-0.42, 0.42]:
		_add_box(root, Vector3(0.10, 0.07, 0.44), wood, Vector3(sx, 0.035, 0.0))
		_add_box(root, Vector3(0.07, 1.02, 0.07), wood, Vector3(sx, 0.54, 0.0))
	_add_box(root, Vector3(0.96, 0.06, 0.08), wood, Vector3(0, 0.32, 0.0))
	_add_box(root, Vector3(0.96, 0.07, 0.09), wood, Vector3(0, 0.88, 0.0))

	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.018
	shaft_mesh.bottom_radius = 0.020
	shaft_mesh.height = 1.48
	shaft_mesh.radial_segments = 6

	var spear_tip := PrismMesh.new()
	spear_tip.size = Vector3(0.065, 0.24, 0.025)

	var tassel_mat := StandardMaterial3D.new()
	tassel_mat.albedo_color = Color("#b82b24")

	for i in 4:
		var wx := -0.27 + float(i) * 0.18
		_add_mesh(root, shaft_mesh, wood, Vector3(wx, 0.76, 0.03))
		_add_mesh(root, spear_tip, steel, Vector3(wx, 1.58, 0.03))
		_add_box(root, Vector3(0.08, 0.03, 0.04), brass, Vector3(wx, 1.45, 0.03))
		_add_box(root, Vector3(0.05, 0.09, 0.05), tassel_mat, Vector3(wx, 1.40, 0.03))

	# Traditional Chinese Stone Training Lock (练功石锁) tucked neatly beside the rack!
	var granite := ShaderMaterial.new()
	granite.shader = _carved_granite_shader
	var lock_body := _add_box(root, Vector3(0.24, 0.18, 0.16), granite, Vector3(0.54, 0.09, 0.14))
	lock_body.rotation_degrees.y = 28.0
	_add_box(root, Vector3(0.16, 0.07, 0.05), granite, Vector3(0.54, 0.21, 0.14)).rotation_degrees.y = 28.0


## Landmark 3: Carved Bluestone Courtyard Table & Drum Stools (雕花青石圆桌与石鼓凳)
func _build_carved_stone_tea_table(parent: Node3D, pos: Vector3) -> void:
	var root := Node3D.new()
	root.name = "CarvedStoneTeaTable"
	root.position = pos
	parent.add_child(root)

	var granite := ShaderMaterial.new()
	granite.shader = _carved_granite_shader
	granite.set_shader_parameter("granite_tint", Color("#747973"))

	var celadon := StandardMaterial3D.new()
	celadon.albedo_color = Color("#82b0a0")
	celadon.roughness = 0.24
	celadon.metallic_specular = 0.68

	var base := CylinderMesh.new()
	base.top_radius = 0.24
	base.bottom_radius = 0.30
	base.height = 0.12
	base.radial_segments = 10
	_add_mesh(root, base, granite, Vector3(0, 0.06, 0))

	var pillar := CylinderMesh.new()
	pillar.top_radius = 0.18
	pillar.bottom_radius = 0.15
	pillar.height = 0.44
	pillar.radial_segments = 10
	_add_mesh(root, pillar, granite, Vector3(0, 0.32, 0))

	var top := CylinderMesh.new()
	top.top_radius = 0.46
	top.bottom_radius = 0.44
	top.height = 0.09
	top.radial_segments = 14
	_add_mesh(root, top, granite, Vector3(0, 0.58, 0))

	var stool := CylinderMesh.new()
	stool.top_radius = 0.15
	stool.bottom_radius = 0.13
	stool.height = 0.34
	stool.radial_segments = 10
	_add_mesh(root, stool, granite, Vector3(-0.34, 0.17, 0.30))
	_add_mesh(root, stool, granite, Vector3(0.32, 0.17, -0.28))

	var pot := SphereMesh.new()
	pot.radius = 0.075
	pot.height = 0.11
	_add_mesh(root, pot, celadon, Vector3(-0.06, 0.67, -0.04))
	var cup := CylinderMesh.new()
	cup.top_radius = 0.032
	cup.bottom_radius = 0.024
	cup.height = 0.045
	_add_mesh(root, cup, celadon, Vector3(0.10, 0.65, 0.06))
	_add_mesh(root, cup, celadon, Vector3(0.06, 0.65, -0.12))


func _build_hall_drum_plinths(parent: Node3D) -> void:
	# Pair of carved stone drum-stones (抱鼓石) flanking the TrainingHall steps!
	var granite := ShaderMaterial.new()
	granite.shader = _carved_granite_shader
	granite.set_shader_parameter("granite_tint", Color("#727670"))

	var drum := CylinderMesh.new()
	drum.top_radius = 0.20
	drum.bottom_radius = 0.20
	drum.height = 0.14
	drum.radial_segments = 12

	for side: float in [-1.0, 1.0]:
		var px := -2.66 + side * 1.32
		var pz := -3.38
		_add_box(parent, Vector3(0.24, 0.20, 0.52), granite, Vector3(px, 0.10, pz))
		var d := _add_mesh(parent, drum, granite, Vector3(px, 0.34, pz + 0.06))
		d.rotation_degrees.z = 90.0


func _build_east_corner_crates_and_jars(parent: Node3D, pos: Vector3) -> void:
	# Bound wooden supply crates + red-cloth-sealed ceramic wine jars tucked in the east corner!
	var grp := Node3D.new()
	grp.name = "CourtyardCornerCratesAndJars"
	grp.position = pos
	grp.rotation_degrees.y = -14.0
	parent.add_child(grp)
	_corner_crates_root = grp

	var crate_wood := ShaderMaterial.new()
	crate_wood.shader = _lacquer_wood_shader
	crate_wood.set_shader_parameter("wood_tint", Color("#6e4c32"))

	var rope_dark := StandardMaterial3D.new()
	rope_dark.albedo_color = Color("#36281e")
	rope_dark.roughness = 0.85

	var ceramic_jar := StandardMaterial3D.new()
	ceramic_jar.albedo_color = Color("#543828")
	ceramic_jar.roughness = 0.34
	ceramic_jar.metallic_specular = 0.58

	var red_cloth := StandardMaterial3D.new()
	red_cloth.albedo_color = Color("#b52d22")
	red_cloth.roughness = 0.72

	# Two Bound Wooden Crates (echoing 《侠客风云传》 lower-right courtyard props!)
	for c_cfg: Dictionary in [
		{"pos": Vector3(-0.24, 0.24, 0.0), "size": Vector3(0.48, 0.48, 0.48), "rot": 6.0},
		{"pos": Vector3(0.28, 0.21, 0.14), "size": Vector3(0.42, 0.42, 0.42), "rot": -11.0},
	]:
		var cnode := Node3D.new()
		cnode.position = c_cfg["pos"]
		cnode.rotation_degrees.y = float(c_cfg["rot"])
		grp.add_child(cnode)
		var sz: Vector3 = c_cfg["size"]
		_add_box(cnode, sz, crate_wood, Vector3.ZERO)
		# Dark iron/hemp binding straps across each crate
		_add_box(cnode, Vector3(sz.x + 0.02, sz.y + 0.02, 0.045), rope_dark, Vector3(0, 0, -sz.z * 0.24))
		_add_box(cnode, Vector3(sz.x + 0.02, sz.y + 0.02, 0.045), rope_dark, Vector3(0, 0, sz.z * 0.24))
		_add_box(cnode, Vector3(0.045, sz.y + 0.02, sz.z + 0.02), rope_dark, Vector3(0, 0, 0))

	# Two Red-Cloth-Sealed Ceramic Wine Jars (封泥红绸酒坛)
	var jar_belly := SphereMesh.new()
	jar_belly.radius = 0.19
	jar_belly.height = 0.36
	jar_belly.radial_segments = 12
	var lid_cap := CylinderMesh.new()
	lid_cap.top_radius = 0.09
	lid_cap.bottom_radius = 0.12
	lid_cap.height = 0.07
	for jpos: Vector3 in [Vector3(0.06, 0.0, -0.34), Vector3(0.44, 0.0, -0.26)]:
		_add_mesh(grp, jar_belly, ceramic_jar, jpos + Vector3(0, 0.18, 0))
		_add_mesh(grp, lid_cap, red_cloth, jpos + Vector3(0, 0.36, 0))


func _build_lanceolate_bamboo_sprays(parent: Node3D, plume_positions: Array[Vector3]) -> void:
	# Replaces the flattened 5-segment SphereMesh pancakes with crisp pointed Emerald Bamboo sprays!
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)

	var bamboo_greens := [
		Color("#3a5d3d"), Color("#4b7048"), Color("#5c8353"), Color("#6d945d"),
	]

	for center: Vector3 in plume_positions:
		var base_col: Color = bamboo_greens[rng.randi_range(0, bamboo_greens.size() - 1)]
		for _blade in 9:
			var yaw := rng.randf_range(0.0, TAU)
			var droop := rng.randf_range(-0.48, 0.24)
			var length := rng.randf_range(0.28, 0.46)
			var half_w := rng.randf_range(0.032, 0.052)
			var dir := Vector3(cos(yaw), droop, sin(yaw)).normalized()
			var side := Vector3(-sin(yaw), 0.15, cos(yaw)).normalized() * half_w
			var p_root := center + Vector3(rng.randf_range(-0.08, 0.08), rng.randf_range(-0.04, 0.06), rng.randf_range(-0.08, 0.08))
			var p_mid := p_root + dir * (length * 0.42) + Vector3.UP * 0.03
			var p_tip := p_root + dir * length - Vector3.UP * 0.05
			var lc := base_col.lightened(rng.randf_range(-0.06, 0.10))
			st.set_color(lc)
			st.add_vertex(p_root)
			st.add_vertex(p_mid + side)
			st.add_vertex(p_tip)
			st.set_color(lc.darkened(0.08))
			st.add_vertex(p_root)
			st.add_vertex(p_tip)
			st.add_vertex(p_mid - side)

	st.generate_normals()
	var mat: Material = _foliage_materials[0] if not _foliage_materials.is_empty() else StandardMaterial3D.new()
	var inst := MeshInstance3D.new()
	inst.name = "EmeraldBambooSprays"
	inst.mesh = st.commit()
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	parent.add_child(inst)


## Upgrades foreground planters into layered Golden-Osmanthus / Autumn Shrubs & Taihu Rocks!
func _populate_realistic_planter(parent: Node3D, center: Vector3, length: float, _seed_val: int) -> void:
	# Dark mulched woodland humus soil bed sitting neatly inside the Blender 3D Stacked Ashlar Planter Curbs!
	var bed := Node3D.new()
	bed.position = center
	parent.add_child(bed)

	var soil_mat := StandardMaterial3D.new()
	soil_mat.albedo_color = Color("#241f19")
	soil_mat.roughness = 0.96
	_add_box(bed, Vector3(length - 0.18, 0.24, 0.56), soil_mat, Vector3(0.0, 0.12, 0.0))


func _install_blender_courtyard_craft() -> void:
	var craft_root := Node3D.new()
	craft_root.name = "BlenderCourtyardCraft"
	_world.add_child(craft_root)

	# --- 1. PBR Materials for Blender Stonework, Roofs, Wind-Wave Grass, Flora & Mossy Boulders ---
	var bluestone_pbr := ShaderMaterial.new()
	bluestone_pbr.shader = _pbr_bluestone_shader
	bluestone_pbr.set_shader_parameter("albedo_tex", TEX_BLUESTONE_ALBEDO)
	bluestone_pbr.set_shader_parameter("normal_tex", TEX_BLUESTONE_NORMAL)
	bluestone_pbr.set_shader_parameter("normal_strength", 0.78)
	_stone_materials.append(bluestone_pbr)

	var cloud_pbr := ShaderMaterial.new()
	cloud_pbr.shader = _pbr_bluestone_shader
	cloud_pbr.set_shader_parameter("albedo_tex", TEX_CLOUD_ALBEDO)
	cloud_pbr.set_shader_parameter("normal_tex", TEX_CLOUD_NORMAL)
	cloud_pbr.set_shader_parameter("normal_strength", 1.65)
	_stone_materials.append(cloud_pbr)

	var celadon_pbr := ShaderMaterial.new()
	celadon_pbr.shader = _pbr_celadon_roof_shader
	celadon_pbr.set_shader_parameter("albedo_tex", TEX_CELADON_ALBEDO)
	celadon_pbr.set_shader_parameter("normal_tex", TEX_CELADON_NORMAL)
	celadon_pbr.set_shader_parameter("tint_mult", Color(1.06, 1.12, 1.08, 1.0))
	_roof_and_wall_materials.append(celadon_pbr)

	var pan_valley_pbr := ShaderMaterial.new()
	pan_valley_pbr.shader = _pbr_celadon_roof_shader
	pan_valley_pbr.set_shader_parameter("albedo_tex", TEX_CELADON_ALBEDO)
	pan_valley_pbr.set_shader_parameter("normal_tex", TEX_CELADON_NORMAL)
	pan_valley_pbr.set_shader_parameter("tint_mult", Color(0.36, 0.48, 0.50, 1.0))
	_roof_and_wall_materials.append(pan_valley_pbr)

	var rafter_wood := ShaderMaterial.new()
	rafter_wood.shader = _lacquer_wood_shader
	rafter_wood.set_shader_parameter("wood_tint", Color("#461e16"))

	var rafter_end_gilt := StandardMaterial3D.new()
	rafter_end_gilt.albedo_color = Color("#c29352")
	rafter_end_gilt.metallic = 0.48
	rafter_end_gilt.roughness = 0.38

	var plinth_granite := ShaderMaterial.new()
	plinth_granite.shader = _carved_granite_shader
	plinth_granite.set_shader_parameter("granite_tint", Color("#787c75"))

	var wind_grass_mat := ShaderMaterial.new()
	wind_grass_mat.shader = _wind_grass_shader
	_roof_and_wall_materials.append(wind_grass_mat)
	_foliage_materials.append(wind_grass_mat)

	var flora_card_mat := ShaderMaterial.new()
	flora_card_mat.shader = _painterly_flora_shader
	flora_card_mat.set_shader_parameter("flora_tex", TEX_FLORA_ATLAS)
	_roof_and_wall_materials.append(flora_card_mat)
	_foliage_materials.append(flora_card_mat)

	var boulder_mat := ShaderMaterial.new()
	boulder_mat.shader = _mossy_boulder_shader
	boulder_mat.set_shader_parameter("stone_tex", TEX_BLUESTONE_ALBEDO)
	boulder_mat.set_shader_parameter("normal_tex", TEX_BLUESTONE_NORMAL)
	_roof_and_wall_materials.append(boulder_mat)

	var bamboo_culm_mat := ShaderMaterial.new()
	bamboo_culm_mat.shader = _bamboo_culm_shader
	_roof_and_wall_materials.append(bamboo_culm_mat)
	_foliage_materials.append(bamboo_culm_mat)

	var bamboo_leaf_mat := ShaderMaterial.new()
	bamboo_leaf_mat.shader = _bamboo_leaf_shader
	_roof_and_wall_materials.append(bamboo_leaf_mat)
	_foliage_materials.append(bamboo_leaf_mat)

	var pine_bark_mat := ShaderMaterial.new()
	pine_bark_mat.shader = _gnarled_bark_shader
	_roof_and_wall_materials.append(pine_bark_mat)
	_foliage_materials.append(pine_bark_mat)

	var pine_canopy_mat := ShaderMaterial.new()
	pine_canopy_mat.shader = _foliage_canopy_shader
	_roof_and_wall_materials.append(pine_canopy_mat)
	_foliage_materials.append(pine_canopy_mat)

	var painterly_tree_mat := ShaderMaterial.new()
	painterly_tree_mat.shader = _painterly_tree_canopy_shader
	painterly_tree_mat.set_shader_parameter("canopy_tex", TEX_CANOPY_ATLAS)
	_roof_and_wall_materials.append(painterly_tree_mat)
	_foliage_materials.append(painterly_tree_mat)

	# --- 2. Install Blender 3D Glazed Roofs (筒瓦垄 + 圆瓦当 + 尖滴水 + 栗木飞椽 + 实木望板 + 叠涩正脊鸱吻) ---
	if GLB_ROOFS != null:
		var roofs_src := GLB_ROOFS.instantiate()
		var roof_mats := {
			"Mat_CeladonGlaze": celadon_pbr,
			"Mat_DarkPanTile": pan_valley_pbr,
			"Mat_ChestnutRafter": rafter_wood,
			"Mat_GiltOrnament": rafter_end_gilt,
		}
		_swap_structure_clay_roofs(_world.get_node_or_null("TrainingHall"), roofs_src, "Roof_TrainingHall", roof_mats)
		_swap_structure_clay_roofs(_world.get_node_or_null("WestGallery"), roofs_src, "Roof_WestGallery", roof_mats)
		_swap_structure_clay_roofs(_world.get_node_or_null("WestGalleryApproach"), roofs_src, "Roof_WestGalleryApproach", roof_mats)
		var gwall := _world.get_node_or_null("GardenWall")
		if gwall != null:
			_swap_structure_clay_roofs(gwall.get_node_or_null("GardenGate"), roofs_src, "Roof_GardenGate", roof_mats)
			for wc in gwall.get_children():
				if wc is Node3D and wc.get_node_or_null("GlazedTiles") != null:
					var w_node := wc as Node3D
					var tpl_name := "Roof_GardenWall_A" if w_node.position.x < 4.0 else "Roof_GardenWall_B"
					_attach_roof_clone(gwall, w_node, roofs_src, tpl_name, roof_mats, 1.0)
		var og := _world.get_node_or_null("OuterGarden")
		if og != null:
			var eb := og.get_node_or_null("EastBoundary")
			if eb != null:
				for ec in eb.get_children():
					if ec is Node3D and ec.get_node_or_null("GlazedTiles") != null:
						_attach_roof_clone(eb, ec as Node3D, roofs_src, "Roof_GardenWall_B", roof_mats, 7.66 / 3.61)
		roofs_src.free()

	# --- 3. Install Blender 3D Varied Ashlar Paving + Carved Cloud Inlay + Stacked Planter Curbs + Lotus Plinths ---
	if GLB_STONEWORK != null:
		var stone_src := GLB_STONEWORK.instantiate()
		var ashlar_src := stone_src.get_node_or_null("Paving_AshlarAndPath") as MeshInstance3D
		if ashlar_src != null:
			var ashlar_inst := ashlar_src.duplicate() as MeshInstance3D
			ashlar_inst.material_override = bluestone_pbr
			ashlar_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			craft_root.add_child(ashlar_inst)

		var inlay_src := stone_src.get_node_or_null("Paving_CarvedCloudInlay") as MeshInstance3D
		if inlay_src != null and inlay_src.mesh != null:
			var inlay_inst := inlay_src.duplicate() as MeshInstance3D
			for s_i in inlay_inst.mesh.get_surface_count():
				var smat := inlay_inst.mesh.surface_get_material(s_i)
				var sname: String = smat.resource_name if smat != null else ""
				inlay_inst.set_surface_override_material(s_i, cloud_pbr if "Cloud" in sname else bluestone_pbr)
			inlay_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			craft_root.add_child(inlay_inst)

		for p_curb_nm in ["Planter_Curb_West", "Planter_Curb_East"]:
			var p_curb_src := stone_src.get_node_or_null(p_curb_nm) as MeshInstance3D
			if p_curb_src != null:
				var p_curb_inst := p_curb_src.duplicate() as MeshInstance3D
				p_curb_inst.material_override = plinth_granite
				p_curb_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				craft_root.add_child(p_curb_inst)

		var plinth_src := stone_src.get_node_or_null("Plinth_CarvedLotus") as MeshInstance3D
		if plinth_src != null and plinth_src.mesh != null:
			var hall_n := _world.get_node_or_null("TrainingHall") as Node3D
			if hall_n != null:
				for hx: float in [-3.34, -1.12, 1.12, 3.34]:
					_add_mesh(hall_n, plinth_src.mesh, plinth_granite, Vector3(hx, 0.31, 0.60))
			for g_nm in ["WestGallery", "WestGalleryApproach"]:
				var gn := _world.get_node_or_null(g_nm) as Node3D
				if gn == null:
					continue
				var xs := [-1.58, 0.10, 1.58] if g_nm == "WestGallery" else [-1.48, 0.02, 1.48]
				for gx_v in xs:
					for gz_v: float in [-0.47, 0.47]:
						var pl := _add_mesh(gn, plinth_src.mesh, plinth_granite, Vector3(float(gx_v), 0.15, gz_v))
						pl.scale = Vector3(0.76, 0.82, 0.76)
		stone_src.free()

	# --- 4. Install Blender 3D Curved Wind-Wave Grass Sea + Moss Mounds + Crevice Sprouts + Flora + Taihu Boulders ---
	if GLB_BOTANICALS != null:
		var bot_src := GLB_BOTANICALS.instantiate()
		var clump_mi := bot_src.get_node_or_null("Grass_MeadowClump") as MeshInstance3D
		var mound_mi := bot_src.get_node_or_null("Moss_VelvetMound") as MeshInstance3D
		var crevice_mi := bot_src.get_node_or_null("Grass_CreviceTuft") as MeshInstance3D
		var orchid_mi := bot_src.get_node_or_null("Flora_Orchid") as MeshInstance3D
		var fern_mi := bot_src.get_node_or_null("Flora_Fern") as MeshInstance3D
		var osmanthus_mi := bot_src.get_node_or_null("Flora_Osmanthus") as MeshInstance3D
		var wildflower_mi := bot_src.get_node_or_null("Flora_Wildflower") as MeshInstance3D
		var rock_a := bot_src.get_node_or_null("Boulder_MossyTaihu_A") as MeshInstance3D
		var rock_b := bot_src.get_node_or_null("Boulder_MossyTaihu_B") as MeshInstance3D
		var pebbles_mi := bot_src.get_node_or_null("Boulder_PebbleCluster") as MeshInstance3D

		var rng_g := RandomNumberGenerator.new()
		rng_g.seed = 202688

		# A0) Sculpted Velvet Moss Turf Cushions grounding the SW, SE, and East garden slopes!
		if mound_mi != null and mound_mi.mesh != null:
			var mound_spots := [
				{"pos": Vector3(-5.8, -0.25, 4.8), "sc": Vector3(2.8, 1.0, 1.5)},
				{"pos": Vector3(-3.0, -0.25, 4.9), "sc": Vector3(2.2, 1.0, 1.4)},
				{"pos": Vector3(2.8, -0.25, 4.9), "sc": Vector3(2.3, 1.0, 1.4)},
				{"pos": Vector3(5.8, -0.24, 4.7), "sc": Vector3(2.6, 1.0, 1.5)},
				{"pos": Vector3(7.1, -0.08, 0.2), "sc": Vector3(1.5, 0.9, 3.8)},
				{"pos": Vector3(-7.2, -0.16, 2.8), "sc": Vector3(1.4, 0.9, 1.8)},
			]
			for ms: Dictionary in mound_spots:
				var mn_node := _add_mesh(craft_root, mound_mi.mesh, boulder_mat, ms["pos"])
				mn_node.scale = ms["sc"]
				mn_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		# A) 960 Lush 22-Blade Curved 3D Wind-Wave Grass Clumps across surrounding mossy garden banks!
		if clump_mi != null and clump_mi.mesh != null:
			var meadow_xf: Array[Transform3D] = []
			# Zone 1: South-West lush garden slope (neatly outside stone curb & south stairs!)
			for _i in 310:
				var gx := rng_g.randf_range(-8.2, -1.52)
				var gz := rng_g.randf_range(3.96, 6.75)
				var gy := -0.24 - maxf(0.0, gz - 4.25) * 0.055
				var sc := rng_g.randf_range(0.86, 1.38)
				var b := Basis(Vector3.UP, rng_g.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * rng_g.randf_range(0.84, 1.18), sc))
				meadow_xf.append(Transform3D(b, Vector3(gx, gy, gz)))
			# Zone 2: South-East lush garden slope (neatly outside stone curb & south stairs!)
			for _i in 310:
				var gx := rng_g.randf_range(1.06, 8.2)
				var gz := rng_g.randf_range(3.96, 6.75)
				var gy := -0.24 - maxf(0.0, gz - 4.25) * 0.055
				var sc := rng_g.randf_range(0.86, 1.38)
				var b := Basis(Vector3.UP, rng_g.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * rng_g.randf_range(0.84, 1.18), sc))
				meadow_xf.append(Transform3D(b, Vector3(gx, gy, gz)))
			# Zone 3: East Garden Strip outside stone rail (x: 6.20..8.30, z: -3.9..3.85)
			for _i in 220:
				var gx := rng_g.randf_range(6.20, 8.32)
				var gz := rng_g.randf_range(-3.95, 3.85)
				var sc := rng_g.randf_range(0.82, 1.32)
				var b := Basis(Vector3.UP, rng_g.randf_range(0.0, TAU)).scaled(Vector3(sc, sc, sc))
				meadow_xf.append(Transform3D(b, Vector3(gx, -0.075, gz)))
			# Zone 4: Foreground West Pine Bank (z >= 1.5, avoiding upper-left cliff mist!) & North-East Outer Garden
			for _i in 120:
				var is_west := (_i < 55)
				var gx := rng_g.randf_range(-8.1, -6.52) if is_west else rng_g.randf_range(1.3, 7.8)
				var gz := rng_g.randf_range(1.55, 3.92) if is_west else rng_g.randf_range(-6.5, -4.85)
				var gy := -0.16 if is_west else 0.23
				var sc := rng_g.randf_range(0.80, 1.24)
				var b := Basis(Vector3.UP, rng_g.randf_range(0.0, TAU)).scaled(Vector3(sc, sc, sc))
				meadow_xf.append(Transform3D(b, Vector3(gx, gy, gz)))

			var mm_grass := MultiMesh.new()
			mm_grass.transform_format = MultiMesh.TRANSFORM_3D
			mm_grass.mesh = clump_mi.mesh
			mm_grass.instance_count = meadow_xf.size()
			for idx_g in meadow_xf.size():
				mm_grass.set_instance_transform(idx_g, meadow_xf[idx_g])
			var mmi_grass := MultiMeshInstance3D.new()
			mmi_grass.name = "BlenderMeadowGrassSea"
			mmi_grass.multimesh = mm_grass
			mmi_grass.material_override = wind_grass_mat
			mmi_grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			craft_root.add_child(mmi_grass)

		# B) 135 Delicate 3D Stone-Crevice Grass/Moss Sprouts along low-traffic joints & wall/planter edges!
		if crevice_mi != null and crevice_mi.mesh != null:
			var crev_xf: Array[Transform3D] = []
			var crev_file := FileAccess.open("res://assets/art/courtyard_3d/courtyard_crevices.json", FileAccess.READ)
			if crev_file != null:
				var parsed: Variant = JSON.parse_string(crev_file.get_as_text())
				if parsed is Dictionary:
					var pts: Array = (parsed as Dictionary).get("crevice_points", [])
					for pt_v in pts:
						if pt_v is Array and (pt_v as Array).size() >= 2:
							var pa := pt_v as Array
							var cx_p := float(pa[0])
							var cz_p := float(pa[1])
							var sc_c := rng_g.randf_range(0.75, 1.25)
							var bc := Basis(Vector3.UP, rng_g.randf_range(0.0, TAU)).scaled(Vector3(sc_c, sc_c, sc_c))
							crev_xf.append(Transform3D(bc, Vector3(cx_p, -0.008, cz_p)))
			for edge_i in 75:
				var ex := 0.0
				var ez := 0.0
				var mode_e := edge_i % 4
				if mode_e == 0:
					ex = rng_g.randf_range(-5.1, -2.6)
					ez = 3.01 if (edge_i % 2 == 0) else 3.82
				elif mode_e == 1:
					ex = rng_g.randf_range(1.8, 4.2)
					ez = 3.05 if (edge_i % 2 == 0) else 3.86
				elif mode_e == 2:
					ex = -4.92 + rng_g.randf_range(-0.08, 0.12)
					ez = rng_g.randf_range(-3.6, 3.2)
				else:
					ex = 5.58 + rng_g.randf_range(-0.12, 0.08)
					ez = rng_g.randf_range(-3.5, 1.8)
				var sc2 := rng_g.randf_range(0.80, 1.35)
				var b2 := Basis(Vector3.UP, rng_g.randf_range(0.0, TAU)).scaled(Vector3(sc2, sc2, sc2))
				crev_xf.append(Transform3D(b2, Vector3(ex, -0.006, ez)))

			var mm_crev := MultiMesh.new()
			mm_crev.transform_format = MultiMesh.TRANSFORM_3D
			mm_crev.mesh = crevice_mi.mesh
			mm_crev.instance_count = crev_xf.size()
			for idx_c in crev_xf.size():
				mm_crev.set_instance_transform(idx_c, crev_xf[idx_c])
			var mmi_crev := MultiMeshInstance3D.new()
			mmi_crev.name = "BlenderStoneCreviceSprouts"
			mmi_crev.multimesh = mm_crev
			mmi_crev.material_override = wind_grass_mat
			mmi_crev.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			craft_root.add_child(mmi_crev)

		# C) Hand-Painted 3D Crossed Botanical Clusters (春兰 · 翠羽蕨 · 丹桂 · 野秋菊) in Planters & Slope!
		var flora_placements := [
			# Foreground West Planter (lush layered Golden Osmanthus + Sword-Orchid + Ferns!)
			{"mi": osmanthus_mi, "pos": Vector3(-4.68, 0.24, 3.40), "sc": 1.14, "rot": 0.35},
			{"mi": orchid_mi, "pos": Vector3(-4.18, 0.24, 3.48), "sc": 1.02, "rot": 1.10},
			{"mi": osmanthus_mi, "pos": Vector3(-3.72, 0.25, 3.38), "sc": 1.20, "rot": 2.15},
			{"mi": wildflower_mi, "pos": Vector3(-3.26, 0.24, 3.46), "sc": 1.00, "rot": 0.75},
			{"mi": osmanthus_mi, "pos": Vector3(-2.88, 0.24, 3.40), "sc": 1.12, "rot": 2.75},
			{"mi": fern_mi, "pos": Vector3(-4.92, 0.23, 3.46), "sc": 0.94, "rot": 1.55},
			# Foreground East Planter (lush layered Golden Osmanthus + Sword-Orchid + Ferns!)
			{"mi": fern_mi, "pos": Vector3(2.02, 0.23, 3.48), "sc": 0.94, "rot": 1.85},
			{"mi": osmanthus_mi, "pos": Vector3(2.38, 0.24, 3.44), "sc": 1.15, "rot": 1.65},
			{"mi": orchid_mi, "pos": Vector3(2.85, 0.24, 3.50), "sc": 1.04, "rot": 0.55},
			{"mi": osmanthus_mi, "pos": Vector3(3.32, 0.25, 3.42), "sc": 1.18, "rot": 2.65},
			{"mi": wildflower_mi, "pos": Vector3(3.72, 0.24, 3.48), "sc": 0.98, "rot": 1.25},
			{"mi": osmanthus_mi, "pos": Vector3(3.96, 0.24, 3.42), "sc": 1.08, "rot": 0.25},
			# South Stairway Flanks & Foreground Meadow Wildflowers / Ferns / Orchids!
			{"mi": orchid_mi, "pos": Vector3(-1.62, -0.22, 4.22), "sc": 1.08, "rot": 0.3},
			{"mi": wildflower_mi, "pos": Vector3(-2.38, -0.24, 4.48), "sc": 1.06, "rot": 1.4},
			{"mi": fern_mi, "pos": Vector3(-5.35, -0.24, 4.30), "sc": 1.16, "rot": 0.9},
			{"mi": wildflower_mi, "pos": Vector3(-4.10, -0.25, 4.68), "sc": 1.02, "rot": 2.5},
			{"mi": orchid_mi, "pos": Vector3(1.22, -0.22, 4.20), "sc": 1.08, "rot": 2.1},
			{"mi": wildflower_mi, "pos": Vector3(2.18, -0.24, 4.55), "sc": 1.06, "rot": 0.7},
			{"mi": fern_mi, "pos": Vector3(4.55, -0.24, 4.32), "sc": 1.14, "rot": 1.6},
			{"mi": wildflower_mi, "pos": Vector3(5.65, -0.22, 4.10), "sc": 1.02, "rot": 2.9},
			{"mi": fern_mi, "pos": Vector3(6.48, -0.06, 1.35), "sc": 1.10, "rot": 0.6},
			{"mi": orchid_mi, "pos": Vector3(6.42, -0.06, -0.85), "sc": 1.04, "rot": 1.8},
			{"mi": wildflower_mi, "pos": Vector3(6.58, -0.06, 2.65), "sc": 1.00, "rot": 1.1},
		]
		for fp: Dictionary in flora_placements:
			var f_src := fp["mi"] as MeshInstance3D
			if f_src == null or f_src.mesh == null:
				continue
			var f_node := _add_mesh(craft_root, f_src.mesh, flora_card_mat, fp["pos"])
			var f_sc := float(fp["sc"])
			f_node.scale = Vector3(f_sc, f_sc, f_sc)
			f_node.rotation.y = float(fp["rot"])
			f_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

		# D) Sculpted Mossy Taihu Boulders & River-Pebble Transitions (in Planters & Terrace Borders)!
		var rock_placements := [
			{"mi": rock_b, "pos": Vector3(-4.48, 0.22, 3.44), "sc": Vector3(0.76, 0.85, 0.72), "rot": 0.6},
			{"mi": rock_b, "pos": Vector3(2.62, 0.22, 3.46), "sc": Vector3(0.74, 0.82, 0.70), "rot": 2.1},
			{"mi": rock_a, "pos": Vector3(-1.72, -0.22, 4.08), "sc": Vector3(0.88, 0.78, 0.85), "rot": 0.5},
			{"mi": rock_b, "pos": Vector3(-2.08, -0.24, 4.28), "sc": Vector3(0.85, 0.75, 0.85), "rot": 1.9},
			{"mi": rock_a, "pos": Vector3(1.30, -0.22, 4.08), "sc": Vector3(0.84, 0.74, 0.82), "rot": 2.4},
			{"mi": rock_b, "pos": Vector3(1.68, -0.24, 4.30), "sc": Vector3(0.78, 0.72, 0.80), "rot": 0.8},
			{"mi": rock_a, "pos": Vector3(-5.85, -0.20, 4.02), "sc": Vector3(1.05, 0.92, 0.95), "rot": 1.2},
			{"mi": rock_b, "pos": Vector3(5.65, -0.18, 3.98), "sc": Vector3(0.98, 0.88, 0.92), "rot": 2.7},
			{"mi": rock_b, "pos": Vector3(6.28, -0.06, 0.45), "sc": Vector3(0.86, 0.80, 0.86), "rot": 1.5},
			{"mi": rock_a, "pos": Vector3(6.36, -0.06, -2.55), "sc": Vector3(0.92, 0.85, 0.90), "rot": 0.3},
			{"mi": pebbles_mi, "pos": Vector3(-1.52, -0.24, 4.38), "sc": Vector3.ONE, "rot": 0.4},
			{"mi": pebbles_mi, "pos": Vector3(1.12, -0.24, 4.40), "sc": Vector3.ONE, "rot": 1.8},
			{"mi": pebbles_mi, "pos": Vector3(-3.25, -0.24, 4.08), "sc": Vector3(1.15, 1.0, 1.15), "rot": 2.3},
			{"mi": pebbles_mi, "pos": Vector3(3.85, -0.24, 4.10), "sc": Vector3(1.15, 1.0, 1.15), "rot": 0.9},
		]
		for rp_cfg: Dictionary in rock_placements:
			var r_src := rp_cfg["mi"] as MeshInstance3D
			if r_src == null or r_src.mesh == null:
				continue
			var r_node := _add_mesh(craft_root, r_src.mesh, boulder_mat, rp_cfg["pos"])
			r_node.scale = rp_cfg["sc"]
			r_node.rotation.y = float(rp_cfg["rot"])

		# E) 7 Living 3D Segmented Emerald Bamboo Groves (分节修竹丛: casts real 3D swaying shadows on walls & stones!)
		var bamboo_src := bot_src.get_node_or_null("Bamboo_SwayingGrove") as MeshInstance3D
		if bamboo_src != null and bamboo_src.mesh != null:
			var bamboo_root := Node3D.new()
			bamboo_root.name = "DynamicBambooGroves"
			craft_root.add_child(bamboo_root)
			var bamboo_placements := [
				{"pos": Vector3(1.18, 0.0, -3.92), "sc": 0.94, "rot": 0.25},
				{"pos": Vector3(3.15, 0.0, -4.08), "sc": 0.88, "rot": 1.40},
				{"pos": Vector3(-5.08, 0.0, 2.52), "sc": 0.96, "rot": -0.55},
				{"pos": Vector3(6.28, -0.06, -1.65), "sc": 1.06, "rot": 0.85},
				{"pos": Vector3(6.36, -0.06, 0.95), "sc": 1.02, "rot": 2.15},
				{"pos": Vector3(-4.68, -0.24, 4.82), "sc": 1.05, "rot": 1.15},
				{"pos": Vector3(5.65, 0.24, -5.25), "sc": 1.08, "rot": 0.45},
			]
			for bp_cfg: Dictionary in bamboo_placements:
				var b_clone := bamboo_src.duplicate() as MeshInstance3D
				b_clone.position = bp_cfg["pos"]
				var bsc := float(bp_cfg["sc"])
				b_clone.scale = Vector3(bsc, bsc, bsc)
				b_clone.rotation.y = float(bp_cfg["rot"])
				b_clone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
				for s_b in b_clone.mesh.get_surface_count():
					var sm_b := b_clone.mesh.surface_get_material(s_b)
					var sn_b: String = sm_b.resource_name if sm_b != null else ""
					b_clone.set_surface_override_material(s_b, bamboo_leaf_mat if "Leaf" in sn_b else bamboo_culm_mat)
				bamboo_root.add_child(b_clone)

		# F) 4 Ancient Overhanging Guest-Greeting Pines (迎客悬挑苍松: Song-painting needle fans cast lacy 3D shadows!)
		var pine_src := bot_src.get_node_or_null("Pine_OverhangingBough") as MeshInstance3D
		if pine_src != null and pine_src.mesh != null:
			var pine_root := Node3D.new()
			pine_root.name = "DynamicOverhangingPines"
			craft_root.add_child(pine_root)
			var pine_placements := [
				{"pos": Vector3(-6.12, 0.0, -2.35), "sc": 1.08, "rot": -0.35},
				{"pos": Vector3(-5.85, 0.12, -4.55), "sc": 1.02, "rot": -0.58},
				{"pos": Vector3(-6.52, -0.26, 4.65), "sc": 0.96, "rot": 0.62},
				{"pos": Vector3(6.95, -0.06, 2.55), "sc": 0.94, "rot": 2.45},
			]
			for pp_cfg: Dictionary in pine_placements:
				var p_clone := pine_src.duplicate() as MeshInstance3D
				p_clone.position = pp_cfg["pos"]
				var psc := float(pp_cfg["sc"])
				p_clone.scale = Vector3(psc, psc, psc)
				p_clone.rotation.y = float(pp_cfg["rot"])
				p_clone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
				for s_p in p_clone.mesh.get_surface_count():
					var sm_p := p_clone.mesh.surface_get_material(s_p)
					var sn_p: String = sm_p.resource_name if sm_p != null else ""
					p_clone.set_surface_override_material(s_p, painterly_tree_mat if "Canopy" in sn_p else pine_bark_mat)
				pine_root.add_child(p_clone)

		# G) Upgrade existing procedural PineNeedles cones across courtyard to Song-painting Pine_CanopyUmbrellaCluster!
		var umbrella_src := bot_src.get_node_or_null("Pine_CanopyUmbrellaCluster") as MeshInstance3D
		if umbrella_src != null and umbrella_src.mesh != null:
			_replace_procedural_pine_crowns(_world, umbrella_src.mesh, painterly_tree_mat)

		# H) 3 Shu Mountain Autumn Red-Gold Maple Trees (蜀山霜叶丹枫树: fiery contrast against celadon roofs!)
		var maple_src := bot_src.get_node_or_null("Maple_AutumnTree") as MeshInstance3D
		if maple_src != null and maple_src.mesh != null:
			var maple_root := Node3D.new()
			maple_root.name = "DynamicAutumnMaples"
			craft_root.add_child(maple_root)
			var maple_placements := [
				{"pos": Vector3(5.15, 0.24, -5.35), "sc": 1.12, "rot": 0.35},
				{"pos": Vector3(6.88, -0.06, -3.15), "sc": 0.96, "rot": -0.75},
				{"pos": Vector3(-6.68, 0.08, -5.15), "sc": 1.06, "rot": 0.55},
			]
			for mp_cfg: Dictionary in maple_placements:
				var m_clone := maple_src.duplicate() as MeshInstance3D
				m_clone.position = mp_cfg["pos"]
				var msc := float(mp_cfg["sc"])
				m_clone.scale = Vector3(msc, msc, msc)
				m_clone.rotation.y = float(mp_cfg["rot"])
				m_clone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
				for s_m in m_clone.mesh.get_surface_count():
					var sm_m := m_clone.mesh.surface_get_material(s_m)
					var sn_m: String = sm_m.resource_name if sm_m != null else ""
					m_clone.set_surface_override_material(s_m, painterly_tree_mat if "Canopy" in sn_m else pine_bark_mat)
				maple_root.add_child(m_clone)

		# I) Distant 千里江山 Shu Mountain Crags + Soaring White Cranes + Hinged Osmanthus Butterflies!
		var vista_card_src := bot_src.get_node_or_null("Vista_ShuMountainCard") as MeshInstance3D
		if vista_card_src != null and vista_card_src.mesh != null:
			var vista_root := Node3D.new()
			vista_root.name = "DistantShuMountainPeaks"
			craft_root.add_child(vista_root)
			_vista_materials.clear()
			var peak_cfgs := [
				{"pos": Vector3(-9.2, 0.25, -3.4), "sc": Vector3(1.24, 1.05, 1.0), "rot": Vector3(-18.0, 46.0, 0.0), "alpha": 0.88},
				{"pos": Vector3(-8.8, -0.05, 0.9), "sc": Vector3(1.12, 0.94, 1.0), "rot": Vector3(-18.0, 56.0, 0.0), "alpha": 0.80},
				{"pos": Vector3(-4.6, 0.15, -8.8), "sc": Vector3(1.26, 1.12, 1.0), "rot": Vector3(-14.0, 14.0, 0.0), "alpha": 0.86},
				{"pos": Vector3(2.4, 0.15, -9.0), "sc": Vector3(1.22, 1.06, 1.0), "rot": Vector3(-14.0, -8.0, 0.0), "alpha": 0.80},
			]
			for pk: Dictionary in peak_cfgs:
				var vmat := ShaderMaterial.new()
				vmat.shader = _vista_mountain_shader
				vmat.set_shader_parameter("canopy_tex", TEX_CANOPY_ATLAS)
				vmat.set_shader_parameter("vista_tint", Color(0.95, 1.0, 1.02, float(pk["alpha"])))
				_vista_materials.append(vmat)
				var vp := _add_mesh(vista_root, vista_card_src.mesh, vmat, pk["pos"])
				vp.scale = pk["sc"]
				vp.rotation_degrees = pk["rot"]
				vp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		var crane_src := bot_src.get_node_or_null("Critter_SoaringCrane") as MeshInstance3D
		if crane_src != null and crane_src.mesh != null:
			var crane_mat := StandardMaterial3D.new()
			crane_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			crane_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			crane_mat.alpha_scissor_threshold = 0.30
			crane_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			crane_mat.albedo_texture = TEX_CANOPY_ATLAS
			var crane_root := Node3D.new()
			crane_root.name = "SoaringShuCranes"
			craft_root.add_child(crane_root)
			_soaring_cranes.clear()
			var crane_anchors := [
				Vector3(-7.6, 2.85, -3.4),
				Vector3(-3.2, 3.35, -7.2),
				Vector3(1.8, 3.15, -7.4),
			]
			for ci in crane_anchors.size():
				var cn := _add_mesh(crane_root, crane_src.mesh, crane_mat, crane_anchors[ci])
				var csc := 0.78 - float(ci) * 0.08
				cn.scale = Vector3(csc, csc, csc)
				cn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				_soaring_cranes.append({
					"node": cn,
					"anchor": crane_anchors[ci],
					"phase": float(ci) * 2.15,
					"scale": csc,
				})

		var wing_l_src := bot_src.get_node_or_null("Critter_ButterflyWingL") as MeshInstance3D
		var wing_r_src := bot_src.get_node_or_null("Critter_ButterflyWingR") as MeshInstance3D
		if wing_l_src != null and wing_r_src != null and wing_l_src.mesh != null and wing_r_src.mesh != null:
			var bfly_mat := StandardMaterial3D.new()
			bfly_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			bfly_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			bfly_mat.alpha_scissor_threshold = 0.32
			bfly_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			bfly_mat.albedo_texture = TEX_CANOPY_ATLAS
			var bfly_root := Node3D.new()
			bfly_root.name = "SanctuaryButterflies"
			craft_root.add_child(bfly_root)
			_butterflies.clear()
			var bfly_homes := [
				Vector3(-4.15, 0.72, 3.42),
				Vector3(-3.35, 0.78, 3.44),
				Vector3(2.65, 0.74, 3.46),
				Vector3(3.45, 0.76, 3.44),
			]
			for bi in bfly_homes.size():
				var holder := Node3D.new()
				holder.position = bfly_homes[bi]
				bfly_root.add_child(holder)
				var wl := _add_mesh(holder, wing_l_src.mesh, bfly_mat, Vector3.ZERO)
				var wr := _add_mesh(holder, wing_r_src.mesh, bfly_mat, Vector3.ZERO)
				wl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				wr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				_butterflies.append({
					"node": holder,
					"wing_l": wl,
					"wing_r": wr,
					"home": bfly_homes[bi],
					"phase": float(bi) * 1.68 + 0.4,
				})

		bot_src.free()

	# --- 5. Install Blender 3D Classical Joinery, Stone Balustrade, TingSong Plaque, Hex Palace Lanterns & Martial Palisade ---
	_install_blender_architecture_props(craft_root, plinth_granite, rafter_wood, rafter_end_gilt)


func _replace_procedural_pine_crowns(root_node: Node, umbrella_mesh: Mesh, canopy_mat: Material) -> void:
	for child in root_node.get_children():
		if child is MeshInstance3D and child.name == "PineNeedles":
			var old_mi := child as MeshInstance3D
			old_mi.visible = false
			var p_parent := old_mi.get_parent() as Node3D
			if p_parent != null:
				var umb := _add_mesh(p_parent, umbrella_mesh, canopy_mat, old_mi.position + Vector3(0.0, -0.18, 0.0))
				umb.name = "Blender_PineUmbrellaCrown"
				umb.scale = Vector3(1.18, 1.14, 1.18)
				umb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		elif not child.name.begins_with("Blender"):
			_replace_procedural_pine_crowns(child, umbrella_mesh, canopy_mat)


func _install_blender_architecture_props(craft_root: Node3D, granite_mat: Material, lacquer_mat: Material, gilt_mat: Material) -> void:
	if GLB_ARCH_PROPS == null:
		return
	var arch_src := GLB_ARCH_PROPS.instantiate()

	var plaque_face_mat := StandardMaterial3D.new()
	plaque_face_mat.albedo_texture = TEX_PLAQUE_ALBEDO
	plaque_face_mat.normal_enabled = true
	plaque_face_mat.normal_texture = TEX_PLAQUE_NORMAL
	plaque_face_mat.normal_scale = 1.45
	plaque_face_mat.emission_enabled = true
	plaque_face_mat.emission_texture = TEX_PLAQUE_ALBEDO
	plaque_face_mat.emission_energy_multiplier = 0.24
	plaque_face_mat.roughness = 0.28
	plaque_face_mat.metallic = 0.38

	var crimson_cord_mat := StandardMaterial3D.new()
	crimson_cord_mat.albedo_color = Color("#b8221d")
	crimson_cord_mat.roughness = 0.58

	var pine_stake_mat := ShaderMaterial.new()
	pine_stake_mat.shader = _lacquer_wood_shader
	pine_stake_mat.set_shader_parameter("wood_tint", Color("#765336"))

	var hemp_rope_mat := StandardMaterial3D.new()
	hemp_rope_mat.albedo_color = Color("#8f7752")
	hemp_rope_mat.roughness = 0.90

	var arch_mats := {
		"Mat_CarvedGranite": granite_mat,
		"Mat_LacquerWood": lacquer_mat,
		"Mat_GiltOrnament": gilt_mat,
		"Mat_PlaqueFace": plaque_face_mat,
		"Mat_LanternSilk": _lantern_silk_mat,
		"Mat_CrimsonCord": crimson_cord_mat,
		"Mat_PineTimber": pine_stake_mat,
		"Mat_HempRope": hemp_rope_mat,
	}

	# A) Upgrade EastGardenRail from boxy blocks -> Sculpted Lotus-Finial Carved Stone Balustrade!
	var east_rail := _world.get_node_or_null("EastGardenRail") as Node3D
	var rail_tpl := arch_src.get_node_or_null("Rail_CarvedStoneBalustrade") as MeshInstance3D
	if east_rail != null and rail_tpl != null and rail_tpl.mesh != null:
		for rc in east_rail.get_children():
			if rc is Node3D:
				(rc as Node3D).visible = false
		_spawn_arch_clone(east_rail, rail_tpl, arch_mats, Vector3.ZERO, Vector3.ONE)

	var col_tpl := arch_src.get_node_or_null("Column_TurnedLacquer") as MeshInstance3D
	var dg_tpl := arch_src.get_node_or_null("Bracket_CarvedQuetiDougong") as MeshInstance3D
	var plaque_tpl := arch_src.get_node_or_null("Plaque_TingSongBoard") as MeshInstance3D
	var win_tpl := arch_src.get_node_or_null("Window_IceCrackleLattice") as MeshInstance3D
	var mrk_tpl := arch_src.get_node_or_null("Railing_SwanNeckMeirenkao") as MeshInstance3D
	var lan_tpl := arch_src.get_node_or_null("Lantern_HexPalace") as MeshInstance3D
	var tas_tpl := arch_src.get_node_or_null("Lantern_SilkTassel") as MeshInstance3D
	var pal_tpl := arch_src.get_node_or_null("Prop_MartialPalisade") as MeshInstance3D

	_lantern_pendulums.clear()

	# B) Upgrade TrainingHall: Turned Lacquer Columns + Dougong/Queti + Bubujin Lattice Windows + 「聽松武院」 Relief Plaque + Hex Palace Lanterns!
	var hall := _world.get_node_or_null("TrainingHall") as Node3D
	if hall != null:
		for hc in hall.get_children():
			if hc.name == "EavesJoinery":
				(hc as Node3D).visible = false
			elif hc is MeshInstance3D:
				var hmi := hc as MeshInstance3D
				if hmi.mesh is CylinderMesh:
					hmi.visible = false
				elif hmi.mesh is BoxMesh:
					var bs := (hmi.mesh as BoxMesh).size
					# Hide square columns, square column caps, lantern strings, and crude stick window muntins!
					if (absf(bs.x - 0.20) < 0.03 and bs.y > 1.4) or (absf(bs.x - 0.33) < 0.04 and bs.y < 0.16):
						hmi.visible = false
					elif bs.x < 0.045 and bs.z < 0.045 and hmi.position.z > 0.5:
						hmi.visible = false
					elif hmi.position.z < -1.10 and ((bs.x < 0.05 and bs.y < 0.85) or (bs.y < 0.05 and bs.x > 1.1 and bs.x < 1.35)):
						hmi.visible = false
		if col_tpl != null and dg_tpl != null:
			for hx: float in [-3.34, -1.12, 1.12, 3.34]:
				_spawn_arch_clone(hall, col_tpl, arch_mats, Vector3(hx, 0.45, 0.60), Vector3(1.0, 1.52, 1.0))
				_spawn_arch_clone(hall, dg_tpl, arch_mats, Vector3(hx, 1.97, 0.60), Vector3(1.0, 1.0, 1.0))
		if plaque_tpl != null:
			var plq := _spawn_arch_clone(hall, plaque_tpl, arch_mats, Vector3(0.0, 1.95, 1.05), Vector3(0.96, 0.96, 0.96))
			plq.rotation_degrees.x = -12.0
		if win_tpl != null:
			for wx: float in [-2.17, 2.17]:
				_spawn_arch_clone(hall, win_tpl, arch_mats, Vector3(wx, 1.27, -1.15), Vector3(1.0, 1.0, 1.0))
		if lan_tpl != null and tas_tpl != null:
			for lx: float in [-2.17, 2.17]:
				_mount_hex_palace_lantern(hall, Vector3(lx, 1.72, 0.72), lan_tpl, tas_tpl, arch_mats)

	# C) Upgrade WestGallery & WestGalleryApproach: Turned Columns + Dougong + Swan-Neck Meirenkao Railings + Hex Palace Lanterns!
	for g_name in ["WestGallery", "WestGalleryApproach"]:
		var gal := _world.get_node_or_null(g_name) as Node3D
		if gal == null:
			continue
		for gc in gal.get_children():
			if gc.name == "EavesJoinery" or gc.name == "GalleryPaperLantern":
				(gc as Node3D).visible = false
			elif gc is MeshInstance3D:
				var gmi := gc as MeshInstance3D
				if gmi.mesh is BoxMesh:
					var gbs := (gmi.mesh as BoxMesh).size
					# Hide square columns, square caps, and old straight stick railing boxes!
					if (absf(gbs.x - 0.16) < 0.03 and gbs.y > 1.2) or (absf(gbs.x - 0.26) < 0.03 and gbs.y < 0.15):
						gmi.visible = false
					elif gmi.position.z < -0.44 and gmi.position.y > 0.24 and gmi.position.y < 0.72:
						gmi.visible = false
		var col_xs := [-1.58, 0.10, 1.58] if g_name == "WestGallery" else [-1.48, 0.02, 1.48]
		if col_tpl != null and dg_tpl != null:
			for gx_v in col_xs:
				for gz_v: float in [-0.47, 0.47]:
					_spawn_arch_clone(gal, col_tpl, arch_mats, Vector3(float(gx_v), 0.28, gz_v), Vector3(0.82, 1.38, 0.82))
					_spawn_arch_clone(gal, dg_tpl, arch_mats, Vector3(float(gx_v), 1.66, gz_v), Vector3(0.76, 0.78, 0.76))
		if mrk_tpl != null:
			var r_sc_x := 1.0 if g_name == "WestGallery" else 0.94
			_spawn_arch_clone(gal, mrk_tpl, arch_mats, Vector3(0.0, 0.0, -0.46), Vector3(r_sc_x, 1.0, 1.0))
		if lan_tpl != null and tas_tpl != null:
			var lpos_g := Vector3(-0.72, 1.40, 0.63) if g_name == "WestGallery" else Vector3(0.76, 1.40, 0.63)
			_mount_hex_palace_lantern(gal, lpos_g, lan_tpl, tas_tpl, arch_mats)

	# D) Upgrade GardenGate Columns & Dougong Brackets!
	var gwall_n := _world.get_node_or_null("GardenWall")
	var ggate := gwall_n.get_node_or_null("GardenGate") as Node3D if gwall_n != null else null
	if ggate != null and col_tpl != null and dg_tpl != null:
		for ggc in ggate.get_children():
			if ggc is MeshInstance3D and (ggc as MeshInstance3D).mesh is BoxMesh:
				var kbs := ((ggc as MeshInstance3D).mesh as BoxMesh).size
				if (absf(kbs.x - 0.24) < 0.03 and kbs.y > 1.4) or (absf(kbs.x - 0.32) < 0.03 and kbs.y < 0.20):
					(ggc as MeshInstance3D).visible = false
		for sx_g: float in [-0.94, 0.94]:
			_spawn_arch_clone(ggate, col_tpl, arch_mats, Vector3(sx_g, 0.30, 0.02), Vector3(1.04, 1.50, 1.04))
			_spawn_arch_clone(ggate, dg_tpl, arch_mats, Vector3(sx_g, 1.80, 0.02), Vector3(0.92, 0.92, 0.92))

	# E) Upgrade Central 松木栅 (PineGate) from 7 plain cubes -> Rope-Lashed Sharpened Pine Martial Palisade!
	if pal_tpl != null:
		_upgrade_pine_gates_recursive(_world, pal_tpl, arch_mats)

	arch_src.free()


func _spawn_arch_clone(parent_node: Node3D, tpl: MeshInstance3D, mat_map: Dictionary, pos: Vector3, sc: Vector3) -> MeshInstance3D:
	var clone := tpl.duplicate() as MeshInstance3D
	clone.name = "Blender_" + tpl.name
	clone.position = pos
	clone.scale = sc
	clone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if clone.mesh != null:
		for s_i in clone.mesh.get_surface_count():
			var orig_m := clone.mesh.surface_get_material(s_i)
			var m_nm: String = orig_m.resource_name if orig_m != null else ""
			if mat_map.has(m_nm):
				clone.set_surface_override_material(s_i, mat_map[m_nm] as Material)
	parent_node.add_child(clone)
	return clone


func _mount_hex_palace_lantern(parent_node: Node3D, pivot_pos: Vector3, lan_tpl: MeshInstance3D, tas_tpl: MeshInstance3D, mat_map: Dictionary) -> void:
	var pivot := Node3D.new()
	pivot.name = "BlenderHexPalaceLantern"
	pivot.position = pivot_pos
	parent_node.add_child(pivot)
	_spawn_arch_clone(pivot, lan_tpl, mat_map, Vector3.ZERO, Vector3.ONE)
	var tassel_pivot := Node3D.new()
	tassel_pivot.position = Vector3(0.0, -0.255, 0.0)
	pivot.add_child(tassel_pivot)
	_spawn_arch_clone(tassel_pivot, tas_tpl, mat_map, Vector3.ZERO, Vector3.ONE)
	_lantern_pendulums.append({
		"node": pivot,
		"tassel": tassel_pivot,
		"base_pos": pivot_pos,
		"phase": float(_lantern_pendulums.size()) * 1.65,
	})


func _upgrade_pine_gates_recursive(node: Node, pal_tpl: MeshInstance3D, mat_map: Dictionary) -> void:
	for child in node.get_children():
		if child.name == "PineGate" and child is Node3D:
			var pg := child as Node3D
			pg.visible = false
			var fig_p := pg.get_parent() as Node3D
			if fig_p != null and fig_p.get_node_or_null("Blender_Prop_MartialPalisade") == null:
				_spawn_arch_clone(fig_p, pal_tpl, mat_map, Vector3.ZERO, Vector3.ONE)
		elif not child.name.begins_with("Blender"):
			_upgrade_pine_gates_recursive(child, pal_tpl, mat_map)


func _swap_structure_clay_roofs(struct_node: Node, roofs_src: Node, tpl_name: String, mat_map: Dictionary) -> void:
	if struct_node == null:
		return
	var old_roof := struct_node.get_node_or_null("ClayRoof") as Node3D
	if old_roof == null:
		return
	_attach_roof_clone(struct_node, old_roof, roofs_src, tpl_name, mat_map, 1.0)


func _attach_roof_clone(parent_node: Node, old_roof: Node3D, roofs_src: Node, tpl_name: String, mat_map: Dictionary, scale_x: float) -> void:
	var tpl := roofs_src.get_node_or_null(tpl_name) as MeshInstance3D
	if tpl == null or tpl.mesh == null:
		return
	old_roof.visible = false
	var clone := tpl.duplicate() as MeshInstance3D
	clone.name = "Blender_" + tpl_name
	clone.transform = old_roof.transform
	clone.scale = Vector3(scale_x, 1.0, 1.0)
	clone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for s_idx in clone.mesh.get_surface_count():
		var orig_m := clone.mesh.surface_get_material(s_idx)
		var m_name: String = orig_m.resource_name if orig_m != null else ""
		if mat_map.has(m_name):
			clone.set_surface_override_material(s_idx, mat_map[m_name] as Material)
	parent_node.add_child(clone)


func _build_architectural_details() -> void:
	# Upgrades TrainingHall with recessed warm candlelit interior + half-ajar carved rosewood lattice doors!
	var wood_mat := ShaderMaterial.new()
	wood_mat.shader = _lacquer_wood_shader
	wood_mat.set_shader_parameter("wood_tint", Color("#451d16"))

	var gilt_mat := StandardMaterial3D.new()
	gilt_mat.albedo_color = Color("#d8a84c")
	gilt_mat.metallic = 0.80
	gilt_mat.roughness = 0.28

	_hall_interior_mat = StandardMaterial3D.new()
	_hall_interior_mat.albedo_color = Color("#362015")
	_hall_interior_mat.emission_enabled = true
	_hall_interior_mat.emission = Color("#ffb35c")
	_hall_interior_mat.emission_energy_multiplier = 0.65
	_hall_interior_mat.roughness = 0.90

	var hall := _world.get_node_or_null("TrainingHall") as Node3D
	if hall != null:
		var detail := Node3D.new()
		detail.name = "HallClassicalDetails"
		hall.add_child(detail)
		var glow_back := _add_box(detail, Vector3(1.26, 1.68, 0.04), _hall_interior_mat, Vector3(0.0, 1.15, -1.11))
		glow_back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box(detail, Vector3(1.52, 0.14, 0.18), wood_mat, Vector3(0.0, 0.36, -1.08))
		for side: float in [-1.0, 1.0]:
			var leaf := Node3D.new()
			leaf.position = Vector3(side * 0.68, 1.18, -1.08)
			leaf.rotation_degrees.y = side * -38.0
			detail.add_child(leaf)
			_add_box(leaf, Vector3(0.58, 1.62, 0.055), wood_mat, Vector3(-side * 0.29, 0.0, 0.0))
			_add_box(leaf, Vector3(0.46, 0.74, 0.065), _window_paper_mat, Vector3(-side * 0.29, 0.32, 0.0))
			_add_box(leaf, Vector3(0.07, 0.07, 0.075), gilt_mat, Vector3(-side * 0.48, -0.06, 0.02))

		_hall_interior_light = OmniLight3D.new()
		_hall_interior_light.light_color = Color("#ffa44f")
		_hall_interior_light.light_energy = 0.85
		_hall_interior_light.omni_range = 3.6
		_hall_interior_light.position = Vector3(0.0, 1.25, -0.82)
		detail.add_child(_hall_interior_light)


func _build_volumetric_sunbeams_and_motes() -> void:
	# 3D Slanted Volumetric Tyndall Sunbeam Curtains + Drifting Illuminated Dust Motes!
	_sunbeam_root = Node3D.new()
	_sunbeam_root.name = "CourtyardVolumetricSunbeams"
	_world.add_child(_sunbeam_root)

	_sunbeam_mat = ShaderMaterial.new()
	_sunbeam_mat.shader = _sunbeam_shader
	_sunbeam_mat.render_priority = 3

	var beam_configs := [
		{"pos": Vector3(-3.4, 2.45, -1.6), "w": 2.35, "h": 6.2},
		{"pos": Vector3(-1.1, 2.65, -0.4), "w": 2.80, "h": 6.6},
		{"pos": Vector3(1.6, 2.55, 0.6), "w": 2.55, "h": 6.4},
		{"pos": Vector3(-2.4, 2.25, 1.9), "w": 2.10, "h": 5.8},
		{"pos": Vector3(3.6, 2.40, -1.4), "w": 2.15, "h": 6.0},
	]
	for bcfg: Dictionary in beam_configs:
		var q := QuadMesh.new()
		q.size = Vector2(float(bcfg["w"]), float(bcfg["h"]))
		var b_inst := MeshInstance3D.new()
		b_inst.mesh = q
		b_inst.material_override = _sunbeam_mat
		b_inst.position = bcfg["pos"]
		b_inst.rotation_degrees = Vector3(0.0, 26.0, -34.0)
		b_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_sunbeam_root.add_child(b_inst)

	# 24 gently floating golden dust motes sparkling inside the sunlit courtyard air!
	var mote_mesh := QuadMesh.new()
	mote_mesh.size = Vector2(0.036, 0.036)
	var mote_mat := StandardMaterial3D.new()
	mote_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mote_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mote_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mote_mat.albedo_color = Color(1.0, 0.93, 0.72, 0.58)
	for mi_i in 24:
		var mn := MeshInstance3D.new()
		mn.mesh = mote_mesh
		mn.material_override = mote_mat
		mn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(mn)
		_dust_motes.append({
			"node": mn,
			"seed": float(mi_i) * 2.17 + 0.5,
			"base": Vector3(
				lerpf(-4.6, 4.8, fmod(float(mi_i) * 0.37, 1.0)),
				lerpf(0.35, 2.35, fmod(float(mi_i) * 0.61, 1.0)),
				lerpf(-2.9, 2.9, fmod(float(mi_i) * 0.29, 1.0))
			),
		})


func _build_upper_left_mountain_framing() -> void:
	var corner := Node3D.new()
	corner.name = "NorthWestMountainFraming"
	_world.add_child(corner)

	var wall_mat := ShaderMaterial.new()
	wall_mat.shader = _plaster_wall_shader
	var roof_mat := ShaderMaterial.new()
	roof_mat.shader = _glazed_roof_shader

	_add_box(corner, Vector3(3.2, 1.35, 0.32), wall_mat, Vector3(-7.1, 0.68, -4.35))
	var cap := _add_box(corner, Vector3(3.35, 0.16, 0.56), roof_mat, Vector3(-7.1, 1.42, -4.35))
	cap.rotation_degrees.x = 12.0

	# Rolling Animated 3D Sea of Clouds (蜀山翻涌云海) filling the NW precipice & far North valley!
	_cloud_sea_mat = ShaderMaterial.new()
	_cloud_sea_mat.shader = _cloud_sea_shader
	var cloud_q := QuadMesh.new()
	cloud_q.size = Vector2(7.6, 4.2)
	var cloud_layers := [
		{"pos": Vector3(-8.4, 0.45, -2.2), "rot": Vector3(-58.0, 32.0, 0.0)},
		{"pos": Vector3(-8.6, 0.85, 1.4), "rot": Vector3(-55.0, 38.0, 0.0)},
		{"pos": Vector3(-7.9, 1.25, -4.8), "rot": Vector3(-48.0, 26.0, 0.0)},
		{"pos": Vector3(-3.8, 0.75, -7.8), "rot": Vector3(-52.0, 12.0, 0.0)},
		{"pos": Vector3(2.2, 0.85, -8.0), "rot": Vector3(-52.0, -6.0, 0.0)},
		{"pos": Vector3(7.8, 0.55, -5.8), "rot": Vector3(-55.0, -24.0, 0.0)},
	]
	for cl_cfg: Dictionary in cloud_layers:
		var cp := _add_mesh(corner, cloud_q, _cloud_sea_mat, cl_cfg["pos"])
		cp.rotation_degrees = cl_cfg["rot"]
		cp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _spawn_incense_and_drifting_leaves(cell_to_world_fn: Callable, battle: RefCounted = null) -> void:
	var has_cauldron := true
	var cauldron_cell := Vector2i(2, 0)
	if battle != null and battle.get("obstacles") != null:
		var obs_arr: Array = battle.obstacles
		if obs_arr.is_empty():
			has_cauldron = false
		else:
			cauldron_cell = obs_arr[0]
	if has_cauldron and cell_to_world_fn.is_valid():
		var cauldron_base: Vector3 = cell_to_world_fn.call(cauldron_cell) + Vector3(-0.10, 1.08, -0.14)
		var puff_mesh := QuadMesh.new()
		puff_mesh.size = Vector2(0.32, 0.32)
		for i in 10:
			var mat := ShaderMaterial.new()
			mat.shader = _smoke_shader
			mat.set_shader_parameter("smoke_col", Color(0.90, 0.93, 0.96, 0.30))
			var inst := MeshInstance3D.new()
			inst.mesh = puff_mesh
			inst.material_override = mat
			inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_world.add_child(inst)
			_smoke_wisps.append({
				"node": inst,
				"mat": mat,
				"origin": cauldron_base,
				"phase": float(i) / 10.0,
			})
	_spawn_drifting_leaves_only()


func _spawn_drifting_leaves_only() -> void:

	var bamboo_leaf_q := QuadMesh.new()
	bamboo_leaf_q.size = Vector2(0.105, 0.032)
	var osmanthus_petal_q := QuadMesh.new()
	osmanthus_petal_q.size = Vector2(0.055, 0.048)
	var maple_leaf_q := QuadMesh.new()
	maple_leaf_q.size = Vector2(0.088, 0.076)
	var leaf_cols := [Color("#5d8c4b"), Color("#4b7840"), Color("#e2b448"), Color("#d4422a"), Color("#e6782e"), Color("#729c5c")]
	for i in 28:
		var lmat := StandardMaterial3D.new()
		lmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		lmat.albedo_color = leaf_cols[i % leaf_cols.size()]
		var linst := MeshInstance3D.new()
		if i % 6 == 3 or i % 6 == 4:
			linst.mesh = maple_leaf_q
		elif i % 6 == 2:
			linst.mesh = osmanthus_petal_q
		else:
			linst.mesh = bamboo_leaf_q
		linst.material_override = lmat
		linst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(linst)
		_falling_leaves.append({
			"node": linst,
			"phase": float(i) / 28.0,
			"seed": float(i) * 1.73 + 0.4,
		})


func _build_rain_curtain_and_scars_root() -> void:
	_scars_root = Node3D.new()
	_scars_root.name = "CourtyardBattleScars"
	_world.add_child(_scars_root)

	# 3D Slanted Mountain Rain Curtain (130 silver-blue streaks, hidden until 酉时夜雨 is selected!)
	var streak_mesh := QuadMesh.new()
	streak_mesh.size = Vector2(0.016, 0.72)
	var rain_mat := StandardMaterial3D.new()
	rain_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	rain_mat.albedo_color = Color(0.74, 0.86, 0.98, 0.36)

	_rain_multimesh = MultiMesh.new()
	_rain_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_rain_multimesh.mesh = streak_mesh
	_rain_multimesh.instance_count = 130
	_rain_drops.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 8808
	for i in 130:
		var rp := Vector3(rng.randf_range(-6.6, 6.4), rng.randf_range(0.2, 6.2), rng.randf_range(-4.6, 4.4))
		_rain_drops.append(rp)
		var b := Basis.from_euler(Vector3(0.0, 0.36, -0.18))
		_rain_multimesh.set_instance_transform(i, Transform3D(b, rp))

	_rain_multimesh_inst = MultiMeshInstance3D.new()
	_rain_multimesh_inst.name = "NightRainCurtain"
	_rain_multimesh_inst.multimesh = _rain_multimesh
	_rain_multimesh_inst.material_override = rain_mat
	_rain_multimesh_inst.visible = false
	_rain_multimesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(_rain_multimesh_inst)

	# Night-Rain Eave Drip-Tile Water Beads & Ground Splash Rings (屋檐尖滴水珠帘与落石涟漪)!
	var drip_root := Node3D.new()
	drip_root.name = "EaveRainDripAndSplashes"
	_world.add_child(drip_root)
	var bead_mesh := QuadMesh.new()
	bead_mesh.size = Vector2(0.022, 0.16)
	var bead_mat := StandardMaterial3D.new()
	bead_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bead_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bead_mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	bead_mat.albedo_color = Color(0.82, 0.92, 1.0, 0.72)

	var splash_mesh := PlaneMesh.new()
	splash_mesh.size = Vector2(0.38, 0.38)

	_eave_drips.clear()
	var eave_spots: Array[Vector3] = [
		Vector3(-5.55, 2.22, -3.32), Vector3(-4.55, 2.22, -3.32), Vector3(-3.55, 2.22, -3.32),
		Vector3(-2.66, 2.22, -3.32), Vector3(-1.75, 2.22, -3.32), Vector3(-0.75, 2.22, -3.32),
		Vector3(0.25, 2.22, -3.32),
		Vector3(-4.68, 1.84, -3.15), Vector3(-4.68, 1.84, -2.05), Vector3(-4.68, 1.84, -0.95),
		Vector3(-4.68, 1.84, 0.25), Vector3(-4.68, 1.84, 1.35), Vector3(-4.68, 1.84, 2.45),
		Vector3(3.65, 1.96, -3.92),
	]
	for di in eave_spots.size():
		var ep: Vector3 = eave_spots[di]
		var bead_n := _add_mesh(drip_root, bead_mesh, bead_mat, ep)
		bead_n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bead_n.visible = false
		var rmat := ShaderMaterial.new()
		rmat.shader = _splash_ring_shader
		var ring_n := _add_mesh(drip_root, splash_mesh, rmat, Vector3(ep.x, 0.016, ep.z))
		ring_n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring_n.visible = false
		_eave_drips.append({
			"bead": bead_n,
			"ring": ring_n,
			"ring_mat": rmat,
			"eave_pos": ep,
			"phase": float(di) * 0.29 + 0.13,
			"rate": 1.15 + float(di % 4) * 0.18,
		})

	# 10 Bioluminescent Veranda & Garden Fireflies (夜雨廊下流萤, glowing warm emerald-gold in 酉时·夜雨)!
	var ff_root := Node3D.new()
	ff_root.name = "NightVerandaFireflies"
	_world.add_child(ff_root)
	var ff_mesh := QuadMesh.new()
	ff_mesh.size = Vector2(0.068, 0.068)
	_fireflies.clear()
	var ff_homes: Array[Vector3] = [
		Vector3(-4.85, 0.85, -2.4), Vector3(-4.75, 1.05, -0.8), Vector3(-4.82, 0.90, 1.2),
		Vector3(-4.65, 0.78, 2.6), Vector3(-3.95, 0.65, 3.35), Vector3(-2.95, 0.72, 3.45),
		Vector3(2.45, 0.68, 3.42), Vector3(3.55, 0.75, 3.38), Vector3(5.35, 0.88, -1.8),
		Vector3(4.15, 0.95, -3.75),
	]
	for fi in ff_homes.size():
		var fmat := StandardMaterial3D.new()
		fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		fmat.albedo_color = Color(0.84, 1.0, 0.46, 0.85)
		var fn := _add_mesh(ff_root, ff_mesh, fmat, ff_homes[fi])
		fn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fn.visible = false
		_fireflies.append({
			"node": fn,
			"mat": fmat,
			"home": ff_homes[fi],
			"seed": float(fi) * 2.31 + 0.7,
		})


func get_wind_time() -> float:
	return _time


func get_wind_gust() -> float:
	return _wind_gust


func current_weather_preset() -> String:
	return _weather_preset


func is_night_rain() -> bool:
	return _weather_preset == "night_rain"


func cycle_weather_preset() -> Dictionary:
	var order := ["morning_clear", "sunset_glow", "night_rain"]
	var cur_i := order.find(_weather_preset)
	var next_id: String = order[(cur_i + 1) % order.size()]
	return set_weather_preset(next_id)


func set_weather_preset(preset_id: String) -> Dictionary:
	_weather_preset = preset_id
	var wet := 0.0
	var label := "辰时·晨光"
	var env_tint := Color(1.02, 0.99, 0.95, 1.0)
	var rim_col := Color(1.0, 0.90, 0.66, 0.30)
	var shadow_alpha := 0.38
	var lantern_energy := 0.92
	var lantern_gi_str := 0.68
	var sun_rot := Vector3(-36.0, -125.0, 0.0)
	var sun_col := Color("#ffebd0")
	var sun_e := 1.34
	var amb_col := Color("#6f86a3")
	var amb_e := 0.36
	var sun_warm_vec := Vector3(1.12, 1.03, 0.89)
	var sky_cool_vec := Vector3(0.45, 0.56, 0.72)
	var beam_col := Color(1.0, 0.91, 0.68, 0.105)
	var beam_tilt_z := -34.0

	match preset_id:
		"sunset_glow":
			label = "申时·残阳"
			sun_rot = Vector3(-24.0, -116.0, 0.0)
			sun_col = Color("#ffb56e")
			sun_e = 1.42
			amb_col = Color("#766d8f")
			amb_e = 0.39
			env_tint = Color(1.05, 0.94, 0.86, 1.0)
			rim_col = Color(1.0, 0.68, 0.32, 0.58)
			shadow_alpha = 0.44
			lantern_energy = 1.38
			lantern_gi_str = 0.95
			sun_warm_vec = Vector3(1.16, 0.96, 0.78)
			sky_cool_vec = Vector3(0.46, 0.44, 0.66)
			beam_col = Color(1.0, 0.68, 0.34, 0.135)
			beam_tilt_z = -46.0
		"night_rain":
			label = "酉时·夜雨"
			wet = 1.0
			sun_rot = Vector3(-46.0, -134.0, 0.0)
			sun_col = Color("#b8d0f2")
			sun_e = 0.88
			amb_col = Color("#647896")
			amb_e = 0.66
			env_tint = Color(0.95, 0.97, 1.04, 1.0)
			rim_col = Color(0.74, 0.90, 1.0, 0.52)
			shadow_alpha = 0.18
			lantern_energy = 1.56
			lantern_gi_str = 1.32
			sun_warm_vec = Vector3(0.84, 0.92, 1.08)
			sky_cool_vec = Vector3(0.46, 0.56, 0.72)
			beam_col = Color(0.62, 0.80, 1.0, 0.05)
			beam_tilt_z = -26.0

	_base_sun_energy = sun_e
	if _sun != null:
		_sun.rotation_degrees = sun_rot
		_sun.light_color = sun_col
		_sun.light_energy = sun_e
	if _env != null:
		_env.ambient_light_color = amb_col
		_env.ambient_light_energy = amb_e
		_env.tonemap_exposure = 1.08 if wet > 0.5 else 1.06

	# Compute exact 3D sun ground-projection vector so ALL architectural shadows, canopy gobos, & 2D standee shadows match!
	var s_basis := Basis.from_euler( Vector3(deg_to_rad(sun_rot.x), deg_to_rad(sun_rot.y), deg_to_rad(sun_rot.z)) )
	var ray_dir: Vector3 = (-s_basis.z).normalized()
	var denom_y: float = maxf(0.28, -ray_dir.y)
	var sun_shift_2d := Vector2(ray_dir.x / denom_y, ray_dir.z / denom_y)
	# Project 3D ground vector into StandeeCardRoot local XZ plane for StandeeSunShadow!
	var standee_shadow_dir := sun_shift_2d * 0.72

	for sm: ShaderMaterial in _stone_materials:
		sm.set_shader_parameter("wetness", wet)
		sm.set_shader_parameter("sun_shift", sun_shift_2d)
		sm.set_shader_parameter("sun_warm", sun_warm_vec)
		sm.set_shader_parameter("sky_cool", sky_cool_vec)
		sm.set_shader_parameter("lantern_strength", lantern_gi_str)
	if _mortar_bed_mat != null:
		_mortar_bed_mat.set_shader_parameter("wetness", wet)
		_mortar_bed_mat.set_shader_parameter("sun_shift", sun_shift_2d)
		_mortar_bed_mat.set_shader_parameter("sun_warm", sun_warm_vec)
		_mortar_bed_mat.set_shader_parameter("sky_cool", sky_cool_vec)
	for rw: ShaderMaterial in _roof_and_wall_materials:
		rw.set_shader_parameter("wetness", wet)
	for fm: ShaderMaterial in _foliage_materials:
		fm.set_shader_parameter("sun_warm", sun_warm_vec)
	for gl: OmniLight3D in _eaves_lights:
		if is_instance_valid(gl):
			gl.light_energy = lantern_energy
			gl.omni_range = 5.6 if wet > 0.5 else 4.2
	if _hall_interior_light != null:
		_hall_interior_light.light_energy = 1.85 if wet > 0.5 else (1.25 if preset_id == "sunset_glow" else 0.85)
	if _hall_interior_mat != null:
		_hall_interior_mat.emission_energy_multiplier = 1.35 if wet > 0.5 else (0.95 if preset_id == "sunset_glow" else 0.65)
	if _window_paper_mat != null:
		_window_paper_mat.emission_energy_multiplier = 1.15 if wet > 0.5 else (0.72 if preset_id == "sunset_glow" else 0.42)
	if _lantern_silk_mat != null:
		_lantern_silk_mat.set_shader_parameter("glow_power", 1.85 if wet > 0.5 else (1.30 if preset_id == "sunset_glow" else 0.95))
	if _sunbeam_mat != null:
		_sunbeam_mat.set_shader_parameter("beam_color", beam_col)
	if _sunbeam_root != null:
		for bc in _sunbeam_root.get_children():
			if bc is Node3D:
				(bc as Node3D).rotation_degrees = Vector3(0.0, 26.0, beam_tilt_z)
	if _rain_multimesh_inst != null:
		_rain_multimesh_inst.visible = (wet > 0.5)
	for lf: Dictionary in _falling_leaves:
		var lnode := lf["node"] as MeshInstance3D
		if is_instance_valid(lnode):
			lnode.visible = (wet < 0.5)
	for dm: Dictionary in _dust_motes:
		var dmn := dm["node"] as MeshInstance3D
		if is_instance_valid(dmn):
			dmn.visible = (wet < 0.5)
	for bf: Dictionary in _butterflies:
		var bfn := bf["node"] as Node3D
		if is_instance_valid(bfn):
			bfn.visible = (wet < 0.5)
	for cr: Dictionary in _soaring_cranes:
		var crn := cr["node"] as Node3D
		if is_instance_valid(crn):
			crn.visible = (wet < 0.5)
	for ed: Dictionary in _eave_drips:
		var e_bead := ed["bead"] as Node3D
		var e_ring := ed["ring"] as Node3D
		if is_instance_valid(e_bead):
			e_bead.visible = (wet > 0.5)
		if is_instance_valid(e_ring):
			e_ring.visible = (wet > 0.5)
	for ff: Dictionary in _fireflies:
		var ffn := ff["node"] as Node3D
		if is_instance_valid(ffn):
			ffn.visible = (wet > 0.5)

	var v_tint := Color(0.96, 1.0, 1.02, 0.90)
	var c_tint := Color(0.92, 0.96, 0.98, 0.64)
	if preset_id == "sunset_glow":
		v_tint = Color(1.14, 0.88, 0.74, 0.90)
		c_tint = Color(1.0, 0.86, 0.72, 0.66)
	elif preset_id == "night_rain":
		v_tint = Color(0.50, 0.64, 0.88, 0.72)
		c_tint = Color(0.46, 0.58, 0.78, 0.54)
	for vm: ShaderMaterial in _vista_materials:
		vm.set_shader_parameter("vista_tint", v_tint)
	if _cloud_sea_mat != null:
		_cloud_sea_mat.set_shader_parameter("cloud_tint", c_tint)

	return {
		"preset": preset_id,
		"label": label,
		"env_tint": env_tint,
		"rim_col": rim_col,
		"wet_sheen": wet,
		"sun_shadow_vec": standee_shadow_dir,
		"sun_shadow_alpha": shadow_alpha,
		"sun_energy": sun_e,
		"amb_energy": amb_e,
		"amb_color": amb_col,
	}


## Spawns persistent physical combat scars onto the bluestone courtyard (capped at 16 FIFO)!
func spawn_battle_scar(world_pos: Vector3, scar_type: String) -> void:
	if _scars_root == null:
		return
	while _battle_scars.size() >= 16:
		var oldest := _battle_scars.pop_front() as Node3D
		if is_instance_valid(oldest):
			oldest.queue_free()

	var scar := Node3D.new()
	scar.position = Vector3(world_pos.x, 0.014, world_pos.z)
	_scars_root.add_child(scar)
	_battle_scars.append(scar)

	if scar_type == "sword":
		# Plant residual longswords along the outer hex mortar rim (never impaling through standing fighters' shins!)
		var ang_s := float(_battle_scars.size()) * 2.15
		scar.position = Vector3(world_pos.x + cos(ang_s) * 0.48, 0.014, world_pos.z + sin(ang_s) * 0.42)
		var steel := StandardMaterial3D.new()
		steel.albedo_color = Color("#d8e4ec")
		steel.metallic = 0.86
		steel.roughness = 0.20
		var guard_mat := StandardMaterial3D.new()
		guard_mat.albedo_color = Color("#d4a448")
		guard_mat.metallic = 0.78
		var tassel := StandardMaterial3D.new()
		tassel.albedo_color = Color("#c42e28")
		var blade_b := BoxMesh.new()
		blade_b.size = Vector3(0.042, 0.62, 0.012)
		for s_i in 2:
			var holder := Node3D.new()
			holder.position = Vector3(-0.14 + float(s_i) * 0.28, 0.0, -0.08 + float(s_i) * 0.16)
			holder.rotation_degrees = Vector3(16.0 - float(s_i) * 9.0, float(s_i) * 48.0 - 20.0, -22.0 + float(s_i) * 14.0)
			scar.add_child(holder)
			_add_mesh(holder, blade_b, steel, Vector3(0, 0.26, 0))
			_add_box(holder, Vector3(0.16, 0.025, 0.038), guard_mat, Vector3(0, 0.52, 0))
			_add_box(holder, Vector3(0.028, 0.14, 0.028), guard_mat, Vector3(0, 0.60, 0))
			_add_box(holder, Vector3(0.035, 0.10, 0.035), tassel, Vector3(0.03, 0.65, 0))
		return

	# Ground decal + 3D stone rubble / ice shards!
	var decal_q := PlaneMesh.new()
	decal_q.size = Vector2(1.18, 1.18) if scar_type != "frost" else Vector2(1.36, 1.36)
	var dmat := ShaderMaterial.new()
	dmat.shader = _scar_decal_shader
	var mode_i := 0
	if scar_type == "frost":
		mode_i = 1
	elif scar_type == "scorch":
		mode_i = 2
	dmat.set_shader_parameter("scar_mode", mode_i)
	var d_inst := _add_mesh(scar, decal_q, dmat, Vector3.ZERO)
	d_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	d_inst.rotation.y = fmod(absf(world_pos.x * 3.7 + world_pos.z * 5.1), TAU)

	if scar_type == "crater":
		var granite := ShaderMaterial.new()
		granite.shader = _carved_granite_shader
		var chunk_m := SphereMesh.new()
		chunk_m.radial_segments = 5
		chunk_m.rings = 3
		chunk_m.radius = 0.065
		chunk_m.height = 0.085
		for ci in 5:
			var ang := TAU * float(ci) / 5.0 + 0.4
			var rk := _add_mesh(scar, chunk_m, granite, Vector3(cos(ang) * 0.36, 0.03, sin(ang) * 0.36))
			rk.scale = Vector3(1.2, 0.65, 0.9)
			rk.rotation = Vector3(0.3 * float(ci), ang, 0.2)
	elif scar_type == "frost":
		var ice_mat := StandardMaterial3D.new()
		ice_mat.albedo_color = Color(0.68, 0.95, 1.0, 0.82)
		ice_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ice_mat.emission_enabled = true
		ice_mat.emission = Color("#6beeff")
		ice_mat.emission_energy_multiplier = 0.45
		ice_mat.roughness = 0.12
		var prism := PrismMesh.new()
		prism.size = Vector3(0.09, 0.24, 0.09)
		for ii in 4:
			var ang2 := TAU * float(ii) / 4.0 + 0.6
			var ic := _add_mesh(scar, prism, ice_mat, Vector3(cos(ang2) * 0.38, 0.09, sin(ang2) * 0.38))
			ic.rotation_degrees = Vector3(18.0, rad_to_deg(ang2), -20.0)


func clear_battle_scars() -> void:
	for s: Node3D in _battle_scars:
		if is_instance_valid(s):
			s.queue_free()
	_battle_scars.clear()


## Physical Qi-Gust wave: bends incense smoke, whips up osmanthus/bamboo leaves, rattles weapon rack,
## and shatters the east-corner wooden crates & wine jars on heavy shockwaves!
func trigger_qi_gust(origin: Vector3, radius: float, strength: float, dir: Vector3, can_shatter_crates := false) -> void:
	var flat_dir := Vector3(dir.x, 0.0, dir.z)
	if flat_dir.length_squared() < 0.001:
		flat_dir = Vector3.RIGHT
	flat_dir = flat_dir.normalized()

	# 1. Blow incense smoke sideways + propagate 3D Qi-Wind Shockwave through all trees, bamboo, grass & flowers!
	_smoke_gust_vel += flat_dir * clampf(strength * 0.85, 0.25, 1.6)
	_qi_gust_origin = origin
	_qi_gust_push = flat_dir * clampf(strength * 1.25, 0.55, 1.75)

	# 2. Rattle Rosewood Weapon Rack if within shockwave!
	if _weapon_rack_root != null and origin.distance_to(_weapon_rack_root.global_position) < radius + 1.8:
		_weapon_rack_shake = maxf(_weapon_rack_shake, clampf(strength * 0.65, 0.3, 1.0))

	# 3. Whip up swirling Golden-Osmanthus petals & emerald bamboo leaves!
	var leaf_mesh := QuadMesh.new()
	leaf_mesh.size = Vector2(0.08, 0.045)
	var cols := [Color("#e2b448"), Color("#cc8c32"), Color("#568248"), Color("#729c5c")]
	var burst_count := clampi(int(round(strength * 8.0)), 5, 12)
	for i in burst_count:
		var lmat := StandardMaterial3D.new()
		lmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		lmat.albedo_color = cols[i % cols.size()]
		var linst := MeshInstance3D.new()
		linst.mesh = leaf_mesh
		linst.material_override = lmat
		linst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ang := TAU * float(i) / float(burst_count) + _time
		var spawn_p := origin + Vector3(cos(ang) * 0.45, 0.14 + float(i % 3) * 0.12, sin(ang) * 0.45)
		linst.position = spawn_p
		_world.add_child(linst)
		var vel := flat_dir * (1.8 + float(i % 4) * 0.45) + Vector3(cos(ang) * 1.1, 1.6 + float(i % 3) * 0.55, sin(ang) * 1.1)
		_gust_leaves.append({"node": linst, "vel": vel, "ttl": 1.15})

	# 4. If in Night Rain, shake a radial ring of silver rain-mist droplets off the weapon!
	if is_night_rain():
		spawn_rain_slash_spray(origin + Vector3(0, 0.78, 0), Color(0.76, 0.90, 1.0))

	# 5. Shatter East-Corner Crates & Wine Jars on heavy shockwaves!
	if can_shatter_crates and not _crates_shattered and _corner_crates_root != null:
		shatter_corner_crates()


func spawn_rain_slash_spray(center: Vector3, tint: Color) -> void:
	var drop_m := QuadMesh.new()
	drop_m.size = Vector2(0.055, 0.055)
	for i in 10:
		var dmat := StandardMaterial3D.new()
		dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		dmat.albedo_color = Color(tint.r, tint.g, tint.b, 0.72)
		var dinst := MeshInstance3D.new()
		dinst.mesh = drop_m
		dinst.material_override = dmat
		dinst.position = center
		dinst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_world.add_child(dinst)
		var ang := TAU * float(i) / 10.0
		var v := Vector3(cos(ang) * 2.6, 1.1 + float(i % 2) * 0.6, sin(ang) * 2.6)
		_gust_leaves.append({"node": dinst, "vel": v, "ttl": 0.48})


func shatter_corner_crates() -> void:
	if _crates_shattered or _corner_crates_root == null:
		return
	_crates_shattered = true
	_corner_crates_root.visible = false
	var cpos := _corner_crates_root.global_position

	var plank_mat := ShaderMaterial.new()
	plank_mat.shader = _lacquer_wood_shader
	plank_mat.set_shader_parameter("wood_tint", Color("#755136"))
	var shard_mat := StandardMaterial3D.new()
	shard_mat.albedo_color = Color("#b52d22")

	for i in 10:
		var is_jar := (i >= 7)
		var mesh_p := BoxMesh.new()
		mesh_p.size = Vector3(0.14, 0.04, 0.12) if is_jar else Vector3(0.42, 0.045, 0.11)
		var pnode := _add_mesh(_world, mesh_p, shard_mat if is_jar else plank_mat, cpos + Vector3(0, 0.28, 0))
		var ang := TAU * float(i) / 10.0 + 0.3
		var vel := Vector3(cos(ang) * (1.2 + float(i % 3) * 0.35), 2.2 + float(i % 4) * 0.4, sin(ang) * (1.2 + float(i % 3) * 0.35))
		_crate_debris.append({"node": pnode, "vel": vel, "settled": false})


func restore_corner_crates() -> void:
	_crates_shattered = false
	if _corner_crates_root != null:
		_corner_crates_root.visible = true
	for d: Dictionary in _crate_debris:
		var n := d["node"] as Node3D
		if is_instance_valid(n):
			n.queue_free()
	_crate_debris.clear()


func _process(delta: float) -> void:
	_time += delta
	_smoke_gust_vel = _smoke_gust_vel.lerp(Vector3.ZERO, clampf(delta * 2.8, 0.0, 1.0))
	_qi_gust_push = _qi_gust_push.lerp(Vector3.ZERO, clampf(delta * 2.5, 0.0, 1.0))

	# Natural Mountain Breeze + Periodic Rolling Gust Wave (山风阵浪, ~6s cycle + Qi shockwave boost!)
	var raw_swell := 0.5 + 0.5 * sin(_time * 0.54) * cos(_time * 0.23 + 0.8)
	var rain_boost := 0.22 if is_night_rain() else 0.0
	_wind_gust = clampf(lerpf(0.28, 1.0, pow(clampf(raw_swell, 0.0, 1.0), 1.35)) + rain_boost + _qi_gust_push.length() * 0.25, 0.25, 1.28)

	# Pendulum-swinging Red Silk Palace Lanterns + warm flickering light pools!
	var l_sway_x := sin(_time * 1.95) * (0.09 + 0.14 * _wind_gust) + _smoke_gust_vel.x * 0.18
	var l_sway_z := cos(_time * 1.55 + 0.6) * (0.07 + 0.11 * _wind_gust) + _smoke_gust_vel.z * 0.18
	var lantern_sway_2d := Vector2(l_sway_x, l_sway_z)

	for lp: Dictionary in _lantern_pendulums:
		var lnode := lp["node"] as Node3D
		if not is_instance_valid(lnode):
			continue
		var ph_l := float(lp["phase"])
		var bpos: Vector3 = lp["base_pos"]
		var swing_a := sin(_time * 2.05 + ph_l) * (4.5 + 7.5 * _wind_gust) + _smoke_gust_vel.length() * 8.0 * sin(_time * 6.0 + ph_l)
		var swing_b := cos(_time * 1.65 + ph_l * 0.7) * (3.2 + 5.2 * _wind_gust)
		lnode.rotation_degrees = Vector3(swing_b, 0.0, swing_a)
		lnode.position = bpos + Vector3(sin(deg_to_rad(swing_a)) * 0.05, 0.0, -sin(deg_to_rad(swing_b)) * 0.05)
		var tnode := lp.get("tassel") as Node3D
		if is_instance_valid(tnode):
			var lag_a := sin(_time * 2.05 + ph_l - 0.55) * (8.5 + 14.0 * _wind_gust) + sin(_time * 5.2 + ph_l) * 3.5 * _wind_gust
			var lag_b := cos(_time * 1.65 + ph_l * 0.7 - 0.55) * (6.0 + 10.0 * _wind_gust)
			tnode.rotation_degrees = Vector3(lag_b, 0.0, lag_a)

	var base_l_e := 1.46 if is_night_rain() else (1.38 if _weather_preset == "sunset_glow" else 0.92)
	var candle_breath := 0.93 + 0.07 * sin(_time * 6.4) * cos(_time * 4.1 + 0.7)
	for li in _eaves_lights.size():
		var gl := _eaves_lights[li]
		if is_instance_valid(gl) and li < _eaves_light_bases.size():
			gl.position = _eaves_light_bases[li] + Vector3(l_sway_x * 0.85, 0.0, l_sway_z * 0.85)
			gl.light_energy = base_l_e * candle_breath

	# Subtle passing mountain cloud-light & canopy breath modulating directional sunlight & Tyndall rays!
	if _sun != null:
		var cloud_breath := 1.0 + 0.085 * sin(_time * 0.42) * cos(_time * 0.19 + 0.4)
		_sun.light_energy = _base_sun_energy * cloud_breath
	if _sunbeam_root != null:
		var base_tilt := -26.0 if is_night_rain() else (-46.0 if _weather_preset == "sunset_glow" else -34.0)
		var ray_rock := sin(_time * 1.48) * (1.1 + 1.4 * _wind_gust)
		var idx_b := 0
		for bc in _sunbeam_root.get_children():
			if bc is Node3D:
				(bc as Node3D).rotation_degrees = Vector3(0.0, 26.0 + cos(_time * 1.1 + float(idx_b)) * 1.2, base_tilt + ray_rock)
				idx_b += 1

	for sm: ShaderMaterial in _stone_materials:
		sm.set_shader_parameter("wind_time", _time)
		sm.set_shader_parameter("wind_gust", _wind_gust)
		sm.set_shader_parameter("lantern_sway", lantern_sway_2d)
	for rw: ShaderMaterial in _roof_and_wall_materials:
		rw.set_shader_parameter("wind_time", _time)
		rw.set_shader_parameter("wind_gust", _wind_gust)
	for fm: ShaderMaterial in _foliage_materials:
		fm.set_shader_parameter("wind_time", _time)
		fm.set_shader_parameter("wind_gust", _wind_gust)
		fm.set_shader_parameter("qi_origin", _qi_gust_origin)
		fm.set_shader_parameter("qi_push", _qi_gust_push)
	if _sunbeam_mat != null:
		_sunbeam_mat.set_shader_parameter("wind_time", _time)
		_sunbeam_mat.set_shader_parameter("wind_gust", _wind_gust)

	# Illuminated golden dust motes drifting lazily (and surging sideways in mountain gusts)!
	for dm: Dictionary in _dust_motes:
		var mnode := dm["node"] as MeshInstance3D
		if not is_instance_valid(mnode) or not mnode.visible:
			continue
		var sd_m: float = float(dm["seed"])
		var bp: Vector3 = dm["base"]
		mnode.position = bp + Vector3(
			sin(_time * 0.52 + sd_m) * (0.28 + 0.25 * _wind_gust) + _smoke_gust_vel.x * 0.45,
			sin(_time * 0.65 + sd_m * 1.3) * 0.20,
			cos(_time * 0.46 + sd_m * 0.9) * (0.24 + 0.20 * _wind_gust) + _smoke_gust_vel.z * 0.45
		)

	if _weapon_rack_shake > 0.0 and _weapon_rack_root != null:
		_weapon_rack_shake = maxf(0.0, _weapon_rack_shake - delta * 2.6)
		_weapon_rack_root.rotation_degrees.y = _weapon_rack_base_rot + sin(_time * 42.0) * 5.5 * _weapon_rack_shake
		_weapon_rack_root.rotation_degrees.z = sin(_time * 36.0) * 2.8 * _weapon_rack_shake

	# Curling incense smoke rising gently (and bending dynamically with mountain gusts & sword-qi!)
	for wisp: Dictionary in _smoke_wisps:
		var node := wisp["node"] as MeshInstance3D
		var mat := wisp["mat"] as ShaderMaterial
		if not is_instance_valid(node):
			continue
		var t := fmod(_time * 0.26 + float(wisp["phase"]), 1.0)
		var orig: Vector3 = wisp["origin"]
		var wind_lean := (0.14 + 0.34 * _wind_gust) * t
		var sway_x := wind_lean * 0.82 + sin(t * 5.6 + _time * 1.05) * 0.16 * t + _smoke_gust_vel.x * t * 1.15
		var sway_z := wind_lean * 0.55 + cos(t * 4.2 + _time * 0.85) * 0.11 * t + _smoke_gust_vel.z * t * 1.15
		node.position = orig + Vector3(sway_x, t * 1.85, sway_z)
		node.rotation_degrees = Vector3(-32.0, 22.0, t * 95.0)
		var sc := 0.48 + t * 1.75 + _smoke_gust_vel.length() * 0.35 * t
		node.scale = Vector3(sc, sc, sc)
		var gust_fade := clampf(1.0 - _smoke_gust_vel.length() * 0.35, 0.35, 1.0)
		var alpha := sin(t * PI) * 0.32 * gust_fade
		mat.set_shader_parameter("smoke_col", Color(0.90, 0.94, 0.96, alpha))

	# Wind-surfing bamboo leaves & golden osmanthus petals drifting NW -> SE across the Pine Courtyard!
	for lf: Dictionary in _falling_leaves:
		var lnode := lf["node"] as MeshInstance3D
		if not is_instance_valid(lnode) or not lnode.visible:
			continue
		var sd := float(lf["seed"])
		var t := fmod(_time * (0.13 + 0.04 * _wind_gust) + float(lf["phase"]), 1.0)
		var drift := t * (1.8 + 1.6 * _wind_gust)
		var x := fposmod(sd * 2.9 + drift * 0.84 + sin(_time * 1.85 + sd) * (0.35 + 0.30 * _wind_gust) + _smoke_gust_vel.x * 0.5 + 5.8, 11.6) - 5.8
		var z := fposmod(sd * 2.1 + drift * 0.56 + cos(_time * 1.45 + sd) * 0.28 + _smoke_gust_vel.z * 0.5 + 3.8, 7.6) - 3.8
		var eddy_lift := sin(_time * 2.6 + sd * 1.7) * 0.18 * _wind_gust
		var y := maxf(0.06, lerpf(3.45, 0.08, t) + eddy_lift)
		lnode.position = Vector3(x, y, z)
		lnode.rotation = Vector3(_time * 2.8 + sd, _time * 2.1, sin(_time * 3.4 + sd) * 0.95)

	# Swirling Qi-gust petals & rain-mist droplets!
	if not _gust_leaves.is_empty():
		var keep_leaves: Array[Dictionary] = []
		for gl: Dictionary in _gust_leaves:
			var gnode := gl["node"] as Node3D
			var ttl := float(gl["ttl"]) - delta
			if not is_instance_valid(gnode) or ttl <= 0.0:
				if is_instance_valid(gnode):
					gnode.queue_free()
				continue
			var gvel: Vector3 = gl["vel"]
			gvel.y -= 3.8 * delta
			gnode.position += gvel * delta
			if gnode.position.y < 0.03:
				gnode.position.y = 0.03
				gvel *= 0.4
			gnode.rotation += Vector3(6.0, 4.5, 5.2) * delta
			gl["vel"] = gvel
			gl["ttl"] = ttl
			keep_leaves.append(gl)
		_gust_leaves = keep_leaves

	# Shattered wooden crate planks tumbling & settling onto the bluestone floor!
	for deb: Dictionary in _crate_debris:
		if bool(deb["settled"]):
			continue
		var dnode := deb["node"] as Node3D
		if not is_instance_valid(dnode):
			continue
		var dvel: Vector3 = deb["vel"]
		dvel.y -= 9.2 * delta
		dnode.position += dvel * delta
		dnode.rotation += Vector3(dvel.z * 2.5, dvel.x * 1.8, -dvel.x * 2.2) * delta
		if dnode.position.y <= 0.032:
			dnode.position.y = 0.032
			if absf(dvel.y) < 0.65:
				dnode.rotation.x = 0.0
				dnode.rotation.z = 0.0
				deb["settled"] = true
			else:
				dvel.y = -dvel.y * 0.34
				dvel.x *= 0.55
				dvel.z *= 0.55
		deb["vel"] = dvel

	# 3D Night-Rain Curtain animation!
	if _rain_multimesh_inst != null and _rain_multimesh_inst.visible:
		var rain_basis := Basis.from_euler(Vector3(0.0, 0.36, -0.18))
		for ri in _rain_drops.size():
			var rp := _rain_drops[ri]
			rp.y -= 11.5 * delta
			rp.x -= 2.1 * delta
			if rp.y < 0.05:
				rp.y += 6.0
				rp.x = fposmod(rp.x + 6.6, 13.0) - 6.6
			_rain_drops[ri] = rp
			_rain_multimesh.set_instance_transform(ri, Transform3D(rain_basis, rp))

	# Distant Shu Mountain Vista & Billowing Sea of Clouds animation!
	for vm: ShaderMaterial in _vista_materials:
		vm.set_shader_parameter("wind_time", _time)
	if _cloud_sea_mat != null:
		_cloud_sea_mat.set_shader_parameter("wind_time", _time)

	# Soaring White Mountain Cranes gliding across the NW & North cloud sea!
	for cr: Dictionary in _soaring_cranes:
		var cnode := cr["node"] as Node3D
		if not is_instance_valid(cnode) or not cnode.visible:
			continue
		var c_ph := float(cr["phase"])
		var c_anc: Vector3 = cr["anchor"]
		var c_sc := float(cr["scale"])
		var ang_c := _time * 0.24 + c_ph
		var dx_c := cos(ang_c) * 1.45
		var dz_c := sin(ang_c * 2.0) * 0.55
		var vx_c := -sin(ang_c) * 1.45
		var vz_c := cos(ang_c * 2.0) * 1.10
		cnode.position = c_anc + Vector3(dx_c, sin(_time * 0.72 + c_ph) * 0.18, dz_c)
		cnode.rotation.y = atan2(-vx_c, -vz_c)
		cnode.rotation.z = clampf(-vx_c * 0.14, -0.26, 0.26)
		var wing_beat := 1.0 + 0.10 * sin(_time * 2.8 + c_ph)
		cnode.scale = Vector3(c_sc * wing_beat, c_sc, c_sc)

	# 3D Hinged Swallowtail Butterflies flapping & hovering around the Golden-Osmanthus flowerbeds!
	for bf: Dictionary in _butterflies:
		var bholder := bf["node"] as Node3D
		var wl_n := bf["wing_l"] as Node3D
		var wr_n := bf["wing_r"] as Node3D
		if not is_instance_valid(bholder) or not bholder.visible:
			continue
		var bph := float(bf["phase"])
		var bhome: Vector3 = bf["home"]
		var t_b := _time * 0.88 + bph
		var ox_b := sin(t_b) * 0.48 + cos(t_b * 1.7) * 0.16 + _smoke_gust_vel.x * 0.18
		var oz_b := cos(t_b * 1.3) * 0.22 + _smoke_gust_vel.z * 0.18
		var oy_b := sin(_time * 2.6 + bph) * 0.11 + absf(sin(_time * 9.8 + bph)) * 0.035
		var prev_pos := bholder.position
		bholder.position = bhome + Vector3(ox_b, oy_b, oz_b)
		var b_vel := bholder.position - prev_pos
		if b_vel.length_squared() > 0.00001:
			bholder.rotation.y = lerp_angle(bholder.rotation.y, atan2(-b_vel.x, -b_vel.z), clampf(delta * 6.0, 0.0, 1.0))
		bholder.rotation.x = 0.26
		var flap_deg := sin(_time * 16.5 + bph * 2.0) * 42.0
		if is_instance_valid(wl_n):
			wl_n.rotation_degrees.z = -flap_deg
		if is_instance_valid(wr_n):
			wr_n.rotation_degrees.z = flap_deg

	# Night-Rain Eave Drip-Tile Water Beads + Expanding 3D Splash Rings on Wet Bluestone!
	if is_night_rain():
		for ed: Dictionary in _eave_drips:
			var bead := ed["bead"] as Node3D
			var ring := ed["ring"] as Node3D
			var rmat := ed["ring_mat"] as ShaderMaterial
			if not is_instance_valid(bead) or not is_instance_valid(ring):
				continue
			var epos: Vector3 = ed["eave_pos"]
			var cyc := fmod(_time * float(ed["rate"]) + float(ed["phase"]), 1.0)
			if cyc < 0.44:
				var fall_t := cyc / 0.44
				bead.visible = true
				bead.position = Vector3(epos.x, lerpf(epos.y, 0.05, fall_t * fall_t), epos.z)
				rmat.set_shader_parameter("ring_prog", 1.0)
			else:
				bead.visible = false
				var splash_t := clampf((cyc - 0.44) / 0.56, 0.0, 1.0)
				ring.position = Vector3(epos.x, 0.016, epos.z)
				rmat.set_shader_parameter("ring_prog", splash_t)

	# Bioluminescent Night-Rain Veranda Fireflies pulsing softly!
	for ff: Dictionary in _fireflies:
		var fnode := ff["node"] as Node3D
		var fmat := ff["mat"] as StandardMaterial3D
		if not is_instance_valid(fnode) or not fnode.visible:
			continue
		var fsd := float(ff["seed"])
		var fhome: Vector3 = ff["home"]
		fnode.position = fhome + Vector3(
			sin(_time * 0.68 + fsd) * 0.42,
			sin(_time * 0.92 + fsd * 1.4) * 0.18,
			cos(_time * 0.58 + fsd * 0.8) * 0.36
		)
		var pulse := pow(0.5 + 0.5 * sin(_time * 2.4 + fsd * 1.9), 2.2)
		fmat.albedo_color = Color(0.84, 1.0, 0.46, 0.15 + 0.82 * pulse)
		var fsc := 0.65 + 0.55 * pulse
		fnode.scale = Vector3(fsc, fsc, fsc)


func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = mat
	inst.position = pos
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(inst)
	return inst


func _add_box(parent: Node3D, dims: Vector3, mat: Material, pos: Vector3) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = dims
	return _add_mesh(parent, b, mat, pos)


# ==============================================================================
# MULTI-ARENA WUXIA SANCTUARY UPGRADES:
#   - "sword_terrace" (后山问剑坪 · 剑坪试招 / 与听岚切磋)
#   - "stone_bridge"  (山下青石桥 · 石桥演练 / 护药过桥)
#   - "bamboo_ravine" (后山幽篁径 · 竹径守篓 / 后山试剑)
# ==============================================================================
func _init_shared_arena_materials() -> Dictionary:
	_stone_materials.clear()
	_roof_and_wall_materials.clear()
	_foliage_materials.clear()
	_vista_materials.clear()
	_lantern_pendulums.clear()
	_eaves_lights.clear()
	_eaves_light_bases.clear()

	var clay_glaze_mat := ShaderMaterial.new()
	clay_glaze_mat.shader = _clay_glaze_shader
	var roof_deck_mat := StandardMaterial3D.new()
	roof_deck_mat.albedo_color = Color("#152624")
	roof_deck_mat.roughness = 0.85
	var roof_mat := ShaderMaterial.new()
	roof_mat.shader = _glazed_roof_shader
	roof_mat.set_shader_parameter("glaze_color", Color("#226b64"))
	var wall_mat := ShaderMaterial.new()
	wall_mat.shader = _plaster_wall_shader
	wall_mat.set_shader_parameter("wall_tint", Color("#d2cbb8"))
	var wood_mat := ShaderMaterial.new()
	wood_mat.shader = _lacquer_wood_shader
	wood_mat.set_shader_parameter("wood_tint", Color("#4f221a"))
	var granite_mat := ShaderMaterial.new()
	granite_mat.shader = _carved_granite_shader
	granite_mat.set_shader_parameter("granite_tint", Color("#727670"))
	var gilt_mat := StandardMaterial3D.new()
	gilt_mat.albedo_color = Color("#c89852")
	gilt_mat.metallic = 0.52
	gilt_mat.roughness = 0.34
	var crimson_cord_mat := StandardMaterial3D.new()
	crimson_cord_mat.albedo_color = Color("#b8221d")
	crimson_cord_mat.roughness = 0.58

	var bark_mat := ShaderMaterial.new()
	bark_mat.shader = _gnarled_bark_shader
	var turf_mat := ShaderMaterial.new()
	turf_mat.shader = _mountain_turf_shader
	var foliage_mat := ShaderMaterial.new()
	foliage_mat.shader = _foliage_canopy_shader
	var wind_grass_mat := ShaderMaterial.new()
	wind_grass_mat.shader = _wind_grass_shader
	var flora_card_mat := ShaderMaterial.new()
	flora_card_mat.shader = _painterly_flora_shader
	flora_card_mat.set_shader_parameter("flora_tex", TEX_FLORA_ATLAS)
	var boulder_mat := ShaderMaterial.new()
	boulder_mat.shader = _mossy_boulder_shader
	boulder_mat.set_shader_parameter("stone_tex", TEX_BLUESTONE_ALBEDO)
	boulder_mat.set_shader_parameter("normal_tex", TEX_BLUESTONE_NORMAL)
	var bamboo_culm_mat := ShaderMaterial.new()
	bamboo_culm_mat.shader = _bamboo_culm_shader
	var bamboo_leaf_mat := ShaderMaterial.new()
	bamboo_leaf_mat.shader = _bamboo_leaf_shader
	var painterly_tree_mat := ShaderMaterial.new()
	painterly_tree_mat.shader = _painterly_tree_canopy_shader
	painterly_tree_mat.set_shader_parameter("canopy_tex", TEX_CANOPY_ATLAS)

	var bluestone_pbr := ShaderMaterial.new()
	bluestone_pbr.shader = _pbr_bluestone_shader
	bluestone_pbr.set_shader_parameter("albedo_tex", TEX_BLUESTONE_ALBEDO)
	bluestone_pbr.set_shader_parameter("normal_tex", TEX_BLUESTONE_NORMAL)
	bluestone_pbr.set_shader_parameter("normal_strength", 0.78)
	bluestone_pbr.set_shader_parameter("arch_shadow_mask", 0.0)
	_stone_materials.append(bluestone_pbr)

	_window_paper_mat = StandardMaterial3D.new()
	_window_paper_mat.albedo_color = Color("#e3d2af")
	_window_paper_mat.emission_enabled = true
	_window_paper_mat.emission = Color("#ffc478")
	_window_paper_mat.emission_energy_multiplier = 0.42
	_window_paper_mat.roughness = 0.72

	_lantern_silk_mat = ShaderMaterial.new()
	_lantern_silk_mat.shader = _lantern_silk_shader
	_lantern_silk_mat.set_shader_parameter("glow_power", 0.95)

	_roof_and_wall_materials.append_array([
		clay_glaze_mat, roof_mat, wall_mat, bark_mat, turf_mat, foliage_mat,
		wind_grass_mat, flora_card_mat, boulder_mat, bamboo_culm_mat, bamboo_leaf_mat, painterly_tree_mat,
	])
	_foliage_materials.append_array([
		foliage_mat, bark_mat, wind_grass_mat, flora_card_mat, bamboo_culm_mat, bamboo_leaf_mat, painterly_tree_mat,
	])

	var arch_mats := {
		"Mat_CarvedGranite": granite_mat,
		"Mat_LacquerWood": wood_mat,
		"Mat_GiltOrnament": gilt_mat,
		"Mat_LanternSilk": _lantern_silk_mat,
		"Mat_CrimsonCord": crimson_cord_mat,
		"Mat_PineTimber": wood_mat,
		"Mat_HempRope": crimson_cord_mat,
	}
	return {
		"clay_glaze": clay_glaze_mat,
		"roof_deck": roof_deck_mat,
		"roof": roof_mat,
		"wall": wall_mat,
		"wood": wood_mat,
		"granite": granite_mat,
		"gilt": gilt_mat,
		"bark": bark_mat,
		"turf": turf_mat,
		"foliage": foliage_mat,
		"wind_grass": wind_grass_mat,
		"flora_card": flora_card_mat,
		"boulder": boulder_mat,
		"bamboo_culm": bamboo_culm_mat,
		"bamboo_leaf": bamboo_leaf_mat,
		"painterly_tree": painterly_tree_mat,
		"bluestone_pbr": bluestone_pbr,
		"arch_mats": arch_mats,
	}


func _add_eaves_lantern_light(world_pos: Vector3) -> void:
	var glow := OmniLight3D.new()
	glow.light_color = Color("#ff9248")
	glow.light_energy = 0.92
	glow.omni_range = 4.4
	glow.omni_attenuation = 1.32
	glow.position = world_pos
	_world.add_child(glow)
	_eaves_lights.append(glow)
	_eaves_light_bases.append(world_pos)


func _build_freestanding_lantern_post(parent: Node3D, base_pos: Vector3, mats: Dictionary, lan_tpl: MeshInstance3D, tas_tpl: MeshInstance3D, face_dir_x := 1.0) -> void:
	var post_root := Node3D.new()
	post_root.name = "SanctuaryLanternPost"
	post_root.position = base_pos
	parent.add_child(post_root)
	var granite: Material = mats["granite"]
	var wood: Material = mats["wood"]
	_add_box(post_root, Vector3(0.32, 0.14, 0.32), granite, Vector3(0.0, 0.07, 0.0))
	_add_box(post_root, Vector3(0.11, 1.62, 0.11), wood, Vector3(0.0, 0.92, 0.0))
	_add_box(post_root, Vector3(0.54, 0.08, 0.09), wood, Vector3(face_dir_x * 0.19, 1.68, 0.0))
	var roof_cap := _add_box(post_root, Vector3(0.36, 0.06, 0.36), mats["roof"], Vector3(face_dir_x * 0.34, 1.76, 0.0))
	roof_cap.rotation_degrees.z = -6.0 * face_dir_x
	if lan_tpl != null and tas_tpl != null:
		_mount_hex_palace_lantern(post_root, Vector3(face_dir_x * 0.34, 1.44, 0.0), lan_tpl, tas_tpl, mats["arch_mats"])
	_add_eaves_lantern_light(base_pos + Vector3(face_dir_x * 0.34, 1.32, 0.08))


func _populate_sanctuary_botanicals_and_vista(
	craft_root: Node3D,
	mats: Dictionary,
	bamboo_spots: Array[Dictionary],
	pine_spots: Array[Dictionary],
	maple_spots: Array[Dictionary],
	grass_zones: Array[Dictionary],
	flora_spots: Array[Dictionary],
	rock_spots: Array[Dictionary],
	cloud_spots: Array[Dictionary],
	peak_spots: Array[Dictionary]
) -> void:
	if GLB_BOTANICALS == null:
		return
	var bot_src := GLB_BOTANICALS.instantiate()
	var clump_mi := bot_src.get_node_or_null("Grass_MeadowClump") as MeshInstance3D
	var orchid_mi := bot_src.get_node_or_null("Flora_Orchid") as MeshInstance3D
	var fern_mi := bot_src.get_node_or_null("Flora_Fern") as MeshInstance3D
	var osmanthus_mi := bot_src.get_node_or_null("Flora_Osmanthus") as MeshInstance3D
	var wildflower_mi := bot_src.get_node_or_null("Flora_Wildflower") as MeshInstance3D
	var rock_a := bot_src.get_node_or_null("Boulder_MossyTaihu_A") as MeshInstance3D
	var rock_b := bot_src.get_node_or_null("Boulder_MossyTaihu_B") as MeshInstance3D
	var pebbles_mi := bot_src.get_node_or_null("Boulder_PebbleCluster") as MeshInstance3D
	var bamboo_src := bot_src.get_node_or_null("Bamboo_SwayingGrove") as MeshInstance3D
	var pine_src := bot_src.get_node_or_null("Pine_OverhangingBough") as MeshInstance3D
	var umbrella_src := bot_src.get_node_or_null("Pine_CanopyUmbrellaCluster") as MeshInstance3D
	var maple_src := bot_src.get_node_or_null("Maple_AutumnTree") as MeshInstance3D
	var vista_card_src := bot_src.get_node_or_null("Vista_ShuMountainCard") as MeshInstance3D
	var crane_src := bot_src.get_node_or_null("Critter_SoaringCrane") as MeshInstance3D
	var wing_l_src := bot_src.get_node_or_null("Critter_ButterflyWingL") as MeshInstance3D
	var wing_r_src := bot_src.get_node_or_null("Critter_ButterflyWingR") as MeshInstance3D

	if umbrella_src != null and umbrella_src.mesh != null:
		_replace_procedural_pine_crowns(_world, umbrella_src.mesh, mats["painterly_tree"])

	var rng := RandomNumberGenerator.new()
	rng.seed = 202699
	if clump_mi != null and clump_mi.mesh != null and not grass_zones.is_empty():
		var meadow_xf: Array[Transform3D] = []
		for gz_cfg: Dictionary in grass_zones:
			var cnt := int(gz_cfg.get("count", 120))
			var x_min := float(gz_cfg.get("x_min", -7.0))
			var x_max := float(gz_cfg.get("x_max", 7.0))
			var z_min := float(gz_cfg.get("z_min", 3.8))
			var z_max := float(gz_cfg.get("z_max", 6.2))
			var base_y := float(gz_cfg.get("y", -0.22))
			for _gi in cnt:
				var gx := rng.randf_range(x_min, x_max)
				var gz := rng.randf_range(z_min, z_max)
				var sc := rng.randf_range(0.84, 1.36)
				var b := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.85, 1.18), sc))
				meadow_xf.append(Transform3D(b, Vector3(gx, base_y, gz)))
		var mm_g := MultiMesh.new()
		mm_g.transform_format = MultiMesh.TRANSFORM_3D
		mm_g.mesh = clump_mi.mesh
		mm_g.instance_count = meadow_xf.size()
		for gi in meadow_xf.size():
			mm_g.set_instance_transform(gi, meadow_xf[gi])
		var mmi_g := MultiMeshInstance3D.new()
		mmi_g.name = "BlenderMeadowGrassSea"
		mmi_g.multimesh = mm_g
		mmi_g.material_override = mats["wind_grass"]
		mmi_g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		craft_root.add_child(mmi_g)

	var flora_Pool := {
		"orchid": orchid_mi,
		"fern": fern_mi,
		"osmanthus": osmanthus_mi,
		"wildflower": wildflower_mi,
	}
	for fp: Dictionary in flora_spots:
		var f_mi := flora_Pool.get(str(fp.get("kind", "fern")), fern_mi) as MeshInstance3D
		if f_mi != null and f_mi.mesh != null:
			var fn := _add_mesh(craft_root, f_mi.mesh, mats["flora_card"], fp["pos"])
			var fsc := float(fp.get("sc", 1.0))
			fn.scale = Vector3(fsc, fsc, fsc)
			fn.rotation.y = float(fp.get("rot", 0.0))
			fn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

	for rk: Dictionary in rock_spots:
		var kind_r := str(rk.get("kind", "a"))
		var r_mi: MeshInstance3D = pebbles_mi if kind_r == "pebble" else (rock_b if kind_r == "b" else rock_a)
		if r_mi != null and r_mi.mesh != null:
			var rn := _add_mesh(craft_root, r_mi.mesh, mats["boulder"], rk["pos"])
			rn.scale = rk.get("sc", Vector3(0.86, 0.80, 0.86))
			rn.rotation.y = float(rk.get("rot", 0.0))

	if bamboo_src != null and bamboo_src.mesh != null and not bamboo_spots.is_empty():
		var broot := Node3D.new()
		broot.name = "DynamicBambooGroves"
		craft_root.add_child(broot)
		for bp: Dictionary in bamboo_spots:
			var bc := bamboo_src.duplicate() as MeshInstance3D
			bc.position = bp["pos"]
			var bsc := float(bp.get("sc", 1.0))
			bc.scale = Vector3(bsc, bsc, bsc)
			bc.rotation.y = float(bp.get("rot", 0.0))
			bc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			for sb in bc.mesh.get_surface_count():
				var smb := bc.mesh.surface_get_material(sb)
				var snb: String = smb.resource_name if smb != null else ""
				bc.set_surface_override_material(sb, mats["bamboo_leaf"] if "Leaf" in snb else mats["bamboo_culm"])
			broot.add_child(bc)

	if pine_src != null and pine_src.mesh != null and not pine_spots.is_empty():
		var proot := Node3D.new()
		proot.name = "DynamicOverhangingPines"
		craft_root.add_child(proot)
		for pp: Dictionary in pine_spots:
			var pc := pine_src.duplicate() as MeshInstance3D
			pc.position = pp["pos"]
			var psc := float(pp.get("sc", 1.0))
			pc.scale = Vector3(psc, psc, psc)
			pc.rotation.y = float(pp.get("rot", 0.0))
			pc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			for sp in pc.mesh.get_surface_count():
				var smp := pc.mesh.surface_get_material(sp)
				var snp: String = smp.resource_name if smp != null else ""
				pc.set_surface_override_material(sp, mats["painterly_tree"] if "Canopy" in snp else mats["bark"])
			proot.add_child(pc)

	if maple_src != null and maple_src.mesh != null and not maple_spots.is_empty():
		var mroot := Node3D.new()
		mroot.name = "DynamicAutumnMaples"
		craft_root.add_child(mroot)
		for mp: Dictionary in maple_spots:
			var mc := maple_src.duplicate() as MeshInstance3D
			mc.position = mp["pos"]
			var msc := float(mp.get("sc", 1.0))
			mc.scale = Vector3(msc, msc, msc)
			mc.rotation.y = float(mp.get("rot", 0.0))
			mc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			for sm_i in mc.mesh.get_surface_count():
				var smm := mc.mesh.surface_get_material(sm_i)
				var snm: String = smm.resource_name if smm != null else ""
				mc.set_surface_override_material(sm_i, mats["painterly_tree"] if "Canopy" in snm else mats["bark"])
			mroot.add_child(mc)

	if not cloud_spots.is_empty():
		_cloud_sea_mat = ShaderMaterial.new()
		_cloud_sea_mat.shader = _cloud_sea_shader
		var cq := QuadMesh.new()
		cq.size = Vector2(8.2, 4.4)
		var croot := Node3D.new()
		croot.name = "SanctuaryCloudSea"
		craft_root.add_child(croot)
		for cl: Dictionary in cloud_spots:
			var cn := _add_mesh(croot, cq, _cloud_sea_mat, cl["pos"])
			cn.rotation_degrees = cl["rot"]
			cn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	if vista_card_src != null and vista_card_src.mesh != null and not peak_spots.is_empty():
		var vroot := Node3D.new()
		vroot.name = "DistantShuMountainPeaks"
		craft_root.add_child(vroot)
		for pk: Dictionary in peak_spots:
			var vmat := ShaderMaterial.new()
			vmat.shader = _vista_mountain_shader
			vmat.set_shader_parameter("canopy_tex", TEX_CANOPY_ATLAS)
			vmat.set_shader_parameter("vista_tint", Color(0.95, 1.0, 1.02, float(pk.get("alpha", 0.84))))
			_vista_materials.append(vmat)
			var vpn := _add_mesh(vroot, vista_card_src.mesh, vmat, pk["pos"])
			vpn.scale = pk.get("sc", Vector3(1.22, 1.06, 1.0))
			vpn.rotation_degrees = pk["rot"]
			vpn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	if crane_src != null and crane_src.mesh != null:
		var crane_mat := StandardMaterial3D.new()
		crane_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		crane_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		crane_mat.alpha_scissor_threshold = 0.30
		crane_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		crane_mat.albedo_texture = TEX_CANOPY_ATLAS
		var c_root := Node3D.new()
		c_root.name = "SoaringShuCranes"
		craft_root.add_child(c_root)
		_soaring_cranes.clear()
		var c_anchors := [Vector3(-7.4, 3.05, -5.8), Vector3(-1.8, 3.45, -7.8), Vector3(3.4, 3.20, -7.4)]
		for ci in c_anchors.size():
			var crn := _add_mesh(c_root, crane_src.mesh, crane_mat, c_anchors[ci])
			var csc := 0.78 - float(ci) * 0.08
			crn.scale = Vector3(csc, csc, csc)
			crn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_soaring_cranes.append({"node": crn, "anchor": c_anchors[ci], "phase": float(ci) * 2.15, "scale": csc})

	if wing_l_src != null and wing_r_src != null and wing_l_src.mesh != null and wing_r_src.mesh != null:
		var bf_mat := StandardMaterial3D.new()
		bf_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bf_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		bf_mat.alpha_scissor_threshold = 0.32
		bf_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		bf_mat.albedo_texture = TEX_CANOPY_ATLAS
		var bf_root := Node3D.new()
		bf_root.name = "SanctuaryButterflies"
		craft_root.add_child(bf_root)
		_butterflies.clear()
		var bf_homes := [Vector3(-4.2, 0.75, 2.9), Vector3(4.3, 0.78, 2.7), Vector3(5.4, 0.76, -1.2)]
		for bi in bf_homes.size():
			var holder := Node3D.new()
			holder.position = bf_homes[bi]
			bf_root.add_child(holder)
			var wl := _add_mesh(holder, wing_l_src.mesh, bf_mat, Vector3.ZERO)
			var wr := _add_mesh(holder, wing_r_src.mesh, bf_mat, Vector3.ZERO)
			wl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			wr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_butterflies.append({"node": holder, "wing_l": wl, "wing_r": wr, "home": bf_homes[bi], "phase": float(bi) * 1.7 + 0.3})

	bot_src.free()


func _setup_sword_terrace_arena(battle: RefCounted, cell_to_world_fn: Callable) -> void:
	var mats := _init_shared_arena_materials()
	var craft_root := Node3D.new()
	craft_root.name = "BlenderSwordTerraceCraft"
	_world.add_child(craft_root)

	_mortar_bed_mat = ShaderMaterial.new()
	_mortar_bed_mat.shader = _mortar_bed_shader
	_mortar_bed_mat.set_shader_parameter("arch_shadow_mask", 0.0)
	var bed := _add_box(_world, Vector3(12.92, 0.02, 6.68), _mortar_bed_mat, Vector3(-0.06, -0.022, 0.20))
	bed.name = "SwordTerraceMortarBed"
	bed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Upgrade MultiMesh flagstones, procedural trunks/needles & ground slabs
	var stone_tones := [Color("#868a84"), Color("#7d8481"), Color("#918b7e"), Color("#888479")]
	var mm_idx := 0
	for child in _world.get_children():
		if child is MultiMeshInstance3D:
			var sm := ShaderMaterial.new()
			sm.shader = _stone_paver_shader
			sm.set_shader_parameter("base_stone", stone_tones[mm_idx % stone_tones.size()])
			sm.set_shader_parameter("arch_shadow_mask", 0.0)
			(child as MultiMeshInstance3D).material_override = sm
			(child as MultiMeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_stone_materials.append(sm)
			mm_idx += 1
		elif child.name.begins_with("BlockedRock_") or child.name.begins_with("RockFoot_"):
			(child as Node3D).visible = false
		elif child is MeshInstance3D:
			var mi := child as MeshInstance3D
			if mi.mesh is CylinderMesh:
				mi.material_override = mats["bark"]
			elif mi.mesh is SphereMesh:
				mi.material_override = mats["foliage"]

	for s_name in ["SwordTerrace", "CourtWalkways", "SwordCourtGallery", "EastPineBed"]:
		var s_node := _world.get_node_or_null(s_name)
		if s_node != null:
			_upgrade_subtree_meshes(
				s_node, mats["clay_glaze"], mats["roof_deck"], mats["roof"], mats["wall"],
				mats["wood"], mats["granite"], mats["turf"], mats["foliage"], _window_paper_mat, _lantern_silk_mat
			)

	# Hide primitive ping-pong spheres in EastPineBed
	var east_bed := _world.get_node_or_null("EastPineBed")
	if east_bed != null:
		for ec in east_bed.get_children():
			if ec is MeshInstance3D and (ec as MeshInstance3D).mesh is SphereMesh:
				(ec as MeshInstance3D).visible = false

	# Install Blender Classical Balustrades, Turned Gallery Columns, Lattice Windows & Hex Palace Lanterns!
	if GLB_ARCH_PROPS != null:
		var arch_src := GLB_ARCH_PROPS.instantiate()
		var rail_tpl := arch_src.get_node_or_null("Rail_CarvedStoneBalustrade") as MeshInstance3D
		var col_tpl := arch_src.get_node_or_null("Column_TurnedLacquer") as MeshInstance3D
		var dg_tpl := arch_src.get_node_or_null("Bracket_CarvedQuetiDougong") as MeshInstance3D
		var win_tpl := arch_src.get_node_or_null("Window_IceCrackleLattice") as MeshInstance3D
		var lan_tpl := arch_src.get_node_or_null("Lantern_HexPalace") as MeshInstance3D
		var tas_tpl := arch_src.get_node_or_null("Lantern_SilkTassel") as MeshInstance3D
		if rail_tpl != null:
			for r_cfg: Dictionary in [
				{"pos": Vector3(-3.35, 0.0, 3.48), "sc": Vector3(1.0, 0.92, 1.45)},
				{"pos": Vector3(4.45, 0.0, 3.48), "sc": Vector3(1.0, 0.92, 0.95)},
			]:
				var rl := _spawn_arch_clone(craft_root, rail_tpl, mats["arch_mats"], r_cfg["pos"], r_cfg["sc"])
				rl.rotation_degrees.y = 90.0
		var gal := _world.get_node_or_null("SwordCourtGallery") as Node3D
		if gal != null:
			for gc in gal.get_children():
				if gc is MeshInstance3D and (gc as MeshInstance3D).mesh is CylinderMesh:
					(gc as MeshInstance3D).visible = false
			if col_tpl != null and dg_tpl != null:
				for gx: float in [-2.89, -0.98, 0.94, 2.86, 4.76]:
					_spawn_arch_clone(gal, col_tpl, mats["arch_mats"], Vector3(gx, 0.42, 0.53), Vector3(0.95, 1.42, 0.95))
					_spawn_arch_clone(gal, dg_tpl, mats["arch_mats"], Vector3(gx, 1.88, 0.53), Vector3(0.88, 0.88, 0.88))
			if win_tpl != null:
				for wx: float in [-1.94, 1.88]:
					_spawn_arch_clone(gal, win_tpl, mats["arch_mats"], Vector3(wx, 1.18, -0.86), Vector3(0.92, 0.92, 0.92))
			if lan_tpl != null and tas_tpl != null:
				for lx: float in [-2.00, 0.02, 3.82]:
					_mount_hex_palace_lantern(gal, Vector3(lx, 1.82, 0.96), lan_tpl, tas_tpl, mats["arch_mats"])
					_add_eaves_lantern_light(gal.position + Vector3(lx, 1.62, 1.05))
		arch_src.free()

	var obs_rocks: Array[Dictionary] = [
		{"kind": "a", "pos": Vector3(-5.85, -0.22, 3.95), "sc": Vector3(0.96, 0.85, 0.92), "rot": 0.8},
		{"kind": "b", "pos": Vector3(5.65, -0.22, 3.92), "sc": Vector3(0.92, 0.82, 0.88), "rot": 2.1},
	]
	var obs_flora: Array[Dictionary] = [
		{"kind": "osmanthus", "pos": Vector3(5.75, 0.30, -1.95), "sc": 1.08, "rot": 0.4},
		{"kind": "orchid", "pos": Vector3(5.75, 0.30, -1.15), "sc": 1.02, "rot": 1.3},
		{"kind": "osmanthus", "pos": Vector3(5.75, 0.30, -0.35), "sc": 1.14, "rot": 2.2},
		{"kind": "fern", "pos": Vector3(5.75, 0.29, 0.45), "sc": 0.98, "rot": 0.9},
		{"kind": "wildflower", "pos": Vector3(-0.35, -0.38, 4.18), "sc": 1.04, "rot": 0.6},
		{"kind": "orchid", "pos": Vector3(2.85, -0.38, 4.18), "sc": 1.04, "rot": 1.9},
	]
	if battle != null and battle.get("obstacles") != null and cell_to_world_fn.is_valid():
		var o_idx := 0
		for oc: Vector2i in battle.obstacles:
			var wp_o: Vector3 = cell_to_world_fn.call(oc)
			obs_rocks.append({
				"kind": "a" if (o_idx % 2 == 0) else "b",
				"pos": wp_o + Vector3(-0.04, 0.0, -0.02),
				"sc": Vector3(1.48, 1.62, 1.42),
				"rot": float(oc.x * 1.1 + oc.y * 0.7),
			})
			obs_rocks.append({
				"kind": "b" if (o_idx % 2 == 0) else "a",
				"pos": wp_o + Vector3(0.20, -0.02, 0.16),
				"sc": Vector3(0.95, 0.92, 0.92),
				"rot": float(oc.x * 0.6 + 1.8),
			})
			obs_flora.append({"kind": "fern", "pos": wp_o + Vector3(0.28, 0.01, 0.24), "sc": 0.72, "rot": float(o_idx) * 1.4})
			o_idx += 1

	_populate_sanctuary_botanicals_and_vista(
		craft_root,
		mats,
		[
			{"pos": Vector3(-6.85, 0.0, 1.95), "sc": 0.98, "rot": 0.45},
			{"pos": Vector3(6.48, 0.0, 1.85), "sc": 1.02, "rot": 1.85},
			{"pos": Vector3(5.45, 0.25, -5.65), "sc": 1.06, "rot": 0.65},
			{"pos": Vector3(-5.65, -0.38, 4.85), "sc": 1.02, "rot": 1.25},
		],
		[
			{"pos": Vector3(-6.95, 0.02, -2.45), "sc": 1.08, "rot": -0.35},
			{"pos": Vector3(6.85, 0.02, -2.65), "sc": 1.04, "rot": 2.45},
		],
		[
			{"pos": Vector3(-6.45, 0.28, -5.85), "sc": 1.08, "rot": 0.45},
			{"pos": Vector3(6.35, 0.22, -5.55), "sc": 1.02, "rot": -0.65},
		],
		[
			{"count": 260, "x_min": -8.2, "x_max": -0.2, "z_min": 3.95, "z_max": 6.6, "y": -0.40},
			{"count": 240, "x_min": 2.75, "x_max": 8.2, "z_min": 3.95, "z_max": 6.6, "y": -0.40},
			{"count": 140, "x_min": -8.8, "x_max": -6.7, "z_min": -2.8, "z_max": 3.4, "y": -0.05},
		],
		obs_flora,
		obs_rocks,
		[
			{"pos": Vector3(-8.6, 0.55, -2.8), "rot": Vector3(-56.0, 34.0, 0.0)},
			{"pos": Vector3(-3.8, 0.85, -8.2), "rot": Vector3(-50.0, 12.0, 0.0)},
			{"pos": Vector3(2.8, 0.85, -8.4), "rot": Vector3(-50.0, -8.0, 0.0)},
			{"pos": Vector3(8.2, 0.55, -4.8), "rot": Vector3(-55.0, -28.0, 0.0)},
		],
		[
			{"pos": Vector3(-9.4, 0.25, -3.8), "sc": Vector3(1.24, 1.06, 1.0), "rot": Vector3(-16.0, 44.0, 0.0), "alpha": 0.86},
			{"pos": Vector3(-4.2, 0.20, -9.2), "sc": Vector3(1.28, 1.12, 1.0), "rot": Vector3(-14.0, 12.0, 0.0), "alpha": 0.86},
			{"pos": Vector3(3.0, 0.20, -9.3), "sc": Vector3(1.24, 1.08, 1.0), "rot": Vector3(-14.0, -10.0, 0.0), "alpha": 0.82},
		]
	)
	_build_volumetric_sunbeams_and_motes()
	_spawn_drifting_leaves_only()
	_build_rain_curtain_and_scars_root()


func _setup_stone_bridge_arena(_battle: RefCounted, _cell_to_world_fn: Callable) -> void:
	var mats := _init_shared_arena_materials()
	var craft_root := Node3D.new()
	craft_root.name = "BlenderStoneBridgeCraft"
	_world.add_child(craft_root)

	# 1. Living 3D Flowing Emerald-Jade Shu Mountain River + Pier Whitewater Foam Wakes!
	var river_mesh := PlaneMesh.new()
	river_mesh.size = Vector2(34.0, 24.0)
	river_mesh.subdivide_width = 64
	river_mesh.subdivide_depth = 44
	var river_mat := ShaderMaterial.new()
	river_mat.shader = _mountain_river_shader
	_stone_materials.append(river_mat)
	var river_inst := _add_mesh(craft_root, river_mesh, river_mat, Vector3(0.0, -0.66, -0.20))
	river_inst.name = "MountainRiverWater"
	river_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 2. Chiseled Bluestone Bridge Deck Mortar Bed & Slab Material Upgrade
	_mortar_bed_mat = ShaderMaterial.new()
	_mortar_bed_mat.shader = _mortar_bed_shader
	_mortar_bed_mat.set_shader_parameter("arch_shadow_mask", 0.0)
	var deck_bed := _add_box(_world, Vector3(10.94, 0.02, 6.46), _mortar_bed_mat, Vector3(0.0, -0.052, 0.0))
	deck_bed.name = "BridgeDeckMortarBed"
	deck_bed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var bridge_stone_tones := [Color("#878c85"), Color("#7d8480"), Color("#918b7d")]
	var stone_pool: Array[ShaderMaterial] = []
	for bt: Color in bridge_stone_tones:
		var bsm := ShaderMaterial.new()
		bsm.shader = _stone_paver_shader
		bsm.set_shader_parameter("base_stone", bt)
		bsm.set_shader_parameter("arch_shadow_mask", 0.0)
		stone_pool.append(bsm)
		_stone_materials.append(bsm)

	var m_idx := 0
	for child in _world.get_children():
		if child == craft_root or child == deck_bed or not (child is MeshInstance3D):
			continue
		var mi := child as MeshInstance3D
		if mi.mesh is SphereMesh:
			mi.material_override = mats["boulder"]
		elif mi.mesh is BoxMesh:
			var bsz := (mi.mesh as BoxMesh).size
			# West Bank Shelter roof tiles & ridge (around x ~ -7.22, y > 0.9)
			if mi.position.x < -5.9 and mi.position.y > 0.95:
				mi.material_override = mats["roof"]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			# West Bank Shelter wooden columns & beams
			elif mi.position.x < -5.9 and mi.position.y > 0.15 and bsz.y > 0.12:
				mi.material_override = mats["wood"]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			# Bridge deck paving slabs & stair treads -> normal-mapped chiseled bluestone!
			elif bsz.y < 0.12 and mi.position.y > -0.55 and mi.position.y < 0.12:
				mi.material_override = stone_pool[m_idx % stone_pool.size()]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				m_idx += 1
			# Riverbanks (|x| > 7.5, y < -0.6) -> mossy mountain turf
			elif absf(mi.position.x) > 7.2 and mi.position.y < -0.65:
				mi.material_override = mats["turf"]
			else:
				mi.material_override = mats["granite"]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	# 3. Sculpted Lotus-Finial Bridge Balustrades + Pavilion & Bridgehead Palace Lanterns!
	if GLB_ARCH_PROPS != null:
		var arch_src := GLB_ARCH_PROPS.instantiate()
		var rail_tpl := arch_src.get_node_or_null("Rail_CarvedStoneBalustrade") as MeshInstance3D
		var lan_tpl := arch_src.get_node_or_null("Lantern_HexPalace") as MeshInstance3D
		var tas_tpl := arch_src.get_node_or_null("Lantern_SilkTassel") as MeshInstance3D
		if rail_tpl != null:
			for rx: float in [-3.25, 0.0, 3.25]:
				var rl := _spawn_arch_clone(craft_root, rail_tpl, mats["arch_mats"], Vector3(rx, -0.02, -3.16), Vector3(1.0, 0.92, 0.90))
				rl.rotation_degrees.y = 90.0
		if lan_tpl != null and tas_tpl != null:
			# Hang glowing Hex Palace Lantern under West Bank Shelter eaves
			_mount_hex_palace_lantern(craft_root, Vector3(-7.22, 0.96, -1.96), lan_tpl, tas_tpl, mats["arch_mats"])
			_add_eaves_lantern_light(Vector3(-7.22, 0.85, -1.90))
			# Twin Bridgehead Lantern Posts reflecting warm amber onto wet bluestone & emerald river!
			_build_freestanding_lantern_post(craft_root, Vector3(-5.38, 0.0, -3.16), mats, lan_tpl, tas_tpl, 1.0)
			_build_freestanding_lantern_post(craft_root, Vector3(5.38, 0.0, -3.16), mats, lan_tpl, tas_tpl, -1.0)
		arch_src.free()

	_populate_sanctuary_botanicals_and_vista(
		craft_root,
		mats,
		[
			{"pos": Vector3(-8.45, -0.50, -3.45), "sc": 1.05, "rot": 0.35},
			{"pos": Vector3(-8.15, -0.50, 2.25), "sc": 0.98, "rot": 1.25},
			{"pos": Vector3(7.95, -0.50, -2.85), "sc": 1.06, "rot": -0.55},
			{"pos": Vector3(8.25, -0.50, 2.15), "sc": 1.02, "rot": 2.10},
		],
		[
			{"pos": Vector3(-8.85, -0.48, -1.15), "sc": 1.08, "rot": -0.32},
			{"pos": Vector3(8.65, -0.48, -1.45), "sc": 1.05, "rot": 2.42},
		],
		[
			{"pos": Vector3(-8.95, -0.46, -4.45), "sc": 1.08, "rot": 0.48},
			{"pos": Vector3(8.75, -0.46, -4.25), "sc": 1.04, "rot": -0.62},
		],
		[
			{"count": 210, "x_min": -10.2, "x_max": -6.95, "z_min": -3.6, "z_max": 3.4, "y": -0.52},
			{"count": 210, "x_min": 6.95, "x_max": 10.2, "z_min": -3.6, "z_max": 3.4, "y": -0.52},
		],
		[
			{"kind": "fern", "pos": Vector3(-6.95, -0.48, 2.15), "sc": 1.12, "rot": 0.6},
			{"kind": "orchid", "pos": Vector3(-7.45, -0.48, -1.15), "sc": 1.06, "rot": 1.8},
			{"kind": "fern", "pos": Vector3(7.05, -0.48, 2.10), "sc": 1.12, "rot": 2.2},
			{"kind": "wildflower", "pos": Vector3(7.55, -0.48, -1.35), "sc": 1.04, "rot": 0.9},
		],
		[
			{"kind": "a", "pos": Vector3(-6.75, -0.60, 2.85), "sc": Vector3(0.95, 0.82, 0.92), "rot": 0.5},
			{"kind": "b", "pos": Vector3(-7.55, -0.62, -3.55), "sc": Vector3(0.92, 0.80, 0.88), "rot": 1.9},
			{"kind": "a", "pos": Vector3(6.75, -0.60, 2.75), "sc": Vector3(0.94, 0.82, 0.90), "rot": 2.4},
			{"kind": "b", "pos": Vector3(7.45, -0.62, -3.45), "sc": Vector3(0.90, 0.78, 0.86), "rot": 0.8},
			{"kind": "pebble", "pos": Vector3(-6.55, -0.62, 2.25), "sc": Vector3(1.15, 1.0, 1.15), "rot": 0.4},
			{"kind": "pebble", "pos": Vector3(6.55, -0.62, 2.25), "sc": Vector3(1.15, 1.0, 1.15), "rot": 1.7},
		],
		[
			{"pos": Vector3(-6.2, 0.15, -7.8), "rot": Vector3(-52.0, 18.0, 0.0)},
			{"pos": Vector3(0.0, 0.25, -8.4), "rot": Vector3(-50.0, 0.0, 0.0)},
			{"pos": Vector3(6.2, 0.15, -7.8), "rot": Vector3(-52.0, -18.0, 0.0)},
		],
		[
			{"pos": Vector3(-7.8, 0.10, -8.8), "sc": Vector3(1.26, 1.08, 1.0), "rot": Vector3(-15.0, 24.0, 0.0), "alpha": 0.84},
			{"pos": Vector3(0.2, 0.15, -9.5), "sc": Vector3(1.30, 1.14, 1.0), "rot": Vector3(-14.0, 2.0, 0.0), "alpha": 0.86},
			{"pos": Vector3(7.8, 0.10, -8.8), "sc": Vector3(1.26, 1.08, 1.0), "rot": Vector3(-15.0, -22.0, 0.0), "alpha": 0.84},
		]
	)
	_build_volumetric_sunbeams_and_motes()
	_spawn_drifting_leaves_only()
	_build_rain_curtain_and_scars_root()


func _setup_bamboo_ravine_arena(battle: RefCounted, cell_to_world_fn: Callable) -> void:
	var mats := _init_shared_arena_materials()
	var craft_root := Node3D.new()
	craft_root.name = "BlenderBambooRavineCraft"
	_world.add_child(craft_root)

	# 1. Lay weathered normal-mapped mossy bluestone trail slabs along the ravine footpath clearing
	var rng_p := RandomNumberGenerator.new()
	rng_p.seed = 202677
	var stone_tones := [Color("#7f877f"), Color("#768078"), Color("#888678")]
	for s_i in 3:
		var sm := ShaderMaterial.new()
		sm.shader = _stone_paver_shader
		sm.set_shader_parameter("base_stone", stone_tones[s_i])
		sm.set_shader_parameter("arch_shadow_mask", 0.0)
		_stone_materials.append(sm)
		var slab_xf: Array[Transform3D] = []
		for r in range(-4, 5):
			for c in range(-6, 7):
				if ((r + c * 3 + 24) % 3) != s_i:
					continue
				var sx := float(c) * 0.78 + float(abs(r) % 2) * 0.28
				var sz := float(r) * 0.62
				if absf(sx) > 4.65 + rng_p.randf_range(-0.35, 0.35) or absf(sz) > 2.68:
					continue
				var b := Basis(Vector3.UP, rng_p.randf_range(-0.04, 0.04)).scaled(Vector3(0.73, 0.06, 0.57))
				slab_xf.append(Transform3D(b, Vector3(sx, -0.028, sz)))
		if not slab_xf.is_empty():
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = BoxMesh.new()
			mm.instance_count = slab_xf.size()
			for k in slab_xf.size():
				mm.set_instance_transform(k, slab_xf[k])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "RavineFlagstones_%d" % s_i
			mmi.multimesh = mm
			mmi.material_override = sm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			craft_root.add_child(mmi)

	# 2. Upgrade existing BambooStems, Canopy, Ferns, Trail Ground & Obstacle Rocks
	for child in _world.get_children():
		if child == craft_root:
			continue
		if child.name.begins_with("BlockedRock_") or child.name.begins_with("RockFoot_"):
			(child as Node3D).visible = false
		elif child is MultiMeshInstance3D:
			if child.name in ["BambooStems", "ShadeCulms", "BambooJoints"]:
				(child as MultiMeshInstance3D).material_override = mats["bamboo_culm"]
				(child as MultiMeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		elif child is MeshInstance3D:
			var mi := child as MeshInstance3D
			if mi.name in ["BambooCanopy", "ShadedBambooCrowns"]:
				mi.material_override = mats["bamboo_leaf"]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			elif mi.name == "BankFerns":
				mi.material_override = mats["foliage"]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			elif mi.mesh is SphereMesh:
				mi.material_override = mats["boulder"]

	# 3. Mountain Trail Lantern Posts illuminating the misty bamboo ravine!
	if GLB_ARCH_PROPS != null:
		var arch_src := GLB_ARCH_PROPS.instantiate()
		var lan_tpl := arch_src.get_node_or_null("Lantern_HexPalace") as MeshInstance3D
		var tas_tpl := arch_src.get_node_or_null("Lantern_SilkTassel") as MeshInstance3D
		if lan_tpl != null and tas_tpl != null:
			_build_freestanding_lantern_post(craft_root, Vector3(-4.85, 0.02, -2.85), mats, lan_tpl, tas_tpl, 1.0)
			_build_freestanding_lantern_post(craft_root, Vector3(4.78, 0.02, -2.78), mats, lan_tpl, tas_tpl, -1.0)
		arch_src.free()

	var obs_rocks: Array[Dictionary] = [
		{"kind": "a", "pos": Vector3(-5.55, 0.02, 2.75), "sc": Vector3(0.95, 0.85, 0.90), "rot": 0.6},
		{"kind": "b", "pos": Vector3(5.45, 0.02, 2.65), "sc": Vector3(0.92, 0.82, 0.88), "rot": 2.1},
	]
	var obs_flora: Array[Dictionary] = [
		{"kind": "orchid", "pos": Vector3(-4.45, 0.02, 2.85), "sc": 1.06, "rot": 0.5},
		{"kind": "fern", "pos": Vector3(-3.35, 0.04, -3.15), "sc": 1.12, "rot": 1.4},
		{"kind": "wildflower", "pos": Vector3(3.65, 0.02, 2.85), "sc": 1.04, "rot": 2.2},
		{"kind": "fern", "pos": Vector3(2.85, 0.04, -3.15), "sc": 1.12, "rot": 0.8},
	]
	if battle != null and battle.get("obstacles") != null and cell_to_world_fn.is_valid():
		var r_idx := 0
		for oc: Vector2i in battle.obstacles:
			var wp_r: Vector3 = cell_to_world_fn.call(oc)
			obs_rocks.append({
				"kind": "a" if (r_idx % 2 == 0) else "b",
				"pos": wp_r + Vector3(-0.04, 0.0, -0.02),
				"sc": Vector3(1.52, 1.68, 1.46),
				"rot": float(oc.x * 1.3 + oc.y * 0.9),
			})
			obs_rocks.append({
				"kind": "b" if (r_idx % 2 == 0) else "a",
				"pos": wp_r + Vector3(0.22, -0.02, 0.16),
				"sc": Vector3(0.98, 0.96, 0.94),
				"rot": float(r_idx) * 1.4 + 1.2,
			})
			obs_rocks.append({
				"kind": "pebble",
				"pos": wp_r + Vector3(-0.22, -0.01, 0.20),
				"sc": Vector3(0.92, 0.90, 0.92),
				"rot": float(r_idx) * 1.1,
			})
			obs_flora.append({"kind": "fern", "pos": wp_r + Vector3(-0.26, 0.01, 0.22), "sc": 0.72, "rot": float(r_idx) * 1.6})
			r_idx += 1

	_populate_sanctuary_botanicals_and_vista(
		craft_root,
		mats,
		[
			{"pos": Vector3(-6.45, 0.08, -3.45), "sc": 1.08, "rot": 0.35},
			{"pos": Vector3(-4.15, 0.18, -4.15), "sc": 1.04, "rot": 1.25},
			{"pos": Vector3(-1.25, 0.22, -4.35), "sc": 1.06, "rot": -0.45},
			{"pos": Vector3(1.85, 0.20, -4.25), "sc": 1.05, "rot": 0.85},
			{"pos": Vector3(4.65, 0.16, -3.95), "sc": 1.04, "rot": 1.95},
			{"pos": Vector3(6.55, 0.05, -2.65), "sc": 1.08, "rot": -0.75},
			{"pos": Vector3(-6.65, 0.02, 1.65), "sc": 1.02, "rot": 0.65},
			{"pos": Vector3(6.45, 0.02, 1.75), "sc": 1.02, "rot": 2.25},
			{"pos": Vector3(-4.85, -0.15, 3.85), "sc": 0.98, "rot": 1.15},
			{"pos": Vector3(4.85, -0.15, 3.85), "sc": 0.98, "rot": 2.45},
		],
		[
			{"pos": Vector3(-7.25, 0.12, -1.85), "sc": 1.05, "rot": -0.35},
			{"pos": Vector3(7.15, 0.10, -1.65), "sc": 1.02, "rot": 2.45},
		],
		[
			{"pos": Vector3(-5.85, 0.28, -5.25), "sc": 1.02, "rot": 0.45},
			{"pos": Vector3(5.65, 0.25, -5.15), "sc": 0.98, "rot": -0.65},
		],
		[
			{"count": 260, "x_min": -7.8, "x_max": 7.8, "z_min": 2.95, "z_max": 5.4, "y": -0.18},
			{"count": 180, "x_min": -7.8, "x_max": 7.8, "z_min": -5.4, "z_max": -3.05, "y": 0.14},
			{"count": 90, "x_min": -8.2, "x_max": -5.1, "z_min": -2.8, "z_max": 2.8, "y": 0.02},
			{"count": 90, "x_min": 5.1, "x_max": 8.2, "z_min": -2.8, "z_max": 2.8, "y": 0.02},
		],
		obs_flora,
		obs_rocks,
		[
			{"pos": Vector3(-5.8, 0.55, -7.6), "rot": Vector3(-52.0, 18.0, 0.0)},
			{"pos": Vector3(0.4, 0.65, -8.2), "rot": Vector3(-50.0, -2.0, 0.0)},
			{"pos": Vector3(6.2, 0.55, -7.6), "rot": Vector3(-52.0, -20.0, 0.0)},
		],
		[
			{"pos": Vector3(-7.2, 0.25, -8.8), "sc": Vector3(1.24, 1.08, 1.0), "rot": Vector3(-14.0, 22.0, 0.0), "alpha": 0.82},
			{"pos": Vector3(0.5, 0.30, -9.4), "sc": Vector3(1.28, 1.12, 1.0), "rot": Vector3(-14.0, -4.0, 0.0), "alpha": 0.84},
			{"pos": Vector3(7.4, 0.25, -8.8), "sc": Vector3(1.24, 1.08, 1.0), "rot": Vector3(-14.0, -22.0, 0.0), "alpha": 0.82},
		]
	)
	_build_volumetric_sunbeams_and_motes()
	_spawn_drifting_leaves_only()
	_build_rain_curtain_and_scars_root()


func get_shared_materials() -> Dictionary:
	if _shared_mats.is_empty():
		_ensure_shaders()
		_shared_mats = _init_shared_arena_materials()
	return _shared_mats


func create_stone_paver_material(base_color: Color) -> ShaderMaterial:
	_ensure_shaders()
	var sm := ShaderMaterial.new()
	sm.shader = _stone_paver_shader
	sm.set_shader_parameter("base_stone", base_color)
	sm.set_shader_parameter("arch_shadow_mask", 0.0)
	_stone_materials.append(sm)
	return sm


func add_river_water_plane(parent: Node3D, size_xz: Vector2, pos: Vector3, node_name := "MountainRiverWater") -> MeshInstance3D:
	_ensure_shaders()
	var river_mesh := PlaneMesh.new()
	river_mesh.size = size_xz
	river_mesh.subdivide_width = 56
	river_mesh.subdivide_depth = 36
	var river_mat := ShaderMaterial.new()
	river_mat.shader = _mountain_river_shader
	_stone_materials.append(river_mat)
	var river_inst := _add_mesh(parent, river_mesh, river_mat, pos)
	river_inst.name = node_name
	river_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return river_inst


func add_lantern_omni_light(world_pos: Vector3) -> void:
	_add_eaves_lantern_light(world_pos)


func add_lantern_post(parent: Node3D, base_pos: Vector3, lan_tpl: MeshInstance3D, tas_tpl: MeshInstance3D, face_dir_x := 1.0) -> void:
	_build_freestanding_lantern_post(parent, base_pos, get_shared_materials(), lan_tpl, tas_tpl, face_dir_x)


func add_hanging_palace_lantern(parent: Node3D, local_pos: Vector3, lan_tpl: MeshInstance3D, tas_tpl: MeshInstance3D) -> void:
	var mats := get_shared_materials()
	_mount_hex_palace_lantern(parent, local_pos, lan_tpl, tas_tpl, mats["arch_mats"])


func populate_sanctuary_flora_and_vista(
	craft_root: Node3D,
	bamboo_spots: Array[Dictionary],
	pine_spots: Array[Dictionary],
	maple_spots: Array[Dictionary],
	grass_zones: Array[Dictionary],
	flora_spots: Array[Dictionary],
	rock_spots: Array[Dictionary],
	cloud_spots: Array[Dictionary],
	peak_spots: Array[Dictionary]
) -> void:
	_populate_sanctuary_botanicals_and_vista(
		craft_root, get_shared_materials(),
		bamboo_spots, pine_spots, maple_spots, grass_zones,
		flora_spots, rock_spots, cloud_spots, peak_spots
	)
	set_weather_preset(_weather_preset)


func create_pbr_stone_material(albedo_tex: Texture2D, normal_tex: Texture2D, normal_strength := 0.85, _tint := Color.WHITE) -> ShaderMaterial:
	_ensure_shaders()
	var sm := ShaderMaterial.new()
	sm.shader = _pbr_bluestone_shader
	sm.set_shader_parameter("albedo_tex", albedo_tex)
	sm.set_shader_parameter("normal_tex", normal_tex)
	sm.set_shader_parameter("normal_strength", normal_strength)
	sm.set_shader_parameter("arch_shadow_mask", 0.0)
	_stone_materials.append(sm)
	return sm


func create_pbr_roof_material(albedo_tex: Texture2D, normal_tex: Texture2D, tint := Color.WHITE) -> ShaderMaterial:
	_ensure_shaders()
	var rm := ShaderMaterial.new()
	rm.shader = _pbr_celadon_roof_shader
	rm.set_shader_parameter("albedo_tex", albedo_tex)
	rm.set_shader_parameter("normal_tex", normal_tex)
	rm.set_shader_parameter("tint_mult", tint)
	_roof_and_wall_materials.append(rm)
	return rm


func create_river_water_material() -> ShaderMaterial:
	_ensure_shaders()
	var wm := ShaderMaterial.new()
	wm.shader = _mountain_river_shader
	_stone_materials.append(wm)
	return wm


func create_cloud_sea_material(tint := Color(0.92, 0.96, 0.98, 0.56)) -> ShaderMaterial:
	_ensure_shaders()
	var cm := ShaderMaterial.new()
	cm.shader = _cloud_sea_shader
	cm.set_shader_parameter("cloud_tint", tint)
	_roof_and_wall_materials.append(cm)
	return cm


func get_window_paper_material() -> Material:
	if _window_paper_mat == null:
		get_shared_materials()
	return _window_paper_mat


func get_lantern_silk_material() -> Material:
	if _lantern_silk_mat == null:
		get_shared_materials()
	return _lantern_silk_mat


func get_shared_botanicals_scene() -> PackedScene:
	return GLB_BOTANICALS


func get_shared_arch_props_scene() -> PackedScene:
	return GLB_ARCH_PROPS


func reset_dynamic_scenic_lights_and_materials() -> void:
	for gl in _eaves_lights:
		if is_instance_valid(gl):
			gl.queue_free()
	_eaves_lights.clear()
	_eaves_light_bases.clear()
	_lantern_pendulums.clear()
	_soaring_cranes.clear()
	_butterflies.clear()
	_stone_materials.clear()
	_roof_and_wall_materials.clear()
	_foliage_materials.clear()
	_vista_materials.clear()
	_shared_mats.clear()


