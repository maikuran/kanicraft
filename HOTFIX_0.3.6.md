# Kanicraft 0.3.6 hotfix

The release number and all project/archive names remain `0.3.6`.

## Fixed
- `village-life.js`: capture `api.playSfx` locally with a safe fallback to prevent `ReferenceError: playSfx is not defined` in the wildlife tick.
- `creative-inventory.js`: classify every `*_spawn_egg` as Other before matching material keywords. This prevents `blaze_spawn_egg` and other eggs from entering Materials.
- Added diamond, emerald and lapis lazuli resource entries. Fixed coal item icon mapping to `item_coal_item.png`, lapis to `item_lapis.png`, and iron/gold ingot icons to their ingot textures.
- Separate block entries from resource item entries when granting catalogue selections, avoiding the coal item / coal ore ID collision.
- Improved sunlight response on metal/mineral blocks and reflective item icons. Water now uses a clearcoat physical material for visible sun glints while retaining transparency and animated waves.

## Checks
- `bash scripts/qa-0.3.6.sh`
- `bash scripts/validate.sh`
- JavaScript syntax check for all root and script `.js` files and the inline module in `index.html`.
- All 357 texture PNGs remain 16×16; texture manifest and atlas checks pass.

Interactive browser rendering is not certified by these static checks.

## 2026-12-18 visual / renderer hotfix
- Rebuilt individual 16x16 transparent item sprites for sugar cane, diamond, emerald, iron/gold/copper ingots, Blaze rod/powder and coal.
- Added separate oak, jungle and Kuzu log end-grain textures and assigned face-specific materials so top and bark faces are not the same image.
- Replaced crossed-quad rendering for doors, beds, trapdoors and fence gates with dedicated meshes; upper door / second bed blocks are data-only.
- Made chunk rebuilds transactional: the previous visible chunk stays rendered until the replacement mesh is complete, then swaps atomically.
- Tightened the white crossed-mesh renderer purge to check perpendicular centered quads, rather than deleting every untextured two-quad mesh.
- Moved held-item groups outward and adjusted third-person hand attachment; fixed the early hotbar callback that could access expansion state before initialization.
- Disabled the in-game pause overlay; Escape only releases the pointer, and survival has no time-setting menu.
- Wither ritual uses four soul-sand blocks and three wither-skeleton skulls; wither-skeleton skull drop chance set to the vanilla base 2.5%.


## Pause control hotfix (2026-12-18)
- Fixed pause overlay CSS that forced `display:none!important`, preventing the pause panel from appearing.
- Wired the mobile pause button and Escape key to a shared pause/resume state. The game simulation stops while paused; Resume closes the panel and restores pointer lock on desktop.
- Disabled time-speed and manual clock controls in Survival; Creative retains those controls.
- Re-ran JavaScript syntax checks, v0.3.6 focused QA, and texture/atlas validation.
