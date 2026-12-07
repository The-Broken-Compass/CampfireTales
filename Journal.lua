local _, CT = ...
local gold={0.89,0.70,0.43}
local muted={0.67,0.62,0.54}
local
f=CreateFrame("Frame","CampfireTalesJournal",UIParent,"BackdropTemplate")
f:SetSize(900,650) f:SetPoint("CENTER") f:SetFrameStrata("DIALOG")
f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=16,insets={left=3,right=3,top=3,bottom=3}})
f:SetBackdropColor(.075,.059,.05,.99) f:SetBackdropBorderColor(.63,.43,.24,1)
f:EnableMouse(true) f:SetMovable(true) f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart",f.StartMoving) f:SetScript("OnDragStop",f.StopMovingOrSizing)
f:SetClampedToScreen(true) f:Hide()
table.insert(UISpecialFrames,"CampfireTalesJournal")
local function label(parent,text,x,y,size,color)
    local s=parent:CreateFontString(nil,"OVERLAY",size or "GameFontNormal")
    s:SetPoint("TOPLEFT",x,y) s:SetTextColor(unpack(color or gold)) s:SetText(text) s:SetJustifyH("LEFT")
    return s
end
local function button(parent,text,x,y,w,fn)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetSize(w,24) b:SetPoint("TOPLEFT",x,y) b:SetText(text) b:SetScript("OnClick",fn)
    return b
end
local function box(parent,x,y,w,h,max,multi)
    local e=CreateFrame("EditBox",nil,parent,multi and nil or "InputBoxTemplate")
    e:SetSize(w,h) e:SetPoint("TOPLEFT",x,y) e:SetAutoFocus(false) e:SetFontObject("ChatFontNormal")
    e:SetMaxLetters(max) e:SetMultiLine(multi or false)
    e:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    if not multi then e:SetScript("OnEnterPressed",function(self) self:ClearFocus() end) end
    return e
end
local function panel(parent,x,y,w,h)
    local p=CreateFrame("Frame",nil,parent,"BackdropTemplate")
    p:SetPoint("TOPLEFT",x,y) p:SetSize(w,h)
    p:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    p:SetBackdropColor(.11,.085,.066,1) p:SetBackdropBorderColor(.28,.20,.13,1)
    return p
end
-- Native EditBox handles click placement, selection, deletion and keyboard editing.
-- The extra caret is only visual; it never takes mouse or keyboard input.
local function scrollBox(parent,x,y,w,h,max,readOnly,clickNavigation)
    local p=panel(parent,x,y,w,h)
    local s=CreateFrame("ScrollFrame",nil,p,"UIPanelScrollFrameTemplate")
    s:SetPoint("TOPLEFT",8,-7) s:SetPoint("BOTTOMRIGHT",-27,7)
    local e=CreateFrame("EditBox",nil,s)
    local padX,padY=5,4
    e:SetSize(w-35,h-14) e:SetFontObject("ChatFontNormal") e:SetTextColor(.94,.90,.83)
    e:SetMultiLine(true) e:SetAutoFocus(false) e:SetMaxLetters(max)
    e:SetJustifyH("LEFT") e:SetJustifyV("TOP")
    e:SetTextInsets(padX,padX,padY,padY)
    e:SetBlinkSpeed(0.5)
    e:SetAltArrowKeyMode(false)
    e:EnableMouse(not readOnly)
    e:SetPoint("TOPLEFT",s,"TOPLEFT",0,0)
    s:SetScrollChild(e)
    e:SetFrameLevel(s:GetFrameLevel()+1)
    s:EnableMouseWheel(true)
    if clickNavigation then s:EnableMouse(true) p:EnableMouse(true) end
    -- Position in the edit box's content coordinates, so the caret scrolls
    -- with the text and is clipped by the same viewport as the text.
    local caret=e:CreateTexture(nil,"OVERLAY",nil,7)
    caret:SetColorTexture(1,.82,.43,1)
    caret:SetSize(2,14)
    caret:Hide()
    local cx,cy,ch=padX,-padY,14
    local insetX,insetY=padX,-padY
    local blinking,phase,elapsed=false,true,0
    local layout,layoutText,layoutWidth,measureFont
    local measuring=clickNavigation and p:CreateFontString(nil,"ARTWORK") or nil
    if measuring then measuring:SetFontObject("ChatFontNormal") measuring:SetWordWrap(false) measuring:Hide() end
    local function measure(text)
        if not measuring or text=="" then return 0 end
        measuring:SetText(CT.plain(text))
        local measured=measuring.GetUnboundedStringWidth and measuring:GetUnboundedStringWidth() or measuring:GetStringWidth()
        if type(measured)=="number" and measured>0 then return measured end
        local glyphs=#(text:gsub("[\128-\191]",""))
        return glyphs*(select(2,e:GetFont()) or 13)*.5
    end
    local function getLayout()
        local text=e:GetText()
        local width=math.max(1,e:GetWidth()-padX*2)
        local path,size,flags=e:GetFont()
        local fontKey=tostring(path)..":"..tostring(size)..":"..tostring(flags)
        if fontKey~=measureFont then
            if path and size then measuring:SetFont(path,size,flags or "") end
            measureFont=fontKey layout=nil
        end
        if not layout or layoutText~=text or layoutWidth~=width then
            layout=CT.editorLayout(text,width,measure)
            layoutText=text layoutWidth=width
        end
        return layout
    end
    local function pointer()
        if not GetCursorPosition then return end
        local mouseX,mouseY=GetCursorPosition()
        local scale=s:GetEffectiveScale()
        local left,top=s:GetLeft(),s:GetTop()
        if not left or not top or not scale or scale<=0 then return end
        local px,py=mouseX/scale-left,top-mouseY/scale
        if px<0 or py<0 or px>s:GetWidth() or py>s:GetHeight() then return end
        return px,py+(s:GetVerticalScroll() or 0),mouseX,mouseY
    end
    local cursorEvents=0
    local function updateCaret()
        local scroll=s:GetVerticalScroll() or 0
        local viewHeight=s:GetHeight()
        local top=-cy
        local bottom=top+ch
        caret:SetPoint("TOPLEFT",e,"TOPLEFT",cx,cy)
        caret:SetHeight(ch)
        if blinking and phase and not readOnly and e:HasFocus() and e:IsVisible()
            and bottom>scroll and top<scroll+viewHeight then
            caret:Show()
        else
            caret:Hide()
        end
    end
    local function updateHitRect()
        local scroll=s:GetVerticalScroll() or 0
        e:SetHitRectInsets(0,0,math.max(0,scroll),math.max(0,e:GetHeight()-scroll-s:GetHeight()))
        updateCaret()
    end
    local function revealCursor()
        local top=-cy
        local bottom=top+ch+padY
        local pos=s:GetVerticalScroll() or 0
        local viewHeight=s:GetHeight()
        if bottom>e:GetHeight() then e:SetHeight(bottom+padY) end
        local nextPos=pos
        if top<pos then nextPos=math.max(0,top-padY)
        elseif bottom>pos+viewHeight then nextPos=bottom-viewHeight end
        nextPos=math.max(0,math.min(s:GetVerticalScrollRange(),nextPos))
        if nextPos~=pos then s:SetVerticalScroll(nextPos) end
        updateHitRect()
    end
    local function stopBlink()
        blinking=false elapsed=0 phase=false
        e:SetScript("OnUpdate",nil)
        caret:Hide()
    end
    local function startBlink()
        blinking=true elapsed=0 phase=true
        updateCaret()
        e:SetScript("OnUpdate",function(_,dt)
            elapsed=elapsed+dt
            if elapsed>=0.5 then
                local steps=math.floor(elapsed/0.5)
                elapsed=elapsed-steps*0.5
                if steps%2==1 then phase=not phase end
                updateCaret()
            end
        end)
    end
    function e:SetEditorReadOnly(value)
        readOnly=value and true or false
        if readOnly then
            self:ClearFocus()
            stopBlink()
            self:Disable()
            self:EnableMouse(false)
            if self.SetMouseClickEnabled then self:SetMouseClickEnabled(false) end
        else
            self:Enable()
            self:EnableMouse(true)
            if self.SetMouseClickEnabled then self:SetMouseClickEnabled(true) end
            if self.SetMouseMotionEnabled then self:SetMouseMotionEnabled(true) end
        end
    end
    e:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    e:SetScript("OnEditFocusGained",function(self)
        if readOnly or not self:IsEnabled() then self:ClearFocus() return end
        startBlink()
        -- Focus alone must not jump the viewport back to the previous cursor.
    end)
    e:SetScript("OnEditFocusLost",stopBlink)
    e:SetScript("OnHide",function(self) self:ClearFocus() stopBlink() end)
    e:SetScript("OnShow",updateHitRect)
    e:SetScript("OnTextChanged",function(self)
        layout=nil
        local fontHeight=select(2,self:GetFont()) or 13
        local lines=self:GetNumLetters()
        local _,newlines=self:GetText():gsub("\n","")
        local cols=math.max(1,math.floor((w-35-2*padX)/(fontHeight*.48)))
        self:SetHeight(math.max(h-14,(math.ceil(lines/cols)+newlines+3)*fontHeight+2*padY))
        updateHitRect()
    end)
    e:SetScript("OnCursorChanged",function(self,xPos,yPos,_,cursorHeight)
        if not CT.safe(xPos) or not CT.safe(yPos) or not CT.safe(cursorHeight)
            or type(xPos)~="number" or type(yPos)~="number" or type(cursorHeight)~="number" then return end
        cursorEvents=cursorEvents+1
        -- Some client layouts include text insets in the event coordinates.
        -- Calibrate on the start of the first line to avoid applying them twice.
        if self:GetCursorPosition()==0 then
            insetX=math.abs(xPos)<1 and padX or 0
            insetY=math.abs(yPos)<1 and -padY or 0
        end
        cx=math.max(padX,xPos+insetX)
        cy=math.min(-padY,yPos+insetY)
        ch=math.max(10,cursorHeight)
        if not readOnly and self:HasFocus() then
            phase=true elapsed=0
            revealCursor()
        else
            updateCaret()
        end
    end)
    if clickNavigation then
        local function placeAt(px,py)
            if readOnly or not e:IsEnabled() or not e:IsVisible() or not px then return end
            local rows=getLayout()
            local lineHeight=ch
            if e.GetSpacing then lineHeight=lineHeight+(e:GetSpacing() or 0) end
            local pos,visualX,visualY=CT.editorCursorAt(rows,px-padX,py-padY,lineHeight,measure)
            e:SetFocus()
            -- Keep normal selection handling for native clicks, but clear a stale
            -- selection when explicitly placing the cursor via the fallback.
            e:HighlightText(0,0)
            local before=cursorEvents
            e:SetCursorPosition(pos)
            if cursorEvents==before then cx=padX+visualX cy=-padY-visualY end
            phase=true elapsed=0 revealCursor()
        end
        local down,lastClick
        e:HookScript("OnMouseDown",function(_,mouseButton)
            if mouseButton=="LeftButton" and not readOnly then
                local px,py,mx,my=pointer()
                if px then down={x=mx,y=my,events=cursorEvents} end
            end
        end)
        e:HookScript("OnMouseUp",function(_,mouseButton)
            local press=down down=nil
            if mouseButton~="LeftButton" or not press or readOnly then return end
            local px,py,mx,my=pointer()
            if not px or math.abs(mx-press.x)>4 or math.abs(my-press.y)>4 then return end
            if (IsShiftKeyDown and IsShiftKeyDown()) or (IsControlKeyDown and IsControlKeyDown()) then return end
            local now=GetTime and GetTime()
            local repeated=now and lastClick and now-lastClick.at<0.35 and math.abs(mx-lastClick.x)<4 and math.abs(my-lastClick.y)<4
            if now then lastClick={at=now,x=mx,y=my} end
            if repeated then return end
            -- Native clicks and selection win when the client moves the cursor
            -- to the clicked line. Otherwise calculate a precise byte offset.
            local nearLine=py>=-cy-3 and py<=-cy+ch+3
            if cursorEvents~=press.events and nearLine then return end
            placeAt(px,py)
        end)
        local function containerClick(_,mouseButton)
            if mouseButton=="LeftButton" and not readOnly then
                local px,py=pointer()
                if px then placeAt(px,py) end
            end
        end
        s:HookScript("OnMouseUp",containerClick)
        p:HookScript("OnMouseUp",containerClick)
        function e:JumpEditorPosition(atEnd)
            if readOnly or not self:IsEnabled() then return end
            self:SetFocus()
            self:HighlightText(0,0)
            local pos=atEnd and #self:GetText() or 0
            local before=cursorEvents
            self:SetCursorPosition(pos)
            if cursorEvents==before then
                if atEnd then
                    local rows=getLayout()
                    local spacing=self.GetSpacing and self:GetSpacing() or 0
                    local _,xPos,yPos=CT.editorCursorAt(rows,0,#rows*(ch+spacing),ch+spacing,measure)
                    cx=padX+xPos cy=-padY-yPos
                else cx=padX cy=-padY end
            end
            phase=true elapsed=0 revealCursor()
        end
    end
    -- Keep the native scroll template's handlers, including its scrollbar.
    s:HookScript("OnVerticalScroll",updateHitRect)
    s:HookScript("OnScrollRangeChanged",updateHitRect)
    s:HookScript("OnSizeChanged",updateHitRect)
    e:SetEditorReadOnly(readOnly)
    updateHitRect()
    return e,s
end
local function cycle(parent,options,x,y,w,fn)
    local b=button(parent,options[1].."  >",x,y,w,function(self)
        local index=1
        for i,v in ipairs(options) do if v==self.value then index=i break end end
        self:SetValue(options[index%#options+1])
        if fn then fn(self.value) end
    end)
    function b:SetValue(v) self.value=v self:SetText(v.."  >") end
    b:SetValue(options[1])
    return b
end
local function check(parent,text,x,y)
    local b=CreateFrame("CheckButton",nil,parent,"UICheckButtonTemplate")
    b:SetPoint("TOPLEFT",x,y) b:SetSize(24,24)
    local t=label(parent,text,x+25,y-5,"GameFontHighlightSmall",muted)
    return b,t
end
local icon=f:CreateTexture(nil,"ARTWORK") icon:SetSize(40,40) icon:SetPoint("TOPLEFT",16,-14) icon:SetTexture("Interface\\Icons\\Spell_Fire_Campfire")
label(f,"CAMPFIRE TALES",66,-17,"GameFontNormalLarge")
label(f,"THE HEARTHSIDE JOURNAL   /   v"..CT.version,67,-40,"GameFontHighlightSmall",muted)
local close=CreateFrame("Button",nil,f,"UIPanelCloseButton") close:SetPoint("TOPRIGHT",-5,-5)
local status=label(f,"",18,-614,"GameFontHighlightSmall",muted) status:SetWidth(680)
local function say(msg) status:SetText(CT.plain(msg or "")) end
local left=panel(f,15,-66,285,535)
local right=panel(f,310,-66,575,535)
local tab="Tales"
local page=1
local selected,selectedInbox
local original={}
local draftKind="Tale"
local tabButtons={}
local search=box(left,13,-45,258,24,100)
local rows={}
local count=label(left,"",13,-75,"GameFontHighlightSmall",muted)
local controls={}
local refreshList,load,reset,openPanel
local function chooseTab(v)
    tab=v page=1 selected=nil selectedInbox=false
    refreshList()
    reset(v=="Rumors" and "Rumor" or "Tale")
end
for i,v in ipairs({"Tales","Rumors","Inbox","Stars"}) do
    tabButtons[v]=button(left,v,7+(i-1)*68,-10,67,function() chooseTab(v) end)
end
for i=1,10 do
    local b=CreateFrame("Button",nil,left,"BackdropTemplate")
    b:SetSize(263,35) b:SetPoint("TOPLEFT",11,-92-(i-1)*37)
    b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
    b:SetBackdropColor(.17,.13,.10,1)
    b.title=label(b,"",8,-5,"GameFontNormal") b.title:SetWidth(247) b.title:SetWordWrap(false)
    b.info=label(b,"",8,-19,"GameFontHighlightSmall",muted) b.info:SetWidth(247) b.info:SetWordWrap(false)
    b:SetScript("OnEnter",function(self) self:SetBackdropColor(.27,.20,.13,1) end)
    b:SetScript("OnLeave",function(self) if self.entry and self.entry.id==selected then self:SetBackdropColor(.33,.22,.12,1) else self:SetBackdropColor(.17,.13,.10,1) end end)
    b:SetScript("OnClick",function(self) if self.entry then load(self.entry,tab=="Inbox") end end)
    rows[i]=b
end
local pageLabel=label(left,"",106,-471,"GameFontHighlightSmall",muted)
button(left,"<",11,-466,44,function() if page>1 then page=page-1 refreshList() end end)
button(left,">",229,-466,44,function() page=page+1 refreshList() end)
local new=button(left,"+ New entry",10,-500,130,function() reset(tab=="Rumors" and "Rumor" or "Tale") end)
local listen=button(left,"Listen / Capture",144,-500,130,function() openPanel("capture") end)

label(right,"TITLE",13,-10,"GameFontHighlightSmall",muted)
local title=box(right,18,-27,410,25,100)
local kind=cycle(right,{"Tale","Rumor"},445,-26,115)
label(right,"TOLD BY / AUTHOR",13,-60,"GameFontHighlightSmall",muted)
label(right,"PLACE / REGION",290,-60,"GameFontHighlightSmall",muted)
local author=box(right,18,-76,253,23,100)
local location=box(right,295,-76,253,23,100)
label(right,"HEARD FROM",13,-103,"GameFontHighlightSmall",muted)
label(right,"TAGS (COMMA SEPARATED)",290,-103,"GameFontHighlightSmall",muted)
local heard=box(right,18,-119,253,23,100)
local tags=box(right,295,-119,253,23,150)
label(right,"RELIABILITY / GENRE",13,-151,"GameFontHighlightSmall",muted)
local truth=cycle(right,CT.truthOrder,142,-145,135)
local favorite=check(right,"Star",283,-145)
label(right,"SHARE:",350,-151,"GameFontHighlightSmall",muted)
local permission=cycle(right,CT.permissionOrder,401,-145,159)
permission:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_TOP") GameTooltip:SetText("Sharing permission: "..self.value) GameTooltip:AddLine(CT.permissionHelp[self.value] or "",1,1,1,true) GameTooltip:Show() end)
permission:SetScript("OnLeave",function() GameTooltip:Hide() end)
label(right,"THE WORDS",13,-182,"GameFontHighlightSmall",muted)
local body,bodyScroll=scrollBox(right,13,-201,548,176,CT.MAX_BODY,false,true)
label(right,"PRIVATE NOTES (NEVER SHARED)",13,-384,"GameFontHighlightSmall",muted)
local notes,notesScroll=scrollBox(right,13,-401,548,63,1500,false,true)
local bodyTop=button(right,"Top",429,-180,60,function() body:JumpEditorPosition(false) end) bodyTop:SetHeight(18)
local bodyEnd=button(right,"End",499,-180,60,function() body:JumpEditorPosition(true) end) bodyEnd:SetHeight(18)
local notesTop=button(right,"Top",429,-381,60,function() notes:JumpEditorPosition(false) end) notesTop:SetHeight(18)
local notesEnd=button(right,"End",499,-381,60,function() notes:JumpEditorPosition(true) end) notesEnd:SetHeight(18)
local provenance=label(right,"",13,-472,"GameFontHighlightSmall",muted) provenance:SetWidth(548) provenance:SetWordWrap(false)
local trailButton=button(right,"Trail",496,-468,65,function()
    if original.trail and original.trail~="" then CT.print("Reported passage: "..original.trail) else CT.print("No relay history yet.") end
end)
provenance:SetWidth(400)
local lineage=button(right,"Lineage",412,-468,80,function()
    local e=selected and CT.find(selected)
    if not e then say("Save or select a tale to view its lineage.") return end
    local related=CT.related(e)
    CT.print("Known versions of "..e.title..": "..#related)
    for _,v in ipairs(related) do CT.print((v.id==e.id and "* " or "")..v.title.." / "..v.author..(v.parentId~="" and " (retelling)" or " (root)")) end
end)
local save,tell,share,remove,retell
local function raw()
    return {id=selected or "",title=title:GetText(),kind=kind.value,author=author:GetText(),location=location:GetText(),heardFrom=heard:GetText(),tags=tags:GetText(),truth=truth.value,body=body:GetText(),notes=notes:GetText(),favorite=favorite:GetChecked() and true or false,permission=permission.value,private=permission.value=="Private",received=original.received,inherited=original.inherited,rootId=original.rootId,parentId=original.parentId,created=original.created,learned=original.learned,receivedFrom=original.receivedFrom,trail=original.trail}
end
local function clearFormFocus()
    for _,e in ipairs({title,author,location,heard,tags,body,notes}) do e:ClearFocus() end
end
local function formEnabled(enabled)
    if not enabled then clearFormFocus() end
    local readOnly=not enabled or (selected~=nil and original.received)
    for _,e in ipairs({title,author,location,heard,tags,kind,truth,bodyTop,bodyEnd}) do
        if not readOnly then e:Enable() else if e.ClearFocus then e:ClearFocus() end e:Disable() end
    end
    for _,e in ipairs({favorite,notesTop,notesEnd}) do if enabled then e:Enable() else e:Disable() end end
    permission:SetEnabled(enabled and not original.inherited and not readOnly)
    body:SetEditorReadOnly(readOnly)
    notes:SetEditorReadOnly(not enabled)
end
local function buttons()
    save:SetText(selectedInbox and "Accept" or "Save")
    remove:SetText(selectedInbox and "Decline" or "Delete")
    local p=CT.permission({permission=permission.value})
    local e=selected and CT.find(selected)
    tell:SetEnabled(not selectedInbox and p~="Private" and p~="Confidential")
    share:SetEnabled(not selectedInbox and e~=nil and e.permission==p and CT.canShare(e))
    retell:SetEnabled(not selectedInbox and e~=nil and e.permission==p and CT.canRetell(e))
    remove:SetEnabled(selected~=nil)
end
local function fill(e)
    clearFormFocus()
    title:SetText(e.title or "") author:SetText(e.author or "")
    location:SetText(e.location or "") heard:SetText(e.heardFrom or "") tags:SetText(e.tags or "")
    kind:SetValue(e.kind or "Tale") truth:SetValue(e.truth or "Unverified")
    favorite:SetChecked(e.favorite) permission:SetValue(CT.permission(e))
    body:SetText(e.body or "") notes:SetText(e.notes or "")
    body:SetCursorPosition(0) notes:SetCursorPosition(0)
    bodyScroll:SetVerticalScroll(0) notesScroll:SetVerticalScroll(0)
    provenance.fullTrail=e.trail or ""
    provenance:SetText(CT.plain(e.receivedFrom and e.receivedFrom~="" and ("Passed on by: "..e.receivedFrom) or (e.heardFrom and e.heardFrom~="" and ("Heard from: "..e.heardFrom) or "Unshared journal entry")))
end
reset=function(k,draft)
    selected=nil selectedInbox=false original=draft or {} draftKind=k or "Tale"
    fill(draft or {kind=draftKind,author=CT.actorName(),location=CT.zone()})
    formEnabled(true) buttons() refreshList()
    say(draft and "Review the draft and save it to your journal." or "Write a new entry. Save it to your character's journal.")
end
load=function(e,inbox)
    selected=e.id selectedInbox=inbox original=e
    fill(e) formEnabled(not inbox) buttons() refreshList()
    say(inbox and "Review this entry, then accept it or decline it." or ("Reading "..e.title.." | "..CT.permissionHelp[CT.permission(e)]))
end
refreshList=function()
    if not CT.db then return end
    local list={}
    local q=CT.trim(search:GetText()):lower()
    local source=tab=="Inbox" and CT.db.inbox or CT.db.entries
    for _,e in ipairs(source) do
        local visible=(tab=="Inbox" or (tab=="Tales" and e.kind=="Tale") or (tab=="Rumors" and e.kind=="Rumor") or (tab=="Stars" and e.favorite))
        local hay=table.concat({e.title,e.body,e.author,e.tags,e.location,e.heardFrom,e.truth}," "):lower()
        if visible and (q=="" or hay:find(q,1,true)) then list[#list+1]=e end
    end
    table.sort(list,function(a,b) if a.learned==b.learned then return a.title<b.title end return a.learned>b.learned end)
    local pages=math.max(1,math.ceil(#list/10)) page=math.min(page,pages)
    count:SetText(#list.." entries   |   "..#CT.db.inbox.." offers")
    pageLabel:SetText(page.." / "..pages)
    for name,b in pairs(tabButtons) do
        b:SetText(name) b:Enable()
        if name==tab then b:LockHighlight() else b:UnlockHighlight() end
    end
    for i,b in ipairs(rows) do
        local e=list[(page-1)*10+i] b.entry=e
        if e then
            b.title:SetText(CT.plain((e.favorite and "* " or "")..e.title))
            b.info:SetText(CT.plain(e.kind.." / "..CT.permission(e).." / "..(e.author~="" and e.author or "Unknown")))
            if e.id==selected then b:SetBackdropColor(.33,.22,.12,1) else b:SetBackdropColor(.17,.13,.10,1) end
            b:Show()
        else b:Hide() end
    end
end
search:SetScript("OnTextChanged",function() page=1 refreshList() end)
save=button(right,"Save",13,-496,106,function()
    local e,err
    if selectedInbox then e,err=CT.accept(selected) else e,err=CT.save(raw()) end
    if not e then say(err) return end
    tab=e.kind=="Rumor" and "Rumors" or "Tales" page=1
    search:SetText("") load(e,false) say("Saved: "..e.title)
end)
tell=button(right,"Tell aloud",123,-496,106,function()
    local e,err=CT.entry(raw())
    if not e then say(err) return end
    if not CT.canNarrate(e) then say("This entry does not allow public narration.") return end
    local saved=selected and CT.find(selected)
    if saved and saved.permission~=e.permission then say("Save the sharing permission before narrating.") return end
    openPanel("tell",e)
end)
share=button(right,"Pass along",233,-496,106,function()
    local e=CT.find(selected)
    if not e then say("Save the entry first.") return end
    -- Only the saved version may be shared; unsaved changes are never transmitted.
    if permission.value~=e.permission then say("Save the sharing permission before passing this entry along.") return end
    local ok,err=CT.canShare(e)
    if not ok then say(err) return end
    openPanel("share",e)
end)
retell=button(right,"Retell",343,-496,106,function()
    local e=selected and CT.find(selected)
    local draft,err=CT.retellDraft(e)
    if not draft then say(err) return end
    reset(e.kind,draft)
    say("Create your own version. The original remains in your journal and its lineage follows this retelling.")
end)
permission:HookScript("OnClick",function() buttons() say(CT.permissionHelp[permission.value] or "") end)
remove=button(right,"Delete",453,-496,106,function()
    if not selected then return end
    local id,list=selected,selectedInbox and CT.db.inbox or CT.db.entries
    StaticPopupDialogs.CAMPFIRE_TALES_REMOVE={text=selectedInbox and "Decline this entry?" or "Delete this journal entry?",button1="Yes",button2="Cancel",timeout=0,whileDead=true,hideOnEscape=true,OnAccept=function() CT.remove(id,list) reset(tab=="Rumors" and "Rumor" or "Tale") end}
    StaticPopup_Show("CAMPFIRE_TALES_REMOVE")
end)
local receive=check(f,"Receive offers",711,-605)
receive:SetScript("OnClick",function(self) if CT.db then CT.db.settings.receive=self:GetChecked() and true or false say(CT.db.settings.receive and "Incoming offers enabled." or "Incoming offers disabled.") end end)

-- TRP3 status is advisory, never a permission or authentication check.
StaticPopupDialogs.CAMPFIRE_TALES_RP_WARNING={
    text="%s\n\nContinue?",button1="Continue",button2="Cancel",timeout=0,
    whileDead=true,hideOnEscape=true,OnAccept=function(_,fn) if fn then fn() end end
}
local function rpConfirm(routes,fn)
    local warning=CT.rpWarning(routes)
    if warning then StaticPopup_Show("CAMPFIRE_TALES_RP_WARNING",CT.plain(warning),nil,fn)
    else fn() end
end
local function sameRoutes(a,b)
    if not a or not b or #a~=#b then return false end
    for i,r in ipairs(a) do if r.channel~=b[i].channel or r.target~=b[i].target then return false end end
    return true
end
local replyTo,replyUntil
-- A dedicated hearthside action window. Each narration click sends at most one message.
local modal=panel(f,222,-130,456,385)
modal:SetFrameLevel(f:GetFrameLevel()+20) modal:EnableMouse(true) modal:Hide()
local mtitle=label(modal,"",14,-12,"GameFontNormalLarge")
local mhelp=label(modal,"",14,-40,"GameFontHighlightSmall",muted)
mhelp:SetWidth(425) mhelp:SetWordWrap(true)
local mfieldLabel=label(modal,"",14,-93,"GameFontHighlightSmall",muted)
local mfield=box(modal,18,-111,275,25,100)
local mchannel=cycle(modal,{"SAY","EMOTE","PARTY","RAID","GUILD","YELL","WHISPER","ANY"},311,-111,129)
local mpreview,mpreviewScroll=scrollBox(modal,14,-145,426,86,600,true)
local narrationLabel=label(modal,"NARRATION CHANNEL / CHAT",14,-342,"GameFontHighlightSmall",muted)
narrationLabel:Hide()

local audienceLabel=label(modal,"AUDIENCE: SELECT GROUPS AND/OR ENTER CHARACTERS",14,-238,"GameFontHighlightSmall",muted)
local groupChecks,groupLabels={},{}
for i,channel in ipairs({"PARTY","RAID","GUILD"}) do
    groupChecks[channel],groupLabels[channel]=check(modal,channel:sub(1,1)..channel:sub(2):lower(),14+(i-1)*135,-255)
end
local namesLabel=label(modal,"Character names (comma separated; optional)",14,-282,"GameFontHighlightSmall",muted)
local names=box(modal,18,-299,414,24,1300)
local circleAudience
f:HookScript("OnHide",function() clearFormFocus() search:ClearFocus() mfield:ClearFocus() names:ClearFocus() end)
local mode,entry,chunks,index
local action,back,previous,invite
local confirmedChannel,pendingChannel
local sentAny=false
local confirmation
local function audienceVisible(visible)
    for _,w in ipairs({audienceLabel,namesLabel,names}) do if visible then w:Show() else w:Hide() end end
    for channel,b in pairs(groupChecks) do
        if visible then b:Show() groupLabels[channel]:Show() else b:Hide() groupLabels[channel]:Hide() end
    end
end
local function resetAudience()
    names:Enable() names:SetText("")
    for _,b in pairs(groupChecks) do b:SetChecked(false) b:Enable() end
    groupChecks.PARTY:SetEnabled(IsInGroup())
    groupChecks.RAID:SetEnabled(IsInRaid())
    groupChecks.GUILD:SetEnabled(IsInGuild())
end
local function selectedRoutes()
    local groups={}
    for channel,b in pairs(groupChecks) do groups[channel]=b:GetChecked() and true or false end
    return CT.routes(groups,names:GetText())
end
local function refreshInvite()
    if not invite then return end
    local routes=mode=="tell" and not pendingChannel and not sentAny and entry and CT.canNarrate(entry) and not CT.sessionActive() and selectedRoutes()
    local active=type(routes)=="table" and #routes>0
    invite:SetEnabled(active)
    if circleAudience and CT.circleStatus then
        local circles=CT.circleStatus()
        local available=(mode=="tell" or mode=="share") and #circles.members>0
        if available then circleAudience:Show() else circleAudience:Hide() end
        circleAudience:SetEnabled(available and not CT.sessionActive() and not sentAny and not pendingChannel)
    end
end
local function hideConfirmation()
    pendingChannel=nil
    if confirmation then confirmation:Hide() end
end
local function clearNarrationSession()
    hideConfirmation()
    CT.endSession()
    if invite then invite:SetText("Invite listeners") invite:Disable() end
    mchannel:Enable()
end
local function showLine()
    mpreview:SetText(chunks[index] or "") mpreview:SetCursorPosition(0) mpreviewScroll:SetVerticalScroll(0)
    mfieldLabel:SetText("Passage "..index.." / "..#chunks)
    action:SetText(index==#chunks and "Tell final passage" or "Tell next passage")
    action:SetEnabled(index<=#chunks)
    refreshInvite()
end
local function closeModal()
    hideConfirmation() modal:Hide()
    names:ClearFocus() mfield:ClearFocus()
    if mode=="tell" then clearNarrationSession() end
    if mode=="capture" and CT.capture then say("Still listening. Use Listen / Capture to stop and review.") end
    mode=nil
end
button(modal,"Close",351,-10,89,closeModal)
local function optionsFor(options)
    mchannel:SetScript("OnClick",function(self)
        local i=1 for j,v in ipairs(options) do if v==self.value then i=j break end end
        self:SetValue(options[i%#options+1])
        if pendingChannel then hideConfirmation() if action then action:Enable() end end
        refreshInvite()
    end)
    mchannel:SetValue(options[1])
end
previous=button(modal,"Previous",14,-377,100,function()
    if mode=="tell" and not pendingChannel and index>1 then index=index-1 showLine() end
end)
back=button(modal,"Cancel transfer",14,-345,130,function() CT.cancelShare() closeModal() end)
invite=button(modal,"Invite listeners",119,-377,128,function()
    if mode~="tell" or not entry or sentAny or not invite:IsEnabled() then return end
    local routes,err=selectedRoutes()
    if not routes then mhelp:SetText(err) return end
    local chosen,channel=entry,mchannel.value
    rpConfirm(routes,function()
        if mode~="tell" or entry~=chosen or mchannel.value~=channel or sentAny or not invite:IsEnabled() or not sameRoutes(routes,selectedRoutes()) then return end
        if chosen.id and chosen.id~="" then
            local saved=CT.find(chosen.id)
            if not saved or saved.permission~=chosen.permission or not CT.canNarrate(saved) then mhelp:SetText("The saved entry or its permission changed. Reopen Tell aloud.") return end
        end
        local ok,msg=CT.inviteListeners(chosen,channel,routes)
        if not ok then mhelp:SetText(msg) return end
        mchannel:Disable() invite:SetText("Invited") refreshInvite()
        for _,b in pairs(groupChecks) do b:Disable() end
        names:ClearFocus() names:Disable()
        mhelp:SetText("Invitations sent. Give your listeners time to accept, then tell the first passage. Nearby chat is heard only in range.")
    end)
end)
for _,b in pairs(groupChecks) do b:HookScript("OnClick",refreshInvite) end
names:HookScript("OnTextChanged",refreshInvite)
circleAudience=button(modal,"Circle only",325,-273,114,function()
    if not CT.circleStatus or (mode~="tell" and mode~="share") or CT.sessionActive() or sentAny or pendingChannel then return end
    local members=CT.circleStatus().members
    if #members==0 then return end
    for _,b in pairs(groupChecks) do b:SetChecked(false) end
    names:SetText(table.concat(members,", "))
    mhelp:SetText("Circle members filled as named recipients; group boxes cleared. Narration still uses normal chat, not a private circle channel.")
    refreshInvite()
end)
circleAudience:Hide()
-- A separate, explicit hardware click confirms the channel before narration.
-- The confirmation is specific to the current channel, including mid-tale changes.
confirmation=panel(modal,22,-62,412,177)
confirmation:SetFrameLevel(modal:GetFrameLevel()+15) confirmation:EnableMouse(true) confirmation:Hide()
label(confirmation,"CONFIRM NARRATION CHANNEL",14,-12,"GameFontNormalLarge")
local confirmText=label(confirmation,"",14,-42,"GameFontHighlight")
confirmText:SetWidth(384) confirmText:SetWordWrap(true)
local channelAudience={SAY="Players nearby",EMOTE="Players nearby",PARTY="Your party",RAID="Your raid",GUILD="Your entire guild",YELL="Players in yell range"}
local confirmButton
local function sendPassage()
    if mode~="tell" or not chunks or not chunks[index] then return end
    local channel=mchannel.value
    if confirmedChannel~=channel then return end
    local ok,err=CT.tell(chunks[index],channel)
    if not ok then say(err) mhelp:SetText(err) return end
    sentAny=true refreshInvite()
    if index==#chunks then
        mfieldLabel:SetText("The tale is told.") action:Disable() clearNarrationSession()
        say("Finished telling "..entry.title)
    else index=index+1 showLine() end
end
local function promptChannel()
    pendingChannel=mchannel.value
    local warning=CT.rpWarning()
    confirmText:SetText(CT.plain("Send this story via /"..pendingChannel:lower().."?\nAudience: "..(channelAudience[pendingChannel] or pendingChannel).."."..(warning and ("\n"..warning) or "").." Nothing is sent until you confirm."))
    confirmButton:SetText("Confirm /"..pendingChannel:lower())
    action:Disable() confirmation:Show() refreshInvite()
end
confirmButton=button(confirmation,"Confirm",14,-137,182,function()
    if mode~="tell" or not pendingChannel then return end
    local channel=pendingChannel
    hideConfirmation() action:Enable()
    if channel~=mchannel.value then promptChannel() return end
    confirmedChannel=channel
    sendPassage()
end)
button(confirmation,"Cancel",214,-137,182,function()
    hideConfirmation() action:Enable() refreshInvite()
    say("No passage sent. Choose the desired channel and try again.")
end)
action=button(modal,"Continue",252,-345,188,function()
    if mode=="tell" then
        if confirmedChannel~=mchannel.value then promptChannel() else sendPassage() end
    elseif mode=="share" then
        local routes,err=selectedRoutes()
        if not routes then mhelp:SetText(err) return end
        local chosen=entry
        rpConfirm(routes,function()
            if mode~="share" or entry~=chosen or not sameRoutes(routes,selectedRoutes()) then return end
            if CT.find(chosen.id)~=chosen then mhelp:SetText("The saved entry changed. Reopen Pass along.") return end
            local ok,msg=CT.shareMany(chosen,routes)
            if not ok then mhelp:SetText(msg) say(msg) else closeModal() say("Transfers queued. Watch chat for completion.") end
        end)
    elseif mode=="capture" then
        if CT.capture then
            local draft=CT.stopCapture() closeModal()
            listen:SetText("Listen / Capture")
            tab="Tales" page=1 search:SetText("")
            reset("Tale",draft) say("Captured dialogue is a draft. Review its suggested title and text, then save.")
        else
            local speaker,channel=mfield:GetText(),mchannel.value
            rpConfirm({{channel="WHISPER",target=speaker}},function()
                if mode~="capture" or CT.capture or speaker~=mfield:GetText() or channel~=mchannel.value then return end
                local ok,err=CT.startCapture(speaker,channel)
                if not ok then mhelp:SetText(err) return end
                action:SetText("Stop & review") listen:SetText("Stop / Review")
                mhelp:SetText("Listening only to "..CT.plain(CT.capture.display or speaker)..". You can close the journal and continue listening; reopen it to stop.")
                CT.UpdateCapture()
            end)
        end
    end
end)
function CT.UpdateCapture()
    if CT.capture and mode=="capture" then
        local c=CT.capture
        mpreview:SetText(CT.plain(#c.lines.." captured line(s) / "..c.bytes.." bytes"))
    end
end
local function reviewCapture()
    if CT.CloseCircle then CT.CloseCircle() end
    if CT.CloseLibrary then CT.CloseLibrary() end
    local draft=CT.db.captureDraft
    if not draft then return end
    CT.db.captureDraft=nil
    if mode=="tell" then clearNarrationSession() end
    names:ClearFocus() mfield:ClearFocus() modal:Hide() mode=nil
    if not f:IsShown() then CT.toggle() end
    if CT.CloseTargetPanel then CT.CloseTargetPanel() end
    tab="Tales" page=1 search:SetText("")
    reset("Tale",draft) listen:SetText("Listen / Capture")
    say("Review the captured tale, then save it to your journal.")
end
function CT.CaptureStarted()
    listen:SetText("Stop / Review")
    if mode=="capture" then
        mfield:SetText(CT.capture.speaker) mchannel:SetValue(CT.capture.channel)
        action:SetText("Stop & review") CT.UpdateCapture()
    end
end
function CT.CaptureEnded(draft)
    listen:SetText(draft and "Review capture" or "Listen / Capture")
    if mode=="capture" then modal:Hide() mode=nil end
end
openPanel=function(which,e,target)
    if CT.CloseCircle then CT.CloseCircle() end
    if CT.CloseLibrary then CT.CloseLibrary() end
    if which=="capture" and CT.db.captureDraft then reviewCapture() return end
    if mode=="tell" then clearNarrationSession() end
    clearFormFocus()
    hideConfirmation() confirmedChannel=nil sentAny=false
    if not target and (which=="share" or which=="tell") and replyTo then
        if CT.now()<(replyUntil or 0) then target=replyTo end
        replyTo,replyUntil=nil,nil
    end
    mode=which entry=e modal:Show() action:Enable() mfield:Show() mfield:SetText("") previous:Hide() back:Hide() invite:Hide()
    mchannel:Show() mchannel:Enable() audienceVisible(which=="share" or which=="tell")
    -- Keep narration channel next to the action that sends chat; preserve the
    -- compact share and manual-capture layouts and their original controls.
    local narrating=which=="tell"
    modal:SetHeight(narrating and 425 or 385)
    mchannel:ClearAllPoints()
    action:ClearAllPoints()
    if narrating then
        narrationLabel:Show()
        mchannel:SetSize(188,24) mchannel:SetPoint("TOPLEFT",252,-337)
        action:SetPoint("TOPLEFT",252,-377)
    else
        narrationLabel:Hide()
        mchannel:SetSize(129,24) mchannel:SetPoint("TOPLEFT",311,-111)
        action:SetPoint("TOPLEFT",252,-345)
    end
    resetAudience()
    if which=="tell" then
        mtitle:SetText("Tell by the fire")
        mhelp:SetText("Choose a narration channel. To invite listeners, select the groups or type names below before telling. Each click sends one passage.")
        optionsFor({"SAY","EMOTE","PARTY","RAID","GUILD","YELL"})
        mfield:Hide() previous:Show() invite:Show() invite:SetText("Invite listeners")
        local prose=e.body
        if CT.permission(e)=="Personal" then prose="As told by "..(e.author~="" and e.author or "an unknown storyteller")..":\n"..prose end
        chunks=CT.split(prose,prose:find("|",1,true) and 125 or 240) index=1 showLine()
    elseif which=="share" then
        mtitle:SetText("Pass it along")
        mhelp:SetText(CT.permission(e)=="Confidential" and "Confidential: only named recipients may receive this story. They cannot redistribute or export it." or "Select one or more groups and/or named characters. Recipients receive their own offer. Private notes are never sent.")
        if CT.permission(e)=="Confidential" then for _,b in pairs(groupChecks) do b:Disable() end end
        mfieldLabel:SetText("STORY TO SHARE")
        mfield:Hide() mchannel:Hide()
        mpreview:SetText(CT.plain(e.title.." / "..e.kind))
        action:SetText("Send offers") back:Show()
    else
        mtitle:SetText("Listen to a storyteller")
        mhelp:SetText("Enter their actual character name (Name-Realm if needed). Ask before recording; the journal only captures the selected speaker and channel.")
        mfieldLabel:SetText("Storyteller character name")
        optionsFor({"SAY","EMOTE","PARTY","RAID","GUILD","YELL","ANY"})
        mpreview:SetText("Nothing captured yet.") action:SetText("Start listening")
        if CT.capture then mfield:SetText(CT.capture.speaker) mchannel:SetValue(CT.capture.channel) action:SetText("Stop & review") CT.UpdateCapture() end
    end
    if target then
        if which=="share" or which=="tell" then
            names:SetText(target)
        elseif which=="capture" and not CT.capture then
            mfield:SetText(target)
            mhelp:SetText(CT.plain("Listen to "..CT.actorLabel(target)..". Ask before recording, choose the channel, then start listening."))
        end
    end
    refreshInvite()
end
local audienceEvents=CreateFrame("Frame")
audienceEvents:RegisterEvent("GROUP_ROSTER_UPDATE")
audienceEvents:RegisterEvent("PLAYER_GUILD_UPDATE")
audienceEvents:SetScript("OnEvent",function()
    if mode=="tell" or mode=="share" then
        if not CT.sessionActive() and not (mode=="share" and CT.permission(entry)=="Confidential") then
            groupChecks.PARTY:SetEnabled(IsInGroup())
            groupChecks.RAID:SetEnabled(IsInRaid())
            groupChecks.GUILD:SetEnabled(IsInGuild())
            if not IsInGroup() then groupChecks.PARTY:SetChecked(false) end
            if not IsInRaid() then groupChecks.RAID:SetChecked(false) end
            if not IsInGuild() then groupChecks.GUILD:SetChecked(false) end
        end
        refreshInvite()
    end
end)
function CT.RefreshUI()
    if not CT.db then return end
    receive:SetChecked(CT.db.settings.receive)
    listen:SetText(CT.capture and "Stop / Review" or (CT.db.captureDraft and "Review capture" or "Listen / Capture"))
    refreshList()
    refreshInvite()
    if CT.RefreshLibrary then CT.RefreshLibrary() end
end
local initialized=false
function CT.toggle()
    if not CT.db then return end
    if f:IsShown() then f:Hide() return end
    f:Show()
    if not initialized then initialized=true reset("Tale") end
    CT.RefreshUI()
end
SLASH_CAMPFIRETALES1="/campfire"
SLASH_CAMPFIRETALES2="/cft"
SlashCmdList.CAMPFIRETALES=function(msg)
    msg=CT.trim(msg):lower()
    if msg=="cancel" then CT.cancelShare() return end
    if (msg=="circle" or msg=="circles") and CT.OpenCircle then CT.OpenCircle() return end
    if msg=="library" and CT.OpenLibrary then CT.OpenLibrary() return end
    if msg=="backup" and CT.OpenBackup then CT.OpenBackup() return end
    if msg=="target" and CT.OpenTarget then CT.OpenTarget() return end
    CT.toggle()
end
-- Non-modal recipient prompts: never force open the journal, interrupt typing,
-- or automatically accept/capture. Offers remain in the inbox if deferred.
local prompt=CreateFrame("Frame","CampfireTalesPrompt",UIParent,"BackdropTemplate")
prompt:SetSize(395,174) prompt:SetPoint("TOPRIGHT",UIParent,"TOPRIGHT",-65,-175)
prompt:SetFrameStrata("DIALOG") prompt:SetClampedToScreen(true)
prompt:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=14,insets={left=3,right=3,top=3,bottom=3}})
prompt:SetBackdropColor(.09,.07,.055,.99) prompt:SetBackdropBorderColor(.74,.49,.27,1)
prompt:EnableMouse(true) prompt:SetMovable(true) prompt:RegisterForDrag("LeftButton")
prompt:SetScript("OnDragStart",prompt.StartMoving) prompt:SetScript("OnDragStop",prompt.StopMovingOrSizing)
prompt:Hide()
local ptitle=label(prompt,"",15,-12,"GameFontNormalLarge")
local ptext=label(prompt,"",15,-39,"GameFontHighlight")
ptext:SetWidth(365) ptext:SetWordWrap(true)
local pending,current={},nil
local function validPrompt(p)
    if not p or not CT.db then return false end
    if p.type=="capture" then return CT.db.captureDraft~=nil end
    if not CT.db.settings.receive then return false end
    if p.type=="entry" then return CT.find(p.id,CT.db.inbox)~=nil end
    if p.type=="invite" then return CT.inviteValid(p.key) end
    if p.type=="request" then return CT.requestValid(p.key) end
end
local function finishPrompt()
    current=nil
    prompt:Hide()
    if CT.RefreshPrompts then CT.RefreshPrompts() end
end
local pAccept,pDecline,pReview,pLater
pAccept=button(prompt,"Accept",14,-139,88,function()
    local p=current
    if not validPrompt(p) then finishPrompt() return end
    if p.type=="entry" then
        local e,err=CT.accept(p.id)
        if not e then ptext:SetText(err) return end
        -- If the journal is displaying this offer, transition to its saved version.
        if selectedInbox and selected==p.id then tab=e.kind=="Rumor" and "Rumors" or "Tales" page=1 load(e,false) end
        CT.print("Added to your journal: "..e.title) CT.refresh()
    elseif p.type=="invite" then
        local ok,err=CT.respondInvite(p.key,true)
        if not ok then ptext:SetText(err) return end
    elseif p.type=="request" then
        local ok,sender=CT.respondRequest(p.key,true)
        if not ok then ptext:SetText(sender) return end
        replyTo,replyUntil=sender,CT.now()+300
        if not f:IsShown() then CT.toggle() end
        say("Tale requested by "..CT.actorLabel(sender)..". Choose a story; Tell aloud or Pass along prefills their game name once.")
        CT.print("Choose a tale for "..CT.actorLabel(sender)..". Nothing has been shared yet.")
    else reviewCapture() end
    finishPrompt()
end)
pDecline=button(prompt,"Decline",108,-139,88,function()
    local p=current
    if validPrompt(p) then
        if p.type=="entry" then
            CT.remove(p.id,CT.db.inbox)
            if selectedInbox and selected==p.id then reset("Tale") end
            CT.refresh()
        elseif p.type=="invite" then CT.respondInvite(p.key,false)
        elseif p.type=="request" then CT.respondRequest(p.key,false)
        else CT.db.captureDraft=nil CT.CaptureEnded() end
    end
    finishPrompt()
end)
pReview=button(prompt,"Review",202,-139,88,function()
    local p=current
    if validPrompt(p) and p.type=="entry" then
        local e=CT.find(p.id,CT.db.inbox)
        if CT.CloseCircle then CT.CloseCircle() end
        if CT.CloseLibrary then CT.CloseLibrary() end
        if mode=="tell" then clearNarrationSession() end
        names:ClearFocus() mfield:ClearFocus() modal:Hide() mode=nil
        if not f:IsShown() then CT.toggle() end
        tab="Inbox" page=1 search:SetText("") load(e,true)
    end
    finishPrompt()
end)
pLater=button(prompt,"Later",296,-139,85,function() finishPrompt() end)
function CT.RefreshPrompts()
    if validPrompt(current) then return end
    current=nil
    while #pending>0 and not current do
        local nextPrompt=table.remove(pending,1)
        if validPrompt(nextPrompt) then current=nextPrompt end
    end
    if not current then prompt:Hide() return end
    pReview:Hide() pLater:Show()
    if current.type=="entry" then
        local e=CT.find(current.id,CT.db.inbox)
        ptitle:SetText("A "..e.kind:lower().." was passed to you")
        ptext:SetText(CT.plain(CT.actorLabel(e.receivedFrom).." offers: "..e.title.."\nAccept into your journal, decline, or read it first."))
        pAccept:SetText("Accept") pDecline:SetText("Decline") pReview:Show() pLater:SetText("Later")
    elseif current.type=="invite" then
        ptitle:SetText("An invitation to listen")
        ptext:SetText(CT.plain(CT.actorLabel(current.sender).." invites you to hear: "..current.title.."\nChannel: "..current.narration..". Listen to capture their dialogue."))
        pAccept:SetText("Listen") pDecline:SetText("Decline") pLater:Hide()
    elseif current.type=="request" then
        ptitle:SetText("A request for a tale")
        ptext:SetText(CT.plain(CT.actorLabel(current.sender).." asks to hear a story. Accept to choose one from your journal, or decline. No story is sent automatically."))
        pAccept:SetText("Choose tale") pDecline:SetText("Decline") pLater:Hide()
    else
        ptitle:SetText("A tale is ready to review")
        ptext:SetText("The storyteller has finished. Review and edit the private draft, or discard it. No entry is saved until you choose to save.")
        pAccept:SetText("Review") pDecline:SetText("Discard") pLater:SetText("Later")
    end
    prompt:Show()
end
local function enqueue(p)
    if #pending<65 then pending[#pending+1]=p CT.RefreshPrompts() end
end
function CT.NotifyOffer(e) enqueue({type="entry",id=e.id}) end
function CT.NotifyInvite(item) CT.print(item.sender.." invites you to listen: "..item.title) enqueue({type="invite",key=item.key,sender=item.sender,narration=item.narration,title=item.title}) end
function CT.NotifyCaptureReady() enqueue({type="capture"}) end
function CT.NotifyRequest(item) enqueue({type="request",key=item.key,sender=item.sender}) end
-- Circle invitations must never wait behind an unanswered tale or capture
-- review. Keep this non-modal prompt independent and above the journal.
do
    local invite=CreateFrame("Frame","CampfireTalesCirclePrompt",UIParent,"BackdropTemplate")
    invite:SetSize(420,170) invite:SetPoint("TOP",UIParent,"TOP",0,-155)
    invite:SetFrameStrata("FULLSCREEN_DIALOG") invite:SetClampedToScreen(true)
    invite:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=14,insets={left=3,right=3,top=3,bottom=3}})
    invite:SetBackdropColor(.09,.07,.055,.99) invite:SetBackdropBorderColor(.74,.49,.27,1)
    invite:EnableMouse(true) invite:SetMovable(true) invite:RegisterForDrag("LeftButton")
    invite:SetScript("OnDragStart",invite.StartMoving) invite:SetScript("OnDragStop",invite.StopMovingOrSizing)
    invite:Hide()
    label(invite,"Fireside Circle invitation",15,-12,"GameFontNormalLarge")
    local text=label(invite,"",15,-41,"GameFontHighlight")
    text:SetWidth(390) text:SetWordWrap(true)
    local current
    local deferred={}
    local function respond(accept)
        if not current then return end
        local ok,err=CT.circleRespond(current.key,accept)
        if not ok then text:SetText(CT.plain(err)) return end
        CT.RefreshCircleInvites()
    end
    button(invite,"Join",15,-132,120,function() respond(true) end)
    button(invite,"Decline",149,-132,120,function() respond(false) end)
    button(invite,"Later",283,-132,120,function()
        if current then deferred[current.key]=true end
        CT.RefreshCircleInvites()
    end)
    function CT.RefreshCircleInvites()
        local list=CT.circleInvitations()
        local first
        for _,item in ipairs(list) do
            if not deferred[item.key] then first=item break end
        end
        for k in pairs(deferred) do
            if not CT.circleInviteValid(k) then deferred[k]=nil end
        end
        if not first then current=nil invite:Hide() return end
        if not current or first.key~=current.key then
            current=first
            text:SetText(CT.plain(CT.actorLabel(first.sender).." invites you to a Fireside Circle. Joining shares your character name with members, but sends or records no tales. You can also respond in /cft circle."))
        end
        if not invite:IsShown() then invite:Show() end
    end
    function CT.NotifyCircleInvite(item)
        CT.print(CT.actorLabel(item.sender).." invited you to a fireside circle. Open /cft circle if you missed the prompt.")
        CT.RefreshCircleInvites()
    end
end

-- Acceptance receipts are informational and separate from actionable
-- incoming offers. Never steal keyboard focus or require a response.
do
    local toast=CreateFrame("Frame","CampfireTalesAcceptedPrompt",UIParent,"BackdropTemplate")
    toast:SetSize(395,146) toast:SetPoint("TOPRIGHT",UIParent,"TOPRIGHT",-65,-365)
    toast:SetFrameStrata("DIALOG") toast:SetClampedToScreen(true)
    toast:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=14,insets={left=3,right=3,top=3,bottom=3}})
    toast:SetBackdropColor(.09,.07,.055,.99) toast:SetBackdropBorderColor(.74,.49,.27,1)
    toast:EnableMouse(true) toast:Hide()
    local heading=label(toast,"",15,-12,"GameFontNormalLarge")
    local message=label(toast,"",15,-39,"GameFontHighlight")
    message:SetWidth(365) message:SetWordWrap(true)
    local pending,current={},nil
    local elapsed=0
    local function show()
        if not current then
            toast:Hide()
            return
        end
        heading:SetText(current.kind.." accepted")
        message:SetText(CT.plain(current.title.."\nAccepted by: "..table.concat(current.names,", ")))
        elapsed=0 toast:Show()
    end
    local function nextNotice()
        current=table.remove(pending,1)
        show()
    end
    button(toast,"Dismiss",292,-111,88,nextNotice)
    toast:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed>=10 then nextNotice() end
    end)
    function CT.NotifyAccepted(info,who)
        local name=CT.clean(who,65)
        if current and current.id==info.id and #current.names<3 then
            current.names[#current.names+1]=name
            show()
            return
        end
        local last=pending[#pending]
        if last and last.id==info.id and #last.names<3 then last.names[#last.names+1]=name
        elseif #pending<20 then pending[#pending+1]={id=info.id,title=info.title,kind=info.kind,names={name}} end
        if not current then nextNotice() end
    end
end

-- Local backup/export window. Pages are intentionally copied by the player;
-- no game client file writes, addon whispers or public chat are involved.
local backup=panel(f,110,-86,680,500)
backup:SetFrameLevel(f:GetFrameLevel()+40) backup:EnableMouse(true) backup:Hide()
label(backup,"JOURNAL BACKUP & RESTORE",17,-14,"GameFontNormalLarge")
local bh=label(backup,"Choose an export or paste a backup page to restore it.",17,-42,"GameFontHighlightSmall",muted)
bh:SetWidth(646) bh:SetWordWrap(true)
local bwarn=label(backup,"Private notes, Private and Confidential entries are excluded from exports.",17,-106,"GameFontHighlightSmall",{1,.68,.37})
bwarn:SetWidth(646) bwarn:SetWordWrap(true)
local btext,bscroll=scrollBox(backup,16,-145,648,245,32000)
local binfo=label(backup,"",17,-404,"GameFontHighlightSmall",muted)
binfo:SetWidth(646) binfo:SetWordWrap(true)
local bpage=label(backup,"",119,-460,"GameFontHighlightSmall",muted)
local pages,backupIndex,backupMode=nil,1,nil
local bPrev,bNext,bCopy,bRestore,bSelected
local function backupStatus(t) binfo:SetText(CT.plain(t or "")) end
local function showBackupPage()
    if not pages then return end
    btext:ClearFocus() btext:SetText(pages[backupIndex])
    btext:SetCursorPosition(0) bscroll:SetVerticalScroll(0)
    bpage:SetText("Page "..backupIndex.." / "..#pages)
    bPrev:SetEnabled(backupIndex>1) bNext:SetEnabled(backupIndex<#pages)
    bCopy:Enable() bRestore:Disable()
    backupStatus("Select all, press Ctrl+C, then paste this complete page into a text file. Repeat for every page.")
end
local function exportEntries(entries)
    local result,err,included,excluded=CT.exportBackup(entries)
    if not result then backupStatus(err) return end
    pages=result backupIndex=1 backupMode="export"
    bh:SetText("Exported "..included.." shareable entries; excluded "..excluded.." restricted entries. Each page restores separately.")
    showBackupPage()
end
local function enterImport()
    backupMode="import" pages=nil backupIndex=1 btext:ClearFocus() btext:SetText("")
    bscroll:SetVerticalScroll(0) bpage:SetText("Restore mode")
    bPrev:Disable() bNext:Disable() bCopy:Disable() bRestore:Enable()
    bh:SetText("Paste one complete CFTBACKUP page from your text file. Restore merges entries and never overwrites existing stories.")
    backupStatus("Click inside the text box and press Ctrl+V. Then click Restore page.")
    btext:SetFocus()
end
button(backup,"Export journal",16,-74,152,function() exportEntries(CT.db.entries) end)
bSelected=button(backup,"Export selected",178,-74,152,function()
    local e=not selectedInbox and CT.find(selected)
    if e then exportEntries({e}) else backupStatus("Select and save a journal entry first.") end
end)
button(backup,"Restore backup",340,-74,155,enterImport)
button(backup,"Close",578,-10,85,function() btext:ClearFocus() backup:Hide() end)
bPrev=button(backup,"<",16,-453,45,function() if pages and backupIndex>1 then backupIndex=backupIndex-1 showBackupPage() end end)
bNext=button(backup,">",64,-453,45,function() if pages and backupIndex<#pages then backupIndex=backupIndex+1 showBackupPage() end end)
bCopy=button(backup,"Select all",245,-453,135,function()
    if backupMode~="export" or not pages then return end
    -- Restore exact generated page if the editable text was changed by accident.
    if btext:GetText()~=pages[backupIndex] then showBackupPage() end
    btext:SetFocus() btext:HighlightText()
    backupStatus("Press Ctrl+C now. Paste into a text file outside WoW.")
end)
bRestore=button(backup,"Restore page",390,-453,156,function()
    if backupMode~="import" then return end
    local result,err=CT.importBackup(btext:GetText())
    if not result then backupStatus(err) return end
    btext:ClearFocus() btext:SetText("")
    backupStatus("Page "..result.page.."/"..result.total..": "..result.added.." restored, "..result.skipped.." already present, "..result.conflicts.." preserved as copies. Paste the next page if needed.")
    say("Backup restored: "..result.added.." added to the journal.")
end)
function CT.OpenBackup()
    if CT.CloseCircle then CT.CloseCircle() end
    if not CT.db then return end
    if CT.CloseLibrary then CT.CloseLibrary() end
    if not f:IsShown() then CT.toggle() end
    clearFormFocus() search:ClearFocus() mfield:ClearFocus() names:ClearFocus()
    if CT.CloseTargetPanel then CT.CloseTargetPanel() end
    backup:Show()
    bSelected:SetEnabled(not selectedInbox and selected~=nil and CT.canBackup(CT.find(selected)) and true or false)
    if not backupMode then
        bPrev:Disable() bNext:Disable() bCopy:Disable() bRestore:Disable()
        bpage:SetText("No export yet") backupStatus("Export your saved journal or a single selected entry. Save any changes first.")
    end
end
button(f,"Backup / Restore",587,-22,140,CT.OpenBackup)
f:HookScript("OnHide",function() btext:ClearFocus() end)

-- Target actions work with or without TRP3. No hooks into protected unit menus,
-- no direct edits to TRP3 frames, and no automatic invitations or recording.
do
    local rp=panel(f,220,-126,460,392)
    rp:SetFrameLevel(f:GetFrameLevel()+50) rp:EnableMouse(true) rp:Hide()
    label(rp,"ROLEPLAY INTERACTIONS",16,-14,"GameFontNormalLarge")
    local targetText=label(rp,"Target another player.",16,-44,"GameFontHighlight")
    targetText:SetWidth(426) targetText:SetWordWrap(true)
    local chosenText=label(rp,"",16,-100,"GameFontHighlightSmall",muted)
    chosenText:SetWidth(426) chosenText:SetWordWrap(false)
    local help=label(rp,"",16,-245,"GameFontHighlightSmall",muted)
    help:SetWidth(426) help:SetWordWrap(true)
    local targetTell,targetShare,targetListen,targetAsk,targetProfile
    local useTRP=check(rp,"Use TRP3 when available",16,-293)
    local warnings=check(rp,"Warn about IC/OOC status",16,-321)
    local suppress=check(rp,"Suppress new RP invitations while OOC",16,-349)
    local function currentEntry()
        local e=not selectedInbox and selected and CT.find(selected)
        if e and e.permission==permission.value then return e end
    end
    local function getTarget()
        local name=CT.targetPlayer()
        if not name then help:SetText("Select another player first.") end
        return name
    end
    targetTell=button(rp,"Offer to tell selected",16,-126,208,function()
        local name,e=getTarget(),currentEntry()
        if not name or not CT.canNarrate(e) then return end
        rp:Hide() openPanel("tell",e,name)
    end)
    targetShare=button(rp,"Pass selected entry",236,-126,208,function()
        local name,e=getTarget(),currentEntry()
        if not name or not CT.canShare(e) then return end
        rp:Hide() openPanel("share",e,name)
    end)
    targetListen=button(rp,"Listen to target",16,-164,208,function()
        local name=getTarget()
        if not name then return end
        rp:Hide() openPanel("capture",nil,name)
    end)
    targetAsk=button(rp,"Ask for a tale",236,-164,208,function()
        local name=getTarget()
        if not name then return end
        rpConfirm({{channel="WHISPER",target=name}},function()
            local ok,err=CT.requestTale(name)
            local msg=ok and ("Tale request sent to "..CT.actorLabel(name)..".") or err
            help:SetText(CT.plain(msg)) say(msg)
        end)
    end)
    targetProfile=button(rp,"Open TRP3 profile",16,-202,428,function()
        local name=getTarget()
        if name then
            if CT.openRPProfile(name) then rp:Hide() f:Hide() else help:SetText("This profile could not be opened. Try opening it in TRP3.") end
        end
    end)
    local function refreshTarget()
        if not CT.db then return end
        local name,info=CT.targetPlayer()
        local own=CT.rpInfo(CT.name()).status or "Unknown"
        local trp=CT.db.settings.trp3
        local state=trp and (CT.rpAvailable() and "TRP3 detected" or "TRP3 unavailable") or "TRP3 integration off"
        local text=name and (CT.actorLabel(name).."  |  "..(info.status or "Status unknown")) or "Target another player to enable actions."
        targetText:SetText(CT.plain(text.."\n"..state.."  |  Your RP status: "..own))
        local e=currentEntry()
        chosenText:SetText(CT.plain(e and ("Selected: "..e.title.." ("..e.permission..")") or "Select a saved entry to tell or pass it along."))
        targetTell:SetEnabled(name~=nil and CT.canNarrate(e) and true or false)
        targetShare:SetEnabled(name~=nil and CT.canShare(e) and true or false)
        targetListen:SetEnabled(name~=nil and not CT.capture and not CT.db.captureDraft)
        targetAsk:SetEnabled(name~=nil and CT.networkReady and true or false)
        local a=trp and _G.TRP3_API
        targetProfile:SetEnabled(name~=nil and info.profileID~=nil and type(a)=="table" and type(a.register)=="table" and type(a.navigation)=="table" and type(a.register.openPageByProfileID)=="function" and type(a.navigation.openMainFrame)=="function" and true or false)
        useTRP:SetChecked(trp) warnings:SetChecked(CT.db.settings.rpWarnings) suppress:SetChecked(CT.db.settings.rpSuppressOOC)
        warnings:SetEnabled(trp) suppress:SetEnabled(trp)
    end
    for _,pair in ipairs({{useTRP,"trp3"},{warnings,"rpWarnings"},{suppress,"rpSuppressOOC"}}) do
        local b,key=pair[1],pair[2]
        b:SetScript("OnClick",function(self)
            CT.db.settings[key]=self:GetChecked() and true or false
            refreshTarget()
        end)
    end
    button(rp,"Close",359,-10,85,function() rp:Hide() end)
    local elapsed=0
    rp:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed>=.5 then elapsed=0 refreshTarget() end
    end)
    rp:RegisterEvent("PLAYER_TARGET_CHANGED")
    rp:SetScript("OnEvent",function() if rp:IsVisible() then refreshTarget() end end)
    function CT.CloseTargetPanel() rp:Hide() end
    function CT.OpenTarget()
        if CT.CloseCircle then CT.CloseCircle() end
        if not CT.db then return end
        if CT.CloseLibrary then CT.CloseLibrary() end
        if not f:IsShown() then CT.toggle() end
        clearFormFocus() search:ClearFocus() mfield:ClearFocus() names:ClearFocus() btext:ClearFocus()
        backup:Hide()
        help:SetText("Actions use your target's game name. Invitations require acceptance; no story or chat is sent without your choice.")
        rp:Show() refreshTarget()
    end
    button(f,"Target / RP",733,-22,112,CT.OpenTarget)
end

-- Separate opt-in world catalog; multi-level browse avoids a giant
-- dropdown, and the catalog itself is never a saved journal or network.
local function buildLibrary()
    local lib=panel(f,15,-66,870,535)
    lib:SetFrameLevel(f:GetFrameLevel()+65) lib:EnableMouse(true) lib:Hide()
    label(lib,"THE WORLD LIBRARY",16,-12,"GameFontNormalLarge")
    local total=#CT.libraryList()
    local intro=label(lib,total.." original RP tales & rumors. Read OOC; learn only what your character could know.",16,-37,"GameFontHighlightSmall",muted)
    intro:SetWidth(825) intro:SetWordWrap(true)
    local category,region,filter,style,pg,subPage,chosen="All","All subjects","All","All styles",1,1,nil
    local categoryButtons,subjectRows,rows,filterButtons={},{},{},{}
    local draw,drawSubjects,refreshPreview
    for i,cat in ipairs(CT.libraryCategories()) do
        local btn=button(lib,cat,15+(i-1)*105,-59,100,function()
            category=cat region="All subjects" subPage=1 pg=1 chosen=nil draw()
        end)
        categoryButtons[cat]=btn
    end

    local area=panel(lib,15,-94,180,426)
    label(area,"SUBJECTS",10,-9,"GameFontHighlightSmall")
    local allSubjects=button(area,"All subjects",8,-29,164,function()
        region="All subjects" pg=1 chosen=nil draw()
    end)
    for i=1,10 do
        local row=button(area,"",8,-59-(i-1)*30,164,function(self)
            if self.subject then region=self.subject pg=1 chosen=nil draw() end
        end)
        row:SetScript("OnEnter",function(self)
            if self.subject and GameTooltip then
                GameTooltip:SetOwner(self,"ANCHOR_RIGHT") GameTooltip:SetText(CT.plain(self.subject)) GameTooltip:Show()
            end
        end)
        row:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
        subjectRows[i]=row
    end
    local subText=label(area,"",65,-376,"GameFontHighlightSmall",muted)
    local sp=button(area,"<",8,-370,46,function() subPage=math.max(1,subPage-1) drawSubjects() end)
    local sn=button(area,">",126,-370,46,function() subPage=subPage+1 drawSubjects() end)
    local subCount=label(area,"",8,-404,"GameFontHighlightSmall",muted)
    drawSubjects=function()
        local subjects=CT.libraryRegions(category)
        local n=#subjects-1
        local pages=math.max(1,math.ceil(n/#subjectRows))
        subPage=math.max(1,math.min(pages,subPage))
        if region=="All subjects" then allSubjects:LockHighlight() else allSubjects:UnlockHighlight() end
        for i,row in ipairs(subjectRows) do
            local name=subjects[1+(subPage-1)*#subjectRows+i]
            row.subject=name
            if name then
                -- Full subject names are available in tooltip and preview.
                row:SetText(CT.plain(#name>25 and CT.clean(name,22).."..." or name))
                if name==region then row:LockHighlight() else row:UnlockHighlight() end
                row:Show()
            else row:Hide() end
        end
        subText:SetText(subPage.." / "..pages) sp:SetEnabled(subPage>1) sn:SetEnabled(subPage<pages)
        subCount:SetText(n.." subjects")
    end

    local listing=panel(lib,204,-94,282,426)
    label(listing,"SEARCH TITLE, SUBJECT OR WORDS",10,-9,"GameFontHighlightSmall",muted)
    local find=box(listing,10,-28,262,24,100)
    for i,v in ipairs({{"All","All"},{"Tales","Tale"},{"Rumors","Rumor"}}) do
        local btn=button(listing,v[1],10+(i-1)*89,-58,85,function()
            filter=v[2] pg=1 chosen=nil draw()
        end)
        filterButtons[v[2]]=btn
    end
    local styleButton=cycle(listing,CT.libraryStyles(),10,-87,262,function(v)
        style=v pg=1 chosen=nil draw()
    end)
    local resultCount=label(listing,"",12,-119,"GameFontHighlightSmall",muted)
    for i=1,7 do
        local row=CreateFrame("Button",nil,listing,"BackdropTemplate")
        row:SetPoint("TOPLEFT",10,-138-(i-1)*35) row:SetSize(262,33)
        row:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
        row.heading=label(row,"",5,-3,"GameFontHighlightSmall")
        row.heading:SetWidth(252) row.heading:SetWordWrap(false)
        row.sub=label(row,"",5,-17,"GameFontHighlightSmall",muted)
        row.sub:SetWidth(252) row.sub:SetWordWrap(false)
        row:SetScript("OnClick",function(self)
            if self.libraryEntry then chosen=self.libraryEntry.id draw() end
        end)
        rows[i]=row
    end
    local pgText=label(listing,"",110,-397,"GameFontHighlightSmall",muted)
    local prev=button(listing,"<",10,-392,55,function() pg=math.max(1,pg-1) chosen=nil draw() end)
    local nxt=button(listing,">",217,-392,55,function() pg=pg+1 chosen=nil draw() end)

    local detail=panel(lib,495,-94,360,426)
    local heading=label(detail,"Choose an entry",12,-10,"GameFontNormalLarge")
    heading:SetWidth(336) heading:SetWordWrap(true)
    local meta=label(detail,"",12,-58,"GameFontHighlightSmall",muted)
    meta:SetWidth(336) meta:SetWordWrap(true)
    local words,scroll=scrollBox(detail,10,-111,340,234,CT.MAX_BODY,true)
    local hint=label(detail,"",12,-352,"GameFontHighlightSmall",muted)
    hint:SetWidth(336) hint:SetWordWrap(true)
    local action=button(detail,"Learn entry",12,-390,336,function()
        if not chosen then return end
        local state,saved=CT.libraryState(chosen)
        if state=="saved" or state=="inbox" then
            if not saved then return end
            lib:Hide() find:ClearFocus()
            tab=state=="inbox" and "Inbox" or (saved.kind=="Rumor" and "Rumors" or "Tales")
            page=1 search:SetText("") load(saved,state=="inbox")
            return
        end
        local e,err=CT.learnLibrary(chosen)
        if not e then hint:SetText(CT.plain(err)) return end
        say("Learned: "..e.title)
        draw()
    end)
    local previewed
    refreshPreview=function()
        local template=CT.libraryFind(chosen)
        if not template then
            heading:SetText("Choose an entry") meta:SetText("") words:SetText("")
            hint:SetText("Select a title to preview it. Browsing never learns or shares an entry.")
            action:SetText("Learn entry") action:Disable() previewed=nil
            return
        end
        heading:SetText(CT.plain(template.title))
        meta:SetText(CT.plain(template.region.."  |  "..template.style.."  |  "..template.truth.."\n"..template.faction.."  |  "..template.kind.." / Public"))
        if previewed~=chosen then
            words:SetText(CT.plain(template.body)) words:SetCursorPosition(0) scroll:SetVerticalScroll(0) previewed=chosen
        end
        local state=CT.libraryState(chosen)
        if state=="saved" then
            hint:SetText("Already learned. Open your journal copy to tell, share, retell, or annotate.")
            action:SetText("Open journal entry") action:Enable()
        elseif state=="inbox" then
            hint:SetText("A player offered this entry. Review and accept or decline it in your Inbox.")
            action:SetText("Review inbox offer") action:Enable()
        else
            hint:SetText("Optional RP material, not canon or live news. Learn to save a Public copy.")
            action:SetText("Learn entry") action:SetEnabled(#CT.db.entries<CT.MAX_ENTRIES)
            if #CT.db.entries>=CT.MAX_ENTRIES then hint:SetText("Your journal is full (500 entries). Browse without learning.") end
        end
    end
    draw=function()
        if not CT.db then return end
        local list=CT.libraryList(region,filter,find:GetText(),category,style)
        local pages=math.max(1,math.ceil(#list/#rows))
        pg=math.max(1,math.min(pg,pages))
        local onPage=false
        for i,row in ipairs(rows) do
            local e=list[(pg-1)*#rows+i]
            row.libraryEntry=e
            if e then
                if e.id==chosen then onPage=true end
                local state=CT.libraryState(e.id)
                row.heading:SetText(CT.plain(e.title))
                row.sub:SetText(CT.plain(e.region.." / "..e.style..(state=="saved" and " / Learned" or state=="inbox" and " / Inbox" or "")))
                row:Show()
            else row:Hide() end
        end
        if not onPage then
            local first=list[(pg-1)*#rows+1]
            chosen=first and first.id or nil
        end
        for _,row in ipairs(rows) do
            if row.libraryEntry and row.libraryEntry.id==chosen then
                row:SetBackdropColor(.33,.22,.12,1) row:LockHighlight()
            else row:SetBackdropColor(.17,.13,.10,1) row:UnlockHighlight() end
        end
        for name,btn in pairs(categoryButtons) do if name==category then btn:LockHighlight() else btn:UnlockHighlight() end end
        for name,btn in pairs(filterButtons) do if name==filter then btn:LockHighlight() else btn:UnlockHighlight() end end
        resultCount:SetText(#list.." matching entries")
        pgText:SetText(pg.." / "..pages) prev:SetEnabled(pg>1) nxt:SetEnabled(pg<pages)
        drawSubjects() refreshPreview()
    end
    find:SetScript("OnTextChanged",function() pg=1 chosen=nil draw() end)
    button(lib,"Close",765,-10,90,function() CT.CloseLibrary() end)
    function CT.CloseLibrary() find:ClearFocus() lib:Hide() end
    function CT.RefreshLibrary() if lib:IsVisible() then draw() end end
    function CT.OpenLibrary()
        if CT.CloseCircle then CT.CloseCircle() end
        if not CT.db then return end
        if not f:IsShown() then CT.toggle() end
        if modal:IsVisible() then
            say("Close the Tell, Pass along or Listen window before browsing the library.")
            return
        end
        clearFormFocus() search:ClearFocus() btext:ClearFocus() backup:Hide()
        if CT.CloseTargetPanel then CT.CloseTargetPanel() end
        lib:Show() draw()
    end
    f:HookScript("OnHide",CT.CloseLibrary)
    button(f,"World Library",313,-22,130,CT.OpenLibrary)
end
buildLibrary()

-- The circle is an optional audience shortcut, not a second storytelling UI.
-- A single panel, no queue, leader, chat feed, or ready/waiting screen.
if CT.circleStatus then
    local circle=panel(f,100,-88,700,490)
    circle:SetFrameLevel(f:GetFrameLevel()+65) circle:EnableMouse(true) circle:Hide()
    label(circle,"FIRESIDE CIRCLES",16,-12,"GameFontNormalLarge")
    local sub=label(circle,"Invite anyone, tell naturally, leave whenever you like.",16,-37,"GameFontHighlightSmall",muted)
    sub:SetWidth(670)
    local summary=label(circle,"",16,-61,"GameFontHighlight")
    summary:SetWidth(670)
    local roster=panel(circle,14,-83,278,340)
    label(roster,"BY THE FIRE",12,-9,"GameFontNormal")
    local members={}
    for i=1,12 do
        members[i]=label(roster,"",12,-34-(i-1)*23,"GameFontHighlightSmall",muted)
        members[i]:SetWidth(254) members[i]:SetWordWrap(false)
    end
    local incomingLabel=label(roster,"",12,-100,"GameFontHighlight")
    incomingLabel:SetWidth(254) incomingLabel:SetWordWrap(true) incomingLabel:Hide()
    local function respondInline(accept)
        local item=CT.circleInvitations()[1]
        if item then
            local ok,err=CT.circleRespond(item.key,accept)
            if not ok then CT.print(err) end
        end
    end
    local acceptInvite=button(roster,"Accept invite",12,-230,254,function() respondInline(true) end)
    local declineInvite=button(roster,"Decline invite",12,-260,254,function() respondInline(false) end)
    acceptInvite:Hide() declineInvite:Hide()
    local toolsPanel=panel(circle,302,-83,384,340)
    label(toolsPanel,"INVITE A PLAYER",12,-10,"GameFontNormal")
    local field=box(toolsPanel,14,-35,356,25,100)
    local inviteNamed,inviteTarget,refresh
    local info=label(circle,"",16,-429,"GameFontHighlightSmall",muted)
    info:SetWidth(478) info:SetWordWrap(true)
    local tip=label(toolsPanel,"Select a visible player or enter a character name.",12,-95,"GameFontHighlightSmall",muted)
    tip:SetWidth(360) tip:SetWordWrap(true)
    local candidateRows={}
    local candidatePage=1
    local pageText,prev,nextPage
    local leave
    local function report(text)
        info:SetText(CT.plain(text or ""))
        say(text)
    end
    function CT.CircleInviteAction(name)
        name=CT.trim(name)
        local allowed,err=CT.circleCanInvite(name)
        if not allowed then report(err) CT.print(err) return end
        rpConfirm({{channel="WHISPER",target=name}},function()
            local ok,msg=CT.circleInvite(name)
            if ok then report("Invitation sent to "..CT.actorLabel(name)..". They can join or decline.")
            else report(msg) CT.print(msg) end
            if refresh then refresh() end
        end)
    end
    inviteNamed=button(toolsPanel,"Invite",12,-66,174,function() CT.CircleInviteAction(field:GetText()) end)
    inviteTarget=button(toolsPanel,"Invite target",196,-66,176,function()
        local name=CT.circleTarget()
        if name then CT.CircleInviteAction(name) else report("Target another player first.") end
    end)
    label(toolsPanel,"NEARBY / GROUP (as visible to the client)",12,-124,"GameFontHighlightSmall",muted)
    for i=1,5 do
        local row=button(toolsPanel,"",12,-144-(i-1)*29,360,function(self)
            if self.candidate then field:SetText(self.candidate.name) field:ClearFocus() end
        end)
        row:SetScript("OnEnter",function(self)
            if self.candidate and GameTooltip then
                GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
                GameTooltip:SetText(CT.plain(CT.actorLabel(self.candidate.name).." / "..self.candidate.source))
                GameTooltip:Show()
            end
        end)
        row:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
        candidateRows[i]=row
    end
    pageText=label(toolsPanel,"",129,-301,"GameFontHighlightSmall",muted)
    prev=button(toolsPanel,"<",12,-293,76,function() candidatePage=candidatePage-1 refresh() end)
    nextPage=button(toolsPanel,">",296,-293,76,function() candidatePage=candidatePage+1 refresh() end)
    button(circle,"Close",598,-10,86,function() CT.CloseCircle() end)
    leave=button(circle,"Leave circle",512,-445,174,function()
        CT.circleLeave() report("You can continue ordinary roleplay and storytelling.")
    end)
    refresh=function()
        if not CT.db then return end
        local state=CT.circleStatus()
        local text=state.joining and ("Joining "..CT.actorLabel(state.joining).." ...")
            or state.active and ((#state.members+1).." / "..state.max.." around the fire  |  "..#state.pending.." pending ("..state.delivered.." delivered)")
            or "No active circle. Your first invitation starts one."
        summary:SetText(CT.plain(text))
        local invitations=CT.circleInvitations()
        local item=invitations[1]
        members[1]:SetText(item and "INVITATION RECEIVED" or state.active and CT.plain(CT.actorLabel(CT.name()).." (you)") or "Invite someone to begin.")
        if item then
            incomingLabel:SetText(CT.plain(CT.actorLabel(item.sender).." invites you to join a circle."..(#invitations>1 and ("\n"..(#invitations-1).." additional invitation(s).") or "")))
            incomingLabel:Show() acceptInvite:Show() declineInvite:Show()
        else
            incomingLabel:Hide() acceptInvite:Hide() declineInvite:Hide()
        end
        for i=2,#members do
            local name=state.members[i-1]
            members[i]:SetText(name and CT.plain(CT.actorLabel(name)) or "")
        end
        leave:SetText(state.joining and "Cancel joining" or "Leave circle")
        leave:SetEnabled(state.active or state.joining~=nil)
        local canInvite=CT.circleCanInvite(CT.trim(field:GetText()))
        inviteNamed:SetEnabled(canInvite and true or false)
        local target=CT.circleTarget()
        inviteTarget:SetEnabled(target and CT.circleCanInvite(target) and true or false)
        local list=CT.circleCandidates()
        local eligible={}
        for _,candidate in ipairs(list) do
            if CT.circleCanInvite(candidate.name) then eligible[#eligible+1]=candidate end
        end
        local pages=math.max(1,math.ceil(#eligible/#candidateRows))
        candidatePage=math.max(1,math.min(pages,candidatePage))
        for i,row in ipairs(candidateRows) do
            local candidate=eligible[(candidatePage-1)*#candidateRows+i]
            row.candidate=candidate
            if candidate then
                row:SetText(CT.plain(CT.clean(CT.actorLabel(candidate.name),46).." / "..candidate.source))
                row:Show()
            else row:Hide() end
        end
        pageText:SetText(#eligible.." available  |  "..candidatePage.." / "..pages)
        prev:SetEnabled(candidatePage>1) nextPage:SetEnabled(candidatePage<pages)
        if state.full then tip:SetText("Circle full. Wait for a member to leave.")
        elseif state.joining then tip:SetText("Finish joining or cancel before inviting.")
        else tip:SetText("Select a visible player or enter a character name.") end
    end
    field:SetScript("OnTextChanged",function() if circle:IsVisible() then inviteNamed:SetEnabled(CT.circleCanInvite(CT.trim(field:GetText())) and true or false) end end)
    local elapsed=0
    circle:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed>=1 then elapsed=0 refresh() end
    end)
    function CT.RefreshCircle()
        refreshInvite()
        if circle:IsVisible() then refresh() end
    end
    function CT.CloseCircle() field:ClearFocus() circle:Hide() end
    function CT.OpenCircle()
        if not CT.db then return end
        if not f:IsShown() then CT.toggle() end
        if modal:IsVisible() then say("Close the Tell, Pass along or Listen window first.") return end
        clearFormFocus() search:ClearFocus() btext:ClearFocus() backup:Hide()
        CT.CloseLibrary() CT.CloseTargetPanel()
        circle:Show() refresh()
        info:SetText("Use Circle only in Tell aloud or Pass along to fill recipients. Chat channel confirmation and sharing permissions still apply.")
    end
    f:HookScript("OnHide",CT.CloseCircle)
    button(f,"Fireside Circles",449,-22,132,CT.OpenCircle)
end

local launcher=CreateFrame("Button","CampfireTalesMinimapButton",Minimap)
launcher:SetSize(30,30) launcher:SetPoint("TOPRIGHT",Minimap,"TOPRIGHT",3,-30)
launcher:SetNormalTexture("Interface\\Icons\\Spell_Fire_Campfire")
launcher:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square","ADD")
launcher:SetScript("OnClick",CT.toggle)
launcher:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_LEFT") GameTooltip:SetText("Campfire Tales") GameTooltip:AddLine("Open your hearthside journal",1,1,1) GameTooltip:Show() end)
launcher:SetScript("OnLeave",function() GameTooltip:Hide() end)
