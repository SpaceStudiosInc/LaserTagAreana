# [Business Name] Laser Tag website

This is a static site for GitHub Pages. It has no server. The arena builder runs in the browser, and its settings come from one file.

## Files

| Path | What it is |
|---|---|
| `index.html` | The website. Edit the `[placeholders]` here. |
| `builder/` | The web build of the arena builder. Do not edit by hand. |
| `builder/config.json` | Piece limits and on/off switches. This is the file you edit. |
| `builder-src/` | The Godot project that makes the builder. |
| `fonts/` | The Digital Galaxy font used across the site. |

## Changing piece limits

1. Open `builder/config.json` on GitHub.
2. Click the pencil icon.
3. Change the numbers, then click **Commit changes**.

The site picks up the change within a few minutes. Visitors may need to reload the page.

```json
{
  "pieces": {
    "wall":   { "enabled": true, "limit": 999 },
    "door":   { "enabled": true, "limit": 40 },
    "half":   { "enabled": true, "limit": 60 },
    "window": { "enabled": false, "limit": 0 }
  }
}
```

- `enabled` shows or hides a piece in the builder.
- `limit` is the most of that piece a visitor can place, from 0 to 999.
- The keys must stay `wall`, `door`, `half`, and `window`.

If the file has a mistake, the builder shows "Builder settings are damaged" and uses the default limits.

## Turning on the site (first time only)

1. On GitHub, open the repository's **Settings** and go to **Pages**.
2. Under **Build and deployment**, pick **Deploy from a branch**.
3. Choose the `main` branch and the `/ (root)` folder, then save.

The site appears at `https://[your-username].github.io/[repository-name]/` after a minute or two.

## Changing the builder

Open `builder-src/` in Godot 4.7. Then choose **Project > Export**, pick **Web**, and export to `../builder/index.html`. Copy `builder-src/config.json` over `builder/config.json` only if you want to reset the live settings.

Commit the new `builder/` files to the repository.

## Notes

- Saving a map downloads a `.txt` file. Importing opens a file picker. Nothing is stored on the site.
- `builder/index.wasm` is about 40 MB. GitHub accepts files up to 100 MB, but each new export adds another copy to the repository's history.
- The site doesn't use cookies or accounts.
