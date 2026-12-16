# https:#lodev.org/cgtutor/raycasting.html
. ui.sh

start()
{
stty -echo -icanon min 0 time 1

size=$(stty size < /dev/tty)
read -r height width <<< "$size"
height=$((height * 2))

awk -v argw="$width" -v argh="$height" '
    function abs(x) {
        return x < 0 ? -x : x
    }
    function floor(x) {
        return (x < 0 && x != int(x)) ? int(x) - 1 : int(x)
    }

   BEGIN {
   W = argw
   H = argh
   texWidth = 64
   texHeight = 64
   posX = 12.5
   posY = 10.5

   
   dirX = 0
   dirY = 1
   
   planeX = -0.66
   planeY = 0
   step = 0.5
   rotSpeed = 0.1

    map[0]  = "111111111111111111111111"
    map[1]  = "100000000000000000000001"
    map[2]  = "100000000000000000000001"
    map[3]  = "100000000000000000000001"
    map[4]  = "100000222222000030303001"
    map[5]  = "100000200020000000000001"
    map[6]  = "100000200020000030003001"
    map[7]  = "100000200020000000000001"
    map[8]  = "100000220220000030303001"
    map[9]  = "100000000000000000000001"
    map[10] = "100000000000000000000001"
    map[11] = "100000000000000000000001"
    map[12] = "100000000000000000000001"
    map[13] = "100000000000000000000001"
    map[14] = "100000000000000000000001"
    map[15] = "100000000000000000000001"
    map[16] = "144444444000000000000001"
    map[17] = "140400004000000000000001"
    map[18] = "140000504000000000000001"
    map[19] = "140400004000000000000001"
    map[20] = "140444444000000000000001"
    map[21] = "140000000000000000000001"
    map[22] = "144444444000000000000001"
    map[23] = "111111111111111111111111"


    srand()
    
    for (tx=0; tx<texWidth; tx++) {
        for (ty=0; ty<texHeight; ty++) {
    
            # Mortar lines
            if (ty%16 == 0 || tx%32 == 0) {
                r=55; g=48; b=43
            }
            else {
                # Base brick color with slight variation
                shade = int(rand()*25) - 12
                r = 175 + shade
                g = 65 + shade
                b = 45 + shade
    
                # Random dark chipped spots
                if (rand() < 0.045) {
                    shade = int(rand()*65)
                    r -= shade
                    g -= shade
                    b -= shade
                }
    
                # Occasional lighter worn spots
                if (rand() < 0.025) {
                    shade = int(rand()*35)
                    r += shade
                    g += shade
                    b += shade
                }
            }
    
            # Clamp RGB values
            if (r<0) r=0
            if (g<0) g=0
            if (b<0) b=0
            if (r>255) r=255
            if (g>255) g=255
            if (b>255) b=255
    
            texture[0,ty,tx] = r "," g "," b
        }
    }

    # Texture 1: Rough concrete
    for (tx=0; tx<texWidth; tx++) {
        for (ty=0; ty<texHeight; ty++) {
            shade = int(rand()*35) - 17
            r=115+shade; g=120+shade; b=115+shade
    
            # Dark pores and pits
            if (rand()<0.09) {
                r-=35; g-=35; b-=35
            }
            # Lighter concrete grains
            if (rand()<0.045) {
                r+=35; g+=35; b+=35
            }
    
            texture[1,ty,tx] = r "," g "," b
        }
    }
    
    # Texture 2: Blue ceramic tiles
    for (tx=0; tx<texWidth; tx++) {
        for (ty=0; ty<texHeight; ty++) {
            if (tx%16==0 || ty%16==0) {
                r=20; g=30; b=40
            } else {
                shade=int(rand()*20)-10
                r=45+shade; g=95+shade; b=145+shade
    
                # Occasional surface scratches
                if (rand()<0.025) {
                    r-=25; g-=25; b-=25
                }
            }
    
            texture[2,ty,tx] = r "," g "," b
        }
    }
    
    # Texture 3: Weathered wooden planks
    for (tx=0; tx<texWidth; tx++) {
        for (ty=0; ty<texHeight; ty++) {
            shade=int(rand()*25)-12
            r=130+shade; g=75+shade; b=35+shade
    
            # Vertical wood grain
            if (tx%13==0 || tx%13==1) {
                r-=35; g-=25; b-=12
            }
    
            # Dark knots
            if ((tx-20)^2/18 + (ty-20)^2/12 < 1 ||
                (tx-48)^2/18 + (ty-45)^2/12 < 1) {
                r-=45; g-=30; b-=15
            }
    
            # Scratches
            if (rand()<0.025) {
                r-=30; g-=25; b-=15
            }
    
            texture[3,ty,tx] = r "," g "," b
        }
    }
    
    # Texture 4: Rusty metal
    for (tx=0; tx<texWidth; tx++) {
        for (ty=0; ty<texHeight; ty++) {
            shade=int(rand()*30)-15
            r=105+shade; g=65+shade; b=38+shade
    
            # Rust patches
            if (rand()<0.10) {
                r+=45; g+=15; b-=10
            }
    
            # Dark corrosion
            if (rand()<0.055) {
                r-=40; g-=35; b-=25
            }
    
            # Occasional metallic highlights
            if (rand()<0.02) {
                r+=55; g+=55; b+=55
            }
    
            texture[4,ty,tx] = r "," g "," b
        }
    }
    
   while (1) {
       key = ""
       r = (getline key < "/dev/tty")
       close("/dev/tty")
       if (r > 0 && key != "") {
           k = substr(key, length(key), 1) # apparently we dont have key repeats
           if (k == "w") {
               newX = posX + dirX * step
               newY = posY + dirY * step
           
               if (substr(map[int(posY)], int(newX)+1, 1) == "0")
                   posX = newX
               if (substr(map[int(newY)], int(posX)+1, 1) == "0")
                   posY = newY
           }
           else if (k == "s") {
               newX = posX - dirX * step
               newY = posY - dirY * step
           
               if (substr(map[int(posY)], int(newX)+1, 1) == "0")
                   posX = newX
               if (substr(map[int(newY)], int(posX)+1, 1) == "0")
                   posY = newY
           }
           else if (k == "a") {
                oldDirX = dirX
                dirX = dirX * cos(-rotSpeed) - dirY * sin(-rotSpeed);
                dirY = oldDirX * sin(-rotSpeed) + dirY * cos(-rotSpeed);
                oldPlaneX = planeX;
                planeX = planeX * cos(-rotSpeed) - planeY * sin(-rotSpeed);
                planeY = oldPlaneX * sin(-rotSpeed) + planeY * cos(-rotSpeed);
           }
           else if (k == "d") {
               oldDirX = dirX
               dirX = dirX * cos(rotSpeed) - dirY * sin(rotSpeed);
               dirY = oldDirX * sin(rotSpeed) + dirY * cos(rotSpeed);
               oldPlaneX = planeX;
               planeX = planeX * cos(rotSpeed) - planeY * sin(rotSpeed);
               planeY = oldPlaneX * sin(rotSpeed) + planeY * cos(rotSpeed);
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
           
          for (y = 0; y < H; y++) {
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
       printf "\033[H"
       
       for (y = 0; y < H; y += 2) {
           for (x = 0; x < W; x++) {
               printf "\033[38;2;%d;%d;%dm",
                   screen[y, x, "r"],
                   screen[y, x, "g"],
                   screen[y, x, "b"]
       
               printf "\033[48;2;%d;%d;%dm",
                   screen[y+1, x, "r"],
                   screen[y+1, x, "g"],
                   screen[y+1, x, "b"]
       
               printf "▀"
           }
           printf "\033[0m\n"
       }
       
       fflush()
   }

    
   }
'

}

