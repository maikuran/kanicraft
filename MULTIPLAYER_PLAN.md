# Kanicraft multiplayer plan (post-0.3.4)

Multiplayer is intentionally not enabled by this 0.3.4 release. The current village AI, trading, beacon effects and local save system are client-side systems; simply broadcasting their visual state would allow duplicate trades and inconsistent inventories. The next multiplayer milestone should move authoritative state to the LAN host/server before adding public servers.

## Server-authoritative state

- World blocks and fluid state, including `waterlogged`, block changes, chunk revisions and player placement/mining validation.
- Player health, hunger, inventory, tool/armor durability, equipment, death and respawn-anchor coordinates.
- Villager identity, profession, home/work/church positions, schedule, prayer state, reputation, stock and trade transactions.
- Beacon mineral offerings and the resulting death-cleared buffs. The server validates mineral payment and applies effects once.
- Mob/entity health, drops, combat and Wither/Nether Star rewards.

## Network model

- Clients send intents (`place_block`, `break_block`, `trade_request`, `offer_beacon_mineral`, `use_bed`, `set_spawn_anchor`), never authoritative inventory or reward changes.
- The server validates distance, line of sight, required items, durability, game mode and cooldowns before committing a transaction.
- Chunk snapshots are sent on entry; subsequent changes use revisioned deltas. Reconnects request only missing revisions.
- Villagers are simulated on the server at a low fixed tick rate. Clients interpolate position and animation locally; prayer animation is derived from the replicated schedule state.
- Static structure layouts are generated deterministically from the world seed. The server stores each village's generated ID and structure version so two clients cannot generate duplicate villages.
- Beacon buffs and waterlogged flags are part of the authoritative save/chunk schema.

## Performance targets

- Do not send per-frame transforms. Send villager schedule/state changes and coarse movement snapshots at a bounded rate.
- Simulate only villagers in active chunks near players; pause distant village AI while preserving schedule time.
- Batch block deltas per chunk and cap snapshot size. Keep rendering, particles and interpolation client-side.
- Use stable entity IDs and server-side transaction IDs to prevent duplicate trades after packet retries.

## Compatibility

KAR v2 remains the local-world format. Multiplayer saves should add a server-side world revision and player IDs without changing the existing local region palette encoding. A migration step must preserve old KAR v1/v2 files.
