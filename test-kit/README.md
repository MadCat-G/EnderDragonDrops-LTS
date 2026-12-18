# EDD test kit (1.20.1)

Separate datapack for verifying Ender Dragon Drops on **Minecraft 1.20.1**. **Not** in the release zip.

## Install

Copy this `test-kit` folder into the world’s `datapacks/` next to `EnderDragonDrops-mc1.20.1.zip`, then `/reload`.

## Commands you run

Only these three (also printed on `/reload`):

| Command | What it does |
|---|---|
| `/function eddtest:kit` | Gives brush, bow, crystals |
| `/function eddtest:clear_crystals` | Arrows at pillar crystals (strips nearby iron bars) |
| `/function eddtest:replay_defeat` | Replays egg + Elytra (must be in the End) |

Everything else under `eddtest:` (`brush_use`, `*_run`, …) is internal — tick/brush call those for you.

| Item from `kit` | Purpose |
|---|---|
| End Portal Brush (carrot on a stick) | Right-click to paint `end_portal` (NBT tag, not components) |
| “Dragon Slayer” bow + arrow | Kill the dragon after crystals are down |
| 16 end crystals | Respawn (4 on the exit portal rim) |

Creative / cheats / op required.
