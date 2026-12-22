# Laser Tag brand kit

## Brand

The name is [Business Name] Laser Tag. The wordmark reads LASER TAG until the business name is confirmed.

The brand is a dark, outlined, arcade-style look: white lines and text on near-black panels, one chamfered corner, and one typeface.

Source of truth: `assets/css/tokens.css`. Every colour, font size, spacing step, and chamfer value in this document is defined there. The only values not in that file are the logo's own geometry, which lives in `brand/logo.svg`.

## Colour

| Name | Hex | RGB | Role | Use rule |
|---|---|---|---|---|
| Night | #0C0C0C | 12, 12, 12 | Page background, panel fill | Background for text. Never a text colour on Night. |
| Slate | #1C1C1C | 28, 28, 28 | Button fill | Default button fill. Hover uses Slate Hover. |
| Slate Hover | #2C2C2C | 44, 44, 44 | Button hover fill | Hover state of a default button only. |
| Deep Field | #060606 | 6, 6, 6 | Input fill | Form inputs only. |
| Disabled Slate | #0A0A0A | 10, 10, 10 | Disabled button fill | Disabled controls only. |
| Signal | #FFFFFF | 255, 255, 255 | Text, outlines, focus ring, primary button fill | Main foreground colour. |
| Ash | #B5B5B5 | 181, 181, 181 | Secondary text | Navigation, captions, footer, supporting copy. Not for form labels. |
| Placeholder | #A1A1A1 | 161, 161, 161 | Input placeholder text | Placeholder text in inputs only. Never replaces a label. |
| Disabled Text | #6E6E6E | 110, 110, 110 | Disabled labels and outlines | Disabled controls only. |
| Divider | #333333 | 51, 51, 51 | Decorative rules | Non-text rules between sections. Not for input borders or focus rings. |

Every colour above is used. Night, Slate, Slate Hover, Deep Field, Disabled Slate, and Signal are the fills of the builder's UI textures in `builder-src/ui/`. Placeholder and Disabled Text are set in `builder-src/theme.tres`. Ash and Divider are used by the current site (`index.html`) for secondary text and the footer rule.

The Polaroid-spectrum colours in `builder-src/BRAND_KIT.md` are colours of the 3D build pieces. They are not part of this UI palette.

### Contrast

Ratios use the WCAG 2.x relative luminance formula.

| Text | Background | Ratio | Result |
|---|---|---|---|
| Signal | Night | 19.56:1 | Passes AA and AAA |
| Signal | Slate | 17.04:1 | Passes AA and AAA |
| Signal | Slate Hover | 13.97:1 | Passes AA and AAA |
| Night | Signal (primary button) | 19.56:1 | Passes AA and AAA |
| Ash | Night | 9.54:1 | Passes AA and AAA |
| Ash | Slate | 8.31:1 | Passes AA and AAA |
| Signal | Deep Field | 20.26:1 | Passes AA and AAA |
| Placeholder | Deep Field | 7.84:1 | Passes AA and AAA |
| Disabled Text | Disabled Slate | 3.88:1 | Below 4.5:1. Exempt under WCAG because the control is inactive. |

Non-text contrast: the focus ring (Signal on Night) is 19.56:1, above the 3:1 minimum. Divider is decorative and carries no meaning, so it is not held to the 3:1 minimum.

## Typography

Typeface: Digital Galaxy (Regular), file `fonts/DigitalGalaxy-Regular.ttf`. It is used for all text on the site and in the builder. The fallback stack is `monospace`. The `@font-face` rule that loads the file belongs in the stylesheet that first uses it.

**Licence gap.** The font's name table reads "©TimelessType.co. All Rights Reserved" and links to the publisher's website. The file includes no licence text. Before publishing the site, confirm in writing that the owner may serve the font and use it in a logo. The wordmark is outlined from the font, so the same question applies to the logo.

| Role | Size | Line height | Letter spacing | Notes |
|---|---|---|---|---|
| Brand name in header | 20px | 1.5 | 1px | Plain text, no treatment |
| h1 | 40px | 1.5 | 1px | One per page |
| h2 | 24px | 1.5 | 1px | Section headings |
| Body | 16px | 1.5 | 0 | Paragraphs and list items |
| Label | 13px | 1.5 | 0 | Form labels and small captions |
| Button | 16px | 1.5 | 0 | Minimum on web. Builder buttons are 13px. |

Only the Regular weight exists. Set `font-weight: normal` on headings and labels. Do not let the browser apply bold, which synthesises a heavier face the font was not drawn for.

Below 640px wide, h1 drops to 30px. Nothing else changes.

## Shape

- Chamfer: one diagonal cut on the top-right corner of every panel, button, and input. No other corner is cut.
  - Panel: 12px.
  - Button and input: 6px.
- Outline: 2px Signal on panels. 1px Signal on buttons and inputs.
- Border radius: none. Every corner is square except the chamfer.
- Shadows and gradients: none.
- Spacing scale: 4, 8, 12, 16, 24, 32, 48 px. Use only these values for padding, margin, and gaps.
- Minimum control height: 44px.

### Drawing a chamfered outline in CSS

`clip-path` cuts the outline along the diagonal, so draw the outline as two layers:

1. Outer layer: Signal fill, `clip-path` cut at the chamfer size.
2. Inner layer: Night (panel) or Slate (button) fill, inset by the outline width on every side, with `clip-path` cut at the inner chamfer.

The inner chamfer is the outer chamfer minus (2 − √2) × the outline width, which is about 0.59 × the outline width. `tokens.css` already defines both inner chamfers as `--chamfer-panel-inner` and `--chamfer-button-inner`.

The focus ring goes on a wrapper with no `clip-path`. A ring drawn on the clipped element is cut off.

## Components

### Button

- Default: Slate fill, Signal text, 1px Signal outline, 6px top-right chamfer. Text 16px. Padding 12px top and bottom, 16px left and right. Minimum height 44px.
- Hover: Slate Hover fill. Other properties unchanged.
- Focus: 2px Signal ring, 4px offset, on a wrapper. Shown alongside any hover state.
- Pressed: Signal fill, Night text. This matches the pressed state in the builder's theme.
- Disabled: Disabled Slate fill, Disabled Text for label and outline. No hover change. Use `aria-disabled="true"` rather than `disabled` where the reason for the disabled state should be readable, so the control stays in the tab order.
- Primary: Signal fill, Night text, 1px Signal outline, always. Use for the one main action on a page, such as "Book a session". A primary button looks like a pressed default button, so it should be used only for the main action on a page.

### Panel

- Night fill, 2px Signal outline, 12px top-right chamfer, 24px padding.
- Heading inside: h2. Body text inside: Signal or Ash.
- Panels do not nest.

### Link

- Signal text, underlined at all times so links are not identified by colour alone.
- Hover: keep the underline. Add no colour change.
- Focus: 2px Signal ring, 4px offset.
- External links: `rel="noopener noreferrer"`.

### Form field

- Deep Field fill, Signal text, 1px Signal outline, 6px top-right chamfer. Padding 8px top and bottom, 12px left and right.
- Label: Label size (13px), above the field, Signal text. Every input has a visible label.
- Placeholder: Placeholder colour. Placeholder text does not replace the label.
- Focus: 2px Signal ring, 4px offset, on a wrapper.
- Error and success colours are not part of this kit. Add them only when the owner asks for validation states.

## Logo

File: `brand/logo.svg`.

The wordmark is LASER TAG in Digital Galaxy, set as outlined paths with 0.08 em letter-spacing, inside a 2px Signal frame with a 12px top-right chamfer. The frame has 30 units of padding on every side, one quarter of its height. No `<text>` element is used, so the logo does not depend on the font being installed.

`brand/logo-reversed.svg` is the same wordmark in Night, for use on a Signal background.

Regenerate both files with `brand/make-logo.py` from the font file. Do not edit the paths by hand.

- Colours: Signal on Night, or Night on Signal for reversed use. Nothing else.
- Clear space: one quarter of the logo's height on every side, measured from the outside of the frame. Keep this space free of other elements.
- Minimum size: 120px wide on screen. 30mm wide in print.
- Do not add gradients, shadows, or effects.
- Do not stretch or rotate the logo. Scale it proportionally.
- To change the text, run `brand/make-logo.py` with the new text. Changing the text also needs the licence check above.

## Do and don't

Do:
- Use white on near-black. Keep to the colours in the table.
- Use the chamfer on the top-right corner only.
- Read every colour and size from `tokens.css`.
- Label every form input.
- Show a visible focus ring on every interactive element.

Don't:
- Use the Polaroid-spectrum palette in `builder-src/BRAND_KIT.md` for interface colours.
- Add border radius, shadows, gradients, or emoji.
- Use the wordmark on any background other than Night or Signal.
- Use the font in a logo or publish the site before the licence is confirmed.

## Known differences from the builder and the current site

The kit uses the values above. These values in the builder or the current site do not match:

- `builder-src/theme.tres` sets pressed and selected text to #2B2B2B. The kit uses Night, #0C0C0C.
- `builder-src/theme.tres` sets the default font size to 13px. Builder buttons are 13px. The kit uses 16px on the web.
- `builder-src/ui/btn_disabled.png` draws the disabled outline in a semi-transparent light grey. The kit uses Disabled Text, #6E6E6E, for the outline.
- `builder-src/ui/panel.png` fills the panel with Night at 96% opacity. The kit uses solid Night.
- `builder-src/theme.tres` sets a 14px margin on panels. That is the 9-slice stretch margin, not the chamfer. The chamfer measures 12px in `ui/panel.png`.
- `builder-src/BRAND_KIT.md` describes the panel as #2B2B2B in one section and #0C0C0C in another. The textures render #0C0C0C.
- The current site (`index.html`) uses a 16px chamfer on panels, a 6px border radius, Slate panel fill, and a white primary button. Section 3 aligns the site with this kit.
