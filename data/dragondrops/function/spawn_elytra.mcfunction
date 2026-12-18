# MadCat | dragondrops:spawn_elytra
# Summon high above ~ for dramatic fall. Tags after summon (26.4 ignores Tags on item NBT).

scoreboard objectives add EDD.elytra dummy
summon minecraft:item ~ ~10 ~ {NoGravity:1b,PickupDelay:200,Item:{id:"minecraft:elytra",count:1}}
execute as @e[type=minecraft:item,distance=..12,limit=1,sort=nearest] run data merge entity @s {NoGravity:1b,PickupDelay:200}
execute as @e[type=minecraft:item,distance=..12,limit=1,sort=nearest] run tag @s add EDD.elytra
execute as @e[type=minecraft:item,distance=..12,limit=1,sort=nearest] run tag @s add EDD.elytra.fall
execute as @e[type=minecraft:item,tag=EDD.elytra.fall,limit=1,sort=nearest] run scoreboard players set @s EDD.elytra 0
