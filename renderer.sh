# https:#lodev.org/cgtutor/raycasting.html
. ui.sh
. maps.sh

start()
{
    stty -echo -icanon min 0 time 1
    
    size=$(stty size < /dev/tty)
    read -r height width <<< "$size"
    height=$(awk -v h="$height" 'BEGIN {printf "%d", h*2.0}')
    inlinedMap=$(inline map)
    echo "$inlinedMap"
    awk -v argw="$width" -v argh="$height" -v rawMap="$inlinedMap" -f textures/load_texture.awk -f renderer.awk
}

