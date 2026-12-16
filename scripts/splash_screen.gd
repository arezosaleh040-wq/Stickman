extends Control

const GAME_SCENE := "res://scenes/main.tscn"
const FADE_IN := 1.15
const HOLD := 0.35
const FADE_OUT := 0.45

var mark: Control
var title_label: Label
var status_label: Label
var load_started := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("#080b12")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 16)
	center.add_child(stack)

	mark = Control.new()
	mark.custom_minimum_size = Vector2(62, 76)
	mark.draw.connect(_draw_stickman)
	stack.add_child(mark)

	title_label = Label.new()
	title_label.text = "STICKMAN"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 32)
	title_label.add_theme_color_override("font_color", Color.WHITE)
	stack.add_child(title_label)

	status_label = Label.new()
	status_label.text = "PREPARING GAME..."
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 16)
	status_label.add_theme_color_override("font_color", Color("#9fc9e8"))
	stack.add_child(status_label)

	mark.modulate.a = 0.0
	title_label.modulate.a = 0.0
	var fade_in := create_tween().set_parallel(true)
	fade_in.tween_property(mark, "modulate:a", 1.0, FADE_IN)
	fade_in.tween_property(title_label, "modulate:a", 1.0, FADE_IN)
	await fade_in.finished
	await get_tree().create_timer(HOLD).timeout
	_load_game_scene()

func _load_game_scene() -> void:
	if load_started:
		return
	load_started = true
	status_label.text = "LOADING MAIN MENU..."
	var request_error := ResourceLoader.load_threaded_request(GAME_SCENE, "PackedScene")
	if request_error != OK:
		_show_load_error("Could not start loading the main scene. Error: %s" % error_string(request_error))
		return

	var progress: Array = []
	var load_status := ResourceLoader.THREAD_LOAD_IN_PROGRESS
	while load_status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
		load_status = ResourceLoader.load_threaded_get_status(GAME_SCENE, progress)
		if not progress.is_empty():
			status_label.text = "LOADING MAIN MENU... %d%%" % int(float(progress[0]) * 100.0)

	if load_status != ResourceLoader.THREAD_LOAD_LOADED:
		_show_load_error("The main scene could not be loaded. Check the Godot error log.")
		return

	var packed_scene := ResourceLoader.load_threaded_get(GAME_SCENE) as PackedScene
	if packed_scene == null:
		_show_load_error("The main scene resource is empty or invalid.")
		return

	status_label.text = "STARTING..."
	await get_tree().process_frame
	var fade_out := create_tween().set_parallel(true)
	fade_out.tween_property(mark, "modulate:a", 0.0, FADE_OUT)
	fade_out.tween_property(title_label, "modulate:a", 0.0, FADE_OUT)
	fade_out.tween_property(status_label, "modulate:a", 0.0, FADE_OUT)
	await fade_out.finished
	var change_error := get_tree().change_scene_to_packed(packed_scene)
	if change_error != OK:
		_show_load_error("Could not open the main scene. Error: %s" % error_string(change_error))

func _show_load_error(message: String) -> void:
	status_label.text = "STARTUP ERROR\n" + message
	status_label.add_theme_color_override("font_color", Color("#ff8b8b"))
	load_started = false

func _draw_stickman() -> void:
	var c := Color.WHITE
	var w := 5.0
	draw_circle(Vector2(31, 12), 9.0, c)
	draw_line(Vector2(31, 23), Vector2(31, 49), c, w, true)
	draw_line(Vector2(31, 29), Vector2(15, 42), c, w, true)
	draw_line(Vector2(31, 29), Vector2(47, 42), c, w, true)
	draw_line(Vector2(31, 49), Vector2(17, 69), c, w, true)
	draw_line(Vector2(31, 49), Vector2(45, 69), c, w, true)
