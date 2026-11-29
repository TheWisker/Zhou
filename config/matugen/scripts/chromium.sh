#!/bin/bash
# <========================================================================================>

#    ██████╗██╗  ██╗██████╗  ██████╗ ███╗   ███╗██╗██╗   ██╗███╗   ███╗   ███████╗██╗  ██╗
#   ██╔════╝██║  ██║██╔══██╗██╔═══██╗████╗ ████║██║██║   ██║████╗ ████║   ██╔════╝██║  ██║
#   ██║     ███████║██████╔╝██║   ██║██╔████╔██║██║██║   ██║██╔████╔██║   ███████╗███████║
#   ██║     ██╔══██║██╔══██╗██║   ██║██║╚██╔╝██║██║██║   ██║██║╚██╔╝██║   ╚════██║██╔══██║
#   ╚██████╗██║  ██║██║  ██║╚██████╔╝██║ ╚═╝ ██║██║╚██████╔╝██║ ╚═╝ ██║██╗███████║██║  ██║
#    ╚═════╝╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝ ╚═╝     ╚═╝╚═╝ ╚═════╝ ╚═╝     ╚═╝╚═╝╚══════╝╚═╝  ╚═╝

# <========================================================================================>
#                               @Author: TheWisker/metafates
# <========================================================================================>
#                      Creates and updates a chromium theme for Matugen
# <========================================================================================>
#                Used (https://github.com/metafates/ChromiumPywal) as a base
# <========================================================================================>
#  Import colors from matugen
# <========================================================================================>
. ~/.config/matugen/out/colors.sh
# <========================================================================================>
#  Variables
# <========================================================================================>
THEME_NAME="DynamicWall"
THEME_DIR="${HOME}/.cache/matugen/themes/chromium/${THEME_NAME}"
# <========================================================================================>
#  Ensure theme dir exists and is empty
# <========================================================================================>
[[ -d "$THEME_DIR" ]] && rm -rf "$THEME_DIR"
mkdir -p "$THEME_DIR"
# <========================================================================================>
#  Converts hex colors into rgb joined with comma
# <========================================================================================>
hexToRgb() {
    # Remove '#' character from hex color #fff -> fff
    plain=${1#*#}
    printf "%d, %d, %d" 0x${plain:0:2} 0x${plain:2:2} 0x${plain:4:2}
}
# <========================================================================================>
#  Get colors in appropiate format
# <========================================================================================>
accent="$(hexToRgb $color11)"
secondary="$(hexToRgb $color8)"
foreground="$(hexToRgb $foreground)"
background="$(hexToRgb $background)"
# <========================================================================================>
#  Write theme template
# <========================================================================================>
cat > "${THEME_DIR}/manifest.json" << EOF
{
  "manifest_version": 3,
  "version": "1.0",
  "name": "${THEME_NAME} Theme",
  "theme": {
    "colors": {
      // Frame colors
      "frame": [${background}],
      "frame_inactive": [${background}],

      // Toolbar colors
      "toolbar": [${accent}],
      "omnibox_background": [${background}],
      "omnibox_text": [${foreground}],
      "toolbar_text": [${foreground}],
      "toolbar_button_icon": [${foreground}],
      "button_background": [${foreground}],

      // New Tab Page colors
      "ntp_background": [${background}],
      "ntp_text": [${foreground}],
      "ntp_link": [${accent}],
      "ntp_section": [${secondary}],

      // Menu colors (hamburger/context menus)
      "menu": [${background}],
      "menu_text": [${foreground}],
      "menu_highlight": [${accent}],
      "menu_border": [${secondary}],
      "menu_button": [${accent}],

      // Scrollbar colors
      "scrollbar_thumb": [${accent}],
      "scrollbar_track": [${background}],

      // Tab colors
      "tab_text": [${foreground}],
      "tab_background_text": [${foreground}],
      "tab_background_text_inactive": [${secondary}],
      "background_tab": [${background}],
      "incognito_tab_background": [${background}]
    },
    "properties": {
      "ntp_background_alignment": "center",
      "ntp_logo_alternate": 0  // Hide default NTP logo
    }
  }
}
EOF
# <========================================================================================>
echo "Pywal Chromium theme generated at ${THEME_DIR}"
# <========================================================================================>