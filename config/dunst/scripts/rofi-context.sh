#!/bin/dash

INPUT=$(cat)
[ -z "$INPUT" ] && exit 0
# Hardcode a universal icon for all actions
ICON="applications-system"
INDEX=$(printf "%s\n" "$INPUT" | awk -v icon="$ICON" '
BEGIN {
    dict["default"] = "Open"
    dict["reply"] = "Reply"
    dict["settings"] = "Settings"
    dict["dialog-ok"] = "OK"
    dict["dialog-cancel"] = "Cancel"
    dict["dismiss"] = "Dismiss"
}
{
    raw = $0
    action_id = raw
    # Check if the string ends with the [notif_id, action_id] block
    if (raw ~ /\][ \t]*$/) {
        last_bracket = 0
        # Scan backwards to find the exact position of the last "["
        for (i = length(raw); i > 0; i--) {
            if (substr(raw, i, 1) == "[") {
                last_bracket = i
                break
            }
        }

        # Extract everything after that "[" and split by the comma
        if (last_bracket > 0) {
            block = substr(raw, last_bracket + 1)
            sub(/\][ \t]*$/, "", block)
            comma = index(block, ",")
            if (comma > 0) {
                action_id = substr(block, comma + 1)
                sub(/^[ \t]+/, "", action_id) # Trim leading spaces
            } else {
                action_id = block
            }
        }
    } else {
        # Fallback: Just strip the leading "[0] "
        sub(/^\[[0-9]+\][ \t]*/, "", action_id)
    }
    # Translate or capitalize the action_id
    if (action_id in dict) {
        display_name = dict[action_id]
    } else {
        display_name = toupper(substr(action_id, 1, 1)) substr(action_id, 2)
    }
    # Output to the final formatter
    printf "%d. %s\t%s\n", NR-1, display_name, icon
}' | awk -F"\t" "{printf \"%s\\0icon\\x1f%s\\n\", \$1, \$2}" | rofi -dmenu -i -show-icons -format i -p "󰍡 Action")
[ -z "$INDEX" ] && exit 1
# Map the selected index back to the exact string Dunst expects
printf "%s\n" "$INPUT" | awk -v r="$((INDEX + 1))" 'NR == r'