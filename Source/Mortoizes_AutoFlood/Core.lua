local function __m(value) local L=_G["Mortoizes_AutoFlood_DocumentationLocale"];return L and L:Source(value)or value end
local ADDON = ...
local M = {name=ADDON or "Mortoizes_AutoFlood", version="0.2.0-RC6", maxBytes=255}
MortoizesAutoFlood = M
M.title = "Mortoize's |cffd7b56dAuto|r|cff76b8e7Flood|r"
M.media = "Interface\\AddOns\\Mortoizes_AutoFlood\\Media\\"
M.gold, M.blue = {215/255,181/255,109/255,1}, {118/255,184/255,231/255,1}
M.E = ElvUI and ElvUI[1]
M.frame = CreateFrame("Frame", "MortoizesAutoFloodEvents")

function M:T(en, hu)
    return self.db and self.db.language=="enUS" and en or hu or en
end
function M:Print(text)
    DEFAULT_CHAT_FRAME:AddMessage("["..self.title.."] "..tostring(text))
end
function M:CopyTarget(t)
    return type(t)=="table" and {kind=t.kind, name=t.name} or {kind="SAY"}
end
function M:TargetEqual(a,b)
    return type(a)=="table" and type(b)=="table" and a.kind==b.kind and (a.name or "")== (b.name or "")
end
function M:Snapshot()
    local d=self.char.draft
    return {message=d.message, interval=tonumber(d.interval), target=self:CopyTarget(d.target), immediate=d.immediate~=false}
end
function M:IsDirty()
    local a=self.active
    if not a then return false end
    local d=self:Snapshot()
    return a.message~=d.message or a.interval~=d.interval or a.immediate~=d.immediate or not self:TargetEqual(a.target,d.target)
end
function M:SetDraft(key,value,fromUI)
    if self.readOnly then return false,"FUTURE" end
    if key=="target" then
        if not self:TargetEqual(value,self.char.draft.target) then self:Stop();self.char.draft.target=self:CopyTarget(value) end
    elseif key=="message" and type(value)=="string" or key=="interval" and (type(value)=="number" or type(value)=="string") or key=="immediate" and type(value)=="boolean" then
        self.char.draft[key]=value
    else return false,"INVALID" end
    self.applyNotice=nil;self.templateNotice=nil;self:Notify()
    if not fromUI and self.RefreshUI then self:RefreshUI(true) end
    return true
end
function M:Notify()
    if self.RefreshUI then self:RefreshUI() end
    if self.RefreshControlPanel then self:RefreshControlPanel() end
    if self.RefreshBroker then self:RefreshBroker() end
end
function M:Reason(key)
    local reasons={
        EMPTY={"Enter a message.","Adj meg egy üzenetet."},
        LINE={"Use one line without control characters.","Egysoros, vezérlőkarakter nélküli üzenet szükséges."},
        UTF8={"The message contains invalid UTF-8.","Az üzenet hibás UTF-8 karaktert tartalmaz."},
        LONG={"The complete message exceeds 255 UTF-8 bytes.","A teljes üzenet hosszabb 255 UTF-8 bájtnál."},
        RATE={"Enter a whole interval of at least 10 seconds.","Legalább 10 egész másodperces időközt adj meg."},
        TARGET={"Choose an available chat target.","Válassz elérhető chatcélt."},
        CHANNEL={"The selected channel is not joined.","A kiválasztott csatornához nem vagy csatlakozva."},
        AMBIGUOUS={"The channel name is ambiguous.","A csatornanév nem egyértelmű."},
        GUILD={"You are not in a guild.","Nem vagy guildtag."},
        PARTY={"You are not in a party.","Nem vagy partyban."},
        RAID={"You are not in a raid.","Nem vagy raidben."},
        BG={"You are not in a battleground.","Nem vagy Battlegroundon."},
        LOADING={"Waiting for the world to load.","Várakozás a világ betöltésére."},
        SERVER={"Recent chat error; sending is delayed.","Friss chathiba miatt a küldés késleltetve."},
        COOLDOWN={"Please wait before another manual send.","Várj a következő kézi küldés előtt."},
        FUTURE={"Newer saved-data format; update the addon.","Újabb mentésformátum; frissítsd az addont."},
        COMBAT={"This configuration opens after combat.","Ez a beállítás harc után nyílik meg."},
        ERROR={"The chat API rejected the request.","A chat API elutasította a kérést."},
        TEMPLATE_NAME={"Enter a template name, up to 64 UTF-8 bytes.","Adj meg egy sablonnevet, legfeljebb 64 UTF-8 bájtban."},
        TEMPLATE_MISSING={"Choose a saved template.","Válassz mentett sablont."},
        TEMPLATE_LIMIT={"Up to 64 templates can be saved in the shared account library.","A közös accountkönyvtárba legfeljebb 64 új sablon menthető."},
        TEMPLATE_FUTURE={"This template library needs a newer addon.","Ehhez a sablontárhoz újabb addon szükséges."},
        MANUAL={"Manually paused.","Kézi szünet."},
        INSTANCE={"Paused inside an instance.","Szünet instance-ban."},
        CITY={"Paused outside the configured cities.","Szünet a beállított városokon kívül."},
        COMBAT_PAUSE={"Paused during combat.","Szünet harc közben."},
        NOT_RUNNING={"No active announcement.","Nincs aktív közlemény."},
        CITY_LIST={"The city list can contain up to 1024 UTF-8 bytes.","A városlista legfeljebb 1024 UTF-8 bájt lehet."},
    }
    local r=reasons[key]
    return r and self:T(r[1],r[2]) or tostring(key or "")
end
function M:Initialize()
    if self.initialized then return end
    if not self.InitializeTemplates or not self.CreateControlPanel then
        self:Print(self:T("New addon modules require a full client restart.","Az új addonmodulokhoz teljes kliensrestart szükséges."));return
    end
    self.initialized=true
    if type(MortoizesAutoFloodDB)~="table" then MortoizesAutoFloodDB={} end
    if type(MortoizesAutoFloodCharDB)~="table" then MortoizesAutoFloodCharDB={} end
    self.db,self.char=MortoizesAutoFloodDB,MortoizesAutoFloodCharDB
    self.readOnly=(tonumber(self.db.schema) or 1)>1 or (tonumber(self.char.schema) or 1)>1
    if self.readOnly then
        -- Future tables remain untouched, including nested minimap/layout fields.
        self.savedFuture={account=self.db,character=self.char}
        self.db={language="huHU"};self.char={draft={message="",interval=60,target={kind="SAY"},immediate=true},minimap={hide=true}}
    else
        self.db.schema,self.char.schema=1,1
        if self.db.language~="enUS" and self.db.language~="huHU" then self.db.language="huHU" end
        if type(self.char.draft)~="table" then self.char.draft={} end
        local d=self.char.draft
        if type(d.message)~="string" then d.message="" end
        if d.interval==nil then d.interval=60 end
        if type(d.target)~="table" then d.target={kind="SAY"} end
        if type(d.immediate)~="boolean" then d.immediate=true end
        if type(self.char.minimap)~="table" then self.char.minimap={hide=false,minimapPos=220} end
    end
    self.running=false;self.phase="STOPPED";self.active=nil;self.requestCount=0
    self:InitializeTemplates()
    self:InitializeConditions()
    self:InstallOptions();self:SetupLauncher()
    if not InCombatLockdown() then self:CreateUI();self:CreateControlPanel() end
    if hooksecurefunc and self.E and self.E.UpdateMedia then hooksecurefunc(self.E,"UpdateMedia",function() if M.window then M:RefreshTheme();M:Notify() end end) end
end
function M:Command(text)
    if not self.initialized then return end
    local command,rest=tostring(text or ""):match("^%s*(%S+)%s*(.*)$")
    command=command and command:lower() or ""
    local ok,why=true
    if command=="" then self:ToggleUI()
    elseif command=="on" then ok,why=self:Start()
    elseif command=="off" then self:Stop()
    elseif command=="send" then ok,why=self:SendNow()
    elseif command=="apply" then ok,why=self:Apply()
    elseif command=="pause" then ok,why=self:Pause()
    elseif command=="resume" then ok,why=self:Resume()
    elseif command=="restart" then ok,why=self:Restart()
    elseif command=="panel" then self:ToggleControlPanel()
    elseif command=="message" or command=="msg" then ok,why=self:SetDraft("message",rest)
    elseif command=="rate" then ok,why=self:ValidateInterval(rest);if ok then self:SetDraft("interval",tonumber(rest)) end
    elseif command=="channel" then local target;target,why=self:ParseTarget(rest);ok=target~=nil;if ok then self:SetDraft("target",target) end
    elseif command=="help" then self:OpenConfiguration("help")
    elseif command=="config" then self:OpenConfiguration("general")
    elseif command=="info" then self:Print(self:StatusText().." | "..self:TargetLabel(self.char.draft.target).." | "..tostring(self.char.draft.interval)..__m(" s"));self:Print(self.char.draft.message)
    else self:Print(self:T("Commands: /maf on, off, send, apply, pause, resume, restart, panel, message, channel, rate, info, help, config.","Parancsok: /maf on, off, send, apply, pause, resume, restart, panel, message, channel, rate, info, help, config.")) end
    if not ok then self:Print(self:Reason(why)) end
end
SLASH_MORTOIZESAUTOFLOOD1="/maf"
SlashCmdList.MORTOIZESAUTOFLOOD=function(text) M:Command(text) end
local events={"PLAYER_LOGIN","PLAYER_LOGOUT","ADDON_LOADED","PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD","PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED","CHAT_MSG_CHANNEL_NOTICE","GUILD_ROSTER_UPDATE","PARTY_MEMBERS_CHANGED","RAID_ROSTER_UPDATE","ZONE_CHANGED_NEW_AREA","ZONE_CHANGED","ZONE_CHANGED_INDOORS","CHAT_MSG_SYSTEM","UI_ERROR_MESSAGE","CHAT_MSG_SAY","CHAT_MSG_GUILD","CHAT_MSG_PARTY","CHAT_MSG_RAID","CHAT_MSG_RAID_LEADER","CHAT_MSG_BATTLEGROUND","CHAT_MSG_BATTLEGROUND_LEADER","CHAT_MSG_CHANNEL"}
for _,event in ipairs(events) do M.frame:RegisterEvent(event) end
M.frame:SetScript("OnEvent",function(_,event,...)
    if event=="PLAYER_LOGIN" then M:Initialize();return end
    if not M.initialized then return end
    if event=="PLAYER_LOGOUT" then M:Stop();return end
    if event=="ADDON_LOADED" then M:SetupLauncher();M:InstallOptions();return end
    if event=="PLAYER_REGEN_ENABLED" then
        if M.pendingConfig then local p=M.pendingConfig;M.pendingConfig=nil;M:OpenConfiguration(p) end
        if M.pendingShow then M.pendingShow=nil;M:ToggleUI(true) end
        if not M.controlPanel then M:CreateControlPanel() end
        M:CheckContext()
    elseif event=="PLAYER_LEAVING_WORLD" then M.loading=true;M:CheckContext()
    elseif event=="PLAYER_ENTERING_WORLD" then M.loading=false;M:CheckContext();M:SetupLauncher()
    elseif event=="CHAT_MSG_SYSTEM" or event=="UI_ERROR_MESSAGE" then M:ObserveError(...)
    elseif event:find("^CHAT_MSG_") and event~="CHAT_MSG_CHANNEL_NOTICE" then M:ObserveEcho(event,...)
    else
        M:CheckContext()
        -- Roster refreshes from other addons must not dismiss an unrelated picker.
        if event=="CHAT_MSG_CHANNEL_NOTICE" or event=="ZONE_CHANGED_NEW_AREA" then
            if M.choices and M.choices:IsShown() and M.choices.mode=="channel" then M.choices:Hide() end
        end
    end
    M:Notify()
end)
