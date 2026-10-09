extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -450.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var was_in_air = false

@onready var sprite = $Sprite2D

func _ready():
	print("player script running")

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta
		was_in_air = true
	elif was_in_air:
		was_in_air = false
		_land_squash()

	if Input.is_action_just_pressed("jump"):
		print("jump pressed, on floor: ", is_on_floor())
		if is_on_floor():
			velocity.y = JUMP_VELOCITY

	velocity.x = SPEED
	move_and_slide()

func _land_squash():
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.25, 0.75), 0.06)
	tween.tween_property(sprite, "scale", Vector2(1, 1), 0.12)
