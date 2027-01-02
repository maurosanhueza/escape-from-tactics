extends Node

signal turn_advanced(turn_number: int)

var turn_number: int = 0


func complete_player_turn() -> void:
	turn_number += 1
	turn_advanced.emit(turn_number)
