
extends TileMapLayer


func _draw() -> void:
	var cells = get_used_cells()

	for cell in cells:
		var center = map_to_local(cell)

		var diamond = PackedVector2Array([
			center + Vector2(0, -16),
			center + Vector2(32, 0),
			center + Vector2(0, 16),
			center + Vector2(-32, 0)
		])

		var color = Color("#71816B")

		if (cell.x + cell.y) % 2 == 0:
			color = Color("#829477")

		draw_colored_polygon(diamond, color)

		draw_line(diamond[0], diamond[1], Color("#394638"), 1.0)
		draw_line(diamond[1], diamond[2], Color("#394638"), 1.0)
		draw_line(diamond[2], diamond[3], Color("#394638"), 1.0)
		draw_line(diamond[3], diamond[0], Color("#394638"), 1.0)


func _ready() -> void:
	queue_redraw()
	print("Casillas encontradas: ", get_used_cells().size())
