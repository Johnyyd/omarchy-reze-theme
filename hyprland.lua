local active_border_color = { colors = { "rgba(8B84B8ff)", "rgba(855E8Dee)", "rgba(94BA81cc)" }, angle = 45 }
local inactive_border_color = "rgba(3E363399)"

-- Colour and corner rounding belong to the theme. Gaps and border size stay
-- under the user's Hyprland configuration.
hl.config({
  general = {
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },
  },

  decoration = {
    rounding = 12,

    -- Frosted-glass blur behind transparent windows: terminals at 0.80
    -- opacity, transparent apps, and shell surfaces. Values match Omarchy's
    -- Glassy mode (default.hypr.glass); blur only shows on see-through areas.
    blur = {
      enabled = true,
      size = 4,
      passes = 2,
      new_optimizations = true,
      xray = false,
      contrast = 1.0,
      brightness = 0.75,
      noise = 0.01,
      vibrancy = 0.35,
      vibrancy_darkness = 0.35,
      popups = true,
      special = true,
    },
  },

  group = {
    col = {
      border_active = active_border_color,
      border_inactive = inactive_border_color,
    },
  },
})

-- Transparent background (80% active, 75% inactive) for GUI apps & IDEs.
-- o.transparent_window tags these windows so Omarchy's Appearance > Windows >
-- Window Opacity toggle can still make them opaque or glassy.
local transparent_apps = {
  "code", "Code", "code-url-handler", "com.microsoft.VSCode", "com.microsoft.VSCodeInsiders",
  "cursor", "VSCodium", "codium", "com.vscodium.codium",
  "antigravity-ide", "antigravity-ide-url-handler",
  "GitHub Desktop", "github-desktop",
  "obsidian", "Obsidian",
  "dev.zed.Zed", "zed", "Zed", "sublime_text",
  "discord", "vesktop", "WebCord",
  "org.telegram.desktop", "telegram-desktop",
  "Slack", "slack", "WhatsApp",
  "org.gnome.Nautilus", "nautilus",
  "spotify", "Spotify",
}

for _, app in ipairs(transparent_apps) do
  o.transparent_window("^" .. app .. "$", "0.80 0.75")
end
