extends CanvasLayer

var joy := Vector2.ZERO
var look_acc := Vector2.ZERO
var jump_queued := false
var sprint_held := false
var touch_ui := false
var font: Font
var root: Control
var world: Node3D
var title: Label
var hint: Label

var _joy_id := -1
var _joy_start := Vector2.ZERO
var _joy_pos := Vector2.ZERO
var _look_id := -1
var _look_last := Vector2.ZERO
var health := 100.0
var disguise := 0.0
var map_open := false
var _jump_down := false
var _sprint_down := false

const JOY_R := 86.0
const BTN_R := 44.0

func _process(_d: float) -> void:
	root.queue_redraw()

func _ready() -> void:
	touch_ui = DisplayServer.is_touchscreen_available() or OS.get_environment("SHOW_TOUCH") == "1"
	font = load("res://assets/Amiri-Regular.ttf")
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.draw.connect(_on_draw)
	title = Label.new()
	title.text = "نعرمر — الفصل الأول"
	title.add_theme_font_override("font", font)
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(0.98, 0.93, 0.82))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.65))
	title.add_theme_constant_override("shadow_offset_y", 2)
	title.text_direction = Control.TEXT_DIRECTION_RTL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title.anchor_left = 0.0
	title.anchor_right = 0.0
	title.offset_left = 24.0
	title.offset_right = 480.0
	title.offset_top = 14.0
	title.offset_bottom = 56.0
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	root.add_child(title)
	hint = Label.new()
	hint.text = "WASD للحركة   •   Shift للجري   •   Space للقفز   •   الفأرة للكاميرا"
	hint.add_theme_font_override("font", font)
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", Color(0.97, 0.92, 0.82, 0.92))
	hint.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	hint.add_theme_constant_override("shadow_offset_y", 2)
	hint.text_direction = Control.TEXT_DIRECTION_RTL
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.anchor_right = 1.0
	hint.offset_left = 0.0
	hint.offset_right = 0.0
	hint.offset_top = -46.0
	hint.offset_bottom = -12.0
	root.add_child(hint)
	if OS.get_environment("MAP") == "1":
		map_open = true
	var dv := OS.get_environment("DISGUISE")
	if dv != "":
		disguise = float(dv)
	root.queue_redraw()

func _vp() -> Vector2:
	return get_viewport().get_visible_rect().size

func _joy_center() -> Vector2:
	var s := _vp()
	return Vector2(140.0, s.y - 140.0)

func _jump_center() -> Vector2:
	var s := _vp()
	return Vector2(s.x - 108.0, s.y - 104.0)

func _sprint_center() -> Vector2:
	var s := _vp()
	return Vector2(s.x - 108.0, s.y - 216.0)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		map_open = not map_open
		root.queue_redraw()

func _world_to_map(p: Vector3, rect: Rect2) -> Vector2:
	var half := 24.0
	var u: float = (p.x + half) / (half * 2.0)
	var v: float = (p.z + half) / (half * 2.0)
	return rect.position + Vector2(u * rect.size.x, v * rect.size.y)

func _draw_minimap() -> void:
	var s := _vp()
	var r := 88.0
	var c := Vector2(s.x - r - 40.0, r + 96.0)
	var span := 52.0
	var k: float = (r * 1.34) / span
	root.draw_circle(c, r + 2.0, Color(0.05, 0.04, 0.03, 0.62))
	root.draw_circle(c, r, Color(0.20, 0.16, 0.12, 0.82))
	if world != null:
		for rc in world.map_rects:
			var a := c + Vector2((rc.position.x + rc.size.x * 0.5) * k, (rc.position.y + rc.size.y * 0.5) * k)
			var sz := Vector2(rc.size.x * k, rc.size.y * k)
			root.draw_rect(Rect2(a - sz * 0.5, sz), Color(0.88, 0.76, 0.50, 0.85), false, 1.6)
		for col in world.map_cols:
			root.draw_circle(c + Vector2(col.x * k, col.z * k), 2.2, Color(0.80, 0.70, 0.48, 0.7))
		for e in world.npcs:
			var n: Node3D = e["node"]
			var p2 := c + Vector2(n.global_position.x * k, n.global_position.z * k)
			root.draw_circle(p2, 4.0, Color(0.95, 0.85, 0.55) if e["kind"] == "civ" else Color(0.85, 0.25, 0.2))
		var pp := c + Vector2(world.player.global_position.x * k, world.player.global_position.z * k)
		root.draw_circle(pp, 5.5, Color(0.25, 0.85, 0.95))
		var fwd := Vector2(sin(world.player.cam_yaw), -cos(world.player.cam_yaw))
		root.draw_line(pp, pp + fwd * 14.0, Color(0.25, 0.85, 0.95, 0.9), 2.0, true)
	var hr := r + 13.0
	for t in range(0, 11):
		var a2: float = PI * 1.5 - PI * (float(t) / 10.0)
		root.draw_line(c + Vector2(cos(a2), sin(a2)) * (hr - 5.0), c + Vector2(cos(a2), sin(a2)) * (hr + 5.0), Color(0.06, 0.05, 0.04, 0.6), 1.5, true)
	for t in range(0, 11):
		var a3: float = PI * (float(t) / 10.0)
		root.draw_line(c + Vector2(cos(a3), sin(a3)) * (hr - 5.0), c + Vector2(cos(a3), sin(a3)) * (hr + 5.0), Color(0.06, 0.05, 0.04, 0.6), 1.5, true)
	root.draw_arc(c, hr, PI * 0.5, PI * 1.5, 40, Color(0.08, 0.06, 0.05, 0.55), 9.0, true)
	var hf: float = clamp(health / 100.0, 0.0, 1.0)
	root.draw_arc(c, hr, PI * 1.5 - PI * hf, PI * 1.5, 40, Color(0.78, 0.20, 0.16), 9.0, true)
	var dcol := Color(0.82, 0.68, 0.30)
	var dstate := "معروف"
	if disguise >= 0.45:
		dcol = Color(0.90, 0.78, 0.22)
		dstate = "يلاحظونه"
	if disguise >= 0.85:
		dcol = Color(0.88, 0.20, 0.16)
		dstate = "تعرفوا عليه"
	root.draw_arc(c, hr, 0.0, PI, 40, Color(0.08, 0.06, 0.05, 0.55), 9.0, true)
	root.draw_arc(c, hr, 0.0, PI * clamp(disguise, 0.02, 1.0), 40, dcol, 9.0, true)
	if disguise >= 0.85:
		var pulse: float = 0.5 + 0.5 * sin(float(Time.get_ticks_msec()) * 0.008)
		root.draw_arc(c, hr + 7.0, 0.0, TAU, 48, Color(0.9, 0.2, 0.15, 0.25 + 0.45 * pulse), 3.0, true)
	root.draw_arc(c, r, 0.0, TAU, 64, Color(0.88, 0.78, 0.55, 0.9), 2.0, true)
	var npos := c + Vector2(0, -r - 2.0)
	root.draw_colored_polygon(PackedVector2Array([npos + Vector2(0, -12), npos + Vector2(-6, 0), npos + Vector2(6, 0)]), Color(0.92, 0.84, 0.62))
	if font != null:
		root.draw_string(font, c + Vector2(-r + 8.0, -r + 24.0), "ش", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.92, 0.84, 0.62))
		var hl := "الصحة %d" % int(health)
		var hw: float = font.get_string_size(hl, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var tw: float = font.get_string_size(dstate, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var plate := Rect2(c + Vector2(-hw - tw - 26.0, r + 24.0), Vector2(hw + tw + 52.0, 28.0))
		root.draw_rect(plate, Color(0.04, 0.03, 0.02, 0.55), true)
		root.draw_string(font, c + Vector2(-hw - 8.0, r + 44.0), hl, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.98, 0.94, 0.88))
		root.draw_string(font, c + Vector2(8.0, r + 44.0), dstate, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, dcol.lightened(0.25))

func _draw_map() -> void:
	var s := _vp()
	var size := Vector2(min(s.x, s.y) * 0.78, min(s.x, s.y) * 0.78)
	var rect := Rect2((s - size) * 0.5, size)
	root.draw_rect(Rect2(Vector2.ZERO, s), Color(0.02, 0.02, 0.02, 0.55), true)
	root.draw_rect(rect, Color(0.16, 0.13, 0.10, 0.92), true)
	root.draw_rect(rect, Color(0.85, 0.72, 0.45, 0.85), false, 2.0)
	var inner := rect.grow(-size.x * 0.06)
	root.draw_rect(inner, Color(0.28, 0.22, 0.16, 0.95), true)
	root.draw_rect(inner, Color(0.80, 0.66, 0.40, 0.7), false, 1.5)
	var gate := _world_to_map(Vector3(0, 0, -22), inner)
	root.draw_rect(Rect2(gate + Vector2(-inner.size.x * 0.12, -4), Vector2(inner.size.x * 0.24, 8)), Color(0.9, 0.8, 0.5, 0.9), true)
	if world != null:
		for e in world.npcs:
			var n: Node3D = e["node"]
			var pt := _world_to_map(n.global_position, inner)
			var col := Color(0.95, 0.85, 0.55) if e["kind"] == "civ" else Color(0.85, 0.25, 0.2)
			root.draw_circle(pt, 6.0, col)
		var pp := _world_to_map(world.player.global_position, inner)
		root.draw_circle(pp, 9.0, Color(0.25, 0.85, 0.95))
		root.draw_arc(pp, 13.0, 0.0, TAU, 24, Color(0.25, 0.85, 0.95, 0.6), 2.0, true)
	if font != null:
		root.draw_string(font, rect.position + Vector2(16, 30), "خريطة المنطقة", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.98, 0.93, 0.82))
		root.draw_string(font, rect.position + Vector2(16, rect.size.y - 16), "أنت   •   مدنيون   •   أعداء", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.9, 0.85, 0.72))

func _unhandled_input(event: InputEvent) -> void:
	if not touch_ui:
		return
	if event is InputEventScreenTouch:
		var p: Vector2 = event.position
		if event.pressed:
			if p.distance_to(_jump_center()) < BTN_R + 22.0:
				jump_queued = true
				_jump_down = true
				root.queue_redraw()
				return
			if p.distance_to(_sprint_center()) < BTN_R + 22.0:
				sprint_held = true
				_sprint_down = true
				root.queue_redraw()
				return
			if p.x < _vp().x * 0.45 and p.y > _vp().y * 0.45:
				_joy_id = event.index
				_joy_start = p
				_joy_pos = p
				root.queue_redraw()
			else:
				_look_id = event.index
				_look_last = p
		else:
			if event.index == _joy_id:
				_joy_id = -1
				joy = Vector2.ZERO
				_jump_down = false
				root.queue_redraw()
			if event.index == _look_id:
				_look_id = -1
			if _jump_down and p.distance_to(_jump_center()) < BTN_R + 40.0:
				_jump_down = false
			if _sprint_down and p.distance_to(_sprint_center()) < BTN_R + 40.0:
				sprint_held = false
				_sprint_down = false
				root.queue_redraw()
	elif event is InputEventScreenDrag:
		if event.index == _joy_id:
			_joy_pos = event.position
			var d: Vector2 = _joy_pos - _joy_start
			if d.length() > JOY_R:
				d = d.normalized() * JOY_R
			joy = d / JOY_R
			root.queue_redraw()
		elif event.index == _look_id:
			look_acc += event.position - _look_last
			_look_last = event.position

func get_joy() -> Vector2:
	return joy

func is_sprinting() -> bool:
	return sprint_held

func consume_jump() -> bool:
	if jump_queued:
		jump_queued = false
		return true
	return false

func consume_look() -> Vector2:
	var d := look_acc
	look_acc = Vector2.ZERO
	return d

func _meter(pos: Vector2, value: float, col: Color, label: String) -> void:
	var w := 190.0
	var h := 16.0
	root.draw_rect(Rect2(pos, Vector2(w, h)), Color(0.06, 0.05, 0.04, 0.55), true)
	root.draw_rect(Rect2(pos + Vector2(2, 2), Vector2((w - 4.0) * clamp(value, 0.0, 1.0), h - 4.0)), col, true)
	root.draw_rect(Rect2(pos, Vector2(w, h)), Color(0.95, 0.88, 0.72, 0.5), false, 1.5)
	if font != null:
		root.draw_string(font, pos + Vector2(w + 12.0, h - 1.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.98, 0.93, 0.82))

func _on_draw() -> void:
	_draw_minimap()
	if not touch_ui:
		return
	var jc := _joy_center()
	root.draw_circle(jc, JOY_R, Color(0.05, 0.04, 0.03, 0.35))
	root.draw_arc(jc, JOY_R, 0.0, TAU, 48, Color(0.95, 0.88, 0.72, 0.55), 2.5, true)
	var knob := jc + joy * JOY_R
	root.draw_circle(knob, 34.0, Color(0.95, 0.88, 0.72, 0.55))
	var jb := _jump_center()
	root.draw_circle(jb, BTN_R, Color(0.10, 0.08, 0.06, 0.42) if not _jump_down else Color(0.75, 0.55, 0.25, 0.65))
	root.draw_arc(jb, BTN_R, 0.0, TAU, 40, Color(0.95, 0.88, 0.72, 0.6), 2.5, true)
	var sb := _sprint_center()
	root.draw_circle(sb, BTN_R, Color(0.10, 0.08, 0.06, 0.42) if not _sprint_down else Color(0.75, 0.55, 0.25, 0.65))
	root.draw_arc(sb, BTN_R, 0.0, TAU, 40, Color(0.95, 0.88, 0.72, 0.6), 2.5, true)
	if font != null:
		root.draw_string(font, jb + Vector2(-9, 12), "⤒", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.98, 0.93, 0.82))
		root.draw_string(font, sb + Vector2(-13, 11), "»", HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color(0.98, 0.93, 0.82))
