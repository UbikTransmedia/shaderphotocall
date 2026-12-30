# Shader Photocall

A single HTML page that cycles through the GLSL shaders of a folder and overlays
two texts on them (say, an event name and a hashtag) laid out in diamonds: a
living photocall for a screen or a projector.

No server, no build step, no dependencies. Open `index.html` and go.

## Quick start

1. Download or clone this repository.
2. Open `index.html` in **Chromium or Chrome** (double click is enough).
3. Click **Choose folder…** and pick the `shaders` folder, or any folder of your own.
4. Press `M` for the settings and `F` for fullscreen.

Chromium-based browsers remember the folder: from then on, refreshing the page
(or pressing `R`) re-reads it, so adding a shader is just dropping a file in.
Other browsers work too, but ask for the folder on every visit.

## Keys

| Key | Action |
|---|---|
| `M` | Settings (shader list, rotation, photocall) |
| `V` / `B` | Previous / next shader |
| `C` | Show the code of the current shader, as a negative of the image |
| `T` | Show / hide the texts |
| `R` | Re-read the folder |
| `F` or double click | Fullscreen (also keeps the screen awake) |
| `Space` | Pause / resume the rotation |

## Settings

**Shaders tab.** Tick which shaders join the rotation, click a name to show it
now, and set the interval, sequential or random order, crossfade time and
render resolution (lower it if a heavy shader stutters).

**Photocall tab.** Two texts are placed on a chessboard grid over the shaders.
For each text: font, size, own rotation, bold, and any combination of
animations (wave, grow, wobble, pulse, swing, sway, blink, spin). For the grid:
rotation, spacing, blend mode, colour and opacity. The texts appear and
disappear on their own cycle, independent of the shaders, with a choice of
transitions.

Settings are stored in the browser (`localStorage`), per browser profile.

## Your own shaders

Put `.glsl`, `.frag`, `.fs` or `.fsh` files in the folder (subfolders are read
too). Two conventions are accepted:

- **Shadertoy style**: `void mainImage(out vec4 fragColor, in vec2 fragCoord)`
  with `iTime`, `iResolution`, `iMouse`, `iFrame`, `iDate`…
- **Plain fragment shader**: `void main()` with `u_time` / `u_resolution` /
  `u_mouse`, or `time` / `resolution` / `mouse`.

Single-pass only: there are no buffers, and `iChannel0–3` are bound to a black
texture, so shaders that need textures, audio or multiple passes will not look
right. A shader that fails to compile shows its error and is struck through in
the list. An optional `// Title: My shader` comment sets the name shown.

## Your own fonts

Any `.ttf`, `.otf`, `.woff` or `.woff2` inside the shader folder is loaded
automatically and offered in the **Font** field. A collection of 21 free
families ships in [`shaders/fuentes/`](shaders/fuentes/); see
[`LICENSES.txt`](shaders/fuentes/LICENSES.txt) there.

## Credits and licences

**Shader Photocall** (`index.html`) is © 2026 Guillem Carbonell, released under
the [GNU General Public License v3.0 or later](LICENSE).

**The shaders in `shaders/` belong to their respective authors.** They are
included as a sample collection, are not part of the program and are **not**
covered by its GPL: each one keeps the licence its author gave it, stated in
the file where the author stated one. Several are under Creative Commons
BY-NC-SA, which forbids commercial use: check each file before using it at a
commercial event. Credits as stated in the files themselves:

| File | Credit |
|---|---|
| `accretion.glsl`, `rocaille.glsl` | @XorDev |
| `auroras.glsl` | nimitz (@stormoid), CC BY-NC-SA 3.0 |
| `balatro.glsl` | original by localthunk |
| `battered_alien_planet.glsl` | CC0 |
| `borealspring.glsl` | ocb, CC BY-NC-SA 3.0 |
| `catdivision.glsl`, `coastallandscape.glsl` | bitless |
| `cosmicclouds.glsl` | Noztol |
| `drivehome.glsl`, `universe_within.glsl` | Martijn Steinrucken aka BigWings, CC BY-NC-SA 3.0 |
| `merrychristmas.glsl`, `merrychristmas388.glsl` | @kishimisu |
| `morphin_abstract.glsl` | Frostbyte, CC BY-NC-SA 4.0 |
| `palettes.glsl` | Inigo Quilez, MIT |
| `stars.glsl` | "Star Nest" by Pablo Roman Andrioli, MIT |
| `wolfenstein.glsl` | Reinder Nijhoff, CC BY-NC-SA 4.0 |

The remaining files carry no author line; they belong to their authors all the
same. If one of them is yours and you want it credited differently or removed,
please open an issue.

The shaders in `deprecated/` were written for this project and are under the
same GPL as the program.

**The typefaces** in `shaders/fuentes/` belong to their authors under free
licences (SIL OFL 1.1, Apache 2.0, MIT/Bitstream Vera, GUST/LPPL); the full
texts are in `shaders/fuentes/licenses/`.
