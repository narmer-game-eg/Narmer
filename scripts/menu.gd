extends CanvasLayer

# The title screen. Nothing in the game starts until the player presses ابدأ:
# the opening scene waits on this node's `started` signal, and the player stays frozen.

signal started

const GOLD := Color(0.85, 0.68, 0.34)
const GOLD_DIM := Color(0.62, 0.49, 0.24)
const CREAM := Color(0.96, 0.92, 0.82)
const GREEN := Color(0.07, 0.13, 0.10)
const CFG_PATH := "user://settings.cfg"

var world: Node3D
var font: Font
var panel: Control
var settings: Control
var started_flag := false

var vol_slider: HSlider
var full_check: CheckButton
var qual_opt: OptionButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# RES=1560x720 lets a harness run at the phone's aspect ratio instead of the 16:9 the
	# game was tuned on; without it nothing changes
	var rs := OS.get_environment("RES")
	if rs.contains("x"):
		var rp := rs.split("x")
		get_window().size = Vector2i(int(rp[0]), int(rp[1]))
		await get_tree().process_frame
	layer = 50
	world = get_parent()
	# the combat harness drives the player itself, so the title screen stays out of the frame
	if OS.get_environment("COMBATTEST") != "" or OS.get_environment("BLADETEST") != "" or OS.get_environment("YARDSTILL") != "" or OS.get_environment("DEFENCETEST") != "" or OS.get_environment("FACETEST") != "":
		visible = false
		return
	font = load("res://assets/Amiri-Regular.ttf")
	_build()
	_load_settings()
	_start_music()
	if world.player != null:
		world.player.scripted = true
		world.player.s_dir = Vector2.ZERO
	if world.hud != null:
		world.hud.visible = false

func _box(bg: Color, border: Color, w: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(w)
	s.set_corner_radius_all(3)
	s.content_margin_left = 26
	s.content_margin_right = 26
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	return s

func _label(text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.text_direction = Control.TEXT_DIRECTION_RTL
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _draw_emblem(c: Control) -> void:
	var h: float = c.size.y
	var cx: float = c.size.x * 0.5
	var s: float = h / 62.0
	var pts := PackedVector2Array([
		Vector2(cx - 14 * s, h - 8 * s), Vector2(cx - 16 * s, h - 16 * s),
		Vector2(cx - 19 * s, h - 22 * s), Vector2(cx - 21 * s, h - 28 * s),
		Vector2(cx - 20 * s, h - 34 * s), Vector2(cx - 16 * s, h - 40 * s),
		Vector2(cx - 12 * s, h - 46 * s), Vector2(cx - 9 * s, h - 51 * s),
		Vector2(cx - 6 * s, h - 55 * s), Vector2(cx - 4 * s, h - 58 * s),
		Vector2(cx + 4 * s, h - 58 * s), Vector2(cx + 6 * s, h - 55 * s),
		Vector2(cx + 9 * s, h - 51 * s), Vector2(cx + 12 * s, h - 46 * s),
		Vector2(cx + 16 * s, h - 40 * s), Vector2(cx + 20 * s, h - 34 * s),
		Vector2(cx + 21 * s, h - 28 * s), Vector2(cx + 19 * s, h - 22 * s),
		Vector2(cx + 16 * s, h - 16 * s), Vector2(cx + 14 * s, h - 8 * s),
	])
	c.draw_polyline(pts, GOLD, 2.6, true)
	c.draw_line(Vector2(cx - 15 * s, h - 8 * s), Vector2(cx + 15 * s, h - 8 * s), GOLD, 2.6, true)
	c.draw_line(Vector2(cx - 20 * s, h - 15 * s), Vector2(cx + 20 * s, h - 15 * s), GOLD_DIM, 1.6, true)

func _button(text: String, size: int = 26) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_color_override("font_hover_color", Color(1, 0.96, 0.86))
	b.add_theme_color_override("font_pressed_color", GOLD)
	b.text_direction = Control.TEXT_DIRECTION_RTL
	b.add_theme_stylebox_override("normal", _box(Color(0.10, 0.17, 0.13, 0.95), GOLD_DIM))
	b.add_theme_stylebox_override("hover", _box(Color(0.14, 0.22, 0.17, 0.98), GOLD))
	b.add_theme_stylebox_override("pressed", _box(Color(0.08, 0.12, 0.10, 1.0), GOLD))
	b.add_theme_stylebox_override("focus", _box(Color(0.12, 0.19, 0.15, 0.96), GOLD))
	b.custom_minimum_size = Vector2(360, 0)
	return b

func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.09, 0.07, 0.97)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	panel = Control.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)

	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_CENTER)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	col.custom_minimum_size = Vector2(380, 0)
	col.anchor_left = 0.5
	col.anchor_right = 0.5
	col.anchor_top = 0.5
	col.anchor_bottom = 0.5
	col.grow_horizontal = Control.GROW_DIRECTION_BOTH
	col.grow_vertical = Control.GROW_DIRECTION_BOTH
	col.offset_left = -190
	col.offset_right = 190
	panel.add_child(col)

	# a small drawn Hedjet, since the Arabic font has no hieroglyphs to lean on
	var emblem := Control.new()
	emblem.custom_minimum_size = Vector2(72, 62)
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emblem.draw.connect(_draw_emblem.bind(emblem))
	col.add_child(emblem)

	var t := _label("نعرم", 74, GOLD)
	col.add_child(t)
	var sub := _label("الفصل الأول — توحيد القطرين", 24, CREAM)
	col.add_child(sub)

	var rule := ColorRect.new()
	rule.color = GOLD_DIM
	rule.custom_minimum_size = Vector2(300, 2)
	col.add_child(rule)

	var b_start := _button("ابدأ الرحلة", 30)
	b_start.pressed.connect(_on_start)
	col.add_child(b_start)
	var b_set := _button("الإعدادات")
	b_set.pressed.connect(_on_settings)
	col.add_child(b_set)
	var b_quit := _button("خروج")
	b_quit.pressed.connect(_on_quit)
	col.add_child(b_quit)

	var foot := _label("النسخة ١٫٠  •  قصة الملك نعرم", 18, Color(0.62, 0.60, 0.52))
	foot.anchor_left = 0.0
	foot.anchor_right = 1.0
	foot.anchor_top = 1.0
	foot.anchor_bottom = 1.0
	foot.offset_top = -52
	foot.offset_bottom = -20
	panel.add_child(foot)

	_build_settings()

func _build_settings() -> void:
	settings = Control.new()
	settings.set_anchors_preset(Control.PRESET_FULL_RECT)
	settings.visible = false
	add_child(settings)
	var sbg := ColorRect.new()
	sbg.color = Color(0.05, 0.09, 0.07, 0.99)
	sbg.set_anchors_preset(Control.PRESET_FULL_RECT)
	settings.add_child(sbg)

	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_CENTER)
	col.add_theme_constant_override("separation", 20)
	col.anchor_left = 0.5
	col.anchor_right = 0.5
	col.anchor_top = 0.5
	col.anchor_bottom = 0.5
	col.grow_horizontal = Control.GROW_DIRECTION_BOTH
	col.grow_vertical = Control.GROW_DIRECTION_BOTH
	col.offset_left = -220
	col.offset_right = 220
	settings.add_child(col)

	col.add_child(_label("الإعدادات", 40, GOLD))

	col.add_child(_label("الصوت", 22, CREAM))
	vol_slider = HSlider.new()
	vol_slider.min_value = 0
	vol_slider.max_value = 100
	vol_slider.step = 5
	vol_slider.value = 80
	vol_slider.custom_minimum_size = Vector2(380, 0)
	vol_slider.value_changed.connect(_on_volume)
	col.add_child(vol_slider)

	col.add_child(_label("جودة الرسم", 22, CREAM))
	qual_opt = OptionButton.new()
	qual_opt.add_theme_font_override("font", font)
	qual_opt.add_theme_font_size_override("font_size", 22)
	qual_opt.add_theme_color_override("font_color", CREAM)
	qual_opt.text_direction = Control.TEXT_DIRECTION_RTL
	qual_opt.custom_minimum_size = Vector2(380, 0)
	qual_opt.add_item("منخفضة — أسرع على الهاتف", 0)
	qual_opt.add_item("متوسطة — توازن بين السرعة والشكل", 1)
	qual_opt.add_item("عالية — أفضل شكل", 2)
	qual_opt.item_selected.connect(_on_quality)
	col.add_child(qual_opt)

	full_check = CheckButton.new()
	full_check.text = "ملء الشاشة"
	full_check.add_theme_font_override("font", font)
	full_check.add_theme_font_size_override("font_size", 22)
	full_check.add_theme_color_override("font_color", CREAM)
	full_check.text_direction = Control.TEXT_DIRECTION_RTL
	full_check.toggled.connect(_on_fullscreen)
	col.add_child(full_check)

	var back := _button("رجوع")
	back.pressed.connect(_on_back)
	col.add_child(back)

var music: AudioStreamPlayer
func _start_music() -> void:
	if OS.get_environment("STORYTEST") != "" or OS.get_environment("CAPTURE") != "":
		return
	var st := load("res://assets/audio/menu_music.wav") as AudioStreamWAV
	if st == null:
		return
	# the file is a seamless 32 s loop: let the stream itself loop, no gap, no restart click
	st.loop_mode = AudioStreamWAV.LOOP_FORWARD
	st.loop_begin = 0
	st.loop_end = st.data.size() / 2
	music = AudioStreamPlayer.new()
	music.stream = st
	music.volume_db = -9.0
	add_child(music)
	music.play()

func _on_start() -> void:
	if music != null:
		var m := music
		music = null
		remove_child(m)
		world.add_child(m)
		var tw := m.create_tween()
		tw.tween_property(m, "volume_db", -60.0, 2.5)
		tw.tween_callback(m.queue_free)
	started_flag = true
	panel.visible = false
	if world.hud != null:
		world.hud.visible = true
	if world.player != null:
		world.player.scripted = false
	started.emit()
	visible = false
	queue_free()

func _on_settings() -> void:
	panel.visible = false
	settings.visible = true

func _on_back() -> void:
	settings.visible = false
	panel.visible = true
	_save_settings()

func _on_quit() -> void:
	get_tree().quit()

func _on_volume(v: float) -> void:
	var idx := AudioServer.get_bus_index("Master")
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(max(v, 0.001)))
		AudioServer.set_bus_mute(idx, v <= 0.0)
	_save_settings()

func _on_quality(i: int) -> void:
	var q = load("res://scripts/quality.gd")
	if q != null and world != null:
		q.apply(world, i)
	_save_settings()

func _on_fullscreen(on: bool) -> void:
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(mode)
	_save_settings()

func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "volume", vol_slider.value)
	cfg.set_value("video", "quality", qual_opt.selected)
	cfg.set_value("video", "fullscreen", full_check.button_pressed)
	cfg.save(CFG_PATH)

func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CFG_PATH) != OK:
		qual_opt.selected = 1
		_on_quality(1)
		_on_volume(80.0)
		return
	vol_slider.value = cfg.get_value("audio", "volume", 80.0)
	qual_opt.selected = cfg.get_value("video", "quality", 1)
	full_check.button_pressed = cfg.get_value("video", "fullscreen", false)
	_on_volume(vol_slider.value)
	_on_quality(qual_opt.selected)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		if settings.visible:
			_on_back()
			get_viewport().set_input_as_handled()
