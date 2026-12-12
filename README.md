# Ricochet

A one-shot bouncing puzzle game for **Gamecraft! 2026** (theme: **"Bang!"**), made in Godot 4.8 (GDScript, standard edition).

Aim with the mouse, click to fire **one** shot. It ricochets off walls with a limited number of bounces. Hit every target with that single shot to clear the level.

## Controls

| Input | Action |
|---|---|
| Mouse | Aim (the dotted line previews the first two bounces) |
| Left click | Fire ("Bang!") |
| R | Retry the level |
| Esc | Back to the title screen |

## Mechanics

1. **Wall**: plain bounce.
2. **Cracked wall**: the shot bounces off it once, and it shatters.
3. **Moving target**: slides back and forth, so time your shot.
4. **Bumper**: bounces the shot and speeds it up (x1.5, capped).
5. **Portal pair**: entering one sends the shot out of the other, keeping direction and speed.

## Project layout

- `scripts/`: all game code (`game.gd` is the `Game` autoload: level flow and synthesized sounds).
- `scenes/`: reusable mechanic scenes (wall, breakable wall, target, moving target, bumper, portal) plus title and end screens.
- `levels/level_01.tscn` ... `level_15.tscn`: one scene per level (15 levels).
- `tools/`: dev-only solver that simulates thousands of shots headless to check each level is beatable (excluded from export).

Everything (code, pixel font, art, sounds) was made from scratch during the jam. There are no external assets.

## Run / test

Open the folder in Godot 4.8 and press F5. To play a single level, open it in `levels/` and press F6.

Check that levels can be beaten (headless):

```
Godot_v4.8-stable_win64_console.exe --headless --path . --fixed-fps 60 res://tools/solver.tscn -- 1 2 3
```

## Web export (itch.io)

```
Godot_v4.8-stable_win64_console.exe --headless --path . --export-release "Web" build/web/index.html
```

Then zip the *contents* of `build/web/` into `build/ricochet-web.zip` and upload it to itch.io as "This file will be played in the browser" (viewport 1280x720).
