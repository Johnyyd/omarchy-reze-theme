# Omarchy Reze Theme

Reze is a dark atmospheric Omarchy theme inspired by Tatsuki Fujimoto's *Chainsaw Man* (*Reze Arc*), featuring iconic Reze slate violet hair, crisp lavender-white, sage green, and vivid bomb crimson/spark yellow accents against a deep dark purple void (`#26173E`). Rounded glass surfaces with glowing chromatic borders and luminous UI treatments capture the delicate yet explosive atmosphere of the Bomb Devil.

## Preview

![Reze preview](preview.png)

## Install

### Option 1: Complete local install (Recommended)
For a complete install with automatic backups, Lua configs, VS Code theme extension synchronization, transparent + frosted-glass blur window rules, and a clean uninstall path, run:

```bash
./install.sh
```

- Installs Reze as a user-owned Omarchy theme, including `hyprland.lua`, `gum_env.lua`, `neovim.lua`, and `helix.toml`.
- Configures Kitty, Alacritty, Ghostty, and Foot with transparent backgrounds (`0.80`) plus blur (`background_blur`, `blur`, `background-blur`, `window.blur`, foot `blur=yes`); ships Warp colors in `warp.yaml` without changing Warp opacity.
- Configures Hyprland with chromatic border gradients (`#8B84B8` -> `#855E8D` -> `#94BA81`), frosted-glass blur, and transparency rules for VS Code, Cursor, and VSCodium.
- Automatically generates and synchronizes the rich Reze color theme extension for VS Code / Cursor.
- Backs up the previous theme, wallpaper, Waybar, Cliamp, and editor settings. `./uninstall.sh` restores all of them.
- Installs the terminal templates in `~/.config/omarchy/themed/`. Those templates are global, so while Reze is installed they also set the `0.80` terminal opacity and blur for other Omarchy themes. `./uninstall.sh` restores the previous templates.

Restore previous configuration at any time with:

```bash
./uninstall.sh
```

### Option 2: Standard Omarchy installer
To install directly from the remote git repository:

```bash
omarchy-theme-install https://github.com/Johnyyd/omarchy-reze-theme
```

Omarchy treats repository-installed themes as untrusted and will not stage their Lua
files. Option 2 still gets the correct palette, shell, generated `vscode-theme.json`,
and terminal/Helix configs, but not the custom `hyprland.lua` transparency rules or
the Waybar/Cliamp changes. Use Option 1 if you want those.

## What's Included

- **Hyprland Window Rules**: Window transparency rules (`0.80` active, `0.75` inactive) for VS Code, Cursor, VSCodium, Antigravity IDE, GitHub Desktop, Obsidian, Zed, Discord, Slack, Telegram, Spotify, and Nautilus, plus frosted-glass `decoration.blur` (matches Omarchy Glassy: `size 4`, `passes 2`, `brightness 0.75`, `vibrancy 0.35`) applied to every see-through window.
- **Terminals**: Frosted-glass transparent background configurations (`0.80` opacity, blur enabled) for Kitty, Alacritty, Ghostty, and Foot; Warp colors in `warp.yaml` (opacity unchanged). Blur needs a transparent background plus a compositor with blur support (Hyprland `decoration.blur`, `ext-background-effect-v1`).
- **TUIs & Monitors**: Native transparent terminal backgrounds for `btop` (`main_bg=""`), `helix` (`ui.background={}`), and `neovim`. Custom meter gradients and audio waveforms in `btop` and `cava`.
- **VS Code / Cursor / VSCodium**: Full multi-color syntax highlighting (`vscode-theme.json`) covering TextMate scopes and semantic tokens:
  - **Keywords & Control Flow**: `#FF003C` (Bomb Devil Crimson) & `#FE4646` (Blast Coral)
  - **Functions & Methods**: `#EAE43E` (Detonation Spark Yellow)
  - **Types & Interfaces**: `#855E8D` & `#D4B8E0` (Lilac Mist)
  - **Strings**: `#74A775` (Natural Sage Green)
  - **Numbers & Regex**: `#D2D377` (Golden Sand)
  - **Parameters & Headings**: `#D8CEBF` (Bone Parchment)
  - **Constants & Operators**: `#F18902` (Combustion Fuse Amber) & `#FE4646` (Blast Coral)
  - **Comments & Documentation**: `#9488AE` (Muted Lilac, 5.0:1)
- **Obsidian**: Complete dark Reze theme (`obsidian.css`) with H1–H6 semantic gradients, natural sage code blocks, golden sand numbers, pine teal tags, and warm alabaster quotes.
- **Zed Editor**: Native Reze color scheme (`aether.zed.json`) with tuned dark surfaces, tabs, active lines, and syntax scopes.
- **Neovim & Helix**: Integrated configurations for Neovim (`aether.nvim` v3 with LazyVim) and Helix (`helix.toml`).
- **Fastfetch**: Custom Reze logo (`fastfetch-logo.png`) with slate violet, lilac, and spark yellow color accents (`fastfetch.jsonc`).
- **Desktop Integrations**: Styled layouts for Waybar, Mako, Walker, SwayOSD, and Hyprlock.
- **Vencord Theme**: Standalone [Vencord theme](vencord.theme.css) with custom layered treatment for Discord.

### Fastfetch Theme Setup

Apply the Reze logo and color scheme to Fastfetch:

```bash
./install-fastfetch-logo.sh
```

To restore your previous Fastfetch configuration or system default:

```bash
./uninstall-fastfetch-logo.sh
```

## Wallpapers

### Static Wallpapers

<table>
  <tr>
    <td><img src="backgrounds/reze-1.jpg" width="220" alt="Reze 01"></td>
    <td><img src="backgrounds/reze-2.jpg" width="220" alt="Reze 02"></td>
    <td><img src="backgrounds/reze-3.jpg" width="220" alt="Reze 03"></td>
  </tr>
  <tr>
    <td><img src="backgrounds/reze-4.jpg" width="220" alt="Reze 04"></td>
    <td><img src="backgrounds/reze-5.jpg" width="220" alt="Reze 05"></td>
    <td><img src="backgrounds/reze-6.jpg" width="220" alt="Reze 06"></td>
  </tr>
  <tr>
    <td><img src="backgrounds/reze-7.jpg" width="220" alt="Reze 07"></td>
    <td><img src="backgrounds/reze-8.jpg" width="220" alt="Reze 08"></td>
    <td><img src="backgrounds/reze-9.jpg" width="220" alt="Reze 09"></td>
  </tr>
  <tr>
    <td><img src="backgrounds/reze-10.jpg" width="220" alt="Reze 10"></td>
    <td><img src="backgrounds/reze-11.jpg" width="220" alt="Reze 11"></td>
    <td><img src="backgrounds/reze-12.jpg" width="220" alt="Reze 12"></td>
  </tr>
</table>

### Live Wallpapers (.mp4)

The theme bundles 5 animated video loops located in `backgrounds/`:

- `reze-chainsaw-man-1-moewalls-com.mp4` (Chainsaw Man Reze Loop 1)
- `reze-chainsaw-man-moewalls-com.mp4` (Reze Cafe Aesthetic Loop)
- `reze-bomb-devil-chainsaw-man-moewalls-com.mp4` (Bomb Devil Transformation)
- `reze-rainy-night-chainsaw-man-moewalls-com.mp4` (Reze Rainy Night Atmosphere)
- `reze-sunset-serenity-chainsaw-man-moewalls-com.mp4` (Sunset Serenity)

These looping video wallpapers are directly compatible with the [Omarchy Live Wallpaper plugin](https://github.com/yesheytenzin/live-wallpaper) and `mpvpaper`. Once the plugin is installed:
1. Open **Style → Background** (or double-click an empty area on your desktop).
2. Select any video preview to start playback immediately.

## Requirements

- Omarchy 4.0 (Quattro) for native shell and Hyprland Lua treatment
- `Yaru-purple` (or `Yaru-sage`) icon theme
- Optional animated-wallpaper renderer (`mpvpaper` or Omarchy Live Wallpaper plugin) for the bundled MP4 loops
