#!/bin/bash
# <===========================================================>

#   ███████╗██╗   ██╗███╗   ███╗██╗     ██╗███╗   ██╗██╗  ██╗
#   ██╔════╝╚██╗ ██╔╝████╗ ████║██║     ██║████╗  ██║██║ ██╔╝
#   ███████╗ ╚████╔╝ ██╔████╔██║██║     ██║██╔██╗ ██║█████╔╝
#   ╚════██║  ╚██╔╝  ██║╚██╔╝██║██║     ██║██║╚██╗██║██╔═██╗
#   ███████║   ██║   ██║ ╚═╝ ██║███████╗██║██║ ╚████║██║  ██╗
#   ╚══════╝   ╚═╝   ╚═╝     ╚═╝╚══════╝╚═╝╚═╝  ╚═══╝╚═╝  ╚═╝

# <===========================================================>
#                      @Author: TheWisker
# <===========================================================>
#          Symlink Zhou config to /etc/skel/.config
#                             or
#                         ~/.config
# <===========================================================>
#  [Variables] Paths:
# <===========================================================>
SRC_PATH="$(cd "$(dirname "$0")/../config" && pwd)"
DST_PATH_USR="${HOME}/.config"
DST_PATH_SYS='/etc/skel/.config'
HOST="$(tr -d '[:space:]' < /etc/hostname 2>/dev/null || uname -n)"
# <===========================================================>
MODE="${1:-}"
# <===========================================================>
#  [Functional] Symlink:
# <===========================================================>
#  Link files from source to destination
# <===========================================================>
link_files() {
    local src="$1" dest="$2"
    # Check if source directory exists
    [[ -d "$src" ]] || { echo "Source directory '${src}' does not exist!"; return 1; }
    # Create destination directory if it doesn't exist
    [[ -d "$dest" ]] || { echo "Creating directory '${dest}'..."; mkdir -p "$dest"; }
    echo "Symlinking Zhou configs to '${dest}'..."
    # Collect winning source per destination path (@<host> overrides shared base)
    local -A selected=()
    while IFS= read -r -d '' file; do
        # Determine the relative path to file
        local relative="${file#$src/}"
        local base="$(basename "$relative")"
        local dir="$(dirname "$relative")"
        local target_rel="$relative"
        local override=0
        # Handle @<host> suffix overrides (skip files targeting other hosts)
        if [[ "$base" =~ ^(.+)@([^/@]+)$ ]]; then
            local file_stem="${BASH_REMATCH[1]}"
            local file_host="${BASH_REMATCH[2]}"
            [[ "$file_host" == "$HOST" ]] || continue
            [[ "$dir" == "." ]] && target_rel="$file_stem" || target_rel="${dir}/${file_stem}"
            override=1
        fi
        # Prefer host-specific override over shared base regardless of find order
        if [[ -z "${selected[$target_rel]:-}" || $override -eq 1 ]]; then
            selected["$target_rel"]="$file"
        fi
    done < <(find "$src" \( -type f -o -type l \) -print0)
    # Symlink selected files to destination
    local relative file target
    for relative in "${!selected[@]}"; do
        file="${selected[$relative]}"
        target="${dest}/${relative}"
        # Validate shebang and grant execution to the source file (skip broken symlinks)
        if [[ -f "$file" ]]; then
            read -r line < "$file"
            [[ $line =~ ^#!.*(bash|dash|sh) ]] && chmod +x "$file"
        fi
        # Create the necessary directories in destination
        mkdir -p "$(dirname "$target")"
        # Link the file
        echo -n "> Linking '${relative}'... "
        ln -sf "$file" "$target" && echo "[OK]" || echo "[FAIL]"
    done
    # Delete broken symlinks targeting files in our source
    find "$dest" -type l -lname "${src}/*" -xtype l -delete -print | while IFS= read -r del; do
        echo "> Deleted '${del}'"
    done
}
# <===========================================================>
#  [Sequential] Symlink:
# <===========================================================>
#  Link Zhou config
# <===========================================================>
if [[ -z "$MODE" ]]; then
    if [[ $EUID -eq 0 ]]; then
        MODE='system'
    else
        MODE='user'
    fi
fi
# <===========================================================>
case "$MODE" in
    system) link_files "$SRC_PATH" "$DST_PATH_SYS";;
    user) link_files "$SRC_PATH" "$DST_PATH_USR";;
    *) echo "Usage: ${0} [system|user]"; exit 1;;
esac
# <===========================================================>
echo 'Operation finished successfully!'
# <===========================================================>
exit 0
# <===========================================================>
