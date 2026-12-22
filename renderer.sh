# https:#lodev.org/cgtutor/raycasting.html
. ui.sh
. maps.sh
. title.sh
. formatting.sh

death_screen()
{
    text_centre_scr_nl "$GAMEOVER" "$1" "$2" "$TITLE_COLOR"
}

win_screen()
{
    text_centre_scr_nl "$GAMEWIN" "$1" "$2" "$FG_GREEN"
}

draw_difficulty() {
    clear_screen
    W=$(get_scr_size)

    text_centre_nl "$TITLE" "$W" "$TITLE_COLOR"
    text_centre_nl "Select difficulty (Hard mode has more enemies, less picups)" "$W"

    if [ "$DIFFINDEX" = "0" ]; then
        spawn_center_btn 16 "EASY" "true"
        spawn_center_btn 19 "HARD"
        spawn_center_btn 22 "<- BACK"
    elif [ "$DIFFINDEX" = "1" ]; then
        spawn_center_btn 16 "EASY"
        spawn_center_btn 19 "HARD" "true"
        spawn_center_btn 22 "<- BACK"
    elif [ "$DIFFINDEX" = "2" ]; then
        spawn_center_btn 16 "EASY"
        spawn_center_btn 19 "HARD"
        spawn_center_btn 22 "<- BACK" "true"
    fi
}


select_difficulty() {
    DIFFINDEX=0
    draw_difficulty

    while true; do
        key=""
        read -rsn1 key
        if [[ $key == $'\e' ]]; then
            read -rsn2 key
        fi

        case "$key" in
            '[A')
                if (( DIFFINDEX > 0 )); then
                    ((DIFFINDEX--))
                    draw_difficulty
                fi
            ;;
            '[B')
                if (( DIFFINDEX < 2 )); then
                    ((DIFFINDEX++))
                    draw_difficulty
                fi
            ;;
            '') # Enter
                case "$DIFFINDEX" in
                    '0') DIFFICULTY="EASY" ;;
                    '1') DIFFICULTY="HARD" ;;
                    '2') DIFFICULTY="BACK" ;;
                esac
                return
            ;;
        esac
    done
}

start()
{
    select_difficulty
        if [ "$DIFFICULTY" = "BACK" ]; then
            draw_levels
            return
        fi

    local -n MAP="$1_$DIFFICULTY"
    local -n MAP=$1
    stty -echo -icanon min 0 time 0

    size=$(stty size < /dev/tty)
    read -r height width <<< "$size"
    heightOld=$height;
    height=$(awk -v h="$height" 'BEGIN {printf "%d", h*2.0}')
    # height=48
    # width=80
    awk -v argw="$width" -v argh="$height" -v rawMap="$(inline MAP)" -f textures/load_texture.awk -f renderer.awk
    status=$?
    if [ "$status" -eq 1 ]; then
        death_screen $width $heightOld
        text_centre_nl "Press ↑ or ↓ to go back to main menu" "$width"
    elif [ "$status" -eq 0 ]; then
        win_screen $width $heightOld
        text_centre_nl "Press ↑ or ↓ to go back to main menu" "$width"
    fi
}
