# SHEBANG! (aka shell doom)
<img src="docs/ss1.png"/>
This is an implementation of a doom-inspired game in bash and awk (most of the rendering stuff is in awk btw). It was built on zorinos (/bin/bash version 5.2.1 )
Nothing too fancy, it uses the raycasting and sprite rendering techniques written in these articles:

[https://lodev.org/cgtutor/raycasting.html](https://lodev.org/cgtutor/raycasting.html)

[https://lodev.org/cgtutor/raycasting3.html](https://lodev.org/cgtutor/raycasting3.html)

```sh
curl -fsSL https://github.com/Hammad-hab/Shell-Doom/archive/refs/tags/doom.tar.gz | tar xz && cd Shell-Doom-doom && source ./index.sh
```
## Controls
- WASD to move around (Arrow keys also work!)
- E to shoot

A short walkthrough of what eveything is:
- formatting.sh contains ansi escape codes for various colours and fromatting
- maps.sh contains all the maps (and a utility function inline that is used when passing maps from bash to awk)
- ui.sh contains a little crude ui rendering utility I wrote.
- title.sh contains GAMEOVER and TITLE ascii art generated using this cool website:
  `https://patorjk.com/software/taag/` (Font:Bloody)
- renderer.sh contains a wrapper around the renderer.awk function, allowing the main menu to execute it directly
- index.sh contains all the menu rendering code (utilizing ui.sh)
- renderer.awk is the main thing. It contains a crude implementation from Lode's article, along with shooting, sprite rendering and damage etc.
- textures/load_texture.awk contains utility functions for loading rectangular and square textures from my file format (yes I made it!) called `.shmap` (pretty simple actually, I'll document it later).

## Breakdown of .shmap

Because of how the renderer works, I decided to create a file format that can directly be read with minimal parsing.
Let us assume we have a `m` by `n` picture. Every non-empty line contains `n` colours in hexadecimal seperated by spaces. 
There are `m` such lines, each repersenting a certain x cordinate. So for instance, first line will contain all the colours
in the strip `x=0`. That's it! that's shmap. Honestly, I didn't actually plan this or anything, this is one of those things
where implementation became design. My renderer had some quirks, and those quirks became the file format. There's a small
python utility called `png2shmap` that did the conversions.

This file becomes increasingly inefficient the bigger the sprite, but most sprites here are below 100px on each dimension. 
Therefore it works just fine.


## Note on performance:
Yes this is hyperinefficient, it's slow, sloppy etc, the maximum frames I managed to get were 31fps on a 
80x48 terminal. Depending on your emulator or device, you could potentially get higher fps (or lower for that matter).
Try NOT to play this in fullscreen.
Also, if you want extremely high resolution, decrease the font size of your terminal until it's barely readable, then
run the game. You'll get a fairly good resolution (and zero fps for that matter :D).
<div align="center">
  <img src="docs/sshighres.png" width="49%" />
  <img src="docs/sslowres.png" width="49%" />
</div>
