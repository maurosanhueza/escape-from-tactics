
extends Node


# ==================================================
# REGISTRO DE PERSONAJES
# ==================================================

# Mantiene las instancias activas identificadas por su ID.
var characters: Dictionary = {}


# ==================================================
# REGISTRAR PERSONAJES
# ==================================================

# Incorpora un personaje al registro.
func register_character(character: Node2D) -> void:

	# Evita registrar referencias inexistentes.
	if character == null:
		push_warning("No se puede registrar un personaje nulo.")
		return

	# Obtiene el identificador definido en BaseCharacter.
	var character_id: String = str(character.get("character_id"))

	# Todos los personajes deben tener un identificador.
	if character_id.is_empty():
		push_warning("El personaje no tiene un character_id.")
		return

	# Evita sobrescribir otro personaje con el mismo ID.
	if characters.has(character_id):
		push_warning("Ya existe un personaje con ID: " + character_id)
		return

	# Guarda la referencia a la instancia.
	characters[character_id] = character


# ==================================================
# CONSULTAR PERSONAJES
# ==================================================

# Recupera un personaje mediante su identificador.
func get_character(character_id: String) -> Node2D:

	return characters.get(character_id, null)


# Devuelve todos los personajes registrados.
func get_all_characters() -> Array:

	return characters.values()


# ==================================================
# ELIMINAR PERSONAJES
# ==================================================

# Elimina un personaje del registro.
func unregister_character(character_id: String) -> void:

	characters.erase(character_id)

# Busca qué personaje ocupa una casilla.
func get_character_at_cell(cell: Vector2i) -> Node2D:

	for character in characters.values():

		if not is_instance_valid(character):
			continue

		if not character.is_alive:
			continue

		if character.grid_position == cell:
			return character

	return null


# Comprueba si una casilla está ocupada.
func is_cell_occupied(cell: Vector2i) -> bool:

	return get_character_at_cell(cell) != null
