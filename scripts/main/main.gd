
extends Node2D


# ==================================================
# REFERENCIAS A LOS COMPONENTES
# ==================================================

@onready var player: Node2D = $Player
@onready var character_manager: Node = $CharacterManager
# Referencia al tablero.
@onready var battlefield: Node2D = $Battlefield


# ==================================================
# INICIALIZACIÓN DE LA PARTIDA
# ==================================================


func _ready() -> void:

	# Define la casilla inicial del jugador.
	var starting_cell: Vector2i = Vector2i(0, 0)

	# Registra al jugador.
	character_manager.call("register_character", player)

	# Convierte la casilla lógica en posición visual.
	var screen_position: Vector2 = battlefield.call(
		"cell_to_screen",
		starting_cell
	)

	# Actualiza la posición lógica y visual del jugador.
	player.call(
		"set_grid_position",
		starting_cell,
		screen_position
	)

	# Comprueba el registro.
	var registered_player: Node2D = character_manager.call(
		"get_character",
		"player_01"
	)

	if registered_player == player:
		print("Jugador registrado y posicionado correctamente.")
	else:
		push_error("Error al recuperar al jugador.")

	# Escucha las selecciones realizadas en el tablero.
	battlefield.cell_selected.connect(_on_cell_selected)
	
	# Recibe la casilla seleccionada por el jugador.
func _on_cell_selected(cell: Vector2i) -> void:

	print("Casilla seleccionada: ", cell)

	# Obtiene la posición lógica actual del jugador.
	var start_cell: Vector2i = player.get("grid_position")

	# Obtiene el alcance configurado en el Inspector.
	var max_steps: int = player.get("movement_range")

	# Calcula la ruta más corta hasta el destino.
	var path: Array = battlefield.call(
		"find_path",
		start_cell,
		cell,
		max_steps
	)

	# Informa el resultado de la búsqueda.
	if path.is_empty():
		print("No existe una ruta válida hasta: ", cell)
	else:
		print("Ruta encontrada: ", path)
		print("Casillas a recorrer: ", path.size())
		print("Alcance disponible: ", max_steps)
