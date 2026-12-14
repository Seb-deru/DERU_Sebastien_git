extends Node

@onready var yokai_detection_zone: YokaiDetectionZone = $YokaiDetectionZone
@onready var hud: HUD = %HUD
@onready var yokai_spawner: YokaiSpawner = %YokaiSpawner

@export var health: int = 10:
	set(value):
		health = value
		update_HUD()
		
		if health <= 0:
			game_over()
		
@export var damage_delay: float = 1

var score: int = 0:
	set(value):
		score = value
		update_HUD()
		
var elapsed_time: float = 0
var input_buffer: String = ""

func _ready() -> void:
	update_HUD()
	hud.update_buffer_content(input_buffer)
	connect_signals()

func _process(delta: float) -> void:
	elapsed_time += delta
	
	compute_damage()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		var eventKey = event as InputEventKey
		if eventKey.is_action_pressed("Remove_Character"):
			input_buffer = input_buffer.left(-1)
		elif eventKey.unicode > 0:
			input_buffer += char(eventKey.unicode).to_lower()
			check_buffer()
		
		hud.update_buffer_content(input_buffer)

func update_HUD() -> void:
	hud.update_health(health)
	hud.update_score(score)

func connect_signals() -> void:
	hud.game_started.connect(start_game)
	yokai_spawner.yokai_spawned.connect(on_yokai_spawned)

func compute_damage() -> void:
	if elapsed_time < damage_delay:
		return
		
	elapsed_time = 0
	if should_take_damage():
		take_damage()

func start_game() -> void:
	score = 0
	health = 10
	yokai_spawner.start()

func on_yokai_spawned(yokai: Yokai) -> void:
	yokai.defeated.connect(func (_score: int): score += _score)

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

func game_over() -> void:
	hud.display_game_over(score)
	yokai_spawner.stop()
	
	for yokai in get_yokais():
		yokai.stop()
