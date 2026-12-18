# EDD test kit (1.20.1)

Separate datapack for verifying Ender Dragon Drops on **Minecraft 1.20.1**. **Not** in the release zip.

## Install

Copy this `test-kit` folder into the world’s `datapacks/` next to `EnderDragonDrops-mc1.20.1.zip`, then `/reload`.

## Use

```
/function eddtest:kit
```

| Item | Purpose |
|---|---|
| End Portal Brush (carrot on a stick) | Right-click a block to `setblock` it to `end_portal`. Paint a 3×3 and walk in. (NBT tag `eddtest.portal_brush`, not item components.) |
| “Dragon Slayer” bow (Power 255, Infinity) + 1 arrow | Kill the dragon quickly after crystals are down |
| 16 end crystals | Respawn the dragon (4 on the exit portal rim per fight) |

```
/function eddtest:replay_defeat
```

Re-runs the defeat sequence (in the End at the exit portal).

```
/function eddtest:clear_crystals
```

Arrows at every end crystal (strips nearby iron bars as they fall).

Creative / cheats / op required.
