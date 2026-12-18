# EDD test kit

Separate datapack for verifying [Ender Dragon Drops](https://github.com/MadCat-G/EnderDragonDrops-LTS). **Not** included in the release zip.

## Install

Copy or symlink this `test-kit` folder into the world’s `datapacks/` next to `EnderDragonDrops-mc26.4.zip` (or the pack folder), then `/reload`.

## Use

```
/function eddtest:kit
```

Gives:

| Item | Purpose |
|---|---|
| 12 end portal frames + 12 eyes of ender | Build a portal to the End |
| “Dragon Slayer” bow (Power 255, Infinity) + 1 arrow | Kill the dragon quickly after crystals are down |
| 16 end crystals | Respawn the dragon (4 on the exit portal rim per fight) |

The bow will not outpace healing if pillar crystals are still up. Clear them first (or `/kill @e[type=end_crystal]`).

Creative / cheats required. Do not use this kit on a survival server.
