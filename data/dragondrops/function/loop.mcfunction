# MadCat | dragondrops:loop
# Defeat sequence while a killer is in the End; always tick falling Elytra

execute as @a[scores={EDK.detect=1..},limit=1] at @s if dimension minecraft:the_end run function dragondrops:defeated
execute if entity @e[type=minecraft:item,tag=EDD.elytra.fall,limit=1] run function dragondrops:elytra_fall
execute if entity @e[type=minecraft:item,tag=EDD.elytra.landed,limit=1] run function dragondrops:elytra_fall
