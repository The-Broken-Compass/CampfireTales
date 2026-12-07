local _, CT = ...
-- Forever edition only: Cities packs that only Forever ships, and Forever's
-- wording where a shared pack differs. See ForeverData.lua.
local add,after=CT.addWorldPack,CT.foreverAfter

add("Cities","powderfuse","Powderfuse Port","Riverglades","Neutral port",false,
    "The Unlit Signal Lamp",[=[A dockworker in a local story saw a signal lamp flashing from a mooring with no ship attached. He copied its rhythm with his own light. Suddenly the lamp shone behind him, illuminating a wet pair of gloves on the dock. He never copied an unfamiliar signal again.]=],
    "The Powderfuse Insurance Policy",[=[A goblin advertised insurance against any accident caused by unexpected explosions. A customer asked whether expected explosions were covered. The goblin closed his ledger, thought for a moment, and suggested they begin by moving farther from the workshop.]=],
    "A Trade Route's Missing Stamp",[=[A broker says a Riverglades shipment's paperwork lacks its final stamp, while the porter insists the cargo arrived days ago. He invites any patient merchant who can read the figures to hear both sides over tea.]=])
after("cities-darkshire")
