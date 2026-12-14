-- Only permission-eligible rumors. Source IDs remain local to the editor.
local _,CT=...
local B=BrokenCompassCampfireBridge
if not B then return end
local function project(e)
 if not e or e.kind~='Rumor' or e.private or not CT.permissions[e.permission] or not CT.canRetell(e) then return end
 return {title=e.title,body=e.body,credit=e.permission=='Anonymous' and 'Anonymous' or e.author,truth=e.truth,permission=e.permission}
end
function B.cardRumors()
 local out={}
 for _,e in ipairs(CT.db and CT.db.entries or {}) do
  local v=project(e);if v then out[#out+1]={id=e.id,title=v.title} end
 end
 return out
end
function B.cardRumor(id)
 return CT.db and project(CT.find(id))
end

-- Exchange only uses explicitly selected, retellable records. Preserve lineage and credit.
local function exchangeEligible(e)
 return e and not e.private and (e.permission=='Public' or e.permission=='Retelling' or e.permission=='Anonymous') and CT.canRetell(e)
end
function B.exchangeEntries()
 local out={};for _,e in ipairs(CT.db and CT.db.entries or {}) do
  if exchangeEligible(e) then out[#out+1]={id=e.id,title=e.title,kind=e.kind} end
 end;return out
end
function B.exchangeEntry(id)
 local e=CT.db and CT.find(id);if not exchangeEligible(e) then return nil,'Entry is not eligible for exchange.' end
 local copy=CT.publicProjection(e,true);copy.notes='';copy.favorite=false
 -- Do not expose local reception metadata or private journal annotations.
 copy.receivedFrom='';copy.trail='';copy.heardFrom='';copy.location='';copy.tags=''
 local pages,err=CT.exportBackup({copy});return pages and pages[1],err
end
function B.exchangeInspectEntry(code)
 if type(code)~='string' or code:sub(1,11)~='CFTBACKUP2:' then return nil,'Expected a current Campfire entry.' end
 local list,err,page,total=CT.decodeBackupPage(code)
 if not list or #list~=1 or page~=1 or total~=1 or not exchangeEligible(list[1]) then return nil,err or 'Restricted or invalid Campfire entry.' end
 local e=list[1]
 if e.notes~='' or e.receivedFrom~='' or e.trail~='' or e.heardFrom~='' or e.location~='' or e.tags~='' then return nil,'Unexpected local journal metadata.' end
 return e
end
function B.exchangeCapacity(n) return CT.db and #CT.db.entries+n<=CT.MAX_ENTRIES end
function B.exchangeAddEntry(code)
 local e,err=B.exchangeInspectEntry(code);if not e then return nil,err end
 if not B.exchangeCapacity(1) then return nil,'Campfire journal is full.' end
 e.parentId=e.id;e.received=true;e.inherited=true;e.favorite=false;e.notes='';e.id=''
 local r,msg=CT.save(e);return r and r.id,msg
end
function B.exchangeUndoEntry(id)
 local _,i=CT.find(id);if i then table.remove(CT.db.entries,i) end
end
