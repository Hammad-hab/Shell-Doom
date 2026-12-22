. ui.sh
. title.sh
. formatting.sh
. renderer.sh

init_scr
hide_cursor

HIGHLIGHTINDEX=0
MAXIDX=2
MINIDX=0

draw_map_perview() {
    local -n MAP=$1
    local y
    local x

    local CURRENT_TILE

    for((y=0;y<${#MAP[@]};y++)); do
        for ((x=0;x<${#MAP[y]};x++)) do
            CURRENT_TILE="${MAP[y]:x:1}"
            set_cursor_position "$((x+5))" "$((y+15))"
            case "$CURRENT_TILE" in
                0) printf "  " ;;
                1) printf "${BG_BRIGHT_BLACK}W${RESET}" ;;
                2) printf "${BG_BRIGHT_MAGENTA}W${RESET}" ;;
                3) printf "${BG_BLUE}W${RESET}" ;;
                4) printf "${BG_YELLOW}W${RESET}" ;;
                5) printf "${BG_GREEN}W${RESET}" ;;
                7) printf "${BG_RED}E${RESET}" ;;
                8) printf "${BG_CYAN}B${RESET}" ;;
                9) printf "${BG_BRIGHT_RED}H${RESET}" ;;
                *) printf "  " ;;
            esac
        done
        printf "\n"
    done
    
}   

draw() {
    clear_screen
    W=$(get_scr_size)

    text_centre_nl "$TITLE" "$W" "$TITLE_COLOR"
    text_centre_nl "Eliminate all enemies to win!" "$W"

    if [ "$HIGHLIGHTINDEX" = "0" ]; then

        spawn_center_btn 16 "Start" "true"
        spawn_center_btn 19 "Credits"
        spawn_center_btn 22 "Exit"

    elif [ "$HIGHLIGHTINDEX" = "1" ]; then

        spawn_center_btn 16 "Start"
        spawn_center_btn 19 "Credits" "true"
        spawn_center_btn 22 "Exit"

    elif [ "$HIGHLIGHTINDEX" = "2" ]; then
        spawn_center_btn 16 "Start"
        spawn_center_btn 19 "Credits"
        spawn_center_btn 22 "Exit" "true"
    fi
}

draw_credits() {
    clear_screen
    W=$(get_scr_size)

    text_centre_nl "$TITLE" "$W" "$TITLE_COLOR"
    text_centre_nl "Credits!" "$W" "$BOLD"
    text_centre_nl ""

    text_centre_nl "Developed By: Hammad" "$W"
    text_centre_nl "Engine: Pure Bas + AWK" "$W"
    text_centre_nl "VERSION: 0.01" "$W"
    text_centre_nl ""
    text_centre_nl "Press ↑ or ↓ to go back" "$W"

}


draw_levels() {
    clear_screen
    W=$(get_scr_size)
    MAXIDX=4

    text_centre_nl "$TITLE" "$W" "$TITLE_COLOR"

    if [ "$HIGHLIGHTINDEX" = "0" ]; then
        spawn_btn 50 16 "ARENA 1: Concrete Passage" "true"
        spawn_btn 50 19 "ARENA 2: Labyrinth"
        spawn_btn 50 22 "ARENA 3: Warehouse"
        spawn_btn 50 25 "ARENA 4: SCARCITY"
        spawn_btn 50 28 "<- BACK"
        draw_map_perview TSTMAP5
    elif [ "$HIGHLIGHTINDEX" = "1" ]; then
        spawn_btn 50 16 "ARENA 1: Concrete Passage"
        spawn_btn 50 19 "ARENA 2: Labyrinth" "true"
        spawn_btn 50 22 "ARENA 3: Warehouse"
        spawn_btn 50 25 "ARENA 4: SCARCITY"
        spawn_btn 50 28 "<- BACK"
        draw_map_perview TSTMAP6

    elif [ "$HIGHLIGHTINDEX" = "2" ]; then
        spawn_btn 55 16 "ARENA 1: Concrete Passage"
        spawn_btn 55 19 "ARENA 2: Labyrinth"
        spawn_btn 55 22 "ARENA 3: Warehouse" "true"
        spawn_btn 55 25 "ARENA 4: SCARCITY"
        spawn_btn 55 28 "<- BACK"
        draw_map_perview TSTMAP7

    elif [ "$HIGHLIGHTINDEX" = "3" ]; then
        spawn_btn 50 16 "ARENA 1: Concrete Passage"
        spawn_btn 50 19 "ARENA 2: Labyrinth"
        spawn_btn 50 22 "ARENA 3: Warehouse"
        spawn_btn 50 25 "ARENA 4: SCARCITY" "true"
        spawn_btn 50 28 "<- BACK"
        draw_map_perview MAP_ENDLESS

    elif [ "$HIGHLIGHTINDEX" = "4" ]; then
        spawn_center_btn 16 "ARENA 1: Concrete Passage"
        spawn_center_btn 19 "ARENA 2: Labyrinth"
        spawn_center_btn 22 "ARENA 3: Warehouse"
        spawn_center_btn 25 "ARENA 4: SCARCITY"
        spawn_center_btn 28 "<- BACK" "true"
    fi
}

main()
{

    draw

    while true; do
        key=""
        read -rsn1 key
        if [[ $key == $'\e' ]]; then
            read -rsn2 key
        fi

        case "$key" in
            '[A')
                if (( HIGHLIGHTINDEX > MINIDX )); then
                    ((HIGHLIGHTINDEX--))
                    if ((MAXIDX != 4)); then
                        draw
                    else
                        draw_levels
                    fi
                fi
            ;;
            '[B')
                if (( HIGHLIGHTINDEX < MAXIDX )); then
                    ((HIGHLIGHTINDEX++))
                    if ((MAXIDX != 4)); then
                        draw
                    else
                        draw_levels
                    fi
                fi
            ;;
            '') # Enter
                case "$HIGHLIGHTINDEX" in
                    '0') # Start BTN
                        # start
                        if ((MAXIDX != 4)); then
                            draw_levels
                        else
                            clear_screen
                            start TSTMAP5
                        fi
                    ;;
                    '1') # Credit BTN
                        if ((MAXIDX != 4)); then
                            draw_credits
                        else
                            clear_screen
                            start TSTMAP6
                        fi
                    ;;
                    '2')
                        if ((MAXIDX != 4)); then
                            exit
                        else
                            clear_screen
                            start TSTMAP7
                        fi
                    ;;
                    '3')
                        if ((MAXIDX == 4)); then
                            clear_screen
                            start MAP_ENDLESS
                        fi
                    ;;
                    '4') # Exit BTN
                        if ((MAXIDX == 4)); then
                            MAXIDX=2
                            HIGHLIGHTINDEX=0
                            draw
                        fi
                    ;;
                esac
        esac
    done
}

trap clean_up EXIT
main
