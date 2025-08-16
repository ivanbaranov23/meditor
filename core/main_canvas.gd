extends Node2D

@onready var images: Node2D = $images
@onready var pinned: Node2D = $pinned/pinned
@onready var camera: Camera2D = $camera

@onready var open_menu: FileDialog = $open_menu
@onready var new_sprite_menu: Window = $new_sprite_menu

@export var Image_holder : PackedScene

func _ready() -> void:
	randomize()
	InputManager.mouse_provider = self
	Controller.new_image_added.connect(create_image_holder)


func create_image_holder(im_name) -> void:
	var image = Controller.get_image(im_name)
	var im = Image_holder.instantiate()
	im.set_image(image)
	im.pinned.connect(move_image_holder)
	
	images.add_child(im)


func move_image_holder(h : Node2D):
	var tran = h.get_transform()
	var pos = h.global_position
	pos = camera.to_local(pos)
	
	if h in images.get_children():
		images.remove_child(h)
		pinned.add_child(h)
		h.set_transform(tran)
		h.position = pos
		
	elif h in pinned.get_children():
		pinned.remove_child(h)
		images.add_child(h)
		h.set_transform(tran)
		h.position = pos
		
		






func _on_new_sprite_menu_about_to_popup() -> void:
	Controller.global_locked += 1
func _on_new_sprite_menu_close_requested() -> void:
	Controller.global_locked -= 1
	new_sprite_menu.hide()
