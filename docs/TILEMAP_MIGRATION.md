# Godot TileMap migration — Chapter 1

This project uses Godot 4.6. The editor-facing TileMap workflow is implemented with **TileMapLayer** nodes (Godot 4's layer-based replacement for the older TileMap node).

## Scene structure

Open `scenes/main.tscn` and expand:

```text
Main
└── EditableMap
    ├── EditableTerrain       # solid terrain; atlas row 0 has collision
    └── EditableDecorations   # visual details; atlas rows 1–3 have no collision
```

Both layers use `resources/cave_tileset.tres` and the 32×32 atlas in `assets/cave_tileset.svg`.

## Painting

1. Select `EditableTerrain` to paint walkable rock, ledges, and cave walls.
2. Select `EditableDecorations` to paint cracks, loose rocks, and surface details.
3. In the TileMap panel, choose the atlas source and a 32×32 cell.
4. Keep terrain tiles on row 0 when you need collision. Rows 1–3 are intentionally non-solid so decorative tiles do not block the player.
5. Use the scene's grid and camera to work chunk by chunk; the camera regions are defined in `scripts/chapter1_map.gd`.

## Important transition note

The old `Floor` and `PlatformA` StaticBody2D nodes are deliberately retained as a temporary safety floor while the map is being repainted into TileMap cells. Do not delete them until you have painted the replacement terrain and tested the player collision across every chunk. Once the new terrain is complete, remove those legacy nodes and any duplicate collision they create.

The SVG map reference remains in `assets/chapter1_map.svg`; the editable vector trace is in `scenes/chapter1_map_vectorized.svg`. They are references, not automatically converted TileMap cells.
