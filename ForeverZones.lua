local _, CT = ...
-- Forever edition only: Zones packs that only Forever ships, and Forever's
-- wording where a shared pack differs. See ForeverData.lua.
local add,after=CT.addWorldPack,CT.foreverAfter

add("Zones","riverglades","Riverglades","Riverglades","Eastern Kingdoms",false,
    "The Ferryman's Empty Fare",[=[A ferryman counted his passengers before pushing away from the riverbank. Halfway across, a voice behind him asked for the return fare. He counted again and found the same number of people, but one extra wet footprint on every plank. At the next landing, a copper coin lay on the seat.]=],
    "The Goblin's Waterproof Contract",[=[A trader promised his contract would survive any river crossing. A gust took it into the water, where the ink promptly washed away. He announced he had invented a document with an excellent memory for confidentiality. No customer bought a second one.]=],
    "A River Cargo in Dispute",[=[Merchants supposedly disagree about which landing received a small shipment of lamp oil. A courier, boatman or neutral negotiator could help compare waybills and piece together the route.]=])
after("zones-redridge")

add("Zones","shen-dralas","Shen'dralas","Shen'dralas","Kalimdor",false,
    "The Hall of the Unfinished Verse",[=[A traveler heard an exquisite song from an abandoned stone arch. Each time the singer reached the final note, the walls seemed to bow inward. She sang the note herself. From the dark beyond came an audience applauding with far too many hands.]=],
    "The Elven Scholar's Very Long Introduction",[=[An enthusiastic historian prepared a speech about an ancient carving. His companions ate supper, made tea, and packed their bedrolls before he reached the second sentence. He shortened the lecture considerably when they offered him a pastry for every ten words omitted.]=],
    "A Weathered Herbal Etching",[=[A traveler claims to have copied a worn design while passing through the region. It resembles interwoven leaves or script. A scholar, artisan or druid could offer interpretations.]=])
after("zones-winterspring")

add("Zones","zephras","Zephras Isle","Zephras Isle","Skyborne / both factions",false,
    "The Window That Opened into Silence",[=[An old Skyborne caretaker kept a window open long after the winds that once visited it fell silent. One evening it swung inward by itself. A voice from below asked her to finish an ancient greeting. She closed the window, but the voice continued from the tiny crystal resting on the sill.]=],
    "The Arcane Teapot",[=[A High Order student enchanted a teapot to pour without being lifted. It dutifully poured every drop into the nearest empty boot. A Windshaper friend offered to teach it better manners. They ultimately agreed that an ordinary kettle was an excellent invention.]=],
    "A Carrier's Little Wind Bell",[=[A former resident of Zephras hears that travelers are trading old household bells from the island. A Skyborne artisan might recognize one family's style, or use the search to meet other displaced kin. Its sound is not proof that an elemental spirit remains.]=])
after("zones-stonetalon")

add("Zones","darkspear-islands","Darkspear Islands","Darkspear Islands","Forever battleground region",false,
    "The Boat that Left No Wake",[=[A sailor saw an empty canoe glide between the islands against the tide. It left no wake, yet he heard a paddle strike the water. At dawn a dry paddle lay crosswise on his own boat, engraved with a name worn almost smooth.]=],
    "The Signal for Extra Supper",[=[A scout accidentally waved the wrong flag while testing maritime signals. Three companions arrived carrying supper instead of equipment. The scout insisted the signal had been a perfectly successful request for reinforcements of a different sort.]=],
    "A Sailor's Knotted Cord",[=[A traveler on the coast says an old knotted cord has three patterns that look like little waves. A sailor might explain whether it was practical navigation, decoration, or a reminder of home.]=])
after("zones-warsong-gulch")
