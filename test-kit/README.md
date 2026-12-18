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
| End Portal Brush (carrot on a stick) | Right-click a block to `setblock` it to `end_portal`. Paint a 3×3 and walk in. |
| “Dragon Slayer” bow (Power 255, Infinity) + 1 arrow | Kill the dragon quickly after crystals are down |
| 16 end crystals | Respawn the dragon (4 on the exit portal rim per fight) |

The brush replaces frame/eye building — flat worlds and creative tests do not need a real frame ring.

Replay the **full** defeat sequence (detector → egg → slow Elytra → portal particles). Stand in the End near the exit portal:

```
/function eddtest:replay_defeat
```

That sets `EDK.detect` and resets `EDD.Anim` so `dragondrops:loop` runs `defeated` the same way as a real kill.

Clear pillar crystals before shooting the dragon:

```
/function eddtest:clear_crystals
```

That summons a falling arrow above each `end_crystal`. Those arrows clear `iron_bars` in a 3×3×3 as they fall so caged pillar crystals still get hit. Do **not** run it after you place the four rim crystals to respawn the dragon.

Creative / cheats / op required. Do not use this kit on a survival server.
