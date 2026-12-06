. ui.sh

start()
{
stty -echo -icanon min 0 time 1

size=$(stty size < /dev/tty)
read -r height width <<< "$size"
    
awk -v argw="$width" -v argh="$height" '
function get_wall_glyph(distance, type) {
    if (type == "C") {
        return "░"
    }
    
    if (distance < 2) {
        return "█"
    } else if (distance < 4) {
        return "▓"
    } else if (distance < 6) {
        return "▒"
    } else if (distance < 9) {
        return "░"
    } else if (distance < 13) {
        return "▒"
    } else {
        return "#"
    }
}

function get_floor_glyph(distance) {
    if (distance < 4) {
        return "█"
    } else if (distance < 6) {
        return "▓"
    } else if (distance < 9) {
        return "▒"
    } else if (distance < 13) {
        return "░"
    } else if (distance < 18) {
        return "▒"
    } else {
        return " "
    }
}

function get_wall_color(type) {
    if (type == "R") return "\033[31m"
    if (type == "P") return "\033[95m"
    if (type == "B") return "\033[94m"
    if (type == "G") return "\033[92m"
    if (type == "C") return "\033[93m"   # yellow corners
    return "\033[37m"
}

BEGIN {
    W = argw
    H = argh

    map[0] = "#CRRRRC#"
    map[1] = "C......C"
    map[2] = "G......P"
    map[3] = "G......P"
    map[4] = "C......C"
    map[5] = "#CBBBBC#"
    
    raydirX = 0
    raydirY = -1

    posX = 1
    posY = 2

    initialPosX = 0
    initialPosY = 0

    step = 0.1
    FOV = 1.61
    theta = 0
    time = 0
    PAUSE=0
    while (1) {
        key = ""
        r = (getline key < "/dev/tty")
        close("/dev/tty")
        if (r > 0 && key != "") {
            k = substr(key, length(key), 1) # apparently we dont have key repeats
            if (k == "w") { posX += cos(theta) * step; posY += sin(theta) * step }
            if (k == "s") { posX -= cos(theta) * step; posY -= sin(theta) * step }
            else if (k == "a") theta -= 0.1
            else if (k == "d") theta += 0.1
            else if (k == "p") {
                if (PAUSE==0) PAUSE=1
                else if (PAUSE==1) PAUSE=0
            }
        }

        if (PAUSE==1) {
            printf "\033[%d;%dH", 1, 1
            printf "Pasued"
            fflush()
            continue
        }

        for (x = 0; x < W; x++) {
            raytheta = theta + (x / W - 0.5) * FOV

            deltaX = cos(raytheta)
            deltaY = sin(raytheta)

            dist = 0.0

            while (dist < 20) {
                dist += step

                rx = posX + deltaX * dist
                ry = posY + deltaY * dist

                mx = int(rx)
                my = int(ry)

                cell = substr(map[my], mx + 1, 1)

                if (cell != "." && cell != "") {
                    wallType = cell
                    break
                }
            }

            dist *= cos(raytheta - theta)

            WH = 2*int(H / dist + 0.01)

            if (WH > H) {
                WH = H
            }

            top = int((H - WH) / 2)
            bottom = top + WH

            for (y = 0; y < H; y++) {
                if (y >= top && y < bottom) {
                    screen[y, x] = get_wall_color(wallType) get_wall_glyph(dist, wallType) "\033[0m"
                } else if (y < HEIGHT / 2) {
                    screen[y, x] = " "
                } else {
                    screen[y, x] = get_floor_glyph(dist)
                }
            }
        }

        output = ""

        for (y = 0; y < H; y++) {
            line = ""

            for (x = 0; x < W; x++) {
                line = line screen[y, x]
            }

            # print line
            output = output line "\n"
        }

        printf "\033[H%s", output


        # initialPosX = posX
        # initialPosY = posY

        time += 0.1
      
    }
}'

}