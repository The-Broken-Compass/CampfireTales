local _,CT=...
local B=BrokenCompassCampfireBridge
if type(B)~="table" or B.version~=1 then return end
function B.horizonSources()
    local out={}
    for _,s in ipairs(CT.questSources()) do
        out[#out+1]={key=s.key,title=s.title,kind=s.kind,author=s.permission=="Anonymous" and "Anonymous" or s.author,permission=s.permission}
    end
    return out
end
function B.openHorizonSource(kind,id)
    if kind~="Campfire" or not CT.OpenHorizonEntry then return false,"Campfire is not ready." end
    -- Resolve and recheck permission on every navigation, even if previously linked.
    for _,e in ipairs(CT.db and CT.db.entries or {}) do
        local s=CT.questSource(e)
        if s and s.key==id then return CT.OpenHorizonEntry(e) end
    end
    return false,"Tale unavailable or permission no longer allows adaptation."
end
