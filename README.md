# Kanicraft 0.3.7

Browser voxel sandbox built with HTML/CSS/JavaScript and Three.js.

## Run locally

**Linux:** run `./start.sh` (or `npm start`).

**Windows:** double-click `start.bat` (Node.js 18 or newer is required).

Then open http://localhost:8080. Do not open `index.html` directly with `file://`. Three.js is currently loaded from a CDN, so the first launch requires an internet connection to one of the configured sources.

## World systems added in 0.2.2

- 20-minute day clock, sun path, moon and star field.
- Sunrise/sunset sky tint and directional sunlight.
- Clear, cloudy, rain, thunderstorm and snow weather with clouds and precipitation particles.
- Weather/time controls in the pause menu; T opens weather controls.
- Inventory view, hotbar view, stack counts, recipe list, craft-one and craft-all.
- Core recipes: planks, sticks, crafting table, torches, chest, furnace and basic tools.
- World clock, weather and extra inventory items included in local save data and KAR metadata.
- Host-authoritative time/weather relay through the LAN WebSocket host.

## 0.2.2 comprehensive gameplay and rendering repair

- Rebuilt all 19 mob skins as 64×64 pixel atlases with per-part UV tiles; all mob rigs now sample their own texture, including skeleton variants, Wither, Guardian, spider, bat, Nether mobs and farm animals.
- Replaced the old flat first-person tool sprite with separate 3D sword, pickaxe, axe, shovel, hoe and bow assemblies.
- Added textured armor overlays for helmet, chestplate, leggings and both boots; armor is attached to the matching player bones and now wears down when damage is taken.
- Added tool/weapon durability, break handling and a durability indicator in the inventory.
- Creative block catalog now draws a three-face isometric block preview using the actual top/side texture instead of showing the raw square texture as the icon.
- Replaced low-altitude spherical weather clouds with high-altitude voxel cloud clusters that remain visible in clear weather.
- Added obsidian portal frame ignition with flint and steel, portal block rendering and automatic dimension travel; a return portal is created in the Nether.
- Added the soul-sand T + three Wither Skeleton skull ritual and Wither spawning.
- Expanded the recipe data from 29 to 70 recipes, including tool and armor tiers, shears, bucket, compass and clock.
- KAR v2 now uses a KARZ header and GZIP-compressed UTF-8 JSON payload when Compression Streams are available; importer remains compatible with old plain JSON KAR v1 files.
- Added command-line reproducible texture generators: assets/generate_mob_skins.sh and assets/generate_armor_textures.sh.

### QA status

Node.js syntax checks passed for all JavaScript modules and the inline game module; recipe JSON parsed successfully; all 19 mob skins and five armor textures were generated and their dimensions checked. A headless Chromium run could not initialize WebGL in this environment, so actual GPU rendering, PC/mobile play, portal traversal in a live session and LAN multiplayer are **not certified here**.

## LAN host

Run `npm install` then `npm run lan` to start the optional LAN WebSocket host; clients connect to `ws://HOST_LAN_IP:3000`. The normal `npm start` command starts the game website on port 8080.

## Validation

JavaScript syntax checks are run with Node.js. Browser rendering, long-session stability, mobile touch behavior, and multi-device network behavior still require hands-on testing. This release does not claim complete parity with Minecraft Beta systems.

## 0.2.2 Beyond Update

- Grass block face groups corrected: top, dirt underside, and grassy side now map to the correct face indices.
- Desktop WASD and mobile virtual joystick now share one camera-relative movement vector.
- Mobile hotbar keeps all nine slots visible and touch-sized.
- Mining now has block hardness, pickaxe tiers, harvest requirements, and tool-speed multipliers.
- All 259 16×16 textures received a deterministic material-detail pass; grass top and side were repainted with distinct multi-tone palettes.
- Texture atlas rebuilt from the refreshed source textures.

## 0.2.2 Pretty Scary foundation
- Added the user-provided 64x64 red player skin as `assets/skins/player_red.png`, kept separate from block atlases.
- Added 1.4.2-inspired witch, bat, zombie villager, wither skeleton and Wither entity variants with distinct low-poly silhouettes and basic behaviors.
- Added a Pretty Scary test panel to spawn the new mobs.
- Added individually authored 16x16 pixel icons for the Nether Star, Wither Skeleton Skull, carrot on a stick, beacon, anvil, command block, flower pot and item frame.
- Added dedicated 16x16 mob palette textures and a Bash asset generator.

This is a playable feature increment, not a claim that every system in the 20-section roadmap is complete. Full anvil/beacon mechanics and exact vanilla per-entity skin layout parity remain unfinished.

## Kanicraft 0.2.2 — Full texture retouch pass

- Reworked all 267 block/item texture tiles at native 16×16 resolution.
- Applied material-specific pixel accents for grass, dirt, stone, wood, leaves, ore, sand, metal, crystal, cloth, and item sprites.
- Repainted the grass top and side as separate faces with an irregular turf/soil boundary.
- Preserved dedicated item alpha silhouettes and the 64×64 red player skin.
- Updated all five Pretty Scary mob texture tiles and rebuilt the 16-column texture atlas.
- Reproducible command-line workflow: `bash assets/retouch_all_textures_022.sh && bash assets/rebuild_atlas_021.sh`.

Texture checks: all block/item tiles are 16×16 and have at least 10 distinct colors. This is a static asset validation, not a claim that every tile has been individually approved in-game on PC and mobile.

## Kanicraft 0.2.2 — 17× Control & Item Art Update

This update keeps the package version at **0.2.2** and focuses on equivalent desktop/mobile controls and clearer item silhouettes.

### Desktop controls
- WASD movement, Space jump, Shift sprint, Ctrl descend in creative mode.
- Mouse look (Pointer Lock), left-button hold mining, right-button placement.
- 1–9 hotbar selection, mouse wheel selection, E inventory, Q drop selected stack item, Esc pause.
- Key bindings remain configurable in Settings.

### Mobile controls
- On-screen left movement stick and right-side look drag.
- On-screen jump, break, place, use, drop, inventory and pause controls.
- Hotbar remains visible at the bottom; inventory opens in a full-screen, safe-area-aware panel with a scrollable item grid and crafting actions.
- Inventory panel and touch targets are sized for narrow screens; touch input does not require a physical keyboard.

### Item art
- 114 dedicated `item_*.png` icons redrawn at 16×16.
- Tool silhouettes distinguish swords, pickaxes, axes, shovels and hoes; armor, materials, food and utility items use separate visual families.
- Item icon palette shading uses material-specific colors; atlas and original block tiles remain 16×16.
- Bash scripts: `assets/redraw_item_icons_022.sh`, `assets/redraw_tool_silhouettes_022.sh`, `assets/add_item_shading_022.sh`.

### Verification
- `node --check` passed for `index.html` inline module, `expansion.js`, `systems020.js` and `server.js`.
- `scripts/validate.sh` passed: 267 texture tiles at 16×16, at least 10 colors per tile, atlas 256×272, player skin 64×64.
- This is static validation. A physical phone/browser playtest and multi-device LAN test are not claimed as completed.

## 0.2.2 inventory/control maintenance

- Inventory main-grid rendering now lists only currently owned non-hotbar items; unowned catalogue entries remain empty slots.
- Inventory ingredient consumption is transactional: failed recipe checks cannot partially remove materials.
- Stack additions fill the primary 64-count stack and preserve overflow in the secondary item store instead of silently discarding it.
- Mobile inventory uses a safe-area-aware full-height panel with larger close/action targets and responsive 9-column slot grids.
- Mobile inventory entry remains available from the on-screen `鞄` control.

These changes do not claim completion of the full Beta-era feature specification. Browser/device and LAN multiplayer runtime tests remain required.

## 0.2.2 LAN validation hardening pass

- Added a per-connection message-rate ceiling (50 messages/second).
- Validated block coordinate ranges, build-height bounds, block ID syntax, and an 8-block player reach limit before accepting edits.
- Limited player movement deltas to a conservative speed envelope and clamped health/hunger values.
- Prevented clients other than the host connection from publishing mob state/removal or changing the shared dimension.
- Normalized hotbar and item-stack snapshots to nine slots and 64 items per stack.
- Added `scripts/qa.sh` for repeatable static checks of core controls, inventory layout, mining, save hooks, and LAN validation rules.

These checks harden the existing relay protocol; they do **not** turn it into a complete authoritative simulation. Block permissions, server-side collision/mining validation, combat requests, entity AI simulation, and full inventory transaction validation remain unfinished.

## 0.2.2 custom humanoid geometry and independent mob rigs

- Added `assets/models/humanoid_custom.geo.json`, transcribed from the supplied Bedrock geometry: root/waist/body/head, hat, jacket, sleeves, pants, arms, legs, cape and item locator bones.
- Added `mob-models.js`, which builds the player's cuboids from the geometry pivots and 64×64 skin UV layout at runtime. The third-person avatar now loads `assets/skins/player_red.png` through this rig and animates the arm/leg bones while moving.
- Replaced the one-size humanoid mob silhouette with individual rigs for zombie, zombie villager, drowned, skeleton, wither skeleton, creeper, enderman, witch, bat, guardian, spider and Wither. Each rig has its own body proportions and component layout, with per-type movement animation hooks.
- This pass implements model structure and basic procedural animation only. It does not claim completed combat AI, projectile physics, all mob sounds, or device/browser playtesting.

## Gameplay foundation update (0.2.2)

This update adds a first playable layer for transparent rendering, protected bedrock, flowing fluids, light sources, damage/armor calculations, melee attacks, selected tool speed modifiers, hoe tilling, creeper/TNT explosions, witch potion projectiles, skeleton arrows, and a creative item catalogue that grants 64-item stacks. The player and mob skin materials now accept alpha transparency; glass/ice/water use translucent materials and leaves use alpha cutout. Bedrock is enforced at Y=0 and is excluded from mining and explosion removal.

The implementation is deliberately not described as a complete Beta simulation. The current inventory still aggregates item counts rather than storing 36 independent per-slot stacks; drag-and-drop is not a complete slot-transfer system. Full recipe coverage, persistent furnace and large-chest inventories, all mob-specific goals/animations/sounds, fluid source/flow-level parity, redstone, complete authoritative multiplayer state, and PC/mobile device comparison remain unfinished. Browser rendering was not verified in this environment; the previous headless Chromium attempt failed during graphics initialization.

## 0.2.2 biome, animation, mining and loot pass

- Added deterministic `meadow`, `plains`, `forest`, `desert`, `ice`, `badlands`, `sea`, `river`, and `shore` biome sampling and terrain surface selection.
- Added crossed alpha-cutout meshes for grass, fern, dandelion and rose. These plants no longer use full-cube player collision.
- Corrected block mesh coordinates to occupy `[x,x+1] × [y,y+1] × [z,z+1]`, matching collision cells and the selection outline; target face normals are transformed to world space before selecting the block cell.
- Added third-person run gait and slash motion, plus a first-person held block/item sprite. Inventory selection and creative catalogue selection update the held model.
- Added a persistent mining toggle with visible progress percentage. The mobile mining control toggles the same ON/OFF state.
- Added the visible creative catalogue button in the HUD. Creative worlds start with an empty inventory; catalogue selections grant stacks of 64.
- Added 6 pixel-art item textures (four hoes, rotten flesh and glowstone dust) and aliases for armor, TNT, redstone and wither skull icons. Missing icon loads now fall back to a visible glyph/color rather than a broken image.
- Added JSON recipe definitions in `assets/recipes/beta-core.json` and wired them into the primary 27+9 inventory crafting selector.
- Added block and entity loot tables in `assets/loot_tables/blocks.json` and `assets/loot_tables/entities.json` and connected them to mining and mob deaths.
- Replaced linear armor mitigation with the original Kanicraft diminishing-return curve `reduction = min(0.72, 0.72 × armor / (armor + 12))`; HUD reports the resulting percentage.

The recipe JSON is an expanded core catalogue, not a claim that every historical Beta recipe is implemented. Browser/WebGL rendering and physical PC/mobile device parity remain unverified in this environment.

## 0.2.2 world-generation and creature extension

- An empty seed field now creates a fresh cryptographically random 32-bit world seed; entering a number or text keeps deterministic seed-based terrain.
- Overworld terrain uses a 0–256 build range (surface heights are bounded below 220), with deterministic 3D cave carving, higher terrain profiles, deeper sea/river fill, and fuller tree canopies.
- Added dedicated pig, cow, sheep, and troll model/texture assets. Passive animals wander and flee; the troll has 180 HP, attacks, and a dedicated loot table. Nether spawning now includes wither skeletons, ghasts, blazes, magma cubes, and bats, with dedicated creature rigs/textures and ranged fireball attacks.
- Added nearby mob HP bars, PC F3 and mobile F3 diagnostics, a home panorama, status-effect timers, and fuel-based furnace recipes for ores, glass, stone, bricks, and food.
- QA now checks random-seed handling, height bounds, caves, animals, boss data, status effects, furnace recipes, debug UI, and panorama assets.

These additions are implemented in the browser code and static QA. They have not been validated through a successful live WebGL browser session or physical mobile-device testing in this environment.

## 0.2.3 startup and blue-screen repair

## 0.2.4 performance, lighting, models and progression update

- Added `npm run web`, a dependency-free local static server that serves JavaScript modules with the correct MIME type. Do not open `index.html` directly with `file://`.
- Added Three.js CDN fallback order (jsDelivr, unpkg, esm.sh) and a readable startup error panel if all sources fail.
- Added visible diagnostics for WebGL initialization failures and uncaught runtime errors instead of silently leaving a flat sky-colored screen.
- Removed pre-generation from the title screen. A new world now starts chunk generation only after Create is pressed.
- Set the initial render distance to three chunks, limited generation to a circular area, and generated two chunks per update.
- Added a terrain-generation status indicator while chunks are being built.
- Declared `thirdPerson` as `false` before camera initialization so the first `updateCamera()` call cannot raise a `ReferenceError`.
- Start initial chunk generation immediately after Create is pressed.

Run from the Kanicraft folder:

```bash
npm run web
```

Then open `http://localhost:8080`. The browser still needs WebGL enabled and access to at least one configured Three.js CDN.

### v0.2.4 changes

- Lowered the default render distance to 2 chunks, capped device pixel ratio at 1.25, disabled antialiasing and disabled shadow-map rendering by default.
- Added a shader-effects toggle. Enabling it turns on directional shadows and ACES tone mapping; disabling it returns to the lightweight rendering path.
- Chunk work is queued with a Set instead of repeatedly scanning the queue, and chunk generation is throttled to one chunk every two animation frames.
- Terrain generation no longer dispatches a custom DOM event for every block; the Wither ritual event is dispatched only when a Wither skull is placed.
- Torch blocks now use the dedicated transparent torch texture on crossed planes and emit local point light. Light count is bounded per chunk to avoid unbounded GPU lighting cost.
- Rails and anvils now use dedicated non-cube 3D geometry. The anvil uses a metal body with its own textured side panels.
- Added missing golden sword, pickaxe, axe, shovel and hoe item icons and crafting recipes. Golden swords now deal 5 damage; wooden/stone/iron/diamond swords deal 5/6/7/8 damage, and an unarmed hit deals 1 damage. Sword durability decreases on successful hits.
- Mob texture atlases are cached per species instead of uploaded again for every spawned mob. Natural spawning is scheduled in both dimensions: Overworld passive mobs by day and hostiles by night, Nether mobs in the Nether, with a rare night Troll spawn.
- The Wither ritual is documented as active: four Soul Sand in a T, then three Wither Skeleton Skulls in the top row.
- First Nether entry requires 12 Obsidian and one Flint and Steel. Those are consumed once; the unlock is saved in local browser storage and KAR exports. Returning and later Nether trips are free. Creating a new world resets the unlock.
- The test-spawn catalogue is restricted to Creative mode. Natural mob spawning remains enabled in Survival.

Runtime verification note: automated syntax, asset, QA and HTTP checks are included. A real browser session with GPU rendering and long-duration survival progression still needs to be tested on the target PC/mobile devices.

## v0.2.4 combat notes (development patch)
- Trolls spawn naturally in the Overworld at night; they are rare hostile encounters, not a survival spawn-egg summon. The creative-only Pretty Scary test-spawn panel can spawn a troll for testing.
- Hostile mobs use melee or ranged attacks. Passive animals and bats do not attack. Troll melee reach is 2.25 blocks, damage is 8, and its wind-up repeats every 1.35 seconds.
- Swords use a 13-tick attack cooldown. Axes, pickaxes, shovels and hoes have distinct weaker damage and slower cooldowns.


## v0.2.4 修正追補

- プレイヤーモデルを一人称・三人称の両方で描画。一人称では頭部を非表示にしてカメラ内へのめり込みを防止。Vキー、モバイル視点ボタン、画面右上の視点切替ボタンで三人称へ切替。
- トロールはスポーンエッグを地面に向けて使用して設置召喚。サバイバルでは石4個・金インゴット1個・骨1個でスポーンエッグをクラフトし、使用時に1個消費。クリエイティブのアイテム一覧からも取得可能。
- 鉄・金・銅ブロックをクラフト台で分解し、それぞれ対応するインゴット9個へ戻せる。

## v0.2.4 stability hotfix (2026-11-25)
- Player now starts in third-person view so the complete player model is visible immediately; first-person remains available from the view toggle.
- Failed texture requests now fall back to visible material colors instead of leaving black surfaces.
- Rail blocks now include an opaque support base beneath the track to prevent ground-looking holes.
- Added a death screen and respawn flow. Health reaching zero or falling out of the world triggers death; respawning restores health and position while retaining the complete inventory.
- Chunk requests are prioritized around the player, stale requests are discarded after moving away, and only one chunk is generated every eight frames to spread terrain work over time.


## 0.2.4 terrain, rendering and minerals update
- Reduced renderer pixel ratio cap and removed hard shadow-map shadows to avoid unnatural triangular shadow artifacts.
- Improved vegetation alpha cutout and removed shadow casting from cross-plane plants and rail components.
- Expanded deterministic biome climate sampling and terrain height variation with oceans, rivers, plains, meadows, forests, taiga, snowy taiga, jungle, savanna, desert, badlands and ice regions.
- Added seeded depth-based coal, iron, gold, diamond, emerald, lapis and redstone mineral deposits.
- Added diamond, emerald, lapis and redstone storage blocks with 9-to-1 packing and 1-to-9 unpacking recipes.
- Spread chunk scheduling more gradually (one chunk per 10 frames) and reduced render resolution overhead.

## 0.2.5 model, equipment and inventory update

- Crossed plants no longer suppress the top face of the solid block beneath them. Cutout foliage writes depth and does not cast hard shadow polygons.
- Third-person view now mirrors the selected hotbar item into the animated right hand. The first-person hand item remains hidden in third-person view.
- The current `Kanicraft020` inventory and crafting screen remains the only main inventory screen. The retired `kxInventory` screen is removed; armor selection/equipping is available inside the current inventory screen.
- Armor in the hand has separate helmet, chestplate, leggings and boots silhouettes. Equipped armor continues to use the dedicated armor texture atlas and player bone attachments.
- Mob atlases now include species-specific face/marking details for sheep, cow, pig, zombie, zombie villager, skeleton, wither skeleton, witch, creeper and spider. Sheep and other farm animals also have additional facial geometry.
- Replaced the short tonal mob voice clips with low-pitched, filtered, non-tonal species sound textures to eliminate the high-pitched beep quality. These are generated sound effects, not field recordings.

## 0.2.5 follow-up: day/night spawning, mob facing and armor fit
- Corrected the world-clock spawn windows to match the actual sun path: passive pigs, cows and sheep spawn during daylight (clock 300–900); hostile Overworld mobs spawn at night (clock 960–1200 and 0–240). Twilight periods do not mix the two groups. Nether spawning remains dimension-specific.
- Front-facing hostile mob rigs now turn toward the player, and passive animal rigs face their actual movement direction so their eyes, noses and facial markings are not hidden on the back of the head.
- Repositioned armor overlays against the actual humanoid bone pivots. Arm plates now follow the full arm length, leggings align to the waist/legs, and boots cover the feet. Armor overlays use visible opaque materials with material-specific tint and depth offset.


## 0.2.6 world generation, armor UV and performance update

- Rebuilt overworld terrain using deterministic interpolated multi-scale noise. Broad continental elevation, gentle rolling hills and fine surface detail replace abrupt per-cell height jumps, with gentle 1–2 block local slopes.
- Added a smoother river channel and separate shore, ocean and deep-ocean height bands; retained plains, meadow, forest, jungle, taiga, snowy taiga, savanna, desert, badlands and ice climate regions.
- Tuned 3D cave tunnels and chambers to be less excessively hollow while retaining underground cave networks.
- The start action now generates the 13 spawn-area chunks first, one per animation frame, and enters play only after the nearby world is prepared.
- Hostile mobs now use local light level, including covered underground areas, rather than depending only on the clock. Passive animals require daylight and sufficient sky brightness.
- Reworked armor UV atlas tiles to align with box faces and opened the front of the helmet so the player's face remains visible. Added a dedicated unequip control for each armor slot.
- Replaced armor inventory icons with clearer pixel-art helmet, chestplate, leggings and boots for leather, chainmail, iron, gold and diamond.
- Creative block catalog now uses one flat block texture per icon instead of a multi-face fake cube.
- Kept the renderer pixel-ratio cap at 1.05 after window resize to avoid a sudden GPU load increase.


## 0.2.6 save, mode and mob-spawn repair

- World saves now use IndexedDB instead of storing the full block list in localStorage. Existing localStorage world saves are migrated to IndexedDB when possible.
- Creative and Survival can be switched while playing with the HUD mode button; changing modes does not wipe the current inventory.
- Natural mob waves retry every seven seconds, spawn in a nearer ring around the player, and use sky obstruction / torch light checks. Hostile mobs can spawn in dark caves; passive animals spawn in bright daytime.
- The game waits for the spawn-area chunk pre-generation routine before entering the world.

## 0.2.6 — Water, anchor, biome guide and rendering follow-up

- Reworked swimming: responsive horizontal steering, buoyancy, jump-to-surface and crouch-to-dive controls with damped vertical velocity.
- Added a craftable Spawn Anchor block. Interacting with a placed anchor stores a world-specific respawn point.
- Added an in-game biome seed guide. Listed seeds are verified against the biome function at spawn coordinates (0, 8).
- Added the hidden 404404 seed ruin near spawn.
- Interacting with a placed furnace now opens the existing fuel-and-smelting panel; this remains a simple selectable smelting system, not a fully animated furnace inventory.
- Glass uses a dedicated transparent physical material.
- Reduced initial spawn generation to a five-chunk cross and changed fluid updates to scan nearby chunk indexes instead of the entire world block map.
- Mob rig meshes are forced double-sided, visible, and non-culled to avoid disappearing geometry.

## 0.2.6 — Rendering and entity stability hotfix

- Reduced the default view radius from 2 to 1 chunk ring and capped renderer pixel ratio at 0.85 to substantially reduce GPU fill and visible chunk workload on lower-power devices. Players can raise render distance in settings when performance allows.
- Chunk mesh generation remains queued and staggered; the queue now builds a chunk every six frames.
- Mob models use opaque cutout rendering instead of blended transparency, double-sided materials, and disabled per-mob shadow work. This prevents translucent sorting/depth issues from making parts of some mobs disappear.
- Mob structure-generation surface lookup now builds a per-chunk column-height index once instead of scanning all 256 vertical levels for every column.
- No generic distance-based mob despawn exists. Mobs are intentionally removed when killed, when a creeper explodes, on a new-world reset, on save import replacement, or when switching dimensions (dimension-local mob persistence is not implemented).
- Static QA, asset validation, and JavaScript syntax checks pass. Browser GPU/FPS and live rendering still require hands-on testing.


## 0.2.8 — Wildlife, villages and living economy
- Finite wildlife population with per-species caps and a world-wide spawn budget. Deer, foxes, wolves, bears and rabbits wander; predators hunt small prey.
- Procedural village layouts assembled from terrain-aligned houses rather than one fixed prefab; villagers have homes and work locations.
- Villager schedules distinguish children, unemployed nitwits and employed workers.
- Five professions with barter trades, reputation, demand-based price changes and discounts.
- Carrot and potato planting/growth/harvest controls; food items restore hunger through the eat action (F).
- Talk to a nearby villager with V or the on-screen button. Plant and harvest with the village-life controls.

### v0.2.8 follow-up polish
- Carrots and potatoes are now harvested from finite, naturally placed carrot/potato bushes; the item icons are included in the inventory and creative catalogue.
- Added separate 64×64 UV skin atlases for deer, foxes, wolves, bears, rabbits, and worker/nitwit/child villagers. Fauna and villager meshes now use their corresponding skin textures.
- Removed the village-life feature's extra V/F keyboard shortcuts. Trading, bush harvesting, and eating are available through on-screen controls; existing game controls are left unchanged.

## 0.2.8 — Rendering, materials and terrain wall repair

- Fixed face culling around torches, rails, anvils and other non-full blocks so the opaque block surface beneath a torch is not accidentally removed. Audited the cutout/transparent block classes, including leaves, glass, ice, fluids and portal planes.
- Added distinct oak, jungle and kudzu planks. The `logs` tag accepts all three species' logs; the `planks` tag accepts generic, oak, jungle and kudzu planks for shared recipes (tools, doors, chests, boats and other wood recipes).
- Added copper ore veins and copper-ore smelting to copper ingots. Iron ingots and gold ingots remain furnace products; diamonds remain mineable from diamond ore.
- Replaced the blank villager head with visible eyes, eyebrows, a nose and mouth, with role-specific caps for workers and nitwits.
- Rebuilt carrot, potato, berry, flowering and herb bushes with distinct silhouettes and harvest products.
- Fixed missing held-item textures: resource items now resolve to their `item_` icon, armor uses the correct material/slot icon atlas name, and missing texture loads fall back to a material-specific color instead of a black cube. Meat held models now have different silhouettes for fish, rabbit, bear, pork and beef.
- Removed the sudden riverbank height cutoff. River valleys now blend into the surrounding terrain across a wider distance; sampled 73,984 neighboring terrain columns for seed 1808 with a maximum adjacent height difference of 2 blocks.
- Preserved the old block inventory indices by appending new wood and copper blocks after the existing block definitions.

## 0.2.8 gameplay repair pass

- Dimension changes now retain the player's position per dimension and search for a two-block-high safe landing surface. A new Nether arrival is placed above the generated terrain and settles onto the surface instead of being forced to Y=16.
- Nether chunks receive a separate netherrack floor with lava, glowstone and soul-sand patches. Village wildlife, fish and villagers are hidden and their spawn simulation is paused outside the Overworld; Nether hostile waves remain dimension-specific.
- Weapon attacks can target villagers. The mob health indicator now covers nearby hostile mobs, passive mobs, wildlife, fish and villagers at a wider range.
- Gravel can drop flint; water contacting lava at Nether-level elevations forms obsidian. Obsidian requires a diamond-tier pickaxe to harvest. Flint and steel remains crafted from one iron ingot and one flint.
- Wither skeletons have a 12% skull drop chance. Four soul-sand blocks and three skulls in the standard T arrangement summon the Wither.
- Dropped meat uses species-shaped meshes, and other loose non-block items use a small item-like silhouette rather than a full block cube.

These changes passed the project's static QA and JavaScript syntax checks. Actual gameplay still needs in-browser play testing on the target device.

## 0.2.8 追加操作
- 水中で下降：PC は C（Ctrl も使用可能）、タッチ端末は「↓潜る」を押し続けます。
- ドア／フェンスゲート／チェスト／ベッド：対象に照準を合わせて右クリック、または「使う」。
- ドアは木材・オーク・ジャングル・葛の各系統をクラフトできます。
- ベッドは夜間に使用すると朝まで時間を進めます。村人の家はドアとベッドの両方がある場合に夜間の帰宅先として扱います。
- 葛の木材は草原（meadow）バイオームに生成される葛の木から入手できます。
- 水面には軽量な頂点波・反射色の揺らぎを追加しました。描画距離のチャンク処理は近い順に再配置し、従来より高い頻度で組み立てます。


## 0.2.8 操作・水面修正
- 水面は8×8分割した頂点メッシュを使用し、時間経過で上下に波打ちます。
- 水中ではタッチの「↓潜る」を押し続けると強い下降推力がかかります。PCは C キー（Ctrl も使用可能）です。
- タッチ操作ボタンの長押し時にOSのテキスト選択・コンテキストメニューが出ないようにしています。
- トラップドアはブロックとして設置・開閉でき、木材6個から2個クラフトできます。


## 0.2.8 — Water, paired furniture and terrain follow-up

- Replaced the water rendering path with a dedicated translucent basic material so the surface remains visible even when scene lighting or physical-material shading is unavailable. Exposed water tops are built from the chunk block index, with animated multi-frequency waves and a visible ripple tint.
- Wooden, oak, jungle and kudzu doors are now stored as two vertical blocks. The upper half follows the lower half for opening, collision and mining.
- Beds are now stored as two horizontal blocks and rendered as one full two-block bed; either half can be used or mined. Village houses and greenhouses use paired doors, and village houses use paired beds.
- Terrain heights now use the same five-sample weighted smoothing and mild relief compression in the main-thread fallback and terrain worker. Sampled adjacent terrain steps are at most 2 blocks across the checked seeds and regions.
- Biome guide spawn seeds were checked against the actual biome function: all 14 named biome entries match the biome at spawn coordinate (0, 8). Village test seeds 1808, 404404 and 63 were separately checked for nearby land candidates; 404404 retains its nearby ruin hook.

### 0.2.8 — Diving and Wither Skeleton spawn correction
- Holding **C** (or the mobile dive control) now sets a decisive downward swimming velocity instead of relying on a small acceleration that buoyancy could counteract. Space rises; buoyancy applies when neither is held.
- Removed Wither Skeletons from natural Overworld hostile spawn candidates. Their natural spawn pool remains in the Nether; Wither Skeletons can still be spawned through Creative testing and their skulls can still be used in the Wither summoning ritual.

## 0.2.8 — Collision, river, targeting and furnace follow-up
- Glass, ice and leaf blocks now block player movement instead of allowing the player to pass through them. Plants and fluids remain passable.
- Holding the dive control now forces a stable downward swimming velocity; buoyancy is only applied after releasing the dive control. Space raises the player.
- River water now uses a lower 55-block waterline to sit closer to the shallow riverbed. Existing IndexedDB saves are normalized by removing old river water above that level when loaded.
- The block outline now uses depth testing so it cannot show through the block in front of the player. Face selection uses a larger voxel-boundary epsilon to stabilize placement targeting.
- Door panels use the wooden-door pixel texture across species with species tinting. Beds use red/pink wool textures and a plank-textured frame instead of flat-color placeholder meshes.
- Added item-icon aliases for logs, leaves, food, wool, rails, doors and beds whose icon filenames differ from their internal item IDs.
- Coal and charcoal each fuel eight individual smelts. Wood and planks fuel one. The furnace checks for an input item before consuming fuel and displays the remaining burn count.


## 0.2.8 — Fluid, swimming and door targeting follow-up

- Swimming detection samples the full player capsule and begins as soon as the body intersects water; holding C applies direct downward movement and Space moves upward. Horizontal swimming speed is only mildly reduced.
- Removed the Resistance status effect from the effect menu and disabled applying it; damage calculations no longer read a resistance amplifier.
- Reduced water opacity to make waterfall sides less wall-like while retaining translucent surfaces and animated waves.
- Fluid updates use a shuffled active-block list and a larger bounded per-tick budget to prevent chunk iteration order from starving nearby flow. Water contacting lava, including from above, converts the lava block to obsidian at high levels and stone at lower levels.
- Door targeting hides both the block outline and center crosshair while the door is selected, preventing the white cross artifact.

### 0.2.8 — Waterlogged blocks and swimming detection follow-up
- Added persistent `waterlogged: true` block state for wooden doors, upper door markers, trapdoors, fences and fence gates placed directly into water cells.
- Waterlogged state is retained in IndexedDB/KAR block records and included in LAN block updates.
- Waterlogged blocks count as water for swimming and underwater ambience; their exposed top surface uses the water material.
- Player water sampling checks the body at six heights and five horizontal offsets, and the dive key remains a direct downward movement input.

### 0.2.8 — Waterlogged blocks and swimming detection follow-up
- Added persistent `waterlogged: true` block state for wooden doors, upper door markers, trapdoors, fences and fence gates placed directly into water cells.
- Waterlogged state is retained in IndexedDB/KAR block records and included in LAN block updates.
- Waterlogged blocks count as water for swimming and underwater ambience; their exposed top surface uses the water material.
- Player water sampling checks the body at six heights and five horizontal offsets, and the dive key remains a direct downward movement input.

## 0.2.8 — Rendering, forced swimming and Nether terrain follow-up

- The center white crosshair is removed from the DOM immediately and a MutationObserver removes any reinsertion.
- Water surface tessellation is reduced from 12×12 to 4×4 subdivisions per exposed water block while retaining animated shader displacement. This cuts water-top vertex/index work by about 91% per block.
- Shader mode now attempts a Three.js UnrealBloomPass post-process (strength 0.42, threshold 0.82). If the post-processing modules cannot load, the game falls back to the normal renderer.
- C / the mobile dive button forces downward movement while water is detected, bypassing the normal vertical collision stop and clamping above bedrock.
- Target-block raycasting is cached for 80 ms and uses one sorted intersectObjects call instead of repeatedly intersecting each chunk separately every frame.
- Chunk queue insertion is already ring-ordered; the repeated per-build full queue sort was removed.
- Nether generation now uses broad smooth terrain fields, soul-sand valleys, lava basins, and basalt spires instead of the former repeated sine-wave ridges and abruptly carved pits.

### Performance diagnosis

The largest avoidable costs found in this source were (1) 12×12 water-top tessellation for every exposed water block, (2) a full raycast against every loaded chunk on every frame, and (3) repeatedly sorting the chunk queue before each chunk build. These have been reduced. An important remaining architectural limitation is that `terrain-worker.js` calculates only column height/biome data; block-object creation and final Three.js chunk mesh construction still run on the main thread. Large chunks or high render distances can therefore still cause frame-time spikes. Moving complete chunk data generation and mesh-buffer construction into workers is the next substantial performance step; this revision does not claim that main-thread work has been eliminated.


## 0.2.8 — Main-thread and world-generation repair

- White crosshair elements are removed at startup and observed for reinsertion; the WebGL canvas cursor is hidden while playing.
- Swimming samples the full player capsule and a small water-adjacency volume. Holding C applies direct downward movement at 7.5 blocks/second without the vertical collision test, while still requiring nearby water.
- Water shader adds animated wave displacement and bright moving glints; Bloom threshold/strength are balanced for those highlights.
- Terrain Worker now generates packed voxel data (four 32-bit integers per block: x, y, z, material ID), including caves and water, instead of sending only 256 height samples. Main thread applies the compact result and builds the render mesh.
- Worker results enter a paced chunk-mesh queue (85 ms normally, 150 ms under low FPS) instead of all worker replies immediately meshing on the same frame. Terrain caches are released after a chunk mesh is built.
- Torch dynamic point lights are capped at one per chunk to avoid point-light/draw-call multiplication.
- Nether's secondary structure pass no longer overwrites the generated terrain with a flat y≈32 netherrack slab or triggers a redundant second remesh. The primary Nether terrain generator remains responsible for valleys, lava basins, soul sand and basalt spires.
- Default render distance is restored to 3.

QA: 231 static/feature checks pass; worker voxel output smoke test and JavaScript syntax checks pass. Browser/GPU rendering and real-time controls have not been tested in an interactive browser in this environment.

## 0.2.8 — Mobile diving, lightweight Bloom and frame-budget update

- Mobile dive is tracked independently from keyboard bindings using pointer and touch start/end/cancel events. Holding the on-screen dive control forces downward movement and bypasses vertical collision while the control is held.
- Bloom is implemented as a quarter-resolution bright-pass additive post-process. Touch devices use an 18%-resolution bloom buffer to limit fill-rate cost; Bloom is enabled with the shader-effects setting.
- Touch rendering pixel ratio is capped at 0.62. Chunk queue servicing is time-budgeted (120 ms on touch, 65 ms otherwise), and the target-block raycast is cached (100 ms on touch, 50 ms otherwise).
- The bloom buffer is resized with the viewport and is only allocated when the setting is enabled.

## 0.2.8 — Unified phase-dive and mobile performance follow-up

- The mobile `↓潜る/下降` hold button and desktop C action use one shared phase-dive path.
- Phase-dive ignores block collision and descends to the lower world bound (Y=-63.5), not just to the water surface. Releasing inside terrain keeps noclip active until the player jumps clear.
- The item-discard button now uses `捨` so it is not mistaken for descent.
- Chunk request sorting is performed only when the queue or player chunk changes, rather than repeatedly sorting the full queue.
- Mobile block targeting is refreshed less often and raycasts all chunk meshes in one call.
- Water surface tessellation is reduced to 2x2 per exposed water block.
- Bloom source rendering is refreshed every fourth mobile frame (every second desktop frame) and uses a 12% mobile render target to reduce GPU load.

Run `node scripts/qa-diving-performance.js` for targeted checks. These checks validate code paths and configuration; they do not replace device/browser gameplay and FPS testing.


## 0.2.9 — Phase dive, breathing, armor and fluids
- Mobile dive uses the original circular down-arrow control; it is the single unified descend action.
- Phase-dive stops at the actual bedrock collision footprint, not a fixed Y coordinate.
- Survival underwater breathing: 15 seconds of air, then 2 damage per second; air replenishes on surfacing.
- Armor mitigation scales to 80% with a full 20 armor points; armor and tool durability persist in world and KAR saves. Mining and combat consume tool durability.
- Fluid simulation uses a bounded active set and finite seven-cell horizontal spread to prevent runaway fluid growth and repeated whole-chunk scans.
- Nether projectile damage is moderated for a more playable progression.

## 0.2.9 performance and held-item repair

The main frame-time costs identified in the current renderer were repeated whole-scene traversal by the white-cross safety guard (including extra Bloom render passes), one mesh/draw call for each crossed plant, duplicate texture/material construction while rebuilding chunks, and raycasting against every loaded chunk. Chunk-owned materials were also not consistently released when chunks were unloaded or replaced.

This maintenance pass changes those paths:

- White-cross objects are rejected synchronously when inserted into the Three.js scene graph; the fallback full-scene safety scan now runs at most once per second instead of on every render pass.
- Bloom's low-resolution scene capture is refreshed every 8 frames on touch devices and every 4 frames on desktop; the main scene still renders every frame.
- Pixel, metal and tinted block materials are cached; repeated door/flower/chunk rebuilds reuse the same materials and textures.
- Crossed plants and flowers are merged into one BufferGeometry per material per chunk instead of creating one mesh for every plant.
- Block targeting only raycasts against the nearby 3×3 chunk area. Continuous mining reuses the existing target cache instead of raycasting again every frame.
- Chunk unload, world replacement, save-load and LAN world replacement now dispose chunk geometries and chunk-owned materials/textures.
- The title panorama starts with five nearby chunks rather than nine. Default render distance is one chunk and the settings slider now agrees with that value.
- Renderer pixel ratio is capped at 0.58 on touch devices and 0.78 on desktop to reduce fill-rate cost.
- Swords, pickaxes, axes, shovels and hoes now use their matching tier-specific item sprite textures in hand, including all five golden tools. Armor uses the dedicated helmet/chestplate/leggings/boots item icons rather than stretching the icon over unrelated cuboids. Sprite textures are cached.

Validation: `bash scripts/qa-0.2.9-followup.sh`, `bash scripts/qa-0.2.9-performance.sh`, and `bash scripts/validate.sh` pass; JavaScript syntax checks pass. The local server responds successfully. A live GPU/FPS comparison was not possible in this environment because headless Chromium could not initialize EGL/WebGL, so no numerical FPS improvement is claimed.


## 0.3.0 — World exploration, village distribution and rendering stability

- Villages are now generated as rare, deterministic discoveries across distant 512-block world regions instead of appearing beside the initial spawn. Spawn-adjacent village placement is excluded.
- Village placement is restricted to suitable, gently levelled grassland/forest biomes and waits until the candidate chunk is ready.
- Village structures are kept inside their owning 16×16 chunk to prevent partially generated neighboring chunks.
- Village construction batches its chunk rebuild into one atomic replacement. The previous chunk remains visible until the replacement mesh is ready, preventing the temporary hole/transparent pop during edits.
- Chunk rebuilds are deduplicated and repeat once if more edits arrive while a rebuild is in progress.
- The biome seed guide is verified against the current biome function; texture assets receive a full existence and image-decode audit.


## 0.3.1 — Beds, startup loading and creative-only pause tools

- Bed crafting and two-block placement are retained; the foot half is data-only and no longer renders as crossed plant geometry. Interacting at night advances the authoritative world clock to morning, updates the day counter, and is blocked by nearby hostile mobs.
- A full-screen pink Kani studios loading screen now remains visible until the initial title panorama chunks and all 367 packaged image assets have passed browser decode checks. The home menu appears only after this barrier completes.
- Starting a world uses the same full-screen loader and waits for all five spawn-area chunks to finish meshing before gameplay begins.
- Creative-only pause actions (Pretty Scary spawn tools and the creative item catalogue) are hidden outside Creative mode and re-evaluated when the mode changes.
- The uploaded short Infernal Beast voice clip is included as the post-loading startup sting. If browser autoplay policy blocks it, it plays on the first user gesture.


## 0.3.2 — UI reliability and connected block models

- Furnace and other gameplay modals now have a persistent close button, Escape-to-close behavior, and backdrop dismissal. Inventory, settings and weather panels also close with Escape. Gameplay movement and mining are blocked while a modal is open.
- Responsive modal cards use border-box sizing, bounded widths, scrolling and wrapping action controls to prevent mobile/desktop UI overflow.
- Fixed full-cube face culling around non-full special-model blocks so neighboring blocks no longer lose faces and appear see-through. Opaque torch/anvil cutout materials keep depth writes enabled.
- Oak, jungle and kuzu fences have distinct 16×16 pixel textures, craft recipes and 1.5-block-tall models. Rails connect directionally to adjacent fences and solid blocks; edits at chunk boundaries rebuild both affected chunks. Fence collision extends to 1.5 blocks, preventing a normal jump from clearing it.
- Standard, powered and detector rails use dedicated thin track geometry. Fence gates use textured wood. Beds use separate blanket, pillow and frame textures.
- Static QA covers modal close paths, fence connectivity/collision, rail model routing, depth settings, texture manifest entries and responsive layout. A live browser/mobile visual playtest was not run in this environment.


## 0.3.3 — Village, faith, beacon and waterlogging update

- Added villages made from separate houses, a church, an open crop farm and a stone well.
- Added a dedicated Villagerism cleric in each generated village, profession-specific trades and morning/evening prayer gatherings with raised-arm animation.
- Added a cleric-traded Holy Sword (9.5 attack damage, 520 durability).
- Added a craftable beacon requiring a Nether Star, glass and obsidian. Sacrifice one mineral for a persistent effect; beacon effects are cleared on death and stored in KAR saves.
- Confirmed recipes for bed (3 planks + 3 wool), furnace (8 cobblestone), and spawn anchor (4 obsidian + 2 glowstone + 1 iron ingot). Beds skip the night; spawn anchors set the respawn location.
- Tool durability is now wood 40, stone 150, iron 360, gold 220, diamond 900. Armor durability is tiered and armor continues to wear when damage is taken.
- Added waterlogged state for fences, leaves and small plants when placed into water; waterlogged state is stored in KAR.
- Reworked pixel icons for meat, the Holy Sword, fences and iron bars. All interface text uses Yomogi.
- Multiplayer remains a future server-authoritative task; this update keeps village AI and beacon effects local until the shared-world protocol is extended.

### Performance notes
- Village generation is deterministic and only runs near eligible terrain chunks. Villager schedules update in the existing bounded simulation tick; no per-frame world-wide scans were added.
- Waterlogged rendering is limited to blocks carrying the waterlogged flag.

### 0.3.3 QA status

- `bash scripts/qa-0.3.3.sh` passes the new village, cleric, prayer, beacon, durability, waterlogging, Yomogi and decorative-block checks.
- `bash scripts/validate.sh` passes JavaScript syntax, texture dimensions/palette, atlas and asset checks.
- The headless Chromium session did not complete in this environment, so live GPU rendering and full in-game interaction are not certified by the static checks. Multiplayer is documented in `MULTIPLAYER_PLAN.md` and is not implemented in 0.3.3.

## 0.3.4 — Handheld, mining rules and world lighting

- Third-person held-item visuals are attached to the right hand, with a stable grip; the Holy Sword sprite is rotated to the same diagonal presentation as the other swords.
- Sword attack speed is normalized to **1.6 attacks/second** (12.5 ticks, 0.625 seconds), including the Holy Sword, so its high damage is offset by the normal sword cooldown rather than an instant/repeated strike.
- Mining now uses the selected tool, not the best tool hidden in inventory. Pickaxe, axe and shovel effectiveness are separated. Blocks can still be broken by hand, but ore/mineral blocks only drop resources when the correct pickaxe tier is used; bedrock remains unbreakable.
- Iron bars now form connected grille panels with adjacent bars and solid blocks. Added a craftable two-block iron door and unified door interaction, collision and breaking.
- Added warm screen-space God Rays, strengthened multi-directional water waves, red Nether sky/fog, yellow torch light and reduced stale bloom/white trailing.
- Vegetation is biome-specific: desert/badlands use cactus and dead bushes; ice plains use sparse grass on snow; snowy taiga uses cold-climate plants and berry bushes; forests/grasslands use flowering and herb bushes. Harvestable temperate bushes do not spawn in desert or ice plains.
- The biome/seed guide now explicitly identifies seeds **1808** and **404404** as the guaranteed near-spawn village seeds.

### 0.3.4 QA status

- `bash scripts/qa-0.3.4.sh` checks third-person hand attachment, diagonal Holy Sword art, the 1.6 attack-speed cooldown, selected-tool mining and harvest tiers, connected iron bars, doors, God Rays, water waves, Nether atmosphere, torch warmth, biome vegetation and village seed guide.
- `bash scripts/validate.sh` validates texture dimensions, atlas references and project assets.
- Static checks do not replace an interactive WebGL playtest on the target desktop/mobile devices.

## 0.3.5 — Spawn villages, underwater tint and held models

- Seeds `1808` and `404404` now preload every chunk in the village footprint before the village is placed at the spawn area. The village seed is refreshed from the selected world seed at runtime, avoiding the old initialization-time seed capture.
- Underwater view now receives a blue water tint and blue fog while keeping nearby terrain visible.
- Third-person held items are rebuilt from the selected item and attached to the right-hand bone. Placeable blocks use a larger 3D cube instead of a tiny icon; torch and anvil use dedicated held models.
- Torches have a separate wooden shaft and yellow emissive flame/light.
- Added spawn eggs for zombie, skeleton, creeper, spider, enderman, witch, bat, pig, cow, sheep, wither, blaze, ghast, magma cube, wither skeleton, zombie villager, drowned and guardian. Each has a unique pixel texture and a matching egg model; eggs spawn their matching mob when used on a block.
- Added iron-block packing and anvil crafting recipes. Existing recipes for torch, iron bars, beacon, bed, furnace, spawn anchor and troll egg remain available.
- Spawn eggs other than the custom troll egg are creative-catalog items, not craftable survival recipes, matching the usual Minecraft-style acquisition model. The Holy Sword remains a villager trade reward.

### 0.3.5 QA status

- `bash scripts/qa-0.3.5.sh` checks deterministic spawn village chunk readiness, underwater tint, third-person held models, block scale, torch/anvil models, spawn-egg use and textures, recipe entries, and static texture validation.

## 0.3.6 — Ancient Trails Update

- Added immediate chunk-group removal before rebuilding, stronger cutout alpha testing for crossed grass/plant cards, and disposal of the old chunk meshes to prevent white cross-shaped remnants.
- Removed the legacy three-hut village generator. A deterministic migration removes its recognizable old huts and gravel paths from matching saved chunks; the current village-life generator remains the only village source.
- Removed the destructive underground carving that produced sudden deep holes. Matching old generated shafts are filled during chunk-structure migration.
- Added stone ruins with seeded chest loot and persistent chest contents.
- Added Nether fortress-like towers, bridge/corridor sections and loot chests; Nether sky and fog are now crimson. Blaze drops can include Blaze Rods and Blaze Powder; one rod crafts into two powder.
- Reworked held swords to a slimmer silhouette, added separate handheld bed/door models and dedicated wooden, oak, jungle, kuzu and iron door inventory textures.
- Creative inventory is now divided into six icon tabs: Blocks, Decorations, Tools (including weapons and armor), Materials, Food and Other.
- Beds now place the player in a sideways lying pose and skip to morning after a short sleep animation. Villagers lie down at night and stand again in daytime.
- Updated block placement sound routing, randomized playback pitch/volume and scheduled ambient calls for wildlife. Existing iron/gold/diamond/emerald block pack and unpack recipes remain available.

### 0.3.6 verification boundary

- `bash scripts/qa-0.3.6.sh` checks JavaScript syntax, release features, recipe/loot data, icon assets, texture dimensions and the rebuilt atlas.
- The browser server and HTTP asset responses are checked separately. Actual visual gameplay, sleep pose alignment, village placement on varied terrain, and audio quality still require an in-browser play test; static checks do not prove those runtime details.

## 0.3.6 hotfix notes

- Fixed the village-life ambient sound callback: `playSfx` is now received from the game API and safely defaults to a no-op if unavailable, preventing a village tick `ReferenceError`.
- Creative spawn eggs are always placed in the **Other** tab, including Blaze spawn eggs; spawn eggs can no longer be misclassified as materials by their names.
- Added separate creative catalogue entries for diamond, emerald and lapis lazuli. Coal, diamond, emerald, lapis lazuli, iron ingot and gold ingot now use their actual item textures.
- Fixed creative catalogue selection so item resources are stored in the item inventory rather than a same-named block slot (notably coal vs. coal ore).
- Metallic ingots and mineral items use lit physical materials; iron, gold, copper, diamond, emerald and lapis blocks use stronger sunlight highlights. Water uses a physical clearcoat material so sunlight produces visible surface highlights.

Validation: `bash scripts/qa-0.3.6.sh` and `bash scripts/validate.sh` pass. Browser rendering still needs a normal interactive browser session with the Three.js module available.

### 0.3.6 visual hotfix (2026-12-18)
Independent item art, species-specific log top faces, dedicated door/bed/trapdoor meshes, transactional chunk replacement, stricter white-cross renderer cleanup, held-item placement correction, early inventory state guard, and pause overlay removal. The release version and archive naming remain `0.3.6`.

## 0.3.7 — Inventory, placement and language update

- Corrected creative inventory classification: armor pieces, including chestplates, belong in Tools rather than Decorations.
- Placement now resolves held block items to their block definition and consumes the correct stack, including block items selected from the inventory.
- Dimension switching snapshots the outgoing block map and generated-structure state before clearing the active dimension, then restores the saved destination. Returning from the Nether during the same session preserves Overworld construction.
- Added language selection and separate JSON locale files: `assets/lang/ja_jp.json`, `assets/lang/en_us.json`, and `assets/lang/zh_cn.json`.
- Added localization infrastructure for core interface labels and selected armor/resource names. Strings not yet present in the locale dictionaries still fall back to Japanese; full-string coverage remains outstanding.
- Verified the beacon recipe and both emerald-block packing and unpacking recipes.
- Improved armor hotbar icon aliases and fallback glyphs.

Validation: `bash scripts/qa-0.3.7.sh` and `bash scripts/validate.sh`. The legacy `scripts/feature-smoke.js` still reports 10 older assertions outside this patch; browser interaction and door appearance need interactive visual verification.

## 0.3.8 — Portals, dimension persistence and survival systems

- Added a seed-keyed IndexedDB store for Overworld/Nether block maps, generated-structure markers, chest contents, spawner egg assignments and player position. Dimension data autosaves every five seconds and on page hide; loading restores the last active dimension.
- Removed the pause-menu/B-key dimension shortcut. Nether travel is now portal-based: a 5×4 obsidian frame with a 3×2 interior is ignited with flint and steel. Portal crossings create a safe paired return portal so the player is not stranded.
- Nether fortress structures now contain Blaze spawners with an embedded Blaze spawn-egg assignment. Spawners activate near the player and spawn Blazes on a cooldown; ambient Nether waves no longer spawn Blazes away from fortresses.
- Added a physical Ender Pearl projectile and landing teleport. Endermen now always drop one pearl.
- Furnace smelting now completes after 10 seconds rather than instantly.
- Hotbar tools show durability bars; armor slots show durability bars. Mining, attacks and incoming damage consume durability and depleted gear breaks.
- Creeper fuse is 1.5 seconds. Starvation damage remains active at zero hunger.
- Expanded villager name variety and blended deep-ocean terrain into coastal height bands to reduce abrupt biome-height walls.
- Added a dedicated 16×16 Blaze-spawner texture and retained block-to-item / item-to-block packing recipes, including diamond, emerald, lapis and redstone.

Validation: `bash scripts/qa-0.3.8.sh` and `bash scripts/validate.sh`. These are static and source-level checks; live browser traversal, long-session IndexedDB quota behavior, and mobile rendering still require interactive verification.


## 0.3.9 — Flexible portal frames, placement and localization

- Portal ignition now detects rectangular frames built from any solid block material, using the face normal of the clicked frame block.
- Placement collision checks use the player body bounds rather than the former oversized horizontal exclusion, improving block placement while jumping.
- Beacon and anvil placement are allowed; anvil is included in the creative block catalogue.
- Door panels use a shallow 3D panel to avoid the thin-plane underside artefact.
- Added localized item-name catalogs and UI labels for Japanese, English and Simplified Chinese, and connected item labels in the creative catalogue and crafting inventory to localization keys.
- Corrected hotbar durability tooltip ordering so durability remains visible alongside item counts.

Static checks do not certify full browser gameplay. Legacy feature smoke tests are tracked separately and must all be resolved before claiming full success.

## 0.3.10 — Sound update

- Portal ignition now accepts only a complete obsidian frame (minimum outer dimensions 4×5, maximum 23×23); arbitrary solid-block frames are rejected.
- Beacon use opens the effect-selection panel, and selected effects are persisted per world seed until death clears them.
- Door panel geometry now spans exactly two blocks from the floor to the top of the upper half.
- Added a developer-only screenshot API without any gameplay UI: `await window.kaniDevScreenshot(0)` downloads `v0.3.10-0.png`; use another integer for another suffix.
- Added optional 6-face 360-degree title panorama loading from `assets/panorama/0.png` through `5.png`. The six image files are intentionally not included and can be added later.
- Re-mastered 86 creature/block WAV clips with gentle filtering and dynamic-range control; block placement now selects wood, metal, glass, sand, gravel, foliage, dirt, or stone impacts by material. No oscillator-generated beep sounds are used.

Validation: `bash scripts/qa-0.3.10.sh` and `bash scripts/validate.sh` pass. Browser interaction and visual verification are not claimed in this build environment.
