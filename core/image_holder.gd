extends Node2D


var image : Med_image
var view_id = 0
#owned by holder

@onready var bg: Sprite2D = $bg
@onready var frames = $frames
#@onready var camera: Camera2D = $"../../camera"
@onready var _9: Button = $"9"
@onready var selection_frame: Panel = $selection_frame

@onready var image_hud: Control = $image_hud



var move_offset = Vector2.ONE * 3.5
var scale_offset : Vector2 = Vector2.ZERO
var scale_start : float = 1.0
var scale_offset_lin : float = 0.0

signal pinned

#var locked : bool = false
enum _job {
	idle,
	moving,
	scaling
}
var current_job : _job = _job.idle

func set_image(i : Med_image):
	image = i
	name = i.name
func _ready() -> void:
	set_self_to_image()


func _process(_delta: float) -> void:
	match current_job:
		_job.moving:
			position = move_offset + get_global_mouse_position()
		_job.scaling:
			var ratio = ((get_global_mouse_position().x - scale_offset.x)/scale_start + scale_offset_lin) / (scale_offset_lin)
			scale = Vector2.ONE * scale_start * pow(2, ratio - 1)
			
			#scale final = scale start * l2 / l1
			#l1 = im start/2 + smt
			#l2 = im final/2 + smt
			
	_9.visible = (
		(Controller.current_image != image.name) or (Controller.current_image_view != view_id)
	)
	
	#$C.position = (Vector2(0.0, -16)) / scale.y
	


func set_self_to_image():
	bg.region_rect.size = Vector2(image.size)
	_9.size = Vector2(image.size)
	
	image.add_holder(self)
	selection_frame.image = image
	image_hud.set_image(image)
	
	image.size_changed.connect(on_resize)
	
	add_frame(0)


func on_resize():
	bg.region_rect.size = Vector2(image.size)
	_9.size = Vector2(image.size)
	
	for fr in frames.get_children():
		fr.display_frame_all()


func add_frame(frame : int = -1):
	if frame == -1: frame = image.frame_number - 1
	var fr = Frame_display.new()
	fr.image = image
	fr.centered = false
	fr.image_frame = frame
	
	frames.add_child(fr)
	if frame != -1:
		frames.move_child(fr, frame)
	
	#image.frame_number += 1
	image.frame_updated.connect(fr.display_frame)
	image.layers_updated.connect(fr.display_frame_all)
	
	fr.display_frame(frame)

func update_frame():
	pass

func mouse_inside() -> bool:
	var pos = to_local(InputManager.get_mouse_pos())
	return 0 <= pos.x and 0 <= pos.y and pos.x < image.size.x and pos.y < image.size.y


func _on_start_moving() -> void:
	if current_job != _job.idle: return
	Controller.set_current_image(image.name, view_id)
	image.locked = true
	current_job = _job.moving
	move_offset = -get_local_mouse_position() * scale.x
func _on_stop_moving() -> void:
	image.locked = false
	current_job = _job.idle

func _on__button_down() -> void:
	Controller.set_current_image(image.name, view_id)


func _on_image_hud_start_resizing() -> void:
	if current_job != _job.idle: return
	Controller.set_current_image(image.name, view_id)
	image.locked = true
	current_job = _job.scaling
	scale_offset = get_global_mouse_position()
	scale_start = scale.x
	scale_offset_lin = get_local_mouse_position().x
func _on_image_hud_stop_resizing() -> void:
	image.locked = false
	current_job = _job.idle


func _on_image_hud_pinned() -> void:
	pinned.emit(self)
