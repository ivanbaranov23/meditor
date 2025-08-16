extends PanelContainer

@onready var arrow: TextureRect = $C/arrow
@onready var tools: VBoxContainer = $V


func _on_selected(id: int) -> void:
	arrow.show()
	arrow.position = tools.get_child(id).position + Vector2.LEFT * 32
