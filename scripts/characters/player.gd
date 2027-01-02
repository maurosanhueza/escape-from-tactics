
# Player hereda de BaseCharacter.
extends "res://scripts/characters/base_character.gd"


# ==================================================
# CONFIGURACIÓN DEL JUGADOR
# ==================================================

func _ready() -> void:
	
	faction = "heroes"

	# Identificador de esta instancia.
	character_id = "player_01"

	# Clasificación del personaje.
	character_type = "player"

	# Color específico del jugador.
	character_color = Color("#e6b84a")

	# Actualiza la representación visual.
	queue_redraw()
