# Component Blueprints

## PaintableSurface.tscn (Area3D)
- **Logic:** When hit by `PaintProjectile`, set `current_color` to `projectile.color`.
- **Visuals:** Update `MeshInstance3D` material color to match.
- **Signal:** Emit `color_updated` to the `PuzzleManager`.

## EnemyBase.gd
- **Logic:** In `_process`, if `Player.current_paint` is the color the enemy is weak to, change state to `EnemyState.FLEE`.
- **Navigation:** Use `NavigationAgent3D` for movement on the flat plane.

## PlayerController.gd
- **Weapon:** `RayCast3D` for hitscan paint OR `Marker3D` for projectile instantiation.
- **Inventory:** `Input` action "NextColor" cycles through the Enum.