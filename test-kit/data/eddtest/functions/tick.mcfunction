# MadCat | eddtest:tick
# Crystal-shot arrows clearing iron bar cages (portal brush removed on 1.20.1)

execute as @e[type=minecraft:arrow,tag=eddtest.crystal_shot] at @s run fill ~-1 ~-1 ~-1 ~1 ~1 ~1 minecraft:air replace minecraft:iron_bars
