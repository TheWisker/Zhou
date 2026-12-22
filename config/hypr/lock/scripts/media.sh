#!/bin/dash
# <====================================================================>

#   ██╗  ██╗██╗   ██╗██████╗ ██████╗ ██╗      ██████╗  ██████╗██╗  ██╗
#   ██║  ██║╚██╗ ██╔╝██╔══██╗██╔══██╗██║     ██╔═══██╗██╔════╝██║ ██╔╝
#   ███████║ ╚████╔╝ ██████╔╝██████╔╝██║     ██║   ██║██║     █████╔╝
#   ██╔══██║  ╚██╔╝  ██╔═══╝ ██╔══██╗██║     ██║   ██║██║     ██╔═██╗
#   ██║  ██║   ██║   ██║     ██║  ██║███████╗╚██████╔╝╚██████╗██║  ██╗
#   ╚═╝  ╚═╝   ╚═╝   ╚═╝     ╚═╝  ╚═╝╚══════╝ ╚═════╝  ╚═════╝╚═╝  ╚═╝

# <====================================================================>
#                         @Author: TheWisker
# <====================================================================>
#                        Hyprlock Media Script
# <====================================================================>
#  [Variables] Icons:
# <====================================================================>
i_ell='…'
i_prev='󰒮'
i_play='󰐊'
i_pause='󰏤'
i_next='󰒭'
i_cell='▓▒░▒▓'
i_peak_l='▌'
i_peak_r='▐'
i_prog='▓▓'
i_prog_l='▌▶'
i_prog_r='◀▐'
i_side_t='▁▁▁▁▁'
i_side_b='▔▔▔▔▔'
# <====================================================================>
#  [Variables] Config:
# <====================================================================>
cava_fps='24'
cava_bars='62'
cava_cols='10'
cava_min='2'
spine_offset='0'
# <====================================================================>
#  [Variables] Defaults:
# <====================================================================>
DEFAULT_ART="${HOME}/.config/matugen/out/images/vinyl.png"
def_title='No Media'
def_artist='Idle'
def_time='0:0'
# <====================================================================>
#  [Variables] Cache:
# <====================================================================>
CACHE_STATE='/dev/shm/hyprlock_mpris'
CACHE_ART='/dev/shm/hyprlock_art.img'
CACHE_URL='/dev/shm/hyprlock_art.url'
CACHE_MONS='/dev/shm/hyprlock_mons'
CACHE_SEEK_LCK='/dev/shm/hyprlock_seek.lck'
# <====================================================================>
CACHE_CAVA_CFG='/dev/shm/hyprlock_cava.conf'
CACHE_CAVA_OUT='/dev/shm/hyprlock_cava.out'
CACHE_CAVA_PID='/dev/shm/hyprlock_cava.pid'
CACHE_CAVA_LCK='/dev/shm/hyprlock_cava.lck'
CACHE_SPINE_L='/dev/shm/hyprlock_spine_left'
CACHE_SPINE_R='/dev/shm/hyprlock_spine_right'
CACHE_SPINE_CLR='/dev/shm/hyprlock_spine.colors'
# <====================================================================>
mode="$1"; shift
# <====================================================================>
#  [Functions] Media:
# <====================================================================>
#  Stop cava worker cleanly
# <====================================================================>
stop_cava() {
    if [ -f "$CACHE_CAVA_PID" ]; then
        read -r c_pid 2>/dev/null < "$CACHE_CAVA_PID"
        rm -f "$CACHE_CAVA_PID" "$CACHE_CAVA_OUT" "$CACHE_SPINE_L" "$CACHE_SPINE_R"
        [ -n "$c_pid" ] && kill "$c_pid" 2>/dev/null
        pkill -f "$CACHE_CAVA_CFG" 2>/dev/null
        rmdir "$CACHE_CAVA_LCK" 2>/dev/null
    fi
}
# <====================================================================>
#  Refresh RAM state cache (status, position, length, metadata)
# <====================================================================>
update_cache() {
    tab="$(printf '\t')"
    raw="$(playerctl metadata --format "{{status}}${tab}{{position}}${tab}{{mpris:length}}${tab}{{title}}${tab}{{artist}}${tab}{{mpris:artUrl}}" 2>/dev/null)"
    [ -z "$raw" ] && { rm -f "$CACHE_STATE" "$CACHE_MONS"; stop_cava; return 1; }
    printf '%s\n' "$raw" > "${CACHE_STATE}.$$" && mv -f "${CACHE_STATE}.$$" "$CACHE_STATE"
    return 0
}
# <====================================================================>
#  Spawn single self-terminating cava worker on demand (atomic + 0-fork)
# <====================================================================>
ensure_cava() {
    if [ -f "$CACHE_CAVA_PID" ]; then
        read -r c_pid 2>/dev/null < "$CACHE_CAVA_PID"
        [ -n "$c_pid" ] && [ -d "/proc/${c_pid}" ] && return 0
    fi
    mkdir "$CACHE_CAVA_LCK" 2>/dev/null || return 0
    if [ -f "$CACHE_CAVA_PID" ]; then
        read -r c_pid 2>/dev/null < "$CACHE_CAVA_PID"
        if [ -n "$c_pid" ] && [ -d "/proc/${c_pid}" ]; then
            rmdir "$CACHE_CAVA_LCK" 2>/dev/null
            return 0
        fi
    fi
    if ! command -v cava >/dev/null 2>&1; then
        rmdir "$CACHE_CAVA_LCK" 2>/dev/null
        return 1
    fi
    hl_pid="$(pidof -s 'hyprlock')"
    pkill -f "$CACHE_CAVA_CFG" 2>/dev/null
    printf '[general]\nframerate = %s\nbars = %s\nsleep_timer = 0\n[output]\nmethod = raw\nraw_target = /dev/stdout\ndata_format = ascii\nascii_max_range = %s\n' \
        "$cava_fps" "$cava_bars" "$((cava_cols - cava_min))" > "$CACHE_CAVA_CFG"
    # Use bash to safely close multi-digit FDs (>= 10) inherited from hyprlock popen()
    setsid bash -c '
        for fd in /proc/self/fd/*; do
            fd="${fd##*/}"
            (( fd > 2 )) && eval "exec ${fd}>&-" 2>/dev/null
        done
        cava -p "$1" 2>/dev/null | while IFS= read -r line; do
            if [[ ( -n "$2" && ! -d "/proc/$2" ) || ! -f "$3" ]]; then
                pkill -P $$ 2>/dev/null
                break
            fi
            printf "%s\n" "$line" > "${4}.$$" && mv -f "${4}.$$" "$4"
            if [[ -f "$5" && -f "$6" ]]; then
                IFS="	" read -r _sp_pri _sp_ter _sp_rem < "$6"
                awk -F '\t' \
                    -v cava="$line" -v rows="$7" -v cols="$8" -v min_h="$9" \
                    -v pri="$_sp_pri" -v ter="$_sp_ter" -v rem="$_sp_rem" \
                    -v out_l="${10}" -v out_r="${11}" \
                    -v cell='▓▒░▒▓' -v peak_l='▌' -v peak_r='▐' \
                    -v prog='▓▓' -v prog_l='▌▶' -v prog_r='◀▐' \
                    -v side_t='▁▁▁▁▁' -v side_b='▔▔▔▔▔' '
                    $1 == "Playing" {
                        rows += 0; cols += 0; min_h += 0
                        if (min_h < 1) min_h = 1
                        b[0] = ""; bt[0] = ""; bb[0] = ""; prog_body = ""
                        for (c = 1; c < cols; c++) {
                            b[c] = b[c - 1] cell; bt[c] = bt[c - 1] side_t; bb[c] = bb[c - 1] side_b; prog_body = prog_body prog
                        }
                        for (h = min_h; h <= cols; h++) {
                            bar_l[h] = b[h - 1] peak_l; bar_r[h] = peak_r b[h - 1]
                        }
                        prog_l_str = prog_body prog_l; prog_r_str = prog_r prog_body
                        pos = $2 + 0; len = ($3 > 0 ? $3 : 1); ratio = pos / len
                        if (ratio < 0.0) ratio = 0.0; else if (ratio > 1.0) ratio = 1.0
                        prog_row = int(ratio * (rows - 1) + 1.5)
                        if (prog_row < 1) prog_row = 1; else if (prog_row > rows) prog_row = rows
                        s_rem = "<span foreground=\x27" rem "\x27>"; s_pri = "<span foreground=\x27" pri "\x27>"
                        s_ter = "<span foreground=\x27" ter "\x27>"; s_end = "</span>\n"
                        n_cava = split(cava, cv, ";")
                        h = (rows <= n_cava) ? min_h + int(cv[rows]) : min_h
                        if (h < min_h) h = min_h; else if (h > cols) h = cols
                        if (prog_row == rows) {
                            ol = s_ter bt[h - 1] s_end s_ter prog_l_str s_end
                            or_ = s_ter bt[h - 1] s_end s_ter prog_r_str s_end
                        } else {
                            ol = s_rem bt[h - 1] s_end s_rem bar_l[h] s_end
                            or_ = s_rem bt[h - 1] s_end s_rem bar_r[h] s_end
                            for (r = rows - 1; r > prog_row; r--) {
                                h = (r <= n_cava) ? min_h + int(cv[r]) : min_h
                                if (h < min_h) h = min_h; else if (h > cols) h = cols
                                ol = ol s_rem bar_l[h] s_end; or_ = or_ s_rem bar_r[h] s_end
                            }
                            ol = ol s_ter prog_l_str s_end; or_ = or_ s_ter prog_r_str s_end
                        }
                        if (prog_row == 1) {
                            h = (1 <= n_cava) ? min_h + int(cv[1]) : min_h
                            if (h < min_h) h = min_h; else if (h > cols) h = cols
                            ol = ol s_ter bb[h - 1] s_end; or_ = or_ s_ter bb[h - 1] s_end
                        } else {
                            for (r = prog_row - 1; r >= 1; r--) {
                                h = (r <= n_cava) ? min_h + int(cv[r]) : min_h
                                if (h < min_h) h = min_h; else if (h > cols) h = cols
                                ol = ol s_pri bar_l[h] s_end; or_ = or_ s_pri bar_r[h] s_end
                            }
                            ol = ol s_pri bb[h - 1] s_end; or_ = or_ s_pri bb[h - 1] s_end
                        }
                        printf "%s", ol > (out_l ".tmp"); close(out_l ".tmp")
                        printf "%s", or_ > (out_r ".tmp"); close(out_r ".tmp")
                        exit
                    }
                ' "$5" 2>/dev/null
                [[ -f "${10}.tmp" ]] && mv -f "${10}.tmp" "${10}"
                [[ -f "${11}.tmp" ]] && mv -f "${11}.tmp" "${11}"
            fi
        done
    ' _ "$CACHE_CAVA_CFG" "$hl_pid" "$CACHE_CAVA_PID" "$CACHE_CAVA_OUT" "$CACHE_STATE" "$CACHE_SPINE_CLR" "$cava_bars" "$cava_cols" "$cava_min" "$CACHE_SPINE_L" "$CACHE_SPINE_R" </dev/null >/dev/null 2>&1 &
    printf '%s\n' "$!" > "${CACHE_CAVA_PID}.$$" && mv -f "${CACHE_CAVA_PID}.$$" "$CACHE_CAVA_PID"
    rmdir "$CACHE_CAVA_LCK" 2>/dev/null
}
# <====================================================================>
#  [Sequential] Media:
# <====================================================================>
#  Switch on mode
# <====================================================================>
case "$mode" in
    'info')
        c_fg="#${1}"
        c_dim="#${2}"
        c_pri="#${3}"
        if ! update_cache; then
            if [ -n "$DEFAULT_ART" ]; then
                def_url="file://${DEFAULT_ART#file://}"
                old_url=''
                [ -f "$CACHE_URL" ] && read -r old_url 2>/dev/null < "$CACHE_URL"
                [ "$def_url" != "$old_url" ] && pkill -USR2 'hyprlock'
            fi
            printf '<span foreground=\047%s\047 weight=\047bold\047>%s</span>\n<span foreground=\047%s\047>%s</span>\n<span foreground=\047%s\047 size=\047smaller\047>%s</span>\n' \
                "$c_fg" "$def_title" "$c_dim" "$def_artist" "$c_pri" "$def_time"
            exit 0
        fi
        # Update image when track changes
        IFS="$(printf '\t')" read -r status _ _ _ fifth url 2>/dev/null < "$CACHE_STATE"
        [ -z "$url" ] && case "$fifth" in 'file://'*|'http://'*|'https://'*) url="$fifth" ;; esac
        if [ "$status" != 'Playing' ] && [ "$status" != 'Paused' ]; then
            url=''
        fi
        [ -z "$url" ] && [ -n "$DEFAULT_ART" ] && url="file://${DEFAULT_ART#file://}"
        old_url=''
        [ -f "$CACHE_URL" ] && read -r old_url 2>/dev/null < "$CACHE_URL"
        [ -n "$url" ] && [ "$url" != "$old_url" ] && pkill -USR2 'hyprlock'
        # Output formatted info
        awk -F '\t' \
            -v fg="$c_fg" \
            -v dim="$c_dim" \
            -v pri="$c_pri" \
            -v ell="$i_ell" \
            -v d_title="$def_title" \
            -v d_artist="$def_artist" \
            -v d_time="$def_time" '
            function scroll(s, ts, w,    l, d, n, t, k) {
                l = length(s)
                if (l <= w) return s
                d = l - w + 2
                n = int((d + 1) / 2)
                t = ts % (2 * n + 2)
                if (t <= 1) k = 0
                else if (t <= n) k = (t - 1) * 2
                else if (t <= n + 2) k = d
                else k = (2 * n + 2 - t) * 2
                if (k > d) k = d
                if (k == 0) return substr(s, 1, w - 1) ell
                if (k == d) return ell substr(s, l - w + 2, w - 1)
                return ell substr(s, k + 1, w - 2) ell
            }
            $1 == "Playing" || $1 == "Paused" {
                matched = 1
                ts = systime()
                pos = int($2 / 1000000)
                len = int($3 / 1000000)
                title  = ($4 != "" ? $4 : "Unknown Track")
                artist = ($5 != "" ? $5 : "Unknown Artist")

                title  = scroll(title, ts, 34)
                artist = scroll(artist, ts, 34)

                gsub(/&/, "\x26amp;", title);  gsub(/</, "\x26lt;", title);  gsub(/>/, "\x26gt;", title)
                gsub(/&/, "\x26amp;", artist); gsub(/</, "\x26lt;", artist); gsub(/>/, "\x26gt;", artist)

                t_str = sprintf("%02d:%02d / %02d:%02d", int(pos/60), pos%60, int(len/60), len%60)
                printf "<span foreground=\x27%s\x27 weight=\x27bold\x27>%s</span>\n<span foreground=\x27%s\x27>%s</span>\n<span foreground=\x27%s\x27 size=\x27smaller\x27>%s</span>\n", fg, title, dim, artist, pri, t_str
                exit
            }
            END {
                if (!matched) {
                    printf "<span foreground=\x27%s\x27 weight=\x27bold\x27>%s</span>\n<span foreground=\x27%s\x27>%s</span>\n<span foreground=\x27%s\x27 size=\x27smaller\x27>%s</span>\n", fg, d_title, dim, d_artist, pri, d_time
                }
            }
        ' "$CACHE_STATE"
        ;;
    'art')
        [ -f "$CACHE_STATE" ] || update_cache
        status=''; fifth=''; url=''
        if [ -f "$CACHE_STATE" ]; then
            IFS="$(printf '\t')" read -r status _ _ _ fifth url 2>/dev/null < "$CACHE_STATE"
            [ -z "$url" ] && case "$fifth" in 'file://'*|'http://'*|'https://'*) url="$fifth" ;; esac
        fi
        if [ "$status" != 'Playing' ] && [ "$status" != 'Paused' ]; then
            url=''
        fi
        [ -z "$url" ] && [ -n "$DEFAULT_ART" ] && url="file://${DEFAULT_ART#file://}"
        [ -z "$url" ] && exit 0
        old_url=''
        [ -f "$CACHE_URL" ] && read -r old_url 2>/dev/null < "$CACHE_URL"
        if [ "$url" != "$old_url" ] || [ ! -f "$CACHE_ART" ]; then
            case "$url" in
                'file://'*)
                    ffmpeg -y -loglevel quiet -i "${url#file://}" \
                        -vf 'crop=min(iw\,ih):min(iw\,ih)' -frames:v 1 \
                        -f image2 -c:v png "${CACHE_ART}.$$" 2>/dev/null
                    ;;
                'http://'*|'https://'*)
                    curl -sL --max-time 2 "$url" 2>/dev/null | \
                        ffmpeg -y -loglevel quiet -i 'pipe:0' \
                        -vf 'crop=min(iw\,ih):min(iw\,ih)' -frames:v 1 \
                        -f image2 -c:v png "${CACHE_ART}.$$" 2>/dev/null
                    ;;
                *) exit 0 ;;
            esac
            if [ -f "${CACHE_ART}.$$" ]; then
                mv -f "${CACHE_ART}.$$" "$CACHE_ART" && printf '%s\n' "$url" > "$CACHE_URL"
            fi
        fi
        [ -f "$CACHE_ART" ] && printf '%s\n' "$CACHE_ART"
        ;;
    'btn')
        btn_type="${1}"
        status=''
        [ -f "$CACHE_STATE" ] && read -r status _ 2>/dev/null < "$CACHE_STATE"
        case "$btn_type" in
            'prev') printf '%s\n' "$i_prev" ;;
            'play') [ "$status" = 'Playing' ] && printf '%s\n' "$i_pause" || printf '%s\n' "$i_play" ;;
            'next') printf '%s\n' "$i_next" ;;
        esac
        ;;
    'ctl')
        action="${1}"
        playerctl "$action" 2>/dev/null
        update_cache
        pkill -USR2 'hyprlock'
        ;;
    'spine')
        side="${1}"
        c_pri="#${2}"
        c_ter="#${3}"
        c_rem="#${4}"
        [ ! -f "$CACHE_STATE" ] && { stop_cava; exit 0; }
        clr_val="${c_pri}	${c_ter}	${c_rem}"
        cur_clr=''
        [ -f "$CACHE_SPINE_CLR" ] && read -r cur_clr 2>/dev/null < "$CACHE_SPINE_CLR"
        [ "$clr_val" != "$cur_clr" ] && printf '%s\n' "$clr_val" > "${CACHE_SPINE_CLR}.$$" && mv -f "${CACHE_SPINE_CLR}.$$" "$CACHE_SPINE_CLR"
        read -r status _ 2>/dev/null < "$CACHE_STATE"
        if [ "$status" = 'Playing' ]; then
            ensure_cava
            if [ "$side" = 'left' ] && [ -f "$CACHE_SPINE_L" ]; then
                cat "$CACHE_SPINE_L"
                exit 0
            elif [ "$side" = 'right' ] && [ -f "$CACHE_SPINE_R" ]; then
                cat "$CACHE_SPINE_R"
                exit 0
            fi
            cava_line=''
            [ -f "$CACHE_CAVA_OUT" ] && read -r cava_line 2>/dev/null < "$CACHE_CAVA_OUT"
        elif [ "$status" = 'Paused' ]; then
            stop_cava
            cava_line=''
        else
            exit 0
        fi
        # Render vertical cava equalizer + progress bar
        awk -F '\t' \
            -v side="$side" \
            -v cava="$cava_line" \
            -v rows="$cava_bars" \
            -v cols="$cava_cols" \
            -v min_h="$cava_min" \
            -v pri="$c_pri" \
            -v ter="$c_ter" \
            -v rem="$c_rem" \
            -v cell="$i_cell" \
            -v peak_l="$i_peak_l" \
            -v peak_r="$i_peak_r" \
            -v prog="$i_prog" \
            -v prog_l="$i_prog_l" \
            -v prog_r="$i_prog_r" \
            -v side_t="$i_side_t" \
            -v side_b="$i_side_b" '
            $1 == "Playing" || $1 == "Paused" {
                rows += 0; cols += 0; min_h += 0
                if (min_h < 1) min_h = 1

                b[0] = ""; bt[0] = ""; bb[0] = ""; prog_body = ""
                for (c = 1; c < cols; c++) {
                    b[c] = b[c - 1] cell
                    bt[c] = bt[c - 1] side_t
                    bb[c] = bb[c - 1] side_b
                    prog_body = prog_body prog
                }

                if (side == "left") {
                    for (h = min_h; h <= cols; h++) bar[h] = b[h - 1] peak_l
                    prog_str = prog_body prog_l
                } else {
                    for (h = min_h; h <= cols; h++) bar[h] = peak_r b[h - 1]
                    prog_str = prog_r prog_body
                }

                pos = $2 + 0
                len = ($3 > 0 ? $3 : 1)
                ratio = pos / len
                if (ratio < 0.0) ratio = 0.0
                else if (ratio > 1.0) ratio = 1.0

                prog_row = int(ratio * (rows - 1) + 1.5)
                if (prog_row < 1) prog_row = 1
                else if (prog_row > rows) prog_row = rows

                s_rem = "<span foreground=\x27" rem "\x27>"
                s_pri = "<span foreground=\x27" pri "\x27>"
                s_ter = "<span foreground=\x27" ter "\x27>"
                s_end = "</span>\n"

                if ($1 == "Playing") {
                    n_cava = split(cava, cv, ";")
                    h = (rows <= n_cava) ? min_h + int(cv[rows]) : min_h
                    if (h < min_h) h = min_h
                    else if (h > cols) h = cols
                    if (prog_row == rows) {
                        out = s_ter bt[h - 1] s_end s_ter prog_str s_end
                    } else {
                        out = s_rem bt[h - 1] s_end s_rem bar[h] s_end
                        for (r = rows - 1; r > prog_row; r--) {
                            h = (r <= n_cava) ? min_h + int(cv[r]) : min_h
                            if (h < min_h) h = min_h
                            else if (h > cols) h = cols
                            out = out s_rem bar[h] s_end
                        }
                        out = out s_ter prog_str s_end
                    }
                    if (prog_row == 1) {
                        h = (1 <= n_cava) ? min_h + int(cv[1]) : min_h
                        if (h < min_h) h = min_h
                        else if (h > cols) h = cols
                        out = out s_ter bb[h - 1] s_end
                    } else {
                        for (r = prog_row - 1; r >= 1; r--) {
                            h = (r <= n_cava) ? min_h + int(cv[r]) : min_h
                            if (h < min_h) h = min_h
                            else if (h > cols) h = cols
                            out = out s_pri bar[h] s_end
                        }
                        out = out s_pri bb[h - 1] s_end
                    }
                } else {
                    rem_line = s_rem bar[min_h] s_end
                    pri_line = s_pri bar[min_h] s_end
                    out = (prog_row == rows ? s_ter : s_rem) bt[min_h - 1] s_end
                    for (r = rows; r > prog_row; r--) out = out rem_line
                    out = out s_ter prog_str s_end
                    for (r = prog_row - 1; r >= 1; r--) out = out pri_line
                    out = out (prog_row == 1 ? s_ter : s_pri) bb[min_h - 1] s_end
                }

                printf "%s", out
                exit
            }
        ' "$CACHE_STATE"
        ;;
    'seek')
        [ -f "$CACHE_STATE" ] || exit 0
        # Get ratio dynamically
        [ $(hyprctl monitors | grep -c '^Monitor') -gt 1 ] && spine_ratio='1.00' || spine_ratio='0.75'
        # Non-blocking lock prevents overlapping seek storms from piling up
        mkdir "$CACHE_SEEK_LCK" 2>/dev/null || exit 0
        IFS="$(printf '\t')" read -r status _ len_us title artist url 2>/dev/null < "$CACHE_STATE"
        if [ -z "$len_us" ] || [ "$len_us" -le 0 ] 2>/dev/null; then
            rmdir "$CACHE_SEEK_LCK" 2>/dev/null
            exit 0
        fi
        # Cache monitor geometry once per session (0 jq calls on subsequent clicks)
        if [ ! -f "$CACHE_MONS" ]; then
            hyprctl monitors -j 2>/dev/null | jq -r '.[] | [.y, (.height / .scale)] | @tsv' > "${CACHE_MONS}.$$" && mv -f "${CACHE_MONS}.$$" "$CACHE_MONS"
        fi
        cpos="$(hyprctl cursorpos 2>/dev/null)"
        if [ -z "$cpos" ] || [ ! -f "$CACHE_MONS" ]; then
            rmdir "$CACHE_SEEK_LCK" 2>/dev/null
            exit 0
        fi
        seek_data="$(LC_ALL='C' awk -F '\t' -v cpos="$cpos" -v len_us="$len_us" -v rows="$cava_bars" -v s_ratio="$spine_ratio" -v s_offset="$spine_offset" '
            BEGIN {
                split(cpos, c, ",")
                cy = c[2] + 0
            }
            cy >= $1 && cy <= ($1 + $2) {
                mon_y = $1; mon_h = $2
                spine_h = mon_h * s_ratio
                line_h = spine_h / (rows + 2)
                usable_h = spine_h - (3.0 * line_h)
                center_y = mon_y + (mon_h / 2.0) - s_offset
                bot_y = center_y + (usable_h / 2.0)
                ratio = (bot_y - cy) / usable_h
                if (ratio < 0.0) ratio = 0.0
                if (ratio > 1.0) ratio = 1.0
                t_us = int(ratio * len_us + 0.5)
                printf "%.2f\t%d", (t_us / 1000000.0), t_us
                exit
            }
        ' "$CACHE_MONS")"
        if [ -n "$seek_data" ]; then
            target_sec="${seek_data%	*}"
            target_us="${seek_data#*	}"
            printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$status" "$target_us" "$len_us" "$title" "$artist" "$url" > "${CACHE_STATE}.$$" && mv -f "${CACHE_STATE}.$$" "$CACHE_STATE"
            playerctl position "$target_sec" >/dev/null 2>&1 &
        fi
        rmdir "$CACHE_SEEK_LCK" 2>/dev/null
        ;;
esac