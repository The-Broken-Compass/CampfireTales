local _, CT = ...
-- Forever edition only: Factions packs that only Forever ships, and Forever's
-- wording where a shared pack differs. See ForeverData.lua.
local add,after,replace=CT.addWorldPack,CT.foreverAfter,CT.foreverReplace

add("Factions","horde","Horde","Horde territories","Player faction",false,
    "The Fire Kept for Absent Friends",[=[An old veteran's tale tells of a campfire that refused to die during a terrible storm. Every time the wood sank, a new log appeared. In the morning there were footprints around the fire belonging to companions who had never returned from war. The veteran offered thanks and carried a spark onward.]=],
    "The Greatest Horde Potluck",[=[Four friends argued which homeland's food was strongest. One brought spiced meat, another herbal tea, a third something unidentifiable and the fourth extra bread. They finished the feast and voted for the bread, which had saved everyone from their own ambition.]=],
    "A Meeting of New Neighbors",[=[Word has it a few merchants are planning a meal for newcomers, including Skyborne far from Zephras. They're short of storytellers and chairs, though the cook insists there's plenty of room on the ground.]=])
replace()

add("Factions","azeroth-commerce","Azeroth Commerce Authority","Redridge Mountains","Reputation faction",false,
    "The Ledger that Balanced Itself",[=[A clerk found a ledger that wrote a new line whenever an unpaid debt was mentioned. The ink dried into the shape of a hand. He tore out the worst page; the next morning the entire account had been balanced with a payment from a name he could not find anywhere.]=],
    "The Merchant's Most Official Stamp",[=[A clerk stamped the same receipt so many times that the words became unreadable. He stamped a second sheet approving the first stamp. A colleague resolved the problem by finding the original parcel and asking its owner.]=],
    "A Traveling Merchant's Association",[=[Two traders near Three Corners disagree over a returned crate and a strangely dated receipt. They're asking around for someone who knows a proper waybill before the dispute spoils their next deal.]=])
after("factions-argent-dawn")

add("Factions","barkskin-burrow","Barkskin Burrow","Mount Hyjal","Forever reputation faction",false,
    "The Empty Berry Basket",[=[A small basket in an old grove was found full every night, though the berry bushes nearby were bare. A visitor tried to carry it away; the next morning it sat beside the original tree. She left a fresh berry as thanks instead.]=],
    "The Most Expert Jam Taster",[=[A guest offered to judge several pots of jam. He sampled each so thoroughly that nothing remained for the judges. The cooks named him the most thorough judge they had ever hosted and assigned him to gather the next batch.]=],
    "A Small Grove's Recipe Swap",[=[A traveler near Hyjal says some folk of Barkskin Burrow are fond of recipes that travel well. A cook hopes to trade a jar of preserves for advice about berries and a story from the mountain.]=])
after("factions-azeroth-commerce")

add("Factions","bolderok","Bolder'ok Clan","Riverglades","Forever reputation faction",false,
    "The Shadow of the Forgotten Camp",[=[An old Riverglades tale describes a warrior who returned to a camp after everyone had moved away. He saw the shape of a guard beside his fire, gripping an old weapon. The figure saluted, then vanished into sparks. The traveler left a fresh log for those who might return.]=],
    "The Warrior's Indestructible Tent",[=[A clan warrior proudly declared his tent could withstand any wind. A gentle breeze carried it into the river, still perfectly intact. His companions agreed the boast was technically true, although the tent was now a canoe.]=],
    "A Clansman's Traveling Keepsake",[=[A caravan hand found a small carved keepsake with a worn orcish motif. He hopes someone familiar with the Bolder'ok will recognize its pattern before he sends it on the wrong road.]=])
after("factions-bloodsail")

add("Factions","brotherhood-horse","Brotherhood of the Horse","Riverglades","Forever reputation faction",false,
    "The Rider without a Horse",[=[A traveler heard hoofbeats beside a crumbling roadside wall. A knightly silhouette appeared in the mist, carrying a bridle that hung empty. It paused at an old milestone, bowed, and vanished. The ground held the tracks of a horse alone.]=],
    "The Knight and the Unruly Saddle",[=[A young rider boasted that a properly fitted saddle never slipped. His saddle slid off the practice horse, taking the knight's cloak with it. His teacher advised maintaining confidence in the horse rather than the equipment.]=],
    "A Rider's Repair Request",[=[A weathered saddle strap bearing a knightly motif needs repair, or so a traveler says. A leatherworker familiar with old riding gear might recognize the pattern or know a rider who would put it to use.]=])
after("factions-brood-nozdormu")

add("Factions","cenarion-scouts","Cenarion Scouts","Azeroth","Reputation group (activity uncertain)",false,
    "The Green Ribbon on the Tree",[=[A scout tied a ribbon to a branch and later found it tied to the inside of her tent. Nobody had entered. She decided to change her route before attempting to explain the forest's apparent sense of humor.]=],
    "The Scout's Extremely Detailed Report",[=[A scout recorded every pebble along a path until his report outweighed his rations. His companion added a single useful line: "The road is clear." The two began sharing responsibility for maps.]=],
    "An Old Scout's Notes",[=[The words Cenarion Scouts appear on the corner of a damaged field journal, according to a bookseller. The other markings could be trail signs or ordinary notes; he would value a scout's opinion.]=])
after("factions-cenarion-circle")

add("Factions","darkspear-raiders","Darkspear Raiders","Darkspear Islands","Forever battleground faction",false,
    "The Drumbeat across the Water",[=[A sailor heard a distant beat crossing quiet water. He answered on the side of his boat. The beat returned from directly beneath him, so he set down his drum and listened to the tide instead.]=],
    "The Scout's Lost Signal Flag",[=[An enthusiastic raider-in-training waved an elaborate signal flag upside down. His companion interpreted it as a request for lunch. They improved their signal practice considerably after discovering how much an incorrect signal could accomplish.]=],
    "A Signal-Story Exchange",[=[A sailor says a strip of colored cloth found near a coastal camp looks like a signal flag. He would like to compare notes with someone who knows the islands, but admits it could be nothing more than a torn shirt.]=])
after("factions-darkmoon")

add("Factions","durotar-supply","Durotar Supply and Logistics","The Barrens","Reputation faction",false,
    "The Delivery that Kept Returning",[=[A courier delivered a crate to the wrong address and found it back on his cart every morning. Inside was always a new slip bearing the same name. He finally read the name aloud and heard a quiet sigh behind the wagon.]=],
    "The Perfectly Organized Supply Cart",[=[A logistics clerk labeled every crate with meticulous care. One label read "labels," and the cart carried nothing but spare labels. The clerk traded them to his colleagues for actual provisions.]=],
    "A Caravan Account in Need of Sorting",[=[A quartermaster claims a shipment arrived with twice the expected bowls and no spoons. The merchant wants a careful reader to compare the list before he starts ordering both in excessive quantities.]=])
after("factions-darkspear-trolls")

add("Factions","earthen-ring","Earthen Ring","Kalimdor","Forever reputation faction",false,
    "The Fire that Waited",[=[A shaman found an ember burning within cold stone. A voice asked her to feed it, but the air around it grew still. She waited through the night without making an offering. At dawn it cooled, leaving her with a reminder that not every voice deserved trust.]=],
    "The Stone's Excellent Response",[=[A student asked a stone for advice and waited patiently. His companion asked whether the stone had been informed that a reply was expected. The student laughed, sat down, and admitted that perhaps listening was more useful than demanding answers.]=],
    "A Gathering of Elemental Traditions",[=[An old traveler hopes to hear how shamans from different homelands describe the elements. A student is bringing a collection of questions, though she has promised to listen to the answers before asking the next one.]=])
replace()

add("Factions","guardians-hyjal","Guardians of Hyjal","Mount Hyjal","Forever reputation faction",false,
    "The Seed Beneath the Ash",[=[A pilgrim found a green shoot among ashes and dreamed of a voice guarding it from a great shadow. She woke with a clean patch of soil beside her tent. Instead of claiming a miracle, she marked the spot so that no traveler would trample it.]=],
    "The Guardians' Enormous Watering Can",[=[An enthusiastic volunteer brought a watering can so large that it required two companions to carry. They watered one plant, spilled the rest on their boots, and agreed that ordinary cups were quite effective.]=],
    "A Pilgrim's Grove Project",[=[A pilgrim wants to plant a small memorial garden near a safe camp on the mountain. She's asking travelers for hardy-seed suggestions and stories of renewal, and will welcome anyone who knows how to keep a plant alive.]=])
replace()

add("Factions","high-order","High Order","Zephras Isle / Dalaran","Forever Skyborne faction",false,
    "The Empty Arcane Ring",[=[A young Skyborne drew a circle of chalk beside a pylon model and slept. When she woke, the circle held an unfamiliar pattern of tiny footprints. She erased the marks and spent the day with her mentor, wondering whether the pattern was a warning or merely a dream.]=],
    "The Pylon Model and the Tea",[=[A student displayed a sophisticated model that projected a beam toward the nearest available crystal. It found the sugar in her tea instead. The class recorded a promising new technique for sweetening drinks and postponed its more serious ambitions.]=],
    "An Exchange of Family Formulae",[=[A Skyborne scholar is collecting old household diagrams from families scattered after Zephras. She hopes a familiar hand or annotation might help reunite a few friends rather than solve every mystery of the island.]=])
after("factions-guardians-hyjal")

add("Factions","kirin-tor","Kirin Tor","Dalaran","Forever reputation faction",false,
    "The Book that Corrected Its Reader",[=[A student read an old spellbook aloud. The words changed every time he mispronounced one, then began correcting his private thoughts. He closed the volume and requested a tutor who was less interested in his conscience.]=],
    "The Mage's Traveling Teaspoon",[=[An apprentice attempted to summon a teaspoon from across the room. It appeared in his mentor's sleeve. His next attempt produced a very surprised mentor beside the empty teacup. He was assigned a lesson in careful targeting.]=],
    "A Correspondence of Cautious Scholars",[=[A mage says an old acquaintance in Dalaran left a parcel of classroom notes without a return address. She wonders whether another student recognizes the shorthand, which her non-magical friends insist resembles a shopping list.]=])
replace()

add("Factions","morogai","Moro'gai","Azeroth","Listed name (setting uncertain)",false,
    "The Word on the Blank Page",[=[A collector found a scrap inscribed with a single unfamiliar word. Each time he copied it, a different letter smudged. He placed the scrap in his journal as a mystery and refused to claim that it meant anything he could not prove.]=],
    "The Scholar's Very Confident Guess",[=[Three scholars encountered an unfamiliar name. One declared it a person, one a place and one a mistranslated grocery list. They agreed to ask someone who actually knew before publishing a fourth theory.]=],
    "An Unexplained Name",[=[The name Moro'gai appears on a torn slip in a collector's papers. Nobody who has examined it can agree whether the remaining marks are letters or a stain. The collector is paying for patience, not certainty.]=])
after("factions-magram")

add("Factions","nightclaw","Nightclaw Druids","Zephras Isle","Forever reputation faction",false,
    "The Claw Mark on the Dream Door",[=[A dreamer saw narrow claw marks appear upon the bark of a tree. Each morning the marks were one step closer to the place where she slept. She listened to the forest, confessed her uncertainty to a mentor, and left the mystery unresolved.]=],
    "The Squirrel's Druid Lesson",[=[A druid tried to teach a young squirrel to stay perfectly still during meditation. The squirrel failed spectacularly and ate her breakfast. She recorded an important lesson about the impossibility of teaching patience by keeping breakfast nearby.]=],
    "A Zephras Wildlife Storybook",[=[A former Zephras resident is making a little book of the animals remembered from home. A Nightclaw druid might recognize a sketch that the artist insists shows a squirrel, though everyone else sees a very peculiar fox.]=])
after("factions-morogai")

add("Factions","powderfuse-faction","Powderfuse","Powderfuse Port","Forever reputation faction",false,
    "The Candle That Lit the Fuse",[=[A dockside tinker found an extinguished fuse relighting itself each night, though no powder was attached. He cut it into small pieces. All the pieces glowed in unison until he dropped them into a bucket of water.]=],
    "The Workshop's Quiet Day",[=[A goblin announced a quiet day with no explosions. His apprentice rang a large bell every time nothing exploded. They abandoned the bell by noon and called the resulting silence an outstanding success.]=],
    "A Friendly Engineering Demonstration",[=[Port tinkers are said to be trading ideas for household gadgets. One merchant wants a cup that never spills on a moving ship. He's willing to pay a modest sum for a convincing drawing or a very funny failed demonstration.]=])
after("factions-nightclaw")

add("Factions","watchers","The Watchers","Mount Hyjal","Forever reputation faction",false,
    "The Watcher's Unspoken Name",[=[A warden found words carved into an empty prison door, one new word each morning. The last was a name she had refused to speak for years. She stopped reading the door and asked a fellow warden to share her next watch.]=],
    "The Silent Patrol's Squeaky Boot",[=[A novice warden resolved to make a completely silent patrol. One boot squeaked on every step. Her companion suggested carrying spare boots rather than casting suspicious looks at every shadow.]=],
    "Old Tales before the Descent",[=[Travelers bound for the mountain are seeking old warden tales about keeping vigil and remembering those in one's care. A historian who knows such stories might earn a warm place by their fire.]=])
after("factions-league-arathor")

add("Factions","theramore-force","Theramore Expeditionary Force","Darkspear Islands","Forever battleground faction",false,
    "The Lantern That Signaled Home",[=[A sailor saw a distant shore light flashing the pattern of his family's old signal. He knew his family lived far away. He followed the proper harbor lights instead, leaving the encounter as a story for another voyage.]=],
    "The Lieutenant's Nautical Vocabulary",[=[A lieutenant practiced giving impressive maritime orders. He accidentally told a deckhand to tie down breakfast. The deckhand lashed a loaf to the mast and waited for the next instruction.]=],
    "A Sailors' Evening of Signals",[=[A sailor is collecting old flag signals and outrageous stories of orders misheard at sea. Anyone who can teach him a clear signal for "bring more tea" may become his favorite shipmate.]=])
after("factions-watchers")

add("Factions","windshapers","Windshapers","Zephras Isle / Mulgore","Forever Skyborne faction",false,
    "The Song That Came Back Alone",[=[A Skyborne sang to a wind that had long been absent. From a distant doorway came only the last note, then silence. She waited, sang nothing more, and carried her unanswered question to friends who could help her bear it.]=],
    "The Windshaper's Runaway Ribbon",[=[A student attempted to demonstrate perfect awareness of the breeze. Her ceremonial ribbon escaped and wrapped itself around her mentor's hat. Both laughed; the mentor declared practical attention to one's surroundings a valuable lesson.]=],
    "A Circle for Missing Songs",[=[A Skyborne singer has lost a verse of an old greeting to the winds. She is hoping to meet other travelers who remember how their families sang it, even if all the versions differ.]=])
after("factions-wildhammer")

add("Factions","alaketh","Al'Aketh","Zephras Isle","Forever lore faction",false,
    "The Light in the Ruined Pylon",[=[A Skyborne dreamed of a distant pylon shining a color she did not recognize. A whisper told her to come alone. She woke, shared the dream with her companions, and refused to mistake fear for knowledge.]=],
    "The Cloaked Figure's Grand Entrance",[=[A mysterious figure attempted an impressive entrance through an enchanted doorway. His cloak caught on the latch, ruining the spectacle. A child asked if the dramatic pause meant he needed help.]=],
    "A Missing Islander's Memory",[=[A Skyborne traveler has only a fragmentary memory of an unsettling argument on Zephras. She hopes someone from home can help her remember the surrounding events before rumor hardens into certainty.]=])
after("factions-blackrock-clan")
