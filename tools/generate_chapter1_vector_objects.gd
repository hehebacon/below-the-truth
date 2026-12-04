@tool
extends EditorScript

# Converts every independent SVG subpath into its own Polygon2D node.
# The source SVG is preserved. Output is split into one scene per region,
# plus a master scene that instances all four regions.
#
# Run this script from the Godot editor: File > Run.

const SOURCE_SVG := "res://scenes/chapter1_map_vectorized.svg"
const OUTPUT_DIR := "res://scenes/chapter1_vector_parts"
const MASTER_SCENE := "res://scenes/chapter1_vector_objects.tscn"

# Match the placement used by the previous Chapter 1 decoration generator.
const MAP_SCALE := 2.5
const MAP_ORIGIN := Vector2(-512.0, -260.0)

const GROUP_REGEX := "(?s)<g\\b([^>]*)>(.*?)</g>"
const PATH_REGEX := "<path\\b([^>]*)/>"
const ATTRIBUTE_REGEX := "([A-Za-z_:][A-Za-z0-9_:.-]*)=\"([^\"]*)\""
const SUBPATH_REGEX := "M([^M]*)"
const NUMBER_REGEX := "-?\\d+(?:\\.\\d+)?"


func _run() -> void:
	var file := FileAccess.open(SOURCE_SVG, FileAccess.READ)
	if file == null:
		push_error("Cannot open source SVG: " + SOURCE_SVG)
		return

	var svg_text := file.get_as_text()
	file.close()

	var group_regex := RegEx.new()
	var path_regex := RegEx.new()
	var subpath_regex := RegEx.new()
	var number_regex := RegEx.new()
	if group_regex.compile(GROUP_REGEX) != OK \
	or path_regex.compile(PATH_REGEX) != OK \
	or subpath_regex.compile(SUBPATH_REGEX) != OK \
	or number_regex.compile(NUMBER_REGEX) != OK:
		push_error("Could not compile SVG parsing expressions.")
		return

	var dir_error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUTPUT_DIR)
	)
	if dir_error != OK and dir_error != ERR_ALREADY_EXISTS:
		push_error("Could not create output directory: " + str(dir_error))
		return

	var master := Node2D.new()
	master.name = "Chapter1VectorObjects"
	master.position = MAP_ORIGIN
	master.scale = Vector2(MAP_SCALE, MAP_SCALE)

	var total_parts := 0
	var total_paths := 0
	var region_count := 0

	for group_match in group_regex.search_all(svg_text):
		var group_attributes := _parse_attributes(group_match.get_string(1))
		var region_id := str(group_attributes.get("id", "region_%02d" % region_count))
		var region := Node2D.new()
		region.name = _safe_node_name(region_id)
		var region_parts := 0

		for path_match in path_regex.search_all(group_match.get_string(2)):
			var attributes := _parse_attributes(path_match.get_string(1))
			var path_id := str(attributes.get("id", "path_%06d" % total_paths))
			var fill := Color.from_string(str(attributes.get("fill", "#ffffff")), Color.WHITE)
			var path_data := str(attributes.get("d", ""))

			for part_match in subpath_regex.search_all(path_data):
				var coordinates := number_regex.search_all(part_match.get_string(1))
				if coordinates.size() < 6 or coordinates.size() % 2 != 0:
					continue

				var points := PackedVector2Array()
				for i in range(0, coordinates.size(), 2):
					var px := coordinates[i].get_string().to_float()
					var py := coordinates[i + 1].get_string().to_float()
					points.append(Vector2(px, py))

				if points.size() < 3:
					continue

				var polygon := Polygon2D.new()
				polygon.name = "Part_%06d" % total_parts
				polygon.polygon = points
				polygon.color = fill
				polygon.set_meta("source_path", path_id)
				polygon.set_meta("part_index", total_parts)
				region.add_child(polygon)
				polygon.owner = region

				total_parts += 1
				region_parts += 1

			total_paths += 1

		if region_parts > 0:
			var region_scene := PackedScene.new()
			var pack_error := region_scene.pack(region)
			if pack_error != OK:
				push_error("Could not pack region " + region_id + ": " + str(pack_error))
				region.free()
				master.free()
				return

			var region_path := OUTPUT_DIR + "/" + _safe_file_name(region_id) + ".tscn"
			var save_error := ResourceSaver.save(region_scene, region_path)
			if save_error != OK:
				push_error("Could not save " + region_path + ": " + str(save_error))
				region.free()
				master.free()
				return

			var region_instance := region_scene.instantiate()
			master.add_child(region_instance)
			region_instance.owner = master
			region.free()
			region_count += 1
		else:
			region.free()

	var master_scene := PackedScene.new()
	var master_pack_error := master_scene.pack(master)
	if master_pack_error != OK:
		push_error("Could not pack master scene: " + str(master_pack_error))
		master.free()
		return

	var master_save_error := ResourceSaver.save(master_scene, MASTER_SCENE)
	master.free()
	if master_save_error != OK:
		push_error("Could not save master scene: " + str(master_save_error))
		return

	print("SVG vector conversion complete.")
	print("Independent Polygon2D parts: ", total_parts)
	print("Source SVG path elements: ", total_paths)
	print("Region scenes: ", region_count)
	print("Master scene: ", MASTER_SCENE)
	print("Each Part_ node is an independent Polygon2D.")


func _parse_attributes(source: String) -> Dictionary:
	var result: Dictionary = {}
	var attribute_regex := RegEx.new()
	if attribute_regex.compile(ATTRIBUTE_REGEX) != OK:
		return result
	for match_result in attribute_regex.search_all(source):
		result[match_result.get_string(1)] = match_result.get_string(2)
	return result


func _safe_node_name(value: String) -> String:
	var result := value.replace("-", "_").replace(" ", "_")
	return result.validate_node_name()


func _safe_file_name(value: String) -> String:
	return value.to_lower().replace(" ", "_").replace("-", "_")
