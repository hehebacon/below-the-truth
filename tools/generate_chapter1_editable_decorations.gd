@tool
extends EditorScript

# Converts the Chapter 1 traced SVG into a real, cell-editable TileMapLayer.
# Run from Godot: open this script, then choose File > Run (or Ctrl+Shift+X).
#
# The result is written into main.tscn as EditableDecorations. Each 8x8 cell
# uses one of 32 sampled palette colors. This is a decoration layer only:
# collision remains separate in EditableTerrain / the physics scene.
#
# Adjust MAP_SCALE and MAP_ORIGIN if the traced image needs alignment.

const SOURCE_SVG := "res://scenes/chapter1_map_vectorized.svg"
const MAIN_SCENE := "res://scenes/main.tscn"
const TILESET_PATH := "res://resources/chapter1_vector_tileset.tres"

const TILE_SIZE := 8
const MAP_SCALE := 2.5
const MAP_ORIGIN := Vector2(-512.0, -260.0)
const PALETTE_SIZE := 32


func _run() -> void:
	var source_texture := load(SOURCE_SVG) as Texture2D
	if source_texture == null:
		push_error("Could not load " + SOURCE_SVG)
		return

	var source_image := source_texture.get_image()
	if source_image == null or source_image.is_empty():
		push_error("The Chapter 1 SVG did not produce an image.")
		return

	var source_width := source_image.get_width()
	var source_height := source_image.get_height()
	var target_width := maxi(1, roundi(float(source_width) * MAP_SCALE / float(TILE_SIZE)))
	var target_height := maxi(1, roundi(float(source_height) * MAP_SCALE / float(TILE_SIZE)))
	source_image.resize(target_width, target_height, Image.INTERPOLATE_LANCZOS)

	var palette := _build_palette(source_image)
	if palette.is_empty():
		push_error("Could not build a color palette from the vector map.")
		return

	var atlas_image := Image.create(PALETTE_SIZE * TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	for i in range(palette.size()):
		var rect := Rect2i(i * TILE_SIZE, 0, TILE_SIZE, TILE_SIZE)
		atlas_image.fill_rect(rect, palette[i])

	var atlas_texture := ImageTexture.create_from_image(atlas_image)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = atlas_texture
	atlas.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	for i in range(palette.size()):
		atlas.create_tile(Vector2i(i, 0))

	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	tile_set.add_source(atlas, 0)
	tile_set.resource_path = TILESET_PATH

	var packed_scene := load(MAIN_SCENE) as PackedScene
	if packed_scene == null:
		push_error("Could not load " + MAIN_SCENE)
		return

	var root := packed_scene.instantiate()
	var editable_map := root.get_node_or_null("EditableMap") as Node2D
	if editable_map == null:
		editable_map = Node2D.new()
		editable_map.name = "EditableMap"
		root.add_child(editable_map)
		editable_map.owner = root

	var decorations := editable_map.get_node_or_null("EditableDecorations") as TileMapLayer
	if decorations == null:
		decorations = TileMapLayer.new()
		decorations.name = "EditableDecorations"
		editable_map.add_child(decorations)
	decorations.owner = root
	decorations.position = MAP_ORIGIN
	decorations.z_index = -2
	decorations.tile_set = tile_set
	decorations.clear()

	var painted_cells := 0
	for y in range(target_height):
		for x in range(target_width):
			var color := source_image.get_pixel(x, y)
			if color.a < 0.08:
				continue
			var palette_index := _nearest_palette_index(color, palette)
			decorations.set_cell(Vector2i(x, y), 0, Vector2i(palette_index, 0))
			painted_cells += 1

	var absolute_scene_path := ProjectSettings.globalize_path(MAIN_SCENE)
	var backup_path := absolute_scene_path + ".before_vector_decorations"
	if not FileAccess.file_exists(backup_path):
		var backup_error := DirAccess.copy_absolute(absolute_scene_path, backup_path)
		if backup_error != OK:
			push_warning("Could not create scene backup; continuing without it.")

	var tileset_error := ResourceSaver.save(tile_set, TILESET_PATH)
	if tileset_error != OK:
		push_error("Could not save generated TileSet: " + str(tileset_error))
		root.queue_free()
		return

	var output_scene := PackedScene.new()
	var pack_error := output_scene.pack(root)
	if pack_error != OK:
		push_error("Could not pack updated main scene: " + str(pack_error))
		root.queue_free()
		return

	var scene_error := ResourceSaver.save(output_scene, MAIN_SCENE)
	root.queue_free()
	if scene_error != OK:
		push_error("Could not save updated main scene: " + str(scene_error))
		return

	print("Chapter 1 EditableDecorations generated.")
	print("Cells: ", painted_cells, " | Palette colors: ", palette.size())
	print("Tile size: ", TILE_SIZE, " | Map scale: ", MAP_SCALE)
	print("Updated: ", MAIN_SCENE)
	print("Backup: ", backup_path)


func _build_palette(image: Image) -> Array[Color]:
	var counts: Dictionary = {}
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var color := image.get_pixel(x, y)
			if color.a < 0.08:
				continue
			var key := color.to_rgba32()
			counts[key] = int(counts.get(key, 0)) + 1

	var keys: Array = counts.keys()
	keys.sort_custom(func(a: int, b: int) -> bool: return int(counts[a]) > int(counts[b]))

	var result: Array[Color] = []
	for i in range(mini(PALETTE_SIZE, keys.size())):
		var packed := int(keys[i])
		var r := float((packed >> 24) & 0xff) / 255.0
		var g := float((packed >> 16) & 0xff) / 255.0
		var b := float((packed >> 8) & 0xff) / 255.0
		var a := float(packed & 0xff) / 255.0
		result.append(Color(r, g, b, a))
	return result


func _nearest_palette_index(color: Color, palette: Array[Color]) -> int:
	var best_index := 0
	var best_distance := INF
	for i in range(palette.size()):
		var candidate := palette[i]
		var dr := color.r - candidate.r
		var dg := color.g - candidate.g
		var db := color.b - candidate.b
		var distance := dr * dr + dg * dg + db * db
		if distance < best_distance:
			best_distance = distance
			best_index = i
	return best_index
