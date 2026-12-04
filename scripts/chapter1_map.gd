extends Node2D

# Chapter 1 opening: a vast underground cave, a collapsed impact site,
# and a narrow break in the ceiling where daylight reaches the cavern.
const TILE_SIZE := 32
const MAP_OFFSET := Vector2(-512, 0)

func _ready() -> void:
	_build_cave_backdrop()
	_build_sunlight()
	_build_rock_details()
	_build_painted_cave_floor()
	_build_object_platforms()
	_build_world_boundaries()
	_configure_camera_bounds()
	_spawn_guiding_light()


func _configure_camera_bounds() -> void:
	var camera := get_node_or_null("Player/Camera2D") as Camera2D
	if camera:
		camera.limit_left = -520
		camera.limit_right = 1720
		camera.limit_top = -300
		camera.limit_bottom = 720


func _build_world_boundaries() -> void:
	# Invisible side walls keep the player inside the designed cave route.
	for boundary_x in [-520.0, 1720.0]:
		var wall := StaticBody2D.new()
		wall.name = "WorldBoundary"
		wall.position = Vector2(boundary_x, 250)
		wall.collision_layer = 1
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(40, 1200)
		collision.shape = shape
		wall.add_child(collision)
		add_child(wall)


func _spawn_guiding_light() -> void:
	var light := Node2D.new()
	light.name = "GuidingLight"
	light.set_script(load("res://scripts/guiding_light.gd"))
	light.position = Vector2(120, 500)
	add_child(light)


func _build_cave_backdrop() -> void:
	var backdrop := Node2D.new()
	backdrop.name = "CaveBackdrop"
	backdrop.z_index = -8
	add_child(backdrop)

	_add_polygon(backdrop, "DeepCaveWall", PackedVector2Array([
		Vector2(-700, -260), Vector2(1900, -260), Vector2(1900, 720), Vector2(-700, 720)
	]), Color("#0b111b"))

	# Soft, sweeping cave silhouettes replace the old blocky pixel-art shapes.
	_add_polygon(backdrop, "DistantCavern", PackedVector2Array([
		Vector2(-700, 330), Vector2(-570, 290), Vector2(-440, 310), Vector2(-300, 250),
		Vector2(-160, 285), Vector2(-20, 235), Vector2(130, 280), Vector2(280, 250),
		Vector2(430, 300), Vector2(600, 255), Vector2(780, 300), Vector2(960, 245),
		Vector2(1140, 285), Vector2(1320, 240), Vector2(1510, 290), Vector2(1700, 255),
		Vector2(1900, 300), Vector2(1900, 720), Vector2(-700, 720)
	]), Color("#17232d"))

	_add_polygon(backdrop, "CeilingLeft", PackedVector2Array([
		Vector2(-700, -220), Vector2(-120, -220), Vector2(-105, -130), Vector2(-82, -75),
		Vector2(-112, -12), Vector2(-148, 45), Vector2(-205, 91), Vector2(-270, 119),
		Vector2(-350, 132), Vector2(-435, 113), Vector2(-520, 145), Vector2(-700, 185)
	]), Color("#26323a"))
	_add_polygon(backdrop, "CeilingRight", PackedVector2Array([
		Vector2(360, -220), Vector2(1900, -220), Vector2(1900, 150), Vector2(1740, 128),
		Vector2(1600, 105), Vector2(1460, 138), Vector2(1320, 151), Vector2(1190, 124),
		Vector2(1060, 150), Vector2(930, 135), Vector2(820, 104), Vector2(700, 133),
		Vector2(590, 118), Vector2(490, 142), Vector2(430, 80)
	]), Color("#26323a"))

	# Broad rock shelves and shadow layers give the cavern a hand-painted depth.
	_add_polygon(backdrop, "LeftMidgroundShelf", PackedVector2Array([
		Vector2(-700, 405), Vector2(-600, 365), Vector2(-505, 376), Vector2(-420, 342),
		Vector2(-330, 360), Vector2(-240, 322), Vector2(-150, 350), Vector2(-65, 330),
		Vector2(20, 370), Vector2(95, 355), Vector2(170, 390), Vector2(170, 590),
		Vector2(-700, 590)
	]), Color("#202e38"))
	_add_polygon(backdrop, "RightMidgroundShelf", PackedVector2Array([
		Vector2(500, 390), Vector2(590, 350), Vector2(690, 367), Vector2(790, 325),
		Vector2(900, 350), Vector2(1010, 308), Vector2(1120, 342), Vector2(1230, 315),
		Vector2(1350, 352), Vector2(1470, 320), Vector2(1590, 356), Vector2(1710, 332),
		Vector2(1900, 370), Vector2(1900, 610), Vector2(500, 610)
	]), Color("#1c2933"))

	# Painted mineral seams and soft contour strokes.
	_add_line(backdrop, "LeftRockContour", PackedVector2Array([
		Vector2(-650, 385), Vector2(-530, 348), Vector2(-430, 360), Vector2(-330, 326),
		Vector2(-230, 340), Vector2(-140, 310)
	]), Color("#52616a", 0.32), 3.0)
	_add_line(backdrop, "RightRockContour", PackedVector2Array([
		Vector2(600, 368), Vector2(710, 340), Vector2(820, 300), Vector2(925, 327),
		Vector2(1040, 286), Vector2(1150, 320), Vector2(1270, 292)
	]), Color("#56636b", 0.26), 3.0)

	_add_polygon(backdrop, "ShadowPool", PackedVector2Array([
		Vector2(-700, 565), Vector2(-350, 540), Vector2(-40, 555), Vector2(260, 530),
		Vector2(540, 550), Vector2(850, 525), Vector2(1200, 552), Vector2(1550, 525),
		Vector2(1900, 560), Vector2(1900, 720), Vector2(-700, 720)
	]), Color("#101a24"))


func _build_painted_cave_floor() -> void:
	var floor_art := Node2D.new()
	floor_art.name = "PaintedCaveFloor"
	floor_art.z_index = -1
	add_child(floor_art)

	_add_polygon(floor_art, "FloorRockMass", PackedVector2Array([
		Vector2(-700, 574), Vector2(-560, 568), Vector2(-430, 578), Vector2(-300, 566),
		Vector2(-160, 575), Vector2(-30, 563), Vector2(110, 574), Vector2(250, 562),
		Vector2(390, 575), Vector2(530, 564), Vector2(680, 576), Vector2(830, 563),
		Vector2(980, 576), Vector2(1130, 562), Vector2(1280, 575), Vector2(1430, 562),
		Vector2(1580, 575), Vector2(1740, 563), Vector2(1900, 575), Vector2(1900, 760),
		Vector2(-700, 760)
	]), Color("#303b40"))
	_add_polygon(floor_art, "FloorTopLight", PackedVector2Array([
		Vector2(-700, 574), Vector2(-560, 568), Vector2(-430, 578), Vector2(-300, 566),
		Vector2(-160, 575), Vector2(-30, 563), Vector2(110, 574), Vector2(250, 562),
		Vector2(390, 575), Vector2(530, 564), Vector2(680, 576), Vector2(830, 563),
		Vector2(980, 576), Vector2(1130, 562), Vector2(1280, 575), Vector2(1430, 562),
		Vector2(1580, 575), Vector2(1740, 563), Vector2(1900, 575), Vector2(1900, 592),
		Vector2(-700, 592)
	]), Color("#647078", 0.65))

	# Individual rock faces, painted highlights and cracks.
	for i in range(18):
		var x := -620.0 + float(i) * 145.0
		var y := 620.0 + float((i * 37) % 52)
		var w := 42.0 + float((i * 19) % 34)
		var h := 18.0 + float((i * 13) % 20)
		_add_polygon(floor_art, "LooseStone_%02d" % i, PackedVector2Array([
			Vector2(x - w, y), Vector2(x - w * 0.72, y - h * 0.55),
			Vector2(x - w * 0.18, y - h), Vector2(x + w * 0.48, y - h * 0.78),
			Vector2(x + w, y - h * 0.12), Vector2(x + w * 0.72, y + h * 0.48),
			Vector2(x - w * 0.55, y + h * 0.55)
		]), Color("#46535a"))
		_add_line(floor_art, "StoneHighlight_%02d" % i, PackedVector2Array([
			Vector2(x - w * 0.62, y - h * 0.5), Vector2(x - w * 0.16, y - h * 0.9),
			Vector2(x + w * 0.42, y - h * 0.72)
		]), Color("#879197", 0.42), 2.0)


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
	# Main route: staggered ledges teach the player to jump and use the double jump.
	_add_platform(Vector2(680, 420), Vector2(160, 20), Color("#46545b"))
	_add_platform(Vector2(900, 340), Vector2(176, 22), Color("#46545b"))
	_add_platform(Vector2(1080, 260), Vector2(148, 22), Color("#46545b"))

	# A lower bypass and a higher route reconnect deeper in the cave.
	_add_platform(Vector2(1240, 455), Vector2(192, 20), Color("#46545b"))
	_add_platform(Vector2(1320, 330), Vector2(176, 22), Color("#46545b"))
	_add_platform(Vector2(1510, 390), Vector2(128, 20), Color("#46545b"))
	_add_platform(Vector2(1620, 275), Vector2(168, 22), Color("#46545b"))

	# Vertical connectors make the room playable in both camera directions.
	_add_ladder(Vector2(1045, 365), 190)
	_add_ladder(Vector2(1450, 365), 190)


func _add_ladder(world_position: Vector2, ladder_height: float) -> void:
	var ladder := Area2D.new()
	ladder.name = "CaveLadder"
	ladder.position = world_position
	ladder.collision_layer = 2
	ladder.collision_mask = 0
	ladder.add_to_group("ladders")

	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(38, ladder_height)
	collision.shape = rectangle
	ladder.add_child(collision)

	var rail_left := Polygon2D.new()
	rail_left.name = "LeftRail"
	rail_left.polygon = PackedVector2Array([
		Vector2(-17, -ladder_height * 0.5), Vector2(-11, -ladder_height * 0.5),
		Vector2(-11, ladder_height * 0.5), Vector2(-17, ladder_height * 0.5)
	])
	rail_left.color = Color("#77858a")
	ladder.add_child(rail_left)

	var rail_right := Polygon2D.new()
	rail_right.name = "RightRail"
	rail_right.polygon = PackedVector2Array([
		Vector2(11, -ladder_height * 0.5), Vector2(17, -ladder_height * 0.5),
		Vector2(17, ladder_height * 0.5), Vector2(11, ladder_height * 0.5)
	])
	rail_right.color = Color("#77858a")
	ladder.add_child(rail_right)

	var rung_count := int(ladder_height / 24.0)
	for i in range(rung_count):
		var rung_y := -ladder_height * 0.5 + 12.0 + float(i) * 24.0
		var rung := Polygon2D.new()
		rung.name = "Rung_%02d" % i
		rung.polygon = PackedVector2Array([
			Vector2(-11, rung_y - 2), Vector2(11, rung_y - 2),
			Vector2(11, rung_y + 2), Vector2(-11, rung_y + 2)
		])
		rung.color = Color("#9aa5a5")
		ladder.add_child(rung)

	add_child(ladder)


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
	visual.name = "HandPaintedRockSurface"
	var half := platform_size * 0.5
	visual.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y + 7), Vector2(-half.x + 13, -half.y + 1),
		Vector2(-half.x + 35, -half.y - 2), Vector2(-half.x + 57, -half.y + 2),
		Vector2(-half.x + 79, -half.y - 5), Vector2(-half.x + 104, -half.y - 1),
		Vector2(-half.x + 128, -half.y + 3), Vector2(half.x - 30, -half.y),
		Vector2(half.x - 12, -half.y + 5), Vector2(half.x, -half.y + 11),
		Vector2(half.x - 4, half.y - 3), Vector2(half.x - 25, half.y),
		Vector2(-half.x + 18, half.y - 2), Vector2(-half.x, half.y - 7)
	])
	visual.color = platform_color
	platform.add_child(visual)

	var highlight := Line2D.new()
	highlight.name = "RockTopHighlight"
	highlight.points = PackedVector2Array([
		Vector2(-half.x + 12, -half.y + 3), Vector2(-half.x + 42, -half.y + 1),
		Vector2(-half.x + 67, -half.y + 3), Vector2(-half.x + 96, -half.y - 2),
		Vector2(half.x - 25, -half.y + 3)
	])
	highlight.default_color = Color("#9aa4a5", 0.62)
	highlight.width = 2.5
	highlight.antialiased = true
	platform.add_child(highlight)

	var shadow_face := Polygon2D.new()
	shadow_face.name = "RockUnderside"
	shadow_face.polygon = PackedVector2Array([
		Vector2(-half.x + 8, 2), Vector2(-half.x + 34, 7),
		Vector2(-half.x + 62, 5), Vector2(-half.x + 91, 9),
		Vector2(half.x - 8, 4), Vector2(half.x - 13, half.y - 3),
		Vector2(-half.x + 18, half.y - 2)
	])
	shadow_face.color = Color("#18232b", 0.58)
	platform.add_child(shadow_face)
	add_child(platform)


func _add_polygon(parent: Node2D, node_name: String, points: PackedVector2Array, tint: Color) -> void:
	var polygon := Polygon2D.new()
	polygon.name = node_name
	polygon.polygon = points
	polygon.color = tint
	parent.add_child(polygon)



func _add_line(parent: Node2D, node_name: String, points: PackedVector2Array, tint: Color, line_width: float) -> void:
	var line := Line2D.new()
	line.name = node_name
	line.points = points
	line.default_color = tint
	line.width = line_width
	line.antialiased = true
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	parent.add_child(line)
