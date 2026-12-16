function hex2dec(h, i, v) {
    h = toupper(h)
    v = 0
    for (i = 1; i <= length(h); i++)
        v = v * 16 + index("0123456789ABCDEF", substr(h, i, 1)) - 1
    return v
}

function load(file, tidx) {
    tx = 0
    ty = 0
    while ((getline line < file) > 0) {
          if (line == "") {               
              if (ty > 0) { tx++; ty = 0 } 
              continue
          }
          
        n = split(line, colors, " ")
        for (i = 1; i<= n; i++) {
            hex = colors[i]
            r = hex2dec(substr(hex, 1, 2))
            g = hex2dec(substr(hex, 3, 2))
            b = hex2dec(substr(hex, 5, 2))
            textures[tidx, ty, tx] = r "," g "," b
            ty += 1
        }
    }

    close(file)
}