extends Node2D

@onready var arrs: Array[Sprite2D] = [
	$arr1,
	$arr2,
	$arr3,
	$arr4
]
const offsets : Array[Vector2] = [
	Vector2.ZERO,
	Vector2.RIGHT,
	Vector2.ONE,
	Vector2.DOWN
]
@export var camera : Node2D

var tween

func _ready() -> void:
	
	pass


func _process(_delta: float) -> void:
	var image : Med_image = Controller.get_current_image()
	if (image == null) or (image.holders == []): return
	
	var pos = image.to_local_pixel_pos( get_global_mouse_position() )
	for i in range(4):
		arrs[i].position = image.get_current_holder().to_global(offsets[i]) #/ camera.zoom
		arrs[i].global_scale = Vector2.ONE * 2  / camera.zoom
	position = image.get_current_holder().to_global(pos) - image.get_current_holder().position
