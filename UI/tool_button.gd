extends TextureButton
class_name  Tool_button

@export var shortcut_name : String
@export var tool_res : Resource

signal selected

func _ready() -> void:
	if shortcut_name:
		shortcut = Shortcut.new()
		shortcut.events.append(
			InputEventAction.new()
		)
		shortcut.events[0].action = shortcut_name

func _on_pressed() -> void:
	Controller.set_tool(tool_res)
	selected.emit(get_index())
