extends Node2D

signal scored

@export var speed := 100.0
@export_enum("Normal", "Moving") var type

const MAX_Y = 435.0
const MIN_Y = 205.0

var direction := 1.0

func _on_score_zone_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		scored.emit()

func _process(delta: float) -> void:
	if type == 1:
		position.y += direction * speed * delta
		if position.y > MAX_Y:
			direction = -direction
			position.y = MAX_Y - (position.y - MAX_Y)
		elif position.y < MIN_Y:
			direction = -direction
			position.y = MIN_Y - (position.y - MIN_Y)
