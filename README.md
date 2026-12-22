# [Business Name] Laser Tag website

This is a static site for GitHub Pages. It has no server. The arena builder runs in the browser, and its settings come from one file.

## Files

| Path | What it is |
|---|---|
| `index.html` | Home page. |
| `booking.html` | Booking page: session types, how to book, visit details. |
| `map-builder.html` | Map builder page. Introduces the builder and embeds it. |
| `community.html` | Community page: news, events, and player stories (placeholders for now). |
| `assets/css/tokens.css` | Brand values: colours, type sizes, spacing, chamfers. Change brand values here only. |
| `assets/css/base.css` | Layout and element styles for every page. Uses only the values in `tokens.css`. |
| `assets/js/nav.js` | Mobile menu and the current-page marker. Shared by every page. |
| `assets/js/map-builder.js` | Sends visitors home when Quit is pressed inside the embedded builder. Used by `map-builder.html` only. |
| `tools/check-site.py` | Checks the pages for titles, CSP tags, inline code, and broken links. See "Checking the site". |
| `brand/` | Brand kit (`brand-kit.md`), logos, `make-logo.py`, and a component preview (`preview.html`). |
| `fonts/` | The Digital Galaxy font used across the site and the builder. |
| `builder/` | The web build of the arena builder. Do not edit by hand. |
| `builder/config.json` | Piece limits and on/off switches. This is the file you edit. |
| `builder-src/` | The Godot project that makes the builder. |

## Editing the pages

Every page is a plain HTML file. Edit the text inside the tags, and leave the `<head>` and the header and footer markup alone unless you are changing the menu.

- Text in `[square brackets]` is a placeholder. Replace it with the real name, price, address, hours, or contact.
- `[Business Name]` and `[City]` appear on every page. Use Find in Files (or the GitHub search) to change them everywhere.
- To add a page, copy `booking.html`, change the title, description, and main content, and add a link to it in the `<nav>` of every page.
- The menu marks the current page automatically. Do not add `aria-current` by hand.

The Booking page's "Email to book" link points to `mailto:bookings@example.com`. That address is a reserved example domain, so it is a placeholder. Replace it with the real booking address in `booking.html`.

Community has placeholder sections for news, events, and player stories. Replace each placeholder with real content, and only publish player stories with the player's permission.

## Checking the site

Run `python3 tools/check-site.py` from the site root. It needs only Python 3. It checks that every page has a title, a description, and a Content-Security-Policy tag, that no page has inline scripts, styles, or event handlers, and that every local link and anchor resolves. It exits with an error if anything fails.

## Security settings on each page

Each page sets its own Content-Security-Policy in a `<meta>` tag in the `<head>`. Pages do not contain inline scripts or inline styles. If you add a script or stylesheet, put it in `assets/` and load it from there. Inline code will be blocked.

The strict policy is on every page except `map-builder.html`. That page also allows its own `builder/` iframe (`frame-src 'self'`), and the head comment lists each directive. The builder runs in its own document, so it does not need the page's policy loosened.

GitHub Pages cannot set HTTP headers, so `frame-ancestors` cannot be set here. The site cannot stop other sites from framing its pages.

The iframe on `map-builder.html` uses a sandbox. Its flags are `allow-scripts`, `allow-same-origin`, `allow-downloads`, and `allow-forms`. The builder also has a Permissions Policy grant (`allow="focus-without-user-activation"`), which stops Chromium from logging a console error when the builder moves focus. Do not remove either without testing the builder's Save and Import.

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
