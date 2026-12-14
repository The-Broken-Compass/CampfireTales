local addonName, CT = ...
-- The packager replaces @project-version@ with the release tag; the header adds its own "v".
CT.version = ("@project-version@"):gsub("^v", "")
CT.ICON_TEXTURE = "Interface\\AddOns\\CampfireTales\\Media\\CampfireIcon.tga"
-- Each edition's TOC names it in ## X-Edition: Retail or Forever.
CT.edition = (C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata)(addonName, "X-Edition") or "Forever"
CT.MAX_BODY = 12000
CT.MAX_ENTRIES = 500
CT.MAX_INBOX = 60
CT.kinds = { Tale=true, Rumor=true }
CT.truths = { Unverified=true, Eyewitness=true, Corroborated=true, Disputed=true, Fiction=true }
CT.truthOrder = {"Unverified","Eyewitness","Corroborated","Disputed","Fiction"}
function CT.safe(v)
    return not (issecretvalue and issecretvalue(v))
end
function CT.trim(v)
    if not CT.safe(v) or type(v) ~= "string" then return "" end
    return (v:gsub("^%s+",""):gsub("%s+$",""))
end
function CT.clean(v, max)
    if not CT.safe(v) or type(v) ~= "string" then return "" end
    v = v:gsub("\r\n","\n"):gsub("\r","\n"):gsub("[%z\1-\8\11\12\14-\31\127]","")
    if #v>max then
        while max>0 and v:byte(max+1)>=128 and v:byte(max+1)<192 do max=max-1 end
    end
    return v:sub(1,max)
end
function CT.plain(v)
    if not CT.safe(v) or type(v)~="string" then return "" end
    return v:gsub("|","||")
end
-- Retail can withhold values or restrict APIs in specific contexts.
-- Treat unavailable data as unknown; never try to unwrap secret values.
function CT.publicCall(fn,...)
    if not CT.safe(fn) or type(fn)~="function" then return nil end
    for i=1,select("#",...) do if not CT.safe(select(i,...)) then return nil end end
    local ok,a,b=pcall(fn,...)
    if ok and CT.safe(a) and CT.safe(b) then return a,b end
end
function CT.grouped() return CT.publicCall(IsInGroup)==true end
function CT.raided() return CT.publicCall(IsInRaid)==true end
function CT.guilded() return CT.publicCall(IsInGuild)==true end
-- Forever names are first name + surname, never Name-Realm. A hyphenated
-- two-component spelling is accepted as a legacy alias, not a realm guess.
function CT.networkName(name)
    if not CT.safe(name) or type(name)~="string" or #name>100 or name=="" or name:find("[%c|,:;]") then return nil end
    if CT.edition=="Forever" then
        local a,b=name:match("^([^%s%-]+) ([^%s%-]+)$")
        if not a then a,b=name:match("^([^%s%-]+)%-([^%s%-]+)$") end
        if a and b then return a.." "..b end
        return nil
    end
    if name:find("%s") then return nil end
    local realm=CT.publicCall(GetNormalizedRealmName)
    if type(realm)~="string" or realm=="" then local _,rr=CT.publicCall(UnitFullName,"player"); realm=rr end
    if not name:find("-",1,true) and type(realm)=="string" and realm~="" then name=name.."-"..realm end
    return name
end
function CT.networkKey(name)
    local n=CT.networkName(name); return n and n:lower()
end
function CT.networkUnit(unit)
    local n,r=CT.publicCall(UnitFullName,unit)
    if CT.edition=="Forever" then
        return CT.networkName(CT.publicCall(GetUnitName,unit,true)) or CT.networkName(n) or
            (type(n)=="string" and type(r)=="string" and CT.networkName(n.." "..r)) or nil
    end
    if type(n)~="string" or n=="" then return nil end
    if type(r)=="string" and r~="" and not n:find("-",1,true) then n=n.."-"..r end
    return CT.networkName(n)
end
local knownSelf
function CT.name()
    local n=CT.networkUnit("player")
    if n then knownSelf=n end
    return knownSelf or "Unknown"
end
function CT.now() return time() end
function CT.zone()
    local z=CT.publicCall(GetZoneText)
    return type(z)=="string" and z or ""
end
function CT.print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffdfaa68Campfire Tales:|r "..CT.plain(msg))
end
function CT.refresh()
    if CT.RefreshUI then CT.RefreshUI() end
end
function CT.init()
    if type(CampfireTalesDB) ~= "table" then CampfireTalesDB = {} end
    local d = CampfireTalesDB
    if type(d.entries) ~= "table" then d.entries = {} end
    if type(d.inbox) ~= "table" then d.inbox = {} end
    if type(d.books) ~= "table" then d.books = {} end
    d.bookSerial = tonumber(d.bookSerial) or 0
    if type(d.settings) ~= "table" then d.settings = {} end
    if d.settings.receive == nil then d.settings.receive = true end
    if d.settings.favoritesFirst == nil then d.settings.favoritesFirst = true end
    if d.settings.listeningBeacon == nil then d.settings.listeningBeacon = true end
    if d.settings.collectBooks == nil then d.settings.collectBooks = true end
    if d.settings.trp3 == nil then d.settings.trp3 = true end
    if d.settings.rpWarnings == nil then d.settings.rpWarnings = true end
    if d.settings.rpSuppressOOC == nil then d.settings.rpSuppressOOC = false end
    d.serial = tonumber(d.serial) or 0
    d.schema = 1
    CT.db = d
    if CT.normalizePermission then
        for _,list in ipairs({d.entries,d.inbox}) do for _,e in ipairs(list) do CT.normalizePermission(e) end end
    end
    if CT.RefreshMinimap then CT.RefreshMinimap() end
end
function CT.entry(raw)
    if type(raw) ~= "table" then return nil,"Invalid entry." end
    local title = CT.trim(CT.clean(raw.title, 100))
    local body = CT.trim(CT.clean(raw.body, CT.MAX_BODY))
    if title == "" or body == "" then return nil,"A title and text are required." end
    local e = {
        id=CT.clean(raw.id,120), title=title, body=body,
        kind=CT.kinds[raw.kind] and raw.kind or "Tale",
        truth=CT.truths[raw.truth] and raw.truth or "Unverified",
        author=CT.trim(CT.clean(raw.author,100)),
        location=CT.trim(CT.clean(raw.location,100)),
        tags=CT.trim(CT.clean(raw.tags,150)),
        heardFrom=CT.clean(raw.heardFrom,100),
        created=tonumber(raw.created) or CT.now(),
        updated=CT.now(), receivedFrom=CT.clean(raw.receivedFrom,100),
        learned=tonumber(raw.learned) or CT.now(),
        trail=CT.clean(raw.trail,400), notes=CT.clean(raw.notes,1500), private=raw.private == true,
        favorite=raw.favorite == true,
        permission=raw.permission, received=raw.received, inherited=raw.inherited,
        rootId=CT.clean(raw.rootId,120), parentId=CT.clean(raw.parentId,120)
    }
    if CT.normalizePermission then CT.normalizePermission(e) end
    return e
end
function CT.newID(anonymous)
    local id
    repeat
        CT.db.serial=CT.db.serial+1
        if anonymous then id=string.format("anon:%x:%x:%x",CT.now(),math.random(1,1000000000),CT.db.serial)
        else id=CT.name():sub(1,70)..":"..CT.now()..":"..CT.db.serial end
    until not CT.find(id) and not CT.find(id,CT.db.inbox)
    return id
end
function CT.find(id, list)
    for i,e in ipairs(list or CT.db.entries) do
        if e.id == id then return e,i end
    end
end
function CT.same(a,b)
    return a.kind==b.kind and a.title==b.title and a.body==b.body and a.author==b.author and a.truth==b.truth and a.location==b.location and a.tags==b.tags and a.heardFrom==b.heardFrom and a.permission==b.permission
end
function CT.save(raw)
    local e,err=CT.entry(raw)
    if not e then return nil,err end
    local old,i=CT.find(e.id)
    if not old then
        if #CT.db.entries>=CT.MAX_ENTRIES then return nil,"Journal is full (500 entries)." end
        local root=e.rootId
        e.id=CT.newID(e.permission=="Anonymous")
        if root=="" or not root then e.rootId=e.id end
        if e.permission=="Anonymous" then
            if not e.rootId:match("^anon:") then e.rootId=CT.opaqueID(e.rootId) end
            if e.parentId~="" and not e.parentId:match("^anon:") then e.parentId=CT.opaqueID(e.parentId) end
        end
        table.insert(CT.db.entries,e)
    else
        if old.inherited and e.permission~=old.permission then return nil,"The storyteller's sharing permission cannot be changed." end
        if old.received then
            -- Received copies may be annotated but never rewritten or unlocked.
            for k,v in pairs(old) do if k~="notes" and k~="favorite" then e[k]=v end end
            e.updated=CT.now()
        else
            e.inherited=old.inherited e.received=old.received
            e.rootId=old.rootId e.parentId=old.parentId
            if not CT.same(old,e) then
                e.id=CT.newID(e.permission=="Anonymous")
                e.parentId=old.id
                if e.permission=="Anonymous" then
                    if not e.rootId:match("^anon:") then e.rootId=CT.opaqueID(e.rootId) end
                    if not e.parentId:match("^anon:") then e.parentId=CT.opaqueID(e.parentId) end
                end
            end
        end
        if CT.moveQuestMeta then CT.moveQuestMeta(old,e) end
        CT.db.entries[i]=e
    end
    return e
end
local recentOffers={}
local function seenOffer(id)
    local now=CT.now()
    for k,v in pairs(recentOffers) do if now-v>1800 then recentOffers[k]=nil end end
    return recentOffers[id]~=nil
end
function CT.offer(raw,sender,receipt)
    local e=CT.entry(raw)
    if not e or e.id=="" or e.permission=="Private" or seenOffer(e.id) then return false end
    if CT.find(e.id) or CT.find(e.id,CT.db.inbox) then return false end
    for _,list in ipairs({CT.db.entries,CT.db.inbox}) do
        for _,saved in ipairs(list) do if CT.same(saved,e) then return false end end
    end
    if #CT.db.inbox>=CT.MAX_INBOX then return false end
    e.receivedFrom=CT.clean(sender,100)
    -- Local inbox-only token; never part of the story payload or backup.
    if type(receipt)=="string" then e.offerReceipt=receipt end
    local trail=(e.trail~="" and (e.trail.." > ") or "")..e.receivedFrom
    e.trail=trail:sub(-400)
    e.learned=CT.now()
    e.notes="" e.favorite=false e.received=true e.inherited=true
    if e.permission=="Anonymous" then e.author="Anonymous" e.heardFrom="" e.trail="" end
    table.insert(CT.db.inbox,e)
    CT.print("A "..e.kind:lower().." arrived from "..e.receivedFrom..": "..e.title..". Open /campfire to review.")
    CT.refresh()
    if CT.NotifyOffer then CT.NotifyOffer(e) end
    return true
end
function CT.accept(id)
    local e,i=CT.find(id,CT.db.inbox)
    if not e then return nil,"Offer no longer exists." end
    if #CT.db.entries>=CT.MAX_ENTRIES then return nil,"Journal is full." end
    table.remove(CT.db.inbox,i)
    local receipt=e.offerReceipt
    e.offerReceipt=nil
    table.insert(CT.db.entries,e)
    if receipt and CT.queueAcceptanceReceipt then CT.queueAcceptanceReceipt(receipt,e.receivedFrom) end
    return e
end
function CT.remove(id,list)
    list=list or CT.db.entries
    local _,i=CT.find(id,list)
    if i then
        if list==CT.db.inbox then
            local count=0
            for _ in pairs(recentOffers) do count=count+1 end
            if count>=300 then recentOffers={} end
            recentOffers[id]=CT.now()
        end
        if list==CT.db.entries and CT.removeQuestMeta then CT.removeQuestMeta(id) end
        table.remove(list,i)
    end
end
-- Break text at word boundaries and keep multibyte UTF-8 characters intact.
function CT.split(body, limit)
    local chunks={}
    limit=math.max(4,limit or 240)
    for paragraph in (body.."\n"):gmatch("(.-)\n") do
        local line=CT.trim(paragraph)
        while #line>limit do
            local n=limit
            while n>0 and line:byte(n+1) and line:byte(n+1)>=128 and line:byte(n+1)<192 do n=n-1 end
            local space=line:sub(1,n):match("^.*()%s")
            if space and space>math.floor(n/2) then n=space-1 end
            if n<1 then n=limit end
            table.insert(chunks,CT.trim(line:sub(1,n)))
            line=CT.trim(line:sub(n+1))
        end
        if line~="" then table.insert(chunks,line) end
    end
    return chunks
end
function CT.locked()
    -- Retail requires a known unlocked state. Forever can also use clients
    -- without this predicate; if provided but unknown or locked, refuse.
    local predicate=C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    if CT.edition=="Forever" and CT.safe(predicate) and predicate==nil then return false end
    return CT.publicCall(predicate)~=false
end
function CT.tell(text,channel)
    if CT.locked() then return false,"Chat is restricted right now." end
    if not CT.safe(channel) or type(channel)~="string" then return false,"Choose a narration channel." end
    if channel=="PARTY" and not CT.grouped() then return false,"You are not in a party." end
    if channel=="RAID" and not CT.raided() then return false,"You are not in a raid." end
    if channel=="GUILD" and not CT.guilded() then return false,"You are not in a guild." end
    if not CT.safe(text) or type(text)~="string" or text=="" then return false,"No text to tell." end
    local fn=(C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
    if not CT.safe(fn) or type(fn)~="function" then return false,"Chat API unavailable." end
    local ok,result=pcall(fn,CT.plain(text),channel)
    if not ok or not CT.safe(result) or (result~=nil and result~=true and result~=0) then return false,"Chat could not be sent." end
    return true
end
function CT.startCapture(speaker,channel,session,permission)
    if CT.locked() then return false,"Chat is restricted right now. Start listening outside the restricted context." end
    if CT.capture then return false,"You are already listening to a storyteller." end
    if CT.db.captureDraft then return false,"Review or discard your previous capture first." end
    speaker=CT.trim(speaker)
    if speaker=="" then return false,"Enter the storyteller's character name first." end
    if CT.edition=="Forever" then
        speaker=CT.networkName(speaker)
        if not speaker then return false,"Enter the storyteller’s full character name (Firstname Surname)." end
    end
    CT.capture={speaker=speaker,display=(CT.actorName and CT.actorName(speaker) or speaker),channel=channel,lines={},bytes=0,zone=CT.zone(),session=session,permission=permission,started=CT.now(),lastActivity=CT.now()}
    if CT.CaptureBeaconChanged then CT.CaptureBeaconChanged() end
    return true
end
function CT.onChat(event,msg,sender)
    local c=CT.capture
    if not c or CT.locked() or not CT.safe(event) or type(event)~="string" or not CT.safe(msg) or not CT.safe(sender) or type(msg)~="string" or type(sender)~="string" then return end
    if CT.edition=="Forever" then
        local target,candidate=CT.networkKey(c.speaker),CT.networkKey(sender)
        if not target or target~=candidate then return end
    else
    local target=c.speaker:lower()
    local candidate=sender:lower()
    if target~=candidate then
        local targetName,targetRealm=target:match("^([^-]+)%-(.+)$")
        local candidateName=candidate:match("^[^-]+")
        if targetRealm then
            local _,ownRealm=CT.name():lower():match("^([^-]+)%-(.+)$")
            if candidate:find("-",1,true) or targetName~=candidateName or targetRealm~=ownRealm then return end
        elseif target~=candidateName then return end
    end
    end
    local channel=event:gsub("^CHAT_MSG_",""):gsub("_LEADER$","")
    if channel=="TEXT_EMOTE" then channel="EMOTE" end
    if c.channel~="ANY" and c.channel~=channel then return end
    local remaining=CT.MAX_BODY-c.bytes-1
    if remaining<1 then return end
    local line=CT.clean(msg,remaining)
    if line~="" then
        c.lines[#c.lines+1]=line c.bytes=c.bytes+#line+1 c.lastActivity=CT.now()
        if CT.UpdateCapture then CT.UpdateCapture() end
    end
end
function CT.stopCapture()
    local c=CT.capture CT.capture=nil
    if CT.CaptureBeaconChanged then CT.CaptureBeaconChanged() end
    if not c then return end
    local display=c.display or c.speaker
    local base=CT.clean(c.permission=="Anonymous" and "An Anonymous Tale" or "A Tale Told by "..display,94)
    local title=base
    local used={}
    for _,e in ipairs(CT.db.entries) do used[e.title:lower()]=true end
    local n=2
    while used[title:lower()] do
        title=base.." ("..n..")"
        n=n+1
    end
    return {kind="Tale",title=title,body=table.concat(c.lines,"\n"),author=c.permission=="Anonymous" and "Anonymous" or display,heardFrom=c.permission=="Anonymous" and "" or display,location=c.zone,truth="Unverified",permission=c.permission or "Private",inherited=c.session~=nil,received=c.session~=nil}
end

-- A completed invited listening session is held as a private draft until reviewed.
function CT.finishInvitedCapture()
    if not CT.capture or not CT.capture.session then return end
    local draft=CT.stopCapture()
    if not draft or CT.trim(draft.body)=="" then
        CT.print("Listening ended. No passages were heard.")
        if CT.CaptureEnded then CT.CaptureEnded() end
        return false
    end
    CT.db.captureDraft=draft
    CT.print("The storyteller has finished. Your captured tale is ready to review.")
    if CT.CaptureEnded then CT.CaptureEnded(draft) end
    if CT.NotifyCaptureReady then CT.NotifyCaptureReady() end
    return true
end


-- Collection-owned button factory: flat surfaces, readable text and native highlight/disabled states.
function CT.styleButton(b)
    if not (b and b.SetNormalTexture and b.SetPushedTexture and b.SetDisabledTexture and b.SetHighlightTexture and b.SetNormalFontObject) then return b end
    local prefix="Interface\\AddOns\\CampfireTales\\Media\\BCButton"
    b:SetNormalTexture(prefix.."Normal");b:SetPushedTexture(prefix.."Pressed");b:SetDisabledTexture(prefix.."Disabled");b:SetHighlightTexture(prefix.."Hover","BLEND")
    b:SetNormalFontObject("GameFontHighlightSmall")
    if b.SetHighlightFontObject then b:SetHighlightFontObject("GameFontHighlightSmall") end
    if b.SetDisabledFontObject then b:SetDisabledFontObject("GameFontDisableSmall") end
    return b
end
function CT.newButton(parent)
    if type(CreateFrame)~="function" then return end
    local b=CreateFrame("Button",nil,parent)
    if not (b.SetNormalFontObject and b.SetNormalTexture and b.SetPushedTexture and b.SetDisabledTexture and b.SetHighlightTexture) then if b.Hide then b:Hide() end;return CreateFrame("Button",nil,parent,"UIPanelButtonTemplate") end
    if not (b.CreateFontString and b.SetFontString) then if b.Hide then b:Hide() end;return CreateFrame("Button",nil,parent,"UIPanelButtonTemplate") end
    local text=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    text:SetPoint("LEFT",b,"LEFT",4,0);text:SetPoint("RIGHT",b,"RIGHT",-4,0)
    if text.SetDrawLayer then text:SetDrawLayer("OVERLAY",7) end
    if text.SetJustifyH then text:SetJustifyH("CENTER") end
    if text.SetWordWrap then text:SetWordWrap(false) end
    b:SetFontString(text)
    if b.RegisterForClicks then b:RegisterForClicks("LeftButtonUp") end
    if b.EnableMouse then b:EnableMouse(true) end
    return CT.styleButton(b)
end

function CT.toggleFavorite(id)
    local e=CT.db and CT.find(id);if not e then return nil end
    e.favorite=not e.favorite;return e
end
function CT.sortJournal(list,favoritesFirst)
    table.sort(list,function(a,b)
        if favoritesFirst and (a.favorite==true)~=(b.favorite==true) then return a.favorite==true end
        if a.learned==b.learned then if a.title==b.title then return a.id<b.id end;return a.title<b.title end
        return a.learned>b.learned
    end)
end

-- Decorative book surfaces and bookmark-shaped navigation. Never capture mouse input.
function CT.bookmark(b)
    if not (b and b.SetNormalTexture and b.SetPushedTexture and b.SetDisabledTexture and b.SetHighlightTexture) then return b end
    local p="Interface\\AddOns\\CampfireTales\\Media\\BCBookmark"
    b:SetNormalTexture(p.."Normal");b:SetPushedTexture(p.."Pressed");b:SetDisabledTexture(p.."Disabled");b:SetHighlightTexture(p.."Hover","BLEND")
    return b
end
-- Each independent window must composite as a unit. Without native top-level
-- behavior, children of two DIALOG-strata books can render interleaved.
-- Leave parent alpha, camera state, other addons and saved drafts untouched.
function CT.stackWindow(f)
    if not f or f.bcWindowStack then return end
    f.bcWindowStack=true
    local top=false
    if type(f.SetToplevel)=="function" then
        local ok,result=pcall(f.SetToplevel,f,true);top=ok and result~=false
    end
    if type(f.SetFlattensRenderLayers)=="function" then
        pcall(f.SetFlattensRenderLayers,f,true)
    end
    -- SetToplevel raises on click/show and implicitly flattens on supported
    -- clients. Explicit Raise on opening also covers older implementations.
    local function raise(self)
        if type(self.Raise)=="function" then pcall(self.Raise,self) end
    end
    if type(f.HookScript)=="function" then
        f:HookScript("OnShow",raise)
        if not top then f:HookScript("OnMouseDown",raise) end
    end
end
-- Nine-slice leather cover and leaf edges; never stretch the border into the content.
local function fixedBookTrim(f,path)
    if not f.CreateTexture then return end
    local cut={0,40/512,472/512,1};local slices={}
    for y=1,3 do for x=1,3 do
        local t=f:CreateTexture(nil,"BACKGROUND",nil,1)
        t:SetTexture(path);t:SetTexCoord(cut[x],cut[x+1],cut[y],cut[y+1]);slices[#slices+1]=t
    end end
    local function layout()
        local edge=f:GetHeight()<100 and 8 or 16
        local left={{"TOPLEFT",0},{"TOPLEFT",edge},{"TOPRIGHT",-edge}}
        local right={{"TOPLEFT",edge},{"TOPRIGHT",-edge},{"TOPRIGHT",0}}
        local top={{"TOPLEFT",0},{"TOPLEFT",-edge},{"BOTTOMLEFT",edge}}
        local bottom={{"TOPLEFT",-edge},{"BOTTOMLEFT",edge},{"BOTTOMLEFT",0}}
        for y=1,3 do for x=1,3 do
            local t=slices[(y-1)*3+x];t:ClearAllPoints()
            local function anchor(point,h,v)
                local horizontal=h[1]:find("RIGHT",1,true) and "RIGHT" or "LEFT"
                local vertical=v[1]:find("BOTTOM",1,true) and "BOTTOM" or "TOP"
                t:SetPoint(point,f,vertical..horizontal,h[2],v[2])
            end
            anchor("TOPLEFT",left[x],top[y]);anchor("BOTTOMRIGHT",right[x],bottom[y])
        end end
    end
    f.bcTrimLayout=layout;layout()
    if f.HookScript then f:HookScript("OnSizeChanged",layout) end
end
function CT.bookGutter(f,x,top,bottom,width)
    if not f or not f.CreateTexture then return end
    if not f.bcGutter then
        local t=f:CreateTexture(nil,"BACKGROUND",nil,2)
        t:SetTexture("Interface\\AddOns\\CampfireTales\\Media\\BookSpread.tga")
        t:SetTexCoord(0.28125,0.322265625,20/512,492/512);f.bcGutter=t
        f:HookScript("OnSizeChanged",function(self,_,h)
            if self.bcGutterConfig and h>self.bcGutterConfig[1]+self.bcGutterConfig[2]+12 then t:Show() else t:Hide() end
        end)
    end
    local t=f.bcGutter
    if not x then f.bcGutterConfig=nil;t:Hide();return end
    f.bcGutterConfig={top,bottom};t:ClearAllPoints();t:SetPoint("TOPLEFT",f,"TOPLEFT",x-width/2,-top)
    t:SetPoint("BOTTOMRIGHT",f,"BOTTOMLEFT",x+width/2,bottom)
    if f:GetHeight()>top+bottom+12 then t:Show() else t:Hide() end
end
-- A dedicated facing leaf for bookmarks, fixed to the real navigation column.
function CT.bookLeaf(f,x,top,bottom,width)
    if not f or not f.CreateTexture then return end
    if not f.bcLeaf then
        local t=f:CreateTexture(nil,"BACKGROUND",nil,2)
        t:SetTexture("Interface\\AddOns\\CampfireTales\\Media\\BCLeaf.tga");f.bcLeaf=t
        if f.HookScript then f:HookScript("OnSizeChanged",function(self,_,h)
            local b=self.bcLeafBounds;if b and h>b[1]+b[2]+12 then t:Show() else t:Hide() end
        end) end
    end
    local t=f.bcLeaf
    if not x then f.bcLeafBounds=nil;t:Hide();return end
    f.bcLeafBounds={top,bottom};t:ClearAllPoints();t:SetPoint("TOPLEFT",f,"TOPLEFT",x,-top)
    t:SetPoint("BOTTOMRIGHT",f,"BOTTOMLEFT",x+width,bottom)
    if f:GetHeight()>top+bottom+12 then t:Show() else t:Hide() end
end
-- Colophon occupies unused bookmark-leaf space, not the editable page.
function CT.bookColophon(f,x,y,size)
    if not f or not f.CreateTexture then return end
    if not f.bcColophon then
        local t=f:CreateTexture(nil,"BACKGROUND",nil,3)
        t:SetTexture("Interface\\AddOns\\CampfireTales\\Media\\BCColophon.tga");f.bcColophon=t
        if f.HookScript then f:HookScript("OnSizeChanged",function(self,_,h) if h<100 then t:Hide() elseif self.bcColophonEnabled then t:Show() end end) end
    end
    local t=f.bcColophon;f.bcColophonEnabled=x~=nil
    if not x then t:Hide();return end
    t:ClearAllPoints();t:SetPoint("TOPLEFT",f,"TOPLEFT",x,y);t:SetSize(size,size);t:Show()
end
function CT.bookWindow(f,kind)
    if not f or f.bcBook then return end
    f.bcBook=true
    CT.stackWindow(f)
    local path="Interface\\AddOns\\CampfireTales\\Media\\".."BookPage.tga"
    if f.SetBackdrop and f.SetBackdropColor then
        f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",tile=false});f:SetBackdropColor(.045,.065,.075,1)
    end
    -- A solid backdrop avoids a second stretched border beneath the fixed trim.
    pcall(fixedBookTrim,f,path)
    -- On clients exposing animations, a fading page-edge accent suggests turning a page.
    -- No layout or content is animated; no per-frame Lua work or capture interference.
    if not (f.CreateTexture and f.CreateAnimationGroup) then return end
    local ok=pcall(function()
        local t=f:CreateTexture(nil,"BACKGROUND",nil,4)
        t:SetPoint("TOPLEFT",f,"TOPLEFT",17,-17);t:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-17,17)
        t:SetColorTexture(0.871,0.675,0.400,0.12);t:Hide()
        local g=t:CreateAnimationGroup();local a=g:CreateAnimation("Alpha");a:SetFromAlpha(1);a:SetToAlpha(0);a:SetDuration(.18)
        g:SetScript("OnFinished",function() t:Hide();t:SetAlpha(1) end)
        f.bcPageTurn=function()
            if type(GetCVarBool)=="function" then local ok,v=pcall(GetCVarBool,"reducedMotion");if ok and v==true then return end end
            g:Stop();t:SetAlpha(1);t:Show();g:Play()
        end
        f:HookScript("OnShow",function() f.bcPageTurn() end)
        f:HookScript("OnHide",function() g:Stop();t:Hide() end)
    end)
end
