extends Node2D

# In-game, drag-and-drop level editor. F6 toggles the editor.
var map_root: Node2D
var enabled := false
var adding_platform := false
var snap_enabled := true
var grid_size := 16.0
var selected: Node2D
var dragging := false
var drag_offset := Vector2.ZERO
var player_was_processing := true
var chunk_index := 0

var status_label: Label
var snap_button: Button
var editor_layer: CanvasLayer


func _ready() -> void:
	_build_toolbar()
	set_process_unhandled_input(true)
	visible = true
	_refresh_status()


func _build_toolbar() -> void:
	editor_layer = CanvasLayer.new()
	editor_layer.name = "MapEditorUI"
	editor_layer.layer = 30
	add_child(editor_layer)

	var panel := PanelContainer.new()
	panel.name = "Toolbar"
	panel.position = Vector2(12, 12)
	panel.custom_minimum_size = Vector2(210, 0)
	editor_layer.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)

	var title := Label.new()
	title.text = "MAP EDITOR  |  F6"
	title.add_theme_font_size_override("font_size", 16)
	column.add_child(title)

	status_label = Label.new()
	status_label.text = "Editor OFF"
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status_label)

	var add_button := Button.new()
	add_button.text = "Add platform"
	add_button.pressed.connect(_on_add_pressed)
	column.add_child(add_button)

	var delete_button := Button.new()
	delete_button.text = "Delete selected"
	delete_button.pressed.connect(_on_delete_pressed)
	column.add_child(delete_button)

	snap_button = Button.new()
	snap_button.text = "Grid snap: ON"
	snap_button.pressed.connect(_on_snap_pressed)
	column.add_child(snap_button)

	var save_button := Button.new()
	save_button.text = "Save Map"
	save_button.pressed.connect(_on_save_pressed)
	column.add_child(save_button)

	var previous_button := Button.new()
	previous_button.text = "Previous chunk"
	previous_button.pressed.connect(_on_previous_chunk)
	column.add_child(previous_button)

	var next_button := Button.new()
	next_button.text = "Next chunk"
	next_button.pressed.connect(_on_next_chunk)
	column.add_child(next_button)

	var help := Label.new()
	help.text = "F6: toggle editor\nClick: select  |  Drag: move\nAdd platform, then click in world\nGrid: 16 px"
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(help)
	panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F6:
		_set_enabled(not enabled)
		get_viewport().set_input_as_handled()
		return

	if not enabled:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var world_position := get_global_mouse_position()
			if adding_platform:
				_add_platform_at(world_position)
			else:
				_select_at(world_position)
				if selected != null:
					dragging = true
					drag_offset = selected.global_position - world_position
			get_viewport().set_input_as_handled()
		else:
			dragging = false
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and dragging and selected != null:
		var target := get_global_mouse_position() + drag_offset
		selected.global_position = _snap_position(target)
		queue_redraw()
		get_viewport().set_input_as_handled()


func _set_enabled(value: bool) -> void:
	enabled = value
	var panel := editor_layer.get_node("Toolbar") as Control
	panel.visible = enabled
	adding_platform = false
	dragging = false
	if map_root != null:
		var player := map_root.get_node_or_null("Player")
		if player:
			if enabled:
				player_was_processing = player.is_physics_processing()
				player.set_physics_process(false)
			else:
				player.set_physics_process(player_was_processing)
	_refresh_status()
	queue_redraw()


func _add_platform_at(world_position: Vector2) -> void:
	if map_root == null:
		return
	map_root.call("_add_platform", _snap_position(world_position), Vector2(180, 22), Color("#53636a"))
	var objects := get_tree().get_nodes_in_group("editable_map_objects")
	if not objects.is_empty():
		selected = objects[objects.size() - 1] as Node2D
	adding_platform = false
	_refresh_status()
	queue_redraw()


func _select_at(world_position: Vector2) -> void:
	selected = null
	var objects := get_tree().get_nodes_in_group("editable_map_objects")
	for i in range(objects.size() - 1, -1, -1):
		var node := objects[i] as Node2D
		if node == null or node.is_queued_for_deletion():
			continue
		var collision := node.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if collision == null or not collision.shape is RectangleShape2D:
			continue
		var rectangle := collision.shape as RectangleShape2D
		var local_point := node.to_local(world_position)
		var half_size := rectangle.size * node.scale.abs() * 0.5
		if absf(local_point.x) <= half_size.x and absf(local_point.y) <= half_size.y:
			selected = node
			break
	_refresh_status()
	queue_redraw()


func _snap_position(value: Vector2) -> Vector2:
	if not snap_enabled:
		return value
	return Vector2(
		round(value.x / grid_size) * grid_size,
		round(value.y / grid_size) * grid_size
	)


func _on_add_pressed() -> void:
	if not enabled:
		return
	adding_platform = true
	selected = null
	_refresh_status()


func _on_delete_pressed() -> void:
	if selected != null:
		selected.queue_free()
		selected = null
	_refresh_status()
	queue_redraw()


func _on_snap_pressed() -> void:
	snap_enabled = not snap_enabled
	snap_button.text = "Grid snap: " + ("ON" if snap_enabled else "OFF")
	_refresh_status()


func _on_save_pressed() -> void:
	if map_root == null:
		return
	var entries: Array = []
	for item in get_tree().get_nodes_in_group("editable_map_objects"):
		var node := item as Node2D
		if node == null or node.is_queued_for_deletion():
			continue
		var collision := node.get_node_or_null("CollisionShape2D") as CollisionShape2D
		var size := Vector2(180, 20)
		if collision != null and collision.shape is RectangleShape2D:
			size = (collision.shape as RectangleShape2D).size
		entries.append({
			"kind": "ladder" if node is Area2D else "platform",
			"position": [node.position.x, node.position.y],
			"scale": [node.scale.x, node.scale.y],
			"size": [size.x, size.y]
		})
	if map_root.has_method("save_map_layout") and map_root.call("save_map_layout", entries):
		status_label.text = "Saved! " + str(entries.size()) + " objects"
	else:
		status_label.text = "Save failed — check Output"


func _on_previous_chunk() -> void:
	chunk_index = maxi(0, chunk_index - 1)
	_focus_chunk()


func _on_next_chunk() -> void:
	chunk_index = mini(5, chunk_index + 1)
	_focus_chunk()


func _focus_chunk() -> void:
	if map_root == null:
		return
	var centers := [-10.0, 925.0, 1800.0, 2675.0, 3525.0, 4325.0]
	var player := map_root.get_node_or_null("Player") as CharacterBody2D
	if player:
		player.global_position = Vector2(centers[chunk_index], 540.0)
		player.velocity = Vector2.ZERO
	_refresh_status()


func _refresh_status() -> void:
	if status_label == null:
		return
	if not enabled:
		status_label.text = "Editor OFF"
	elif adding_platform:
		status_label.text = "ADD MODE — click in the level"
	elif selected != null:
		status_label.text = "Selected: " + selected.name + "\nDrag to move it"
	else:
		status_label.text = "Chunk " + str(chunk_index + 1) + " / 6\nClick an object to select"


func _draw() -> void:
	if not enabled or selected == null or not is_instance_valid(selected):
		return
	var collision := selected.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision == null or not collision.shape is RectangleShape2D:
		return
	var size := (collision.shape as RectangleShape2D).size * selected.scale.abs()
	var local_center := to_local(selected.global_position)
	draw_rect(Rect2(local_center - size * 0.5, size), Color("#5ee7ff"), false, 3.0)
