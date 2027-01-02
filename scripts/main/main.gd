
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

	# No permite recibir órdenes durante el movimiento.
	if player.is_moving:
		return

	# Obtiene la posición actual y el alcance del jugador.
	var start_cell: Vector2i = player.grid_position
	var max_steps: int = player.movement_range

	# Calcula la ruta.
	var path: Array[Vector2i] = battlefield.find_path(
		start_cell,
		cell,
		max_steps
	)

	if path.is_empty():
		print("No existe una ruta válida hasta: ", cell)
		return

	# Convierte la ruta lógica en posiciones visuales.
	var screen_positions: Array[Vector2] = []

	for path_cell in path:
		screen_positions.append(
			battlefield.cell_to_screen(path_cell)
		)

	# Ejecuta el movimiento.
	player.move_along_path(screen_positions, cell)
