# What money does (0.10.0)

Measured with `tools/crowd_sim.gd` on GitHub: 861 schools, up to ten seasons each, the same careful player who gets N diamonds every season.
League after 4, 6, 8 and 10 seasons (10 = lowest, 1 = Rome):

| player | s4 | s6 | s8 | s10 |
|---|---|---|---|---|
| free | 7.4 | 6.3 | 5.2 | 4.3 |
| 150 a season, spent directly | 6.9 | 5.4 | 4.1 | 3.0 |
| 150 a season, all changed into coins | 6.9 | 5.3 | 3.8 | 2.5 |
| 350 a season, spent directly | 6.3 | 4.5 | 2.8 | 1.7 |
| 350 a season, all changed into coins | 6.5 | 4.7 | 3.0 | 1.6 |

* First try (24 coins for a diamond): diamonds were useless when spent directly (5.5 after ten seasons, free 5.2) and coins won the game (1.1). Strength comes from coins, so diamonds now buy things and men too, and packs are smaller.
* A thing bought directly gives 13 coins of worth for a diamond, a man 9.5, the changer 8. The test `test_the_changer_always_lives_from_it` holds this.
* The simulated player also spends diamonds on healing and vows, which bring comfort and luck rather than wins; that is why changing small amounts still wins slightly more in the long run.
