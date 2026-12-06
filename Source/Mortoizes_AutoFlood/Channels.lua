local M=MortoizesAutoFlood
local kinds={SAY=true,GUILD=true,PARTY=true,RAID=true,BATTLEGROUND=true}
function M:ChannelNamesMatch(short,full)
    if type(short)~="string" or type(full)~="string" then return false end
    -- GetChannelList may expose "General", whereas GetChannelName exposes
    -- "General - Dalaran". Only the literal name plus the zone separator matches.
    return short==full or full:sub(1,#short+3)==short.." - " and #full>#short+3
end
function M:JoinedChannels()
    local raw={GetChannelList()};local out={}
    -- Original 3.3.5a returns number/name pairs, not the modern triple format.
    for i=1,#raw,2 do
        local id,name=tonumber(raw[i]),raw[i+1]
        if id and id>0 and type(name)=="string" and name~="" then out[#out+1]={id=id,name=name} end
    end
    table.sort(out,function(a,b) return a.id<b.id end)
    return out
end
function M:ResolveTarget(target)
    if self.loading then return nil,"LOADING" end
    if type(target)~="table" then return nil,"TARGET" end
    local kind=target.kind
    if kind=="CHANNEL" then
        if type(target.name)~="string" or target.name=="" then return nil,"TARGET" end
        local found
        for _,c in ipairs(self:JoinedChannels()) do
            if c.name==target.name then if found then return nil,"AMBIGUOUS" end;found=c end
        end
        if not found then return nil,"CHANNEL" end
        -- Resolve by the exact joined name. A numeric slot alone is not identity.
        -- The original client may return the qualified zone name, or only an ID.
        local id,name=GetChannelName(found.name)
        if tonumber(id)~=found.id or type(name)=="string" and name~="" and not self:ChannelNamesMatch(found.name,name) then return nil,"CHANNEL" end
        return {kind="CHANNEL",id=found.id,name=found.name,displayName=name}
    end
    if not kinds[kind] then return nil,"TARGET" end
    if kind=="GUILD" and not IsInGuild() then return nil,"GUILD" end
    if kind=="PARTY" and GetNumPartyMembers()==0 then return nil,"PARTY" end
    if kind=="RAID" and GetNumRaidMembers()==0 then return nil,"RAID" end
    if kind=="BATTLEGROUND" then local _,instanceType=IsInInstance();if instanceType~="pvp" then return nil,"BG" end end
    return {kind=kind}
end
function M:TargetLabel(target)
    if type(target)~="table" then return self:T("Choose a target","Válassz célt") end
    if target.kind=="CHANNEL" then
        for _,c in ipairs(self:JoinedChannels()) do if c.name==target.name then return c.id..". "..c.name end end
        return tostring(target.name or "?")..self:T(" (not joined)"," (nem csatlakozott)")
    end
    local labels={SAY="Say",GUILD="Guild",PARTY="Party",RAID="Raid",BATTLEGROUND="Battleground"}
    return labels[target.kind] or "?"
end
function M:TargetChoices()
    local out={}
    for _,kind in ipairs({"SAY","GUILD","PARTY","RAID","BATTLEGROUND"}) do
        local target={kind=kind};local resolved,why=self:ResolveTarget(target)
        out[#out+1]={target=target,label=self:TargetLabel(target),reason=not resolved and self:Reason(why) or nil}
    end
    for _,c in ipairs(self:JoinedChannels()) do out[#out+1]={target={kind="CHANNEL",name=c.name},label=c.id..". "..c.name} end
    return out
end
function M:ParseTarget(input)
    local value=tostring(input or ""):match("^%s*(.-)%s*$")
    local aliases={s="SAY",say="SAY",g="GUILD",guild="GUILD",p="PARTY",gr="PARTY",party="PARTY",ra="RAID",raid="RAID",bg="BATTLEGROUND",battleground="BATTLEGROUND"}
    if aliases[value:lower()] then return {kind=aliases[value:lower()]} end
    local found
    for _,c in ipairs(self:JoinedChannels()) do
        if tostring(c.id)==value or c.name:lower()==value:lower() then
            if found then return nil,"AMBIGUOUS" end
            found={kind="CHANNEL",name=c.name}
        end
    end
    return found,found and nil or "CHANNEL"
end
