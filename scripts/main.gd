extends Node

const icicles_scene = preload("res://scenes/icicles.tscn")
const moving_icicles_scene = preload("res://scenes/moving_icicles.tscn")

const SPACING = 450.0
const SPAWN_AHEAD = 1500.0
const GAP_Y_MIN = 205.0
const GAP_Y_MAX = 435.0

var next_icicle_x = 900.0
var icicle_list = []

var score = 0
var game_over = false
var can_restart = false

@onready var player = $Player
@onready var borders = $Borders
@onready var score_label = $UI/ScoreLabel
@onready var message_label = $UI/MessageLabel
@onready var snowflake: GPUParticles2D = $Snowflake

func _ready() -> void:
	score_label.text = "HS: " + str(Data.high_score)
	player.died.connect(_on_player_died)
	snowflake.emitting = true

func _process(_delta: float) -> void:
	borders.position.x = player.position.x
	snowflake.position.x = player.position.x
	
	if player.started and not game_over:
		message_label.hide()
	
	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING
	
	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()
	
	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()
	
	if player.started:
		score_label.text = str(score)

func spawn_icicles(x: float) -> void:
	var icicles = _get_random_icicle_scene().instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(_on_scored)
	add_child(icicles)
	icicle_list.append(icicles)

func _get_random_icicle_scene() -> PackedScene:
	var roll = randf()
	if roll < 0.25:
		return moving_icicles_scene
	else:
		return icicles_scene

func _on_scored() -> void:
	score += 1
	score_label.text = str(score)
	if score > Data.high_score:
		Data.high_score = score

func _on_player_died() -> void:
	game_over = true
	Data.save_game()
	message_label.text = "oh dear, you've lost all your presents :(\npress space to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	can_restart = true
