local _, CT = ...
-- The catalog is never inserted into SavedVariables on login or browse.
-- Learn is the only route to saving a catalog entry, besides normal offers
-- and backups. Stable original IDs (including every v0.2.2 ID) never change.
local catalog,byID={},{}
local categories={"All","Cities","Zones","Dungeons","Raids","Races","Factions","Classes"}
local styles={"All styles","Spooky","Humor","Folklore","Rumor hook"}
local subjects={}
for _,cat in ipairs(categories) do subjects[cat]={} end
local function addSubject(cat,name)
    subjects[cat][name]=true
    subjects.All[name]=true
end
for _,pack in ipairs(CT.libraryPacks) do
    local cat=pack.category or (pack.key=="zephras" and "Zones" or "Cities")
    local cityRep=pack.cityReputation or (not pack.category and pack.key~="zephras")
    addSubject(cat,pack.name)
    if cityRep then addSubject("Factions",pack.name) end
    for _,item in ipairs(pack.entries) do
        local kind,slug,title,tags,body,style=item[1],item[2],item[3],item[4],item[5],item[6]
        if not style then
            if kind=="Rumor" then style="Rumor hook"
            elseif tags:find("humor",1,true) then style="Humor"
            elseif tags:find("ghost story",1,true) then style="Spooky"
            else style="Folklore" end
        end
        local id="cft:starter:"..pack.key..":"..slug
        local entry={
            id=id,rootId=id,parentId="",title=title,body=body,
            kind=kind,truth=kind=="Tale" and "Fiction" or "Unverified",
            author=kind=="Tale" and "Unattributed folklore" or "Local hearsay",
            location=pack.location or pack.name,
            -- Preserve the exact old metadata, including tags. New metadata is
            -- short enough for the journal, transfer and backup caps.
            tags=(pack.category and pack.name..", "..tags or tags)..", starter library",
            heardFrom="Campfire Tales starter library",permission="Public",
            received=true,inherited=true,created=0,notes="",favorite=false,
            region=pack.name,faction=pack.faction,category=cat,
            cityReputation=cityRep and true or false,style=style
        }
        assert(not byID[id],"Duplicate Campfire Tales starter entry")
        entry.searchText=table.concat({entry.title,entry.body,entry.location,entry.region,entry.tags,entry.truth,entry.author,entry.faction,entry.category,entry.style,entry.cityReputation and "reputation faction" or ""}," "):lower()
        catalog[#catalog+1]=entry byID[id]=entry
    end
end
CT.libraryPacks=nil CT.addWorldPack=nil
CT.foreverAfter=nil CT.foreverReplace=nil
for cat,set in pairs(subjects) do
    local list={}
    for subject in pairs(set) do list[#list+1]=subject end
    table.sort(list,function(a,b) return a:lower()<b:lower() end)
    table.insert(list,1,"All subjects")
    subjects[cat]=list
end
local function copy(list)
    local out={}
    for i,v in ipairs(list) do out[i]=v end
    return out
end
function CT.libraryCategories() return copy(categories) end
function CT.libraryStyles() return copy(styles) end
function CT.libraryRegions(category) return copy(subjects[category or "All"] or subjects.All) end
function CT.libraryList(region,kind,query,category,style)
    local result={}
    local q=CT.trim(query):lower()
    for _,e in ipairs(catalog) do
        if (not category or category=="All" or category==e.category or (category=="Factions" and e.cityReputation))
            and (not region or region=="All locations" or region=="All subjects" or region==e.region)
            and (not kind or kind=="All" or kind==e.kind)
            and (not style or style=="All styles" or style==e.style)
            and (q=="" or e.searchText:find(q,1,true)) then
            result[#result+1]=e
        end
    end
    return result
end
function CT.libraryFind(id) return byID[id] end
function CT.libraryState(id)
    local template=byID[id]
    if not template then return nil end
    -- A relayed library root or restored identical copy is already learned.
    -- Pending offers must be accepted normally, never bypassed by Learn.
    for _,pair in ipairs({{CT.db.entries,"saved"},{CT.db.inbox,"inbox"}}) do
        for _,e in ipairs(pair[1]) do
            if e.id==id or CT.same(e,template) then return pair[2],e end
        end
    end
    return "available"
end
function CT.learnLibrary(id)
    local template=byID[id]
    if not template then return nil,"Select a starter entry first." end
    local state,existing=CT.libraryState(id)
    if state=="saved" then return nil,"Already in your journal.",existing end
    if state=="inbox" then return nil,"This entry is waiting in your Inbox. Review the offer there.",existing end
    if #CT.db.entries>=CT.MAX_ENTRIES then return nil,"Journal is full (500 entries)." end
    local e,err=CT.entry(template)
    if not e then return nil,err end
    table.insert(CT.db.entries,e)
    CT.refresh()
    return e
end
