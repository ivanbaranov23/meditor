extends Node
#interprets inputs and passes them to UI/image/etc

enum MODE {
	image = 0
}
var current_mode : MODE = MODE.image

var current_color : Color_selector
var current_tool : Tool = Pen.new() # Tool.new() #
var current_tool_in_use : bool = false

var images : Array[Med_image]
var current_image : String
var current_image_view = 0

signal new_image_added
signal current_image_changed

var global_locked : int = 0

func _ready() -> void:
	pass #create_empty_image("default", 16, 16)


func _process(_delta: float) -> void:
	if (get_current_image() == null) or get_current_image().locked or (global_locked > 0): return
	global_locked = max(0, global_locked)
	
	if Input.is_action_just_pressed("redo"):
		get_current_image().redo()
	elif Input.is_action_just_pressed("undo"):
		get_current_image().undo()
	
	
	if InputManager.check_for_input("layer"):
		_do_layers_input_logic.call_deferred()
	if InputManager.check_for_input("frames"):
		_do_frames_input_logic.call_deferred()
	
	_do_tool_input_logic()

var pre_tool_cell : Base_cell

func _do_layers_input_logic() -> void:
	if InputManager.check_for_input("add"):
		#add layer above current
		get_current_image().add_layer(get_current_image().current_layer + 1)
		InputManager.clear_inputs()
	if InputManager.get_arrow_direction().y != 0:
		
		pass
func _do_frames_input_logic() -> void:
	
	pass
func _do_tool_input_logic() -> void:
	if current_tool == null: return
	if InputManager.mouse_grabbers_number != 0: return
	
	var image : Med_image = get_current_image()
	image.current_holder = current_image_view
	var pos = image.to_local_pixel_pos( InputManager.get_mouse_pos() )
	var mouse_input = InputManager.get_mouse_input()
	var is_inside = image.holders[current_image_view].mouse_inside()
	
	
	if mouse_input == null: return
	if !is_inside and !current_tool.use_outside: return
	if !image.layers[image.current_layer].visible: return
	var can_use : bool = is_inside and !(!current_tool.respect_selection or image.check_selection(pos) )
	
	var tool_delta : Tool.Tool_delta
	
	if mouse_input.just_pressed:
		#start
		print(
			"[controller] tool just pressed. Double: ", mouse_input.double,
			" Is inside: ", is_inside
		)
		current_tool_in_use = true
		pre_tool_cell = image.get_current_cell().duplicate_cell()
		tool_delta = current_tool.on_tool_started(pos, image, mouse_input)
	elif is_inside and !mouse_input.just_released:
		#mid
		tool_delta = current_tool.on_mouse_inside_pressed(pos, image, mouse_input)
	elif mouse_input.just_released:
		#end
		print("[controller] tool just released")
		var td = end_tool_action()
		if td and td.should_back and pre_tool_cell : 
			image.back_current_cell(pre_tool_cell)
	
	if tool_delta:
		
		image.update_current(tool_delta)


func set_color(color : Color) -> void:
	if current_color:
		current_color.set_color(color)
func get_color(ci : Color_selector.Color_info, mi : InputManager.Mouse_input) -> Color:
	if current_color:
		return current_color.get_color(ci, mi)
	return Color.TRANSPARENT

func get_color_from_image(pos : Vector2i) -> Color:
	if get_current_image():
		return get_current_image().get_pixel_in_current(pos)
	return Color.TRANSPARENT
func get_color_info_from_image(pos : Vector2i) -> Color_selector.Color_info:
	if get_current_image():
		
		return Color_selector.Color_info.from(pos, get_current_image().get_pixel_in_current(pos))
	return Color_selector.Color_info.new()

func create_empty_image(n : String, w : int, h : int) -> void:
	images.append(Med_image.new(n, w, h, {}))
	new_image_added.emit(n)
	set_current_image(n, 0)
func create_from_image_file(n :String, im : Image) -> void:
	images.append( Med_image.new(n, im.get_width(), im.get_height(), {
		"cell_factory": Cell_factory_from_image.new(im)
	}))
	#images[-1].force_update = true
	new_image_added.emit(n)
	set_current_image(n, 0)

func add_image(image : Med_image) -> void:
	images.append(image)
	new_image_added.emit(image.name)
	set_current_image(image.name, 0)
	
func make_duplicate(image : Med_image) -> void:
	if image in images:
		new_image_added.emit(image.name)
		set_current_image(image.name, image.holders.size() - 1)
	else:
		print("[controller] request for duplicate failed")
		add_image(image)

func set_current_image(n : String, holder_id : int) -> void:
	if get_current_image(): get_current_image().unselect()
	current_image = n
	current_image_view = holder_id
	if get_current_image(): get_current_image().select(holder_id)
	current_image_changed.emit()
func get_image(na : String):
	for i in images:
		if i.name == na:
			return i
	return null
func get_current_image() -> Med_image:
	return get_image(current_image)



#layer
func selectr_layer_in_current_image(layer_id : int) -> void:
	var i = get_current_image()
	if i: i.select_layer(layer_id)

func set_tool(new_tool : Tool) -> void:
	if current_tool: end_tool_action()
	
	current_tool = new_tool
func end_tool_action() -> Tool.Tool_delta:
	var image : Med_image = get_current_image()
	if image == null: return Tool.Tool_delta.no_backing()
	
	var pos = image.to_local_pixel_pos( InputManager.get_mouse_pos() )
	var mouse_input = InputManager.get_mouse_input()
	
	if current_tool_in_use:
		var tool_delta : Tool.Tool_delta
		tool_delta = current_tool.on_tool_ended(pos, image, mouse_input)
		if tool_delta:
			image.update_current(tool_delta)
		current_tool_in_use = false
		return tool_delta
	return Tool.Tool_delta.no_backing()



#layer rmb menu
enum LAYER_RMB_BUTTONS {
	add_layer,
	duplicate_layer,
	delete_layer,
	
	merge_down,
	
	settings
}
var layer_rmb_menu : PopupMenu
func configure_layer_rmb_menu(rmb_menu : PopupMenu) -> void:
	layer_rmb_menu = rmb_menu
	
	rmb_menu.add_item("add layer", LAYER_RMB_BUTTONS.add_layer)
	rmb_menu.add_item("duplicate", LAYER_RMB_BUTTONS.duplicate_layer)
	rmb_menu.add_item("delete layer", LAYER_RMB_BUTTONS.delete_layer)
	rmb_menu.add_separator()
	rmb_menu.add_item("merge down", LAYER_RMB_BUTTONS.merge_down)
	rmb_menu.add_separator()
	rmb_menu.add_item("layer settings", LAYER_RMB_BUTTONS.settings)
	
	rmb_menu.about_to_popup.connect(on_layer_rmb_menu_about_to_popup)
	rmb_menu.index_pressed.connect(on_layer_rmb_menu_pressed)
func on_layer_rmb_menu_about_to_popup() -> void:
	layer_rmb_menu.set_item_disabled(
		LAYER_RMB_BUTTONS.delete_layer,
		get_current_image().layers.size() < 2
	)
	layer_rmb_menu.set_item_disabled(
		LAYER_RMB_BUTTONS.merge_down,
		get_current_image().layers.size() < 2
	)
func on_layer_rmb_menu_pressed(id : int) -> void:
	var image = get_current_image()
	if image == null: return 
	
	match id:
		LAYER_RMB_BUTTONS.add_layer:
			image.add_layer(get_current_image().current_layer + 1)
		LAYER_RMB_BUTTONS.duplicate_layer:
			image.duplicate_layer()
		LAYER_RMB_BUTTONS.delete_layer:
			image.remove_layer(get_current_image().current_layer)
		
		LAYER_RMB_BUTTONS.merge_down:
			pass
		
		LAYER_RMB_BUTTONS.settings:
			pass
