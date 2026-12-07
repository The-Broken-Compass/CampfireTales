local _, CT = ...
CT.permissionOrder={"Public","Personal","Confidential","Anonymous","Retelling","Private"}
CT.permissions={}
for _,p in ipairs(CT.permissionOrder) do CT.permissions[p]=true end
CT.permissionHelp={
    Public="May be shared and retold; retain the original lineage.",
    Personal="Share unchanged with credited author. No retellings.",
    Confidential="Owner may send by named whisper only. Recipients cannot redistribute or export.",
    Anonymous="May circulate and be retold with source identity suppressed in transmitted copies.",
    Retelling="May be shared and adapted into credited linked retellings.",
    Private="Local journal only. No sharing, narration, retelling or export."
}
function CT.permission(e)
    if not e then return "Private" end
    return CT.permissions[e.permission] and e.permission or (e.private and "Private" or "Public")
end
function CT.canRetell(e)
    local p=CT.permission(e)
    return e and (p=="Public" or p=="Retelling" or p=="Anonymous")
end
function CT.canNarrate(e)
    local p=CT.permission(e)
    return e and p~="Private" and p~="Confidential"
end
function CT.canShare(e,routes)
    if not e then return false,"Select a saved entry." end
    local p=CT.permission(e)
    if p=="Private" then return false,"Private entries cannot be shared." end
    if p=="Confidential" then
        if e.received or e.inherited then return false,"Confidential entries received from someone else cannot be redistributed." end
        if routes then
            for _,route in ipairs(routes) do
                if route.channel~="WHISPER" then return false,"Confidential entries may only be sent to named characters." end
            end
        end
    end
    return true
end
function CT.canBackup(e)
    local p=CT.permission(e)
    return e and p~="Private" and p~="Confidential"
end
function CT.normalizePermission(e)
    e.permission=CT.permission(e)
    e.private=e.permission=="Private"
    e.received=e.received==true or (e.received==nil and e.receivedFrom and e.receivedFrom~="") or false
    e.inherited=e.inherited==true or e.received
    e.rootId=e.rootId and e.rootId~="" and e.rootId or e.id or ""
    e.parentId=e.parentId or ""
    return e
end
function CT.publicProjection(e,backup)
    local out={}
    for k,v in pairs(e) do out[k]=v end
    out.permission=CT.permission(e)
    out.notes="" -- Notes are never shareable, even in a text backup.
    if out.permission=="Anonymous" then
        out.author="Anonymous" out.heardFrom="" out.receivedFrom="" out.trail=""
        -- Anonymous entries acquire opaque IDs before leaving the user's journal.
        -- Redact legacy or otherwise non-opaque references defensively.
        if not (out.id or ""):match("^anon:") then
            out.id=CT.opaqueID(out.id)
        end
        if not (out.rootId or ""):match("^anon:") then out.rootId=CT.opaqueID(out.rootId or out.id) end
        if out.parentId and out.parentId~="" and not out.parentId:match("^anon:") then out.parentId=CT.opaqueID(out.parentId) end
    end
    return out
end
-- Stable opaque legacy identifier. Not cryptographic anonymity; sender and
-- story content can still identify anyone. New anonymous IDs are random.
function CT.opaqueID(s)
    local a,b=5381,17
    for i=1,#(s or "") do local c=s:byte(i); a=(a*33+c)%2147483647 b=(b*131+c)%2147483629 end
    return string.format("anon:%x:%x",a,b)
end
function CT.retellDraft(source)
    if not CT.canRetell(source) then return nil,"The original storyteller did not permit retellings." end
    local e={}
    for k,v in pairs(source) do e[k]=v end
    e.id="" e.title=CT.clean(source.title.." (Retelling)",100)
    e.author=CT.actorName and CT.actorName() or CT.name() e.heardFrom=source.permission=="Anonymous" and "Anonymous" or (source.author~="" and source.author or source.receivedFrom)
    e.rootId=source.rootId~="" and source.rootId or source.id e.parentId=source.id
    e.received=false e.inherited=true e.receivedFrom="" e.learned=CT.now() e.created=CT.now()
    e.favorite=false e.notes="" e.trail=""
    return e
end
function CT.related(source)
    local result={}
    if not source then return result end
    local root=source.rootId~="" and source.rootId or source.id
    for _,e in ipairs(CT.db.entries) do
        if (e.rootId~="" and e.rootId or e.id)==root then result[#result+1]=e end
    end
    table.sort(result,function(a,b) return a.created==b.created and a.title<b.title or a.created<b.created end)
    return result
end
