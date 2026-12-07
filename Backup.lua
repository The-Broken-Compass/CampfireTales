local _, CT = ...
-- Local-only, versioned text backup. Never executes Lua and never sends data
-- over addon messages. Each page is a complete independently importable set.
CT.BACKUP_LIMIT=32000
local legacyFields={"id","title","body","kind","truth","author","location","tags","heardFrom","created","updated","receivedFrom","learned","trail","notes","private","favorite"}
local fields={"id","title","body","kind","truth","author","location","tags","heardFrom","created","updated","receivedFrom","learned","trail","notes","private","favorite","permission","rootId","parentId","received","inherited"}
local limits={id=120,title=100,body=CT.MAX_BODY,kind=5,truth=12,author=100,location=100,tags=150,heardFrom=100,created=16,updated=16,receivedFrom=100,learned=16,trail=400,notes=1500,private=1,favorite=1,permission=12,rootId=120,parentId=120,received=1,inherited=1}
local function value(e,k)
    if k=="private" or k=="favorite" or k=="received" or k=="inherited" then return e[k] and "1" or "0" end
    return tostring(e[k] or "")
end
local function checksum(s)
    local a,b=1,0
    for i=1,#s do a=(a+s:byte(i))%65521 b=(b+a)%65521 end
    return string.format("%04x%04x",b,a)
end
local function encode(e)
    local parts={}
    for _,k in ipairs(fields) do
        local v=value(e,k)
        parts[#parts+1]=#v..":"..v
    end
    local data=table.concat(parts)
    local hex=(data:gsub(".",function(c) return string.format("%02x",c:byte()) end))
    local lines={"E:"..checksum(data)..":"..#hex}
    for i=1,#hex,120 do lines[#lines+1]=hex:sub(i,i+119) end
    lines[#lines+1]="."
    return table.concat(lines,"\n").."\n"
end
local function decode(hex,check,version)
    if #hex%2~=0 or #hex>CT.BACKUP_LIMIT or hex:find("[^0-9a-f]") then return nil end
    local data=hex:gsub("..",function(pair) return string.char(tonumber(pair,16)) end)
    if checksum(data)~=check then return nil end
    local raw,pos={},1
    local recordFields=version=="1" and legacyFields or fields
    for _,k in ipairs(recordFields) do
        local a,b,n=data:find("(%d+):",pos)
        if not a or a~=pos or #n>5 then return nil end
        n=tonumber(n)
        if n>limits[k] or n>#data-b then return nil end
        raw[k]=data:sub(b+1,b+n)
        pos=b+n+1
    end
    if pos~=#data+1 or raw.id=="" or raw.title=="" or raw.body=="" or not CT.kinds[raw.kind] or not CT.truths[raw.truth] then return nil end
    for _,k in ipairs({"created","updated","learned"}) do
        if not raw[k]:match("^%d+$") then return nil end
        raw[k]=tonumber(raw[k])
    end
    for _,k in ipairs(version=="1" and {"private","favorite"} or {"private","favorite","received","inherited"}) do
        if raw[k]~="0" and raw[k]~="1" then return nil end
        raw[k]=raw[k]=="1"
    end
    local e=CT.entry(raw)
    if not e then return nil end
    e.updated=raw.updated
    -- Reject malformed control characters, silently truncated fields, etc.
    for _,k in ipairs(recordFields) do if value(e,k)~=value(raw,k) then return nil end end
    if version=="2" then
        if not CT.permissions[e.permission] or not CT.canBackup(e) or e.notes~="" then return nil end
        local projection=CT.publicProjection(e,true)
        for _,k in ipairs(fields) do if value(e,k)~=value(projection,k) then return nil end end
    end
    return e
end
function CT.exportBackup(entries)
    if not entries or #entries==0 then return nil,"No saved entries to export." end
    local blocks,pageSize,pageCount,pages={},0,0,{}
    local included,excluded=0,0
    for _,e in ipairs(entries) do
        if CT.canBackup(e) then
            local record=encode(CT.publicProjection(e,true))
            if #record>CT.BACKUP_LIMIT-80 then return nil,"Entry exceeds the backup page limit: "..e.title end
            if pageCount>0 and pageSize+#record>CT.BACKUP_LIMIT-80 then
                pages[#pages+1]={text=table.concat(blocks),count=pageCount}
                blocks,pageSize,pageCount={},0,0
            end
            blocks[#blocks+1]=record
            pageSize=pageSize+#record
            pageCount=pageCount+1 included=included+1
        else excluded=excluded+1 end
    end
    if pageCount>0 then pages[#pages+1]={text=table.concat(blocks),count=pageCount} end
    if #pages==0 then return nil,"No exportable entries. Private and Confidential entries are excluded." end
    local result={}
    for i,p in ipairs(pages) do result[i]="CFTBACKUP2:"..i.."/"..#pages.."\n"..p.text.."END:"..p.count end
    return result,nil,included,excluded
end
-- Validate and decode the entire page before making any changes.
function CT.decodeBackupPage(text)
    if not CT.safe(text) or type(text)~="string" then return nil,"Invalid backup." end
    -- Accept CRLF from a text editor and a trailing newline.
    text=CT.trim(text:gsub("\r\n","\n"))
    if #text>CT.BACKUP_LIMIT then return nil,"Paste one backup page at a time (32,000 bytes maximum)." end
    local lines={}
    for line in (text.."\n"):gmatch("(.-)\n") do lines[#lines+1]=line end
    if not lines[1] then return nil,"No backup page." end
    local version,page,total=lines[1]:match("^CFTBACKUP([12]):(%d+)/(%d+)$")
    if not page or #page>3 or #total>3 or tonumber(page)<1 or tonumber(total)<tonumber(page) or tonumber(total)>CT.MAX_ENTRIES then return nil,"Unrecognized backup header. Paste a complete CFTBACKUP page." end
    local entries,idx={},2
    while idx<=#lines do
        local count=lines[idx]:match("^END:(%d+)$")
        if count then
            if idx~=#lines or #count>3 or tonumber(count)~=#entries or #entries==0 then return nil,"Backup page is incomplete or has extra text." end
            return entries,nil,tonumber(page),tonumber(total)
        end
        local check,len=lines[idx]:match("^E:([0-9a-f]+):(%d+)$")
        if not check or #check~=8 or #len>5 or tonumber(len)>CT.BACKUP_LIMIT or tonumber(len)<2 then return nil,"Invalid backup record." end
        len=tonumber(len)
        local chunks,size={},0
        idx=idx+1
        while idx<=#lines and lines[idx]~="." do
            local line=lines[idx]
            if line=="" or #line>120 or line:find("[^0-9a-f]") then return nil,"Backup text is damaged or incomplete." end
            size=size+#line
            if size>len then return nil,"Backup record length mismatch." end
            chunks[#chunks+1]=line
            idx=idx+1
        end
        if lines[idx]~="." or size~=len then return nil,"Incomplete backup record." end
        local e=decode(table.concat(chunks),check,version)
        if not e then return nil,"Backup checksum or entry validation failed." end
        entries[#entries+1]=e
        if #entries>CT.MAX_ENTRIES then return nil,"Too many backup entries." end
        idx=idx+1
    end
    return nil,"Missing end marker. Copy the whole backup page."
end
local function sameBackup(a,b)
    if b.permission=="Anonymous" and b.author=="Anonymous" then a=CT.publicProjection(a,true) end
    for _,k in ipairs(fields) do
        if k~="id" and k~="updated" and k~="learned" and (k~="notes" or b.notes~="") and value(a,k)~=value(b,k) then return false end
    end
    return true
end
function CT.importBackup(text)
    local incoming,err,page,total=CT.decodeBackupPage(text)
    if not incoming then return nil,err end
    local planned,used={},{}
    local skipped,conflicts=0,0
    for _,e in ipairs(CT.db.entries) do used[e.id]=true end
    for _,e in ipairs(CT.db.inbox) do used[e.id]=true end
    for _,e in ipairs(incoming) do
        local duplicate=false
        for _,list in ipairs({CT.db.entries,planned}) do
            for _,old in ipairs(list) do if sameBackup(old,e) then duplicate=true break end end
            if duplicate then break end
        end
        if duplicate then skipped=skipped+1 else
            if used[e.id] then
                e.id=nil
                conflicts=conflicts+1
            else used[e.id]=true end
            planned[#planned+1]=e
        end
    end
    if #CT.db.entries+#planned>CT.MAX_ENTRIES then return nil,"Not enough journal space. Nothing from this page was imported." end
    for _,e in ipairs(planned) do
        if not e.id then
            repeat e.id=CT.newID(e.permission=="Anonymous") until not used[e.id]
            used[e.id]=true
        end
        table.insert(CT.db.entries,e)
    end
    CT.refresh()
    return {added=#planned,skipped=skipped,conflicts=conflicts,page=page,total=total}
end
