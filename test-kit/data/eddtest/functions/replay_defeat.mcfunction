# MadCat | eddtest:replay_defeat
# Reset and re-run the full dragondrops:defeated sequence (egg + Elytra + particles).
# Must be in the End with the exit portal already present. (No /return on 1.20.1.)

execute unless dimension minecraft:the_end run tellraw @s [{"text":"EDD test kit:","bold":true,"color":"light_purple"},{"text":" run this in the End (at the exit portal).","color":"red"}]
execute if dimension minecraft:the_end run function eddtest:replay_defeat_run
