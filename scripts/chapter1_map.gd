@tool
extends Node2D

# Chapter 1 opening: a vast underground cave, a collapsed impact site,
# and a narrow break in the ceiling where daylight reaches the cavern.
const TILE_SIZE := 32
const MAP_OFFSET := Vector2(-512, 0)

# Each room owns a fixed camera frame. Larger rooms use a smaller zoom value
# so the whole room can be seen without the camera chasing the player.
const CAMERA_CHUNKS: Array[Dictionary] = [
	{"left": -520.0, "right": 500.0, "center_x": -10.0, "center_y": 500.0, "zoom": 0.62, "name": "CAVE ENTRANCE", "difficulty": 1},
	{"left": 500.0, "right": 1350.0, "center_x": 925.0, "center_y": 500.0, "zoom": 0.75, "name": "BROKEN DESCENT", "difficulty": 2},
	{"left": 1350.0, "right": 2250.0, "center_x": 1800.0, "center_y": 490.0, "zoom": 0.71, "name": "LOWER CAVERNS", "difficulty": 2},
	{"left": 2250.0, "right": 3100.0, "center_x": 2675.0, "center_y": 490.0, "zoom": 0.75, "name": "THE DEATH PLACE", "difficulty": 3},
	{"left": 3100.0, "right": 3950.0, "center_x": 3525.0, "center_y": 490.0, "zoom": 0.75, "name": "FRACTURED PASSAGE", "difficulty": 4},
	{"left": 3950.0, "right": 4700.0, "center_x": 4325.0, "center_y": 490.0, "zoom": 0.82, "name": "DEEP ABYSS", "difficulty": 5}
]

func _ready() -> void:
	# In the editor, build a visual preview of the complete chapter so every
	# camera chunk can be inspected together in the 2D viewport.
	# The preview is regenerated when the scene is opened and is not serialized
	# into main.tscn; runtime gameplay continues to build its own world normally.
	if Engine.is_editor_hint():
		_build_complete_world()
		return

	# Keep the map playable even if the scene does not contain a Player node.
	if get_node_or_null("Player") == null:
		var player_scene := load("res://scenes/player.tscn") as PackedScene
		if player_scene:
			var player := player_scene.instantiate()
			player.name = "Player"
			player.position = Vector2(120, 550)
			add_child(player)
	_build_complete_world()
	_configure_camera_bounds()


func _build_complete_world() -> void:
	# The procedural cave artwork and traversal platforms are intentionally
	# disabled. Chapter 1 is now authored in main.tscn with EditableDecorations
	# (TileMapLayer) and EditablePlatforms, so edits persist in the scene.
	# Keep the gameplay support systems that do not define the cave layout.
	_build_world_boundaries()
	_build_checkpoint_system()
	_spawn_guiding_light()


func _configure_camera_bounds() -> void:
	var camera := get_node_or_null("Player/Camera2D") as Camera2D
	if camera:
		# The map script performs the room-to-room camera interpolation itself.
		# Disable built-in smoothing so the two systems do not fight each other.
		camera.position_smoothing_enabled = false
		camera.limit_enabled = false
		camera.offset = Vector2.ZERO


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var player := get_node_or_null("Player") as CharacterBody2D
	var camera := get_node_or_null("Player/Camera2D") as Camera2D
	if player == null or camera == null:
		return

	var active_chunk_index := 0
	for i in range(CAMERA_CHUNKS.size()):
		var chunk: Dictionary = CAMERA_CHUNKS[i]
		if player.global_position.x >= float(chunk["left"]) and player.global_position.x < float(chunk["right"]):
			active_chunk_index = i
			break
		if player.global_position.x >= float(CAMERA_CHUNKS[CAMERA_CHUNKS.size() - 1]["right"]):
			active_chunk_index = CAMERA_CHUNKS.size() - 1
	var active_chunk: Dictionary = CAMERA_CHUNKS[active_chunk_index]

	# Frame the complete chunk: use its full horizontal bounds and the
	# complete cave play-space height, then fit both dimensions to the viewport.
	var chunk_width := float(active_chunk["right"]) - float(active_chunk["left"])
	var chunk_top := -260.0
	var chunk_bottom := 760.0
	var chunk_height := chunk_bottom - chunk_top
	var viewport_size := get_viewport_rect().size
	var safe_size := viewport_size - Vector2(56.0, 56.0)
	var fit_zoom := minf(safe_size.x / chunk_width, safe_size.y / chunk_height)
	fit_zoom = clampf(fit_zoom, 0.12, 1.0)
	var chunk_center := Vector2(
		(float(active_chunk["left"]) + float(active_chunk["right"])) * 0.5,
		(chunk_top + chunk_bottom) * 0.5
	)
	# Smoothly move the camera's WORLD position toward the active room center.
	# Using global_position is important because Camera2D is a child of Player:
	# setting local position directly would counteract the parent transform and
	# can make the room transition appear to snap instead of glide.
	var pan_weight := 1.0 - exp(-delta * 2.2)
	camera.global_position = camera.global_position.lerp(chunk_center, pan_weight)

	# Ease the zoom at the same time, with a slightly slower response so both
	# the camera pan and framing feel like one continuous transition.
	var zoom_target := Vector2.ONE * fit_zoom
	var zoom_weight := 1.0 - exp(-delta * 1.8)
	camera.zoom = camera.zoom.lerp(zoom_target, zoom_weight)
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("update_area"):
		hud.update_area(str(active_chunk["name"]), int(active_chunk["difficulty"]))


func _build_world_boundaries() -> void:
	# Invisible side walls keep the player inside the designed cave route.
	for boundary_x in [-520.0, 4700.0]:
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



func _build_checkpoint_system() -> void:
	# Checkpoints are reusable interactables. Press E while standing nearby.
	_add_checkpoint(Vector2(150, 535), "Checkpoint_Entrance")
	_add_checkpoint(Vector2(3180, 535), "Checkpoint_DeathPlace")

	# Catch falls from pits and platforms without interfering with normal play.
	var death_block := Area2D.new()
	death_block.name = "DeathBlock_LowerBoundary"
	death_block.position = Vector2(2100, 900)
	death_block.collision_layer = 0
	death_block.collision_mask = 1
	death_block.set_script(load("res://scripts/death_block.gd"))
	var death_collision := CollisionShape2D.new()
	var death_shape := RectangleShape2D.new()
	death_shape.size = Vector2(6000, 100)
	death_collision.shape = death_shape
	death_block.add_child(death_collision)
	add_child(death_block)


func _add_checkpoint(world_position: Vector2, checkpoint_name: String) -> void:
	var checkpoint := Area2D.new()
	checkpoint.name = checkpoint_name
	checkpoint.position = world_position
	checkpoint.collision_layer = 4
	checkpoint.collision_mask = 0
	checkpoint.set_script(load("res://scripts/checkpoint.gd"))

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(66, 96)
	collision.shape = shape
	checkpoint.add_child(collision)

	var base := Polygon2D.new()
	base.name = "Base"
	base.polygon = PackedVector2Array([
		Vector2(-28, 43), Vector2(-22, 34), Vector2(22, 34),
		Vector2(28, 43), Vector2(22, 49), Vector2(-22, 49)
	])
	base.color = Color("#39464c")
	checkpoint.add_child(base)

	var pillar := Polygon2D.new()
	pillar.name = "Pillar"
	pillar.polygon = PackedVector2Array([
		Vector2(-8, 35), Vector2(-7, -23), Vector2(7, -23), Vector2(8, 35)
	])
	pillar.color = Color("#71868a")
	checkpoint.add_child(pillar)

	var indicator := Polygon2D.new()
	indicator.name = "Indicator"
	indicator.polygon = PackedVector2Array([
		Vector2(0, -48), Vector2(13, -31), Vector2(0, -15), Vector2(-13, -31)
	])
	indicator.color = Color("#78949a")
	checkpoint.add_child(indicator)

	var glow := Polygon2D.new()
	glow.name = "Glow"
	glow.polygon = PackedVector2Array([
		Vector2(0, -58), Vector2(22, -31), Vector2(0, -4), Vector2(-22, -31)
	])
	glow.color = Color(0.25, 0.85, 0.95, 0.12)
	glow.z_index = -1
	checkpoint.add_child(glow)

	add_child(checkpoint)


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


func _build_deeper_cave_chunks() -> void:
	# Extend the playable cave beyond the first connected chambers.
	var deep_backdrop := Node2D.new()
	deep_backdrop.name = "DeeperCaveBackdrop"
	deep_backdrop.z_index = -8
	add_child(deep_backdrop)

	_add_polygon(deep_backdrop, "DeepChamberWall", PackedVector2Array([
		Vector2(1650, -260), Vector2(4800, -260), Vector2(4800, 720),
		Vector2(1650, 720)
	]), Color("#0a121b"))
	_add_polygon(deep_backdrop, "UpperCavernRidge", PackedVector2Array([
		Vector2(1650, 250), Vector2(1800, 190), Vector2(1980, 225),
		Vector2(2160, 145), Vector2(2350, 205), Vector2(2520, 130),
		Vector2(2700, 185), Vector2(2900, 120), Vector2(3100, 190),
		Vector2(3300, 130), Vector2(3500, 190), Vector2(3700, 115),
		Vector2(3900, 175), Vector2(4100, 120), Vector2(4350, 185),
		Vector2(4550, 130), Vector2(4800, 190), Vector2(4800, 720),
		Vector2(1650, 720)
	]), Color("#172630"))
	_add_line(deep_backdrop, "DeepMineralSeam", PackedVector2Array([
		Vector2(1770, 310), Vector2(1940, 275), Vector2(2110, 300),
		Vector2(2290, 245), Vector2(2470, 280), Vector2(2650, 225),
		Vector2(2840, 260), Vector2(3030, 205), Vector2(3220, 250),
		Vector2(3410, 205), Vector2(3600, 250), Vector2(3790, 195),
		Vector2(3980, 235), Vector2(4170, 185), Vector2(4380, 230)
	]), Color("#63737a", 0.25), 3.0)

	# A continuous lower route connects all new rooms.
	var deep_floor := StaticBody2D.new()
	deep_floor.name = "DeepCaveFloor"
	deep_floor.position = Vector2(3200, 610)
	deep_floor.collision_layer = 1
	deep_floor.collision_mask = 1
	var floor_collision := CollisionShape2D.new()
	var floor_shape := RectangleShape2D.new()
	floor_shape.size = Vector2(3000, 60)
	floor_collision.shape = floor_shape
	deep_floor.add_child(floor_collision)
	add_child(deep_floor)

	var floor_art := Node2D.new()
	floor_art.name = "DeepCaveFloorArt"
	floor_art.z_index = -1
	add_child(floor_art)
	_add_polygon(floor_art, "DeepFloorRock", PackedVector2Array([
		Vector2(1680, 575), Vector2(1900, 563), Vector2(2120, 577),
		Vector2(2340, 564), Vector2(2560, 576), Vector2(2780, 562),
		Vector2(3000, 575), Vector2(3220, 563), Vector2(3440, 576),
		Vector2(3660, 562), Vector2(3880, 575), Vector2(4100, 563),
		Vector2(4320, 576), Vector2(4540, 562), Vector2(4700, 570),
		Vector2(4700, 760), Vector2(1680, 760)
	]), Color("#303b40"))
	_add_polygon(floor_art, "DeepFloorLip", PackedVector2Array([
		Vector2(1680, 575), Vector2(1900, 563), Vector2(2120, 577),
		Vector2(2340, 564), Vector2(2560, 576), Vector2(2780, 562),
		Vector2(3000, 575), Vector2(3220, 563), Vector2(3440, 576),
		Vector2(3660, 562), Vector2(3880, 575), Vector2(4100, 563),
		Vector2(4320, 576), Vector2(4540, 562), Vector2(4700, 570),
		Vector2(4700, 590), Vector2(1680, 595)
	]), Color("#68757a", 0.62))

	# New traversal route: alternating ledges, vertical climbs, and wider rooms.
	_add_platform(Vector2(1870, 445), Vector2(170, 20), Color("#46545b"))
	_add_platform(Vector2(2070, 355), Vector2(150, 20), Color("#46545b"))
	_add_platform(Vector2(2290, 285), Vector2(190, 22), Color("#46545b"))
	_add_platform(Vector2(2470, 430), Vector2(190, 20), Color("#46545b"))
	_add_platform(Vector2(2700, 345), Vector2(170, 22), Color("#46545b"))
	_add_platform(Vector2(2920, 255), Vector2(190, 22), Color("#46545b"))
	_add_platform(Vector2(3150, 445), Vector2(210, 20), Color("#46545b"))
	_add_platform(Vector2(3400, 350), Vector2(180, 22), Color("#46545b"))
	_add_platform(Vector2(3630, 270), Vector2(190, 22), Color("#46545b"))
	_add_platform(Vector2(3850, 430), Vector2(190, 20), Color("#46545b"))
	_add_platform(Vector2(4080, 345), Vector2(180, 22), Color("#46545b"))
	_add_platform(Vector2(4330, 260), Vector2(210, 22), Color("#46545b"))
	_add_ladder(Vector2(2220, 390), 170)
	_add_ladder(Vector2(2840, 390), 180)
	_add_ladder(Vector2(3540, 395), 180)
	_add_ladder(Vector2(4250, 390), 180)

	# Tall mineral formations help distinguish the new chambers visually.
	for i in range(9):
		var x := 1780.0 + float(i) * 330.0
		var base_y := 570.0
		var height := 70.0 + float((i * 47) % 95)
		var crystal := Node2D.new()
		crystal.name = "DeepCrystal_%02d" % i
		crystal.position = Vector2(x, base_y)
		crystal.z_index = -2
		var shard := Polygon2D.new()
		shard.polygon = PackedVector2Array([
			Vector2(-18, 0), Vector2(-12, -height * 0.62),
			Vector2(-4, -height), Vector2(8, -height * 0.72),
			Vector2(17, 0), Vector2(5, -height * 0.12)
		])
		shard.color = Color("#31545a") if i % 2 == 0 else Color("#3c4d61")
		crystal.add_child(shard)
		var glint := Line2D.new()
		glint.points = PackedVector2Array([
			Vector2(-10, -height * 0.58), Vector2(-4, -height * 0.91),
			Vector2(2, -height * 0.66)
		])
		glint.default_color = Color("#8eb7b5", 0.48)
		glint.width = 2.0
		crystal.add_child(glint)
		add_child(crystal)


func _build_death_place() -> void:
	# A silent, abandoned research disaster site. The storytelling is
	# environmental: emergency lighting, damaged equipment and warning marks.
	var area := Node2D.new()
	area.name = "DeathPlace"
	area.z_index = -4
	add_child(area)

	_add_polygon(area, "DeathPlaceShadow", PackedVector2Array([
		Vector2(2240, 565), Vector2(2350, 520), Vector2(2470, 545),
		Vector2(2600, 510), Vector2(2740, 540), Vector2(2880, 505),
		Vector2(3100, 555), Vector2(3100, 720), Vector2(2240, 720)
	]), Color("#171923", 0.92))
	_add_polygon(area, "EmergencyRedGlow", PackedVector2Array([
		Vector2(2290, 520), Vector2(2420, 485), Vector2(2550, 520),
		Vector2(2700, 480), Vector2(2860, 520), Vector2(3010, 490),
		Vector2(3100, 540), Vector2(3100, 590), Vector2(2290, 590)
	]), Color(0.55, 0.12, 0.16, 0.16))

	var title := Label.new()
	title.name = "DeathPlaceTitle"
	title.position = Vector2(2440, 170)
	title.size = Vector2(520, 52)
	title.text = "THE DEATH PLACE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#c77d80"))
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	area.add_child(title)

	var subtitle := Label.new()
	subtitle.position = Vector2(2460, 218)
	subtitle.size = Vector2(480, 28)
	subtitle.text = "RESEARCH SECTOR 04  //  NO SIGNAL"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color", Color("#8c777c"))
	subtitle.add_theme_font_size_override("font_size", 13)
	area.add_child(subtitle)

	# Broken research pylons and a collapsed observation frame.
	for i in range(5):
		var x := 2310.0 + float(i) * 175.0
		var height := 115.0 + float((i * 31) % 65)
		_add_polygon(area, "RuinedPylon_%02d" % i, PackedVector2Array([
			Vector2(x - 18, 570), Vector2(x - 13, 570 - height),
			Vector2(x - 3, 555 - height), Vector2(x + 10, 570 - height * 0.72),
			Vector2(x + 20, 570), Vector2(x + 7, 570)
		]), Color("#34333d"))
		_add_line(area, "PylonWarning_%02d" % i, PackedVector2Array([
			Vector2(x - 10, 570 - height * 0.55), Vector2(x + 10, 570 - height * 0.55)
		]), Color("#a34c55", 0.72), 3.0)

	_add_polygon(area, "CollapsedConsole", PackedVector2Array([
		Vector2(2710, 568), Vector2(2735, 525), Vector2(2800, 535),
		Vector2(2830, 568), Vector2(2810, 585), Vector2(2725, 585)
	]), Color("#42434a"))
	_add_polygon(area, "ConsoleScreen", PackedVector2Array([
		Vector2(2740, 535), Vector2(2795, 540), Vector2(2804, 560),
		Vector2(2735, 556)
	]), Color("#8b343d"))
	_add_line(area, "BrokenCable", PackedVector2Array([
		Vector2(2830, 570), Vector2(2855, 548), Vector2(2870, 570),
		Vector2(2890, 562), Vector2(2910, 575)
	]), Color("#9a7775", 0.75), 4.0)

	# Scattered debris, kept off the main walking line.
	for i in range(8):
		var x := 2260.0 + float(i) * 112.0
		var y := 588.0 - float((i * 17) % 16)
		_add_polygon(area, "Debris_%02d" % i, PackedVector2Array([
			Vector2(x - 18, y), Vector2(x - 5, y - 13),
			Vector2(x + 16, y - 8), Vector2(x + 22, y + 2),
			Vector2(x - 10, y + 5)
		]), Color("#4b4248"))

	_add_line(area, "EmergencyStripe", PackedVector2Array([
		Vector2(2240, 575), Vector2(3100, 575)
	]), Color("#8d3d47", 0.45), 3.0)


func _add_ladder(world_position: Vector2, ladder_height: float) -> void:
	var ladder := Area2D.new()
	ladder.name = "Ladder_%03d" % get_child_count()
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
	platform.name = "Platform_%03d" % get_child_count()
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
