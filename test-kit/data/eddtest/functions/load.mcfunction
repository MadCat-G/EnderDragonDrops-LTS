# MadCat | eddtest:load
# Scoreboards for the portal brush; gear is given by /function eddtest:kit

scoreboard objectives add eddtest.use minecraft.used:minecraft.carrot_on_a_stick
scoreboard objectives add eddtest.ray dummy

tellraw @a [{"text":"EDD test kit loaded. Run ","color":"gray"},{"text":"/function eddtest:kit","color":"aqua"},{"text":" for the portal brush, dragon-slayer bow and end crystals.","color":"gray"}]
