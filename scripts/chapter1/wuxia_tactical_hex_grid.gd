extends Node3D
class_name WuxiaTacticalHexGrid

## 《侠客风云传》(Tale of Wuxia) Style 3D Courtyard Tactical Hex Grid:
##  - Crisp bevelled outer hex borders + smooth inward-fading translucent inner-glow rims
##    that preserve the carved stone courtyard mortar underneath!
##  - Tile Visual States:
##      1. ACTIVE_GREEN   : Luminous emerald-lime border + wide translucent green inner-glow (acting fighter)
##      2. MOVE_GOLD      : Luminous golden-yellow border + warm amber inner-glow (hover / dash / knockback cell)
##      3. AOE_CRIMSON    : Crisp dark-cinnabar hex outline honeycomb (martial skill's AoE range footprint)
##      4. AOE_HIT        : Cinnabar border + glowing red inner-rim (enemy targets inside AoE footprint)
##      5. ALLY_IDLE      : Subtle jade ring under standing allies
##      6. ENEMY_IDLE     : Subtle rust-crimson ring under standing rivals
##      7. BOARD_SUBTLE   : Faint carved-ink stone hex seams across walkable courtyard tiles

const HEX_RADIUS := 0.70
const HEX_WIDTH := HEX_RADIUS * 1.7320508

# Odd-r offset hex neighbors in clockwise order: E(0), SE(1), SW(2), W(3), NW(4), NE(5)
const EVEN_DIRS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 1),
	Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1),
]
const ODD_DIRS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1),
	Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, -1),
]

## Environment-adapted hex grid palettes for each battleground ground & lighting mood
const ENVIRONMENT_GRID_THEMES: Dictionary = {
	"stage_pine_cliff": {
		"groove_dark": Color(0.09, 0.15, 0.11, 0.44),
		"bevel_light": Color(0.76, 0.90, 0.78, 0.24),
		"floor_wash": Color(0.45, 0.58, 0.48, 0.055),
		"keyline_dark": Color(0.07, 0.11, 0.08, 0.80),
		"gold_rim": Color(1.0, 0.91, 0.34, 0.94),
		"gold_glow": Color(0.95, 0.78, 0.18, 1.0),
		"active_rim": Color(0.46, 1.0, 0.36, 0.97),
		"active_glow": Color(0.28, 0.92, 0.24, 1.0),
		"ally_ring": Color(0.38, 0.88, 0.45, 0.58),
		"ally_glow": Color(0.28, 0.82, 0.36, 1.0),
		"enemy_ring": Color(0.84, 0.28, 0.24, 0.56),
		"enemy_glow": Color(0.72, 0.20, 0.18, 1.0),
		"crimson_outer": Color(0.22, 0.03, 0.04, 0.92),
		"crimson_line": Color(0.60, 0.10, 0.11, 0.90),
	},
	"stage_wentian_altar": {
		"groove_dark": Color(0.24, 0.13, 0.07, 0.48),
		"bevel_light": Color(1.0, 0.80, 0.44, 0.28),
		"floor_wash": Color(0.86, 0.56, 0.28, 0.065),
		"keyline_dark": Color(0.20, 0.10, 0.05, 0.84),
		"gold_rim": Color(1.0, 0.95, 0.56, 0.96),
		"gold_glow": Color(0.95, 0.76, 0.24, 1.0),
		"active_rim": Color(0.42, 0.98, 0.52, 0.97),
		"active_glow": Color(0.24, 0.86, 0.42, 1.0),
		"ally_ring": Color(0.38, 0.90, 0.54, 0.62),
		"ally_glow": Color(0.26, 0.80, 0.44, 1.0),
		"enemy_ring": Color(0.88, 0.24, 0.18, 0.62),
		"enemy_glow": Color(0.76, 0.16, 0.12, 1.0),
		"crimson_outer": Color(0.26, 0.04, 0.03, 0.94),
		"crimson_line": Color(0.68, 0.12, 0.10, 0.92),
	},
	"stage_chengdu_wanli": {
		"groove_dark": Color(0.04, 0.08, 0.14, 0.52),
		"bevel_light": Color(0.98, 0.76, 0.42, 0.30),
		"floor_wash": Color(0.26, 0.48, 0.68, 0.075),
		"keyline_dark": Color(0.03, 0.06, 0.11, 0.86),
		"gold_rim": Color(1.0, 0.86, 0.36, 0.96),
		"gold_glow": Color(0.96, 0.68, 0.18, 1.0),
		"active_rim": Color(0.40, 1.0, 0.68, 0.97),
		"active_glow": Color(0.20, 0.88, 0.58, 1.0),
		"ally_ring": Color(0.36, 0.94, 0.68, 0.62),
		"ally_glow": Color(0.22, 0.82, 0.56, 1.0),
		"enemy_ring": Color(0.94, 0.34, 0.26, 0.62),
		"enemy_glow": Color(0.84, 0.22, 0.18, 1.0),
		"crimson_outer": Color(0.20, 0.03, 0.06, 0.92),
		"crimson_line": Color(0.72, 0.14, 0.16, 0.90),
	},
	"stage_hangzhou_westlake": {
		"groove_dark": Color(0.14, 0.24, 0.23, 0.48),
		"bevel_light": Color(0.46, 0.66, 0.62, 0.26),
		"floor_wash": Color(0.32, 0.54, 0.50, 0.065),
		"keyline_dark": Color(0.10, 0.18, 0.17, 0.88),
		"gold_rim": Color(0.86, 0.60, 0.10, 0.95),
		"gold_glow": Color(0.78, 0.50, 0.08, 1.0),
		"active_rim": Color(0.16, 0.74, 0.34, 0.96),
		"active_glow": Color(0.12, 0.64, 0.28, 1.0),
		"ally_ring": Color(0.18, 0.66, 0.42, 0.68),
		"ally_glow": Color(0.12, 0.56, 0.34, 1.0),
		"enemy_ring": Color(0.76, 0.18, 0.18, 0.68),
		"enemy_glow": Color(0.66, 0.14, 0.14, 1.0),
		"crimson_outer": Color(0.24, 0.04, 0.05, 0.94),
		"crimson_line": Color(0.62, 0.10, 0.12, 0.92),
	},
	"stage_cangxuan_altar": {
		"groove_dark": Color(0.05, 0.08, 0.15, 0.50),
		"bevel_light": Color(0.76, 0.88, 1.0, 0.28),
		"floor_wash": Color(0.38, 0.56, 0.76, 0.075),
		"keyline_dark": Color(0.04, 0.06, 0.12, 0.86),
		"gold_rim": Color(0.98, 0.88, 0.46, 0.95),
		"gold_glow": Color(0.88, 0.72, 0.24, 1.0),
		"active_rim": Color(0.46, 0.98, 0.64, 0.97),
		"active_glow": Color(0.26, 0.86, 0.54, 1.0),
		"ally_ring": Color(0.44, 0.90, 0.76, 0.62),
		"ally_glow": Color(0.28, 0.80, 0.66, 1.0),
		"enemy_ring": Color(0.92, 0.32, 0.30, 0.62),
		"enemy_glow": Color(0.80, 0.22, 0.22, 1.0),
		"crimson_outer": Color(0.18, 0.03, 0.06, 0.92),
		"crimson_line": Color(0.66, 0.12, 0.18, 0.90),
	},
	"stage_tingyu_rain": {
		"groove_dark": Color(0.06, 0.10, 0.14, 0.38),
		"bevel_light": Color(0.68, 0.82, 0.94, 0.18),
		"floor_wash": Color(0.30, 0.48, 0.64, 0.045),
		"keyline_dark": Color(0.05, 0.08, 0.12, 0.82),
		"gold_rim": Color(1.0, 0.89, 0.38, 0.95),
		"gold_glow": Color(0.94, 0.74, 0.20, 1.0),
		"active_rim": Color(0.44, 0.98, 0.54, 0.97),
		"active_glow": Color(0.24, 0.88, 0.42, 1.0),
		"ally_ring": Color(0.38, 0.88, 0.58, 0.58),
		"ally_glow": Color(0.28, 0.80, 0.48, 1.0),
		"enemy_ring": Color(0.86, 0.30, 0.26, 0.56),
		"enemy_glow": Color(0.76, 0.22, 0.18, 1.0),
		"crimson_outer": Color(0.22, 0.03, 0.05, 0.92),
		"crimson_line": Color(0.62, 0.11, 0.12, 0.90),
	},
	"stage_bamboo_pavilion": {
		"groove_dark": Color(0.11, 0.20, 0.13, 0.48),
		"bevel_light": Color(0.56, 0.78, 0.58, 0.24),
		"floor_wash": Color(0.32, 0.52, 0.36, 0.06),
		"keyline_dark": Color(0.08, 0.14, 0.09, 0.86),
		"gold_rim": Color(0.92, 0.70, 0.14, 0.96),
		"gold_glow": Color(0.84, 0.58, 0.10, 1.0),
		"active_rim": Color(0.24, 0.84, 0.36, 0.97),
		"active_glow": Color(0.16, 0.72, 0.26, 1.0),
		"ally_ring": Color(0.26, 0.76, 0.38, 0.64),
		"ally_glow": Color(0.18, 0.66, 0.28, 1.0),
		"enemy_ring": Color(0.82, 0.22, 0.20, 0.62),
		"enemy_glow": Color(0.70, 0.16, 0.14, 1.0),
		"crimson_outer": Color(0.24, 0.03, 0.04, 0.94),
		"crimson_line": Color(0.60, 0.10, 0.10, 0.90),
	},
	"stage_herb_valley": {
		"groove_dark": Color(0.12, 0.22, 0.18, 0.48),
		"bevel_light": Color(0.50, 0.74, 0.64, 0.24),
		"floor_wash": Color(0.32, 0.56, 0.46, 0.06),
		"keyline_dark": Color(0.08, 0.15, 0.12, 0.86),
		"gold_rim": Color(0.90, 0.66, 0.12, 0.96),
		"gold_glow": Color(0.82, 0.56, 0.10, 1.0),
		"active_rim": Color(0.22, 0.82, 0.48, 0.97),
		"active_glow": Color(0.14, 0.70, 0.38, 1.0),
		"ally_ring": Color(0.24, 0.74, 0.52, 0.64),
		"ally_glow": Color(0.16, 0.64, 0.42, 1.0),
		"enemy_ring": Color(0.82, 0.22, 0.20, 0.62),
		"enemy_glow": Color(0.70, 0.16, 0.14, 1.0),
		"crimson_outer": Color(0.24, 0.03, 0.04, 0.94),
		"crimson_line": Color(0.60, 0.10, 0.10, 0.90),
	},
	"stage_market_street": {
		"groove_dark": Color(0.16, 0.11, 0.08, 0.38),
		"bevel_light": Color(0.96, 0.78, 0.52, 0.18),
		"floor_wash": Color(0.68, 0.46, 0.26, 0.045),
		"keyline_dark": Color(0.14, 0.09, 0.06, 0.82),
		"gold_rim": Color(1.0, 0.92, 0.40, 0.95),
		"gold_glow": Color(0.96, 0.76, 0.22, 1.0),
		"active_rim": Color(0.46, 1.0, 0.42, 0.97),
		"active_glow": Color(0.26, 0.90, 0.28, 1.0),
		"ally_ring": Color(0.40, 0.88, 0.46, 0.58),
		"ally_glow": Color(0.28, 0.82, 0.36, 1.0),
		"enemy_ring": Color(0.88, 0.26, 0.22, 0.58),
		"enemy_glow": Color(0.76, 0.18, 0.16, 1.0),
		"crimson_outer": Color(0.24, 0.03, 0.04, 0.92),
		"crimson_line": Color(0.62, 0.10, 0.10, 0.88),
	},
	"stage_qingcheng_gate": {
		"groove_dark": Color(0.14, 0.10, 0.09, 0.38),
		"bevel_light": Color(0.92, 0.76, 0.62, 0.17),
		"floor_wash": Color(0.60, 0.44, 0.34, 0.045),
		"keyline_dark": Color(0.12, 0.08, 0.07, 0.82),
		"gold_rim": Color(1.0, 0.91, 0.38, 0.94),
		"gold_glow": Color(0.95, 0.76, 0.20, 1.0),
		"active_rim": Color(0.46, 1.0, 0.40, 0.97),
		"active_glow": Color(0.28, 0.90, 0.26, 1.0),
		"ally_ring": Color(0.38, 0.88, 0.45, 0.56),
		"ally_glow": Color(0.28, 0.82, 0.36, 1.0),
		"enemy_ring": Color(0.86, 0.28, 0.22, 0.56),
		"enemy_glow": Color(0.74, 0.20, 0.16, 1.0),
		"crimson_outer": Color(0.22, 0.03, 0.04, 0.92),
		"crimson_line": Color(0.60, 0.10, 0.10, 0.88),
	},
	"stage_autumn_arena": {
		"groove_dark": Color(0.24, 0.16, 0.07, 0.50),
		"bevel_light": Color(0.86, 0.64, 0.30, 0.26),
		"floor_wash": Color(0.68, 0.48, 0.20, 0.06),
		"keyline_dark": Color(0.18, 0.11, 0.05, 0.88),
		"gold_rim": Color(0.88, 0.54, 0.08, 0.96),
		"gold_glow": Color(0.78, 0.44, 0.06, 1.0),
		"active_rim": Color(0.18, 0.76, 0.28, 0.97),
		"active_glow": Color(0.12, 0.64, 0.20, 1.0),
		"ally_ring": Color(0.20, 0.70, 0.32, 0.64),
		"ally_glow": Color(0.14, 0.60, 0.24, 1.0),
		"enemy_ring": Color(0.80, 0.18, 0.16, 0.66),
		"enemy_glow": Color(0.70, 0.14, 0.12, 1.0),
		"crimson_outer": Color(0.24, 0.04, 0.04, 0.94),
		"crimson_line": Color(0.64, 0.10, 0.10, 0.90),
	},
	"stage_century_music_square": {
		"groove_dark": Color(0.16, 0.20, 0.18, 0.42),
		"bevel_light": Color(0.90, 0.94, 0.90, 0.22),
		"floor_wash": Color(0.78, 0.86, 0.82, 0.045),
		"keyline_dark": Color(0.14, 0.18, 0.16, 0.84),
		"gold_rim": Color(0.92, 0.68, 0.16, 0.96),
		"gold_glow": Color(0.82, 0.56, 0.10, 1.0),
		"active_rim": Color(0.18, 0.74, 0.56, 0.97),
		"active_glow": Color(0.12, 0.62, 0.46, 1.0),
		"ally_ring": Color(0.20, 0.72, 0.52, 0.62),
		"ally_glow": Color(0.14, 0.60, 0.42, 1.0),
		"enemy_ring": Color(0.82, 0.24, 0.20, 0.64),
		"enemy_glow": Color(0.72, 0.18, 0.14, 1.0),
		"crimson_outer": Color(0.24, 0.04, 0.05, 0.92),
		"crimson_line": Color(0.64, 0.12, 0.12, 0.88),
	},
	"stage_tianheng_summit": {
		"groove_dark": Color(0.20, 0.15, 0.09, 0.46),
		"bevel_light": Color(0.94, 0.82, 0.54, 0.24),
		"floor_wash": Color(0.72, 0.58, 0.34, 0.055),
		"keyline_dark": Color(0.16, 0.12, 0.07, 0.86),
		"gold_rim": Color(0.98, 0.76, 0.24, 0.96),
		"gold_glow": Color(0.88, 0.60, 0.12, 1.0),
		"active_rim": Color(0.32, 0.90, 0.66, 0.97),
		"active_glow": Color(0.20, 0.78, 0.52, 1.0),
		"ally_ring": Color(0.30, 0.82, 0.58, 0.62),
		"ally_glow": Color(0.20, 0.70, 0.46, 1.0),
		"enemy_ring": Color(0.86, 0.24, 0.18, 0.64),
		"enemy_glow": Color(0.76, 0.16, 0.12, 1.0),
		"crimson_outer": Color(0.24, 0.04, 0.04, 0.94),
		"crimson_line": Color(0.66, 0.12, 0.12, 0.90),
	},
	"stage_north_pass_snow": {
		"groove_dark": Color(0.10, 0.15, 0.22, 0.48),
		"bevel_light": Color(0.86, 0.92, 0.98, 0.24),
		"floor_wash": Color(0.62, 0.74, 0.86, 0.055),
		"keyline_dark": Color(0.08, 0.12, 0.18, 0.86),
		"gold_rim": Color(1.0, 0.68, 0.30, 0.96),
		"gold_glow": Color(0.90, 0.50, 0.16, 1.0),
		"active_rim": Color(0.40, 0.88, 1.0, 0.97),
		"active_glow": Color(0.22, 0.74, 0.92, 1.0),
		"ally_ring": Color(0.36, 0.82, 0.96, 0.62),
		"ally_glow": Color(0.24, 0.68, 0.84, 1.0),
		"enemy_ring": Color(0.88, 0.24, 0.20, 0.66),
		"enemy_glow": Color(0.76, 0.16, 0.14, 1.0),
		"crimson_outer": Color(0.24, 0.04, 0.05, 0.94),
		"crimson_line": Color(0.66, 0.12, 0.14, 0.90),
	},
	# --- 蜀山新增 5 景 ---
	"stage_shushan_cangjing": {
		"groove_dark": Color(0.14, 0.14, 0.10, 0.44),
		"bevel_light": Color(0.92, 0.86, 0.62, 0.24),
		"floor_wash": Color(0.58, 0.56, 0.42, 0.055),
		"keyline_dark": Color(0.11, 0.10, 0.08, 0.82),
		"gold_rim": Color(0.98, 0.84, 0.30, 0.95),
		"gold_glow": Color(0.90, 0.72, 0.18, 1.0),
		"active_rim": Color(0.32, 0.90, 0.62, 0.97),
		"active_glow": Color(0.20, 0.78, 0.48, 1.0),
		"ally_ring": Color(0.28, 0.78, 0.52, 0.62),
		"ally_glow": Color(0.18, 0.66, 0.42, 1.0),
		"enemy_ring": Color(0.84, 0.26, 0.20, 0.62),
		"enemy_glow": Color(0.72, 0.18, 0.14, 1.0),
		"crimson_outer": Color(0.22, 0.04, 0.04, 0.92),
		"crimson_line": Color(0.62, 0.12, 0.11, 0.90),
	},
	"stage_shushan_jianzhong": {
		"groove_dark": Color(0.20, 0.12, 0.09, 0.48),
		"bevel_light": Color(0.98, 0.74, 0.44, 0.26),
		"floor_wash": Color(0.76, 0.48, 0.28, 0.06),
		"keyline_dark": Color(0.16, 0.09, 0.07, 0.85),
		"gold_rim": Color(1.0, 0.82, 0.34, 0.96),
		"gold_glow": Color(0.94, 0.64, 0.16, 1.0),
		"active_rim": Color(0.42, 0.92, 0.82, 0.97),
		"active_glow": Color(0.24, 0.78, 0.68, 1.0),
		"ally_ring": Color(0.36, 0.84, 0.72, 0.62),
		"ally_glow": Color(0.24, 0.72, 0.60, 1.0),
		"enemy_ring": Color(0.90, 0.28, 0.20, 0.64),
		"enemy_glow": Color(0.78, 0.18, 0.14, 1.0),
		"crimson_outer": Color(0.24, 0.04, 0.03, 0.94),
		"crimson_line": Color(0.68, 0.12, 0.10, 0.92),
	},
	"stage_shushan_waterfall": {
		"groove_dark": Color(0.08, 0.18, 0.19, 0.44),
		"bevel_light": Color(0.68, 0.92, 0.90, 0.24),
		"floor_wash": Color(0.32, 0.62, 0.60, 0.055),
		"keyline_dark": Color(0.06, 0.14, 0.15, 0.82),
		"gold_rim": Color(0.96, 0.88, 0.38, 0.95),
		"gold_glow": Color(0.88, 0.74, 0.20, 1.0),
		"active_rim": Color(0.36, 0.96, 0.84, 0.97),
		"active_glow": Color(0.20, 0.82, 0.70, 1.0),
		"ally_ring": Color(0.28, 0.86, 0.74, 0.62),
		"ally_glow": Color(0.18, 0.72, 0.60, 1.0),
		"enemy_ring": Color(0.86, 0.28, 0.26, 0.62),
		"enemy_glow": Color(0.74, 0.18, 0.18, 1.0),
		"crimson_outer": Color(0.20, 0.04, 0.05, 0.92),
		"crimson_line": Color(0.62, 0.12, 0.14, 0.90),
	},
	"stage_shushan_snow_peak": {
		"groove_dark": Color(0.07, 0.11, 0.20, 0.50),
		"bevel_light": Color(0.82, 0.92, 1.0, 0.28),
		"floor_wash": Color(0.46, 0.64, 0.88, 0.065),
		"keyline_dark": Color(0.05, 0.09, 0.16, 0.86),
		"gold_rim": Color(1.0, 0.82, 0.42, 0.96),
		"gold_glow": Color(0.92, 0.66, 0.22, 1.0),
		"active_rim": Color(0.48, 0.90, 1.0, 0.97),
		"active_glow": Color(0.26, 0.74, 0.94, 1.0),
		"ally_ring": Color(0.44, 0.86, 0.98, 0.64),
		"ally_glow": Color(0.28, 0.72, 0.88, 1.0),
		"enemy_ring": Color(0.92, 0.30, 0.26, 0.64),
		"enemy_glow": Color(0.80, 0.20, 0.18, 1.0),
		"crimson_outer": Color(0.22, 0.03, 0.05, 0.94),
		"crimson_line": Color(0.66, 0.12, 0.16, 0.90),
	},
	"stage_shushan_alchemy": {
		"groove_dark": Color(0.22, 0.12, 0.09, 0.48),
		"bevel_light": Color(0.98, 0.74, 0.48, 0.26),
		"floor_wash": Color(0.78, 0.46, 0.30, 0.06),
		"keyline_dark": Color(0.18, 0.09, 0.07, 0.84),
		"gold_rim": Color(1.0, 0.80, 0.32, 0.96),
		"gold_glow": Color(0.94, 0.62, 0.14, 1.0),
		"active_rim": Color(0.56, 0.94, 0.48, 0.97),
		"active_glow": Color(0.36, 0.82, 0.30, 1.0),
		"ally_ring": Color(0.42, 0.86, 0.56, 0.62),
		"ally_glow": Color(0.28, 0.74, 0.44, 1.0),
		"enemy_ring": Color(0.90, 0.26, 0.22, 0.64),
		"enemy_glow": Color(0.78, 0.16, 0.14, 1.0),
		"crimson_outer": Color(0.24, 0.04, 0.04, 0.94),
		"crimson_line": Color(0.68, 0.12, 0.12, 0.92),
	},
	# --- 成都新增 5 景 ---
	"stage_chengdu_brocade": {
		"groove_dark": Color(0.18, 0.11, 0.12, 0.46),
		"bevel_light": Color(0.96, 0.80, 0.68, 0.24),
		"floor_wash": Color(0.72, 0.48, 0.46, 0.055),
		"keyline_dark": Color(0.14, 0.08, 0.09, 0.84),
		"gold_rim": Color(0.98, 0.82, 0.28, 0.96),
		"gold_glow": Color(0.90, 0.66, 0.14, 1.0),
		"active_rim": Color(0.30, 0.86, 0.58, 0.97),
		"active_glow": Color(0.18, 0.74, 0.44, 1.0),
		"ally_ring": Color(0.28, 0.78, 0.54, 0.62),
		"ally_glow": Color(0.18, 0.66, 0.42, 1.0),
		"enemy_ring": Color(0.86, 0.24, 0.24, 0.64),
		"enemy_glow": Color(0.74, 0.16, 0.16, 1.0),
		"crimson_outer": Color(0.24, 0.04, 0.05, 0.94),
		"crimson_line": Color(0.66, 0.12, 0.14, 0.90),
	},
	"stage_chengdu_wuhou": {
		"groove_dark": Color(0.18, 0.10, 0.09, 0.46),
		"bevel_light": Color(0.90, 0.72, 0.54, 0.22),
		"floor_wash": Color(0.64, 0.40, 0.30, 0.05),
		"keyline_dark": Color(0.14, 0.08, 0.07, 0.84),
		"gold_rim": Color(1.0, 0.86, 0.36, 0.96),
		"gold_glow": Color(0.92, 0.70, 0.18, 1.0),
		"active_rim": Color(0.38, 0.94, 0.54, 0.97),
		"active_glow": Color(0.22, 0.82, 0.40, 1.0),
		"ally_ring": Color(0.34, 0.84, 0.50, 0.62),
		"ally_glow": Color(0.22, 0.72, 0.38, 1.0),
		"enemy_ring": Color(0.88, 0.24, 0.20, 0.64),
		"enemy_glow": Color(0.76, 0.16, 0.14, 1.0),
		"crimson_outer": Color(0.24, 0.03, 0.04, 0.94),
		"crimson_line": Color(0.64, 0.11, 0.11, 0.90),
	},
	"stage_chengdu_caotang": {
		"groove_dark": Color(0.12, 0.19, 0.12, 0.46),
		"bevel_light": Color(0.64, 0.84, 0.58, 0.24),
		"floor_wash": Color(0.38, 0.56, 0.36, 0.055),
		"keyline_dark": Color(0.09, 0.14, 0.09, 0.85),
		"gold_rim": Color(0.94, 0.76, 0.18, 0.96),
		"gold_glow": Color(0.84, 0.62, 0.10, 1.0),
		"active_rim": Color(0.26, 0.86, 0.40, 0.97),
		"active_glow": Color(0.16, 0.72, 0.28, 1.0),
		"ally_ring": Color(0.26, 0.76, 0.42, 0.64),
		"ally_glow": Color(0.18, 0.64, 0.32, 1.0),
		"enemy_ring": Color(0.82, 0.24, 0.20, 0.62),
		"enemy_glow": Color(0.70, 0.16, 0.14, 1.0),
		"crimson_outer": Color(0.24, 0.03, 0.04, 0.94),
		"crimson_line": Color(0.60, 0.10, 0.10, 0.90),
	},
	"stage_chengdu_qingyang": {
		"groove_dark": Color(0.17, 0.15, 0.10, 0.46),
		"bevel_light": Color(0.94, 0.86, 0.58, 0.24),
		"floor_wash": Color(0.68, 0.60, 0.38, 0.055),
		"keyline_dark": Color(0.13, 0.12, 0.08, 0.84),
		"gold_rim": Color(0.98, 0.82, 0.26, 0.96),
		"gold_glow": Color(0.88, 0.68, 0.14, 1.0),
		"active_rim": Color(0.32, 0.90, 0.64, 0.97),
		"active_glow": Color(0.20, 0.78, 0.50, 1.0),
		"ally_ring": Color(0.28, 0.80, 0.56, 0.62),
		"ally_glow": Color(0.18, 0.68, 0.44, 1.0),
		"enemy_ring": Color(0.86, 0.26, 0.20, 0.64),
		"enemy_glow": Color(0.74, 0.18, 0.14, 1.0),
		"crimson_outer": Color(0.24, 0.04, 0.04, 0.94),
		"crimson_line": Color(0.64, 0.12, 0.11, 0.90),
	},
	"stage_chengdu_xuetao": {
		"groove_dark": Color(0.08, 0.10, 0.16, 0.48),
		"bevel_light": Color(0.96, 0.74, 0.76, 0.24),
		"floor_wash": Color(0.46, 0.42, 0.58, 0.065),
		"keyline_dark": Color(0.06, 0.07, 0.12, 0.86),
		"gold_rim": Color(1.0, 0.86, 0.42, 0.96),
		"gold_glow": Color(0.94, 0.68, 0.20, 1.0),
		"active_rim": Color(0.46, 0.98, 0.78, 0.97),
		"active_glow": Color(0.24, 0.86, 0.66, 1.0),
		"ally_ring": Color(0.42, 0.90, 0.74, 0.62),
		"ally_glow": Color(0.26, 0.78, 0.62, 1.0),
		"enemy_ring": Color(0.94, 0.34, 0.32, 0.64),
		"enemy_glow": Color(0.82, 0.22, 0.22, 1.0),
		"crimson_outer": Color(0.22, 0.03, 0.06, 0.94),
		"crimson_line": Color(0.70, 0.14, 0.18, 0.90),
	},
	# --- 杭州新增 5 景 ---
	"stage_hangzhou_lotus_yard": {
		"groove_dark": Color(0.11, 0.21, 0.18, 0.46),
		"bevel_light": Color(0.84, 0.92, 0.84, 0.24),
		"floor_wash": Color(0.38, 0.60, 0.52, 0.055),
		"keyline_dark": Color(0.08, 0.16, 0.14, 0.86),
		"gold_rim": Color(0.92, 0.68, 0.16, 0.95),
		"gold_glow": Color(0.82, 0.56, 0.10, 1.0),
		"active_rim": Color(0.22, 0.82, 0.46, 0.96),
		"active_glow": Color(0.14, 0.68, 0.34, 1.0),
		"ally_ring": Color(0.22, 0.74, 0.48, 0.66),
		"ally_glow": Color(0.14, 0.62, 0.38, 1.0),
		"enemy_ring": Color(0.82, 0.22, 0.24, 0.64),
		"enemy_glow": Color(0.70, 0.16, 0.18, 1.0),
		"crimson_outer": Color(0.24, 0.04, 0.05, 0.94),
		"crimson_line": Color(0.64, 0.12, 0.14, 0.90),
	},
	"stage_hangzhou_autumn_moon": {
		"groove_dark": Color(0.06, 0.10, 0.18, 0.50),
		"bevel_light": Color(0.80, 0.90, 1.0, 0.28),
		"floor_wash": Color(0.42, 0.58, 0.80, 0.065),
		"keyline_dark": Color(0.04, 0.08, 0.14, 0.86),
		"gold_rim": Color(1.0, 0.90, 0.50, 0.96),
		"gold_glow": Color(0.92, 0.76, 0.24, 1.0),
		"active_rim": Color(0.48, 0.96, 0.82, 0.97),
		"active_glow": Color(0.26, 0.82, 0.70, 1.0),
		"ally_ring": Color(0.42, 0.88, 0.82, 0.64),
		"ally_glow": Color(0.26, 0.76, 0.70, 1.0),
		"enemy_ring": Color(0.92, 0.32, 0.30, 0.64),
		"enemy_glow": Color(0.80, 0.20, 0.20, 1.0),
		"crimson_outer": Color(0.20, 0.03, 0.06, 0.94),
		"crimson_line": Color(0.68, 0.12, 0.16, 0.90),
	},
	"stage_hangzhou_huagang": {
		"groove_dark": Color(0.18, 0.14, 0.11, 0.46),
		"bevel_light": Color(0.94, 0.72, 0.52, 0.22),
		"floor_wash": Color(0.66, 0.44, 0.34, 0.055),
		"keyline_dark": Color(0.14, 0.10, 0.08, 0.84),
		"gold_rim": Color(0.96, 0.74, 0.18, 0.96),
		"gold_glow": Color(0.86, 0.60, 0.10, 1.0),
		"active_rim": Color(0.24, 0.82, 0.56, 0.96),
		"active_glow": Color(0.14, 0.70, 0.44, 1.0),
		"ally_ring": Color(0.24, 0.76, 0.52, 0.64),
		"ally_glow": Color(0.16, 0.64, 0.40, 1.0),
		"enemy_ring": Color(0.86, 0.22, 0.18, 0.64),
		"enemy_glow": Color(0.74, 0.16, 0.14, 1.0),
		"crimson_outer": Color(0.24, 0.04, 0.04, 0.94),
		"crimson_line": Color(0.66, 0.12, 0.11, 0.90),
	},
	"stage_hangzhou_leifeng": {
		"groove_dark": Color(0.22, 0.13, 0.08, 0.48),
		"bevel_light": Color(1.0, 0.78, 0.44, 0.26),
		"floor_wash": Color(0.80, 0.50, 0.26, 0.06),
		"keyline_dark": Color(0.18, 0.10, 0.06, 0.85),
		"gold_rim": Color(1.0, 0.84, 0.30, 0.96),
		"gold_glow": Color(0.94, 0.68, 0.14, 1.0),
		"active_rim": Color(0.36, 0.92, 0.58, 0.97),
		"active_glow": Color(0.20, 0.78, 0.44, 1.0),
		"ally_ring": Color(0.32, 0.82, 0.52, 0.62),
		"ally_glow": Color(0.20, 0.70, 0.40, 1.0),
		"enemy_ring": Color(0.88, 0.24, 0.18, 0.64),
		"enemy_glow": Color(0.76, 0.16, 0.12, 1.0),
		"crimson_outer": Color(0.26, 0.04, 0.03, 0.94),
		"crimson_line": Color(0.68, 0.12, 0.10, 0.92),
	},
	"stage_hangzhou_three_pools": {
		"groove_dark": Color(0.05, 0.09, 0.16, 0.50),
		"bevel_light": Color(0.96, 0.84, 0.56, 0.26),
		"floor_wash": Color(0.34, 0.52, 0.72, 0.065),
		"keyline_dark": Color(0.04, 0.07, 0.13, 0.86),
		"gold_rim": Color(1.0, 0.86, 0.38, 0.96),
		"gold_glow": Color(0.94, 0.68, 0.18, 1.0),
		"active_rim": Color(0.46, 0.96, 0.84, 0.97),
		"active_glow": Color(0.24, 0.82, 0.70, 1.0),
		"ally_ring": Color(0.40, 0.88, 0.78, 0.64),
		"ally_glow": Color(0.26, 0.76, 0.66, 1.0),
		"enemy_ring": Color(0.94, 0.32, 0.28, 0.64),
		"enemy_glow": Color(0.82, 0.20, 0.18, 1.0),
		"crimson_outer": Color(0.20, 0.03, 0.06, 0.94),
		"crimson_line": Color(0.68, 0.12, 0.16, 0.90),
	},
}

var _board_size := Vector2i(6, 5)
var _obstacles: Array[Vector2i] = []
var _env_theme_id: String = "stage_pine_cliff"
var _painted_plate_mode: bool = false
var _century_park_inlay_mode: bool = false

var _base_mesh_inst: MeshInstance3D
var _base_imm: ImmediateMesh
var _base_mat: StandardMaterial3D

var _overlay_mesh_inst: MeshInstance3D
var _overlay_imm: ImmediateMesh
var _overlay_mat: StandardMaterial3D

var _active_cells: Array[Vector2i] = []
var _gold_cells: Array[Vector2i] = []
var _aoe_cells: Array[Vector2i] = []
var _hit_cells: Array[Vector2i] = []
var _threat_cells: Array[Vector2i] = []
var _locked_cells: Array[Vector2i] = []
var _banner_cells: Array[Vector2i] = []
var _ally_cells: Array[Vector2i] = []
var _enemy_cells: Array[Vector2i] = []
var _hover_cell := Vector2i(-1, -1)
var _unit_facings: Dictionary = {}
var _hazard_cells: Dictionary = {}
var _terrain_cells: Array[Vector2i] = []
var _terrain_color := Color("#7ef2d4")
var _edge_hazard_enabled: bool = false
var _edge_hazard_color: Color = Color("#64d2ff")

var _pulse_time := 0.0
var _dirty := true


func setup(board_size: Vector2i, obstacles: Array[Vector2i]) -> void:
	_board_size = board_size
	_obstacles = obstacles.duplicate()
	_build_materials_and_meshes()
	_rebuild_base_board()
	_dirty = true


func set_environment_theme(stage_id: String, painted_plate := false) -> void:
	var resolved := stage_id if ENVIRONMENT_GRID_THEMES.has(stage_id) else "stage_pine_cliff"
	if _env_theme_id == resolved and _painted_plate_mode == painted_plate and _base_imm != null:
		return
	_env_theme_id = resolved
	_painted_plate_mode = painted_plate
	_rebuild_base_board()
	_dirty = true


func set_century_park_inlay_mode(enabled: bool) -> void:
	if _century_park_inlay_mode == enabled and _base_imm != null:
		return
	_century_park_inlay_mode = enabled
	_rebuild_base_board()
	_dirty = true


func is_century_park_inlay_mode() -> bool:
	return _century_park_inlay_mode


func set_scenic_inlay_mode(enabled: bool) -> void:
	set_century_park_inlay_mode(enabled)


func is_scenic_inlay_mode() -> bool:
	return _century_park_inlay_mode


func get_environment_theme_id() -> String:
	return _env_theme_id


func _active_env_theme() -> Dictionary:
	return ENVIRONMENT_GRID_THEMES.get(_env_theme_id, ENVIRONMENT_GRID_THEMES["stage_pine_cliff"]) as Dictionary


func _build_materials_and_meshes() -> void:
	_base_mat = StandardMaterial3D.new()
	_base_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_base_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_base_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_base_mat.vertex_color_use_as_albedo = true
	_base_mat.no_depth_test = false
	_base_mat.render_priority = -3

	_base_imm = ImmediateMesh.new()
	_base_mesh_inst = MeshInstance3D.new()
	_base_mesh_inst.name = "WuxiaBaseHexBoard"
	_base_mesh_inst.mesh = _base_imm
	_base_mesh_inst.material_override = _base_mat
	_base_mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_base_mesh_inst)

	_overlay_mat = StandardMaterial3D.new()
	_overlay_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_overlay_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_overlay_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_overlay_mat.vertex_color_use_as_albedo = true
	_overlay_mat.no_depth_test = false
	_overlay_mat.render_priority = -2

	_overlay_imm = ImmediateMesh.new()
	_overlay_mesh_inst = MeshInstance3D.new()
	_overlay_mesh_inst.name = "WuxiaTacticalHexHighlights"
	_overlay_mesh_inst.mesh = _overlay_imm
	_overlay_mesh_inst.material_override = _overlay_mat
	_overlay_mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_overlay_mesh_inst)


func _process(delta: float) -> void:
	if not visible:
		return
	_pulse_time += delta
	if not _hazard_cells.is_empty():
		var expired: Array[Vector2i] = []
		for cell_var: Variant in _hazard_cells.keys():
			var hc := cell_var as Vector2i
			var hdata: Dictionary = _hazard_cells[hc]
			var rem := float(hdata.get("ttl", 99.0)) - delta
			if rem <= 0.0:
				expired.append(hc)
			else:
				hdata["ttl"] = rem
		for ex in expired:
			_hazard_cells.erase(ex)
			_dirty = true
	# Animate subtle breathing glow when tactical highlights, terrain runes, or hazards are visible
	if _dirty or not _active_cells.is_empty() or not _gold_cells.is_empty() or not _locked_cells.is_empty() or _hover_cell.x >= 0 or not _hit_cells.is_empty() or not _hazard_cells.is_empty() or not _terrain_cells.is_empty():
		_rebuild_overlay()
		_dirty = false


func cell_to_world(cell: Vector2i) -> Vector3:
	var center := Vector2(_board_size - Vector2i.ONE) * 0.5
	return Vector3(
		(float(cell.x) + float(cell.y % 2) * 0.5 - center.x - 0.25) * HEX_WIDTH,
		0.0,
		(float(cell.y) - center.y) * HEX_RADIUS * 1.5
	)


func world_to_nearest_cell(world_pos: Vector3) -> Vector2i:
	var best := Vector2i(0, 0)
	var best_d2 := INF
	for r in _board_size.y:
		for c in _board_size.x:
			var cand := Vector2i(c, r)
			var wp := cell_to_world(cand)
			var dx := world_pos.x - wp.x
			var dz := world_pos.z - wp.z
			var d2 := dx * dx + dz * dz
			if d2 < best_d2:
				best_d2 = d2
				best = cand
	return best


func is_walkable(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= _board_size.x or cell.y >= _board_size.y:
		return false
	return cell not in _obstacles


func is_in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < _board_size.x and cell.y < _board_size.y


func step_cell(cell: Vector2i, dir_idx: int) -> Vector2i:
	var d := posmod(dir_idx, 6)
	var table := ODD_DIRS if (cell.y % 2 != 0) else EVEN_DIRS
	return cell + table[d]


func neighbors_in_bounds(cell: Vector2i, exclude_obstacles := false) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d in 6:
		var n := step_cell(cell, d)
		if is_in_bounds(n) and (not exclude_obstacles or n not in _obstacles):
			out.append(n)
	return out


func best_dir_toward(from_cell: Vector2i, to_cell: Vector2i) -> int:
	var delta := cell_to_world(to_cell) - cell_to_world(from_cell)
	if delta.length_squared() < 0.0001:
		return 0
	var ang := atan2(delta.z, delta.x)
	# Dir angles: 0:0deg, 1:60deg, 2:120deg, 3:180deg, 4:-120deg, 5:-60deg
	var best_d := 0
	var best_dot := -2.0
	var dir_v := Vector2(delta.x, delta.z).normalized()
	for d in 6:
		var rad := deg_to_rad(float(d) * 60.0)
		var dv := Vector2(cos(rad), sin(rad))
		var dp := dir_v.dot(dv)
		if dp > best_dot:
			best_dot = dp
			best_d = d
	return best_d


func ray_cells(origin: Vector2i, dir_idx: int, length: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var cur := origin
	for _i in length:
		cur = step_cell(cur, dir_idx)
		if is_in_bounds(cur) and cur not in _obstacles:
			out.append(cur)
	return out


func fan_cells(origin: Vector2i, main_dir: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for offset in [-1, 0, 1]:
		var c := step_cell(origin, main_dir + offset)
		if is_in_bounds(c) and c not in _obstacles:
			out.append(c)
	return out


func cluster_7_cells(center: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if is_in_bounds(center) and center not in _obstacles:
		out.append(center)
	for n in neighbors_in_bounds(center, true):
		out.append(n)
	return out


## Finds best melee hex adjacent to `target_cell` on the side of `attacker_cell`
func melee_approach_cell(attacker_cell: Vector2i, target_cell: Vector2i, blocked_units: Array[Vector2i] = []) -> Vector2i:
	var attacker_wp := cell_to_world(attacker_cell)
	var best := attacker_cell
	var best_score := INF
	for n in neighbors_in_bounds(target_cell, true):
		if n == attacker_cell:
			return attacker_cell
		if n in blocked_units:
			continue
		var d := cell_to_world(n).distance_squared_to(attacker_wp)
		if d < best_score:
			best_score = d
			best = n
	return best


## Finds the hex on the far side BEHIND `target_cell` along the attack direction
func behind_target_cell(from_cell: Vector2i, target_cell: Vector2i, blocked_units: Array[Vector2i] = []) -> Vector2i:
	var dir_idx := best_dir_toward(from_cell, target_cell)
	for offset in [0, 1, -1]:
		var cand := step_cell(target_cell, dir_idx + offset)
		if is_walkable(cand) and cand not in blocked_units:
			return cand
	return target_cell


## Computes the exact 《侠客风云传》 tactical hex preview / cast state for any move!
func compute_move_tactical_footprint(
	actor_cell: Vector2i,
	target_cells: Array[Vector2i],
	effect: String,
	move_id: String,
	occupied_cells: Array[Vector2i] = []
) -> Dictionary:
	var primary_target := target_cells[0] if not target_cells.is_empty() else step_cell(actor_cell, 0)
	var main_dir := best_dir_toward(actor_cell, primary_target)
	var aoe: Array[Vector2i] = []
	var hits: Array[Vector2i] = []
	var gold: Array[Vector2i] = []
	var stand_cell := actor_cell

	if move_id == "staff_sky_crack":
		stand_cell = melee_approach_cell(actor_cell, primary_target, occupied_cells)
		if stand_cell != actor_cell:
			gold.append(stand_cell)
		aoe = cluster_7_cells(primary_target)
		hits.append(primary_target)
	elif effect == "lunge":
		var land := behind_target_cell(actor_cell, primary_target, occupied_cells)
		if land != primary_target:
			gold.append(land)
		aoe = ray_cells(actor_cell, main_dir, 3)
		if primary_target not in aoe:
			aoe.append(primary_target)
		hits.append(primary_target)
	elif effect == "pierce":
		aoe = ray_cells(actor_cell, main_dir, 3)
		if primary_target not in aoe:
			aoe.append(primary_target)
		hits.append(primary_target)
	elif effect == "sweep":
		if move_id == "staff_whirl_sweep":
			stand_cell = Vector2i(2, 2) if is_walkable(Vector2i(2, 2)) else melee_approach_cell(actor_cell, primary_target, occupied_cells)
			if stand_cell != actor_cell:
				gold.append(stand_cell)
			aoe = neighbors_in_bounds(stand_cell, true)
		else:
			stand_cell = melee_approach_cell(actor_cell, primary_target, occupied_cells)
			if stand_cell != actor_cell:
				gold.append(stand_cell)
			var sweep_dir := best_dir_toward(stand_cell, primary_target)
			aoe = fan_cells(stand_cell, sweep_dir)
		for tc in target_cells:
			if tc not in aoe:
				aoe.append(tc)
			hits.append(tc)
	elif effect == "push":
		stand_cell = melee_approach_cell(actor_cell, primary_target, occupied_cells)
		if stand_cell != actor_cell:
			gold.append(stand_cell)
		var push_dir := best_dir_toward(stand_cell, primary_target)
		aoe = fan_cells(stand_cell, push_dir)
		hits.append(primary_target)
		var knock_cell := behind_target_cell(stand_cell, primary_target, occupied_cells)
		if knock_cell != primary_target and knock_cell not in gold:
			gold.append(knock_cell)
	elif effect == "flurry":
		stand_cell = melee_approach_cell(actor_cell, primary_target, occupied_cells)
		var cross_cell := behind_target_cell(stand_cell, primary_target, occupied_cells)
		if stand_cell != actor_cell:
			gold.append(stand_cell)
		if cross_cell != primary_target and cross_cell not in gold:
			gold.append(cross_cell)
		aoe = neighbors_in_bounds(primary_target, true)
		aoe.append(primary_target)
		hits.append(primary_target)
	elif effect in ["myriad_swords", "frost_blossom", "thunder_fall", "dual_taiji"]:
		for tc in target_cells:
			for c in cluster_7_cells(tc):
				if c not in aoe:
					aoe.append(c)
			hits.append(tc)
	else:
		stand_cell = melee_approach_cell(actor_cell, primary_target, occupied_cells)
		if stand_cell != actor_cell:
			gold.append(stand_cell)
		aoe = neighbors_in_bounds(stand_cell, true)
		if primary_target not in aoe:
			aoe.append(primary_target)
		hits.append(primary_target)

	return {
		"active": [actor_cell],
		"stand_cell": stand_cell,
		"gold": gold,
		"aoe": aoe,
		"hits": hits,
	}


func set_tactical_state(
	active_cells: Array[Vector2i],
	gold_cells: Array[Vector2i],
	aoe_cells: Array[Vector2i],
	hit_cells: Array[Vector2i],
	ally_cells: Array[Vector2i] = [],
	enemy_cells: Array[Vector2i] = []
) -> void:
	_active_cells = active_cells.duplicate()
	_gold_cells = gold_cells.duplicate()
	_aoe_cells = aoe_cells.duplicate()
	_hit_cells = hit_cells.duplicate()
	_ally_cells = ally_cells.duplicate()
	_enemy_cells = enemy_cells.duplicate()
	_dirty = true


func set_hover_cell(cell: Vector2i) -> void:
	if _hover_cell == cell:
		return
	_hover_cell = cell
	_dirty = true


func set_threat_cells(cells: Array[Vector2i]) -> void:
	_threat_cells = cells.duplicate()
	_dirty = true


func set_locked_cells(cells: Array[Vector2i]) -> void:
	_locked_cells = cells.duplicate()
	_dirty = true


func get_locked_cells() -> Array[Vector2i]:
	return _locked_cells.duplicate()


func set_banner_cells(cells: Array[Vector2i]) -> void:
	_banner_cells = cells.duplicate()
	_dirty = true


func get_banner_cells() -> Array[Vector2i]:
	return _banner_cells.duplicate()


func set_unit_facings(facings_map: Dictionary) -> void:
	_unit_facings = facings_map.duplicate()
	_dirty = true


func set_terrain_hazard(cell: Vector2i, hazard_type: String, ttl_sec := 12.0) -> void:
	if not is_walkable(cell):
		return
	_hazard_cells[cell] = {"type": hazard_type, "ttl": ttl_sec}
	_dirty = true


func clear_terrain_hazards() -> void:
	_hazard_cells.clear()
	_dirty = true


func hazard_at(cell: Vector2i) -> String:
	if _hazard_cells.has(cell):
		var d: Dictionary = _hazard_cells[cell]
		return str(d.get("type", ""))
	return ""


func set_terrain_cells(cells: Array[Vector2i], color := Color("#7ef2d4")) -> void:
	_terrain_cells.clear()
	for c: Vector2i in cells:
		if is_walkable(c):
			_terrain_cells.append(c)
	_terrain_color = color
	_dirty = true


func set_edge_hazard_mode(enabled: bool, color := Color("#64d2ff")) -> void:
	if _edge_hazard_enabled == enabled and _edge_hazard_color.is_equal_approx(color):
		return
	_edge_hazard_enabled = enabled
	_edge_hazard_color = color
	_rebuild_base_board()
	_dirty = true


func get_terrain_cells() -> Array[Vector2i]:
	return _terrain_cells.duplicate()


func clear_tactical_highlights(ally_cells: Array[Vector2i] = [], enemy_cells: Array[Vector2i] = []) -> void:
	_active_cells.clear()
	_gold_cells.clear()
	_aoe_cells.clear()
	_hit_cells.clear()
	_threat_cells.clear()
	_locked_cells.clear()
	_banner_cells.clear()
	_ally_cells = ally_cells.duplicate()
	_enemy_cells = enemy_cells.duplicate()
	_dirty = true


func _hex_corner(center: Vector3, idx: int, scale_r := 1.0) -> Vector3:
	var angle := deg_to_rad(30.0 + float(idx % 6) * 60.0)
	var r := HEX_RADIUS * scale_r
	return Vector3(center.x + cos(angle) * r, center.y, center.z + sin(angle) * r)


func _emit_quad(imm: ImmediateMesh, a0: Vector3, b0: Vector3, a1: Vector3, b1: Vector3, col_outer: Color, col_inner: Color) -> void:
	imm.surface_set_color(col_outer)
	imm.surface_add_vertex(a0)
	imm.surface_set_color(col_outer)
	imm.surface_add_vertex(b0)
	imm.surface_set_color(col_inner)
	imm.surface_add_vertex(a1)

	imm.surface_set_color(col_inner)
	imm.surface_add_vertex(a1)
	imm.surface_set_color(col_outer)
	imm.surface_add_vertex(b0)
	imm.surface_set_color(col_inner)
	imm.surface_add_vertex(b1)


## Draws an authentic 《侠客风云传》 jade / spun-gold inner-glow hex:
## crisp outer dark-keyline + flowing Qi-shimmer luminous border + smooth inward-fading jade glow + 6 corner studs!
func _draw_inner_glow_hex(
	imm: ImmediateMesh,
	cell: Vector2i,
	y_lift: float,
	border_bright: Color,
	glow_color: Color,
	glow_alpha: float,
	inner_ratio := 0.64
) -> void:
	var c := cell_to_world(cell) + Vector3(0.0, y_lift, 0.0)
	var theme := _active_env_theme()
	var keyline_col: Color = theme.get("keyline_dark", Color(0.06, 0.09, 0.08, 0.78)) as Color
	var eff_inner := inner_ratio
	var center_alpha_mult := 0.03
	if _century_park_inlay_mode:
		keyline_col.a *= 0.45
		eff_inner = maxf(inner_ratio, 0.85)
		center_alpha_mult = 0.0
	var center_col := Color(glow_color.r, glow_color.g, glow_color.b, glow_alpha * center_alpha_mult)

	for i in 6:
		var flow_a := 0.86 + 0.22 * sin(_pulse_time * 3.6 - float(i) * 1.0472)
		var flow_b := 0.86 + 0.22 * sin(_pulse_time * 3.6 - float(i + 1) * 1.0472)
		var b_col_a := Color(minf(1.0, border_bright.r * flow_a), minf(1.0, border_bright.g * flow_a), minf(1.0, border_bright.b * flow_a), border_bright.a)
		var b_col_b := Color(minf(1.0, border_bright.r * flow_b), minf(1.0, border_bright.g * flow_b), minf(1.0, border_bright.b * flow_b), border_bright.a)
		var crest_col := Color(minf(1.0, border_bright.r * 1.12), minf(1.0, border_bright.g * 1.12), minf(1.0, border_bright.b * 1.12), border_bright.a)
		var rim_in := Color(glow_color.r, glow_color.g, glow_color.b, glow_alpha)
		var fade_in := Color(glow_color.r, glow_color.g, glow_color.b, 0.0 if _century_park_inlay_mode else glow_alpha * 0.05)

		var p_key_a := _hex_corner(c, i, 0.972)
		var p_key_b := _hex_corner(c, i + 1, 0.972)
		var p_out_a := _hex_corner(c, i, 0.952)
		var p_out_b := _hex_corner(c, i + 1, 0.952)
		var p_mid_a := _hex_corner(c, i, 0.922)
		var p_mid_b := _hex_corner(c, i + 1, 0.922)
		var p_rim_a := _hex_corner(c, i, 0.888)
		var p_rim_b := _hex_corner(c, i + 1, 0.888)
		var p_glow_a := _hex_corner(c, i, eff_inner)
		var p_glow_b := _hex_corner(c, i + 1, eff_inner)

		# 1. Crisp outer dark seam separating adjacent hexes
		_emit_quad(imm, p_key_a, p_key_b, p_out_a, p_out_b, keyline_col, b_col_a)
		# 2. Double-beveled luminous jade/gold crest (triggers subtle silk-bloom!)
		_emit_quad(imm, p_out_a, p_out_b, p_mid_a, p_mid_b, b_col_a, crest_col)
		_emit_quad(imm, p_mid_a, p_mid_b, p_rim_a, p_rim_b, crest_col, b_col_b)
		# 3. Smooth inward-fading translucent inner-glow band!
		_emit_quad(imm, p_rim_a, p_rim_b, p_glow_a, p_glow_b, rim_in, fade_in)
		# 4. Ultra-light center wash (stone slab texture remains 98% visible!)
		imm.surface_set_color(center_col)
		imm.surface_add_vertex(c)
		imm.surface_set_color(fade_in)
		imm.surface_add_vertex(p_glow_a)
		imm.surface_set_color(fade_in)
		imm.surface_add_vertex(p_glow_b)

		# 5. Crisp 6-corner Auspicious Jade/Gold Diamond Studs (六角阵眼灵珠) on bright active/gold hexes!
		if glow_alpha >= 0.40:
			var cn := _hex_corner(c, i, 0.922)
			var dir_in := (c - cn).normalized()
			var dir_tan := Vector3(-dir_in.z, 0.0, dir_in.x)
			var stud_r := 0.042
			var s0 := cn + dir_in * stud_r
			var s1 := cn + dir_tan * stud_r
			var s2 := cn - dir_in * stud_r
			var s3 := cn - dir_tan * stud_r
			var stud_bright := Color(1.0, 0.99, 0.90, border_bright.a)
			imm.surface_set_color(stud_bright)
			imm.surface_add_vertex(s0)
			imm.surface_set_color(crest_col)
			imm.surface_add_vertex(s1)
			imm.surface_set_color(stud_bright)
			imm.surface_add_vertex(s2)
			imm.surface_set_color(stud_bright)
			imm.surface_add_vertex(s0)
			imm.surface_set_color(stud_bright)
			imm.surface_add_vertex(s2)
			imm.surface_set_color(crest_col)
			imm.surface_add_vertex(s3)


## Draws 《侠客风云传》 connected dark-crimson AoE range hex outline (no muddy center fill!)
func _draw_crimson_range_hex(imm: ImmediateMesh, cell: Vector2i, y_lift: float, is_hit_target: bool, pulse: float) -> void:
	if is_hit_target:
		_draw_inner_glow_hex(
			imm,
			cell,
			y_lift + 0.003,
			Color(0.96, 0.24, 0.22, 0.95),
			Color(0.86, 0.14, 0.14, 1.0),
			0.44 + 0.08 * pulse,
			0.66
		)
		return
	var c := cell_to_world(cell) + Vector3(0.0, y_lift, 0.0)
	var theme := _active_env_theme()
	var outer_dark: Color = theme.get("crimson_outer", Color(0.22, 0.03, 0.04, 0.92)) as Color
	var crimson_line: Color = theme.get("crimson_line", Color(0.58, 0.09, 0.10, 0.88)) as Color
	var inner_soft := Color(crimson_line.r * 0.85, crimson_line.g * 0.75, crimson_line.b * 0.75, 0.16)
	for i in 6:
		var p0_a := _hex_corner(c, i, 0.985)
		var p0_b := _hex_corner(c, i + 1, 0.985)
		var p1_a := _hex_corner(c, i, 0.958)
		var p1_b := _hex_corner(c, i + 1, 0.958)
		var p2_a := _hex_corner(c, i, 0.912)
		var p2_b := _hex_corner(c, i + 1, 0.912)
		var p3_a := _hex_corner(c, i, 0.820)
		var p3_b := _hex_corner(c, i + 1, 0.820)
		_emit_quad(imm, p0_a, p0_b, p1_a, p1_b, outer_dark, crimson_line)
		_emit_quad(imm, p1_a, p1_b, p2_a, p2_b, crimson_line, crimson_line)
		_emit_quad(imm, p2_a, p2_b, p3_a, p3_b, inner_soft, Color(inner_soft.r, inner_soft.g, inner_soft.b, 0.0))


## Draws enemy locked kill-zone cinnabar seal hex (`朱砂锁格杀招`):
## inscribed cinnabar-gold danger ring + 6 inward sword-tip barbs, keeping center stone 95% clear
## while remaining readable even inside active/reachable outer hex borders.
func _draw_locked_danger_hex(imm: ImmediateMesh, cell: Vector2i, y_lift: float, pulse: float, has_outer_ring: bool) -> void:
	var c := cell_to_world(cell) + Vector3(0.0, y_lift, 0.0)
	var p_alpha := clampf(0.84 + 0.14 * pulse, 0.65, 1.0)
	var dark_edge := Color(0.24, 0.03, 0.03, 0.86 * p_alpha)
	var vermilion := Color(1.0, 0.22, 0.14, 0.94 * p_alpha)
	var gold_tip := Color(1.0, 0.78, 0.28, 0.92 * p_alpha)
	var soft_wash := Color(0.94, 0.16, 0.12, 0.14 + 0.04 * pulse)
	for i in 6:
		if not has_outer_ring:
			var o0_a := _hex_corner(c, i, 0.968)
			var o0_b := _hex_corner(c, i + 1, 0.968)
			var o1_a := _hex_corner(c, i, 0.934)
			var o1_b := _hex_corner(c, i + 1, 0.934)
			_emit_quad(imm, o0_a, o0_b, o1_a, o1_b, dark_edge, vermilion)
		var r0_a := _hex_corner(c, i, 0.842)
		var r0_b := _hex_corner(c, i + 1, 0.842)
		var r1_a := _hex_corner(c, i, 0.804)
		var r1_b := _hex_corner(c, i + 1, 0.804)
		var r2_a := _hex_corner(c, i, 0.720)
		var r2_b := _hex_corner(c, i + 1, 0.720)
		_emit_quad(imm, r0_a, r0_b, r1_a, r1_b, vermilion, gold_tip)
		_emit_quad(imm, r1_a, r1_b, r2_a, r2_b, soft_wash, Color(soft_wash.r, soft_wash.g, soft_wash.b, 0.0))
		# Inward cinnabar-gold danger barb at each corner
		var cn := _hex_corner(c, i, 0.822)
		var dir_in := (c - cn).normalized()
		var dir_tan := Vector3(-dir_in.z, 0.0, dir_in.x)
		var tip := cn + dir_in * 0.135
		var w_l := cn + dir_tan * 0.048
		var w_r := cn - dir_tan * 0.048
		imm.surface_set_color(gold_tip)
		imm.surface_add_vertex(tip)
		imm.surface_set_color(vermilion)
		imm.surface_add_vertex(w_l)
		imm.surface_set_color(vermilion)
		imm.surface_add_vertex(w_r)


func _rebuild_base_board() -> void:
	if _base_imm == null:
		return
	_base_imm.clear_surfaces()
	_base_imm.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var theme := _active_env_theme()
	var theme_groove: Color = theme.get("groove_dark", Color(0.11, 0.12, 0.10, 0.30)) as Color
	var theme_bevel: Color = theme.get("bevel_light", Color(0.82, 0.86, 0.78, 0.13)) as Color
	var inlay_or_plate := _century_park_inlay_mode or _painted_plate_mode
	var groove_dark: Color = Color(theme_groove.r, theme_groove.g, theme_groove.b, 0.28) if inlay_or_plate else theme_groove
	var bevel_light: Color = Color(theme_bevel.r, theme_bevel.g, theme_bevel.b, 0.30) if inlay_or_plate else theme_bevel
	var floor_wash: Color = theme.get("floor_wash", Color(0.50, 0.54, 0.48, 0.03)) as Color
	var wash_alpha := 0.035 if inlay_or_plate else floor_wash.a
	var wash_center := Color(floor_wash.r, floor_wash.g, floor_wash.b, wash_alpha * 0.65)
	var wash_edge := Color(floor_wash.r, floor_wash.g, floor_wash.b, wash_alpha)
	var r_outer := 0.990 if _painted_plate_mode else 0.986
	var r_mid := 0.962 if _century_park_inlay_mode else (0.946 if _painted_plate_mode else 0.958)
	var r_in := 0.934 if _century_park_inlay_mode else (0.908 if _painted_plate_mode else 0.938)
	var walkable_wps: Array[Vector3] = []
	if _edge_hazard_enabled:
		for wr in _board_size.y:
			for wc in _board_size.x:
				var wcell := Vector2i(wc, wr)
				if wcell not in _obstacles:
					walkable_wps.append(cell_to_world(wcell))
	var edge_trim_out := Color(_edge_hazard_color.r, _edge_hazard_color.g, _edge_hazard_color.b, 0.56)
	var edge_trim_in := Color(_edge_hazard_color.r, _edge_hazard_color.g, _edge_hazard_color.b, 0.12)
	var nbr_r2 := (HEX_RADIUS * 0.75) * (HEX_RADIUS * 0.75)
	for r in _board_size.y:
		for col in _board_size.x:
			var cell := Vector2i(col, r)
			if cell in _obstacles:
				continue
			var c := cell_to_world(cell) + Vector3(0.0, 0.024, 0.0)
			for i in 6:
				var a0 := _hex_corner(c, i, r_outer)
				var b0 := _hex_corner(c, i + 1, r_outer)
				var a1 := _hex_corner(c, i, r_mid)
				var b1 := _hex_corner(c, i + 1, r_mid)
				var a2 := _hex_corner(c, i, r_in)
				var b2 := _hex_corner(c, i + 1, r_in)
				_emit_quad(_base_imm, a0, b0, a1, b1, groove_dark, groove_dark)
				_emit_quad(_base_imm, a1, b1, a2, b2, bevel_light, wash_edge)
				if _edge_hazard_enabled:
					var mid_dir := (a0 + b0) * 0.5 - c
					var probe := Vector3(c.x + mid_dir.x * 2.0, 0.0, c.z + mid_dir.z * 2.0)
					var has_walkable_nbr := false
					for wwp: Vector3 in walkable_wps:
						if wwp.distance_squared_to(probe) < nbr_r2:
							has_walkable_nbr = true
							break
					if not has_walkable_nbr:
						var ea := _hex_corner(c, i, 0.942) + Vector3(0.0, 0.002, 0.0)
						var eb := _hex_corner(c, i + 1, 0.942) + Vector3(0.0, 0.002, 0.0)
						var eia := _hex_corner(c, i, 0.892) + Vector3(0.0, 0.002, 0.0)
						var eib := _hex_corner(c, i + 1, 0.892) + Vector3(0.0, 0.002, 0.0)
						_emit_quad(_base_imm, ea, eb, eia, eib, edge_trim_out, edge_trim_in)
				if _century_park_inlay_mode:
					var cn := _hex_corner(c, i, r_mid)
					var dir_in := (c - cn).normalized()
					var dir_tan := Vector3(-dir_in.z, 0.0, dir_in.x)
					var stud_r := 0.025
					var s0 := cn + dir_in * stud_r
					var s1 := cn + dir_tan * stud_r
					var s2 := cn - dir_in * stud_r
					var s3 := cn - dir_tan * stud_r
					var theme_edge: Color = theme.get("edge_hi", theme_bevel) as Color
					var stud_c := Color(theme_edge.r, theme_edge.g, theme_edge.b, 0.28)
					var stud_f := Color(theme_bevel.r, theme_bevel.g, theme_bevel.b, 0.15)
					_base_imm.surface_set_color(stud_c)
					_base_imm.surface_add_vertex(s0)
					_base_imm.surface_set_color(stud_f)
					_base_imm.surface_add_vertex(s1)
					_base_imm.surface_set_color(stud_c)
					_base_imm.surface_add_vertex(s2)
					_base_imm.surface_set_color(stud_c)
					_base_imm.surface_add_vertex(s0)
					_base_imm.surface_set_color(stud_c)
					_base_imm.surface_add_vertex(s2)
					_base_imm.surface_set_color(stud_f)
					_base_imm.surface_add_vertex(s3)
					_base_imm.surface_set_color(wash_center)
					_base_imm.surface_add_vertex(c)
					_base_imm.surface_set_color(wash_edge)
					_base_imm.surface_add_vertex(a2)
					_base_imm.surface_set_color(wash_edge)
					_base_imm.surface_add_vertex(b2)
				else:
					_base_imm.surface_set_color(wash_center)
					_base_imm.surface_add_vertex(c)
					_base_imm.surface_set_color(wash_edge)
					_base_imm.surface_add_vertex(a2)
					_base_imm.surface_set_color(wash_edge)
					_base_imm.surface_add_vertex(b2)
	_base_imm.surface_end()


func _draw_facing_chevron(imm: ImmediateMesh, cell: Vector2i, dir_xz: Vector2, is_ally: bool, y_lift: float) -> void:
	if dir_xz.length_squared() < 0.001:
		return
	var fwd := dir_xz.normalized()
	var side := Vector2(-fwd.y, fwd.x)
	var center := cell_to_world(cell) + Vector3(0.0, y_lift, 0.0)
	var tip := center + Vector3(fwd.x * 0.56, 0.0, fwd.y * 0.56)
	var base_c := center + Vector3(fwd.x * 0.39, 0.0, fwd.y * 0.39)
	var wing_l := center + Vector3(fwd.x * 0.33 + side.x * 0.19, 0.0, fwd.y * 0.33 + side.y * 0.19)
	var wing_r := center + Vector3(fwd.x * 0.33 - side.x * 0.19, 0.0, fwd.y * 0.33 - side.y * 0.19)
	var chev_col := Color(0.72, 1.0, 0.78, 0.92) if is_ally else Color(1.0, 0.72, 0.42, 0.90)
	var fade_col := Color(chev_col.r, chev_col.g, chev_col.b, 0.32)

	imm.surface_set_color(chev_col)
	imm.surface_add_vertex(tip)
	imm.surface_set_color(fade_col)
	imm.surface_add_vertex(wing_l)
	imm.surface_set_color(chev_col)
	imm.surface_add_vertex(base_c)

	imm.surface_set_color(chev_col)
	imm.surface_add_vertex(tip)
	imm.surface_set_color(chev_col)
	imm.surface_add_vertex(base_c)
	imm.surface_set_color(fade_col)
	imm.surface_add_vertex(wing_r)


## Draws a Song-dynasty spun-gold formation eye emblem (`阵眼`) under the enemy banner bearer.
func _draw_enemy_banner_hex(imm: ImmediateMesh, cell: Vector2i, y_lift: float, pulse: float) -> void:
	var c := cell_to_world(cell) + Vector3(0.0, y_lift, 0.0)
	var p_a := clampf(0.92 + 0.08 * pulse, 0.82, 1.0)
	var gold_out := Color(1.0, 0.82, 0.22, 0.98 * p_a)
	var gold_in := Color(1.0, 0.95, 0.62, 0.94 * p_a)
	var gold_soft := Color(1.0, 0.80, 0.24, 0.34 + 0.10 * pulse)
	var gold_dark := Color(0.36, 0.20, 0.02, 0.92 * p_a)
	for i in 6:
		# Outer warm-gold double ring (clearly above idle rings & distinct from red cinnabar locks)
		var o0_a := _hex_corner(c, i, 0.975)
		var o0_b := _hex_corner(c, i + 1, 0.975)
		var o1_a := _hex_corner(c, i, 0.925)
		var o1_b := _hex_corner(c, i + 1, 0.925)
		var o2_a := _hex_corner(c, i, 0.835)
		var o2_b := _hex_corner(c, i + 1, 0.835)
		_emit_quad(imm, o0_a, o0_b, o1_a, o1_b, gold_dark, gold_out)
		_emit_quad(imm, o1_a, o1_b, o2_a, o2_b, gold_in, gold_soft)
		# Inner pulsing array-eye ring
		var r0_a := _hex_corner(c, i, 0.610)
		var r0_b := _hex_corner(c, i + 1, 0.610)
		var r1_a := _hex_corner(c, i, 0.515)
		var r1_b := _hex_corner(c, i + 1, 0.515)
		_emit_quad(imm, r0_a, r0_b, r1_a, r1_b, gold_in, Color(gold_soft.r, gold_soft.g, gold_soft.b, 0.08))
		# Six cardinal golden diamond spokes at r = 0.72 (both sides safe)
		var mid := _hex_corner(c, i, 0.72)
		var dir_in := (c - mid).normalized()
		var dir_tan := Vector3(-dir_in.z, 0.0, dir_in.x)
		var tip_in := mid + dir_in * 0.115
		var tip_out := mid - dir_in * 0.095
		var w_l := mid + dir_tan * 0.058
		var w_r := mid - dir_tan * 0.058
		imm.surface_set_color(gold_in)
		imm.surface_add_vertex(tip_in)
		imm.surface_set_color(gold_out)
		imm.surface_add_vertex(w_r)
		imm.surface_set_color(gold_out)
		imm.surface_add_vertex(w_l)
		imm.surface_set_color(gold_out)
		imm.surface_add_vertex(tip_out)
		imm.surface_set_color(gold_out)
		imm.surface_add_vertex(w_l)
		imm.surface_set_color(gold_out)
		imm.surface_add_vertex(w_r)


func _rebuild_overlay() -> void:
	if _overlay_imm == null:
		return
	_overlay_imm.clear_surfaces()

	var has_any := (
		not _active_cells.is_empty()
		or not _gold_cells.is_empty()
		or not _aoe_cells.is_empty()
		or not _hit_cells.is_empty()
		or not _threat_cells.is_empty()
		or not _locked_cells.is_empty()
		or not _banner_cells.is_empty()
		or not _ally_cells.is_empty()
		or not _enemy_cells.is_empty()
		or not _hazard_cells.is_empty()
		or not _terrain_cells.is_empty()
		or is_walkable(_hover_cell)
	)
	if not has_any:
		return

	var pulse := sin(_pulse_time * 4.4)
	var theme := _active_env_theme()
	var ally_edge: Color = theme.get("ally_ring", Color(0.38, 0.88, 0.45, 0.55)) as Color
	var ally_glow: Color = theme.get("ally_glow", Color(0.28, 0.82, 0.36, 1.0)) as Color
	var enemy_edge: Color = theme.get("enemy_ring", Color(0.82, 0.28, 0.24, 0.52)) as Color
	var enemy_glow: Color = theme.get("enemy_glow", Color(0.72, 0.20, 0.18, 1.0)) as Color
	var gold_rim: Color = theme.get("gold_rim", Color(1.0, 0.91, 0.34, 0.94)) as Color
	var gold_glow: Color = theme.get("gold_glow", Color(0.95, 0.78, 0.18, 1.0)) as Color
	var active_rim: Color = theme.get("active_rim", Color(0.46, 1.0, 0.36, 0.97)) as Color
	var active_glow: Color = theme.get("active_glow", Color(0.28, 0.92, 0.24, 1.0)) as Color
	_overlay_imm.surface_begin(Mesh.PRIMITIVE_TRIANGLES)

	# -1. Scenic Battlefield Signature Terrain Runes (十景地形绝地格)
	for tc: Vector2i in _terrain_cells:
		if tc in _active_cells or tc in _aoe_cells or tc in _hit_cells:
			continue
		var tc_edge := Color(_terrain_color.r, _terrain_color.g, _terrain_color.b, 0.78 + 0.14 * pulse)
		var tc_in := Color(_terrain_color.r, _terrain_color.g, _terrain_color.b, 1.0)
		_draw_inner_glow_hex(_overlay_imm, tc, 0.025, tc_edge, tc_in, 0.30 + 0.07 * pulse, 0.70)
		var tc_c := cell_to_world(tc) + Vector3(0.0, 0.026, 0.0)
		var emblem_out := Color(_terrain_color.r, _terrain_color.g, _terrain_color.b, 0.44 + 0.10 * pulse)
		var emblem_in := Color(_terrain_color.r, _terrain_color.g, _terrain_color.b, 0.14)
		for ei in 6:
			var ea := _hex_corner(tc_c, ei, 0.44)
			var eb := _hex_corner(tc_c, ei + 1, 0.44)
			var eia := _hex_corner(tc_c, ei, 0.34)
			var eib := _hex_corner(tc_c, ei + 1, 0.34)
			_emit_quad(_overlay_imm, ea, eb, eia, eib, emblem_out, emblem_in)

	# 0. Persistent Tactical Terrain Hazards (寒霜冰面 / 焦雷残痕)!
	for hcell_var: Variant in _hazard_cells.keys():
		var hcell := hcell_var as Vector2i
		var hinfo: Dictionary = _hazard_cells[hcell]
		var htype := str(hinfo.get("type", ""))
		var fade_t := clampf(float(hinfo.get("ttl", 5.0)) / 1.5, 0.0, 1.0)
		if htype == "frost":
			_draw_inner_glow_hex(
				_overlay_imm,
				hcell,
				0.026,
				Color(0.56, 0.96, 1.0, 0.78 * fade_t),
				Color(0.32, 0.84, 0.98, 1.0),
				(0.34 + 0.05 * pulse) * fade_t,
				0.48
			)
		elif htype == "thunder":
			_draw_inner_glow_hex(
				_overlay_imm,
				hcell,
				0.026,
				Color(0.86, 0.62, 1.0, 0.76 * fade_t),
				Color(0.68, 0.36, 0.96, 1.0),
				(0.30 + 0.06 * pulse) * fade_t,
				0.54
			)

	# 1. Subtle idle footing rings for non-active allies & enemies
	for ac in _ally_cells:
		if ac not in _active_cells and ac not in _gold_cells and ac != _hover_cell:
			_draw_inner_glow_hex(_overlay_imm, ac, 0.028, ally_edge, ally_glow, 0.22, 0.76)
	for ec in _enemy_cells:
		if ec not in _active_cells and ec not in _hit_cells and ec not in _aoe_cells and ec != _hover_cell:
			_draw_inner_glow_hex(_overlay_imm, ec, 0.028, enemy_edge, enemy_glow, 0.18, 0.78)

	# 1.5 Hovered enemy next-turn threat perimeter (orange-crimson danger outline)
	for thr_c: Vector2i in _threat_cells:
		if thr_c in _active_cells or thr_c in _aoe_cells or thr_c in _hit_cells:
			continue
		_draw_inner_glow_hex(
			_overlay_imm,
			thr_c,
			0.030,
			Color(1.0, 0.44, 0.18, 0.86),
			Color(0.95, 0.28, 0.14, 1.0),
			0.26 + 0.06 * pulse,
			0.74
		)

	# 2. Dark-crimson AoE range honeycomb + Cinnabar hit-target inner-glow hexes!
	for rc in _aoe_cells:
		if rc in _active_cells:
			continue
		var is_hit := rc in _hit_cells
		_draw_crimson_range_hex(_overlay_imm, rc, 0.031, is_hit, pulse)
	for hc in _hit_cells:
		if hc not in _aoe_cells and hc not in _active_cells:
			_draw_crimson_range_hex(_overlay_imm, hc, 0.032, true, pulse)

	# 3. Golden-yellow movement / landing / hover inner-glow hexes!
	var gold_rim_inlay := Color(gold_rim.r, gold_rim.g, gold_rim.b, 0.68) if _century_park_inlay_mode else gold_rim
	var gold_glow_alpha := (0.17 + 0.04 * pulse) if _century_park_inlay_mode else (0.44 + 0.06 * pulse)
	for gc in _gold_cells:
		if gc not in _active_cells:
			_draw_inner_glow_hex(
				_overlay_imm,
				gc,
				0.035,
				gold_rim_inlay,
				gold_glow,
				gold_glow_alpha,
				0.78 if _century_park_inlay_mode else 0.64
			)
	if is_walkable(_hover_cell) and _hover_cell not in _active_cells and _hover_cell not in _gold_cells:
		_draw_inner_glow_hex(
			_overlay_imm,
			_hover_cell,
			0.036,
			gold_rim.lightened(0.08),
			gold_glow,
			(0.28 + 0.05 * pulse) if _century_park_inlay_mode else (0.48 + 0.06 * pulse),
			0.76 if _century_park_inlay_mode else 0.62
		)

	# 4. Active Acting Fighter Emerald-Green Inner-Glow Hex (iconic 《侠客风云传》 green hex!)
	for act_c in _active_cells:
		_draw_inner_glow_hex(
			_overlay_imm,
			act_c,
			0.038,
			active_rim,
			active_glow,
			(0.36 + 0.06 * pulse) if _century_park_inlay_mode else (0.54 + 0.07 * pulse),
			0.75 if _century_park_inlay_mode else 0.60
		)

	# 4.5. Enemy Locked Kill-Zone Cinnabar Runes (`朱砂锁格杀招` — inscribed ring stays visible even on active/gold hexes!)
	for lc: Vector2i in _locked_cells:
		if lc in _hit_cells:
			continue
		var has_outer := (lc in _active_cells) or (lc in _gold_cells) or (lc == _hover_cell)
		_draw_locked_danger_hex(_overlay_imm, lc, 0.039, pulse, has_outer)

	# 4.6. Enemy Formation Banner Bearer Emblem (`阵眼` spun-gold command ring on the stone floor!)
	for bc: Vector2i in _banner_cells:
		_draw_enemy_banner_hex(_overlay_imm, bc, 0.0415, pulse)

	# 5. Directional Facing Chevrons on every fighter's hex (shows Front Parry vs Rear Backstab)!
	for fcell_var: Variant in _unit_facings.keys():
		var fcell := fcell_var as Vector2i
		var fvec: Vector2 = _unit_facings[fcell]
		var is_ally_f := fcell in _ally_cells or fcell in _active_cells
		if fcell in _enemy_cells:
			is_ally_f = false
		_draw_facing_chevron(_overlay_imm, fcell, fvec, is_ally_f, 0.041)

	_overlay_imm.surface_end()
