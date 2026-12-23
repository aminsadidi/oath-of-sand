# Oath of Sand · سوگند شن

A gladiator-school management game set in ancient Rome, for phones (portrait, Persian, right to left).
Buy and train fighters, dress them, give orders before the fight, then watch it live in 3D. One official fight a day: league or cup.

بازی مدیریت مدرسه‌ی گلادیاتوری. برنامه و کارهای مانده: [docs/PLAN.md](docs/PLAN.md)

## Run

Godot 4.8, no other dependency:

```bash
godot --path .
```

## Layout

| Folder | What |
|---|---|
| `src/core` | The rules: no nodes, no pictures, same seed = same result (`game`, `battle`, `glad`, `items`, `cup`, `bout`, `fate`) |
| `src/arena` | The 3D arena and its actors; plays the event list of a `Battle` |
| `src/ui` | Screens. `ui.gd`, `plate.gd` and `fx.gd` are the building kit |
| `data` | Numbers, names, traits, stories |
| `tools/factory` | Blender and Python scripts that make fighters, beasts, icons, sounds and import pictures |
| `tools` | Simulations, screen tours and a monkey that presses everything |
| `test` | gdUnit4 tests |

## Check

```bash
godot --headless --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://test --ignoreHeadlessMode
```

```bash
godot --headless --path . -s tools/season_sim.gd -- 3 4 10
```

The Android package is built by the `game.yml` workflow, only when started by hand.

Third-party work and licences: [docs/THIRD_PARTY.md](docs/THIRD_PARTY.md)
