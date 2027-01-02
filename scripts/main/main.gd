
extends Node2D


# ==================================================
# REFERENCIAS A LOS COMPONENTES
# ==================================================

@onready var player: Node2D = $Player
@onready var character_manager: Node = $CharacterManager
# Referencia al tablero.
@onready var battlefield: Node2D = $Battlefield
@onready var turn_manager: Node = $TurnManager


# ==================================================
# INICIALIZACIÓN DE LA PARTIDA
# ==================================================


func _ready() -> void:
	print("EscapeFromTactics iniciado correctamente.")

	# Define la casilla inicial del jugador.
	var starting_cell: Vector2i = Vector2i(0, 0)

	# Registra al jugador.
	character_manager.call("register_character", player)
	battlefield.set_character_manager(character_manager)

	# Convierte la casilla lógica en posición visual.
	var screen_position: Vector2 = _get_player_position(starting_cell)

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
	player.connect("movement_finished", _on_player_movement_finished)
	turn_manager.connect("turn_advanced", _on_turn_advanced)
	
# Recibe la casilla seleccionada por el jugador.
func _on_cell_selected(cell: Vector2i) -> void:

	if player.is_moving:
		return

	var path: Array[Vector2i] = battlefield.find_path(
		player,
		cell
	)

	if path.is_empty():
		print("No existe una ruta válida hasta: ", cell)
		return

	var screen_positions: Array[Vector2] = []

	for path_cell in path:
		screen_positions.append(
			_get_player_position(path_cell)
		)

	player.move_along_path(screen_positions, path)


func _on_player_movement_finished() -> void:
	turn_manager.call("complete_player_turn")


func _on_turn_advanced(turn_number: int) -> void:
	battlefield.call("advance_infection")
	print("Turno ", turn_number, ": la infección avanzó.")
	
# Convierte una casilla del tablero a coordenadas locales del jugador.
func _get_player_position(cell: Vector2i) -> Vector2:

	var battlefield_position: Vector2 = battlefield.cell_to_screen(cell)

	var global_position: Vector2 = battlefield.to_global(
		battlefield_position
	)

	return player.get_parent().to_local(global_position)
