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
    # Recursively find all files and symlinks in the source directory
    find "$src" \( -type f -o -type l \) -print0 | while IFS= read -r -d '' file; do
        # Determine the relative path to file
        local relative="${file#$src/}"
        local target="${dest}/${relative}"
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
