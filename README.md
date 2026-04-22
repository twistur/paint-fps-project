# Paint FPS

## Current Version Notes (Prototype v0.1)

This README captures the current playable workflow for the blockout/prototype version (before final character models and puzzle art pass).

- Core gameplay is color-based FPS shooting with paint projectiles and paintable puzzle surfaces.
- Enemy behavior includes `CHASE` and `FLEE` states based on the current paint RPS matchup.
- Debug control: press `P` to pause/resume enemy movement during tests.
- Debug control: press `H` to toggle enemy health bars.
- Audio feedback:
  - shot notes map to paint colors (C, G, high C)
  - door opening plays a triad chord (C + G + high C)
  - enemy hit responses vary by damage strength (weak/normal/strong staccato tiers)
- Level 2 miniboss now fires slow dodgeable paint projectiles.
- Level 3 crown sequence `R Y B R Y B` triggers a 4-chord progression (C, F, G, C).
- Puzzle panes now show small target-color hint markers to make debug playthroughs easier.
- Historical build record and versioned updates:
  - see [`docs/development_history.md`](docs/development_history.md)

## Documentation workflow for this project

- Every gameplay/system update should include a doc update in the same change.
- Primary log file: [`docs/development_history.md`](docs/development_history.md).
- If behavior/controls/flow change, also update this `README.md`.

Minimal **Godot 4** first-person prototype: one room, **WASD** movement, mouse look, **left click** to splat **decals** on walls (physics layer **paintable**), number keys **1–4** for colors, **R** to clear paint, **Esc** to pause and free the mouse.

## Requirements

- **Godot 4.3+** (matches `config/features` in `project.godot`).
- From the editor: **Editor → Manage Export Templates** and install templates matching your editor version.

## Run from the editor

1. Open the folder `paint-fps` as a project in Godot.
2. Press **F5** (main scene is `res://scenes/main.tscn`).
3. Solve the Level 1 mural to open stairs; walk into the opened stairs trigger to load Level 2.

## Recommended test flow for this version

1. **Level 1 (Ground Floor)**  
   Paint the Castle Shield mural segments to match target colors and confirm `Stairs_to_L2` opens with chord feedback.
2. **Level 2 (Grand Gallery)**  
   Paint the Compass Rose puzzle, verify miniboss spawn, defeat miniboss, then pick up `L3_Key` to transition.
3. **Level 3 (Throne Room)**  
   Verify boss color-shift behavior (every 8 seconds) and confirm boss defeat triggers `Game Clear`.

## Level scaffolds (from architecture doc)

- `res://scenes/main.tscn` = **Level 1: Ground Floor**
  - 3 enemies
  - Castle Shield wall mural (R/Y/B)
  - unlocks `Stairs_to_L2`
- `res://scenes/level_2.tscn` = **Level 2: Grand Gallery**
  - 5 enemies
  - 4-piece Compass Rose floor puzzle - R, Y, B, R (N/E/S/W)
  - on puzzle complete: spawns miniboss; on miniboss defeat: drops L3 key
  - pick up key to transition to Level 3
- `res://scenes/level_3.tscn` = **Level 3: Throne Room**
  - open hall + 6-piece Crown puzzle scaffold
  - boss color shifts every 8s
  - boss defeat shows Game Clear label
  - 6-piece wall puzzle - R, Y, B, R, Y, B

## Project layout

| Path | Role |
|------|------|
| [`project.godot`](project.godot) | Project settings, version string, physics layer names |
| [`scripts/game_input.gd`](scripts/game_input.gd) | Autoload: registers `InputMap` actions |
| [`scripts/player.gd`](scripts/player.gd) | `CharacterBody3D` FPS controller + pause |
| [`scripts/paint_gun.gd`](scripts/paint_gun.gd) | Raycast + `Decal` paint (capped at 500) |
| [`scripts/hud.gd`](scripts/hud.gd) | Swatch + on-screen help |
| [`scenes/main.tscn`](scenes/main.tscn) | Room, `World/Decals` parent, UI |
| [`scenes/player.tscn`](scenes/player.tscn) | Player prefab |
| [`export_presets.cfg`](export_presets.cfg) | Starter **Linux** and **Windows Desktop** presets (edit `export_path` as needed) |

Physics layers: **1 = geometry** (floor/ceiling), **2 = paintable** (walls). The paint ray uses **mask 2** only.

## Exporting release builds

1. **Project → Export**, pick **Linux** or **Windows Desktop**.
2. Set **export path** (or edit [`export_presets.cfg`](export_presets.cfg)).
3. Export **Release** for publishing.

### CLI export (optional)

If your `godot` binary matches the project version and templates are installed:

```bash
cd paint-fps
godot --headless --export-release "Linux" "build/linux/PaintFPS.x86_64"
godot --headless --export-release "Windows Desktop" "build/windows/PaintFPS.exe"
```

Adjust preset **names** if you rename them in the export dialog.

### Zip layout for testers

- **Linux:** ship the executable (and `.pck` if not embedded) plus a short `run.sh` that `cd`s to the script directory if needed.
- **Windows:** same idea with `.exe` + `.pck` when applicable.

## itch.io + Butler

1. Create a game page on [itch.io](https://itch.io/).
2. Install [Butler](https://itch.io/docs/butler/).
3. Log in: `butler login`
4. Push a channel (example app slug `yourname/paint-fps`):

```bash
cd paint-fps
butler push build/linux yourname/paint-fps:linux --userversion 0.1.0
butler push build/windows yourname/paint-fps:windows --userversion 0.1.0
```

Use separate channels per OS; itch’s app manifest can list multiple uploads. For a tiny prototype, marking the page as **prototype** and **free** is enough.

## Steam

See [`docs/STEAM_DEPLOY.md`](docs/STEAM_DEPLOY.md) for Steamworks, depots, `steamcmd`, Deck notes, and optional **GodotSteam**.

## Version

`application/config/version` in [`project.godot`](project.godot) should be bumped when you cut builds; the HUD reads it for the help line.
