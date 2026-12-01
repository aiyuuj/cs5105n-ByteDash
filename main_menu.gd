extends Control

@onready var start_button = $CenterContainer/VBoxContainer/StartButton
@onready var text_check = $CenterContainer/VBoxContainer/LargeTextCheck
@onready var quit_button = $CenterContainer/VBoxContainer/QuitButton

func _ready():
	text_check.button_pressed = Game.large_text
	start_button.pressed.connect(_on_start)
	text_check.toggled.connect(_on_large_text_toggled)
	quit_button.pressed.connect(func(): get_tree().quit())
	_apply_text_size()
	start_button.grab_focus()

func _on_start():
	Game.deaths = 0
	get_tree().change_scene_to_file("res://level_1.tscn")

func _on_large_text_toggled(on):
	Game.large_text = on
	_apply_text_size()

func _apply_text_size():
	var size = 40 if Game.large_text else 24
	for c in [start_button, text_check, quit_button]:
		c.add_theme_font_size_override("font_size", size)
