#!/usr/bin/env bash
# Build script for Reze theme (Chainsaw Man - Reze Arc)
# Syncs colors.toml (source of truth) to all derived configuration files

set -Eeuo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COLORS_TOML="$REPO_DIR/colors.toml"

# Extract colors from colors.toml
get_color() {
    local key="$1"
    local value
    value=$(grep -E "^${key}\s*=" "$COLORS_TOML" | head -1 | sed -E 's/.*=\s*"?([^"]+)"?/\1/')
    if [[ -z "$value" ]]; then
        echo "❌ Error: Color '$key' not found in $COLORS_TOML" >&2
        exit 1
    fi
    echo "$value"
}

echo "🔧 Building Reze theme from $COLORS_TOML"

# Extract key colors
BG="$(get_color 'background')"
FG="$(get_color 'foreground')"
ACCENT="$(get_color 'accent')"
CURSOR="$(get_color 'cursor')"
SEL_BG="$(get_color 'selection_background')"
SEL_FG="$(get_color 'selection_foreground')"
MUTED="$(get_color 'muted')"
LIGHTER_BG="$(get_color 'lighter_bg')"
RED="$(get_color 'red')"
GREEN="$(get_color 'green')"
YELLOW="$(get_color 'yellow')"
BLUE="$(get_color 'blue')"
MAGENTA="$(get_color 'magenta')"
CYAN="$(get_color 'cyan')"
ORANGE="$(get_color 'orange')"
BROWN="$(get_color 'brown')"
DARK_FG="$(get_color 'dark_fg')"
BRIGHT_FG="$(get_color 'bright_fg')"
BRIGHT_YELLOW="$(get_color 'bright_yellow')"
BRIGHT_BLUE="$(get_color 'bright_blue')"
BRIGHT_CYAN="$(get_color 'bright_cyan')"

# ANSI colors
COLOR0="$(get_color 'color0')"
COLOR1="$(get_color 'color1')"
COLOR2="$(get_color 'color2')"
COLOR3="$(get_color 'color3')"
COLOR4="$(get_color 'color4')"
COLOR5="$(get_color 'color5')"
COLOR6="$(get_color 'color6')"
COLOR7="$(get_color 'color7')"
COLOR8="$(get_color 'color8')"
COLOR9="$(get_color 'color9')"
COLOR10="$(get_color 'color10')"
COLOR11="$(get_color 'color11')"
COLOR12="$(get_color 'color12')"
COLOR13="$(get_color 'color13')"
COLOR14="$(get_color 'color14')"
COLOR15="$(get_color 'color15')"

# Reze Café & Florist Nuance Palette
SAGE_GREEN="$(get_color 'sage_green')"
ALABASTER_GREY="$(get_color 'alabaster_grey')"
GOLDEN_SAND="$(get_color 'golden_sand')"
DUSTY_TAUPE="$(get_color 'dusty_taupe')"
SHADOW_GREY="$(get_color 'shadow_grey')"
CHARCOAL="$(get_color 'charcoal')"
COFFEE_BEAN="$(get_color 'coffee_bean')"
BONE="$(get_color 'bone')"
CHARCOAL_BROWN="$(get_color 'charcoal_brown')"
PINE_TEAL="$(get_color 'pine_teal')"

echo "✅ Extracted palette from colors.toml"

# 1. Generate colors.css
cat > "$REPO_DIR/colors.css" <<EOF
/*
 * Reze shared CSS color variables.
 * Generated from colors.toml — DO NOT EDIT DIRECTLY
 * Source of truth: colors.toml
*/

  /* ANSI palette */
  @define-color color0 $COLOR0;
  @define-color color1 $COLOR1;
  @define-color color2 $COLOR2;
  @define-color color3 $COLOR3;
  @define-color color4 $COLOR4;
  @define-color color5 $COLOR5;
  @define-color color6 $COLOR6;
  @define-color color7 $COLOR7;
  @define-color color8 $COLOR8;
  @define-color color9 $COLOR9;
  @define-color color10 $COLOR10;
  @define-color color11 $COLOR11;
  @define-color color12 $COLOR12;
  @define-color color13 $COLOR13;
  @define-color color14 $COLOR14;
  @define-color color15 $COLOR15;

  /* Optional semantic aliases */
  @define-color background $BG;
  @define-color foreground $FG;
  @define-color accent $ACCENT;
  @define-color selection_bg $SEL_BG;
  @define-color selection_fg $SEL_FG;
  @define-color cursor $CURSOR;
  @define-color green $GREEN;
  @define-color yellow $YELLOW;
  @define-color red $RED;

  /* Reze Café & Florist Nuance Palette (Complementary Accents) */
  @define-color sage_green $SAGE_GREEN;
  @define-color alabaster_grey $ALABASTER_GREY;
  @define-color golden_sand $GOLDEN_SAND;
  @define-color dusty_taupe $DUSTY_TAUPE;
  @define-color shadow_grey $SHADOW_GREY;
  @define-color charcoal $CHARCOAL;
  @define-color coffee_bean $COFFEE_BEAN;
  @define-color bone $BONE;
  @define-color charcoal_brown $CHARCOAL_BROWN;
  @define-color pine_teal $PINE_TEAL;
EOF

echo "✅ Generated colors.css"

# 2. Generate shell.toml (selected colors section)
# We'll use sed to update specific sections in-place
# Use #[A-Fa-f0-9]\{6\} to match exactly 6 hex digits (not zero)
# For shell.toml selected-text, use foreground (not selection_foreground) for readability on subtle selected background
sed -i \
    -e "s/selected-color        = \"#[A-Fa-f0-9]\{6\}\"/selected-color        = \"$SEL_BG\"/" \
    -e "s/selected-border       = \"#[A-Fa-f0-9]\{6\}\"/selected-border       = \"$SEL_BG\"/" \
    -e "s/selected-background       = \"#[A-Fa-f0-9]\{6\}\"/selected-background       = \"$SEL_BG\"/g" \
    -e "s/selected-text             = \"#[A-Fa-f0-9]\{6\}\"/selected-text             = \"$FG\"/g" \
    -e "s/selected-border           = \"#[A-Fa-f0-9]\{6\}\"/selected-border           = \"$SEL_BG\"/g" \
    -e "s/countdown        = \"#[A-Fa-f0-9]\{6\}\"/countdown        = \"$SEL_BG\"/" \
    -e "s/selection        = \"#[A-Fa-f0-9]\{6\}\"/selection        = \"$SEL_BG\"/" \
    "$REPO_DIR/shell.toml"

echo "✅ Updated shell.toml selection colors"

# 3. Generate neovim.lua palette
# Use #[A-Fa-f0-9]\{6\} to match exactly 6 hex digits (not zero)
sed -i \
    -e "s/bg = \"#[A-Fa-f0-9]\{6\}\"/bg = \"$BG\"/" \
    -e "s/dark_bg = \"#[A-Fa-f0-9]\{6\}\"/dark_bg = \"$BG\"/" \
    -e "s/darker_bg = \"#[A-Fa-f0-9]\{6\}\"/darker_bg = \"$BG\"/" \
    -e "s/lighter_bg = \"#[A-Fa-f0-9]\{6\}\"/lighter_bg = \"$LIGHTER_BG\"/" \
    -e "s/fg = \"#[A-Fa-f0-9]\{6\}\"/fg = \"$FG\"/" \
    -e "s/dark_fg = \"#[A-Fa-f0-9]\{6\}\"/dark_fg = \"$DARK_FG\"/" \
    -e "s/light_fg = \"#[A-Fa-f0-9]\{6\}\"/light_fg = \"$FG\"/" \
    -e "s/bright_fg = \"#[A-Fa-f0-9]\{6\}\"/bright_fg = \"$FG\"/" \
    -e "s/muted = \"#[A-Fa-f0-9]\{6\}\"/muted = \"$MUTED\"/" \
    -e "s/red = \"#[A-Fa-f0-9]\{6\}\"/red = \"$RED\"/" \
    -e "s/yellow = \"#[A-Fa-f0-9]\{6\}\"/yellow = \"$YELLOW\"/" \
    -e "s/orange = \"#[A-Fa-f0-9]\{6\}\"/orange = \"$ORANGE\"/" \
    -e "s/green = \"#[A-Fa-f0-9]\{6\}\"/green = \"$GREEN\"/" \
    -e "s/cyan = \"#[A-Fa-f0-9]\{6\}\"/cyan = \"$CYAN\"/" \
    -e "s/blue = \"#[A-Fa-f0-9]\{6\}\"/blue = \"$BLUE\"/" \
    -e "s/magenta = \"#[A-Fa-f0-9]\{6\}\"/magenta = \"$MAGENTA\"/" \
    -e "s/brown = \"#[A-Fa-f0-9]\{6\}\"/brown = \"$BROWN\"/" \
    -e "s/bright_red = \"#[A-Fa-f0-9]\{6\}\"/bright_red = \"$RED\"/" \
    -e "s/bright_yellow = \"#[A-Fa-f0-9]\{6\}\"/bright_yellow = \"$BRIGHT_YELLOW\"/" \
    -e "s/bright_green = \"#[A-Fa-f0-9]\{6\}\"/bright_green = \"$GREEN\"/" \
    -e "s/bright_cyan = \"#[A-Fa-f0-9]\{6\}\"/bright_cyan = \"$BRIGHT_CYAN\"/" \
    -e "s/bright_blue = \"#[A-Fa-f0-9]\{6\}\"/bright_blue = \"$BRIGHT_BLUE\"/" \
    -e "s/bright_magenta = \"#[A-Fa-f0-9]\{6\}\"/bright_magenta = \"$MAGENTA\"/" \
    -e "s/accent = \"#[A-Fa-f0-9]\{6\}\"/accent = \"$ACCENT\"/" \
    -e "s/cursor = \"#[A-Fa-f0-9]\{6\}\"/cursor = \"$CURSOR\"/" \
    -e "s/foreground = \"#[A-Fa-f0-9]\{6\}\"/foreground = \"$FG\"/" \
    -e "s/background = \"#[A-Fa-f0-9]\{6\}\"/background = \"$BG\"/" \
    -e "s/selection = \"#[A-Fa-f0-9]\{6\}\"/selection = \"$SEL_BG\"/" \
    -e "s/selection_foreground = \"#[A-Fa-f0-9]\{6\}\"/selection_foreground = \"$SEL_FG\"/" \
    -e "s/selection_background = \"#[A-Fa-f0-9]\{6\}\"/selection_background = \"$SEL_BG\"/" \
    "$REPO_DIR/neovim.lua"

# Update palette section in neovim.lua
# Use #[A-Fa-f0-9]\{6\} to match exactly 6 hex digits (not zero)
sed -i \
    -e "s/background = \"#[A-Fa-f0-9]\{6\}\"/background = \"$BG\"/" \
    -e "s/foreground = \"#[A-Fa-f0-9]\{6\}\"/foreground = \"$FG\"/" \
    -e "s/lighter_background = \"#[A-Fa-f0-9]\{6\}\"/lighter_background = \"$LIGHTER_BG\"/" \
    -e "s/cursor = \"#[A-Fa-f0-9]\{6\}\"/cursor = \"$CURSOR\"/" \
    -e "s/selection_background = \"#[A-Fa-f0-9]\{6\}\"/selection_background = \"$SEL_BG\"/" \
    -e "s/selection_foreground = \"#[A-Fa-f0-9]\{6\}\"/selection_foreground = \"$SEL_FG\"/" \
    -e "s/color0 = \"#[A-Fa-f0-9]\{6\}\"/color0 = \"$COLOR0\"/" \
    -e "s/color1 = \"#[A-Fa-f0-9]\{6\}\"/color1 = \"$COLOR1\"/" \
    -e "s/color2 = \"#[A-Fa-f0-9]\{6\}\"/color2 = \"$COLOR2\"/" \
    -e "s/color3 = \"#[A-Fa-f0-9]\{6\}\"/color3 = \"$COLOR3\"/" \
    -e "s/color4 = \"#[A-Fa-f0-9]\{6\}\"/color4 = \"$COLOR4\"/" \
    -e "s/color5 = \"#[A-Fa-f0-9]\{6\}\"/color5 = \"$COLOR5\"/" \
    -e "s/color6 = \"#[A-Fa-f0-9]\{6\}\"/color6 = \"$COLOR6\"/" \
    -e "s/color7 = \"#[A-Fa-f0-9]\{6\}\"/color7 = \"$COLOR7\"/" \
    -e "s/color8 = \"#[A-Fa-f0-9]\{6\}\"/color8 = \"$COLOR8\"/" \
    -e "s/color9 = \"#[A-Fa-f0-9]\{6\}\"/color9 = \"$COLOR9\"/" \
    -e "s/color10 = \"#[A-Fa-f0-9]\{6\}\"/color10 = \"$COLOR10\"/" \
    -e "s/color11 = \"#[A-Fa-f0-9]\{6\}\"/color11 = \"$COLOR11\"/" \
    -e "s/color12 = \"#[A-Fa-f0-9]\{6\}\"/color12 = \"$COLOR12\"/" \
    -e "s/color13 = \"#[A-Fa-f0-9]\{6\}\"/color13 = \"$COLOR13\"/" \
    -e "s/color14 = \"#[A-Fa-f0-9]\{6\}\"/color14 = \"$COLOR14\"/" \
    -e "s/color15 = \"#[A-Fa-f0-9]\{6\}\"/color15 = \"$COLOR15\"/" \
    "$REPO_DIR/neovim.lua"

echo "✅ Updated neovim.lua"

# 4. Generate helix.toml palette
# Use #[A-Fa-f0-9]\{6\} to match exactly 6 hex digits (not zero)
sed -i \
    -e "s/background = \"#[A-Fa-f0-9]\{6\}\"/background = \"$BG\"/" \
    -e "s/foreground = \"#[A-Fa-f0-9]\{6\}\"/foreground = \"$FG\"/" \
    -e "s/lighter_background = \"#[A-Fa-f0-9]\{6\}\"/lighter_background = \"$LIGHTER_BG\"/" \
    -e "s/cursor = \"#[A-Fa-f0-9]\{6\}\"/cursor = \"$CURSOR\"/" \
    -e "s/selection_background = \"#[A-Fa-f0-9]\{6\}\"/selection_background = \"$SEL_BG\"/" \
    -e "s/selection_foreground = \"#[A-Fa-f0-9]\{6\}\"/selection_foreground = \"$SEL_FG\"/" \
    -e "s/color0 = \"#[A-Fa-f0-9]\{6\}\"/color0 = \"$COLOR0\"/" \
    -e "s/color1 = \"#[A-Fa-f0-9]\{6\}\"/color1 = \"$COLOR1\"/" \
    -e "s/color2 = \"#[A-Fa-f0-9]\{6\}\"/color2 = \"$COLOR2\"/" \
    -e "s/color3 = \"#[A-Fa-f0-9]\{6\}\"/color3 = \"$COLOR3\"/" \
    -e "s/color4 = \"#[A-Fa-f0-9]\{6\}\"/color4 = \"$COLOR4\"/" \
    -e "s/color5 = \"#[A-Fa-f0-9]\{6\}\"/color5 = \"$COLOR5\"/" \
    -e "s/color6 = \"#[A-Fa-f0-9]\{6\}\"/color6 = \"$COLOR6\"/" \
    -e "s/color7 = \"#[A-Fa-f0-9]\{6\}\"/color7 = \"$COLOR7\"/" \
    -e "s/color8 = \"#[A-Fa-f0-9]\{6\}\"/color8 = \"$COLOR8\"/" \
    -e "s/color9 = \"#[A-Fa-f0-9]\{6\}\"/color9 = \"$COLOR9\"/" \
    -e "s/color10 = \"#[A-Fa-f0-9]\{6\}\"/color10 = \"$COLOR10\"/" \
    -e "s/color11 = \"#[A-Fa-f0-9]\{6\}\"/color11 = \"$COLOR11\"/" \
    -e "s/color12 = \"#[A-Fa-f0-9]\{6\}\"/color12 = \"$COLOR12\"/" \
    -e "s/color13 = \"#[A-Fa-f0-9]\{6\}\"/color13 = \"$COLOR13\"/" \
    -e "s/color14 = \"#[A-Fa-f0-9]\{6\}\"/color14 = \"$COLOR14\"/" \
    -e "s/color15 = \"#[A-Fa-f0-9]\{6\}\"/color15 = \"$COLOR15\"/" \
    "$REPO_DIR/helix.toml"

echo "✅ Updated helix.toml"

# 5. Generate obsidian.css
# Use #[A-Fa-f0-9]\{6\} to match exactly 6 hex digits (not zero)
sed -i \
    -e "s/--background-primary: #[A-Fa-f0-9]\{6\};/--background-primary: $BG;/" \
    -e "s/--text-normal: #[A-Fa-f0-9]\{6\};/--text-normal: $FG;/" \
    -e "s/--text-selection: #[A-Fa-f0-9]\{6\};/--text-selection: $SEL_BG;/" \
    -e "s/--text-selection-foreground: #[A-Fa-f0-9]\{6\};/--text-selection-foreground: $SEL_FG;/" \
    -e "s/--text-link: #[A-Fa-f0-9]\{6\};/--text-link: $GREEN;/" \
    -e "s/--text-accent: #[A-Fa-f0-9]\{6\};/--text-accent: $GREEN;/" \
    -e "s/--interactive-accent: #[A-Fa-f0-9]\{6\};/--interactive-accent: $GREEN;/" \
    "$REPO_DIR/obsidian.css"

echo "✅ Updated obsidian.css"

# 6. Generate hyprland-preview-share-picker.css
# Use #[A-Fa-f0-9]\{6\} to match exactly 6 hex digits (not zero)
sed -i \
    -e "s/@define-color foreground #[A-Fa-f0-9]\{6\};/@define-color foreground $FG;/" \
    -e "s/@define-color background #[A-Fa-f0-9]\{6\};/@define-color background $BG;/" \
    -e "s/@define-color accent #[A-Fa-f0-9]\{6\};/@define-color accent $GREEN;/" \
    -e "s/@define-color selected_tab #[A-Fa-f0-9]\{6\};/@define-color selected_tab $SEL_BG;/" \
    -e "s/@define-color text #[A-Fa-f0-9]\{6\};/@define-color text $FG;/" \
    "$REPO_DIR/hyprland-preview-share-picker.css"

echo "✅ Updated hyprland-preview-share-picker.css"

# 7. Process terminal template files (copy and substitute, don't modify originals)
template_files=(kitty.conf.tpl ghostty.conf.tpl foot.ini.tpl alacritty.toml.tpl cliamp.toml.tpl)

for tpl in "${template_files[@]}"; do
    tpl_path="$REPO_DIR/$tpl"
    if [[ -f "$tpl_path" ]]; then
        # Determine output filename (remove .tpl extension)
        output_name="${tpl%.tpl}"
        output_path="$REPO_DIR/$output_name"

        # Copy template and substitute variables
        cp "$tpl_path" "$output_path"

        # Replace variables in the copied file
        sed -i \
            -e "s/{{ background }}/$BG/g" \
-e "s/{{ background_strip }}/${BG#\#}/g" \
-e "s/{{ foreground_strip }}/${FG#\#}/g" \
-e "s/{{ accent_strip }}/${ACCENT#\#}/g" \
-e "s/{{ cursor_strip }}/${CURSOR#\#}/g" \
-e "s/{{ selection_background_strip }}/${SEL_BG#\#}/g" \
-e "s/{{ selection_foreground_strip }}/${SEL_FG#\#}/g" \
-e "s/{{ muted_strip }}/${MUTED#\#}/g" \
-e "s/{{ bright_foreground_strip }}/${BRIGHT_FG#\#}/g" \
-e "s/{{ bright_fg_strip }}/${BRIGHT_FG#\#}/g" \
-e "s/{{ bright_red_strip }}/${RED#\#}/g" \
-e "s/{{ bright_green_strip }}/${GREEN#\#}/g" \
-e "s/{{ bright_yellow_strip }}/${BRIGHT_YELLOW#\#}/g" \
-e "s/{{ bright_blue_strip }}/${BRIGHT_BLUE#\#}/g" \
-e "s/{{ bright_magenta_strip }}/${MAGENTA#\#}/g" \
-e "s/{{ bright_cyan_strip }}/${BRIGHT_CYAN#\#}/g" \
-e "s/{{ red_strip }}/${RED#\#}/g" \
-e "s/{{ green_strip }}/${GREEN#\#}/g" \
-e "s/{{ yellow_strip }}/${YELLOW#\#}/g" \
-e "s/{{ blue_strip }}/${BLUE#\#}/g" \
-e "s/{{ magenta_strip }}/${MAGENTA#\#}/g" \
-e "s/{{ cyan_strip }}/${CYAN#\#}/g" \
-e "s/{{ orange_strip }}/${ORANGE#\#}/g" \
-e "s/{{ brown_strip }}/${BROWN#\#}/g" \
-e "s/{{ dark_fg_strip }}/${DARK_FG#\#}/g" \
-e "s/{{ color0_strip }}/${COLOR0#\#}/g" \
-e "s/{{ color1_strip }}/${COLOR1#\#}/g" \
-e "s/{{ color2_strip }}/${COLOR2#\#}/g" \
-e "s/{{ color3_strip }}/${COLOR3#\#}/g" \
-e "s/{{ color4_strip }}/${COLOR4#\#}/g" \
-e "s/{{ color5_strip }}/${COLOR5#\#}/g" \
-e "s/{{ color6_strip }}/${COLOR6#\#}/g" \
-e "s/{{ color7_strip }}/${COLOR7#\#}/g" \
-e "s/{{ color8_strip }}/${COLOR8#\#}/g" \
-e "s/{{ color9_strip }}/${COLOR9#\#}/g" \
-e "s/{{ color10_strip }}/${COLOR10#\#}/g" \
-e "s/{{ color11_strip }}/${COLOR11#\#}/g" \
-e "s/{{ color12_strip }}/${COLOR12#\#}/g" \
-e "s/{{ color13_strip }}/${COLOR13#\#}/g" \
-e "s/{{ color14_strip }}/${COLOR14#\#}/g" \
-e "s/{{ color15_strip }}/${COLOR15#\#}/g" \
            -e "s/{{ foreground }}/$FG/g" \
            -e "s/{{ accent }}/$ACCENT/g" \
            -e "s/{{ cursor }}/$CURSOR/g" \
            -e "s/{{ selection_background }}/$SEL_BG/g" \
            -e "s/{{ selection_foreground }}/$SEL_FG/g" \
            -e "s/{{ muted }}/$MUTED/g" \
            -e "s/{{ bright_foreground }}/$BRIGHT_FG/g" \
            -e "s/{{ bright_red }}/$RED/g" \
            -e "s/{{ bright_green }}/$GREEN/g" \
            -e "s/{{ bright_yellow }}/$BRIGHT_YELLOW/g" \
            -e "s/{{ bright_blue }}/$BRIGHT_BLUE/g" \
            -e "s/{{ bright_magenta }}/$MAGENTA/g" \
            -e "s/{{ bright_cyan }}/$BRIGHT_CYAN/g" \
            -e "s/{{ red }}/$RED/g" \
            -e "s/{{ green }}/$GREEN/g" \
            -e "s/{{ yellow }}/$YELLOW/g" \
            -e "s/{{ blue }}/$BLUE/g" \
            -e "s/{{ magenta }}/$MAGENTA/g" \
            -e "s/{{ cyan }}/$CYAN/g" \
            -e "s/{{ orange }}/$ORANGE/g" \
            -e "s/{{ brown }}/$BROWN/g" \
            -e "s/{{ dark_fg }}/$DARK_FG/g" \
            -e "s/{{ color0 }}/$COLOR0/g" \
            -e "s/{{ color1 }}/$COLOR1/g" \
            -e "s/{{ color2 }}/$COLOR2/g" \
            -e "s/{{ color3 }}/$COLOR3/g" \
            -e "s/{{ color4 }}/$COLOR4/g" \
            -e "s/{{ color5 }}/$COLOR5/g" \
            -e "s/{{ color6 }}/$COLOR6/g" \
            -e "s/{{ color7 }}/$COLOR7/g" \
            -e "s/{{ color8 }}/$COLOR8/g" \
            -e "s/{{ color9 }}/$COLOR9/g" \
            -e "s/{{ color10 }}/$COLOR10/g" \
            -e "s/{{ color11 }}/$COLOR11/g" \
            -e "s/{{ color12 }}/$COLOR12/g" \
            -e "s/{{ color13 }}/$COLOR13/g" \
            -e "s/{{ color14 }}/$COLOR14/g" \
            -e "s/{{ color15 }}/$COLOR15/g" \
            "$output_path"

        echo "  ✅ Generated $output_name from $tpl"
    fi
done

echo "✅ Generated terminal config files from templates"

# 8. Validate all files have consistent selection colors (both foreground and background)
echo ""
echo "🔍 Validating selection color consistency..."
SEL_BG_NO_HASH="${SEL_BG#\#}"
SEL_FG_NO_HASH="${SEL_FG#\#}"
FAILED=0

# Check that selection_background appears in each file
# Note: hyprland-preview-share-picker.css uses selected_tab (for tabs) not text selection, so skip
for file in \
    "$REPO_DIR/colors.toml" \
    "$REPO_DIR/colors.css" \
    "$REPO_DIR/neovim.lua" \
    "$REPO_DIR/helix.toml" \
    "$REPO_DIR/obsidian.css" \
    "$REPO_DIR/shell.toml" \
    "$REPO_DIR/kitty.conf" \
    "$REPO_DIR/ghostty.conf" \
    "$REPO_DIR/foot.ini" \
    "$REPO_DIR/alacritty.toml" \
    "$REPO_DIR/cliamp.toml"
do
    if grep -q "$SEL_BG_NO_HASH" "$file" 2>/dev/null; then
        echo "  ✅ $file (selection_background)"
    else
        echo "  ❌ $file - missing selection_background $SEL_BG"
        FAILED=1
    fi
done

# Check that selection_foreground appears in files that should have it
for file in \
    "$REPO_DIR/colors.toml" \
    "$REPO_DIR/colors.css" \
    "$REPO_DIR/neovim.lua" \
    "$REPO_DIR/helix.toml" \
    "$REPO_DIR/kitty.conf" \
    "$REPO_DIR/ghostty.conf" \
    "$REPO_DIR/foot.ini" \
    "$REPO_DIR/alacritty.toml" \
    "$REPO_DIR/cliamp.toml"
do
    if grep -q "$SEL_FG_NO_HASH" "$file" 2>/dev/null; then
        echo "  ✅ $file (selection_foreground)"
    else
        echo "  ❌ $file - missing selection_foreground $SEL_FG"
        FAILED=1
    fi
done

if [ $FAILED -eq 0 ]; then
    echo ""
    echo "🎉 Build successful! All files synced to colors.toml palette."
    echo "   Selection background: $SEL_BG (Reze Lavender White)"
    echo "   Selection foreground: $SEL_FG (Reze Night Void)"
    echo "   Accent color: $ACCENT (Reze Slate Violet Hair)"
else
    echo ""
    echo "⚠️  Some files may need manual review"
    exit 1
fi