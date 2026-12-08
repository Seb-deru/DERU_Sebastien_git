class_name HUD
extends Control

@onready var hp_bar: ProgressBar = %HPBar
@onready var score_counter: Label = %ScoreCounter

func update_health(new_health: int):
	hp_bar.value = new_health

func update_score(new_score: int):
	score_counter.text = str(new_score)
