#!/bin/sh
# <=====================================================================>
#   [Variables] Icons:
# <=====================================================================>
ICON_FLOATING="󱂬  "
ICON_PINNED="󰐃"
ICON_SWALLOWING="ᗧ"

# <=====================================================================>
#   [Core] Test State Setter
# <=====================================================================>
f="${1:-0}"
p="${2:-0}"
s="${3:-0}"

st=""
[ "$f" = "1" ] && st="${st}$ICON_FLOATING "
[ "$p" = "1" ] && st="${st}$ICON_PINNED "
[ "$s" = "1" ] && st="${st}$ICON_SWALLOWING "

st="$(printf "%s" "$st" | awk '$1=$1')"

if [ -n "$st" ]; then
    ironbar var set show_window "1" >/dev/null 2>&1
    ironbar var set win_states "$st" >/dev/null 2>&1
    ironbar style add-class window-custom "win-has-state" >/dev/null 2>&1
else
    ironbar var set show_window "0" >/dev/null 2>&1
    ironbar var set win_states "" >/dev/null 2>&1
    ironbar style remove-class window-custom "win-has-state" >/dev/null 2>&1
fi