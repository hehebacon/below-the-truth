# Editing Chapter 1 map in Godot 4.6

The main scene includes an editor-paintable TileMapLayer and a reusable collidable platform scene.

## Open and paint the cave
1. Open `scenes/main.tscn`.
2. In the Scene tree, expand `EditableMap` and select `EditableDecorations`.
3. In the Inspector, open its Tile Set resource and click **Edit** to see the cave atlas.
4. In the 2D editor, use the TileMap painting tools to paint, erase, and pick the 32x32 cave tiles.

## Tile collision
- The cave TileSet now has a physics layer (collision layer 1, mask 1).
- Every atlas tile has a 32x32 rectangular collision polygon. Painted tiles are solid to the player.
- Use these tiles for solid cave walls, floors, and rock blocks. Do not paint them as purely visual foreground decoration unless you want them to block movement.
- For non-solid decoration, use Polygon2D or Sprite2D nodes instead.

## Add custom solid platforms
1. Find `scenes/editable_platform.tscn` in FileSystem.
2. Drag it into the `EditablePlatforms` node in the Scene tree (or into the 2D viewport).
3. Select the instance and move it with the Move tool. Duplicate it with Ctrl+D.
4. The platform scene includes a StaticBody2D and CollisionShape2D, so it is solid to the player.

## What is visible now

The procedural cave artwork and generated traversal platforms have been disabled. Opening `scenes/main.tscn` should now show a mostly clear workspace instead of the old generated cave. The script still creates the world boundary walls, checkpoints, lower death boundary, and guiding light.

The original starter objects already stored directly in `main.tscn` (such as the starting floor, PlatformA, Terminal, and Ladder) are separate from the procedural map and have been left in place so the starting gameplay setup is not unexpectedly removed.

## Build the new cave

- Paint solid cave walls and floors on `EditableDecorations`.
- Add larger or specially shaped ledges by placing `scenes/editable_platform.tscn` under `EditablePlatforms`.
- Save `main.tscn` after editing. Unlike the old procedural preview, these TileMap and platform edits are stored in the scene.
- The current atlas assigns a full 32x32 collision to every tile, so every painted tile blocks movement. Use it for solid rock only; a later tileset pass can add separate non-solid decorative tiles.
