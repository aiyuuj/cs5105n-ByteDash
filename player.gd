extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -450.0
const FALL_LIMIT = 700.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var was_in_air = false

@onready var sprite = $Sprite2D
@onready var anim = $AnimationPlayer
@onready var dust = $Dust
@onready var base_scale = sprite.scale

func _ready():
	anim.play("run")

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta
		was_in_air = true
	elif was_in_air:
		was_in_air = false
		anim.play("run")
		_land_effects()

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		anim.play("jump")

	velocity.x = SPEED
	move_and_slide()

	if global_position.y > FALL_LIMIT:
		get_tree().call_deferred("reload_current_scene")

func _land_effects():
	dust.restart()
	dust.emitting = true
	var tween = create_tween()
	tween.tween_property(sprite, "scale", base_scale * Vector2(1.25, 0.75), 0.06)
	tween.tween_property(sprite, "scale", base_scale, 0.12)
