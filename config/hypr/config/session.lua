-- ========================================================>

--  ███████╗███████╗███████╗███████╗██╗ ██████╗ ███╗   ██╗
--  ██╔════╝██╔════╝██╔════╝██╔════╝██║██╔═══██╗████╗  ██║
--  ███████╗█████╗  ███████╗███████╗██║██║   ██║██╔██╗ ██║
--  ╚════██║██╔══╝  ╚════██║╚════██║██║██║   ██║██║╚██╗██║
--  ███████║███████╗███████║███████║██║╚██████╔╝██║ ╚████║
--  ╚══════╝╚══════╝╚══════╝╚══════╝╚═╝ ╚═════╝ ╚═╝  ╚═══╝
-- ========================================================>
-- ================== @author TheWisker ===================>
-- ============= https://github.com/TheWisker =============>
-- ========================================================>
--  [Module] Table:
-- ========================================================>
local this = {}
-- ========================================================>
-- [Module] Config:
-- ========================================================>
this.name = 'hyprland'
this.prompt_timeout = 10
-- ========================================================>
--  [Imports] Lua:
-- ========================================================>
local format = string.format
-- ========================================================>
-- [Scripts] Session:
-- ========================================================>
--  Prompts the user graphically to restore last session
-- ========================================================>
this.code_restore = format([=[
    TIMEOUT=%d
    FOUND=false
    SESSION='%s'
    TITLE='Session Restore'
    ICON_NAME='dialog-information'
    # Regex for hyprflow output format
    REGEX="^[[:space:]]*${SESSION}[[:space:]]*[-—][[:space:]]*([0-9]+)[[:space:]]*windows?[[:space:]]*\(([^)]+)\)"
    # Check for target session and extract metadata
    while IFS= read -r line; do
        if [[ $line =~ $REGEX ]]; then
            windows="${BASH_REMATCH[1]}"
            datetime="${BASH_REMATCH[2]}"
            FOUND=true
            break
        fi
    done < <(hyprflow list)
    # Check if target session was found
    [[ "$FOUND" == 'false' ]] && exit
    # Set custom text with metadata
    TEXT="
    <span size='x-large' weight='bold'>Session Restore</span>

    Found a saved session entry

    <span size='large' weight='bold'>${windows} windows</span>
    <span size='small'><i>${datetime}</i></span>

    Would you like to restore it or skip?
    "
    # Launch GUI window
    yad --form \
        --width=400 \
        --height=150 \
        --borders=16 \
        --text="$TEXT" \
        --title="$TITLE" \
        --text-align=center \
        --timeout="$TIMEOUT" \
        --buttons-layout=spread \
        --timeout-indicator=top \
        --fixed --sticky --on-top --center \
        --window-icon="$ICON_NAME" \
        --button='Restore:0' \
        --button='Skip:1' \
        --class=hyprbash \
        --skip-taskbar
    # Process exit status
    case "$?" in
        0|70)
            hyprflow restore --max-age 72h hyprland
        ;;
    esac
]=], this.prompt_timeout, this.name)
-- ========================================================>
return this
-- ========================================================>
