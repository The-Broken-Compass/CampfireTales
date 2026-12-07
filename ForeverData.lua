local _, CT = ...
-- Forever edition only. CampfireTales_Camelot.toc loads the Forever*.lua
-- files after every shared Library*.lua file. Each one adds the packs that
-- only Forever ships, and Forever's own wording where a shared pack differs,
-- then puts the pack back where Forever 0.2.7 listed it so the catalogue
-- order and every starter ID stay the same. Library.lua clears the helpers.
local function indexOf(key)
    for i,pack in ipairs(CT.libraryPacks) do
        if pack.key==key then return i end
    end
end
-- Moves the pack added last to sit straight after the pack keyed afterKey.
function CT.foreverAfter(afterKey)
    local packs=CT.libraryPacks
    local pack=table.remove(packs)
    local at=assert(indexOf(afterKey),"Campfire Tales: no starter pack "..tostring(afterKey))
    table.insert(packs,at+1,pack)
end
-- Puts the pack added last in place of the shared pack with the same key.
function CT.foreverReplace()
    local packs=CT.libraryPacks
    local pack=table.remove(packs)
    packs[assert(indexOf(pack.key),"Campfire Tales: no shared starter pack "..pack.key)]=pack
end

local packs=CT.libraryPacks
local after=CT.foreverAfter

packs[#packs+1]=
    { key="zephras", name="Zephras Isle", faction="Skyborne / both factions", entries={
        {"Tale","windless-song","The Song in the Windless Hall","Skyborne, loss, wind",
[=[Before the silence, an old Skyborne musician sang by an open window, letting the breeze carry her voice over the edge of the island. She believed the returning wind brought the last notes of her song back to her.

Then the familiar winds grew quiet. She waited at the window until her voice became hoarse, but there was no answer.

One evening, a pupil sat beside her and sang the missing notes. Another joined them from the passage. Soon the halls echoed with a song that had once belonged to the open sky.

The musician never pretended that voices could replace the lost spirits. But neither did she turn away from her pupils.

When they left to seek answers of their own, each carried a portion of the song. Wherever they met afterward, they knew how to answer one another.]=]},
        {"Tale","two-lanterns","Two Lanterns against the Falling Dark","High Order, Windshapers, family",
[=[Two Skyborne siblings lived above a narrow stair. One studied the arcane arts and had begun shaping a little crystal to light the path. The other had learned songs and rites from those who honored the winds.

When the lamps failed, each insisted that the other's learning had been wasted.

Their neighbor called from below. An elderly traveler was stranded on the stair, unable to see the next step.

The arcanist held the crystal over the railing while the other descended to guide the traveler back. By the time they reached the house, both were too occupied with the rescue to finish their argument.

The siblings eventually took different roads away from home. Each carried a little lamp the other had helped make.

A Skyborne who tells this tale may disagree with its ending. Most agree that the traveler was grateful.]=]},
        {"Tale","kite-and-scholar","The Scholar and the Stubborn Kite","humor, arcane, ingenuity",
[=[A young Skyborne scholar decided to demonstrate her understanding of wind with a beautiful kite. She inscribed it with calculations, balanced every weight and made a very impressive speech about the forces that would lift it.

The kite refused to rise.

A child asked if he might try. He shortened a string, moved a little ribbon to the tail, and ran laughing along the path. The kite fluttered upward just far enough to snag upon a branch.

The scholar used a small spell to free it. Together they laughed, rebuilt the damaged tail and tried again.

When her teacher later asked for the results of the experiment, she presented all her calculations, including a final note: "The assistance of the practical-minded must not be underestimated."

The child demanded that his name also appear, preferably in very large letters.]=]},
        {"Rumor","pylon-sketch","A Sketch of an Old Pylon","Skyborne, arcane, research",
[=[A former island resident claims to have packed a sketch of an old pylon among their belongings before departing Zephras. A few of the annotations are smudged. They hope to compare it with family notes or another scholar's recollections; nobody has established that the drawing explains the island's troubles.]=]},
        {"Rumor","whistling-relic","The Trinket That Whistles","wind, artisan, mystery",
[=[A Skyborne traveler says a little wind chime from home sometimes gives a single note even in a still room. A mage might suspect a lingering enchantment; a Windshaper might suggest another explanation. The owner would welcome a conversation, not a promise that a spirit has returned.]=]},
        {"Rumor","family-list","Names on a Folded List","displacement, travel, reunion",
[=[A Skyborne newcomer is reportedly copying a list of acquaintances who left Zephras at different times. Some joined the Alliance, others the Horde, and several entries have only a familiar nickname. They hope other travelers can help identify missing friends without demanding anyone change their loyalties.]=]},
    }}
after("undercity")
