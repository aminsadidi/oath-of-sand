# Audit of the whole game (0.9.0)

Every rule file, every screen and the arena were read line by line, then hundreds of machine players played for years.
Each step: what was looked at, what was wrong, what was done. "ok" = read and tested, nothing found.

| # | Part | Files | Found | Done |
|---|------|-------|-------|------|
| 1 | Fight engine | `battle.gd`, `tactic.gd` | the sum of many small effects could bring a blow to nothing or make it absurd; one pair of tactics was worth much more than another (wall over counter 75 %, counter over rush 54 %) | effects kept between 0.35 and 1.8; every pair has its own edge, all between 57 and 73 % |
| 2 | Gladiators | `glad.gd`, `gift.gd` | the player chose the specialisation; price ignored it | abilities by luck, 2 to 7 places, flaws too; price from strength, talent, fame, abilities, character, age |
| 3 | School days | `game.gd` | an empty and poor school was stuck; a letter from an older version crashed the page; changing the nightly training during a camp broke the camp (seen only in the big run) | a volunteer comes; unknown letters are dropped; the camp keeps its own exercise |
| 4 | Money | `books.gd`, `shady.gd`, `patron.gd`, `trade.gd` | stolen goods could be sold at the full price | half price |
| 5 | Road of honour, shop | `road.gd`, `store.gd` | bought in the last days it was nearly worthless | in the last ten days the next month is included |
| 6 | Other schools | `bots.gd` | from season 3 on the rivals were always beaten 3 times out of 4: no slope | a slope of ten steps (`SLOPE`), one for each league |
| 7 | Cup and league | `cup.gd`, `game.gd` | rounds that were over were forgotten | kept, for the tree and the calendar |
| 8 | Fate, venues, form, edicts, grudges, renown | the files of the same names | ok | |
| 9 | Staff | `doctor.gd`, `school_page.gd` | a new doctor replaced a paid contract without a word | a question first |
| 10 | Start again | `school_page.gd`, `main.gd` | open sheets and inner tabs stayed | cleared; lives in the settings sheet now |
| 11 | Trainer's analysis | `coach_page.gd` | the page stood still while it was reckoned | reckoned in the background |
| 12 | Arena | `arena.gd`, `battle_screen.gd` | the close-up hid people behind the lower cards; the sword covered the rival's tactic before a fight | gentler camera; the two boards leave room |
| 13 | Saves | `app.gd` | ok: half a save falls back on the older one, a fight cannot be undone by closing the app | |

## The big run

`.github/workflows/crowd.yml`: twenty machines, six kinds of owners (clever, routine, lazy, reckless, payer, chaos), all rules checked every day.
First run, old rules: 828 schools, 15 869 seasons, 206 297 days, no broken rule, one script error (the camp, step 3).

What it said about the balance:

* A lazy owner stays in the lowest league for free, with money in the purse. Wanted.
* The one who pays is about one league ahead of the clever one in season 8 and level with him in Rome. Paying saves time, it does not win. Wanted.
* Wins stayed at 75 % from league 9 to league 2. Not wanted: see step 6.
* After that change (two more runs: 921 schools with 244 153 days, 847 schools with 216 723 days) the way up gets narrower step by step: a season ends with promotion in 77, 61, 51, 49, 55, 46, 39, 38, 32 % of the cases from league 10 to league 2. Wins fall from 88 % to 64 %.
* One man in 216 723 days could dodge more than 70 % of all blows. Above 45 only half counts now, 60 is the end.
* Saves stay under 500 KB and the memory at 53 MB, even after more than a hundred seasons.
* Diamonds piled up (900 after ten seasons). The vow to Fortuna gives them a use: one ability by luck, once a season for each man.

## Still open

* `Store.LIVE` is false: the payment of Myket must be connected before release.
* Speed and heat on real, weak phones.
