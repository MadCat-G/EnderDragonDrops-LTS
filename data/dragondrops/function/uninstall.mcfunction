# MadCat | dragondrops:uninstall
# Disable this pack and remove its scoreboard

datapack disable "file/EnderDragonDrops-mc26.4.zip"
scoreboard objectives remove EDK.detect
scoreboard objectives remove EDD.elytra
scoreboard objectives remove EDD.y
kill @e[type=minecraft:item,tag=EDD.elytra]

tellraw @a [{text:"Ender Dragon Drops",bold:true,color:"light_purple"},{text:" by ",color:"green"},{text:"MadCat",bold:true,color:"green",underlined:true,click_event:{action:"open_url",url:"https://github.com/MadCat-G/EnderDragonDrops-LTS"},hover_event:{action:"show_text",value:"Open the pack on GitHub"}},{text:" (Uninstalled)",italic:true,color:"green"}]
tellraw @a [{text:"Report a problem",underlined:true,color:"aqua",click_event:{action:"open_url",url:"https://github.com/MadCat-G/EnderDragonDrops-LTS/issues"},hover_event:{action:"show_text",value:"Open GitHub Issues for this pack"}}]
tellraw @a [{text:"To install again use "},{text:"/datapack enable",italic:true},{text:" with this pack's zip name."}]
