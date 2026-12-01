
extends Node2D

@export var tileMap: TileMapLayer
@export var obstacles: TileMapLayer

@export var offSet = Vector2(0, -6)

@onready var animatedSprite: AnimatedSprite2D = get_parent().get_node("AnimatedSprite2D")

var isMoving = false


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("leftCLick"):
		_move()


func _move() -> void:
	if isMoving:
		return

	# Obtener celda de destino
	var mouseLocalPosition = tileMap.to_local(get_global_mouse_position())
	var targetTilePosition = tileMap.local_to_map(mouseLocalPosition)

	if not _has_tile(targetTilePosition):
		return

	# Obtener celda de origen
	var playerLocalPosition = tileMap.to_local(get_parent().global_position)
	var startTilePosition = tileMap.local_to_map(playerLocalPosition - offSet)

	if startTilePosition == targetTilePosition:
		return

	var movementArray = _get_route(startTilePosition, targetTilePosition)

	if movementArray.is_empty():
		return

	isMoving = true

	var currentTilePosition = startTilePosition
	var stopAnimation = "idle"

	for movement in movementArray:
		var previousTilePosition = currentTilePosition
		currentTilePosition += movement

		# Calcular dirección real en píxeles
		var previousPosition = tileMap.map_to_local(previousTilePosition)
		var nextPosition = tileMap.map_to_local(currentTilePosition)
		var direction = nextPosition - previousPosition

		# Prioridad horizontal para movimientos diagonales
		if direction.x > 0:
			animatedSprite.play("right_run")
			stopAnimation = "right"

		elif direction.x < 0:
			animatedSprite.play("left_run")
			stopAnimation = "left"

		elif direction.y < 0:
			animatedSprite.play("up_run")
			stopAnimation = "back"

		else:
			animatedSprite.play("down_run")
			stopAnimation = "idle"

		# Mover personaje
		var targetLocalPosition = nextPosition + offSet
		var targetGlobalPosition = tileMap.to_global(targetLocalPosition)

		var tween = create_tween()
		tween.tween_property(
			get_parent(),
			"global_position",
			targetGlobalPosition,
			0.3
		)

		await tween.finished

	# Conservar orientación al detenerse
	animatedSprite.play(stopAnimation)

	isMoving = false


func _get_route(startPosition: Vector2i, targetPosition: Vector2i) -> Array:
	var queue: Array[Vector2i] = [startPosition]
	var visited = {startPosition: true}
	var cameFrom = {}

	var queueIndex = 0
	var found = false

	# Buscar la ruta más corta
	while queueIndex < queue.size():
		var current = queue[queueIndex]
		queueIndex += 1

		if current == targetPosition:
			found = true
			break

		# Obtener los vecinos hexagonales reales del TileSet
		for neighbor in tileMap.get_surrounding_cells(current):
			if visited.has(neighbor):
				continue

			if not _has_tile(neighbor):
				continue

			visited[neighbor] = true
			cameFrom[neighbor] = current
			queue.append(neighbor)

	if not found:
		print("No existe una ruta hasta: ", targetPosition)
		return []

	# Reconstruir la ruta desde el destino al origen
	var path: Array[Vector2i] = []
	var current = targetPosition

	while current != startPosition:
		path.push_front(current - cameFrom[current])
		current = cameFrom[current]

	return path


func snap(vector: Vector2i) -> Vector2i:
	return Vector2i(
		sign(vector.x),
		sign(vector.y)
	)


func _has_tile(tilePosition: Vector2i) -> bool:
	# Debe existir terreno
	var tileData = tileMap.get_cell_atlas_coords(tilePosition)

	if tileData == Vector2i(-1, -1):
		return false

	# No debe existir un obstáculo en esa celda
	if obstacles != null:
		if obstacles.get_cell_source_id(tilePosition) != -1:
			return false

	return true
