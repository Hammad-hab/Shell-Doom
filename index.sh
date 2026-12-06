. ui.sh
. title.sh

init_scr
hide_cursor

HIGHLIGHTINDEX=0
draw() {
    clear_screen
    W=$(get_scr_size)

    text_centre_nl "$TITLE" "$W" "$TITLE_COLOR"

    if [ "$HIGHLIGHTINDEX" = "0" ]; then

        spawn_center_btn 16 "Start" "true"
        spawn_center_btn 19 "Settings"
        spawn_center_btn 22 "Exit"

    elif [ "$HIGHLIGHTINDEX" = "1" ]; then

        spawn_center_btn 16 "Start"
        spawn_center_btn 19 "Settings" "true"
        spawn_center_btn 22 "Exit"

    elif [ "$HIGHLIGHTINDEX" = "2" ]; then
        spawn_center_btn 16 "Start"
        spawn_center_btn 19 "Settings"
        spawn_center_btn 22 "Exit" "true"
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
        esac
    done
}

trap clean_up EXIT
main
