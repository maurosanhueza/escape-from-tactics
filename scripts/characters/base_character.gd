
extends Node2D

signal movement_finished

# ==================================================
# IDENTIDAD DEL PERSONAJE
# ==================================================

# Identificador único de cada personaje.
var character_id: String = ""

# Tipo de personaje: player, enemy, ally o npc.
var character_type: String = "undefined"

# Bando al que pertenece el personaje.
var faction: String = "neutral"

# ==================================================
# ESTADO DEL PERSONAJE
# ==================================================

# Posición lógica dentro del tablero.
var grid_position: Vector2i = Vector2i.ZERO

# Indica si el personaje está vivo.
var is_alive: bool = true


# ==================================================
# ATRIBUTOS DE MOVIMIENTO
# ==================================================

# Cantidad máxima de casillas que puede recorrer
# el personaje durante un movimiento.
@export_range(1, 20, 1)
var movement_range: int = 3

# Indica si el personaje está realizando un movimiento.
var is_moving: bool = false


# ==================================================
# REPRESENTACIÓN VISUAL
# ==================================================

# Radio del marcador temporal.
const CHARACTER_RADIUS: float = 12.0

# Color predeterminado del personaje.
var character_color: Color = Color("#e6b84a")


# ==================================================
# POSICIONAMIENTO
# ==================================================

# Actualiza la posición lógica y visual.
func set_grid_position(
	cell: Vector2i,
	screen_position: Vector2
) -> void:

	grid_position = cell
	position = screen_position
	queue_redraw()

# Desplaza al personaje siguiendo una ruta de casillas.
func move_along_path(
	screen_positions: Array[Vector2],
	path_cells: Array[Vector2i]
) -> void:

	if is_moving:
		return

	if screen_positions.is_empty():
		return

	if screen_positions.size() != path_cells.size():
		push_error("La ruta lógica y visual tienen tamaños diferentes.")
		return

	is_moving = true

	# Avanza y confirma cada casilla individualmente.
	for i in range(path_cells.size()):

		var movement_tween: Tween = create_tween()

		movement_tween.tween_property(
			self,
			"position",
			screen_positions[i],
			0.20
		)

		await movement_tween.finished

		# Sincroniza la posición visual y lógica.
		position = screen_positions[i]
		grid_position = path_cells[i]

	is_moving = false
	movement_finished.emit()
# ==================================================
# ESTADO
# ==================================================

# Consulta si el personaje sigue vivo.
func is_character_alive() -> bool:

	return is_alive


# ==================================================
# DIBUJO
# ==================================================

func _draw() -> void:

	# Dibuja el cuerpo temporal del personaje.
	draw_circle(
		Vector2.ZERO,
		CHARACTER_RADIUS,
		character_color
	)

	# Dibuja el contorno del personaje.
	draw_arc(
		Vector2.ZERO,
		CHARACTER_RADIUS,
		0.0,
		TAU,
		32,
		Color("#292929"),
		2.0
	)
