extends Node2D

# Chapter 1 blockout: TileMapLayer handles repeated environment tiles,
# while StaticBody2D platforms remain individual gameplay objects.
const TILE_SIZE := 32
const MAP_OFFSET := Vector2(-512, 0)

func _ready() -> void:
	_build_tilemap()
	_build_object_platforms()


func _build_tilemap() -> void:
	var image := Image.create(TILE_SIZE * 3, TILE_SIZE, false, Image.FORMAT_RGBA8)
	_paint_tile(image, 0, Color("#27333b"), Color("#394852"), Color("#182229"))
	_paint_tile(image, 1, Color("#35434b"), Color("#53636b"), Color("#202b32"))
	_paint_tile(image, 2, Color("#303b40"), Color("#d39a43"), Color("#1b252b"))

	var atlas_texture := ImageTexture.create_from_image(image)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = atlas_texture
	atlas.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	atlas.create_tile(Vector2i(0, 0))
	atlas.create_tile(Vector2i(1, 0))
	atlas.create_tile(Vector2i(2, 0))

	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	tile_set.add_source(atlas, 0)

	var wall_layer := TileMapLayer.new()
	wall_layer.name = "EnvironmentTiles"
	wall_layer.position = MAP_OFFSET
	wall_layer.z_index = -3
	wall_layer.tile_set = tile_set
	add_child(wall_layer)

	var floor_layer := TileMapLayer.new()
	floor_layer.name = "FloorTiles"
	floor_layer.position = MAP_OFFSET
	floor_layer.z_index = -1
	floor_layer.tile_set = tile_set
	add_child(floor_layer)

	# Repeating 32x32 floor tiles line up with the existing floor collider.
	for x in range(69):
		floor_layer.set_cell(Vector2i(x, 18), 0, Vector2i(1 if x % 5 == 0 else 0, 0))
		floor_layer.set_cell(Vector2i(x, 19), 0, Vector2i(0, 0))

	# Background wall sections: visual only, so they do not block movement.
	for x in range(2, 12):
		for y in range(12, 18):
			wall_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	for x in range(25, 32):
		for y in range(13, 18):
			wall_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	for x in range(43, 51):
		for y in range(12, 18):
			wall_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))

	# Small hazard markers along selected floor sections.
	for x in [16, 17, 38, 39, 56, 57]:
		floor_layer.set_cell(Vector2i(x, 18), 0, Vector2i(2, 0))


func _paint_tile(image: Image, tile_x: int, base: Color, accent: Color, shadow: Color) -> void:
	var start_x := tile_x * TILE_SIZE
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var color := base
			if y < 3 or y > TILE_SIZE - 4:
				color = shadow
			elif x == 0 or x == TILE_SIZE - 1:
				color = shadow
			elif (x + y * 3) % 17 == 0:
				color = accent
			image.set_pixel(start_x + x, y, color)
	# Thin seam and highlight make the tiles readable at game scale.
	for x in range(4, TILE_SIZE - 4):
		image.set_pixel(start_x + x, 5, accent)
		image.set_pixel(start_x + x, TILE_SIZE - 6, shadow)


func _build_object_platforms() -> void:
	_add_platform(Vector2(680, 420), Vector2(160, 20), Color("#46545b"))
	_add_platform(Vector2(1240, 455), Vector2(192, 20), Color("#46545b"))
	_add_platform(Vector2(1510, 390), Vector2(128, 20), Color("#46545b"))


func _add_platform(world_position: Vector2, platform_size: Vector2, platform_color: Color) -> void:
	var platform := StaticBody2D.new()
	platform.name = "ObjectPlatform"
	platform.position = world_position
	platform.collision_layer = 1
	platform.collision_mask = 1

	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = platform_size
	collision.shape = rectangle
	platform.add_child(collision)

	var visual := Polygon2D.new()
	var half := platform_size * 0.5
	visual.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y),
		Vector2(half.x, -half.y),
		Vector2(half.x, half.y),
		Vector2(-half.x, half.y)
	])
	visual.color = platform_color
	platform.add_child(visual)
	add_child(platform)
