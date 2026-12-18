# MadCat | eddtest:tick
# Portal brush use + crystal-shot arrows clearing iron bar cages

execute as @a[scores={eddtest.use=1..}] at @s run function eddtest:brush_use
scoreboard players set @a eddtest.use 0

# Falling crystal arrows: strip iron_bars in their path so caged pillars still get hit
execute as @e[type=minecraft:arrow,tag=eddtest.crystal_shot] at @s run fill ~-1 ~-1 ~-1 ~1 ~1 ~1 minecraft:air replace minecraft:iron_bars
