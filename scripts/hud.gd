extends CanvasLayer

var joy := Vector2.ZERO
var look_acc := Vector2.ZERO
var jump_queued := false
var attack_queued := false
var sprint_held := false
var block_held := false
var dodge_queued := false
var block_flash := 0.0
var _block_down := false
var _dodge_down := false
var _block_id := -1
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
var disguised_ui := false
var line_speaker := ""
var line_text := ""
var disguise_queued := false
var title_card := 0.0
var objective := ""  # chapter 1 sets the real first task; no objective before that
var _jump_down := false
var _attack_down := false
var _sprint_down := false
var _dodge_t := 0.0

const JOY_R := 86.0
const BTN_R := 44.0

func _process(_d: float) -> void:
	if block_flash > 0.0:
		block_flash = maxf(block_flash - _d, 0.0)
	if _dodge_down and not dodge_queued:
		_dodge_down = false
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
	title.text = "نعرم — الفصل الأول"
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
	hint.text = "WASD للحركة   •   Shift للجري   •   Space للقفز   •   G للتنكّر   •   الفأرة للكاميرا"
	hint.add_theme_font_override("font", font)
	hint.add_theme_font_size_override("font_size", 24)
	hint.add_theme_color_override("font_color", Color(1.0, 0.97, 0.90, 1.0))
	hint.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.92))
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

func _attack_center() -> Vector2:
	var s := _vp()
	return Vector2(s.x - 236.0, s.y - 120.0)

func _block_center() -> Vector2:
	var s := _vp()
	return Vector2(s.x - 236.0, s.y - 232.0)

func _dodge_center() -> Vector2:
	var s := _vp()
	return Vector2(s.x - 364.0, s.y - 120.0)

func _disguise_center() -> Vector2:
	var s := _vp()
	return Vector2(s.x - 108.0, s.y - 328.0)

func set_disguise_hint(on: bool) -> void:
	disguised_ui = on
	if hint != null:
		hint.text = ("متنكّر بزيّ عامي   •   G للعودة إلى الزيّ الملكي" if on else "WASD للحركة   •   Shift للجري   •   Space للقفز   •   G للتنكّر   •   الفأرة للكاميرا")
	root.queue_redraw()

func consume_disguise() -> bool:
	if disguise_queued:
		disguise_queued = false
		return true
	return false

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
		# the map is centred on the player, so it keeps working out in the street
		var po := Vector2(world.player.global_position.x, world.player.global_position.z)
		for rc in world.map_rects:
			var a := c + (Vector2(rc.position.x + rc.size.x * 0.5, rc.position.y + rc.size.y * 0.5) - po) * k
			var sz := Vector2(rc.size.x * k, rc.size.y * k)
			if a.distance_to(c) > r + sz.length():
				continue
			var rr := Rect2(a - sz * 0.5, sz)
			root.draw_rect(rr, Color(0.90, 0.78, 0.52, 0.13), true)
			root.draw_rect(rr, Color(0.90, 0.78, 0.52, 0.85), false, 1.5)
		for col in world.map_cols:
			var cp := c + (Vector2(col.x, col.z) - po) * k
			if cp.distance_to(c) > r - 4.0:
				continue
			root.draw_circle(cp, 2.0, Color(0.84, 0.74, 0.52, 0.75))
		for e in world.npcs:
			var n: Node3D = e["node"]
			var p2 := c + (Vector2(n.global_position.x, n.global_position.z) - po) * k
			if p2.distance_to(c) > r - 5.0:
				continue
			root.draw_circle(p2, 4.0, Color(0.95, 0.85, 0.55) if e["kind"] == "civ" else Color(0.85, 0.25, 0.2))
		# the player is an arrow, not a dot, so his facing reads at a glance
		var pp := c
		var fwd := Vector2(sin(world.player.cam_yaw), -cos(world.player.cam_yaw))
		var rgt := Vector2(-fwd.y, fwd.x)
		root.draw_colored_polygon(PackedVector2Array([pp + fwd * 9.5, pp - fwd * 5.0 + rgt * 5.5, pp - fwd * 5.0 - rgt * 5.5]), Color(0.25, 0.85, 0.95))
		root.draw_polyline(PackedVector2Array([pp + fwd * 9.5, pp - fwd * 5.0 + rgt * 5.5, pp - fwd * 5.0 - rgt * 5.5, pp + fwd * 9.5]), Color(0.85, 0.97, 1.0, 0.85), 1.2, true)
	# a thin tick band hugs the disc; the health and disguise arcs sit outside it
	# two concentric rings, both filling clockwise from north: health inside, disguise
	# outside. Half-rings at one radius read as a stray gold horn; full rings read as a gauge
	root.draw_arc(c, r + 6.0, 0.0, TAU, 64, Color(0.08, 0.06, 0.05, 0.32), 8.0, true)
	for t in range(0, 21):
		var a2: float = PI * 1.5 - TAU * (float(t) / 20.0)
		var dir := Vector2(cos(a2), sin(a2))
		var big: bool = t % 5 == 0
		root.draw_line(c + dir * (r + 2.5), c + dir * (r + (9.0 if big else 7.0)), Color(0.92, 0.84, 0.62, 0.55 if big else 0.30), 2.0 if big else 1.4, true)
	var hr := r + 13.0
	root.draw_arc(c, hr, 0.0, TAU, 64, Color(0.08, 0.06, 0.05, 0.78), 9.0, true)
	var hf: float = clamp(health / 100.0, 0.0, 1.0)
	root.draw_arc(c, hr, PI * 1.5, PI * 1.5 + TAU * hf, 64, Color(0.88, 0.74, 0.40), 9.0, true)
	var dcol := Color(0.42, 0.62, 0.74)
	var dstate := "معروف"
	if disguise >= 0.45:
		dcol = Color(0.90, 0.78, 0.22)
		dstate = "يلاحظونه"
	if disguise >= 0.85:
		dcol = Color(0.88, 0.20, 0.16)
		dstate = "تعرفوا عليه"
	var dr := hr + 11.5
	root.draw_arc(c, dr, 0.0, TAU, 64, Color(0.08, 0.06, 0.05, 0.72), 6.5, true)
	if disguise > 0.02:
		root.draw_arc(c, dr, PI * 1.5, PI * 1.5 + TAU * clamp(disguise, 0.03, 1.0), 64, dcol, 6.5, true)
	if disguise >= 0.85:
		var pulse: float = 0.5 + 0.5 * sin(float(Time.get_ticks_msec()) * 0.008)
		root.draw_arc(c, dr + 6.5, 0.0, TAU, 48, Color(0.9, 0.2, 0.15, 0.25 + 0.45 * pulse), 3.0, true)
	root.draw_arc(c, r, 0.0, TAU, 64, Color(0.88, 0.78, 0.55, 0.9), 2.0, true)
	var npos := c + Vector2(0, -dr - 14.0)
	root.draw_colored_polygon(PackedVector2Array([npos + Vector2(0, -12), npos + Vector2(-6, 0), npos + Vector2(6, 0)]), Color(0.92, 0.84, 0.62))
	if font != null:
		# one plate centred under the ring, kept inside the screen edge
		# health only shows once something has taken it off full: nothing in the chapters
		# damages him yet, so a constant "الصحة 100" was just a label under the map
		var hl := ("الصحة %d" % int(health)) if health < 99.5 else ""
		var hw: float = font.get_string_size(hl, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x if hl != "" else 0.0
		# say what the word is: on its own «معروف» next to the map reads as debug text
		var dlabel := "التنكر: " + dstate
		var tw: float = font.get_string_size(dlabel, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var pw: float = hw + tw + (46.0 if hl != "" else 32.0)
		var px: float = clamp(c.x - pw * 0.5, 10.0, s.x - pw - 10.0)
		var py: float = c.y + dr + 12.0
		var plate := Rect2(Vector2(px, py), Vector2(pw, 38.0))
		root.draw_rect(plate, Color(0.03, 0.02, 0.02, 0.86), true)
		root.draw_rect(plate, Color(0.92, 0.82, 0.58, 0.60), false, 1.6)
		# right to left: health, separator, disguise state
		if hl != "":
			root.draw_string(font, Vector2(px + pw - 15.0 - hw, py + 27.0), hl, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1.0, 0.97, 0.92))
			root.draw_circle(Vector2(px + pw * 0.5, py + 19.0), 2.4, Color(0.94, 0.84, 0.60, 0.75))
		root.draw_string(font, Vector2(px + 15.0, py + 27.0), dlabel, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, dcol.lightened(0.45))

func _draw_objective() -> void:
	# the player should never stand in the courtyard wondering what to do next
	if font == null or line_text != "":
		return
	var z: float = 0.0
	if world != null and world.player != null:
		z = world.player.global_position.z
	var txt := objective
	if z <= -22.0 and z > -40.0:
		txt = "اعبر السوق"
	elif z <= -40.0:
		txt = "واصل الطريق في الشارع"
	var s := _vp()
	var pos := Vector2(24.0, 92.0)
	var tw: float = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	root.draw_rect(Rect2(pos + Vector2(-9.0, -9.0), Vector2(tw + 44.0, 34.0)), Color(0.05, 0.04, 0.03, 0.55), true)
	root.draw_colored_polygon(PackedVector2Array([pos + Vector2(6, 0), pos + Vector2(12, 7), pos + Vector2(6, 14), pos + Vector2(0, 7)]), Color(0.90, 0.78, 0.42, 0.95))
	root.draw_string(font, pos + Vector2(20.0, 12.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(0.97, 0.92, 0.82, 0.92))
	if s.y < 0.0:
		pass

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
			if p.distance_to(_attack_center()) < BTN_R + 26.0:
				attack_queued = true
				_attack_down = true
				root.queue_redraw()
				return
			if p.distance_to(_block_center()) < BTN_R + 22.0:
				block_held = true
				_block_down = true
				_block_id = event.index
				root.queue_redraw()
				return
			if p.distance_to(_dodge_center()) < BTN_R + 22.0:
				dodge_queued = true
				_dodge_down = true
				root.queue_redraw()
				return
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
			if p.distance_to(_disguise_center()) < BTN_R + 22.0:
				disguise_queued = true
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
			if _attack_down:
				_attack_down = false
				root.queue_redraw()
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
		elif event.index == _block_id:
			block_held = false
			_block_down = false
			_block_id = -1
			root.queue_redraw()
		elif event.index == _look_id:
			look_acc += event.position - _look_last
			_look_last = event.position

func get_joy() -> Vector2:
	return joy

func is_sprinting() -> bool:
	return sprint_held

func is_blocking() -> bool:
	return block_held

func consume_dodge() -> bool:
	if dodge_queued:
		dodge_queued = false
		return true
	return false

func consume_attack() -> bool:
	if attack_queued:
		attack_queued = false
		return true
	return false

func consume_jump() -> bool:
	if jump_queued:
		jump_queued = false
		return true
	return false

func consume_look() -> Vector2:
	var d := look_acc
	look_acc = Vector2.ZERO
	return d

func _draw_stamina() -> void:
	# no bar over the dialogue: the subtitle panel sits across the bottom of the screen and the
	# bar was drawn on top of it
	if line_text != "" or cinematic:
		return
	var vp := _vp()
	var w := 220.0
	var pos := Vector2(vp.x * 0.5 - w * 0.5, vp.y - 78.0)
	if touch_ui:
		pos.y = vp.y - 120.0
	root.draw_rect(Rect2(pos, Vector2(w, 14)), Color(0.06, 0.05, 0.04, 0.6), true)
	var col := Color(0.85, 0.68, 0.34) if not exhausted else Color(0.75, 0.25, 0.2)
	root.draw_rect(Rect2(pos + Vector2(2, 2), Vector2((w - 4.0) * clampf(stamina, 0.0, 1.0), 10)), col, true)
	root.draw_rect(Rect2(pos, Vector2(w, 14)), Color(0.95, 0.88, 0.72, 0.6), false, 1.5)
	if font != null:
		root.draw_string(font, pos + Vector2(w + 11.0, 15.0), "طاقة", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1.0, 0.96, 0.86))

func _meter(pos: Vector2, value: float, col: Color, label: String) -> void:
	var w := 190.0
	var h := 16.0
	root.draw_rect(Rect2(pos, Vector2(w, h)), Color(0.06, 0.05, 0.04, 0.55), true)
	root.draw_rect(Rect2(pos + Vector2(2, 2), Vector2((w - 4.0) * clamp(value, 0.0, 1.0), h - 4.0)), col, true)
	root.draw_rect(Rect2(pos, Vector2(w, h)), Color(0.95, 0.88, 0.72, 0.5), false, 1.5)
	if font != null:
		root.draw_string(font, pos + Vector2(w + 12.0, h - 1.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.98, 0.93, 0.82))

func show_line(who: String, text: String) -> void:
	line_speaker = who
	line_text = text
	if hint != null:
		hint.visible = false
	root.queue_redraw()

func clear_line() -> void:
	line_speaker = ""
	line_text = ""
	if hint != null:
		hint.visible = true
	root.queue_redraw()

func _draw_line() -> void:
	var s := _vp()
	var w: float = min(s.x - 160.0, 980.0)
	var box := Rect2(Vector2((s.x - w) * 0.5, s.y - 168.0), Vector2(w, 116.0))
	root.draw_rect(box, Color(0.04, 0.03, 0.02, 0.72), true)
	root.draw_rect(box, Color(0.90, 0.80, 0.56, 0.45), false, 1.6)
	if font != null:
		root.draw_string(font, Vector2(box.position.x + 22.0, box.position.y + 34.0), line_speaker, HORIZONTAL_ALIGNMENT_RIGHT, w - 44.0, 24, Color(0.92, 0.80, 0.50))
		root.draw_multiline_string(font, Vector2(box.position.x + 22.0, box.position.y + 70.0), line_text, HORIZONTAL_ALIGNMENT_RIGHT, w - 44.0, 24, 2, Color(0.98, 0.95, 0.89))

func _draw_title_card() -> void:
	var s := _vp()
	var a: float = clampf(title_card, 0.0, 1.0)
	root.draw_rect(Rect2(Vector2.ZERO, s), Color(0.02, 0.02, 0.025, a), true)
	if font == null:
		return
	var cy: float = s.y * 0.42
	root.draw_string(font, Vector2(0, cy), "نعرم", HORIZONTAL_ALIGNMENT_CENTER, s.x, 104, Color(0.93, 0.80, 0.46, a))
	root.draw_string(font, Vector2(0, cy + 72.0), "الفصل الأول", HORIZONTAL_ALIGNMENT_CENTER, s.x, 42, Color(0.97, 0.93, 0.84, a))
	root.draw_line(Vector2(s.x * 0.5 - 140.0, cy + 96.0), Vector2(s.x * 0.5 + 140.0, cy + 96.0), Color(0.90, 0.80, 0.56, 0.75 * a), 2.0)

var fade := 0.0
var caption := ""
var cinematic := false
var stamina := 1.0
var exhausted := false

func _on_draw() -> void:
	_on_draw_main()
	if fade > 0.005:
		root.draw_rect(Rect2(Vector2.ZERO, _vp()), Color(0.02, 0.02, 0.025, clampf(fade, 0.0, 1.0)), true)
	if caption != "" and font != null:
		var s := _vp()
		root.draw_rect(Rect2(0, s.y * 0.80 - 44.0, s.x, 70.0), Color(0.03, 0.02, 0.02, 0.6), true)
		root.draw_string(font, Vector2(0, s.y * 0.80), caption, HORIZONTAL_ALIGNMENT_CENTER, s.x, 38, Color(0.96, 0.90, 0.72, 1.0))

func _on_draw_main() -> void:
	if cinematic:
		if hint != null:
			hint.visible = false
		if title != null:
			title.visible = false
		if line_text != "":
			_draw_line()
		return
	if title_card > 0.01:
		_draw_title_card()
	if title_card > 0.5:
		# a title card is the whole screen: no minimap, meters or labels over it
		if hint != null:
			hint.visible = false
		if title != null:
			title.visible = false
		return
	if hint != null:
		hint.visible = line_text == ""
	if title != null:
		title.visible = true
	_draw_minimap()
	_draw_stamina()
	_draw_objective()
	if line_text != "":
		_draw_line()
	if not touch_ui:
		return
	var jc := _joy_center()
	root.draw_circle(jc, JOY_R, Color(0.05, 0.04, 0.03, 0.35))
	root.draw_arc(jc, JOY_R, 0.0, TAU, 48, Color(0.95, 0.88, 0.72, 0.55), 2.5, true)
	var knob := jc + joy * JOY_R
	root.draw_circle(knob, 34.0, Color(0.95, 0.88, 0.72, 0.55))
	var jb := _jump_center()
	root.draw_circle(jb, BTN_R, Color(0.07, 0.06, 0.05, 0.72) if not _jump_down else Color(0.75, 0.55, 0.25, 0.85))
	root.draw_arc(jb, BTN_R, 0.0, TAU, 40, Color(0.95, 0.88, 0.72, 0.6), 2.5, true)
	var sb := _sprint_center()
	root.draw_circle(sb, BTN_R, Color(0.07, 0.06, 0.05, 0.72) if not _sprint_down else Color(0.75, 0.55, 0.25, 0.85))
	root.draw_arc(sb, BTN_R, 0.0, TAU, 40, Color(0.95, 0.88, 0.72, 0.6), 2.5, true)
	var ab := _attack_center()
	root.draw_circle(ab, BTN_R + 6.0, Color(0.07, 0.06, 0.05, 0.72) if not _attack_down else Color(0.72, 0.30, 0.16, 0.88))
	root.draw_arc(ab, BTN_R + 6.0, 0.0, TAU, 40, Color(0.95, 0.88, 0.72, 0.65), 3.0, true)
	var db := _disguise_center()
	root.draw_circle(db, BTN_R, Color(0.07, 0.06, 0.05, 0.72) if not disguised_ui else Color(0.35, 0.45, 0.30, 0.85))
	root.draw_arc(db, BTN_R, 0.0, TAU, 40, Color(0.95, 0.88, 0.72, 0.6), 2.5, true)
	var bb := _block_center()
	root.draw_circle(bb, BTN_R, Color(0.07, 0.06, 0.05, 0.72) if not _block_down else Color(0.30, 0.36, 0.52, 0.88))
	root.draw_arc(bb, BTN_R, 0.0, TAU, 40, Color(0.95, 0.88, 0.72, 0.6), 2.5, true)
	if block_flash > 0.0:
		root.draw_arc(bb, BTN_R + 8.0, 0.0, TAU, 40, Color(0.95, 0.90, 0.60, 0.55 + 0.4 * block_flash), 4.0, true)
	var gb := _dodge_center()
	root.draw_circle(gb, BTN_R, Color(0.07, 0.06, 0.05, 0.72) if not _dodge_down else Color(0.30, 0.42, 0.34, 0.88))
	root.draw_arc(gb, BTN_R, 0.0, TAU, 40, Color(0.95, 0.88, 0.72, 0.6), 2.5, true)
	if font != null:
		root.draw_string(font, jb + Vector2(-9, 12), "⤒", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.98, 0.93, 0.82))
		root.draw_string(font, sb + Vector2(-13, 11), "»", HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color(0.98, 0.93, 0.82))
		root.draw_string(font, db + Vector2(-11, 13), "ز", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color(0.98, 0.93, 0.82))
		root.draw_string(font, ab + Vector2(-12, 14), "ض", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(0.98, 0.93, 0.82))
		root.draw_string(font, bb + Vector2(-11, 13), "د", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.98, 0.93, 0.82))
		root.draw_string(font, gb + Vector2(-11, 13), "ت", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.98, 0.93, 0.82))
