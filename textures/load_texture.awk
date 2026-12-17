function hex2dec(h, i, v) {
    h = toupper(h)
    v = 0

    for (i = 1; i <= length(h); i++)
        v = v * 16 + index("0123456789ABCDEF", substr(h, i, 1)) - 1

    return v
}

function load_shmap(file, texture, tidx) {
    row = 0

    while ((getline line < file) > 0) {

        if (line == "")
            continue

        n = split(line, colors, " ")

        for (col = 0; col < n; col++) {
            hex = colors[col + 1]

            r = hex2dec(substr(hex, 1, 2))
            g = hex2dec(substr(hex, 3, 2))
            b = hex2dec(substr(hex, 5, 2))

            texture[tidx, row, col] = r "," g "," b
        }

        row++
    }

    close(file)

    return row
}

function load_rect_shmap(file, texture, tidx, dim) {
    row = 0
    cols = 0
    while ((getline line < file) > 0) {

        if (line == "")
            continue

        n = split(line, colors, " ")
        cols = n
        for (col = 0; col < n; col++) {
            hex = colors[col + 1]

            r = hex2dec(substr(hex, 1, 2))
            g = hex2dec(substr(hex, 3, 2))
            b = hex2dec(substr(hex, 5, 2))

            texture[tidx, row, col] = r "," g "," b
        }

        row++
    }

    close(file)

    dim[0] = cols
    dim[1] = row
}
