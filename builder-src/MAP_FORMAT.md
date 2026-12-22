# Map files

Maps save as plain text in `.txt` files in the game's maps folder. The "Open maps folder" button in the menu opens it. Copy a map file in there and it appears in the Load list.

## Format

```
# comments start with #
LTA1
origin -3 -2
size 4 3
O W0 W0 O
D1 O  O  H2
O S3 S3 O
```

- `LTA1` is the format header and must come first.
- `origin x z` is the tile at the top-left corner of the grid.
- `size w h` is the width and height in tiles.
- Each of the next `h` lines is one row of `w` tiles. Row 1 is z = origin z, and column 1 is x = origin x.

## Tile codes

| Code | Piece |
|---|---|
| `O` | Blank |
| `W` | Wall |
| `D` | Door frame |
| `S` | Short wall (half wall) |
| `H` | Hole / window |

The digit after a letter is the side the piece faces: `0` Front, `1` Right, `2` Back, `3` Left. `W` alone means side 0.

The builder shows each tile's number (x, z) and its code in the bottom-right corner as you hover.

Older `.json` maps still load.
