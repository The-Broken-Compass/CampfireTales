local _, CT = ...
-- Forever edition only: Raids packs that only Forever ships, and Forever's
-- wording where a shared pack differs. See ForeverData.lua.
local add,after,replace=CT.addWorldPack,CT.foreverAfter,CT.foreverReplace

add("Raids","barrow-deeps","Barrow Deeps","Mount Hyjal","Announced raid - December 9",false,
    "The Prisoner's Empty Footsteps",[=[An old wardens' legend tells of footsteps beneath the mountain that continued long after a prisoner was moved. The footsteps stopped outside each locked door, waiting. On the last night, the attendant heard a key turn from inside his own quarters. He had not brought the key home.]=],
    "The Warden's Spare Ring of Keys",[=[A novice keeper attached so many spare keys to her belt that she announced her arrival to every room in the prison. Her mentor gave her a little pouch. She promptly misplaced the pouch and had to ask the mentor to open her own cupboard.]=],
    "Pages for the Coming Descent",[=[Travelers preparing for the reopened depths are seeking old stories about wardens, confinement and the mountain's history. A historian or veteran who knows a tale might find eager listeners and a place by their fire.]=])
after("dungeons-shapers-terrace")

add("Raids","hyjal-summit","Hyjal Summit","Mount Hyjal","Announced raid - December 9",false,
    "The Echo in the Roots",[=[A pilgrim resting beneath a great root heard a battle far away, followed by a silence so complete she could not hear herself breathe. When the sound returned, a second heartbeat came from the ground. She bowed her head and left a candle for those who had fought before her.]=],
    "The Summit Tea Expedition",[=[A group of climbers planned to carry an entire tea service toward Hyjal. After arguing over who would carry the kettle, they drank their tea at the first campsite and declared the expedition complete. Nobody was eager to carry the table farther uphill.]=],
    "A Pilgrim's Memorial Request",[=[A pilgrim wants poems, memorials and accounts of rebuilding before the summit expedition. She's asking every traveler for the name of a companion who deserves to be remembered, and will accept a single line or a whole song.]=])
replace()

add("Raids","onyxia","Onyxia's Lair","Dustwallow Marsh","Announced raid - December 9",false,
    "The Shadow over the Marsh",[=[A swamp traveler saw a vast shadow move over the water, though the moon was hidden. Every bird fell silent. The shadow vanished behind distant trees, and a single hot breeze stirred his fire. He never claimed to have seen a dragon, but he moved his camp before finishing supper.]=],
    "The Very Fireproof Cake",[=[An enthusiastic cook baked a cake he described as resistant to dragonfire. It was so hard that even his companions' knives failed to cut it. He offered to sell it as a shield, and they demanded a refund for dinner instead.]=],
    "Stories before the Dragon Hunt",[=[An aspiring adventurer is seeking old tales of the black dragonflight and stories from the marsh. Before setting out toward the lair, he hopes experienced travelers will talk about what they feared, what they learned and what they wish they'd packed.]=])
replace()
