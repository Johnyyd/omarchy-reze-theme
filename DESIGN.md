# Reze Theme Design Language

## Core Idea

**Reze** is a dark atmospheric aesthetic theme inspired by the character Reze from Tatsuki Fujimoto's *Chainsaw Man* (*Reze Arc* / Bomb Devil).

The theme captures Reze's duality: the gentle, charming cafe worker with deep violet hair and pale lavender-white attire, intertwined with the lethal, explosive force of the Soviet assassin and Bomb Devil.

It should feel:

- **atmospheric & deep**: anchored in a rich night void (`#26173E`) and dark slate purple (`#46416A`)
- **crisp & readable**: high-contrast lavender-white text (`#EFECF4`) and warm peach tones (`#F4DCCE`)
- **delicately accented**: sage-green emerald sparks (`#94BA81`) reminiscent of Reze's eyes and cafe bouquets
- **explosive in syntax**: energetic flashes of detonation spark yellow (`#EAE43E`), fuse amber (`#F18902`), and bomb crimson (`#FF003C`)

---

## Visual Voice

The voice of the theme is structured through distinct character elements:

- **Night Void base** (`#26173E`) for depth, contrast, and dark canvas atmosphere
- **Reze Hair Slate Violet** (`#46416A`) for structural borders, title bars, and elevated surfaces
- **Slate Lilac** (`#8B84B8`) for readable accents, labels, and ANSI blue
- **Dark Choker Structure** (`#3E3633`) for raised surfaces, inactive borders, and structural controls
- **Reze Shirt Lavender White** (`#EFECF4`) for primary text, selection fills, and high-visibility readouts
- **Sage Green Eyes** (`#94BA81`) for cursors, success states, and variable definitions
- **Peach Cream** (`#F4DCCE`) for soft foreground, strings, and delicate syntax details
- **Bomb Devil Crimson** (`#FF003C`) for keywords, critical errors, and high-priority alerts
- **Ignition Spark Yellow** (`#EAE43E`) for function names, search matches, and warnings
- **Combustion Fuse Amber** (`#F18902`) for constants, numbers, and warm indicators
- **Lilac Mist** (`#855E8D`) for types, classes, and special syntactic markers

---

## Source Of Truth

`colors.toml` is the canonical palette source for this theme.

That means:

- every documented color value must match `colors.toml`
- derived CSS variables (`colors.css`, `waybar.css`, `gtk.css`) and app-specific configurations must follow `colors.toml`, never invent parallel colors
- ANSI `color0`–`color15` must mirror the semantic roles; Omarchy sends the raw ANSI values to terminals, so a slot that disagrees with its semantic role becomes invisible
- when the palette is modified, `colors.toml` is updated first and `./build.sh` regenerates `colors.css`, `helix.toml`, `neovim.lua`, `obsidian.css`, and the terminal configs. Files not covered by `build.sh` (GTK, Waybar, Walker, Vencord, Zed, Warp, Pi) must be updated by hand

---

## The Primary 15-Color Palette (Bomb Devil Arc)

The core theme is built from the Reze Bomb Devil character roles:

| Hex | Name | Role | Primary Usage |
|---|---|---|---|
| `#26173E` | Night Void | Background / Dark Base | Canvas background, dark panel base |
| `#46416A` | Reze Slate Violet | Structural Accent | Panel borders, headers, elevated surfaces |
| `#3E3633` | Dark Choker | Raised Structure | Inactive borders, elevated cards, panel surfaces |
| `#373739` | Dark Charcoal | Secondary Dark | Stockings/shoes, subtle dark borders |
| `#EFECF4` | Lavender White | Primary Foreground | Main editor & shell text, selection background |
| `#F4DCCE` | Peach Cream | Soft Foreground / Skin | String literals, soft text, skin tone highlights |
| `#94BA81` | Sage Green | Cursor / Eye Emerald | Cursors, selection foreground, variables, success |
| `#554B67` | Elevated Purple | Lighter Void / Structure | Elevated surfaces, fills, borders (not body text; 2.0:1) |
| `#FF003C` | Bomb Crimson | Errors / Keywords | Keywords, control flow, critical alerts, errors |
| `#EAE43E` | Spark Yellow | Functions / Warnings | Function declarations, search matches, warnings |
| `#F18902` | Fuse Amber | Constants / Numbers | Numeric constants, operators, warm badges |
| `#855E8D` | Lilac Mist | Types / Markdown | Type definitions, interfaces, special headings |
| `#FE4646` | Blast Coral | Heat Flare | High-intensity bright accents |
| `#8B84B8` | Slate Lilac | Readable ANSI Blue | Labels, tags, `string.special`, ANSI blue (4.8:1 on Night Void) |
| `#7F8CFF` | Electric Periwinkle | High-Voltage Spark | ANSI bright blue, active link decoration (5.6:1) |
| `#9488AE` | Muted Lilac | Readable Low-Emphasis Text | Comments, dim labels, muted text (5.0:1 on Night Void) |
| `#7FC8C0` | Reze Cyan | ANSI Cyan | ANSI cyan slot `color6` (8.6:1) |
| `#9ADBD1` | Bright Cyan | ANSI Bright Cyan | ANSI bright cyan slot `color14` (10.5:1) |

---

## Reze Café & Florist Nuance Palette (Complementary Accents)

These 10 complementary tones enrich the theme by drawing upon Reze's gentle café employee & florist persona in the early Reze Arc—her cafe apron, flower bouquets, espresso beans, and warm tea cups. They introduce nuanced warmth and syntactic variety while strictly preserving the dark void atmosphere (`#26173E`):

| Hex | Token | Name | Role & Application | Contrast vs `#26173E` |
|---|---|---|---|---|
| `#74A775` | `--sage-green` | Natural Sage | Calm string literals, florist leaves, subtle success states | **5.91:1** (WCAG AA) |
| `#DFE4DE` | `--alabaster-grey` | Alabaster Grey | Softer alternative foreground, blockquotes, secondary text | **12.78:1** (WCAG AAA) |
| `#D2D377` | `--golden-sand` | Golden Sand | Numeric literals, regex tokens, gentle warning highlights | **10.45:1** (WCAG AAA) |
| `#978977` | `--dusty-taupe` | Dusty Taupe | Subtle delimiters, markdown punctuation, soft annotations | **4.83:1** (WCAG AA) |
| `#2B232B` | `--shadow-grey` | Shadow Grey | Elevated cards, peek views, cursorline background, popovers | Dark Base (15% L) |
| `#494655` | `--charcoal` | Slate Charcoal | Inactive tab borders, subtle gutters, inactive selections | Structural Dark |
| `#725641` | `--coffee-bean` | Coffee Bean | Reze cafe coffee, parameters, brown terminal role | **2.45:1** (Accents only; not body text) |
| `#D8CEBF` | `--bone` | Bone Parchment | Type parameters, interface headings, markdown subheadings | **10.59:1** (WCAG AAA) |
| `#454640` | `--charcoal-brown` | Charcoal Olive | Diff deletion background tints, muted terminal gutters | Structural Dark |
| `#305144` | `--pine-teal` | Pine Teal | Diff addition background tints, code tags, forest accents | Deep Accent |

---

## Surface & Border Language

- Panels and bars use dark night-purple (`#26173E`) with subtle translucency (`0.80`–`0.85` opacity).
- Elevated surfaces (cards, peek views, search boxes, tooltips) use Shadow Grey (`#2B232B`) for natural visual depth without breaking the dark night mood.
- Active window borders feature an authentic Reze gradient: `rgba(8B84B8) rgba(855E8Dee) rgba(94BA81cc) 45deg` (Slate Lilac -> Lilac Mist -> Sage Green).
- Inactive window borders use dark choker charcoal (`rgba(3E363399)` or `#494655`) to keep windows distinct without visual noise.
- Cursors use high-visibility sage green (`#94BA81`).
- Selections use high-contrast lavender-white (`#EFECF4`) with dark text (`#26173E`) or sage green text (`#94BA81`).

---

## Contrast & Accessibility

- Contrast ratio between primary text (`#EFECF4`) and background (`#26173E`) is **14.1:1** (exceeding WCAG AAA standards for all text sizes).
- Contrast ratio between alabaster text (`#DFE4DE`) and background (`#26173E`) is **12.78:1** (WCAG AAA compliant).
- Contrast ratio between peach text (`#F4DCCE`) and background (`#26173E`) is **12.53:1** (WCAG AAA compliant).
- Contrast ratio between bone text (`#D8CEBF`) and background (`#26173E`) is **10.59:1** (WCAG AAA compliant).
- Contrast ratio between golden sand (`#D2D377`) and background (`#26173E`) is **10.45:1** (WCAG AAA compliant).
- Contrast ratio between natural sage (`#74A775`) and background (`#26173E`) is **5.91:1** (WCAG AA compliant).
- Selection fill (`#EFECF4`) with dark text (`#26173E`) provides a **14.1:1** contrast ratio.
- `#554B67` (**2.0:1**) is for fills/borders only, not text. Low-emphasis text uses `#9488AE` (**5.0:1**) or `#8B84B8` (**4.8:1**). Dim launcher text uses foreground at 55% opacity (**5.1:1**).
