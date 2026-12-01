
extends Node2D

@onready var game_menu = $GameMenu


func _ready() -> void:
	game_menu.start_requested.connect(_on_start_requested)
	game_menu.exit_requested.connect(_on_exit_requested)

	# La partida comienza pausada, esperando que el usuario pulse START.
	get_tree().paused = true


func _on_start_requested() -> void:
	get_tree().paused = false
	game_menu.hide()


func _on_exit_requested() -> void:
	get_tree().quit()
