
function abs(x) {
    return x < 0 ? -x : x
}

function floor(x) {
    return (x < 0 && x != int(x)) ? int(x) - 1 : int(x)
}

BEGIN {

    DISABLE_RENDERING=0
    
    W = argw
    H = argh
    n = split(rawMap, map, "\n")


    posX = 12.5
    posY = 10.5

    dirX = 0
    dirY = 1

    planeX = -0.66
    planeY = 0
    step = 0.8
    rotSpeed = 0.3

    lastTime = systime()

    frames = 0


    texWidth = load("textures/brick.shmap", texture, 0)
    load("textures/concrete.shmap", texture, 1)
    load("textures/tiles.shmap", texture, 2)
    load("textures/wood.shmap", texture, 3)
    load("textures/rust.shmap",texture,  4)

    load_rect("textures/gun.shmap", gun, 0, gunDim)
    load_rect("textures/gun-fire.shmap", gunFire, 0, gunFireDim)

    TRANSPARENT="254,0,253"

    texHeight = texWidth

    ISSHOOTING=0
    SHOOTING_CLEAR_COUNTER=0
    MAX_COUNTER=1
    while (1) {
        if (ISSHOOTING==1) {
            if (SHOOTING_CLEAR_COUNTER <= MAX_COUNTER) {
                SHOOTING_CLEAR_COUNTER+= 1
            } else {
                ISSHOOTING=0
                SHOOTING_CLEAR_COUNTER=0
            }
        }
        key = ""
        r = (getline key < "/dev/tty")
        close("/dev/tty")

        if (r > 0 && key != "") {
            k = substr(key, length(key), 1) # apparently we dont have key repeats

            if (k == "w" || k == "A") {
                newX = posX + dirX * step
                newY = posY + dirY * step

                if (substr(map[int(posY)], int(newX)+1, 1) == "0")
                    posX = newX
                if (substr(map[int(newY)], int(posX)+1, 1) == "0")
                    posY = newY
            }


            else if (k == "s" || k == "B") {
                newX = posX - dirX * step
                newY = posY - dirY * step

                if (substr(map[int(posY)], int(newX)+1, 1) == "0")
                    posX = newX
                if (substr(map[int(newY)], int(posX)+1, 1) == "0")
                    posY = newY
            }
            else if (k == "a" ||k == "D") {
                oldDirX = dirX
                dirX = dirX * cos(-rotSpeed) - dirY * sin(-rotSpeed);
                dirY = oldDirX * sin(-rotSpeed) + dirY * cos(-rotSpeed);
                oldPlaneX = planeX;
                planeX = planeX * cos(-rotSpeed) - planeY * sin(-rotSpeed);
                planeY = oldPlaneX * sin(-rotSpeed) + planeY * cos(-rotSpeed);
            }
            else if (k == "d" ||k == "C")  {
                oldDirX = dirX
                dirX = dirX * cos(rotSpeed) - dirY * sin(rotSpeed);
                dirY = oldDirX * sin(rotSpeed) + dirY * cos(rotSpeed);
                oldPlaneX = planeX;
                planeX = planeX * cos(rotSpeed) - planeY * sin(rotSpeed);
                planeY = oldPlaneX * sin(rotSpeed) + planeY * cos(rotSpeed);
            }
            else if (k == "e") {
                ISSHOOTING=1
            }
        }

        for (x=0; x<W; x++) {
            cameraX = 2 * x/W - 1
            rayDx = dirX + planeX*cameraX
            rayDy = dirY + planeY*cameraX

            # deltaDistX = sqrt(1 + rayDx*rayDx/rayDy*rayDy)
            # deltaDistY = sqrt(1 + rayDy*rayDy/rayDx*rayDx)
            # Based on the DDA explaination given in the article I was reading, the whole epxression above
            # simplifies to
            deltaDistX = rayDx == 0 ? 100000000000000 : abs(1/rayDx)
            deltaDistY = rayDy == 0 ? 100000000000000 : abs(1/rayDy)

            mapX = int(posX)
            mapY = int(posY)

            sideDistX = 0
            sideDistY = 0
            perpWallDist = 0
            stepX = 0
            stepY = 0

            hit = 0; #was there a wall hit?
            # side; Wwas a NS or a EW wall hit?

            # Yay, real DDA
            if (rayDx < 0) {
                stepX = -1;
                sideDistX = (posX-mapX)*deltaDistX
            } else {
                stepX = 1;
                sideDistX = (mapX+1.0-posX)*deltaDistX
            }

            if (rayDy < 0) {
                stepY = -1;
                sideDistY = (posY-mapY)*deltaDistY
            } else {
                stepY = 1;
                sideDistY = (mapY+1.0-posY)*deltaDistY
            }

            while(hit == 0) {
                if (sideDistX < sideDistY) {
                    sideDistX += deltaDistX
                    mapX += stepX
                    side = 0
                }
                else {
                    sideDistY += deltaDistY;
                    mapY += stepY;
                    side = 1;
                }

                # if (worldMap[mapX, mapY] > 0) hit = 1
                if (substr(map[mapY], mapX + 1, 1) + 0 > 0)
                    hit = 1
            }

            if(side == 0) perpWallDist = (sideDistX - deltaDistX);
            else          perpWallDist = (sideDistY - deltaDistY);

            lineHeight = int(H *2.0 / perpWallDist);
            drawStart = -lineHeight / 2 + H / 2;
            if(drawStart < 0) drawStart = 0;
            drawEnd = lineHeight / 2 + H / 2;
            if(drawEnd >= H)drawEnd = H - 1;

            texNum = int(substr(map[mapY], mapX + 1, 1)) - 1

            if (side == 0)
                wallX = posY + perpWallDist * rayDy
            else
                wallX = posX + perpWallDist * rayDx

            wallX -= floor(wallX)
            texX = int(wallX * texWidth)

            if (side == 0 && rayDx > 0)
                texX = texWidth - texX - 1

            if (side == 1 && rayDy < 0)
                texX = texWidth - texX - 1

            texStep = texHeight / lineHeight
            texPos = (drawStart - H/2 + lineHeight/2) * texStep

            gunHeightSrc = ISSHOOTING ? gunFireDim[1] : gunDim[1]
            gunWidthSrc  = ISSHOOTING ? gunFireDim[0] : gunDim[0]
            
            gunScale = (H * 0.5) / gunHeightSrc
            if (gunScale > 1) gunScale = 1
            gunW = int(gunWidthSrc * gunScale)
            gunH = int(gunHeightSrc * gunScale)
            gunXStart = int((W - gunW) / 2)
            gunYStart = int(H) - gunH


            for (y = 0; y < H; y++) {
                if (x >= gunXStart && x < gunXStart + gunW && y >= gunYStart) {
                        srcX = int((x - gunXStart) * gunWidthSrc / gunW)
                        srcY = int((y - gunYStart) * gunHeightSrc / gunH)
                        
                        color = ISSHOOTING ? gunFire[0, srcX, srcY] : gun[0, srcX, srcY]
                        if (color != "" && color != TRANSPARENT) {
                            split(color, rgb, ",")
                            r = rgb[1]
                            g = rgb[2]
                            b = rgb[3]
                            screen[y, x, "r"] = r
                            screen[y, x, "g"] = g
                            screen[y, x, "b"] = b
                            continue
                        }
                }
                if (y >= drawStart && y <= drawEnd) {
                    # Sample texture
                    #
                    wallPos = (y - drawStart) / (drawEnd - drawStart + 1)
                    brightness = 1 - wallPos * 0.7
                    texY = int(texPos) % texHeight
                    texPos += texStep

                    split(texture[texNum, texY, texX], rgb, ",")

                    r = rgb[1]
                    g = rgb[2]
                    b = rgb[3]

                    if (side == 1) {
                        r = int(r / 2)
                        g = int(g / 2)
                        b = int(b / 2)
                    }

                    screen[y, x, "r"] = r*brightness
                    screen[y, x, "g"] = g*brightness
                    screen[y, x, "b"] = b*brightness
                }
                else if (y > H/2) {
                    screen[y, x, "r"] = 80
                    screen[y, x, "g"] = 80
                    screen[y, x, "b"] = 80

                }
                else {
                    screen[y, x, "r"] = 100
                    screen[y, x, "g"] = 150
                    screen[y, x, "b"] = 200
                }
            }
        }

        if (DISABLE_RENDERING==0) {
                printf "\033[H"
        
                for (y = 0; y < H; y += 2) {
                    for (x = 0; x < W; x++) {
                             printf "\033[38;2;%d;%d;%dm",
                                screen[y,x,"r"],
                                screen[y,x,"g"],
                                screen[y,x,"b"]
        
                            printf "\033[48;2;%d;%d;%dm▀",
                                screen[y+1,x,"r"],
                                screen[y+1,x,"g"],
                                screen[y+1,x,"b"]
                    }
        
                    printf "\033[0m"
                }
        
                fflush()
        }

        frames++

        now = systime()
        if (now > lastTime) {
            fps = frames / (now - lastTime)
            printf "\033[%d;1H FPS: %.1f", H/2 + 1, fps > "/dev/tty"
            frames = 0
            lastTime = now
            fflush("/dev/tty")
        }
    }

}
