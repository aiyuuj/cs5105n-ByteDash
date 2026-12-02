extends Control

@onready var title = $CenterContainer/VBoxContainer/Title
@onready var start_button = $CenterContainer/VBoxContainer/StartButton
@onready var continue_button = $CenterContainer/VBoxContainer/ContinueButton
@onready var text_check = $CenterContainer/VBoxContainer/LargeTextCheck
@onready var quit_button = $CenterContainer/VBoxContainer/QuitButton

func _ready():
	text_check.button_pressed = Game.large_text
	continue_button.disabled = not Game.has_save()
	start_button.pressed.connect(_on_start)
	continue_button.pressed.connect(_on_continue)
	text_check.toggled.connect(_on_large_text_toggled)
	quit_button.pressed.connect(func(): get_tree().quit())
	if OS.has_feature("web"):
		quit_button.hide()
	title.add_theme_font_size_override("font_size", 64)
	_apply_text_size()
	start_button.grab_focus()
	_pulse_title()

func _on_start():
	Game.new_game()
	get_tree().change_scene_to_file("res://level_1.tscn")

func _on_continue():
	Game.load_game()
	get_tree().change_scene_to_file(Game.saved_level)

func _on_large_text_toggled(on):
	Game.large_text = on
	_apply_text_size()

func _apply_text_size():
	var font_size = 40 if Game.large_text else 24
	for c in [start_button, continue_button, text_check, quit_button]:
		c.add_theme_font_size_override("font_size", font_size)

# Juice: the title slowly swells and shrinks in a loop.
func _pulse_title():
	await get_tree().process_frame
	title.pivot_offset = title.size / 2
	var tween = create_tween().set_loops()
	tween.tween_property(title, "scale", Vector2(1.08, 1.08), 0.8)
	tween.tween_property(title, "scale", Vector2(1, 1), 0.8)
