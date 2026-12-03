
extends Node2D

@onready var game_menu = $GameMenu
@onready var player = $Player
@onready var health_hud = $HealthHUD


func _ready() -> void:
	game_menu.start_requested.connect(_on_start_requested)
	game_menu.exit_requested.connect(_on_exit_requested)

	player.health_changed.connect(health_hud.update_health)

	# Mostrar la vida inicial.
	health_hud.update_health(
		player.current_health,
		player.MAX_HEALTH
	)

	health_hud.hide()

	# La partida comienza pausada.
	get_tree().paused = true


func _on_start_requested() -> void:
	get_tree().paused = false
	game_menu.hide()
	health_hud.show()


func _on_exit_requested() -> void:
	get_tree().quit()
