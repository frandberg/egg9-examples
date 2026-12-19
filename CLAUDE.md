# egg9-examples

egg-9's examples: one project, a game made with egg-9 the way any game is, whose scenes are the
examples — `level`, a small platformer, `courtyard`, a 3D scene to walk around, and `cove`, a coast of
Poly Haven's scanned rocks and a cliff, millions of triangles drawn by their clusters. It is the app the
engine and the editor are worked on through: egg-9's `CLAUDE.md` holds the test tiers and the
smoke-test command, and egg-9's `src/application/CLAUDE.md` the app contract its game implements.

## Working from here

- **This repository is cloned beside egg-9** (`~/dev/egg-9` and `~/dev/egg9-examples`), and worked on
  with that checkout's editor and its `egg9`: `zig-out/bin/egg9 build ../egg9-examples run` at egg-9's
  root opens a 1280×720 window titled "egg-9 Examples" on the level; `zig build editor --
  ../egg9-examples` opens the editor on it, at the scene opened last or `project.zon`'s
  `first_scene`. A step needs the editor's build tools, which only the editor and `egg9` pass: plain
  `zig build` here refuses, saying so.
- **`build.zig.zon` names egg-9 by URL, a commit of it, and nothing builds against that commit but a
  build run without egg-9's tools.** The editor and `egg9` build this project against the egg-9 they
  were built from (`--fork`, egg-9's `editor/CLAUDE.md`), so an engine change is seen here at once,
  and the game library carries the editor's fingerprint. By URL rather than by path because egg-9's
  `zig build test-project` fetches this repository as a package — its copy in Zig's cache, where no
  path reaches egg-9 — and builds it against the checkout it runs in; a commit here is seen there once
  egg-9's `build.zig.zon` names it.
- **An engine change that breaks the game is two commits**: one here, then egg-9's pin of this
  repository moved to it. Moving this repository's pin of egg-9 is only for a build without egg-9's
  tools, and never needed to work on it.
- **A smoke test runs the installed binary, not the `run` step**, and interrupts it within seconds:
  the command is egg-9's `CLAUDE.md`'s, `### Verifying changes`.

## The project

- **A project like any other**: `project.zon` — its name, bundle identifier, registry, first scene,
  game and program — and `build.zig`, one call to `egg9.project.add` (egg-9's
  `build/project/project.zig`), the call every project makes. Every value of this project lives in
  `project.zon` and nowhere else. If something it needs is not reachable through egg-9's `build.zig`'s
  `pub` declarations, that is a gap in egg-9's public surface.
- **A game and the platform it runs on, apart** (`application`).
  - **The game is `src/game/`, a module of its own** (`game`): `Game` in `Game.zig`, and `root.zig`
    exporting it. **`Game` is the app**: it declares the one canvas it draws to (`.main`), the device,
    audio, its 60 Hz step, that closing quits and that it starts on a scene, and is handed the canvas, its
    input, the device, a view of a mixer and the scene by whatever runs it — the runtime alone, or the
    editor playing the scene. It never creates a window and never quits: Escape returns `.quit` from `onUpdate`, and its
    host decides what that means.
  - **Which game runs is the scene's kind** (`engine.scene.loadFormat`): a 2D scene is the platformer
    (`Platformer.zig`), a 3D scene the walk (`Walk.zig`), each made in place in `Game.running`
    and handed every callback. Each is a game of its own — its renderer, its world, its meaning —
    and neither knows the other.
  - **Each game running is heard through a bus of its own**, made by `Game` as it starts and
    destroyed as it stops, handed to it as the `Audio` its world plays into (`audio.viewAt(bus)`): what
    it leaves playing ends with it, and the listener it places is that bus's.
  - **Tab goes to the next example** — the level, the courtyard, the cove, the detail test, then the
    level again, and the level from any other scene: the game running stopped and the next started on
    its scene, a plain run's one way to reach the 3D scenes. A game that fails to start leaves none running, its
    error the update's; Tab tries again.
    Game data — the running scene, its camera and physics, the renderer — is the game's. The asset
    *manager* is not: the game names assets by uuid and reaches them through `ctx.assets`.
  - **The program is `src/root.zig`: the game, its platform, its window and where it starts** — a
    window system, a GPU with rendering and presentation and audio, on those its target has, the `.main`
    canvas as a 1280×720 window titled "egg-9 Examples", and the level as the scene it starts on, as
    `app_desc` for the runtime. Nothing else is the program's, which is the point: the editor runs the
    same game on its own platform, in a panel it sizes itself, on the scene it is editing, of either
    kind.
  - **`asset_names` is a module of its own**, imported by the game and the program (egg-9's
    `build/CLAUDE.md` has why).
- **The game is only engine calls plus game logic, and that is the check this project exists for.**
  Every engine feature is exercised here through the surface any game uses. Anything an app would
  otherwise write as plumbing — the window, surface and renderer chain, asset ownership, sprite
  resolution, scene loading, camera control, the program around the game — belongs in the engine, and
  `src/game/` is where that shows: if a feature needs scaffolding here, the engine is missing an API.
  - **No tools of its own.** A tool written for the examples alone is engine work aimed at the wrong
    place. The asset pipeline's own fixtures are egg-9's `tests/assets/`; the examples' art is files,
    edited as any game's art is.
  - **No stress path.** A benchmark is not a feature test: measuring the renderer means a benchmark in
    egg-9's `bench/`, not a switch in the game.

## The assets

- **`assets/` is the asset tree, with `registry.json` at its root**, which makes the registry's own
  directory the single anchor for every `source_path` (egg-9's `src/assets/CLAUDE.md`). The level's
  entries:
  - `platformer` (atlas) and `bg_sky`, `bg_hills_far`, `bg_hills_near` (textures) are the art,
    placeholder pixel art.
  - `level` is the scene; `ground`, `platforms` and `grass` are tilemaps, each pointed at by the scene
    entity tagged the same; `coin` and `crate` are prefabs, the level's coins and crates their
    instances; `player_animator` and `coin_animator` are animators (`animators/`), the player's and
    every coin's; `inter` is a font, Inter (`fonts/`, with its OFL license), baked to a distance-field
    page at build time, which the level's sign and the coin counter are written in.
  - The atlas and the textures declare `color_space: srgb`. That is not a default; see
    egg-9's `src/runtime/CLAUDE.md` for why `linear` silently washes color art out, and
    egg-9's `src/tools/asset_registry/CLAUDE.md` for why `add` echoes the field it wrote.
- **The art is placeholder pixel art, committed as files**: the atlas PNG and its Aseprite-array JSON,
  its normal map, and the three background PNGs. A real export with the same frame names drops in with
  no other change.
  - **The atlas carries its animations as Aseprite frame tags**: `idle`, `run` (`player_run`,
    `player_run_2`), `jump`, and `coin` (`coin`, `coin_spin`, ping-pong). A tag is a contiguous run of
    frames, so a tag's frames sit together on the page. The level names sprites, never indexes them, so
    relaying the page changes nothing else.
  - **16 px cells on a 20 px grid, edges extruded 2 px into the gaps.** Nearest filtering at a
    fractional camera position can sample one texel past a quad's edge; without extrusion that is the
    neighboring sprite, a seam between ground tiles.
  - `pixel` is one white texel, and nothing draws it.
  - Rotated and trimmed frames are covered by egg-9's `src/core/assets/frame_shapes_test_atlas.json`, not by
    this atlas.
  - **The atlas has a normal map, derived from its page** (`atlases/platformer_n.png`, the registry's
    `normal_map`), so every sprite and tile is lit by the direction its light comes from. Per frame, a
    height field — a bevel rising over three pixels from every transparent pixel inside the frame,
    never from its border, so a tile that fills its cell tiles without a seam, plus the art's
    brightness — and normals by its slope, never read across a frame; the padding extruded as the
    page's is. The script that derives it is not committed (no tools of its own); a real normal map,
    painted or exported, drops in under the same name.
- **The guard is a rig** (`assets/rigs/guard.json`, version 3, registered `guard_rig`): thirteen bones
  — legs, a body, a head, a cape of two bones, two arms of two bones, a hand and the off hand's grip on
  the weapon (`off_grip`, under the hand) — and parts drawn from
  its own atlas (`atlases/guard.png`, registered `guard`, 16 to a unit, nearest, like the platformer's):
  a torso, a head, the left arm's two parts, legs, a sword and an axe with a `tip` point each, and two
  **mesh parts**: the right arm, one sprite on a grid of four rows skinned to the arm's two bones by
  distance (`skin`), so it bends at the elbow rather than stacking two parts; and the cape, a grid
  skinned to its two bones. **Its off hand is on ik** (`off_hand`, the left arm's two bones reaching
  `off_grip`), so it holds the weapon two-handed through every pose the clip gives the right arm, with no
  key of the left arm's own. Its swing (`rigs/guard_swing.json`, `guard_swing`) is a clip of 1.4 s: a
  wind-up eased `in_back`, the strike, a squash of the body as it lands, the cape swept back on its
  bones and flared at its hem by deform keys, `hit` at the strike and `swap` near the end. Placeholder pixel art
  from a script not committed (no tools of its own); a real rig's parts drop in under the same names.
- **Scale: 16 art pixels to a world unit, 48 screen pixels to a world unit, nearest filtering.** The
  first and the last are the art's own — `pixels_per_unit: 16` and `filter: nearest` on the atlas and
  the three backgrounds in `registry.json` — and size and sample sprites, tiles and background tiles
  alike; the second is the level's `camera` entity's projection (`fixed_scale: 48`), the scene's starting
  view — the editor frames the scene itself. A tile is one unit, so the level sits on
  a whole-number grid, and three screen pixels per art pixel is a whole multiple, so pixels stay square
  at the starting zoom. Zooming is allowed and goes uneven; zoomed out, mipmaps keep the art clean.
  The backgrounds have full chains, the atlas two levels — as deep as its 2 px extrusion keeps sprites
  apart (egg-9's `src/runtime/CLAUDE.md`). Zooming further out than half size would need wider padding in
  `platformer.png`.
- **The sounds are made, not recorded** (`assets/sounds/`), mono 16-bit WAVs: `jump`, a blip rising
  from 280 to 760 Hz in 0.16 s, and `coin_sound`, two bell notes, B then E, at 44.1 kHz; `music`, the
  level's, eight seconds of C, A minor, F and G — a pad, a bass on each root and an arpeggio over it —
  and `ambience`, the courtyard's, six seconds of wind with a trickle of water under it, at 22.05 kHz.
  `coin_sound` is named apart from the `coin` prefab, as `crate_mesh` is from `crate`.
  - **The two that loop are seamless by construction**: the music is rendered into a buffer of its own
    length, every note's tail wrapped round onto its start, so the last chord's release sounds over the
    first bar as it would were the piece played again; the ambience's noise is made a second longer and
    that second crossfaded into its first by equal power, and its swells are whole cycles of the loop.
    A loop that clicks at its seam is a file to fix here, not the mixer's.
  - **Synthesized by a short script on Python's standard library**, seeded, so it makes the same
    bytes; like the normal map's, it is not committed (no tools of its own). A recording or a composed
    piece drops in under the same name, a WAV or an Ogg Vorbis file.
- **The courtyard's models are plain shapes in glTF** (`assets/meshes/`): a stone ground
  (`ground_mesh`), a crate with a normal map and no tangents (`crate_mesh`) — MikkTSpace makes them at
  bake — a pillar of a plain color, and an orb glowing past bloom's threshold
  (`KHR_materials_emissive_strength`). Each `.gltf` names its buffer and images beside it, so the build
  re-bakes it when any of them changes. Any glTF tool edits them. `crate_mesh` and `ground_mesh` are
  named apart from the level's `crate` prefab and `ground` tilemap: one registry names each asset
  once.
- **The courtyard's ground collides as its own triangles**: `ground.gltf` is registered twice, as the
  mesh it draws and as a collision mesh (`ground_shape`, `asset-reg -- add --collision-mesh=`), baked
  from the same model, so what is walked on is what is drawn.

## The level: the scene and the live world

- **The game is the engine's common case plus what the level means**: it makes a `Renderer2D`,
  loads the scene it is handed into an `engine.World2D` drawn by it (`World2D.load`), and each step
  updates the world first — physics, then what touching things means, the player's move, the
  camera — and each frame renders it between steps. The world is the engine's live world (egg-9's `src/engine/CLAUDE.md`,
  `world2d/`): every sprite, animator, light, tile, text, shape and body, the backdrops, the
  environment and the starting camera. What `Platformer.zig` adds is the level's meaning, as the game's own
  data keyed by the world's ids (`World2D.Id`) — the player's movement and what its animator is told,
  coins taken with `world.remove` and counted, the saw sending the player back, the camera's
  following and zoom, the debug view — and nothing of it is kept in the world. It moves the player
  only through the world — `world.moveAndSlide`, `world.place` to face the other way and
  `world.teleport` to respawn, drawn at the start at once —
  so the player's transform is current all frame; the step's contacts (`world.contacts`) name the ids
  it holds.
- **The level holds the engine's components only; what an entity means is a game's.** A scene holds
  `engine.scene2d.Components` and nothing a game defines (egg-9's `src/engine/CLAUDE.md`, `scene/`).
  - **One-offs by tag:** every entity's tag is a constant the build generates
    (`asset_names.level_entities.player`, `saw`, `coin_1`, …), which the game finds an entity by
    (`world.findByUuid`): the player, the saw and the coin counter (`tagged`). The saw turns by its
    body's `angular_velocity`, data in the level.
  - **Scenery means nothing**: an entity the game does not name is drawn and collides, and touching it
    does nothing.
  - **Kinds by prefab:** the five coins and four crates are instances of `prefabs/coin.json` and
    `prefabs/crate.json`, their sprite and body there once — and the coin's `animation` and `light`, and
    its `glow`, an entity under its root, so every coin spins, lights and glows with no game code,
    and a coin placed in the editor has its glow. `crate_4`, tinted blue, keeps its own sprite: an
    override.
  - **The animators are assets of their own** (`animators/player.json`, `animators/coin.json`,
    registered as `player_animator` and `coin_animator`): the player's states `idle`, `run` and
    `jump` on `grounded` and `speed`, the coin's one ping-pong spin. The entities name them
    (`animation`), every coin through its prefab, and a game sets the player's parameters by
    `asset_names.player_animator_parameters`.
  - **Every coin is in the `coins` collection** (`scenes/level.collections.json`, named in the
    level's registry entry): `asset_names.level_collections.coins`, the five in order, which the game
    finds at load and holds one id each of — a coin is a coin by being listed there, so one placed in
    the editor and added to the collection is one.
- **The level is a scene: `assets/scenes/level.json`, which the game starts on** — an asset like any
  other; the editor serves its unsaved edits under the same handle while it plays. **Handed which
  scene, never the scene**: the game declares `start_scene`, and `Platformer.init` is handed the level by
  the program or a 2D scene open in the editor, and loads whichever it is handed. What it gives meaning to
  it finds by the level's generated uuids, so on another scene it finds none of it — no player, no
  coins — and the scene runs as the common case. No `onSceneLoad` callback: loading is synchronous, so
  the game has its world on the next line (egg-9's `src/application/CLAUDE.md`).
  - **Taking a coin takes what is placed under it**: `world.remove` removes an entity with its
    descendants, the coin's glow — inside the contact loop, since removing a body leaves the step's
    contacts as they were; the coin's id is cleared on the first, so a second contact with it counts
    nothing.
- **Its settings are the level's**: the dusk environment, the sky's clear color (its own top color,
  so the sky has no visible top edge), gravity of 30 — which the player's own falling reads too — the
  three backdrops, and the `camera` entity at the player's start, named the starting camera, which
  the game then moves.
  - **Sprites are named, not indexed** — `SpriteRef` holds the name, which survives the atlas being
    re-exported in another order.
  - **`level.json` is in exactly the shape `Scene2D.save` produces** — every field present, components in
    declaration order, sorted by uuid, no trailing newline — so an editor's first save is a no-op diff.
    Edit it with the editor; a hand edit keeps that shape.

## What the level's entities are for

JSON has nowhere to say it, and several are fixtures, not decoration. All are on the one `platformer`
page, so the whole level is one bound texture and one draw.

- **The ground is one entity with a `tilemap` and a `tilemap_collider`** (`assets/tilemaps/ground.json`,
  25 × 3 cells from x = −12, y = −4, at `z = 0.5`), its solid cells merged into two static boxes either
  side of the two-cell gap at x = 4 and 5, which holds the saw.
- **The platforms are one entity with a `tilemap` and a `tilemap_collider`**
  (`assets/tilemaps/platforms.json`, 10 × 3 cells from x = −6, y = 1, at `z = 0.5`: three planks on
  the top row, four on the bottom, the middle row empty). Each plank is a one-way tile whose collider
  is inset to the top three eighths of its cell (`one_way` and `inset`, `src/assets/CLAUDE.md`). Each
  row of planks merges into one body — a row of seamless boxes, which is what a body sliding along it
  wants.
- **Crates** are their own entities at `z = 0.5`, dynamic. **A tilemap is the backdrop at its depth** —
  its tiles' `sort_order` is below a sprite's (egg-9's `src/engine/CLAUDE.md`) — so a crate on the ground,
  both at 0.5, is drawn over it whatever order they are handed to the renderer in, and the editor's
  view stacks them as the game does with nothing to imitate.
- **The two `bush`es at x = −1 and −0.25, *equal* `z = 0.6`, overlapping on purpose.** `.less` would
  reject the second and make it vanish in the overlap; `.less_or_equal` lets it paint over. The
  tie-break is the order quads are handed over, which is the scene's **uuid order** — the right bush's
  uuid sorts after the left's, so the right bush must be in front. Give either a new uuid and check the
  pair still overlaps the same way.
- **A `glow` behind every coin**, the coin prefab's entity under its root, at its center and `0.05`
  farther (`z = 0.45` in the world against the coin's `0.4`, tint alpha 0.75): blending, and a prefab
  of several entities — each coin's glow an entity its instance makes, with no tag of its own
  (`asset_names.coin_entities.glow` names the prefab's glow, `engine.scene2d.findInstanceEntity` a coin's). The glow is a
  soft alpha falloff, so the background shows through it and the coin composites over it; a
  hard-edged square there would mean blending never reached the pipeline, and a glow *over* the coin
  would mean the depth sort did not.
- **The tinted `crate` at x = 9**: the multiply against the sampled texel, visible against its
  untinted neighbors.
- **The `grass` tilemap at `z = 0.1`, in front of the player (`0.3`)**: back-to-front order — and why
  it is a tilemap of its own rather than cells of the ground, since a tilemap has one depth. Six
  `grass_front` tiles from x = −3, y = −3, none solid, and no `tilemap_collider`: it draws and nothing
  collides with it. The player starts in it, feet hidden; walking out shows them.
- **The `sign` under the lower planks** ("Down + jump: drop down", `z = 0.55`, centered at x = −4.5): a
  `text` component in `inter`, 0.3 units to the em, so text drawn through the sprite pass is seen at
  the game's own scale — where to look that it stays sharp at the starting zoom and zoomed either way,
  which a distance field is for. Its glyphs are built once when the level loads, as tiles are, and
  the level's `bounds` count it.
- **The `guard` at x = 7, facing left by its x scale**: a rig (`rig2d`) swinging its weapon, its clip
  played from its spawn by its `rig` component. Each time the swing reaches `swap`, the game changes
  the weapon its hand holds — sword, then axe — by `World2D.setRigPart` with the ids the build generates
  (`guard_rig_slots.weapon`, `guard_rig_attachments`, `guard_swing_events.swap`): a part swapped by game
  code over a clip that never names it, which is how a game hands a character many weapons.
- **The `saw`, turning at 3 rad/s by its kinematic body's `angular_velocity`**: a *rotating* box,
  whose contacts and their normals turn with it in a physics view (`World2D.drawDebug`). It also keeps the bytes the
  renderer writes changing every frame, so a write race between frame slots shows rather than being
  masked by identical data.
- **The level is at dusk** — the engine's lighting exercised through data, as its other features are:
  the scene's environment (a blueish ambient of 0.3/0.32/0.48, ACES, bloom above 0.9 at 0.4), a warm
  `light` on every coin through its prefab, a lantern on the player and a red light on the saw, the
  coins' glows and the sign `unlit`. The world sets the level's environment on its renderer group
  and adds each entity's light, which follows it as it moves; the coin counter is on the screen layer, past the light.
  Every light is at the default height, one unit. **How it looks is for a person to judge**: no test
  pins it.

## How the level plays

- **Arrows or A/D run, Space/Up/W jumps, Down + jump drops through a plank, the scroll wheel zooms, F1
  shows the physics view, `[` / `]` halve and double the physics sub-steps (logged, 1 to 16), Escape
  quits.** Quitting is asked of the host (`Request.quit`): the runtime ends the program, the editor
  stops playing. The `body` component carries the physics — collider, kind, sensor, one-way — and
  what touching a thing means is game logic in `handleContacts`: a coin is taken, the saw sends the
  player back.
- **The player animates by its animator**, `player_animator`: states `idle`, `run` and `jump` (frame
  tags of the atlas), parameters `grounded` and `speed`, and transitions — to `jump` from any state
  when `grounded` is unset, to `run` when it is set and `speed` is above 0.5, to `idle` when set and
  below. The game tells it `grounded` and `speed` each update by the ids the build generates
  (`animators.setBool(animator, asset_names.player_animator_parameters.grounded, …)`, `setFloat`);
  which clip is which is the animator's, edited in the inspector. It faces the way it runs by its
  entity's x scale (`world.place`).
- **The player is kinematic and its movement is game code** over one engine call, `world.moveAndSlide`:
  acceleration on the ground and less in the air, the level's gravity applied by the game, **coyote
  time** and a **jump buffer** (0.1 s each — the grace frames that make jumps feel fair), a variable
  jump height (releasing cuts upward speed), and down + jump setting `pass_one_way` for 0.2 s. This is
  the split the engine is built around: the world says where the player can go and whether it landed;
  how a jump feels is the game's.
- **What else moves is data**: the crates fall, stack, turn as they land and tip off an edge, and are
  pushed by walking or jumping into their side (dynamic bodies, carried to what draws them by the
  world's step), the saw turns, the coins spin and glow. **Coins** are sensors, collected on touch, and a glow placed under a coin goes
  with it. **The saw** is a kinematic sensor whose spin turns its box collider; touching it, or falling
  out of the level, respawns.
- **At rest with no input**, the player stands on the floor at exactly its authored height, the crates
  rest one slop deep, and the stacked crate holds two slops up.
- **A coin counter in the top-left corner** ("Coins 2/5"): the level's `coin_counter`, a text in
  `inter` with a shadow, anchored to the top-left (`screen_anchor`) 16 points in and an ascent down,
  22 points to the em — so it keeps to the corner whatever the camera does and however the window or
  the editor's viewport is sized, at the same size on a dense display. The game sets its string
  (`renderer.setString`) at load and on each coin.
- **The camera follows the player** — the game's, through the engine's `camera.Follow2D` on
  `&world.camera` — bounded by the level's extent (`world.bounds`) plus open sky above;
  `camera.PanZoom2D` zooms it, within a quarter and four times the starting zoom.
- **The game owns its `Renderer2D` and the world borrows it** — made in place in `init`, freed after
  the world in `deinit`; the world renders to the canvas's target, asked for each frame (the
  window's surface under the runtime, the editor's viewport while it plays), and the renderer sizes
  itself from that target.
- **The background is the level's three backdrops**, resolved when it loads (each tile its
  texture at the art's own scale and filter) and drawn every frame: a sky that barely moves and stops
  at the horizon, and two hill bands at a quarter and half the camera's speed. Running through the
  level, with the camera following, is the parallax check.
- **What it sounds like is the level's sources, two of them played by the game.** The `music` entity,
  on the screen layer so it is heard as it is wherever the camera goes, starts the loop as the level
  spawns (`autoplay`, `looping`). The player's own source is the jump and the coin counter's the chime,
  neither autoplaying: the game plays each through its entity's `instance.source`
  (`world.sources`' `play`) as the player jumps and as a coin is counted. The chime is the counter's,
  not the coin's, since taking a coin removes it and its voice with it.
  - **The listener is the camera, 12 units in front of the screen** (`ear_distance`), so a sound
    across the screen pans part of the way, as to someone sitting before it, rather than into one ear
    as it would heard from the level's own plane. The jump's `min_distance` of 16 is past that, so it
    is heard whole wherever the player is on screen.
- **F1 is the physics view, `World2D.drawDebug` through the renderer's `Lines`**: every collider
  outlined, those touching in red, and an arrow from the second body along each contact's normal — so
  a normal pointing the wrong way is visible, not just a contact's existence. It also casts a ray down
  from the player (`physics2d.Simulation.castRay`, the player's own body excluded by the filter) and
  draws it to the ground with the surface's normal, red at full length over a drop. Standing at the
  start, the ray meets the ground's top half a unit below the player's center, normal straight up.

## The courtyard

A small 3D scene to walk around: what the 3D renderer, 3D physics, `World3D` and the mesh pipeline are
exercised on, as the level is for 2D.

- **The walk is engine calls plus how a walk feels**: `src/game/Walk.zig` loads the scene into an
  `engine.World3D` drawn by a `Renderer3D` of its own and walks the tagged `player` in first person — the
  right mouse button held to look, W, A, S, D along the ground where it faces, Space to jump, falling by
  the scene's gravity, the camera at its eyes, Escape to quit. Its body is a kinematic capsule slid
  through the level (`World3D.moveAndSlide`), stepping up 35 cm and kept on what it walks down, and
  pushing a crate it walks into by handing it its speed, each step after the world's update so a frame
  between steps draws the walk and the camera from where they were; F1 draws the physics (`World3D.drawDebug`) —
  its own capsule round the eyes among it — and F2 colors what the level of detail drew, each triangle,
  then each cluster, then lit again (`Renderer3D.setColoring`). Speeds, the jump and the eye height are the game's, as a
  platformer's feel is. Its player is the courtyard's, by the uuid the build generates from it
  (`players`); a scene with none — the cove, or one the editor plays — is flown with
  `engine.camera.Fly3D`, at 12 m/s.
- **Its scene is a 3D scene file** (`assets/scenes/courtyard.json`, `"format":"egg9.scene3d"`): the
  pillars, crates and orbs — each orb a point light — a sun casting the one shadow, the starting
  camera, and an environment of an evening ambient, ACES and some bloom. The ground's body is the
  collision mesh; each pillar a static box the size of its mesh, set on its base, and each crate a
  dynamic one, which falls, tumbles and is pushed — one stands on its neighbor; four walls with a body
  and no mesh close the ground's edge; the player is a capsule 1.8 m tall, its feet at its
  entity's position. **The editor edits it** (`zig build editor -- ../egg9-examples`, the courtyard opened) in its 3D view
  (egg-9's `editor/CLAUDE.md`, the 3D view): flown through, picked, moved by the gizmo, meshes dragged in from
  the Assets panel, its colliders outlined, and played.
- **Its `ambience` is placed in the north-east corner** (8, 1, 8): a source playing the `ambience` loop
  from the start, at its whole volume within 5 m and falling off as the inverse of its distance past
  that, so walking about the courtyard changes how loud it is and which ear it is in. The walk sets
  the listener at its camera each step — the walker's eyes, or the flown camera.

## The cove

A coast to fly over, made of scans: what levels of detail and clusters are seen on, at the size and
detail a real scene has, as the courtyard is for the 3D renderer's features. **Drawn, not collided**:
it has no bodies and no player, so the walk flies it from the starting camera — physics is the
courtyard's to show, and a scan's millions of triangles as a level's collision mesh are not what this
scene is for.

- **Five scans from Poly Haven, CC0** (`assets/models/`, by Rob Tuytel and Rico Cilliers), each as
  Poly Haven ships it — a `.gltf`, its `.bin` and its `textures/` beside it, its color, normal and
  ARM (occlusion, roughness, metalness) images JPEGs — so a newer download drops in under the same
  names. Each is a mesh:
  - `coast_line_01` and `coast_line_02`, ground — a stony beach 54 × 43 m and a strip 46 × 23 m;
  - `coast_rocks_01` and `coast_rocks_02`, rock shelves 60 and 50 m across;
  - `coastal_cliff_04`, a cliff 87 m long and 10 m high, 1.5 million triangles.
  Together about 4.8 million triangles, each mesh cut into clusters at bake and drawn by them.
- **The ground is 4K, the rocks and the cliff 2K.** One texture covers a whole scan, so at 2K the
  beach is 2.5 cm a texel, several pixels each at eye height, and soft — the texture's, not the level
  of detail's, which draws the full surface there. The coast lines are what the view looks down on, so
  theirs are 4K (`_4k` in their names, 1.3 cm a texel); the rest are seen from farther and stay 2K.
  Each 4K page is about 90 MB on the GPU with its mips, against 22 at 2K, since the engine keeps
  textures uncompressed — about 730 MB for the cove's fifteen.
- **Underfoot the ground is a detail map** (`Mesh.detail_map` on both coast lines): even at 4K a
  texel is 1.3 cm, four pixels or more at eye height, and Poly Haven goes to 8K at most. The detail is
  `rocky_trail` and `rocky_trail_normals` (`assets/textures/rocky_trail/`, Poly Haven's Rocky Trail,
  CC0, 2K, as Poly Haven ships it), repeating every 2 m, its real size. The engine adds only what is
  finer than the scan's texels, and nothing once a pixel spans more than one — so what is chosen is
  what a texture looks like below a centimeter, laid over the scan's own stones: **grit and chips,
  gray-brown, with no dark gaps between larger pieces**, which would draw a crackle of outlines over
  stones the scan has elsewhere. Chosen over Poly Haven's gravels and pebbles by that band — its
  contrast, its dark tail and its color against the scan's finest octave — and by the cove seen with
  each. Pebble textures draw their pebbles' outlines across the scan's; Coast Sand 03's coral
  fragments, a crackle; Gray Rocks, a network of dried-mud cracks and moss. On coast line 02's seaweed
  no stone matches, and Rocky Trail is the quietest there.
- **Placed to touch, edges under each other**: a scan's edges dip a meter or two, so each piece
  overlaps its neighbor by more than that, the neighbor's surface over its edge. The cliff stands
  behind the beach with its face toward it, the strip to the west, a shelf to the east and one to the
  south. **`sea`** (`assets/meshes/sea.gltf`, two triangles, made here) is a plane 6 km across at
  −0.7 m, under every scan's outer edge, so the coast ends in water rather than the clear color;
  dark, smooth and not a light's caster. The camera's far plane, 2.5 km, reaches past where it ends.
- **Its scene is `assets/scenes/cove.json`**: the scans, the sea, the courtyard's sun casting a shadow
  60 m out, a daylight ambient and sky, and the starting camera at a walker's eye height on the beach,
  facing the cliff. **It loads in seconds when built optimized and in about forty in
  a debug build**, which decodes fifteen JPEGs and makes their mips on the CPU unoptimized.

## The detail test

A known answer for the engine's detail maps (`Mesh.detail_map`), so what a detail map looks like is
judged against what it should look like rather than by eye alone. **Its scene is
`assets/scenes/detail.json`**, flown as the cove is: two planes 8 m square, 9 m apart — three repeats
of their texture, so the same patch of sand lies at the same place on each — under the cove's sun,
ambient and sky, the starting camera at eye height between them.

- **On the left, `sand_plane_low`**: Coast Sand 03 shrunk to 256 px over its 3 m, 1.2 cm a texel, about
  a scan's, with the sand at 2K as its detail map at its real size. **On the right, `sand_plane`**:
  the sand at 2K as its own texture, no detail map — the answer. The engine's detail map is built so
  a mesh whose texture is its detail's own mip level draws as the whole texture would, so the two
  should be the same at every distance; a difference is the detail map's.
- **The shrunk texture is a mip level**: `coast_sand_03_diff_256.png` and `_nor_gl_256.png` are the 2K
  images box-averaged eight to one, the color in linear light, as the engine averages a mip level. An
  image shrunk by a tool that averages in sRGB is darker than the detail's own level, by about 4% in
  linear light here, and the left plane with it.
- **The planes are made here**, a glTF of one quad each sharing `sand_plane.bin`, their texture
  coordinates glTF's x and z over 3 — where the detail map lays the sand along a mesh's y — so the
  shrunk texture and the detail line up. They sit beside the sand in `assets/models/coast_sand_03/`,
  its 2K images the test's detail textures.
