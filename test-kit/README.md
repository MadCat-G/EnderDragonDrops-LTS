# EDD test kit (1.20.1)

Separate datapack for verifying Ender Dragon Drops on **Minecraft 1.20.1**. **Not** in the release zip.

## Install

Copy this `test-kit` folder into the world’s `datapacks/` next to `EnderDragonDrops-mc1.20.1.zip`, then `/reload`.

## Use

```
/function eddtest:kit
```

Gives Dragon Slayer bow, arrow, end crystals, portal frames/eyes.

```
/function eddtest:replay_defeat
```

Re-runs the defeat sequence (in the End at the exit portal).

```
/function eddtest:clear_crystals
```

Arrows at every end crystal (strips nearby iron bars as they fall).

The End Portal Brush from newer kit versions is not on 1.20.1 (item components). Use frames/eyes or creative `setblock` for portals.

Creative / cheats / op required.
