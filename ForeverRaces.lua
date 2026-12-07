local _, CT = ...
-- Forever edition only: Races packs that only Forever ships, and Forever's
-- wording where a shared pack differs. See ForeverData.lua.
local add,after=CT.addWorldPack,CT.foreverAfter

add("Races","skyborne","Skyborne","Zephras Isle","Both factions",false,
    "The Voice Where the Wind Had Been",[=[A Skyborne heard an old familiar greeting when no breeze stirred the curtains. The voice asked for the childhood name she had never told anyone outside her family. She did not reply. At dawn the curtains were still motionless, but someone had tied them in the knot her grandmother had used.]=],
    "The Wind and the Whistling Kettle",[=[Two Skyborne debated whether a kettle's whistle was best explained by elemental tradition or arcane principles. A child removed it from the fire. The whistle stopped, and both scholars accused the child of prematurely ending their research.]=],
    "Two Versions of a Family Song",[=[A Skyborne musician reportedly knows a song in two versions, one remembered by High Order kin and one by Windshaper relatives. Other Skyborne may contribute verses or use the song as a gentle way to explore family disagreements.]=])
after("races-forsaken")
