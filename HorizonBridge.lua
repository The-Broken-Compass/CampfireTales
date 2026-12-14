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

local function eligible(e)
 return e and (e.permission=='Public' or e.permission=='Retelling') and not e.private and CT.canRetell(e)
end
function CT.toggleCharacterReference(name,id)
 local P=CT.ProfileReader;local key=P and P.key(name);local e=CT.db and CT.find(id)
 if not key or not eligible(e) or CT.locked() then return false,'Choose a permitted saved tale or rumor and a player.' end
 local d=CT.db;if type(d.characterReferences)~='table' then d.characterReferences={} end
 local links=d.characterReferences;local rows=links[key]
 if type(rows)~='table' then local n=0;for _ in pairs(links) do n=n+1 end;if n>=500 then return false,'Character reference limit reached.' end;rows={};links[key]=rows end
 if rows[id] then rows[id]=nil;if not next(rows) then links[key]=nil end;return true,'Local character link removed.' end
 local n=0;for _ in pairs(rows) do n=n+1 end;if n>=50 then return false,'Character entry limit reached.' end
 rows[id]=true;return true,'Linked locally; no profile or story was transmitted.'
end
function B.characterReferences(name)
 local P=CT.ProfileReader;local key=P and P.key(name);local out={}
 local all=CT.db and CT.db.characterReferences;local rows=key and type(all)=='table' and all[key]
 if type(rows)~='table' or CT.locked() then return out end
 for _,e in ipairs(CT.db.entries or {}) do if rows[e.id] and eligible(e) then out[#out+1]=CT.clean(e.kind..': '..e.title,140);if #out>=12 then break end end end
 return out
end
