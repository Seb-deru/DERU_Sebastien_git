class_name YokaiSpawner
extends Node
 
signal yokai_spawned(yokai: Yokai)

@onready var spawn_timer: Timer = %SpawnTimer

@export var yokai_scene: PackedScene
@export var spawn_lanes: Array[float] = [45, 105, 165]

var kanas: Array[Kana] = []

func _ready() -> void:
	kanas = [load("res://data/hiragana/hi_a.tres"), load("res://data/hiragana/hi_i.tres"), load("res://data/hiragana/hi_u.tres")]
	
	spawn_timer.timeout.connect(spawn_one)
	
func start() -> void:
	spawn_timer.start()
	
func stop() -> void:
	spawn_timer.stop()
	
func spawn_one() -> void:
	if yokai_scene.can_instantiate():
		var yokai: Yokai = yokai_scene.instantiate()
		yokai.kana_resource = kanas.pick_random()
		get_tree().current_scene.add_child(yokai)
		yokai.global_position = Vector2(spawn_lanes.pick_random(), -120)
		yokai_spawned.emit(yokai)
