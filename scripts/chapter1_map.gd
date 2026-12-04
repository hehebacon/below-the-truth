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
		Vector2(-368, 120), Vector2(-352, 120), Vector2(-352, 136),
		Vector2(-344, 136), Vector2(-344, 168), Vector2(-336, 168),
		Vector2(-336, 200), Vector2(-344, 200), Vector2(-344, 224),
		Vector2(-352, 240), Vector2(-360, 224), Vector2(-360, 184),
		Vector2(-368, 184), Vector2(-368, 152)
	]), Color("#29373d"))
	_add_polygon(details, "StalactiteB", PackedVector2Array([
		Vector2(520, 128), Vector2(536, 128), Vector2(536, 144),
		Vector2(552, 144), Vector2(552, 176), Vector2(560, 176),
		Vector2(560, 216), Vector2(552, 216), Vector2(552, 240),
		Vector2(544, 256), Vector2(536, 240), Vector2(536, 200),
		Vector2(528, 200), Vector2(528, 160), Vector2(520, 160)
	]), Color("#29373d"))
	_add_polygon(details, "StalactiteC", PackedVector2Array([
		Vector2(760, 120), Vector2(776, 120), Vector2(776, 136),
		Vector2(792, 136), Vector2(792, 168), Vector2(800, 168),
		Vector2(800, 216), Vector2(792, 216), Vector2(792, 240),
		Vector2(784, 256), Vector2(776, 240), Vector2(776, 192),
		Vector2(768, 192), Vector2(768, 152), Vector2(760, 152)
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
		Vector2(-472, 578), Vector2(-464, 562), Vector2(-464, 538),
		Vector2(-456, 538), Vector2(-456, 514), Vector2(-448, 514),
		Vector2(-448, 490), Vector2(-440, 474), Vector2(-432, 490),
		Vector2(-432, 522), Vector2(-424, 522), Vector2(-424, 554),
		Vector2(-416, 554), Vector2(-416, 578)
	]), Color("#26343a"))
	_add_polygon(details, "StalagmiteFar", PackedVector2Array([
		Vector2(1448, 578), Vector2(1456, 554), Vector2(1464, 554),
		Vector2(1464, 522), Vector2(1472, 522), Vector2(1472, 490),
		Vector2(1480, 490), Vector2(1480, 466), Vector2(1490, 450),
		Vector2(1498, 466), Vector2(1498, 498), Vector2(1506, 498),
		Vector2(1506, 538), Vector2(1514, 538), Vector2(1514, 578)
	]), Color("#26343a"))


func _build_tilemap() -> void:
	var atlas_texture := load("res://assets/cave_tileset.svg") as Texture2D
	if atlas_texture == null:
		push_error("Could not load cave pixel-art tileset.")
		return

	var atlas := TileSetAtlasSource.new()
	atlas.texture = atlas_texture
	atlas.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	for y in range(4):
		for x in range(6):
			atlas.create_tile(Vector2i(x, y))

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

	# Continuous pixel-art cave floor aligned with the existing floor collision.
	for x in range(69):
		var floor_variant := Vector2i(0, 0)
		if x % 7 == 2:
			floor_variant = Vector2i(1, 0)
		elif x % 11 == 5:
			floor_variant = Vector2i(2, 0)
		floor_layer.set_cell(Vector2i(x, 18), 0, floor_variant)
		floor_layer.set_cell(Vector2i(x, 19), 0, Vector2i(0, 1))

	# Darker rock-wall tiles sit behind the playable route.
	for x in range(0, 15):
		for y in range(12, 18):
			wall_layer.set_cell(Vector2i(x, y), 0, Vector2i(0, 1))
	for x in range(26, 36):
		for y in range(13, 18):
			wall_layer.set_cell(Vector2i(x, y), 0, Vector2i(1, 1))
	for x in range(45, 58):
		for y in range(12, 18):
			wall_layer.set_cell(Vector2i(x, y), 0, Vector2i(2, 1))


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
		Vector2(-half.x, -half.y + 8), Vector2(-half.x + 8, -half.y + 8),
		Vector2(-half.x + 8, -half.y), Vector2(-half.x + 24, -half.y),
		Vector2(-half.x + 24, -half.y + 4), Vector2(-half.x + 40, -half.y + 4),
		Vector2(-half.x + 40, -half.y), Vector2(half.x - 24, -half.y),
		Vector2(half.x - 24, -half.y + 8), Vector2(half.x - 8, -half.y + 8),
		Vector2(half.x - 8, -half.y + 4), Vector2(half.x, -half.y + 4),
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
