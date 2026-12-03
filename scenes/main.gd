extends Node

@onready var yokai_detection_zone: YokaiDetectionZone = $YokaiDetectionZone

func _process(_delta: float) -> void:
	print(yokai_detection_zone.yokais)
