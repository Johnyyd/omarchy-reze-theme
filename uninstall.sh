#!/usr/bin/env bash
set -Eeuo pipefail

theme_name=reze
theme_dir="$HOME/.config/omarchy/themes/$theme_name"
state_dir="$HOME/.local/state/omarchy-reze-theme"
latest_file="$state_dir/latest-backup"
current_theme_file="$HOME/.local/state/omarchy/current/theme.name"
runtime_theme_dir="$HOME/.local/state/omarchy/current/theme"
vscode_settings=(
  "$HOME/.config/Code/User/settings.json"
  "$HOME/.config/Code - Insiders/User/settings.json"
  "$HOME/.config/VSCodium/User/settings.json"
  "$HOME/.config/Cursor/User/settings.json"
)

command -v omarchy >/dev/null || { echo "omarchy is required" >&2; exit 1; }

if [[ ${1:-} != "--yes" ]]; then
  read -r -p "Restore the configuration saved before Reze install? [y/N] " answer
  [[ $answer == [yY] ]] || { echo "Cancelled."; exit 0; }
fi

[[ -s $latest_file ]] || { echo "No Reze installation backup found." >&2; exit 1; }
backup_dir=$(<"$latest_file")
[[ -d $backup_dir ]] || { echo "Backup is missing: $backup_dir" >&2; exit 1; }

rm -rf -- "$theme_dir"
if [[ -e $backup_dir/theme || -L $backup_dir/theme ]]; then
  mkdir -p "$(dirname -- "$theme_dir")"
  mv -- "$backup_dir/theme" "$theme_dir"
fi

template_files=(kitty.conf.tpl alacritty.toml.tpl ghostty.conf.tpl foot.ini.tpl)
for tpl in "${template_files[@]}"; do
  tpl_path="$HOME/.config/omarchy/themed/$tpl"
  rm -f -- "$tpl_path"
  if [[ -e $backup_dir/$tpl || -L $backup_dir/$tpl ]]; then
    mkdir -p "$(dirname -- "$tpl_path")"
    mv -- "$backup_dir/$tpl" "$tpl_path"
  fi
done

previous_theme=$(<"$backup_dir/previous-theme")
if [[ -n $previous_theme ]]; then
  # theme.name stores a slug while `omarchy theme list` prints display names.
  # `omarchy theme set` normalizes both, so let it decide whether the theme
  # still exists instead of grepping the display-name list.
  if ! omarchy theme set "$previous_theme" 2>/dev/null; then
    echo "⚠️  Previous theme '$previous_theme' no longer exists. Falling back to default." >&2
    rm -rf -- "$runtime_theme_dir"
    if [[ -d $backup_dir/runtime-theme ]]; then
      mkdir -p "$(dirname -- "$runtime_theme_dir")"
      cp -aT "$backup_dir/runtime-theme" "$runtime_theme_dir"
    fi
    rm -f -- "$current_theme_file"
  fi
else
  rm -rf -- "$runtime_theme_dir"
  if [[ -d $backup_dir/runtime-theme ]]; then
    mkdir -p "$(dirname -- "$runtime_theme_dir")"
    cp -aT "$backup_dir/runtime-theme" "$runtime_theme_dir"
  fi
  rm -f -- "$current_theme_file"
fi

if [[ -f $backup_dir/vscode-settings.manifest ]]; then
  while IFS= read -r settings_path; do
    [[ -n $settings_path ]] || continue
    settings_name=$(printf '%s' "$settings_path" | sha256sum | cut -d' ' -f1)
    if [[ -f $backup_dir/vscode-settings-$settings_name.json ]]; then
      mkdir -p "$(dirname -- "$settings_path")"
      cp -- "$backup_dir/vscode-settings-$settings_name.json" "$settings_path"
    fi
  done < "$backup_dir/vscode-settings.manifest"
fi

# Restore files install.sh touched outside the Omarchy theme directory
# (Waybar, Cliamp). Paths that did not exist before are removed again.
if [[ -f $backup_dir/files.manifest ]]; then
  while IFS=$'\t' read -r dest name; do
    [[ -n $dest && -n $name ]] || continue
    mkdir -p "$(dirname -- "$dest")"
    rm -rf -- "$dest"
    cp -a -- "$backup_dir/files/$name" "$dest"
  done < "$backup_dir/files.manifest"
fi
if [[ -f $backup_dir/files.created ]]; then
  while IFS= read -r dest; do
    [[ -n $dest ]] || continue
    rm -f -- "$dest"
  done < "$backup_dir/files.created"
fi

# Compatibility with backups written before external-file tracking existed.
# Only remove the config when it is exactly the single line written by the old
# installer; a real user config that also mentions "reze" is left untouched.
if [[ ! -f $backup_dir/files.manifest && ! -f $backup_dir/files.created ]]; then
  rm -f -- "$HOME/.config/cliamp/themes/reze.toml"
  cliamp_config="$HOME/.config/cliamp/config.toml"
  if [[ -f $cliamp_config ]]; then
    config_lines=$(grep -cvE '^[[:space:]]*$' "$cliamp_config" || true)
    if [[ $config_lines -eq 1 ]] && grep -qxE '[[:space:]]*theme[[:space:]]*=[[:space:]]*"reze"[[:space:]]*' "$cliamp_config"; then
      rm -f -- "$cliamp_config"
    fi
  fi
fi

previous_background=$(<"$backup_dir/previous-background")
if [[ -f $previous_background ]]; then
  omarchy theme bg set "$previous_background" 2>/dev/null || true
fi

# Restart Hyprland, terminal, and Waybar to apply restored config
omarchy-restart-hyprctl 2>/dev/null || true
omarchy-restart-terminal 2>/dev/null || true
killall -SIGUSR2 waybar 2>/dev/null || true

# The backup has been consumed. Remove it so repeated install/uninstall cycles
# do not leave old copies behind.
rm -rf -- "$backup_dir"
rm -f -- "$latest_file"
rmdir -- "$state_dir/backups" 2>/dev/null || true
rmdir -- "$state_dir" 2>/dev/null || true

echo "Reze theme removed and the previous configuration restored."
