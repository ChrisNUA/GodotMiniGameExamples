extends TextureRect

signal cleaned_up  #can use for any signals, change mode, games etc..

var is_dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT: #is it the mouse + is is left mouse
		if event.pressed:
			is_dragging = true
			z_index = 10
		else:
			is_dragging = false
			z_index = 0
			_check_drop_zone()  #if the dragging has stopped, did it go into the drop zone? 

	elif event is InputEventMouseMotion and is_dragging: #if its the mouse and dragging = true, snap it
		position = get_parent().get_local_mouse_position() - size * 0.5  #trying to find the middle.

func _check_drop_zone() -> void:
	var drop_zone: Control = get_parent().get_node("DropZone")  
	var item_center: Vector2 = global_position + size * 0.5 

	if drop_zone.get_global_rect().has_point(item_center): #checks the trash bag from the centre, using the above variable
		cleaned_up.emit()
		queue_free()
