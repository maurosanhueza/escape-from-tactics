
extends Node2D


# ==================================================
# REFERENCIAS A LOS COMPONENTES
# ==================================================

# Referencia al jugador de la partida.
@onready var player: Node2D = $Player

# Referencia al administrador de personajes.
@onready var character_manager: Node = $CharacterManager


# ==================================================
# INICIALIZACIÓN DE LA PARTIDA
# ==================================================

func _ready() -> void:

	# Comprueba que el administrador tenga la operación necesaria.
	if not character_manager.has_method("register_character"):
		print("Personajes registrados: ", character_manager.call("get_all_characters").size())
		push_error("CharacterManager no implementa register_character().")
		return

	# Registra al jugador en el administrador.
	character_manager.call("register_character", player)
