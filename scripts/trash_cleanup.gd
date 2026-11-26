extends Control

#declaring our signals, start the radio broadcast...
signal trash_cleaned(remaining: int)
signal minigame_completed

@export var trash_count: int = 8
@export var trash_scene: PackedScene = preload("res://scenes/trash_item.tscn")
@export var spawn_margin: float = 48.0

@onready var drop_zone: Panel = $DropZone
@onready var drop_label: Label = $DropZone/DropLabel
@onready var status_label: Label = $StatusLabel

var remaining_trash: int = 0

func _ready() -> void:
	spawn_all_trash()

func spawn_all_trash() -> void:
	remaining_trash = trash_count
	drop_label.text = "Drop here"
	update_ui()

	var view_size: Vector2 = get_viewport_rect().size
	var drop_rect: Rect2 = drop_zone.get_global_rect().grow(32.0) #gets drop area panel + grows by 32 pixels
	
#using a 4loop just like our UE5 version.
	for i in range(trash_count):
		var item: TextureRect = trash_scene.instantiate() #loops and adds our lovely green bags into scene
		add_child(item)
		item.position = pick_spawn_position(view_size, drop_rect, item.size) #passes all info we need to use in func
		item.rotation_degrees = randf_range(-62.0, 25.0)
		item.cleaned_up.connect(_on_trash_cleaned_up)

func _on_trash_cleaned_up() -> void:
	remaining_trash -= 1
	trash_cleaned.emit(remaining_trash)
	update_ui()

	
	if remaining_trash <= 0:
		drop_label.text = "Level Complete"
		minigame_completed.emit() #Can use for juice later

func pick_spawn_position(view_size: Vector2, avoid_rect: Rect2, item_size: Vector2) -> Vector2:
	for attempt in range(20): #tries 20 times you find a position, prevents infinite loops
		var pos := Vector2(
			#the reason we have some margins here is prevent off screen spawning
			randf_range(spawn_margin, view_size.x - spawn_margin - item_size.x), #48, viewport size - 48 - plastic bag size 
			randf_range(spawn_margin, view_size.y - spawn_margin - item_size.y)
		)
		if not avoid_rect.has_point(pos + item_size * 0.5): #check if we spawn inside the drop zone, if not SPAWN!
			return pos
	return Vector2(spawn_margin, spawn_margin) #failsafe, if all positions land inside the middle(unlikely)

func update_ui() -> void:
	if remaining_trash > 0:
		status_label.text = "Trash Remaining: %d" % remaining_trash
	else:
		status_label.text = "Clean Up Complete!"
