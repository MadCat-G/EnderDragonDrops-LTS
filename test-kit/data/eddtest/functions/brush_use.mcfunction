# MadCat | eddtest:brush_use
# Start a short ray from the player's eyes when the portal brush is used (1.20.1 NBT)

execute if entity @s[nbt={SelectedItem:{id:"minecraft:carrot_on_a_stick",tag:{eddtest:{portal_brush:1b}}}}] run function eddtest:brush_use_run
