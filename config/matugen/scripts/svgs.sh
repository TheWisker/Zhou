#!/bin/dash
# <====================================>

#   ███████╗██╗   ██╗ ██████╗ ███████╗
#   ██╔════╝██║   ██║██╔════╝ ██╔════╝
#   ███████╗██║   ██║██║  ███╗███████╗
#   ╚════██║╚██╗ ██╔╝██║   ██║╚════██║
#   ███████║ ╚████╔╝ ╚██████╔╝███████║
#   ╚══════╝  ╚═══╝   ╚═════╝ ╚══════╝

# <====================================>
#          @Author: TheWisker
# <====================================>
#   Patches SVGs Colors with Matugen
# <====================================>
#  [Variables] Parameters:
# <====================================>
HERE="$(realpath "$(dirname "$0")")"
# <====================================>
TEMPLATE_TYPE='scheme-expressive'
TEMP_CONFIG='/tmp/matugen_svgs.toml'
SOURCE_SCRIPT="$HERE/../out/svgs.sh"
SEARCH_PATHS="$HERE/../templates/images/layouts $HERE/../templates/images/arrows $HERE/../templates/images/raven.svg"
# <====================================>
#  [Sequential] SVGs:
# <====================================>
. "$SOURCE_SCRIPT"
# <====================================>
#  Initialize transient config
# <====================================>
printf '[config]\nversion_check = false\ncaching = true\n[config.wallpaper]\nset = false\ncommand = "true"\n' > "$TEMP_CONFIG"
# <====================================>
#  Recursively find SVGs
# <====================================>
find -L $SEARCH_PATHS -type f -name '*.svg' -exec dash -c '
    temp_cfg=$1
    shift 1
    for f do
        # Substitute /templates/ with /out/ for the mirrored path
        out_path=$(echo "$f" | sed '\''s|/templates/|/out/|'\'')
        mkdir -p "$(dirname "$out_path")"

        # Extract relative path to create a unique TOML template block name
        rel_path=$(echo "$f" | sed '\''s|.*/templates/||'\'')
        tmpl_name=$(echo "$rel_path" | sed '\''s|/|_|g; s|\.svg$||'\'')

        printf "\n[templates.%s]\n" "$tmpl_name" >> "$temp_cfg"
        printf "input_path = '\''%s'\''\n" "$f" >> "$temp_cfg"
        printf "output_path = '\''%s'\''\n" "$out_path" >> "$temp_cfg"
    done
' dash "$TEMP_CONFIG" {} +
# <====================================>
#  Execute matugen
# <====================================>
matugen --config "$TEMP_CONFIG" --source-color-index 0 --prefer saturation --type "$TEMPLATE_TYPE" image "$WALLPAPER_PATH"
# <====================================>
# Clean up the temporary config
# <====================================>
rm -f "$TEMP_CONFIG"
# <====================================>