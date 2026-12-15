
extends Node2D

# --------------------------------------------------
# CONFIGURACIÓN DEL PERSONAJE
# --------------------------------------------------

# Posición del personaje dentro de la cuadrícula lógica.
# Comienza en la columna 0, fila 0.
var grid_position: Vector2i = Vector2i(0, 0)

# Radio del marcador temporal.
const PLAYER_RADIUS: float = 12.0

# Color del personaje.
const PLAYER_COLOR := Color("#e6b84a")


# --------------------------------------------------
# POSICIONAMIENTO
# --------------------------------------------------

# Recibe una casilla lógica y actualiza la posición del personaje.
# board_position debe ser la posición visual calculada por Battlefield.
func set_grid_position(cell: Vector2i, board_position: Vector2) -> void:
	grid_position = cell
	position = board_position
	queue_redraw()


# --------------------------------------------------
# DIBUJO DEL PERSONAJE
# --------------------------------------------------

func _draw() -> void:

	# Dibujamos un círculo como representación temporal.
	draw_circle(
		Vector2.ZERO,
		PLAYER_RADIUS,
		PLAYER_COLOR
	)

	# Dibujamos un borde oscuro para distinguirlo del tablero.
	draw_arc(
		Vector2.ZERO,
		PLAYER_RADIUS,
		0.0,
		TAU,
		32,
		Color("#292929"),
		2.0
	)
