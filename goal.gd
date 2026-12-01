extends Area2D

@export_file("*.tscn") var next_scene: String

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body is CharacterBody2D and next_scene != "":
		Game.play_sfx("goal")
		get_tree().call_deferred("change_scene_to_file", next_scene)
