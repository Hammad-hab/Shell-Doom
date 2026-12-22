
function abs(x) {
    return x < 0 ? -x : x
}

function floor(x) {
    return (x < 0 && x != int(x)) ? int(x) - 1 : int(x)
}

function max(a, b) {
    return a > b ? a : b
}

function min(a, b) {
    return a < b ? a : b
}

function every(aliveArray,    i) {
    for (i in aliveArray)
        if (aliveArray[i] == 1)
            return 0
    return 1
}


function draw_sprite(spritePos, posX, posY, planeX, planeY, dirX, dirY, sprite, spriteDim, W, H, gunXStart, gunYStart, didHurt) {
    TRANSPARENT="254,0,253"

    sw = spriteDim[0]
    sh = spriteDim[1]

    spriteX = spritePos[0] - posX
    spriteY = spritePos[1] - posY

    invDet = 1.0 / (planeX * dirY - dirX * planeY)
    transformX = invDet * (dirY * spriteX - dirX * spriteY)
    transformY = invDet * (-planeY * spriteX + planeX * spriteY)

    if (transformY > 0.1) {
        spriteScreenX = int((W / 2) * (1 + transformX / transformY))
        spriteHeight = int(H / transformY)
        spriteWidth = int(spriteHeight * sw / sh)
        left = int(spriteScreenX - spriteWidth / 2)
        top = int(H / 2 - spriteHeight / 2)

        for (stripe = (left > 0 ? left : 0); stripe < left + spriteWidth && stripe < W; stripe++) {
            if (transformY >= zbuffer[stripe]) continue
            texX = int((stripe - left) * sw / spriteWidth)

            for (y = (top > 0 ? top : 0); y < top + spriteHeight && y < H; y++) {
                texY = int((y - top) * sh / spriteHeight)
                color = sprite[0, texX, texY]
                gunCovers = 0
                if (stripe >= gunXStart && stripe < gunXStart + gunW && y >= gunYStart) {
                    srcX = int((stripe - gunXStart) * gunWidthSrc / gunW)
                    srcY = int((y - gunYStart) * gunHeightSrc / gunH)
                    gunColor = ISSHOOTING ? gunFire[0, srcX, srcY] : gun[0, srcX, srcY]
                    if (gunColor != "" && gunColor != TRANSPARENT)
                        gunCovers = 1
                }

                    if (!gunCovers && color != "" && color != TRANSPARENT) {
                        split(color, rgb, ",")
                        screen[y, stripe, "r"] = didHurt == 1 ? 255 : rgb[1]
                        screen[y, stripe, "g"] = didHurt == 1 ? rgb[2]*0.5 : rgb[2]
                        screen[y, stripe, "b"] = didHurt == 1 ? rgb[3]*0.5 : rgb[3]
                    }

            }
        }
        isSeen = (spriteScreenX >= 0 && spriteScreenX < W && transformY < zbuffer[spriteScreenX])
        return isSeen
    }

    return 0
}

function draw_enemy(spritePos, posX, posY, planeX, planeY, dirX, dirY, sprite, spriteDim, W, H, gunXStart, gunYStart, didHurt) {
    return draw_sprite(spritePos, posX, posY, planeX, planeY, dirX, dirY, sprite, spriteDim, W, H, gunXStart, gunYStart, didHurt)
}

BEGIN {

    DISABLE_RENDERING=0
    DISABLE_FPS_COUNTER=0


    W = argw
    H = argh
    nMap = split(rawMap, map, "\n")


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


    texWidth = load_shmap("textures/brick.shmap", texture, 0)
    texHeight = texWidth
    load_shmap("textures/concrete.shmap", texture, 1)
    load_shmap("textures/tiles.shmap", texture, 2)
    load_shmap("textures/wood.shmap", texture, 3)
    load_shmap("textures/rust.shmap", texture,  4)
    load_shmap("textures/greystone.shmap", texture,  5)

    load_rect_shmap("textures/gun.shmap", gun, 0, gunDim)
    load_rect_shmap("textures/gun-fire.shmap", gunFire, 0, gunFireDim)


    load_rect_shmap("textures/skull.shmap", skullSprite, 0, skullSpriteDim)
    load_rect_shmap("textures/bullet.shmap", bulletSprite, 0, bulletSpriteDim)
    load_rect_shmap("textures/health-sprite.shmap", healthSprite, 0, healthSpriteDim)

    TRANSPARENT="254,0,253"


    ISSHOOTING=0
    DID_PERFORM_SHOOT=0
    SHOOTING_CLEAR_COUNTER=0
    MAX_COUNTER=0

    ENEMEYIDX=0
    PICKUP_IDX=0
    HEALTH_IDX=0


    for (row = 1; row <= nMap; row++) {
        for (col = 1; col <= length(map[row]); col++) {
            if (substr(map[row], col, 1) == "7") { # I reserved 7 for spawning enemies
                ENEMYX[ENEMEYIDX] = (col-1)+0.5
                ENEMYY[ENEMEYIDX] = row+0.5
                ENEMY_HEALTH[ENEMEYIDX] = 50
                ENEMY_HEALTH_DID_UPDATE[ENEMEYIDX]=0
                ALIVE[ENEMEYIDX] = 1
                ENEMEYIDX++
                map[row] = substr(map[row], 1, col - 1) "0" substr(map[row], col + 1)
            }

            if (substr(map[row], col, 1) == "8") { # I reserved 8 for spawning bullet pickups
                BULLET_PICKUPX[PICKUP_IDX] = (col-1)+0.5
                BULLET_PICKUPY[PICKUP_IDX] = row+0.5
                PICKUP_ACTIVE[PICKUP_IDX] = 1
                PICKUP_IDX++
                map[row] = substr(map[row], 1, col - 1) "0" substr(map[row], col + 1)
            }

            if (substr(map[row], col, 1) == "9") { # I reserved 9 for spawning bullet pickups
                Health_PICKUPX[HEALTH_IDX] = (col-1)+0.5
                Health_PICKUPY[HEALTH_IDX] = row+0.5
                HEALTH_PICKUP_ACTIVE[HEALTH_IDX] = 1
                HEALTH_IDX++
                map[row] = substr(map[row], 1, col - 1) "0" substr(map[row], col + 1)
            }
        }
    }

    ISHURTING=0
    GUNRANGE=5
    SHOW_HURT_TINT=0
    HEALTH=100
    MAX_HEALTH=100
    AMMO=50

    while (HEALTH>0) {
        if (ISHURTING) {
            hurtFrame++
            SHOW_HURT_TINT = (int(hurtFrame / 5) % 5 == 0)   # 2 frames on, 2 frames off
        } else {
            hurtFrame = 0
            SHOW_HURT_TINT = 0
        }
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
                if (AMMO>0){
                    ISSHOOTING=ISSHOOTING==0? 1:0
                    if (ISSHOOTING == 1) DID_PERFORM_SHOOT = 1
                    AMMO-=1
                }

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
                sample = substr(map[mapY], mapX + 1, 1)
                if (sample > 0 && sample != 8) {
                        hit = 1
                }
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
            gunXStart = int((W - gunW) / 2) + (ISSHOOTING ? 5 : 0)
            gunYStart = int(H) - gunH - (ISSHOOTING ? 15 : 0)

            for (y = 0; y < H; y++) {
                if (y == 0 && x>=0 && x<=MAX_HEALTH/4) {
                    screen[y, x, "r"] = 25
                    screen[y, x, "g"] = 25
                    screen[y, x, "b"] = 25
                    if (x<=HEALTH/4) {
                        screen[y, x, "r"] = 255
                        screen[y, x, "g"] = 0
                        screen[y, x, "b"] = 0
                    }
                    continue
                }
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

                    split(texture[texNum, texX, texY], rgb, ",")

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
                        rowDistance = H / (y - H/2)
                        floorX = posX + rowDistance * rayDx;
                        floorY = posY + rowDistance * rayDy;

                        tx = int(texWidth * (floorX - cellX)) % (texWidth - 1);
                        ty = int(texHeight * (floorY - cellY)) % (texHeight - 1);

                        split(texture[5, ty, tx], rgb, ",")
                        screen[y, x, "r"] = rgb[1]*0.1;
                        screen[y, x, "g"] = rgb[2]*0.1;
                        screen[y, x, "b"] = rgb[3]*0.1;
                }
                else {
                    screen[y, x, "r"] = 50
                    screen[y, x, "g"] = 50
                    screen[y, x, "b"] = 50
                }
            }
            zbuffer[x]=perpWallDist
        }

        if (DID_PERFORM_SHOOT == 1) {
            bestShoot = -1
            bestShootDistance=100000000000000
        }
        ISHURTING=0

        for (i=0; i<PICKUP_IDX; i++) {
            if (PICKUP_ACTIVE[i] == 0) continue
            bsprite[0]=BULLET_PICKUPX[i]
            bsprite[1]=BULLET_PICKUPY[i]
            draw_sprite(bsprite, posX, posY, planeX, planeY, dirX, dirY, bulletSprite, bulletSpriteDim, W, H, gunXStart, gunYStart, 0)
            spriteX = bsprite[0] - posX
            spriteY = bsprite[1] - posY
            distance = sqrt(spriteX*spriteX + spriteY*spriteY)
            if (distance < 0.5 && AMMO < 50) {
                AMMO += 10
                PICKUP_ACTIVE[i] = 0
            }
        }

        for (i=0; i<HEALTH_IDX; i++) {
            if (HEALTH_PICKUP_ACTIVE[i] == 0) continue
            bsprite[0]=Health_PICKUPX[i]
            bsprite[1]=Health_PICKUPY[i]
            draw_sprite(bsprite, posX, posY, planeX, planeY, dirX, dirY, healthSprite, healthSpriteDim, W, H, gunXStart, gunYStart, 0)
            spriteX = bsprite[0] - posX
            spriteY = bsprite[1] - posY
            distance = sqrt(spriteX*spriteX + spriteY*spriteY)
            if (distance < 0.5 && HEALTH < MAX_HEALTH) {
                # HEALTH += 10 Note, if the damage is -5, and we grant them 10 health, it'll take the health t0 105 duh
                dif=MAX_HEALTH-HEALTH
                HEALTH+=min(dif, 10) 
                HEALTH_PICKUP_ACTIVE[i] = 0
            }
        }
        
        for (i=0; i<ENEMEYIDX; i++)
        {
                 if (ALIVE[i] == 0) continue
                 sprite[0] = ENEMYX[i]
                 sprite[1] = ENEMYY[i]
                 # if (== 1) {}
                 if (draw_enemy(sprite, posX, posY, planeX, planeY, dirX, dirY, skullSprite, skullSpriteDim, W, H, gunXStart, gunYStart, ENEMY_HEALTH_DID_UPDATE[i]) && ENEMY_ALERT[i]==0) {
                     ENEMY_ALERT[i]=1
                }
                if (ENEMY_HEALTH_DID_UPDATE[i]==1) ENEMY_HEALTH_DID_UPDATE[i] =0
                 SPAWN_ENEMY = 0
                 spriteX = sprite[0] - posX
                 spriteY = sprite[1] - posY
                 distance = sqrt(spriteX*spriteX + spriteY*spriteY)
                 if (DID_PERFORM_SHOOT == 1) {
                            sx = ENEMYX[i] - posX
                             sy = ENEMYY[i] - posY
                             tX = invDet * (dirY * sx - dirX * sy)
                             tY = invDet * (-planeY * sx + planeX * sy)

                             if (tY > 0.1 && tY < zbuffer[int(W/2)] && abs(tX) < 0.3 && tY < bestShootDistance) {
                                 bestShoot = i
                                 bestShootDistance = tY
                             }
                 }
                 if (ENEMY_ALERT[i] == 0) continue

                 if (distance > 0.5) {
                    new0 = sprite[0] - (spriteX/distance)*0.05
                    new1 = sprite[1] - (spriteY/distance)*0.05

                    if (substr(map[int(sprite[1])], int(new0)+1, 1) == "0")
                        ENEMYX[i] = new0
                    if (substr(map[int(new1)], int(sprite[0])+1, 1) == "0")
                        ENEMYY[i] = new1
                 } else {
                     ISHURTING = 1
                     HEALTH -= 1
                 }
        }

        if (DID_PERFORM_SHOOT == 1) {
            if (bestShoot >= 0 && bestShootDistance <= GUNRANGE) {
                ENEMY_HEALTH[bestShoot] -= 10
                ENEMY_HEALTH_DID_UPDATE[bestShoot] = 1
                if (ENEMY_HEALTH[bestShoot] <= 0) ALIVE[bestShoot] = 0
                printf "\a"
            }
            DID_PERFORM_SHOOT = 0
        }

        if (every(ALIVE) == 1) {
            exit 0
        }


        if (DISABLE_RENDERING==0) {
                printf "\033[H"
                Cx = W/2
                Cy = H/2+H/4
                maxDist = sqrt(Cx*Cx + Cy*Cy)
                for (y = 0; y < H; y += 2) {
                    for (x = 0; x < W; x++) {
                            distCentre = sqrt((Cx-x)*(Cx-x) + (Cy-y)*(Cy-y))/maxDist
                            screen[y,x,"r"]=SHOW_HURT_TINT ? max(int(255*distCentre),screen[y,x,"r"]): screen[y,x,"r"]
                            screen[y+1,x,"r"]=SHOW_HURT_TINT ? max(int(255*distCentre), screen[y+1,x,"r"]): screen[y+1,x,"r"]
                             printf "\033[38;2;%d;%d;%dm",
                                screen[y,x,"r"],
                                screen[y,x,"g"],
                                screen[y,x,"b"]

                                ammoText = "AMMO: " AMMO

                                if (y == 2 && x < length(ammoText)) {
                                    if (AMMO == 0)
                                        printf "\033[1;38;2;255;0;0m"
                                    else
                                        printf "\033[38;2;255;255;255m"

                                    printf "\033[48;2;%d;%d;%dm%c",
                                        screen[y+1,x,"r"],
                                        screen[y+1,x,"g"],
                                        screen[y+1,x,"b"],
                                        substr(ammoText, x+1, 1)
                                } else {
                                    printf "\033[48;2;%d;%d;%dm▀",
                                        screen[y+1,x,"r"],
                                        screen[y+1,x,"g"],
                                        screen[y+1,x,"b"]
                                }
                    }

                    printf "\033[0m"
                }
                # printf "\033[2;1H\033[38;2;255;255;255mAMMO: %d\033[0m", AMMO
                fflush()
        }

        frames++

        now = systime()
        if (now > lastTime) {
            fps = frames / (now - lastTime)
            frames = 0
            lastTime = now
            if (DISABLE_FPS_COUNTER==0) {
                printf "\033[%d;1H FPS: %.1f", H/2 + 1, fps > "/dev/tty"
                fflush("/dev/tty")
            }
        }
    }

    if (HEALTH <= 0) {
        exit 1
    }

}
