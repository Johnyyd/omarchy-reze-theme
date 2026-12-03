#!/usr/bin/env bash
# Validate Reze theme: regenerate derived files, assert no drift, parse all
# configs, check Lua/Bash syntax, and verify palette/ANSI consistency.
set -Eeuo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

command -v python3 >/dev/null || { echo "python3 is required" >&2; exit 1; }
command -v git >/dev/null || { echo "git is required" >&2; exit 1; }

# 1. Regenerate derived files from colors.toml.
if [[ ${SKIP_BUILD:-0} != 1 ]]; then
  ./build.sh
fi

# 2. Generated files must be in sync with what is tracked.
GENERATED=(
  colors.css
  kitty.conf ghostty.conf foot.ini alacritty.toml cliamp.toml
  neovim.lua helix.toml obsidian.css hyprland-preview-share-picker.css
  shell.toml
)
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if ! git diff --exit-code -- "${GENERATED[@]}"; then
    echo "❌ generated files are out of sync; run ./build.sh and commit" >&2
    exit 1
  fi
else
  echo "⚠️  not a git work tree; skipping generated-file drift check" >&2
fi

# 3. Palette, ANSI, rounding, and structured-format validation.
python3 scripts/check_palette.py "$REPO_DIR"

# 4. Lua syntax.
if command -v luac >/dev/null; then
  LUAC=luac
elif command -v luac5.4 >/dev/null; then
  LUAC=luac5.4
elif command -v luac5.1 >/dev/null; then
  LUAC=luac5.1
else
  echo "❌ no luac found" >&2; exit 1
fi
"$LUAC" -p hyprland.lua gum_env.lua neovim.lua
echo "✅ Lua syntax ok ($LUAC)"

# 5. Bash syntax.
bash -n install.sh uninstall.sh build.sh check.sh install-fastfetch-logo.sh uninstall-fastfetch-logo.sh
while IFS= read -r -d '' f; do
  bash -n "$f"
done < <(find . -maxdepth 1 -name '*.sh' -not -name 'check.sh' -print0)
echo "✅ Bash syntax ok"

echo "🎉 check.sh passed"
