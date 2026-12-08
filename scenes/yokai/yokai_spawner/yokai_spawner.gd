class_name YokaiSpawner
extends Node
 
signal yokai_spawned(yokai: Yokai)

@onready var spawn_timer: Timer = %SpawnTimer

@export var hiragana_yokai_scene: PackedScene
@export var katakana_yokai_scene: PackedScene
@export var kanji_yokai_scene: PackedScene
@export var spawn_lanes: Array[float] = [45, 105, 165]
@export var kana_folders: Array[String] = ["res://data/hiragana"]

var kanas: Array[Kana] = []

func _ready() -> void:
	load_kanas()
	
	spawn_timer.timeout.connect(spawn_one)
	
func start() -> void:
	spawn_timer.start()
	
func stop() -> void:
	spawn_timer.stop()
	
func spawn_one() -> void:
	var kana_resource: Kana = kanas.pick_random()
	var yokai: Yokai = instantiate_yokai(kana_resource.type)
	yokai.kana_resource = kana_resource
	get_tree().current_scene.add_child(yokai)
	yokai.global_position = Vector2(spawn_lanes.pick_random(), -60)
	yokai_spawned.emit(yokai)

func load_kanas() -> void:
	var filePaths : Array[String] = []
	for folder in kana_folders:
		var dir: DirAccess = DirAccess.open(folder)
		if dir:
			var files: PackedStringArray = dir.get_files()
			for file in files:
				filePaths.append(dir.get_current_dir() + "/" + file)
			
	for filePath in filePaths:
		kanas.append(load(filePath))

func instantiate_yokai(type: Kana.KANA_TYPE) -> Yokai:
	if type == Kana.KANA_TYPE.HIRAGANA:
		return hiragana_yokai_scene.instantiate()
	elif type == Kana.KANA_TYPE.KATAKANA:
		return katakana_yokai_scene.instantiate()
	elif type == Kana.KANA_TYPE.KANJI:
		return kanji_yokai_scene.instantiate()
		
	return hiragana_yokai_scene.instantiate()
