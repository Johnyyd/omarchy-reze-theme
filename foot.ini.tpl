[colors-dark]
alpha=0.80
# Frosted-glass blur behind the transparent background. Foot only blurs when
# it asks; requires the compositor to implement ext-background-effect-v1
# (e.g. Hyprland `decoration.blur`); read once at launch.
blur=yes
foreground={{ foreground_strip }}
background={{ background_strip }}
selection-foreground={{ selection_foreground_strip }}
selection-background={{ selection_background_strip }}

cursor={{ background_strip }} {{ cursor_strip }}

regular0={{ background_strip }}
regular1={{ red_strip }}
regular2={{ green_strip }}
regular3={{ yellow_strip }}
regular4={{ blue_strip }}
regular5={{ magenta_strip }}
regular6={{ cyan_strip }}
regular7={{ foreground_strip }}

bright0={{ color8_strip }}
bright1={{ bright_red_strip }}
bright2={{ bright_green_strip }}
bright3={{ bright_yellow_strip }}
bright4={{ bright_blue_strip }}
bright5={{ bright_magenta_strip }}
bright6={{ bright_cyan_strip }}
bright7={{ bright_foreground_strip }}