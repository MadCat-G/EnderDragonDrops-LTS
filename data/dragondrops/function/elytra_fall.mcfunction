# MadCat | dragondrops:elytra_fall
# Slow descent with white dust; on land, expand particles for 2s then stop

# Still falling
execute as @e[type=minecraft:item,tag=EDD.elytra.fall] at @s run particle minecraft:dust{color:[1.0,1.0,1.0],scale:1.2} ~ ~0.25 ~ 0.2 0.3 0.2 0 4 force
execute as @e[type=minecraft:item,tag=EDD.elytra.fall] at @s unless block ~ ~-0.15 ~ #minecraft:replaceable run function dragondrops:elytra_land
execute as @e[type=minecraft:item,tag=EDD.elytra.fall] at @s run tp @s ~ ~-0.04 ~

# Landed: white particles expand for 40 ticks (2s), then stop
scoreboard players add @e[type=minecraft:item,tag=EDD.elytra.landed] EDD.elytra 1
execute as @e[type=minecraft:item,tag=EDD.elytra.landed,scores={EDD.elytra=0..9}] at @s run particle minecraft:dust{color:[1.0,1.0,1.0],scale:1.0} ~ ~0.2 ~ 0.25 0.15 0.25 0 6 force
execute as @e[type=minecraft:item,tag=EDD.elytra.landed,scores={EDD.elytra=10..19}] at @s run particle minecraft:dust{color:[1.0,1.0,1.0],scale:1.2} ~ ~0.25 ~ 0.55 0.25 0.55 0 10 force
execute as @e[type=minecraft:item,tag=EDD.elytra.landed,scores={EDD.elytra=20..29}] at @s run particle minecraft:dust{color:[1.0,1.0,1.0],scale:1.4} ~ ~0.3 ~ 0.95 0.35 0.95 0 14 force
execute as @e[type=minecraft:item,tag=EDD.elytra.landed,scores={EDD.elytra=30..39}] at @s run particle minecraft:dust{color:[1.0,1.0,1.0],scale:1.6} ~ ~0.35 ~ 1.5 0.45 1.5 0 18 force
tag @e[type=minecraft:item,tag=EDD.elytra.landed,scores={EDD.elytra=40..}] remove EDD.elytra.landed
tag @e[type=minecraft:item,tag=EDD.elytra,scores={EDD.elytra=40..}] remove EDD.elytra
