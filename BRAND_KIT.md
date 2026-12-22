# Laser Tag Arena: Brand Kit

## Palette

Role names match the 3D piece materials, so the build panel swatches and the pieces read the same.

| Role | Name | Hex | Material file |
|---|---|---|---|
| Paper | Film Cream | #F3E9D2 | (UI text, borders) |
| Ink | Darkroom Ink | #1B1C20 | (panels) |
| Deep | Negative Black | #101114 | (text fields) |
| Surface | Slate | #26282E | (buttons) |
| Surface hover | Slate Light | #33363E | (button hover) |
| Muted | Ash | #8A8F9A | (labels, hints) |
| Accent | Tangerine Stripe | #F08A2E | (active state, brand, caret) |
| Wall | Poppy Red | #CC3D38 | materials/wall.tres |
| Half wall | Sunflower | #EBCC3D | materials/half_wall.tres |
| Window | Sky Stripe | #40BCEB | materials/window.tres |
| Door | Walnut | #8C5929 | materials/door.tres |

These are estimates built from the Polaroid spectrum stripe, not sampled from an official Polaroid asset. To get exact values, sample a Polaroid logo or photo with an image color picker and update the hex values here and in the material files.

Polaroid is a trademark of its owner. This palette is for the project's own look.

## Typography

| Role | Font | File |
|---|---|---|
| Interface, labels, brand | Digital Galaxy (Regular) | fonts/DigitalGalaxy-Regular.ttf |

Check the font's license file before publishing. No license was included with the upload.

## Materials

All 3D materials are in `materials/` as editable .tres files. Change a color there and every piece or object using it updates.

- wall, half_wall, window, door: build pieces (also used by Models.tres)
- floor, grid_overlay: ground and grid tiles
- hover_cell, ghost, erase_ghost: placement and erase preview

## UI panels

Panels and buttons use square textures in `ui/` with one chamfered corner (top right). To change the shape, edit the textures or regenerate them. Each texture uses a 14px 9-slice margin, so the corner stays sharp at any size.

## Files

- theme.tres: palette, font, and chamfered panel/button styles
- materials/: 3D materials
- ui/: panel and button textures
- fonts/: font file
- Scene/Build Area.tscn: layout and per-node overrides
- Script/grid_builder.gd: open/close and intro animations

## Current UI theme (temporary)

Dark gray panels (#2B2B2B), white text, white outlines. The palette above is kept for later.

Icons: white versions are in `ui/icons/` (generated from the originals in `ui/Icons/`, which are unchanged).

## Play area

The floor and grid are 400 x 400 units, and the camera can fly across them (limit 190). Blocks can be placed anywhere the cursor hits the floor. To change the size, edit both PlaneMesh sizes in Scene/Build Area.tscn, the uv1_scale in materials/floor.tres and materials/grid_overlay.tres (keep the tile size), and BOUNDS_XZ in Script/grid_builder.gd.

## UI colors

Panels are near-black (#0C0C0C). Buttons are #1C1C1C, with #2C2C2C on hover. Outlines and text are white.

## Grid alignment

GridMap cells are 2 x 2 units. Grid.png draws a line every half tile, so one tile must be 4 units. The floor is a 76 x 76 plane with uv1_scale 19 (76 / 4). Keep the plane size a multiple of 4 and set uv1_scale to size / 4, or the models will drift off the grid lines.
