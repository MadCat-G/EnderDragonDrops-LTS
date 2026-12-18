# MadCat | dragondrops:setup
# Install scoreboards and show the install banner

scoreboard objectives add EDK.detect minecraft.killed:minecraft.ender_dragon
scoreboard objectives add EDD.elytra dummy
scoreboard objectives add EDD.y dummy
scoreboard players set EDD.Anim.Time EDK.detect 700

tellraw @a [{"text":"Ender Dragon Drops","bold":true,"color":"light_purple"},{"text":" by ","color":"green"},{"text":"MadCat","bold":true,"color":"green","underlined":true,"clickEvent":{"action":"open_url","url":"https://github.com/MadCat-G/EnderDragonDrops-LTS"},"hoverEvent":{"action":"show_text","contents":"Open the pack on GitHub"}},{"text":" (Installed)","italic":true,"color":"green"}]
tellraw @a [{"text":"Report a problem","underlined":true,"color":"aqua","clickEvent":{"action":"open_url","url":"https://github.com/MadCat-G/EnderDragonDrops-LTS/issues"},"hoverEvent":{"action":"show_text","contents":"Open GitHub Issues for this pack"}}]
