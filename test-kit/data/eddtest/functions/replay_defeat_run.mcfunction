# MadCat | eddtest:replay_defeat_run
# Body of replay_defeat (only called when already in the End)

kill @e[type=minecraft:armor_stand,tag=EDD.detector]
kill @e[type=minecraft:item,tag=EDD.elytra]
scoreboard players set EDD.Anim EDK.detect 0
scoreboard players set EDD.Anim.Time EDK.detect 700
scoreboard players set @s EDK.detect 1
tellraw @s [{"text":"EDD test kit:","bold":true,"color":"light_purple"},{"text":" replaying full defeat sequence — watch the exit portal.","color":"gray"}]
