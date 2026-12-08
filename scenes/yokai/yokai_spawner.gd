class_name YokaiSpawner
extends Node
 
signal yokai_spawned(yokai: Yokai)

@onready var spawn_timer: Timer = %SpawnTimer

@export var yokai_scene: PackedScene
@export var spawn_lanes: Array[float] = [45, 105, 165]

var kanas: Array[Kana] = []

func _ready() -> void:
	load_kanas()
	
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
		yokai.global_position = Vector2(spawn_lanes.pick_random(), -60)
		yokai_spawned.emit(yokai)

func load_kanas() -> void:
	var dir: DirAccess = DirAccess.open("res://data/hiragana")
	var filePaths : Array[String] = []
	if dir:
		var files: PackedStringArray = dir.get_files()
		for file in files:
			filePaths.append(dir.get_current_dir() + "/" + file)
			
	for filePath in filePaths:
		kanas.append(load(filePath))
