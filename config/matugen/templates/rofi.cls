/* <=====================================> *
 *       ██████╗  ██████╗ ███████╗██╗      *
 *       ██╔══██╗██╔═══██╗██╔════╝██║      *
 *       ██████╔╝██║   ██║█████╗  ██║      *
 *       ██╔══██╗██║   ██║██╔══╝  ██║      *
 *       ██║  ██║╚██████╔╝██║     ██║      *
 *       ╚═╝  ╚═╝ ╚═════╝ ╚═╝     ╚═╝      *
 * <=====================================> *
 *            @author: TheWisker           *
 *             @version: 1.7.5             *
 *         @docs: man rofi-theme(5)        *
 *  https://github.com/TheWisker/Dotfiles  *
 * <=====================================> */
* {
/* <=======================================================================================================>  *
 *   Global Properties:                                                                                       *
 * <=======================================================================================================>  */
    cursor: {{colors.primary.default.hex}};
    color0: {{colors.surface.default.hex}};
    color1: {{colors.primary.default.hex}};
    color2: {{colors.error.default.hex}};
    color3: {{colors.tertiary.default.hex}};
    color4: {{colors.secondary.default.hex}};
    color5: {{colors.primary_container.default.hex}};
    color6: {{colors.secondary_container.default.hex}};
    color7: {{colors.on_surface.default.hex}};
    color8: {{colors.surface_container_high.default.hex}};
    color9: {{colors.primary.default.hex}};
    color10: {{colors.error.default.hex}};
    color11: {{colors.tertiary.default.hex}};
    color12: {{colors.secondary.default.hex}};
    color13: {{colors.on_primary_container.default.hex}};
    color14: {{colors.on_secondary_container.default.hex}};
    color15: {{colors.on_surface_variant.default.hex}};
    foreground: {{colors.on_surface.default.hex}};
    background: {{colors.surface.default.hex}}99;
    wallpaper: "{{image}}";
    selected-urgent: linear-gradient(45, {{colors.primary.default.hex}}, {{colors.error.default.hex}});
    selected-active: linear-gradient(45, {{colors.primary.default.hex}}, {{colors.tertiary.default.hex}});
/* <=======================================================================================================>  */
}
