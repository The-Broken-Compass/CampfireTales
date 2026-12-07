local _, CT = ...
-- Local book collection: only the currently displayed, game-provided item
-- text is captured. Never request/advance a page, send text, or modify the
-- native reading frame. Books are separate from shareable journal entries.
CT.MAX_BOOKS=5000
CT.MAX_BOOK_PAGES=512
CT.MAX_BOOK_PAGE_BYTES=65536
local reading
local warned=false
local function api(fn)
    if type(fn)~="function" then return nil,false end
    local ok,value=pcall(fn)
    if not ok or not CT.safe(value) then return nil,false end
    return value,true
end
local function textValue(fn,max)
    local value=api(fn)
    if type(value)~="string" or #value>max then return nil end
    return value
end
local function validPage(n)
    return type(n)=="number" and n>=1 and n<=CT.MAX_BOOK_PAGES and n==math.floor(n)
end
function CT.bookProgress(book)
    local pages=0
    if not book or type(book.pages)~="table" then return 0,nil,false end
    for n,page in pairs(book.pages) do
        if validPage(n) and type(page)=="string" then pages=pages+1 end
    end
    local total=validPage(book.lastPage) and book.lastPage or nil
    local complete=total~=nil and pages==total
    if complete then
        for n=1,total do if type(book.pages[n])~="string" then complete=false break end end
    end
    return pages,total,complete
end
function CT.bookFind(id)
    if not CT.db then return nil end
    for _,b in ipairs(CT.db.books) do if b.id==id then return b end end
end
-- Stored text is unmodified. Translate native HTML into a readable plain-text
-- preview; do not load embedded images/links, execute markup or modify source.
function CT.bookDisplay(raw)
    if type(raw)~="string" then return "" end
    local s=raw:gsub("\r\n","\n"):gsub("\r","\n")
    if s:lower():find("<html",1,true) or s:lower():find("<body",1,true)
        or s:lower():match("<p[%s>]") or s:lower():match("<br[%s/>]") then
        s=s:gsub("<!%-%-.-%-%->",""):gsub("<[^>]+>",function(tag)
            local t=tag:lower()
            if t:match("^<br[%s/>]") then return "\n" end
            if t:match("^</p%s*>") or t:match("^</h[1-6]%s*>") then return "\n\n" end
            if t:match("^<img[%s/>]") then return "\n[Illustration]\n" end
            return ""
        end)
        local entities={amp="&",lt="<",gt=">",quot='"',apos="'",nbsp=" "}
        s=s:gsub("&([%a]+);",function(e) return entities[e] or "&"..e..";" end)
        s=s:gsub("&#(%d+);",function(n)
            n=tonumber(n)
            return n and n>=32 and n<=126 and string.char(n) or "&#"..tostring(n)..";"
        end)
    end
    -- Strip game color escapes; remove texture/atlas markup from preview only.
    s=s:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("|T.-|t","[Illustration]"):gsub("|A.-|a","[Illustration]")
    return CT.trim(s)
end
function CT.bookList(query,filter)
    local result={}
    local q=CT.trim(query):lower()
    if not CT.db then return result end
    for _,b in ipairs(CT.db.books) do
        local _,_,complete=CT.bookProgress(b)
        if (filter~="Complete" and filter~="Incomplete") or (filter=="Complete" and complete) or (filter=="Incomplete" and not complete) then
            local found=q=="" or (b.title.." "..b.creator.." "..b.location):lower():find(q,1,true)
            if not found then
                for _,page in pairs(b.pages) do
                    if CT.bookDisplay(page):lower():find(q,1,true) then found=true break end
                end
            end
            if found then result[#result+1]=b end
        end
    end
    table.sort(result,function(a,b)
        if a.title:lower()==b.title:lower() then return a.id<b.id end
        return a.title:lower()<b.title:lower()
    end)
    return result
end
-- Title and first page distinguish books which happen to share a name.
-- Require consistency for every page observed this reading session. If the
-- same opening text has different later pages, preserve both variants rather
-- than overwriting a previously collected page.
local function matchBook(r)
    local chosen,best
    for _,b in ipairs(CT.db.books) do
        if b.title==r.title and b.creator==r.creator and b.pages[1]==r.pages[1] then
            local score,conflict=0,false
            if b.lastPage and r.lastPage and b.lastPage~=r.lastPage then conflict=true end
            if r.lastPage then
                for n in pairs(b.pages) do if n>r.lastPage then conflict=true break end end
            end
            for n,text in pairs(r.pages) do
                if b.pages[n]~=nil and b.pages[n]~=text then conflict=true break end
                if b.pages[n]==text then score=score+1 end
                if b.lastPage and n>b.lastPage then conflict=true break end
            end
            if not conflict and (not best or score>best or (score==best and b==r.book)) then chosen,best=b,score end
        end
    end
    return chosen
end
local function updateCollection()
    if not CT.db or not CT.db.settings.collectBooks then reading=nil return end
    local title=textValue(ItemTextGetItem,1024)
    local raw=textValue(ItemTextGetText,CT.MAX_BOOK_PAGE_BYTES)
    local page=api(ItemTextGetPage)
    local nextPage,nextOK=api(ItemTextHasNextPage)
    local creator=textValue(ItemTextGetCreator,512) or ""
    if not title or CT.trim(title)=="" or not raw or not validPage(page) then return end
    title=CT.trim(title)
    if page==1 then
        if not reading or reading.title~=title or reading.creator~=creator or reading.pages[1]~=raw then
            reading={title=title,creator=creator,pages={},location=CT.clean(CT.zone(),200)}
        end
    end
    local r=reading
    -- No guessing after a reload in the middle of an open book. Starting
    -- from page one establishes identity without merging unrelated books.
    if not r or r.title~=title or r.creator~=creator then return end
    if r.pages[page] and r.pages[page]~=raw then
        reading=nil
        return
    end
    r.pages[page]=raw
    if nextOK and (nextPage==false or nextPage==nil or nextPage==0) then r.lastPage=page end
    if not r.pages[1] then return end
    local b=matchBook(r)
    local fresh=not b
    if fresh then
        if #CT.db.books>=CT.MAX_BOOKS then
            if not warned then warned=true CT.print("Book collection is full. Existing books have been preserved.") end
            return
        end
        CT.db.bookSerial=CT.db.bookSerial+1
        b={id="book:"..CT.db.bookSerial,title=title,creator=creator,pages={},location=r.location,discovered=CT.now()}
        CT.db.books[#CT.db.books+1]=b
    end
    local _,_,wasComplete=CT.bookProgress(b)
    local dirty=fresh
    for n,text in pairs(r.pages) do
        if b.pages[n]==nil then b.pages[n]=text dirty=true end
    end
    if r.lastPage and b.lastPage~=r.lastPage then b.lastPage=r.lastPage dirty=true end
    r.book=b
    if not dirty then return end
    local _,_,complete=CT.bookProgress(b)
    if fresh then
        CT.print((complete and "Collected book: " or "Discovered book: ")..title..". Open /cft books to read it.")
    elseif complete and not wasComplete then
        CT.print("Completed book: "..title..".")
    end
    if CT.RefreshBooks then CT.RefreshBooks() end
end
function CT.setCollectBooks(enabled)
    if not CT.db then return end
    CT.db.settings.collectBooks=enabled and true or false
    reading=nil
end
local frame=CreateFrame("Frame")
for _,ev in ipairs({"ITEM_TEXT_BEGIN","ITEM_TEXT_READY","ITEM_TEXT_CLOSED"}) do
    -- Feature detection: a client without these events keeps the rest of
    -- Campfire Tales functional.
    pcall(frame.RegisterEvent,frame,ev)
end
frame:SetScript("OnEvent",function(_,event)
    if event=="ITEM_TEXT_READY" then updateCollection()
    else reading=nil end
end)
