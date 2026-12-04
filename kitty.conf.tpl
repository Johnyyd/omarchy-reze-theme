foreground            {{ foreground }}
background            {{ background }}
background_opacity    0.80
# Frosted-glass blur behind the transparent background. Kitty asks the
# compositor (ext-background-effect / KWin); Hyprland `decoration.blur` also
# blurs transparent windows. Requires background_opacity < 1.
background_blur       1
# Allow Omarchy Glassy reloads to change opacity; kitty only permits opacity
# changes when this is enabled from launch.
dynamic_background_opacity yes

selection_foreground  {{ selection_foreground }}
selection_background {{ selection_background }}
cursor                {{ cursor }}
cursor_text_color     {{ background }}

active_border_color   {{ accent }}
active_tab_background {{ accent }}

color0 {{ background }}
color1 {{ red }}
color2 {{ green }}
color3 {{ yellow }}
color4 {{ blue }}
color5 {{ magenta }}
color6 {{ cyan }}
color7 {{ foreground }}
color8 {{ color8 }}
color9 {{ bright_red }}
color10 {{ bright_green }}
color11 {{ bright_yellow }}
color12 {{ bright_blue }}
color13 {{ bright_magenta }}
color14 {{ bright_cyan }}
color15 {{ bright_foreground }}
