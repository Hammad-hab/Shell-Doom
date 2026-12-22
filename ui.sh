. formatting.sh

init_scr() {
    old_term=$(stty -g)
    stty -echo -icanon min 0 time 0
}

get_scr_size() {
    stty size | awk '{print $2}'
}

set_cursor_position() {
    printf '\033[%d;%dH' "$2" "$1"
}

clear_screen() {
    clear
    # printf '\033[2J\033[H'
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

text_centre_nl() {
    local text="$1"
    local screenw="$2"
    local color="$3"

    local line
    local maxw=0

    while IFS= read -r line; do
        (( ${#line} > maxw )) && maxw=${#line}
    done <<< "$text"

    local padding=$(( (screenw - maxw) / 2 ))

    while IFS= read -r line; do
        printf "%b%*s%s%b\n" "$color" "$padding" "" "$line" "$RESET"
    done <<< "$text"
}

text_centre_scr_nl() {
    local text="$1"
    local screenw="$2"
    local screenh="$3"
    local color="$4"

    local line
    local maxw=0
    local lines=0

    while IFS= read -r line; do
        (( ${#line} > maxw )) && maxw=${#line}
        ((lines++))
    done <<< "$text"

    local paddingx=$(( (screenw - maxw) / 2 ))
    local paddingy=$(( (screenh - lines) / 2 ))
    local i=0

    while IFS= read -r line; do
        printf '\033[%d;%dH' "$((paddingy + i + 1))" "$((paddingx + 1))"
        printf "%b%s%b" "$color" "$line" "$RESET"
        ((i++))
    done <<< "$text"
}

spawn_btn() {
    local x="$1"
    local y="$2"
    local text="$3"
    local highlighted="$4"
    local width=$((${#text} + 2))

    set_cursor_position "$x" "$y"

    if [ "$highlighted" = "true" ]; then
        printf "%b╔%b" "$BG_WHITE$FG_BLACK" "$RESET"

        printf "%b" "$BG_WHITE$FG_BLACK"
        for ((i=0; i<width; i++)); do
            printf "─"
        done
        printf "%b" "$RESET"

        printf "%b╗%b" "$BG_WHITE$FG_BLACK" "$RESET"

        set_cursor_position "$x" $((y + 1))
        printf "%b║ %s ║%b" "$BG_WHITE$FG_BLACK" "$text" "$RESET"


        set_cursor_position "$x" $((y + 2))
        printf "%b╚%b" "$BG_WHITE$FG_BLACK" "$RESET"
        printf "%b" "$BG_WHITE$FG_BLACK"
        for ((i=0; i<width; i++)); do
            printf "─"
        done
        printf "%b" "$RESET"
        printf "%b╝%b" "$BG_WHITE$FG_BLACK" "$RESET"
    else
        printf "┌"
        printf '─%.0s' $(seq 1 "$width")
        printf "┐"

        set_cursor_position "$x" $((y + 1))
        printf "│ %s │" "$text"

        set_cursor_position "$x" $((y + 2))
        printf "└"
        printf '─%.0s' $(seq 1 "$width")
        printf "┘"
    fi
}

spawn_center_btn() {
    local y="$1"
    local text="$2"
    local highlight="$3"

    local term_width
    term_width=$(tput cols)

    local btn_width=$((${#text} + 4))
    local x=$(((term_width - btn_width) / 2 + 1))

    spawn_btn "$x" "$y" "$text" "$highlight"
}
