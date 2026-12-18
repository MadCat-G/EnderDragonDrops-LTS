# MadCat | eddtest:replay_defeat
# Reset and re-run the full dragondrops:defeated sequence (egg + Elytra + particles).
# Must be in the End with the exit portal already present.

execute unless dimension minecraft:the_end run tellraw @s [{text:"EDD test kit:",bold:true,color:"light_purple"},{text:" run this in the End (at the exit portal).",color:"red"}]
execute unless dimension minecraft:the_end run return 0

# Clear a previous run
kill @e[type=minecraft:armor_stand,tag=EDD.detector]
kill @e[type=minecraft:item,tag=EDD.elytra]
scoreboard players set EDD.Anim EDK.detect 0
scoreboard players set EDD.Anim.Time EDK.detect 700

# Kick loop → defeated (same path as a real kill)
scoreboard players set @s EDK.detect 1

tellraw @s [{text:"EDD test kit:",bold:true,color:"light_purple"},{text:" replaying full defeat sequence — watch the exit portal.",color:"gray"}]
