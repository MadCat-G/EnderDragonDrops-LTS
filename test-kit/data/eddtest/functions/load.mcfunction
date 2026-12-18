# MadCat | eddtest:load
# Scoreboards for the test kit; gear is given by /function eddtest:kit

scoreboard objectives add eddtest.ray dummy

tellraw @a [{"text":"EDD test kit loaded. Run ","color":"gray"},{"text":"/function eddtest:kit","color":"aqua"},{"text":" for the dragon-slayer bow and end crystals.","color":"gray"}]
