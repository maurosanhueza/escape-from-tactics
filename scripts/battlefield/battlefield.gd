
extends Node2D

# --------------------------------------------------
# CONFIGURACIÓN DEL TABLERO
# --------------------------------------------------

# Dimensiones de la cuadrícula lógica.
const BOARD_WIDTH: int = 12
const BOARD_HEIGHT: int = 8

# Dimensiones visuales de cada casilla isométrica.
const TILE_WIDTH: float = 64.0
const TILE_HEIGHT: float = 32.0

# Colores utilizados para representar el tablero.
const TILE_COLOR := Color("#45566b")
const BORDER_COLOR := Color("#8293a8")
const SELECTED_COLOR := Color("#ffcc33")
const INFECTION_COLOR := Color("#a8324a")
const INFECTION_COLUMNS_PER_TURN: int = 1

# La infección avanza desde el borde izquierdo hacia la derecha.
var infected_column_count: int = 0

# Casilla seleccionada.
# (-1, -1) significa que todavía no hay selección.
var selected_cell: Vector2i = Vector2i(-1, -1)

# Registro de personajes para consultar la ocupación del tablero.
var character_manager: Node = null

# Recibe el registro de personajes desde Main.
func set_character_manager(manager: Node) -> void:

	character_manager = manager

# Notifica a otros componentes cuando se selecciona una casilla.
signal cell_selected(cell: Vector2i)

# --------------------------------------------------
# CONVERSIÓN DE COORDENADAS
# --------------------------------------------------

# Calcula el origen del tablero para centrarlo en la ventana.
func _get_board_origin() -> Vector2:

	# Obtenemos las dimensiones actuales de la ventana.
	var viewport_size: Vector2 = get_viewport_rect().size

	# Calculamos el espacio total ocupado por el tablero.
	var board_size: Vector2 = Vector2(
		(BOARD_WIDTH + BOARD_HEIGHT) * 32.0,
		(BOARD_WIDTH + BOARD_HEIGHT) * 16.0
	)

	# Devolvemos el punto de origen considerando
	# la orientación isométrica invertida.
	return Vector2(
		(viewport_size.x - board_size.x) / 2.0 + BOARD_WIDTH * 32.0,
		(viewport_size.y - board_size.y) / 2.0 + 16.0
	)


# Convierte coordenadas lógicas de una casilla
# en coordenadas visuales de pantalla.
func cell_to_screen(cell: Vector2i) -> Vector2:

	var origin: Vector2 = _get_board_origin()

	return origin + Vector2(
		(cell.y - cell.x) * 32.0,
		(cell.x + cell.y) * 16.0
	)


# Convierte una posición visual en coordenadas lógicas.
func screen_to_cell(screen_position: Vector2) -> Vector2i:

	var origin: Vector2 = _get_board_origin()
	var relative_position: Vector2 = screen_position - origin

	# Deshacemos la proyección isométrica.
	var a: float = relative_position.x / 32.0
	var b: float = relative_position.y / 16.0

	# Recuperamos las coordenadas originales de la cuadrícula.
	var cell_x: int = int(round((b - a) / 2.0))
	var cell_y: int = int(round((b + a) / 2.0))

	return Vector2i(cell_x, cell_y)


# --------------------------------------------------
# VALIDACIÓN DE CASILLAS
# --------------------------------------------------

# Comprueba si una casilla pertenece al tablero.
func is_inside_board(cell: Vector2i) -> bool:

	return (
		cell.x >= 0
		and cell.x < BOARD_WIDTH
		and cell.y >= 0
		and cell.y < BOARD_HEIGHT
	)


# Las columnas infectadas dejan de ser transitables y seguras.
func is_cell_infected(cell: Vector2i) -> bool:

	return is_inside_board(cell) and cell.x < infected_column_count


func advance_infection() -> void:
	if infected_column_count >= BOARD_WIDTH:
		return

	infected_column_count = min(
		infected_column_count + INFECTION_COLUMNS_PER_TURN,
		BOARD_WIDTH
	)
	queue_redraw()


# Comprueba si una posición está dentro del rombo.
func is_inside_diamond(click_position: Vector2, cell: Vector2i) -> bool:

	# Obtenemos el centro visual de la casilla.
	var center: Vector2 = cell_to_screen(cell)

	# Calculamos la distancia entre el clic y el centro.
	var difference: Vector2 = click_position - center

	# Normalizamos las distancias respecto al tamaño del rombo.
	var horizontal_distance: float = abs(difference.x) / (TILE_WIDTH / 2.0)
	var vertical_distance: float = abs(difference.y) / (TILE_HEIGHT / 2.0)

	# Un punto pertenece al rombo si la suma es menor o igual a uno.
	return horizontal_distance + vertical_distance <= 1.0

# --------------------------------------------------
# SELECCIÓN DE CASILLAS
# --------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:

	# Procesamos únicamente clics del botón izquierdo.
	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:

			# Convertimos el clic a coordenadas locales del tablero.
			var local_position: Vector2 = to_local(event.position)

			# Identificamos la casilla correspondiente.
			var cell: Vector2i = screen_to_cell(local_position)

			# Validamos que el clic esté dentro de una casilla real.
			if is_inside_board(cell) and is_inside_diamond(local_position, cell):

				# Guardamos la casilla seleccionada.
				selected_cell = cell
				
				# Notifica la selección al componente coordinador.
				cell_selected.emit(selected_cell)

				# Solicitamos actualizar el dibujo.
				queue_redraw()


# --------------------------------------------------
# DIBUJO DEL TABLERO
# --------------------------------------------------

func _draw() -> void:

	# Recorremos todas las filas y columnas.
	for y in range(BOARD_HEIGHT):
		for x in range(BOARD_WIDTH):

			# Coordenadas lógicas de la casilla actual.
			var cell: Vector2i = Vector2i(x, y)

			# Calculamos su centro visual.
			var center: Vector2 = cell_to_screen(cell)

			# Definimos los cuatro vértices del rombo.
			var points := PackedVector2Array([
				center + Vector2(0, -TILE_HEIGHT / 2.0),
				center + Vector2(TILE_WIDTH / 2.0, 0),
				center + Vector2(0, TILE_HEIGHT / 2.0),
				center + Vector2(-TILE_WIDTH / 2.0, 0)
			])

			# Dibujamos el interior de la casilla.
			draw_colored_polygon(points, TILE_COLOR)

			if is_cell_infected(cell):
				draw_colored_polygon(points, INFECTION_COLOR)

			# Construimos el contorno cerrado del rombo.
			var outline := PackedVector2Array([
				points[0],
				points[1],
				points[2],
				points[3],
				points[0]
			])

			# Dibujamos el borde normal.
			draw_polyline(
				outline,
				BORDER_COLOR,
				1.0
			)

			# Resaltamos la casilla seleccionada.
			if cell == selected_cell:

				draw_polyline(
					outline,
					SELECTED_COLOR,
					3.0
				)
# Indica si un personaje puede atravesar una casilla.
# Los aliados dejan pasar; los personajes enemigos bloquean el paso.
func can_traverse_cell(cell: Vector2i, moving_character: Node2D) -> bool:

	if character_manager == null:
		return true

	var occupant: Node2D = character_manager.call("get_character_at_cell", cell)

	if occupant == null or occupant == moving_character:
		return occupant == moving_character or not is_cell_infected(cell)

	if is_cell_infected(cell):
		return false

	return str(occupant.get("faction")) == str(moving_character.get("faction"))


# Una ruta no puede terminar en una casilla ocupada, ni siquiera por un aliado.
func can_end_movement(cell: Vector2i) -> bool:
	if is_cell_infected(cell):
		return false

	if character_manager == null:
		return true

	return character_manager.call("get_character_at_cell", cell) == null


# Calcula la ruta más corta para el personaje indicado.
# Devuelve las casillas recorridas, sin incluir el origen.
func find_path(
	moving_character: Node2D,
	target_cell: Vector2i
) -> Array[Vector2i]:

	var path: Array[Vector2i] = []

	if not is_instance_valid(moving_character):
		return path

	var start_value: Variant = moving_character.get("grid_position")
	var movement_range_value: Variant = moving_character.get("movement_range")
	if typeof(start_value) != TYPE_VECTOR2I or typeof(movement_range_value) != TYPE_INT:
		return path

	var start_cell: Vector2i = start_value
	var max_steps: int = movement_range_value

	if not is_inside_board(start_cell) or not is_inside_board(target_cell):
		return path

	if start_cell == target_cell:
		return path

	if max_steps <= 0 or not can_end_movement(target_cell):
		return path

	# Usa siempre el mismo sentido para desempatar rutas equivalentes.
	# La ocupación se sigue evaluando con moving_character, no con el extremo inicial.
	var reverse_path: bool = (
		start_cell.x > target_cell.x
		or (
			start_cell.x == target_cell.x
			and start_cell.y > target_cell.y
		)
	)
	var search_start: Vector2i = start_cell
	var search_target: Vector2i = target_cell
	if reverse_path:
		search_start = target_cell
		search_target = start_cell

	# Direcciones permitidas: cuatro movimientos ortogonales.
	var directions: Array[Vector2i] = [
		Vector2i(1, 0),
		Vector2i(-1, 0),
		Vector2i(0, 1),
		Vector2i(0, -1)
	]

	# BFS con extremos canónicos para que el trayecto de regreso sea el inverso.
	var queue: Array[Vector2i] = [search_start]
	var visited: Dictionary = {search_start: true}
	var previous: Dictionary = {}
	var distance: Dictionary = {search_start: 0}

	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()

		if current == search_target:
			break

		for direction in directions:
			var neighbor: Vector2i = current + direction

			if not is_inside_board(neighbor):
				continue

			if visited.has(neighbor) or not can_traverse_cell(neighbor, moving_character):
				continue

			var next_distance: int = distance[current] + 1
			if next_distance > max_steps:
				continue

			visited[neighbor] = true
			previous[neighbor] = current
			distance[neighbor] = next_distance
			queue.append(neighbor)

	if not visited.has(search_target):
		return path

	var current_cell: Vector2i = search_target
	while current_cell != search_start:
		path.push_front(current_cell)
		current_cell = previous[current_cell]

	if reverse_path:
		path.reverse()
		path.remove_at(0)
		path.append(target_cell)

	return path
