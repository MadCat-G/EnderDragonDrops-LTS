# MadCat | eddtest:load
# Scoreboards for the portal brush; gear is given by /function eddtest:kit

scoreboard objectives add eddtest.use minecraft.used:minecraft.carrot_on_a_stick
scoreboard objectives add eddtest.ray dummy

tellraw @a [{"text":"EDD test kit loaded","bold":true,"color":"light_purple"},{"text":" — run only these:","color":"gray"}]
tellraw @a [{"text":"  /function eddtest:kit","color":"aqua"},{"text":" — brush, bow, crystals","color":"gray"}]
tellraw @a [{"text":"  /function eddtest:clear_crystals","color":"aqua"},{"text":" — clear pillar crystals","color":"gray"}]
tellraw @a [{"text":"  /function eddtest:replay_defeat","color":"aqua"},{"text":" — replay egg+Elytra (in the End)","color":"gray"}]
tellraw @a [{"text":"Other eddtest:* functions are internal (brush ray, *_run helpers).","italic":true,"color":"dark_gray"}]
