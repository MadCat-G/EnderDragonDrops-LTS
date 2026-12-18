# MadCat | dragondrops:uninstall
# Disable this pack and remove its scoreboard

datapack disable "file/EnderDragonDrops-mc1.20.1.zip"
scoreboard objectives remove EDK.detect
scoreboard objectives remove EDD.elytra
scoreboard objectives remove EDD.y
kill @e[type=minecraft:item,tag=EDD.elytra]

tellraw @a [{"text":"Ender Dragon Drops","bold":true,"color":"light_purple"},{"text":" by ","color":"green"},{"text":"MadCat","bold":true,"color":"green","underlined":true,"clickEvent":{"action":"open_url","url":"https://github.com/MadCat-G/EnderDragonDrops-LTS"},"hoverEvent":{"action":"show_text","contents":"Open the pack on GitHub"}},{"text":" (Uninstalled)","italic":true,"color":"green"}]
tellraw @a [{"text":"Report a problem","underlined":true,"color":"aqua","clickEvent":{"action":"open_url","url":"https://github.com/MadCat-G/EnderDragonDrops-LTS/issues"},"hoverEvent":{"action":"show_text","contents":"Open GitHub Issues for this pack"}}]
tellraw @a [{"text":"To install again use "},{"text":"/datapack enable","italic":true},{"text":" with this pack's zip name."}]
