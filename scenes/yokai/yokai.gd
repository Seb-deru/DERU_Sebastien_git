class_name Yokai
extends Area2D

@onready var kanaLabel: Label = %Kana

@export var speed: float = 60.
@export var margin: float = 60
@export var kana: String = "あ"
@export var romaji: String = "a"

const DIRECTION : Vector2 = Vector2.DOWN

var viewport: Rect2

func _ready() -> void:
	viewport = get_viewport_rect()
	kanaLabel.text = kana

func _process(delta: float) -> void:
	global_position += DIRECTION * speed * delta
	
	global_position.y = clampf(global_position.y, -1000, viewport.size.y - margin)

func defeat() -> void:
	queue_free()
