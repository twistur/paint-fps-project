# Paint FPS Development History

This document records the implementation process, key decisions, major updates, and bugs fixed while building the prototype.

## Versioned Change Log

### 2026-04-20 — v0.1.0-initial-prototype

- Bootstrapped Godot project, player controller, paint gun, HUD, and one-room test map.
- Added publishing scaffolding/docs (`export_presets.cfg`, itch/Steam documentation).
- Implemented paint decals and color selection.
- Added projectile-based paint payload and enemy damage hooks.
- Introduced `Global.PaintColor` and `Global.EnemyState`.

### 2026-04-20 — v0.1.1-combat-rps-and-enemies

- Added `Enemy.gd` HP and RPS-based damage multiplier logic.
- Added colorized enemy visuals and enemy prefab instances for in-level testing.
- Implemented enemy state machine behavior with `IDLE`, `CHASE`, and `FLEE`.
- Added debug enemy pause toggle (`P`) via `GameInput`.
- Updated RPS cycle to requested Pokemon-style order:
  - Yellow > Blue
  - Blue > Red
  - Red > Yellow

### 2026-04-20 — v0.1.2-puzzle-and-door-flow

- Added `PaintableSurface` scene/script with `target_color`, `current_color`, and puzzle signal flow.
- Built Castle Shield mural puzzle and linked completion to stairs door opening.
- Added door open audio chord (C + G + high C).
- Added Level 1 -> Level 2 transition trigger behind opened stairs.
- Fixed puzzle reliability and node resolution edge cases.

### 2026-04-20 — v0.1.3-level-architecture-scaffold

- Added `level_2.tscn` and `level_3.tscn` blockout scenes from architecture spec.
- Added `level2_controller.gd`:
  - compass puzzle completion -> miniboss spawn
  - miniboss defeat -> L3 key reveal
  - key pickup -> level transition
- Added `level3_controller.gd`:
  - boss color shift every 8 seconds
  - game clear label on boss defeat
- Updated README with current prototype flow and testing instructions.

## Entry Template (use for all future updates)

Copy this template for each new change batch:

```md
### YYYY-MM-DD — vX.Y.Z-short-label

- Scope:
- Files changed:
- Features added/changed:
- Bugs fixed:
- Notes/risks:
```

## Documentation Update Policy

For each code update, also update docs in the same pass:

1. Add a new entry under **Versioned Change Log** in this file.
2. Update `README.md` if controls, level flow, setup, or player-facing behavior changed.
3. Update specialized docs as needed:
   - `docs/technical_manifest.md` for rules/enums
   - `docs/level_architecture.md` for progression/layout changes
   - `docs/component_blueprints.md` for component contracts
4. If no doc changes are needed for a code change, note that explicitly in the changelog entry.

## Project Goal

Build a minimal Doom/Quake-style FPS prototype where paint guns color walls and interact with color-based enemy/puzzle mechanics, then prepare a path toward itch.io and Steam publishing.

## Foundation Setup

### Initial project bootstrap

- Created Godot project structure (`project.godot`) and set main scene.
- Added base scripts:
  - `scripts/player.gd`
  - `scripts/paint_gun.gd`
  - `scripts/hud.gd`
  - `scripts/game_input.gd`
- Built initial single-room map in `scenes/main.tscn` with paintable walls.
- Added export scaffolding (`export_presets.cfg`) and publishing docs:
  - `docs/STEAM_DEPLOY.md`
  - `README.md`

### Input and controls

- Centralized `InputMap` registration in `game_input.gd`.
- Core controls added:
  - WASD move, jump, mouse look
  - fire paint, color select, reset paint, pause
- Later debug control added:
  - `P` toggles enemy freeze for testing.

## Core Gameplay Implementation

### Player and shooting

- Implemented FPS controller with pause overlay and mouse capture/release.
- Added paint gun system:
  - color selection
  - projectile firing
  - wall decal splats for immediate paint feedback
  - shot-note audio mapped to colors

### Color and combat systems

- Added global enums in `scripts/global.gd`:
  - `PaintColor`
  - `EnemyState`
- Implemented:
  - `scripts/paint_projectile.gd` for projectile payload + collision damage
  - `scripts/enemy.gd` for HP, damage handling, state machine behavior

### RPS tuning changes

- Original matrix was updated to requested cycle:
  - Yellow > Blue
  - Blue > Red
  - Red > Yellow
- Enemy FLEE logic now uses player’s active paint color against enemy color.

## Puzzle and Progression Work

### Paintable puzzle surfaces

- Added `scripts/paintable_surface.gd` and `scenes/paintable_surface.tscn`.
- Implemented:
  - `target_color`
  - `current_color`
  - `is_target_matched()`
  - `color_updated` signal
  - group membership: `"puzzle_pieces"`

### Level 1: Castle Shield mural

- Created 3-segment wall mural puzzle in `main.tscn`.
- Added puzzle controller:
  - `scripts/castle_shield_puzzle.gd`
- Added stairs/door controller:
  - `scripts/stairs_to_l2.gd`
- Linked puzzle completion to door open behavior and scene transition trigger.

### Level 2 + Level 3 scaffolds

- Built architecture-driven level placeholders:
  - `scenes/level_2.tscn`
  - `scenes/level_3.tscn`
- Added progression controllers:
  - `scripts/level2_controller.gd`
  - `scripts/level3_controller.gd`
- Implemented architecture hooks:
  - Level 2 Compass Rose puzzle -> miniboss spawn
  - miniboss defeat -> L3 key reveal
  - key pickup -> transition to Level 3
  - Level 3 boss timed color shift (8s) -> Game Clear on defeat

## Audio Features Added

- Procedural shot tones in `paint_gun.gd`:
  - red = C4
  - yellow = G4
  - blue = C5
- Door open chord in `stairs_to_l2.gd`:
  - C4 + G4 + C5

## Major Issues Encountered and Fixes

### Typed GDScript parser warnings/errors

- **Issue:** Variant type inference warnings treated as errors.
- **Fix:** Added explicit static typing across gameplay scripts (`float`, `Vector2`, `Vector3`, `Dictionary`, etc.).

### Type mismatch in player lookup

- **Issue:** Script type inference conflict in `paint_gun.gd` while traversing parent nodes.
- **Fix:** Explicitly typed traversal variable as `Node`.

### Missing projectile visuals / no perceived shots

- **Issue:** Projectiles fired but were invisible.
- **Fix:** Added procedural sphere mesh visual to `paint_projectile.gd`.

### Immediate self-collision / shooter collision handling

- **Issue:** Projectile collision behavior was unstable and used unsupported API.
- **Fix:** Removed invalid `add_collision_exception_with` on `Area3D` and added shooter filtering logic in projectile hit handler.

### Physics flush error on door open

- **Issue:** `Can't change this state while flushing queries` when disabling collision in callback path.
- **Fix:** Switched to deferred collision disable (`set_deferred("disabled", true)`).

### Door chord not always audible

- **Issue:** Generator playback could be null when pushing frames immediately.
- **Fix:** Deferred sample push one frame after `play()` to ensure playback exists.

### Puzzle completion reliability

- **Issue:** Mural completion sometimes did not trigger.
- **Fix:** Added robust node resolution and fallback polling checks in puzzle controller.

### Scene layout occlusion

- **Issue:** Mural segments were partially blocked by nearby geometry.
- **Fix:** Repositioned mural and moved stairs door to a clear visible location.

### Syntax/typo regressions

- **Issue:** stray typo and wrong identifier (`shapes` vs `shape`) caused parser failures.
- **Fix:** corrected script syntax and identifier references.

## Documentation and Process Updates

- README expanded with:
  - current version notes
  - level-by-level test flow
  - controls and debug behavior
- Publishing path documented for:
  - itch.io + Butler
  - Steam/SteamPipe setup

## Current Status

Prototype currently supports:

- FPS movement + paint firing
- color-based enemy damage and flee behavior
- puzzle painting surfaces with target matching
- Level 1 -> Level 2 -> Level 3 scene progression
- placeholder puzzle/combat loops aligned to architecture doc
- audio feedback for shots and door unlock

## Planned Next Steps

- Replace placeholder geometry with real level art and puzzle assets.
- Add dedicated UI feedback for puzzle progress and enemy state.
- Add level select/debug menu for faster iteration.
- Add save/checkpoint support between levels.
- Begin packaging and release pipeline dry runs for itch and Steam builds.
