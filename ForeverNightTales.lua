local _, CT = ...
-- Forever edition only: after-dark tales for Forever subjects. See ForeverData.lua.
local after=CT.foreverAfter
local function night(category,key,subject,location,context,title,body)
    CT.libraryPacks[#CT.libraryPacks+1]={category=category,key="night-"..key,
        name=subject,location=location,faction=context,entries={
            {"Tale","after-dark",title,"spooky, scary, long tale, horror",body,"Spooky"}
        }}
end

night("Dungeons","drowned","The Drowned City","Stranglethorn Vale","Forever dungeon","The Crew That Never Left the Tide",
[=[A merchant sailor told a story about a night spent sailing off the coast of Stranglethorn. A storm had passed, leaving the sea unnaturally still. From the dark water emerged the outline of old stones, lit from beneath by a cold green light.

His crewmate swore she heard music drift from between them.

The captain ordered the ship farther from shore, but one sailor dropped a little copper coin over the rail, hoping to learn how deep the water was. The coin struck something solid with a sound like a bell.

A different bell answered from below.

Every sailor on deck heard footsteps. There were too many for the size of the crew, and all seemed to be walking along the underside of the deck.

The captain gave orders in a calm voice until the wind rose again. The lights disappeared.

At sunrise they counted their provisions. Nothing was missing, except that the empty space reserved for a sailor who had drowned years earlier now contained a dry blanket and a copper coin.

The captain told his crew they could keep their own explanations.

He alone refused to touch the coin.]=])
after("night-scholomance")

night("Zones","zephras","Zephras Isle","Zephras Isle","Skyborne / both factions","The Last Wind at the Window",
[=[A Skyborne child was taught to greet the wind each morning. Even after the familiar air spirits vanished, he sat by his family's window and repeated the old greeting.

One morning the curtains moved.

A very quiet voice answered him, using the cadence his grandfather had taught him. Delighted, the child ran to fetch his mother.

When they returned, the curtains lay still. She asked him what the voice had said.

"It asked me to open the window."

She closed the shutters and stayed beside him until dusk. At midnight the voice returned, this time from behind the door. It told the child that his grandfather was waiting.

His mother spoke the ancient greeting herself.

The voice offered a reply, but its words were out of order. She asked it to remember the ending of the song.

Silence.

At sunrise she opened the shutters and let her child sit with her in the light. They sang the greeting together. No voice answered, and no wind came.

Years later the child traveled among both the High Order and the Windshapers, carrying the story with him. He always ended by saying the same thing: longing can teach us to listen, but it should never teach us to open every door.]=])
after("night-drowned")
