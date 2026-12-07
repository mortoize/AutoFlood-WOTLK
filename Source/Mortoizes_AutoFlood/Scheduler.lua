local M=MortoizesAutoFlood
M.pump=CreateFrame("Frame", "MortoizesAutoFloodScheduler")
function M:InitializeConditions()
    if type(self.char.conditions)~="table" then self.char.conditions={} end
    self.conditions=self.char.conditions
    if type(self.conditions.cities)~="string" then self.conditions.cities="Stormwind City, Orgrimmar, Ironforge, Darnassus, Thunder Bluff, Undercity, Silvermoon City, The Exodar, Shattrath City, Dalaran" end
    if self.char.showControlPanel==nil then self.char.showControlPanel=true end
    self:BuildCitySet()
end
function M:BuildCitySet()
    self.citySet={}
    for zone in (self.conditions.cities or ""):gmatch("[^,\n]+") do local name=zone:match("^%s*(.-)%s*$"):lower();if name~="" then self.citySet[name]=true;local native=self.NativeCityAlias and self:NativeCityAlias(name);if native then self.citySet[native:lower()]=true end end end
end
function M:SetCondition(key,value)
    if self.readOnly then return false,"FUTURE" end
    if key=="cities" then
        local text=tostring(value or "");if #text>1024 then return false,"CITY_LIST" end
        self.conditions.cities=text;self:BuildCitySet()
    elseif key=="pauseInInstances" or key=="pauseOutsideCities" or key=="pauseInCombat" then self.conditions[key]=not not value
    else return false,"INVALID" end
    self:CheckContext();self:Notify();return true
end
function M:AutomaticPauseReason()
    local options=self.conditions or {}
    if options.pauseInInstances then local inside,kind=IsInInstance();if kind and kind~="none" or inside==true or inside==1 then return "INSTANCE" end end
    if options.pauseInCombat and InCombatLockdown() then return "COMBAT_PAUSE" end
    if options.pauseOutsideCities then
        -- Actual player zone only. Do not select or alter the world map, and do
        -- not treat a countryside inn's resting flag as proof of being in a city.
        local real=GetRealZoneText and GetRealZoneText() or "";local display=GetZoneText and GetZoneText() or ""
        if not self.citySet[real:lower()] and not self.citySet[display:lower()] then return "CITY" end
    end
end
function M:ValidateInterval(value)
    local n=tonumber(value)
    if n and n==n and n<math.huge and n>=10 and n==math.floor(n) then return true end
    return false,"RATE"
end
local function utf8valid(text)
    local i=1
    while i<=#text do
        local b=text:byte(i);local count,low,high=0,128,191
        if b<128 then count=0
        elseif b>=194 and b<=223 then count=1
        elseif b>=224 and b<=239 then count=2;if b==224 then low=160 elseif b==237 then high=159 end
        elseif b>=240 and b<=244 then count=3;if b==240 then low=144 elseif b==244 then high=143 end
        else return false end
        if count>0 then
            local second=text:byte(i+1);if not second or second<low or second>high then return false end
            for j=2,count do local c=text:byte(i+j);if not c or c<128 or c>191 then return false end end
        end
        i=i+count+1
    end
    return true
end
function M:ValidateMessage(message)
    if type(message)~="string" or not message:find("%S") then return false,"EMPTY" end
    if message:find("[%z\1-\31\127]") then return false,"LINE" end
    if #message>self.maxBytes then return false,"LONG" end
    if not utf8valid(message) then return false,"UTF8" end
    return true
end
function M:Validate(config)
    if self.readOnly then return false,"FUTURE" end
    if type(config)~="table" then return false,"EMPTY" end
    local valid,why=self:ValidateMessage(config.message);if not valid then return false,why end
    local ok=self:ValidateInterval(config.interval);if not ok then return false,"RATE" end
    if type(config.target)~="table" or not config.target.kind then return false,"TARGET" end
    return true
end
function M:StatusText()
    if self.readOnly then return self:Reason("FUTURE") end
    if not self.running then return self:T("Stopped","Leállítva") end
    if self.phase=="PAUSED" then return self:Reason("MANUAL") end
    if self.phase=="WAITING" then return self:T("Waiting: ","Várakozik: ")..self:Reason(self.waitReason) end
    return self:T("Running","Fut").." | "..self:TargetLabel(self.active.target)
end
function M:Stop()
    self.manualPaused=nil;self.pausedRemaining=nil
    self.applyNotice=nil
    self.running=false;self.active=nil;self.nextAt=nil;self.holdUntil=nil;self.waitReason=nil;self.phase="STOPPED";self.lastRequest=nil
    self.pump:SetScript("OnUpdate",nil)
    self:Notify()
end
function M:Start()
    if self.running then return true end
    local config=self.restartConfig or self:Snapshot();local ok,why=self:Validate(config);if not ok then return false,why end
    local resolved;resolved,why=self:ResolveTarget(config.target);if not resolved then return false,why end
    self.templateNotice=nil;self.applyNotice=nil;self.active=config;self.running=true;self.phase="RUNNING";self.waitReason=nil;self.holdUntil=nil;self.nextAt=GetTime()+config.interval
    self.pump.elapsed=0;self.pump:SetScript("OnUpdate",function(_,elapsed)
        M.pump.elapsed=M.pump.elapsed+elapsed
        if M.pump.elapsed>=.25 then M.pump.elapsed=0;M:Tick() end
    end)
    self:CheckContext()
    if config.immediate and self.phase=="RUNNING" then self:Dispatch() end
    self:Notify();return true
end
function M:Pause()
    if not self.running then return false,"NOT_RUNNING" end
    if not self.manualPaused then self.pausedRemaining=self.nextAt and math.max(1,self.nextAt-GetTime()) or self.active.interval end
    self.manualPaused=true;self.phase="PAUSED";self.waitReason="MANUAL";self:Notify();return true
end
function M:Resume()
    if not self.running then return false,"NOT_RUNNING" end
    if not self.manualPaused then return true end
    local remaining=self.pausedRemaining or self.active.interval
    self.manualPaused=nil;self.pausedRemaining=nil;self.phase="RUNNING";self.waitReason=nil;self.nextAt=GetTime()+remaining
    self:CheckContext();self:Notify();return true
end
function M:Restart()
    local config=self.active or self:Snapshot()
    local valid,why=self:Validate(config);if not valid then return false,why end
    local available;available,why=self:ResolveTarget(config.target);if not available then return false,why end
    self:Stop()
    -- Preserve an active snapshot rather than silently publishing a dirty draft.
    self.restartConfig=config
    local ok,reason=self:Start();self.restartConfig=nil;return ok,reason
end
function M:Apply()
    local config=self:Snapshot();local ok,why=self:Validate(config);if not ok then return false,why end
    if self.running then
        self.active=config;self.lastRequest=nil;self.nextAt=GetTime()+config.interval
        if self.manualPaused then self.pausedRemaining=config.interval end
        -- Applying text cannot shorten a server-error backoff.
        self:CheckContext()
    end
    self.templateNotice=nil;self.applyNotice=self.running and "active" or "draft"
    self:Notify();return true
end
function M:CheckContext()
    if not self.running then return end
    if self.manualPaused then self.phase="PAUSED";self.waitReason="MANUAL";return end
    local _,why=self:ResolveTarget(self.active.target);why=why or self:AutomaticPauseReason()
    local now=GetTime()
    if why then self.phase="WAITING";self.waitReason=why
    elseif self.holdUntil and now<self.holdUntil then self.phase="WAITING";self.waitReason="SERVER"
    elseif self.phase=="WAITING" or self.phase=="PAUSED" then self.phase="RUNNING";self.waitReason=nil;self.holdUntil=nil;self.nextAt=now+self.active.interval end
end
function M:Dispatch(config)
    local current=config or self.active
    local ok,why=self:Validate(current);if not ok then return false,why end
    if self.holdUntil and GetTime()<self.holdUntil then return false,"SERVER" end
    if self.manualPaused then return false,"MANUAL" end
    local paused=self:AutomaticPauseReason();if paused then if self.running then self.phase="WAITING";self.waitReason=paused end;self:Notify();return false,paused end
    local resolved;resolved,why=self:ResolveTarget(current.target)
    if not resolved then if self.running then self.phase="WAITING";self.waitReason=why end;self:Notify();return false,why end
    local now=GetTime()
    if self.lastAttemptAt and now-self.lastAttemptAt<1 then return false,"COOLDOWN" end
    self.lastAttemptAt=now;self.nextAt=self.running and now+current.interval or nil
    self.templateNotice=nil;self.applyNotice=nil
    self.lastRequest={message=current.message,kind=resolved.kind,id=resolved.id,name=resolved.name,time=now,echo=false}
    -- Assign the deadline before the API: synchronous events cannot double-dispatch.
    local sent=pcall(SendChatMessage,current.message,resolved.kind,nil,resolved.id)
    self.requestCount=self.requestCount+1
    if not sent then
        self.lastRequest.failed=true
        self.holdUntil=now+math.max(30,current.interval)
        if self.running then self.phase="WAITING";self.waitReason="SERVER" end
        self:Notify();return false,"ERROR"
    end
    self:Notify();return true
end
function M:SendNow()
    if self.running then
        self:CheckContext()
        if self.phase~="RUNNING" then return false,self.waitReason end
    end
    return self:Dispatch(self.running and self.active or self:Snapshot())
end
function M:Tick()
    if not self.running then return end
    local before=self.phase;self:CheckContext()
    local now=GetTime()
    if self.phase=="RUNNING" and before~="WAITING" and self.nextAt and now>=self.nextAt then
        local ok,why=self:Dispatch()
        if not ok and why=="COOLDOWN" then self.nextAt=math.max(now+.25,self.lastAttemptAt+1) end
    end
    local second=math.floor(now)
    if second~=self.lastPaintSecond then self.lastPaintSecond=second;self:Notify() end
    if self.RefreshProgress then self:RefreshProgress() end
end
function M:ObserveError(first,second)
    local text=type(first)=="string" and first or second
    local req=self.lastRequest
    if not req or GetTime()-req.time>3 or type(text)~="string" or req.echo then return end
    for _,key in ipairs({"ERR_CHAT_THROTTLED","ERR_NOT_IN_GUILD","ERR_NOT_IN_GROUP","ERR_NOT_IN_RAID","ERR_CHAT_RESTRICTED","ERR_CHAT_MUTED","ERR_CHAT_PLAYER_NOT_FOUND_S","ERR_CHAT_WRONG_FACTION"}) do
        if type(_G[key])=="string" and text==_G[key] then
            self.templateNotice=nil
            req.failed=true
            self.holdUntil=GetTime()+math.max(30,self.active and self.active.interval or tonumber(self.char.draft.interval) or 60)
            if self.running then self.phase="WAITING";self.waitReason="SERVER" end
            self:Notify();return
        end
    end
end
function M:ObserveEcho(event,text,author,language,channelString,target,flags,zoneID,channelID,channelName,unused,lineID,guid)
    local req=self.lastRequest
    if not req or req.failed or req.echo or GetTime()-req.time>30 or text~=req.message then return end
    local player=UnitName("player");local realm=GetRealmName()
    if guid and guid~="" then if guid~=UnitGUID("player") then return end
    elseif author~=player and author~=player.."-"..realm then return end
    local kind=event:gsub("^CHAT_MSG_",""):gsub("_LEADER$","")
    if kind~=req.kind or kind=="CHANNEL" and (tonumber(channelID)~=req.id or not self:ChannelNamesMatch(req.name,channelName)) then return end
    req.echo=true;self:Notify()
end
