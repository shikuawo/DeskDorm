extends Control

signal close_me
signal pick(id: String)

var EDGE := Color("e87333")
var BG := Color("fbeee2")
var CARD := Color("fffcf7")
var CARD_EDGE := Color(EDGE, 0.26)
var ROW_LINE := Color(EDGE, 0.13)
var INK := Color("452b1f")
var MUTED := Color("a27c67")
var TITLE := Color("d6783f")
var FIELD := Color("fffaf3")
var HOVER := Color("ffe8d4")
var PRESS := Color("ffdcc0")
var NAV_ON := Color("ffdcbf")
var NAV_HOVER := Color("fff1e4")
const HEART := Color("f0688a")
var SW_OFF := Color("ecdccd")
var FACE_BG := Color("ffe9d6")
var SHADOW := Color("bf6126")
var BAR_BG := Color("f6dccb")

const SIDE_W := 200
const TILE_GAP := 8
const TILE_EDGE := 2
const FACE := 160
var FULL_COL := Color("f39a4c")

var provider: Callable
var font: Font
var bold: Font
var face: Texture2D
var icon_dir := ""
var tab_i := 0
var spec := {}
var sig := ""
var refresh_left := 0.0
var built := false
var frameless := false
var icon_cache := {}
var roster: Array = []
var roster_sig := ""
var face_box: Control
var grid: GridContainer

var face_rect: TextureRect
var name_l: Label
var line_l: Label
var sub_l: Label
var lv_l: Label
var pts_l: Label
var heart_bar: Bar
var full_l: Label
var full_t: Label
var full_bar: Bar
var nav_box: VBoxContainer
var quit_box: VBoxContainer
var page_l: Label
var scroll: ScrollContainer
var body: VBoxContainer


func setup(f: Font, fb: Font) -> void:
	font = f
	bold = fb
	_build()


func _build() -> void:
	if built:
		return
	built = true
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = _theme()
	if frameless:
		var bp := Panel.new()
		bp.add_theme_stylebox_override("panel", _sb(BG, Color(EDGE, 0.22), 1, 14))
		bp.set_anchors_preset(Control.PRESET_FULL_RECT)
		bp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bp)
	else:
		var bg := ColorRect.new()
		bg.color = BG
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)
	var mg := MarginContainer.new()
	mg.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in [["left", 16], ["right", 8], ["top", 16], ["bottom", 4]]:
		mg.add_theme_constant_override("margin_" + side[0], side[1])
	add_child(mg)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 16)
	mg.add_child(hb)
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(SIDE_W, 0)
	side.add_theme_constant_override("separation", 0)
	hb.add_child(side)
	var fc := CenterContainer.new()
	side.add_child(fc)
	var fp := Panel.new()
	fp.custom_minimum_size = Vector2(FACE, FACE)
	var fsb := _sb(FACE_BG, EDGE, 2, 28)
	fsb.shadow_color = Color(SHADOW, 0.14)
	fsb.shadow_size = 6
	fsb.shadow_offset = Vector2(0, 2)
	fp.add_theme_stylebox_override("panel", fsb)
	fp.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	fc.add_child(fp)
	face_box = fp
	face_rect = TextureRect.new()
	face_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	face_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	face_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	fp.add_child(face_rect)
	var rim := Panel.new()
	var rsb := _sb(Color(0, 0, 0, 0), EDGE, 2, 28)
	rsb.draw_center = false
	rim.add_theme_stylebox_override("panel", rsb)
	rim.set_anchors_preset(Control.PRESET_FULL_RECT)
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fp.add_child(rim)
	grid = GridContainer.new()
	grid.add_theme_constant_override("h_separation", TILE_GAP)
	grid.add_theme_constant_override("v_separation", TILE_GAP)
	grid.visible = false
	fc.add_child(grid)
	_gap(side, 10)
	name_l = _label("", 22, INK, bold)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side.add_child(name_l)
	line_l = _label("", 14, INK)
	line_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(line_l)
	sub_l = _label("", 12, MUTED)
	sub_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(sub_l)
	_gap(side, 10)
	var lr := HBoxContainer.new()
	lr.add_theme_constant_override("separation", 4)
	side.add_child(lr)
	lv_l = _label("", 13, HEART.darkened(0.12), bold)
	lv_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lr.add_child(lv_l)
	pts_l = _label("", 12, MUTED)
	lr.add_child(pts_l)
	_gap(side, 4)
	heart_bar = Bar.new()
	heart_bar.bg = BAR_BG
	heart_bar.custom_minimum_size = Vector2(0, 8)
	side.add_child(heart_bar)
	_gap(side, 10)
	var fr := HBoxContainer.new()
	fr.add_theme_constant_override("separation", 4)
	side.add_child(fr)
	full_l = _label("", 13, FULL_COL.darkened(0.25), bold)
	full_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fr.add_child(full_l)
	full_t = _label("", 12, MUTED)
	fr.add_child(full_t)
	_gap(side, 4)
	full_bar = Bar.new()
	full_bar.bg = BAR_BG
	full_bar.col = FULL_COL
	full_bar.custom_minimum_size = Vector2(0, 8)
	side.add_child(full_bar)
	_gap(side, 16)
	nav_box = VBoxContainer.new()
	nav_box.add_theme_constant_override("separation", 3)
	side.add_child(nav_box)
	var push := Control.new()
	push.size_flags_vertical = Control.SIZE_EXPAND_FILL
	push.mouse_filter = Control.MOUSE_FILTER_IGNORE
	side.add_child(push)
	quit_box = VBoxContainer.new()
	side.add_child(quit_box)
	_gap(side, 12)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	hb.add_child(right)
	page_l = _label("", 19, INK, bold)
	var pm := MarginContainer.new()
	pm.add_theme_constant_override("margin_left", 4)
	pm.add_theme_constant_override("margin_top", 2)
	pm.add_child(page_l)
	right.add_child(pm)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(scroll)
	var bm := MarginContainer.new()
	bm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bm.add_theme_constant_override("margin_right", 8)
	bm.add_theme_constant_override("margin_bottom", 12)
	bm.add_theme_constant_override("margin_left", 2)
	scroll.add_child(bm)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	bm.add_child(body)
	if frameless:
		var x := XBtn.new()
		x.ink = MUTED
		x.hot = Color(EDGE, 0.1)
		x.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		x.offset_left = -44.0
		x.offset_right = -14.0
		x.offset_top = 12.0
		x.offset_bottom = 42.0
		x.hit.connect(func(): close_me.emit())
		add_child(x)
		_grips()


func _grips() -> void:
	const T := 5.0
	const C := 12.0
	var specs := [
		[DisplayServer.WINDOW_EDGE_TOP, Control.CURSOR_VSIZE, [0, 0, 1, 0], [C, 0, -C, T]],
		[DisplayServer.WINDOW_EDGE_BOTTOM, Control.CURSOR_VSIZE, [0, 1, 1, 1], [C, -T, -C, 0]],
		[DisplayServer.WINDOW_EDGE_LEFT, Control.CURSOR_HSIZE, [0, 0, 0, 1], [0, C, T, -C]],
		[DisplayServer.WINDOW_EDGE_RIGHT, Control.CURSOR_HSIZE, [1, 0, 1, 1], [-T, C, 0, -C]],
		[DisplayServer.WINDOW_EDGE_TOP_LEFT, Control.CURSOR_FDIAGSIZE, [0, 0, 0, 0], [0, 0, C, C]],
		[DisplayServer.WINDOW_EDGE_BOTTOM_RIGHT, Control.CURSOR_FDIAGSIZE, [1, 1, 1, 1], [-C, -C, 0, 0]],
		[DisplayServer.WINDOW_EDGE_TOP_RIGHT, Control.CURSOR_BDIAGSIZE, [1, 0, 1, 0], [-C, 0, 0, C]],
		[DisplayServer.WINDOW_EDGE_BOTTOM_LEFT, Control.CURSOR_BDIAGSIZE, [0, 1, 0, 1], [0, -C, C, 0]]]
	for sp in specs:
		var g := Grip.new()
		g.edge = sp[0]
		g.mouse_default_cursor_shape = sp[1]
		g.anchor_left = sp[2][0]
		g.anchor_top = sp[2][1]
		g.anchor_right = sp[2][2]
		g.anchor_bottom = sp[2][3]
		g.offset_left = sp[3][0]
		g.offset_top = sp[3][1]
		g.offset_right = sp[3][2]
		g.offset_bottom = sp[3][3]
		add_child(g)


func _gap(p: Control, h: int) -> void:
	var g := Control.new()
	g.custom_minimum_size = Vector2(0, h)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(g)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	refresh_left -= delta
	if refresh_left <= 0.0:
		refresh_left = 1.0
		refresh()


func _gui_input(e: InputEvent) -> void:
	if frameless and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not e.double_click:
		accept_event()
		get_window().start_drag()


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		close_me.emit()
		get_viewport().set_input_as_handled()


func refresh(force := false) -> void:
	if not provider.is_valid():
		return
	if not force and _typing():
		return
	var sp: Dictionary = provider.call()
	var g := _sig_of(sp)
	if not force and g == sig:
		return
	show_spec(sp, g)


func _typing() -> bool:
	return is_inside_tree() and get_viewport().gui_get_focus_owner() is LineEdit


func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and _typing():
		var fo: Control = get_viewport().gui_get_focus_owner()
		if not fo.get_global_rect().has_point(fo.get_global_mouse_position()):
			fo.release_focus()


func show_spec(sp: Dictionary, g := "") -> void:
	spec = sp
	sig = g if g != "" else _sig_of(sp)
	_render(false)


func _goto_tab(name: String) -> void:
	var tabs: Array = spec.get("tabs", [])
	for i in tabs.size():
		if String(tabs[i].get("name", "")) == name:
			select_tab(i)
			return


func select_tab(i: int) -> void:
	tab_i = i
	_render(true)


func look_from(d: Dictionary) -> void:
	var keys := {"edge": "EDGE", "bg": "BG", "card": "CARD", "ink": "INK", "muted": "MUTED", "title": "TITLE", "field": "FIELD", "hover": "HOVER",
		"press": "PRESS", "nav_on": "NAV_ON", "nav_hover": "NAV_HOVER", "sw_off": "SW_OFF", "face_bg": "FACE_BG", "full": "FULL_COL",
		"shadow": "SHADOW", "bar_bg": "BAR_BG"}
	for k in keys:
		if d.has(k):
			set(keys[k], Color.from_string(String(d[k]), get(keys[k])))
	CARD_EDGE = Color(EDGE, 0.26)
	ROW_LINE = Color(EDGE, 0.13)


func swap(look: Dictionary, f: Texture2D, icons: String, fade: bool) -> void:
	var shot: Texture2D = null
	if fade and built and is_visible_in_tree() and DisplayServer.get_name() != "headless":
		var vt := get_viewport().get_texture()
		var img: Image = vt.get_image() if vt != null else null
		if img != null and not img.is_empty():
			shot = ImageTexture.create_from_image(img)
	var tabs: Array = spec.get("tabs", [])
	var old_name := String(tabs[tab_i].get("name", "")) if tab_i < tabs.size() else ""
	look_from(look)
	face = f
	icon_dir = icons
	icon_cache = {}
	for c in get_children():
		remove_child(c)
		c.queue_free()
	built = false
	_build()
	roster_sig = ""
	set_roster(roster)
	var sp: Dictionary = provider.call() if provider.is_valid() else {}
	tab_i = 0
	var nt: Array = sp.get("tabs", [])
	for i in nt.size():
		if String(nt[i].get("name", "")) == old_name:
			tab_i = i
	spec = sp
	sig = _sig_of(sp)
	_render(true)
	refresh_left = 1.0
	if shot == null:
		return
	var cover := TextureRect.new()
	cover.texture = shot
	cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cover.stretch_mode = TextureRect.STRETCH_SCALE
	cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cover)
	var tw := create_tween()
	tw.tween_property(cover, "modulate:a", 0.0, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(cover.queue_free)


func set_roster(r: Array) -> void:
	roster = r
	var g := ",".join(PackedStringArray(r.map(func(d): return "%s|%s|%s|%s" % [d.get("id", ""), d.get("me", false), d.get("on", false), d.get("busy", false)])))
	if g == roster_sig:
		return
	roster_sig = g
	_render_roster()


func _render_roster() -> void:
	if not built:
		return
	var multi := roster.size() >= 2
	face_box.visible = not multi
	grid.visible = multi
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	if not multi:
		return
	var cols := 2 if roster.size() <= 4 else 3
	var sz := floorf((FACE - TILE_GAP * (cols - 1)) / float(cols))
	grid.columns = cols
	for i in cols * cols:
		grid.add_child(_tile(roster[i] if i < roster.size() else {}, sz))


func _tile(d: Dictionary, sz: float) -> Control:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(sz, sz)
	var r := roundi(sz * 0.22)
	if d.is_empty():
		p.add_theme_stylebox_override("panel", _sb(Color(FACE_BG, 0.45), Color(EDGE, 0.14), TILE_EDGE, r))
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return p
	var me: bool = d.get("me", false)
	var on: bool = d.get("on", false)
	var tint: Color = d.get("tint", EDGE)
	var sb := _sb(FACE_BG, tint, 0, r)
	if me:
		sb.shadow_color = Color(tint, 0.28)
		sb.shadow_size = 5
		sb.shadow_offset = Vector2(0, 1)
	p.add_theme_stylebox_override("panel", sb)
	p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var tr := TextureRect.new()
	tr.texture = d.get("tex")
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not on:
		tr.modulate = Color(1, 1, 1, 0.6)
	p.add_child(tr)
	if d.get("busy", false):
		var cover := ColorRect.new()
		cover.color = Color(1, 1, 1, 0.5)
		cover.set_anchors_preset(Control.PRESET_FULL_RECT)
		cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(cover)
		var l := _label("来了…", 12, INK, bold)
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(l)
	var rim := Panel.new()
	var rsb := _sb(Color(0, 0, 0, 0), tint if (me or on) else Color(tint, 0.35), TILE_EDGE, r)
	rsb.draw_center = false
	rim.add_theme_stylebox_override("panel", rsb)
	rim.set_anchors_preset(Control.PRESET_FULL_RECT)
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(rim)
	if not d.get("busy", false):
		var dt := Dot.new()
		dt.col = Color("3ca968") if on else Color("b9b5c9")
		dt.d = 9.0
		dt.ring = 2.0
		dt.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		dt.offset_left = -18.0
		dt.offset_top = -18.0
		dt.offset_right = -5.0
		dt.offset_bottom = -5.0
		p.add_child(dt)
	var nm := String(d.get("name", ""))
	p.tooltip_text = nm + ("（面板上现在就是她）" if me else ("：在桌面上，点一下换成她" if on else "：没开，点一下叫她出来（开好了自动换成她）"))
	if not me:
		p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		p.mouse_entered.connect(_tile_hover.bind(rsb, tr, tint, on, true))
		p.mouse_exited.connect(_tile_hover.bind(rsb, tr, tint, on, false))
		p.gui_input.connect(_tile_input.bind(String(d.get("id", ""))))
	return p


func _tile_hover(rsb: StyleBoxFlat, tr: TextureRect, tint: Color, on: bool, inside: bool) -> void:
	rsb.border_color = tint if (inside or on) else Color(tint, 0.35)
	tr.modulate = Color(1, 1, 1, 1.0 if (on or inside) else 0.6)


func _tile_input(e: InputEvent, id: String) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		pick.emit(id)


func find_f(text: String) -> Callable:
	for tab in spec.get("tabs", []):
		for c in tab["cards"]:
			for r in c["rows"]:
				if r.has("chips"):
					for ch in r["chips"]:
						if String(ch[0]) == text:
							return ch[1]
				for ct in r.get("ctl", []) + r.get("wide", []):
					if ct.has("f") and (String(r.get("t", "")) == text or String(ct.get("btn", "")) == text):
						return ct["f"]
	return Callable()


func dump() -> String:
	var h: Dictionary = spec.get("head", {})
	var out := PackedStringArray(["【%s】%s｜%s｜亲密 Lv.%s %s（%d%%）｜饱食度 %s %s" % [spec.get("title", ""), h.get("line", ""), h.get("sub", ""), h.get("lv", ""), h.get("pts", ""),
		roundi(float(h.get("bar", 0.0)) * 100.0), h.get("full_w", ""), h.get("full_t", "")]])
	for tab in spec.get("tabs", []):
		out.append("〔%s〕%s" % [tab["name"], ("（%s）" % tab["badge"]) if String(tab.get("badge", "")) != "" else ""])
		for c in tab["cards"]:
			out.append("  ┌ " + String(c.get("title", "")))
			for r in c["rows"]:
				if r.has("chips"):
					out.append("  │ " + "  ".join(PackedStringArray(r["chips"].map(func(ch): return "[%s%s]%s" % ["🔒" if ch.size() > 4 and String(ch[4]) == "lock" else "", ch[0], "灰" if ch.size() > 2 and ch[2] else ""]))))
				elif r.has("note"):
					out.append("  │ （%s）" % r["note"])
				elif r.has("foot"):
					out.append("  └ （%s）" % r["foot"])
				else:
					var cs := PackedStringArray()
					for ct in r.get("ctl", []) + r.get("wide", []):
						cs.append(_ctl_word(ct))
					out.append("  │ %s%s%s%s  %s" % [r.get("t", ""), "".join(PackedStringArray(r.get("tags", []).map(func(tg): return "［%s］" % tg[0]))),
						"▌" if r.get("hi", false) else "", ("（%s）" % r["d"]) if String(r.get("d", "")) != "" else "", " ".join(cs)])
					if String(r.get("tip", "")) != "":
						out.append("  │     悬停：%s" % r["tip"])
	if spec.has("quit"):
		out.append("〔%s〕（左下角）" % String(spec.get("quit_name", "让她回去")))
	return "\n".join(out)


func _ctl_word(ct: Dictionary) -> String:
	if ct.has("sw"):
		return ("[开]" if ct["sw"] else "[关]") + ("灰" if ct.get("dis", false) else "")
	if ct.has("btn"):
		return "<%s>%s" % [ct["btn"], "灰" if ct.get("dis", false) else ""]
	if ct.has("seg"):
		var p := PackedStringArray()
		for i in ct["seg"].size():
			p.append(("●" if i == int(ct.get("on", -1)) else "") + String(ct["seg"][i]) + ("灰" if i in ct.get("dis", []) else ""))
		return "{" + "|".join(p) + "}"
	if ct.has("num"):
		return "[−%s+]%s" % [ct["num"], ct.get("unit", "")]
	if ct.has("bar"):
		return "[%d%%]" % roundi(float(ct["bar"]) * 100.0)
	if ct.has("val"):
		return String(ct["val"])
	return ""


func _sig_of(v) -> String:
	if v is Dictionary:
		var ks: Array = v.keys()
		ks.sort()
		var p := PackedStringArray()
		for k in ks:
			if k != "f":
				p.append(str(k) + ":" + _sig_of(v[k]))
		return "{" + ",".join(p) + "}"
	if v is Array:
		return "[" + ",".join(PackedStringArray(v.map(func(x): return _sig_of(x)))) + "]"
	if v is Callable or v is Object:
		return ""
	return str(v)


func _render(tab_changed: bool) -> void:
	if not built:
		return
	var h: Dictionary = spec.get("head", {})
	face_rect.texture = face
	name_l.text = String(spec.get("title", ""))
	line_l.text = String(h.get("line", ""))
	line_l.visible = line_l.text != ""
	sub_l.text = String(h.get("sub", ""))
	sub_l.visible = sub_l.text != ""
	lv_l.text = ("♥ Lv.%s %s" % [h.get("lv", 1), h["lv_name"]]) if String(h.get("lv_name", "")) != "" else ("♥ 亲密 Lv.%s" % h.get("lv", 1))
	pts_l.text = String(h.get("pts", ""))
	heart_bar.ratio = clampf(float(h.get("bar", 0.0)), 0.0, 1.0)
	heart_bar.queue_redraw()
	full_l.text = "饱食度 · %s" % h.get("full_w", "")
	full_t.text = String(h.get("full_t", ""))
	full_bar.ratio = clampf(float(h.get("full", 0.0)), 0.0, 1.0)
	full_bar.queue_redraw()
	var tabs: Array = spec.get("tabs", [])
	if tabs.is_empty():
		return
	tab_i = clampi(tab_i, 0, tabs.size() - 1)
	for c in nav_box.get_children():
		nav_box.remove_child(c)
		c.queue_free()
	for i in tabs.size():
		nav_box.add_child(_nav(tabs[i], i == tab_i, i))
	for c in quit_box.get_children():
		quit_box.remove_child(c)
		c.queue_free()
	var qf: Callable = spec.get("quit", Callable())
	if qf.is_valid():
		quit_box.add_child(_nav({"name": String(spec.get("quit_name", "让她回去")), "icon": "power"}, false, -1, qf))
	page_l.text = String(tabs[tab_i]["name"])
	var keep := 0 if tab_changed else scroll.scroll_vertical
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	for card in tabs[tab_i]["cards"]:
		body.add_child(_card(card))
	_restore_scroll.call_deferred(keep)


func _restore_scroll(v: int) -> void:
	await get_tree().process_frame
	scroll.scroll_vertical = v


func _nav(tab: Dictionary, on: bool, i: int, f := Callable()) -> Control:
	var b := Button.new()
	b.text = String(tab["name"])
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.icon = _icon(String(tab.get("icon", "")))
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.add_theme_constant_override("icon_max_width", 20)
	b.add_theme_constant_override("h_separation", 10)
	b.add_theme_font_override("font", bold if on else font)
	b.add_theme_font_size_override("font_size", 14)
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(st, INK if on else INK.lerp(MUTED, 0.45))
	for pair in [["normal", NAV_ON if on else Color(0, 0, 0, 0)], ["hover", NAV_ON if on else NAV_HOVER], ["pressed", NAV_ON], ["hover_pressed", NAV_ON]]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = pair[1]
		sb.set_corner_radius_all(12)
		sb.corner_detail = 8
		sb.content_margin_left = 12
		sb.content_margin_right = 12
		sb.content_margin_top = 8
		sb.content_margin_bottom = 9
		b.add_theme_stylebox_override(pair[0], sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if f.is_valid():
		b.pressed.connect(_fire.bind(f, 0.0))
	else:
		b.pressed.connect(select_tab.bind(i))
	var badge := String(tab.get("badge", ""))
	if badge != "":
		var pc := PanelContainer.new()
		var bsb := _sb(EDGE, EDGE, 0, 9)
		bsb.content_margin_left = 6
		bsb.content_margin_right = 6
		bsb.content_margin_top = 0
		bsb.content_margin_bottom = 1
		pc.add_theme_stylebox_override("panel", bsb)
		pc.add_child(_label(badge, 11, Color.WHITE, bold))
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		pc.grow_vertical = Control.GROW_DIRECTION_BOTH
		pc.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, 10)
		b.add_child(pc)
	return b


func _icon(n: String) -> Texture2D:
	if n == "" or icon_dir == "":
		return null
	if not icon_cache.has(n):
		var img := Image.load_from_file(icon_dir.path_join(n + ".png"))
		if img == null or img.is_empty():
			icon_cache[n] = null
		else:
			img.generate_mipmaps()
			icon_cache[n] = ImageTexture.create_from_image(img)
	return icon_cache[n]


func _card(c: Dictionary) -> Control:
	var pc := PanelContainer.new()
	var sb := _sb(CARD, CARD_EDGE, 1, 16)
	sb.shadow_color = Color(SHADOW, 0.06)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 2)
	pc.add_theme_stylebox_override("panel", sb)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	pc.add_child(vb)
	if String(c.get("title", "")) != "":
		var m := MarginContainer.new()
		for side in [["left", 16], ["right", 16], ["top", 11], ["bottom", 1]]:
			m.add_theme_constant_override("margin_" + side[0], side[1])
		m.add_child(_label(String(c["title"]), 12, TITLE, bold))
		vb.add_child(m)
	var first := true
	for r in c["rows"]:
		vb.add_child(_row(r, first))
		first = false
	return pc


func _row(r: Dictionary, first: bool) -> Control:
	if r.has("foot"):
		return _foot(String(r["foot"]))
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = CARD.lerp(EDGE, 0.045) if r.get("hi", false) else Color(0, 0, 0, 0)
	sb.border_color = ROW_LINE
	var note := r.has("note")
	sb.border_width_top = 0 if first or note else 1
	sb.content_margin_left = 30 if r.get("indent", false) else 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10 if first or not note else 0
	sb.content_margin_bottom = 11
	if r.has("face"):
		sb.content_margin_top = 12
		sb.content_margin_bottom = 12
	pc.add_theme_stylebox_override("panel", sb)
	if r.has("chips"):
		var fl := HFlowContainer.new()
		fl.add_theme_constant_override("h_separation", 8)
		fl.add_theme_constant_override("v_separation", 8)
		for ch in r["chips"]:
			var dis: bool = ch.size() > 2 and ch[2]
			var b := _button(String(ch[0]), ch.size() > 3 and ch[3], dis, true)
			if ch.size() > 4 and String(ch[4]) != "":
				b.icon = _icon(String(ch[4]))
				b.add_theme_constant_override("icon_max_width", 15)
				b.add_theme_constant_override("h_separation", 4)
				if dis:
					b.modulate.a = 0.62
			if not dis:
				b.pressed.connect(_fire.bind(ch[1]))
			fl.add_child(b)
		pc.add_child(fl)
		return pc
	if note:
		var l := _label(String(r["note"]), 12, MUTED)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pc.add_child(l)
		return pc
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	pc.add_child(outer)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	outer.add_child(hb)
	if r.has("face"):
		hb.add_child(_mini_face(r["face"], r.get("face_tint", EDGE)))
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 1)
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(lv)
	var t := _label(String(r.get("t", "")), 14, INK, bold)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if r.has("tags"):
		var nl := HBoxContainer.new()
		nl.add_theme_constant_override("separation", 6)
		t.autowrap_mode = TextServer.AUTOWRAP_OFF
		nl.add_child(t)
		for tg in r["tags"]:
			nl.add_child(_tag(String(tg[0]), tg[1] if tg.size() > 1 and tg[1] is Color else EDGE))
		lv.add_child(nl)
	else:
		lv.add_child(t)
	if String(r.get("tip", "")) != "":
		lv.mouse_filter = Control.MOUSE_FILTER_PASS
		lv.tooltip_text = String(r["tip"])
	if String(r.get("d", "")) != "":
		var d := _label(String(r["d"]), 12, MUTED)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if r.has("dot"):
			var dl := HBoxContainer.new()
			dl.add_theme_constant_override("separation", 6)
			var dt := Dot.new()
			dt.col = r["dot"]
			dt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			dl.add_child(dt)
			d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			dl.add_child(d)
			lv.add_child(dl)
		else:
			lv.add_child(d)
	var cb := HBoxContainer.new()
	cb.add_theme_constant_override("separation", 8)
	cb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for ct in r.get("ctl", []):
		cb.add_child(_ctl(ct))
	if cb.get_child_count() > 0:
		hb.add_child(cb)
	if not r.get("wide", []).is_empty():
		var wb := HBoxContainer.new()
		wb.add_theme_constant_override("separation", 8)
		for ct in r["wide"]:
			var w := _ctl(ct)
			w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			wb.add_child(w)
		outer.add_child(wb)
	return pc


func _mini_face(tex: Texture2D, tint: Color) -> Control:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(40, 40)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.add_theme_stylebox_override("panel", _sb(FACE_BG, tint, 0, 12))
	p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(tr)
	var rim := Panel.new()
	var rsb := _sb(Color(0, 0, 0, 0), tint, 2, 12)
	rsb.draw_center = false
	rim.add_theme_stylebox_override("panel", rsb)
	rim.set_anchors_preset(Control.PRESET_FULL_RECT)
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(rim)
	return p


func _tag(text: String, tint: Color) -> Control:
	var pc := PanelContainer.new()
	var sb := _sb(CARD.lerp(tint, 0.13), Color(0, 0, 0, 0), 0, 999)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 1
	sb.content_margin_bottom = 2
	pc.add_theme_stylebox_override("panel", sb)
	pc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(_label(text, 11, tint.darkened(0.1), bold))
	return pc


func _foot(text: String) -> Control:
	var pc := PanelContainer.new()
	var sb := _sb(CARD.lerp(EDGE, 0.03), ROW_LINE, 0, 0)
	sb.border_width_top = 1
	sb.corner_radius_bottom_left = 15
	sb.corner_radius_bottom_right = 15
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 9
	sb.content_margin_bottom = 10
	pc.add_theme_stylebox_override("panel", sb)
	var l := _label(text, 12, MUTED)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pc.add_child(l)
	return pc


func _ctl(ct: Dictionary) -> Control:
	if ct.has("sw"):
		var sw := Sw.new()
		sw.c_off = SW_OFF
		sw.c_on = EDGE
		sw.c_sh = Color(SHADOW.darkened(0.35), 0.16)
		sw.setup(bool(ct["sw"]), bool(ct.get("dis", false)))
		sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if ct.has("f"):
			sw.flipped.connect(_fire.bind(ct["f"], 0.2))
		return sw
	if ct.has("btn"):
		var dis := bool(ct.get("dis", false))
		var b := _button(String(ct["btn"]), bool(ct.get("primary", false)), dis, false, ct.get("tint", null))
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if not dis and ct.has("f"):
			b.pressed.connect(_fire.bind(ct["f"]))
		elif not dis and ct.has("goto"):
			b.pressed.connect(_goto_tab.bind(String(ct["goto"])))
		return b
	if ct.has("seg"):
		var track := PanelContainer.new()
		var tsb := _sb(BG, Color(EDGE, 0.16), 1, 999)
		tsb.set_content_margin_all(3)
		track.add_theme_stylebox_override("panel", tsb)
		track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 2)
		track.add_child(hb)
		var n: int = ct["seg"].size()
		var tips: Array = ct.get("tips", [])
		for i in n:
			var on := i == int(ct.get("on", -1))
			var dis: bool = i in ct.get("dis", [])
			var b := Button.new()
			b.text = String(ct["seg"][i])
			b.focus_mode = Control.FOCUS_NONE
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.add_theme_font_override("font", bold)
			b.add_theme_font_size_override("font_size", 13)
			for st in ["font_color", "font_pressed_color", "font_disabled_color"]:
				b.add_theme_color_override(st, Color.WHITE if on else INK.lerp(MUTED, 0.35))
			b.add_theme_color_override("font_hover_color", Color.WHITE if on else INK)
			for pair in [["normal", 0], ["hover", 1], ["pressed", 2], ["disabled", 0]]:
				var sb := StyleBoxFlat.new()
				if on:
					sb.bg_color = EDGE
					sb.shadow_color = Color(EDGE, 0.28)
					sb.shadow_size = 3
					sb.shadow_offset = Vector2(0, 1)
				else:
					sb.bg_color = [Color(EDGE, 0.0), Color(EDGE, 0.07), Color(EDGE, 0.12)][pair[1]]
				sb.set_corner_radius_all(999)
				sb.corner_detail = 8
				sb.content_margin_left = 12
				sb.content_margin_right = 12
				sb.content_margin_top = 4
				sb.content_margin_bottom = 5
				b.add_theme_stylebox_override(pair[0], sb)
			b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			if i < tips.size():
				b.tooltip_text = String(tips[i])
			b.disabled = dis
			if dis:
				b.modulate.a = 0.45
			else:
				b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				if not on and ct.has("f"):
					b.pressed.connect(_fire_i.bind(ct["f"], i))
			hb.add_child(b)
		return track
	if ct.has("num"):
		return _num(ct)
	if ct.has("bar"):
		var br := Bar.new()
		br.bg = BAR_BG
		br.ratio = clampf(float(ct["bar"]), 0.0, 1.0)
		if String(ct.get("tone", "")) == "full":
			br.col = FULL_COL
		br.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		return br
	var l := _label(String(ct.get("val", "")), 13, MUTED)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l


func _fire(f: Callable, wait := 0.12) -> void:
	if _typing():
		get_viewport().gui_get_focus_owner().release_focus()
	if f.is_valid():
		f.call()
	refresh_left = wait


func _num(ct: Dictionary) -> Control:
	var v := int(ct["num"])
	var lo := int(ct.get("min", 1))
	var hi := int(ct.get("max", 999))
	var st := maxi(1, int(ct.get("step", 1)))
	var f: Callable = ct.get("f", Callable())
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 4)
	hb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var minus := _button("−", false, v <= lo, false)
	minus.custom_minimum_size = Vector2(30, 0)
	if v > lo:
		minus.pressed.connect(_fire_i.bind(f, clampi(v - (v % st if v % st != 0 else st), lo, hi)))
	hb.add_child(minus)
	var ed := LineEdit.new()
	ed.text = str(v)
	ed.max_length = 3
	ed.alignment = HORIZONTAL_ALIGNMENT_CENTER
	ed.custom_minimum_size = Vector2(50, 0)
	ed.select_all_on_focus = true
	ed.add_theme_font_override("font", bold)
	ed.add_theme_font_size_override("font_size", 14)
	ed.add_theme_color_override("font_color", INK)
	ed.add_theme_color_override("caret_color", EDGE)
	ed.add_theme_color_override("selection_color", Color(EDGE, 0.3))
	for pair in [["normal", Color(EDGE, 0.28)], ["focus", EDGE], ["read_only", Color(EDGE, 0.28)]]:
		var sb := _sb(Color.WHITE, pair[1], 1, 8)
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		sb.content_margin_top = 3
		sb.content_margin_bottom = 4
		ed.add_theme_stylebox_override(pair[0], sb)
	var commit := func():
		var t := ed.text.strip_edges()
		if t.is_valid_int():
			var nv := clampi(int(t), lo, hi)
			ed.text = str(nv)
			if nv != v and f.is_valid():
				f.call(nv)
		else:
			ed.text = str(v)
		refresh_left = 0.12
	ed.text_submitted.connect(func(_t): ed.release_focus())
	ed.focus_exited.connect(commit)
	hb.add_child(ed)
	var plus := _button("+", false, v >= hi, false)
	plus.custom_minimum_size = Vector2(30, 0)
	if v < hi:
		plus.pressed.connect(_fire_i.bind(f, clampi(v + st - v % st, lo, hi)))
	hb.add_child(plus)
	if String(ct.get("unit", "")) != "":
		var u := _label(String(ct["unit"]), 13, MUTED)
		u.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(u)
	return hb


func _fire_i(f: Callable, i: int) -> void:
	if f.is_valid():
		f.call(i)
	refresh_left = 0.12


func _button(text: String, primary: bool, dis: bool, chip: bool, tint = null) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", bold if (primary or not chip) else font)
	b.add_theme_font_size_override("font_size", 14 if chip else 13)
	var c: Color = tint if tint is Color else EDGE
	var fc := Color.WHITE if primary else (c.darkened(0.12) if tint is Color else INK)
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		b.add_theme_color_override(st, fc)
	var rad := 999
	for pair in [["normal", 0], ["hover", 1], ["pressed", 2], ["disabled", 0]]:
		var sb := StyleBoxFlat.new()
		if primary:
			sb.bg_color = c.darkened(0.07 * pair[1])
			sb.border_color = sb.bg_color
		elif tint is Color:
			sb.bg_color = CARD.lerp(c, [0.12, 0.19, 0.25][pair[1]])
			sb.border_color = CARD.lerp(c, 0.36)
		else:
			sb.bg_color = [FIELD, HOVER, PRESS][pair[1]]
			sb.border_color = Color(EDGE, 0.28) if pair[1] == 0 else EDGE
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(rad)
		sb.corner_detail = 8
		sb.content_margin_left = 14 if chip else 12
		sb.content_margin_right = 14 if chip else 12
		sb.content_margin_top = 5 if chip else 4
		sb.content_margin_bottom = 6 if chip else 5
		b.add_theme_stylebox_override(pair[0], sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.disabled = dis
	if dis:
		b.modulate.a = 0.45
	else:
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return b


func _label(text: String, size: int, col: Color, f: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", f if f != null else font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


func _sb(bg: Color, edge: Color, w: int, r: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = edge
	sb.set_border_width_all(w)
	sb.set_corner_radius_all(r)
	sb.corner_detail = 8
	return sb


func _theme() -> Theme:
	var t := Theme.new()
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0, 0, 0, 0)
	track.content_margin_left = 3
	track.content_margin_right = 3
	t.set_stylebox("scroll", "VScrollBar", track)
	t.set_stylebox("scroll_focus", "VScrollBar", track)
	for pair in [["grabber", 0.3], ["grabber_highlight", 0.5], ["grabber_pressed", 0.65]]:
		var g := StyleBoxFlat.new()
		g.bg_color = Color(EDGE, pair[1])
		g.set_corner_radius_all(4)
		g.content_margin_left = 3
		g.content_margin_right = 3
		t.set_stylebox(pair[0], "VScrollBar", g)
	return t


class Sw extends Control:
	signal flipped
	var on := false
	var dis := false
	var knob := 0.0
	var c_off := Color("ecdccd")
	var c_on := Color("e87333")
	var c_sh := Color(0.5, 0.2, 0.05, 0.16)

	func setup(o: bool, d: bool) -> void:
		on = o
		dis = d
		knob = 1.0 if o else 0.0
		custom_minimum_size = Vector2(42, 24)
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_ARROW if d else Control.CURSOR_POINTING_HAND
		modulate.a = 0.45 if d else 1.0

	func _gui_input(e: InputEvent) -> void:
		if dis:
			return
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
			on = not on
			create_tween().tween_method(_set_knob, knob, 1.0 if on else 0.0, 0.15)
			accept_event()
			flipped.emit()

	func _set_knob(v: float) -> void:
		knob = v
		queue_redraw()

	func _draw() -> void:
		var h := size.y
		var sb := StyleBoxFlat.new()
		sb.bg_color = c_off.lerp(c_on, knob)
		sb.set_corner_radius_all(roundi(h * 0.5))
		sb.corner_detail = 10
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
		var r := h * 0.5 - 3.0
		var c := Vector2(h * 0.5 + (size.x - h) * knob, h * 0.5)
		draw_circle(c + Vector2(0, 1), r + 0.6, c_sh, true, -1.0, true)
		draw_circle(c, r, Color.WHITE, true, -1.0, true)


class Grip extends Control:
	var edge := 0

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			get_window().start_resize(edge)


class XBtn extends Control:
	signal hit
	var ink := Color("8582a3")
	var hot := Color(0.35, 0.33, 0.56, 0.1)
	var over := false

	func _init() -> void:
		custom_minimum_size = Vector2(30, 30)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tooltip_text = "收起面板（桌宠留在桌面）"
		mouse_entered.connect(_hover.bind(true))
		mouse_exited.connect(_hover.bind(false))

	func _hover(v: bool) -> void:
		over = v
		queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			hit.emit()

	func _draw() -> void:
		if over:
			var sb := StyleBoxFlat.new()
			sb.bg_color = hot
			sb.set_corner_radius_all(8)
			sb.corner_detail = 6
			draw_style_box(sb, Rect2(Vector2.ZERO, size))
		var c := size * 0.5
		var h := 5.5
		var col := ink.darkened(0.3) if over else ink
		draw_line(c + Vector2(-h, -h), c + Vector2(h, h), col, 1.7, true)
		draw_line(c + Vector2(-h, h), c + Vector2(h, -h), col, 1.7, true)


class Dot extends Control:
	var col := Color("3ca968")
	var d := 7.0
	var ring := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _ready() -> void:
		custom_minimum_size = Vector2(d + ring * 2.0, d + ring * 2.0)

	func _draw() -> void:
		var c := size * 0.5
		var r := d * 0.5
		if ring > 0.0:
			draw_circle(c + Vector2(0, 0.8), r + ring + 0.6, Color(0, 0, 0, 0.16), true, -1.0, true)
			draw_circle(c, r + ring, Color.WHITE, true, -1.0, true)
		draw_circle(c, r, col, true, -1.0, true)


class Bar extends Control:
	var ratio := 0.0
	var col := Color("f0688a")
	var bg := Color("f6dccb")

	func _init() -> void:
		custom_minimum_size = Vector2(130, 8)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.set_corner_radius_all(roundi(size.y * 0.5))
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
		if ratio > 0.0:
			var f := StyleBoxFlat.new()
			f.bg_color = col
			f.set_corner_radius_all(roundi(size.y * 0.5))
			draw_style_box(f, Rect2(Vector2.ZERO, Vector2(maxf(size.y, size.x * ratio), size.y)))
