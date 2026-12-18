# MadCat | eddtest:clear_crystals_run

scoreboard players set #eddtest eddtest.ray 0
execute as @e[type=minecraft:end_crystal] run scoreboard players add #eddtest eddtest.ray 1
execute as @e[type=minecraft:end_crystal] at @s run summon minecraft:arrow ~ ~8 ~ {Motion:[0.0d,-3.0d,0.0d],damage:5.0d,pickup:0b,Tags:["eddtest.crystal_shot"]}
tellraw @s [{"text":"EDD test kit:","bold":true,"color":"light_purple"},{"text":" shot arrows at ","color":"gray"},{"score":{"name":"#eddtest","objective":"eddtest.ray"},"color":"aqua"},{"text":" crystal(s).","color":"gray"}]
