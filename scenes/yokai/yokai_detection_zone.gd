class_name YokaiDetectionZone
extends Area2D

var yokais: Array[Yokai] = []

func _on_area_entered(area: Area2D) -> void:
	if area is Yokai:
		yokais.append(area)

func _on_area_exited(area: Area2D) -> void:
	if area is Yokai:
		yokais.erase(area)
