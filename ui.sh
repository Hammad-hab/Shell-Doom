init_scr() {
    old_term=$(stty -g)
    stty -echo -icanon min 0 time 0
}

get_scr_size() {
    stty size | awk '{print $2}'
}

set_cursor_position() {
    printf '\033[%d;%dH' "$1" "$2"
}

clear_screen() {
    printf '\033[2J\033[H'
}

hide_cursor() {
    printf '\033[?25l'
}

show_cursor() {
    printf '\033[?25h'
}

reset_style() {
    printf '\033[0m'
}

clean_up() {
    stty "$old_term"
    show_cursor
    clear_screen
    reset_style
}

spawn_btn() {
    local x="$1"
    local y="$2"
    local text="$3"

    set_cursor_position $y $x
    printf "%s" "$text"
}

