. ui.sh
. title.sh

init_scr

main()
{
    clear_screen
    W=$(get_scr_size)
    posX=$(awk -v w="$W" 'BEGIN { print int(w/2) }')
    printf "%b%s%b\n" "$TITLE_COLOR" "$TITLE" "$RESET"
    spawn_btn $posX 12 "Start"
    spawn_btn $posX 14 "Settings"
    spawn_btn $posX 16 "Exit"
    
    while true; do
        key=""
        read -rsn1 key
        if [[ $key == $'\e' ]]; then
            read -rsn2 key
        fi
        
        case "$key" in
            '[A') echo "UP" ;;
            '[B') echo "DOWN" ;;
            '[C') echo "RIGHT" ;;
            '[D') echo "LEFT" ;;
        esac
    done
}

trap clean_up EXIT
main