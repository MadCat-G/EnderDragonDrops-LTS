# MadCat | dragondrops:elytra_land
# Switch from fall to 2s of expanding grounded white particles

tag @s remove EDD.elytra.fall
tag @s add EDD.elytra.landed
scoreboard players set @s EDD.elytra 0
data merge entity @s {NoGravity:0b}
