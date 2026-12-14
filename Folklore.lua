local _,CT=...
local F={};CT.Folklore=F
local function eligible(e)
 if not e or not CT.canRetell(e) then return false end
 -- Re-evaluate local lineage at export time, including later revisions.
 for _,r in ipairs(CT.db.entries) do if r.rootId==e.rootId and not CT.canRetell(r) then return false end end
 return true
end
F.eligible=eligible
local bridge=BrokenCompassCampfireBridge
if bridge then bridge.chronicleSources=function()local a={};for _,r in ipairs(CT.db and CT.db.entries or {})do if eligible(r) then a[#a+1]={id=r.id,title=r.title}end end;return a end end
function F.list() if not CT.db then return {} end;CT.db.anthologies=CT.db.anthologies or {};return CT.db.anthologies end
function F.save(title,ids)
 title=CT.trim(CT.clean(title,100));if title:find('[%c|]') or title=='' or type(ids)~='table' or #ids==0 or #ids>20 or #F.list()>=40 then return nil,'Name a collection of 1-20 entries (40 collections maximum).' end
 local seen,copy={},{};for _,id in ipairs(ids)do if seen[id] or not CT.find(id) then return nil,'Missing or duplicate chapter.' end;seen[id]=true;copy[#copy+1]=id end
 local r={title=title,ids=copy};F.list()[#F.list()+1]=r;return r
end
function F.chapters(r)
 local a={};for _,id in ipairs(r.ids)do a[#a+1]=CT.find(id) or {title='[Missing or revised entry]'} end;return a
end
-- One bounded data-only collection, preserving chapter order. No local metadata.
function F.export(r)
 if not r then return nil,'Choose an anthology.' end
 local parts={'BCA1\n',#r.title..':'..r.title..'\n'};local b=BrokenCompassCampfireBridge
 for _,id in ipairs(r.ids)do if not eligible(CT.find(id)) then return nil,'A chapter is missing or restricted; nothing exported.' end;local code,err=b.exchangeEntry(id);if not code then return nil,err end;parts[#parts+1]=#code..':'..code..'\n' end
 local s=table.concat(parts)..'END';if #s>180000 then return nil,'Collection exceeds 180,000 bytes.' end;return s
end
function F.inspect(code)
 if not CT.safe(code) or type(code)~='string' or #code>180000 or code:sub(1,5)~='BCA1\n' then return nil,'Invalid BCA1 anthology.' end
 local pos=6;local function field(max) local a,b,n=code:find('(%d+):',pos);if a~=pos or #n>6 then return end;n=tonumber(n);if n>max or n<1 or code:sub(b+n+1,b+n+1)~='\n' then return end;pos=b+n+2;return code:sub(b+1,b+n) end
 local title=field(100);if not title or CT.clean(title,100)~=title or title:find('[%c|]') then return nil,'Invalid anthology title.' end
 local out={title=title,chapters={},codes={}};local seen={};local b=BrokenCompassCampfireBridge
 while code:sub(pos)~='END' do local s=field(32000);if not s or #out.codes>=20 then return nil,'Invalid chapter length/count.' end;local e=b.exchangeInspectEntry(s);if not e or seen[e.id] then return nil,'Invalid or duplicate chapter.' end;seen[e.id]=true;out.codes[#out.codes+1]=s;out.chapters[#out.chapters+1]=e end
 if #out.codes==0 then return nil,'Empty anthology.' end;return out
end
function F.import(code,reviewed)
 if code~=reviewed then return nil,'Preview exact transfer first.' end
 local p,err=F.inspect(code);if not p then return nil,err end
 local b=BrokenCompassCampfireBridge;if #F.list()>=40 or not b.exchangeCapacity(#p.codes) then return nil,'Insufficient journal or anthology space.' end
 local ids={};for _,s in ipairs(p.codes)do local id,e=b.exchangeAddEntry(s);if not id then for _,old in ipairs(ids)do b.exchangeUndoEntry(old)end;return nil,e end;ids[#ids+1]=id end
 local r,e=F.save(p.title,ids);if not r then for _,id in ipairs(ids)do b.exchangeUndoEntry(id)end;return nil,e end;CT.refresh();return r
end
function F.retell(id,title,body)
 local e=CT.find(id);if not eligible(e) then return nil,'Retelling not permitted.' end
 local d,err=CT.retellDraft(e);if not d then return nil,err end;d.title=title;d.body=body;d.truth='Unverified';return CT.save(d)
end
local function quill() local b=BrokenCompassQuillBridge;return type(b)=='table' and b.edition==CT.edition and b.version==1 and b end
function F.recaps() local b=quill();return b and b.folkloreRecaps and CT.publicCall(b.folkloreRecaps) or {} end
function F.recap(id,reviewed,reviewedTitle,reviewedAuthor)
 local b=quill();local r=b and b.folkloreRecap and CT.publicCall(b.folkloreRecap,id);if not r or r.body~=reviewed or r.title~=reviewedTitle or r.author~=reviewedAuthor then return nil,'Recap changed or unavailable. Preview again.' end
 CT.db.folkloreRecaps=CT.db.folkloreRecaps or {};for _,old in ipairs(CT.db.entries)do if CT.db.folkloreRecaps[old.id]==id and old.body==r.body then return nil,'This recap is already saved.'end end
 local e,err=CT.save({title=r.title,body=r.body,author=r.author,kind='Tale',truth='Unverified',permission='Private',tags='adventure recap'});if e then CT.db.folkloreRecaps[e.id]=id;CT.refresh() end;return e,err
end
local window
function CT.OpenFolklore()
 if not CT.db then return end
 if not window then
 local function entry(n) return CT.db.entries[tonumber(n) or 0] end
 local function anthology(n) return F.list()[tonumber(n) or 0] end
 local function result(r,e) return r and 'Saved locally.' or e end
 window=CT.phaseWindow('Living Folklore','Create ordered anthologies using entry numbers (e.g. 1,3,2). Select a chapter or collection by number. Transfers are clipboard only.',{
 {'List / help',function()local a={'JOURNAL ENTRIES'};for i,e in ipairs(CT.db.entries)do a[#a+1]=i..'. '..e.title..' ['..CT.permission(e)..']' end;a[#a+1]='ANTHOLOGIES';for i,r in ipairs(F.list())do a[#a+1]=i..'. '..r.title end;return 'Use the right field for numbers.',table.concat(a,'\n')end},
 {'Save anthology',function(n,a)local ids={};if not a:match('^%s*%d[%d,%s]*$') then return 'Enter comma-separated entry numbers.' end;for i in a:gmatch('%d+')do local e=entry(i);if not e then return 'Unknown entry.' end;ids[#ids+1]=e.id end;return result(F.save(n,ids))end},
 {'Read chapters',function(_,a)local r=anthology(a);if not r then return 'Select anthology number.' end;local out={r.title};for i,e in ipairs(F.chapters(r))do out[#out+1]='Chapter '..i..': '..e.title..'\n'..(e.body or '')end;return 'Local chapter order.',table.concat(out,'\n\n')end},
 {'Export anthology',function(_,a)local s,e=F.export(anthology(a));return s and 'Copy complete BCA1 string.' or e,s end},
 {'Preview import',function(_,_,s,state)local p,e=F.inspect(s);state.review=p and s or nil;if not p then return e end;local a={p.title};for _,r in ipairs(p.chapters)do a[#a+1]=r.title..' ['..r.permission..'; '..r.truth..'] by '..r.author..'\n'..r.body end;state.summary=table.concat(a,'\n\n');return 'Review below; Confirm import uses the reviewed string.',state.summary end},
 {'Confirm import',function(_,_,s,state)if s~=state.summary or not state.review then return 'Preview again.' end;local r,e=F.import(state.review,state.review);state.review=nil;return result(r,e)end},
 {'View lineage',function(_,a)local e=entry(a);if not e then return 'Select entry number.' end;local out={};for _,r in ipairs(CT.related(e))do out[#out+1]=r.title..' ['..r.truth..'] by '..r.author..'\n'..r.body end;return 'Variants are not verified facts.',table.concat(out,'\n\n')end},
 {'Save retelling',function(n,a,s)local e=entry(a);if not e then return 'Select original entry number; enter new title and text.' end;local r,err=F.retell(e.id,n,s);return result(r,err)end},
 {'List Quill recaps',function()local out={};local list=F.recaps();for i,r in ipairs(list)do out[#out+1]=i..'. '..r.title end;return 'Select recap number, then Preview recap.',table.concat(out,'\n')end},
 {'Preview recap',function(_,a,_,state)local r=F.recaps()[tonumber(a) or 0];state.recap=r and r.id or nil;state.recapBody=r and r.body or nil;state.recapTitle=r and r.title;state.recapAuthor=r and r.author;state.recapSummary=r and (r.title..' | '..r.author..'\n\n'..r.body);return r and 'Review public recap; save as Private tale.' or 'Recap unavailable.',state.recapSummary end},
 {'Save recap',function(_,_,s,state)if not state.recap or s~=state.recapSummary then return 'Preview recap first.' end;local r,e=F.recap(state.recap,state.recapBody,state.recapTitle,state.recapAuthor);state.recap=nil;state.recapBody=nil;return result(r,e)end},
 {'Delete anthology',function(n,a)local r=anthology(a);if not r or n~=r.title then return 'Enter exact anthology title and number to delete grouping only.' end;table.remove(F.list(),tonumber(a));return 'Grouping deleted. Tales retained.'end}})
 end;window:Show()
end
SLASH_BCFOLKLORE1='/bcfolklore';SlashCmdList=SlashCmdList or {};SlashCmdList.BCFOLKLORE=function()if not (InCombatLockdown and InCombatLockdown())then CT.OpenFolklore()end end
