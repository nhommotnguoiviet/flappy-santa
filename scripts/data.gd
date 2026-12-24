extends Node

const SAVE_PATH := "user://save.cfg"

var high_score := 0

func _ready() -> void:
	load_game()

func _exit_tree() -> void:
	save_game()

func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "high_score", high_score)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Could not save game: " + error_string(error))

func load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	high_score = config.get_value("progress", "high_score", 0)
