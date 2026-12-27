
extends Node2D


# ==================================================
# REFERENCIAS A LOS COMPONENTES
# ==================================================

@onready var player: Node2D = $Player
@onready var character_manager: Node = $CharacterManager


# ==================================================
# INICIALIZACIÓN DE LA PARTIDA
# ==================================================


func _ready() -> void:

	# Registra al jugador.
	character_manager.call("register_character", player)

	# Recupera al jugador mediante su identificador.
	var registered_player: Node2D = character_manager.call(
		"get_character",
		"player_01"
	)

	# Comprueba que sea exactamente la misma instancia.
	if registered_player == player:
		print("Validación correcta: jugador recuperado.")
	else:
		push_error("No se pudo recuperar al jugador.")
