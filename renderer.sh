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


start()
{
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
