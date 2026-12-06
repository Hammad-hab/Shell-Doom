. ui.sh
. title.sh
. formatting.sh
. renderer.sh

init_scr
hide_cursor

HIGHLIGHTINDEX=0
draw() {
    clear_screen
    W=$(get_scr_size)

    text_centre_nl "$TITLE" "$W" "$TITLE_COLOR"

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
                if (( HIGHLIGHTINDEX > 0 )); then
                    ((HIGHLIGHTINDEX--))
                    draw
                fi
            ;;
            '[B')
                if (( HIGHLIGHTINDEX < 2 )); then
                    ((HIGHLIGHTINDEX++))
                    draw
                fi
            ;;
            '') # Enter
                case "$HIGHLIGHTINDEX" in
                    '0') # Start BTN
                        start
                    ;;
                    '1') # Credit BTN 
                        draw_credits
                    ;;
                    '2') # Exit BTN
                        exit
                    ;;
                esac
        esac
    done
}

trap clean_up EXIT
main
