extends CanvasLayer

signal start_requested
signal exit_requested


@onready var start_button: Button = $CenterContainer/PanelContainer/VBoxContainer/StartButton
@onready var exit_button: Button = $CenterContainer/PanelContainer/VBoxContainer/ExitButton


func _ready() -> void:
	# El menú debe seguir funcionando aunque el juego esté pausado.
	process_mode = Node.PROCESS_MODE_ALWAYS

	start_button.pressed.connect(_on_start_pressed)
	exit_button.pressed.connect(_on_exit_pressed)


func _on_start_pressed() -> void:
	start_requested.emit()


func _on_exit_pressed() -> void:
	exit_requested.emit()
