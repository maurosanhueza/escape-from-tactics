
extends Node2D

@export var obstacles: TileMapLayer


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	if obstacles == null:
		return

	for cell in obstacles.get_used_cells():
		var global_position = obstacles.to_global(
			obstacles.map_to_local(cell)
		)
		var center = to_local(global_position)

		var diamond = PackedVector2Array([
			center + Vector2(0, -16),
			center + Vector2(32, 0),
			center + Vector2(0, 16),
			center + Vector2(-32, 0)
		])

		draw_colored_polygon(diamond, Color("#454545"))

		for i in range(4):
			draw_line(
				diamond[i],
				diamond[(i + 1) % 4],
				Color("#222222"),
				1.5
			)
