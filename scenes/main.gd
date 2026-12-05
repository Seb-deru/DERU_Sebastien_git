extends Node

@onready var yokai_detection_zone: YokaiDetectionZone = $YokaiDetectionZone

@export var health: float = 10
@export var damage_delay: float = 1

var elapsed_time: float = 0

func _process(delta: float) -> void:
	elapsed_time += delta
	
	compute_damage()
	

func compute_damage() -> void:
	if elapsed_time >= damage_delay:
		elapsed_time = 0
		if should_take_damage():
			take_damage()
			
	print(health)

func should_take_damage() -> bool:
	return not yokai_detection_zone.yokais.is_empty()

func take_damage() -> void:
	health -= yokai_detection_zone.yokais.size()
