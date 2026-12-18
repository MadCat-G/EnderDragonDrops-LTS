# MadCat | eddtest:clear_crystals
# Drop an arrow onto each End crystal (pillars). Run before placing rim crystals to respawn.

execute unless entity @e[type=minecraft:end_crystal,limit=1] run tellraw @s [{"text":"No end crystals to clear.","color":"gray"}]
execute if entity @e[type=minecraft:end_crystal,limit=1] run function eddtest:clear_crystals_run
