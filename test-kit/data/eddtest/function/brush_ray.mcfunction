# MadCat | eddtest:brush_ray
# Walk forward until a solid block; replace it with end_portal

execute unless block ~ ~ ~ #minecraft:replaceable run setblock ~ ~ ~ minecraft:end_portal
execute unless block ~ ~ ~ #minecraft:replaceable run return 0
scoreboard players remove #steps eddtest.ray 1
execute if score #steps eddtest.ray matches 1.. positioned ^ ^ ^0.25 run function eddtest:brush_ray
