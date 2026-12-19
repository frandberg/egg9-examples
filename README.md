# egg-9 examples

One [egg-9](https://github.com/frandberg/egg-9) project whose scenes are the engine's examples:

- **`level`**, a small platformer: tilemaps, prefabs, animators, lights at dusk, text and 2D physics.
- **`courtyard`**, a 3D scene to walk around in first person: glTF models, a shadowed sun, point
  lights, bloom and 3D physics.
- **`cove`**, a coast of scanned rocks and a cliff, about 4.8 million triangles, flown over: levels of
  detail and clusters on a real scene.
- **`detail`**, two flat planes of sand side by side, flown over: on the left a texture shrunk to a
  scan's resolution with the full texture as its detail map, on the right the full texture alone — what
  a detail map should look like, the right plane being the answer.

The game runs a 2D scene as the platformer and a 3D scene as the walk, so the editor plays whichever
scene is open. It starts on the level; Tab goes to the next scene.

## Running

Clone this repository beside egg-9 and build egg-9's editor and command line there:

```sh
git clone https://github.com/frandberg/egg-9
git clone https://github.com/frandberg/egg9-examples
cd egg-9
zig build install
zig-out/bin/egg9 build ../egg9-examples run    # the game, on the level
zig build editor -- ../egg9-examples           # the editor, on the project
```

The editor and `egg9` build the project against the egg-9 they were built from.

## Controls

- **Level:** arrows or A/D to run, Space/Up/W to jump, Down + jump to drop through a plank, the scroll
  wheel to zoom, F1 for the physics view, Escape to quit. On a gamepad: the left stick or the d-pad to
  run, the bottom face button to jump, down + jump to drop.
- **Courtyard:** right mouse button to look, W/A/S/D to walk, Space to jump, F1 for the physics view,
  F2 to color each triangle, then each cluster, Escape to quit. On a gamepad: the left stick to walk,
  the right to look, the bottom face button to jump.
- **Cove:** right mouse button to look, W/A/S/D to fly, Q/E down and up, F2 to color each triangle,
  then each cluster, Escape to quit.
- **Any:** Tab to go to the next.

## Licenses

The font is Inter, under the SIL Open Font License (`assets/fonts/OFL.txt`). The cove's scans in
`assets/models/` are from [Poly Haven](https://polyhaven.com), CC0, by Rob Tuytel and Rico Cilliers:
[Coast Line 01](https://polyhaven.com/a/coast_line_01), [Coast Line 02](https://polyhaven.com/a/coast_line_02),
[Coast Rocks 01](https://polyhaven.com/a/coast_rocks_01), [Coast Rocks 02](https://polyhaven.com/a/coast_rocks_02)
and [Coastal Cliff 04](https://polyhaven.com/a/coastal_cliff_04); the detail laid over its beach in
`assets/textures/rocky_trail/` is [Rocky Trail](https://polyhaven.com/a/rocky_trail), CC0, by Amal
Kumar; the detail test's sand in `assets/models/coast_sand_03/` is
[Coast Sand 03](https://polyhaven.com/a/coast_sand_03), CC0, by Rob Tuytel. Everything else was made
for these examples.
