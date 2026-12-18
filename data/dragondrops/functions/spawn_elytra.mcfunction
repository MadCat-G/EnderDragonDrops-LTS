# MadCat | dragondrops:spawn_elytra
# Summon high above ~ for dramatic fall. Called as the detector stand.
# Tag only the new summon: player death Elytras on the ground are nearer and
# would steal sort=nearest by item id alone. Summon sets NoGravity:1b (entity
# NBT works; Tags on summon do not) — death drops do not have that.

scoreboard objectives add EDD.elytra dummy
scoreboard objectives add EDD.y dummy
execute store result score EDD.landY EDD.y run data get entity @s Pos[1] 100
scoreboard players add EDD.landY EDD.y 80

# Drop any leftover NoGravity Elytra from a failed run so it cannot be re-tagged
kill @e[type=minecraft:item,nbt={Item:{id:"minecraft:elytra"},NoGravity:1b},distance=..16]

summon minecraft:item ~ ~10 ~ {NoGravity:1b,PickupDelay:200,Item:{id:"minecraft:elytra",Count:1b}}
execute as @e[type=minecraft:item,nbt={Item:{id:"minecraft:elytra"},NoGravity:1b},distance=..16,limit=1,sort=nearest] run tag @s add EDD.elytra
execute as @e[type=minecraft:item,nbt={Item:{id:"minecraft:elytra"},NoGravity:1b},tag=EDD.elytra,distance=..16,limit=1] run tag @s add EDD.elytra.fall
execute as @e[type=minecraft:item,tag=EDD.elytra.fall,limit=1] run data merge entity @s {NoGravity:1b,PickupDelay:200}
execute as @e[type=minecraft:item,tag=EDD.elytra.fall,limit=1] run scoreboard players set @s EDD.elytra 0
