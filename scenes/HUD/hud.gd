class_name HUD
extends Control

signal game_started

@onready var hp_bar: ProgressBar = %HPBar
@onready var score_counter: Label = %ScoreCounter
@onready var game_over_label: Label = %GameOverLabel
@onready var buffer_content: Label = %BufferContent
@onready var main_content: VBoxContainer = $MainContent

func _ready() -> void:
	game_over_label.visible = false

func update_health(new_health: int):
	hp_bar.value = new_health

func update_score(new_score: int):
	score_counter.text = str(new_score)

func update_buffer_content(buffer: String):
	buffer_content.text = buffer

func display_game_over(score: int)-> void:
	game_over_label.text = "Game over ! Your score was %d." % score
	game_over_label.visible = true
	main_content.visible = true

func _on_start_button_pressed() -> void:
	game_started.emit()
	main_content.visible = false
	game_over_label.visible = false


func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_credit_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/credits/credits.tscn")
