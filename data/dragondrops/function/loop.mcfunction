# MadCat | dragondrops:loop
# Run the defeat sequence once per tick while a killer is in the End

execute as @a[scores={EDK.detect=1..},limit=1] at @s if dimension minecraft:the_end run function dragondrops:defeated
