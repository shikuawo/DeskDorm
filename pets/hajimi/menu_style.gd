extends RefCounted

const BG := Color(0.985, 0.98, 1.0)
const EDGE := Color(0.431, 0.329, 0.769)
const INK := Color(0.18, 0.145, 0.314)
const INK_HOVER := Color(0.27, 0.25, 0.5)
const HOVER := Color(0.915, 0.886, 0.98)
const SEP := Color(0.431, 0.329, 0.769, 0.26)
const SEP_TEXT := Color(0.77, 0.25, 0.53)


static func tex(dir: String, name: String, px: int) -> Texture2D:
	var img := Image.load_from_file(dir.path_join(name + ".png"))
	if img == null or img.is_empty():
		return null
	img.resize(px, px, Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(img)


static func faded(t: Texture2D) -> Texture2D:
	if t == null:
		return null
	var img := t.get_image()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			c.a *= 0.4
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


static func theme(font: Font, s: float, dir: String) -> Theme:
	var t := Theme.new()
	var T := "PopupMenu"
	var p := StyleBoxFlat.new()
	p.bg_color = BG
	p.border_color = EDGE
	p.set_border_width_all(maxi(1, roundi(2 * s)))
	p.set_corner_radius_all(roundi(18 * s))
	p.corner_detail = 10
	p.content_margin_left = 8 * s
	p.content_margin_right = 8 * s
	p.content_margin_top = 10 * s
	p.content_margin_bottom = 10 * s
	t.set_stylebox("panel", T, p)
	var h := StyleBoxFlat.new()
	h.bg_color = HOVER
	h.set_corner_radius_all(roundi(12 * s))
	h.corner_detail = 8
	t.set_stylebox("hover", T, h)
	var sp := StyleBoxLine.new()
	sp.color = SEP
	sp.thickness = maxi(1, roundi(1.5 * s))
	sp.grow_begin = -14 * s
	sp.grow_end = -14 * s
	sp.content_margin_top = 3 * s
	sp.content_margin_bottom = 3 * s
	t.set_stylebox("separator", T, sp)
	for side in ["left", "right"]:
		var ls := StyleBoxLine.new()
		ls.color = SEP
		ls.thickness = maxi(1, roundi(1.5 * s))
		if side == "left":
			ls.grow_begin = -10 * s
		else:
			ls.grow_end = -10 * s
		ls.content_margin_top = 4 * s
		ls.content_margin_bottom = 2 * s
		t.set_stylebox("labeled_separator_" + side, T, ls)
	t.set_font("font", T, font)
	t.set_font("font_separator", T, font)
	t.set_font_size("font_size", T, roundi(26 * s))
	t.set_font_size("font_separator_size", T, roundi(19 * s))
	t.set_color("font_color", T, INK)
	t.set_color("font_hover_color", T, INK_HOVER)
	t.set_color("font_disabled_color", T, Color(INK, 0.38))
	t.set_color("font_accelerator_color", T, Color(INK, 0.5))
	t.set_color("font_separator_color", T, SEP_TEXT)
	t.set_constant("v_separation", T, roundi(12 * s))
	t.set_constant("h_separation", T, roundi(12 * s))
	t.set_constant("item_start_padding", T, roundi(12 * s))
	t.set_constant("item_end_padding", T, roundi(18 * s))
	t.set_constant("icon_max_width", T, roundi(36 * s))
	var box := roundi(29 * s)
	var icons := {"checked": "checked", "unchecked": "unchecked", "radio_checked": "radio_on", "radio_unchecked": "radio_off"}
	for k in icons:
		var ic := tex(dir, String(icons[k]), box)
		if ic != null:
			t.set_icon(k, T, ic)
			t.set_icon(k + "_disabled", T, faded(ic))
	var ar := tex(dir, "arrow", roundi(20 * s))
	if ar != null:
		t.set_icon("submenu", T, ar)
		var im := ar.get_image()
		im.flip_x()
		t.set_icon("submenu_mirrored", T, ImageTexture.create_from_image(im))
	return t


static func dress(pm: PopupMenu, th: Theme) -> void:
	pm.theme = th
	pm.transparent_bg = true
	pm.transparent = true
