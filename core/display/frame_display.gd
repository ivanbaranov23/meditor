extends Sprite2D
class_name Frame_display

var image : Med_image
@export var image_frame : int = 0


func display_frame(fr : int) -> void:
	if (fr == image_frame) or (fr == -1):
		texture = ImageTexture.create_from_image(image.get_frame_as_image(image_frame))

func display_frame_all() -> void:
	texture = ImageTexture.create_from_image(image.get_frame_as_image(image_frame))
