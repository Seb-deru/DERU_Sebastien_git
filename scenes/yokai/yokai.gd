class_name Yokai
extends Area2D

signal defeated(score: int)

@onready var kanaLabel: Label = %Kana

@export var kana_resource: Kana:
	set(value):
		if value == null:
			return
		kana_resource = value
		kana = value.kana
		romaji = value.romaji

@export var speed: float = 60.
@export var margin: float = 60

var kana: String = "あ"
var romaji: String = "a"

const DIRECTION : Vector2 = Vector2.DOWN

var viewport: Rect2

func _ready() -> void:
	viewport = get_viewport_rect()
	kanaLabel.text = kana

func _process(delta: float) -> void:
	global_position += DIRECTION * speed * delta
	
	global_position.y = clampf(global_position.y, -1000, viewport.size.y - margin)

func defeat() -> void:
	defeated.emit(score())
	queue_free()

func stop() -> void:
	queue_free()

func score() -> int:
	return 1
