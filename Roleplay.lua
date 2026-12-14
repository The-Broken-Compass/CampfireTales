local _, CT = ...
-- Optional, read-only bridge to Total RP 3. Never modifies its profiles,
-- requests remote data, changes RP status, or uses an RP name as a route.
local function call(fn,...)
    return CT.publicCall(fn,...)
end
local function api()
    if CT.db and CT.db.settings.trp3==false then return nil end
    local trp=_G.TRP3_API
    if type(trp)=="table" then return trp end
end
function CT.rpAvailable()
    local a=api()
    return (a and type(a.profile)=="table" and type(a.profile.getPlayerCurrentProfile)=="function") or (CT.db and CT.db.settings.trp3~=false and CT.ProfileReader and CT.ProfileReader.available()) or false
end
local function canon(name) return CT.networkName(CT.trim(name)) end
function CT.samePlayer(a,b)
    a,b=canon(a),canon(b)
    return a~=nil and b~=nil and a:lower()==b:lower()
end
local function plainName(s)
    if type(s)~="string" or not CT.safe(s) then return "" end
    s=s:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("|T.-|t",""):gsub("|A.-|a",""):gsub("|H.-|h(.-)|h","%1"):gsub("|","")
    return CT.trim(CT.clean(s:gsub("%s+"," "),100))
end
local function getInfo(name,providerID)
    local a=api()
    if not a then return nil end
    local p,reg=a.profile,a.register
    local data,profileID
    if CT.samePlayer(name,CT.name()) then
        if type(p)=="table" then
            data=call(p.getPlayerCurrentProfile)
            profileID=call(p.getPlayerCurrentProfileID)
        end
    elseif type(reg)=="table" then
        local id=providerID or canon(name)
        if not id then return nil end
        if call(reg.isIDIgnored,id)==true or call(reg.isUnitIDKnown,id)==false then return nil end
        -- Current and older API shapes: either a registered profile directly,
        -- or a registered character's profile ID and a profile lookup.
        local c=call(reg.getUnitIDCharacter,id)
        if type(c)=="table" and CT.safe(c.profileID) then profileID=c.profileID end
        local direct=call(reg.getUnitIDCurrentProfile,id)
        if type(direct)=="table" then data=direct
        elseif type(direct)=="string" then profileID=direct end
        if type(data)~="table" and type(profileID)=="string" then
            data=call(reg.getProfile,profileID)
        end
    end
    if type(data)~="table" then return nil end
    local player=type(data.player)=="table" and data.player or data
    local ch=type(player.characteristics)=="table" and player.characteristics or {}
    local state=type(player.character)=="table" and player.character or {}
    local display=plainName(plainName(ch.FN).." "..plainName(ch.LN))
    local status=CT.safe(state.RP) and (state.RP==1 and "IC" or state.RP==2 and "OOC" or nil) or nil
    return {display=display~="" and display or nil,status=status,profileID=type(profileID)=="string" and profileID or nil}
end
local function nativeInfo(name)
    -- Even if TRP3 loads late, returns an unexpected profile, or changes APIs,
    -- the addon falls back to game names and unknown status without errors.
    local ok,info=pcall(getInfo,name)
    if ok and info then return info end
    return {}
end
function CT.rpInfo(name)
 if CT.db and CT.db.settings.trp3==false then return {} end
 local P=CT.ProfileReader
 if P and P.ignored(name) then return {} end
 local v=nativeInfo(name);if v.display then v.provider='TRP3';return v end
 if CT.edition=='Forever' and P then for _,alias in ipairs(P.keys(name)) do if alias~=name then local ok,info=pcall(getInfo,name,alias);if ok and info and info.display then info.provider='TRP3';return info end end end end
 if P and not CT.locked() then
  local own=name==CT.name() or CT.samePlayer(name,CT.name()) or (P.key(name)~=nil and P.key(name)==P.key(P.unit("player")));local r=P.read(name,own)
  if r then return r end
 end
 return v
end
function CT.actorName(name)
    name=name or CT.name()
    return CT.rpInfo(name).display or name
end
function CT.actorLabel(name)
    local display=CT.actorName(name)
    if display~=name then return display.." ("..name..")" end
    return name
end
function CT.rpAcceptInvites()
    return not (CT.db and CT.db.settings.rpSuppressOOC and CT.rpInfo(CT.name()).status=="OOC")
end
function CT.rpWarning(routes)
    if not CT.db or CT.db.settings.rpWarnings==false then return nil end
    local warnings={}
    if CT.rpInfo(CT.name()).status=="OOC" then warnings[#warnings+1]="You are out of character." end
    local count=0
    for _,r in ipairs(routes or {}) do
        if r.channel=="WHISPER" and CT.rpInfo(r.target).status=="OOC" then
            count=count+1
            if count<=3 then warnings[#warnings+1]=CT.actorLabel(r.target).." is out of character." end
        end
    end
    if count>3 then warnings[#warnings+1]=(count-3).." other named recipient(s) are out of character." end
    if #warnings==0 then return nil end
    return table.concat(warnings," ")
end
function CT.targetPlayer()
    if CT.locked() or CT.publicCall(UnitIsPlayer,"target")~=true then return nil end
    if CT.publicCall(UnitIsUnit,"target","player")==true then return nil end
    local name=CT.networkUnit("target")
    if not name or CT.samePlayer(name,CT.name()) then return nil end
    return name,CT.rpInfo(name)
end
function CT.openRPProfile(name)
    local a=api()
    local info=CT.rpInfo(name)
    if not a or not info.profileID or type(a.register)~="table" or type(a.navigation)~="table" then return false end
    local open,show=a.register.openPageByProfileID,a.navigation.openMainFrame
    if type(open)~="function" or type(show)~="function" then return false end
    return pcall(function() open(info.profileID) show() end)
end

-- A tale request contains no profile data, library contents, or story text.
-- A response only acknowledges the request; a storyteller chooses what to pass.
local incoming,outgoing,seq={}, {},0
local function idOK(id) return type(id)=="string" and #id<=40 and id:match("^[%x%-]+$") end
function CT.rpTick(now)
    for k,v in pairs(incoming) do if now-v.at>=300 then incoming[k]=nil end end
    for k,v in pairs(outgoing) do if now-v.at>=300 then outgoing[k]=nil end end
end
function CT.requestTale(target)
    if not CT.db or not target or not canon(target) or CT.samePlayer(target,CT.name()) then return false,"Choose another player." end
    CT.rpTick(CT.now())
    local n=0
    for _,v in pairs(outgoing) do
        n=n+1
        if CT.samePlayer(v.target,target) and CT.now()-v.at<60 then return false,"You recently requested a tale from that player." end
    end
    if n>=30 then return false,"Too many recent requests. Try again later." end
    seq=seq+1
    local id=string.format("%x-%x-%x",CT.now(),math.random(1,99999999),seq)
    if not CT.sendControlPacket("TQ:"..id,{channel="WHISPER",target=target}) then return false,"Could not send the request." end
    outgoing[id]={target=target,at=CT.now()}
    return true
end
function CT.requestValid(key)
    local r=incoming[key]
    return r and not r.answered and CT.now()-r.at<300
end
function CT.respondRequest(key,accept)
    if not CT.requestValid(key) then return false,"The request has expired." end
    local r=incoming[key]
    if not CT.sendControlPacket("TA:"..r.id..":"..(accept and "Y" or "N"),{channel="WHISPER",target=r.sender}) then
        if accept then return false,"Could not reach the requester. Try again." end
    end
    r.answered=true
    return true,r.sender
end
function CT.receiveRPRequest(msg,channel,sender)
    if channel~="WHISPER" then return end
    local id=msg:match("^TQ:([%x%-]+)$")
    if idOK(id) then
        if not CT.db.settings.receive or not CT.rpAcceptInvites() then return end
        local key=sender.."/"..id
        if incoming[key] then return end
        local count=0
        for _,v in pairs(incoming) do
            count=count+1
            if CT.samePlayer(v.sender,sender) and CT.now()-v.at<60 then return end
        end
        if count>=30 then return end
        local item={id=id,key=key,sender=sender,at=CT.now()}
        incoming[key]=item
        if CT.NotifyRequest then CT.NotifyRequest(item) end
        return
    end
    local answer
    id,answer=msg:match("^TA:([%x%-]+):([YN])$")
    local o=idOK(id) and outgoing[id]
    if o and not o.answered and CT.now()-o.at<300 and CT.samePlayer(o.target,sender) then
        o.answered=true
        CT.print(CT.actorLabel(sender)..(answer=="Y" and " accepted your tale request." or " declined your tale request."))
    end
end
