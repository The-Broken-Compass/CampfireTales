local _, CT = ...
-- Local listening indicator, independent of the journal. Never modifies the
-- storyteller, raid markers, native nameplate settings, or chat traffic.
if type(CreateFrame)~="function" or not UIParent then return end
local driver=CreateFrame("Frame",nil,UIParent)
local marker=CreateFrame("Frame",nil,UIParent)
local badge=CreateFrame("Frame",nil,UIParent)
local iconPath="Interface\\AddOns\\CampfireTales\\Media\\ListeningBell.tga"
marker:SetSize(28,28);marker:SetFrameStrata("HIGH");marker:EnableMouse(false)
local icon=marker:CreateTexture(nil,"OVERLAY");icon:SetAllPoints(marker);icon:SetTexture(iconPath)
badge:SetSize(258,26);badge:SetPoint("TOP",UIParent,"TOP",0,-105);badge:SetFrameStrata("MEDIUM");badge:EnableMouse(false)
local bg=badge:CreateTexture(nil,"BACKGROUND");bg:SetAllPoints(badge);bg:SetColorTexture(.065,.045,.03,.85)
local small=badge:CreateTexture(nil,"ARTWORK");small:SetSize(20,20);small:SetPoint("LEFT",badge,"LEFT",4,0);small:SetTexture(iconPath)
local status=badge:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");status:SetPoint("LEFT",badge,"LEFT",29,0);status:SetPoint("RIGHT",badge,"RIGHT",-5,0);status:SetJustifyH("LEFT")
if status.SetWordWrap then status:SetWordWrap(false) end
marker:Hide();badge:Hide()
local attached,plate,elapsed,leaving=nil,nil,0,false
local function hide()
    marker:Hide();badge:Hide();attached,plate=nil,nil
    -- The marker is ours; never alter a native nameplate.
    pcall(marker.ClearAllPoints,marker)
end
local function normalizeRealm(s)
    return type(s)=="string" and s:lower():gsub("[%s']","") or ""
end
local function matches(token,speaker)
    if CT.publicCall(UnitIsPlayer,token)~=true then return false end
    if CT.edition=="Forever" then
        local k=CT.networkKey(speaker); return k~=nil and k==CT.networkKey(CT.networkUnit(token))
    end
    local n,r=CT.publicCall(UnitFullName,token)
    if type(n)~="string" or n=="" then return false end
    local localRealm=normalizeRealm(CT.publicCall(GetNormalizedRealmName))
    local name,realm=speaker:match("^([^-]+)%-(.+)$")
    name=name or speaker
    if n:lower()~=name:lower() then return false end
    -- A bare character name denotes the local realm. Do not mark a same-name
    -- visitor from another realm or guess at unavailable/secret identities.
    local expected=realm and normalizeRealm(realm) or localRealm
    local actual=normalizeRealm(r)
    if actual=="" then actual=localRealm end
    return expected~="" and actual~="" and expected==actual
end
local function visiblePlate(token)
    if not C_NamePlate then return nil end
    local p=CT.publicCall(C_NamePlate.GetNamePlateForUnit,token)
    if not p then return nil end
    local ok,allowed=pcall(function()
        if not p.IsForbidden or CT.publicCall(p.IsForbidden,p)~=false then return false end
        return CT.publicCall(p.IsVisible,p)==true
    end)
    if ok and allowed then return p end
end
local function active()
    return CT.capture and CT.db and CT.db.settings and CT.db.settings.listeningBeacon~=false
end
local function refresh()
    if not active() or leaving or CT.locked() or CT.publicCall(InCombatLockdown)~=false then hide();return end
    local speaker=CT.capture.speaker
    if not CT.safe(speaker) or type(speaker)~="string" or speaker=="" then hide();return end
    if attached and matches(attached,speaker) and visiblePlate(attached)==plate then
        if plate then marker:Show();badge:Hide();return end
    end
    hide()
    -- A nameplate-added event may arrive before its unit identity is populated.
    -- A bounded retry while listening handles that case and plates already visible.
    if C_NamePlate and type(C_NamePlate.GetNamePlateForUnit)=="function" then
        for i=1,60 do
            local token="nameplate"..i
            if matches(token,speaker) then
                local p=visiblePlate(token)
                if p and pcall(marker.SetPoint,marker,"BOTTOM",p,"TOP",0,9) then
                    attached,plate=token,p;marker:Show();return
                end
            end
        end
    end
    status:SetText("Listening: "..CT.plain(speaker));badge:Show()
end
function CT.CaptureBeaconChanged()
    elapsed=0
    if not active() then driver:SetScript("OnUpdate",nil);hide();return end
    driver:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed>=.65 then elapsed=0;refresh() end
    end)
    refresh()
end
function CT.beaconCommand(action)
    if not CT.db then return end
    if action=="on" then CT.db.settings.listeningBeacon=true
    elseif action=="off" then CT.db.settings.listeningBeacon=false
    else CT.print("Use /cft beacon on or /cft beacon off.");return end
    CT.CaptureBeaconChanged()
    CT.print(action=="on" and "Listening bell enabled." or "Listening bell hidden. Listening itself is unchanged.")
end
for _,e in ipairs({"NAME_PLATE_UNIT_ADDED","NAME_PLATE_UNIT_REMOVED","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","PLAYER_LEAVING_WORLD","PLAYER_ENTERING_WORLD"}) do
    pcall(driver.RegisterEvent,driver,e)
end
driver:SetScript("OnEvent",function(_,event,unit)
    if event=="PLAYER_LEAVING_WORLD" then leaving=true;hide();return end
    if event=="PLAYER_ENTERING_WORLD" then leaving=false end
    if not active() then return end
    if event=="PLAYER_REGEN_DISABLED" then hide();return end
    if event=="NAME_PLATE_UNIT_REMOVED" and CT.safe(unit) and unit==attached then hide() end
    -- Wait for nameplate recycling/initialization before resolving the next unit.
    elapsed=.65
end)
