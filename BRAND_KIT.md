# Laser Tag Arena: Brand Kit

## Palette

Role names match the 3D piece colors in Models.tres so the build panel swatches and the pieces read the same.

| Role | Name | Hex | RGB | Use |
|---|---|---|---|---|
| Paper | Film Cream | #F3E9D2 | 243 233 210 | Text, panel borders |
| Ink | Darkroom Ink | #1B1C20 | 27 28 32 | Panels |
| Deep | Negative Black | #101114 | 16 17 20 | Text fields, deepest background |
| Surface | Slate | #26282E | 38 40 46 | Buttons |
| Surface hover | Slate Light | #33363E | 51 54 62 | Button hover |
| Muted | Ash | #8A8F9A | 138 143 154 | Section labels, hints |
| Accent | Tangerine Stripe | #F08A2E | 240 138 46 | Active state, brand name, caret |
| Wall | Poppy Red | #CC3D38 | 204 61 56 | Wall piece, erase mode |
| Half wall | Sunflower | #EBCC3D | 235 204 61 | Half wall piece |
| Window | Sky Stripe | #40BCEB | 64 188 235 | Window piece |
| Door | Walnut | #8C5929 | 140 89 41 | Door frame piece |

These are estimates built from the Polaroid spectrum stripe. The palette was not sampled from an official Polaroid asset, so Polaroid's own codes may differ slightly. To pull exact values, sample a Polaroid logo or photo with an image color picker and replace the hex values above.

Polaroid is a trademark of its owner. This palette is for the project's own look, not an official Polaroid asset.

## Typography

| Role | Font | License | Where |
|---|---|---|---|
| Interface and body | Orbitron (Regular) | SIL Open Font License | Default theme font (theme.tres) |
| Brand mark and labels | Silkscreen (Regular) | SIL Open Font License | Brand name, section labels, menu title |

Both are square, geometric, retro-futurist faces. Silkscreen is a pixel face, so use it only for short caps labels. Orbitron handles any longer text.

Sizes: body 13, section labels 12, menu title and brand 20. Labels are in all caps.

## Files

- theme.tres: palette and font applied to every control
- fonts/: font files and their license texts
- Scene/Build Area.tscn: per-node overrides for brand, labels and swatches
