local _, CT = ...
-- Forever edition only: Dungeons packs that only Forever ships, and Forever's
-- wording where a shared pack differs. See ForeverData.lua.
local add,after=CT.addWorldPack,CT.foreverAfter

add("Dungeons","hall-of-thanes","Hall of Thanes","Ironforge","Forever dungeon",false,
    "The Thane Who Turned His Head",[=[A tomb attendant once dreamed that an old monarch's statue watched him sweep the hall. In the dream he bowed, and the statue bowed back. When he woke, his broom lay carefully beside the tomb, and a stone hand that had always rested upon the king's knee had moved.]=],
    "A Toast to the Stone Kings",[=[A dwarf practiced an elaborate toast for his ancestors, only to discover the acoustics made every pause sound like an interruption. He shortened it to "To the kings!" A companion raised a mug and said the ancestors had finally approved of his restraint.]=],
    "The Unfinished Memorial Rubbing",[=[An antiquarian claims a charcoal rubbing from an old commemorative plaque has an incomplete line. A historian could help interpret the missing portion using known dwarven traditions.]=])
after("dungeons-ragefire")

add("Dungeons","ruins-lordaeron","Ruins of Lordaeron","Tirisfal Glades","Forever dungeon",false,
    "The Empty Royal Procession",[=[A salvager saw a ghostly procession cross an abandoned court above the Undercity. The first figures carried banners; the final one held an empty cradle. The procession stopped when he stepped into its path. From a dozen empty mouths came the same question: "Where is our home?"]=],
    "The King of Lost Umbrellas",[=[A scavenger discovered a ruined coat stand and pronounced it a royal artifact. He displayed it proudly until a companion hung a wet cloak on it. After careful examination, they concluded the kingdom had possessed remarkably sensible furniture.]=],
    "The Bent Household Seal",[=[A Forsaken salvager reports finding a battered wax stamp among old belongings. A former resident or historian might identify its family design. The salvager would rather return it than sell it.]=])
after("dungeons-hall-of-thanes")

add("Dungeons","excavation","Excavation Site: Wetlands","Wetlands","Forever dungeon",false,
    "The Stone Eye in the Mist",[=[A surveyor sketched a stone eye half buried in the mist. In each new sketch the eye had rotated toward him, though the carving itself seemed unchanged. His final page contained a drawing of his back, made from a viewpoint inside the ruin.]=],
    "The Archaeologist's Lunch Artifact",[=[An explorer labeled a perfectly ordinary lunch tin as an artifact after leaving it beside the dig equipment. Three colleagues wrote competing theories about its ancient purpose. Its owner ended the discussion by opening it and eating the sandwiches.]=],
    "A Disputed Set of Rubbings",[=[An antiquarian reportedly has fragmented sketches of geometric markings attributed to the Wetlands excavation. A scholar could compare styles and explain the difference between an illustration and a verified discovery.]=])
after("dungeons-gnomeregan")

add("Dungeons","dalaran","City of Dalaran","Alterac Mountains","Forever dungeon",false,
    "The Spell in the Closed Book",[=[A bookbinder near Dalaran heard a page turn inside a closed manuscript. Every morning the book described a different room, ending with the room where she slept. On the last page she found a neat illustration of hands reaching from the book's spine.]=],
    "The Polymorphed Hat Stand",[=[An apprentice boasted he could enchant household furnishings. The hat stand acquired a strong desire to wear hats, the shoes tried to hide, and his mentor asked whether he could enchant them to pay rent instead.]=],
    "A Misaddressed Arcane Parcel",[=[A courier says a parcel meant for a Dalaran scholar bears two conflicting addresses. A mage or scribe might identify the label's conventions and help design a harmless research correspondence.]=])
after("dungeons-excavation")

add("Dungeons","drowned-city","The Drowned City","Stranglethorn Vale","Forever dungeon",false,
    "The Bell Below the Waves",[=[A sailor heard a bell from beneath deep water, though the surrounding ships were silent. When the storm passed, he found an ancient-looking coin on the deck, still dripping. At night the coin rang softly whenever he brought it near a sleeping crewmate.]=],
    "The Pirate's Dry Treasure",[=[A pirate insisted that a glorious treasure chest recovered from a storm would make him rich. Inside was a bundle of soaking-wet socks. He sold the socks as genuine drowned treasure and earned just enough to buy a different chest.]=],
    "A Sketch of a Sunken Street",[=[A deckhand claims a traveler attempted to draw the outline of a risen ruin from the coast. Sailors and troll lore enthusiasts might compare the sketch; nobody can establish that it is an accurate map of the city.]=])
after("dungeons-uldaman")

add("Dungeons","kroldok","Krol'dok Stronghold","Riverglades","Forever dungeon",false,
    "The Chant beyond the Palisade",[=[An escaped captive once spoke of a chant from behind a stronghold wall that changed language every time a listener blinked. When he stopped his ears, he heard the chant inside his chest instead. He swore never to repeat the final syllable, even in a dream.]=],
    "The Ogre's Kitchen Inventory",[=[A merchant prepared an exact list of kitchen goods for an ogre's steward. The steward counted the inventory as one pot, two pots, more pots, and supper. The merchant accepted supper and quietly rewrote his invoice.]=],
    "A Traveler's Rough Charcoal Map",[=[A caravan hand says a crumpled sketch of paths near the stronghold has been circulating among merchants. A knowledgeable guide might compare its landmarks and organize a rescue discussion.]=])
after("dungeons-drowned-city")

add("Dungeons","alcaz","Alcaz Prison","Dustwallow Marsh","Forever dungeon",false,
    "The Cell with Two Shadows",[=[A fisherman claimed that he once saw a prison window flash with two shadows though only one figure stood there. Both silhouettes turned toward the sea. For the next week, the fisherman saw an extra shadow whenever he passed a barred window.]=],
    "The Guard's Very Fine Soup",[=[A former guard tried to improve prison soup by writing an impressive menu. His companions applauded the descriptions and left the soup untouched. He learned that seasoning works better when added to the pot.]=],
    "A Disputed Shipping Tag",[=[A boatman says a torn shipping tag was recovered from an island-bound crate. People disagree about its cargo. A courier or investigator could debate possible routes and motives.]=])
after("dungeons-blackrock-depths")

add("Dungeons","blackmaw","Blackmaw Hold","Azshara","Forever dungeon",false,
    "The Grove that Learned to Knock",[=[A traveler in a tale of the furbolg city rested beside a root. A knocking sound rose from it and moved into the wall, imitating the rhythm of her heartbeat. She sang a quiet song to steady herself. The knocking began to sing too.]=],
    "The Great Furbolg Honey Debate",[=[Two visitors disagreed over whether honey belonged in a stew. Their host put honey in one bowl, none in another, and ate both while the visitors argued. They praised the host's diplomacy and went without supper.]=],
    "An Unfamiliar Carved Paw Print",[=[A trader claims a wooden carving attributed to the region bears a complicated paw motif. A scholar or woodworker might compare patterns and ask respectful questions.]=])
after("dungeons-stratholme")

add("Dungeons","shapers-terrace","Shaper's Terrace","Un'Goro Crater","Forever dungeon",false,
    "The Crystal with a Second Sky",[=[A researcher held a crystal up to the sun and saw a different sky within it. A tiny figure in the reflection looked upward and raised its hand. When she lowered the crystal, an unfamiliar shadow remained beside her own.]=],
    "The Titan-Sized Measuring Tape",[=[An explorer proudly packed the longest measuring tape he could afford. It proved too short for the structure he wanted to measure and too long for his pack. He concluded the ancient builders had deliberately failed to accommodate modern luggage.]=],
    "A Weathered Geometric Sketch",[=[A traveler claims to possess a sketch of a complex shape copied near the Terrace. Engineers, mages and explorers could compare theories.]=])
after("dungeons-scholomance")
