extends CanvasLayer

@onready var health_label: Label = $PanelContainer/VBoxContainer/HealthLabel
@onready var health_bar: ProgressBar = $PanelContainer/VBoxContainer/HealthBar
@onready var panel: PanelContainer = $PanelContainer


func update_health(current_health: int, max_health: int) -> void:
	health_bar.max_value = max_health
	health_bar.value = current_health

	health_label.text = "VIDA %d / %d" % [
		current_health,
		max_health
	]

func _ready() -> void:
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)

	panel.offset_left = -260
	panel.offset_top = 20
	panel.offset_right = -20
	panel.offset_bottom = 90
