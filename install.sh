#!/usr/bin/env bash
set -Eeuo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
theme_name=reze
theme_dir="$HOME/.config/omarchy/themes/$theme_name"
template_dir="$HOME/.config/omarchy/themed"
state_dir="$HOME/.local/state/omarchy-reze-theme"
backup_dir="$state_dir/backups/$(date +%Y%m%d-%H%M%S)-$$"
backup_retention=${REZE_BACKUP_RETENTION:-3}
current_theme_file="$HOME/.local/state/omarchy/current/theme.name"
current_background_link="$HOME/.local/state/omarchy/current/background"
runtime_theme_dir="$HOME/.local/state/omarchy/current/theme"
vscode_settings=(
  "$HOME/.config/Code/User/settings.json"
  "$HOME/.config/Code - Insiders/User/settings.json"
  "$HOME/.config/VSCodium/User/settings.json"
  "$HOME/.config/Cursor/User/settings.json"
)

command -v omarchy >/dev/null || { echo "omarchy is required" >&2; exit 1; }

# Verify Omarchy version >= 4.0 (Quattro)
omarchy_version=$(omarchy version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+' | head -1)
if [[ -n "$omarchy_version" ]]; then
  major_version=$(echo "$omarchy_version" | cut -d. -f1)
  if [[ "$major_version" -lt 4 ]]; then
    echo "⚠️  Warning: Omarchy 4.0+ (Quattro) required, found $omarchy_version. Theme may not work correctly." >&2
  fi
fi

mkdir -p "$backup_dir" "$(dirname -- "$theme_dir")"

# Back up every file we touch outside the Omarchy theme directory. Files that
# do not exist yet are recorded only when install actually creates them, so
# uninstall never removes something the user added later.
backup_external_file() {
  local src="$1" name="$2"
  if [[ -e $src || -L $src ]]; then
    mkdir -p "$backup_dir/files"
    cp -a -- "$src" "$backup_dir/files/$name"
    printf '%s\t%s\n' "$src" "$name" >> "$backup_dir/files.manifest"
  fi
}

mark_created() {
  printf '%s\n' "$1" >> "$backup_dir/files.created"
}

# Keep only the most recent backups. The current backup is never removed, even
# if its timestamp is older than one from a previous clock change.
prune_backups() {
  local keep=$backup_retention i=0 d
  [[ $keep =~ ^[0-9]+$ ]] || keep=3
  (( keep >= 1 )) || keep=1
  while IFS= read -r d; do
    i=$((i + 1))
    if (( i > keep )) && [[ $d != "$backup_dir" ]]; then
      rm -rf -- "$d"
    fi
  done < <(find "$state_dir/backups" -mindepth 1 -maxdepth 1 -type d -printf '%T@ %p\n' 2>/dev/null | sort -rn | cut -d' ' -f2-)
}

backup_external_file "$HOME/.config/waybar/style.css" waybar-style.css
backup_external_file "$HOME/.config/waybar/config.jsonc" waybar-config.jsonc
backup_external_file "$HOME/.config/cliamp/config.toml" cliamp-config.toml
backup_external_file "$HOME/.config/cliamp/themes/reze.toml" cliamp-theme.toml

previous_theme=""
if [[ -f $current_theme_file ]]; then
  previous_theme=$(<"$current_theme_file")
fi
printf '%s\n' "$previous_theme" > "$backup_dir/previous-theme"

previous_background=$(readlink -f "$current_background_link" 2>/dev/null || true)
printf '%s\n' "$previous_background" > "$backup_dir/previous-background"

# Runtime theme is derived state. Keep its top-level files for the uninstall
# fallback, but skip backgrounds: they are the bulk of the size and can be
# restored from the previous theme directory or the saved background path.
if [[ -d $runtime_theme_dir ]]; then
  mkdir -p "$backup_dir/runtime-theme"
  find "$runtime_theme_dir" -mindepth 1 -maxdepth 1 ! -name backgrounds \
    -exec cp -a -- {} "$backup_dir/runtime-theme/" \;
fi

for settings_path in "${vscode_settings[@]}"; do
  if [[ -f $settings_path ]]; then
    settings_name=$(printf '%s' "$settings_path" | sha256sum | cut -d' ' -f1)
    cp -- "$settings_path" "$backup_dir/vscode-settings-$settings_name.json"
    printf '%s\n' "$settings_path" >> "$backup_dir/vscode-settings.manifest"
  fi
done

if [[ -e $theme_dir || -L $theme_dir ]]; then
  mv -- "$theme_dir" "$backup_dir/theme"
fi

template_files=(kitty.conf.tpl alacritty.toml.tpl ghostty.conf.tpl foot.ini.tpl)

for tpl in "${template_files[@]}"; do
  tpl_path="$template_dir/$tpl"
  if [[ -e $tpl_path || -L $tpl_path ]]; then
    mv -- "$tpl_path" "$backup_dir/$tpl"
  fi
done

mkdir -p "$theme_dir" "$template_dir"

# This is a user-owned theme, not a clone from an untrusted repository, so
# Omarchy stages every file here (including Lua). Keep the list explicit so
# unrelated working files never leak into the runtime theme.
config_files=(
  colors.toml colors.css shell.toml obsidian.css
  hyprland-preview-share-picker.css gtk.css waybar.css waybar.jsonc
  aether.zed.json vscode-theme.json aether.override.css
  hyprlock.conf
  kitty.conf.tpl alacritty.toml.tpl ghostty.conf.tpl foot.ini.tpl cliamp.toml.tpl
  hyprland.lua gum_env.lua neovim.lua helix.toml cliamp.toml
  pi.json claude.json
  btop.theme cava_theme fastfetch.jsonc
  mako.ini swayosd.css walker.css warp.yaml
  chromium.theme icons.theme keyboard.rgb
  preview.png preview-unlock.png unlock.png
  vencord.theme.css
  fastfetch-logo.png
  .omarchy-theme.yml
  backgrounds/
)

for f in "${config_files[@]}"; do
  if [[ -e "$repo_dir/$f" ]]; then
    cp -a "$repo_dir/$f" "$theme_dir/"
  fi
done

for tpl in "${template_files[@]}"; do
  if [[ -f "$repo_dir/$tpl" ]]; then
    cp -- "$repo_dir/$tpl" "$template_dir/$tpl"
  fi
done

printf '%s\n' "$backup_dir" > "$state_dir/latest-backup"
prune_backups

omarchy theme set "$theme_name"

# Hyprland config is staged by Omarchy from the theme directory; only reload it.
omarchy-restart-hyprctl 2>/dev/null || true

# Clean up any leftover color customizations in VS Code settings that would override the theme,
# and enable VS Code's built-in frosted-glass blur (VS Code 1.149+ "modernUI").
# `vscode-theme.json` cannot carry blur; blur lives in settings.json, not the color theme.
vscode_glass=' + {"workbench.experimental.modernUI": true, "workbench.modernUIFrostedGlass": true, "workbench.modernUIFrostedGlassOpacity": 75}'
for settings_path in "${vscode_settings[@]}"; do
  if [[ -f "$settings_path" ]] && command -v jq >/dev/null 2>&1; then
    if jq 'del(.["workbench.colorCustomizations"], .["editor.tokenColorCustomizations"], .["editor.semanticTokenColorCustomizations"])'"$vscode_glass" "$settings_path" > "$settings_path.tmp"; then
      mv -- "$settings_path.tmp" "$settings_path"
    else
      # settings.json is JSONC; jq rejects comments/trailing commas. Leave the
      # file untouched instead of leaving a partial .tmp behind.
      rm -f -- "$settings_path.tmp"
    fi
  fi
done

# Sync VS Code theme extension and settings with the new theme colors
mkdir -p "$runtime_theme_dir"
cp -- "$repo_dir/vscode-theme.json" "$runtime_theme_dir/vscode-theme.json"
omarchy-theme-set-vscode 2>/dev/null || true

# Sync transparent terminal and monitor configs to runtime
for conf in kitty.conf alacritty.toml ghostty.conf foot.ini btop.theme; do
  if [[ -f "$repo_dir/$conf" ]]; then
    cp -- "$repo_dir/$conf" "$runtime_theme_dir/$conf"
  fi
done
omarchy-restart-terminal 2>/dev/null || true

# Sync cliamp theme configuration
if command -v cliamp >/dev/null 2>&1 || [[ -d "$HOME/.config/cliamp" ]]; then
  mkdir -p "$HOME/.config/cliamp/themes"
  [[ -e "$HOME/.config/cliamp/themes/reze.toml" ]] || mark_created "$HOME/.config/cliamp/themes/reze.toml"
  cp -- "$repo_dir/cliamp.toml" "$HOME/.config/cliamp/themes/reze.toml"
  cliamp_config="$HOME/.config/cliamp/config.toml"
  if [[ -f $cliamp_config ]]; then
    if grep -qE '^[[:space:]]*theme[[:space:]]*=' "$cliamp_config"; then
      sed -i -E 's/^[[:space:]]*theme[[:space:]]*=.*/theme = "reze"/' "$cliamp_config"
    else
      printf '\ntheme = "reze"\n' >> "$cliamp_config"
    fi
  else
    mark_created "$cliamp_config"
    printf 'theme = "reze"\n' > "$cliamp_config"
  fi
  cliamp theme reze 2>/dev/null || true
fi

# Sync Waybar configuration
if command -v waybar >/dev/null 2>&1 || [[ -d "$HOME/.config/waybar" ]]; then
  mkdir -p "$HOME/.config/waybar"
  [[ -e "$HOME/.config/waybar/style.css" ]] || mark_created "$HOME/.config/waybar/style.css"
  cp -- "$repo_dir/waybar.css" "$HOME/.config/waybar/style.css"
  if [[ ! -f "$HOME/.config/waybar/config" && ! -f "$HOME/.config/waybar/config.jsonc" ]]; then
    if [[ -f "$repo_dir/waybar.jsonc" ]]; then
      mark_created "$HOME/.config/waybar/config.jsonc"
      cp -- "$repo_dir/waybar.jsonc" "$HOME/.config/waybar/config.jsonc"
    fi
  elif [[ -f "$HOME/.config/waybar/config.jsonc" ]] && grep -q "sway/workspaces" "$HOME/.config/waybar/config.jsonc" 2>/dev/null; then
    # Replace default Sway config with Reze Hyprland-compatible config
    cp -- "$repo_dir/waybar.jsonc" "$HOME/.config/waybar/config.jsonc"
  fi
  killall -SIGUSR2 waybar 2>/dev/null || true
fi

echo "Reze theme installed and applied."
echo "Backup: $backup_dir"