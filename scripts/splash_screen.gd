extends Control

const GAME_SCENE := "res://scenes/main.tscn"
const FADE_IN := 1.15
const HOLD := 0.65
const FADE_OUT := 0.8

var mark: Control
var title_label: Label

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
	title_label.add_theme_font_size_override("font_size",  thirty_two())
	title_label.add_theme_color_override("font_color", Color.WHITE)
	title_label.add_theme_constant_override("outline_size", 0)
	stack.add_child(title_label)

	mark.modulate.a = 0.0
	title_label.modulate.a = 0.0
	var fade_in := create_tween().set_parallel(true)
	fade_in.tween_property(mark, "modulate:a", 1.0, FADE_IN)
	fade_in.tween_property(title_label, "modulate:a", 1.0, FADE_IN)
	await fade_in.finished
	await get_tree().create_timer(HOLD).timeout
	var fade_out := create_tween().set_parallel(true)
	fade_out.tween_property(mark, "modulate:a", 0.0, FADE_OUT)
	fade_out.tween_property(title_label, "modulate:a", 0.0, FADE_OUT)
	await fade_out.finished
	get_tree().change_scene_to_file(GAME_SCENE)

func thirty_two() -> int:
	return 32

func _draw_stickman() -> void:
	var c := Color.WHITE
	var w := 5.0
	draw_circle(Vector2(31, 12), 9.0, c)
	draw_line(Vector2(31, 23), Vector2(31, 49), c, w, true)
	draw_line(Vector2(31, 29), Vector2(15, 42), c, w, true)
	draw_line(Vector2(31, 29), Vector2(47, 42), c, w, true)
	draw_line(Vector2(31, 49), Vector2(17, 69), c, w, true)
	draw_line(Vector2(31, 49), Vector2(45, 69), c, w, true)
