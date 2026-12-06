# egg-9 examples

One [egg-9](https://github.com/frandberg/egg-9) project whose scenes are the engine's examples:

- **`level`**, a small platformer: tilemaps, prefabs, animators, lights at dusk, text and 2D physics.
- **`courtyard`**, a 3D scene to walk around in first person: glTF models, a shadowed sun, point
  lights, bloom and 3D physics.

The game runs a 2D scene as the platformer and a 3D scene as the walk, so the editor plays whichever
scene is open. It starts on the level; Tab switches between the two.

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
  wheel to zoom, F1 for the physics view, Escape to quit.
- **Courtyard:** right mouse button to look, W/A/S/D to walk, Space to jump, F1 for the physics view,
  Escape to quit.
- **Either:** Tab to go to the other.

## Licenses

The font is Inter, under the SIL Open Font License (`assets/fonts/OFL.txt`). Everything else was made
for these examples.
