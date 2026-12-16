class_name SplashScreen
extends Control

## 100% Procedural Animated 2D Splash Screen (NO static background image):
## 1. "THREAD & ART" renders letter-by-letter in woven yarn colors as an animated
##    silver needle stitches each letter in real time, then floats in a gentle wobble loop.
## 2. Dynamic foreground: a rotating blue/teal yarn ball rolls & bounces right-to-left
##    while an animated orange tabby kitten runs & pounces after it (moving legs,
##    bouncing body, wagging tail, speed lines) with a wavy unraveling yarn trail
##    looping all the way up to the "THREAD & ART" title.
## 3. Bottom wooden knitting needle knits a colorful rainbow scarf from 0% -> 100%
##    before smoothly fading out to the Home / Tutorial screen.

signal splash_finished()

const LOAD_DURATION := 3.2
const FADE_DURATION := 0.35

const ROW1_LETTERS := ["T", "H", "R", "E", "A", "D"]
const ROW2_LETTERS := ["&", " ", "A", "R", "T"]
const LETTER_COLORS := [
	Color("#EE6C3E"), Color("#F25C69"), Color("#F5A623"),
	Color("#F7C948"), Color("#F28B30"), Color("#E65A6D"),
	Color("#F5B841"), Color("#4FA3E3"), Color("#39A9B8"), Color("#9B6BD6")
]

var _elapsed: float = 0.0
var _done: bool = false
var _frames_waited: int = 0
var _sparkles: Array[Dictionary] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 100
	mouse_filter = Control.MOUSE_FILTER_STOP
	for i in range(14):
		_sparkles.append({
			"nx": randf_range(0.08, 0.92),
			"ny": randf_range(0.08, 0.78),
			"phase": randf_range(0.0, TAU),
			"size": randf_range(7.0, 14.0)
		})
	set_process(true)


func _process(delta: float) -> void:
	if _done:
		return
	if _frames_waited < 2:
		_frames_waited += 1
		queue_redraw()
		return
	_elapsed += minf(delta, 0.05)
	if _elapsed >= LOAD_DURATION:
		var fade_t := clampf((_elapsed - LOAD_DURATION) / FADE_DURATION, 0.0, 1.0)
		modulate.a = 1.0 - fade_t
		if fade_t >= 1.0:
			_done = true
			visible = false
			modulate.a = 1.0
			splash_finished.emit()
			return
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 10.0 or h <= 10.0:
		return
	var prog := clampf(_elapsed / LOAD_DURATION, 0.0, 1.0)

	# 1. Cozy woven linen fabric background (procedural)
	_draw_woven_linen_bg(w, h)

	# Decorative craft buttons & tiny floating yarn dust sparkles
	_draw_whimsical_accents(w, h)

	# 2. Compute rolling yarn ball & running kitten positions (Right -> Left!)
	var floor_y := h * 0.67
	var ball_x := lerpf(w * 0.78, w * 0.20, prog)
	var ball_bounce := absf(sin(prog * PI * 4.5)) * 34.0
	var ball_r := 62.0
	var ball_pos := Vector2(ball_x, floor_y - ball_r - ball_bounce)

	# 3. Dynamic wavy unraveling yarn trail connecting the rolling ball UP to "THREAD & ART"!
	var title_anchor := Vector2(w * 0.78, h * 0.255)
	_draw_unraveling_trail(ball_pos, title_anchor, w, h)

	# 4. Letter-by-letter stitched "THREAD & ART" woven yarn title + flying sewing needle!
	_draw_stitched_title(w, h)

	# 5. Rolling, continuously rotating blue/teal knitted yarn ball
	_draw_rolling_yarn_ball(ball_pos, ball_r, floor_y)

	# 6. Animated orange tabby kitten actively running & pouncing left after the yarn ball!
	var cat_x := ball_x + 215.0 + sin(_elapsed * 9.0) * 14.0
	var leap := absf(sin(_elapsed * 9.5)) * 46.0
	var cat_pos := Vector2(cat_x, floor_y - 72.0 - leap)
	_draw_running_tabby_kitten(cat_pos, floor_y, _elapsed)

	# 7. Wooden knitting needle rainbow scarf progress bar (0% -> 100%)
	_draw_knitting_needle_progress(w, h, prog)


func _draw_woven_linen_bg(w: float, h: float) -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), Color("#F5ECDD"), true)
	var step := 16.0
	var lc := Color(1.0, 0.99, 0.95, 0.34)
	var dc := Color(0.76, 0.67, 0.54, 0.14)
	var y := 0.0
	while y < h:
		draw_line(Vector2(0, y), Vector2(w, y), lc, 1.4)
		y += step
	var x := 0.0
	while x < w:
		draw_line(Vector2(x, 0), Vector2(x, h), dc, 1.2)
		x += step


func _draw_whimsical_accents(w: float, h: float) -> void:
	# Cute craft buttons scattered subtly on the linen canvas
	_draw_button_prop(Vector2(w * 0.11, h * 0.18), 20.0, Color("#F07884"))
	_draw_button_prop(Vector2(w * 0.66, h * 0.085), 18.0, Color("#5AA9E6"))
	_draw_button_prop(Vector2(w * 0.28, h * 0.40), 17.0, Color("#F6C945"))
	_draw_button_prop(Vector2(w * 0.86, h * 0.72), 21.0, Color("#B5804B"))

	# Twinkling golden yarn-dust sparkles
	for sp in _sparkles:
		var pulse := 0.5 + 0.5 * sin(_elapsed * 5.0 + float(sp["phase"]))
		var pos := Vector2(float(sp["nx"]) * w, float(sp["ny"]) * h - _elapsed * 6.0)
		var r := float(sp["size"]) * (0.4 + 0.6 * pulse)
		_draw_four_star(pos, r, Color(1.0, 0.86, 0.38, 0.78 * pulse))


func _draw_button_prop(c: Vector2, r: float, col: Color) -> void:
	draw_circle(c + Vector2(2, 3), r, Color(0.28, 0.18, 0.08, 0.16))
	draw_circle(c, r, col)
	draw_arc(c, r, 0.0, TAU, 20, col.darkened(0.35), 2.8, true)
	draw_arc(c, r * 0.72, 0.0, TAU, 18, col.lightened(0.25), 2.0, true)
	for off in [Vector2(-4.5, -4.5), Vector2(4.5, -4.5), Vector2(-4.5, 4.5), Vector2(4.5, 4.5)]:
		draw_circle(c + off, 2.2, col.darkened(0.48))


func _draw_stitched_title(w: float, h: float) -> void:
	var font := ThemeDB.fallback_font
	var fsize := 106
	var letter_step := 112.0
	var stitch_interval := 0.14
	var active_needle_pos := Vector2(-100, -100)
	var show_needle := false

	# Row 1: "THREAD" (6 letters)
	var r1_start_x := w * 0.5 - (float(ROW1_LETTERS.size() - 1) * letter_step) * 0.5
	var r1_y := h * 0.19
	for i in range(ROW1_LETTERS.size()):
		var ch := String(ROW1_LETTERS[i])
		var start_t := float(i) * stitch_interval
		if _elapsed < start_t:
			continue
		var local_t := clampf((_elapsed - start_t) / 0.22, 0.0, 1.0)
		var wobble := sin(_elapsed * 3.8 + float(i) * 0.65) * 6.0 if local_t >= 1.0 else 0.0
		var pos := Vector2(r1_start_x + float(i) * letter_step, r1_y + wobble)
		_draw_yarn_letter(font, ch, pos, fsize, LETTER_COLORS[i], local_t)
		if local_t < 1.0:
			active_needle_pos = pos + Vector2(28.0, -34.0)
			show_needle = true

	# Row 2: "& ART" (4 non-space glyphs)
	var r2_chars := ["&", "A", "R", "T"]
	var r2_offsets := [-195.0, -45.0, 75.0, 195.0]
	var r2_y := h * 0.285
	for j in range(r2_chars.size()):
		var idx := 6 + j
		var start_t := float(idx) * stitch_interval
		if _elapsed < start_t:
			continue
		var local_t := clampf((_elapsed - start_t) / 0.22, 0.0, 1.0)
		var wobble := sin(_elapsed * 3.8 + float(idx) * 0.65) * 6.0 if local_t >= 1.0 else 0.0
		var pos := Vector2(w * 0.5 + r2_offsets[j], r2_y + wobble)
		_draw_yarn_letter(font, r2_chars[j], pos, fsize, LETTER_COLORS[idx], local_t)
		if local_t < 1.0:
			active_needle_pos = pos + Vector2(28.0, -34.0)
			show_needle = true

	# Animated silver sewing needle actively stitching the current letter!
	if show_needle:
		_draw_sewing_needle(active_needle_pos, -0.65 + sin(_elapsed * 22.0) * 0.18)
		_draw_four_star(active_needle_pos + Vector2(-24, 18), 16.0, Color("#FFE047"))
	else:
		# Rest needle playfully on the final "T"
		_draw_sewing_needle(Vector2(w * 0.5 + 245.0, r2_y - 26.0 + sin(_elapsed * 3.8) * 5.0), -0.75)

	# Subtitle fades in smoothly after letters finish stitching
	var sub_alpha := clampf((_elapsed - 1.1) / 0.45, 0.0, 1.0)
	if sub_alpha > 0.01:
		var sub := "Örgü & Sanat Dünyası" if Loc.lang == "tr" else "World of Knitted Art"
		var s_sz := font.get_string_size(sub, HORIZONTAL_ALIGNMENT_CENTER, -1, 34)
		var sc := Color("#5A361E")
		sc.a = sub_alpha
		draw_string(font, Vector2((w - s_sz.x) * 0.5, h * 0.345), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, sc)


func _draw_yarn_letter(font: Font, ch: String, center_pos: Vector2, fsize: int, col: Color, appear_t: float) -> void:
	# Elastic pop-in scale as each letter gets stitched in
	var pop := appear_t if appear_t >= 1.0 else (1.0 + sin(appear_t * PI) * 0.28) * appear_t
	var eff_size := maxi(16, int(float(fsize) * clampf(pop, 0.2, 1.35)))
	var sz := font.get_string_size(ch, HORIZONTAL_ALIGNMENT_CENTER, -1, eff_size)
	var p := Vector2(center_pos.x - sz.x * 0.5, center_pos.y + sz.y * 0.30)

	var shadow := Color(0.26, 0.15, 0.08, 0.25 * appear_t)
	var dark := col.darkened(0.42)
	var light := col.lightened(0.32)
	dark.a = appear_t
	col.a = appear_t
	light.a = appear_t * 0.72

	# Drop shadow
	draw_string(font, p + Vector2(4, 7), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, eff_size, shadow)
	# Thick dark yarn contour
	for off in [Vector2(-5, 0), Vector2(5, 0), Vector2(0, -5), Vector2(0, 5), Vector2(-4, -4), Vector2(4, 4), Vector2(-4, 4), Vector2(4, -4)]:
		draw_string(font, p + off, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, eff_size, dark)
	# Main plush yarn fill
	draw_string(font, p, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, eff_size, col)
	# Upper-left braided yarn sheen highlight
	draw_string(font, p + Vector2(-2, -3), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, eff_size, light)


func _draw_sewing_needle(tip: Vector2, angle: float) -> void:
	var dir := Vector2(cos(angle), sin(angle))
	var tail := tip + dir * 92.0
	draw_line(tip + Vector2(3, 5), tail + Vector2(3, 5), Color(0.2, 0.14, 0.08, 0.22), 9.0, true)
	draw_line(tip, tail, Color("#8D99AE"), 9.0, true)
	draw_line(tip, tail, Color("#EDF2F4"), 4.5, true)
	# Needle eye
	var eye_p := tail - dir * 14.0
	draw_circle(eye_p, 3.5, Color("#5A361E"))


func _draw_unraveling_trail(ball_pos: Vector2, title_anchor: Vector2, w: float, h: float) -> void:
	# Multi-loop wavy colorful yarn trail unwinding from the rolling ball up to "THREAD & ART"!
	var pts := PackedVector2Array()
	var steps := 48
	for i in range(steps + 1):
		var u := float(i) / float(steps)
		var base_p := ball_pos.lerp(title_anchor, u)
		# Add graceful swirling loops & live wave motion!
		var swirl_x := sin(u * TAU * 1.4 + _elapsed * 3.5) * 140.0 * sin(u * PI)
		var swirl_y := cos(u * TAU * 1.2 - _elapsed * 3.0) * 65.0 * sin(u * PI)
		pts.append(base_p + Vector2(swirl_x, swirl_y))

	if pts.size() >= 2:
		# Soft shadow below thread
		var sh_pts := PackedVector2Array()
		for p in pts:
			sh_pts.append(p + Vector2(3, 6))
		draw_polyline(sh_pts, Color(0.25, 0.16, 0.08, 0.14), 10.0, true)

		# Rainbow-blended yarn strand segments (teal -> blue -> rose -> amber)
		var cols := [Color("#39A9B8"), Color("#4FA3E3"), Color("#F25C69"), Color("#F5A623")]
		for i in range(pts.size() - 1):
			var u := float(i) / float(pts.size() - 1)
			var c_idx := mini(cols.size() - 2, int(u * float(cols.size() - 1)))
			var seg_t := fmod(u * float(cols.size() - 1), 1.0)
			var c: Color = cols[c_idx].lerp(cols[c_idx + 1], seg_t)
			draw_line(pts[i], pts[i + 1], c.darkened(0.32), 11.5, true)
			draw_line(pts[i], pts[i + 1], c, 8.0, true)
			draw_line(pts[i], pts[i + 1], c.lightened(0.30), 2.8, true)


func _draw_rolling_yarn_ball(pos: Vector2, r: float, floor_y: float) -> void:
	# Dynamic ground shadow shrinking as ball bounces higher
	var height_above := maxf(0.0, floor_y - (pos.y + r))
	var sh_scale := clampf(1.0 - height_above / 140.0, 0.55, 1.0)
	_draw_ellipse(Vector2(pos.x, floor_y + 4.0), r * 0.95 * sh_scale, 18.0 * sh_scale, Color(0.28, 0.18, 0.10, 0.22 * sh_scale))

	# Trailing loose floor tail behind rolling ball
	draw_polyline(PackedVector2Array([
		pos + Vector2(r * 0.7, r * 0.55),
		Vector2(pos.x + r * 1.45, floor_y - 4.0 + sin(_elapsed * 12.0) * 6.0),
		Vector2(pos.x + r * 2.15, floor_y + 4.0 - sin(_elapsed * 12.0) * 5.0)
	]), Color("#3E95D6"), 7.5, true)

	# Continuous 360-degree rotating knitted yarn ball!
	var spin := -_elapsed * 9.5 # Negative = rolling counter-clockwise (right to left!)
	draw_circle(pos, r, Color("#3E95D6"))

	# Rotating wrapped yarn bands (blue, teal, soft pink accents)
	for band in range(6):
		var a := spin + float(band) * (PI / 3.0)
		var band_col := Color("#6FD6CE") if band % 3 == 0 else (Color("#F08BB0") if band % 3 == 1 else Color("#2468A3"))
		var p1 := pos + Vector2(cos(a), sin(a)) * (r * 0.88)
		var p2 := pos + Vector2(cos(a + PI * 0.82), sin(a + PI * 0.82)) * (r * 0.88)
		var mid := pos + Vector2(cos(a + PI * 0.41), sin(a + PI * 0.41)) * (r * 0.35)
		draw_polyline(PackedVector2Array([p1, mid, p2]), band_col.darkened(0.25), 11.0, true)
		draw_polyline(PackedVector2Array([p1, mid, p2]), band_col, 7.5, true)

	# Specular sheen + cozy outer outline
	draw_circle(pos + Vector2(-r * 0.30, -r * 0.32), r * 0.20, Color(1, 1, 1, 0.28))
	draw_arc(pos, r, 0.0, TAU, 32, Color("#1A4870"), 4.2, true)


func _draw_running_tabby_kitten(pos: Vector2, floor_y: float, t: float) -> void:
	# Kitten faces LEFT, actively running & pouncing after the rolling blue yarn ball!
	var orange := Color("#F79B3E")
	var dark_stripe := Color("#C26119")
	var cream := Color("#FFF3DC")
	var outline := Color("#5A3318")
	var rose := Color("#FF758F")

	var run_phase := t * 15.0
	var stride := sin(run_phase)
	var stretch := 1.0 + cos(run_phase) * 0.07

	# Moving ground shadow
	var sh_scale := clampf(1.0 - (floor_y - pos.y - 70.0) / 140.0, 0.55, 1.0)
	_draw_ellipse(Vector2(pos.x + 12.0, floor_y + 6.0), 96.0 * sh_scale, 20.0 * sh_scale, Color(0.28, 0.18, 0.10, 0.20 * sh_scale))

	# Dynamic motion speed lines trailing to the right of the kitten!
	for k in range(3):
		var ly := pos.y - 26.0 + float(k) * 28.0
		var lx := pos.x + 125.0 + float(k % 2) * 18.0
		draw_line(Vector2(lx, ly), Vector2(lx + 48.0, ly - 8.0), Color(0.65, 0.48, 0.34, 0.45), 4.0, true)

	# Actively wagging striped upright tail (right side)
	var wag := sin(t * 13.0) * 18.0
	var tail_pts := PackedVector2Array([
		pos + Vector2(68.0, -4.0),
		pos + Vector2(102.0, -34.0 + wag * 0.5),
		pos + Vector2(110.0, -82.0 + wag)
	])
	draw_polyline(tail_pts, outline, 28.0, true)
	draw_polyline(tail_pts, orange, 21.0, true)
	draw_circle(pos + Vector2(106.0, -64.0 + wag * 0.8), 8.0, dark_stripe)
	draw_circle(pos + Vector2(110.0, -82.0 + wag), 10.0, cream)

	# Back hind legs (cycling in run/pounce stride!)
	var hind_a := pos + Vector2(56.0 + stride * 24.0, 46.0 - maxf(0.0, stride) * 18.0)
	var hind_b := pos + Vector2(78.0 - stride * 22.0, 36.0 - maxf(0.0, -stride) * 22.0)
	_draw_paw(pos + Vector2(44.0, 14.0), hind_b, orange, cream, outline)
	_draw_paw(pos + Vector2(36.0, 18.0), hind_a, orange, cream, outline)

	# Plump stretching tabby torso
	var body_c := pos + Vector2(18.0, 10.0)
	_draw_ellipse(body_c, 64.0 * stretch, 44.0 / stretch, orange)
	# Tabby stripes on back
	for s_off in [-10.0, 12.0, 34.0]:
		draw_line(body_c + Vector2(s_off, -36.0), body_c + Vector2(s_off + 8.0, -8.0), dark_stripe, 9.0, true)
	# Soft cream belly
	_draw_ellipse(body_c + Vector2(-6.0, 16.0), 40.0, 22.0, cream)
	_draw_ellipse_outline(body_c, 64.0 * stretch, 44.0 / stretch, outline, 4.0)

	# Outstretched front pouncing paws reaching eagerly toward the yarn ball!
	var front_reach := pos + Vector2(-78.0 - stride * 18.0, -14.0 + cos(run_phase) * 12.0)
	var front_low := pos + Vector2(-54.0 + stride * 16.0, 44.0 - maxf(0.0, -stride) * 16.0)
	_draw_paw(pos + Vector2(-22.0, 4.0), front_reach, orange, cream, outline)
	_draw_paw(pos + Vector2(-16.0, 20.0), front_low, orange, cream, outline)
	# Cute pink paw pads on outstretched pouncing paw!
	draw_circle(front_reach + Vector2(-4.0, 2.0), 6.0, rose)

	# Adorable expressive kitten head (facing left-front toward the yarn ball!)
	var head := pos + Vector2(-34.0, -34.0)
	# Left & right tabby ears
	var ear_l := PackedVector2Array([head + Vector2(-46, -24), head + Vector2(-54, -84), head + Vector2(-8, -50)])
	var ear_r := PackedVector2Array([head + Vector2(40, -28), head + Vector2(46, -86), head + Vector2(2, -52)])
	draw_colored_polygon(ear_l, orange)
	draw_colored_polygon(ear_r, orange)
	draw_colored_polygon(PackedVector2Array([head + Vector2(-40, -32), head + Vector2(-46, -70), head + Vector2(-16, -48)]), rose * Color(1, 1, 1, 0.72))
	draw_colored_polygon(PackedVector2Array([head + Vector2(34, -36), head + Vector2(38, -72), head + Vector2(10, -50)]), rose * Color(1, 1, 1, 0.72))
	draw_polyline(PackedVector2Array([ear_l[0], ear_l[1], ear_l[2]]), outline, 4.0, true)
	draw_polyline(PackedVector2Array([ear_r[0], ear_r[1], ear_r[2]]), outline, 4.0, true)

	# Rounded head + forehead tabby M-stripes
	_draw_ellipse(head, 58.0, 50.0, orange)
	draw_line(head + Vector2(-14, -46), head + Vector2(-12, -24), dark_stripe, 7.0, true)
	draw_line(head + Vector2(0, -48), head + Vector2(0, -22), dark_stripe, 7.5, true)
	draw_line(head + Vector2(14, -46), head + Vector2(12, -24), dark_stripe, 7.0, true)
	_draw_ellipse_outline(head, 58.0, 50.0, outline, 4.0)

	# Cream muzzle & rosy cheeks
	_draw_ellipse(head + Vector2(-10.0, 18.0), 28.0, 18.0, cream)
	_draw_ellipse(head + Vector2(-36.0, 12.0), 11.0, 7.0, Color(1.0, 0.48, 0.58, 0.55))
	_draw_ellipse(head + Vector2(20.0, 12.0), 11.0, 7.0, Color(1.0, 0.48, 0.58, 0.55))

	# Wide joyful sparkling eyes
	for ex in [-28.0, 6.0]:
		var ec := head + Vector2(ex, -4.0)
		draw_circle(ec, 12.5, Color("#2A1810"))
		draw_circle(ec + Vector2(-4.0, -4.0), 4.5, Color.WHITE)
		draw_circle(ec + Vector2(3.5, 4.0), 2.2, Color(1, 1, 1, 0.8))

	# Cute pink nose & happy open pouncing smile
	draw_colored_polygon(PackedVector2Array([head + Vector2(-18, 6), head + Vector2(-4, 6), head + Vector2(-11, 14)]), rose)
	draw_circle(head + Vector2(-11, 22), 9.0, Color("#C94A5A"))
	draw_arc(head + Vector2(-17, 16), 7.0, 0.1, PI - 0.1, 10, outline, 3.0, true)
	draw_arc(head + Vector2(-5, 16), 7.0, 0.1, PI - 0.1, 10, outline, 3.0, true)

	# Delicate whiskers
	draw_line(head + Vector2(-46, 8), head + Vector2(-78, 2), outline, 2.4, true)
	draw_line(head + Vector2(-46, 16), head + Vector2(-76, 18), outline, 2.4, true)
	draw_line(head + Vector2(34, 8), head + Vector2(66, 2), outline, 2.4, true)
	draw_line(head + Vector2(34, 16), head + Vector2(64, 18), outline, 2.4, true)


func _draw_paw(shoulder: Vector2, paw: Vector2, body_c: Color, tip_c: Color, outline: Color) -> void:
	draw_line(shoulder, paw, outline, 28.0, true)
	draw_line(shoulder, paw, body_c, 21.0, true)
	draw_circle(paw, 13.5, tip_c)
	draw_arc(paw, 13.5, 0.0, TAU, 16, outline, 3.2, true)


func _draw_knitting_needle_progress(w: float, h: float, prog: float) -> void:
	var font := ThemeDB.fallback_font
	var msg := "Yükleniyor... Yumaklar sarılıyor..." if Loc.lang == "tr" else "Loading... Winding yarn..."
	var msg_sz := font.get_string_size(msg, HORIZONTAL_ALIGNMENT_CENTER, -1, 30)
	draw_string(font, Vector2((w - msg_sz.x) * 0.5, h * 0.855), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("#5A361E"))

	var needle_y := h * 0.892
	var needle_l := w * 0.12
	var needle_r := w * 0.88
	var needle_h := 16.0

	draw_line(Vector2(needle_l, needle_y + 5.0), Vector2(needle_r, needle_y + 5.0), Color(0.25, 0.15, 0.06, 0.18), needle_h, true)
	draw_line(Vector2(needle_l, needle_y), Vector2(needle_r - 22.0, needle_y), Color("#B87E45"), needle_h, true)
	draw_line(Vector2(needle_l, needle_y - 3.0), Vector2(needle_r - 26.0, needle_y - 3.0), Color("#E8BC86"), 5.0, true)
	draw_line(Vector2(needle_l, needle_y + 5.0), Vector2(needle_r - 24.0, needle_y + 5.0), Color("#7D4E24"), 3.5, true)

	draw_colored_polygon(PackedVector2Array([
		Vector2(needle_r - 24.0, needle_y - 8.0),
		Vector2(needle_r + 18.0, needle_y),
		Vector2(needle_r - 24.0, needle_y + 8.0)
	]), Color("#C88E52"))
	draw_polyline(PackedVector2Array([
		Vector2(needle_r - 24.0, needle_y - 8.0),
		Vector2(needle_r + 18.0, needle_y),
		Vector2(needle_r - 24.0, needle_y + 8.0)
	]), Color("#6B3E1A"), 2.5, true)

	var knob_c := Vector2(needle_l - 8.0, needle_y)
	draw_circle(knob_c + Vector2(0, 4), 19.0, Color(0.25, 0.15, 0.06, 0.20))
	draw_circle(knob_c, 19.0, Color("#C4884E"))
	draw_circle(knob_c + Vector2(-5, -5), 7.5, Color("#F2CFA0"))
	draw_arc(knob_c, 19.0, 0.0, TAU, 22, Color("#6B3E1A"), 3.0, true)

	var scarf_l := needle_l + 34.0
	var scarf_r := needle_r - 44.0
	var total_cols := 24
	var visible_cols := int(round(prog * float(total_cols)))
	var col_w := (scarf_r - scarf_l) / float(total_cols)
	var scarf_h := 56.0
	var stripe_colors := [
		Color("#FF9234"), Color("#F05D74"), Color("#4FA3E3"),
		Color("#FFD147"), Color("#4CC4A8"), Color("#9E74D9"),
		Color("#FF9234"), Color("#4FA3E3")
	]

	for i in range(visible_cols):
		var sx := scarf_l + float(i) * col_w
		var stripe_idx := mini(stripe_colors.size() - 1, int(i / 3))
		var base_c: Color = stripe_colors[stripe_idx]
		var dark_c := base_c.darkened(0.32)
		var light_c := base_c.lightened(0.28)
		draw_circle(Vector2(sx + col_w * 0.5, needle_y - 2.0), col_w * 0.44, base_c)
		draw_arc(Vector2(sx + col_w * 0.5, needle_y - 2.0), col_w * 0.44, 0.0, TAU, 12, dark_c, 2.2, true)
		var body_r := Rect2(Vector2(sx + 1.0, needle_y + 6.0), Vector2(col_w - 2.0, scarf_h))
		draw_rect(body_r, base_c, true)
		draw_rect(body_r, dark_c, false, 2.0)
		for row in range(3):
			var vy := needle_y + 16.0 + float(row) * 16.0
			var cx := sx + col_w * 0.5
			draw_line(Vector2(cx - col_w * 0.30, vy - 5.0), Vector2(cx, vy + 6.0), dark_c, 2.4, true)
			draw_line(Vector2(cx + col_w * 0.30, vy - 5.0), Vector2(cx, vy + 6.0), light_c, 2.4, true)

	if visible_cols > 0:
		var start_p := Vector2(scarf_l + 4.0, needle_y + 6.0 + scarf_h)
		draw_polyline(PackedVector2Array([start_p, start_p + Vector2(-12, 16), start_p + Vector2(-24, 28)]), Color("#FF9234"), 5.0, true)
		var end_p := Vector2(scarf_l + float(visible_cols) * col_w - 4.0, needle_y + 6.0 + scarf_h)
		var end_c: Color = stripe_colors[mini(stripe_colors.size() - 1, int((visible_cols - 1) / 3))]
		draw_polyline(PackedVector2Array([end_p, end_p + Vector2(12, 16), end_p + Vector2(24, 28)]), end_c, 5.0, true)

	var pct_txt := "%d%%" % int(round(prog * 100.0))
	var pct_sz := font.get_string_size(pct_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 34)
	draw_string(font, Vector2((w - pct_sz.x) * 0.5, needle_y + scarf_h + 48.0), pct_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color("#5A361E"))


func _draw_four_star(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array([
		c + Vector2(0, -r), c + Vector2(r * 0.25, -r * 0.25),
		c + Vector2(r, 0), c + Vector2(r * 0.25, r * 0.25),
		c + Vector2(0, r), c + Vector2(-r * 0.25, r * 0.25),
		c + Vector2(-r, 0), c + Vector2(-r * 0.25, -r * 0.25)
	])
	draw_colored_polygon(pts, col)


func _draw_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(28):
		var a := (TAU * float(i)) / 28.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)


func _draw_ellipse_outline(center: Vector2, rx: float, ry: float, col: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i in range(29):
		var a := (TAU * float(i % 28)) / 28.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_polyline(pts, col, width, true)
