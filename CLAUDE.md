# سوگند شن / Oath of Sand

A gladiator-school manager in Persian. Godot 4.8, typed GDScript, portrait 720 wide, right to left.

## Where things are
- `src/core`: the rules. Knows nothing about the screen. The whole save is `Game.s`, a Dictionary; chance only comes from `Game.rng`.
  - `game.gd` keeps the state and what everybody needs: money, people, line-up, calendar, table.
  - One file, one job: `night` (end of a day), `field` (official fight), `season`, `cup`, `roster` (joining and leaving), `kit` (gear), `drill` (training),
    `works` (buildings), `bonds`, `event` (letters), `doctor`, `trade` (people market), `exchange`, `store`, `bots` (other schools), `clock` (real days).
  - `battle.gd` is the fight itself: ticks, same seed = same fight.
- `src/arena`: shows a fight in 3D. `src/ui`: pages (`*_page`), views, the shell `main.gd`, building blocks `ui.gd`, `card.gd`, `fx.gd`.
  - `device.gd` is what the phone does for the game (reminder, sending a file, backup); its Java side and the payment are in `tools/android`.
  - `day_flow.gd` is what happens by itself (hour of the fight, night, news); `fight_flow.gd` goes from the gate to the result.
- `data`: names, letters, abilities, leagues. `tools`: checks that play the game. `docs/ECONOMY.md`, `docs/PLAN.md`.

## How code is written here
- Rules are static functions with the game first: `Kit.equip(g, x, id)`. `g` is the game, `x` a gladiator, `m` the shell (`Main`), `b` a battle.
- An action answers `""` when it worked and a Persian sentence when it did not; `Main.did()` shows it.
- Everything is typed. A leading `_` means: only used in this file. A comment says why, not what.
- No nested `a if b else c if d else e`; write `if`/`elif` or a table. No file above about 400 lines unless it is one thing (`battle`, `arena`).
- Never name a function `log`, `free` or `sign`. A new key in the save needs a default for old saves.
- Texts for the player are simple Persian. Inside right-to-left parents `position` is mirrored unless `layout_direction` is LTR.
- In lists nothing may swallow the finger; `UI.loosen` sees to it.

## Before a change is finished
1. `tools/fingerprint.sh` before and after: rewriting must not change its line; a change of rules must.
2. All tests in `test/` (gdUnit4), `tools/clock_check.tscn`, `tools/resume_check.tscn`, `tools/home_check.tscn -- 720x1280 20`.
3. `tools/speed.tscn` before and after when something may have become slower (compare on the same machine).
4. `tools/long_play.tscn -- <seed> <seasons>` plays for months: nothing may pile up, the save may not keep growing.
5. `tools/touch_player.tscn` plays with real touches. On GitHub: change `.github/touch.txt` (60 phones) or `.github/phone.txt` (installed on Android).

For cleaning up, use the agent in `.claude/agents/code-simplifier.md` (Anthropic, Apache 2.0).
