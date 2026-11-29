#!/bin/bash
# <============================================================================================>

#    █████╗ ███╗   ███╗██╗   ██╗     ██╗ ██████╗ ██████╗ ███╗   ██╗███████╗   ███████╗██╗  ██╗
#   ██╔══██╗████╗ ████║╚██╗ ██╔╝     ██║██╔════╝██╔═══██╗████╗  ██║██╔════╝   ██╔════╝██║  ██║
#   ███████║██╔████╔██║ ╚████╔╝█████╗██║██║     ██║   ██║██╔██╗ ██║███████╗   ███████╗███████║
#   ██╔══██║██║╚██╔╝██║  ╚██╔╝ ╚════╝██║██║     ██║   ██║██║╚██╗██║╚════██║   ╚════██║██╔══██║
#   ██║  ██║██║ ╚═╝ ██║   ██║        ██║╚██████╗╚██████╔╝██║ ╚████║███████║██╗███████║██║  ██║
#   ╚═╝  ╚═╝╚═╝     ╚═╝   ╚═╝        ╚═╝ ╚═════╝ ╚═════╝ ╚═╝  ╚═══╝╚══════╝╚═╝╚══════╝╚═╝  ╚═╝

# <============================================================================================>
#                                      @Author: TheWisker
# <============================================================================================>
#                             Patch Amy theme with Matugen's colors
# <============================================================================================>
#  Import colors from matugen
# <============================================================================================>
. ~/.config/matugen/out/colors.sh
# <============================================================================================>
#  Define general variables
# <============================================================================================>
THEME="Amy"
THEMEPATH="/usr/share/icons/${THEME}"
# <============================================================================================>
#  Make general folder
# <============================================================================================>
mkdir -p ~/.icons/"${THEME}/places/64"
# <============================================================================================>
#  Copy icons to patch
# <============================================================================================>
cp "${THEMEPATH}/places/64/folder.svg"  ~/.icons/"${THEME}/places/64"
cp "${THEMEPATH}/places/64/folder-documents.svg"  ~/.icons/"${THEME}/places/64"
cp "${THEMEPATH}/places/64/folder-downloads.svg"  ~/.icons/"${THEME}/places/64"
cp "${THEMEPATH}/places/64/folder-download.svg"  ~/.icons/"${THEME}/places/64"
cp "${THEMEPATH}/places/64/folder-templates.svg"  ~/.icons/"${THEME}/places/64"
cp "${THEMEPATH}/places/64/folder-public.svg"  ~/.icons/"${THEME}/places/64"
cp "${THEMEPATH}/places/64/folder-publicshare.svg"  ~/.icons/"${THEME}/places/64"
cp "${THEMEPATH}/places/64/user-desktop.svg"  ~/.icons/"${THEME}/places/64"
cp "${THEMEPATH}/places/64/desktop.svg"  ~/.icons/"${THEME}/places/64"
# <============================================================================================>
#  Patch icons with pywal's colors
# <============================================================================================>
sed -i "s/0088[Ff][Ff]/${color1}/g" ~/.icons/"${THEME}/places/64/folder.svg"
sed -i "s/#73[Dd]9[Ff][Ff]/${color2}/g" ~/.icons/"${THEME}/places/64/folder.svg"
sed -i "s/#138[Cc]9[Ff]/${color8}/g" ~/.icons/"${THEME}/places/64/folder.svg"
# <============================================================================================>
sed -i "s/#5[Aa]9[Cc][Ff][Ee]/${color1}/g" ~/.icons/"${THEME}/places/64/folder-documents.svg"
sed -i "s/#73[Dd]9[Ff][Ff]/${color2}/g" ~/.icons/"${THEME}/places/64/folder-documents.svg"
sed -i "s/#61[Cc]0[Cc][Ff]/${color8}/g" ~/.icons/"${THEME}/places/64/folder-documents.svg"
# <============================================================================================>
sed -i "s/#73[Dd]9[Ff][Ff]/${color2}/g" ~/.icons/"${THEME}/places/64/folder-downloads.svg"
# <============================================================================================>
sed -i "s/#73[Dd]9[Ff][Ff]/${color2}/g" ~/.icons/"${THEME}/places/64/folder-download.svg"
# <============================================================================================>
sed -i "s/#[Ff][Ff][Cc][Cc][Aa][Aa]/${color2}/g" ~/.icons/"${THEME}/places/64/folder-templates.svg"
# <============================================================================================>
sed -i "s/#87[Dd]1[Dd][Aa]/${color2}/g" ~/.icons/"${THEME}/places/64/folder-public.svg"
# <============================================================================================>
sed -i "s/#87[Dd]1[Dd][Aa]/${color2}/g" ~/.icons/"${THEME}/places/64/folder-publicshare.svg"
# <============================================================================================>
sed -i "s/#3[Bb][Bb]1[Cc]4/${color4}/g" ~/.icons/"${THEME}/places/64/desktop.svg"
sed -i "s/#3[Bb][Bb]1[Cc]4/${color4}/g" ~/.icons/"${THEME}/places/64/desktop.svg"
sed -i "s/#17888[Cc]/${color3}/g" ~/.icons/"${THEME}/places/64/desktop.svg"
sed -i "s/#17888[Cc]/${color3}/g" ~/.icons/"${THEME}/places/64/desktop.svg"
# <============================================================================================>
sed -i "s/#3[Bb][Bb]1[Cc]4/${color4}/g" ~/.icons/"${THEME}/places/64/user-desktop.svg"
sed -i "s/#1[Dd]71[Aa][Ff]/${color4}/g" ~/.icons/"${THEME}/places/64/user-desktop.svg"
sed -i "s/#17888[Cc]/${color3}/g" ~/.icons/"${THEME}/places/64/user-desktop.svg"
sed -i "s/#3[Ee]7[Bb][Bb][Ff]/${color3}/g" ~/.icons/"${THEME}/places/64/user-desktop.svg"
# <============================================================================================>