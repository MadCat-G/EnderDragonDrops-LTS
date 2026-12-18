# Changelog

## 3.0.1

- Install/uninstall banners and README include Report a problem → GitHub Issues

## 3.0.0

- First LTS release for Minecraft 26.4 (successor to EnderDragonDropsV2)
- Supports Minecraft **1.21.11–26.4** (`min_format` 94, `max_format` 129)
- Singular data pack folders, GitHub-only install banner
- Fix animation timer running once per killer (now once per tick)
- Select the portal detector by tag instead of CustomName; Elytra uses `count`
- Replace Dimension NBT check with `if dimension minecraft:the_end`
- Elytra slow-falls with `Motion` (smooth client interp), white dust, 2s expand particles
- Sounds: evoker on egg, illusioner every 3s while falling, bell on expand
- Fountain ready: clear egg under detector then single `~-4` portal check; `destroy` keeps old egg falling
- Land via detector stand Y marker; tag Elytra by item id after `destroy`
