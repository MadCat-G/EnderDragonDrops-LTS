# MadCat | dragondrops:spawn_elytra
# Summon high above ~ for dramatic fall. Tag by item id (not nearest item — setblock
# destroy can drop an egg that is closer and would steal the tags).
# Called as the detector stand; store its Y (+0.8 pad) as the land target.

scoreboard objectives add EDD.elytra dummy
scoreboard objectives add EDD.y dummy
execute store result score EDD.landY EDD.y run data get entity @s Pos[1] 100
scoreboard players add EDD.landY EDD.y 80

summon minecraft:item ~ ~10 ~ {NoGravity:1b,PickupDelay:200,Item:{id:"minecraft:elytra",count:1}}
execute as @e[type=minecraft:item,nbt={Item:{id:"minecraft:elytra"}},distance=..12,limit=1,sort=nearest] run data merge entity @s {NoGravity:1b,PickupDelay:200}
execute as @e[type=minecraft:item,nbt={Item:{id:"minecraft:elytra"}},distance=..12,limit=1,sort=nearest] run tag @s add EDD.elytra
execute as @e[type=minecraft:item,nbt={Item:{id:"minecraft:elytra"}},distance=..12,limit=1,sort=nearest] run tag @s add EDD.elytra.fall
execute as @e[type=minecraft:item,tag=EDD.elytra.fall,nbt={Item:{id:"minecraft:elytra"}},limit=1,sort=nearest] run scoreboard players set @s EDD.elytra 0
