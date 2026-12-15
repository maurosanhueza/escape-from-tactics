
extends "res://scripts/characters"

# ==================================================
# IDENTIDAD DEL PERSONAJE
# ==================================================

# Identificador único de cada instancia.
var character_id: String = ""

# Tipo de personaje: player, enemy, ally o npc.
var character_type: String = "undefined"


# ==================================================
# ESTADO DEL PERSONAJE
# ==================================================

# Posición lógica dentro del tablero.
var grid_position: Vector2i = Vector2i.ZERO

# Estado de vida del personaje.
var is_alive: bool = true


# ==================================================
# REPRESENTACIÓN VISUAL
# ==================================================

# Radio del marcador temporal.
const CHARACTER_RADIUS: float = 12.0

# Color predeterminado.
var character_color: Color = Color("#e6b84a")


# ==================================================
# POSICIONAMIENTO
# ==================================================

# Actualiza las coordenadas lógicas y visuales.
# La posición visual la proporciona el sistema que administra el tablero.
func set_grid_position(
	cell: Vector2i,
	screen_position: Vector2
) -> void:

	grid_position = cell
	position = screen_position

	queue_redraw()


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

	# Dibuja el contorno.
	draw_arc(
		Vector2.ZERO,
		CHARACTER_RADIUS,
		0.0,
		TAU,
		32,
		Color("#292929"),
		2.0
	)
