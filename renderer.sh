awk '
    BEGIN {
        W=64
        WALL_HEIGHT=20

        map[0] = "########"
        map[1] = "#......#"
        map[2] = "#..#...#"
        map[3] = "#......#"
        map[4] = "#......#"
        map[5] = "########"

        raydirX = 0
        raydirY = -1

        posX = 1
        posY = 2

        step = 0.1
        FOV = 1.61
        theta = 0

        for (x = 0; x<W; x++) {
            raytheta = angle + (x/W -0.5)*FOV

            deltaX = cos(raytheta)
            deltaY = sin(raytheta)

            dist = 0.0

            while(dist < 20) {
                dist += step;
                rx = posX + deltaX * dist
                ry = posY + deltaY * dist

                mx = int(rx)
                my = int(ry)

                cell = substr(map[my], mx+1, 1)

                if (cell == "#") {
                    break
                }
            }

            dist *= cos(raytheta - angle);
            H = int(WALL_HEIGHT/dist + 0.01)
            if (H>WALL_HEIGHT) {
                H=WALL_HEIGHT
            }

            top = int((WALL_HEIGHT-H)/2)
            bottom = top + H

            for (y = 0; y < WALL_HEIGHT; y++) {
                        if (y >= top && y < bottom)
                            screen[y,x] = "#"
                        else if (y < HEIGHT/2)
                            screen[y,x] = " "
                        else
                            screen[y,x] = "."
            }
        }
        for (y = 0; y < WALL_HEIGHT; y++) {
              line = ""
              for (x = 0; x < W; x++)
                  line = line screen[y,x]
      
              print line
          }
    }
'
