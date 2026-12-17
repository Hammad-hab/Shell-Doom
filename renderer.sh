# https:#lodev.org/cgtutor/raycasting.html
. ui.sh
. maps.sh

start()
{   
    local -n MAP=$1
    stty -echo -icanon min 0 time 0
    
    # size=$(stty size < /dev/tty)
    # read -r height width <<< "$size"
    # height=$(awk -v h="$height" 'BEGIN {printf "%d", h*2.0}')
    height=48
    width=80
    awk -v argw="$width" -v argh="$height" -v rawMap="$(inline MAP)" -f textures/load_texture.awk -f renderer.awk
}

