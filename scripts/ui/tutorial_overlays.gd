class_name TutorialOverlays
extends Control

## Manages both the animated bouncing tutorial hand pointer (for the first tutorial level)
## and the "Eğitim: 3 Makara Birleştirme" popup card with Onayla button.

signal merge_tutorial_acknowledged()

var _hand_active: bool = false
var _hand_target_global: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _merge_panel: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_merge_popup()
	set_process(true)


func show_hand_at(global_pos: Vector2) -> void:
	_hand_active = true
	_hand_target_global = global_pos
	queue_redraw()


func hide_hand() -> void:
	_hand_active = false
	queue_redraw()


func show_merge_tutorial() -> void:
	_merge_panel.visible = true


func _process(delta: float) -> void:
	_time += delta
	if _hand_active:
		queue_redraw()


func _draw() -> void:
	if not _hand_active:
		return
	var local_pos := get_global_transform().affine_inverse() * _hand_target_global
	var bob := absf(sin(_time * 5.2)) * 22.0
	var p := local_pos + Vector2(18.0, 26.0 + bob)

	# Cozy pulsing tap target ring
	var ring_r := 30.0 + sin(_time * 6.0) * 8.0
	draw_arc(local_pos, ring_r, 0.0, TAU, 24, Color(1.0, 0.92, 0.35, 0.85), 5.0, true)

	# Cute cartoon orange-sleeved hand pointing at the spool
	draw_circle(p + Vector2(26.0, 32.0), 22.0, Color("#FF921C"))
	draw_arc(p + Vector2(26.0, 32.0), 22.0, 0.0, TAU, 20, Color("#5A3318"), 3.0, true)
	draw_circle(p + Vector2(10.0, 14.0), 22.0, Color("#FFD6B8"))
	draw_line(p + Vector2(-4.0, 4.0), p + Vector2(-18.0, -16.0), Color("#FFD6B8"), 15.0, true)
	draw_circle(p + Vector2(-18.0, -16.0), 8.0, Color("#FFD6B8"))
	draw_arc(p + Vector2(10.0, 14.0), 22.0, 0.0, TAU, 20, Color("#7A4B2A"), 2.8, true)

	# Helper callout pill
	var font := ThemeDB.fallback_font
	var txt := Loc.t("tap_hint")
	var sz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 24)
	var pill_rect := Rect2(p + Vector2(-sz.x * 0.5 - 14.0, 56.0), Vector2(sz.x + 28.0, 40.0))
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#FF6B8B")
	st.border_color = Color.WHITE
	st.set_border_width_all(3)
	st.set_corner_radius_all(16)
	st.draw(get_canvas_item(), pill_rect)
	draw_string(font, pill_rect.position + Vector2(14.0, 28.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)


func _build_merge_popup() -> void:
	_merge_panel = Control.new()
	_merge_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_merge_panel.visible = false
	_merge_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_merge_panel)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.14, 0.10, 0.08, 0.62)
	_merge_panel.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_merge_panel.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(780, 0)
	card.add_theme_stylebox_override("panel", RoyalUI.make_royal_card_box(Color("#FFF7E8"), Color("#2B85F5"), 40))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 22)
	card.add_child(vbox)

	vbox.add_child(RoyalUI.make_ribbon_header("Eğitim", Color("#2B85F5")))

	var diagram := _MergeDiagramCanvas.new()
	diagram.custom_minimum_size = Vector2(0, 220)
	vbox.add_child(diagram)

	var desc := Label.new()
	desc.text = "Aynı renkten üç normal makarayı havuza dizdiğinde tek bir Gelişmiş Makarada birleşirler ve 2 kat hızlı sararak 2 yuvayı boşaltırlar!"
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	desc.add_theme_font_size_override("font_size", 25)
	desc.add_theme_color_override("font_color", Color("#5C3A1E"))
	vbox.add_child(desc)

	var ok_btn := Button.new()
	ok_btn.text = "Onayla"
	ok_btn.custom_minimum_size = Vector2(380, 96)
	ok_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	RoyalUI.style_puffy_button(ok_btn, Color("#49C014"), 28, 34)
	ok_btn.pressed.connect(func() -> void:
		_merge_panel.visible = false
		merge_tutorial_acknowledged.emit()
	)
	vbox.add_child(ok_btn)


class _MergeDiagramCanvas extends Control:
	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_rect(Rect2(Vector2.ZERO, size), Color("#F7E5D0"), true)
		var c := Color("#2EC4B6")
		var d := Color("#17877D")
		# 3 small spools on left -> arrow -> 1 big golden-glow upgraded spool on right
		for i in range(3):
			var cx := w * (0.18 + float(i) * 0.14)
			var cy := h * 0.55
			draw_circle(Vector2(cx, cy), 34.0, c)
			draw_arc(Vector2(cx, cy), 34.0, 0.0, TAU, 24, d, 4.0, true)
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(w * 0.57, h * 0.62), "➜", HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color("#FF8C2E"))
		var bx := w * 0.78
		var by := h * 0.55
		draw_circle(Vector2(bx, by), 62.0, Color(1.0, 0.84, 0.22, 0.35))
		draw_circle(Vector2(bx, by), 48.0, c)
		draw_arc(Vector2(bx, by), 48.0, 0.0, TAU, 28, Color("#FFD93D"), 5.0, true)
		draw_string(font, Vector2(bx - 22.0, by + 10.0), "2x", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color.WHITE)
