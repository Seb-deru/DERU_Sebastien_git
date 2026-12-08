extends Node

@onready var yokai_detection_zone: YokaiDetectionZone = $YokaiDetectionZone
@onready var hud: HUD = %HUD

@export var health: int = 10:
	set(value):
		health = value
		hud.update_health(health)
		
@export var damage_delay: float = 1

var elapsed_time: float = 0
var input_buffer: String = ""

func _ready() -> void:
	hud.update_health(health)

func _process(delta: float) -> void:
	elapsed_time += delta
	
	compute_damage()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		var eventKey = event as InputEventKey
		if eventKey.keycode == KEY_BACKSPACE:
			input_buffer.left(-1)
		elif eventKey.unicode > 0:
			input_buffer += char(eventKey.unicode).to_lower()
			check_buffer()

func compute_damage() -> void:
	if elapsed_time < damage_delay:
		return
		
	elapsed_time = 0
	if should_take_damage():
		take_damage()

func should_take_damage() -> bool:
	return not yokai_detection_zone.yokais.is_empty()

func take_damage() -> void:
	health -= yokai_detection_zone.yokais.size()

func check_buffer() -> void:
	var yokais: Array[Yokai] = get_yokais()
	for yokai in yokais:
		if yokai.romaji == input_buffer:
			yokai.defeat()
			input_buffer = ""
			return
			
	var has_prefix := false
	for yokai in yokais:
		if yokai.romaji.begins_with(input_buffer):
			has_prefix = true
	if not has_prefix:
		input_buffer = ""

func get_yokais() -> Array[Yokai]:
	var yokais: Array[Yokai] = []
	for child in get_children():
		if child is Yokai:
			yokais.append(child)
			
	return yokais
