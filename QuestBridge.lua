local _,CT=...
-- Local links are intentionally outside journal entries, network packets and backups.
local function meta()
    if not CT.db then return {} end
    if type(CT.db.questMeta)~="table" then CT.db.questMeta={} end
    return CT.db.questMeta
end
function CT.questKey(e)
    if not e or not e.id or e.id=="" then return nil end
    local records=meta()
    local m=records[e.id]
    if not m then m={key="cftq:"..CT.opaqueID(CT.name().."|"..e.id):sub(6),hook=false}; records[e.id]=m end
    return m.key
end
function CT.isQuestHook(e)
    local m=e and meta()[e.id]
    return m and m.hook==true or false
end
function CT.toggleQuestHook(id)
    local e=CT.db and CT.find(id)
    if not e then return nil,"Save a journal entry first." end
    local m={key=CT.questKey(e),hook=not CT.isQuestHook(e)}
    meta()[id]=m
    return m.hook
end
function CT.moveQuestMeta(old,e)
    if old.id~=e.id then
        local m=meta()[old.id] or {key=CT.questKey(old),hook=false}
        meta()[old.id]=nil; meta()[e.id]=m
    end
end
function CT.removeQuestMeta(id) meta()[id]=nil end
function CT.questSource(e)
    if not CT.db or not e or CT.find(e.id)~=e or e.private or not CT.canRetell(e) or not CT.permissions[e.permission] then return nil end
    local key=CT.questKey(e)
    return {id="hook:"..key,key=key,hook=CT.isQuestHook(e),title=e.title,body=e.body,
        author=e.permission=="Anonymous" and "Anonymous" or e.author,location=e.location,kind=e.kind,permission=e.permission}
end
function CT.questSources()
    local out={}
    for _,e in ipairs(CT.db and CT.db.entries or {}) do
        local s=CT.questSource(e); if s then out[#out+1]=s end
    end
    return out
end
function CT.quillBridge()
    local b=BrokenCompassQuillBridge
    if type(b)=="table" and b.version==1 and b.edition==CT.edition then return b end
end
function CT.questRecapDraft(id)
    local b=CT.quillBridge()
    local r=b and CT.publicCall(b.recap,id)
    if type(r)~="table" or r.id~=id or type(r.title)~="string" or type(r.body)~="string" or CT.trim(r.title)=="" or CT.trim(r.body)=="" then
        return nil,"Public quest recap is unavailable. Save it in the matching Wayward Quill edition first."
    end
    local credit=CT.clean(r.credit,400)
    local body=r.body..(credit~="" and ("\n\n["..credit.."]") or "")
    if #body>CT.MAX_BODY or #r.title>100 then return nil,"Shorten the public recap in Quill first (12,000 bytes including credit)." end
    return {title=r.title,body=body,author=CT.clean(r.author,100),location=CT.clean(r.location,100),
        kind="Tale",truth="Fiction",permission="Private",private=true,tags="quest recap"}
end
BrokenCompassCampfireBridge={
    version=1,edition=CT.edition,sources=CT.questSources,
    source=function(key)
        for _,s in ipairs(CT.questSources()) do if s.key==key then return s end end
    end,
    openRecap=function(id)
        if CT.OpenQuestRecapDraft then return CT.OpenQuestRecapDraft(id) end
        return nil,"Campfire Tales journal is unavailable."
    end
}
