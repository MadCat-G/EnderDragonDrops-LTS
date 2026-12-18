# MadCat | dragondrops:elytra_fall
# Slow descent with white dust; on land, expand particles for 2s then stop.
# Fall ticks and land ticks both use EDD.elytra — only strip tags while landed
# (removing EDD.elytra during fall stops loop from calling this function).

# Ignore mistagged non-Elytra items
execute as @e[type=minecraft:item,tag=EDD.elytra,nbt=!{Item:{id:"minecraft:elytra"}}] run data merge entity @s {NoGravity:0b}
tag @e[type=minecraft:item,tag=EDD.elytra,nbt=!{Item:{id:"minecraft:elytra"}}] remove EDD.elytra.fall
tag @e[type=minecraft:item,tag=EDD.elytra,nbt=!{Item:{id:"minecraft:elytra"}}] remove EDD.elytra.landed
tag @e[type=minecraft:item,tag=EDD.elytra,nbt=!{Item:{id:"minecraft:elytra"}}] remove EDD.elytra

# Falling
scoreboard players add @e[type=minecraft:item,tag=EDD.elytra.fall] EDD.elytra 1
execute as @e[type=minecraft:item,tag=EDD.elytra.fall] at @s run particle minecraft:dust{color:[1.0,1.0,1.0],scale:1.2} ~ ~0.25 ~ 0.2 0.3 0.2 0 4 force
# Illusioner cast every 3s (60 ticks) while falling — from the stand so it stays audible
execute as @e[type=minecraft:item,tag=EDD.elytra.fall,scores={EDD.elytra=1}] at @e[type=armor_stand,tag=EDD.detector,tag=EDD.ready,limit=1] run playsound minecraft:entity.illusioner.cast_spell master @a ~ ~ ~ 1 1 1
execute as @e[type=minecraft:item,tag=EDD.elytra.fall,scores={EDD.elytra=61}] at @e[type=armor_stand,tag=EDD.detector,tag=EDD.ready,limit=1] run playsound minecraft:entity.illusioner.cast_spell master @a ~ ~ ~ 1 1 1
execute as @e[type=minecraft:item,tag=EDD.elytra.fall,scores={EDD.elytra=121}] at @e[type=armor_stand,tag=EDD.detector,tag=EDD.ready,limit=1] run playsound minecraft:entity.illusioner.cast_spell master @a ~ ~ ~ 1 1 1
execute as @e[type=minecraft:item,tag=EDD.elytra.fall,scores={EDD.elytra=181}] at @e[type=armor_stand,tag=EDD.detector,tag=EDD.ready,limit=1] run playsound minecraft:entity.illusioner.cast_spell master @a ~ ~ ~ 1 1 1
execute as @e[type=minecraft:item,tag=EDD.elytra.fall,scores={EDD.elytra=241}] at @e[type=armor_stand,tag=EDD.detector,tag=EDD.ready,limit=1] run playsound minecraft:entity.illusioner.cast_spell master @a ~ ~ ~ 1 1 1

# Land when Elytra Y reaches stand marker Y + 0.8 (EDD.landY stored at spawn)
execute as @e[type=minecraft:item,tag=EDD.elytra.fall,scores={EDD.elytra=20..}] store result score @s EDD.y run data get entity @s Pos[1] 100
execute as @e[type=minecraft:item,tag=EDD.elytra.fall,scores={EDD.elytra=20..}] if score @s EDD.y <= EDD.landY EDD.y at @s run function dragondrops:elytra_land
execute as @e[type=minecraft:item,tag=EDD.elytra.fall,scores={EDD.elytra=250..}] at @s run function dragondrops:elytra_land

# Motion (not tp) so the client interpolates smoothly instead of block-stepping
execute as @e[type=minecraft:item,tag=EDD.elytra.fall] run data merge entity @s {Motion:[0.0d,-0.04d,0.0d]}

# Landed: white particles expand for 40 ticks (2s), then stop
scoreboard players add @e[type=minecraft:item,tag=EDD.elytra.landed] EDD.elytra 1
execute as @e[type=minecraft:item,tag=EDD.elytra.landed,scores={EDD.elytra=0..9}] at @s run particle minecraft:dust{color:[1.0,1.0,1.0],scale:1.0} ~ ~0.2 ~ 0.25 0.15 0.25 0 6 force
execute as @e[type=minecraft:item,tag=EDD.elytra.landed,scores={EDD.elytra=10..19}] at @s run particle minecraft:dust{color:[1.0,1.0,1.0],scale:1.2} ~ ~0.25 ~ 0.55 0.25 0.55 0 10 force
execute as @e[type=minecraft:item,tag=EDD.elytra.landed,scores={EDD.elytra=20..29}] at @s run particle minecraft:dust{color:[1.0,1.0,1.0],scale:1.4} ~ ~0.3 ~ 0.95 0.35 0.95 0 14 force
execute as @e[type=minecraft:item,tag=EDD.elytra.landed,scores={EDD.elytra=30..39}] at @s run particle minecraft:dust{color:[1.0,1.0,1.0],scale:1.6} ~ ~0.35 ~ 1.5 0.45 1.5 0 18 force
execute as @e[type=minecraft:item,tag=EDD.elytra.landed,scores={EDD.elytra=40..}] run data merge entity @s {NoGravity:0b}
execute as @e[type=minecraft:item,tag=EDD.elytra.landed,scores={EDD.elytra=40..}] run tag @s remove EDD.elytra
execute as @e[type=minecraft:item,tag=EDD.elytra.landed,scores={EDD.elytra=40..}] run tag @s remove EDD.elytra.landed
