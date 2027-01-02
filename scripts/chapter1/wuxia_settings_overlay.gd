extends PanelContainer
class_name WuxiaSettingsOverlay

## 宋纸「系统设置」浮层：清音/音效音量、演武默认倍速、三档难度、触控点按查与小屏精简开关。

signal settings_changed(settings: Dictionary)
signal closed

const Store := preload("res://scripts/chapter1/wuxia_settings_store.gd")
const Telemetry := preload("res://scripts/chapter1/wuxia_playtest_telemetry.gd")

const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const PAPER_CARD := Color(0.98, 0.96, 0.92, 0.80)
const INK := Color("#1e2521")
const MUTED := Color("#546058")
const JADE := Color("#1d5a48")
const CRIMSON := Color("#943023")
const GOLD := Color("#c49746")

var _settings: Dictionary = {}
var _frame: PanelContainer


func _init() -> void:
	name = "WuxiaSettingsOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1370
	var bd := StyleBoxFlat.new()
	bd.bg_color = Color(0.16, 0.19, 0.17, 0.36)
	add_theme_stylebox_override("panel", bd)


func _ready() -> void:
	if not resized.is_connected(_sync_responsive_size):
		resized.connect(_sync_responsive_size)


func _sync_responsive_size() -> void:
	if not is_instance_valid(_frame):
		return
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2.ZERO
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = size if (size.x > 0.0 and size.y > 0.0) else Vector2(1440.0, 900.0)
	_frame.custom_minimum_size = Vector2(minf(780.0, maxf(320.0, vp.x - 16.0)), minf(685.0, maxf(340.0, vp.y - 16.0)))


func open_settings(theme_res: Theme = null) -> void:
	if theme_res != null:
		theme = theme_res
	_settings = Store.load_settings()
	_rebuild()


func _style_box(bg: Color, border: Color, bw := 1, rad := 7, pad := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(rad)
	s.set_content_margin_all(pad)
	return s


func _lbl(txt: String, fs: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _btn(txt: String, nm: String, cb: Callable, active := false) -> Button:
	var b := Button.new()
	b.name = nm
	b.text = txt
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", 15)
	var bg := Color(0.86, 0.94, 0.90, 0.88) if active else Color(0.97, 0.95, 0.91, 0.82)
	var br := Color(0.38, 0.59, 0.51, 0.76) if active else Color(0.58, 0.66, 0.62, 0.62)
	var fg := Color("#143d30") if active else INK
	b.add_theme_stylebox_override("normal", _style_box(bg, br, 1, 8, 7))
	b.add_theme_stylebox_override("hover", _style_box(Color(0.80, 0.91, 0.86, 0.95) if active else Color(0.91, 0.96, 0.93, 0.90), GOLD, 1, 8, 7))
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.pressed.connect(cb)
	return b


func _apply_update(key: String, val: Variant) -> void:
	_settings = Store.set_val(key, val)
	settings_changed.emit(_settings)
	_rebuild()


func _rebuild() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	frame.name = "SettingsCard"
	_frame = frame
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2.ZERO
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = size if (size.x > 0.0 and size.y > 0.0) else Vector2(1440.0, 900.0)
	frame.custom_minimum_size = Vector2(minf(780.0, maxf(320.0, vp.x - 16.0)), minf(685.0, maxf(340.0, vp.y - 16.0)))
	frame.add_theme_stylebox_override("panel", _style_box(PAPER, Color(0.66, 0.63, 0.52, 0.72), 1, 12, 14 if vp.x < 720.0 else 18))
	center.add_child(frame)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	frame.add_child(root)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root.add_child(hdr)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_theme_constant_override("separation", 2)
	tv.add_child(_lbl("系统设置 · 声画与战棋手感", 24, INK))
	tv.add_child(_lbl("所有选项即时保存，手机与桌面切换同样顺手。", 15, JADE))
	hdr.add_child(tv)
	hdr.add_child(_btn("恢复默认声画", "SettingsResetAudioBtn", func() -> void:
		var def_st := Store.defaults()
		var cur_st := Store.load_settings()
		cur_st["music_volume"] = float(def_st["music_volume"])
		cur_st["voice_volume"] = float(def_st["voice_volume"])
		cur_st["sfx_volume"] = float(def_st["sfx_volume"])
		cur_st["ambient_volume"] = float(def_st["ambient_volume"])
		_settings = Store.save_settings(cur_st)
		settings_changed.emit(_settings)
		_rebuild()
	, false))
	hdr.add_child(_btn("合上 [Esc]", "CloseSettingsButton", func() -> void: closed.emit(), false))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	scroll.add_child(list)

	# 1. Music Volume
	var mvol := float(_settings.get("music_volume", 0.85))
	var mcard := PanelContainer.new()
	mcard.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 7, 10))
	list.add_child(mcard)
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 6)
	mcard.add_child(mv)
	var mhdr := HBoxContainer.new()
	mhdr.add_theme_constant_override("separation", 8)
	mv.add_child(mhdr)
	var mlbl := _lbl("◆ 清音配乐音量：%d%%" % roundi(mvol * 100.0), 17, INK)
	mlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mhdr.add_child(mlbl)
	for mp: Array in [[0.0, "静音", "mute"], [0.4, "40%", "40"], [0.85, "85%", "85"], [1.0, "100%", "100"]]:
		var pv := float(mp[0])
		var active_m := absf(mvol - pv) < 0.06
		mhdr.add_child(_btn(str(mp[1]), "MusicPresetBtn_" + str(mp[2]), func() -> void: _apply_update("music_volume", pv), active_m))

	# 1b. Voice Acting Volume
	var vvol := float(_settings.get("voice_volume", 0.90))
	var vcard := PanelContainer.new()
	vcard.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 7, 10))
	list.add_child(vcard)
	var vv := VBoxContainer.new()
	vv.add_theme_constant_override("separation", 6)
	vcard.add_child(vv)
	var vhdr := HBoxContainer.new()
	vhdr.add_theme_constant_override("separation", 8)
	vv.add_child(vhdr)
	var vlbl := _lbl("◆ 人声配音音量：%d%%" % roundi(vvol * 100.0), 17, INK)
	vlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vhdr.add_child(vlbl)
	for vp_it: Array in [[0.0, "静音", "mute"], [0.5, "50%", "50"], [0.9, "90%", "90"], [1.0, "100%", "100"]]:
		var pv_v := float(vp_it[0])
		var active_v := absf(vvol - pv_v) < 0.06
		vhdr.add_child(_btn(str(vp_it[1]), "VoicePresetBtn_" + str(vp_it[2]), func() -> void: _apply_update("voice_volume", pv_v), active_v))

	# 2. SFX Volume
	var svol := float(_settings.get("sfx_volume", 0.85))
	var scard := PanelContainer.new()
	scard.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 7, 10))
	list.add_child(scard)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	scard.add_child(sv)
	var shdr := HBoxContainer.new()
	shdr.add_theme_constant_override("separation", 8)
	sv.add_child(shdr)
	var slbl := _lbl("◆ 金铁打击与界面音效：%d%%" % roundi(svol * 100.0), 17, INK)
	slbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shdr.add_child(slbl)
	for sp: Array in [[0.0, "静音", "mute"], [0.4, "40%", "40"], [0.85, "85%", "85"], [1.0, "100%", "100"]]:
		var pv_s := float(sp[0])
		var active_s := absf(svol - pv_s) < 0.06
		shdr.add_child(_btn(str(sp[1]), "SfxPresetBtn_" + str(sp[2]), func() -> void: _apply_update("sfx_volume", pv_s), active_s))

	# 2b. Ambient Soundscape Volume
	var avol := float(_settings.get("ambient_volume", 0.75))
	var acard := PanelContainer.new()
	acard.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 7, 10))
	list.add_child(acard)
	var av := VBoxContainer.new()
	av.add_theme_constant_override("separation", 6)
	acard.add_child(av)
	var ahdr := HBoxContainer.new()
	ahdr.add_theme_constant_override("separation", 8)
	av.add_child(ahdr)
	var albl := _lbl("◆ 环境雨风声景音量：%d%%" % roundi(avol * 100.0), 17, INK)
	albl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ahdr.add_child(albl)
	for ap: Array in [[0.0, "静音", "mute"], [0.4, "40%", "40"], [0.75, "75%", "75"], [1.0, "100%", "100"]]:
		var pv_a := float(ap[0])
		var active_a := absf(avol - pv_a) < 0.06
		ahdr.add_child(_btn(str(ap[1]), "AmbientPresetBtn_" + str(ap[2]), func() -> void: _apply_update("ambient_volume", pv_a), active_a))

	# 3. Default Combat Speed
	var dspd := float(_settings.get("default_speed", 0.5))
	var spd_card := PanelContainer.new()
	spd_card.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 7, 10))
	list.add_child(spd_card)
	var sp_row := HBoxContainer.new()
	sp_row.add_theme_constant_override("separation", 10)
	spd_card.add_child(sp_row)
	var spl := _lbl("◆ 战棋默认演武倍速（入阵自动应用）", 17, INK)
	spl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp_row.add_child(spl)
	sp_row.add_child(_btn("0.5x 慢速", "SpeedBtn_05x", func() -> void: _apply_update("default_speed", 0.5), dspd < 0.75))
	sp_row.add_child(_btn("1x 常速", "SpeedBtn_1x", func() -> void: _apply_update("default_speed", 1.0), dspd >= 0.75 and dspd < 1.5))
	sp_row.add_child(_btn("2x 疾速", "SpeedBtn_2x", func() -> void: _apply_update("default_speed", 2.0), dspd >= 1.5 and dspd < 2.5))
	sp_row.add_child(_btn("3x 极速", "SpeedBtn_3x", func() -> void: _apply_update("default_speed", 3.0), dspd >= 2.5))

	# 4. Difficulty Mode
	var cur_diff := str(_settings.get("difficulty", "normal"))
	var diff_card := PanelContainer.new()
	diff_card.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 7, 10))
	list.add_child(diff_card)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 6)
	diff_card.add_child(dv)
	dv.add_child(_lbl("◆ 江湖试剑难度（对战即时生效，残局保持定格）", 17, INK))
	var d_row := HBoxContainer.new()
	d_row.add_theme_constant_override("separation", 8)
	dv.add_child(d_row)
	for did: String in ["story", "normal", "master", "grandmaster"]:
		var dmeta: Dictionary = Store.DIFFICULTIES[did]
		var is_d := (cur_diff == did)
		var db := _btn(str(dmeta["label"]), "DiffBtn_" + did, func() -> void: _apply_update("difficulty", did), is_d)
		db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		d_row.add_child(db)
	var active_meta := Store.difficulty_meta(cur_diff)
	dv.add_child(_lbl("当前效果：%s" % str(active_meta.get("desc", "")), 14, CRIMSON))

	# 5. Touch & Compact HUD Toggles
	var touch_on := bool(_settings.get("touch_inspect", true))
	var confirm_on := bool(_settings.get("touch_confirm_tap", false))
	var compact_on := bool(_settings.get("compact_hud", false))
	var ux_card := PanelContainer.new()
	ux_card.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 7, 10))
	list.add_child(ux_card)
	var uxv := VBoxContainer.new()
	uxv.add_theme_constant_override("separation", 8)
	ux_card.add_child(uxv)
	var t_row := HBoxContainer.new()
	t_row.add_theme_constant_override("separation", 10)
	uxv.add_child(t_row)
	var tl := _lbl("◆ 点按格位查看：轻点空地利格或射程外敌手可切换规则/意图详情", 16, INK, true)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_row.add_child(tl)
	t_row.add_child(_btn("已开启" if touch_on else "已关闭", "TouchInspectToggleBtn", func() -> void: _apply_update("touch_inspect", not touch_on), touch_on))

	var tc_row := HBoxContainer.new()
	tc_row.add_theme_constant_override("separation", 10)
	uxv.add_child(tc_row)
	var tcl := _lbl("◆ 触屏防误点二次确认：首点预览落点与伤害，再点同一格确认执行", 16, INK, true)
	tcl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tc_row.add_child(tcl)
	tc_row.add_child(_btn("已开启" if confirm_on else "已关闭", "TouchConfirmToggleBtn", func() -> void: _apply_update("touch_confirm_tap", not confirm_on), confirm_on))

	var c_row := HBoxContainer.new()
	c_row.add_theme_constant_override("separation", 10)
	uxv.add_child(c_row)
	var cl := _lbl("◆ 精简小屏界面：手机或小窗口游玩时收窄战棋立绘卡与招式栏", 16, INK, true)
	cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c_row.add_child(cl)
	c_row.add_child(_btn("精简模式" if compact_on else "标准宽松", "CompactHudToggleBtn", func() -> void: _apply_update("compact_hud", not compact_on), compact_on))

	# 6. Graphics Quality Tier
	var cur_gfx := str(_settings.get("graphics_quality", "high"))
	if not Store.GRAPHICS_PRESETS.has(cur_gfx):
		cur_gfx = "high"
	var gfx_card := PanelContainer.new()
	gfx_card.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 7, 10))
	list.add_child(gfx_card)
	var gv := VBoxContainer.new()
	gv.add_theme_constant_override("separation", 6)
	gfx_card.add_child(gv)
	gv.add_child(_lbl("◆ 画面与阴影档位（实时切换软阴影采样、超采样与环境粒子）", 17, INK))
	var g_row := HBoxContainer.new()
	g_row.add_theme_constant_override("separation", 8)
	gv.add_child(g_row)
	for gid: String in ["high", "balanced", "lite"]:
		var gmeta: Dictionary = Store.GRAPHICS_PRESETS[gid]
		var is_g := (cur_gfx == gid)
		var gb := _btn(str(gmeta["label"]), "GfxBtn_" + gid, func() -> void: _apply_update("graphics_quality", gid), is_g)
		gb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g_row.add_child(gb)
	var g_prof := Store.graphics_profile(cur_gfx)
	gv.add_child(_lbl("当前方案：%s" % str(g_prof.get("desc", "")), 14, JADE))
	var fps_on := bool(_settings.get("show_fps", false))
	var fps_row := HBoxContainer.new()
	fps_row.add_theme_constant_override("separation", 10)
	gv.add_child(fps_row)
	var fps_lbl := _lbl("实时帧率浮标：左下角显示帧率、帧耗时与阴影档位（快捷键 F3）", 15, INK, true)
	fps_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fps_row.add_child(fps_lbl)
	fps_row.add_child(_btn("已开启" if fps_on else "已关闭", "ShowFpsToggleBtn", func() -> void: _apply_update("show_fps", not fps_on), fps_on))

	# 7. UI Font Scale Preset
	var cur_fs := str(_settings.get("ui_font_scale", "comfort"))
	if not Store.FONT_SCALE_PRESETS.has(cur_fs):
		cur_fs = "comfort"
	var fs_card := PanelContainer.new()
	fs_card.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 7, 10))
	list.add_child(fs_card)
	var fsv := VBoxContainer.new()
	fsv.add_theme_constant_override("separation", 6)
	fs_card.add_child(fsv)
	fsv.add_child(_lbl("◆ 圆润字号与界面比例（桌面 4K 即时缩放，手机横屏自动适配）", 17, INK))
	var fs_row := HBoxContainer.new()
	fs_row.add_theme_constant_override("separation", 8)
	fsv.add_child(fs_row)
	for fid: String in ["compact", "comfort", "large"]:
		var fmeta: Dictionary = Store.FONT_SCALE_PRESETS[fid]
		var is_f := (cur_fs == fid)
		var fb := _btn(str(fmeta["label"]), "FontScaleBtn_" + fid, func() -> void: _apply_update("ui_font_scale", fid), is_f)
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fs_row.add_child(fb)
	var f_prof := Store.font_scale_profile(cur_fs)
	fsv.add_child(_lbl("当前档位：%s" % str(f_prof.get("desc", "")), 14, JADE))

	# 8. Opt-in Local Playtest Telemetry Export (Zero External Network / Zero Save-Fingerprint Impact)
	var tel_sum := Telemetry.build_summary()
	var tel_card := PanelContainer.new()
	tel_card.name = "TelemetryReportCard"
	tel_card.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 7, 10))
	list.add_child(tel_card)
	var tel_v := VBoxContainer.new()
	tel_v.add_theme_constant_override("separation", 6)
	tel_card.add_child(tel_v)
	tel_v.add_child(_lbl("◆ 试玩遥测与盲测手感报告（纯本地匿名，不联网、不影响存档）", 17, INK))
	var tel_stat_txt := "战局：%d 场（胜率 %d%%） · 手操占比：%d%% · 撤回：%d 次 · 绝学/合击：%d/%d · 手柄操作：%d" % [
		int(tel_sum.get("attempts", 0)),
		int(tel_sum.get("win_rate_pct", 0)),
		int(tel_sum.get("manual_ratio_pct", 100)),
		int(tel_sum.get("undos", 0)),
		int(tel_sum.get("ultimates", 0)),
		int(tel_sum.get("duets", 0)),
		int(tel_sum.get("gamepad_inputs", 0)),
	]
	var tel_lbl := _lbl(tel_stat_txt, 14, JADE, true)
	tel_lbl.name = "TelemetrySummaryLabel"
	tel_v.add_child(tel_lbl)
	var tel_row := HBoxContainer.new()
	tel_row.add_theme_constant_override("separation", 8)
	tel_v.add_child(tel_row)
	var copy_btn := _btn("复制试玩报告 JSON", "CopyTelemetryBtn", func() -> void:
		var rep := Telemetry.export_report_json()
		if DisplayServer.get_name() != "headless":
			DisplayServer.clipboard_set(rep)
		tel_lbl.text = "已复制 %d 字节匿名试玩报告至剪贴板，可直接粘贴反馈手感！" % rep.length()
	, false)
	tel_row.add_child(copy_btn)
	tel_row.add_child(_btn("清空本地统计", "ClearTelemetryBtn", func() -> void:
		Telemetry.clear_telemetry()
		_rebuild()
	, false))


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed and (event as InputEventJoypadButton).button_index == JOY_BUTTON_B:
		accept_event()
		closed.emit()
		return
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		accept_event()
		closed.emit()
