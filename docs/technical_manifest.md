# Chroma-Castle Technical Manifest

## 1. Elemental Paint Matrix (RPS)
| Attacker Color | Target Color | Damage Multiplier |
| :--- | :--- | :--- |
| **RED** | BLUE | 2.0x (Strong) |
| **RED** | YELLOW | 0.5x (Weak) |
| **BLUE** | YELLOW | 2.0x (Strong) |
| **BLUE** | RED | 0.5x (Weak) |
| **YELLOW** | RED | 2.0x (Strong) |
| **YELLOW** | BLUE | 0.5x (Weak) |

## 2. Core Enums (Global.gd)
- `enum PaintColor { NONE, RED, YELLOW, BLUE }`
- `enum EnemyState { IDLE, CHASE, FLEE, ATTACK }`

## 3. Node & Group Naming Conventions
- **Enemies:** Must be in Group "enemies". Must have a `take_damage(amount, color)` function.
- **Puzzle Pieces:** Must be in Group "puzzle_pieces". Must have a `target_color` variable.
- **Projectiles:** Use a `Color` property to determine the `PaintColor` payload.