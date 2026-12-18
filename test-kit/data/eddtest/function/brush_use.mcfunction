# MadCat | eddtest:brush_use
# Start a short ray from the player's eyes when the portal brush is used

execute unless items entity @s weapon.mainhand minecraft:carrot_on_a_stick[minecraft:custom_data~{eddtest:{portal_brush:1b}}] run return 0
scoreboard players set #steps eddtest.ray 32
execute anchored eyes positioned ^ ^ ^0.25 run function eddtest:brush_ray
