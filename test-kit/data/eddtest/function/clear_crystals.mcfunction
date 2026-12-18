# MadCat | eddtest:clear_crystals
# Drop an arrow onto each End crystal (pillars). Run before placing rim crystals to respawn.

execute unless entity @e[type=minecraft:end_crystal,limit=1] run tellraw @s [{text:"No end crystals to clear.",color:"gray"}]
execute unless entity @e[type=minecraft:end_crystal,limit=1] run return 0

scoreboard players set #eddtest eddtest.ray 0
execute as @e[type=minecraft:end_crystal] run scoreboard players add #eddtest eddtest.ray 1
execute as @e[type=minecraft:end_crystal] at @s run summon minecraft:arrow ~ ~8 ~ {Motion:[0.0d,-3.0d,0.0d],damage:5.0d,pickup:0b,Tags:["eddtest.crystal_shot"]}

tellraw @s [{text:"EDD test kit:",bold:true,color:"light_purple"},{text:" shot arrows at ",color:"gray"},{score:{name:"#eddtest",objective:"eddtest.ray"},color:"aqua"},{text:" crystal(s).",color:"gray"}]
