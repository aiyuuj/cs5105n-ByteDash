extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -450.0
const FALL_LIMIT = 700.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var was_in_air = false
var air_time = 0.0

@onready var sprite = $Sprite2D
@onready var anim = $AnimationPlayer
@onready var dust = $Dust
@onready var camera = $Camera2D
@onready var camera_base_offset = camera.offset
@onready var base_scale = sprite.scale

func _ready():
	anim.play("run")

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta
		was_in_air = true
		air_time += delta
	elif was_in_air:
		was_in_air = false
		anim.play("run")
		if air_time > 0.3:
			Game.play_sfx("land")
			shake(3.0, 0.12)
		air_time = 0.0
		_land_effects()

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		anim.play("jump")
		Game.play_sfx("jump")

	velocity.x = SPEED
	move_and_slide()

	if global_position.y > FALL_LIMIT:
		Game.player_died()

func _land_effects():
	dust.restart()
	dust.emitting = true
	var tween = create_tween()
	tween.tween_property(sprite, "scale", base_scale * Vector2(1.25, 0.75), 0.06)
	tween.tween_property(sprite, "scale", base_scale, 0.12)

# Juice: rattle the camera by random amounts, then settle back.
func shake(strength = 6.0, duration = 0.2):
	var tween = create_tween()
	var steps = 6
	for i in steps:
		var kick = Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		tween.tween_property(camera, "offset", camera_base_offset + kick, duration / steps)
	tween.tween_property(camera, "offset", camera_base_offset, 0.03)
