local M=MortoizesAutoFlood
local function key(name) return name:lower() end
local function validLibrary(library)
    return type(library)=="table" and library.schema==1 and type(library.entries)=="table" and type(library.nextId)=="number" and library.nextId>=1 and library.nextId<=2147483647 and library.nextId==math.floor(library.nextId)
end
local function newId(library)
    local id
    repeat id="t"..library.nextId;library.nextId=library.nextId+1 until not library.entries[id]
    return id
end
local function migratedName(name,n)
    local suffix=" ("..n..")";local length=64-#suffix
    -- Cut only at a UTF-8 character boundary.
    while length>0 and name:byte(length+1) and name:byte(length+1)>=128 and name:byte(length+1)<192 do length=length-1 end
    return name:sub(1,length)..suffix
end
function M:InitializeTemplates()
    self.templateReadOnly=self.readOnly
    local library=self.db.templates
    if not library and not self.readOnly then
        library={schema=1,nextId=1,entries={}};self.db.templates=library
    end
    if not validLibrary(library) then
        self.templateReadOnly=true;self.templates={schema=1,nextId=1,entries={}}
    else self.templates=library end
    if not self.templateReadOnly and not self.char.sharedTemplatesVersion then
        local old=self.char.templates
        if old~=nil and not validLibrary(old)then self.templateReadOnly=true
        else
            local ids={};for id,entry in pairs(old and old.entries or {})do
                if type(id)=="string" and type(entry)=="table" and type(entry.name)=="string" and type(entry.message)=="string"then ids[#ids+1]=id end
            end;table.sort(ids)
            local selected=self.char.templateSelection
            for _,id in ipairs(ids)do
                local entry=old.entries[id];local target;local names={}
                for current,saved in pairs(library.entries)do
                    if type(saved)=="table" and type(saved.name)=="string"then
                        names[key(saved.name)]=true
                        if (key(saved.name)==key(entry.name) or saved.migratedName==entry.name) and saved.message==entry.message then target=current end
                    end
                end
                if not target then
                    local name=entry.name;local n=1
                    while names[key(name)]do n=n+1;name=migratedName(entry.name,n)end
                    target=newId(library);library.entries[target]={name=name,message=entry.message,migratedName=name~=entry.name and entry.name or nil}
                end
                if selected==id then self.char.templateSelection=target end
            end
            -- Import can exceed the normal new-template limit; never drop old text.
            -- Retain the untouched old library for rollback, but import it only once.
            self.char.sharedTemplatesVersion=1
        end
    end
    local selected=self.templates.entries[self.char.templateSelection or ""]
    self.templateName=type(selected)=="table" and type(selected.name)=="string" and selected.name or ""
end
function M:TemplateList()
    local out={}
    for id,entry in pairs(self.templates.entries) do
        if type(entry)=="table" and type(entry.name)=="string" and type(entry.message)=="string" then out[#out+1]={id=id,name=entry.name,message=entry.message} end
    end
    table.sort(out,function(a,b) if key(a.name)==key(b.name) then return tostring(a.id)<tostring(b.id) end;return key(a.name)<key(b.name) end)
    return out
end
function M:SelectedTemplate()
    local entry=self.templates.entries[self.char.templateSelection or ""]
    if type(entry)=="table" and type(entry.name)=="string" and type(entry.message)=="string" then return entry end
end
function M:SelectTemplate(id)
    if not self.templates.entries[id] then return false,"TEMPLATE_MISSING" end
    if not self.readOnly then self.char.templateSelection=id end
    self.templateName=self.templates.entries[id].name;self.templateNotice=nil;self:Notify();self:RefreshUI(true);return true
end
function M:SaveTemplate(name)
    if self.templateReadOnly then return false,"TEMPLATE_FUTURE" end
    name=tostring(name or ""):match("^%s*(.-)%s*$")
    if name=="" or #name>64 or name:find("[%z\1-\31\127]") then return false,"TEMPLATE_NAME" end
    if not self:ValidateMessage(name) then return false,"TEMPLATE_NAME" end
    local valid,why=self:ValidateMessage(self.char.draft.message);if not valid then return false,why end
    local id,count
    count=0
    for current,entry in pairs(self.templates.entries) do
        count=count+1
        if type(entry)=="table" and type(entry.name)=="string" and key(entry.name)==key(name) then id=current end
    end
    if not id then
        if count>=64 or self.templates.nextId>=2147483647 then return false,"TEMPLATE_LIMIT" end
        id=newId(self.templates)
    end
    self.templates.entries[id]={name=name,message=self.char.draft.message}
    self.char.templateSelection=id;self.templateName=name;self.templateNotice="saved";self:CloseChoices();self:Notify();self:RefreshUI(true)
    return true,id
end
function M:LoadTemplate(id)
    if self.readOnly then return false,"FUTURE" end
    id=id or self.char.templateSelection
    local entry=id and self.templates.entries[id]
    if not entry then return false,"TEMPLATE_MISSING" end
    local valid,why=self:ValidateMessage(entry.message);if not valid then return false,why end
    -- Loading changes only the draft; the running snapshot waits for Apply.
    self:SetDraft("message",entry.message);self.char.templateSelection=id;self.templateName=entry.name;self.templateNotice="loaded"
    self:CloseChoices();self:Notify();self:RefreshUI(true);return true
end
function M:DeleteTemplate(id)
    if self.templateReadOnly then return false,"TEMPLATE_FUTURE" end
    id=id or self.char.templateSelection
    if not id or not self.templates.entries[id] then return false,"TEMPLATE_MISSING" end
    self.templates.entries[id]=nil;self.char.templateSelection=nil;self.templateName="";self.templateNotice="deleted"
    self:CloseChoices();self:Notify();self:RefreshUI(true);return true
end
