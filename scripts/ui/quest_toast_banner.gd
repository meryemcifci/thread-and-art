class_name QuestToastBanner
extends Control

## Sleek golden craft slide-down notification banner shown at the top of the screen
## whenever the player completes a quest mid-game!

var _queue: Array[Dictionary] = []
var _active: Dictionary = {}
var _timer: float = 0.0
var _slide_t: float = 0.0 # 0 = hidden above top, 1 = fully visible
var _state: int = 0 # 0=idle, 1=entering, 2=holding, 3=exiting


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	custom_minimum_size = Vector2(0, 150)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	set_process(false)


func enqueue_quest(q: Dictionary) -> void:
	_queue.append(q.duplicate(true))
	if _state == 0:
		_start_next()


func _start_next() -> void:
	if _queue.is_empty():
		_state = 0
		visible = false
		set_process(false)
		return
	_active = _queue.pop_front()
	_state = 1
	_slide_t = 0.0
	_timer = 0.0
	visible = true
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	match _state:
		1:
			_slide_t = minf(1.0, _slide_t + delta * 4.2)
			if _slide_t >= 1.0:
				_state = 2
				_timer = 2.8
			queue_redraw()
		2:
			_timer -= delta
			if _timer <= 0.0:
				_state = 3
		3:
			_slide_t = maxf(0.0, _slide_t - delta * 3.8)
			queue_redraw()
			if _slide_t <= 0.0:
				_start_next()


func _draw() -> void:
	if _active.is_empty():
		return
	var ease_t := 1.0 - pow(1.0 - _slide_t, 3.0)
	var bw := minf(size.x - 64.0, 820.0)
	var bh := 104.0
	var bx := (size.x - bw) * 0.5
	var by := lerpf(-bh - 20.0, 28.0, ease_t)
	var r := Rect2(Vector2(bx, by), Vector2(bw, bh))

	# Rich golden-amber stitched notification pill
	var s := StyleBoxFlat.new()
	s.bg_color = Color("#FFF8E5")
	s.border_color = Color("#D99B26")
	s.set_border_width_all(4)
	s.border_width_bottom = 8
	s.set_corner_radius_all(30)
	s.shadow_color = Color(0.18, 0.10, 0.02, 0.34)
	s.shadow_size = 16
	s.shadow_offset = Vector2(0, 7)
	s.draw(get_canvas_item(), r)
	CraftUI.draw_dashed_rounded_rect(self, Rect2(r.position + Vector2(8, 8), r.size - Vector2(16, 20)), 22.0, Color("#D9A84E"), 2.0)

	# Left golden trophy/star medallion
	var mc := Vector2(r.position.x + 56.0, r.position.y + bh * 0.48)
	draw_circle(mc, 32.0, Color("#FFD247"))
	draw_arc(mc, 32.0, 0.0, TAU, 24, Color("#A66A12"), 3.0, true)
	CraftUI.draw_coin_icon(self, mc, 20.0)

	var font := ThemeDB.fallback_font
	var is_tr := (Loc.lang == "tr")
	var hdr := "🏆 GÖREV TAMAMLANDI!" if is_tr else "🏆 QUEST COMPLETED!"
	draw_string(font, Vector2(r.position.x + 104.0, r.position.y + 40.0), hdr, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#B56500"))

	var title := String(_active.get("title_tr" if is_tr else "title_en", ""))
	draw_string(font, Vector2(r.position.x + 104.0, r.position.y + 76.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#4D2B12"))

	# Right reward pill (+XX)
	var rew_txt := "+%d" % int(_active.get("reward", 0))
	var pr := Rect2(Vector2(r.end.x - 146.0, r.position.y + 22.0), Vector2(124.0, 56.0))
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color("#5EC437")
	ps.border_color = Color("#2E7314")
	ps.set_border_width_all(2)
	ps.border_width_bottom = 5
	ps.set_corner_radius_all(20)
	ps.draw(get_canvas_item(), pr)
	CraftUI.draw_coin_icon(self, Vector2(pr.position.x + 28.0, pr.position.y + 27.0), 14.0)
	draw_string(font, Vector2(pr.position.x + 50.0, pr.position.y + 37.0), rew_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)
