extends Node2D

# Chapter 1 opening: a vast underground cave, a collapsed impact site,
# and a narrow break in the ceiling where daylight reaches the cavern.
const TILE_SIZE := 32
const MAP_OFFSET := Vector2(-512, 0)

func _ready() -> void:
	_build_cave_backdrop()
	_build_sunlight()
	_build_rock_details()
	_build_tilemap()
	_build_object_platforms()


func _build_cave_backdrop() -> void:
	var backdrop := Node2D.new()
	backdrop.name = "CaveBackdrop"
	backdrop.z_index = -8
	add_child(backdrop)

	_add_polygon(backdrop, "DeepCaveWall", PackedVector2Array([
		Vector2(-700, -260), Vector2(1900, -260), Vector2(1900, 720),
		Vector2(-700, 720)
	]), Color("#101820"))

	# Uneven ceiling leaves a broken opening above the starting area.
	_add_polygon(backdrop, "CeilingLeft", PackedVector2Array([
		Vector2(-700, -220), Vector2(-120, -220), Vector2(-80, -80),
		Vector2(-145, 25), Vector2(-210, 105), Vector2(-300, 145),
		Vector2(-430, 125), Vector2(-700, 185)
	]), Color("#202c32"))

	_add_polygon(backdrop, "CeilingRight", PackedVector2Array([
		Vector2(360, -220), Vector2(1900, -220), Vector2(1900, 150),
		Vector2(1600, 115), Vector2(1370, 160), Vector2(1130, 125),
		Vector2(920, 165), Vector2(720, 105), Vector2(520, 145),
		Vector2(430, 80)
	]), Color("#202c32"))

	# Far rock layers create depth without covering the playable route.
	_add_polygon(backdrop, "FarRidgeLeft", PackedVector2Array([
		Vector2(-650, 365), Vector2(-490, 300), Vector2(-350, 335),
		Vector2(-220, 275), Vector2(-60, 340), Vector2(90, 300),
		Vector2(250, 365), Vector2(410, 320), Vector2(570, 375),
		Vector2(570, 590), Vector2(-650, 590)
	]), Color("#18242a"))

	_add_polygon(backdrop, "FarRidgeRight", PackedVector2Array([
		Vector2(540, 385), Vector2(710, 325), Vector2(880, 360),
		Vector2(1050, 295), Vector2(1230, 355), Vector2(1400, 305),
		Vector2(1580, 365), Vector2(1900, 320), Vector2(1900, 590),
		Vector2(540, 590)
	]), Color("#18242a"))


func _build_sunlight() -> void:
	var light_group := Node2D.new()
	light_group.name = "SunlightFromCaveOpening"
	light_group.z_index = -6
	add_child(light_group)

	# Soft shafts of daylight entering through the collapsed ceiling.
	_add_polygon(light_group, "SunRayLeft", PackedVector2Array([
		Vector2(-105, -150), Vector2(-45, -150),
		Vector2(155, 565), Vector2(30, 565)
	]), Color(1.0, 0.78, 0.43, 0.075))

	_add_polygon(light_group, "SunRayCenter", PackedVector2Array([
		Vector2(5, -150), Vector2(72, -150),
		Vector2(290, 570), Vector2(145, 570)
	]), Color(1.0, 0.84, 0.58, 0.11))

	_add_polygon(light_group, "SunRayRight", PackedVector2Array([
		Vector2(105, -150), Vector2(155, -150),
		Vector2(430, 490), Vector2(315, 490)
	]), Color(1.0, 0.78, 0.43, 0.06))

	_add_polygon(light_group, "OpeningGlow", PackedVector2Array([
		Vector2(-135, -105), Vector2(375, -105),
		Vector2(300, 25), Vector2(-80, 25)
	]), Color(1.0, 0.79, 0.49, 0.12))


func _build_rock_details() -> void:
	var details := Node2D.new()
	details.name = "CaveRockDetails"
	details.z_index = -2
	add_child(details)

	# Jagged stalactites hanging from the roof around the light opening.
	_add_polygon(details, "StalactiteA", PackedVector2Array([
		Vector2(-365, 120), Vector2(-315, 110), Vector2(-330, 205),
		Vector2(-350, 240), Vector2(-360, 190)
	]), Color("#29373d"))
	_add_polygon(details, "StalactiteB", PackedVector2Array([
		Vector2(520, 125), Vector2(575, 135), Vector2(558, 225),
		Vector2(540, 252), Vector2(530, 190)
	]), Color("#29373d"))
	_add_polygon(details, "StalactiteC", PackedVector2Array([
		Vector2(760, 115), Vector2(815, 125), Vector2(800, 220),
		Vector2(780, 248), Vector2(770, 190)
	]), Color("#29373d"))

	# Rubble and broken stone around the place where the player landed.
	_add_polygon(details, "ImpactRubbleLeft", PackedVector2Array([
		Vector2(-115, 575), Vector2(-70, 535), Vector2(-25, 565),
		Vector2(15, 545), Vector2(65, 575), Vector2(65, 600),
		Vector2(-115, 600)
	]), Color("#3a4548"))
	_add_polygon(details, "ImpactRubbleRight", PackedVector2Array([
		Vector2(190, 580), Vector2(235, 545), Vector2(270, 562),
		Vector2(320, 530), Vector2(365, 575), Vector2(365, 600),
		Vector2(190, 600)
	]), Color("#354146"))

	_add_polygon(details, "BrokenRockOne", PackedVector2Array([
		Vector2(-35, 565), Vector2(-8, 535), Vector2(24, 565),
		Vector2(10, 588), Vector2(-24, 590)
	]), Color("#596064"))
	_add_polygon(details, "BrokenRockTwo", PackedVector2Array([
		Vector2(275, 562), Vector2(300, 540), Vector2(330, 570),
		Vector2(318, 590), Vector2(285, 588)
	]), Color("#596064"))

	# A few stalagmites frame the lower cave without blocking the route.
	_add_polygon(details, "StalagmiteLeft", PackedVector2Array([
		Vector2(-470, 578), Vector2(-440, 475), Vector2(-410, 578)
	]), Color("#26343a"))
	_add_polygon(details, "StalagmiteFar", PackedVector2Array([
		Vector2(1450, 578), Vector2(1490, 455), Vector2(1530, 578)
	]), Color("#26343a"))


func _build_tilemap() -> void:
	var image := Image.create(TILE_SIZE * 3, TILE_SIZE, false, Image.FORMAT_RGBA8)
	_paint_tile(image, 0, Color("#303b40"), Color("#536168"), Color("#1c272d"))
	_paint_tile(image, 1, Color("#39464b"), Color("#637078"), Color("#202b31"))
	_paint_tile(image, 2, Color("#51473b"), Color("#a77c49"), Color("#29251f"))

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
	wall_layer.name = "CaveWallTiles"
	wall_layer.position = MAP_OFFSET
	wall_layer.z_index = -3
	wall_layer.tile_set = tile_set
	add_child(wall_layer)

	var floor_layer := TileMapLayer.new()
	floor_layer.name = "CaveFloorTiles"
	floor_layer.position = MAP_OFFSET
	floor_layer.z_index = -1
	floor_layer.tile_set = tile_set
	add_child(floor_layer)

	# Continuous cave floor aligned with the existing floor collision.
	for x in range(69):
		floor_layer.set_cell(Vector2i(x, 18), 0, Vector2i(1 if x % 4 == 0 else 0, 0))
		floor_layer.set_cell(Vector2i(x, 19), 0, Vector2i(0, 0))

	# Dark cave walls in the distant background.
	for x in range(0, 15):
		for y in range(12, 18):
			wall_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	for x in range(26, 36):
		for y in range(13, 18):
			wall_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	for x in range(45, 58):
		for y in range(12, 18):
			wall_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))


func _paint_tile(image: Image, tile_x: int, base: Color, accent: Color, shadow: Color) -> void:
	var start_x := tile_x * TILE_SIZE
	# Pixel-art base: deliberately use hard-edged clusters, never smooth gradients.
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var color := base
			if y < 4 or y >= TILE_SIZE - 4 or x < 2 or x >= TILE_SIZE - 2:
				color = shadow
			elif ((x / 4) + (y / 4) + tile_x) % 5 == 0:
				color = accent
			image.set_pixel(start_x + x, y, color)

	# Broken strata and small angular mineral highlights.
	for x in range(4, TILE_SIZE - 5, 4):
		image.set_pixel(start_x + x, 6 + ((x / 4) % 3), accent)
		image.set_pixel(start_x + x + 1, 7 + ((x / 4) % 3), accent)
		image.set_pixel(start_x + x, TILE_SIZE - 8, shadow)
	for y in range(10, TILE_SIZE - 8, 6):
		var px := 5 + ((y * 3 + tile_x * 7) % 20)
		image.set_pixel(start_x + px, y, accent)
		image.set_pixel(start_x + px + 1, y, accent)
		image.set_pixel(start_x + px, y + 1, shadow)

	# A few chunky chips make each tile read as hand-placed pixel art.
	var chip_x := 8 + (tile_x * 7) % 12
	image.set_pixel(start_x + chip_x, 13, shadow)
	image.set_pixel(start_x + chip_x + 1, 13, shadow)
	image.set_pixel(start_x + chip_x, 14, accent)


func _build_object_platforms() -> void:
	_add_platform(Vector2(680, 420), Vector2(160, 20), Color("#46545b"))
	_add_platform(Vector2(1240, 455), Vector2(192, 20), Color("#46545b"))
	_add_platform(Vector2(1510, 390), Vector2(128, 20), Color("#46545b"))


func _add_platform(world_position: Vector2, platform_size: Vector2, platform_color: Color) -> void:
	var platform := StaticBody2D.new()
	platform.name = "CaveRockPlatform"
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
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x, half.y), Vector2(-half.x, half.y)
	])
	visual.color = platform_color
	platform.add_child(visual)
	add_child(platform)


func _add_polygon(parent: Node2D, node_name: String, points: PackedVector2Array, tint: Color) -> void:
	var polygon := Polygon2D.new()
	polygon.name = node_name
	polygon.polygon = points
	polygon.color = tint
	parent.add_child(polygon)
