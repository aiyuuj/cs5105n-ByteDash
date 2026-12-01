extends CanvasLayer

var time = 0.0
var last_stomps = 0
@onready var label = $InfoLabel

func _ready():
	# Remember which level we're in so "Continue" can come back here.
	Game.saved_level = get_parent().scene_file_path
	Game.save_game()
	last_stomps = Game.stomps
	var font_size = 40 if Game.large_text else 22
	label.add_theme_font_size_override("font_size", font_size)

func _process(delta):
	time += delta
	label.text = "Time: %.1f   Deaths: %d   Stomps: %d\nR: restart   Esc: menu" % [time, Game.deaths, Game.stomps]
	if Game.stomps != last_stomps:
		last_stomps = Game.stomps
		_pop()
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
	if Input.is_action_just_pressed("back_to_menu"):
		get_tree().change_scene_to_file("res://main_menu.tscn")

# Tweened UI feedback: the HUD swells briefly when you stomp an enemy.
func _pop():
	var tween = create_tween()
	tween.tween_property(label, "scale", Vector2(1.25, 1.25), 0.08)
	tween.tween_property(label, "scale", Vector2(1, 1), 0.15)
