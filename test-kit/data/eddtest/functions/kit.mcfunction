# MadCat | eddtest:kit
# Creative verification gear for Ender Dragon Drops (1.20.1 NBT give)
# Not shipped in the release zip. Requires cheats / creative.

# Portal brush: right-click to turn the aimed block into end_portal (paint a 3x3)
give @s minecraft:carrot_on_a_stick{eddtest:{portal_brush:1b},display:{Name:'{"text":"End Portal Brush","italic":false,"color":"light_purple"}',Lore:['{"text":"Right-click a block to turn it into end_portal.","color":"gray","italic":false}','{"text":"Paint a 3x3, then walk in.","color":"gray","italic":false}']},Enchantments:[{id:"minecraft:unbreaking",lvl:1s}],HideFlags:1} 1

# One-shot bow: Power 255 + Infinity (destroy end crystals first; they heal the dragon)
give @s minecraft:bow{display:{Name:'{"text":"Dragon Slayer","italic":false,"color":"light_purple"}',Lore:['{"text":"Test kit — Power 255. Clear crystals first.","color":"gray","italic":false}']},Enchantments:[{id:"minecraft:power",lvl:255s},{id:"minecraft:infinity",lvl:1s},{id:"minecraft:unbreaking",lvl:3s}]} 1
give @s minecraft:arrow 1

# Respawn the dragon: place one crystal on each side of the exit portal (four total)
give @s minecraft:end_crystal 16

tellraw @s [{"text":"EDD test kit:","bold":true,"color":"light_purple"},{"text":" End Portal Brush, Dragon Slayer bow, 16 end crystals.","color":"gray"}]
tellraw @s [{"text":"1. ","color":"gray"},{"text":"Right-click blocks with the brush to paint a 3x3 end_portal, then walk in.","color":"white"}]
tellraw @s [{"text":"2. ","color":"gray"},{"text":"/function eddtest:clear_crystals","color":"aqua"},{"text":" then shoot the dragon with the bow.","color":"white"}]
tellraw @s [{"text":"3. ","color":"gray"},{"text":"Watch for egg + slow-falling Elytra on the exit portal (~5s).","color":"white"}]
tellraw @s [{"text":"4. ","color":"gray"},{"text":"Place 4 end crystals on the exit portal rim to fight again.","color":"white"}]
tellraw @s [{"text":"Replay defeat sequence: ","color":"gray"},{"text":"/function eddtest:replay_defeat","color":"aqua"},{"text":" (in the End, at the exit portal)","color":"dark_gray"}]
