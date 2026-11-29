#!/bin/bash
# <====================================>

#   ████████╗███████╗███████╗████████╗
#   ╚══██╔══╝██╔════╝██╔════╝╚══██╔══╝
#      ██║   █████╗  ███████╗   ██║
#      ██║   ██╔══╝  ╚════██║   ██║
#      ██║   ███████╗███████║   ██║
#      ╚═╝   ╚══════╝╚══════╝   ╚═╝

# <====================================>
#           @Author: TheWisker
# <====================================>
#   Launches Wl Compositor for Testing
# <====================================>
#  [Variables] Paths:
# <====================================>
PROJECT_DIR="$(realpath "$(dirname "${BASH_SOURCE[0]}")/..")"
CONFIG_DIR="${PROJECT_DIR}/config"
# <====================================>
#  [Functional] Launch Compositor:
# <====================================>
launch_compositor() {
    local target="${1,,}"
    # Switch on target
    case "${target,,}" in
        hyprland|h)
            echo -e '\nStarting Hyprland...\n'
            Hyprland -c "${CONFIG_DIR}/hypr/hyprland.lua"
            return $?
            ;;
        niri|n)
            echo -e '\nStarting Niri...\n'
            niri --config "${CONFIG_DIR}/niri/config.kdl"
            return $?
            ;;
        *)
            echo -e '\nInvalid or missing compositor.\n'
            echo "Usage: ${0} [hyprland|niri|h|n]"
            return 1
        ;;
    esac
}
# <====================================>
#  [Sequential] Test:
# <====================================>
launch_compositor "$1" || exit 1
# <====================================>
exit 0
# <====================================>