extends Node

const SAVE_PATH = "user://savegame.json"

var deaths = 0
var stomps = 0
var large_text = false
var saved_level = ""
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
	load_game()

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

# Juice: freeze the game for a split second so impacts feel heavier.
func hit_stop(duration = 0.07):
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

# --- Save / load: a JSON file in the user:// folder ---
func has_save():
	return FileAccess.file_exists(SAVE_PATH)

func save_game():
	var data = {
		"level": saved_level,
		"deaths": deaths,
		"stomps": stomps,
	}
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))

func load_game():
	if not has_save():
		return
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return
	saved_level = data.get("level", "res://level_1.tscn")
	deaths = int(data.get("deaths", 0))
	stomps = int(data.get("stomps", 0))

func new_game():
	deaths = 0
	stomps = 0
	saved_level = "res://level_1.tscn"
	save_game()
