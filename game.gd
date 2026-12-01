extends Node

var deaths = 0
var large_text = false
var dead_lock = false

@onready var sfx = {
	"jump": $Jump,
	"land": $Land,
	"hit": $Hit,
	"goal": $Goal,
}

func _ready():
	$Music.finished.connect($Music.play)
	$Music.play()

func play_sfx(sfx_name):
	sfx[sfx_name].play()

func player_died():
	if dead_lock:
		return
	dead_lock = true
	deaths += 1
	play_sfx("hit")
	get_tree().call_deferred("reload_current_scene")
	await get_tree().create_timer(0.2).timeout
	dead_lock = false
