class_name Yokai
extends Node2D

@export var speed: float = 25.

@onready var sprite_2d: Sprite2D = $Sprite2D

const DIRECTION : Vector2 = Vector2.DOWN
const SCALE_RATIO: float = 1.0025
const SCALE_MAX: float = 1.

func _process(delta: float) -> void:
	global_position += DIRECTION * speed * delta
	
	sprite_2d.scale *= SCALE_RATIO
	sprite_2d.scale = sprite_2d.scale.limit_length(SCALE_MAX)
