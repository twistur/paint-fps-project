# Level Architecture & Progression

## Level 1: Ground Floor
- **Layout:** Flat 3D GridMap (Wolf3D style).
- **Enemies:** Max 3 active "Grunts".
- **Puzzle:** Wall-mounted mural (3 segments: R, Y, B).
- **Unlock:** Completion of mural triggers `animation_player` to open "Stairs_to_L2".

## Level 2: The Grand Gallery
- **Layout:** Circular gallery with a central floor design.
- **Enemies:** 5 Grunts (Mixed Colors).
- **Puzzle:** Floor-based "Compass Rose" (4 segments).
- **Trigger:** Completing the floor puzzle calls `spawn_miniboss()`. 
- **Unlock:** Mini-boss drops `L3_Key` on `tree_exited()`.

## Level 3: Throne Room
- **Layout:** Wide open hall.
- **Puzzle:** Ceiling-mounted "Crown" (6 segments).
- **Boss Mechanic:** Timed Color Shift. Boss changes weakness every 8 seconds.
- **Victory:** Boss HP <= 0 triggers "Game Clear" UI.