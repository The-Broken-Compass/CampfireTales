local _, CT = ...
local gold={0.89,0.70,0.43}
local muted={0.83,0.79,0.72}
local
f=CreateFrame("Frame","CampfireTalesJournal",UIParent,"BackdropTemplate")
f:SetSize(1064,674) f:SetPoint("CENTER") f:SetFrameStrata("DIALOG")
f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=16,insets={left=3,right=3,top=3,bottom=3}})
f:SetBackdropColor(.075,.059,.05,.99) f:SetBackdropBorderColor(.63,.43,.24,1)
CT.bookWindow(f,"BookSpread")
CT.bookGutter(f,312,64,83,10)
CT.bookLeaf(f,898,64,84,150)
CT.bookColophon(f,916,-222,112)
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
    local b=(CT.newButton and CT.newButton(parent) or CreateFrame("Button",nil,parent,"UIPanelButtonTemplate"))
    b:SetSize(w,24) b:SetPoint("TOPLEFT",x,y) b:SetText(text) b:SetScript("OnClick",fn)
    return b
end
local function box(parent,x,y,w,h,max,multi)
    local e=CreateFrame("EditBox",nil,parent,multi and nil or "InputBoxTemplate")
    e:SetSize(w,h) e:SetPoint("TOPLEFT",x,y) e:SetAutoFocus(false) e:SetFontObject("ChatFontNormal")
    e:SetMaxLetters(max) e:SetMultiLine(multi or false)
    e:SetBlinkSpeed(0.5) e:EnableMouse(true)
    if e.SetMouseClickEnabled then e:SetMouseClickEnabled(true) end
    if e.SetMouseMotionEnabled then e:SetMouseMotionEnabled(true) end
    if e.SetHighlightColor then e:SetHighlightColor(.24,.48,.76,.72) end
    e:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    if not multi then e:SetScript("OnEnterPressed",function(self) self:ClearFocus() end) end
    if CT.attachEditorAccess then CT.attachEditorAccess(e,parent,multi) end
    return e
end
local function panel(parent,x,y,w,h)
    local p=CreateFrame("Frame",nil,parent,"BackdropTemplate")
    p:SetPoint("TOPLEFT",x,y) p:SetSize(w,h)
    p:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    p:SetBackdropColor(.11,.085,.066,1) p:SetBackdropBorderColor(.28,.20,.13,1)
    return p
end
-- Native EditBox handles keyboard editing and the actual selection/clipboard.
-- A separate viewport-sized pointer surface owns mouse gestures. It
-- never scrolls with the EditBox, and never covers the scrollbar.
-- The underlying native EditBox still handles keyboard and clipboard.
local function scrollBox(parent,x,y,w,h,max,readOnly,clickNavigation)
    clickNavigation=clickNavigation or not readOnly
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
    if e.SetHighlightColor then e:SetHighlightColor(.24,.48,.76,.72) end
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
    local press,lastClick
    local selectionAnchor,selectionEnd,applyingRange
    local surface
    if clickNavigation then
        -- Do not parent this to the scroll child: the hit target must stay
        -- fixed in the visible viewport even when the text scrolls.
        surface=CreateFrame("Frame",nil,p)
        surface:SetAllPoints(s)
        surface:SetFrameLevel(e:GetFrameLevel()+1)
        surface:EnableMouse(true)
        if surface.SetMouseClickEnabled then surface:SetMouseClickEnabled(true) end
        if surface.SetMouseMotionEnabled then surface:SetMouseMotionEnabled(true) end
        surface:EnableMouseWheel(true)
        e.selectionSurface=surface
    end
    local function cancelDrag()
        press=nil
        if surface then surface:SetScript("OnUpdate",nil) end
    end
    local measuring=clickNavigation and p:CreateFontString(nil,"ARTWORK") or nil
    local heightMeasure=p:CreateFontString(nil,"ARTWORK")
    heightMeasure:SetFontObject("ChatFontNormal"); heightMeasure:SetWidth(w-35-2*padX); heightMeasure:SetWordWrap(true); heightMeasure:Hide()
    function e:ResetEditorScroll() s:SetVerticalScroll(0) end
    if measuring then measuring:SetFontObject("ChatFontNormal") measuring:SetWordWrap(false) measuring:Hide() end
    local function measure(text)
        if not measuring or text=="" then return 0 end
        measuring:SetText(CT.plain(text))
        local measured=measuring.GetUnboundedStringWidth and measuring:GetUnboundedStringWidth() or measuring:GetStringWidth()
        if type(measured)=="number" and measured>0 then return measured end
        local glyphs=#(text:gsub("[\128-\191]",""))
        return glyphs*(select(2,e:GetFont()) or 13)*.5
    end
    local function getLayout(throughRow)
        local text=e:GetText()
        local width=math.max(1,e:GetWidth()-padX*2)
        local path,size,flags=e:GetFont()
        local fontKey=tostring(path)..":"..tostring(size)..":"..tostring(flags)
        if fontKey~=measureFont then
            if path and size then measuring:SetFont(path,size,flags or "") end
            measureFont=fontKey layout=nil
        end
        if not layout or layoutText~=text or layoutWidth~=width then
            layout=CT.editorLayoutBuilder(text,width,measure)
            layoutText=text layoutWidth=width
        end
        return layout(throughRow)
    end
    local function pointer(outside)
        if not GetCursorPosition then return end
        local mouseX,mouseY=CT.publicCall(GetCursorPosition)
        if type(mouseX)~="number" or type(mouseY)~="number" then return end
        local scale=s:GetEffectiveScale()
        local left,top=s:GetLeft(),s:GetTop()
        if not left or not top or not scale or scale<=0 then return end
        local px,py=mouseX/scale-left,top-mouseY/scale
        if not outside and (px<0 or py<0 or px>s:GetWidth() or py>s:GetHeight()) then return end
        return px,py,mouseX,mouseY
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
        cancelDrag()
        lastClick=nil selectionAnchor=nil selectionEnd=nil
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
        if surface then
            surface:EnableMouse(not readOnly)
            if surface.SetMouseClickEnabled then surface:SetMouseClickEnabled(not readOnly) end
            if surface.SetMouseMotionEnabled then surface:SetMouseMotionEnabled(not readOnly) end
            if readOnly then surface:Hide() else surface:Show() end
        end
        if readOnly then
            self:ClearFocus()
            stopBlink()
            self:HighlightText(0,0)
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
    e:SetScript("OnHide",function(self)
        self:ClearFocus() stopBlink()
        if surface then surface:Hide() end
    end)
    e:SetScript("OnShow",function()
        if surface and not readOnly then surface:Show() end
        updateHitRect()
    end)
    local function refreshEditorMetrics(self)
        cancelDrag()
        selectionAnchor=nil selectionEnd=nil lastClick=nil
        layout=nil
        local fontHeight=select(2,self:GetFont()) or 13
        local lines=self:GetNumLetters()
        local _,newlines=self:GetText():gsub("\n","")
        local cols=math.max(1,math.floor((w-35-2*padX)/(fontHeight*.48)))
        local estimated=(math.ceil(lines/cols)+newlines+3)*fontHeight+2*padY
        if heightMeasure.GetStringHeight and #self:GetText()<=16000 then
            local ok,measured=pcall(function()
                local path,size,flags=self:GetFont()
                if path and size then heightMeasure:SetFont(path,size,flags or "") end
                heightMeasure:SetText(CT.plain(self:GetText()))
                return heightMeasure:GetStringHeight()
            end)
            if ok and CT.safe(measured) and type(measured)=="number" and measured>0 then estimated=math.max(estimated,measured+fontHeight*2+2*padY) end
        end
        self:SetHeight(math.max(h-14,estimated))
        updateHitRect()
    end
    e:SetScript("OnTextChanged",refreshEditorMetrics)
    e:SetScript("OnCursorChanged",function(self,xPos,yPos,_,cursorHeight)
        if not CT.safe(xPos) or not CT.safe(yPos) or not CT.safe(cursorHeight)
            or type(xPos)~="number" or type(yPos)~="number" or type(cursorHeight)~="number" then return end
        cursorEvents=cursorEvents+1
        if not applyingRange and not press and self:GetCursorPosition()~=selectionEnd then
            selectionAnchor=nil selectionEnd=nil
        end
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
            if press then updateCaret() else revealCursor() end
        else
            updateCaret()
        end
    end)
    if clickNavigation then
        local function editable()
            return not readOnly and e:IsEnabled() and e:IsVisible()
        end
        local function lineHeight()
            return math.max(1,ch+(e.GetSpacing and (e:GetSpacing() or 0) or 0))
        end
        local function positionAt(px,py)
            local height=lineHeight()
            local y=py+(s:GetVerticalScroll() or 0)-padY
            local rows=getLayout(math.floor(math.max(0,y)/height)+1)
            return CT.editorCursorAt(rows,px-padX,y,height,measure)
        end
        local function setRange(pos,visualX,visualY,anchor,dragging)
            local before=cursorEvents
            applyingRange=true
            -- Set the cursor before applying a real native selection so
            -- Ctrl+C/Ctrl+X/Ctrl+V work without a custom clipboard.
            e:SetCursorPosition(pos)
            if anchor~=nil and anchor~=pos then
                e:HighlightText(math.min(anchor,pos),math.max(anchor,pos))
                selectionAnchor=anchor selectionEnd=pos
            else
                e:HighlightText(0,0)
                selectionAnchor=nil selectionEnd=nil
            end
            applyingRange=false
            if cursorEvents==before or dragging then
                cx=padX+visualX cy=-padY-visualY
            end
            phase=true elapsed=0
            if dragging then updateHitRect() else revealCursor() end
        end
        local function updateDrag(dt,final)
            local active=press
            if not active or not editable() or not e:HasFocus() then cancelDrag() return end
            local px,py,mx,my=pointer(true)
            if not px then return end
            local scale=s:GetEffectiveScale() or 1
            if not active.dragging then
                if math.abs(mx-active.x)>3*scale or math.abs(my-active.y)>3*scale then
                    active.dragging=true lastClick=nil
                else return end
            end
            local height=s:GetHeight()
            if not final then
                local delta=py<0 and py or py>height and py-height or 0
                if delta~=0 then
                    local direction=delta<0 and -1 or 1
                    local speed=math.min(600,80+math.abs(delta)*5)
                    local current=s:GetVerticalScroll() or 0
                    local target=math.max(0,math.min(s:GetVerticalScrollRange(),current+direction*speed*math.min(dt,0.1)))
                    if target~=current then s:SetVerticalScroll(target) end
                end
            end
            local pos,visualX,visualY=positionAt(math.max(0,math.min(s:GetWidth(),px)),math.max(0,math.min(math.max(0,height-0.01),py)))
            if final or active.last~=pos or active.lastEvents~=cursorEvents then
                setRange(pos,visualX,visualY,active.anchor,true)
                active.last=pos active.lastEvents=cursorEvents
                CT.editorMouseStatus="drag "..math.abs(pos-active.anchor).." bytes"
            end
        end
        local function mouseUp(_,mouseButton)
            if mouseButton~="LeftButton" or not press then return end
            local active=press
            updateDrag(0,true)
            cancelDrag()
            if active.dragging then
                CT.editorMouseStatus="released "..math.abs((active.last or active.anchor)-active.anchor).." bytes"
            else
                local _,_,mx,my=pointer()
                local now=CT.publicCall(GetTime)
                if mx and type(now)=="number" and not active.special then lastClick={at=now,x=mx,y=my} end
                CT.editorMouseStatus=active.special or "click released"
            end
        end
        local function dragTick(_,dt)
            if not press or not editable() or not e:HasFocus() then cancelDrag() return end
            -- The mouse-up may go to another frame after leaving the box.
            -- Support both button identifier conventions on older clients.
            local held=CT.publicCall(IsMouseButtonDown,"LeftButton")
            if held~=true then
                local numeric=CT.publicCall(IsMouseButtonDown,1)
                if numeric==true or held==nil then held=numeric end
            end
            if held==nil then held=CT.publicCall(IsMouseButtonDown) end
            if held==false then mouseUp(surface,"LeftButton") else updateDrag(dt,false) end
        end
        surface:SetScript("OnMouseDown",function(_,mouseButton)
            if mouseButton~="LeftButton" or not editable() then return end
            local px,py,mx,my=pointer()
            if not px then CT.editorMouseStatus="press outside viewport" return end
            local pos,visualX,visualY=positionAt(px,py)
            local previous=e:GetCursorPosition()
            local alreadyFocused=e:HasFocus()
            local now=CT.publicCall(GetTime)
            local scale=s:GetEffectiveScale() or 1
            local repeated=alreadyFocused and type(now)=="number" and lastClick and now-lastClick.at<0.35
                and math.abs(mx-lastClick.x)<4*scale and math.abs(my-lastClick.y)<4*scale
            local shifted=alreadyFocused and CT.publicCall(IsShiftKeyDown)==true
            local anchor=shifted and ((selectionEnd==previous and selectionAnchor) or previous) or pos
            lastClick=nil
            if not alreadyFocused then e:SetFocus() end
            if not e:HasFocus() then CT.editorMouseStatus="focus failed" return end
            press={anchor=anchor,x=mx,y=my,dragging=false}
            if shifted then
                setRange(pos,visualX,visualY,anchor,false)
                press.special="shift selection"
            elseif repeated then
                local first,last=CT.editorWordRange(e:GetText(),pos)
                press.anchor=first
                setRange(last,visualX,visualY,first,false)
                press.special="word selection"
            else
                setRange(pos,visualX,visualY,nil,false)
            end
            CT.editorMouseStatus="press captured"
            -- Tracking belongs to the pointer surface, not the caret's
            -- blinking handler or native EditBox mouse callbacks.
            surface:SetScript("OnUpdate",dragTick)
        end)
        surface:SetScript("OnMouseUp",mouseUp)
        surface:SetScript("OnHide",function() cancelDrag() lastClick=nil end)
        surface:SetScript("OnMouseWheel",function(_,delta)
            if not editable() then return end
            local current=s:GetVerticalScroll() or 0
            local target=math.max(0,math.min(s:GetVerticalScrollRange(),current-delta*lineHeight()*3))
            if target~=current then s:SetVerticalScroll(target) end
        end)
        function e:JumpEditorPosition(atEnd)
            if readOnly or not self:IsEnabled() then return end
            cancelDrag()
            lastClick=nil selectionAnchor=nil selectionEnd=nil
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
    if CT.attachEditorAccess then CT.attachEditorAccess(e,parent,true,refreshEditorMetrics) end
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
local icon=f:CreateTexture(nil,"ARTWORK") icon:SetSize(40,40) icon:SetPoint("TOPLEFT",22,-18) icon:SetTexture(CT.ICON_TEXTURE)
local brand=label(f,"CAMPFIRE TALES",72,-23,"GameFontNormalLarge");brand:SetWidth(248);brand:SetWordWrap(false)
local editionLabel=label(f,CT.edition:upper().." EDITION   /   v"..CT.version,73,-46,"GameFontHighlightSmall",muted);editionLabel:SetWidth(250);editionLabel:SetWordWrap(false)
local close=CreateFrame("Button",nil,f,"UIPanelCloseButton") close:SetPoint("TOPRIGHT",-16,-16)
local status=label(f,"",30,-614,"GameFontHighlightSmall",muted) status:SetWidth(650)
local function say(msg) status:SetText(CT.plain(msg or "")) end
local left=panel(f,22,-66,285,535)
local right=panel(f,317,-66,575,535)
left:SetBackdropColor(.11,.085,.066,.67);right:SetBackdropColor(.11,.085,.066,.67)
-- Secondary actions stay in contextual menus instead of competing with writing.
local libraryMenu=panel(f,472,-52,245,204);libraryMenu:SetFrameLevel(f:GetFrameLevel()+28);libraryMenu:EnableMouse(true);libraryMenu:Hide()
local entryMenu=panel(f,550,-265,300,246);entryMenu:SetFrameLevel(f:GetFrameLevel()+28);entryMenu:EnableMouse(true);entryMenu:Hide()
local function menuToggle(menu,other) if menu:IsShown() then menu:Hide() else other:Hide();menu:Show() end end
local function menuButton(menu,text,y,fn) return button(menu,text,12,y,menu==libraryMenu and 221 or 276,function() menu:Hide();fn() end) end
button(f,"More tools >",472,-22,132,function() menuToggle(libraryMenu,entryMenu) end)
button(right,"Entry tools >",343,-496,106,function() menuToggle(entryMenu,libraryMenu) end)
button(f,"Help / tutorials",614,-22,132,function() libraryMenu:Hide();entryMenu:Hide();if CT.Tutorial then CT.Tutorial.open(false) end end)
button(libraryMenu,"Close",12,-172,221,function() libraryMenu:Hide() end)
button(entryMenu,"Close",12,-214,276,function() entryMenu:Hide() end)
f:HookScript("OnHide",function() libraryMenu:Hide();entryMenu:Hide() end)
local tab="Tales"
local page=1
local selected,selectedInbox
local original={}
local blankBaseline
local draftKind="Tale"
local tabButtons={}
local search=box(left,13,-45,258,24,100)
local rows={}
local count=label(left,"",13,-75,"GameFontHighlightSmall",muted);count:SetWidth(145);count:SetWordWrap(false)
local controls={}
local hookOnly=false
local hookFilter,questHook,createQuest,relatedQuest,horizonButton
local refreshList,load,reset,openPanel
local favorite
local favoritesFirst=check(left,"Favorites first",13,-91)
favoritesFirst:SetScript("OnClick",function(self) if CT.db then CT.db.settings.favoritesFirst=self:GetChecked() and true or false;page=1;refreshList() end end)
local function chooseTab(v)
    if tab~=v and f.bcPageTurn then f.bcPageTurn() end
    tab=v page=1 selected=nil selectedInbox=false
    if v=="Inbox" then hookOnly=false end
    refreshList()
    reset(v=="Rumors" and "Rumor" or "Tale")
end
label(left,"YOUR JOURNAL",13,-15,"GameFontNormalSmall")
for i,v in ipairs({"Tales","Rumors","Inbox"}) do
    tabButtons[v]=button(f,v,904,-80-(i-1)*34,126,function() chooseTab(v) end)
    CT.bookmark(tabButtons[v])
end
for i=1,10 do
    local b=CreateFrame("Button",nil,left,"BackdropTemplate")
    b:SetSize(263,32) b:SetPoint("TOPLEFT",11,-116-(i-1)*34)
    b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
    b:SetBackdropColor(.17,.13,.10,1)
    b.title=label(b,"",8,-5,"GameFontNormal") b.title:SetWidth(218) b.title:SetWordWrap(false)
    b.info=label(b,"",8,-19,"GameFontHighlightSmall",muted) b.info:SetWidth(218) b.info:SetWordWrap(false)
    b:SetScript("OnEnter",function(self) self:SetBackdropColor(.27,.20,.13,1) end)
    b:SetScript("OnLeave",function(self) if self.entry and self.entry.id==selected then self:SetBackdropColor(.33,.22,.12,1) else self:SetBackdropColor(.17,.13,.10,1) end end)
    b:SetScript("OnClick",function(self) if self.entry then load(self.entry,tab=="Inbox") end end)
    local star=CreateFrame("Button","CampfireTalesFavorite"..i,b)
    star:SetSize(27,27);star:SetPoint("RIGHT",b,"RIGHT",-3,0)
    star:SetNormalTexture("Interface\\AddOns\\CampfireTales\\Media\\StarOff")
    star:SetScript("OnClick",function()
        if tab=="Inbox" or not b.entry then return end
        local e=CT.toggleFavorite(b.entry.id);if not e then return end
        if selected==e.id and not selectedInbox then favorite:SetChecked(e.favorite);original.favorite=e.favorite end
        refreshList();say(e.favorite and "Added to favorites." or "Removed from favorites.")
    end)
    star:SetScript("OnEnter",function(self) if GameTooltip then GameTooltip:SetOwner(self,"ANCHOR_TOP");GameTooltip:SetText(b.entry and b.entry.favorite and "Remove favorite" or "Favorite");GameTooltip:Show() end end)
    star:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    if star.SetFrameLevel then star:SetFrameLevel(b:GetFrameLevel()+3) end
    star:EnableMouse(true);if star.RegisterForClicks then star:RegisterForClicks("LeftButtonUp") end
    b.star=star;rows[i]=b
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
local favoriteLabel
favorite,favoriteLabel=check(right,"Star",283,-145);favorite:Hide();favoriteLabel:Hide()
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
local trailButton=menuButton(entryMenu,"Trail",-12,function()
    if original.trail and original.trail~="" then CT.print("Reported passage: "..original.trail) else CT.print("No relay history yet.") end
end)
provenance:SetWidth(400)
local lineage=menuButton(entryMenu,"Lineage",-41,function()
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
local function unsavedJournal()
    if selectedInbox then return false end
    local r=raw()
    local saved=selected and CT.find(selected)
    if saved then
        local e=CT.entry(r)
        return not e or not CT.same(e,saved) or e.notes~=saved.notes or e.favorite~=saved.favorite
    end
    if original.title or original.body then return true end
    return r.title~="" or r.body~="" or r.notes~="" or r.tags~="" or r.heardFrom~=""
        or (blankBaseline and (r.author~=blankBaseline.author or r.location~=blankBaseline.location or r.kind~=blankBaseline.kind or r.truth~=blankBaseline.truth or r.permission~=blankBaseline.permission)) or r.favorite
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
    if horizonButton then
        local b=QuietHorizonRPBridge
        local available=type(b)=="table" and b.version==1 and b.edition==CT.edition and type(b.open)=="function"
        if available then horizonButton:Show() else horizonButton:Hide() end
        horizonButton:SetEnabled(available and not selectedInbox and e~=nil and e.permission==p and CT.questSource(e)~=nil)
    end
    if questHook then
        local b=CT.quillBridge and CT.quillBridge()
        local saved=not selectedInbox and e~=nil
        questHook:SetEnabled(saved); questHook:SetText(CT.isQuestHook(e) and "Hook: marked" or "Quest hook")
        if CT.isQuestHook(e) then questHook:LockHighlight() else questHook:UnlockHighlight() end
        createQuest:SetEnabled(saved and b~=nil and e.permission==p and CT.questSource(e)~=nil)
        relatedQuest:SetEnabled(saved and b~=nil)
    end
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
    entryMenu:Hide();libraryMenu:Hide()
    if CT.CloseQuestWindow then CT.CloseQuestWindow() end
    selected=nil selectedInbox=false original=draft or {} draftKind=k or "Tale"
    fill(draft or {kind=draftKind,author=CT.actorName(),location=CT.zone()})
    blankBaseline=raw()
    formEnabled(true) buttons() refreshList()
    say(draft and "Review the draft and save it to your journal." or "Write a new entry. Save it to your character's journal.")
end
load=function(e,inbox)
    entryMenu:Hide();libraryMenu:Hide()
    if CT.CloseQuestWindow then CT.CloseQuestWindow() end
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
        local visible=(tab=="Inbox" or (tab=="Tales" and e.kind=="Tale") or (tab=="Rumors" and e.kind=="Rumor"))
        local hay=table.concat({e.title,e.body,e.author,e.tags,e.location,e.heardFrom,e.truth}," "):lower()
        local marked=CT.isQuestHook and CT.isQuestHook(e)
        if marked then hay=hay.." quest hook" end
        if visible and (not hookOnly or marked) and (q=="" or hay:find(q,1,true)) then list[#list+1]=e end
    end
    CT.sortJournal(list,tab~="Inbox" and CT.db.settings.favoritesFirst)
    favoritesFirst:SetChecked(CT.db.settings.favoritesFirst)
    if tab=="Inbox" then favoritesFirst:Disable() else favoritesFirst:Enable() end
    local pages=math.max(1,math.ceil(#list/10)) page=math.min(page,pages)
    count:SetText(#list.." entries   |   "..#CT.db.inbox.." offers")
    pageLabel:SetText(page.." / "..pages)
    if hookFilter then
        hookFilter:SetEnabled(tab~="Inbox")
        if hookOnly then hookFilter:LockHighlight() else hookFilter:UnlockHighlight() end
        hookFilter:SetText(hookOnly and "Hooks only" or "Quest hooks")
    end
    for name,b in pairs(tabButtons) do
        b:SetText(name) b:Enable()
        if name==tab then b:LockHighlight() else b:UnlockHighlight() end
    end
    for i,b in ipairs(rows) do
        local e=list[(page-1)*10+i] b.entry=e
        if e then
            b.title:SetText(CT.plain(((CT.isQuestHook and CT.isQuestHook(e)) and "[Hook] " or "")..e.title))
            b.info:SetText(CT.plain(e.kind.." / "..CT.permission(e).." / "..(e.author~="" and e.author or "Unknown")))
            if e.id==selected then b:SetBackdropColor(.33,.22,.12,1) else b:SetBackdropColor(.17,.13,.10,1) end
            b.star:SetNormalTexture("Interface\\AddOns\\CampfireTales\\Media\\"..(e.favorite and "StarOn" or "StarOff"))
            if tab=="Inbox" then b.star:Hide() else b.star:Show() end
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
retell=menuButton(entryMenu,"Retell",-70,function()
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
local namesLabel=label(modal,"Game names (comma separated; optional)",14,-282,"GameFontHighlightSmall",muted)
local names=box(modal,18,-299,414,24,1300)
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
    groupChecks.PARTY:SetEnabled(CT.grouped())
    groupChecks.RAID:SetEnabled(CT.raided())
    groupChecks.GUILD:SetEnabled(CT.guilded())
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
    if CT.CloseBooks then CT.CloseBooks() end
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
    libraryMenu:Hide();entryMenu:Hide()
    if CT.CloseQuestWindow then CT.CloseQuestWindow() end
    if CT.CloseBooks then CT.CloseBooks() end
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
        mhelp:SetText("Enter their actual character name (Forever: Firstname Surname; Retail: Name-Realm if needed). Ask before recording; the journal only captures the selected speaker and channel.")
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
            groupChecks.PARTY:SetEnabled(CT.grouped())
            groupChecks.RAID:SetEnabled(CT.raided())
            groupChecks.GUILD:SetEnabled(CT.guilded())
            if not CT.grouped() then groupChecks.PARTY:SetChecked(false) end
            if not CT.raided() then groupChecks.RAID:SetChecked(false) end
            if not CT.guilded() then groupChecks.GUILD:SetChecked(false) end
        end
        refreshInvite()
    end
end)
function CT.RefreshUI()
    if not CT.db then return end
    receive:SetChecked(CT.db.settings.receive)
    listen:SetText(CT.capture and "Stop / Review" or (CT.db.captureDraft and "Review capture" or "Listen / Capture"))
    refreshList()
    buttons()
    refreshInvite()
    if CT.RefreshLibrary then CT.RefreshLibrary() end
    if CT.RefreshBooks then CT.RefreshBooks() end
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
    local windowAction=msg:match("^window%s+(.+)$")
    if windowAction and CT.workspaceCommand then CT.workspaceCommand(windowAction);return end
    if msg=="horizon" and CT.OpenHorizonLinks then CT.OpenHorizonLinks();return end
    if msg=="status" then CT.print("v"..CT.version.." | "..CT.edition.." | editor mouse: "..(CT.editorMouseStatus or "none")) return end
    local minimapAction=msg:match("^minimap%s+(.+)$")
    if (msg=="minimap" or minimapAction) and CT.minimapCommand then CT.minimapCommand(minimapAction or "show") return end
    local beaconAction=msg:match("^beacon%s+(.+)$")
    if (msg=="beacon" or beaconAction) and CT.beaconCommand then CT.beaconCommand(beaconAction);return end
    if msg=="cancel" then CT.cancelShare() return end
    if (msg=="books" or msg=="book") and CT.OpenBooks then CT.OpenBooks() return end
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
CT.stackWindow(prompt)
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
        if CT.CloseBooks then CT.CloseBooks() end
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
    if not current then if prompt:IsShown() then prompt:Hide() end; return end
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
    if CT.CloseQuestWindow then CT.CloseQuestWindow() end
    if CT.CloseBooks then CT.CloseBooks() end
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
menuButton(libraryMenu,"Backup / Restore",-12,CT.OpenBackup)
f:HookScript("OnHide",function() btext:ClearFocus() end)

-- Target actions work with or without TRP3. No hooks into protected unit menus,
-- no direct edits to TRP3 frames, and no automatic invitations or recording.
do
    local rp=panel(f,220,-126,460,430)
    rp:SetFrameLevel(f:GetFrameLevel()+50) rp:EnableMouse(true) rp:Hide()
    label(rp,"ROLEPLAY INTERACTIONS",16,-14,"GameFontNormalLarge")
    local targetText=label(rp,"Target another player.",16,-44,"GameFontHighlight")
    targetText:SetWidth(426) targetText:SetWordWrap(true)
    local chosenText=label(rp,"",16,-100,"GameFontHighlightSmall",muted)
    chosenText:SetWidth(426) chosenText:SetWordWrap(false)
    local help=label(rp,"",16,-245,"GameFontHighlightSmall",muted)
    help:SetWidth(426) help:SetWordWrap(true)
    local targetTell,targetShare,targetListen,targetAsk,targetProfile
    local useTRP=check(rp,"Use RP profiles when available",16,-293)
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
    button(rp,"Link / unlink selected entry to target",16,-382,428,function()
        local name,e=getTarget(),currentEntry();if not name or not e then help:SetText("Select a saved entry and target a player.");return end
        local ok,msg=CT.toggleCharacterReference(name,e.id);help:SetText(CT.plain(msg or "Unavailable."))
    end)
    local function refreshTarget()
        if not CT.db then return end
        local name,info=CT.targetPlayer()
        local own=CT.rpInfo(CT.name()).status or "Unknown"
        local trp=CT.db.settings.trp3
        local state=trp and (CT.rpAvailable() and "RP profile reader ready" or "RP profile unavailable") or "RP profile integration off"
        local text=name and (CT.actorLabel(name).."  |  "..(info.status or "Status unknown")..(info.provider and " | "..info.provider or "")) or "Target another player to enable actions."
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
    if CT.CloseQuestWindow then CT.CloseQuestWindow() end
        if CT.CloseBooks then CT.CloseBooks() end
        if not CT.db then return end
        if CT.CloseLibrary then CT.CloseLibrary() end
        if not f:IsShown() then CT.toggle() end
        clearFormFocus() search:ClearFocus() mfield:ClearFocus() names:ClearFocus() btext:ClearFocus()
        backup:Hide()
        help:SetText("Actions use your target's game name. Invitations require acceptance; no story or chat is sent without your choice.")
        rp:Show() refreshTarget()
    end
    menuButton(libraryMenu,"Target / RP",-43,CT.OpenTarget)
end

-- Separate opt-in world catalog; multi-level browse avoids a giant
-- dropdown, and the catalog itself is never a saved journal or network.
local function buildLibrary()
    local lib=panel(f,22,-66,870,535)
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
    button(lib,"Collected books",603,-10,156,function() CT.OpenBooks() end)
    button(lib,"Close",765,-10,90,function() CT.CloseLibrary() end)
    function CT.CloseLibrary() find:ClearFocus() lib:Hide() end
    function CT.RefreshLibrary() if lib:IsVisible() then draw() end end
    function CT.OpenLibrary()
    if CT.CloseQuestWindow then CT.CloseQuestWindow() end
        if CT.CloseBooks then CT.CloseBooks() end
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
    button(f,"World Library",330,-22,132,function() libraryMenu:Hide();entryMenu:Hide();CT.OpenLibrary() end)
end
buildLibrary()

-- The World Library has two independent shelves: original RP material and
-- game books discovered by reading. Books never become network offers.
do
    local shelf=panel(f,22,-66,870,535)
    shelf:SetFrameLevel(f:GetFrameLevel()+65) shelf:EnableMouse(true) shelf:Hide()
    label(shelf,"THE WORLD LIBRARY / COLLECTED BOOKS",16,-12,"GameFontNormalLarge")
    local intro=label(shelf,"Open books, scrolls and notes in the game to collect their pages here.",16,-37,"GameFontHighlightSmall",muted)
    intro:SetWidth(835)
    local collection=check(shelf,"Automatically collect pages",16,-63)
    local counter=label(shelf,"",325,-68,"GameFontHighlightSmall",muted)
    local listing=panel(shelf,15,-94,310,426)
    label(listing,"SEARCH COLLECTED BOOKS",10,-9,"GameFontHighlightSmall",muted)
    local find=box(listing,10,-28,290,24,100)
    local filter="All"
    local listPage,bookPage,selected=1,1,nil
    local filters,rows={},{}
    local draw,drawPage
    for i,kind in ipairs({"All","Complete","Incomplete"}) do
        filters[kind]=button(listing,kind,10+(i-1)*98,-58,94,function()
            filter=kind listPage=1 bookPage=1 selected=nil draw()
        end)
    end
    local matches=label(listing,"",12,-89,"GameFontHighlightSmall",muted)
    for i=1,8 do
        local row=CreateFrame("Button",nil,listing,"BackdropTemplate")
        row:SetPoint("TOPLEFT",10,-109-(i-1)*35) row:SetSize(290,33)
        row:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
        row.heading=label(row,"",5,-3,"GameFontHighlightSmall")
        row.heading:SetWidth(280) row.heading:SetWordWrap(false)
        row.sub=label(row,"",5,-17,"GameFontHighlightSmall",muted)
        row.sub:SetWidth(280) row.sub:SetWordWrap(false)
        row:SetScript("OnClick",function(self)
            if self.book then selected=self.book.id bookPage=1 draw() end
        end)
        rows[i]=row
    end
    local listCount=label(listing,"",116,-401,"GameFontHighlightSmall",muted)
    local prev=button(listing,"< Books",10,-392,93,function() listPage=listPage-1 selected=nil bookPage=1 draw() end)
    local nxt=button(listing,"Books >",207,-392,93,function() listPage=listPage+1 selected=nil bookPage=1 draw() end)
    local detail=panel(shelf,335,-94,520,426)
    local heading=label(detail,"Your bookshelf is empty",12,-10,"GameFontNormalLarge")
    heading:SetWidth(496) heading:SetWordWrap(true)
    local meta=label(detail,"",12,-50,"GameFontHighlightSmall",muted)
    meta:SetWidth(496) meta:SetWordWrap(true)
    local words,scroll=scrollBox(detail,10,-91,500,282,CT.MAX_BOOK_PAGE_BYTES*2,true)
    local progress=label(detail,"",12,-380,"GameFontHighlightSmall",muted)
    progress:SetWidth(496)
    local pageInfo=label(detail,"",207,-407,"GameFontHighlightSmall",muted)
    local prevPage=button(detail,"Previous page",12,-395,140,function() bookPage=bookPage-1 drawPage() end)
    local nextPage=button(detail,"Next page",368,-395,140,function() bookPage=bookPage+1 drawPage() end)
    local shownID,shownPage,shownRaw
    drawPage=function()
        local book=CT.bookFind(selected)
        if not book then
            heading:SetText("No book selected")
            meta:SetText("Open a readable object or item in Azeroth to begin collecting.")
            words:SetText("") progress:SetText("Books are personal reference material, separate from your tales.")
            pageInfo:SetText("") prevPage:Disable() nextPage:Disable()
            shownID,shownPage,shownRaw=nil,nil,nil
            return
        end
        local pages,total,complete=CT.bookProgress(book)
        local max=total or 1
        for n in pairs(book.pages) do if n>max then max=n end end
        bookPage=math.max(1,math.min(bookPage,max))
        heading:SetText(CT.plain(book.title))
        meta:SetText(CT.plain("First found: "..(book.location~="" and book.location or "Unknown location")..(book.creator~="" and ("  |  From: "..book.creator) or "").."\n"..(complete and "Complete book" or "Incomplete book").."  |  "..pages.." page(s) collected"))
        local raw=book.pages[bookPage]
        if shownID~=selected or shownPage~=bookPage or shownRaw~=raw then
            words:SetText(raw and CT.plain(CT.bookDisplay(raw)) or "This page has not been read. Reopen the original book and turn to this page.")
            words:SetCursorPosition(0) scroll:SetVerticalScroll(0)
            shownID,shownPage,shownRaw=selected,bookPage,raw
        end
        progress:SetText(complete and "All pages collected. Read here whenever you like." or "Return to the original and read the remaining pages to complete this book.")
        pageInfo:SetText(bookPage.." / "..(total and tostring(total) or "?"))
        prevPage:SetEnabled(bookPage>1) nextPage:SetEnabled(bookPage<max)
    end
    draw=function()
        if not CT.db then return end
        collection:SetChecked(CT.db.settings.collectBooks)
        local complete=0
        for _,b in ipairs(CT.db.books) do local _,_,done=CT.bookProgress(b) if done then complete=complete+1 end end
        counter:SetText(#CT.db.books.." discovered  |  "..complete.." complete")
        local list=CT.bookList(find:GetText(),filter)
        local pages=math.max(1,math.ceil(#list/#rows))
        listPage=math.max(1,math.min(listPage,pages))
        local visible=false
        for i,row in ipairs(rows) do
            local b=list[(listPage-1)*#rows+i]
            row.book=b
            if b then
                if selected==b.id then visible=true end
                local count,total,done=CT.bookProgress(b)
                row.heading:SetText(CT.plain(CT.clean(b.title,72)))
                row.sub:SetText(CT.plain((done and "Complete" or (count.."/"..(total or "?").." pages")).."  |  "..b.location))
                row:Show()
            else row:Hide() end
        end
        if not visible then
            local first=list[(listPage-1)*#rows+1]
            selected=first and first.id or nil bookPage=1
        end
        for _,row in ipairs(rows) do
            if row.book and row.book.id==selected then row:SetBackdropColor(.33,.22,.12,1) row:LockHighlight()
            else row:SetBackdropColor(.17,.13,.10,1) row:UnlockHighlight() end
        end
        for kind,b in pairs(filters) do if kind==filter then b:LockHighlight() else b:UnlockHighlight() end end
        matches:SetText(#list.." matching books")
        listCount:SetText(listPage.." / "..pages) prev:SetEnabled(listPage>1) nxt:SetEnabled(listPage<pages)
        drawPage()
    end
    collection:SetScript("OnClick",function(self)
        CT.setCollectBooks(self:GetChecked()) draw()
    end)
    find:SetScript("OnTextChanged",function() listPage=1 selected=nil bookPage=1 draw() end)
    button(shelf,"Tales & rumors",603,-10,156,function() CT.OpenLibrary() end)
    button(shelf,"Close",765,-10,90,function() CT.CloseBooks() end)
    function CT.CloseBooks() find:ClearFocus() shelf:Hide() end
    function CT.RefreshBooks() if shelf:IsVisible() then draw() end end
    function CT.OpenBooks()
    if CT.CloseQuestWindow then CT.CloseQuestWindow() end
        if not CT.db then return end
        if not f:IsShown() then CT.toggle() end
        if modal:IsVisible() then
            say("Close the Tell, Pass along or Listen window before reading collected books.")
            return
        end
        clearFormFocus() search:ClearFocus() btext:ClearFocus() backup:Hide()
        CT.CloseLibrary() CT.CloseTargetPanel()
        shelf:Show() draw()
    end
    f:HookScript("OnHide",CT.CloseBooks)
    menuButton(libraryMenu,"Collected Books",-74,CT.OpenBooks)
end


-- Optional companion features. All actions are explicit and use saved entries.
hookFilter=button(left,"Quest hooks",167,-72,106,function()
    hookOnly=not hookOnly; page=1; refreshList()
end) hookFilter:SetHeight(18)
questHook=menuButton(entryMenu,"Quest hook",-99,function()
    local marked,err=CT.toggleQuestHook(selected)
    if marked==nil then say(err); return end
    buttons(); refreshList(); say(marked and "Marked as a local quest hook." or "Quest hook mark removed.")
end) questHook:SetHeight(18)
createQuest=menuButton(entryMenu,"Create quest",-128,function()
    local b=CT.quillBridge()
    local e=selected and CT.find(selected)
    if selectedInbox or not b or not CT.questSource(e) then say("Save a permitted entry and enable the matching Wayward Quill edition."); return end
    if unsavedJournal() then say("Save your journal changes before creating a quest."); return end
    local ok,err=CT.publicCall(b.openSource,CT.questKey(e))
    if ok then f:Hide() else say(err or "Open Quill and close any unsaved draft or dialog first.") end
end) createQuest:SetHeight(18)
local questWindow=panel(f,135,-100,630,438)
questWindow:SetFrameLevel(f:GetFrameLevel()+25); questWindow:EnableMouse(true); questWindow:Hide()
function CT.CloseQuestWindow() questWindow:Hide() end
local questHeading=label(questWindow,"",15,-13,"GameFontNormalLarge")
local questNotice=label(questWindow,"",15,-43,"GameFontHighlightSmall",muted)
questNotice:SetWidth(600); questNotice:SetWordWrap(true)
local questRows,questData={},{}
local questMode,questOffset,questSelected
local questPreview,questScroll=scrollBox(questWindow,15,-250,600,124,14000,true,false)
local questAction,questPrev,questNext
local questPage=label(questWindow,"",226,-399,"GameFontHighlightSmall",muted)
local function drawQuestWindow()
    questOffset=math.max(0,math.min(questOffset,math.floor(math.max(0,#questData-1)/5)*5))
    for i,b in ipairs(questRows) do
        local r=questData[questOffset+i]; b.entry=r
        if r then
            b:SetText(CT.plain(CT.clean((questMode=="related" and ("["..r.status.."] ") or "")..r.title,92)))
            if questSelected==r then b:LockHighlight() else b:UnlockHighlight() end
            b:Show()
        else b:Hide() end
    end
    questPage:SetText(#questData==0 and "None" or ((questOffset+1).." - "..math.min(#questData,questOffset+5).." / "..#questData))
    questPrev:SetEnabled(questOffset>0); questNext:SetEnabled(questOffset+5<#questData)
    questAction:SetEnabled(questSelected~=nil and (questMode~="related" or questSelected.status~="Removed"))
end
for i=1,5 do
    questRows[i]=button(questWindow,"",15,-86-(i-1)*31,600,function(self)
        questSelected=self.entry
        if not questSelected then return end
        local r=questSelected
        local text=questMode=="related" and (r.title.."\n"..r.status.." | Adapted "..(date and date("%Y-%m-%d",r.created) or tostring(r.created)).."\n"..(r.status=="Removed" and "Historical adaptation. Design was removed." or "Open this saved quest in Quill."))
            or (r.title.."\n"..(r.origin or "").." | "..(r.outcome or "").."\n\n"..r.body..((r.credit or "")~="" and ("\n\n["..r.credit.."]") or ""))
        questPreview:SetText(text); questScroll:SetVerticalScroll(0)
        drawQuestWindow()
    end)
end
function CT.OpenQuestRecapDraft(id)
    local draft,err=CT.questRecapDraft(id)
    if not draft then return nil,err end
    if not CT.db then return nil,"Campfire Tales is not ready." end
    if initialized and unsavedJournal() then return nil,"Save or clear your CFT journal draft first." end
    if modal:IsShown() or backup:IsShown() then return nil,"Close the CFT narration or backup dialog first." end
    if not f:IsShown() then CT.toggle() end
    if draft.author=="" then draft.author=CT.actorName() end
    questWindow:Hide(); CT.CloseLibrary(); CT.CloseBooks(); CT.CloseTargetPanel()
    tab="Tales"; hookOnly=false; page=1; search:SetText("")
    reset("Tale",draft)
    say("Review the public recap. It starts Private; choose a permission and Save when ready.")
    return true
end
questAction=button(questWindow,"Open quest",15,-392,174,function()
    if not questSelected then return end
    local ok,err
    if questMode=="related" then
        if unsavedJournal() then questNotice:SetText("Save your journal changes first."); return end
        local b=CT.quillBridge()
        if b then ok,err=CT.publicCall(b.openQuest,questSelected.id) end
        if ok then questWindow:Hide(); f:Hide() end
    else ok,err=CT.OpenQuestRecapDraft(questSelected.id) end
    if not ok then questNotice:SetText(CT.plain(err or "Matching companion addon is unavailable.")) end
end)
questPrev=button(questWindow,"<",331,-392,65,function() questOffset=questOffset-5; drawQuestWindow() end)
questNext=button(questWindow,">",404,-392,65,function() questOffset=questOffset+5; drawQuestWindow() end)
button(questWindow,"Close",480,-392,135,function() questWindow:Hide() end)
questWindow:HookScript("OnHide",function() questPreview:ClearFocus(); questPreview:SetText(""); questData={}; questSelected=nil end)
local function openQuestWindow(mode)
    if modal:IsShown() or backup:IsShown() then say("Close the narration or backup dialog first."); return end
    CT.CloseLibrary(); CT.CloseBooks(); CT.CloseTargetPanel(); clearFormFocus(); search:ClearFocus()
    local b=CT.quillBridge()
    if not b then say("Enable the matching Wayward Quill version to use this feature."); return end
    local e=selected and CT.find(selected)
    local data=mode=="related" and e and CT.publicCall(b.related,CT.questKey(e)) or (mode=="recaps" and CT.publicCall(b.recaps))
    if type(data)~="table" then data={} end
    questMode=mode; questData=data; questSelected=nil; questOffset=0
    questHeading:SetText(mode=="related" and "Related quests and adaptation history" or "Public quest recaps from Wayward Quill")
    questNotice:SetText(mode=="related" and (#data==0 and "No linked adaptations yet. Create a quest from this entry." or "Select a quest to see its current status or adaptation history.") or (#data==0 and "No saved public quest recaps yet. Reach an ending in Quill and write a recap." or "Select a recap to review. Open a new PRIVATE draft, then choose how to share it."))
    questAction:SetText(mode=="related" and "Open quest" or "Open tale draft")
    questPreview:SetText("")
    questWindow:Show(); drawQuestWindow()
end
relatedQuest=menuButton(entryMenu,"Related quests",-157,function() openQuestWindow("related") end) relatedQuest:SetHeight(18)
menuButton(libraryMenu,"From Quill",-105,function() openQuestWindow("recaps") end)
f:HookScript("OnShow",function() if CT.db then buttons() end end)
f:HookScript("OnHide",function() questWindow:Hide() end)


-- Quiet Horizon is optional. A source link is always checked through the
-- permissions-aware quest-source projection, not through private journal data.
function CT.OpenHorizonEntry(e)
    if not CT.db or not CT.questSource(e) then return false,"Tale is no longer eligible." end
    if initialized and unsavedJournal() then return false,"Save or clear your journal draft first." end
    if modal:IsShown() or backup:IsShown() or questWindow:IsShown() then return false,"Close the narration, backup or quest dialog first." end
    if not f:IsShown() then CT.toggle() end
    questWindow:Hide();CT.CloseLibrary();CT.CloseBooks();CT.CloseTargetPanel()
    tab=e.kind=="Rumor" and "Rumors" or "Tales";hookOnly=false;page=1;search:SetText("")
    load(e,false)
    return true
end
function CT.OpenHorizonLinks()
    if not CT.db then return end
    if not f:IsShown() then CT.toggle() end
    if libraryMenu:IsShown() or entryMenu:IsShown() or unsavedJournal() or modal:IsShown() or backup:IsShown() or questWindow:IsShown() then say("Save the draft and close dialogs first.");return end
    local b=QuietHorizonRPBridge
    local e=not selectedInbox and selected and CT.find(selected)
    local source=e and CT.questSource(e)
    if not source then say("Select a saved Public, Retelling or Anonymous tale/rumor.");return end
    if type(b)~="table" or b.version~=1 or b.edition~=CT.edition or type(b.open)~="function" then say("Enable Quiet Horizon 0.4.0 or later.");return end
    local ok,err=CT.publicCall(b.open,"Campfire",source.key)
    if ok then f:Hide() else say(err or "Quiet Horizon could not open this link.") end
end
-- Free space between the private notes label and the existing related-quests control.
horizonButton=menuButton(entryMenu,"Horizon",-186,CT.OpenHorizonLinks)
horizonButton:SetHeight(18);horizonButton:Hide()

-- Shared compact launcher and proportional workspace scaling.
if CT.attachWorkspaceTools then
    CT.attachWorkspaceTools(f,"Campfire Tales",758,-20,function() return CT.db and CT.db.settings end,function()
        if libraryMenu:IsShown() or entryMenu:IsShown() or unsavedJournal() or modal:IsShown() or backup:IsShown() or questWindow:IsShown() then return false end
        -- Other large child panels (book/library/target) must be closed first.
        if f.GetChildren then for _,child in ipairs({f:GetChildren()}) do
            if child~=left and child~=right and child.IsShown and child:IsShown() and child.GetWidth and child:GetWidth()>350 and child.GetHeight and child:GetHeight()>100 then return false end
        end end
        return true
    end,CT.print)
end

CT.TutorialTargets={{new,"Create a separate tale or rumor. Save it before changing shelves.",2},{listen,"Capture a willing storyteller on a chosen channel; ask first.",6},{save,"Keep a local entry and its selected sharing permission.",2},{tell,"Prepare a permitted tale for deliberate chat narration.",5},{share,"Offer an eligible saved entry to another player with consent.",7}}

-- Connected Compass routes to existing local review workflows, never accepts an offer.
function CT.connectedPromptCount()
 local n=0;if validPrompt(current) and current.type~='entry' then n=n+1 end
 for _,p in ipairs(pending) do if validPrompt(p) and p.type~='entry' then n=n+1 end end;return n
end
function CT.OpenConnectedPrompts() CT.RefreshPrompts();if validPrompt(current) then prompt:Show();if prompt.Raise then prompt:Raise() end;return true end;return false,'No pending prompt.' end
local function connectedCanOpen()
 if not CT.db or (initialized and unsavedJournal()) or modal:IsShown() or backup:IsShown() or questWindow and questWindow:IsShown() then return false,'Save your journal draft and close dialogs first.' end
 return true
end
function CT.OpenConnectedInbox()
 local ok,msg=connectedCanOpen();if not ok then return false,msg end
 if not f:IsShown() then CT.toggle() end
 tab='Inbox';page=1;search:SetText('');local e=CT.db.inbox[1];if e then load(e,true) else refreshList() end;return true
end
function CT.OpenConnectedCapture()
 local ok,msg=connectedCanOpen();if not ok then return false,msg end
 if not CT.db.captureDraft then return false,'No captured draft.' end
 if not f:IsShown() then CT.toggle() end;reviewCapture();return true
end
function CT.OpenConnectedEntry(id)
 local e=CT.db and CT.find(id);if not e or e.private or not (e.permission=='Public' or e.permission=='Retelling' or e.permission=='Anonymous') or not CT.canRetell(e) then return false,'Entry unavailable.' end
 return CT.OpenHorizonEntry(e)
end
