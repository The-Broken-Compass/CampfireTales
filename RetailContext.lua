local _,CT=...
-- Retain compatible original entries verbatim except where context requires a new ID.
local historical={
    Cities={Darnassus="Before the burning of Teldrassil",Undercity="Older accounts of Undercity before the Battle for Lordaeron",Theramore="Before the destruction of Theramore"},
    Zones={Teldrassil="Before the burning of Teldrassil",["The Barrens"]="Before the Cataclysm divided the Barrens",["Stranglethorn Vale"]="Older accounts of Stranglethorn before the Cataclysm",["Alterac Mountains"]="Older accounts of Alterac",["Ruins of Gilneas"]="Before the reclamation of Gilneas"},
    Factions={["Kirin Tor"]="Older memories of the Kirin Tor and Dalaran"}
}
for _,pack in ipairs(CT.libraryPacks) do
    local label=historical[pack.category or "Cities"] and historical[pack.category or "Cities"][pack.name]
    if label then
        pack.faction="Historical: "..label
        for _,entry in ipairs(pack.entries) do
            if entry[1]=="Rumor" then
                entry[2]="retail-archive-"..entry[2]
                entry[5]=label..":\n\n"..entry[5]
            end
        end
    end
    if pack.category=="Factions" and pack.name=="Horde" then
        for _,entry in ipairs(pack.entries) do
            if entry[3]=="A Supper of New Neighbors" then entry[2]="retail-"..entry[2] end
        end
    end
    if pack.category=="Dungeons" and pack.name:find("Scarlet Monastery:",1,true) then pack.faction="Historical dungeon wing" end
end

local function night(k,n,l,c,t,b)
    CT.libraryPacks[#CT.libraryPacks+1]={category=c,key="retail-night-"..k,name=n,location=l,faction="After-dark folklore",entries={
      {"Tale","after-dark",t,"spooky, scary, long tale, horror",b,"Spooky"}
    }}
end
night("windrunner","Windrunner Spire","Quel'Thalas","Dungeons","The Last Arrow in the Quiver",[=[
A ranger's apprentice once heard a story about a watchman who carried a single arrow in his quiver. The watchman said it was not meant for battle. It was meant to remind him that even the quietest watch was worth keeping.

On a night of rain the apprentice found an arrow standing upright beside a ruined stone. There was no mark upon the shaft, only a single thread tied near the fletching.

From the darkness someone called, "Have you come to relieve the watch?"

The apprentice nearly answered. Then she remembered that the watchman in the story had been dead for generations.

She put her lantern upon the ground and said, "You have kept your watch long enough."

The voice answered, "Then who watches?"

She thought of her friends, the rangers among them, the people tending their little hearths and keeping their doors open for returning travelers.

"We do," she said.

The rain stopped. At the edge of the lantern's light stood a figure with a battered bow. It touched two fingers to its brow. When the wind rose again, it had disappeared.

In the morning the apprentice found her lantern and the little thread. There was no arrow.

Ever after, when a friend relieved her watch, she thanked them. And whenever she told the story, she always left a place by the fire for any traveler who might still be making the long walk home.]=])
night("harandar","Harandar","Harandar","Zones","The Guest beneath the Roots",[=[
A traveler was offered a night's shelter beside a great tangle of roots, with food and good company. One warning accompanied the gift: if a light appeared at the edge of camp, do not follow it alone.

Near midnight the traveler woke to see a small golden light hovering in the dark. Behind it stood a familiar figure, a friend she had not seen since childhood.

"Come," the figure whispered. "I have something to show you."

She wanted more than anything to follow. She had dreamed for years of seeing her friend again.

Instead, she woke her host.

The host looked at the light and called out a greeting. At once the figure disappeared. The light drifted down and vanished beneath the roots.

"Was it really my friend?" the traveler asked.

"Perhaps it was a memory," said the host. "Perhaps something wished to borrow your memory. Either way, you have company here."

The traveler sat awake by the fire and told the story of the friend she remembered. They laughed at the good parts and sat quietly through the sad ones. When morning came, the host asked to hear one more tale.

And at the next fire, wherever she traveled, the woman offered the same courtesy. No one had to follow a distant light to find someone who would listen.]=])
night("voidstorm","Voidstorm","Voidstorm","Zones","The Words You Have Not Said",[=[
An explorer returned from a distant expedition with a notebook whose final page was completely blank. Her companions thought that an odd thing to mention until she told them why.

On her last watch she had heard a voice speak from somewhere beyond the light. It was her voice. It recited a sentence she had been about to say.

She decided to remain silent.

The voice recited the greeting she had intended to offer the next watch. Then it laughed in exactly the way she laughed when she was nervous.

She wrote a warning to her friends on a scrap of paper.

Before her quill touched the page, the voice read the warning aloud.

The explorer tore the scrap in two, held her lamp high and walked toward her companions. When she reached them, the voice went on talking in the distance, reciting greetings to people who were not there.

Her companions asked what had happened. She could not find the words at first, and so they sat with her without asking again.

Only much later, at another fire, did she tell the story. She never wrote the last page of the notebook. She left it blank to remember the night when her friends had been willing to hear what she could not yet say.]=])
