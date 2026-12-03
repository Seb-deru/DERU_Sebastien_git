class_name Yokai
extends Area2D

@export var speed: float = 60.

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

const DIRECTION : Vector2 = Vector2.DOWN
const SCALE_RATIO: float = 1.0025
const SCALE_MAX: float = 1.

func _process(delta: float) -> void:
	global_position += DIRECTION * speed * delta
	
	scale_child(sprite_2d)
	scale_child(collision_shape_2d)

func scale_child(child: Node2D) -> void:
	child.scale *= SCALE_RATIO
	child.scale = child.scale.limit_length(SCALE_MAX)
