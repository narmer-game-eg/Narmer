extends CanvasLayer
# Startup breadcrumbs. Every stage is appended to user://boot.log and flushed at once, so if
# the app dies the file says how far it got. The next launch shows the previous run's log on
# screen when that run never reached "RUNNING_OK", so a crash leaves a readable clue.

const LOG := "user://boot.log"
const PREV := "user://boot_prev.log"
var f: FileAccess
var label: Label
var t0 := 0
var shown_prev := ""
var prev_failed := false

func _ready() -> void:
	# the build log is a boot diagnostic, and it was printing across the top of every capture.
	# any harness sets NOBOOTLOG, and the older test flags still suppress it as before.
	if OS.get_environment("NOBOOTLOG") != "" or OS.get_environment("STORYTEST") != "" or OS.get_environment("CAPTURE") != "" or OS.get_environment("CH2TEST") != "" or OS.get_environment("CH2SHOT") != "" or OS.get_environment("CH5TEST") != "" or OS.get_environment("CH5SHOT") != "":
		return
	layer = 200
	t0 = Time.get_ticks_msec()
	var prev_text := ""
	if FileAccess.file_exists(LOG):
		prev_text = FileAccess.get_file_as_string(LOG)
		DirAccess.copy_absolute(LOG, PREV)
	f = FileAccess.open(LOG, FileAccess.WRITE)
	var mem := OS.get_memory_info()
	mark("START %s | %s | android=%s | ram_total_mb=%d | gpu=%s | driver=%s" % [
		Engine.get_version_info()["string"], OS.get_model_name(), str(OS.has_feature("android")),
		int(mem.get("physical", 0)) / 1048576, RenderingServer.get_video_adapter_name(),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method"))])
	if prev_text != "" and not (prev_text.contains("RUNNING_OK") or prev_text.contains("CLEAN_EXIT")) and prev_text.contains("START"):
		prev_failed = true
		_show_prev(prev_text)
	_ok_later()

func mark(stage: String) -> void:
	if f == null:
		return
	var mb := int(OS.get_static_memory_usage() / 1048576)
	var tex := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576)
	f.store_line("%6dms mem=%dMB tex=%dMB  %s" % [Time.get_ticks_msec() - t0, mb, tex, stage])
	f.flush()

func _ok_later() -> void:
	await get_tree().create_timer(8.0).timeout
	mark("RUNNING_OK")

func _show_prev(text: String) -> void:
	var lines := text.strip_edges().split("\n")
	var tail := lines.slice(max(0, lines.size() - 14))
	label = Label.new()
	label.text = "التشغيل السابق توقف قبل أن يكتمل.\nصوّر هذه الشاشة وأرسلها.\n\n" + "\n".join(tail)
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color(1, 0.92, 0.7))
	label.position = Vector2(14, 10)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.82)
	bg.size = Vector2(1280, 330)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	add_child(label)
	await get_tree().create_timer(30.0).timeout
	bg.queue_free()
	label.queue_free()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		mark("CLEAN_EXIT")
