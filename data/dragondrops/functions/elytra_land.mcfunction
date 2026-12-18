# MadCat | dragondrops:elytra_land
# End the fall; sit on the detector stand (surface marker); then 2s expand particles.
# Keep NoGravity until the particle window ends so a missed snap cannot void the item.

tag @s remove EDD.elytra.fall
tag @s add EDD.elytra.landed
scoreboard players set @s EDD.elytra 0

# Snap to the stand marker (parked on the egg after detect → place)
execute at @e[type=armor_stand,tag=EDD.detector,tag=EDD.ready,limit=1] run tp @s ~ ~0.4 ~
data merge entity @s {NoGravity:1b,Motion:[0.0d,0.0d,0.0d],PickupDelay:40}
# Expand cue from the stand
execute at @e[type=armor_stand,tag=EDD.detector,tag=EDD.ready,limit=1] run playsound minecraft:block.bell.resonate master @a ~ ~ ~ 1 1 1
