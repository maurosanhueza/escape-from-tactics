
extends CharacterBody2D

signal health_changed(current_health: int, max_health: int)

const MAX_HEALTH: int = 100

var current_health: int = MAX_HEALTH


func _ready() -> void:
	health_changed.emit(current_health, MAX_HEALTH)


func take_damage(amount: int) -> void:
	if amount <= 0:
		return

	current_health = maxi(current_health - amount, 0)
	health_changed.emit(current_health, MAX_HEALTH)


func heal(amount: int) -> void:
	if amount <= 0:
		return

	current_health = mini(current_health + amount, MAX_HEALTH)
	health_changed.emit(current_health, MAX_HEALTH)
