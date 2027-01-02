extends Node
class_name Hd2dManualTacticsController

## 《侠客风云传》式手操回合战棋模式（全战场双模式切换）:
## - Supports toggling `[B]手操战棋` <-> `[B]自动推演` in ANY Chapter 1 battleground
## - Player Turn:
##     1. BFS Hex Movement (`move_range = 2` around obstacles & units, Emerald/Gold hex preview)
##     2. Martial Skill & Qi (`内力真气 0..100`) Management + Cooldowns + Ultimate `问天归真剑`
##     3. Live Directional AoE Honeycomb Preview (`WuxiaTacticalHexGrid`)
##     4. Tactical Positioning Multiplier: `背袭暴击 (+35%)`, `侧袭 (+15%)`, `正面招架`, & `破招断势!`
##     5. Guard Facing Orientation (`转向护背`) & Interactive Arena Mechanisms (`共鸣剑石`)
## - Enemy Turn:
##     Executes rival actions beat-by-beat with full HD-2D choreography, respecting hero guard facing.

signal manual_mode_changed(enabled: bool)
signal auto_pilot_changed(enabled: bool)
signal turn_state_changed(summary_text: String)
signal hud_changed
signal combo_cast(ally_id: String, skill_label: String, subtitle: String)
signal dramatic_cutin(mode: String, actor_id: String, title: String, subtitle: String, seal_text: String)
signal battle_banter_triggered(speaker_id: String, speaker_name: String, text: String)
signal skill_cast(actor_name: String, skill_label: String, is_hero: bool)
signal combat_mood_triggered(unit_id: String, unit_name: String, is_ally: bool, mood: String, reason: String, hold_sec: float)
signal break_impact(kind: String, target_name: String, detail: String)
signal help_guide_toggled
signal battle_settled(summary: Dictionary)
signal rematch_requested(open_build: bool)
signal restart_battle_requested
signal practice_tier_cycle_requested(next_tier_id: String)

const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const VoiceStreamer := preload("res://scripts/chapter1/wuxia_voice_streamer.gd")
const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
const AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")
const Telemetry := preload("res://scripts/chapter1/wuxia_playtest_telemetry.gd")

const STATUS_LABELS := {
	"flaw": "破绽",
	"inner": "内伤",
	"poison": "麻痹",
	"blind": "失明",
	"disarm": "卸兵",
	"charge": "聚气",
	"ward": "护体",
	"surge": "破障",
	"wet_slow": "湿缓",
}
const MO_MASK_PHASES: Array[Dictionary] = [
	{"id": "white", "name": "白面·笑面生", "short": "笑面", "desc": "高闪避 · 傀儡线换位", "hex": "#e8e4dc"},
	{"id": "red", "name": "赤面·怒目将", "short": "怒目", "desc": "青城快刃爆发 · 震退", "hex": "#d83b2d"},
	{"id": "ink", "name": "墨面·泣血鬼", "short": "泣血", "desc": "免疫背袭并反击", "hex": "#52283a"},
	{"id": "cracked", "name": "裂面·破相", "short": "破相", "desc": "变脸被打断 · 1回合眩晕", "hex": "#c99c4a"},
]

const BATTLE_BANTER_LINES: Dictionary = {
	"mo_red_mask": "莫笑生·赤面怒目：「满口仁义礼法，等朱砂糊到脸前时看谁先躲！」",
	"mo_ink_mask": "莫笑生·墨面泣血：「暗处踩过来的步法倒熟！谁教会你们挑人后背递刀的？」",
	"mo_cracked_chuxi": "莫笑生（面具碎裂）：「……清规堂那夜没说完的话，倒先被你用伞挑出来了。」",
	"xiao_seal_array": "萧止戈·归寂封剑阵：「收兵定气！若连自身私欲都按不住，拿什么挡塞外铁兵？」",
	"xiao_half_hp_tinglan": "萧止戈（沉眉点剑）：「右腕发力过猛留半寸空门——叶知闲只教过你护人，没教过你先护住自己？」",
	"north_pass_iron": "祝红缨：「关门铁链绝不能落！江砚秋、萧止戈，把这群卖关密使逼出城墙！」",
	"xuanxiao_awaken": "玄霄（星铁剑鸣）：「护体万剑剑罡已起——让我看看这把青松剑能劈开几重云海！」",
	"cangyuan_awaken": "苍玄剑主（震坛双罡）：「双石共鸣未绝！若接不住这江南百年剑意，趁早回蜀重练！」",
	"lu_chenzhou_awaken": "陆沉舟（横刀大笑）：「痛快！万里桥头好久没碰上能逼我使出十成力道的剑客了！」",
	"xie_qingqiu_awaken": "谢清秋（折扇急点）：「烟雨起势，湖风骤紧——这最后几招可得跟紧我的步法！」",
	"guantao_awaken": "余观涛（捋须沉声）：「小家伙不错嘛！既如此，师叔也不留力陪你打完这阵！」",
	"xihu_chord": "西湖琴剑客（按弦轻弹）：「琴声替风声探路，断桥之上莫教音律绕了后背！」",
	"situ_qingmo_awaken": "司徒清墨（按简长吟）：「竹简藏锋三十年，今朝便以《蜀道残谱》试你剑心！」",
	"li_cangya_awaken": "厉苍崖（横阔刃冷喝）：「断崖风冷，连古铁都在啸——接我一记裂云！」",
	"canglan_ke_awaken": "苍澜客（挽剑朗笑）：「三峡惊涛入剑锋，看你站不站得稳这湿滑石坪！」",
	"chisong_zi_awaken": "赤松子（挥杖怒喝）：「炉火正盛，药气未散——想取灵露先过我赤松这一关！」",
	"hua_qianluo_awaken": "花千络（甩出金梭）：「蜀锦染霞可不单单好看，小心我这缕金线封了你的剑路！」",
	"pei_qingci_awaken": "裴清辞（合卷轻笑）：「诗成惊风雨，剑起不沾竹——请领教草堂细雨剑！」",
	"liu_qianshang_awaken": "柳千盏（举碗朗笑）：「好剑好酒！泼洒半滴荷花酒，这一局便算老夫败！」",
	"shen_qiushui_awaken": "沈秋水（拂落丹枫）：「观鱼不惊水，出剑不留痕——跟得上红枫落速再说！」",
}
const BATTLE_BANTER_SPEAKERS: Dictionary = {
	"mo_red_mask": {"id": "boss_moxiaosheng", "name": "莫笑生"},
	"mo_ink_mask": {"id": "boss_moxiaosheng", "name": "莫笑生"},
	"mo_cracked_chuxi": {"id": "boss_moxiaosheng", "name": "莫笑生"},
	"xiao_seal_array": {"id": "boss_xiaozhige", "name": "萧止戈"},
	"xiao_half_hp_tinglan": {"id": "boss_xiaozhige", "name": "萧止戈"},
	"north_pass_iron": {"id": "hongying", "name": "祝红缨"},
	"xuanxiao_awaken": {"id": "boss_xuanxiao", "name": "玄霄"},
	"cangyuan_awaken": {"id": "ch2_cangyuan_boss", "name": "苍玄剑主"},
	"lu_chenzhou_awaken": {"id": "ch2_lu_chenzhou", "name": "陆沉舟"},
	"xie_qingqiu_awaken": {"id": "ch2_xie_qingqiu", "name": "谢清秋"},
	"guantao_awaken": {"id": "ch2_guantao_master", "name": "余观涛"},
	"xihu_chord": {"id": "xihu_flute_scholar", "name": "西湖琴剑客"},
	"situ_qingmo_awaken": {"id": "situ_qingmo", "name": "司徒清墨"},
	"li_cangya_awaken": {"id": "li_cangya", "name": "厉苍崖"},
	"canglan_ke_awaken": {"id": "canglan_ke", "name": "苍澜客"},
	"chisong_zi_awaken": {"id": "chisong_zi", "name": "赤松子"},
	"hua_qianluo_awaken": {"id": "hua_qianluo", "name": "花千络"},
	"pei_qingci_awaken": {"id": "pei_qingci", "name": "裴清辞"},
	"liu_qianshang_awaken": {"id": "liu_qianshang", "name": "柳千盏"},
	"shen_qiushui_awaken": {"id": "shen_qiushui", "name": "沈秋水"},
}

const ULTIMATE_CUTIN_SPECS: Dictionary = {
	"chuxi_umb_yanyu": {
		"title": "林楚汐 · 烟雨归荷",
		"sub": "伞骨撑起烟雨莲阵，音律风波护持同行之人。",
		"seal": "听雨",
		"accent": "#66e2b4",
		"audio": "lotus_flute_slash",
		"vol_db": 2.2,
		"hitstop": 0.035,
		"fx_mode": "ult_lotus",
	},
	"chuxi_fan_gushan": {
		"title": "林楚汐 · 孤山飞花",
		"sub": "清风折扇卷动残荷，柔劲成阵震退环围之敌。",
		"seal": "天心",
		"accent": "#66e2b4",
		"audio": "lotus_flute_slash",
		"vol_db": 2.2,
		"hitstop": 0.035,
		"fx_mode": "ult_lotus",
	},
	"hongying_spear_chihuang": {
		"title": "祝红缨 · 炽凰裂阵",
		"sub": "枪风携银杏烈火横扫前阵，一击破甲贯阵。",
		"seal": "赤卫",
		"accent": "#e05a3a",
		"audio": "crimson_flame_burst",
		"vol_db": 0.4,
		"hitstop": 0.072,
		"fx_mode": "ult_flame",
	},
	"hongying_blades_liuhuo": {
		"title": "祝红缨 · 流火旋斩",
		"sub": "双股短刀回旋疾斩，燃尽锦里夜袭重围。",
		"seal": "破阵",
		"accent": "#e05a3a",
		"audio": "crimson_flame_burst",
		"vol_db": 0.4,
		"hitstop": 0.072,
		"fx_mode": "ult_flame",
	},
	"xiao_ally_seal": {
		"title": "萧止戈 · 归寂封剑阵",
		"sub": "无锋玄铁重剑压阵，震碎诸派兵戈之气。",
		"seal": "止戈",
		"accent": "#d4a84c",
		"audio": "heavy_iron_bell",
		"vol_db": -0.6,
		"hitstop": 0.095,
		"fx_mode": "ult_iron",
	},
	"xiao_seal_array": {
		"title": "萧止戈 · 天衡归寂",
		"sub": "天衡绝顶铜符四合，百斤重剑定风尘。",
		"seal": "天衡",
		"accent": "#d4a84c",
		"audio": "seal_array_pulse",
		"vol_db": 0.2,
		"hitstop": 0.095,
		"fx_mode": "ult_iron",
	},
	"mo_ally_phantom": {
		"title": "莫笑生 · 青城幻相",
		"sub": "红丝飞舞三面齐显，以笑面幻影撕破虚妄。",
		"seal": "变脸",
		"accent": "#b84458",
		"audio": "opera_mask_gong",
		"vol_db": 0.8,
		"hitstop": 0.062,
		"fx_mode": "ult_opera",
	},
	"mo_qingcheng_phantom": {
		"title": "莫笑生 · 残戏三面",
		"sub": "青城快手融戏面幻相，戏台颠倒众生。",
		"seal": "残戏",
		"accent": "#b84458",
		"audio": "opera_mask_gong",
		"vol_db": 0.8,
		"hitstop": 0.062,
		"fx_mode": "ult_opera",
	},
}

## When true the legacy text command bar is hidden and WuxiaBattleHud drives the UI.
var use_wuxia_hud: bool = true
var _last_esc_leave_prompt_msec: int = 0
var _unit_status: Dictionary = {}
var _hidden_for_manual: Array[Control] = []

const NO_CELL := Vector2i(-1, -1)
const EVEN_DIRS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 1),
	Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1),
]
const ODD_DIRS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1),
	Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, -1),
]
const PRACTICE_ART_PAGES: Array[Dictionary] = [
	{"label": "蜀山正剑 1/3", "ids": ["songfeng_pierce", "huilan_sweep", "tiaoyue_break", "guiyuan_array"]},
	{"label": "轻功雷法 2/3", "ids": ["xieying_step", "jinglei_thunder", "taixu_ward", "songfeng_pierce"]},
	{"label": "跨派百兵 3/3", "ids": ["blade_wave", "palm_soft", "fan_ink", "guiyuan_array"]},
]

var manual_mode: bool = false
var auto_pilot_enabled: bool = false
var wentian_sword_unlocked: bool = false
var _all_arts_practice: bool = false
var _practice_art_page: int = 0
var _practice_tier_id: String = "beasts"
var _practice_tier_label: String = "兔蛇轻练"

var _view: Control
var _stage: Control
var _battle: RefCounted
var _wentian: WentianBossRules
var _build_profile: Dictionary = {}

var _toggle_btn: Button
var _cmd_panel: PanelContainer
var _hero_lbl: Label
var _qi_bar: ProgressBar
var _qi_lbl: Label
var _wait_btn: Button
var _skill_box: HFlowContainer
var _forecast_lbl: Label
var _skill_buttons: Dictionary = {}
var _elixir_buttons: Dictionary = {}

var _manual_round := 1
var _turn_phase: String = "idle" # "player_input", "animating_player", "animating_enemy"
var _hero_queue: Array[int] = []
var _active_hero: int = -1
var _hero_moved: bool = false
var _selected_skill_id: String = "basic_slash"
var _reachable_hexes: Array[Vector2i] = []
var _hovered_cell: Vector2i = NO_CELL
var _pending_confirm_cell: Vector2i = NO_CELL
var _preview_aoe: Array[Vector2i] = []
var _preview_hits: Array[Vector2i] = []
var _preview_threat: Array[Vector2i] = []
var _preview_dir_idx: int = 0
var _hero_move_origin: Vector2i = NO_CELL
var _hero_move_origin_facing: Vector2 = Vector2.RIGHT
var _hero_move_triggered_mech: bool = false
var _battle_speed: float = 0.5
var _year_bond_tier: int = 0
var _show_all_threat: bool = false
var _turn_snapshot: Dictionary = {}
var _turn_snapshot_dirty: bool = false

var _unit_qi: Dictionary = {}
var _last_bark_tick_by_unit: Dictionary = {}


func _try_play_battle_voice(clip_id: String, unit_key: String = "", force: bool = false) -> void:
	if clip_id.is_empty() or not is_instance_valid(_view):
		return
	var cur_tick := int(_battle.tick) if _battle != null else 0
	if not force and not unit_key.is_empty():
		var prev_tick := int(_last_bark_tick_by_unit.get(unit_key, -99))
		if cur_tick - prev_tick < 2:
			return
	if not unit_key.is_empty():
		_last_bark_tick_by_unit[unit_key] = cur_tick
	VoiceStreamer.play_clip(_view, clip_id, 0.5)
var _unit_facing: Dictionary = {}
var _unit_cd: Dictionary = {}
var _elixir_stock: Dictionary = {}
var _ward_turns: Dictionary = {}
var _guard_stance: Dictionary = {}
var _surge_active: bool = false
var _first_cast_done_round: bool = false
var _double_strike_done_round: bool = false
var _relic_star_used_round: bool = false
var _relic_mantle_used_battle: bool = false
var _relic_mirror_fired: bool = false
var _relic_gourd_fired: bool = false
var _lianzhan_used_round: int = 0
var _drum_buff_round: bool = false
var _tianshu_used: Dictionary = {}
var _boss_half_barked: Dictionary = {}
var _banter_fired: Dictionary = {}
var _enemy_sig_cutin_used: Dictionary = {}
var _dual_master_phase: int = 1
var _dual_master_stand_triggered: bool = false
var _dual_villain_cross_cutin_used: bool = false
var _first_battle_coach_step: int = 1
var _auto_pilot_seq: int = 0
var _auto_pilot_queued_skill_id: String = ""
var _auto_pilot_queued_target: Vector2i = NO_CELL
var _flank_followup_used_round: Dictionary = {}
var _enemy_locked_intents: Dictionary = {}
var _aegis_atk_used_round: Dictionary = {}
var _aegis_guard_used_round: bool = false
var _duet_qi_discount: Dictionary = {}
var _enemy_guard_used_round: bool = false
var _enemy_banner_idx: int = -1
var _enemy_banner_shattered: bool = false
var _causality_fired: Dictionary = {}
var _causality_herb_saved: bool = false
var _causality_wet_push_round: int = 0
var _last_reactive_banter_round: int = -1
var _pending_after_anim: Callable
var _battle_stats: Dictionary = {
	"total_damage": 0,
	"style_triggers": 0,
	"charge_breaks": 0,
	"sig_casts": 0,
	"relic_triggers": 0,
	"flank_hits": 0,
	"combo_casts": 0,
	"terrain_procs": 0,
	"lock_dodges": 0,
	"friendly_fire_tricks": 0,
	"collision_chains": 0,
	"pos_duets": 0,
}
var _battle_highlights: Array[String] = []
var _gamepad_stick_last_ms: int = 0
var _gamepad_cursor_active: bool = false


static func trigger_gamepad_rumble(weak: float, strong: float, duration: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		return
	Input.start_joy_vibration(int(pads[0]), clampf(weak, 0.0, 1.0), clampf(strong, 0.0, 1.0), clampf(duration, 0.05, 0.65))


func gamepad_move_cursor(delta_dir: Vector2i) -> Vector2i:
	if _battle == null or not manual_mode or _turn_phase != "player_input" or _active_hero < 0:
		return NO_CELL
	_gamepad_cursor_active = true
	var cur := _hovered_cell
	if cur == NO_CELL or not _is_in_board(cur):
		cur = _battle.units[_active_hero]["cell"]
	var cand := Vector2i(cur.x + delta_dir.x, cur.y + delta_dir.y)
	if not _is_in_board(cand):
		var bw := int(_battle.get("cols")) if _battle.get("cols") != null else 7
		var bh := int(_battle.get("rows")) if _battle.get("rows") != null else 5
		cand = Vector2i(clampi(cand.x, 0, maxi(0, bw - 1)), clampi(cand.y, 0, maxi(0, bh - 1)))
	if _is_in_board(cand):
		_hovered_cell = cand
		_update_tactical_grid_preview()
		_refresh_command_ui()
		hud_changed.emit()
		WuxiaUiSfx.play(_view, "hover_tick", -14.0)
	return _hovered_cell


func gamepad_cycle_skill(step: int = 1) -> String:
	if not manual_mode or _turn_phase != "player_input" or _active_hero < 0:
		return ""
	var skills := _skills_for_hero(_active_hero)
	if skills.is_empty():
		return ""
	var cur_i := 0
	for i in skills.size():
		if str(skills[i].get("id", "")) == _selected_skill_id:
			cur_i = i
			break
	var nxt_i := wrapi(cur_i + step, 0, skills.size())
	var nxt_id := str(skills[nxt_i].get("id", "basic_slash"))
	select_skill(nxt_id)
	return nxt_id


func gamepad_cycle_hero() -> int:
	if not manual_mode or _turn_phase != "player_input" or _hero_queue.is_empty() or _hero_moved:
		return _active_hero
	var nxt := int(_hero_queue.pop_front())
	if _active_hero >= 0:
		_hero_queue.append(_active_hero)
	_active_hero = nxt
	_hovered_cell = _battle.units[_active_hero]["cell"]
	_recompute_reachable_hexes()
	_rebuild_skill_buttons()
	_refresh_command_ui()
	_update_tactical_grid_preview()
	hud_changed.emit()
	return _active_hero


func _unhandled_input(event: InputEvent) -> void:
	if not is_inside_tree() or not is_instance_valid(_view) or not _view.is_visible_in_tree():
		return
	if event is InputEventJoypadMotion:
		var jm := event as InputEventJoypadMotion
		if not manual_mode or _turn_phase != "player_input" or _active_hero < 0:
			return
		if jm.axis != JOY_AXIS_LEFT_X and jm.axis != JOY_AXIS_LEFT_Y:
			return
		if absf(jm.axis_value) < 0.52:
			return
		var now_m := Time.get_ticks_msec()
		if now_m - _gamepad_stick_last_ms < 175:
			return
		_gamepad_stick_last_ms = now_m
		Telemetry.record_gamepad_input()
		var d := Vector2i(1 if jm.axis_value > 0.0 else -1, 0) if jm.axis == JOY_AXIS_LEFT_X else Vector2i(0, 1 if jm.axis_value > 0.0 else -1)
		gamepad_move_cursor(d)
		_mark_input_handled()
		return
	if not (event is InputEventJoypadButton):
		return
	var jb := event as InputEventJoypadButton
	if not jb.pressed:
		return
	Telemetry.record_gamepad_input()
	match jb.button_index:
		JOY_BUTTON_DPAD_LEFT:
			if manual_mode and _turn_phase == "player_input" and _active_hero >= 0:
				gamepad_move_cursor(Vector2i(-1, 0))
				_mark_input_handled()
		JOY_BUTTON_DPAD_RIGHT:
			if manual_mode and _turn_phase == "player_input" and _active_hero >= 0:
				gamepad_move_cursor(Vector2i(1, 0))
				_mark_input_handled()
		JOY_BUTTON_DPAD_UP:
			if manual_mode and _turn_phase == "player_input" and _active_hero >= 0:
				gamepad_move_cursor(Vector2i(0, -1))
				_mark_input_handled()
		JOY_BUTTON_DPAD_DOWN:
			if manual_mode and _turn_phase == "player_input" and _active_hero >= 0:
				gamepad_move_cursor(Vector2i(0, 1))
				_mark_input_handled()
		JOY_BUTTON_A:
			if manual_mode and not bool(_view.get("_running")):
				var start_btn := _view.get("_start") as Button
				if start_btn != null and start_btn.visible and not start_btn.disabled:
					_mark_input_handled()
					start_btn.pressed.emit()
					return
			if manual_mode and _turn_phase == "player_input" and _active_hero >= 0:
				var target_c: Vector2i = _hovered_cell if (_hovered_cell != NO_CELL and _is_in_board(_hovered_cell)) else (_battle.units[_active_hero]["cell"] as Vector2i)
				if execute_cell_click(target_c):
					_mark_input_handled()
		JOY_BUTTON_B:
			for drawer_name: String in ["BattleTacticalGuideCard", "HudToolsPopover", "HudElixirMenu", "BattleSettingsDrawer"]:
				var drw := _view.find_child(drawer_name, true, false) as Control
				if drw != null and drw.visible:
					_mark_input_handled()
					if drawer_name == "BattleTacticalGuideCard":
						help_guide_toggled.emit()
					else:
						drw.visible = false
					return
			if manual_mode and _turn_phase == "player_input" and _active_hero >= 0:
				if undo_hero_move():
					_mark_input_handled()
					return
				var h_skills := _skills_for_hero(_active_hero)
				var def_sid := str(h_skills[0].get("id", "basic_slash")) if not h_skills.is_empty() else "basic_slash"
				if _pending_confirm_cell != NO_CELL or _selected_skill_id != def_sid:
					_pending_confirm_cell = NO_CELL
					_selected_skill_id = def_sid
					_refresh_skill_button_highlights()
					_update_tactical_grid_preview()
					_refresh_command_ui()
					_mark_input_handled()
		JOY_BUTTON_X:
			if manual_mode and _turn_phase == "player_input" and _active_hero >= 0:
				gamepad_cycle_skill(1)
				_mark_input_handled()
		JOY_BUTTON_Y:
			if manual_mode and _turn_phase == "player_input" and _active_hero >= 0:
				_mark_input_handled()
				end_hero_turn_with_meditation()
		JOY_BUTTON_LEFT_SHOULDER:
			if manual_mode and _turn_phase == "player_input" and _active_hero >= 0:
				gamepad_cycle_hero()
				_mark_input_handled()
		JOY_BUTTON_RIGHT_SHOULDER:
			if manual_mode and _turn_phase == "player_input" and _active_hero >= 0:
				_mark_input_handled()
				_flip_active_hero_facing()
		JOY_BUTTON_START:
			_mark_input_handled()
			toggle_auto_pilot()
		JOY_BUTTON_BACK:
			if manual_mode:
				_mark_input_handled()
				help_guide_toggled.emit()


func _reset_battle_stats() -> void:
	_battle_stats = {
		"total_damage": 0,
		"style_triggers": 0,
		"charge_breaks": 0,
		"sig_casts": 0,
		"relic_triggers": 0,
		"flank_hits": 0,
		"combo_casts": 0,
		"terrain_procs": 0,
		"lock_dodges": 0,
		"friendly_fire_tricks": 0,
		"collision_chains": 0,
		"pos_duets": 0,
	}
	_battle_highlights.clear()


func _record_highlight(text: String) -> void:
	var clean := text.strip_edges()
	if clean.is_empty():
		return
	if clean in _battle_highlights or _battle_highlights.size() >= 6:
		return
	_battle_highlights.append(clean)


func attach(view: Control, initial_wentian_unlocked := false) -> void:
	_view = view
	_reset_battle_stats()
	wentian_sword_unlocked = initial_wentian_unlocked
	_stage = view.get("_field") as Control
	_battle = view.get("_battle") as RefCounted
	if _stage == null or _battle == null:
		return

	_build_header_toggle_button()
	_build_command_bar()
	refresh_build_profile()
	set_battle_speed(float(SettingsStore.get_val("default_speed", 0.5)))

	if _stage.has_signal("tile_pressed"):
		_stage.connect("tile_pressed", _on_stage_tile_pressed)
	if _stage.has_signal("beat_finished"):
		_stage.connect("beat_finished", _on_stage_beat_finished)
	if _battle.has_signal("boss_phase_awakened") and not _battle.is_connected("boss_phase_awakened", _on_battle_boss_phase_awakened):
		_battle.connect("boss_phase_awakened", _on_battle_boss_phase_awakened)
	var start_btn := _view.get("_start") as Button
	if start_btn != null:
		start_btn.pressed.connect(_on_battle_started_pressed)


func refresh_build_profile() -> void:
	if _battle != null and _battle.has_meta("chapter1_build"):
		var m_val: Variant = _battle.get_meta("chapter1_build")
		if m_val is Dictionary:
			if bool((m_val as Dictionary).get("free_practice", false)) and not _battle.has_meta("puzzle_spec") and not _battle.has_meta("sandbox_spec"):
				_build_profile = Chapter1BuildSystem.compute_combat_profile({}, true)
				_battle.set_meta("chapter1_build", _build_profile.duplicate(true))
			else:
				_build_profile = (m_val as Dictionary).duplicate(true)
	if _build_profile.is_empty():
		_build_profile = Chapter1BuildSystem.compute_combat_profile({}, true)
	_all_arts_practice = bool(_battle != null and _battle.get_meta("all_arts_practice", false)) or bool(_build_profile.get("all_arts_practice", false))
	_practice_tier_id = str(_battle.get_meta("practice_tier_id", "beasts")) if _battle != null else "beasts"
	_practice_tier_label = str(_battle.get_meta("practice_tier_label", "兔蛇轻练")) if _battle != null else "兔蛇轻练"
	if _all_arts_practice:
		wentian_sword_unlocked = true
		_apply_practice_art_page(_practice_art_page, false)
	if bool(_build_profile.get("wentian_inherited", false)):
		wentian_sword_unlocked = true
	_year_bond_tier = int(_build_profile.get("year_bond_tier", 0))
	if is_instance_valid(_wait_btn):
		var mq := int(_build_profile.get("meditate_qi", 25))
		var mh := int(_build_profile.get("meditate_heal", 0))
		_wait_btn.text = "[Space]调息(+%d气%s)" % [mq, ("+%d血" % mh) if mh > 0 else ""]


func _tactical_grid() -> Node:
	if not is_instance_valid(_stage):
		return null
	var g: Variant = _stage.get("_tactical_grid")
	if g != null and is_instance_valid(g):
		return g as Node
	var dir_n := _stage.get_node_or_null("Hd2dBattleDirector")
	if dir_n != null:
		var dg: Variant = dir_n.get("_tactical_grid")
		if dg != null and is_instance_valid(dg):
			return dg as Node
	return null


func _active_terrain_spec() -> Dictionary:
	if _battle != null and _battle.has_meta("scenic_terrain_override"):
		var ov: Variant = _battle.get_meta("scenic_terrain_override")
		if ov is Dictionary and not (ov as Dictionary).is_empty():
			return ov as Dictionary
	if is_instance_valid(_stage) and _stage.has_method("get_terrain_spec"):
		var d: Variant = _stage.call("get_terrain_spec")
		if d is Dictionary:
			return d as Dictionary
	return {}


func _is_on_terrain_cell(cell: Vector2i, spec: Dictionary) -> bool:
	for c_v: Variant in (spec.get("cells", []) as Array):
		if c_v is Vector2i and (c_v as Vector2i) == cell:
			return true
	return false


func _cell_to_world(cell: Vector2i) -> Vector3:
	var grid := _tactical_grid()
	if grid != null and grid.has_method("cell_to_world"):
		return grid.call("cell_to_world", cell)
	if is_instance_valid(_stage) and _stage.has_method("_world_position"):
		return _stage.call("_world_position", cell)
	return Vector3(float(cell.x), 0.0, float(cell.y))


func _build_header_toggle_button() -> void:
	var leave_btn := _view.get("_leave") as Button
	if leave_btn == null or leave_btn.get_parent() == null:
		return
	var header := leave_btn.get_parent()
	_toggle_btn = Button.new()
	_toggle_btn.name = "ToggleManualTacticsButton"
	_toggle_btn.focus_mode = Control.FOCUS_ALL
	_toggle_btn.tooltip_text = "切换交锋操作模式（快捷键 B）：\n· 手操战棋：每回合亲自走位六角格、调配真气施展武学、预判扇面直线范围与背袭暴击！\n· 自动推演：按阵法规则快速自动演武结算。"
	_toggle_btn.add_theme_font_size_override("font_size", 16)
	_toggle_btn.pressed.connect(func() -> void: set_manual_mode(not manual_mode))
	header.add_child(_toggle_btn)
	header.move_child(_toggle_btn, leave_btn.get_index())
	_sync_toggle_button_style()


func _sync_toggle_button_style() -> void:
	if not is_instance_valid(_toggle_btn):
		return
	_toggle_btn.text = "[B]手操战棋" if manual_mode else "[B]自动推演"
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#23523f") if manual_mode else Color("#283631")
	box.border_color = Color("#ffe082") if manual_mode else Color("#7da896")
	box.set_border_width_all(2 if manual_mode else 1)
	box.set_corner_radius_all(4)
	box.content_margin_left = 8
	box.content_margin_right = 8
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	_toggle_btn.add_theme_stylebox_override("normal", box)
	var hbox := box.duplicate() as StyleBoxFlat
	hbox.bg_color = Color("#2e6b52") if manual_mode else Color("#344740")
	_toggle_btn.add_theme_stylebox_override("hover", hbox)
	_toggle_btn.add_theme_color_override("font_color", Color("#fff8df") if manual_mode else Color("#dcebe4"))


func _build_command_bar() -> void:
	var footer := _view.get("_battle_footer") as Control
	if footer == null or footer.get_parent() == null:
		return
	var outer := footer.get_parent()

	_cmd_panel = PanelContainer.new()
	_cmd_panel.name = "ManualTacticsCommandBar"
	_cmd_panel.visible = false
	var pstyle := StyleBoxFlat.new()
	pstyle.bg_color = Color(0.08, 0.13, 0.11, 0.94)
	pstyle.border_color = Color("#d8b668")
	pstyle.set_border_width_all(2)
	pstyle.set_corner_radius_all(6)
	pstyle.content_margin_left = 12
	pstyle.content_margin_right = 12
	pstyle.content_margin_top = 7
	pstyle.content_margin_bottom = 7
	_cmd_panel.add_theme_stylebox_override("panel", pstyle)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	_cmd_panel.add_child(vbox)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	vbox.add_child(top_row)

	_hero_lbl = Label.new()
	_hero_lbl.name = "ManualHeroStatusLabel"
	_hero_lbl.add_theme_font_size_override("font_size", 17)
	_hero_lbl.add_theme_color_override("font_color", Color("#fff4d2"))
	top_row.add_child(_hero_lbl)

	_qi_bar = ProgressBar.new()
	_qi_bar.custom_minimum_size = Vector2(110.0, 12.0)
	_qi_bar.max_value = 100.0
	_qi_bar.value = 60.0
	_qi_bar.show_percentage = false
	var qbg := StyleBoxFlat.new()
	qbg.bg_color = Color("#121e24")
	qbg.set_corner_radius_all(3)
	var qfg := StyleBoxFlat.new()
	qfg.bg_color = Color("#5ad8ff")
	qfg.set_corner_radius_all(3)
	_qi_bar.add_theme_stylebox_override("background", qbg)
	_qi_bar.add_theme_stylebox_override("fill", qfg)
	top_row.add_child(_qi_bar)

	_qi_lbl = Label.new()
	_qi_lbl.name = "ManualQiLabel"
	_qi_lbl.add_theme_font_size_override("font_size", 16)
	_qi_lbl.add_theme_color_override("font_color", Color("#8eeeff"))
	top_row.add_child(_qi_lbl)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(spacer)

	var turn_face_btn := Button.new()
	turn_face_btn.name = "ManualTurnFacingButton"
	turn_face_btn.text = "[Q]旋身换向"
	turn_face_btn.tooltip_text = "翻转当前侠客护身朝向，避免后背暴露受敌背袭！"
	turn_face_btn.add_theme_font_size_override("font_size", 15)
	turn_face_btn.pressed.connect(_flip_active_hero_facing)
	_style_sub_button(turn_face_btn, Color("#203630"), Color("#7ac4a8"))
	top_row.add_child(turn_face_btn)

	_wait_btn = Button.new()
	_wait_btn.name = "ManualEndHeroTurnButton"
	_wait_btn.text = "[Space]调息(+25气)"
	_wait_btn.tooltip_text = "收剑凝神恢复内力真气（贯通中庭穴可同步回血），结束当前角色行动。"
	_wait_btn.add_theme_font_size_override("font_size", 15)
	_wait_btn.pressed.connect(end_hero_turn_with_meditation)
	_style_sub_button(_wait_btn, Color("#3a2e18"), Color("#e8c36b"))
	top_row.add_child(_wait_btn)

	_skill_box = HFlowContainer.new()
	_skill_box.name = "ManualSkillFlow"
	_skill_box.add_theme_constant_override("h_separation", 6)
	_skill_box.add_theme_constant_override("v_separation", 4)
	vbox.add_child(_skill_box)

	_forecast_lbl = Label.new()
	_forecast_lbl.name = "ManualForecastLabel"
	_forecast_lbl.add_theme_font_size_override("font_size", 15)
	_forecast_lbl.add_theme_color_override("font_color", Color("#cfe8dc"))
	vbox.add_child(_forecast_lbl)

	outer.add_child(_cmd_panel)
	outer.move_child(_cmd_panel, footer.get_index())


func _style_sub_button(btn: Button, bg: Color, border: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	btn.add_theme_stylebox_override("normal", sb)
	var hb := sb.duplicate() as StyleBoxFlat
	hb.bg_color = bg.lightened(0.14)
	btn.add_theme_stylebox_override("hover", hb)
	btn.add_theme_color_override("font_color", Color("#f6f0dc"))


func set_manual_mode(enabled: bool) -> void:
	if manual_mode == enabled:
		return
	manual_mode = enabled
	_sync_toggle_button_style()
	if is_instance_valid(_view):
		WuxiaUiSfx.play(_view, "scroll_flip", -7.0)
	var courtyard_bar := _view.find_child("CourtyardMoveBar", true, false) as Control
	var pause_b := _view.get("_pause_button") as Control
	var rate_b := _view.get("_rate_button") as Control

	if manual_mode:
		var status_lbl := _view.get("_status") as Label
		if not bool(_view.get("_running")):
			_hide_prebattle_clutter_for_manual()
			if status_lbl != null:
				status_lbl.text = "布阵完毕 · 按 Enter/Space 或点「拔剑入阵」"
		else:
			_enter_manual_combat_session()
		if courtyard_bar != null and bool(_view.get("_running")):
			courtyard_bar.visible = false
	else:
		if auto_pilot_enabled:
			auto_pilot_enabled = false
			_auto_pilot_seq += 1
			_auto_pilot_queued_target = NO_CELL
			auto_pilot_changed.emit(false)
		_turn_phase = "idle"
		_pending_confirm_cell = NO_CELL
		_preview_aoe.clear()
		_preview_hits.clear()
		_preview_threat.clear()
		if is_instance_valid(_stage) and _stage.has_method("set_damage_previews"):
			_stage.call("set_damage_previews", {})
		var grid_off := _tactical_grid()
		if grid_off != null:
			if grid_off.has_method("set_threat_cells"):
				var empty_t: Array[Vector2i] = []
				grid_off.call("set_threat_cells", empty_t)
			if grid_off.has_method("set_locked_cells"):
				var empty_l: Array[Vector2i] = []
				grid_off.call("set_locked_cells", empty_l)
			if grid_off.has_method("set_tactical_state"):
				var empty_c: Array[Vector2i] = []
				grid_off.call("set_tactical_state", empty_c, empty_c, empty_c, empty_c, empty_c, empty_c)
		_restore_hidden_for_manual()
		_restore_start_button_label()
		if is_instance_valid(_cmd_panel):
			_cmd_panel.visible = false
		if courtyard_bar != null and bool(courtyard_bar.get_meta("show_pref", true)) and not (_view.get("_review_footer") != null and bool((_view.get("_review_footer") as Control).visible)):
			courtyard_bar.visible = true
		if bool(_view.get("_running")):
			if pause_b != null:
				pause_b.visible = true
			if rate_b != null:
				rate_b.visible = true
			var tmr := _view.get("_timer") as Timer
			if tmr != null and tmr.is_stopped():
				tmr.start(0.35)
	manual_mode_changed.emit(manual_mode)


func _on_battle_started_pressed() -> void:
	if not manual_mode:
		return
	call_deferred("_enter_manual_combat_session")


func _enter_manual_combat_session() -> void:
	if not is_instance_valid(_view) or _battle == null or not bool(_view.get("_running")):
		return
	var tmr := _view.get("_timer") as Timer
	if tmr != null:
		tmr.stop()
	var pause_b := _view.get("_pause_button") as Control
	var rate_b := _view.get("_rate_button") as Control
	if pause_b != null:
		pause_b.hide()
	if rate_b != null:
		rate_b.hide()
	var courtyard_bar := _view.find_child("CourtyardMoveBar", true, false) as Control
	if courtyard_bar != null:
		courtyard_bar.hide()
	_hide_prebattle_clutter_for_manual()
	_hide_deployment_bars_for_manual()

	_init_unit_states()
	if is_instance_valid(_cmd_panel):
		_cmd_panel.visible = not use_wuxia_hud
	_begin_player_round()


func _hide_prebattle_clutter_for_manual() -> void:
	if not is_instance_valid(_view):
		return
	var leave_btn := _view.get("_leave") as Control
	var header: Node = leave_btn.get_parent() if leave_btn != null else null
	for prop_n: String in ["_details_button", "_preview_picker", "_deployment_goal", "_hint", "_phase_controls"]:
		var ctl := _view.get(prop_n) as Control
		if ctl != null and ctl.visible:
			ctl.visible = false
			if ctl not in _hidden_for_manual:
				_hidden_for_manual.append(ctl)
	for nm: String in ["WoodenBasicOrders", "WoodenRouteAssignment", "DeploymentTerrainPanel", "BattleLiveRoster"]:
		var n := _view.find_child(nm, true, false) as Control
		if n != null and n.visible:
			n.visible = false
			if n not in _hidden_for_manual:
				_hidden_for_manual.append(n)
	var st_btn := _view.get("_start") as Button
	var route0 := _view.find_child("WoodenRoute_0", true, false) as Control
	if route0 != null and route0.get_parent() is Control and route0.get_parent() != header:
		var rp := route0.get_parent() as Control
		if rp.visible:
			rp.visible = false
			if rp not in _hidden_for_manual:
				_hidden_for_manual.append(rp)
	var lineup0 := _view.find_child("LineupUnit_0", true, false) as Control
	if lineup0 != null and lineup0.get_parent() is Control and lineup0.get_parent() != header:
		var lineup_row := lineup0.get_parent() as Control
		for ch: Node in lineup_row.get_children():
			if ch is Control and ch != st_btn:
				var ch_ctl := ch as Control
				if ch_ctl.visible:
					ch_ctl.visible = false
					if ch_ctl not in _hidden_for_manual:
						_hidden_for_manual.append(ch_ctl)
		if lineup_row is BoxContainer:
			var bx := lineup_row as BoxContainer
			if not bx.has_meta("_orig_alignment"):
				bx.set_meta("_orig_alignment", bx.alignment)
			bx.alignment = BoxContainer.ALIGNMENT_CENTER
	if st_btn != null:
		if not st_btn.has_meta("_orig_start_text"):
			st_btn.set_meta("_orig_start_text", st_btn.text)
		st_btn.text = "★ 拔剑入阵"
		st_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		st_btn.custom_minimum_size = Vector2(maxf(st_btn.custom_minimum_size.x, 220.0), maxf(st_btn.custom_minimum_size.y, 44.0))


func _restore_start_button_label() -> void:
	if not is_instance_valid(_view):
		return
	var st_btn := _view.get("_start") as Button
	if st_btn != null and st_btn.has_meta("_orig_start_text"):
		st_btn.text = str(st_btn.get_meta("_orig_start_text"))


func _hide_deployment_bars_for_manual() -> void:
	if not is_instance_valid(_view):
		return
	var leave_btn := _view.get("_leave") as Control
	var header: Node = leave_btn.get_parent() if leave_btn != null else null
	var st_btn := _view.get("_start") as Button
	var targets: Array[Control] = []
	for nm: String in ["WoodenBasicOrders", "WoodenRouteAssignment", "BattleLiveRoster"]:
		var n := _view.find_child(nm, true, false) as Control
		if n != null:
			targets.append(n)
	var battle_footer := _view.get("_battle_footer") as Control
	if battle_footer != null:
		targets.append(battle_footer)
	var route0 := _view.find_child("WoodenRoute_0", true, false) as Control
	if route0 != null and route0.get_parent() is Control and route0.get_parent() != header:
		targets.append(route0.get_parent() as Control)
	var lineup0 := _view.find_child("LineupUnit_0", true, false) as Control
	if lineup0 != null and lineup0.get_parent() is Control and lineup0.get_parent() != header:
		for ch: Node in lineup0.get_parent().get_children():
			if ch is Control and ch != st_btn:
				targets.append(ch as Control)
	for t: Control in targets:
		if t.visible:
			t.visible = false
			if t not in _hidden_for_manual:
				_hidden_for_manual.append(t)


func _restore_hidden_for_manual() -> void:
	for t: Control in _hidden_for_manual:
		if is_instance_valid(t):
			t.visible = true
	_hidden_for_manual.clear()
	if is_instance_valid(_view):
		var lineup0 := _view.find_child("LineupUnit_0", true, false) as Control
		if lineup0 != null and lineup0.get_parent() is BoxContainer:
			var bx := lineup0.get_parent() as BoxContainer
			if bx.has_meta("_orig_alignment"):
				bx.alignment = int(bx.get_meta("_orig_alignment")) as BoxContainer.AlignmentMode


func _init_unit_states() -> void:
	if (_view.name == "WentianBossSkirmish" or bool(_view.get_meta("wentian_trial", false)) or bool(_view.get_meta("chengdu_arena_trial", false))) and _battle is WentianBossRules and _battle.sanctum_boss >= 0:
		_wentian = _battle as WentianBossRules
		_wentian.sanctum_active = true
		if not _wentian.mechanism_triggered.is_connected(_on_wentian_stone):
			_wentian.mechanism_triggered.connect(_on_wentian_stone)
	refresh_build_profile()
	set_battle_speed(float(SettingsStore.get_val("default_speed", 0.5)))
	_reset_battle_stats()
	if _battle != null and not _battle.has_meta("puzzle_spec") and not _battle.has_meta("_diff_applied"):
		_battle.set_meta("_diff_applied", true)
		var dmeta := SettingsStore.difficulty_meta()
		var e_hp_m := float(dmeta.get("enemy_hp_mult", 1.0))
		var e_dmg_d := int(dmeta.get("enemy_dmg_delta", 0))
		var h_hp_m := float(dmeta.get("hero_hp_mult", 1.0))
		for u_d: Variant in _battle.units:
			if not (u_d is Dictionary):
				continue
			var ud := u_d as Dictionary
			if bool(ud.get("cargo", false)) or bool(ud.get("gate", false)):
				continue
			if int(ud.get("team", 0)) == 1:
				if not is_equal_approx(e_hp_m, 1.0) and ud.has("max_hp"):
					var nhp := maxi(4, roundi(float(ud["max_hp"]) * e_hp_m))
					ud["max_hp"] = nhp
					ud["hp"] = nhp
				if e_dmg_d != 0 and ud.get("attack") is Dictionary:
					var atk_d: Dictionary = ud["attack"] as Dictionary
					atk_d["damage"] = maxi(1, int(atk_d.get("damage", 4)) + e_dmg_d)
			elif int(ud.get("team", 1)) == 0 and not is_equal_approx(h_hp_m, 1.0) and ud.has("max_hp"):
				var nhp_h := maxi(8, roundi(float(ud["max_hp"]) * h_hp_m))
				ud["max_hp"] = nhp_h
				ud["hp"] = nhp_h
	var _bt_id := str(_battle.get("id")) if (_battle != null and _battle.get("id") != null) else ""
	var _st_id := str(_view.get("stage_id")) if is_instance_valid(_view) else ""
	Telemetry.record_battle_start(_bt_id, _st_id)
	_set_battle_music_intensity(0.0)
	_unit_qi.clear()
	_unit_facing.clear()
	_unit_cd.clear()
	_ward_turns.clear()
	_guard_stance.clear()
	_unit_status.clear()
	_tianshu_used.clear()
	_boss_half_barked.clear()
	_banter_fired.clear()
	_enemy_sig_cutin_used.clear()
	_enemy_locked_intents.clear()
	_aegis_atk_used_round.clear()
	_aegis_guard_used_round = false
	_duet_qi_discount.clear()
	_enemy_guard_used_round = false
	_enemy_banner_idx = -1
	_enemy_banner_shattered = false
	_causality_fired.clear()
	_causality_herb_saved = false
	_causality_wet_push_round = 0
	_last_reactive_banter_round = -1
	_dual_master_phase = 1
	_dual_master_stand_triggered = false
	_dual_villain_cross_cutin_used = false
	_first_battle_coach_step = 4 if SettingsStore.is_first_battle_coach_done() else 1
	_surge_active = false
	_first_cast_done_round = false
	_relic_star_used_round = false
	_relic_mantle_used_battle = false
	_relic_mirror_fired = false
	_relic_gourd_fired = false
	var start_w := int(_build_profile.get("start_ward_turns", 0))
	if start_w > 0:
		_ward_turns[0] = start_w
		add_status(0, "ward", start_w)
	if _battle != null and not _battle.has_meta("puzzle_spec"):
		var e_ward := int(SettingsStore.difficulty_meta().get("enemy_start_ward", 0))
		if e_ward > 0:
			for ei_w in _battle.units.size():
				var ew_u: Variant = _battle.units[ei_w]
				if not (ew_u is Dictionary):
					continue
				var ewd := ew_u as Dictionary
				if int(ewd.get("team", 0)) == 1 and int(ewd.get("hp", 0)) > 0 and not bool(ewd.get("cargo", false)) and not bool(ewd.get("gate", false)):
					# Round 1 immediately runs _begin_player_round() which decrements 1 turn, so seed e_ward + 1 to remain active on Round 1.
					_ward_turns[ei_w] = e_ward + 1
					add_status(ei_w, "ward", e_ward + 1)
	_elixir_stock = (_build_profile.get("elixirs", {}) as Dictionary).duplicate(true)
	if _battle != null and _battle.has_meta("puzzle_spec"):
		var p_spec: Dictionary = _battle.get_meta("puzzle_spec") as Dictionary
		_build_profile["start_qi"] = int(p_spec.get("start_qi", 85))
		if bool(p_spec.get("awaken_combo", false)):
			var pcid := str(p_spec.get("companion_id", _build_profile.get("companion_id", "tinglan")))
			var BuildSys := preload("res://scripts/chapter1/chapter1_build_system.gd")
			if BuildSys.COMBO_SKILLS.has(pcid):
				var p_csk := (BuildSys.COMBO_SKILLS[pcid] as Dictionary).duplicate(true)
				var poath := BuildSys.BOND_OATH_SCENES.get(pcid, {}) as Dictionary
				p_csk["awakened"] = true
				p_csk["label"] = str(poath.get("awaken_label", p_csk.get("label", "")))
				p_csk["desc"] = str(poath.get("awaken_desc", p_csk.get("desc", "")))
				p_csk["qi"] = 35
				p_csk["mult"] = float(p_csk.get("mult", 1.5)) + 0.35
				p_csk["shatter_shield"] = true
				if p_csk.has("heal"):
					p_csk["heal"] = int(p_csk["heal"]) + 6
					p_csk["ward"] = true
				_build_profile["combo_skill"] = p_csk
	var units: Array = _battle.units
	var hero_start_qi := int(_build_profile.get("start_qi", 65))
	for i in units.size():
		var u: Dictionary = units[i]
		if i == 0:
			_unit_qi[i] = hero_start_qi
		else:
			_unit_qi[i] = 65 if int(u.get("team", 0)) == 0 else 50
		_unit_facing[i] = Vector2.RIGHT if int(u.get("team", 0)) == 0 else Vector2.LEFT
		_unit_cd[i] = {}
		var uid_init := str(u.get("id", ""))
		if uid_init == "boss_moxiaosheng":
			u["mo_mask_phase"] = 0
			u["mo_stun_turns"] = 0
		elif uid_init == "boss_xiaozhige":
			u["sword_shield"] = maxi(int(u.get("sword_shield", 0)), 2)
	if _battle != null and not _battle.has_meta("puzzle_spec"):
		var active_flags: Dictionary = {}
		if is_instance_valid(_view) and _view.get("_session") != null and _view.has_method("_snapshot"):
			var snap_v: Variant = _view.call("_snapshot")
			if snap_v is Dictionary:
				active_flags = (snap_v as Dictionary).get("flags", {}) as Dictionary
		if active_flags.is_empty():
			var BuildSysCheer := preload("res://scripts/chapter1/chapter1_build_system.gd")
			active_flags = BuildSysCheer.get_sandbox_flags()
		var cheer := companion_battle_cheer(str(_build_profile.get("companion_id", "tinglan")), active_flags, str(_battle.get_meta("scenic_stage_id", "")))
		if not cheer.is_empty():
			var bq := int(cheer.get("bonus_qi", 0))
			if bq > 0:
				for ci: int in units.size():
					if int((units[ci] as Dictionary).get("team", 1)) == 0:
						_unit_qi[ci] = mini(100, int(_unit_qi.get(ci, 65)) + bq)
			var bw := int(cheer.get("bonus_ward", 0))
			if bw > 0:
				_ward_turns[0] = maxi(int(_ward_turns.get(0, 0)), bw + 1)
				add_status(0, "ward", bw + 1)
			turn_state_changed.emit(str(cheer.get("line", "")))
	_turn_snapshot.clear()
	_turn_snapshot_dirty = false
	_init_enemy_banner_bearer()
	_push_facings_to_grid()
	_sync_stage_mask_phases()


func _sync_stage_mask_phases() -> void:
	if _battle == null or not is_instance_valid(_stage) or not _stage.has_method("set_unit_mask_phases"):
		return
	var pmap: Dictionary = {}
	for i in _battle.units.size():
		var u: Dictionary = _battle.units[i]
		if str(u.get("id", "")) == "boss_moxiaosheng" and int(u.get("hp", 0)) > 0:
			pmap[i] = clampi(int(u.get("mo_mask_phase", 0)), 0, 3)
	_stage.call("set_unit_mask_phases", pmap)


func _push_facings_to_grid() -> void:
	var grid := _tactical_grid()
	if grid != null and grid.has_method("set_unit_facings"):
		var fmap: Dictionary = {}
		var units: Array = _battle.units
		for i in units.size():
			var u: Dictionary = units[i]
			if int(u.get("hp", 0)) > 0:
				var cell: Vector2i = u["cell"]
				fmap[cell] = _unit_facing.get(i, Vector2.RIGHT)
		grid.call("set_unit_facings", fmap)


func _begin_player_round() -> void:
	if _battle == null or not str(_battle.outcome).is_empty():
		_finish_manual_session_if_ended()
		return
	if _battle.get("wentian_unlocked") != null and bool(_battle.get("wentian_unlocked")):
		wentian_sword_unlocked = true

	# The rule clock increments at enemy phase, while both sides act in the same round.
	_manual_round = int(_battle.tick) + 1
	_hero_queue.clear()
	_surge_active = false
	_first_cast_done_round = false
	_double_strike_done_round = false
	_relic_star_used_round = false
	_lianzhan_used_round = 0
	_drum_buff_round = false
	_flank_followup_used_round.clear()
	_aegis_atk_used_round.clear()
	_aegis_guard_used_round = false
	_enemy_guard_used_round = false
	_hero_move_origin = NO_CELL
	_hero_move_triggered_mech = false
	_tick_statuses()
	for wk: Variant in _ward_turns.keys():
		var rem_w := int(_ward_turns[wk]) - 1
		if rem_w <= 0:
			_ward_turns.erase(wk)
		else:
			_ward_turns[wk] = rem_w
	var units: Array = _battle.units
	var hero0_alive := (units.size() > 0 and int((units[0] as Dictionary).get("hp", 0)) > 0)
	if hero0_alive and str(_build_profile.get("charm_id", "")) == "charm_taixu_mirror" and not _relic_mirror_fired:
		_relic_mirror_fired = true
		_unit_qi[0] = mini(100, int(_unit_qi.get(0, 60)) + 12)
		_ward_turns[0] = maxi(int(_ward_turns.get(0, 0)), 1)
		add_status(0, "ward", 1)
		_trigger_relic_fx(0, [], "#d4b2ff", "ring", "太虚古镜", "太虚镜鸣 · 真气+12 护体")
	if hero0_alive and str(_build_profile.get("charm_id", "")) == "charm_jianxin_gourd" and not _relic_gourd_fired:
		_relic_gourd_fired = true
		_unit_qi[0] = mini(100, int(_unit_qi.get(0, 60)) + 10)
		_trigger_relic_fx(0, [], "#ffd37a", "ring", "剑心酒葫芦", "剑心酒暖 · 真气+10")
	if hero0_alive and str(_build_profile.get("charm_id", "")) == "charm_hupao_spring":
		var hu0: Dictionary = units[0]
		if int(hu0.get("hp", 0)) < int(hu0.get("max_hp", 1)):
			hu0["hp"] = mini(int(hu0.get("max_hp", 1)), int(hu0.get("hp", 0)) + 2)
			_trigger_relic_fx(0, [], "#6be0ff", "ring", "虎跑灵泉佩", "灵泉润脉 · 气血+2")
	var t_spec := _active_terrain_spec()
	var hero0_turn_qi := int(_build_profile.get("turn_qi", 12))
	for i in units.size():
		var u: Dictionary = units[i]
		if int(u.get("team", 1)) == 0 and int(u.get("hp", 0)) > 0 and not bool(u.get("cargo", false)) and not bool(u.get("gate", false)) and int(u.get("power", 0)) > 0:
			_hero_queue.append(i)
			var q_add := hero0_turn_qi if i == 0 else 12
			var on_t := not t_spec.is_empty() and _is_on_terrain_cell(u.get("cell", NO_CELL), t_spec)
			if on_t:
				q_add += int(t_spec.get("turn_qi", 0))
				var th := int(t_spec.get("turn_heal", 0))
				if th > 0:
					u["hp"] = mini(int(u.get("max_hp", 12)), int(u.get("hp", 1)) + th)
				if bool(t_spec.get("cleanse", false)) and _unit_status.has(i):
					var smap: Dictionary = _unit_status[i]
					smap.erase("poison")
					smap.erase("inner")
					smap.erase("blind")
				if bool(t_spec.get("turn_ward", false)):
					_ward_turns[i] = maxi(int(_ward_turns.get(i, 0)), 1)
					add_status(i, "ward", 1)
				var t_sh := int(t_spec.get("turn_shield", 0))
				if t_sh > 0:
					u["sword_shield"] = mini(4, int(u.get("sword_shield", 0)) + t_sh)
				if float(t_spec.get("team_drum_atk_pct", 0.0)) > 0.0 and not _drum_buff_round:
					_drum_buff_round = true
					WuxiaUiSfx.play(_view, "combo_gong", -4.0)
				_play_stage_audio("terrain_proc", -2.0)
				_spawn_elixir_stage_fx(i, Color(str(t_spec.get("color", "#7ef2d4"))), str(t_spec.get("title", "地利")))
			_unit_qi[i] = mini(100, int(_unit_qi.get(i, 60)) + q_add)
			var cds: Dictionary = _unit_cd.get(i, {})
			for sk_k: String in cds.keys():
				var rem := int(cds[sk_k]) - 1
				if rem <= 0:
					cds.erase(sk_k)
				else:
					cds[sk_k] = rem
			_unit_cd[i] = cds

	if _hero_queue.is_empty():
		_execute_enemy_round()
		return
	_seed_enemy_locked_intents_for_round()
	_trigger_jianghu_causality_for_round()
	_activate_next_hero()
	capture_turn_snapshot()


func _activate_next_hero() -> void:
	while not _hero_queue.is_empty():
		var cand: int = _hero_queue.pop_front()
		var u: Dictionary = _battle.units[cand]
		if int(u.get("hp", 0)) > 0:
			_guard_stance.erase(cand)
			_active_hero = cand
			_hero_moved = false
			_hero_move_origin = NO_CELL
			_hero_move_triggered_mech = false
			_turn_phase = "player_input"
			var skills := _skills_for_hero(_active_hero)
			_selected_skill_id = str(skills[0]["id"])
			_recompute_reachable_hexes()
			_rebuild_skill_buttons()
			_refresh_command_ui()
			_update_tactical_grid_preview()
			if auto_pilot_enabled:
				_schedule_auto_pilot_step()
			return
	_execute_enemy_round()


func _skills_for_hero(hero_idx: int) -> Array[Dictionary]:
	var u: Dictionary = _battle.units[hero_idx]
	var uname := str(u.get("name", ""))
	if hero_idx == 0 or "砚秋" in uname:
		if _battle != null and _battle.has_meta("ch0_tutorial_skirmish"):
			var op_lbl := str(_battle.get_meta("ch0_opener_label", "茶灶阻敌"))
			var op_desc := str(_battle.get_meta("ch0_opener_desc", "借手边旧物牵制差役三息，候沈听岚剑鞘解围。"))
			return [
				{"id": "basic_slash", "hk": "1", "label": "招架护身", "qi": -20, "cd": 0, "range": 1, "shape": "single", "mult": 1.0, "form": "strike", "desc": "未习内功时的本能护身，蓄稳架势并喘回 20 点气力。"},
				{"id": "ch0_opener", "hk": "2", "label": op_lbl, "qi": 15, "cd": 0, "range": 1, "shape": "single_push", "mult": 1.20, "breaks": true, "form": "returning_tide_push", "desc": op_desc},
			]
		var basic_gain := 20 + int(_build_profile.get("basic_extra_qi", 0))
		var list: Array[Dictionary] = [
			{"id": "basic_slash", "hk": "1", "label": "基础剑式", "qi": -basic_gain, "cd": 0, "range": 1, "shape": "single", "mult": 1.0, "form": "songfeng_pierce", "desc": "平稳近身一剑，恢复 %d 点真气。" % basic_gain},
		]
		var eq_skills: Array = _build_profile.get("equipped_skills", [])
		if eq_skills.is_empty():
			eq_skills = [
				{"id": "songfeng_pierce", "label": "松风穿云", "qi": 20, "cd": 0, "range": 2, "shape": "line2", "mult": 1.25, "form": "chuanyun_thrust", "desc": "20真气 · 直线两格贯刺，可隔位穿敌！"},
			]
		var hk_num := 2
		for sk_raw: Variant in eq_skills:
			if sk_raw is Dictionary:
				var sk_copy := (sk_raw as Dictionary).duplicate(true)
				sk_copy["hk"] = str(hk_num)
				hk_num += 1
				list.append(sk_copy)
		var sig_raw: Variant = _build_profile.get("signature_skill", {})
		if sig_raw is Dictionary and not (sig_raw as Dictionary).is_empty():
			var sig_copy := (sig_raw as Dictionary).duplicate(true)
			sig_copy["hk"] = "F"
			sig_copy["style_sig"] = true
			list.append(sig_copy)
		if wentian_sword_unlocked:
			list.append({"id": "wentian_sever", "hk": "6", "label": "★问天归真剑", "qi": 50, "cd": maxi(1, 3 - int(_build_profile.get("cooldown_reduction", 0))), "range": 3, "shape": "cross", "mult": 1.95, "breaks": true, "shatter_shield": true, "form": "nine_heavens_thunder", "desc": "【问天传承绝学】50真气 · 射程 3 格天剑十字轰落，直接震碎护体剑罡并破招！"})
		var combo: Dictionary = _build_profile.get("combo_skill", {}) as Dictionary
		if not combo.is_empty() and hero_idx == 0 and _companion_adjacent_to_hero():
			var cc := combo.duplicate(true)
			cc["hk"] = "0"
			cc["combo"] = true
			list.append(cc)
		return _apply_duet_qi_discount(hero_idx, list)
	var uid := str(u.get("id", ""))
	var comp_relic: Dictionary = _build_profile.get("companion_relic", {}) as Dictionary
	var comp_mult_bonus := float(_build_profile.get("companion_skill_mult", 0.0))
	var comp_heal_bonus := int(_build_profile.get("companion_heal_bonus", 0))
	var comp_tag := ("【传兵·%s】" % str(comp_relic.get("name", ""))) if not comp_relic.is_empty() else ""
	var raw_comp_skills: Array[Dictionary] = []
	if uid == "xiaotang" or "小棠" in uname:
		raw_comp_skills = [
			{"id": "xiaotang_basic", "hk": "1", "label": "银针渡穴", "qi": -20, "cd": 0, "range": 2, "shape": "single", "mult": 1.0 + comp_mult_bonus, "form": "chuanyun_thrust", "desc": "二格飞针点刺，恢复 20 点真气。" + comp_tag},
			{"id": "xiaotang_needle_pierce", "hk": "2", "label": "飞针辨脉", "qi": 20, "cd": 0, "range": 3, "shape": "line2", "mult": 1.25 + comp_mult_bonus, "form": "chuanyun_thrust", "desc": "消耗 20 真气 · 最远三格银针贯刺敌手。" + comp_tag},
			{"id": "xiaotang_herb_mend", "hk": "3", "label": "青囊回春", "qi": 25, "cd": 1, "range": 1, "shape": "self_aura", "mult": 1.05 + comp_mult_bonus, "heal": 6 + comp_heal_bonus, "ward": true, "form": "dual_taiji_array", "desc": "消耗 25 真气 · 为全队恢复 %d 点气血并结护身草药盾！" % (6 + comp_heal_bonus) + comp_tag},
			{"id": "xiaotang_mist_blossom", "hk": "4", "label": "百草雾阵", "qi": 30, "cd": 2, "range": 2, "shape": "cross", "mult": 1.32 + comp_mult_bonus, "form": "myriad_swords_return", "desc": "消耗 30 真气 · 在目标五格洒下药雾轰击敌阵。" + comp_tag},
		]
	elif uid == "yunzhou" or "云舟" in uname:
		raw_comp_skills = [
			{"id": "yunzhou_basic", "hk": "1", "label": "判笔点穴", "qi": -22, "cd": 0, "range": 2, "shape": "single", "mult": 1.0 + comp_mult_bonus, "form": "tinglan_quick_frost", "desc": "二格判笔点穴，恢复 22 点真气。" + comp_tag},
			{"id": "yunzhou_brush_pierce", "hk": "2", "label": "竹简破势", "qi": 20, "cd": 0, "range": 2, "shape": "line2", "mult": 1.25 + comp_mult_bonus, "breaks": true, "form": "tinglan_frost_pierce", "desc": "消耗 20 真气 · 直线点破破绽，并打断敌方蓄势！" + comp_tag},
			{"id": "yunzhou_shatter_push", "hk": "3", "label": "推演生门", "qi": 25, "cd": 1, "range": 1, "shape": "single_push", "mult": 1.30 + comp_mult_bonus, "breaks": true, "shatter_shield": true, "form": "tiaoyue_rise", "desc": "消耗 25 真气 · 震退 1 格并震碎剑盾与蓄势！" + comp_tag},
			{"id": "yunzhou_ink_array", "hk": "4", "label": "墨阵封门", "qi": 35, "cd": 2, "range": 3, "shape": "cross", "mult": 1.42 + comp_mult_bonus, "breaks": true, "form": "nine_heavens_thunder", "desc": "消耗 35 真气 · 射程 3 格玄机墨阵十字破招！" + comp_tag},
		]
	elif uid in ["chuxi", "fellow_chuxi"] or "楚汐" in uname:
		var w_c := str(u.get("weapon_variant", _build_profile.get("chuxi_weapon", "fan")))
		if w_c == "umbrella":
			raw_comp_skills = [
				{"id": "chuxi_umb_dianshui", "hk": "1", "label": "收伞点水", "qi": -25, "cd": 0, "range": 2, "shape": "pierce2", "shape_tag": "穿", "mult": 1.05 + comp_mult_bonus, "form": "windup_strike_a", "stage_effect": "windup_strike_a", "desc": "【收伞点水】合伞疾刺，以伞尖柔劲点破敌方重心，恢复 25 点真气。" + comp_tag},
				{"id": "chuxi_umb_qinglan", "hk": "2", "label": "听雨擎澜", "qi": 25, "cd": 0, "range": 2, "shape": "line2", "shape_tag": "线", "breaks": true, "mult": 1.28 + comp_mult_bonus, "form": "windup_strike_b", "stage_effect": "windup_strike_b", "desc": "【听雨擎澜】撑伞上挑掀起水墨清澜，打击直线目标并打断其蓄势意图。" + comp_tag},
				{"id": "chuxi_umb_yanyu", "hk": "3", "label": "烟雨归荷", "qi": 45, "cd": 2, "range": 2, "shape": "ring2", "shape_tag": "围", "heal": 4 + comp_heal_bonus, "ward": true, "mult": 1.35 + comp_mult_bonus, "form": "finisher_aoe", "stage_effect": "finisher_aoe", "desc": "【烟雨归荷】跃空旋伞引动烟雨莲阵，震伤周身敌军并赋予自身与邻格友方护盾。" + comp_tag},
				{"id": "chuxi_umb_guard", "hk": "4", "label": "伞骨卸锋", "qi": 0, "cd": 0, "range": 1, "shape": "guard_stance", "shape_tag": "格", "guard_kind": "umbrella_deflect", "mult": 0.0, "form": "guard_brace", "desc": "格挡姿态：偏转正面斩击与远程暗器，减少伤害并稳住朝向。" + comp_tag},
			]
		else:
			raw_comp_skills = [
				{"id": "chuxi_fan_fuhe", "hk": "1", "label": "拂荷", "qi": -25, "cd": 0, "range": 1, "shape": "single", "shape_tag": "单", "push": 1, "mult": 1.0 + comp_mult_bonus, "form": "windup_strike_a", "stage_effect": "windup_strike_a", "desc": "【拂荷】展扇轻挥，以柔和风劲击退身前之敌，恢复 25 点真气。" + comp_tag},
				{"id": "chuxi_fan_qinglian", "hk": "2", "label": "清涟叠浪", "qi": 20, "cd": 0, "range": 1, "shape": "arc3", "shape_tag": "扇", "push": 1, "mult": 1.22 + comp_mult_bonus, "form": "windup_strike_b", "stage_effect": "windup_strike_b", "desc": "【清涟叠浪】扬扇卷起西湖清风，对前方扇形范围造成伤害并附加 1 格震退。" + comp_tag},
				{"id": "chuxi_fan_gushan", "hk": "3", "label": "孤山飞花", "qi": 40, "cd": 2, "range": 2, "shape": "ring2", "shape_tag": "围", "ally_qi": 20, "mult": 1.38 + comp_mult_bonus, "form": "finisher_aoe", "stage_effect": "finisher_aoe", "desc": "【孤山飞花】旋扇布下听雨风阵，震伤周身两格敌军并为阵内友方回复真气。" + comp_tag},
				{"id": "chuxi_fan_guard", "hk": "4", "label": "青莲屏风", "qi": 0, "cd": 0, "range": 1, "shape": "guard_stance", "shape_tag": "格", "guard_kind": "fan_screen", "mult": 0.0, "form": "guard_brace", "desc": "格挡姿态：受正面攻击时大幅减伤，并抵消部分击退效果。" + comp_tag},
			]
	elif uid in ["hongying", "fellow_hongying"] or "红缨" in uname:
		var w_h := str(u.get("weapon_variant", _build_profile.get("hongying_weapon", "spear")))
		if w_h == "blades":
			raw_comp_skills = [
				{"id": "hongying_blades_zhanfeng", "hk": "1", "label": "双刀·斩风", "qi": -25, "cd": 0, "range": 1, "shape": "single", "shape_tag": "单", "mult": 1.05 + comp_mult_bonus, "form": "strike_a_fast", "stage_effect": "strike_a_fast", "desc": "【双刀·斩风】疾步掠身平挥双刀，迅捷斩击近身之敌，恢复 25 点真气。" + comp_tag},
				{"id": "hongying_blades_zhuofeng", "hk": "2", "label": "灼锋上挑", "qi": 25, "cd": 0, "range": 1, "shape": "single", "shape_tag": "单", "breaks": true, "shatter_shield": true, "flank_bonus": 0.25, "mult": 1.38 + comp_mult_bonus, "form": "strike_b_rise", "stage_effect": "strike_b_rise", "desc": "【灼锋上挑】贴身跃步自下而上挥出炽烈双刀弧光，适合侧翼切入后配合背袭打出高额单体破防。" + comp_tag},
				{"id": "hongying_blades_liuhuo", "hk": "3", "label": "流火旋斩", "qi": 45, "cd": 2, "range": 1, "shape": "ring2", "shape_tag": "围", "push": 1, "mult": 1.48 + comp_mult_bonus, "form": "finisher_aoe", "stage_effect": "finisher_aoe", "desc": "【流火旋斩】腾跃旋身斩出环形赤金刀风，压制贴脸围攻的复数敌军并震退。" + comp_tag},
				{"id": "hongying_blades_guard", "hk": "4", "label": "横刃护胸", "qi": 0, "cd": 0, "range": 1, "shape": "guard_stance", "shape_tag": "格", "guard_kind": "blade_guard", "mult": 0.0, "form": "guard_brace", "desc": "格挡姿态：短刀横架身前格挡，保持高机动贴身压迫。" + comp_tag},
			]
		else:
			raw_comp_skills = [
				{"id": "hongying_spear_zhanfeng", "hk": "1", "label": "双刀·斩风", "qi": -25, "cd": 0, "range": 1, "shape": "single", "shape_tag": "单", "mult": 1.05 + comp_mult_bonus, "form": "strike_a_fast", "stage_effect": "strike_a_fast", "desc": "【双刀·斩风】疾步掠身平挥双刀，迅捷斩击近身之敌，恢复 25 点真气。" + comp_tag},
				{"id": "hongying_spear_pozhen", "hk": "2", "label": "红缨·破阵", "qi": 25, "cd": 0, "range": 2, "shape": "pierce2", "shape_tag": "穿", "breaks": true, "pierce_def": true, "shatter_shield": true, "mult": 1.32 + comp_mult_bonus, "form": "windup_strike_b", "stage_effect": "windup_strike_b", "desc": "【红缨·破阵】挺枪突刺穿透直线两格敌军，无视部分减伤并附带破防。" + comp_tag},
				{"id": "hongying_spear_chihuang", "hk": "3", "label": "炽凰裂阵", "qi": 45, "cd": 2, "range": 2, "shape": "ring2", "shape_tag": "围", "push": 1, "breaks": true, "mult": 1.50 + comp_mult_bonus, "form": "finisher_aoe", "stage_effect": "finisher_aoe", "desc": "【炽凰裂阵】跃空施展枪刀合击，赤焰旋风重创范围内敌军并造成 1 格震退。" + comp_tag},
				{"id": "hongying_spear_guard", "hk": "4", "label": "横枪断流", "qi": 0, "cd": 0, "range": 1, "shape": "guard_stance", "shape_tag": "格", "guard_kind": "spear_counter", "mult": 0.0, "form": "guard_brace", "desc": "格挡姿态：稳守中门抵御正面重击，受击后回复少量真气并可触发反击。" + comp_tag},
			]
	elif uid == "ally_xiaozhige" or "止戈" in uname:
		raw_comp_skills = [
			{"id": "xiao_ally_guard", "hk": "1", "label": "玄铁护关斩", "qi": -25, "cd": 0, "range": 1, "shape": "single", "ward": true, "mult": 1.05 + comp_mult_bonus, "form": "windup_strike_a", "stage_effect": "windup_strike_a", "desc": "【玄铁护关斩】沉稳横剑平扫护关，回复 25 点真气并起护体铁壁。" + comp_tag},
			{"id": "xiao_ally_quake", "hk": "2", "label": "止戈震岳", "qi": 25, "cd": 0, "range": 2, "shape": "line2", "push": 1, "shatter_shield": true, "breaks": true, "mult": 1.32 + comp_mult_bonus, "form": "windup_strike_b", "stage_effect": "windup_strike_b", "desc": "【止戈震岳】重剑劲风震退 1 格并震碎护罡与蓄势。" + comp_tag},
			{"id": "xiao_ally_bastion", "hk": "3", "label": "无锋镇边", "qi": 40, "cd": 2, "range": 1, "shape": "ring2", "ward": true, "breaks": true, "mult": 1.42 + comp_mult_bonus, "form": "finisher_aoe", "stage_effect": "finisher_aoe", "desc": "【无锋镇边】横扫周身两格敌军并施以固守铁盾。" + comp_tag},
		]
	elif uid == "ally_moxiaosheng" or "笑生" in uname:
		raw_comp_skills = [
			{"id": "mo_ally_blade", "hk": "1", "label": "赤面快刃", "qi": -25, "cd": 0, "range": 1, "shape": "single", "flank_bonus": 0.25, "mult": 1.05 + comp_mult_bonus, "form": "strike_a_fast", "stage_effect": "strike_a_fast", "desc": "【赤面快刃】青城短刃疾斩近敌（侧背加伤），回复 25 点真气。" + comp_tag},
			{"id": "mo_ally_thread", "hk": "2", "label": "青城悬丝", "qi": 25, "cd": 0, "range": 2, "shape": "pierce2", "breaks": true, "mult": 1.28 + comp_mult_bonus, "form": "windup_strike_b", "stage_effect": "windup_strike_b", "desc": "【青城悬丝】红丝缠刃远刺两格并打断敌军蓄势。" + comp_tag},
			{"id": "mo_ally_illusion", "hk": "3", "label": "幻相破阵", "qi": 40, "cd": 2, "range": 2, "shape": "ring2", "breaks": true, "mult": 1.44 + comp_mult_bonus, "form": "finisher_aoe", "stage_effect": "finisher_aoe", "desc": "【幻相破阵】三面残影齐出震乱敌阵并留破绽。" + comp_tag},
		]
	elif uid == "ally_situ_qingmo" or "清墨" in uname:
		raw_comp_skills = [
			{"id": "situ_ally_ink", "hk": "1", "label": "判笔点墨", "qi": -25, "cd": 0, "range": 2, "shape": "single", "mult": 1.02 + comp_mult_bonus, "form": "chuanyun_thrust", "stage_effect": "strike_a_fast", "desc": "【判笔点墨】二格清墨笔锋点刺并回复 25 点真气。" + comp_tag},
			{"id": "situ_ally_seal", "hk": "2", "label": "藏经封招", "qi": 25, "cd": 0, "range": 2, "shape": "pierce2", "breaks": true, "inflict": {"inner": 2}, "mult": 1.28 + comp_mult_bonus, "form": "tinglan_frost_pierce", "stage_effect": "windup_strike_b", "desc": "【藏经封招】墨简横封两格敌军，打断蓄势并致内伤。" + comp_tag},
			{"id": "situ_ally_scroll", "hk": "3", "label": "万卷墨潮", "qi": 40, "cd": 2, "range": 2, "shape": "cross", "breaks": true, "ward": true, "mult": 1.42 + comp_mult_bonus, "form": "finisher_aoe", "stage_effect": "finisher_aoe", "desc": "【万卷墨潮】十字墨风席卷敌阵并护体回气。" + comp_tag},
		]
	elif uid == "ally_canglan_ke" or "苍澜" in uname:
		raw_comp_skills = [
			{"id": "canglan_ally_wave", "hk": "1", "label": "叠浪阔斩", "qi": -25, "cd": 0, "range": 1, "shape": "single", "mult": 1.08 + comp_mult_bonus, "form": "strike_a_fast", "stage_effect": "strike_a_fast", "desc": "【叠浪阔斩】阔刀怒涛近身重劈，回复 25 点真气。" + comp_tag},
			{"id": "canglan_ally_push", "hk": "2", "label": "惊涛震岸", "qi": 25, "cd": 0, "range": 1, "shape": "line2", "push": 1, "shatter_shield": true, "breaks": true, "mult": 1.32 + comp_mult_bonus, "form": "windup_strike_b", "stage_effect": "windup_strike_b", "desc": "【惊涛震岸】重刀震退 1 格并震碎护罡与蓄势。" + comp_tag},
			{"id": "canglan_ally_tide", "hk": "3", "label": "三峡怒潮", "qi": 40, "cd": 2, "range": 2, "shape": "arc3", "push": 1, "breaks": true, "mult": 1.48 + comp_mult_bonus, "form": "finisher_aoe", "stage_effect": "finisher_aoe", "desc": "【三峡怒潮】三格浪斩横扫逼水震退敌阵。" + comp_tag},
		]
	elif uid == "ally_hua_qianluo" or "千络" in uname:
		raw_comp_skills = [
			{"id": "hua_ally_needle", "hk": "1", "label": "金梭飞针", "qi": -25, "cd": 0, "range": 2, "shape": "single", "flank_bonus": 0.25, "mult": 1.04 + comp_mult_bonus, "form": "chuanyun_thrust", "stage_effect": "strike_a_fast", "desc": "【金梭飞针】二格朱丝银针点穴（侧背加伤），回复 25 点真气。" + comp_tag},
			{"id": "hua_ally_weave", "hk": "2", "label": "蜀锦缚势", "qi": 25, "cd": 0, "range": 2, "shape": "pierce2", "breaks": true, "inflict": {"blind": 1}, "mult": 1.28 + comp_mult_bonus, "form": "windup_strike_b", "stage_effect": "windup_strike_b", "desc": "【蜀锦缚势】彩丝绞刃穿透两格敌军并断蓄致盲。" + comp_tag},
			{"id": "hua_ally_brocade", "hk": "3", "label": "天锦穿云", "qi": 40, "cd": 2, "range": 2, "shape": "ring2", "breaks": true, "inflict": {"flaw": 1}, "mult": 1.46 + comp_mult_bonus, "form": "finisher_aoe", "stage_effect": "finisher_aoe", "desc": "【天锦穿云】朱丝飞针覆盖周身两格敌军并留破绽。" + comp_tag},
		]
	elif uid == "ally_shen_qiushui" or "秋水" in uname:
		raw_comp_skills = [
			{"id": "shen_ally_maple", "hk": "1", "label": "丹枫轻掠", "qi": -25, "cd": 0, "range": 1, "shape": "single", "flank_bonus": 0.22, "mult": 1.06 + comp_mult_bonus, "form": "strike_a_fast", "stage_effect": "strike_a_fast", "desc": "【丹枫轻掠】枫影细剑疾掠侧袭，回复 25 点真气。" + comp_tag},
			{"id": "shen_ally_ripples", "hk": "2", "label": "花港惊澜", "qi": 25, "cd": 0, "range": 2, "shape": "line2", "breaks": true, "ward": true, "mult": 1.30 + comp_mult_bonus, "form": "tinglan_frost_pierce", "stage_effect": "windup_strike_b", "desc": "【花港惊澜】清波剑势破招两格并凝护体。" + comp_tag},
			{"id": "shen_ally_autumn", "hk": "3", "label": "秋水映枫", "qi": 40, "cd": 2, "range": 2, "shape": "cross", "heal": 3, "breaks": true, "mult": 1.45 + comp_mult_bonus, "form": "finisher_aoe", "stage_effect": "finisher_aoe", "desc": "【秋水映枫】十字枫影剑气扫荡敌阵并回血。" + comp_tag},
		]
	elif uid == "ally_li_cangya" or "苍崖" in uname:
		raw_comp_skills = [
			{"id": "li_ally_heavy", "hk": "1", "label": "断崖沉劈", "qi": -25, "cd": 0, "range": 1, "shape": "single", "ward": true, "mult": 1.08 + comp_mult_bonus, "form": "windup_strike_a", "stage_effect": "windup_strike_a", "desc": "【断崖沉劈】古剑重击并立护体，回复 25 点真气。" + comp_tag},
			{"id": "li_ally_shatter", "hk": "2", "label": "剑冢碎甲", "qi": 25, "cd": 0, "range": 1, "shape": "line2", "push": 1, "shatter_shield": true, "breaks": true, "mult": 1.36 + comp_mult_bonus, "form": "windup_strike_b", "stage_effect": "windup_strike_b", "desc": "【剑冢碎甲】重锋震退 1 格并彻底震碎护盾蓄势。" + comp_tag},
			{"id": "li_ally_roar", "hk": "3", "label": "万剑齐鸣", "qi": 40, "cd": 2, "range": 2, "shape": "ring2", "breaks": true, "shatter_shield": true, "mult": 1.50 + comp_mult_bonus, "form": "finisher_aoe", "stage_effect": "finisher_aoe", "desc": "【万剑齐鸣】剑冢古意席卷四周两格敌军并碎盾！" + comp_tag},
		]
	else:
		raw_comp_skills = [
			{"id": "tinglan_basic", "hk": "1", "label": "寒梅剑式", "qi": -20, "cd": 0, "range": 1, "shape": "single", "mult": 1.0 + comp_mult_bonus, "form": "tinglan_quick_frost", "desc": "轻灵点刺，恢复 20 点真气。" + comp_tag},
			{"id": "tinglan_pierce", "hk": "2", "label": "霜雪穿刺", "qi": 20, "cd": 0, "range": 2, "shape": "line2", "mult": 1.25 + comp_mult_bonus, "form": "tinglan_frost_pierce", "desc": "消耗 20 真气 · 直线两格寒光贯刺。" + comp_tag},
			{"id": "tinglan_crescent", "hk": "3", "label": "冰心回风", "qi": 25, "cd": 0, "range": 1, "shape": "arc3", "mult": 1.20 + comp_mult_bonus, "form": "tinglan_crescent_arc", "desc": "消耗 25 真气 · 前方三格霜弧连斩。" + comp_tag},
			{"id": "tinglan_seal", "hk": "4", "label": "截风断脉", "qi": 30, "cd": 2, "range": 2, "shape": "single", "mult": 1.35 + comp_mult_bonus, "breaks": true, "form": "tinglan_frost_blossom", "desc": "消耗 30 真气 · 射程 2 格寒剑封脉，可远程打断敌方蓄势！" + comp_tag},
		]
	return _apply_duet_qi_discount(hero_idx, raw_comp_skills)


func _companion_adjacent_to_hero() -> bool:
	if _battle == null or _battle.units.size() < 2:
		return false
	var h: Dictionary = _battle.units[0]
	var c: Dictionary = _battle.units[1]
	if int(c.get("team", 1)) != 0 or bool(c.get("cargo", false)) or int(c.get("hp", 0)) <= 0 or int(h.get("hp", 0)) <= 0:
		return false
	return int(_battle.call("distance", h["cell"], c["cell"])) == 1


func add_status(unit_idx: int, status_id: String, turns: int) -> void:
	if unit_idx < 0 or turns <= 0:
		return
	var st: Dictionary = _unit_status.get(unit_idx, {})
	st[status_id] = maxi(int(st.get(status_id, 0)), turns)
	_unit_status[unit_idx] = st


func has_status(unit_idx: int, status_id: String) -> bool:
	return int((_unit_status.get(unit_idx, {}) as Dictionary).get(status_id, 0)) > 0


func _consume_status(unit_idx: int, status_id: String) -> void:
	var st: Dictionary = _unit_status.get(unit_idx, {})
	st.erase(status_id)
	_unit_status[unit_idx] = st


func _tick_statuses() -> void:
	for k: Variant in _unit_status.keys():
		var st: Dictionary = _unit_status[k]
		for sid: Variant in st.keys():
			var rem := int(st[sid]) - 1
			if rem <= 0:
				st.erase(sid)
			else:
				st[sid] = rem
		_unit_status[k] = st


func unit_status_labels(unit_idx: int) -> Array[String]:
	var out: Array[String] = []
	if _battle == null or unit_idx < 0 or unit_idx >= _battle.units.size():
		return out
	var st: Dictionary = _unit_status.get(unit_idx, {})
	for sid: String in ["flaw", "inner", "poison", "blind", "disarm", "wet_slow"]:
		if int(st.get(sid, 0)) > 0:
			out.append("%s%d" % [STATUS_LABELS[sid], int(st[sid])])
	var u: Dictionary = _battle.units[unit_idx]
	if unit_idx == _enemy_banner_idx and not _enemy_banner_shattered and int(u.get("hp", 0)) > 0:
		out.push_front("阵眼")
	if bool(u.get("charging", false)) or _enemy_locked_intents.has(unit_idx):
		out.append(STATUS_LABELS["charge"])
	if int(_ward_turns.get(unit_idx, 0)) > 0:
		out.append(STATUS_LABELS["ward"])
	if unit_idx == _active_hero and _surge_active:
		out.append(STATUS_LABELS["surge"])
	return out


## Applies poison ticks to enemies at the start of the enemy round.
func _apply_poison_ticks() -> Array[String]:
	var notes: Array[String] = []
	for i in _battle.units.size():
		var u: Dictionary = _battle.units[i]
		if int(u.get("team", 0)) == 1 and int(u.get("hp", 0)) > 1 and has_status(i, "poison") and _damage_capacity(u) > 0:
			u["hp"] = int(u["hp"]) - 1
			notes.append("%s麻痹-1" % str(u.get("short_name", u.get("name", "敌"))))
	return notes


## Adjust already-resolved enemy hit events for 内伤 / 失明 on the attacker.
func _apply_enemy_status_modifiers(events: Array) -> void:
	for ev_v: Variant in events:
		if not (ev_v is Dictionary):
			continue
		var ev: Dictionary = ev_v
		# Telegraph damage already includes these statuses in the lock resolver.
		if ev.has("wentian") or str(ev.get("type", "")) != "hit":
			continue
		var atk := int(ev.get("index", -1))
		var tgt := int(ev.get("target", -1))
		if atk < 0 or tgt < 0 or tgt >= _battle.units.size():
			continue
		if int(_battle.units[atk].get("team", 0)) != 1 or int(_battle.units[tgt].get("team", 1)) != 0:
			continue
		var dmg := int(ev.get("damage", 0))
		if dmg <= 1:
			continue
		var new_dmg := dmg
		var tags: Array[String] = []
		if has_status(atk, "blind"):
			new_dmg = maxi(1, new_dmg / 2)
			tags.append("失明")
		if has_status(atk, "inner"):
			new_dmg = maxi(1, new_dmg - 2)
			tags.append("内伤")
		if has_status(atk, "wet_slow"):
			new_dmg = maxi(1, new_dmg - 1)
			tags.append("湿缓")
		var saved := dmg - new_dmg
		if saved > 0 and int(_battle.units[tgt].get("hp", 0)) > 0:
			_battle.units[tgt]["hp"] = mini(int(_battle.units[tgt].get("max_hp", 99)), int(_battle.units[tgt]["hp"]) + saved)
			ev["damage"] = new_dmg
			if ev.has("form_label"):
				ev["form_label"] = str(ev["form_label"]) + "·" + "/".join(tags)


func _skill_shape_tag(shape: String) -> String:
	match shape:
		"line2":
			return "线"
		"pierce2":
			return "穿"
		"arc3":
			return "扇"
		"cross":
			return "十"
		"ring2":
			return "围"
		"self_aura":
			return "身"
		"guard_stance":
			return "格"
		"blink_flank":
			return "瞬"
		"single_push":
			return "退"
	return "单"


func get_battle_report() -> Dictionary:
	return {
		"total_damage": int(_battle_stats.get("total_damage", 0)),
		"style_triggers": int(_battle_stats.get("style_triggers", 0)),
		"charge_breaks": int(_battle_stats.get("charge_breaks", 0)),
		"sig_casts": int(_battle_stats.get("sig_casts", 0)),
		"relic_triggers": int(_battle_stats.get("relic_triggers", 0)),
		"flank_hits": int(_battle_stats.get("flank_hits", 0)),
		"combo_casts": int(_battle_stats.get("combo_casts", 0)),
		"terrain_procs": int(_battle_stats.get("terrain_procs", 0)),
		"lock_dodges": int(_battle_stats.get("lock_dodges", 0)),
		"friendly_fire_tricks": int(_battle_stats.get("friendly_fire_tricks", 0)),
		"collision_chains": int(_battle_stats.get("collision_chains", 0)),
		"pos_duets": int(_battle_stats.get("pos_duets", 0)),
		"challenges": evaluate_battle_challenges(),
		"highlights": _battle_highlights.duplicate(),
		"rounds": _manual_round,
		"style_id": str(_build_profile.get("style_id", "style_songfeng")),
		"style_name": str(_build_profile.get("style_name", "松风正剑")),
		"style_archetype": str(_build_profile.get("style_archetype", "稳守反击")),
		"style_accent_hex": str(_build_profile.get("style_accent_hex", "#66e2b4")),
		"style_seal_text": str(_build_profile.get("style_seal_text", "松风")),
	}


func turn_phase() -> String:
	return _turn_phase


func cast_tianshu(tianshu_id: String) -> bool:
	if not manual_mode or _turn_phase != "player_input" or _active_hero < 0 or _battle == null:
		return false
	if bool(_tianshu_used.get(tianshu_id, false)):
		return false
	var arts: Array = _build_profile.get("tianshu_arts", []) as Array
	var picked := {}
	for a_v: Variant in arts:
		if a_v is Dictionary and str((a_v as Dictionary).get("id", "")) == tianshu_id:
			picked = a_v as Dictionary
			break
	if picked.is_empty():
		return false
	var cost := int(picked.get("qi", 25))
	var cur_qi := int(_unit_qi.get(_active_hero, 0))
	if cur_qi < cost:
		return false
	_unit_qi[_active_hero] = cur_qi - cost
	_tianshu_used[tianshu_id] = true
	_turn_snapshot_dirty = true

	var lbl := str(picked.get("label", "天书"))
	var caster_id := str((_battle.units[_active_hero] as Dictionary).get("id", "jiang"))
	var cut_title := "天书 · %s" % lbl
	var cut_sub := str(picked.get("desc", ""))
	var cut_seal := "天书"
	var cut_accent := "#ffe27a"
	match tianshu_id:
		"tianshu_zuoyou":
			_hero_moved = false
			_hero_move_origin = NO_CELL
			_hero_move_triggered_mech = false
			_surge_active = true
			add_status(_active_hero, "charge", 1)
			_recompute_reachable_hexes()
			_update_tactical_grid_preview()
			cut_title = "天书 · 左右双击"
			cut_sub = "一念双锋再动蓄势 · 身法重置且下一招必定暴击"
			cut_seal = "双绝"
			cut_accent = "#ffd966"
		"tianshu_tongqiang":
			for i: int in _battle.units.size():
				var u: Dictionary = _battle.units[i]
				if int(u.get("team", 1)) == 0 and int(u.get("hp", 0)) > 0 and not bool(u.get("cargo", false)) and not bool(u.get("gate", false)):
					u["hp"] = mini(int(u.get("max_hp", 20)), int(u.get("hp", 0)) + 8)
					_ward_turns[i] = maxi(int(_ward_turns.get(i, 0)), 2)
					add_status(i, "ward", 2)
			cut_title = "天书 · 铜墙铁壁"
			cut_sub = "不破金身护体回春 · 全队气血 +8 且护体两回合"
			cut_seal = "金身"
			cut_accent = "#6ef0c8"
		"tianshu_weiwo":
			for i: int in _battle.units.size():
				var u2: Dictionary = _battle.units[i]
				if int(u2.get("hp", 0)) <= 0 or bool(u2.get("cargo", false)) or bool(u2.get("gate", false)):
					continue
				if int(u2.get("team", 0)) == 1:
					add_status(i, "flaw", 1)
				elif int(u2.get("team", 0)) == 0:
					_unit_qi[i] = mini(100, int(_unit_qi.get(i, 0)) + 20)
			cut_title = "天书 · 万剑归宗"
			cut_sub = "剑阵敕令压阵破敌 · 敌全破绽且全队真气 +20"
			cut_seal = "万剑"
			cut_accent = "#ffe47a"

	if is_instance_valid(_forecast_lbl):
		_forecast_lbl.text = "★ 施展天书「%s」：%s" % [lbl, str(picked.get("desc", ""))]
	dramatic_cutin.emit("tianshu", caster_id, cut_title, cut_sub, cut_seal)
	combat_mood_triggered.emit(caster_id, "江砚秋", true, "fierce", "天书真诀", 1.5)
	_play_stage_audio("cutin_gong", 1.0)
	if is_instance_valid(_stage) and _stage.has_method("play_dramatic_cutin_fx"):
		_stage.call("play_dramatic_cutin_fx", _active_hero, "tianshu_weiwo" if tianshu_id == "tianshu_weiwo" else "tianshu", cut_accent)
	skill_cast.emit("天书绝招", lbl, true)
	WuxiaUiSfx.play(_view, "combo_gong", -2.5)
	WuxiaUiSfx.play_for_emote(_view, "qi", -3.0)
	_check_dual_grandmaster_phase()
	_view.call("_refresh_lineup")
	_refresh_command_ui()
	hud_changed.emit()
	return true


func _on_battle_boss_phase_awakened(_phase_num: int, _phase_title: String) -> void:
	if _battle == null:
		return
	if str(_battle.get_meta("ch3_stop_id", "")) == "ch3_round3_grandmaster":
		_check_dual_grandmaster_phase()
		return
	var bi := -1
	for i in _battle.units.size():
		var uid := str(_battle.units[i].get("id", ""))
		if uid == "boss_xuanxiao" or uid == "ch2_cangyuan_boss":
			bi = i
			break
	if bi < 0 and _battle.units.size() > 2:
		bi = 2
	if bi >= 0:
		_emit_awakening_cutin(bi)


func _emit_battle_banter(key: String) -> void:
	if _banter_fired.has(key) or not BATTLE_BANTER_LINES.has(key):
		return
	_banter_fired[key] = true
	var line := str(BATTLE_BANTER_LINES.get(key, ""))
	var spk: Dictionary = BATTLE_BANTER_SPEAKERS.get(key, {}) as Dictionary
	turn_state_changed.emit(line)
	_record_highlight(line)
	battle_banter_triggered.emit(str(spk.get("id", "jiang")), str(spk.get("name", "侠客")), line)
	match key:
		"mo_red_mask", "mo_ink_mask", "mo_cracked_chuxi":
			_try_play_battle_voice("bark_moxiaosheng_phantom", "moxiaosheng", true)
		"xiao_seal_array", "xiao_half_hp_tinglan":
			_try_play_battle_voice("bark_xiaozhige_seal", "xiaozhige", true)
		"north_pass_iron":
			_try_play_battle_voice("bark_hongying_chihuang", "hongying", true)
		"lu_chenzhou_awaken":
			_try_play_battle_voice("bark_luchenzhou_awaken", "lu_chenzhou", true)
		"xie_qingqiu_awaken":
			_try_play_battle_voice("bark_xieqingqiu_awaken", "xie_qingqiu", true)
		"guantao_awaken":
			_try_play_battle_voice("bark_guantao_awaken", "guantao", true)


func _set_battle_music_intensity(level: float) -> void:
	if not is_inside_tree():
		return
	var tree := get_tree()
	if tree == null or tree.root == null:
		return
	var md := tree.root.find_child("WuxiaMusicDirector", true, false)
	if md != null and md.has_method("set_intensity_layer"):
		md.call("set_intensity_layer", level)


func _emit_awakening_cutin(unit_idx: int) -> void:
	if _battle == null or unit_idx < 0 or unit_idx >= _battle.units.size():
		return
	if _boss_half_barked.has(unit_idx):
		return
	_boss_half_barked[unit_idx] = true
	var u: Dictionary = _battle.units[unit_idx]
	var uid := str(u.get("id", ""))
	var uname := str(u.get("name", "强敌"))
	var title := "%s · 剑意觉醒" % uname
	var sub := "「接我真章！」 · 气势高涨，进入背水强攻"
	var seal := "觉醒"
	match uid:
		"boss_xuanxiao":
			title = "玄霄 · 万剑剑罡觉醒"
			sub = "「既见归茶剑纹，且接我问天一剑！」 · 护体剑罡展开，攻击上升"
			seal = "剑罡"
			_emit_battle_banter("xuanxiao_awaken")
		"ch2_cangyuan_boss":
			title = "苍玄 · 古坛剑灵觉醒"
			sub = "「以青松剑骨接我古坛万剑！」 · 护体剑罡展开，剑意大盛"
			seal = "剑主"
			_emit_battle_banter("cangyuan_awaken")
		"boss_moxiaosheng":
			title = "莫笑生 · 青城幻相"
			sub = "「撕下画皮时，唱的不都是同一出荒唐戏！」 · 三面残影齐出，攻势诡变"
			seal = "变脸"
			_try_play_battle_voice("bark_moxiaosheng_phantom", "moxiaosheng", true)
		"boss_xiaozhige":
			u["sword_shield"] = maxi(int(u.get("sword_shield", 0)), 2)
			u["charging"] = true
			u["charging_label"] = "归寂封剑"
			title = "萧止戈 · 归寂封剑"
			sub = "「止戈为武，替天下收剑！」 · 无锋重剑凝出玄铁罡阵，蓄势横扫"
			seal = "归寂"
			_emit_battle_banter("xiao_half_hp_tinglan")
		"ch2_lu_chenzhou":
			title = "陆沉舟 · 青城重刀真章"
			sub = "「刀锋所指，何须退步！」 · 宿敌战意正盛，攻势加倍"
			seal = "真章"
			_emit_battle_banter("lu_chenzhou_awaken")
		"ch2_xie_qingqiu":
			title = "谢清秋 · 烟雨剑心觉醒"
			sub = "「西湖风雨起势，且试此剑！」 · 身法提速，剑气如潮"
			seal = "觉醒"
			_emit_battle_banter("xie_qingqiu_awaken")
		"ch2_guantao_master":
			title = "余观涛 · 蜀山青松剑意"
			sub = "「好小子，便让你见识蜀山真传！」 · 剑势全开"
			seal = "真传"
			_emit_battle_banter("guantao_awaken")
		"fellow_tinglan":
			title = "沈听岚 · 听雨连剑"
			sub = "「砚秋，接我这式听雨回锋！」 · 剑势清寒，连击逼近"
			seal = "切磋"
			_try_play_battle_voice("bark_tinglan_skill", "tinglan", true)
		"fellow_xiaotang":
			title = "唐小棠 · 灵针回春"
			sub = "「可别小瞧药谷银针，看招！」 · 灵针点穴，气脉回升"
			seal = "银针"
			_try_play_battle_voice("bark_xiaotang_skill", "xiaotang", true)
		"fellow_yunzhou":
			title = "顾云舟 · 棋局破阵"
			sub = "「棋眼已成，且试我墨竹点穴！」 · 阵势收束，步法加速"
			seal = "棋眼"
			_try_play_battle_voice("bark_yunzhou_skill", "yunzhou", true)
		"fellow_guantao":
			title = "余观涛 · 蜀山青松剑意"
			sub = "「好小子，且接师叔一式青松破岳！」 · 剑势全开"
			_try_play_battle_voice("bark_guantao_awaken", "guantao", true)
			seal = "真传"
		"situ_qingmo":
			title = "司徒清墨 · 古谱藏锋"
			sub = "「墨韵化剑，且接残谱终章！」 · 剑意凝实"
			seal = "藏经"
			_emit_battle_banter("situ_qingmo_awaken")
		"li_cangya":
			title = "厉苍崖 · 断崖万剑鸣"
			sub = "「百剑齐啸，莫退半步！」 · 破甲蓄势"
			seal = "剑狂"
			_emit_battle_banter("li_cangya_awaken")
		"canglan_ke":
			title = "苍澜客 · 三峡分浪剑"
			sub = "「借三峡惊浪，试你下盘！」 · 水剑急袭"
			seal = "水剑"
			_emit_battle_banter("canglan_ke_awaken")
		"chisong_zi":
			title = "赤松子 · 丹霞护鼎火"
			sub = "「火盛鼎鸣，接我重杖一击！」 · 烈锋加身"
			seal = "丹火"
			_emit_battle_banter("chisong_zi_awaken")
		"hua_qianluo":
			title = "花千络 · 金梭漫霞"
			sub = "「朱霞缠丝，看你怎么脱身！」 · 快刃连击"
			seal = "绣刃"
			_emit_battle_banter("hua_qianluo_awaken")
		"pei_qingci":
			title = "裴清辞 · 草堂秋风剑"
			sub = "「诗韵化锋，竹露不落！」 · 剑势轻灵"
			seal = "诗剑"
			_emit_battle_banter("pei_qingci_awaken")
		"liu_qianshang":
			title = "柳千盏 · 醉荷踏浪剑"
			sub = "「酒浓剑热，接我一式泼墨醉！」 · 醉步诡锋"
			seal = "醉荷"
			_emit_battle_banter("liu_qianshang_awaken")
		"shen_qiushui":
			title = "沈秋水 · 丹枫惊鲤"
			sub = "「枫落无声，剑至如水！」 · 疾风追刺"
			seal = "丹枫"
			_emit_battle_banter("shen_qiushui_awaken")
	dramatic_cutin.emit("boss_awaken", uid, title, sub, seal)
	_set_battle_music_intensity(1.0)
	trigger_gamepad_rumble(0.35, 0.68, 0.22)
	combat_mood_triggered.emit(uid, uname, false, "fierce", "剑意觉醒", 1.7)
	_play_stage_audio("cutin_gong", 1.0)
	skill_cast.emit(uname, "剑意觉醒 · 接我真章", false)
	if is_instance_valid(_stage) and _stage.has_method("play_dramatic_cutin_fx"):
		_stage.call("play_dramatic_cutin_fx", unit_idx, "boss_awaken", "#ff6854")
	WuxiaUiSfx.play(_view, "combo_gong", -2.0)


func _dual_boss_indices() -> Vector2i:
	var cang_i := -1
	var guan_i := -1
	if _battle == null:
		return Vector2i(-1, -1)
	for i in _battle.units.size():
		var uid := str((_battle.units[i] as Dictionary).get("id", ""))
		if uid == "ch2_cangyuan_boss":
			cang_i = i
		elif uid == "ch2_guantao_master":
			guan_i = i
	return Vector2i(cang_i, guan_i)


func _check_dual_grandmaster_phase() -> void:
	if _battle == null or str(_battle.get_meta("ch3_stop_id", "")) != "ch3_round3_grandmaster":
		return
	var idxs := _dual_boss_indices()
	var ci := idxs.x
	var gi := idxs.y
	if ci < 0 or gi < 0:
		return
	var cu: Dictionary = _battle.units[ci]
	var gu: Dictionary = _battle.units[gi]
	var c_hp := int(cu.get("hp", 0))
	var c_max := maxi(1, int(cu.get("max_hp", 40)))
	var g_hp := int(gu.get("hp", 0))
	var g_max := maxi(1, int(gu.get("max_hp", 32)))

	# Phase 3: Exactly one Grandmaster defeated while the other stands
	if not _dual_master_stand_triggered and ((c_hp <= 0 and g_hp > 0) or (g_hp <= 0 and c_hp > 0)):
		_dual_master_stand_triggered = true
		_dual_master_phase = 3
		var surv_i := gi if c_hp <= 0 else ci
		var su: Dictionary = _battle.units[surv_i]
		var su_id := str(su.get("id", ""))
		_boss_half_barked[surv_i] = true
		su["sword_shield"] = maxi(int(su.get("sword_shield", 0)), 1)
		su["power"] = int(su.get("power", 5)) + 1
		var s_title := "余观涛 · 蜀山青松孤峰绝剑" if su_id == "ch2_guantao_master" else "苍玄 · 古坛剑灵孤峰绝剑"
		var s_sub := "「既已破除剑灵，便接师叔这压阵一剑！」 · 攻防全开，剑意入化境" if su_id == "ch2_guantao_master" else "「师叔暂退！以青松剑骨独接古坛万剑归宗！」 · 剑罡重凝，背水一战"
		dramatic_cutin.emit("boss_awaken", su_id, s_title, s_sub, "终阵")
		_play_stage_audio("dual_boss_horn", 1.0)
		WuxiaUiSfx.play(_view, "combo_gong", -2.0)
		skill_cast.emit(str(su.get("name", "宗师")), "宗师背水 · 终阵绝剑", false)
		if is_instance_valid(_stage) and _stage.has_method("play_dual_master_phase_fx"):
			_stage.call("play_dual_master_phase_fx", surv_i, surv_i, true)
		return

	# Phase 2: Both alive and either drops <= 60% HP
	if _dual_master_phase < 2 and c_hp > 0 and g_hp > 0 and (c_hp * 10 <= c_max * 6 or g_hp * 10 <= g_max * 6):
		_dual_master_phase = 2
		_boss_half_barked[ci] = true
		_boss_half_barked[gi] = true
		cu["sword_shield"] = maxi(int(cu.get("sword_shield", 0)), 2)
		cu["power"] = int(cu.get("power", 6)) + 1
		gu["charging"] = true
		gu["power"] = int(gu.get("power", 5)) + 1
		dramatic_cutin.emit(
			"dual_boss",
			"ch2_cangyuan_boss|ch2_guantao_master",
			"苍玄 × 余观涛 · 双宗师合剑阵",
			"「双宗同气，剑罡再起！」 · 先破余师叔蓄势，再碎古坛剑罡！",
			"双宗"
		)
		_play_stage_audio("dual_boss_horn", 1.2)
		WuxiaUiSfx.play(_view, "combo_gong", -2.0)
		skill_cast.emit("双宗师合阵", "苍玄剑罡 · 青松合击", false)
		if is_instance_valid(_stage) and _stage.has_method("play_dual_master_phase_fx"):
			_stage.call("play_dual_master_phase_fx", ci, gi, false)


func _dual_boss_hud_state() -> Dictionary:
	if _battle == null or str(_battle.get_meta("ch3_stop_id", "")) != "ch3_round3_grandmaster":
		return {}
	var idxs := _dual_boss_indices()
	if idxs.x < 0 or idxs.y < 0:
		return {}
	var cu: Dictionary = _battle.units[idxs.x]
	var gu: Dictionary = _battle.units[idxs.y]
	var p_lbl := "一阶 · 双宗试剑"
	if _dual_master_phase == 2:
		p_lbl = "二阶 · 苍玄青松合阵"
	elif _dual_master_phase >= 3:
		p_lbl = "终阶 · 宗师背水绝剑"
	return {
		"phase": _dual_master_phase,
		"phase_label": p_lbl,
		"cang_hp": maxi(0, int(cu.get("hp", 0))),
		"cang_max": maxi(1, int(cu.get("max_hp", 40))),
		"cang_shield": int(cu.get("sword_shield", 0)),
		"guan_hp": maxi(0, int(gu.get("hp", 0))),
		"guan_max": maxi(1, int(gu.get("max_hp", 32))),
		"guan_charging": bool(gu.get("charging", false)),
	}


# Same pre-defence damage for the field warning, enemy intent and actual strike.
func _locked_damage(enemy_idx: int, lock_d: Dictionary, actor: Dictionary) -> int:
	var raw_dmg := maxi(2, int(lock_d.get("damage", maxi(4, int(actor.get("power", 4)) + 2))))
	if has_status(enemy_idx, "inner"):
		raw_dmg = maxi(1, raw_dmg - 2)
	if has_status(enemy_idx, "blind"):
		raw_dmg = maxi(1, raw_dmg / 2)
	if has_status(enemy_idx, "wet_slow"):
		raw_dmg = maxi(1, raw_dmg - 1)
	return raw_dmg


func _wentian_hud_state() -> Dictionary:
	var lock := _wentian.sanctum_lock
	var cells: Array[Vector2i] = []
	cells.assign(lock.get("cells", []))
	var target := int(lock.get("target_idx", -1))
	var occupant := _wentian.unit_at(cells[0]) if not cells.is_empty() else -1
	var danger := target >= 0 and occupant == target
	return {
		"phase": _wentian.boss_phase, "boss": _wentian.sanctum_boss,
		"locked": not lock.is_empty(), "target": target, "cells": cells,
		"occupant": occupant, "in_danger": danger,
		"guarded": danger and not _aegis_guard_used_round and _find_aegis_partner(target, cells[0]) >= 0,
		"damage": 0 if lock.is_empty() else _locked_damage(_wentian.sanctum_boss, lock, _wentian.units[_wentian.sanctum_boss]),
		"protected": _wentian.sanctum_protected(),
		"floor_hp": int(_wentian.units[_wentian.sanctum_boss].max_hp) / 2 if _wentian.sanctum_protected() else 0,
		"stones": _wentian.get_mechanism_cells().size(), "result": _wentian.sanctum_result,
		"label": str(lock.get("label", "")), "lock_phase": int(lock.get("phase", 0)),
	}


func _on_wentian_stone(_cell: Vector2i, label: String) -> void:
	# Stone damage is applied before any other targets in a multi-hit art.
	var cleared := false
	if _enemy_locked_intents.erase(_wentian.sanctum_boss):
		cleared = true
	for ei_v: Variant in _enemy_locked_intents.keys().duplicate():
		var ei := int(ei_v)
		if ei >= 0 and ei < _wentian.units.size() and int(_wentian.units[ei].get("interrupted_beat", -1)) > int(_wentian.tick):
			_enemy_locked_intents.erase(ei)
			cleared = true
	if cleared:
		_battle_stats.charge_breaks += 1
		_record_highlight("第%d合 · %s破招打断" % [_manual_round, label])
		_sync_wentian_lock_grid()


func _sync_wentian_lock_grid() -> void:
	var grid := _tactical_grid()
	if is_instance_valid(grid):
		var cells := get_all_locked_danger_cells()
		grid.call("set_locked_cells", cells)
		grid.call("set_threat_cells", cells)
		if grid.has_method("set_banner_cells"):
			grid.call("set_banner_cells", _current_banner_cells())


func _wentian_break_event(event: Dictionary) -> void:
	if _wentian == null or _wentian.sanctum_lock.is_empty() or int(event.target) != _wentian.sanctum_boss:
		return
	_wentian.resolve_sanctum_lock(event, "break")
	_sync_wentian_lock_grid()


func _damage_capacity(unit: Dictionary) -> int:
	return _wentian.damage_capacity(unit) if _wentian != null else int(unit.hp)


func hud_state() -> Dictionary:
	var tianshu_list: Array[Dictionary] = []
	var hero_qi := int(_unit_qi.get(_active_hero, 0)) if _active_hero >= 0 else 0
	for a_v: Variant in (_build_profile.get("tianshu_arts", []) as Array):
		if a_v is Dictionary:
			var td := a_v as Dictionary
			var tid := str(td.get("id", ""))
			var tcost := int(td.get("qi", 25))
			var used := bool(_tianshu_used.get(tid, false))
			tianshu_list.append({
				"id": tid,
				"label": str(td.get("label", "")),
				"cost": tcost,
				"used": used,
				"usable": (not used) and hero_qi >= tcost and _turn_phase == "player_input",
				"desc": str(td.get("desc", "")),
			})
	var out := {
		"phase": _turn_phase,
		"manual": manual_mode,
		"auto_pilot": auto_pilot_enabled,
		"round": _manual_round,
		"active_hero": _active_hero,
		"can_undo_move": can_undo_move(),
		"can_undo_turn": can_undo_turn(),
		"battle_speed": _battle_speed,
		"gongti": str(_build_profile.get("gongti_name", "无名吐纳")),
		"gongti_desc": str(_build_profile.get("gongti_desc", "")),
		"talent_name": str(_build_profile.get("talent_name", "武学通才")),
		"style_id": str(_build_profile.get("style_id", "style_songfeng")),
		"style_name": str(_build_profile.get("style_name", "松风正剑")),
		"style_battle_tag": str(_build_profile.get("style_battle_tag", "松风正剑 · 稳守")),
		"style_desc": str(_build_profile.get("style_desc", "")),
		"style_accent_hex": str(_build_profile.get("style_accent_hex", "#66e2b4")),
		"style_banner_bg": str(_build_profile.get("style_banner_bg", "#163b2f")),
		"style_seal_text": str(_build_profile.get("style_seal_text", "松风")),
		"sword_name": str(_build_profile.get("sword_name", "青松木剑")),
		"armor_name": str(_build_profile.get("armor_name", "听雨青衫")),
		"charm_name": str(_build_profile.get("charm_name", "听雨竹牌")),
		"sword_temper": int(_build_profile.get("sword_temper", 0)),
		"armor_temper": int(_build_profile.get("armor_temper", 0)),
		"charm_temper": int(_build_profile.get("charm_temper", 0)),
		"set_summary_text": str(_build_profile.get("set_summary_text", "未成套")),
		"equip_summary_text": str(_build_profile.get("equip_summary_text", "")),
		"active_relic_passives": (_build_profile.get("active_relic_passives", []) as Array).duplicate(true),
		"companion_relic": (_build_profile.get("companion_relic", {}) as Dictionary).duplicate(true),
		"companion_tier_label": str((_build_profile.get("companion_growth", {}) as Dictionary).get("tier_label", "")),
		"show_all_threat": _show_all_threat,
		"pending_confirm_cell": _pending_confirm_cell,
		"all_arts_practice": _all_arts_practice,
		"practice_style_short": str(_build_profile.get("style_short", "松风")),
		"practice_page_label": str((PRACTICE_ART_PAGES[_practice_art_page % PRACTICE_ART_PAGES.size()] as Dictionary).get("label", "蜀山正剑 1/3")),
		"practice_tier_id": _practice_tier_id,
		"practice_tier_label": _practice_tier_label,
		"first_battle_coach_step": _first_battle_coach_step,
		"first_battle_coach_done": SettingsStore.is_first_battle_coach_done(),
		"tianshu": tianshu_list,
		"terrain": _active_terrain_spec(),
		"bond_boosted": bool((_build_profile.get("combo_skill", {}) as Dictionary).get("bond_boosted", false)),
		"year_bond_tier": _year_bond_tier,
		"charge_breaks": int(_battle_stats.get("charge_breaks", 0)),
		"combo_casts": int(_battle_stats.get("combo_casts", 0)),
		"pos_duets": int(_battle_stats.get("pos_duets", 0)),
		"lock_dodges": int(_battle_stats.get("lock_dodges", 0)),
		"collision_chains": int(_battle_stats.get("collision_chains", 0)),
		"friendly_fire_tricks": int(_battle_stats.get("friendly_fire_tricks", 0)),
		"challenges": evaluate_battle_challenges(),
		"forecast": _forecast_lbl.text if is_instance_valid(_forecast_lbl) else "",
	}
	if is_instance_valid(_view) and _view.get_meta("mentor_review_enabled", false):
		out["courtyard_tip"] = _view.call("courtyard_tip")
	if _battle != null and _battle.has_meta("ch0_tutorial_skirmish") and _active_hero == 0:
		out["style_name"] = "未入山门"
		out["style_battle_tag"] = "市井护身"
		out["gongti"] = "寻常气力"
		out["gongti_desc"] = "尚未修习内功与蜀山剑诀，全凭寻常胆气与谋生身手护人。"
		out["sword_name"] = "手边旧物"
		out["style_desc"] = "以出身谋生本领周旋护身，等待听岚剑鞘介入合击。"
	if _battle == null:
		return out
	if _active_hero >= 0 and _active_hero < _battle.units.size():
		var any_enemy_charging := false
		for ei_chk in _battle.units.size():
			var eu_chk: Dictionary = _battle.units[ei_chk]
			if int(eu_chk.get("team", 0)) == 1 and int(eu_chk.get("hp", 0)) > 0 and (bool(eu_chk.get("charging", false)) or _enemy_locked_intents.has(ei_chk)):
				any_enemy_charging = true
				break
		var u: Dictionary = _battle.units[_active_hero]
		var uid_h := str(u.get("id", ""))
		var can_swap_w := uid_h in ["chuxi", "fellow_chuxi", "hongying", "fellow_hongying"]
		var swap_lbl := "换兵[E]"
		if uid_h in ["chuxi", "fellow_chuxi"]:
			var cw := str(u.get("weapon_variant", _build_profile.get("chuxi_weapon", "fan")))
			swap_lbl = "换扇[E]" if cw == "umbrella" else "换伞[E]"
		elif uid_h in ["hongying", "fellow_hongying"]:
			var hw := str(u.get("weapon_variant", _build_profile.get("hongying_weapon", "spear")))
			swap_lbl = "换枪[E]" if hw == "blades" else "双刀[E]"
		out["can_swap_weapon"] = can_swap_w
		out["swap_weapon_label"] = swap_lbl
		out["hero"] = {
			"index": _active_hero,
			"id": uid_h,
			"name": str(u.get("name", "侠客")),
			"hp": int(u.get("hp", 0)),
			"max_hp": int(u.get("max_hp", 1)),
			"qi": int(_unit_qi.get(_active_hero, 0)),
			"moved": _hero_moved,
			"move_steps": _hero_move_steps(_active_hero),
			"facing": "右" if (_unit_facing.get(_active_hero, Vector2.RIGHT) as Vector2).x >= 0.0 else "左",
			"statuses": unit_status_labels(_active_hero),
			"ward": int(_ward_turns.get(_active_hero, 0)) > 0,
			"debuffed": has_status(_active_hero, "flaw") or has_status(_active_hero, "inner") or has_status(_active_hero, "poison") or has_status(_active_hero, "disarm"),
			"selected_skill_fierce": false,
		}
		var skills: Array[Dictionary] = []
		var sel_fierce := false
		var cur_qi := int(_unit_qi.get(_active_hero, 0))
		var cds: Dictionary = _unit_cd.get(_active_hero, {})
		for sk: Dictionary in _skills_for_hero(_active_hero):
			var sid := str(sk["id"])
			var cost := int(sk.get("qi", 0))
			var rem := int(cds.get(sid, 0))
			var is_counter := any_enemy_charging and (
				bool(sk.get("breaks", false))
				or bool(sk.get("shatter_shield", false))
				or str(sk.get("shape", "")) == "blink_flank"
				or "break" in sid or "flank" in sid or "wentian" in sid or "guiyuan" in sid
			)
			var is_ult_s := ("wentian" in sid) or ("guiyuan" in sid) or (str(sk.get("stage_effect", "")) == "finisher_aoe")
			if sid == _selected_skill_id and (cost >= 35 or bool(sk.get("combo", false)) or bool(sk.get("style_sig", false)) or is_counter or is_ult_s):
				sel_fierce = true
			skills.append({
				"id": sid,
				"label": str(sk.get("label", "")),
				"hk": str(sk.get("hk", "")),
				"cost": cost,
				"cd": rem,
				"shape": str(sk.get("shape_tag", _skill_shape_tag(str(sk.get("shape", "single"))))),
				"usable": (cost <= 0 or cur_qi >= cost) and rem <= 0,
				"selected": sid == _selected_skill_id,
				"combo": bool(sk.get("combo", false)),
				"style_sig": bool(sk.get("style_sig", false)),
				"can_counter_charge": is_counter,
				"accent_hex": str(sk.get("accent_hex", "")),
				"banner_bg_hex": str(sk.get("banner_bg_hex", "")),
				"ult": is_ult_s,
				"desc": str(sk.get("desc", "")),
			})
		out["hero"]["selected_skill_fierce"] = sel_fierce
		out["skills"] = skills
		var elix: Array[Dictionary] = []
		for el: Dictionary in Chapter1BuildSystem.ELIXIRS:
			var eid := str(el["id"])
			elix.append({"id": eid, "name": str(el["name"]), "hk": str(el["hk"]), "count": int(_elixir_stock.get(eid, 0))})
		out["elixirs"] = elix
	var order: Array[Dictionary] = []
	var enemies_intent: Array[Dictionary] = []
	var queue_list: Array[int] = []
	if _active_hero >= 0 and _turn_phase in ["player_input", "animating_player"]:
		queue_list.append(_active_hero)
	for q: int in _hero_queue:
		if q not in queue_list:
			queue_list.append(q)
	for qi_idx: int in queue_list:
		var qu: Dictionary = _battle.units[qi_idx]
		order.append({"index": qi_idx, "name": str(qu.get("short_name", qu.get("name", ""))), "team": 0, "active": qi_idx == _active_hero, "charging": false, "dead": int(qu.get("hp", 0)) <= 0})
	for i in _battle.units.size():
		var eu: Dictionary = _battle.units[i]
		if int(eu.get("team", 0)) == 1 and not bool(eu.get("cargo", false)) and not bool(eu.get("gate", false)):
			var e_dead := int(eu.get("hp", 0)) <= 0
			var e_intent := {} if e_dead else predict_enemy_intent(i)
			var order_row := {
				"index": i,
				"name": str(eu.get("short_name", eu.get("name", ""))),
				"team": 1,
				"active": _turn_phase == "animating_enemy",
				"charging": bool(eu.get("charging", false)) or _enemy_locked_intents.has(i),
				"dead": e_dead,
				"intent": e_intent,
			}
			if str(eu.get("id", "")) == "boss_moxiaosheng" and not e_dead:
				order_row["mask_phase"] = clampi(int(eu.get("mo_mask_phase", 0)), 0, 3)
			order.append(order_row)
			if not e_dead and not e_intent.is_empty():
				var intent_row := {
					"index": i,
					"id": str(eu.get("id", "")),
					"name": str(eu.get("short_name", eu.get("name", ""))),
					"full_name": str(eu.get("name", "")),
					"hp": int(eu.get("hp", 0)),
					"max_hp": maxi(1, int(eu.get("max_hp", 1))),
					"stunned": int(eu.get("mo_stun_turns", 0)) > 0 or int(eu.get("interrupted_beat", -1)) >= int(_battle.tick),
					"debuffed": has_status(i, "flaw") or has_status(i, "inner") or has_status(i, "poison"),
					"charging": bool(e_intent.get("charging", false)),
					"locked": bool(e_intent.get("locked", false)),
					"label": str(e_intent.get("label", "")),
					"est_damage": int(e_intent.get("est_damage", 0)),
					"range": int(e_intent.get("range", 1)),
					"target_name": str(e_intent.get("target_name", "我方")),
					"hint": str(e_intent.get("hint", "")),
					"counter_hint": str(e_intent.get("counter_hint", "")),
					"is_banner": (i == _enemy_banner_idx and not _enemy_banner_shattered),
				}
				if e_intent.has("mask_phase"):
					intent_row["mask_phase"] = int(e_intent["mask_phase"])
					intent_row["mask_name"] = str(e_intent.get("mask_name", ""))
				if e_intent.has("boss_badge"):
					intent_row["boss_badge"] = str(e_intent.get("boss_badge", ""))
				enemies_intent.append(intent_row)
	out["turn_order"] = order
	out["enemies_intent"] = enemies_intent
	if _hovered_cell != NO_CELL and _is_in_board(_hovered_cell):
		var hi := int(_battle.call("unit_at", _hovered_cell))
		if hi >= 0:
			var hu: Dictionary = _battle.units[hi]
			var is_hov_enemy := int(hu.get("team", 0)) == 1
			out["hover"] = {
				"index": hi,
				"id": str(hu.get("id", "")),
				"name": str(hu.get("name", "")),
				"team": int(hu.get("team", 0)),
				"hp": int(hu.get("hp", 0)),
				"max_hp": int(hu.get("max_hp", 1)),
				"qi": int(_unit_qi.get(hi, 0)),
				"statuses": unit_status_labels(hi),
				"stunned": int(hu.get("mo_stun_turns", 0)) > 0 or int(hu.get("interrupted_beat", -1)) >= int(_battle.tick),
				"facing": "右" if (_unit_facing.get(hi, Vector2.LEFT) as Vector2).x >= 0.0 else "左",
				"charging": bool(hu.get("charging", false)) or _enemy_locked_intents.has(hi),
				"threat_count": _preview_threat.size() if is_hov_enemy else 0,
				"intent": predict_enemy_intent(hi) if is_hov_enemy else {},
			}
		else:
			var t_hov := _active_terrain_spec()
			if not t_hov.is_empty() and _is_on_terrain_cell(_hovered_cell, t_hov):
				out["hover_terrain"] = {
					"title": str(t_hov.get("title", "地利格")),
					"short_rule": str(t_hov.get("short_rule", "")),
					"color": str(t_hov.get("color", "#7ef2d4")),
					"cell": _hovered_cell,
				}
	if _battle != null and _battle.has_meta("puzzle_spec"):
		var pz: Dictionary = _battle.get_meta("puzzle_spec") as Dictionary
		var p_lim := int(_battle.get("beat_limit")) if _battle.get("beat_limit") != null else int(pz.get("round_limit", 3))
		var rem_r := maxi(0, p_lim - maxi(0, int(_battle.tick) - 1))
		out["puzzle_banner"] = "【残局 · %s】限 %d 回合（余 %d 回合）｜ %s" % [
			str(pz.get("title", "")), p_lim, rem_r, str(pz.get("hint", "")),
		]
	else:
		out["puzzle_banner"] = ""
	if _wentian != null:
		out["wentian"] = _wentian_hud_state()
	out["dual_boss_hud"] = _dual_boss_hud_state()
	out["equipped_title"] = AchDir.equipped_title_label()
	return out


func _hero_move_steps(hero_idx: int) -> int:
	var base_m := int(_build_profile.get("move_range", 2)) if hero_idx == 0 else 2
	if _surge_active:
		base_m += 1
	var t_spec := _active_terrain_spec()
	if not t_spec.is_empty() and hero_idx >= 0 and hero_idx < _battle.units.size():
		if _is_on_terrain_cell((_battle.units[hero_idx] as Dictionary).get("cell", NO_CELL), t_spec):
			base_m += int(t_spec.get("move_bonus", 0))
	return base_m


func reachable_cells() -> Array[Vector2i]:
	return _reachable_hexes.duplicate()


func active_hero_index() -> int:
	return _active_hero


func can_undo_move() -> bool:
	return (
		manual_mode
		and _turn_phase == "player_input"
		and _active_hero >= 0
		and _battle != null
		and _hero_moved
		and _hero_move_origin != NO_CELL
		and not _hero_move_triggered_mech
		and _is_hex_open(_hero_move_origin)
	)


func undo_hero_move() -> bool:
	if not can_undo_move():
		return false
	var _undo_bid := str(_battle.get("id")) if (_battle != null and _battle.get("id") != null) else ""
	Telemetry.record_undo(_undo_bid)
	var u: Dictionary = _battle.units[_active_hero]
	u["cell"] = _hero_move_origin
	if bool(_view.get("enable_battle_review")):
		var rows: Array = _view.get("_review_rows")
		if not rows.is_empty() and rows.back().get("undoable_move", false):
			rows.pop_back()
	if _first_battle_coach_step == 2:
		_first_battle_coach_step = 1
	_unit_facing[_active_hero] = _hero_move_origin_facing
	_hero_moved = false
	_hero_move_origin = NO_CELL
	_hero_move_triggered_mech = false
	if is_instance_valid(_stage):
		if _stage.has_method("snap_actor_to_cell"):
			_stage.call("snap_actor_to_cell", _active_hero, u["cell"])
		else:
			_stage.call("present", _battle, false, _active_hero)
		_sync_standee_facing(_active_hero, _hero_move_origin_facing)
	_recompute_reachable_hexes()
	_rebuild_skill_buttons()
	_refresh_command_ui()
	_update_tactical_grid_preview()
	if _view != null and _view.has_method("_refresh_lineup"):
		_view.call("_refresh_lineup")
	WuxiaUiSfx.play(_view, "scroll_flip", -6.0)
	turn_state_changed.emit("已撤步退回原位，可重新走位。")
	return true


func capture_turn_snapshot() -> void:
	if _battle == null:
		return
	_turn_snapshot = {
		"review_count": (_view.get("_review_rows") as Array).size() if is_instance_valid(_view) and bool(_view.get("enable_battle_review")) else 0,
		"coach_step": _first_battle_coach_step,
		"contacts": _stage.call("contact_snapshot") if is_instance_valid(_stage) and _stage.has_method("contact_snapshot") else [],
		"units": (_battle.units as Array).duplicate(true),
		"defeats": (_battle.defeats as Array).duplicate(true),
		"tick": int(_battle.tick),
		"outcome": str(_battle.outcome),
		"unit_qi": _unit_qi.duplicate(true),
		"unit_facing": _unit_facing.duplicate(true),
		"unit_cd": _unit_cd.duplicate(true),
		"unit_status": _unit_status.duplicate(true),
		"ward_turns": _ward_turns.duplicate(true),
		"guard_stance": _guard_stance.duplicate(true),
		"elixir_stock": _elixir_stock.duplicate(true),
		"tianshu_used": _tianshu_used.duplicate(true),
		"hero_queue": _hero_queue.duplicate(),
		"active_hero": _active_hero,
		"battle_stats": _battle_stats.duplicate(true),
		"battle_highlights": _battle_highlights.duplicate(),
		"surge_active": _surge_active,
		"first_cast_done_round": _first_cast_done_round,
		"double_strike_done_round": _double_strike_done_round,
		"relic_star_used_round": _relic_star_used_round,
		"lianzhan_used_round": _lianzhan_used_round,
		"drum_buff_round": _drum_buff_round,
		"enemy_locked_intents": _enemy_locked_intents.duplicate(true),
		"flank_followup_used_round": _flank_followup_used_round.duplicate(true),
		"aegis_atk_used_round": _aegis_atk_used_round.duplicate(true),
		"aegis_guard_used_round": _aegis_guard_used_round,
		"duet_qi_discount": _duet_qi_discount.duplicate(true),
		"enemy_guard_used_round": _enemy_guard_used_round,
		"enemy_banner_idx": _enemy_banner_idx,
		"enemy_banner_shattered": _enemy_banner_shattered,
		"causality_fired": _causality_fired.duplicate(true),
		"causality_herb_saved": _causality_herb_saved,
		"causality_wet_push_round": _causality_wet_push_round,
		"last_reactive_banter_round": _last_reactive_banter_round,
	}
	if _wentian != null:
		_turn_snapshot["wentian"] = _wentian.sanctum_snapshot()
		_turn_snapshot["wentian_skill"] = wentian_sword_unlocked
		_turn_snapshot["boss_half_barked"] = _boss_half_barked.duplicate()
		_turn_snapshot["banter_fired"] = _banter_fired.duplicate()
	_turn_snapshot_dirty = false


func can_undo_turn() -> bool:
	return (
		manual_mode
		and _turn_phase == "player_input"
		and _battle != null
		and not _turn_snapshot.is_empty()
		and _turn_snapshot_dirty
	)


func undo_turn_snapshot() -> bool:
	if not can_undo_turn():
		return false
	if bool(_view.get("enable_battle_review")):
		var rows: Array = _view.get("_review_rows")
		rows.resize(mini(rows.size(), int(_turn_snapshot.get("review_count", 0))))
	if is_instance_valid(_stage) and _stage.has_method("restore_contacts"):
		_stage.call("restore_contacts", _turn_snapshot.get("contacts", []))
	_first_battle_coach_step = int(_turn_snapshot.get("coach_step", _first_battle_coach_step))
	# Keep references such as WoodenFormation.gate attached to their live unit.
	var saved_units: Array = _turn_snapshot["units"]
	_battle.units.resize(saved_units.size())
	for index in saved_units.size():
		var unit: Dictionary = _battle.units[index]
		unit.clear()
		unit.merge(saved_units[index].duplicate(true))
	_battle.defeats = (_turn_snapshot.get("defeats", []) as Array).duplicate(true)
	_battle.tick = int(_turn_snapshot.get("tick", 0))
	_battle.outcome = str(_turn_snapshot.get("outcome", ""))
	if _wentian != null:
		wentian_sword_unlocked = _turn_snapshot.wentian_skill
		_boss_half_barked = _turn_snapshot.boss_half_barked.duplicate()
		_banter_fired = _turn_snapshot.banter_fired.duplicate()
		_wentian.restore_sanctum_snapshot(_turn_snapshot.wentian)
		_auto_pilot_queued_target = NO_CELL
		_auto_pilot_queued_skill_id = ""
		_selected_skill_id = "basic_slash"
	_unit_qi = (_turn_snapshot.get("unit_qi", {}) as Dictionary).duplicate(true)
	_unit_facing = (_turn_snapshot.get("unit_facing", {}) as Dictionary).duplicate(true)
	_unit_cd = (_turn_snapshot.get("unit_cd", {}) as Dictionary).duplicate(true)
	_unit_status = (_turn_snapshot.get("unit_status", {}) as Dictionary).duplicate(true)
	_ward_turns = (_turn_snapshot.get("ward_turns", {}) as Dictionary).duplicate(true)
	_guard_stance = (_turn_snapshot.get("guard_stance", {}) as Dictionary).duplicate(true)
	_elixir_stock = (_turn_snapshot.get("elixir_stock", {}) as Dictionary).duplicate(true)
	_tianshu_used = (_turn_snapshot.get("tianshu_used", {}) as Dictionary).duplicate(true)
	var hq_raw: Array = _turn_snapshot.get("hero_queue", []) as Array
	_hero_queue.clear()
	for hqv: Variant in hq_raw:
		_hero_queue.append(int(hqv))
	_active_hero = int(_turn_snapshot.get("active_hero", 0))
	_battle_stats = (_turn_snapshot.get("battle_stats", {}) as Dictionary).duplicate(true)
	var hl_raw: Array = _turn_snapshot.get("battle_highlights", []) as Array
	_battle_highlights.clear()
	for hlv: Variant in hl_raw:
		_battle_highlights.append(str(hlv))
	_surge_active = bool(_turn_snapshot.get("surge_active", false))
	_first_cast_done_round = bool(_turn_snapshot.get("first_cast_done_round", false))
	_double_strike_done_round = bool(_turn_snapshot.get("double_strike_done_round", false))
	_relic_star_used_round = bool(_turn_snapshot.get("relic_star_used_round", false))
	_lianzhan_used_round = int(_turn_snapshot.get("lianzhan_used_round", 0))
	_drum_buff_round = bool(_turn_snapshot.get("drum_buff_round", false))
	_enemy_locked_intents = (_turn_snapshot.get("enemy_locked_intents", {}) as Dictionary).duplicate(true)
	_flank_followup_used_round = (_turn_snapshot.get("flank_followup_used_round", {}) as Dictionary).duplicate(true)
	_aegis_atk_used_round = (_turn_snapshot.get("aegis_atk_used_round", {}) as Dictionary).duplicate(true)
	_aegis_guard_used_round = bool(_turn_snapshot.get("aegis_guard_used_round", false))
	_duet_qi_discount = (_turn_snapshot.get("duet_qi_discount", {}) as Dictionary).duplicate(true)
	_enemy_guard_used_round = bool(_turn_snapshot.get("enemy_guard_used_round", false))
	_enemy_banner_idx = int(_turn_snapshot.get("enemy_banner_idx", -1))
	_enemy_banner_shattered = bool(_turn_snapshot.get("enemy_banner_shattered", false))
	_causality_fired = (_turn_snapshot.get("causality_fired", {}) as Dictionary).duplicate(true)
	_causality_herb_saved = bool(_turn_snapshot.get("causality_herb_saved", false))
	_causality_wet_push_round = int(_turn_snapshot.get("causality_wet_push_round", 0))
	_last_reactive_banter_round = int(_turn_snapshot.get("last_reactive_banter_round", -1))
	_hero_moved = false
	_hero_move_origin = NO_CELL
	_hero_move_triggered_mech = false
	_pending_confirm_cell = NO_CELL
	_turn_snapshot_dirty = false
	if is_instance_valid(_stage):
		_stage.call("present", _battle, false, _active_hero)
		for uidx: int in _unit_facing.keys():
			_sync_standee_facing(uidx, _unit_facing.get(uidx, Vector2.RIGHT))
	_push_facings_to_grid()
	_recompute_reachable_hexes()
	_rebuild_skill_buttons()
	_refresh_command_ui()
	_update_tactical_grid_preview()
	if _view != null and _view.has_method("_refresh_lineup"):
		_view.call("_refresh_lineup")
	WuxiaUiSfx.play(_view, "scroll_flip", -5.0)
	turn_state_changed.emit("已撤回本拍起手，可重新走位与布招！")
	return true


static func companion_battle_cheer(comp_id: String, flags: Dictionary, _stage_id: String = "") -> Dictionary:
	var cid := comp_id if comp_id in ["tinglan", "xiaotang", "yunzhou"] else "tinglan"
	var map := {
		"tinglan": {
			"flags": ["stroll_tinglan_night_sword_done", "stroll_tinglan_cliff_vow_done"],
			"speaker": "沈听岚",
			"one": "沈听岚（战前助阵）：「听雨夜话的换步要领我替你记着，开战先聚气 +8！」",
			"two": "沈听岚（同门心契）：「剑意已融贯于心！今战赠气 +12 并护体相随！」",
		},
		"xiaotang": {
			"flags": ["stroll_xiaotang_alchemy_done", "stroll_xiaotang_tea_herb_done"],
			"speaker": "唐小棠",
			"one": "唐小棠（战前助阵）：「刚炼好的清气露分你一盏，开局真气 +8！」",
			"two": "唐小棠（同门心契）：「药草灵息护体，放手冲阵吧——真气 +12 并附护体！」",
		},
		"yunzhou": {
			"flags": ["stroll_yunzhou_go_rain_done", "stroll_yunzhou_fan_moon_done"],
			"speaker": "顾云舟",
			"one": "顾云舟（战前助阵）：「竹亭推演的生门我已标出，开战先盈气 +8！」",
			"two": "顾云舟（同门心契）：「月下扇法与阵图皆成，赠气 +12 并启护体先机！」",
		},
	}
	var spec: Dictionary = map.get(cid, {}) as Dictionary
	var done_n := 0
	for fl_k: Variant in (spec.get("flags", []) as Array):
		if bool(flags.get(str(fl_k), false)):
			done_n += 1
	if done_n <= 0:
		return {}
	return {
		"speaker": str(spec.get("speaker", "")),
		"line": str(spec.get("two" if done_n >= 2 else "one", "")),
		"count": done_n,
		"bonus_qi": 12 if done_n >= 2 else 8,
		"bonus_ward": 1 if done_n >= 2 else 0,
	}


func set_battle_speed(rate: float) -> void:
	_battle_speed = 3.0 if rate >= 2.5 else (2.0 if rate >= 1.5 else (1.0 if rate >= 0.75 else 0.5))
	if is_instance_valid(_stage) and _stage.has_method("set_playback_rate"):
		_stage.call("set_playback_rate", _battle_speed)
	hud_changed.emit()


func toggle_battle_speed() -> float:
	var next_spd := 1.0 if _battle_speed < 0.75 else (2.0 if _battle_speed < 1.5 else (3.0 if _battle_speed < 2.5 else 0.5))
	set_battle_speed(next_spd)
	WuxiaUiSfx.play(_view, "scroll_flip", -7.0)
	return _battle_speed


func toggle_all_threat() -> bool:
	_show_all_threat = not _show_all_threat
	_update_tactical_grid_preview()
	hud_changed.emit()
	WuxiaUiSfx.play(_view, "scroll_flip", -7.0)
	return _show_all_threat


func compute_enemy_threat_cells(enemy_idx: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if _wentian != null and enemy_idx == _wentian.sanctum_boss:
		if _enemy_locked_intents.has(enemy_idx):
			return compute_charging_danger_cells(enemy_idx)
		if int(_wentian.units[enemy_idx].get("interrupted_beat", -1)) > _wentian.tick:
			return out
	if _battle == null or enemy_idx < 0 or enemy_idx >= _battle.units.size():
		return out
	var u: Dictionary = _battle.units[enemy_idx]
	if int(u.get("team", 0)) != 1 or int(u.get("hp", 0)) <= 0 or bool(u.get("cargo", false)) or bool(u.get("gate", false)):
		return out
	var origin: Vector2i = u.get("cell", NO_CELL)
	if not _is_in_board(origin):
		return out
	var move_steps := 0
	if bool(u.get("advances", true)):
		move_steps = 1 if str(u.get("role", "")) == "raider" else 2
	var max_reach := maxi(1, int(u.get("reach", 1)))
	var atk_d: Variant = u.get("attack", {})
	if atk_d is Dictionary:
		max_reach = maxi(max_reach, int((atk_d as Dictionary).get("range", 1)))
	var arsenal: Variant = u.get("arsenal", [])
	if arsenal is Array:
		for sk_v: Variant in (arsenal as Array):
			if sk_v is Dictionary:
				max_reach = maxi(max_reach, int((sk_v as Dictionary).get("range", 1)))
	max_reach = clampi(max_reach, 1, 3)

	var move_vis: Dictionary = {origin: 0}
	var m_queue: Array[Vector2i] = [origin]
	var move_cells: Array[Vector2i] = [origin]
	while not m_queue.is_empty():
		var cur: Vector2i = m_queue.pop_front()
		var dc := int(move_vis[cur])
		if dc >= move_steps:
			continue
		for d in 6:
			var nb := _step_hex(cur, d)
			if not _is_in_board(nb) or nb in _battle.obstacles or move_vis.has(nb):
				continue
			var occ_u := int(_battle.call("unit_at", nb))
			if occ_u >= 0 and occ_u != enemy_idx:
				continue
			move_vis[nb] = dc + 1
			move_cells.append(nb)
			m_queue.append(nb)

	var threat_set: Dictionary = {}
	for start_c: Vector2i in move_cells:
		var a_vis: Dictionary = {start_c: 0}
		var a_queue: Array[Vector2i] = [start_c]
		while not a_queue.is_empty():
			var ac: Vector2i = a_queue.pop_front()
			var ad := int(a_vis[ac])
			if ad >= max_reach:
				continue
			for d2 in 6:
				var nb2 := _step_hex(ac, d2)
				if not _is_in_board(nb2) or nb2 in _battle.obstacles or a_vis.has(nb2):
					continue
				a_vis[nb2] = ad + 1
				if nb2 != origin and not threat_set.has(nb2):
					threat_set[nb2] = true
					out.append(nb2)
				a_queue.append(nb2)
	return out


func _play_stage_audio(cue_id: String, vol_db := 0.0) -> void:
	if not is_instance_valid(_stage):
		return
	var audio_v: Variant = _stage.get("_wuxia_audio")
	if audio_v != null and is_instance_valid(audio_v) and (audio_v as Object).has_method("play_cue"):
		(audio_v as Object).call("play_cue", cue_id, vol_db)


func predict_enemy_intent(enemy_idx: int) -> Dictionary:
	if _battle == null or enemy_idx < 0 or enemy_idx >= _battle.units.size():
		return {}
	var u: Dictionary = _battle.units[enemy_idx]
	if int(u.get("team", 0)) != 1 or int(u.get("hp", 0)) <= 0 or bool(u.get("cargo", false)) or bool(u.get("gate", false)):
		return {}
	if _wentian != null and enemy_idx == _wentian.sanctum_boss and not _enemy_locked_intents.has(enemy_idx) and int(u.get("interrupted_beat", -1)) > _wentian.tick:
		return {"label": "已断招", "est_damage": 0, "range": 0, "charging": false, "effect": "wait", "hint": "本轮停手", "target_idx": -1, "target_name": ""}
	var e_cell: Vector2i = u.get("cell", NO_CELL)
	var target_idx := -1
	var target_name := "我方"
	var best_d := 9999.0
	for ai in _battle.units.size():
		var au: Dictionary = _battle.units[ai]
		if int(au.get("team", 1)) == 0 and int(au.get("hp", 0)) > 0 and not bool(au.get("cargo", false)) and not bool(au.get("gate", false)):
			var d := Vector2(e_cell).distance_squared_to(Vector2(au.get("cell", NO_CELL)))
			if d < best_d:
				best_d = d
				target_idx = ai
				target_name = str(au.get("short_name", au.get("name", "江砚秋")))
	if _enemy_locked_intents.has(enemy_idx):
		var lock_d: Dictionary = _enemy_locked_intents[enemy_idx]
		var lock_dmg := _locked_damage(enemy_idx, lock_d, u)
		var lock_hint := "朱砂锁格杀招 · 落点已定"
		if has_status(enemy_idx, "inner"):
			lock_hint += "/内伤减攻"
		if has_status(enemy_idx, "blind"):
			lock_hint += "/失明减半"
		if has_status(enemy_idx, "wet_slow"):
			lock_hint += "/迟缓减攻"
		var lock_cells_copy: Array[Vector2i] = []
		for lc_v: Variant in (lock_d.get("cells", []) as Array):
			if lc_v is Vector2i:
				lock_cells_copy.append(lc_v as Vector2i)
		target_idx = int(lock_d.get("target_idx", target_idx))
		target_name = str(lock_d.get("target_name", target_name))
		if _wentian != null and enemy_idx == _wentian.sanctum_boss and not lock_cells_copy.is_empty():
			target_idx = _wentian.unit_at(lock_cells_copy[0])
			target_name = str(_wentian.units[target_idx].short_name) if target_idx >= 0 else "原格已空"
		return {
			"label": str(lock_d.get("label", "朱砂锁刃")),
			"est_damage": lock_dmg,
			"range": maxi(1, int(lock_d.get("range", 2))),
			"charging": true,
			"locked": true,
			"cells": lock_cells_copy,
			"effect": "lock_zone",
			"hint": lock_hint,
			"target_idx": target_idx,
			"target_name": target_name,
			"counter_hint": "步法避红框 / 震退拆锁 / 破势断招 / 推敌借刀",
		}
	if bool(u.get("charging", false)):
		return {
			"label": str(u.get("charging_label", "蓄势重招")),
			"est_damage": maxi(6, int(u.get("power", 4)) + 4),
			"range": 2,
			"charging": true,
			"effect": "charge",
			"hint": "蓄势重招 · 破招/背袭可断",
			"target_idx": target_idx,
			"target_name": target_name,
			"counter_hint": "破招/背袭可断",
		}
	var uid := str(u.get("id", ""))
	var ars_raw: Variant = null
	var ars_map: Variant = _battle.get("_enemy_arsenals")
	if ars_map is Dictionary and (ars_map as Dictionary).has(uid):
		ars_raw = (ars_map as Dictionary).get(uid)
	else:
		ars_raw = u.get("arsenal", [])
	var picked: Dictionary = {}
	if ars_raw is Array and not (ars_raw as Array).is_empty():
		var ars: Array = ars_raw as Array
		var next_beat := maxi(1, int(_battle.tick) + 1)
		var cds: Dictionary = u.get("form_cooldowns", {}) as Dictionary
		var last_id := str(u.get("last_form_id", ""))
		var step := int(u.get("combo_step", 0))
		for k in ars.size():
			var cand_v: Variant = ars[(step + k) % ars.size()]
			if not (cand_v is Dictionary):
				continue
			var cand := cand_v as Dictionary
			var sid := str(cand.get("id", ""))
			if sid == last_id and ars.size() > 1:
				continue
			if int(cds.get(sid, 0)) <= next_beat:
				picked = cand
				break
	var label := "近身剑击"
	var est_dmg := maxi(1, int(u.get("power", 4)))
	var rng := maxi(1, int(u.get("reach", 1)))
	var eff := "strike"
	var hint := "近身平击"
	if not picked.is_empty():
		label = str(picked.get("label", "强招"))
		est_dmg = int(picked.get("damage", u.get("power", 4))) + int(picked.get("followup_damage", 0))
		rng = maxi(1, int(picked.get("range", 1)))
		eff = str(picked.get("effect", "strike"))
		match eff:
			"flurry":
				hint = "连段双斩"
			"lunge":
				hint = "突进穿刺"
			"sweep":
				hint = "扇面横扫"
			"push":
				hint = "重击震退"
			_:
				hint = "近身强招"
	else:
		var ba: Dictionary = {}
		var basic_arr: Variant = _battle.get("_basic_attacks")
		if basic_arr is Array and enemy_idx < (basic_arr as Array).size() and (basic_arr as Array)[enemy_idx] is Dictionary:
			ba = (basic_arr as Array)[enemy_idx] as Dictionary
		elif u.get("attack") is Dictionary:
			ba = u.get("attack") as Dictionary
		if not ba.is_empty():
			label = str(ba.get("label", "近身剑击"))
			eff = str(ba.get("effect", "strike"))
	if has_status(enemy_idx, "inner"):
		est_dmg = maxi(1, est_dmg - 2)
		hint += "/内伤减攻"
	if has_status(enemy_idx, "blind"):
		est_dmg = maxi(1, est_dmg / 2)
		hint += "/失明减半"
	var counter_hint := "侧翼绕背可克" if eff in ["lunge", "push"] else "护体/走位避锋"
	if enemy_idx == _enemy_banner_idx and not _enemy_banner_shattered:
		hint += " [阵眼]"
		counter_hint = "击破阵眼令敌全露背"
	var out_intent := {
		"label": label,
		"est_damage": est_dmg,
		"range": rng,
		"charging": false,
		"effect": eff,
		"hint": hint,
		"target_idx": target_idx,
		"target_name": target_name,
		"counter_hint": counter_hint,
	}
	if uid == "boss_moxiaosheng":
		var mp_i := clampi(int(u.get("mo_mask_phase", 0)), 0, 3)
		var mp_meta := MO_MASK_PHASES[mp_i]
		out_intent["mask_phase"] = mp_i
		out_intent["mask_name"] = str(mp_meta["short"])
		if int(u.get("mo_stun_turns", 0)) > 0 or mp_i == 3:
			out_intent["label"] = "裂面·破相眩晕"
			out_intent["est_damage"] = 0
			out_intent["hint"] = "本回合无法出手 · 受创+35%"
			out_intent["counter_hint"] = "趁势集火强攻！"
		else:
			out_intent["hint"] = "%s · %s" % [str(mp_meta["name"]), str(mp_meta["desc"])]
			if mp_i == 1:
				out_intent["est_damage"] = int(out_intent["est_damage"]) + 2
				out_intent["label"] = "赤面·怒目快刃"
			elif mp_i == 2:
				out_intent["label"] = "墨面·悬丝反绞"
				out_intent["counter_hint"] = "需破招/合击「破面」"
			else:
				out_intent["label"] = "白面·笑里藏锋"
	elif uid == "boss_xiaozhige":
		out_intent["boss_badge"] = "无锋·卸兵"
		out_intent["hint"] = "命中致卸兵(-2伤) · 持罡每合压气-10"
		out_intent["counter_hint"] = "绕背破罡后再集火强攻"
	return out_intent


func _recompute_reachable_hexes() -> void:
	_reachable_hexes.clear()
	if _active_hero < 0 or _hero_moved:
		return
	var start_c: Vector2i = _battle.units[_active_hero]["cell"]
	var move_steps := _hero_move_steps(_active_hero)
	var visited: Dictionary = {start_c: 0}
	var queue: Array[Vector2i] = [start_c]
	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		var dist_cur := int(visited[cur])
		if dist_cur >= move_steps:
			continue
		for d in 6:
			var nb := _step_hex(cur, d)
			if not _is_hex_open(nb) or visited.has(nb):
				continue
			visited[nb] = dist_cur + 1
			_reachable_hexes.append(nb)
			queue.append(nb)


func _step_hex(cell: Vector2i, dir_idx: int) -> Vector2i:
	var d := posmod(dir_idx, 6)
	var dirs := ODD_DIRS if (cell.y % 2 != 0) else EVEN_DIRS
	return cell + dirs[d]


func _is_in_board(cell: Vector2i) -> bool:
	var bsz: Vector2i = _battle.board_size
	return cell.x >= 0 and cell.y >= 0 and cell.x < bsz.x and cell.y < bsz.y


func _is_hex_open(cell: Vector2i) -> bool:
	if not _is_in_board(cell):
		return false
	var obs: Array = _battle.obstacles
	if cell in obs:
		return false
	return int(_battle.call("unit_at", cell)) < 0


func _rebuild_skill_buttons() -> void:
	if not is_instance_valid(_skill_box):
		return
	for ch in _skill_box.get_children():
		ch.queue_free()
	_skill_buttons.clear()
	_elixir_buttons.clear()
	if _active_hero < 0:
		return
	var cur_qi := int(_unit_qi.get(_active_hero, 60))
	var cds: Dictionary = _unit_cd.get(_active_hero, {})
	for sk: Dictionary in _skills_for_hero(_active_hero):
		var sid := str(sk["id"])
		var cost := int(sk["qi"])
		var rem_cd := int(cds.get(sid, 0))
		var usable := (cost <= 0 or cur_qi >= cost) and rem_cd <= 0
		var btn := Button.new()
		btn.name = "ManualSkill_" + sid
		var qi_tag := ("+%d气" % (-cost)) if cost < 0 else ("-%d气" % cost)
		if rem_cd > 0:
			qi_tag = "间隔%d" % rem_cd
		btn.text = "[%s]%s(%s)" % [str(sk["hk"]), str(sk["label"]), qi_tag]
		btn.tooltip_text = str(sk["desc"])
		btn.disabled = not usable
		btn.pressed.connect(func() -> void: select_skill(sid))
		_skill_box.add_child(btn)
		_skill_buttons[sid] = btn

	var base_elixirs: Dictionary = _build_profile.get("elixirs", {})
	var any_elixir := false
	for el: Dictionary in Chapter1BuildSystem.ELIXIRS:
		var eid := str(el["id"])
		var max_c := int(base_elixirs.get(eid, 0))
		var rem_c := int(_elixir_stock.get(eid, 0))
		if max_c <= 0 and rem_c <= 0:
			continue
		if not any_elixir:
			any_elixir = true
			var div := Label.new()
			div.text = "｜"
			div.add_theme_color_override("font_color", Color("#7c9c8e"))
			_skill_box.add_child(div)
		var ebtn := Button.new()
		ebtn.name = "ManualElixir_" + eid
		ebtn.text = "[%s]%s×%d" % [str(el["hk"]), str(el["name"]), rem_c]
		ebtn.tooltip_text = str(el["effect_desc"])
		ebtn.disabled = rem_c <= 0
		ebtn.add_theme_font_size_override("font_size", 14)
		_style_sub_button(ebtn, Color("#3b2c16") if rem_c > 0 else Color("#242420"), Color("#f0c869") if rem_c > 0 else Color("#5e5e54"))
		ebtn.pressed.connect(func() -> void: use_elixir(eid))
		_skill_box.add_child(ebtn)
		_elixir_buttons[eid] = ebtn

	_refresh_skill_button_highlights()


func use_elixir(elixir_id: String) -> bool:
	if not manual_mode or _turn_phase != "player_input" or _active_hero < 0:
		return false
	var rem := int(_elixir_stock.get(elixir_id, 0))
	if rem <= 0:
		return false
	_elixir_stock[elixir_id] = rem - 1
	_turn_snapshot_dirty = true
	var u: Dictionary = _battle.units[_active_hero]
	var mult := float(_build_profile.get("elixir_potency_mult", 1.0))
	var stamp_txt := "服药"
	var fx_col := Color("#6ef5b8")
	match elixir_id:
		"elixir_heal_dew":
			var heal_v := maxi(1, roundi(12.0 * mult))
			u["hp"] = mini(int(u.get("max_hp", 20)), int(u.get("hp", 1)) + heal_v)
			stamp_txt = "回春草露 +%d血" % heal_v
			fx_col = Color("#6ef5b8")
		"elixir_qi_dew":
			var qi_v := maxi(1, roundi(45.0 * mult))
			_unit_qi[_active_hero] = mini(100, int(_unit_qi.get(_active_hero, 60)) + qi_v)
			stamp_txt = "清心养气 +%d气" % qi_v
			fx_col = Color("#68e2ff")
		"elixir_surge_powder":
			_surge_active = true
			if not _hero_moved:
				_recompute_reachable_hexes()
			stamp_txt = "惊鸿破障 攻+35%步+1"
			fx_col = Color("#ffd468")
	_spawn_elixir_stage_fx(_active_hero, fx_col, stamp_txt)
	combat_mood_triggered.emit(str(u.get("id", "jiang")), str(u.get("name", "侠客")), true, "smile", "调息回气", 1.4)
	if _view.has_method("_refresh_lineup"):
		_view.call("_refresh_lineup")
	_rebuild_skill_buttons()
	_refresh_command_ui()
	_update_tactical_grid_preview()
	return true


func _spawn_elixir_stage_fx(hero_idx: int, col: Color, _label_txt: String) -> void:
	if not is_instance_valid(_stage) or hero_idx < 0 or hero_idx >= _battle.units.size():
		return
	var hcell: Vector2i = _battle.units[hero_idx]["cell"]
	var wpos := _cell_to_world(hcell) + Vector3(0.0, 0.72, 0.0)
	var vfx_n: Node = _stage.get("_vfx") as Node
	if vfx_n == null:
		var dir_n := _stage.get_node_or_null("Hd2dBattleDirector")
		if dir_n != null:
			vfx_n = dir_n.get("_vfx") as Node
	if vfx_n != null and vfx_n.has_method("spawn_impact_flash_and_sparks_3d"):
		vfx_n.call("spawn_impact_flash_and_sparks_3d", wpos, Vector3.UP, col, 0.9, false)


func _trigger_relic_fx(unit_idx: int, target_indices: Array[int], accent_hex: String, fx_kind: String, relic_name: String, callout: String) -> void:
	if _battle_stats.has("relic_triggers"):
		_battle_stats["relic_triggers"] = int(_battle_stats.get("relic_triggers", 0)) + 1
	if is_instance_valid(_stage) and _stage.has_method("play_relic_trigger_fx"):
		_stage.call("play_relic_trigger_fx", unit_idx, target_indices, accent_hex, fx_kind, "★ " + callout)
	else:
		_spawn_elixir_stage_fx(unit_idx, Color(accent_hex), callout)
	skill_cast.emit(relic_name, callout, true)


## Applies hero defensive [名器] triggers (冰蚕云丝衣 melee frost retaliation & 归真道袍 half-HP save) to enemy turn events.
func _apply_hero_defensive_relics(enemy_events: Array[Dictionary]) -> void:
	if _battle == null or _battle.units.is_empty():
		return
	var armor_id := str(_build_profile.get("armor_id", ""))
	var hu0: Dictionary = _battle.units[0]
	var extra_hits: Array[Dictionary] = []
	if armor_id == "armor_ice_silk" and int(hu0.get("hp", 0)) > 0:
		var counter_done_for: Dictionary = {}
		for ev: Dictionary in enemy_events:
			if str(ev.get("type", "")) != "hit" or int(ev.get("target", -1)) != 0:
				continue
			var atk_i := int(ev.get("index", -1))
			if atk_i <= 0 or atk_i >= _battle.units.size() or counter_done_for.has(atk_i):
				continue
			var au: Dictionary = _battle.units[atk_i]
			if int(au.get("team", 0)) != 1 or int(au.get("hp", 0)) <= 0 or bool(au.get("gate", false)):
				continue
			var d_ctr := int(_battle.call("distance", hu0["cell"], au["cell"]))
			if d_ctr <= 2:
				counter_done_for[atk_i] = true
				var f_dmg := mini(_damage_capacity(au), 3)
				if f_dmg == 0:
					continue
				au["hp"] = int(au["hp"]) - f_dmg
				add_status(atk_i, "inner", 2)
				if int(au["hp"]) <= 0:
					_battle.defeats.append(str(au.get("name", "敌手")))
				extra_hits.append({
					"type": "hit",
					"index": 0,
					"target": atk_i,
					"damage": f_dmg,
					"from": hu0["cell"],
					"to": au["cell"],
					"form": "songfeng_pierce",
					"form_label": "寒蚕反震！·内伤",
				})
				_trigger_relic_fx(0, [atk_i], "#8ef2ff", "ring", "冰蚕云丝衣", "寒蚕反震 · 敌内伤2")
				WuxiaUiSfx.play(_view, "counter_clang", -4.0)
	for xh: Dictionary in extra_hits:
		enemy_events.append(xh)
	if armor_id == "armor_wentian_mantle" and not _relic_mantle_used_battle and int(hu0.get("hp", 0)) > 0 and int(hu0.get("hp", 0)) * 2 <= int(hu0.get("max_hp", 1)):
		_relic_mantle_used_battle = true
		hu0["hp"] = mini(int(hu0.get("max_hp", 1)), int(hu0["hp"]) + 6)
		_ward_turns[0] = maxi(int(_ward_turns.get(0, 0)), 2)
		add_status(0, "ward", 2)
		_trigger_relic_fx(0, [], "#80f0c8", "ring", "归真道袍", "归真护脉 · 回血+6 护体")
	if _is_standard_tactical_battle() and not _causality_herb_saved:
		var flags_h := _active_story_flags()
		var has_herb := bool(flags_h.get("sq_fake_herb_3_done", false)) or bool(flags_h.get("sq_plague_aid_3_done", false)) or str(_build_profile.get("companion_id", "")) == "xiaotang"
		if has_herb:
			for hi_s: int in _battle.units.size():
				var hu_s: Dictionary = _battle.units[hi_s]
				if int(hu_s.get("team", 1)) == 0 and not bool(hu_s.get("cargo", false)) and not bool(hu_s.get("gate", false)):
					var cur_hs := int(hu_s.get("hp", 0))
					var max_hs := maxi(1, int(hu_s.get("max_hp", 1)))
					if cur_hs > 0 and cur_hs * 2 <= max_hs:
						_causality_herb_saved = true
						hu_s["hp"] = mini(max_hs, cur_hs + 5)
						if _unit_status.has(hi_s):
							var sm_h: Dictionary = _unit_status[hi_s]
							sm_h.erase("poison")
							sm_h.erase("inner")
							sm_h.erase("disarm")
						_spawn_elixir_stage_fx(hi_s, Color("#5ee8a8"), "百草香囊 +5血")
						_record_highlight("江湖因果 · 百草香囊危急护脉回血")
						turn_state_changed.emit("【江湖因果·百草香囊】药香护脉，危急时刻恢复 5 点气血并清解暗伤！")
						break
	_battle.outcome = str(_battle.call("_outcome"))
	if _battle.outcome.is_empty():
		_check_dual_grandmaster_phase()


func _is_standard_tactical_battle() -> bool:
	return _battle != null and not _battle.has_meta("puzzle_spec") and not _battle.has_meta("ch0_tutorial_skirmish") and _wentian == null


func _apply_duet_qi_discount(hero_idx: int, skills: Array[Dictionary]) -> Array[Dictionary]:
	var disc := int(_duet_qi_discount.get(hero_idx, 0))
	if disc <= 0:
		return skills
	var out: Array[Dictionary] = []
	for sk: Dictionary in skills:
		var cost := int(sk.get("qi", 0))
		if cost > 0:
			var sc := sk.duplicate(true)
			var red := mini(cost, disc)
			sc["qi"] = cost - red
			sc["qi_discounted"] = true
			sc["desc"] = str(sc.get("desc", "")) + "（心契减气-%d）" % red
			out.append(sc)
		else:
			out.append(sk)
	return out


func _grant_songfeng_partner_boon(partner_idx: int) -> void:
	if _battle == null or partner_idx < 0 or partner_idx >= _battle.units.size():
		return
	if str(_build_profile.get("style_id", "")) != "style_songfeng" and not bool(_build_profile.get("style_songfeng_duet_discount", false)):
		return
	_ward_turns[partner_idx] = maxi(int(_ward_turns.get(partner_idx, 0)), 2)
	add_status(partner_idx, "ward", 2)
	_duet_qi_discount[partner_idx] = 10
	_battle_stats["style_triggers"] = int(_battle_stats.get("style_triggers", 0)) + 1
	_spawn_elixir_stage_fx(partner_idx, Color("#66e2b4"), "松风心契·护体减气")


func _init_enemy_banner_bearer() -> void:
	_enemy_banner_idx = -1
	_enemy_banner_shattered = false
	if not _is_standard_tactical_battle():
		return
	var living_foes: Array[int] = []
	var preferred := -1
	var fallback := -1
	var fallback_hp := 999
	for ei: int in _battle.units.size():
		var eu: Dictionary = _battle.units[ei]
		if int(eu.get("team", 0)) == 1 and int(eu.get("hp", 0)) > 0 and not bool(eu.get("cargo", false)) and not bool(eu.get("gate", false)) and int(eu.get("power", 0)) > 0:
			living_foes.append(ei)
			var eid := str(eu.get("id", ""))
			var ename := str(eu.get("name", ""))
			var mhp := int(eu.get("max_hp", 10))
			if preferred < 0 and mhp < 26 and ("flute" in eid or "scholar" in eid or "envoy" in eid or "artificer" in eid or "琴" in ename or "鼓" in ename or "阵" in ename or "师" in ename):
				preferred = ei
			if mhp <= 16 and mhp < fallback_hp:
				fallback_hp = mhp
				fallback = ei
	if living_foes.size() < 3:
		return
	if preferred >= 0:
		_enemy_banner_idx = preferred
	elif living_foes.size() >= 4 and fallback >= 0:
		_enemy_banner_idx = fallback
	if _enemy_banner_idx >= 0:
		var b_cell: Vector2i = _battle.units[_enemy_banner_idx].get("cell", NO_CELL)
		for oi: int in living_foes:
			if oi == _enemy_banner_idx:
				continue
			var ou: Dictionary = _battle.units[oi]
			if int(_battle.call("distance", b_cell, ou.get("cell", NO_CELL))) <= 2:
				ou["sword_shield"] = mini(3, int(ou.get("sword_shield", 0)) + 1)
				break


func _find_enemy_iron_guard(target_idx: int) -> int:
	if not _is_standard_tactical_battle() or _enemy_guard_used_round or target_idx < 0 or target_idx >= _battle.units.size():
		return -1
	var tu: Dictionary = _battle.units[target_idx]
	if int(tu.get("team", 0)) != 1 or int(tu.get("hp", 0)) <= 0 or int(tu.get("sword_shield", 0)) > 0:
		return -1
	var t_cell: Vector2i = tu.get("cell", NO_CELL)
	var t_mhp := int(tu.get("max_hp", 10))
	for gi: int in _battle.units.size():
		if gi == target_idx:
			continue
		var gu: Dictionary = _battle.units[gi]
		if int(gu.get("team", 0)) != 1 or int(gu.get("hp", 0)) <= 0 or bool(gu.get("cargo", false)) or bool(gu.get("gate", false)):
			continue
		if int(gu.get("mo_stun_turns", 0)) > 0 or int(gu.get("interrupted_beat", -1)) >= int(_battle.tick):
			continue
		if int(_battle.call("distance", t_cell, gu.get("cell", NO_CELL))) != 1:
			continue
		var g_mhp := int(gu.get("max_hp", 10))
		var gid := str(gu.get("id", ""))
		var grole := str(gu.get("role", ""))
		var gname := str(gu.get("name", ""))
		var is_shield_role := int(gu.get("sword_shield", 0)) > 0 or "guard" in gid or "shield" in grole or "卫" in gname or "盾" in gname
		if is_shield_role and (g_mhp < t_mhp or t_mhp >= 22):
			return gi
	return -1


func _current_banner_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not _is_standard_tactical_battle() or _enemy_banner_shattered or _enemy_banner_idx < 0 or _enemy_banner_idx >= _battle.units.size():
		return out
	var bu: Dictionary = _battle.units[_enemy_banner_idx]
	if int(bu.get("hp", 0)) <= 0:
		return out
	var bc: Vector2i = bu.get("cell", NO_CELL)
	if _is_in_board(bc):
		out.append(bc)
	return out


func _check_enemy_banner_shatter(target_idx: int, reason_label: String) -> void:
	if not _is_standard_tactical_battle() or _enemy_banner_shattered or target_idx != _enemy_banner_idx or target_idx < 0:
		return
	_enemy_banner_shattered = true
	var b_cell: Vector2i = _battle.units[target_idx].get("cell", NO_CELL)
	var ref_c: Vector2i = _battle.units[0].get("cell", b_cell) if _battle.units.size() > 0 else b_cell
	for ei: int in _battle.units.size():
		if ei == target_idx:
			continue
		var eu: Dictionary = _battle.units[ei]
		if int(eu.get("team", 0)) == 1 and int(eu.get("hp", 0)) > 0 and not bool(eu.get("cargo", false)) and not bool(eu.get("gate", false)):
			if int(_battle.call("distance", b_cell, eu.get("cell", NO_CELL))) <= 2:
				add_status(ei, "flaw", 2)
				_expose_unit_back_to(ei, ref_c)
	_battle_stats["charge_breaks"] = int(_battle_stats.get("charge_breaks", 0)) + 1
	var grid_b := _tactical_grid()
	if grid_b != null and grid_b.has_method("set_banner_cells"):
		var empty_b: Array[Vector2i] = []
		grid_b.call("set_banner_cells", empty_b)
	_spawn_elixir_stage_fx(target_idx, Color("#ffe066"), "阵眼崩裂·敌露背")
	_try_play_battle_voice("bark_jiang_banner_break", "jiang", false)
	break_impact.emit("break", str(_battle.units[target_idx].get("name", "阵眼")), "%s · 阵眼崩裂令敌阵破绽露背" % reason_label)
	_record_highlight("第%d合 · 击破阵眼「%s」令敌军全露破绽" % [_manual_round, str(_battle.units[target_idx].get("short_name", _battle.units[target_idx].get("name", "阵眼")))])


func _try_enemy_hook_pull_hero(enemy_idx: int, hero_idx: int, hit_ev: Dictionary) -> void:
	if not _is_standard_tactical_battle() or enemy_idx < 0 or hero_idx < 0 or enemy_idx >= _battle.units.size() or hero_idx >= _battle.units.size():
		return
	var eu: Dictionary = _battle.units[enemy_idx]
	var eid := str(eu.get("id", ""))
	var erole := str(eu.get("role", ""))
	var ename := str(eu.get("name", ""))
	var is_hooker := (erole in ["raider", "assassin"]) or ("cutthroat" in eid) or ("暗卫" in ename) or ("悬丝" in ename) or ("奇兵" in ename)
	if not is_hooker:
		return
	if int(_ward_turns.get(hero_idx, 0)) > 0 or _guard_stance.has(hero_idx) or hit_ev.has("pushed_to"):
		return
	var lock_cells := get_all_locked_danger_cells()
	if lock_cells.is_empty():
		return
	var h_cell: Vector2i = _battle.units[hero_idx].get("cell", NO_CELL)
	if h_cell in lock_cells:
		return
	for lc: Vector2i in lock_cells:
		if int(_battle.call("distance", h_cell, lc)) == 1 and _is_hex_open(lc):
			_battle.units[hero_idx]["cell"] = lc
			hit_ev["pushed_to"] = lc
			hit_ev["push"] = {"steps": 1, "landing": lc}
			hit_ev["form_label"] = str(hit_ev.get("form_label", "")) + "·牵丝入锁!"
			_spawn_elixir_stage_fx(hero_idx, Color("#ff6e54"), "牵丝入锁")
			return


func evaluate_battle_challenges() -> Array[Dictionary]:
	var won := (_battle != null and str(_battle.outcome) in ["胜", "victory"])
	var counter_cnt := int(_battle_stats.get("lock_dodges", 0)) + int(_battle_stats.get("friendly_fire_tricks", 0)) + int(_battle_stats.get("charge_breaks", 0))
	var synergy_cnt := int(_battle_stats.get("collision_chains", 0)) + int(_battle_stats.get("pos_duets", 0)) + int(_battle_stats.get("combo_casts", 0)) + int(_battle_stats.get("flank_hits", 0))
	return [
		{"id": "win", "title": "破阵克敌", "desc": "赢得本场交锋", "done": won},
		{"id": "counter", "title": "巧破杀招", "desc": "避锋/借刀/破势 (%d/1)" % mini(1, counter_cnt), "done": counter_cnt >= 1},
		{"id": "synergy", "title": "破背合璧", "desc": "撞壁/侧背/合璧 (%d/1)" % mini(1, synergy_cnt), "done": synergy_cnt >= 1},
	]


func _active_story_flags() -> Dictionary:
	if is_instance_valid(_view) and _view.get("_session") != null and _view.has_method("_snapshot"):
		var snap_v: Variant = _view.call("_snapshot")
		if snap_v is Dictionary:
			var sf: Dictionary = (snap_v as Dictionary).get("flags", {}) as Dictionary
			if not sf.is_empty():
				return sf
	return Chapter1BuildSystem.get_sandbox_flags()


func _trigger_jianghu_causality_for_round() -> void:
	if not _is_standard_tactical_battle():
		return
	var stage_id := str(_battle.get_meta("scenic_stage_id", ""))
	var flags := _active_story_flags()
	if _manual_round == 1 and not _causality_fired.has("shushan_tea") and ("shushan" in stage_id or stage_id.is_empty()) and (bool(flags.get("tea_quest_complete", false)) or bool(flags.get("sq_herb_3_done", false))):
		_causality_fired["shushan_tea"] = true
		for ai: int in _battle.units.size():
			var au: Dictionary = _battle.units[ai]
			if int(au.get("team", 1)) == 0 and int(au.get("hp", 0)) > 0 and not bool(au.get("cargo", false)):
				_unit_qi[ai] = mini(100, int(_unit_qi.get(ai, 60)) + 8)
				_ward_turns[ai] = maxi(int(_ward_turns.get(ai, 0)), 1)
				add_status(ai, "ward", 1)
		turn_state_changed.emit("【江湖因果·两盏旧茶】茶烟澄心，同门开局获护体与清气加持！")
		_record_highlight("江湖因果 · 两盏旧茶护持同门")
	elif _manual_round == 2 and not _causality_fired.has("chengdu_tea") and "chengdu" in stage_id:
		_causality_fired["chengdu_tea"] = true
		_causality_wet_push_round = _manual_round
		var applied := 0
		for ei: int in _battle.units.size():
			var eu: Dictionary = _battle.units[ei]
			if int(eu.get("team", 0)) == 1 and int(eu.get("hp", 0)) > 0 and not bool(eu.get("cargo", false)) and not bool(eu.get("gate", false)):
				add_status(ei, "wet_slow", 2)
				add_status(ei, "flaw", 1)
				_spawn_elixir_stage_fx(ei, Color("#6be0ff"), "泼茶湿滑·破绽")
				applied += 1
				if applied >= 2:
					break
		turn_state_changed.emit("【江湖因果·锦里茶肆】茶博士飞盏泼茶助阵！前排敌军染「湿缓·破绽」，本合震退距离 +1！")
		_try_play_battle_voice("bark_causality_jinli_tea", "jinli_tea", false)
		_record_highlight("江湖因果 · 锦里泼茶助阵湿滑敌阵")
	elif _manual_round == 2 and not _causality_fired.has("hangzhou_zither") and "hangzhou" in stage_id:
		_causality_fired["hangzhou_zither"] = true
		for ai_h: int in _battle.units.size():
			var au_h: Dictionary = _battle.units[ai_h]
			if int(au_h.get("team", 1)) == 0 and int(au_h.get("hp", 0)) > 0 and not bool(au_h.get("cargo", false)):
				_unit_qi[ai_h] = mini(100, int(_unit_qi.get(ai_h, 60)) + 12)
		if not _enemy_locked_intents.is_empty():
			var l_keys := _enemy_locked_intents.keys()
			var brk_ei := int(l_keys[0])
			_enemy_locked_intents.erase(brk_ei)
			add_status(brk_ei, "flaw", 2)
			_battle_stats["charge_breaks"] = int(_battle_stats.get("charge_breaks", 0)) + 1
			_spawn_elixir_stage_fx(brk_ei, Color("#7ef2d4"), "琴音破锁")
			_sync_wentian_lock_grid()
		turn_state_changed.emit("【江湖因果·西湖琴音】画舫清音破雾而来，震散敌阵杀意并为全队回气 +12！")
		_record_highlight("江湖因果 · 西湖画舫琴音破锁回气")


func _emit_reactive_tactical_banter(kind: String, speaker_idx: int) -> void:
	if _last_reactive_banter_round == _manual_round or _battle == null or speaker_idx < 0 or speaker_idx >= _battle.units.size():
		return
	_last_reactive_banter_round = _manual_round
	var su: Dictionary = _battle.units[speaker_idx]
	var uid := str(su.get("id", "jiang")).trim_prefix("fellow_")
	var sname := str(su.get("name", "侠客"))
	var line := ""
	var voice_id := ""
	if kind == "crash_back":
		line = "「震退撞阵，破绽已开！」"
		voice_id = "bark_jiang_crash"
	elif kind == "friendly_fire":
		line = "「借彼之刃，反破其阵！」"
		voice_id = "bark_jiang_borrow"
	elif kind == "aegis_guard":
		match uid:
			"tinglan":
				line = "「有我在侧，休想伤他分毫！」"
				voice_id = "bark_tinglan_guard"
			"hongying":
				line = "「横枪在此，给我退下！」"
				voice_id = "bark_hongying_liuhuo"
			"chuxi":
				line = "「烟雨障目，且替你卸去这分锋芒。」"
				voice_id = "bark_chuxi_yanyu"
			"xiaotang":
				line = "「银针封穴，别想近身！」"
				voice_id = "bark_xiaotang_skill"
			"yunzhou":
				line = "「生门已占，此招伤不得你。」"
				voice_id = "bark_yunzhou_skill"
			"ally_xiaozhige":
				line = "「玄铁无锋，替你拦下此击！」"
				voice_id = "bark_xiaozhige_seal"
			"ally_moxiaosheng":
				line = "「借一步唱折好戏——看刃！」"
				voice_id = "bark_moxiaosheng_phantom"
			_:
				line = "「并肩互护，休想伤我同门！」"
				voice_id = "bark_jiang_sig"
	else:
		match uid:
			"tinglan":
				line = "「剑随风至——这一剑合得正好！」"
				voice_id = "bark_tinglan_duet"
			"hongying":
				line = "「痛快！看我红缨破阵！」"
				voice_id = "bark_hongying_duet"
			"chuxi":
				line = "「清风拂荷，正好合你剑路！」"
				voice_id = "bark_chuxi_duet"
			"xiaotang":
				line = "「银针已落稳，趁此刻破他气门！」"
				voice_id = "bark_xiaotang_duet"
			"yunzhou":
				line = "「棋眼既开，合击破局！」"
				voice_id = "bark_yunzhou_duet"
			"ally_xiaozhige":
				line = "「玄铁合势，破他中门！」"
				voice_id = "bark_xiaozhige_seal"
			"ally_moxiaosheng":
				line = "「借一步唱折好戏——看刃！」"
				voice_id = "bark_moxiaosheng_phantom"
			_:
				line = "「心意相通，正中破绽！」"
				voice_id = "bark_jiang_sig"
	battle_banter_triggered.emit(uid, sname, line)
	if not voice_id.is_empty():
		_try_play_battle_voice(voice_id, uid, false)


func _refresh_skill_button_highlights() -> void:
	for sid: String in _skill_buttons:
		var btn := _skill_buttons[sid] as Button
		if not is_instance_valid(btn):
			continue
		var sel := (sid == _selected_skill_id)
		var is_ult := ("wentian" in sid or "guiyuan" in sid)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#2f6853") if sel else (Color("#3b2c18") if is_ult else Color("#1c2b26"))
		sb.border_color = Color("#ffe596") if sel else (Color("#d9b15f") if is_ult else Color("#577d6e"))
		sb.set_border_width_all(2 if sel else 1)
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 3
		sb.content_margin_bottom = 3
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_color_override("font_color", Color("#fff9e6") if sel else Color("#dce8e0"))


func select_skill(skill_id: String) -> void:
	if _turn_phase != "player_input" or _active_hero < 0:
		return
	var sk := _find_skill(_active_hero, skill_id)
	if sk.is_empty():
		return
	var cost := int(sk["qi"])
	var cur_qi := int(_unit_qi.get(_active_hero, 60))
	var rem_cd := int((_unit_cd.get(_active_hero, {}) as Dictionary).get(skill_id, 0))
	if (cost > 0 and cur_qi < cost) or rem_cd > 0:
		return
	if _selected_skill_id != skill_id and is_instance_valid(_view):
		WuxiaUiSfx.play(_view, "scroll_flip", -9.0)
	_selected_skill_id = skill_id
	_pending_confirm_cell = NO_CELL
	_refresh_skill_button_highlights()
	_update_tactical_grid_preview()
	_refresh_command_ui()


func _find_skill(hero_idx: int, skill_id: String) -> Dictionary:
	for sk: Dictionary in _skills_for_hero(hero_idx):
		if str(sk["id"]) == skill_id:
			return sk
	return {}


func _compute_aoe_for_target(origin: Vector2i, target_cell: Vector2i, sk: Dictionary) -> Dictionary:
	var aoe: Array[Vector2i] = []
	var hits: Array[Vector2i] = []
	if sk.is_empty() or not _is_in_board(target_cell):
		return {"aoe": aoe, "hits": hits, "valid": false}
	var shape := str(sk.get("shape", "single"))
	if shape == "guard_stance":
		if int(_battle.call("distance", origin, target_cell)) > 1:
			return {"aoe": aoe, "hits": hits, "valid": false}
		aoe.append(origin)
		return {"aoe": aoe, "hits": hits, "valid": true, "self_cast": true, "dir_idx": 0}

	if shape == "ring2":
		var dist_r2 := int(_battle.call("distance", origin, target_cell))
		var max_r2 := maxi(1, int(sk.get("range", 1)))
		if dist_r2 > max_r2:
			return {"aoe": aoe, "hits": hits, "valid": false}
		for rx in _battle.board_size.x:
			for ry in _battle.board_size.y:
				var rc := Vector2i(rx, ry)
				if rc == origin or rc in _battle.obstacles:
					continue
				if int(_battle.call("distance", origin, rc)) <= max_r2:
					aoe.append(rc)
					var ur := int(_battle.call("unit_at", rc))
					if ur >= 0 and int(_battle.units[ur].get("team", 0)) == 1 and int(_battle.units[ur].get("hp", 0)) > 0:
						hits.append(rc)
		return {"aoe": aoe, "hits": hits, "valid": true, "self_cast": (target_cell == origin), "dir_idx": 0}

	if shape == "self_aura":
		var dist_self := int(_battle.call("distance", origin, target_cell))
		if dist_self > 1:
			return {"aoe": aoe, "hits": hits, "valid": false}
		for d_s in 6:
			var c_adj := _step_hex(origin, d_s)
			if _is_in_board(c_adj) and c_adj not in _battle.obstacles:
				aoe.append(c_adj)
				var u_adj := int(_battle.call("unit_at", c_adj))
				if u_adj >= 0 and int(_battle.units[u_adj].get("team", 0)) == 1 and int(_battle.units[u_adj].get("hp", 0)) > 0:
					hits.append(c_adj)
		return {"aoe": aoe, "hits": hits, "valid": true, "self_cast": true, "dir_idx": 0}

	if target_cell == origin:
		return {"aoe": aoe, "hits": hits, "valid": false}
	var dist := int(_battle.call("distance", origin, target_cell))
	var max_r := int(sk.get("range", 1))

	# Determine nearest hex direction (0..5) from origin toward target_cell
	var orig_w := _cell_to_world(origin)
	var tgt_w := _cell_to_world(target_cell)
	var dir_idx := _best_hex_dir(orig_w, tgt_w)

	if shape in ["line2", "pierce2"]:
		var c1 := _step_hex(origin, dir_idx)
		var c2 := _step_hex(c1, dir_idx)
		if _is_in_board(c1) and c1 not in _battle.obstacles:
			aoe.append(c1)
		if _is_in_board(c2) and c2 not in _battle.obstacles:
			aoe.append(c2)
	elif shape == "arc3":
		for off: int in [-1, 0, 1]:
			var ca := _step_hex(origin, posmod(dir_idx + off, 6))
			if _is_in_board(ca) and ca not in _battle.obstacles:
				aoe.append(ca)
	elif shape == "cross":
		if dist > max_r:
			return {"aoe": aoe, "hits": hits, "valid": false}
		aoe.append(target_cell)
		for d in 6:
			var cn := _step_hex(target_cell, d)
			if _is_in_board(cn) and cn not in _battle.obstacles:
				aoe.append(cn)
	elif shape == "blink_flank":
		if dist > max_r:
			return {"aoe": aoe, "hits": hits, "valid": false}
		var land_c := _best_blink_flank_cell(origin, target_cell)
		if land_c == NO_CELL:
			return {"aoe": aoe, "hits": hits, "valid": false}
		aoe.append(target_cell)
	else:
		if dist > max_r:
			return {"aoe": aoe, "hits": hits, "valid": false}
		aoe.append(target_cell)

	var mech_cells: Array = _battle.call("get_mechanism_cells") if _battle.has_method("get_mechanism_cells") else []
	for ac: Vector2i in aoe:
		var uid := int(_battle.call("unit_at", ac))
		if uid >= 0 and int(_battle.units[uid].get("team", 0)) == 1 and int(_battle.units[uid].get("hp", 0)) > 0:
			hits.append(ac)
		elif ac in mech_cells:
			hits.append(ac)
	return {"aoe": aoe, "hits": hits, "valid": not aoe.is_empty(), "dir_idx": dir_idx}


func _best_blink_flank_cell(origin: Vector2i, target_cell: Vector2i) -> Vector2i:
	if int(_battle.call("distance", origin, target_cell)) == 1:
		return origin
	var best_c := NO_CELL
	var best_score := -999.0
	var tid := int(_battle.call("unit_at", target_cell))
	var e_face: Vector2 = _unit_facing.get(tid, Vector2.LEFT) if tid >= 0 else Vector2.LEFT
	var tw := _cell_to_world(target_cell)
	for d in 6:
		var cand := _step_hex(target_cell, d)
		if cand != origin and not _is_hex_open(cand):
			continue
		var cw := _cell_to_world(cand)
		var atk_v := Vector2(tw.x - cw.x, tw.z - cw.z).normalized()
		var score := atk_v.dot(e_face)
		if score > best_score:
			best_score = score
			best_c = cand
	return best_c


func _best_hex_dir(from_w: Vector3, to_w: Vector3) -> int:
	var best_d := 0
	var best_dot := -2.0
	var v := Vector2(to_w.x - from_w.x, to_w.z - from_w.z).normalized()
	for d in 6:
		var step_w := _cell_to_world(_step_hex(Vector2i(2, 2), d)) - _cell_to_world(Vector2i(2, 2))
		var sv := Vector2(step_w.x, step_w.z).normalized()
		var dp := v.dot(sv)
		if dp > best_dot:
			best_dot = dp
			best_d = d
	return best_d


func _positioning_info(attacker_cell: Vector2i, enemy_idx: int) -> Dictionary:
	var enemy_u: Dictionary = _battle.units[enemy_idx]
	var enemy_cell: Vector2i = enemy_u["cell"]
	var aw := _cell_to_world(attacker_cell)
	var ew := _cell_to_world(enemy_cell)
	var atk_vec := Vector2(ew.x - aw.x, ew.z - aw.z).normalized()
	var e_face: Vector2 = _unit_facing.get(enemy_idx, Vector2.LEFT)
	var dp := atk_vec.dot(e_face)
	var bonus_b := float(_build_profile.get("backstab_bonus_pct", 0.0)) if _active_hero == 0 else 0.0
	if dp > 0.42:
		var m_back := 1.35 + bonus_b
		return {"mult": m_back, "tag": "背袭暴击(+%d%%)" % int(round((m_back - 1.0) * 100.0))}
	if dp >= -0.42:
		var m_side := 1.15 + bonus_b * 0.6
		return {"mult": m_side, "tag": "侧袭破绽(+%d%%)" % int(round((m_side - 1.0) * 100.0))}
	return {"mult": 1.0, "tag": "正面交锋"}


func _skill_build_multiplier(hero_idx: int, sk: Dictionary) -> float:
	var mult := float(sk.get("mult", 1.0))
	if hero_idx == 0:
		var sid := str(sk.get("id", ""))
		if sid in ["songfeng_pierce", "tiaoyue_break", "jinglei_thunder", "sig_cangya_sunder"]:
			mult *= float(_build_profile.get("pierce_break_mult", 1.0))
		if sid in ["guiyuan_array", "jinglei_thunder", "wentian_sever"]:
			mult *= float(_build_profile.get("ultimate_mult", 1.0))
		var u0: Dictionary = _battle.units[0]
		if int(u0.get("hp", 10)) <= int(u0.get("max_hp", 10)) / 2:
			mult *= float(_build_profile.get("low_hp_surge_mult", 1.0))
	if _surge_active:
		mult *= 1.35
	return mult


func is_enemy_locked(enemy_idx: int) -> bool:
	return _enemy_locked_intents.has(enemy_idx)


func set_enemy_locked_intent(enemy_idx: int, cells: Array[Vector2i], label := "朱砂锁刃", damage := 5, target_idx := 0) -> void:
	if _battle == null or enemy_idx < 0 or enemy_idx >= _battle.units.size() or cells.is_empty():
		return
	var clean_cells: Array[Vector2i] = []
	for c: Vector2i in cells:
		if _is_in_board(c) and c not in _battle.obstacles and c not in clean_cells:
			clean_cells.append(c)
	if clean_cells.is_empty():
		return
	var t_name := "我方"
	if target_idx >= 0 and target_idx < _battle.units.size():
		var tu: Dictionary = _battle.units[target_idx]
		t_name = str(tu.get("short_name", tu.get("name", "我方")))
	_enemy_locked_intents[enemy_idx] = {
		"cells": clean_cells,
		"label": label,
		"damage": maxi(2, damage),
		"target_idx": target_idx,
		"target_name": t_name,
		"range": 2,
	}


func _append_lock_cell(arr: Array[Vector2i], cand: Vector2i, enemy_cell: Vector2i) -> void:
	if cand != enemy_cell and _is_in_board(cand) and cand not in _battle.obstacles and cand not in arr:
		arr.append(cand)


func _compute_enemy_lock_spec(enemy_idx: int, avoid_target_idx := -1) -> Dictionary:
	if _battle == null or enemy_idx < 0 or enemy_idx >= _battle.units.size():
		return {}
	var eu: Dictionary = _battle.units[enemy_idx]
	if int(eu.get("team", 0)) != 1 or int(eu.get("hp", 0)) <= 0 or bool(eu.get("cargo", false)) or bool(eu.get("gate", false)):
		return {}
	var e_cell: Vector2i = eu.get("cell", NO_CELL)
	if not _is_in_board(e_cell):
		return {}
	var best_ai := -1
	var best_dist := 999
	for pass_i in 2:
		for ai in _battle.units.size():
			if pass_i == 0 and ai == avoid_target_idx:
				continue
			var au: Dictionary = _battle.units[ai]
			if int(au.get("team", 1)) != 0 or int(au.get("hp", 0)) <= 0 or bool(au.get("cargo", false)) or bool(au.get("gate", false)):
				continue
			var ac: Vector2i = au.get("cell", NO_CELL)
			var d := int(_battle.call("distance", e_cell, ac))
			if d <= 4 and d < best_dist:
				best_dist = d
				best_ai = ai
		if best_ai >= 0:
			break
	if best_ai < 0:
		return {}
	var target_u: Dictionary = _battle.units[best_ai]
	var a_cell: Vector2i = target_u["cell"]
	var dir_idx := _best_hex_dir(_cell_to_world(e_cell), _cell_to_world(a_cell))
	var role := str(eu.get("role", ""))
	var is_ranged := role in ["ranged", "bombardier"] or int(eu.get("reach", 1)) >= 2
	var is_boss := int(eu.get("max_hp", 10)) >= 22
	var cells: Array[Vector2i] = []
	var lbl := "朱砂锁刃"
	if best_dist <= 1:
		for off: int in [0, -1, 1]:
			_append_lock_cell(cells, _step_hex(e_cell, posmod(dir_idx + off, 6)), e_cell)
		_append_lock_cell(cells, a_cell, e_cell)
		lbl = "裂地横斩" if is_boss else "横锋锁阵"
	elif best_dist == 2:
		_append_lock_cell(cells, _step_hex(e_cell, dir_idx), e_cell)
		_append_lock_cell(cells, a_cell, e_cell)
		if is_ranged or is_boss:
			_append_lock_cell(cells, _step_hex(a_cell, dir_idx), e_cell)
		lbl = "流箭贯阵" if is_ranged else "贯阵锁刺"
	else:
		if not is_ranged and not is_boss and best_dist > 3:
			return {}
		_append_lock_cell(cells, a_cell, e_cell)
		_append_lock_cell(cells, _step_hex(a_cell, dir_idx), e_cell)
		_append_lock_cell(cells, _step_hex(a_cell, posmod(dir_idx + 2, 6)), e_cell)
		lbl = "流箭锁阵" if is_ranged else "踏步裂斩"
	if cells.is_empty():
		return {}
	return {
		"cells": cells,
		"label": lbl,
		"damage": maxi(4, int(eu.get("power", 4)) + (3 if is_boss else 2)),
		"target_idx": best_ai,
		"target_name": str(target_u.get("short_name", target_u.get("name", "江砚秋"))),
		"range": best_dist,
	}


func _seed_enemy_locked_intents_for_round() -> void:
	_enemy_locked_intents.clear()
	if _wentian != null:
		var lock := _wentian.start_sanctum_round()
		if not lock.is_empty():
			_enemy_locked_intents[_wentian.sanctum_boss] = lock
		var secondary_uid := ""
		match _wentian.sanctum_kind:
			"chengdu_arena": secondary_uid = "ch2_chengdu_archer"
			"hangzhou_pavilion": secondary_uid = "xihu_flute_scholar"
			"cangxuan_altar": secondary_uid = "ch2_altar_guard"
			"tianheng_summit": secondary_uid = "boss_moxiaosheng"
			"north_pass": secondary_uid = "court_corrupt_envoy"
		if not secondary_uid.is_empty() and (_wentian.boss_phase >= 2 or lock.is_empty() or _wentian.sanctum_kind == "tianheng_summit"):
			var sec_idx := _wentian._unit_index_by_id(secondary_uid)
			if sec_idx >= 0:
				var su: Dictionary = _wentian.units[sec_idx]
				if int(su.get("hp", 0)) > 0 and int(su.get("mo_stun_turns", 0)) <= 0 and int(su.get("interrupted_beat", -1)) < int(_wentian.tick):
					var avoid_t := int(lock.get("target_idx", -1)) if not lock.is_empty() else -1
					var sec_lock := _compute_enemy_lock_spec(sec_idx, avoid_t)
					if sec_lock.is_empty() and avoid_t >= 0:
						sec_lock = _compute_enemy_lock_spec(sec_idx)
					if not sec_lock.is_empty():
						_enemy_locked_intents[sec_idx] = sec_lock
		return
	if _battle == null or _battle.has_meta("puzzle_spec") or _battle.has_meta("ch0_tutorial_skirmish"):
		return
	var candidates: Array[Dictionary] = []
	for ei in _battle.units.size():
		var eu: Dictionary = _battle.units[ei]
		if int(eu.get("team", 0)) != 1 or int(eu.get("hp", 0)) <= 0 or bool(eu.get("cargo", false)) or bool(eu.get("gate", false)):
			continue
		if int(eu.get("power", 0)) <= 0 or bool(eu.get("charging", false)):
			continue
		if int(eu.get("mo_stun_turns", 0)) > 0 or int(eu.get("interrupted_beat", -1)) >= int(_battle.tick):
			continue
		var spec := _compute_enemy_lock_spec(ei)
		if spec.is_empty():
			continue
		var role := str(eu.get("role", ""))
		var sc := (5 - int(spec.get("range", 3))) * 10
		if role in ["ranged", "bombardier"]:
			sc += 28
		if int(eu.get("max_hp", 10)) >= 22:
			sc += 18
		sc += ((int(_battle.tick) + ei) % 3) * 3
		candidates.append({"idx": ei, "score": sc, "spec": spec})
	if candidates.is_empty():
		return
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["score"]) > int(b["score"]))
	var max_locks := 2 if (candidates.size() >= 3 and int(_battle.tick) >= 1) else 1
	var used_target := -1
	for c_idx in mini(max_locks, candidates.size()):
		var c_entry: Dictionary = candidates[c_idx]
		var ei_pick := int(c_entry["idx"])
		var spec_pick: Dictionary = c_entry["spec"]
		if c_idx > 0 and used_target >= 0:
			var alt_spec := _compute_enemy_lock_spec(ei_pick, used_target)
			if not alt_spec.is_empty():
				spec_pick = alt_spec
		_enemy_locked_intents[ei_pick] = spec_pick
		used_target = int(spec_pick.get("target_idx", -1))


func get_all_locked_danger_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if _battle == null:
		return out
	var seen: Dictionary = {}
	for ei in _battle.units.size():
		var eu: Dictionary = _battle.units[ei]
		if int(eu.get("team", 0)) != 1 or int(eu.get("hp", 0)) <= 0:
			continue
		if _enemy_locked_intents.has(ei) or bool(eu.get("charging", false)):
			for lc: Vector2i in compute_charging_danger_cells(ei):
				if not seen.has(lc):
					seen[lc] = true
					out.append(lc)
	return out


func compute_charging_danger_cells(enemy_idx: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if _battle == null or enemy_idx < 0 or enemy_idx >= _battle.units.size():
		return out
	var u: Dictionary = _battle.units[enemy_idx]
	if int(u.get("team", 0)) != 1 or int(u.get("hp", 0)) <= 0:
		return out
	if _enemy_locked_intents.has(enemy_idx):
		var lock_d: Dictionary = _enemy_locked_intents[enemy_idx]
		for lc_v: Variant in (lock_d.get("cells", []) as Array):
			if lc_v is Vector2i:
				out.append(lc_v as Vector2i)
		return out
	if not bool(u.get("charging", false)):
		return out
	var origin: Vector2i = u.get("cell", NO_CELL)
	if not _is_in_board(origin):
		return out
	var reach_c := clampi(maxi(2, int(u.get("reach", 2))), 1, 3)
	var visited: Dictionary = {origin: 0}
	var queue: Array[Vector2i] = [origin]
	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		var dc := int(visited[cur])
		if dc >= reach_c:
			continue
		for d in 6:
			var nb := _step_hex(cur, d)
			if not _is_in_board(nb) or nb in _battle.obstacles or visited.has(nb):
				continue
			visited[nb] = dc + 1
			out.append(nb)
			queue.append(nb)
	return out


func _expose_unit_back_to(enemy_idx: int, attacker_cell: Vector2i) -> void:
	if _battle == null or enemy_idx < 0 or enemy_idx >= _battle.units.size():
		return
	var eu: Dictionary = _battle.units[enemy_idx]
	var ecell: Vector2i = eu.get("cell", NO_CELL)
	var aw := _cell_to_world(attacker_cell)
	var ew := _cell_to_world(ecell)
	var away := Vector2(ew.x - aw.x, ew.z - aw.z)
	if away.length_squared() < 0.0001:
		away = Vector2.RIGHT
	else:
		away = away.normalized()
	_unit_facing[enemy_idx] = away
	_sync_standee_facing(enemy_idx, away)


func _preview_knockback_outcome(attacker_cell: Vector2i, target_idx: int, push_steps := 1) -> Dictionary:
	if _battle == null or target_idx < 0 or target_idx >= _battle.units.size() or not _is_in_board(attacker_cell):
		return {}
	var target_u: Dictionary = _battle.units[target_idx]
	var start_cell: Vector2i = target_u.get("cell", NO_CELL)
	if not _is_in_board(start_cell):
		return {}
	var t_spec := _active_terrain_spec()
	var eff_steps := maxi(1, push_steps) + int(t_spec.get("wet_push_extra", 0)) + (1 if _causality_wet_push_round == _manual_round else 0)
	var push_dir := _best_hex_dir(_cell_to_world(attacker_cell), _cell_to_world(start_cell))
	var mech_cells: Array = _battle.call("get_mechanism_cells") if _battle.has_method("get_mechanism_cells") else []
	var cur_push := start_cell
	var moved_steps := 0
	var blocked_cell := NO_CELL
	var crash_kind := ""
	var other_idx := -1
	for _ps in eff_steps:
		var next_p := _step_hex(cur_push, push_dir)
		if next_p in mech_cells:
			blocked_cell = next_p
			crash_kind = "monolith"
			break
		if not _is_in_board(next_p) or next_p in _battle.obstacles:
			blocked_cell = next_p
			crash_kind = "wall"
			break
		var occ := int(_battle.call("unit_at", next_p))
		if occ >= 0 and occ != target_idx:
			var ou: Dictionary = _battle.units[occ]
			if int(ou.get("team", 0)) == 1 and int(ou.get("hp", 0)) > 0 and not bool(ou.get("gate", false)) and not bool(ou.get("cargo", false)):
				blocked_cell = next_p
				crash_kind = "enemy"
				other_idx = occ
			else:
				blocked_cell = next_p
				crash_kind = "wall"
			break
		cur_push = next_p
		moved_steps += 1
	var raw_edge := int(t_spec.get("edge_push_dmg", 0))
	var edge_hit_dmg := 0
	var crash_dmg := 0
	if crash_kind in ["enemy", "monolith"]:
		crash_dmg = 3
	elif raw_edge > 0 and (cur_push.y == 0 or cur_push.y == _battle.board_size.y - 1 or moved_steps == 0):
		edge_hit_dmg = raw_edge
	elif crash_kind == "wall":
		crash_dmg = 3
	var into_lock_zone := false
	for lk_ei_v: Variant in _enemy_locked_intents.keys():
		var lk_ei := int(lk_ei_v)
		if lk_ei == target_idx:
			continue
		var lk_d: Dictionary = _enemy_locked_intents[lk_ei]
		for c_v: Variant in (lk_d.get("cells", []) as Array):
			if c_v is Vector2i and (c_v as Vector2i) == cur_push:
				into_lock_zone = true
				break
	return {
		"steps": moved_steps,
		"landing": cur_push,
		"blocked_cell": blocked_cell,
		"crash_kind": crash_kind,
		"other_idx": other_idx,
		"edge_dmg": edge_hit_dmg,
		"crash_dmg": crash_dmg,
		"into_lock_zone": into_lock_zone,
		"breaks_self_lock": _enemy_locked_intents.has(target_idx) and (moved_steps > 0 or blocked_cell != NO_CELL),
	}


func _ally_flank_reach(ally_u: Dictionary) -> int:
	var uid := str(ally_u.get("id", ""))
	var uname := str(ally_u.get("name", ""))
	if uid in ["xiaotang", "fellow_xiaotang", "yunzhou", "fellow_yunzhou", "ally_moxiaosheng", "ally_situ_qingmo", "ally_hua_qianluo"] or "小棠" in uname or "云舟" in uname or "笑生" in uname or "清墨" in uname or "千络" in uname:
		return 2
	if uid in ["chuxi", "fellow_chuxi"] or "楚汐" in uname:
		return 2 if str(ally_u.get("weapon_variant", _build_profile.get("chuxi_weapon", "fan"))) == "umbrella" else 1
	if uid in ["hongying", "fellow_hongying"] or "红缨" in uname:
		return 2 if str(ally_u.get("weapon_variant", _build_profile.get("hongying_weapon", "spear"))) != "blades" else 1
	return maxi(1, mini(2, int(ally_u.get("reach", 1))))


func _companion_duet_spec(ally_idx: int) -> Dictionary:
	if _battle == null or ally_idx < 0 or ally_idx >= _battle.units.size():
		return {"title": "夹击合璧", "mult": 0.60, "flaw": true, "color": "#ffd268", "form": "strike_a_fast"}
	var au: Dictionary = _battle.units[ally_idx]
	var uid := str(au.get("id", ""))
	var uname := str(au.get("name", ""))
	if ally_idx == 0 or uid in ["jiang", "hero"] or "砚秋" in uname:
		return {"title": "松风合璧", "mult": 0.65, "flaw": true, "self_qi": 10, "color": "#66e2b4", "form": "songfeng_pierce"}
	if uid in ["hongying", "fellow_hongying"] or "红缨" in uname:
		return {"title": "烈凰合璧", "mult": 0.72, "shatter": 1, "color": "#ff6e4a", "form": "windup_strike_b"}
	if uid in ["chuxi", "fellow_chuxi"] or "楚汐" in uname:
		return {"title": "清澜合璧", "mult": 0.62, "team_qi": 10, "color": "#58d8c2", "form": "windup_strike_a"}
	if uid in ["xiaotang", "fellow_xiaotang"] or "小棠" in uname:
		return {"title": "青囊合璧", "mult": 0.58, "poison": 2, "ally_heal": 3, "color": "#5ee8a8", "form": "chuanyun_thrust"}
	if uid in ["yunzhou", "fellow_yunzhou"] or "云舟" in uname:
		return {"title": "玄机合璧", "mult": 0.64, "inner": 2, "break_lock": true, "color": "#7cb2ff", "form": "tinglan_frost_pierce"}
	if uid == "ally_xiaozhige" or "止戈" in uname:
		return {"title": "天衡合璧", "mult": 0.68, "shatter": 1, "ward_attacker": true, "color": "#e2b857", "form": "windup_strike_b"}
	if uid == "ally_moxiaosheng" or "笑生" in uname:
		return {"title": "幻戏合璧", "mult": 0.70, "blind": 1, "flaw": true, "color": "#d85c72", "form": "strike_a_fast"}
	if uid == "ally_situ_qingmo" or "清墨" in uname:
		return {"title": "墨简合璧", "mult": 0.64, "inner": 2, "break_lock": true, "color": "#82a8ff", "form": "tinglan_frost_pierce"}
	if uid == "ally_canglan_ke" or "苍澜" in uname:
		return {"title": "叠浪合璧", "mult": 0.70, "shatter": 1, "color": "#5ad4e8", "form": "windup_strike_b"}
	if uid == "ally_hua_qianluo" or "千络" in uname:
		return {"title": "朱丝合璧", "mult": 0.66, "blind": 1, "flaw": true, "color": "#f688b4", "form": "chuanyun_thrust"}
	if uid == "ally_shen_qiushui" or "秋水" in uname:
		return {"title": "丹枫合璧", "mult": 0.66, "flaw": true, "ally_heal": 2, "color": "#ff9668", "form": "tinglan_frost_pierce"}
	if uid == "ally_li_cangya" or "苍崖" in uname:
		return {"title": "断崖合璧", "mult": 0.74, "shatter": 1, "ward_attacker": true, "color": "#ffbe73", "form": "windup_strike_b"}
	return {"title": "寒梅合璧", "mult": 0.68, "flaw": true, "color": "#8ce8ff", "form": "tinglan_frost_pierce"}


func _find_aegis_partner(unit_idx: int, at_cell: Vector2i) -> int:
	if _battle == null or not _is_in_board(at_cell):
		return -1
	for ai in _battle.units.size():
		if ai == unit_idx:
			continue
		var au: Dictionary = _battle.units[ai]
		if int(au.get("team", 1)) != 0 or int(au.get("hp", 0)) <= 0 or bool(au.get("cargo", false)) or bool(au.get("gate", false)):
			continue
		if int(_battle.call("distance", at_cell, au.get("cell", NO_CELL))) == 1:
			return ai
	return -1


func _find_flanking_ally(attacker_idx: int, attacker_cell: Vector2i, target_cell: Vector2i) -> int:
	if _battle == null or not _is_in_board(attacker_cell) or not _is_in_board(target_cell):
		return -1
	var aw := _cell_to_world(attacker_cell)
	var tw := _cell_to_world(target_cell)
	var atk_dir := Vector2(tw.x - aw.x, tw.z - aw.z).normalized()
	var best_ranged_ai := -1
	for ai in _battle.units.size():
		if ai == attacker_idx:
			continue
		var au: Dictionary = _battle.units[ai]
		if int(au.get("team", 1)) != 0 or int(au.get("hp", 0)) <= 0 or bool(au.get("cargo", false)) or bool(au.get("gate", false)):
			continue
		var acell: Vector2i = au.get("cell", NO_CELL)
		var dist_a := int(_battle.call("distance", acell, target_cell))
		var max_f := _ally_flank_reach(au)
		if dist_a > max_f or dist_a <= 0:
			continue
		var alw := _cell_to_world(acell)
		var al_dir := Vector2(tw.x - alw.x, tw.z - alw.z).normalized()
		if atk_dir.dot(al_dir) <= 0.28:
			if dist_a == 1:
				return ai
			if best_ranged_ai < 0:
				best_ranged_ai = ai
	return best_ranged_ai


func _find_direct_target_approach(hero_idx: int, target_cell: Vector2i, sk: Dictionary) -> Dictionary:
	if _hero_moved or _battle == null or hero_idx < 0 or hero_idx >= _battle.units.size() or sk.is_empty():
		return {"valid": false}
	var shape := str(sk.get("shape", "single"))
	if shape in ["guard_stance", "self_aura"]:
		return {"valid": false}
	if not _is_in_board(target_cell):
		return {"valid": false}
	var occ_t := int(_battle.call("unit_at", target_cell))
	if occ_t < 0:
		return {"valid": false}
	var tu: Dictionary = _battle.units[occ_t]
	if int(tu.get("team", 0)) != 1 or int(tu.get("hp", 0)) <= 0:
		return {"valid": false}
	var hero_cell: Vector2i = _battle.units[hero_idx]["cell"]
	var t_spec := _active_terrain_spec()
	var chg_danger: Dictionary = {}
	for dc: Vector2i in get_all_locked_danger_cells():
		chg_danger[dc] = true
	var best_score := -99999.0
	var best_cand := NO_CELL
	var best_aoe: Array[Vector2i] = []
	var best_hits: Array[Vector2i] = []
	for cand: Vector2i in _reachable_hexes:
		var info := _compute_aoe_for_target(cand, target_cell, sk)
		var hits: Array[Vector2i] = info["hits"]
		if target_cell not in hits:
			continue
		var pinfo := _positioning_info(cand, occ_t)
		var pos_mult := float(pinfo["mult"])
		var score := (pos_mult - 1.0) * 100.0 + float(hits.size()) * 14.0
		if _find_flanking_ally(hero_idx, cand, target_cell) >= 0:
			score += 24.0
		elif _find_aegis_partner(hero_idx, cand) >= 0:
			score += 12.0
		if shape == "single_push" or int(sk.get("push", 0)) > 0:
			var kb := _preview_knockback_outcome(cand, occ_t, maxi(1, int(sk.get("push", 1))))
			if int(kb.get("crash_dmg", 0)) > 0 or int(kb.get("edge_dmg", 0)) > 0:
				score += 24.0
			if bool(kb.get("into_lock_zone", false)) or bool(kb.get("breaks_self_lock", false)):
				score += 26.0
		if not t_spec.is_empty() and _is_on_terrain_cell(cand, t_spec):
			score += 12.0
		if chg_danger.has(cand):
			score -= 18.0
		score -= float(_battle.call("distance", hero_cell, cand)) * 0.5
		if score > best_score:
			best_score = score
			best_cand = cand
			best_aoe.assign(info["aoe"])
			best_hits.assign(hits)
	if best_cand == NO_CELL:
		return {"valid": false}
	return {
		"valid": true,
		"move_cell": best_cand,
		"aoe": best_aoe,
		"hits": best_hits,
		"target_idx": occ_t,
	}


func _update_tactical_grid_preview() -> void:
	var grid := _tactical_grid()
	if grid == null or _active_hero < 0 or _turn_phase != "player_input":
		return
	var hero_cell: Vector2i = _battle.units[_active_hero]["cell"]
	var allies: Array[Vector2i] = []
	var enemies: Array[Vector2i] = []
	for i in _battle.units.size():
		var u: Dictionary = _battle.units[i]
		if int(u.get("hp", 0)) <= 0:
			continue
		if int(u.get("team", 0)) == 0:
			allies.append(u["cell"])
		else:
			enemies.append(u["cell"])

	var sk := _find_skill(_active_hero, _selected_skill_id)
	var res := _compute_aoe_for_target(hero_cell, _hovered_cell, sk)
	_preview_aoe.assign(res["aoe"])
	_preview_hits.assign(res["hits"])
	var act_cells: Array[Vector2i] = [hero_cell]
	if _preview_hits.is_empty() and not _hero_moved and _hovered_cell != NO_CELL:
		var approach := _find_direct_target_approach(_active_hero, _hovered_cell, sk)
		if bool(approach.get("valid", false)):
			var ap_cell: Vector2i = approach["move_cell"]
			act_cells = [hero_cell, ap_cell]
			_preview_aoe.assign(approach["aoe"])
			_preview_hits.assign(approach["hits"])
	_preview_threat.clear()
	var t_seen: Dictionary = {}
	if _show_all_threat:
		for ei: int in _battle.units.size():
			var eu: Dictionary = _battle.units[ei]
			if int(eu.get("team", 0)) == 1 and int(eu.get("hp", 0)) > 0 and not bool(eu.get("cargo", false)) and not bool(eu.get("gate", false)):
				for tc: Vector2i in compute_enemy_threat_cells(ei):
					if not t_seen.has(tc):
						t_seen[tc] = true
						_preview_threat.append(tc)
	elif _hovered_cell != NO_CELL and _is_in_board(_hovered_cell):
		var hov_u := int(_battle.call("unit_at", _hovered_cell))
		if hov_u >= 0 and int(_battle.units[hov_u].get("team", 0)) == 1 and int(_battle.units[hov_u].get("hp", 0)) > 0:
			for htc: Vector2i in compute_enemy_threat_cells(hov_u):
				if not t_seen.has(htc):
					t_seen[htc] = true
					_preview_threat.append(htc)
	# Always surface charging & locked enemy kill-zones directly on the battlefield ground!
	var locked_cells: Array[Vector2i] = get_all_locked_danger_cells()
	for tc2: Vector2i in locked_cells:
		if not t_seen.has(tc2):
			t_seen[tc2] = true
			_preview_threat.append(tc2)
	if grid.has_method("set_threat_cells"):
		grid.call("set_threat_cells", _preview_threat)
	if grid.has_method("set_locked_cells"):
		grid.call("set_locked_cells", locked_cells)
	if grid.has_method("set_banner_cells"):
		grid.call("set_banner_cells", _current_banner_cells())
	if grid.has_method("set_tactical_state"):
		grid.call("set_tactical_state", act_cells, _reachable_hexes, _preview_aoe, _preview_hits, allies, enemies)
	_push_facings_to_grid()


func _refresh_command_ui() -> void:
	if use_wuxia_hud and is_instance_valid(_view):
		var roster := _view.find_child("BattleLiveRoster", true, false) as Control
		if roster != null and roster.visible:
			roster.visible = false
			if roster not in _hidden_for_manual:
				_hidden_for_manual.append(roster)
	var unit_status_map: Dictionary = {}
	for ui_idx in _battle.units.size():
		if int(_battle.units[ui_idx].get("hp", 0)) > 0:
			var sl := unit_status_labels(ui_idx)
			if not sl.is_empty():
				unit_status_map[ui_idx] = sl
	if is_instance_valid(_stage) and _stage.has_method("set_unit_statuses"):
		_stage.call("set_unit_statuses", unit_status_map)
	_sync_stage_mask_phases()
	if not is_instance_valid(_cmd_panel) or _active_hero < 0 or _active_hero >= _battle.units.size():
		return
	var u: Dictionary = _battle.units[_active_hero]
	var cur_qi := int(_unit_qi.get(_active_hero, 60))
	var fvec: Vector2 = _unit_facing.get(_active_hero, Vector2.RIGHT)
	var f_txt := "朝右" if fvec.x >= 0.0 else "朝左"
	var mv_txt := "已移动" if _hero_moved else ("可走位 %d 格" % _hero_move_steps(_active_hero))
	var surge_tag := " · 破障劲+35%" if _surge_active else ""
	var ward_tag := " · 太虚盾" if int(_ward_turns.get(_active_hero, 0)) > 0 else ""
	_hero_lbl.text = "◆ %s（气血 %d/%d · %s · %s%s%s）" % [str(u.get("name", "侠客")), int(u.get("hp", 1)), int(u.get("max_hp", 10)), f_txt, mv_txt, surge_tag, ward_tag]
	_qi_bar.value = float(cur_qi)
	_qi_lbl.text = "真气 %d/100" % cur_qi

	var status_lbl := _view.get("_status") as Label
	if status_lbl != null:
		status_lbl.text = "第 %d 回合 · 我方手操（%s）" % [_manual_round, str(u.get("short_name", u.get("name", "侠客")))]

	var dmg_previews: Dictionary = {}
	var sk := _find_skill(_active_hero, _selected_skill_id)
	if not _preview_hits.is_empty():
		var hit_parts: Array[String] = []
		var hero_cell: Vector2i = u["cell"]
		var preview_origin := hero_cell
		var direct_approach := false
		if not _hero_moved and _hovered_cell != NO_CELL:
			var imm_res := _compute_aoe_for_target(hero_cell, _hovered_cell, sk)
			if (imm_res["hits"] as Array).is_empty():
				var ap_chk := _find_direct_target_approach(_active_hero, _hovered_cell, sk)
				if bool(ap_chk.get("valid", false)):
					preview_origin = ap_chk["move_cell"] as Vector2i
					direct_approach = true
		for hc: Vector2i in _preview_hits:
			var uid := int(_battle.call("unit_at", hc))
			if uid >= 0:
				var atk_from := _best_blink_flank_cell(preview_origin, hc) if str(sk.get("shape", "")) == "blink_flank" else preview_origin
				var pinfo := _positioning_info(atk_from, uid)
				var eff_pos_mult := maxf(1.20, float(pinfo["mult"])) if str(sk.get("shape", "")) == "blink_flank" else float(pinfo["mult"])
				var aegis_partner := _find_aegis_partner(_active_hero, atk_from) if not bool(sk.get("combo", false)) else -1
				var aegis_mult := 1.15 if aegis_partner >= 0 else 1.0
				var raw_dmg := maxi(1, roundi(float(u.get("power", 4)) * _skill_build_multiplier(_active_hero, sk) * eff_pos_mult * aegis_mult))
				var is_enemy_chg_or_lock := bool(_battle.units[uid].get("charging", false)) or _enemy_locked_intents.has(uid)
				var can_break_now := (bool(sk.get("breaks", false)) or eff_pos_mult >= 1.30) and is_enemy_chg_or_lock
				if can_break_now:
					raw_dmg += 3
				var brk := " + 破势断锁!" if (can_break_now and _enemy_locked_intents.has(uid)) else (" + 破招断势!" if can_break_now else "")
				var flank_ally_i := _find_flanking_ally(_active_hero, atk_from, hc) if (not bool(sk.get("combo", false)) and not _flank_followup_used_round.has(_active_hero)) else -1
				var duet_title := str(_companion_duet_spec(flank_ally_i).get("title", "夹击合璧")) if flank_ally_i >= 0 else ""
				var flank_note := (" + %s!" % duet_title) if flank_ally_i >= 0 else (" + 并肩+15%!" if aegis_partner >= 0 else "")
				var push_note := ""
				if str(sk.get("shape", "")) == "single_push" or int(sk.get("push", 0)) > 0:
					var kb_prev := _preview_knockback_outcome(atk_from, uid, maxi(1, int(sk.get("push", 1))))
					var kb_kind := str(kb_prev.get("crash_kind", ""))
					var kb_c_dmg := int(kb_prev.get("crash_dmg", 0))
					var kb_e_dmg := int(kb_prev.get("edge_dmg", 0))
					raw_dmg += kb_c_dmg + kb_e_dmg
					if kb_kind == "enemy":
						push_note += " + 撞人双破背+3!"
					elif kb_kind == "monolith":
						push_note += " + 撞碑引雷+3!"
					elif kb_e_dmg > 0:
						push_note += " + 逼水+%d!" % kb_e_dmg
					elif kb_kind == "wall":
						push_note += " + 撞壁露背+3!"
					if bool(kb_prev.get("into_lock_zone", false)):
						push_note += " + 推入锁格借刀!"
					elif bool(kb_prev.get("breaks_self_lock", false)) and brk.is_empty():
						push_note += " + 震散锁格!"
				var rel_hint := ""
				if _active_hero == 0:
					var sid_f := str(sk.get("id", ""))
					var sw_f := str(_build_profile.get("sword_id", ""))
					if sw_f == "sword_autumn_star" and not _relic_star_used_round and float(pinfo["mult"]) >= 1.15:
						rel_hint += "+寒星追锋"
					elif sw_f == "sword_wentian_old" and (bool(sk.get("style_sig", false)) or sid_f in ["guiyuan_array", "jinglei_thunder", "wentian_sever"]):
						rel_hint += "+问天+4"
					elif sw_f == "sword_xihu_plum" and str(sk.get("shape", "")) in ["line2", "arc3"]:
						rel_hint += "+暗香失明"
				var target_hp := int(_battle.units[uid].get("hp", 0))
				if _wentian != null and uid == _wentian.sanctum_boss:
					raw_dmg = mini(raw_dmg, _damage_capacity(_battle.units[uid]))
				var hp_after := maxi(0, target_hp - raw_dmg)
				var lethal_tag := " · ★可斩敌!" if hp_after <= 0 else ""
				var hp_span := " (%d→%d)" % [target_hp, hp_after]
				var ap_tag := "疾步直取·" if direct_approach else ""
				hit_parts.append("%s [%s%s · 预计 %d 伤%s%s%s%s%s%s]" % [str(_battle.units[uid].get("name", "敌手")), ap_tag, str(pinfo["tag"]), raw_dmg, hp_span, brk, flank_note, push_note, lethal_tag, (" · " + rel_hint) if not rel_hint.is_empty() else ""])
				var pos_note := (" · " + str(pinfo["tag"])) if float(pinfo["mult"]) > 1.01 else ""
				dmg_previews[uid] = "%s预计 -%d%s%s%s%s%s%s" % [ap_tag, raw_dmg, pos_note, (" · 破招!" if not brk.is_empty() else ""), (" · " + duet_title + "!" if flank_ally_i >= 0 else (" · 并肩!" if aegis_partner >= 0 else "")), push_note, lethal_tag, (" · " + rel_hint) if not rel_hint.is_empty() else ""]
			else:
				hit_parts.append("共鸣剑石 [引动破罡雷落!]")
		_forecast_lbl.text = ("【疾步直连】点击目标直接走位施展「%s」 → %s" if direct_approach else "【出招预判】点击六角格施展「%s」 → %s") % [str(sk.get("label", "")), "、".join(hit_parts)]
		_forecast_lbl.add_theme_color_override("font_color", Color("#ffe08c"))
	elif str(sk.get("shape", "")) == "guard_stance":
		_forecast_lbl.text = "%s（点击自身六角格立即架势格挡，结束行动）" % str(sk.get("desc", "格挡姿态：稳守中门降低正面伤害。"))
		_forecast_lbl.add_theme_color_override("font_color", Color("#9ef2d2"))
	elif str(sk.get("shape", "")) == "self_aura":
		_forecast_lbl.text = "【%s】点击自身或邻格即可施展：全队回血 +5、结太虚护盾减伤，并震伤邻格敌手！" % str(sk.get("label", "太虚护体"))
		_forecast_lbl.add_theme_color_override("font_color", Color("#9ef2d2"))
	elif _hovered_cell in _reachable_hexes:
		var t_spec_h := _active_terrain_spec()
		var on_t_h := _is_on_terrain_cell(_hovered_cell, t_spec_h)
		var terrain_hint := (" · 占「%s」地利增幅" % str(t_spec_h.get("title", t_spec_h.get("name", "灵格")))) if on_t_h else ""
		var all_locks := get_all_locked_danger_cells()
		var cur_in_lock := (u.get("cell", NO_CELL) as Vector2i) in all_locks
		var hov_in_lock := _hovered_cell in all_locks
		var lock_move_hint := ""
		if hov_in_lock:
			lock_move_hint = " · 【踏入朱砂锁格!】"
		elif cur_in_lock:
			lock_move_hint = " · ★脱出朱砂锁格(令敌落空露破绽!)"
		var form_hint := ""
		for ei_f: int in _battle.units.size():
			var eu_f: Dictionary = _battle.units[ei_f]
			if int(eu_f.get("team", 0)) == 1 and int(eu_f.get("hp", 0)) > 0 and not bool(eu_f.get("cargo", false)) and not bool(eu_f.get("gate", false)):
				if int(_battle.call("distance", _hovered_cell, eu_f["cell"])) <= maxi(1, int(sk.get("range", 1))):
					var fl_i := _find_flanking_ally(_active_hero, _hovered_cell, eu_f["cell"])
					if fl_i >= 0:
						form_hint = " · 成「%s」夹击位" % str(_companion_duet_spec(fl_i).get("title", "合璧"))
						break
		if form_hint.is_empty() and _find_aegis_partner(_active_hero, _hovered_cell) >= 0:
			form_hint = " · 结「并肩护翼」(+15%攻/援护)"
		var threat_cnt := 0
		for ei_h: int in _battle.units.size():
			var eu_h: Dictionary = _battle.units[ei_h]
			if int(eu_h.get("team", 0)) == 1 and int(eu_h.get("hp", 0)) > 0 and not bool(eu_h.get("cargo", false)) and not bool(eu_h.get("gate", false)):
				if _hovered_cell in compute_enemy_threat_cells(ei_h):
					threat_cnt += 1
		var danger_hint := (" · 敌%d路所指" % threat_cnt) if threat_cnt > 0 else " · 安全落位"
		_forecast_lbl.text = "【走位预判】移至 (%d,%d)%s%s%s%s（可再接出招或转向护背）" % [_hovered_cell.x, _hovered_cell.y, lock_move_hint, form_hint, terrain_hint, danger_hint]
		_forecast_lbl.add_theme_color_override("font_color", Color("#ff8e72") if hov_in_lock else (Color("#ffcf87") if threat_cnt > 0 else Color("#9ef2d2")))
	else:
		var raw_d := str(sk.get("desc", ""))
		var hdr_d := raw_d if (raw_d.begins_with("【") or raw_d.begins_with("格挡姿态")) else ("【%s】%s" % [str(sk.get("label", "武学")), raw_d])
		_forecast_lbl.text = "%s\n点金色六角格走位，按 Z 撤步。指向敌人预览范围，点击出招。" % hdr_d
		_forecast_lbl.add_theme_color_override("font_color", Color("#cfe8dc"))
	if _pending_confirm_cell != NO_CELL:
		if _pending_confirm_cell in _reachable_hexes and _forecast_lbl.text.begins_with("【%s】%s" % [str(sk.get("label", "武学")), str(sk.get("desc", ""))]):
			_forecast_lbl.text = "【再点同一格确认走位 (%d,%d)】" % [_pending_confirm_cell.x, _pending_confirm_cell.y]
			_forecast_lbl.add_theme_color_override("font_color", Color("#ffe08c"))
		else:
			_forecast_lbl.text = "【再点同一格确认】 " + _forecast_lbl.text
	if is_instance_valid(_stage) and _stage.has_method("set_damage_previews"):
		_stage.call("set_damage_previews", dmg_previews)
	hud_changed.emit()


func _process(_delta: float) -> void:
	if not manual_mode or not is_instance_valid(_view) or not bool(_view.get("_running")):
		return
	var tmr := _view.get("_timer") as Timer
	if tmr != null and not tmr.is_stopped():
		tmr.stop()
	if _turn_phase != "player_input" or not is_instance_valid(_stage):
		return
	var hc := NO_CELL
	var dir_n := _stage.get_node_or_null("Hd2dBattleDirector")
	if dir_n != null and dir_n.get("_hovered_board_cell") != null:
		hc = dir_n.get("_hovered_board_cell") as Vector2i
	elif _stage.get("_hovered_board_cell") != null:
		hc = _stage.get("_hovered_board_cell") as Vector2i
	if hc != _hovered_cell:
		_hovered_cell = hc
		_update_tactical_grid_preview()
		_refresh_command_ui()


func _mark_input_handled() -> void:
	if not is_inside_tree():
		return
	var vp := get_viewport()
	if vp != null and vp.is_inside_tree():
		vp.set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_inside_tree() or not (event is InputEventKey) or not is_instance_valid(_view) or not _view.is_visible_in_tree():
		return
	var ke := event as InputEventKey
	if not ke.pressed or ke.echo:
		return
	if ke.keycode == KEY_ESCAPE:
		for drawer_name: String in ["BattleTacticalGuideCard", "HudToolsPopover", "HudElixirMenu", "BattleSettingsDrawer"]:
			var drw := _view.find_child(drawer_name, true, false) as Control
			if drw != null and drw.visible:
				_mark_input_handled()
				if drawer_name == "BattleTacticalGuideCard":
					help_guide_toggled.emit()
				else:
					drw.visible = false
				return
		var set_scroll := _view.find_child("BattleSettlementScroll", true, false) as Control
		_mark_input_handled()
		if set_scroll != null and set_scroll.visible:
			request_leave_battle(true)
			return
		if manual_mode and _turn_phase == "player_input" and _active_hero >= 0:
			var h_skills := _skills_for_hero(_active_hero)
			var def_sid := str(h_skills[0].get("id", "basic_slash")) if not h_skills.is_empty() else "basic_slash"
			if _pending_confirm_cell != NO_CELL or (not _selected_skill_id.is_empty() and _selected_skill_id != def_sid):
				_pending_confirm_cell = NO_CELL
				_last_esc_leave_prompt_msec = 0
				_selected_skill_id = def_sid
				_refresh_skill_button_highlights()
				_update_tactical_grid_preview()
				_refresh_command_ui()
				turn_state_changed.emit("已取消选招（再按 Esc 可暂离战局）")
				return
		if manual_mode and _battle != null and bool(_view.get("_running")) and str(_battle.outcome).is_empty():
			var now_ms := Time.get_ticks_msec()
			if _last_esc_leave_prompt_msec == 0 or now_ms - _last_esc_leave_prompt_msec > 3000:
				_last_esc_leave_prompt_msec = now_ms
				turn_state_changed.emit("再按一次 Esc 暂离当前战局")
				return
		_last_esc_leave_prompt_msec = 0
		request_leave_battle(false)
		return
	if manual_mode and not bool(_view.get("_running")) and ke.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		var start_btn := _view.get("_start") as Button
		if start_btn != null and start_btn.visible and not start_btn.disabled:
			_mark_input_handled()
			start_btn.pressed.emit()
			return
	if ke.keycode == KEY_B:
		_mark_input_handled()
		toggle_auto_pilot()
		return
	if ke.keycode == KEY_X:
		_mark_input_handled()
		if manual_mode:
			toggle_battle_speed()
		elif is_instance_valid(_view) and _view.has_method("_toggle_playback_rate"):
			_view.call("_toggle_playback_rate")
		return
	if _all_arts_practice and manual_mode and _turn_phase == "player_input" and _active_hero >= 0:
		if ke.keycode == KEY_T:
			_mark_input_handled()
			cycle_hero_sword_style()
			return
		if ke.keycode == KEY_V:
			_mark_input_handled()
			cycle_hero_martial_page()
			return
		if ke.keycode == KEY_G:
			_mark_input_handled()
			refill_practice_qi()
			return
		if ke.keycode == KEY_N:
			_mark_input_handled()
			cycle_practice_tier()
			return
		if ke.keycode == KEY_C:
			_mark_input_handled()
			demo_duet_combo()
			return
	if ke.keycode == KEY_T and manual_mode:
		_mark_input_handled()
		toggle_all_threat()
		return
	if ke.keycode == KEY_H and manual_mode:
		_mark_input_handled()
		help_guide_toggled.emit()
		return
	if ke.keycode == KEY_R and manual_mode:
		_mark_input_handled()
		restart_battle_requested.emit()
		return
	if not manual_mode or _turn_phase != "player_input" or _active_hero < 0:
		return
	if ke.keycode == KEY_BACKSPACE or (ke.keycode == KEY_Z and ke.shift_pressed):
		if undo_turn_snapshot():
			_mark_input_handled()
	elif ke.keycode == KEY_Z:
		if undo_hero_move():
			_mark_input_handled()
	elif ke.keycode == KEY_Q:
		_mark_input_handled()
		_flip_active_hero_facing()
	elif ke.keycode == KEY_SPACE:
		_mark_input_handled()
		end_hero_turn_with_meditation()
	elif ke.keycode >= KEY_1 and ke.keycode <= KEY_6:
		var idx := int(ke.keycode - KEY_1)
		var skills := _skills_for_hero(_active_hero)
		if idx >= 0 and idx < skills.size():
			_mark_input_handled()
			select_skill(str(skills[idx]["id"]))
	elif ke.keycode == KEY_7:
		if use_elixir("elixir_heal_dew"):
			_mark_input_handled()
	elif ke.keycode == KEY_8:
		if use_elixir("elixir_qi_dew"):
			_mark_input_handled()
	elif ke.keycode == KEY_9:
		if use_elixir("elixir_surge_powder"):
			_mark_input_handled()
	elif ke.keycode == KEY_F:
		for ssk: Dictionary in _skills_for_hero(_active_hero):
			if bool(ssk.get("style_sig", false)):
				_mark_input_handled()
				select_skill(str(ssk["id"]))
				break
	elif ke.keycode == KEY_0:
		for csk: Dictionary in _skills_for_hero(_active_hero):
			if bool(csk.get("combo", false)):
				_mark_input_handled()
				select_skill(str(csk["id"]))
				break
	elif ke.keycode == KEY_E:
		if toggle_active_heroine_weapon():
			_mark_input_handled()


func _apply_practice_art_page(page_idx: int, rebuild := true) -> void:
	var page: Dictionary = PRACTICE_ART_PAGES[wrapi(page_idx, 0, PRACTICE_ART_PAGES.size())] as Dictionary
	var ids: Array = page.get("ids", []) as Array
	var eq: Array[Dictionary] = []
	for sid_v: Variant in ids:
		var sid := str(sid_v)
		for slot: Dictionary in Chapter1BuildSystem.MARTIAL_SLOTS:
			if str(slot.get("id", "")) == sid:
				eq.append(slot.duplicate(true))
				break
	_build_profile["equipped_skills"] = eq
	if rebuild and _active_hero >= 0:
		if _active_hero == 0 and not eq.is_empty():
			_selected_skill_id = str(eq[0].get("id", "basic_slash"))
		_rebuild_skill_buttons()
		_refresh_command_ui()
		_update_tactical_grid_preview()
		hud_changed.emit()


func cycle_hero_sword_style() -> String:
	var styles: Array[Dictionary] = Chapter1BuildSystem.SWORD_STYLES
	if styles.is_empty():
		return ""
	var cur_id := str(_build_profile.get("style_id", "style_songfeng"))
	var nxt_idx := 0
	for i in styles.size():
		if str(styles[i].get("id", "")) == cur_id:
			nxt_idx = (i + 1) % styles.size()
			break
	var nxt: Dictionary = styles[nxt_idx] as Dictionary
	var nxt_id := str(nxt.get("id", "style_songfeng"))
	_build_profile["style_id"] = nxt_id
	_build_profile["style_name"] = str(nxt.get("name", "松风正剑"))
	_build_profile["style_short"] = str(nxt.get("short", "松风"))
	_build_profile["style_battle_tag"] = str(nxt.get("battle_tag", "松风正剑"))
	_build_profile["style_desc"] = str(nxt.get("effect_desc", ""))
	_build_profile["style_accent_hex"] = str(nxt.get("accent_hex", "#66e2b4"))
	_build_profile["style_banner_bg"] = str(nxt.get("banner_bg_hex", "#163b2f"))
	_build_profile["style_seal_text"] = str(nxt.get("seal_text", "松风"))
	_build_profile["style_heavy_flaw"] = (nxt_id == "style_cangya")
	_build_profile["style_songfeng_duet_discount"] = (nxt_id == "style_songfeng")
	_build_profile["style_tingyu_whiff_riposte"] = (nxt_id == "style_tingyu")
	_build_profile["style_cangya_crash_rebound"] = (nxt_id == "style_cangya")
	var sig_raw: Dictionary = nxt.get("signature_skill", {}) as Dictionary
	if not sig_raw.is_empty():
		var sig := sig_raw.duplicate(true)
		sig["hk"] = "F"
		sig["style_sig"] = true
		_build_profile["signature_skill"] = sig
	var fx_hero := 0 if _active_hero < 0 else _active_hero
	_spawn_elixir_stage_fx(fx_hero, Color(str(nxt.get("accent_hex", "#66e2b4"))), "切派·" + str(nxt.get("name", "")))
	WuxiaUiSfx.play(_view, "page_turn", -4.0)
	_rebuild_skill_buttons()
	_refresh_command_ui()
	_update_tactical_grid_preview()
	hud_changed.emit()
	return str(nxt.get("short", ""))


func cycle_hero_martial_page() -> int:
	_practice_art_page = (_practice_art_page + 1) % PRACTICE_ART_PAGES.size()
	var page: Dictionary = PRACTICE_ART_PAGES[_practice_art_page] as Dictionary
	_apply_practice_art_page(_practice_art_page, true)
	var fx_hero := 0 if _active_hero < 0 else _active_hero
	_spawn_elixir_stage_fx(fx_hero, Color("#7ce8ff"), "换招·" + str(page.get("label", "")))
	WuxiaUiSfx.play(_view, "page_turn", -4.0)
	return _practice_art_page


func refill_practice_qi() -> void:
	_unit_qi[0] = 100
	if _active_hero >= 0:
		_unit_qi[_active_hero] = 100
		_unit_cd[_active_hero] = {}
	_unit_cd[0] = {}
	var fx_hero := 0 if _active_hero < 0 else _active_hero
	_spawn_elixir_stage_fx(fx_hero, Color("#ffe082"), "真气充盈·冷却归零")
	WuxiaUiSfx.play(_view, "style_awaken", -5.0)
	_rebuild_skill_buttons()
	_refresh_command_ui()
	hud_changed.emit()


func cycle_practice_tier() -> String:
	var order := ["beasts", "moxiaosheng", "xiaozhige"]
	var cur_i := order.find(_practice_tier_id)
	var nxt_id := str(order[(cur_i + 1) % order.size()])
	_practice_tier_id = nxt_id
	_practice_tier_label = "莫笑生·变脸" if nxt_id == "moxiaosheng" else ("萧止戈·重盾" if nxt_id == "xiaozhige" else "兔蛇轻练")
	WuxiaUiSfx.play(_view, "page_turn", -4.0)
	practice_tier_cycle_requested.emit(nxt_id)
	return nxt_id


## Music Square practice: one-tap duet showcase. Steps the partner beside Jiang, refills Qi,
## and fires the real combo skill at the best target in range (falls back to selecting it).
func demo_duet_combo() -> bool:
	if _battle == null or not _all_arts_practice or _turn_phase != "player_input" or _battle.units.size() < 2:
		return false
	var comp_u: Dictionary = _battle.units[1]
	if int(comp_u.get("team", 1)) != 0 or int(comp_u.get("hp", 0)) <= 0:
		return false
	var comp_id := str(comp_u.get("id", "tinglan")).trim_prefix("fellow_")
	var combo_def: Dictionary = Chapter1BuildSystem.COMBO_SKILLS.get(comp_id, {}) as Dictionary
	if combo_def.is_empty():
		return false
	var cur_combo: Dictionary = _build_profile.get("combo_skill", {}) as Dictionary
	if cur_combo.is_empty() or str(cur_combo.get("id", "")) != str(combo_def.get("id", "")):
		_build_profile["combo_skill"] = combo_def.duplicate(true)
	if _active_hero != 0 and 0 in _hero_queue:
		_hero_queue.erase(0)
		_hero_queue.push_front(_active_hero)
		_active_hero = 0
	if _active_hero != 0:
		return false
	_unit_qi[0] = 100
	_unit_cd[0] = {}
	if not _demo_place_partner_beside_hero():
		return false
	var sk := _find_skill(0, str(combo_def.get("id", "")))
	if sk.is_empty():
		return false
	_selected_skill_id = str(sk.get("id", ""))
	var pick := _demo_best_combo_target(sk)
	if (pick.get("hits", []) as Array).is_empty():
		# Nobody in range: step Jiang beside the nearest foe (practice-only shortcut), then re-pair.
		var ne := _nearest_enemy_index(0)
		if ne >= 0:
			var ecell: Vector2i = _battle.units[ne]["cell"]
			for d in 6:
				var nb := _step_hex(ecell, d)
				if _is_hex_open(nb):
					_battle.units[0]["cell"] = nb
					if is_instance_valid(_stage) and _stage.has_method("snap_actor_to_cell"):
						_stage.call("snap_actor_to_cell", 0, nb)
					break
			_demo_place_partner_beside_hero()
			sk = _find_skill(0, str(combo_def.get("id", "")))
			if not sk.is_empty():
				pick = _demo_best_combo_target(sk)
	_spawn_elixir_stage_fx(0, Color("#58d8c2") if comp_id == "chuxi" else (Color("#e8422e") if comp_id == "hongying" else Color("#ffe082")), "合击试演")
	var hits: Array[Vector2i] = []
	hits.assign(pick.get("hits", []) as Array)
	if sk.is_empty() or hits.is_empty():
		_recompute_reachable_hexes()
		_rebuild_skill_buttons()
		_refresh_command_ui()
		_update_tactical_grid_preview()
		hud_changed.emit()
		return false
	var aoe: Array[Vector2i] = []
	aoe.assign(pick.get("aoe", []) as Array)
	return _execute_hero_skill(sk, pick["cell"], aoe, hits)


func _demo_place_partner_beside_hero() -> bool:
	if _companion_adjacent_to_hero():
		return true
	var hero_cell: Vector2i = _battle.units[0]["cell"]
	for d in 6:
		var nb := _step_hex(hero_cell, d)
		if _is_hex_open(nb):
			_battle.units[1]["cell"] = nb
			if is_instance_valid(_stage) and _stage.has_method("snap_actor_to_cell"):
				_stage.call("snap_actor_to_cell", 1, nb)
			return true
	return false


func _demo_best_combo_target(sk: Dictionary) -> Dictionary:
	var hero_cell: Vector2i = _battle.units[0]["cell"]
	var best := {"cell": NO_CELL, "hits": [], "aoe": []}
	for i in _battle.units.size():
		var eu: Dictionary = _battle.units[i]
		if int(eu.get("team", 0)) != 1 or int(eu.get("hp", 0)) <= 0:
			continue
		var info := _compute_aoe_for_target(hero_cell, eu["cell"], sk)
		var hits: Array = info["hits"]
		if hits.size() > (best["hits"] as Array).size():
			best = {"cell": eu["cell"], "hits": hits, "aoe": info["aoe"]}
	return best


func toggle_active_heroine_weapon() -> bool:
	if _turn_phase != "player_input" or _active_hero < 0 or _battle == null or _active_hero >= _battle.units.size():
		return false
	var u: Dictionary = _battle.units[_active_hero]
	var uid := str(u.get("id", ""))
	if uid not in ["chuxi", "fellow_chuxi", "hongying", "fellow_hongying"]:
		return false
	var cid := "chuxi" if uid in ["chuxi", "fellow_chuxi"] else "hongying"
	var cur_w := str(u.get("weapon_variant", _build_profile.get(cid + "_weapon", "fan" if cid == "chuxi" else "spear")))
	var nxt_w := ("umbrella" if cur_w != "umbrella" else "fan") if cid == "chuxi" else ("blades" if cur_w != "blades" else "spear")
	u["weapon_variant"] = nxt_w
	_build_profile[cid + "_weapon"] = nxt_w
	_build_profile["heroine_weapon"] = nxt_w
	var flg_k := "heroine_chuxi_weapon_umbrella" if cid == "chuxi" else "heroine_hongying_weapon_blades"
	var flg_v := (nxt_w == "umbrella") if cid == "chuxi" else (nxt_w == "blades")
	Chapter1BuildSystem.get_sandbox_flags()[flg_k] = flg_v
	if is_instance_valid(_stage) and _stage.has_method("refresh_companion_weapon_stance"):
		_stage.call("refresh_companion_weapon_stance", _active_hero, nxt_w)
	var skills := _skills_for_hero(_active_hero)
	if not skills.is_empty():
		_selected_skill_id = str(skills[0]["id"])
	var banner_txt := ("碧荷油纸伞" if nxt_w == "umbrella" else "清风折扇") if cid == "chuxi" else ("纯双刀变式" if nxt_w == "blades" else "双刀×红缨枪")
	_spawn_elixir_stage_fx(_active_hero, Color("#58d8c2") if cid == "chuxi" else Color("#e8422e"), "换兵·" + banner_txt)
	WuxiaUiSfx.play(_view, "scroll_flip", -4.0)
	_rebuild_skill_buttons()
	_refresh_command_ui()
	_update_tactical_grid_preview()
	hud_changed.emit()
	return true


func _flip_active_hero_facing() -> void:
	if _turn_phase != "player_input" or _active_hero < 0:
		return
	var cur: Vector2 = _unit_facing.get(_active_hero, Vector2.RIGHT)
	var next_f := Vector2(-cur.x, -cur.y)
	if next_f.length_squared() < 0.01:
		next_f = Vector2.LEFT
	_unit_facing[_active_hero] = next_f
	_sync_standee_facing(_active_hero, next_f)
	_push_facings_to_grid()
	_refresh_command_ui()


func _sync_standee_facing(unit_idx: int, fvec: Vector2) -> void:
	if not is_instance_valid(_stage):
		return
	var st: Node = null
	var dir_n := _stage.get_node_or_null("Hd2dBattleDirector")
	if dir_n != null:
		var smap: Dictionary = dir_n.get("_standees")
		st = smap.get(unit_idx, null) as Node
	elif _stage.get("_standees") != null:
		var smap2: Dictionary = _stage.get("_standees")
		st = smap2.get(unit_idx, null) as Node
	if st != null and is_instance_valid(st) and st.has_method("set_facing_world"):
		var wdir := Vector3(fvec.x, 0.0, fvec.y) if fvec.length_squared() > 0.001 else Vector3.RIGHT
		st.call("set_facing_world", wdir)


func _on_stage_tile_pressed(cell: Vector2i) -> void:
	if not manual_mode or _turn_phase != "player_input" or _active_hero < 0:
		return
	if auto_pilot_enabled:
		set_auto_pilot(false)
	execute_cell_click(cell)


func execute_cell_click(cell: Vector2i) -> bool:
	if not manual_mode or _turn_phase != "player_input" or _active_hero < 0 or not _is_in_board(cell):
		return false

	# 1. Switch to another unacted hero if clicked
	var occ := int(_battle.call("unit_at", cell))
	if occ >= 0 and occ != _active_hero and occ in _hero_queue and not _hero_moved:
		_pending_confirm_cell = NO_CELL
		_hero_queue.erase(occ)
		_hero_queue.push_front(_active_hero)
		_active_hero = occ
		_recompute_reachable_hexes()
		_rebuild_skill_buttons()
		_refresh_command_ui()
		_update_tactical_grid_preview()
		return true

	# 2. Check if clicking a valid attack target / AoE cell with enemies, arena mechanism, or self-aura, OR reachable move cell
	var hero_cell: Vector2i = _battle.units[_active_hero]["cell"]
	var sk := _find_skill(_active_hero, _selected_skill_id)
	var aoe_info := _compute_aoe_for_target(hero_cell, cell, sk)
	var hits: Array[Vector2i] = aoe_info["hits"]
	var can_attack := not hits.is_empty() or (bool(aoe_info.get("self_cast", false)) and cell == hero_cell)
	var can_move := (not _hero_moved) and (cell in _reachable_hexes)
	var direct_approach := {"valid": false}
	if not can_attack and not can_move and not _hero_moved:
		direct_approach = _find_direct_target_approach(_active_hero, cell, sk)
	var can_direct := bool(direct_approach.get("valid", false))
	if can_attack or can_move or can_direct:
		if bool(SettingsStore.get_val("touch_confirm_tap", false)) and _pending_confirm_cell != cell:
			_pending_confirm_cell = cell
			_hovered_cell = cell
			_update_tactical_grid_preview()
			_refresh_command_ui()
			hud_changed.emit()
			return true
		_pending_confirm_cell = NO_CELL
		if can_attack:
			return _execute_hero_skill(sk, cell, aoe_info["aoe"], hits)
		if can_direct:
			return _execute_hero_move_then_skill(direct_approach["move_cell"] as Vector2i, sk, cell, direct_approach["aoe"] as Array[Vector2i], direct_approach["hits"] as Array[Vector2i])
		return _execute_hero_move(cell)
	_pending_confirm_cell = NO_CELL

	# 3. Touch-friendly tap-to-inspect: clicking an out-of-range unit or scenic terrain tile toggles tooltip
	if bool(SettingsStore.get_val("touch_inspect", true)):
		var is_enemy_tap := occ >= 0 and int(_battle.units[occ].get("team", 0)) == 1
		var t_spec_tap := _active_terrain_spec()
		var is_terr_tap := occ < 0 and not t_spec_tap.is_empty() and _is_on_terrain_cell(cell, t_spec_tap)
		if is_enemy_tap or is_terr_tap:
			_hovered_cell = NO_CELL if _hovered_cell == cell else cell
			_update_tactical_grid_preview()
			_refresh_command_ui()
			hud_changed.emit()
			return true

	return false


func _execute_hero_move_then_skill(dest_cell: Vector2i, sk: Dictionary, clicked_cell: Vector2i, aoe_cells: Array[Vector2i], hit_cells: Array[Vector2i]) -> bool:
	var before_units := _review_snapshot()
	var u: Dictionary = _battle.units[_active_hero]
	var from_cell: Vector2i = u["cell"]
	var fw := _cell_to_world(from_cell)
	var tw := _cell_to_world(dest_cell)
	u["cell"] = dest_cell
	_hero_moved = true
	if _first_battle_coach_step < 2:
		_first_battle_coach_step = 2
	_turn_snapshot_dirty = true
	if absf(tw.x - fw.x) > 0.05:
		_unit_facing[_active_hero] = Vector2.RIGHT if tw.x >= fw.x else Vector2.LEFT
	var events: Array[Dictionary] = [{
		"type": "move",
		"index": _active_hero,
		"from": from_cell,
		"to": dest_cell,
		"target": _nearest_enemy_index(_active_hero),
	}]
	if _battle.has_method("check_step_mechanism"):
		_battle.call("check_step_mechanism", _active_hero, dest_cell, events)
	if _active_hero == 0 and str(_build_profile.get("armor_id", "")) == "armor_shujin_cloud":
		_unit_qi[0] = mini(100, int(_unit_qi.get(0, 60)) + 6)
		_trigger_relic_fx(0, [], "#7ae6c4", "ring", "蜀锦云织袍", "云锦轻身 · 回气+6")
	_recompute_reachable_hexes()
	_turn_phase = "animating_player"
	_pending_after_anim = func() -> void:
		if _active_hero < 0 or _battle == null or not str(_battle.outcome).is_empty():
			_finish_manual_session_if_ended()
			return
		var refreshed := _compute_aoe_for_target(dest_cell, clicked_cell, sk)
		var eff_aoe: Array[Vector2i] = []
		var eff_hits: Array[Vector2i] = []
		eff_aoe.assign(refreshed["aoe"] if not (refreshed["hits"] as Array).is_empty() else aoe_cells)
		eff_hits.assign(refreshed["hits"] if not (refreshed["hits"] as Array).is_empty() else hit_cells)
		_execute_hero_skill(sk, clicked_cell, eff_aoe, eff_hits)
	_play_manual_events(events, before_units)
	return true


func _execute_hero_move(dest_cell: Vector2i) -> bool:
	var before_units := _review_snapshot()
	var u: Dictionary = _battle.units[_active_hero]
	var from_cell: Vector2i = u["cell"]
	_hero_move_origin = from_cell
	_hero_move_origin_facing = _unit_facing.get(_active_hero, Vector2.RIGHT)
	_hero_move_triggered_mech = false
	var fw := _cell_to_world(from_cell)
	var tw := _cell_to_world(dest_cell)
	u["cell"] = dest_cell
	_hero_moved = true
	if _first_battle_coach_step < 2:
		_first_battle_coach_step = 2
	_turn_snapshot_dirty = true
	if absf(tw.x - fw.x) > 0.05:
		_unit_facing[_active_hero] = Vector2.RIGHT if tw.x >= fw.x else Vector2.LEFT

	var events: Array[Dictionary] = [{
		"type": "move",
		"index": _active_hero,
		"from": from_cell,
		"to": dest_cell,
		"target": _nearest_enemy_index(_active_hero),
	}]
	# Check if stepping adjacent to an arena mechanism triggers resonance!
	if _battle.has_method("check_step_mechanism"):
		var ev_n0 := events.size()
		_battle.call("check_step_mechanism", _active_hero, dest_cell, events)
		_hero_move_triggered_mech = events.size() > ev_n0
	if _active_hero == 0 and str(_build_profile.get("armor_id", "")) == "armor_shujin_cloud":
		_unit_qi[0] = mini(100, int(_unit_qi.get(0, 60)) + 6)
		_trigger_relic_fx(0, [], "#7ae6c4", "ring", "蜀锦云织袍", "云锦轻身 · 回气+6")

	_recompute_reachable_hexes()
	_turn_phase = "animating_player"
	_pending_after_anim = func() -> void:
		if _wentian != null and not _wentian.outcome.is_empty():
			_finish_manual_session_if_ended()
			return
		_turn_phase = "player_input"
		_rebuild_skill_buttons()
		_refresh_command_ui()
		_update_tactical_grid_preview()
		if auto_pilot_enabled:
			_schedule_auto_pilot_step()
	_play_manual_events(events, before_units, true)
	return true


func _execute_hero_skill(sk: Dictionary, clicked_cell: Vector2i, aoe_cells: Array[Vector2i], hit_cells: Array[Vector2i]) -> bool:
	var before_units := _review_snapshot()
	_turn_snapshot_dirty = true
	_hero_move_origin = NO_CELL
	_hero_move_triggered_mech = false
	if _first_battle_coach_step < 3:
		_first_battle_coach_step = 3
	var u: Dictionary = _battle.units[_active_hero]
	var hero_cell: Vector2i = u["cell"]
	var _sk_bid := str(_battle.get("id")) if (_battle != null and _battle.get("id") != null) else ""
	Telemetry.record_turn_decision(_sk_bid, auto_pilot_enabled)
	if bool(sk.get("combo", false)):
		Telemetry.record_special_cast(_sk_bid, "duet")
		trigger_gamepad_rumble(0.45, 0.85, 0.26)
	var cost := int(sk.get("qi", 0))
	var qi_before := int(_unit_qi.get(_active_hero, 60))
	var next_qi := clampi(qi_before - cost, 0, 100)
	var paid_qi := qi_before - next_qi
	var shared_qi := 0
	if _active_hero == 0 and cost > 0 and not _first_cast_done_round:
		_first_cast_done_round = true
		var refund := int(_build_profile.get("first_cast_qi_refund", 0))
		if refund > 0:
			next_qi = mini(100, next_qi + refund)
	_unit_qi[_active_hero] = next_qi
	if bool(sk.get("qi_discounted", false)) or (_duet_qi_discount.has(_active_hero) and cost >= 0 and str(sk.get("id", "")) != "basic_slash" and not str(sk.get("id", "")).ends_with("_basic") and str(sk.get("shape", "")) != "guard_stance"):
		_duet_qi_discount.erase(_active_hero)
	var refund_after := int(sk.get("qi_refund_after", 0))
	if refund_after > 0:
		_unit_qi[_active_hero] = mini(100, int(_unit_qi[_active_hero]) + refund_after)
	var is_sig := bool(sk.get("style_sig", false))
	var sig_accent := str(_build_profile.get("style_accent_hex", "#66e2b4"))
	if is_sig and _active_hero == 0:
		var _sig_bid := str(_battle.get("id")) if (_battle != null and _battle.get("id") != null) else ""
		Telemetry.record_special_cast(_sig_bid, "style_sig")
		trigger_gamepad_rumble(0.40, 0.78, 0.24)
		_battle_stats["sig_casts"] = int(_battle_stats.get("sig_casts", 0)) + 1
		_battle_stats["style_triggers"] = int(_battle_stats.get("style_triggers", 0)) + 1
		_record_highlight("第%d合 · 施展绝学「%s」" % [_manual_round, str(sk.get("label", "")).replace("★", "")])
		var s_title := "%s · %s" % [str(_build_profile.get("style_name", "松风正剑")), str(sk.get("label", "")).replace("★", "")]
		dramatic_cutin.emit("style_sig", "jiang", s_title, str(sk.get("desc", "")), str(_build_profile.get("style_seal_text", "剑路")))
		_play_stage_audio("cutin_gong", 0.8)
		_try_play_battle_voice("bark_jiang_sig", "jiang", true)
		if is_instance_valid(_stage) and _stage.has_method("play_dramatic_cutin_fx"):
			_stage.call("play_dramatic_cutin_fx", _active_hero, "style_sig", sig_accent)
	else:
		var sk_id_u := str(sk.get("id", ""))
		var uid_u := str(u.get("id", ""))
		if ULTIMATE_CUTIN_SPECS.has(sk_id_u) or (int(sk.get("qi", 0)) >= 40 and (uid_u in ["chuxi", "hongying"] or uid_u.begins_with("ally_"))) or (sk_id_u in ["wentian_sever", "guiyuan_array", "jinglei_thunder"] and _active_hero == 0):
			var uspec: Dictionary = ULTIMATE_CUTIN_SPECS.get(sk_id_u, {}) as Dictionary
			var u_title := str(uspec.get("title", "%s · %s" % [str(u.get("name", "")), str(sk.get("label", "")).replace("★", "")]))
			var u_sub := str(uspec.get("sub", str(sk.get("desc", ""))))
			var u_seal := str(uspec.get("seal", "绝剑" if _active_hero == 0 else "绝学"))
			var u_acc := str(uspec.get("accent", sig_accent if _active_hero == 0 else "#f0be5e"))
			var u_aud := str(uspec.get("audio", "cutin_gong"))
			var u_vol := float(uspec.get("vol_db", 0.9))
			var u_fx_mode := str(uspec.get("fx_mode", "style_sig"))
			var u_hs := float(uspec.get("hitstop", 0.065))
			_record_highlight("第%d合 · 施展绝学「%s」" % [_manual_round, str(sk.get("label", "")).replace("★", "")])
			dramatic_cutin.emit("ultimate_art", uid_u, u_title, u_sub, u_seal)
			_play_stage_audio(u_aud, u_vol)
			match sk_id_u:
				"chuxi_umb_yanyu":
					_try_play_battle_voice("bark_chuxi_yanyu", "chuxi", true)
				"chuxi_fan_gushan":
					_try_play_battle_voice("bark_chuxi_gushan", "chuxi", true)
				"hongying_spear_chihuang":
					_try_play_battle_voice("bark_hongying_chihuang", "hongying", true)
				"hongying_blades_liuhuo":
					_try_play_battle_voice("bark_hongying_liuhuo", "hongying", true)
				"xiao_ally_seal", "xiao_seal_array":
					_try_play_battle_voice("bark_xiaozhige_seal", "xiaozhige", true)
				"mo_ally_phantom", "mo_qingcheng_phantom":
					_try_play_battle_voice("bark_moxiaosheng_phantom", "moxiaosheng", true)
				"wentian_sever", "guiyuan_array", "jinglei_thunder":
					_try_play_battle_voice("bark_jiang_ult", "jiang", true)
			if is_instance_valid(_stage) and _stage.has_method("play_dramatic_cutin_fx"):
				_stage.call("play_dramatic_cutin_fx", _active_hero, u_fx_mode, u_acc, u_hs)
		elif sk_id_u != "basic_slash" and int(sk.get("qi", 0)) >= 15:
			match uid_u:
				"jiang", "hero":
					_try_play_battle_voice("bark_jiang_sig", uid_u, false)
				"tinglan", "fellow_tinglan":
					_try_play_battle_voice("bark_tinglan_skill", uid_u, false)
				"xiaotang", "fellow_xiaotang":
					_try_play_battle_voice("bark_xiaotang_skill", uid_u, false)
				"yunzhou", "fellow_yunzhou":
					_try_play_battle_voice("bark_yunzhou_skill", uid_u, false)
				"chuxi", "fellow_chuxi":
					_try_play_battle_voice("bark_chuxi_gushan", uid_u, false)
				"hongying", "fellow_hongying":
					_try_play_battle_voice("bark_hongying_liuhuo", uid_u, false)
	var cd_val := int(sk.get("cd", 0))
	if cd_val > 0:
		var tower_combo_heal := int(_build_profile.get("tower_combo_heal", 0))
		if bool(sk.get("combo", false)) and tower_combo_heal > 0:
			cd_val = maxi(0, cd_val - 1)
		if cd_val > 0:
			var cds: Dictionary = _unit_cd.get(_active_hero, {})
			cds[str(sk["id"])] = cd_val + 1
			_unit_cd[_active_hero] = cds

	var events: Array[Dictionary] = []
	var shape := str(sk.get("shape", "single"))
	if shape == "guard_stance":
		_ward_turns[_active_hero] = 2
		_guard_stance[_active_hero] = str(sk.get("guard_kind", "fan_screen"))
		add_status(_active_hero, "ward", 2)
		var uid_g := str(u.get("id", ""))
		var g_col := Color("#58d8c2") if uid_g in ["chuxi", "fellow_chuxi"] else Color("#e8422e")
		_spawn_elixir_stage_fx(_active_hero, g_col, str(sk.get("label", "格挡态")))
		if is_instance_valid(_stage):
			var st_map: Variant = _stage.get("_standees")
			if st_map is Dictionary and (st_map as Dictionary).has(_active_hero):
				var st_g: Node = (st_map as Dictionary)[_active_hero] as Node
				if is_instance_valid(st_g) and st_g.has_method("set_pose_explicit"):
					st_g.call("set_pose_explicit", "guard_brace")
		skill_cast.emit(str(u.get("name", "侠客")), str(sk.get("label", "格挡姿态")), true)
		combat_mood_triggered.emit(uid_g, str(u.get("name", "侠客")), true, "fierce", "横兵凝防", 1.35)
		WuxiaUiSfx.play(_view, "parry_clang", -5.0)
		_surge_active = false
		_activate_next_hero()
		return true

	var ally_qi_amt := int(sk.get("ally_qi", 0))
	if ally_qi_amt > 0:
		var aqi_rng := maxi(1, int(sk.get("range", 2)))
		for ai_q: int in _battle.units.size():
			var au_q: Dictionary = _battle.units[ai_q]
			if int(au_q.get("team", 1)) == 0 and int(au_q.get("hp", 0)) > 0 and not bool(au_q.get("cargo", false)):
				if int(_battle.call("distance", hero_cell, au_q["cell"])) <= aqi_rng:
					_unit_qi[ai_q] = mini(100, int(_unit_qi.get(ai_q, 60)) + ally_qi_amt)
		_spawn_elixir_stage_fx(_active_hero, Color("#58d8c2"), "风阵回气+%d" % ally_qi_amt)

	if shape == "blink_flank" and not hit_cells.is_empty():
		var blink_dest := _best_blink_flank_cell(hero_cell, hit_cells[0])
		if blink_dest != NO_CELL and blink_dest != hero_cell:
			u["cell"] = blink_dest
			events.append({
				"type": "move",
				"index": _active_hero,
				"from": hero_cell,
				"to": blink_dest,
				"lunge_dash": true,
				"target": int(_battle.call("unit_at", hit_cells[0])),
			})
			hero_cell = blink_dest

	var hw := _cell_to_world(hero_cell)
	var cw := _cell_to_world(clicked_cell)
	if absf(cw.x - hw.x) > 0.05:
		_unit_facing[_active_hero] = Vector2.RIGHT if cw.x >= hw.x else Vector2.LEFT

	var heal_amt := int(sk.get("heal", 0))
	if heal_amt > 0:
		if bool(sk.get("ward", false)):
			for ai in _battle.units.size():
				var au: Dictionary = _battle.units[ai]
				if int(au.get("team", 1)) == 0 and int(au.get("hp", 0)) > 0 and not bool(au.get("cargo", false)):
					au["hp"] = mini(int(au.get("max_hp", 12)), int(au.get("hp", 1)) + heal_amt)
					_ward_turns[ai] = 2
			_spawn_elixir_stage_fx(_active_hero, Color("#8ef5d8"), "太虚护体")
		else:
			u["hp"] = mini(int(u.get("max_hp", 12)), int(u.get("hp", 1)) + heal_amt)

	# Trigger arena mechanisms struck inside AoE (e.g. Wentian Sword-Monoliths!)
	if _battle.has_method("trigger_arena_mechanism"):
		for hc: Vector2i in hit_cells:
			if int(_battle.call("unit_at", hc)) < 0:
				_battle.call("trigger_arena_mechanism", hc, _active_hero, events)

	var build_mult := _skill_build_multiplier(_active_hero, sk)
	var t_spec_atk := _active_terrain_spec()
	var on_terrain_atk := not t_spec_atk.is_empty() and _is_on_terrain_cell(hero_cell, t_spec_atk)
	var terrain_mult := 1.0
	if _drum_buff_round:
		terrain_mult += float(t_spec_atk.get("team_drum_atk_pct", 0.0))
	if on_terrain_atk:
		terrain_mult += float(t_spec_atk.get("atk_bonus_pct", 0.0))
		_battle_stats["terrain_procs"] = int(_battle_stats.get("terrain_procs", 0)) + 1
		_record_highlight("第%d合 · 占「%s」地利出招" % [_manual_round, str(t_spec_atk.get("title", "灵格"))])
	var extra_shatter := (int(_build_profile.get("extra_shield_shatter", 0)) if (_active_hero == 0 and bool(sk.get("breaks", false))) else 0) + (int(t_spec_atk.get("extra_shatter", 0)) if on_terrain_atk else 0)
	_surge_active = false
	var hit_unit_indices: Array[int] = []
	var any_heavy := bool(sk.get("combo", false)) or bool(sk.get("shatter_shield", false))
	if bool(sk.get("combo", false)) and _battle.units.size() > 1:
		_battle_stats["combo_casts"] = int(_battle_stats.get("combo_casts", 0)) + 1
		var ally_name := str(_battle.units[1].get("short_name", _battle.units[1].get("name", "同门")))
		_record_highlight("第%d合 · 携手%s施展合击「%s」" % [_manual_round, ally_name, str(sk.get("label", "双侠合击"))])
		if _year_bond_tier >= 2:
			_record_highlight("同门四季情义共鸣 · 合击威势再增")
		var cid_combo := str(_battle.units[1].get("id", "tinglan"))
		var is_awk_combo := bool(sk.get("awakened", false))
		var combo_style := ""
		if cid_combo in ["chuxi", "fellow_chuxi"]:
			combo_style = "lotus_duet"
		elif cid_combo in ["hongying", "fellow_hongying"]:
			combo_style = "phoenix_duet"
		if not combo_style.is_empty():
			var hero_key := "chuxi" if combo_style == "lotus_duet" else "hongying"
			if _all_arts_practice or bool(_build_profile.get("heroine_%s_4_done" % hero_key, false)):
				is_awk_combo = true
		var burst_cell: Vector2i = hit_cells[0] if not hit_cells.is_empty() else hero_cell
		combo_cast.emit(cid_combo, str(sk.get("label", "双侠合击")), str(sk.get("desc", "")))
		WuxiaUiSfx.play(_view, "combo_gong", -3.0)
		_play_stage_audio("combo_chime", 0.5)
		if "chuxi" in str(sk.get("id", "")) or "hongying" in str(sk.get("id", "")):
			_play_stage_audio("heroine_combo_duet", 0.4)
		if is_instance_valid(_stage) and _stage.has_method("play_combo_cinematic_fx"):
			var duet_col := Color("#58d8c2") if combo_style == "lotus_duet" else (Color("#e8422e") if combo_style == "phoenix_duet" else (Color("#ffe27a") if is_awk_combo else Color("#b892ff")))
			_stage.call("play_combo_cinematic_fx", _active_hero, 1, _cell_to_world(burst_cell), duet_col, is_awk_combo, combo_style)
		if is_awk_combo:
			_play_stage_audio("cutin_gong", 0.5)
			if is_instance_valid(_stage) and _stage.has_method("play_shield_shatter_burst"):
				_stage.call("play_shield_shatter_burst", _cell_to_world(burst_cell), Color("#ffe27a"))
			var hud_w := _view.find_child("WuxiaBattleHud", true, false)
			if hud_w != null and hud_w.has_method("flash_impact"):
				hud_w.call("flash_impact", Color(0.95, 0.78, 0.30, 0.36))
		var combo_heal_t := int(_build_profile.get("tower_combo_heal", 0))
		if combo_heal_t > 0:
			for ai_c in _battle.units.size():
				var au_c: Dictionary = _battle.units[ai_c]
				if int(au_c.get("team", 1)) == 0 and int(au_c.get("hp", 0)) > 0 and not bool(au_c.get("cargo", false)):
					au_c["hp"] = mini(int(au_c.get("max_hp", 12)), int(au_c.get("hp", 1)) + combo_heal_t)
		_spawn_elixir_stage_fx(_active_hero, Color("#e8a8ff"), str(sk.get("label", "合击")))
	else:
		skill_cast.emit(str(u.get("name", "侠客")), str(sk.get("label", "剑招")), true)
		var uid_atk := str(u.get("id", "jiang"))
		if int(sk.get("heal", 0)) > 0:
			combat_mood_triggered.emit(uid_atk, str(u.get("name", "侠客")), true, "smile", "妙手回春", 1.45)
		else:
			combat_mood_triggered.emit(uid_atk, str(u.get("name", "侠客")), true, "fierce", "绝招破阵" if is_sig else "凝锋出招", 1.25)
		if str(sk.get("id", "")).begins_with("xiaotang_"):
			_spawn_elixir_stage_fx(_active_hero, Color("#52d49c"), str(sk.get("label", "")))
		elif str(sk.get("id", "")).begins_with("yunzhou_"):
			_spawn_elixir_stage_fx(_active_hero, Color("#6ea8f0"), str(sk.get("label", "")))
		elif str(sk.get("id", "")).begins_with("chuxi_"):
			_spawn_elixir_stage_fx(_active_hero, Color("#58d8c2"), str(sk.get("label", "")))
			_play_stage_audio("lotus_flute_slash", 0.2)
		elif str(sk.get("id", "")).begins_with("hongying_"):
			_spawn_elixir_stage_fx(_active_hero, Color("#e8422e"), str(sk.get("label", "")))
			_play_stage_audio("crimson_flame_burst", 0.0)
		elif str(sk.get("id", "")).begins_with("tinglan_"):
			_play_stage_audio("frost_chime", -0.5)
		elif str(sk.get("id", "")) == "blade_wave":
			_spawn_elixir_stage_fx(_active_hero, Color("#e85c4a"), "断水斩浪刀")
			_play_stage_audio("blade_slash", 0.2)
		elif str(sk.get("id", "")) == "palm_soft":
			_spawn_elixir_stage_fx(_active_hero, Color("#92e8c0"), "青城云掌")
		elif str(sk.get("id", "")) == "fan_ink":
			_spawn_elixir_stage_fx(_active_hero, Color("#7c9ce8"), "墨竹点穴扇")
		elif bool(sk.get("style_sig", false)):
			_spawn_elixir_stage_fx(_active_hero, Color(str(_build_profile.get("style_accent_hex", "#66e2b4"))), str(sk.get("label", "")))

	var defeated_any := false
	var any_broke_charge := false
	var any_backstab := false
	var total_dmg_dealt := 0
	var cangya_heavy_fired := false
	var tingyu_followup_fired := false
	var sword_id_now := str(_build_profile.get("sword_id", ""))
	var charm_id_now := str(_build_profile.get("charm_id", ""))
	var wentian_relic_fired := false
	var xihu_plum_fired := false
	var star_followup_candidate := {}
	var surviving_hits: Array[Dictionary] = []
	var aegis_partner_i := _find_aegis_partner(_active_hero, hero_cell) if not bool(sk.get("combo", false)) else -1
	var aegis_atk_bonus_applied := false

	for hc2: Vector2i in hit_cells:
		var tid := int(_battle.call("unit_at", hc2))
		if tid < 0:
			continue
		hit_unit_indices.append(tid)
		var target_u: Dictionary = _battle.units[tid]
		var target_uid := str(target_u.get("id", ""))
		var pinfo := _positioning_info(hero_cell, tid)
		var pos_mult := maxf(1.20, float(pinfo["mult"])) if shape == "blink_flank" else float(pinfo["mult"])
		if target_uid == "boss_moxiaosheng" and int(target_u.get("mo_mask_phase", 0)) == 2 and not bool(sk.get("combo", false)):
			pos_mult = minf(pos_mult, 1.0)
		var f_bonus := float(sk.get("flank_bonus", 0.0))
		if f_bonus > 0.0 and pos_mult >= 1.15:
			pos_mult += f_bonus
		var t_local_mult := terrain_mult
		if on_terrain_atk and pos_mult >= 1.15:
			t_local_mult += float(t_spec_atk.get("flank_bonus_pct", 0.0))
		if aegis_partner_i >= 0:
			t_local_mult *= 1.15
		var t_flat := int(t_spec_atk.get("flat_atk_bonus", 0)) if on_terrain_atk else 0
		var dmg := maxi(1, roundi(float(u.get("power", 4)) * build_mult * pos_mult * t_local_mult) + t_flat)
		var status_tags: Array[String] = []
		if aegis_partner_i >= 0:
			status_tags.append("并肩")
			if not _aegis_atk_used_round.has(_active_hero) and not aegis_atk_bonus_applied:
				aegis_atk_bonus_applied = true
				_aegis_atk_used_round[_active_hero] = true
				var before_bonus := int(_unit_qi.get(_active_hero, 0))
				_unit_qi[_active_hero] = mini(100, before_bonus + 8)
				shared_qi = int(_unit_qi[_active_hero]) - before_bonus
				_battle_stats["pos_duets"] = int(_battle_stats.get("pos_duets", 0)) + 1
				_spawn_elixir_stage_fx(_active_hero, Color("#7ef2d4"), "并肩剑势+%d气" % shared_qi if shared_qi > 0 else "并肩剑势")
		if has_status(_active_hero, "disarm"):
			dmg = maxi(1, dmg - 2)
			status_tags.append("卸兵-2")
			_consume_status(_active_hero, "disarm")
		if target_uid == "boss_moxiaosheng":
			var cur_mp := clampi(int(target_u.get("mo_mask_phase", 0)), 0, 3)
			if cur_mp == 2 and not bool(sk.get("combo", false)):
				status_tags.append("墨面免背")
			if (bool(sk.get("combo", false)) or bool(sk.get("breaks", false))) and cur_mp != 3:
				target_u["mo_mask_phase"] = 3
				target_u["mo_stun_turns"] = 1
				add_status(tid, "flaw", 1)
				dmg = maxi(1, roundi(float(dmg) * 1.35))
				status_tags.append("破面眩晕")
				any_broke_charge = true
				_battle_stats["charge_breaks"] = int(_battle_stats.get("charge_breaks", 0)) + 1
				dramatic_cutin.emit("boss_awaken", "boss_moxiaosheng", "莫笑生 · 破相露真", "「白瓷笑面碎裂！卸下画皮，停手一回合受创加深！」", "破相")
				_emit_battle_banter("mo_cracked_chuxi")
				_play_stage_audio("mask_shatter_chime", 0.6)
				combat_mood_triggered.emit("boss_moxiaosheng", "莫笑生", false, "worried", "破相露真", 2.25)
				combat_mood_triggered.emit(str(u.get("id", "jiang")), str(u.get("name", "侠客")), true, "fierce", "破相绝击", 1.95)
				if is_instance_valid(_stage) and _stage.has_method("play_mask_shatter_fx"):
					_stage.call("play_mask_shatter_fx", tid)
				_sync_stage_mask_phases()
				hud_changed.emit()
			elif cur_mp == 0 and pos_mult < 1.15 and not bool(sk.get("breaks", false)):
				dmg = maxi(1, dmg - 2)
				status_tags.append("白面滑闪")
			elif cur_mp == 3:
				dmg = maxi(1, roundi(float(dmg) * 1.35))
				status_tags.append("破相重创")
		if bool(sk.get("combo", false)) and _year_bond_tier >= 2:
			dmg += 1
			status_tags.append("四季情义")
		var sid_hit := str(sk.get("id", ""))
		if _active_hero == 0 and sword_id_now == "sword_wentian_old" and (is_sig or sid_hit in ["guiyuan_array", "jinglei_thunder", "wentian_sever"]):
			dmg += 4
			if int(target_u.get("sword_shield", 0)) > 0:
				target_u["sword_shield"] = maxi(0, int(target_u.get("sword_shield", 0)) - 1)
			wentian_relic_fired = true
			status_tags.append("问天剑鸣")
		if on_terrain_atk and bool(t_spec_atk.get("inflict_flaw", false)):
			add_status(tid, "flaw", 1)
			status_tags.append("剑意破绽")
		if has_status(tid, "flaw"):
			dmg = maxi(1, roundi(float(dmg) * 1.25))
			_consume_status(tid, "flaw")
			status_tags.append("攻破绽")
		if extra_shatter > 0 and int(target_u.get("sword_shield", 0)) == 0:
			dmg += 3 # 渡口沉铁剑破防追加伤
		var heavy_style := _active_hero == 0 and bool(_build_profile.get("style_heavy_flaw", false))
		var shield_before := int(target_u.get("sword_shield", 0))
		if bool(sk.get("shatter_shield", false)) and target_u.has("sword_shield"):
			target_u["sword_shield"] = 0
		elif extra_shatter > 0 and int(target_u.get("sword_shield", 0)) > 0:
			target_u["sword_shield"] = maxi(0, int(target_u["sword_shield"]) - extra_shatter)
			dmg = maxi(1, dmg - int(target_u.get("sword_shield", 0)))
		elif heavy_style and int(target_u.get("sword_shield", 0)) > 0:
			target_u["sword_shield"] = maxi(0, int(target_u["sword_shield"]) - 1)
			dmg = maxi(1, dmg - int(target_u.get("sword_shield", 0)))
		elif bool(sk.get("pierce_def", false)) and int(target_u.get("sword_shield", 0)) > 0:
			dmg = maxi(1, dmg - int(target_u.get("sword_shield", 0)) / 2)
			status_tags.append("破甲")
		elif int(target_u.get("sword_shield", 0)) > 0:
			dmg = maxi(1, dmg - int(target_u.get("sword_shield", 0)))

		var tower_break_b := int(_build_profile.get("tower_break_bonus", 0))
		if tower_break_b > 0 and (shield_before > 0 or bool(target_u.get("charging", false)) or _enemy_locked_intents.has(tid) or int(_ward_turns.get(tid, 0)) > 0):
			dmg += tower_break_b
			add_status(tid, "flaw", 1)
			status_tags.append("破罡")

		var broke_charge := false
		if (bool(sk.get("breaks", false)) or pos_mult >= 1.30) and (bool(target_u.get("charging", false)) or _enemy_locked_intents.has(tid)):
			target_u["charging"] = false
			_enemy_locked_intents.erase(tid)
			target_u["interrupted_beat"] = _battle.tick + 1
			dmg += 3
			broke_charge = true
			any_broke_charge = true
			_battle_stats["charge_breaks"] = int(_battle_stats.get("charge_breaks", 0)) + 1
			any_heavy = true
			if _battle.has_signal("unit_charge_broken"):
				_battle.emit_signal("unit_charge_broken", tid)
			if is_instance_valid(_stage) and _stage.has_method("on_unit_charge_broken"):
				_stage.call("on_unit_charge_broken", tid)
		elif pos_mult >= 1.30:
			any_backstab = true
			any_heavy = true

		var tower_counter_b := int(_build_profile.get("tower_counter_bonus", 0))
		if tower_counter_b > 0 and (broke_charge or pos_mult >= 1.15):
			dmg += tower_counter_b
			_unit_qi[_active_hero] = mini(100, int(_unit_qi.get(_active_hero, 0)) + 10)
			status_tags.append("借力")

		var shield_broken_now := (shield_before > 0 and int(target_u.get("sword_shield", 0)) == 0)
		if broke_charge or shield_broken_now:
			var b_kind := "both" if (broke_charge and shield_broken_now) else ("break" if broke_charge else "shatter")
			_play_stage_audio("shield_break", 1.5)
			_play_stage_audio("break_slowmo_boom", 1.2)
			if is_instance_valid(_stage) and _stage.has_method("play_break_slowmo_fx"):
				_stage.call("play_break_slowmo_fx", _active_hero, tid, _cell_to_world(hc2), b_kind)
			elif is_instance_valid(_stage) and _stage.has_method("play_shield_shatter_burst"):
				_stage.call("play_shield_shatter_burst", _cell_to_world(hc2))
			var b_detail := "破罡断招 · 慢镜重创" if b_kind == "both" else ("蓄势打断 · 防势大开" if b_kind == "break" else "护体剑罡震碎")
			break_impact.emit(b_kind, str(target_u.get("name", "敌手")), b_detail)

		if dmg > 2:
			var e_guard_i := _find_enemy_iron_guard(tid)
			if e_guard_i >= 0:
				_enemy_guard_used_round = true
				dmg = maxi(1, dmg - 2)
				var gu_d: Dictionary = _battle.units[e_guard_i]
				if int(gu_d.get("sword_shield", 0)) > 0:
					gu_d["sword_shield"] = maxi(0, int(gu_d["sword_shield"]) - 1)
				status_tags.append("铁卫护主-2")
				_spawn_elixir_stage_fx(e_guard_i, Color("#d9b15f"), "铁卫护主")
		var actual := mini(_damage_capacity(target_u), dmg)
		if _wentian != null and tid == _wentian.sanctum_boss and actual < dmg and _wentian.sanctum_protected():
			status_tags.append("剑罡护至半血")
		total_dmg_dealt += actual
		target_u["hp"] = int(target_u["hp"]) - actual
		var t_splash := int(t_spec_atk.get("splash_adj_dmg", 0)) if on_terrain_atk else 0
		if t_splash > 0 and actual > 0:
			var splashed_any := false
			for sp_i in _battle.units.size():
				if sp_i == tid:
					continue
				var sp_u: Dictionary = _battle.units[sp_i]
				if int(sp_u.get("team", 0)) == 1 and int(sp_u.get("hp", 0)) > 0 and not bool(sp_u.get("cargo", false)) and not bool(sp_u.get("gate", false)):
					var sp_cell: Vector2i = sp_u.get("cell", NO_CELL)
					if abs(sp_cell.x - hc2.x) + abs(sp_cell.y - hc2.y) <= 1:
						var sp_act := mini(_damage_capacity(sp_u), t_splash)
						sp_u["hp"] = int(sp_u["hp"]) - sp_act
						total_dmg_dealt += sp_act
						splashed_any = true
			if splashed_any:
				status_tags.append("地利溅射%d" % t_splash)
				_spawn_elixir_stage_fx(tid, Color(str(t_spec_atk.get("color", "#ff9e72"))), "地利溅射")
		if actual > 0 or broke_charge or shield_broken_now:
			combat_mood_triggered.emit(target_uid, str(target_u.get("name", "敌手")), false, "worried", "破势受创" if (broke_charge or shield_broken_now) else "受击", 2.15 if (broke_charge or shield_broken_now) else 1.55)
		if broke_charge or shield_broken_now:
			combat_mood_triggered.emit(str(u.get("id", "jiang")), str(u.get("name", "侠客")), true, "fierce", "破罡断招", 1.95)
		if pos_mult >= 1.15 and _active_hero == 0:
			_battle_stats["flank_hits"] = int(_battle_stats.get("flank_hits", 0)) + 1
			if pos_mult >= 1.30:
				_record_highlight("第%d合 · 绕背重创「%s」%d 伤" % [_manual_round, str(target_u.get("short_name", target_u.get("name", "敌手"))), actual])
		if broke_charge or shield_broken_now:
			_record_highlight("第%d合 · 破招碎盾断「%s」" % [_manual_round, str(target_u.get("short_name", target_u.get("name", "敌手")))])
		if broke_charge and tid == _enemy_banner_idx:
			_check_enemy_banner_shatter(tid, "断招破阵")
		if int(target_u["hp"]) <= 0:
			defeated_any = true
			_battle.defeats.append(str(target_u.get("name", "敌手")))
			_record_highlight("第%d合 · 击破「%s」" % [_manual_round, str(target_u.get("short_name", target_u.get("name", "敌手")))])
			if tid == _enemy_banner_idx:
				_check_enemy_banner_shatter(tid, "击破阵眼")
			if not _dual_villain_cross_cutin_used and target_uid in ["boss_moxiaosheng", "boss_xiaozhige"]:
				var partner_id := "boss_xiaozhige" if target_uid == "boss_moxiaosheng" else "boss_moxiaosheng"
				for p_u: Variant in _battle.units:
					if p_u is Dictionary and str((p_u as Dictionary).get("id", "")) == partner_id and int((p_u as Dictionary).get("hp", 0)) > 0:
						_dual_villain_cross_cutin_used = true
						if partner_id == "boss_xiaozhige":
							(p_u as Dictionary)["sword_shield"] = maxi(int((p_u as Dictionary).get("sword_shield", 0)), 2)
							dramatic_cutin.emit("boss_awaken", "boss_xiaozhige", "萧止戈 · 独扛天衡", "「戏子既下台，便由我一人守尽这最后一阵！」", "归寂")
						else:
							dramatic_cutin.emit("boss_awaken", "boss_moxiaosheng", "莫笑生 · 残台独戏", "「连玄铁重剑都折了？好戏恰恰才刚唱到压轴！」", "幻相")
						_play_stage_audio("dual_boss_horn", 0.5)
						break
		else:
			if _damage_capacity(target_u) > 0:
				surviving_hits.append({"tid": tid, "cell": hc2, "base_dmg": dmg})
			if _damage_capacity(target_u) > 0 and star_followup_candidate.is_empty() and pos_mult >= 1.15:
				star_followup_candidate = {"tid": tid, "cell": hc2, "base_dmg": dmg}
			if int(target_u.get("max_hp", 1)) >= 24 and int(target_u.get("hp")) * 2 <= int(target_u.get("max_hp", 1)) and not _boss_half_barked.has(tid) and not bool(target_u.get("gate", false)):
				_emit_awakening_cutin(tid)
			if pos_mult >= 1.15:
				add_status(tid, "flaw", 1)
				status_tags.append("破绽")
			if bool(sk.get("breaks", false)):
				add_status(tid, "inner", 2)
				status_tags.append("内伤")
			if heavy_style:
				cangya_heavy_fired = true
				add_status(tid, "flaw", 1)
				_battle_stats["style_triggers"] = int(_battle_stats.get("style_triggers", 0)) + 1
				if "破甲" not in status_tags:
					status_tags.append("破甲")
			if _active_hero == 0 and sword_id_now == "sword_xihu_plum" and shape in ["line2", "arc3"]:
				add_status(tid, "blind", 1)
				xihu_plum_fired = true
				if "失明" not in status_tags:
					status_tags.append("失明")
			var sid_now := str(sk.get("id", ""))
			if sid_now == "xiaotang_mist_blossom":
				add_status(tid, "poison", 2)
				status_tags.append("麻痹")
			elif sid_now == "yunzhou_ink_array":
				add_status(tid, "blind", 1)
				status_tags.append("失明")
			var comp_rel: Dictionary = _build_profile.get("companion_relic", {}) as Dictionary
			if _active_hero == 1 and not comp_rel.is_empty():
				if sid_now in ["tinglan_pierce", "tinglan_seal"]:
					add_status(tid, "flaw", 1)
					if "破绽" not in status_tags:
						status_tags.append("破绽")
				elif sid_now in ["yunzhou_brush_pierce", "yunzhou_ink_array"] and int(target_u.get("sword_shield", 0)) > 0:
					target_u["sword_shield"] = maxi(0, int(target_u.get("sword_shield", 0)) - 1)
					status_tags.append("玄笔碎盾")
			var inflict: Dictionary = sk.get("inflict", {}) as Dictionary
			for inf_k: Variant in inflict.keys():
				add_status(tid, str(inf_k), int(inflict[inf_k]))
				var inf_lbl := str(STATUS_LABELS.get(str(inf_k), ""))
				if not inf_lbl.is_empty() and inf_lbl not in status_tags:
					status_tags.append(inf_lbl)
			if target_uid == "boss_moxiaosheng" and int(target_u.get("mo_mask_phase", 0)) == 2 and not bool(sk.get("combo", false)) and int(u.get("hp", 0)) > 1:
				var mo_ctr := mini(2, int(u["hp"]) - 1)
				if mo_ctr > 0:
					u["hp"] = int(u["hp"]) - mo_ctr
					status_tags.append("泣血反击-%d" % mo_ctr)
					_spawn_elixir_stage_fx(_active_hero, Color("#d83b2d"), "泣血反击-%d" % mo_ctr)
			elif target_uid == "boss_moxiaosheng" and int(target_u.get("mo_mask_phase", 0)) == 0 and not bool(sk.get("combo", false)) and not bool(sk.get("breaks", false)):
				if _try_mo_puppet_shift(tid, hero_cell):
					status_tags.append("傀儡移步")
					_spawn_elixir_stage_fx(tid, Color("#e8e4dc"), "白面·傀儡移步")
			elif target_uid == "boss_xiaozhige" and shield_before > 0 and int(target_u.get("sword_shield", 0)) > 0 and pos_mult < 1.15 and int(u.get("hp", 0)) > 1:
				u["hp"] = int(u["hp"]) - 1
				status_tags.append("玄铁反震-1")
				_spawn_elixir_stage_fx(_active_hero, Color("#c99c4a"), "玄铁反震-1")

		var ev := {
			"type": "hit",
			"index": _active_hero,
			"target": tid,
			"damage": actual,
			"from": hero_cell,
			"to": hc2,
			"backstab": pos_mult >= 1.30,
			"form": str(sk.get("label", sk.get("form", "剑招"))),
			"form_label": str(sk.get("label", "剑招")) + ("·破招!" if broke_charge else ("·背袭!" if pos_mult >= 1.30 else "")) + (("·" + "/".join(status_tags)) if not status_tags.is_empty() else ""),
			"aoe_cells": aoe_cells.duplicate(),
		}
		if broke_charge:
			_wentian_break_event(ev)
		if aegis_partner_i >= 0:
			ev["lesson"] = "together"
			ev["partner_index"] = aegis_partner_i
		var st_eff := str(sk.get("stage_effect", ""))
		if not st_eff.is_empty():
			ev["effect"] = st_eff
		var secondary_crash_events: Array[Dictionary] = []
		if (shape == "single_push" or int(sk.get("push", 0)) > 0) and int(target_u["hp"]) > 0:
			var kb_res := _preview_knockback_outcome(hero_cell, tid, maxi(1, int(sk.get("push", 1))))
			var moved_steps := int(kb_res.get("steps", 0))
			var cur_push: Vector2i = kb_res.get("landing", hc2)
			var blocked_cell: Vector2i = kb_res.get("blocked_cell", NO_CELL)
			var crash_kind := str(kb_res.get("crash_kind", ""))
			var other_crash_idx := int(kb_res.get("other_idx", -1))
			if moved_steps > 0:
				target_u["cell"] = cur_push
				ev["pushed_to"] = cur_push
			if moved_steps > 0 or blocked_cell != NO_CELL:
				var push_d := {"steps": moved_steps, "landing": cur_push}
				if blocked_cell != NO_CELL:
					push_d["blocked_cell"] = blocked_cell
					push_d["blocker"] = "逼水落澜" if int(kb_res.get("edge_dmg", 0)) > 0 else ("撞阵破背" if crash_kind == "enemy" else "撞壁破背")
				ev["push"] = push_d
			if _enemy_locked_intents.has(tid) and (moved_steps > 0 or blocked_cell != NO_CELL):
				_enemy_locked_intents.erase(tid)
				target_u["interrupted_beat"] = _battle.tick + 1
				add_status(tid, "flaw", 2)
				any_broke_charge = true
				any_heavy = true
				_battle_stats["charge_breaks"] = int(_battle_stats.get("charge_breaks", 0)) + 1
				ev["form_label"] = str(ev["form_label"]) + "·震散锁格!"
				_wentian_break_event(ev)
				break_impact.emit("break", str(target_u.get("name", "敌手")), "震退移位 · 锁格杀招瓦解")
			var edge_hit_dmg := int(kb_res.get("edge_dmg", 0))
			if crash_kind == "enemy" and other_crash_idx >= 0 and other_crash_idx < _battle.units.size():
				var other_u: Dictionary = _battle.units[other_crash_idx]
				var col_t := mini(_damage_capacity(target_u), 3)
				target_u["hp"] = int(target_u["hp"]) - col_t
				ev["damage"] = int(ev["damage"]) + col_t
				total_dmg_dealt += col_t
				var col_o := mini(_damage_capacity(other_u), 3)
				other_u["hp"] = int(other_u["hp"]) - col_o
				total_dmg_dealt += col_o
				any_heavy = true
				_battle_stats["collision_chains"] = int(_battle_stats.get("collision_chains", 0)) + 1
				var broke_other := false
				if bool(other_u.get("charging", false)) or _enemy_locked_intents.has(other_crash_idx):
					other_u["charging"] = false
					_enemy_locked_intents.erase(other_crash_idx)
					other_u["interrupted_beat"] = _battle.tick + 1
					any_broke_charge = true
					broke_other = true
					_battle_stats["charge_breaks"] = int(_battle_stats.get("charge_breaks", 0)) + 1
				ev["form_label"] = str(ev["form_label"]) + ("·撞人破背+%d!" % col_t)
				if int(target_u["hp"]) <= 0:
					defeated_any = true
					_battle.defeats.append(str(target_u.get("name", "敌手")))
				else:
					add_status(tid, "flaw", 2)
					_expose_unit_back_to(tid, hero_cell)
				if int(other_u["hp"]) <= 0:
					defeated_any = true
					_battle.defeats.append(str(other_u.get("name", "敌手")))
				else:
					add_status(other_crash_idx, "flaw", 2)
					_expose_unit_back_to(other_crash_idx, hero_cell)
				secondary_crash_events.append({
					"type": "hit",
					"index": _active_hero,
					"target": other_crash_idx,
					"damage": col_o,
					"from": cur_push,
					"to": blocked_cell,
					"form": "returning_tide_push",
					"form_label": "撞阵破背！" + ("·破招!" if broke_other else ""),
					"aoe_cells": [blocked_cell],
				})
				if broke_other:
					_wentian_break_event(secondary_crash_events.back())
				_spawn_elixir_stage_fx(other_crash_idx, Color("#ffb35c"), "撞阵双破背")
				_record_highlight("第%d合 · 震退连环撞破「%s」与「%s」后背" % [_manual_round, str(target_u.get("short_name", target_u.get("name", "敌手"))), str(other_u.get("short_name", other_u.get("name", "敌手")))])
			elif crash_kind == "monolith":
				var col_m := mini(_damage_capacity(target_u), 3)
				target_u["hp"] = int(target_u["hp"]) - col_m
				ev["damage"] = int(ev["damage"]) + col_m
				total_dmg_dealt += col_m
				any_heavy = true
				_battle_stats["collision_chains"] = int(_battle_stats.get("collision_chains", 0)) + 1
				ev["form_label"] = str(ev["form_label"]) + ("·撞碑引雷+%d!" % col_m)
				if int(target_u["hp"]) <= 0:
					defeated_any = true
					_battle.defeats.append(str(target_u.get("name", "敌手")))
				else:
					add_status(tid, "flaw", 2)
					_expose_unit_back_to(tid, hero_cell)
				if _battle.has_method("trigger_arena_mechanism"):
					_battle.call("trigger_arena_mechanism", blocked_cell, _active_hero, secondary_crash_events)
				_record_highlight("第%d合 · 震敌撞击共鸣剑石引动天雷" % _manual_round)
			elif edge_hit_dmg > 0:
				var e_act := mini(_damage_capacity(target_u), edge_hit_dmg)
				target_u["hp"] = int(target_u["hp"]) - e_act
				ev["damage"] = int(ev["damage"]) + e_act
				total_dmg_dealt += e_act
				_battle_stats["terrain_procs"] = int(_battle_stats.get("terrain_procs", 0)) + 1
				_record_highlight("第%d合 · 逼水震落「%s」+%d 伤" % [_manual_round, str(target_u.get("short_name", target_u.get("name", "敌手"))), e_act])
				ev["form_label"] = str(ev["form_label"]) + ("·逼水+%d!" % e_act)
				var is_water_stage := str(_battle.get_meta("scenic_stage_id", "")) in ["stage_hangzhou_westlake", "stage_chengdu_wanli"]
				if int(target_u["hp"]) <= 0:
					defeated_any = true
					_battle.defeats.append(str(target_u.get("name", "敌手")))
				else:
					add_status(tid, "flaw", 2)
					add_status(tid, "wet_slow", 1)
					_expose_unit_back_to(tid, hero_cell)
				if is_instance_valid(_stage) and _stage.has_method("play_edge_hazard_knockback_fx"):
					_stage.call("play_edge_hazard_knockback_fx", tid, cur_push, is_water_stage, e_act, int(target_u["hp"]) <= 0)
				else:
					_spawn_elixir_stage_fx(tid, Color("#64d2ff"), "逼水重创")
			elif crash_kind == "wall":
				var col_w := mini(_damage_capacity(target_u), 3)
				target_u["hp"] = int(target_u["hp"]) - col_w
				ev["damage"] = int(ev["damage"]) + col_w
				total_dmg_dealt += col_w
				any_heavy = true
				_battle_stats["collision_chains"] = int(_battle_stats.get("collision_chains", 0)) + 1
				ev["form_label"] = str(ev["form_label"]) + ("·撞壁破背+%d!" % col_w)
				if int(target_u["hp"]) <= 0:
					defeated_any = true
					_battle.defeats.append(str(target_u.get("name", "敌手")))
				else:
					add_status(tid, "flaw", 2)
					_expose_unit_back_to(tid, hero_cell)
				_spawn_elixir_stage_fx(tid, Color("#ffb35c"), "撞壁失衡·露背")
				_record_highlight("第%d合 · 震敌撞壁令「%s」失衡露背" % [_manual_round, str(target_u.get("short_name", target_u.get("name", "敌手")))])
			if not crash_kind.is_empty() or edge_hit_dmg > 0:
				_emit_reactive_tactical_banter("crash_back", _active_hero)
				if tid == _enemy_banner_idx:
					_check_enemy_banner_shatter(tid, "撞击破阵")
				if _active_hero == 0 and (str(_build_profile.get("style_id", "")) == "style_cangya" or bool(_build_profile.get("style_cangya_crash_rebound", false))):
					_unit_qi[0] = mini(100, int(_unit_qi.get(0, 0)) + 15)
					_battle_stats["style_triggers"] = int(_battle_stats.get("style_triggers", 0)) + 1
					_spawn_elixir_stage_fx(0, Color("#f0b868"), "苍崖回澜 +15气")
					for sp_ei: int in _battle.units.size():
						if sp_ei == tid or sp_ei == other_crash_idx:
							continue
						var sp_eu: Dictionary = _battle.units[sp_ei]
						if int(sp_eu.get("team", 0)) == 1 and int(sp_eu.get("hp", 0)) > 0 and not bool(sp_eu.get("cargo", false)) and not bool(sp_eu.get("gate", false)):
							if int(_battle.call("distance", cur_push, sp_eu["cell"])) <= 1:
								var wave_d := mini(_damage_capacity(sp_eu), 2)
								if wave_d > 0:
									sp_eu["hp"] = int(sp_eu["hp"]) - wave_d
									total_dmg_dealt += wave_d
									add_status(sp_ei, "flaw", 1)
									if int(sp_eu["hp"]) <= 0:
										defeated_any = true
										_battle.defeats.append(str(sp_eu.get("name", "敌手")))
										if sp_ei == _enemy_banner_idx:
											_check_enemy_banner_shatter(sp_ei, "余波破阵")
									secondary_crash_events.append({
										"type": "hit",
										"index": 0,
										"target": sp_ei,
										"damage": wave_d,
										"from": cur_push,
										"to": sp_eu["cell"],
										"form": "tiaoyue_rise",
										"form_label": "震岳余波！",
										"aoe_cells": [sp_eu["cell"]],
									})
			if bool(kb_res.get("into_lock_zone", false)) and int(target_u["hp"]) > 0:
				ev["form_label"] = str(ev["form_label"]) + "·推入锁格!"
				_spawn_elixir_stage_fx(tid, Color("#ff6242"), "推入朱砂锁格")
			# Collateral knockback into an adjacent charging enemy's blast zone!
			if moved_steps > 0 and int(target_u["hp"]) > 0:
				for other_ei: int in _battle.units.size():
					if other_ei == tid:
						continue
					var o_eu: Dictionary = _battle.units[other_ei]
					if _wentian != null and other_ei == _wentian.sanctum_boss:
						continue # Only direct impact breaks the sword, not nearby movement.
					if int(o_eu.get("team", 0)) == 1 and int(o_eu.get("hp", 0)) > 0 and bool(o_eu.get("charging", false)):
						if int(_battle.call("distance", cur_push, o_eu["cell"])) <= 1:
							var col_d := mini(_damage_capacity(target_u), 3)
							target_u["hp"] = int(target_u["hp"]) - col_d
							ev["damage"] = int(ev["damage"]) + col_d
							total_dmg_dealt += col_d
							o_eu["charging"] = false
							any_broke_charge = true
							_battle_stats["charge_breaks"] = int(_battle_stats.get("charge_breaks", 0)) + 1
							ev["form_label"] = str(ev["form_label"]) + ("·撞破火雷+%d!" % col_d)
							_spawn_elixir_stage_fx(tid, Color("#ff8a4c"), "撞破火雷! -%d" % col_d)
							if int(target_u["hp"]) <= 0:
								defeated_any = true
								_battle.defeats.append(str(target_u.get("name", "敌手")))
							break
			_push_facings_to_grid()
		events.append(ev)
		for scev: Dictionary in secondary_crash_events:
			events.append(scev)

		# Zero-Qi Positional Companion Pincer Duet (`两仪真合璧`) when an ally flanks the surviving foe!
		if not bool(sk.get("combo", false)) and not bool(target_u.get("cargo", false)) and not bool(target_u.get("gate", false)) and _damage_capacity(target_u) > 0 and not _flank_followup_used_round.has(_active_hero):
			var target_now_cell: Vector2i = target_u["cell"]
			var flank_i := _find_flanking_ally(_active_hero, hero_cell, target_now_cell)
			if flank_i >= 0:
				_flank_followup_used_round[_active_hero] = true
				var flank_u: Dictionary = _battle.units[flank_i]
				var duet_spec := _companion_duet_spec(flank_i)
				var duet_title := str(duet_spec.get("title", "寒梅合璧"))
				var flank_dmg := mini(_damage_capacity(target_u), maxi(2, roundi(float(flank_u.get("power", 4)) * float(duet_spec.get("mult", 0.65)))))
				target_u["hp"] = int(target_u["hp"]) - flank_dmg
				total_dmg_dealt += flank_dmg
				_battle_stats["flank_hits"] = int(_battle_stats.get("flank_hits", 0)) + 1
				_battle_stats["pos_duets"] = int(_battle_stats.get("pos_duets", 0)) + 1
				if int(duet_spec.get("shatter", 0)) > 0 and int(target_u.get("sword_shield", 0)) > 0:
					target_u["sword_shield"] = maxi(0, int(target_u.get("sword_shield", 0)) - int(duet_spec.get("shatter", 0)))
				if int(duet_spec.get("team_qi", 0)) > 0:
					var tq := int(duet_spec["team_qi"])
					_unit_qi[_active_hero] = mini(100, int(_unit_qi.get(_active_hero, 60)) + tq)
					_unit_qi[flank_i] = mini(100, int(_unit_qi.get(flank_i, 60)) + tq)
				if int(duet_spec.get("self_qi", 0)) > 0:
					_unit_qi[flank_i] = mini(100, int(_unit_qi.get(flank_i, 60)) + int(duet_spec["self_qi"]))
				if int(duet_spec.get("ally_heal", 0)) > 0 and int(u.get("hp", 0)) > 0:
					u["hp"] = mini(int(u.get("max_hp", 16)), int(u.get("hp", 1)) + int(duet_spec["ally_heal"]))
				if bool(duet_spec.get("ward_attacker", false)):
					_ward_turns[_active_hero] = maxi(int(_ward_turns.get(_active_hero, 0)), 1)
					add_status(_active_hero, "ward", 1)
				if int(target_u["hp"]) <= 0:
					defeated_any = true
					_battle.defeats.append(str(target_u.get("name", "敌手")))
				else:
					if bool(duet_spec.get("flaw", false)):
						add_status(tid, "flaw", 2)
					if int(duet_spec.get("poison", 0)) > 0:
						add_status(tid, "poison", int(duet_spec["poison"]))
					if int(duet_spec.get("inner", 0)) > 0:
						add_status(tid, "inner", int(duet_spec["inner"]))
					if int(duet_spec.get("blind", 0)) > 0:
						add_status(tid, "blind", int(duet_spec["blind"]))
					if bool(duet_spec.get("break_lock", false)) and (bool(target_u.get("charging", false)) or _enemy_locked_intents.has(tid)):
						target_u["charging"] = false
						_enemy_locked_intents.erase(tid)
						target_u["interrupted_beat"] = _battle.tick + 1
						_battle_stats["charge_breaks"] = int(_battle_stats.get("charge_breaks", 0)) + 1
				_spawn_elixir_stage_fx(tid, Color(str(duet_spec.get("color", "#ffd268"))), duet_title)
				_grant_songfeng_partner_boon(flank_i)
				_emit_reactive_tactical_banter("pincer_duet", flank_i)
				_record_highlight("第%d合 · %s施展「%s」追击「%s」+%d 伤" % [_manual_round, str(flank_u.get("short_name", flank_u.get("name", "同门"))), duet_title, str(target_u.get("short_name", target_u.get("name", "敌手"))), flank_dmg])
				events.append({
					"type": "hit",
					"index": flank_i,
					"target": tid,
					"damage": flank_dmg,
					"from": flank_u["cell"],
					"to": target_now_cell,
					"flank_followup": true,
					"lesson": "flank",
					"partner_index": _active_hero,
					"form": str(duet_spec.get("form", "strike_a_fast")),
					"form_label": duet_title + "！",
					"aoe_cells": [target_now_cell],
				})
				if _wentian != null and bool(duet_spec.get("break_lock", false)) and not _enemy_locked_intents.has(tid):
					_wentian_break_event(events.back())
				skill_cast.emit(str(flank_u.get("name", "同门")), duet_title, true)
				WuxiaUiSfx.play(_view, "combo_gong", -4.0)

	# Gongti 4: 苍玄化元神功 — Lifesteal + Qi restore + 左右连击 double strike
	if _active_hero == 0 and total_dmg_dealt > 0:
		var ls_pct := float(_build_profile.get("lifesteal_pct", 0.0))
		if ls_pct > 0.0:
			var ls_hp := maxi(2, roundi(float(total_dmg_dealt) * ls_pct))
			u["hp"] = mini(int(u.get("max_hp", 20)), int(u.get("hp", 1)) + ls_hp)
			_unit_qi[0] = mini(100, int(_unit_qi.get(0, 60)) + 8)
			_spawn_elixir_stage_fx(0, Color("#5be8b0"), "化元+%d" % ls_hp)
		if bool(_build_profile.get("double_strike_enabled", false)) and not _double_strike_done_round and not surviving_hits.is_empty():
			_double_strike_done_round = true
			var sh_info: Dictionary = surviving_hits[0]
			var s_tid := int(sh_info["tid"])
			var s_tu: Dictionary = _battle.units[s_tid]
			if int(s_tu.get("hp", 0)) > 0:
				var dbl_dmg := mini(_damage_capacity(s_tu), maxi(2, roundi(float(sh_info["base_dmg"]) * 0.50)))
				s_tu["hp"] = int(s_tu["hp"]) - dbl_dmg
				if int(s_tu["hp"]) <= 0:
					defeated_any = true
					_battle.defeats.append(str(s_tu.get("name", "敌手")))
				events.append({
					"type": "hit",
					"index": 0,
					"target": s_tid,
					"damage": dbl_dmg,
					"from": hero_cell,
					"to": sh_info["cell"],
					"form": str(sk.get("form", "songfeng_pierce")),
					"form_label": "左右连击！",
					"aoe_cells": [sh_info["cell"]],
				})
				skill_cast.emit("江砚秋", "左右连击", true)
				WuxiaUiSfx.play(_view, "combo_gong", -4.0)
		else:
			var followup_pct := float(_build_profile.get("style_followup_pct", 0.0))
			if followup_pct > 0.0 and not _double_strike_done_round and not surviving_hits.is_empty():
				_double_strike_done_round = true
				var f_info: Dictionary = surviving_hits[0]
				var f_tid := int(f_info["tid"])
				var f_tu: Dictionary = _battle.units[f_tid]
				if int(f_tu.get("hp", 0)) > 0:
					var f_dmg := mini(_damage_capacity(f_tu), maxi(2, roundi(float(f_info["base_dmg"]) * followup_pct)))
					total_dmg_dealt += f_dmg
					_battle_stats["style_triggers"] = int(_battle_stats.get("style_triggers", 0)) + 1
					f_tu["hp"] = int(f_tu["hp"]) - f_dmg
					tingyu_followup_fired = true
					if int(f_tu["hp"]) <= 0:
						defeated_any = true
						_battle.defeats.append(str(f_tu.get("name", "敌手")))
					events.append({
						"type": "hit",
						"index": 0,
						"target": f_tid,
						"damage": f_dmg,
						"from": hero_cell,
						"to": f_info["cell"],
						"form": str(sk.get("form", "songfeng_pierce")),
						"form_label": "听雨追锋！",
						"aoe_cells": [f_info["cell"]],
					})
					skill_cast.emit("江砚秋", "听雨追锋", true)
					WuxiaUiSfx.play(_view, "combo_gong", -5.0)
	if _active_hero == 0 and sword_id_now == "sword_autumn_star" and not _relic_star_used_round and not star_followup_candidate.is_empty():
		var st_tid := int(star_followup_candidate["tid"])
		var st_u: Dictionary = _battle.units[st_tid]
		if int(st_u.get("hp", 0)) > 0:
			_relic_star_used_round = true
			var st_dmg := mini(_damage_capacity(st_u), maxi(3, roundi(float(star_followup_candidate["base_dmg"]) * 0.40)))
			st_u["hp"] = int(st_u["hp"]) - st_dmg
			total_dmg_dealt += st_dmg
			add_status(st_tid, "flaw", 1)
			if int(st_u["hp"]) <= 0:
				defeated_any = true
				_battle.defeats.append(str(st_u.get("name", "敌手")))
			events.append({
				"type": "hit",
				"index": 0,
				"target": st_tid,
				"damage": st_dmg,
				"from": hero_cell,
				"to": star_followup_candidate["cell"],
				"form": "songfeng_pierce",
				"form_label": "寒星追锋！",
				"aoe_cells": [star_followup_candidate["cell"]],
			})
			_trigger_relic_fx(0, [st_tid], "#7ae6ff", "slash", "秋水寒星剑", "寒星追锋")
			WuxiaUiSfx.play(_view, "combo_gong", -4.5)
	if _active_hero == 0 and wentian_relic_fired:
		_trigger_relic_fx(0, hit_unit_indices, "#ffd970", "slash", "问天旧剑", "问天剑鸣 · 破罡+4")
	if _active_hero == 0 and xihu_plum_fired:
		_trigger_relic_fx(0, hit_unit_indices, "#ff9ec4", "slash", "孤山梅影剑", "暗香剑意 · 失明")
	if _active_hero == 0 and charm_id_now == "charm_wentian_seal" and defeated_any:
		for ai_q: int in _battle.units.size():
			var au_q: Dictionary = _battle.units[ai_q]
			if int(au_q.get("team", 1)) == 0 and int(au_q.get("hp", 0)) > 0 and not bool(au_q.get("cargo", false)):
				_unit_qi[ai_q] = mini(100, int(_unit_qi.get(ai_q, 60)) + 15)
		_trigger_relic_fx(0, [], "#ffb86b", "ring", "问天剑印", "古印引气 · 全队+15气")
	if _active_hero == 1:
		var comp_rel2: Dictionary = _build_profile.get("companion_relic", {}) as Dictionary
		if not comp_rel2.is_empty():
			var comp_id_now := str(_build_profile.get("companion_id", ""))
			var sid_c := str(sk.get("id", ""))
			if comp_id_now == "tinglan" and sid_c in ["tinglan_pierce", "tinglan_seal"]:
				_trigger_relic_fx(1, hit_unit_indices, "#8ce8ff", "slash", "寒江映雪剑", "霜华破绽")
			elif comp_id_now == "xiaotang":
				for ai_x: int in _battle.units.size():
					var au_x: Dictionary = _battle.units[ai_x]
					if int(au_x.get("team", 1)) == 0 and int(au_x.get("hp", 0)) > 0 and not bool(au_x.get("cargo", false)):
						_unit_qi[ai_x] = mini(100, int(_unit_qi.get(ai_x, 60)) + 8)
				_trigger_relic_fx(1, [], "#5ee8a8", "ring", "百草青囊针匣", "灵草润气 · 全队+8气")
			elif comp_id_now == "yunzhou" and sid_c in ["yunzhou_brush_pierce", "yunzhou_ink_array"]:
				_unit_qi[1] = mini(100, int(_unit_qi.get(1, 60)) + 10)
				_trigger_relic_fx(1, hit_unit_indices, "#7cb2ff", "slash", "松烟玄机笔", "点墨破罡 · 返气+10")

	if (defeated_any or bool(sk.get("combo", false))) and _active_hero >= 0 and _active_hero < _battle.units.size():
		var win_u: Dictionary = _battle.units[_active_hero]
		combat_mood_triggered.emit(str(win_u.get("id", "jiang")), str(win_u.get("name", "侠客")), true, "smile", "合击破敌" if bool(sk.get("combo", false)) else "临阵克敌", 1.55)
	if _active_hero == 0 and total_dmg_dealt > 0:
		_battle_stats["total_damage"] = int(_battle_stats.get("total_damage", 0)) + total_dmg_dealt
	if _battle.has_method("on_manual_player_events"):
		_battle.call("on_manual_player_events", events)
	_battle.outcome = str(_battle.call("_outcome"))
	if _battle.outcome.is_empty():
		_check_dual_grandmaster_phase()
	elif defeated_any and str(_battle.outcome) in ["胜", "victory"] and not hit_cells.is_empty() and is_instance_valid(_stage) and _stage.has_method("_pulse_cinematic_camera"):
		_stage.call("_pulse_cinematic_camera", _cell_to_world(hit_cells[0]), 0.78, 0.44)
	any_heavy = any_heavy or defeated_any or any_broke_charge or any_backstab
	if any_heavy and is_instance_valid(_view):
		var hud_w := _view.find_child("WuxiaBattleHud", true, false)
		if hud_w != null and hud_w.has_method("flash_impact"):
			var f_col := Color("#d89f38") if defeated_any else Color("#c95a42")
			hud_w.call("flash_impact", f_col, 0.16, 0.20)
	if not hit_unit_indices.is_empty() and is_instance_valid(_stage) and _stage.has_method("trigger_impact_juice"):
		var uid_j := str(u.get("id", ""))
		var juice_hex := str(_build_profile.get("style_accent_hex", "")) if _active_hero == 0 else ("#58d8c2" if uid_j in ["chuxi", "fellow_chuxi"] else ("#e8422e" if uid_j in ["hongying", "fellow_hongying"] else ""))
		_stage.call("trigger_impact_juice", _active_hero, hit_unit_indices, any_heavy, str(sk.get("label", "")), juice_hex)
	if not hit_unit_indices.is_empty() and is_instance_valid(_stage) and _stage.has_method("play_unit_martial_hit_fx"):
		var uid_fx := str(u.get("id", ""))
		var w_style := "sword" if _active_hero == 0 else ("lotus" if uid_fx in ["chuxi", "fellow_chuxi"] else ("crimson_flame" if uid_fx in ["hongying", "fellow_hongying"] else "frost"))
		_stage.call("play_unit_martial_hit_fx", _active_hero, hit_unit_indices, w_style, str(sk.get("stage_effect", "strike")), any_heavy)
	if _active_hero == 0 and is_instance_valid(_stage) and _stage.has_method("play_style_signature_fx"):
		var cur_style_id := str(_build_profile.get("style_id", "style_songfeng"))
		if is_sig or tingyu_followup_fired or cangya_heavy_fired or (cur_style_id == "style_songfeng" and (shape == "self_aura" or bool(sk.get("ward", false)))):
			_stage.call("play_style_signature_fx", 0, hit_unit_indices, cur_style_id, is_sig)

	# Gongti 2: 疾风连斩诀 — Defeating an enemy grants +25 Qi & immediate extra turn (up to 2x/round)
	var trigger_lianzhan := (
		_active_hero == 0
		and defeated_any
		and str(_battle.outcome).is_empty()
		and bool(_build_profile.get("lianzhan_enabled", false))
		and _lianzhan_used_round < 2
	)
	if trigger_lianzhan:
		_lianzhan_used_round += 1
		_unit_qi[0] = mini(100, int(_unit_qi.get(0, 0)) + 25)
		skill_cast.emit("江砚秋", "疾风连斩 · 再动", true)
		WuxiaUiSfx.play(_view, "combo_gong", -3.0)

	# Annotate one action per cast, after all refunds and caps, before the next hero takes over.
	if (_view.name == "CourtyardHumanSkirmish" or _wentian != null) and not before_units.is_empty():
		if events.is_empty() and shape == "self_aura":
			events.append({"type": "wait", "index": _active_hero, "target": _active_hero, "from": hero_cell, "to": hero_cell, "form_label": str(sk.get("label", "调息"))})
		for action: Dictionary in events:
			if action.index == _active_hero and action.type in ["hit", "wait"]:
				action["qi_before"] = qi_before
				action["qi_cost"] = paid_qi
				action["qi_together"] = shared_qi
				action["qi_after"] = int(_unit_qi[_active_hero])
				break
	_turn_phase = "animating_player"
	_pending_after_anim = func() -> void:
		if not str(_battle.outcome).is_empty():
			_finish_manual_session_if_ended()
			return
		if trigger_lianzhan:
			_active_hero = 0
			_hero_moved = false
			_hero_move_origin = NO_CELL
			_hero_move_triggered_mech = false
			_turn_phase = "player_input"
			_selected_skill_id = "basic_slash"
			_recompute_reachable_hexes()
			_rebuild_skill_buttons()
			_refresh_command_ui()
			_update_tactical_grid_preview()
			turn_state_changed.emit("疾风连斩发动！回气 +25，江砚秋可继续移动并出招！")
			if auto_pilot_enabled:
				_schedule_auto_pilot_step()
			return
		_activate_next_hero()
	_play_manual_events(events, before_units)
	return true


func end_hero_turn_with_meditation() -> void:
	if not manual_mode or _turn_phase != "player_input" or _active_hero < 0:
		return
	_turn_snapshot_dirty = true
	_pending_confirm_cell = NO_CELL
	var mq := int(_build_profile.get("meditate_qi", 25)) if _active_hero == 0 else 25
	var mh := int(_build_profile.get("meditate_heal", 0)) if _active_hero == 0 else 0
	_unit_qi[_active_hero] = mini(100, int(_unit_qi.get(_active_hero, 60)) + mq)
	if mh > 0:
		var u: Dictionary = _battle.units[_active_hero]
		u["hp"] = mini(int(u.get("max_hp", 20)), int(u.get("hp", 1)) + mh)
		if _view.has_method("_refresh_lineup"):
			_view.call("_refresh_lineup")
	var u_med: Dictionary = _battle.units[_active_hero]
	combat_mood_triggered.emit(str(u_med.get("id", "jiang")), str(u_med.get("name", "侠客")), true, "smile", "调息养气", 1.3)
	_surge_active = false
	if _first_battle_coach_step == 3 or (_battle != null and int(_battle.tick) >= 1):
		_first_battle_coach_step = 4
		SettingsStore.mark_first_battle_coach_done(true)
	_activate_next_hero()


func _apply_aegis_guard_if_ready(tgt_i: int, enemy_idx: int, cur_dmg: int, ev: Dictionary, extra_events: Array[Dictionary]) -> int:
	if _aegis_guard_used_round or cur_dmg <= 1 or _battle == null or tgt_i < 0 or tgt_i >= _battle.units.size():
		return 0
	var tgt_u: Dictionary = _battle.units[tgt_i]
	if int(tgt_u.get("team", 1)) != 0 or bool(tgt_u.get("cargo", false)) or bool(tgt_u.get("gate", false)):
		return 0
	var partner_i := _find_aegis_partner(tgt_i, tgt_u.get("cell", NO_CELL))
	if partner_i < 0:
		return 0
	_aegis_guard_used_round = true
	ev["parried"] = true
	ev["lesson"] = "guard"
	ev["partner_index"] = partner_i
	_battle_stats["pos_duets"] = int(_battle_stats.get("pos_duets", 0)) + 1
	var pu: Dictionary = _battle.units[partner_i]
	var p_name := str(pu.get("short_name", pu.get("name", "同门")))
	var reduction := 4 if _wentian != null and enemy_idx == _wentian.sanctum_boss and not _wentian.sanctum_lock.is_empty() else 2
	_spawn_elixir_stage_fx(tgt_i, Color("#7ef2d4"), "%s护翼-%d" % [p_name, reduction])
	_grant_songfeng_partner_boon(partner_i)
	_emit_reactive_tactical_banter("aegis_guard", partner_i)
	if enemy_idx >= 0 and enemy_idx < _battle.units.size():
		var eu: Dictionary = _battle.units[enemy_idx]
		if _damage_capacity(eu) > 0 and not bool(eu.get("gate", false)) and int(_battle.call("distance", pu["cell"], eu["cell"])) <= 2:
			var rip_dmg := mini(_damage_capacity(eu), 2)
			eu["hp"] = int(eu["hp"]) - rip_dmg
			if enemy_idx != 0:
				_battle_stats["total_damage"] = int(_battle_stats.get("total_damage", 0)) + rip_dmg
			if int(eu["hp"]) <= 0:
				_battle.defeats.append(str(eu.get("name", "敌手")))
			extra_events.append({
				"type": "hit",
				"index": partner_i,
				"target": enemy_idx,
				"damage": rip_dmg,
				"from": pu["cell"],
				"to": eu["cell"],
				"form": "songfeng_pierce",
				"form_label": "同门护翼！",
			})
			skill_cast.emit(p_name, "同门护翼 · 援剑反刺", true)
			WuxiaUiSfx.play(_view, "counter_clang", -3.5)
	_record_highlight("第%d合 · %s同门护翼替友卸劲反刺" % [_manual_round, p_name])
	return reduction


func _execute_single_locked_enemy_strike(enemy_idx: int, lock_d: Dictionary, enemy_events: Array[Dictionary]) -> void:
	if _battle == null or enemy_idx < 0 or enemy_idx >= _battle.units.size():
		return
	var actor: Dictionary = _battle.units[enemy_idx]
	if int(actor.get("hp", 0)) <= 0 or int(actor.get("team", 0)) != 1:
		return
	if int(actor.get("mo_stun_turns", 0)) > 0 or int(actor.get("interrupted_beat", -1)) >= int(_battle.tick):
		return
	actor["_locked_fired_tick"] = int(_battle.tick)
	var lock_cells: Array[Vector2i] = []
	for lc_v: Variant in (lock_d.get("cells", []) as Array):
		if lc_v is Vector2i:
			lock_cells.append(lc_v as Vector2i)
	if lock_cells.is_empty():
		return
	var lock_lbl := str(lock_d.get("label", "朱砂锁刃"))
	var raw_dmg := _locked_damage(enemy_idx, lock_d, actor)
	var e_cell: Vector2i = actor.get("cell", NO_CELL)
	var fw := _cell_to_world(e_cell)
	var tw0 := _cell_to_world(lock_cells[0])
	if absf(tw0.x - fw.x) > 0.05:
		_unit_facing[enemy_idx] = Vector2.RIGHT if tw0.x >= fw.x else Vector2.LEFT
	var first_event := enemy_events.size()
	var allies_hit := 0
	var enemies_hit := 0
	var riposte_events: Array[Dictionary] = []
	for lc: Vector2i in lock_cells:
		var occ := int(_battle.call("unit_at", lc))
		if occ < 0 or occ == enemy_idx:
			continue
		var ou: Dictionary = _battle.units[occ]
		if int(ou.get("hp", 0)) <= 0 or bool(ou.get("gate", false)):
			continue
		if int(ou.get("team", 1)) == 0:
			allies_hit += 1
			var tw := _cell_to_world(lc)
			var atk_v := Vector2(tw.x - fw.x, tw.z - fw.z).normalized()
			var h_face: Vector2 = _unit_facing.get(occ, Vector2.RIGHT)
			var reduce_total := 0
			if atk_v.dot(h_face) < -0.42:
				reduce_total += 1
			if occ == 0:
				reduce_total += int(_build_profile.get("damage_reduction", 0))
				if bool(_build_profile.get("counter_enabled", false)):
					reduce_total += maxi(1, raw_dmg / 5)
			if int(_ward_turns.get(occ, 0)) > 0:
				reduce_total += 2
			var hit_ev := {
				"type": "hit",
				"index": enemy_idx,
				"target": occ,
				"damage": raw_dmg,
				"from": e_cell,
				"to": lc,
				"form": "windup_strike_b",
				"form_label": lock_lbl,
				"aoe_cells": lock_cells.duplicate(),
			}
			var gs_kind := str(_guard_stance.get(occ, ""))
			if not gs_kind.is_empty() and int(_ward_turns.get(occ, 0)) > 0:
				hit_ev["parried"] = true
				reduce_total += 2
			reduce_total += _apply_aegis_guard_if_ready(occ, enemy_idx, raw_dmg, hit_ev, riposte_events)
			var eff_dmg := maxi(1, raw_dmg - reduce_total) if raw_dmg > 1 else raw_dmg
			var actual_a := mini(int(ou["hp"]), eff_dmg)
			ou["hp"] = int(ou["hp"]) - actual_a
			hit_ev["damage"] = actual_a
			if int(ou["hp"]) <= 0:
				_battle.defeats.append(str(ou.get("name", "侠客")))
			enemy_events.append(hit_ev)
		elif int(ou.get("team", 0)) == 1 and not bool(ou.get("cargo", false)):
			enemies_hit += 1
			var ff_dmg := mini(int(ou["hp"]), maxi(3, raw_dmg))
			ou["hp"] = int(ou["hp"]) - ff_dmg
			_battle_stats["friendly_fire_tricks"] = int(_battle_stats.get("friendly_fire_tricks", 0)) + 1
			_battle_stats["total_damage"] = int(_battle_stats.get("total_damage", 0)) + ff_dmg
			if int(ou["hp"]) <= 0:
				_battle.defeats.append(str(ou.get("name", "敌手")))
			else:
				add_status(occ, "flaw", 2)
			enemy_events.append({
				"type": "hit",
				"index": enemy_idx,
				"target": occ,
				"damage": ff_dmg,
				"from": e_cell,
				"to": lc,
				"form": "strike_a_fast",
				"form_label": "借刀误伤！·" + lock_lbl,
				"lesson": "friendly_fire",
				"aoe_cells": lock_cells.duplicate(),
			})
			_spawn_elixir_stage_fx(occ, Color("#ff6242"), "借刀误伤")
			_emit_reactive_tactical_banter("friendly_fire", 0)
			if occ == _enemy_banner_idx:
				_check_enemy_banner_shatter(occ, "借刀破阵")
			_record_highlight("第%d合 · 借刀诱使「%s」误伤「%s」%d 伤" % [_manual_round, str(actor.get("short_name", actor.get("name", "强敌"))), str(ou.get("short_name", ou.get("name", "敌兵"))), ff_dmg])
	for rev: Dictionary in riposte_events:
		enemy_events.append(rev)
	if allies_hit == 0:
		add_status(enemy_idx, "flaw", 2)
		_battle_stats["lock_dodges"] = int(_battle_stats.get("lock_dodges", 0)) + 1
		_spawn_elixir_stage_fx(enemy_idx, Color("#ffd268"), "杀招落空·露破绽")
		if _wentian == null and _battle.units.size() > 0 and int((_battle.units[0] as Dictionary).get("hp", 0)) > 0 and int(actor.get("hp", 0)) > 0 and (str(_build_profile.get("style_id", "")) == "style_tingyu" or bool(_build_profile.get("style_tingyu_whiff_riposte", false))):
			var rip_dmg := mini(_damage_capacity(actor), 3)
			if rip_dmg > 0:
				actor["hp"] = int(actor["hp"]) - rip_dmg
				add_status(enemy_idx, "wet_slow", 2)
				_battle_stats["style_triggers"] = int(_battle_stats.get("style_triggers", 0)) + 1
				_battle_stats["total_damage"] = int(_battle_stats.get("total_damage", 0)) + rip_dmg
				if int(actor["hp"]) <= 0:
					_battle.defeats.append(str(actor.get("name", "敌手")))
					if enemy_idx == _enemy_banner_idx:
						_check_enemy_banner_shatter(enemy_idx, "残影破阵")
				enemy_events.append({
					"type": "hit",
					"index": 0,
					"target": enemy_idx,
					"damage": rip_dmg,
					"from": _battle.units[0]["cell"],
					"to": e_cell,
					"form": "tinglan_frost_pierce",
					"form_label": "听雨残影！·湿缓",
				})
				_spawn_elixir_stage_fx(enemy_idx, Color("#7ce8ff"), "听雨残影 -%d" % rip_dmg)
				_record_highlight("第%d合 · 听雨残影趁落空回刺「%s」%d 伤" % [_manual_round, str(actor.get("short_name", actor.get("name", "强敌"))), rip_dmg])
		if enemies_hit == 0:
			enemy_events.append({
				"type": "wait",
				"index": enemy_idx,
				"target": enemy_idx,
				"from": e_cell,
				"to": lock_cells[0],
				"form": "strike_a",
				"form_label": lock_lbl + "·落空露破绽!",
				"lesson": "dodge",
				"locked_target": int(lock_d.get("target_idx", -1)),
			})
			skill_cast.emit(str(actor.get("name", "敌手")), lock_lbl + " · 落空露破绽", false)
			_record_highlight("第%d合 · 步法避开「%s」锁格杀招令其露破绽" % [_manual_round, str(actor.get("short_name", actor.get("name", "强敌")))])
	if _wentian != null and enemy_idx == _wentian.sanctum_boss and enemy_events.size() > first_event:
		var strike := enemy_events[first_event]
		var result := str(strike.get("lesson", "hit"))
		_wentian.resolve_sanctum_lock(strike, result)
		if result == "guard":
			strike["guarded"] = 4
			strike.form_label += "·并肩卸力"


func _execute_enemy_round() -> void:
	if _battle == null or not str(_battle.outcome).is_empty():
		_finish_manual_session_if_ended()
		return
	_pending_confirm_cell = NO_CELL
	_turn_phase = "animating_enemy"
	_preview_threat.clear()
	var grid_e := _tactical_grid()
	if grid_e != null:
		if grid_e.has_method("set_threat_cells"):
			grid_e.call("set_threat_cells", _preview_threat)
		if grid_e.has_method("set_locked_cells"):
			var empty_lk: Array[Vector2i] = []
			grid_e.call("set_locked_cells", empty_lk)
		if grid_e.has_method("set_banner_cells"):
			grid_e.call("set_banner_cells", _current_banner_cells())
	if is_instance_valid(_stage) and _stage.has_method("set_damage_previews"):
		_stage.call("set_damage_previews", {})
	var status_lbl := _view.get("_status") as Label
	if status_lbl != null:
		status_lbl.text = "第 %d 回合 · 敌方行动" % _manual_round
	_apply_poison_ticks()
	hud_changed.emit()

	var before_units := _review_snapshot()
	var enemy_events: Array[Dictionary] = []
	_battle.tick += 1

	if _battle.has_method("advance_enemy_phase_only"):
		var lock_keys := _enemy_locked_intents.keys()
		for lk_v: Variant in lock_keys:
			var lk_idx := int(lk_v)
			if _enemy_locked_intents.has(lk_idx):
				var lk_spec: Dictionary = _enemy_locked_intents[lk_idx]
				_enemy_locked_intents.erase(lk_idx)
				_execute_single_locked_enemy_strike(lk_idx, lk_spec, enemy_events)
		var phase_evs: Array = _battle.call("advance_enemy_phase_only", _unit_facing)
		for pev_v: Variant in phase_evs:
			if pev_v is Dictionary:
				enemy_events.append(pev_v as Dictionary)
		_apply_enemy_status_modifiers(enemy_events)
		if _wentian == null: # The common tail already applies armour and retaliation.
			_apply_hero_defensive_relics(enemy_events)
		_sync_stage_mask_phases()
		_battle.outcome = str(_battle.call("_outcome"))
		if _battle.outcome.is_empty():
			_check_dual_grandmaster_phase()
	else:
		for idx in _battle.units.size():
			var actor: Dictionary = _battle.units[idx]
			if int(actor.get("hp", 0)) <= 0 or int(actor.get("team", 0)) != 1 or bool(actor.get("cargo", false)) or bool(actor.get("gate", false)):
				continue
			if str(actor.get("id", "")) == "boss_moxiaosheng" and int(actor.get("mo_stun_turns", 0)) > 0:
				_enemy_locked_intents.erase(idx)
				actor["mo_stun_turns"] = maxi(0, int(actor.get("mo_stun_turns", 0)) - 1)
				actor["mo_mask_phase"] = 0
				enemy_events.append({
					"type": "wait",
					"index": idx,
					"target": idx,
					"from": actor["cell"],
					"to": actor["cell"],
					"form": "hit_recoil",
					"form_label": "破相眩晕 · 停手",
				})
				_spawn_elixir_stage_fx(idx, Color("#c99c4a"), "破相眩晕")
				continue
			if _enemy_locked_intents.has(idx):
				var lock_spec_now: Dictionary = _enemy_locked_intents[idx]
				_enemy_locked_intents.erase(idx)
				_execute_single_locked_enemy_strike(idx, lock_spec_now, enemy_events)
				_battle.outcome = str(_battle.call("_outcome"))
				if _battle.outcome.is_empty():
					_check_dual_grandmaster_phase()
				if not str(_battle.outcome).is_empty():
					break
				continue
			var hp_before: Dictionary = {}
			for hi in _battle.units.size():
				if int(_battle.units[hi].get("team", 1)) == 0:
					hp_before[hi] = int(_battle.units[hi]["hp"])
			var ev_start := enemy_events.size()
			if str(actor.get("role", "")) == "ranged":
				var kite_dest := _try_ranged_kite_cell(idx, actor)
				if kite_dest != Vector2i(-1, -1) and kite_dest != actor["cell"]:
					var old_c: Vector2i = actor["cell"]
					actor["cell"] = kite_dest
					enemy_events.append({"type": "move", "index": idx, "target": 0, "from": old_c, "to": kite_dest, "label": "撤步放箭"})
			_battle.call("_take_turn", idx, enemy_events)
			if str(actor.get("id", "")) == "boss_moxiaosheng" and int(actor.get("hp", 0)) > 0:
				var mp_cur := clampi(int(actor.get("mo_mask_phase", 0)), 0, 2)
				for mei in range(ev_start, enemy_events.size()):
					var mev: Dictionary = enemy_events[mei]
					if str(mev.get("type", "")) == "hit":
						if mp_cur == 1:
							var mtgt := int(mev.get("target", -1))
							if mtgt >= 0 and mtgt < _battle.units.size() and int(_battle.units[mtgt].get("hp", 0)) > 1:
								var bonus_red := mini(2, int(_battle.units[mtgt]["hp"]) - 1)
								_battle.units[mtgt]["hp"] = int(_battle.units[mtgt]["hp"]) - bonus_red
								mev["damage"] = int(mev.get("damage", 0)) + bonus_red
							if mtgt >= 0 and mtgt < _battle.units.size() and int(_battle.units[mtgt].get("hp", 0)) > 0 and not mev.has("pushed_to"):
								var rdir := _best_hex_dir(_cell_to_world(actor["cell"]), _cell_to_world(_battle.units[mtgt]["cell"]))
								var rdst := _step_hex(_battle.units[mtgt]["cell"], rdir)
								if _is_hex_open(rdst):
									_battle.units[mtgt]["cell"] = rdst
									mev["pushed_to"] = rdst
									_spawn_elixir_stage_fx(mtgt, Color("#d83b2d"), "赤面震退")
							mev["form"] = "strike_a"
							mev["form_label"] = "赤面·怒目快刃"
						elif mp_cur == 2:
							var is_fin := int(actor.get("hp", 0)) * 10 <= int(actor.get("max_hp", 1)) * 6
							mev["form"] = "finisher_aoe" if is_fin else "windup_strike_b"
							mev["form_label"] = "青城幻相！" if is_fin else "墨面·悬丝反绞"
						else:
							mev["form_label"] = "白面·笑里藏锋"
				actor["mo_mask_phase"] = (mp_cur + 1) % 3
				_sync_stage_mask_phases()
				_play_stage_audio("opera_mask_gong", 0.4)
				if mp_cur == 1:
					_emit_battle_banter("mo_red_mask")
				elif mp_cur == 2:
					_emit_battle_banter("mo_ink_mask")
			elif str(actor.get("id", "")) == "north_iron_general" and int(actor.get("hp", 0)) > 0:
				_emit_battle_banter("north_pass_iron")
			elif str(actor.get("id", "")) == "boss_xiaozhige" and int(actor.get("hp", 0)) > 0:
				for xei in range(ev_start, enemy_events.size()):
					var xev: Dictionary = enemy_events[xei]
					if str(xev.get("type", "")) == "hit":
						var xtgt := int(xev.get("target", -1))
						if xtgt >= 0 and xtgt < _battle.units.size() and int(_battle.units[xtgt].get("hp", 0)) > 0:
							add_status(xtgt, "disarm", 1)
							_play_stage_audio("iron_disarm_clang", 0.2)
							_spawn_elixir_stage_fx(xtgt, Color("#c99c4a"), "无锋卸兵")
							if not xev.has("pushed_to"):
								var xdir := _best_hex_dir(_cell_to_world(actor["cell"]), _cell_to_world(_battle.units[xtgt]["cell"]))
								var xdst := _step_hex(_battle.units[xtgt]["cell"], xdir)
								if _is_hex_open(xdst):
									_battle.units[xtgt]["cell"] = xdst
									xev["pushed_to"] = xdst
				if int(actor.get("sword_shield", 0)) > 0 or bool(actor.get("charging", false)):
					var drained_any := false
					for pqi in _battle.units.size():
						var pqu: Dictionary = _battle.units[pqi]
						if int(pqu.get("team", 1)) == 0 and int(pqu.get("hp", 0)) > 0 and not bool(pqu.get("cargo", false)) and int(_unit_qi.get(pqi, 0)) > 0:
							_unit_qi[pqi] = maxi(0, int(_unit_qi.get(pqi, 0)) - 10)
							drained_any = true
					if drained_any:
						_play_stage_audio("seal_array_pulse", 0.0)
						_spawn_elixir_stage_fx(idx, Color("#6e5329"), "封剑压气 -10")
						turn_state_changed.emit("萧止戈 · 归寂封剑阵压制全队真气 -10！")
						_emit_battle_banter("xiao_seal_array")
			# Update enemy facing & apply hero directional guard bonus (-1 frontal parry / +1 backstab)
			for ei in range(ev_start, enemy_events.size()):
				var ev: Dictionary = enemy_events[ei]
				var fw := _cell_to_world(ev.get("from", actor["cell"]))
				var tw := _cell_to_world(ev.get("to", actor["cell"]))
				if absf(tw.x - fw.x) > 0.05:
					_unit_facing[idx] = Vector2.RIGHT if tw.x >= fw.x else Vector2.LEFT
				if str(ev.get("type", "")) == "hit":
					var uid_a := str(actor.get("id", ""))
					if uid_a == "xihu_flute_scholar":
						_emit_battle_banter("xihu_chord")
					combat_mood_triggered.emit(uid_a, str(actor.get("name", "强敌")), false, "fierce", "强招出击", 1.25)
					var form_id := str(ev.get("form", ""))
					var form_lbl := str(ev.get("form_label", ""))
					var dmg_val := int(ev.get("damage", 0))
					if not _enemy_sig_cutin_used.has(idx) and uid_a in ["boss_xuanxiao", "ch2_cangyuan_boss", "ch2_lu_chenzhou", "ch2_xie_qingqiu", "ch2_guantao_master", "boss_moxiaosheng", "boss_xiaozhige", "fellow_tinglan", "fellow_xiaotang", "fellow_yunzhou", "fellow_guantao", "situ_qingmo", "li_cangya", "canglan_ke", "chisong_zi", "hua_qianluo", "pei_qingci", "liu_qianshang", "shen_qiushui", "ye_zhixian"] and (dmg_val >= 5 or (form_id != "" and form_id != "strike")):
						_enemy_sig_cutin_used[idx] = true
						var actor_s := str(actor.get("short_name", actor.get("name", "强敌")))
						var move_lbl := form_lbl if not form_lbl.is_empty() else str((actor.get("attack", {}) as Dictionary).get("label", "绝招"))
						dramatic_cutin.emit("rival_sig", uid_a, "%s · %s" % [actor_s, move_lbl], "「接招！」 · 强敌催动绝艺压阵", "绝招")
						_play_stage_audio("cutin_gong", 0.8)
						if is_instance_valid(_stage) and _stage.has_method("play_dramatic_cutin_fx"):
							_stage.call("play_dramatic_cutin_fx", idx, "boss_awaken", "#ff8654")
					var tgt_i := int(ev.get("target", -1))
					if tgt_i >= 0 and hp_before.has(tgt_i) and int(_battle.units[tgt_i]["hp"]) > 0:
						var reduce_total := 0
						var atk_v := Vector2(tw.x - fw.x, tw.z - fw.z).normalized()
						var h_face: Vector2 = _unit_facing.get(tgt_i, Vector2.RIGHT)
						if atk_v.dot(h_face) < -0.42:
							reduce_total += 1
						if tgt_i == 0:
							reduce_total += int(_build_profile.get("damage_reduction", 0))
						if int(_ward_turns.get(tgt_i, 0)) > 0:
							reduce_total += 2
						var gs_kind := str(_guard_stance.get(tgt_i, ""))
						if not gs_kind.is_empty() and int(_ward_turns.get(tgt_i, 0)) > 0:
							ev["parried"] = true
							if atk_v.dot(h_face) < -0.42:
								reduce_total += 3
							if gs_kind == "umbrella_deflect":
								var dist_atk := int(_battle.call("distance", _battle.units[tgt_i]["cell"], _battle.units[idx]["cell"]))
								if dist_atk > 1:
									reduce_total += 2
								_spawn_elixir_stage_fx(tgt_i, Color("#58d8c2"), "伞骨卸锋")
								WuxiaUiSfx.play(_view, "parry_clang", -4.0)
							elif gs_kind == "fan_screen":
								reduce_total += 1
								for ai_f: int in _battle.units.size():
									var au_f: Dictionary = _battle.units[ai_f]
									if ai_f != tgt_i and int(au_f.get("team", 1)) == 0 and int(au_f.get("hp", 0)) > 0 and not bool(au_f.get("cargo", false)):
										if int(_battle.call("distance", _battle.units[tgt_i]["cell"], au_f["cell"])) <= 1:
											_unit_qi[ai_f] = mini(100, int(_unit_qi.get(ai_f, 60)) + 8)
								_spawn_elixir_stage_fx(tgt_i, Color("#7ef2d4"), "青莲护阵")
								WuxiaUiSfx.play(_view, "parry_clang", -4.5)
							elif gs_kind == "blade_guard":
								_unit_qi[tgt_i] = mini(100, int(_unit_qi.get(tgt_i, 0)) + 10)
								_spawn_elixir_stage_fx(tgt_i, Color("#f5c142"), "横刃蓄势")
							if gs_kind in ["fan_screen", "umbrella_deflect"] and (ev.has("push") or ev.has("pushed_to")):
								if hp_before.has(tgt_i):
									ev.erase("push")
									ev.erase("pushed_to")
							if gs_kind == "spear_counter":
								_unit_qi[tgt_i] = mini(100, int(_unit_qi.get(tgt_i, 0)) + 15)
								_spawn_elixir_stage_fx(tgt_i, Color("#e8422e"), "横枪反击")
								if int(_battle.units[idx].get("hp", 0)) > 0 and not bool(actor.get("gate", false)) and int(_battle.call("distance", _battle.units[tgt_i]["cell"], _battle.units[idx]["cell"])) <= 2:
									var sp_dmg := mini(int(_battle.units[idx]["hp"]), 3)
									_battle.units[idx]["hp"] = int(_battle.units[idx]["hp"]) - sp_dmg
									if int(_battle.units[idx]["hp"]) <= 0:
										_battle.defeats.append(str(actor.get("name", "敌手")))
									enemy_events.append({
										"type": "hit",
										"index": tgt_i,
										"target": idx,
										"damage": sp_dmg,
										"from": _battle.units[tgt_i]["cell"],
										"to": _battle.units[idx]["cell"],
										"form": "windup_strike_b",
										"effect": "windup_strike_b",
										"form_label": "横枪反击！",
									})
									skill_cast.emit(str(_battle.units[tgt_i].get("name", "祝红缨")), "横枪反击", true)
									WuxiaUiSfx.play(_view, "counter_clang", -3.0)
						var cur_dmg := int(ev.get("damage", 0))
						if tgt_i == 0 and bool(_build_profile.get("counter_enabled", false)):
							reduce_total += maxi(1, cur_dmg / 5)
						if has_status(idx, "inner"):
							reduce_total += 2
						if has_status(idx, "blind"):
							reduce_total += cur_dmg / 2
						reduce_total += _apply_aegis_guard_if_ready(tgt_i, idx, cur_dmg, ev, enemy_events)
						if reduce_total > 0 and cur_dmg > 1:
							var saved := mini(reduce_total, cur_dmg - 1)
							_battle.units[tgt_i]["hp"] = mini(int(_battle.units[tgt_i]["max_hp"]), int(_battle.units[tgt_i]["hp"]) + saved)
							ev["damage"] = cur_dmg - saved
						if int(_battle.units[tgt_i]["hp"]) > 0:
							_try_enemy_hook_pull_hero(idx, tgt_i, ev)
						var hit_u: Dictionary = _battle.units[tgt_i]
						if bool(ev.get("parried", false)) or int(ev.get("damage", 0)) <= 0:
							combat_mood_triggered.emit(str(hit_u.get("id", "jiang")), str(hit_u.get("name", "侠客")), true, "smile", "格挡卸劲", 1.45)
							_play_stage_audio("perfect_parry_ring" if bool(ev.get("parried", false)) else "parry_clang", 0.5 if bool(ev.get("parried", false)) else 0.35)
						else:
							combat_mood_triggered.emit(str(hit_u.get("id", "jiang")), str(hit_u.get("name", "侠客")), true, "worried", "受击凝防", 1.75)
						# Gongti 3: 寒霜反击心法 — Automatic melee counterattack when Jiang Yanqiu survives a blow
						if tgt_i == 0 and bool(_build_profile.get("counter_enabled", false)) and int(_battle.units[0]["hp"]) > 0 and int(_battle.units[idx]["hp"]) > 0 and not bool(actor.get("gate", false)):
							var dist_ctr := int(_battle.call("distance", _battle.units[0]["cell"], _battle.units[idx]["cell"]))
							if dist_ctr <= 2:
								var c_dmg := mini(int(_battle.units[idx]["hp"]), maxi(2, roundi(float(_battle.units[0].get("power", 4)) * 0.60)))
								_battle.units[idx]["hp"] = int(_battle.units[idx]["hp"]) - c_dmg
								if int(_battle.units[idx]["hp"]) <= 0:
									_battle.defeats.append(str(actor.get("name", "敌手")))
								enemy_events.append({
									"type": "hit",
									"index": 0,
									"target": idx,
									"damage": c_dmg,
									"from": _battle.units[0]["cell"],
									"to": _battle.units[idx]["cell"],
									"form": "songfeng_pierce",
									"form_label": "寒霜反击！",
								})
								skill_cast.emit("江砚秋", "寒霜反击", true)
								WuxiaUiSfx.play(_view, "counter_clang", -3.0)
			_battle.outcome = str(_battle.call("_outcome"))
			if _battle.outcome.is_empty():
				_check_dual_grandmaster_phase()
			if not str(_battle.outcome).is_empty():
				break
		var lim := int(_battle.get("beat_limit")) if _battle.get("beat_limit") != null else 18
		if str(_battle.outcome).is_empty() and _battle.tick >= lim:
			_battle.outcome = "败" if _battle.has_meta("puzzle_spec") else "和"
	if _battle.has_meta("ch0_tutorial_skirmish"):
		for hi: int in range(mini(2, _battle.units.size())):
			var hu: Dictionary = _battle.units[hi]
			if int(hu.get("team", 1)) == 0 and int(hu.get("hp", 0)) < 6:
				hu["hp"] = 6
		_battle.defeats.erase("江砚秋")
		_battle.defeats.erase("沈听岚")
		if str(_battle.outcome) == "败":
			_battle.outcome = ""
		if str(_battle.outcome).is_empty() and _battle.tick >= 1 and _battle.has_method("_trigger_scabbard_sweep"):
			var sweep_raw: Variant = _battle.call("_trigger_scabbard_sweep")
			if sweep_raw is Array:
				for sev: Variant in (sweep_raw as Array):
					if sev is Dictionary:
						enemy_events.append(sev as Dictionary)
			skill_cast.emit("沈听岚", "剑鞘横格 · 收手慢半寸", true)
	_apply_hero_defensive_relics(enemy_events)
	_sync_stage_mask_phases()

	_pending_after_anim = func() -> void:
		if not str(_battle.outcome).is_empty():
			_finish_manual_session_if_ended()
			return
		_begin_player_round()
	_play_manual_events(enemy_events, before_units)


func _review_snapshot() -> Array[Dictionary]:
	var snapshot: Array[Dictionary] = []
	if is_instance_valid(_view) and bool(_view.get("enable_battle_review")):
		snapshot = _battle.units.duplicate(true)
	return snapshot


func _play_manual_events(events: Array[Dictionary], before_units: Array[Dictionary], undoable_move := false) -> void:
	if _wentian != null and _turn_phase == "animating_player":
		# A regular finishing blow also ends any pending cast. Never leave a phantom red cell.
		if int(_wentian.units[_wentian.sanctum_boss].hp) <= 0 and _enemy_locked_intents.erase(_wentian.sanctum_boss):
			for event: Dictionary in events:
				if event.get("target") == _wentian.sanctum_boss and event.type == "hit":
					_wentian_break_event(event)
					break
		_wentian.outcome = _wentian._outcome()
	if is_instance_valid(_view):
		_view.call("_refresh_lineup")
	_push_facings_to_grid()
	if events.is_empty():
		var cb := _pending_after_anim
		_pending_after_anim = Callable()
		if cb.is_valid():
			cb.call()
		return
	# A review beat is an animated action group. The combat clock advances only on enemy turns.
	if not before_units.is_empty():
		var rev_rows: Array = _view.get("_review_rows")
		var beat := rev_rows.size() + 1
		for idx in events.size():
			events[idx]["review_beat"] = beat
			events[idx]["review_action"] = idx
		rev_rows.append({
			"beat": beat,
			"manual_round": _manual_round,
			"before": before_units,
			"after": _battle.units.duplicate(true),
			"events": events.duplicate(true),
			"undoable_move": undoable_move,
		})
	if is_instance_valid(_view) and is_instance_valid(_stage) and bool(_view.get("staged_exchanges")) and _stage.has_method("play_beat"):
		_view.set("_queued_beat", events)
		if not bool(_stage.call("play_beat", events)):
			_on_stage_beat_finished()
	elif is_instance_valid(_view) and is_instance_valid(_stage):
		_stage.call("present", _battle, false, -1, events)
		_view.call("_after_beat", events)
		var cb2 := _pending_after_anim
		_pending_after_anim = Callable()
		if cb2.is_valid():
			cb2.call()
	else:
		var cb3 := _pending_after_anim
		_pending_after_anim = Callable()
		if cb3.is_valid():
			cb3.call()


func _try_mo_puppet_shift(mo_idx: int, attacker_cell: Vector2i) -> bool:
	if _battle == null or mo_idx < 0 or mo_idx >= _battle.units.size():
		return false
	var mu: Dictionary = _battle.units[mo_idx]
	if int(mu.get("hp", 0)) <= 0:
		return false
	var cur_c: Vector2i = mu["cell"]
	var best_c := Vector2i(-1, -1)
	var best_d := -1
	for d in 6:
		var cand := _step_hex(cur_c, d)
		if _is_hex_open(cand):
			var d_atk := int(_battle.call("distance", cand, attacker_cell))
			if d_atk > best_d:
				best_d = d_atk
				best_c = cand
	if best_c != Vector2i(-1, -1):
		mu["cell"] = best_c
		return true
	return false


func _on_stage_beat_finished() -> void:
	if not manual_mode:
		return
	var tmr := _view.get("_timer") as Timer
	if tmr != null:
		tmr.stop()
	var cb := _pending_after_anim
	_pending_after_anim = Callable()
	if cb.is_valid():
		call_deferred("_run_deferred_callback", cb)


func _run_deferred_callback(cb: Callable) -> void:
	if manual_mode and is_instance_valid(_view):
		var tmr := _view.get("_timer") as Timer
		if tmr != null:
			tmr.stop()
	if cb.is_valid():
		cb.call()


func build_settlement_summary() -> Dictionary:
	var allies_arr: Array[Dictionary] = []
	var hp_sum := 0
	var max_sum := 0
	if _battle != null:
		for u_v: Variant in _battle.units:
			if u_v is Dictionary:
				var u := u_v as Dictionary
				if int(u.get("team", 1)) == 0 and not bool(u.get("cargo", false)):
					var cur_h := maxi(0, int(u.get("hp", 0)))
					var max_h := maxi(1, int(u.get("max_hp", 1)))
					hp_sum += cur_h
					max_sum += max_h
					allies_arr.append({
						"id": str(u.get("id", "jiang")),
						"name": str(u.get("short_name", u.get("name", "侠客"))),
						"hp": cur_h,
						"max_hp": max_h,
					})
	var stage_title := ""
	if is_instance_valid(_view) and _view.get("_title_label") is Label:
		stage_title = (_view.get("_title_label") as Label).text
	var terrain_title := ""
	if is_instance_valid(_stage) and _stage.has_method("get_terrain_spec"):
		terrain_title = str((_stage.call("get_terrain_spec") as Dictionary).get("title", ""))
	var out_s := str(_battle.outcome) if _battle != null else ""
	var b_id := str(_battle.get("id")) if (_battle != null and _battle.get("id") != null) else ""
	var stage_meta_id := str(_battle.get_meta("scenic_stage_id", "")) if _battle != null else ""
	if stage_meta_id.is_empty() and is_instance_valid(_view):
		stage_meta_id = str(_view.get_meta("scenic_stage_id", ""))
	return {
		"won": out_s in ["胜", "victory"],
		"outcome": out_s,
		"rounds": _manual_round,
		"total_damage": int(_battle_stats.get("total_damage", 0)),
		"sig_casts": int(_battle_stats.get("sig_casts", 0)),
		"style_triggers": int(_battle_stats.get("style_triggers", 0)),
		"charge_breaks": int(_battle_stats.get("charge_breaks", 0)),
		"lock_dodges": int(_battle_stats.get("lock_dodges", 0)),
		"friendly_fire_tricks": int(_battle_stats.get("friendly_fire_tricks", 0)),
		"collision_chains": int(_battle_stats.get("collision_chains", 0)),
		"pos_duets": int(_battle_stats.get("pos_duets", 0)),
		"challenges": evaluate_battle_challenges(),
		"stage_title": stage_title,
		"terrain_title": terrain_title,
		"allies": allies_arr,
		"hp_ratio": float(hp_sum) / float(maxi(1, max_sum)),
		"equipped_title": AchDir.equipped_title_label(),
		"difficulty": str(SettingsStore.get_val("difficulty", "normal")),
		"spar_id": str(_battle.get_meta("spar_id", b_id)) if _battle != null else "",
		"stage_id": stage_meta_id,
		"is_puzzle": _battle != null and _battle.has_meta("puzzle_spec"),
		"is_tutorial": _battle != null and _battle.has_meta("ch0_tutorial_skirmish"),
		"all_arts_practice": _all_arts_practice,
	}


func request_leave_battle(from_settlement: bool = false) -> void:
	if from_settlement and is_instance_valid(_view):
		_view.set_meta("_settlement_seen_by_player", true)
	if is_instance_valid(_view) and _view.get("_leave") is Button:
		var lb := _view.get("_leave") as Button
		if not lb.disabled:
			lb.pressed.emit()


func request_rematch_battle(open_build := false) -> void:
	rematch_requested.emit(open_build)


func dismiss_first_battle_coach() -> void:
	_first_battle_coach_step = 4
	SettingsStore.mark_first_battle_coach_done(true)
	hud_changed.emit()


func _finish_manual_session_if_ended() -> void:
	_turn_phase = "idle"
	if auto_pilot_enabled:
		auto_pilot_enabled = false
		_auto_pilot_seq += 1
		_auto_pilot_queued_target = NO_CELL
		auto_pilot_changed.emit(false)
	if _first_battle_coach_step < 4 and _battle != null and not str(_battle.outcome).is_empty():
		_first_battle_coach_step = 4
		SettingsStore.mark_first_battle_coach_done(true)
	_preview_threat.clear()
	_enemy_locked_intents.clear()
	_hero_move_origin = NO_CELL
	var grid_f := _tactical_grid()
	if grid_f != null:
		if grid_f.has_method("set_threat_cells"):
			grid_f.call("set_threat_cells", _preview_threat)
		if grid_f.has_method("set_locked_cells"):
			var empty_l_end: Array[Vector2i] = []
			grid_f.call("set_locked_cells", empty_l_end)
		if grid_f.has_method("set_banner_cells"):
			var empty_b_end: Array[Vector2i] = []
			grid_f.call("set_banner_cells", empty_b_end)
	if is_instance_valid(_stage) and _stage.has_method("set_damage_previews"):
		_stage.call("set_damage_previews", {})
	_restore_hidden_for_manual()
	if is_instance_valid(_cmd_panel):
		_cmd_panel.visible = false
	hud_changed.emit()
	if is_instance_valid(_view) and not str(_battle.outcome).is_empty():
		var empty_events: Array[Dictionary] = []
		_view.call("_after_beat", empty_events)
		_play_stage_audio("settlement_victory", 0.0)
		var summary := build_settlement_summary()
		summary["star_reward"] = AchDir.claim_battle_star_reward(summary)
		_set_battle_music_intensity(0.0)
		var _end_bid := str(_battle.get("id")) if (_battle != null and _battle.get("id") != null) else ""
		Telemetry.record_battle_end(_end_bid, str(_battle.outcome) == "胜", int(summary.get("stars", 0)), _manual_round)
		battle_settled.emit(summary)


func _try_ranged_kite_cell(actor_idx: int, actor: Dictionary) -> Vector2i:
	if has_status(actor_idx, "wet_slow"):
		return actor.get("cell", NO_CELL)
	var acell: Vector2i = actor.get("cell", NO_CELL)
	var min_hero_dist := 999
	var target_hero_cell := NO_CELL
	for hi in _battle.units.size():
		var hu: Dictionary = _battle.units[hi]
		if int(hu.get("team", 1)) == 0 and int(hu.get("hp", 0)) > 0:
			var d := int(_battle.call("distance", acell, hu["cell"]))
			if d < min_hero_dist:
				min_hero_dist = d
				target_hero_cell = hu["cell"]
	if min_hero_dist > 1 or target_hero_cell == NO_CELL:
		return acell
	var max_r := maxi(2, int(actor.get("reach", 3)))
	var best_cell := acell
	var best_d := min_hero_dist
	for d_i in 6:
		var cand := _step_hex(acell, d_i)
		if not _is_hex_open(cand):
			continue
		var nd := int(_battle.call("distance", cand, target_hero_cell))
		if nd > best_d and nd <= max_r:
			best_d = nd
			best_cell = cand
	return best_cell


func _nearest_enemy_index(hero_idx: int) -> int:
	var hc: Vector2i = _battle.units[hero_idx]["cell"]
	var best_i := -1
	var best_d := 999
	for i in _battle.units.size():
		var u: Dictionary = _battle.units[i]
		if int(u.get("team", 0)) == 1 and int(u.get("hp", 0)) > 0:
			var d := int(_battle.call("distance", hc, u["cell"]))
			if d < best_d:
				best_d = d
				best_i = i
	return best_i


# ==============================================================================
# UNIFIED MODERN TURN-BASED AI AUTO-PILOT ([B] 自动托管)
# ==============================================================================
func toggle_auto_pilot() -> bool:
	set_auto_pilot(not auto_pilot_enabled)
	return auto_pilot_enabled


func set_auto_pilot(enabled: bool) -> void:
	if enabled and not manual_mode:
		set_manual_mode(true)
	if auto_pilot_enabled == enabled:
		return
	auto_pilot_enabled = enabled
	_auto_pilot_seq += 1
	_auto_pilot_queued_skill_id = ""
	_auto_pilot_queued_target = NO_CELL
	if is_instance_valid(_view):
		WuxiaUiSfx.play(_view, "scroll_flip", -6.0)
	auto_pilot_changed.emit(auto_pilot_enabled)
	hud_changed.emit()
	if auto_pilot_enabled:
		if is_instance_valid(_view) and not bool(_view.get("_running")):
			var start_btn := _view.get("_start") as Button
			if start_btn != null and start_btn.visible and not start_btn.disabled:
				start_btn.pressed.emit()
				return
		if _turn_phase == "player_input" and _active_hero >= 0:
			_schedule_auto_pilot_step()


func _schedule_auto_pilot_step() -> void:
	if not auto_pilot_enabled or not manual_mode or _turn_phase != "player_input" or _active_hero < 0:
		return
	if not is_inside_tree():
		return
	_auto_pilot_seq += 1
	var seq := _auto_pilot_seq
	var delay_s := clampf(0.24 / maxf(0.5, _battle_speed), 0.08, 0.36)
	get_tree().create_timer(delay_s).timeout.connect(func() -> void:
		if seq != _auto_pilot_seq or not auto_pilot_enabled or not manual_mode:
			return
		if _turn_phase != "player_input" or _active_hero < 0:
			return
		run_auto_pilot_turn_now()
	)


func run_auto_pilot_turn_now() -> bool:
	if not manual_mode or _turn_phase != "player_input" or _active_hero < 0 or _battle == null:
		return false
	if not str(_battle.outcome).is_empty():
		return false
	var hero_u: Dictionary = _battle.units[_active_hero]
	var hero_cell: Vector2i = hero_u.get("cell", NO_CELL)

	# 0. Complete second half of a queued move -> attack sequence
	if _auto_pilot_queued_target != NO_CELL:
		var q_sid := _auto_pilot_queued_skill_id
		var q_tgt := _auto_pilot_queued_target
		_auto_pilot_queued_skill_id = ""
		_auto_pilot_queued_target = NO_CELL
		var q_sk := _find_skill(_active_hero, q_sid)
		if not q_sk.is_empty():
			var q_res := _compute_aoe_for_target(hero_cell, q_tgt, q_sk)
			var q_hits: Array[Vector2i] = q_res["hits"]
			if not q_hits.is_empty():
				select_skill(q_sid)
				return _execute_hero_skill(q_sk, q_tgt, q_res["aoe"] as Array[Vector2i], q_hits)

	# 1. Self-heal elixir if dangerously low HP
	var cur_hp := int(hero_u.get("hp", 10))
	var max_hp := maxi(1, int(hero_u.get("max_hp", 10)))
	if cur_hp * 10 <= max_hp * 4 and int(_elixir_stock.get("elixir_heal_dew", 0)) > 0:
		use_elixir("elixir_heal_dew")

	# 2. Tianshu emergency/AOE boost when >= 75 Qi and >= 2 living foes
	var cur_qi := int(_unit_qi.get(_active_hero, 0))
	var living_enemies := 0
	for eu_v: Variant in _battle.units:
		if eu_v is Dictionary and int((eu_v as Dictionary).get("team", 0)) == 1 and int((eu_v as Dictionary).get("hp", 0)) > 0:
			living_enemies += 1
	if cur_qi >= 75 and living_enemies >= 2:
		for ts_v: Variant in (_build_profile.get("tianshu_arts", []) as Array):
			if ts_v is Dictionary:
				var ts_id := str((ts_v as Dictionary).get("id", ""))
				if not bool(_tianshu_used.get(ts_id, false)) and cur_qi >= int((ts_v as Dictionary).get("qi", 25)):
					cast_tianshu(ts_id)
					cur_qi = int(_unit_qi.get(_active_hero, 0))
					break

	# 3. Collect charging & locked danger cells to avoid standing in lethal zones unnecessarily
	var danger_set: Dictionary = {}
	for dc: Vector2i in get_all_locked_danger_cells():
		danger_set[dc] = true

	var t_spec := _active_terrain_spec()
	var cds: Dictionary = _unit_cd.get(_active_hero, {})
	var skills := _skills_for_hero(_active_hero)
	var usable_skills: Array[Dictionary] = []
	for sk: Dictionary in skills:
		var sid := str(sk["id"])
		var cost := int(sk.get("qi", 0))
		var rem_cd := int(cds.get(sid, 0))
		if (cost <= 0 or cur_qi >= cost) and rem_cd <= 0:
			usable_skills.append(sk)

	var cand_positions: Array[Vector2i] = [hero_cell]
	if not _hero_moved:
		for rh: Vector2i in _reachable_hexes:
			cand_positions.append(rh)

	var best_score := -999999.0
	var best_move := hero_cell
	var best_skill := {}
	var best_click := NO_CELL
	var best_aoe: Array[Vector2i] = []
	var best_hits: Array[Vector2i] = []

	var mech_cells: Array[Vector2i] = []
	if _battle.has_method("get_mechanism_cells"):
		mech_cells.assign(_battle.call("get_mechanism_cells"))
	var lock_urgent := (_wentian != null and not _wentian.sanctum_lock.is_empty())
	if not lock_urgent:
		for eu_chk: Variant in _battle.units:
			if eu_chk is Dictionary and int((eu_chk as Dictionary).get("team", 0)) == 1 and int((eu_chk as Dictionary).get("hp", 0)) > 0:
				if bool((eu_chk as Dictionary).get("charging", false)) or int((eu_chk as Dictionary).get("sword_shield", 0)) > 0:
					lock_urgent = true
					break

	for pos: Vector2i in cand_positions:
		var pos_bonus := 0.0
		if not t_spec.is_empty() and _is_on_terrain_cell(pos, t_spec):
			pos_bonus += 10.0
		if danger_set.has(pos):
			pos_bonus -= 22.0
		elif danger_set.has(hero_cell):
			pos_bonus += 18.0
		if _find_aegis_partner(_active_hero, pos) >= 0:
			pos_bonus += 10.0
		for mc: Vector2i in mech_cells:
			if int(_battle.call("distance", pos, mc)) <= 1:
				pos_bonus += 54.0 if lock_urgent else 26.0
				break
		for sk: Dictionary in usable_skills:
			var shape := str(sk.get("shape", "single"))
			if shape == "guard_stance":
				continue
			if shape == "self_aura":
				var ally_hurt := 0
				for au_v: Variant in _battle.units:
					if au_v is Dictionary and int((au_v as Dictionary).get("team", 1)) == 0:
						var ah := int((au_v as Dictionary).get("hp", 0))
						var amh := maxi(1, int((au_v as Dictionary).get("max_hp", 1)))
						if ah > 0 and ah * 10 <= amh * 6:
							ally_hurt += 1
				if ally_hurt > 0:
					var s_res := _compute_aoe_for_target(pos, pos, sk)
					var s_hits: Array[Vector2i] = s_res["hits"]
					var sc_h := 28.0 * float(ally_hurt) + float(s_hits.size()) * 14.0 + pos_bonus
					if sc_h > best_score:
						best_score = sc_h
						best_move = pos
						best_skill = sk
						best_click = pos
						best_aoe.assign(s_res["aoe"])
						best_hits.assign(s_hits)
				continue

			for ti: int in _battle.units.size():
				var tu: Dictionary = _battle.units[ti]
				if int(tu.get("team", 0)) != 1 or int(tu.get("hp", 0)) <= 0:
					continue
				var tcell: Vector2i = tu["cell"]
				var res := _compute_aoe_for_target(pos, tcell, sk)
				var hits: Array[Vector2i] = res["hits"]
				if hits.is_empty():
					continue
				var sc := pos_bonus + float(hits.size()) * 16.0
				var mult_sk := float(sk.get("mult", 1.0))
				sc += mult_sk * 18.0
				if bool(sk.get("combo", false)) or bool(sk.get("style_sig", false)) or ("wentian" in str(sk.get("id", ""))):
					sc += 24.0
				for hc: Vector2i in hits:
					var h_uid := int(_battle.call("unit_at", hc))
					if h_uid >= 0:
						var hu: Dictionary = _battle.units[h_uid]
						var atk_from := _best_blink_flank_cell(pos, hc) if shape == "blink_flank" else pos
						var pinfo := _positioning_info(atk_from, h_uid)
						var pmult := float(pinfo["mult"])
						sc += (pmult - 1.0) * 55.0
						if (bool(hu.get("charging", false)) or _enemy_locked_intents.has(h_uid)) and (bool(sk.get("breaks", false)) or pmult >= 1.30):
							sc += 48.0
						if _wentian != null and h_uid == _wentian.sanctum_boss and _wentian.damage_capacity(hu) == 0:
							# Do not waste a finishing art into the transition if the other rival can be hit.
							sc -= 50.0
						var est := roundi(float(hero_u.get("power", 4)) * mult_sk * pmult)
						if est >= int(hu.get("hp", 1)):
							sc += 36.0
						if not bool(sk.get("combo", false)) and not _flank_followup_used_round.has(_active_hero) and _find_flanking_ally(_active_hero, pos, hc) >= 0:
							sc += 24.0
						if shape == "single_push" or int(sk.get("push", 0)) > 0:
							var kb_ai := _preview_knockback_outcome(pos, h_uid, maxi(1, int(sk.get("push", 1))))
							if int(kb_ai.get("crash_dmg", 0)) > 0 or int(kb_ai.get("edge_dmg", 0)) > 0:
								sc += 28.0
							if bool(kb_ai.get("into_lock_zone", false)) or bool(kb_ai.get("breaks_self_lock", false)):
								sc += 32.0
				if pos == hero_cell:
					sc += 1.5
				if sc > best_score:
					best_score = sc
					best_move = pos
					best_skill = sk
					best_click = tcell
					best_aoe.assign(res["aoe"])
					best_hits.assign(hits)

	if not best_skill.is_empty() and best_click != NO_CELL:
		var picked_sid := str(best_skill["id"])
		select_skill(picked_sid)
		if best_move != hero_cell and not _hero_moved:
			_auto_pilot_queued_skill_id = picked_sid
			_auto_pilot_queued_target = best_click
			return _execute_hero_move(best_move)
		return _execute_hero_skill(best_skill, best_click, best_aoe, best_hits)

	# 4. No attack available this turn: advance toward nearest foe, then meditate!
	if not _hero_moved and not _reachable_hexes.is_empty():
		var ne := _nearest_enemy_index(_active_hero)
		if ne >= 0:
			var ecell: Vector2i = _battle.units[ne]["cell"]
			var cur_d := int(_battle.call("distance", hero_cell, ecell))
			var best_step := NO_CELL
			var best_step_sc := -9999.0
			for rh: Vector2i in _reachable_hexes:
				var nd := int(_battle.call("distance", rh, ecell))
				var s_sc := float(cur_d - nd) * 15.0
				if not t_spec.is_empty() and _is_on_terrain_cell(rh, t_spec):
					s_sc += 8.0
				if danger_set.has(rh):
					s_sc -= 10.0
				for mc_s: Vector2i in mech_cells:
					if int(_battle.call("distance", rh, mc_s)) <= 1:
						s_sc += 60.0 if lock_urgent else 35.0
						break
					elif int(_battle.call("distance", rh, mc_s)) < int(_battle.call("distance", hero_cell, mc_s)):
						s_sc += 14.0 if lock_urgent else 6.0
				if s_sc > best_step_sc:
					best_step_sc = s_sc
					best_step = rh
			if best_step != NO_CELL and best_step_sc > 0.0:
				return _execute_hero_move(best_step)

	end_hero_turn_with_meditation()
	return true
