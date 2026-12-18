# Changelog

## 3.0.0

- First LTS release for Minecraft 26.4 (successor to EnderDragonDropsV2)
- Supports Minecraft **1.21.11–26.4** (`min_format` 94, `max_format` 129)
- Singular data pack folders, GitHub-only install banner
- Fix animation timer running once per killer (now once per tick)
- Select the portal detector by tag instead of CustomName; Elytra uses `count`
- Replace Dimension NBT check with `if dimension minecraft:the_end`
- Elytra spawns with a slow fall and white particles (expand for 2s after landing, then stop)
