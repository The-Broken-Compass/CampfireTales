local _, CT = ...
local PREFIX="CampfireTales"
local legacyFields={"id","title","body","kind","truth","author","location","tags","heardFrom","created","trail"}
local fields={"id","title","body","kind","truth","author","location","tags","heardFrom","created","trail","permission","rootId","parentId"}
local partial, queue={},nil
local nextTransfer=0
function CT.encode(e)
    e=CT.publicProjection(e)
    local t={}
    for _,k in ipairs(fields) do
        local s=tostring(e[k] or "")
        t[#t+1]=#s..":"..s
    end
    return (table.concat(t):gsub(".",function(c) return string.format("%02x",c:byte()) end))
end
function CT.decode(s,version)
    if #s>30000 or #s%2~=0 or s:find("[^0-9a-f]") then return nil end
    s=s:gsub("..",function(pair) return string.char(tonumber(pair,16)) end)
    local pos,e=1,{}
    for _,k in ipairs(version=="1" and legacyFields or fields) do
        local a,b,n=s:find("(%d+):",pos)
        if not a or a~=pos or #n>5 then return nil end
        n=tonumber(n)
        if n>#s-b then return nil end
        e[k]=s:sub(b+1,b+n)
        pos=b+n+1
    end
    if pos~=#s+1 then return nil end
    if version~="1" and not CT.permissions[e.permission] then return nil end
    return CT.entry(e)
end
function CT.register()
    CT.networkReady=false
    local register=C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix
    local verify=C_ChatInfo and C_ChatInfo.IsAddonMessagePrefixRegistered
    if CT.edition=="Forever" then
        if CT.safe(register) and register==nil then register=RegisterAddonMessagePrefix end
        if CT.safe(verify) and verify==nil then verify=IsAddonMessagePrefixRegistered end
    end
    if not CT.safe(register) or type(register)~="function" then return end
    local res=CT.publicCall(register,PREFIX)
    CT.networkReady=res==true or res==0 or res==1
    if not CT.safe(verify) then CT.networkReady=false
    elseif verify~=nil then CT.networkReady=CT.publicCall(verify,PREFIX)==true end
end
local function nextID()
    nextTransfer=nextTransfer+1
    return string.format("%x-%x",CT.now(),nextTransfer)
end
-- Receipt-enabled story transfers have a third random hex component.
-- The v2 story packet itself remains compatible with older clients.
local RECEIPT_TTL=7*24*60*60
local function receiptID(id)
    return type(id)=="string" and #id<=30 and id:match("^[%x]+%-[%x]+%-[%x]+$")~=nil
end
local function playerKey(name) return CT.networkKey(name) end
local function receiptLedger(maxCount)
    if type(CT.db.shareReceipts)~="table" then CT.db.shareReceipts={} end
    local ledger,ordered=CT.db.shareReceipts,{}
    local now=CT.now()
    for id,r in pairs(ledger) do
        if not receiptID(id) or type(r)~="table" or type(r.at)~="number" or now-r.at>RECEIPT_TTL then ledger[id]=nil
        else ordered[#ordered+1]={id=id,at=r.at} end
    end
    if #ordered>maxCount then
        table.sort(ordered,function(a,b) if a.at==b.at then return a.id<b.id end return a.at<b.at end)
        for i=1,#ordered-maxCount do ledger[ordered[i].id]=nil end
    end
    return ledger
end
local function newReceipt(e)
    local ledger=receiptLedger(99)
    local id
    repeat id=nextID().."-"..string.format("%x",math.random(1,2147483647)) until not ledger[id]
    local r={at=CT.now(),title=e.title,kind=e.kind,group=false,targets={},accepted={},count=0}
    ledger[id]=r
    return id,r
end
local function acceptedReceipt(id,channel,sender)
    if channel~="WHISPER" or not receiptID(id) then return end
    local r=receiptLedger(100)[id]
    local key=playerKey(sender)
    if not r or not key or key==playerKey(CT.name()) or type(r.targets)~="table" or type(r.accepted)~="table" then return end
    -- Named-only offers must be acknowledged by a successfully addressed
    -- recipient. For a group broadcast, possession of the random transfer
    -- token is the best available correlation, not cryptographic proof.
    if not r.group and not r.targets[key] then
        local alias=CT.edition=="Forever" and key:gsub(" ","-")
        if not alias or not r.targets[alias] then return end
    end
    if r.accepted[key] or (CT.edition=="Forever" and r.accepted[key:gsub(" ","-")]) or (r.count or 0)>=512 then return end
    r.accepted[key]=true r.count=(r.count or 0)+1
    local title=CT.clean(r.title,100)
    local kind=CT.kinds[r.kind] and r.kind or "Tale"
    local who=CT.actorLabel and CT.actorLabel(sender) or sender
    CT.print(who.." accepted your "..kind:lower()..": "..title)
    if CT.NotifyAccepted then CT.NotifyAccepted({id=id,title=title,kind=kind,count=r.count},who) end
end
local function validRoute(channel,target)
    if channel=="WHISPER" then
        if not CT.networkName(CT.trim(target)) then return false,CT.edition=="Forever" and "Enter Firstname Surname." or "Enter a character name." end
    elseif channel=="PARTY" then
        if not CT.grouped() then return false,"You are not in a party." end
    elseif channel=="RAID" then
        if not CT.raided() then return false,"You are not in a raid." end
    elseif channel=="GUILD" then
        if not CT.guilded() then return false,"You are not in a guild." end
    else return false,"Unsupported channel." end
    return true
end
-- A single explicit action can address several groups and up to 12 named players.
-- Remove duplicate names and redundant party broadcasts when the raid is selected.
function CT.routes(groups,names)
    local result,seen={},{}
    for _,channel in ipairs({"PARTY","RAID","GUILD"}) do
        if groups[channel] and not (channel=="PARTY" and groups.RAID) then
            local ok,err=validRoute(channel)
            if not ok then return nil,err end
            result[#result+1]={channel=channel}
        end
    end
    local count=0
    for name in (names or ""):gmatch("[^,;]+") do
        name=CT.trim(name)
        if name~="" then
            local canonical=CT.networkName(name)
            if not canonical then return nil,CT.edition=="Forever" and "Use full character names separated by commas." or "Use character names separated by commas." end
            if CT.edition=="Forever" then name=canonical end
            local key=playerKey(name)
            if not seen[key] then
                count=count+1
                if count>12 then return nil,"Use up to 12 named recipients." end
                seen[key]=true
                result[#result+1]={channel="WHISPER",target=name}
            end
        end
    end
    if #result==0 then return nil,"Choose at least one group or enter a recipient." end
    return result
end
local function sendPacket(packet,route)
    if CT.locked() then return false,"Messaging restricted" end
    local fn=C_ChatInfo and C_ChatInfo.SendAddonMessage
    if CT.edition=="Forever" and CT.safe(fn) and fn==nil then fn=SendAddonMessage end
    if not CT.safe(fn) or type(fn)~="function" then return false,"Messaging API unavailable" end
    local target=route.target
    if route.channel=="WHISPER" then
        local canonical=CT.networkName(target); if not canonical then return false,"Invalid recipient" end
        if CT.edition=="Forever" then target=canonical end
    end
    local ok,res=pcall(fn,PREFIX,packet,route.channel,target)
    if not ok or not CT.safe(res) then return false,"Messaging API refused the packet" end
    -- Retail must report success explicitly. Older Forever APIs can return
    -- no result on a successful send. A refusal is never treated as success.
    if res==0 or res==true or (res==nil and CT.edition=="Forever") then return true end
    if type(res)=="number" then return false,res end
    return false,"Messaging API did not confirm delivery to the server"
end
local function describe(route)
    return route.channel=="WHISPER" and route.target or route.channel
end
function CT.shareMany(e,routes)
    local allowed,reason=CT.canShare(e,routes)
    if not allowed then return false,reason end
    if not CT.networkReady then return false,"Addon messaging is unavailable." end
    if queue then return false,"A transfer is already running." end
    if CT.locked() then return false,"Messaging is restricted right now." end
    if type(routes)~="table" or #routes==0 or #routes>15 then return false,"Choose recipients first." end
    for _,route in ipairs(routes) do
        local ok,err=validRoute(route.channel,route.target)
        if not ok then return false,err end
    end
    local payload=CT.encode(e)
    local id,receipt=newReceipt(e)
    local n=math.ceil(#payload/200)
    local packets={}
    for i=1,n do packets[i]="2:"..id..":"..i..":"..n..":"..payload:sub((i-1)*200+1,i*200) end
    queue={packets=packets,index=1,routes=routes,routeIndex=1,retries=0,started=CT.now(),sent=0,failed=0,receipt=receipt}
    CT.print("Sharing "..e.title.." with "..#routes.." destination(s).")
    return true
end
function CT.share(e,channel,target)
    return CT.shareMany(e,{{channel=channel,target=channel=="WHISPER" and CT.trim(target) or nil}})
end
function CT.cancelShare()
    if queue then queue=nil CT.print("Transfer canceled.") end
end
local function advanceRoute(success,err)
    local q=queue
    if success then
        q.sent=q.sent+1
        local route=q.routes[q.routeIndex]
        if route.channel=="WHISPER" then
            local key=playerKey(route.target)
            if key then q.receipt.targets[key]=true end
        else q.receipt.group=true end
    else
        q.failed=q.failed+1
        CT.print("Could not send to "..describe(q.routes[q.routeIndex]).." ("..tostring(err)..").")
    end
    q.routeIndex=q.routeIndex+1 q.index=1 q.retries=0 q.started=CT.now()
    if q.routeIndex>#q.routes then
        queue=nil
        CT.print("Sharing finished: "..q.sent.." destination(s) sent, "..q.failed.." failed. Recipients may accept or decline.")
    end
end
-- Listening invites and end markers use a separate message type; v0.1.1
-- clients ignore these messages but still understand the unchanged story data.
local session,controlQueue=nil,{}
function CT.queueAcceptanceReceipt(id,sender)
    if not receiptID(id) or not playerKey(sender) or not CT.networkReady or #controlQueue>=256 then return end
    -- Acknowledge only the actual person who passed this offer to us.
    -- A short retry window handles throttles, not offline delivery.
    controlQueue[#controlQueue+1]={packet="SA:"..id,route={channel="WHISPER",target=sender},at=CT.now(),expires=CT.now()+30}
end
local validNarration={SAY=true,EMOTE=true,PARTY=true,RAID=true,GUILD=true,YELL=true}
local invites={}
local function hex(s) return (s:gsub(".",function(c) return string.format("%02x",c:byte()) end)) end
local function unhex(s) return (s:gsub("..",function(c) return string.char(tonumber(c,16)) end)) end
function CT.inviteListeners(e,narration,routes)
    if not CT.canNarrate(e) then return false,"This entry does not permit public narration or listener invitations." end
    if not CT.networkReady or CT.locked() then return false,"Addon messaging is unavailable right now." end
    if session then return false,"A listening invitation is already active." end
    if not validNarration[narration] or type(routes)~="table" or #routes==0 or #routes>15 then return false,"Choose a narration channel and recipients." end
    if narration=="PARTY" or narration=="RAID" or narration=="GUILD" then
        local ok,err=validRoute(narration)
        if not ok then return false,err end
    end
    local id=nextID()
    local packet="L2:"..id..":"..narration..":"..CT.permission(e)..":"..hex(CT.clean(e.title,70))
    local delivered={}
    for _,route in ipairs(routes) do
        local valid=validRoute(route.channel,route.target)
        local ok,err
        if valid then ok,err=sendPacket(packet,route) end
        if ok then delivered[#delivered+1]=route else CT.print("Invitation failed for "..describe(route)..".") end
    end
    if #delivered==0 then return false,"No invitations were sent." end
    session={id=id,routes=delivered,started=CT.now(),narration=narration,listeners={}}
    CT.print("Invited "..#delivered.." destination(s). Give listeners a moment to accept before telling.")
    return true
end
function CT.sessionActive() return session~=nil end
function CT.endSession()
    if not session then return end
    local old=session session=nil
    for _,route in ipairs(old.routes) do
        controlQueue[#controlQueue+1]={packet="E:"..old.id,route=route,at=CT.now()+1,expires=CT.now()+30}
    end
end
function CT.inviteValid(key)
    local item=invites[key]
    return item and not item.answered and not item.ended and CT.now()-item.at<600
end
function CT.respondInvite(key,accept)
    local item=invites[key]
    if not item or not CT.inviteValid(key) then return false,"Invitation has expired." end
    if accept then
        local ok,err=CT.startCapture(item.sender,item.narration,key,item.permission)
        if not ok then return false,err end
        CT.print("Now listening to "..item.sender..". Stop manually through /campfire, or wait for the storyteller to finish.")
        if CT.CaptureStarted then CT.CaptureStarted() end
        -- A listener who opts in tells the host they are ready, by addon whisper.
        local id=key:match("/([%x%-]+)$")
        if id then controlQueue[#controlQueue+1]={packet="A:"..id,route={channel="WHISPER",target=item.sender},at=CT.now(),expires=CT.now()+15} end
    end
    -- Keep a short tombstone so overlapping group invitations do not re-prompt.
    item.answered=true
    return true
end
local function receiveControl(msg,sender)
    local id,narration,permission,data=msg:match("^L2:([%x%-]+):([A-Z]+):([A-Za-z]+):([0-9a-f]+)$")
    if not id then
        id,narration,data=msg:match("^L:([%x%-]+):([A-Z]+):([0-9a-f]+)$")
        permission="Personal"
    end
    if id and #id<=30 and validNarration[narration] and CT.permissions[permission] and permission~="Private" and permission~="Confidential" and #data<=170 and #data%2==0 then
        if CT.rpAcceptInvites and not CT.rpAcceptInvites() then return true end
        local key=sender.."/"..id
        if invites[key] then return true end
        local count=0
        for _ in pairs(invites) do count=count+1 end
        if count>=60 then return true end
        local item={key=key,sender=sender,narration=narration,permission=permission,title=CT.clean(unhex(data),85),at=CT.now()}
        invites[key]=item
        if CT.NotifyInvite then CT.NotifyInvite(item) else CT.print(sender.." invited you to listen.") end
        return true
    end
    id=msg:match("^A:([%x%-]+)$")
    if id and #id<=30 then
        if session and id==session.id and not session.listeners[sender] then
            local count=0
            for _ in pairs(session.listeners) do count=count+1 end
            if count<100 then session.listeners[sender]=true CT.print(sender.." is ready to listen.") end
        end
        return true
    end
    id=msg:match("^E:([%x%-]+)$")
    if id and #id<=30 then
        local key=sender.."/"..id
        local item=invites[key]
        if item then item.answered=true item.ended=true end
        if CT.capture and CT.capture.session==key then
            -- Allow final chat events to arrive before closing the capture.
            CT.capture.finishAt=CT.now()+2
        end
        if CT.RefreshPrompts then CT.RefreshPrompts() end
        return true
    end
    return false
end
function CT.sendControlPacket(packet,route)
    if not CT.networkReady or CT.locked() or #packet>240 then return false end
    if not validRoute(route.channel,route.target) then return false end
    return sendPacket(packet,route)
end
function CT.tick()
    local now=CT.now()
    if CT.rpTick then CT.rpTick(now) end
    for k,v in pairs(partial) do if now-v.at>180 then partial[k]=nil end end
    for k,v in pairs(invites) do if now-v.at>=600 then invites[k]=nil end end
    if CT.capture and CT.capture.session and ((CT.capture.finishAt and now>=CT.capture.finishAt) or now-CT.capture.lastActivity>=600) then CT.finishInvitedCapture() end
    if session and now-session.started>=1800 then CT.endSession() end
    if CT.RefreshPrompts then CT.RefreshPrompts() end
    local control=controlQueue[1]
    if control and now>=control.expires then table.remove(controlQueue,1) control=nil end
    if control and now>=control.at and not CT.locked() then
        local ok,res=sendPacket(control.packet,control.route)
        if ok or (res~=3 and res~=8) then table.remove(controlQueue,1) end
        return
    end
    if not queue then return end
    if now-queue.started>180 then advanceRoute(false,"expired") return end
    if CT.locked() then return end
    local q=queue
    local ok,res=sendPacket(q.packets[q.index],q.routes[q.routeIndex])
    if ok then
        q.index=q.index+1 q.retries=0
        if q.index>#q.packets then advanceRoute(true) end
    elseif (res==3 or res==8) and q.retries<20 then q.retries=q.retries+1
    else advanceRoute(false,res) end
end
function CT.receive(prefix,msg,channel,sender)
    if not CT.db or CT.locked() then return end
    if not CT.safe(prefix) or not CT.safe(channel) or type(prefix)~="string" or type(channel)~="string" or prefix~=PREFIX or not CT.safe(msg) or not CT.safe(sender) or type(msg)~="string" or type(sender)~="string" then return end
    local key=playerKey(sender)
    if #msg>255 or not key or key==playerKey(CT.name()) then return end
    if CT.edition=="Forever" then sender=CT.networkName(sender) end
    if channel~="WHISPER" and channel~="PARTY" and channel~="GUILD" and channel~="RAID" then return end
    -- Legacy circle invitations are deliberately ignored; no response or session.
    if msg:match("^FC:") then return end
    if msg:match("^SA:") then acceptedReceipt(msg:sub(4),channel,sender) return end
    if (msg:match("^TQ:") or msg:match("^TA:")) and CT.receiveRPRequest then CT.receiveRPRequest(msg,channel,sender) return end
    if not CT.db.settings.receive and not msg:match("^[EA]:") then return end
    if receiveControl(msg,sender) then return end
    local version,id,idx,n,data=msg:match("^([12]):([%x%-]+):(%d+):(%d+):([0-9a-f]+)$")
    if not id or #id>30 or #idx>3 or #n>3 or #data>200 then return end
    idx,n=tonumber(idx),tonumber(n)
    if n<1 or n>150 or idx<1 or idx>n then return end
    local key=sender.."/"..version.."/"..id
    local p=partial[key]
    if not p then
        local all,own=0,0
        for _,v in pairs(partial) do all=all+1 if v.sender==sender then own=own+1 end end
        if all>=32 or own>=3 then return end
        p={n=n,parts={},count=0,at=CT.now(),sender=sender}
        partial[key]=p
    end
    if p.n~=n or p.parts[idx] then return end
    p.parts[idx]=data p.count=p.count+1
    if p.count==n then
        partial[key]=nil
        local e=CT.decode(table.concat(p.parts),version)
        if e and (e.permission~="Confidential" or channel=="WHISPER") then CT.offer(e,sender,version=="2" and receiptID(id) and id or nil) end
    end
end
local frame=CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("CHAT_MSG_ADDON")
for _,event in ipairs({"CHAT_MSG_SAY","CHAT_MSG_EMOTE","CHAT_MSG_TEXT_EMOTE","CHAT_MSG_PARTY","CHAT_MSG_PARTY_LEADER","CHAT_MSG_RAID","CHAT_MSG_RAID_LEADER","CHAT_MSG_GUILD","CHAT_MSG_YELL"}) do
    frame:RegisterEvent(event)
end
frame:SetScript("OnEvent",function(_,event,...)
    if event=="ADDON_LOADED" then
        if (...)=="CampfireTales" then CT.init() CT.register() CT.refresh() end
    elseif CT.db then
        if event=="CHAT_MSG_ADDON" then CT.receive(...) else CT.onChat(event,...) end
    end
end)
local elapsed=0
frame:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt
    if elapsed>=0.4 then elapsed=0 if CT.db then CT.tick() end end
end)
