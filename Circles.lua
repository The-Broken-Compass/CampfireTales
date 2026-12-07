local _, CT = ...
-- Ephemeral, opt-in circles. No host role, persistent roster, public chat,
-- automatic story transfer/capture, discovery broadcast, or group changes.
-- All packets use the existing addon whisper transport. New member names
-- are introduced by confirmed peers and verified by a matching direct hello.
local MAX, INVITE_TTL, PEER_TTL, HELLO = 12, 90, 120, 25
local active,joining
local incoming, outgoing, queue, queued = {}, {}, {}, {}
local seq=0
local function key(name)
    if not CT.safe(name) or type(name)~="string" or name=="" or #name>100 or name:find("[%s%c|,:;]") then return nil end
    if not name:find("-",1,true) then
        local realm=CT.name():match("^[^-]+%-(.+)$")
        if realm then name=name.."-"..realm end
    end
    if #name>100 then return nil end
    return name:lower(),name
end
local function selfKey() return key(CT.name()) end
local function idOK(s) return type(s)=="string" and #s<=30 and s:match("^[%x]+%-[%x]+%-[%x]+$")~=nil end
local function id()
    seq=seq+1
    return string.format("%x-%x-%x",CT.now(),math.random(1,2147483647),seq)
end
local function count(t) local n=0 for _ in pairs(t) do n=n+1 end return n end
local function changed()
    if CT.RefreshCircleInvites then CT.RefreshCircleInvites() end
    if CT.RefreshCircle then CT.RefreshCircle() end
end
local function notice(msg)
    CT.print(msg)
    changed()
end
local function direct(packet,target)
    return CT.sendControlPacket(packet,{channel="WHISPER",target=target})
end
local function enqueue(packet,target,keep)
    local k=key(target)
    if not k or k==selfKey() or #packet>240 then return false end
    local qkey=k.."/"..packet
    if queued[qkey] then return true end
    if #queue>=180 then return false end
    queue[#queue+1]={packet=packet,target=target,key=qkey,expires=CT.now()+45,keep=keep}
    queued[qkey]=true
    return true
end
local function packet(op,cid,token,extra)
    return "FC:"..op..":"..cid..":"..token..(extra and ":"..extra or "")
end
local function hello(peer)
    return enqueue(packet("H",active.id,active.token),peer.name)
end
local function introduce(to,peer)
    if peer.confirmed and to~=peer then enqueue(packet("M",active.id,peer.token,peer.name),to.name) end
end
local function reservations()
    if not active then return 0 end
    local n=1+count(active.peers)
    for k in pairs(outgoing) do if not active.peers[k] then n=n+1 end end
    return n
end
local function makeCircle(cid,token)
    active={id=cid,token=token,peers={},retired={},lastHello=CT.now(),syncIndex=0}
    outgoing={}
end
local function retired(k,token)
    return active.retired[k.."/"..token]~=nil
end
local function retire(k,peer)
    if count(active.retired)<256 then active.retired[k.."/"..peer.token]=true end
    active.peers[k]=nil
    outgoing[k]=nil
end
local function addPeer(k,name,token,confirmed)
    if k==selfKey() or retired(k,token) then return nil end
    local p=active.peers[k]
    if p then return p.token==token and p or nil end
    if count(active.peers)>=MAX-1 or (not outgoing[k] and reservations()>=MAX) then return nil end
    p={name=name,token=token,confirmed=confirmed,seen=CT.now()}
    active.peers[k]=p
    return p
end
function CT.circleStatus()
    local members,pending,delivered={},{},0
    if active then
        for _,p in pairs(active.peers) do
            if p.confirmed then members[#members+1]=p.name end
        end
        for _,p in pairs(outgoing) do
            pending[#pending+1]=p.name
            if p.delivered then delivered=delivered+1 end
        end
    end
    table.sort(members,function(a,b) return a:lower()<b:lower() end)
    table.sort(pending,function(a,b) return a:lower()<b:lower() end)
    return {active=active~=nil,joining=joining and joining.sender or nil,members=members,pending=pending,delivered=delivered,full=reservations()>=MAX,max=MAX}
end
function CT.circleCanInvite(name)
    local k=key(name)
    if not k or k==selfKey() then return false,"Choose another player's character name." end
    if not CT.db or not CT.networkReady or CT.locked() then return false,"Addon messaging is unavailable right now." end
    if joining then return false,"Finish joining or cancel first." end
    if active and active.peers[k] then return false,"That player is already connected or joining." end
    if outgoing[k] then return false,"An invitation is already pending." end
    if reservations()>=MAX then return false,"The circle is full (12 players including you)." end
    return true
end
function CT.circleInvite(name)
    local ok,err=CT.circleCanInvite(name)
    if not ok then return false,err end
    local k,route=key(name)
    local new=not active
    if new then makeCircle(id(),id()) end
    local ticket=id()
    if not direct(packet("I",active.id,ticket),route) then
        if new then active=nil end
        return false,"Could not send the invitation. Check the character name and try again."
    end
    outgoing[k]={name=route,ticket=ticket,at=CT.now(),lastInvite=CT.now()}
    notice("Fireside invitation sent to "..CT.actorLabel(route)..".")
    return true
end
function CT.circleInviteValid(inviteKey)
    local item=incoming[inviteKey]
    return not active and not joining and CT.db and CT.db.settings.receive and CT.rpAcceptInvites()
        and item and not item.answered and CT.now()-item.at<INVITE_TTL
end
-- The network state, not a transient popup queue, is the source of truth.
-- Both the dedicated prompt and the circle panel can respond to the same offer.
function CT.circleInvitations()
    local list={}
    for k,item in pairs(incoming) do
        if CT.circleInviteValid(k) then list[#list+1]=item end
    end
    table.sort(list,function(a,b)
        if a.at~=b.at then return a.at<b.at end
        return a.key<b.key
    end)
    return list
end
function CT.circleRespond(inviteKey,accept)
    if not CT.circleInviteValid(inviteKey) then return false,"That invitation has expired or you are already in a circle." end
    local item=incoming[inviteKey]
    if not direct(packet(accept and "A" or "N",item.cid,item.ticket),item.sender) then
        if accept then return false,"Could not reach the inviter. Try again." end
    end
    item.answered=true
    if accept then
        joining={sender=item.sender,key=key(item.sender),cid=item.cid,ticket=item.ticket,at=CT.now(),last=CT.now()}
        notice("Joining the fireside circle. No story is being recorded or sent.")
    else changed() end
    return true
end
function CT.circleLeave()
    if not active and not joining then return false end
    -- Drop all stale queued traffic from this circle, but retain previous
    -- departure messages. Never touch the story transfer/session state.
    local old=queue
    queue={} queued={}
    for _,q in ipairs(old) do if q.keep and q.expires>CT.now() then queue[#queue+1]=q queued[q.key]=true end end
    if active then
        for _,p in pairs(active.peers) do enqueue(packet("L",active.id,active.token),p.name,true) end
        for _,o in pairs(outgoing) do enqueue(packet("X",active.id,o.ticket),o.name,true) end
    elseif joining then
        enqueue(packet("N",joining.cid,joining.ticket),joining.sender,true)
    end
    active,joining=nil,nil outgoing={}
    -- Old inbound invites must not spring back up after leaving.
    for _,item in pairs(incoming) do item.answered=true end
    notice("You left the fireside circle.")
    if CT.RefreshPrompts then CT.RefreshPrompts() end
    return true
end
local function confirmed(k,p)
    if p.confirmed then return end
    p.confirmed=true outgoing[k]=nil
    hello(p)
    -- Exchange confirmed memberships on each new connection. Every member
    -- can introduce others; after the initial join there is no central host.
    for _,other in pairs(active.peers) do
        if other~=p and other.confirmed then
            introduce(other,p) introduce(p,other)
        end
    end
    notice(CT.actorLabel(p.name).." joined your fireside circle.")
end
function CT.receiveCircle(msg,channel,sender)
    if not CT.db or channel~="WHISPER" then return end
    local k,name=key(sender)
    if not k or k==selfKey() then return end
    local op,cid,token,extra=msg:match("^FC:([IDANWHMLX]):([^:]+):([^:]+):?(.*)$")
    if not op or not idOK(cid) or not idOK(token) then return end
    if op~="W" and op~="M" and extra~="" then return end
    if op=="I" then
        if active or joining or not CT.db.settings.receive or not CT.rpAcceptInvites() then return end
        local ik=k.."/"..token
        local previous=incoming[ik]
        if previous then
            -- A retry may mean our delivery confirmation was lost.
            if CT.circleInviteValid(ik) and previous.cid==cid then
                enqueue(packet("D",cid,token),name)
            end
            return
        end
        if count(incoming)>=32 then return end
        for _,item in pairs(incoming) do if key(item.sender)==k and CT.now()-item.at<25 then return end end
        local item={key=ik,sender=name,cid=cid,ticket=token,at=CT.now()}
        incoming[ik]=item
        if CT.NotifyCircleInvite then CT.NotifyCircleInvite(item) else CT.print(name.." invited you to a fireside circle. Open /cft circle to respond.") end
        -- A delivery receipt is not acceptance. Do not add any member until
        -- the existing explicit accept/welcome/hello sequence completes.
        enqueue(packet("D",cid,token),name)
        changed()
        return
    end
    if op=="W" then
        if not idOK(extra) or active or not joining or joining.key~=k or joining.cid~=cid or joining.ticket~=token or CT.now()-joining.at>=INVITE_TTL then return end
        makeCircle(cid,token)
        local p=addPeer(k,name,extra,true)
        joining=nil
        if p then hello(p) end
        notice("Joined the fireside circle with "..CT.actorLabel(name)..".")
        return
    end
    if op=="X" then
        local item=incoming[k.."/"..token]
        if item and item.cid==cid then item.answered=true end
        if joining and joining.key==k and joining.cid==cid and joining.ticket==token then joining=nil notice("The fireside invitation was withdrawn.") end
        changed()
        if CT.RefreshPrompts then CT.RefreshPrompts() end
        return
    end
    if not active or active.id~=cid then return end
    local o,p=outgoing[k],active.peers[k]
    if op=="D" then
        if o and o.ticket==token and CT.now()-o.at<INVITE_TTL and not o.delivered then
            o.delivered=true
            notice(CT.actorLabel(name).." received your fireside invitation. Waiting for their response.")
        end
        return
    end
    if op=="A" or op=="N" then
        if not o or o.ticket~=token or CT.now()-o.at>=INVITE_TTL then return end
        if op=="N" then
            if p and not p.confirmed then retire(k,p) end
            outgoing[k]=nil notice(CT.actorLabel(name).." declined or canceled the fireside invitation.")
        else
            o.delivered=true
            p=addPeer(k,name,token,false)
            if not p then return end
            if not o.lastWelcome or CT.now()-o.lastWelcome>=3 then
                if enqueue(packet("W",cid,token,active.token),name) then o.lastWelcome=CT.now() end
            end
        end
        return
    end
    if op=="M" then
        if not p or not p.confirmed then return end
        local other,otherName=key(extra)
        if not other or other==k or other==selfKey() then return end
        if active.peers[other] or retired(other,token) then return end
        local candidate=addPeer(other,otherName,token,false)
        if candidate then hello(candidate) end
        return
    end
    if not p or p.token~=token then return end
    if op=="H" then
        p.seen=CT.now()
        confirmed(k,p)
    elseif op=="L" then
        local was=p.confirmed
        retire(k,p)
        if was then notice(CT.actorLabel(name).." left your fireside circle.") else changed() end
    end
end
function CT.circleTick(now)
    local dirty=false
    for k,item in pairs(incoming) do if now-item.at>=INVITE_TTL then incoming[k]=nil dirty=true end end
    if joining then
        if now-joining.at>=INVITE_TTL then joining=nil notice("Fireside join timed out. Ask for a fresh invitation.")
        elseif now-joining.last>=8 then
            enqueue(packet("A",joining.cid,joining.ticket),joining.sender)
            joining.last=now
        end
    end
    if active then
        for k,o in pairs(outgoing) do
            if now-o.at>=INVITE_TTL then
                outgoing[k]=nil
                local p=active.peers[k]
                if p and not p.confirmed then retire(k,p) end
                CT.print((o.delivered and "No completed fireside join from " or "No fireside invitation delivery confirmation from ")..CT.actorLabel(o.name)..".")
                dirty=true
            elseif not o.delivered and now-o.lastInvite>=12 and now-o.at<60 then
                -- Recover a missed first whisper without creating a new ticket
                -- or asking the recipient repeatedly. Old clients still work.
                if enqueue(packet("I",active.id,o.ticket),o.name) then o.lastInvite=now end
            end
        end
        for k,p in pairs(active.peers) do
            if now-p.seen>=(p.confirmed and PEER_TTL or INVITE_TTL) then
                if p.confirmed then
                    retire(k,p)
                    CT.print(CT.actorLabel(p.name).." is no longer responding in the fireside circle.")
                else
                    -- An unconfirmed introduction may have been dropped.
                    -- Let a later verified peer re-introduce it.
                    active.peers[k]=nil
                    outgoing[k]=nil
                end
                dirty=true
            end
        end
        if now-active.lastHello>=HELLO then
            active.lastHello=now
            local peers={}
            for _,p in pairs(active.peers) do
                hello(p)
                if p.confirmed then peers[#peers+1]=p end
            end
            -- Slowly re-introduce one confirmed peer to the others so a
            -- missed join announcement can heal; never broadcast discovery.
            if #peers>=2 then
                table.sort(peers,function(a,b) return a.name:lower()<b.name:lower() end)
                active.syncIndex=active.syncIndex%#peers+1
                local subject=peers[active.syncIndex]
                for _,p in ipairs(peers) do
                    if p~=subject then introduce(p,subject) introduce(subject,p) end
                end
            end
        end
    end
    if dirty then changed() end
    if CT.RefreshCircleInvites then CT.RefreshCircleInvites() end
end
-- Control messages share the network tick's send budget; normal story
-- transfers and receipt controls retain their existing format and priority.
function CT.circleSendNext(now)
    while queue[1] do
        local first=queue[1]
        local cid,ticket=first.packet:match("^FC:I:([^:]+):([^:]+)$")
        local o=cid and outgoing[key(first.target)]
        local stale=cid and (not active or active.id~=cid or not o or o.ticket~=ticket or o.delivered)
        if now<first.expires and not stale then break end
        queued[first.key]=nil table.remove(queue,1)
    end
    local q=queue[1]
    if not q or CT.locked() or not CT.networkReady then return false end
    local ok,res=direct(q.packet,q.target)
    if ok or (res~=3 and res~=8) then queued[q.key]=nil table.remove(queue,1) end
    return true
end

-- Client-visible unit tokens only. No proximity claims, hidden-player
-- search, who queries, friend/guild scans, or automatic discovery messages.
local plates={}
local function unitName(unit)
    if not CT.safe(unit) or type(unit)~="string" or not UnitIsPlayer then return nil end
    local ok,name=pcall(function()
        local player=UnitIsPlayer(unit)
        if not CT.safe(player) or not player then return nil end
        if type(UnitIsConnected)=="function" then
            local connected=UnitIsConnected(unit)
            if CT.safe(connected) and connected==false then return nil end
        end
        local n,r=UnitFullName(unit)
        if not CT.safe(n) or not CT.safe(r) or type(n)~="string" then return nil end
        local k,full=key(n..(type(r)=="string" and r~="" and "-"..r or ""))
        if k and k~=selfKey() then return full end
    end)
    if ok then return name end
end
function CT.circleTarget() return unitName("target") end
function CT.circleCandidates()
    local list,seen={},{}
    local function add(unit,source)
        local name=unitName(unit)
        local k=name and key(name)
        if k and not seen[k] and #list<100 then
            seen[k]=true list[#list+1]={name=name,source=source}
        end
    end
    add("target","Target") add("mouseover","Mouseover")
    -- Nameplate events plus the existing visible frames when available.
    for unit in pairs(plates) do add(unit,"Nameplate") end
    if C_NamePlate and type(C_NamePlate.GetNamePlates)=="function" then
        pcall(function()
            local found=C_NamePlate.GetNamePlates()
            if CT.safe(found) and type(found)=="table" then
                for _,plate in ipairs(found) do
                    if CT.safe(plate) then add(plate.namePlateUnitToken,"Nameplate") end
                end
            end
        end)
    end
    if IsInRaid and IsInRaid() then
        for i=1,40 do add("raid"..i,"Raid") end
    elseif IsInGroup and IsInGroup() then
        for i=1,4 do add("party"..i,"Party") end
    end
    table.sort(list,function(a,b)
        local order={Target=1,Mouseover=2,Nameplate=3,Party=4,Raid=4}
        if order[a.source]~=order[b.source] then return order[a.source]<order[b.source] end
        return a.name:lower()<b.name:lower()
    end)
    return list
end
local installed={}
function CT.installCircleMenus()
    if not Menu or type(Menu.ModifyMenu)~="function" then return false end
    -- Use the documented extension API, not hooks into protected buttons.
    for _,m in ipairs({"PLAYER","PARTY","PARTY1","RAID_PLAYER","RAID","FOCUS","TARGET"}) do
        if not installed[m] then
            local ok=pcall(Menu.ModifyMenu,"MENU_UNIT_"..m,function(_,root,context)
                if not CT.safe(context) or type(context)~="table" then return end
                local succeeded,name=pcall(function() return unitName(context.unit) end)
                if not succeeded or not name then return end
                local allowed=CT.circleCanInvite(name)
                if allowed and CT.CircleInviteAction and root and type(root.CreateButton)=="function" then
                    root:CreateButton("Invite to Fireside Circle",function() CT.CircleInviteAction(name) end)
                end
            end)
            if ok then installed[m]=true end
        end
    end
    return next(installed)~=nil
end
local watcher=CreateFrame("Frame")
for _,event in ipairs({"ADDON_LOADED","PLAYER_ENTERING_WORLD","NAME_PLATE_UNIT_ADDED","NAME_PLATE_UNIT_REMOVED"}) do watcher:RegisterEvent(event) end
watcher:SetScript("OnEvent",function(_,event,unit)
    if event=="ADDON_LOADED" or event=="PLAYER_ENTERING_WORLD" then
        CT.installCircleMenus()
        if event=="PLAYER_ENTERING_WORLD" then plates={} end
    elseif CT.safe(unit) and type(unit)=="string" and unit:match("^nameplate%d+$") then
        if event=="NAME_PLATE_UNIT_ADDED" then plates[unit]=true else plates[unit]=nil end
    end
end)
CT.installCircleMenus()
