extends CanvasLayer

var time = 0.0
@onready var label = $InfoLabel

func _ready():
	var size = 40 if Game.large_text else 22
	label.add_theme_font_size_override("font_size", size)

func _process(delta):
	time += delta
	label.text = "Time: %.1f   Deaths: %d\nR: restart   Esc: menu" % [time, Game.deaths]
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
	if Input.is_action_just_pressed("back_to_menu"):
		get_tree().change_scene_to_file("res://main_menu.tscn")
