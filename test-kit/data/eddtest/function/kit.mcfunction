# MadCat | eddtest:kit
# Creative verification gear for Ender Dragon Drops
# Not shipped in the release zip. Requires cheats / creative.

# End portal: 12 frames + 12 eyes (build a 3-per-side ring, place eyes to open)
give @s minecraft:end_portal_frame 12
give @s minecraft:ender_eye 12

# One-shot bow: Power 255 + Infinity (destroy end crystals first; they heal the dragon)
give @s minecraft:bow[minecraft:enchantments={"minecraft:power":255,"minecraft:infinity":1,"minecraft:unbreaking":3},minecraft:custom_name={text:"Dragon Slayer",italic:false,color:"light_purple"},minecraft:lore=[{text:"Test kit — Power 255. Clear crystals first.",color:"gray",italic:false}]] 1
give @s minecraft:arrow 1

# Respawn the dragon: place one crystal on each side of the exit portal (four total)
give @s minecraft:end_crystal 16

tellraw @s [{text:"EDD test kit:",bold:true,color:"light_purple"},{text:" frames + eyes (build portal), Dragon Slayer bow, 16 end crystals.",color:"gray"}]
tellraw @s [{text:"1. ",color:"gray"},{text:"Build an End portal and enter.",color:"white"}]
tellraw @s [{text:"2. ",color:"gray"},{text:"Destroy the pillar crystals, then shoot the dragon with the bow.",color:"white"}]
tellraw @s [{text:"3. ",color:"gray"},{text:"Watch for egg + Elytra on the exit portal (~5s).",color:"white"}]
tellraw @s [{text:"4. ",color:"gray"},{text:"Place 4 end crystals on the exit portal rim to fight again.",color:"white"}]
