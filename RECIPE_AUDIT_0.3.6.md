# Kanicraft 0.3.6 recipe audit

The 0.3.5 metal compression and unpacking recipes remain available in the expansion crafting selector:

| Input | Output | Reverse recipe |
|---|---|---|
| 9 iron ingots | 1 iron block | 1 iron block → 9 iron ingots |
| 9 gold ingots | 1 gold block | 1 gold block → 9 gold ingots |
| 9 copper ingots | 1 copper block | 1 copper block → 9 copper ingots |
| 9 diamonds | 1 diamond block | 1 diamond block → 9 diamonds |
| 9 emeralds | 1 emerald block | 1 emerald block → 9 emeralds |
| 9 lapis lazuli | 1 lapis block | 1 lapis block → 9 lapis lazuli |
| 9 redstone | 1 redstone block | 1 redstone block → 9 redstone |

New in 0.3.6:
- 1 Blaze Rod → 2 Blaze Powder.
- Blazes may drop Blaze Rods and Blaze Powder.
- Nether fortress chests contain a starter quantity of Blaze Rods and Blaze Powder.

The recipe selector is populated from `assets/recipes/beta-core.json` together with the expansion recipes. This is a data/static audit; it does not claim that every recipe has been tested in a live browser session.

## 2026-12-18 follow-up audit
Verified in `expansion.js` that recipes are present for wooden, oak, jungle and Kuzu doors; iron doors; generic and wood-species fences; fence gates; beds; trapdoors; sticks; torches; chests; furnaces; rails; boats; minecarts; metal block packing/unpacking; and anvil/beacon. The Wither ritual requires exactly four soul-sand blocks and three wither-skeleton skull blocks. Wither-skeleton skull drop base chance is 2.5%.
