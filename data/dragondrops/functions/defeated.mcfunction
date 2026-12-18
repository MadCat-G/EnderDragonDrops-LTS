# MadCat | dragondrops:defeated
# Place a dragon egg and Elytra on the exit portal after a kill

# One silent detector stand at the portal column
execute unless entity @e[type=armor_stand,tag=EDD.detector,limit=1] run summon minecraft:armor_stand 0 128 0 {Tags:["EDD.detector"],Invisible:1b,Invulnerable:1b,Silent:1b,Small:1b}
execute as @e[type=armor_stand,tag=EDD.detector,tag=!EDD.landed,nbt={OnGround:1b}] run tag @s add EDD.landed
scoreboard players add EDD.Anim EDK.detect 1

# If we landed on a previous egg, knock it down and fall to fountain height
execute as @e[type=armor_stand,tag=EDD.landed,tag=!EDD.ready] at @s if block ~ ~-1 ~ minecraft:dragon_egg run setblock ~ ~-1 ~ air destroy
execute as @e[type=armor_stand,tag=EDD.landed,tag=!EDD.ready] at @s if block ~ ~-1 ~ minecraft:air run tag @s remove EDD.landed

# Fountain / exit portal check (always ~-4 once any egg under the stand is cleared)
execute as @e[type=armor_stand,tag=EDD.landed] at @s if block ~1 ~-4 ~ minecraft:end_portal run tag @s add EDD.ready

execute if score EDD.Anim EDK.detect matches 100 as @e[type=armor_stand,tag=EDD.ready] at @s run setblock ~ ~ ~ minecraft:dragon_egg destroy
execute if score EDD.Anim EDK.detect matches 100 as @e[type=armor_stand,tag=EDD.ready] at @s run playsound minecraft:entity.evoker.prepare_summon master @a ~ ~ ~ 1 0.8 1
execute if score EDD.Anim EDK.detect matches 100 as @e[type=armor_stand,tag=EDD.ready] at @s run tp @s ~ ~1 ~
execute if score EDD.Anim EDK.detect matches 100 as @e[type=armor_stand,tag=EDD.ready] at @s run function dragondrops:spawn_elytra
execute if score EDD.Anim EDK.detect matches 102 run tag @e[type=armor_stand,tag=EDD.ready] add EDD.done

execute as @e[type=armor_stand,tag=EDD.landed] at @s run particle minecraft:portal 0 ~-1 0 1 ~2 1 1 1200 force

# Clean up after the animation window (stand stays until then as Elytra land marker)
execute if score EDD.Anim EDK.detect >= EDD.Anim.Time EDK.detect if entity @e[type=armor_stand,tag=EDD.detector,tag=EDD.landed,tag=EDD.done] run scoreboard players set @a EDK.detect 0
execute if score EDD.Anim EDK.detect >= EDD.Anim.Time EDK.detect run kill @e[type=armor_stand,tag=EDD.detector,tag=EDD.landed,tag=EDD.done]
execute if score EDD.Anim EDK.detect >= EDD.Anim.Time EDK.detect run scoreboard players set EDD.Anim EDK.detect 0
