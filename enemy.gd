extends CharacterBody2D

# Finite state machine: the enemy is always in exactly one of these states.
enum State { PATROL, CHASE, ATTACK }

const PATROL_SPEED = 60.0
const CHASE_SPEED = 150.0
const LUNGE_SPEED = 380.0
const PATROL_RANGE = 80.0      # how far it wanders from its spawn point
const LEASH = 120.0            # it never goes farther than this from spawn
const ATTACK_DISTANCE = 90.0   # close enough to start an attack
const WINDUP_TIME = 0.45       # frozen warning before the lunge (keeps it fair)
const LUNGE_TIME = 0.3
const COOLDOWN_TIME = 1.0      # pause before it can attack again

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var state = State.PATROL
var target = null              # the player, set by the detection area
var start_x = 0.0
var direction = 1
var attack_direction = 1
var state_time = 0.0           # seconds spent in the current state
var cooldown = 0.0

@onready var sprite = $Sprite2D
@onready var detection = $DetectionArea
@onready var hitbox = $Hitbox

func _ready():
	start_x = global_position.x
	detection.body_entered.connect(_on_detected)
	detection.body_exited.connect(_on_lost)
	hitbox.body_entered.connect(_on_hitbox_body_entered)

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta
	state_time += delta
	cooldown = max(0.0, cooldown - delta)

	# Run the code for whichever state we are in.
	match state:
		State.PATROL:
			_do_patrol()
		State.CHASE:
			_do_chase()
		State.ATTACK:
			_do_attack()

	move_and_slide()

	# Keep the enemy near its spawn so it never walks off a ledge into a gap.
	global_position.x = clamp(global_position.x, start_x - LEASH, start_x + LEASH)

	if global_position.y > 700:
		queue_free()

func _do_patrol():
	velocity.x = direction * PATROL_SPEED
	if global_position.x > start_x + PATROL_RANGE:
		direction = -1
	elif global_position.x < start_x - PATROL_RANGE:
		direction = 1
	if is_on_wall():
		direction = -direction
	sprite.flip_h = direction < 0

func _do_chase():
	if not is_instance_valid(target):
		_change_state(State.PATROL)
		return
	var dx = target.global_position.x - global_position.x
	direction = 1 if dx > 0 else -1
	velocity.x = direction * CHASE_SPEED
	sprite.flip_h = direction < 0
	if abs(dx) < ATTACK_DISTANCE and cooldown == 0.0:
		_change_state(State.ATTACK)

func _do_attack():
	if state_time < WINDUP_TIME:
		# Wind-up: stop and flash red so the player sees the attack coming.
		velocity.x = 0
		sprite.modulate = Color(1, 0.3, 0.3)
	elif state_time < WINDUP_TIME + LUNGE_TIME:
		velocity.x = attack_direction * LUNGE_SPEED
	else:
		cooldown = COOLDOWN_TIME
		_change_state(State.CHASE if is_instance_valid(target) else State.PATROL)

func _change_state(new_state):
	state = new_state
	state_time = 0.0
	sprite.modulate = Color(1, 1, 1)
	if new_state == State.ATTACK:
		attack_direction = direction
	print("Enemy state -> ", State.keys()[new_state])

# --- Detection: did the player enter or leave the detection circle? ---
func _on_detected(body):
	if body is CharacterBody2D:
		target = body
		if state == State.PATROL:
			_change_state(State.CHASE)

func _on_lost(body):
	if body == target:
		target = null

# --- Contact: stomp from above defeats the enemy, anything else kills the player ---
func _on_hitbox_body_entered(body):
	if not (body is CharacterBody2D):
		return
	if body.velocity.y > 0 and body.global_position.y < global_position.y - 6:
		body.velocity.y = -300.0   # bounce the player
		body.shake(8.0, 0.25)      # juice: screen shake
		_defeat()
	else:
		Game.player_died()

func _defeat():
	Game.stomps += 1
	Game.play_sfx("goal")
	Game.hit_stop(0.08)            # juice: brief freeze on impact
	set_physics_process(false)
	hitbox.set_deferred("monitoring", false)
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.4, 0.0), 0.15)
	tween.tween_callback(queue_free)
