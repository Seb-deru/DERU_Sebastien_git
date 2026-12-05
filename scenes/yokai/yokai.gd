class_name Yokai
extends Area2D

@export var speed: float = 60.

const DIRECTION : Vector2 = Vector2.DOWN

func _process(delta: float) -> void:
	global_position += DIRECTION * speed * delta
