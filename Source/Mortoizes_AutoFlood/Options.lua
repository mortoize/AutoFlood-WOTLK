-- Route only this addon's ElvUI pages through the optional owned adapter.
local function MortoizeSelectGroup(dialog, app, ...)
 local engine = ElvUI and ElvUI[1]
 if app == 'ElvUI' and engine and engine.Mortoize and type(engine.Mortoize.SelectOptionsPath) == 'function' and type(engine.MortoizeOpenOptions) == 'function' then
  return engine:MortoizeOpenOptions({...})
 end
 return dialog:SelectGroup(app, ...)
end
-- End owned options route adapter.
-- Select only at the native constructor boundary; base retains its semantic kind.
local function MortoizeNativeWidget(gui,kind)
 if gui and gui.GetWidgetVersion and gui:GetWidgetVersion(kind..'-ElvUI')then return kind..'-ElvUI'end
 return kind
end
local M=MortoizesAutoFlood
local leases=setmetatable({},{__mode="k"})
local owners=setmetatable({},{__mode="k"})
function M:ReleaseSection(owner)
    local surface=owners[owner];if not surface then return end
    owners[owner]=nil;local lease=leases[surface];lease.count=lease.count-1
    if lease.count==0 then surface:SetBackdropBorderColor(unpack(lease.color));leases[surface]=nil end
end
function M:AcquireSection(owner,surface)
    if not surface or not surface.GetBackdropBorderColor then return end
    if owners[owner]~=surface then
        self:ReleaseSection(owner);local lease=leases[surface]
        if not lease then lease={count=0,color={surface:GetBackdropBorderColor()}};leases[surface]=lease end
        lease.count=lease.count+1;owners[owner]=surface
    end
    surface:SetBackdropBorderColor(unpack(self.gold))
end
function M:DesignWidgets()
    local gui=LibStub("AceGUI-3.0",true);if not gui then return end
    if not gui:GetWidgetVersion("MAFInput") then
        gui:RegisterWidgetType("MAFInput",function()
            local w=gui:Create(MortoizeNativeWidget(gui,"EditBox"));w.type="MAFInput"
            local acquire,release,disabled=w.OnAcquire,w.OnRelease,w.SetDisabled
            local function style() M:StyleInput(w.editbox,w.editbox.backdrop,function() return w.mafAcquired and not w.mafDisabled end) end
            w.OnAcquire=function(self) acquire(self);self.mafAcquired=true;self.mafDisabled=false;style() end
            w.OnRelease=function(self) w.editbox:ClearFocus();M:InputFocus(w.editbox,true);self.mafAcquired=nil;if release then release(self) end end
            w.SetDisabled=function(self,value) self.mafDisabled=value;disabled(self,value);if value then w.editbox:ClearFocus();M:InputFocus(w.editbox,true) else style() end end
            w.frame:HookScript("OnShow",style);w.frame:HookScript("OnHide",function() w.editbox:ClearFocus();M:InputFocus(w.editbox,true) end)
            return w
        end,1)
    end
    if not gui:GetWidgetVersion("MAFSection") then
        gui:RegisterWidgetType("MAFSection",function()
            local w=gui:Create("Label");w.type="MAFSection";local release=w.OnRelease;w.frame:EnableMouse(false)
            w.frame:HookScript("OnShow",function() local p=w.parent;M:AcquireSection(w,p and p.content and p.content:GetParent()) end)
            w.frame:HookScript("OnHide",function() M:ReleaseSection(w) end)
            w.OnRelease=function(self) M:ReleaseSection(self);if release then release(self) end end
            return w
        end,1)
    end
    return true
end
function M:OptionsChanged()
    if self.E.Libs and self.E.Libs.AceConfigRegistry then self.E.Libs.AceConfigRegistry:NotifyChange("ElvUI") end
    if self.window then self:RefreshTheme();self:RefreshUI(true) end
end
function M:InstallOptions()
    if not self.initialized then return end
    local function install()
        local E=M.E;if not E.Options or not E.Options.args then return end
        local widgets=M:DesignWidgets()
        if E.Options.args.mortoizesAutoFlood then return end
        local function name(en,hu) return function() return M:T(en,hu) end end
        local function section(en,hu,order,args)
            if widgets then args.sectionBorder={type="description",name=" ",order=-100,width="full",dialogControl="MAFSection"} end
            return {type="group",inline=true,name=function() return "|cffd7b56d"..M:T(en,hu).."|r" end,order=order,args=args}
        end
        local function language()
            return {type="select",order=1,name=name("Language","Nyelv"),values={enUS="English",huHU="Magyar"},get=function() return M.db.language end,set=function(_,v) M.db.language=v;M:OptionsChanged() end}
        end
        local function helpPage(index)
            return {
                reading=section("Reading","Olvasás",1,{
                    language=language(),search={type="input",order=2,width="double",name=name("Search all chapters","Keresés minden fejezetben"),dialogControl=widgets and "MAFInput" or nil,
                        get=function() return M.helpQuery or "" end,set=function(_,v) M.helpQuery=v;M:OptionsChanged() end}
                }),
                reader=section("Guide","Útmutató",2,{content={type="description",order=1,width="full",fontSize="medium",name=function() return M:HelpText(index) end}})
            }
        end
        local help={type="group",order=3,name=name("Help","Súgó"),childGroups="tree",args=helpPage(1)}
        for i,c in ipairs(M.chapters) do local n=i;help.args[c.key]={type="group",order=10+i,name=name(c.en,c.hu),args=helpPage(n)} end
        E.Options.args.mortoizesAutoFlood={type="group",name=M.title,order=117,childGroups="tree",args={
            general={type="group",order=1,name=name("General","Általános"),args={
                workspace=section("Workspace","Kezelőablak",1,{
                    open={type="execute",order=1,name=name("Open AutoFlood","AutoFlood megnyitása"),func=function() M:ToggleUI(true) end},
                    status={type="description",order=2,width="full",name=function() return M:StatusText() end},
                    note={type="description",order=3,width="full",name=name("One message and one target. Edit text, target and interval in /maf. Login and reload always start stopped.","Egy üzenet és egy cél. Szöveg, cél és időköz a /maf ablakban. Belépés és reload után mindig leállítva indul.")}
                }),
                defaults=section("Personal preferences","Személyes beállítások",2,{
                    language=language(),immediate={type="toggle",order=2,name=name("Send immediately on Start","Első küldés indításkor"),disabled=function() return M.readOnly end,
                        get=function() return M.char.draft.immediate~=false end,set=function(_,v) M:SetDraft("immediate",v);M:OptionsChanged() end}
                }),
                conditions=section("Automatic pause","Automatikus szünet",3,{
                    instance={type="toggle",order=1,name=name("Pause in instances","Szünet instance-ban"),disabled=function() return M.readOnly end,get=function() return not not M.conditions.pauseInInstances end,set=function(_,v) M:SetCondition("pauseInInstances",v);M:OptionsChanged() end},
                    city={type="toggle",order=2,name=name("Pause outside cities","Szünet városon kívül"),disabled=function() return M.readOnly end,get=function() return not not M.conditions.pauseOutsideCities end,set=function(_,v) M:SetCondition("pauseOutsideCities",v);M:OptionsChanged() end},
                    combat={type="toggle",order=3,name=name("Pause in combat","Szünet harcban"),disabled=function() return M.readOnly end,get=function() return not not M.conditions.pauseInCombat end,set=function(_,v) M:SetCondition("pauseInCombat",v);M:OptionsChanged() end},
                    cities={type="input",order=4,width="full",name=name("Zones treated as cities (comma separated)","Városként kezelt zónák (vesszővel elválasztva)"),dialogControl=widgets and "MAFInput" or nil,disabled=function() return M.readOnly end,validate=function(_,v) return #v<=1024 and true or M:Reason("CITY_LIST") end,get=function() return M.conditions.cities end,set=function(_,v) M:SetCondition("cities",v);M:OptionsChanged() end},
                    note={type="description",order=5,width="full",name=name("Defaults contain the ten WotLK capitals in English. Use zone names shown by your client. A countryside inn is not automatically a city. Instance includes dungeons, raids, Battlegrounds and arenas. These settings never release a manual pause.","Az alaplista a tíz WotLK főváros angol neve. A kliensed által mutatott zónaneveket használd. Egy vidéki fogadó nem válik automatikusan várossá. Az instance dungeonre, raidre, Battlegroundra és arénára is vonatkozik. A kézi szünetet ezek a beállítások nem oldják fel.")}
                })
            }},
            appearance={type="group",order=2,name=name("Appearance","Megjelenés"),args={
                launcher=section("Launcher","Launcher",1,{
                    visible={type="toggle",order=1,name=name("Show minimap button","Minimapgomb megjelenítése"),disabled=function() return M.readOnly end,
                        get=function() return not M.char.minimap.hide end,set=function(_,v) M:SetLauncherVisible(v) end},
                    actions={type="description",order=2,width="full",name=name("Left: workspace. Right: settings. Alt-left: settings. Drag release never starts sending.","Bal: kezelőablak. Jobb: beállítások. Alt-bal: beállítások. Húzás vége soha nem indít küldést.")}
                }),
                strip=section("Control strip","Vezérlőcsík",2,{
                    visible={type="toggle",order=1,name=name("Show control strip","Vezérlőcsík megjelenítése"),disabled=function() return M.readOnly end,get=function() return M.char.showControlPanel end,set=function(_,v) M:ToggleControlPanel(v) end},
                    width={type="input",order=2,name=name("Width (180-1000)","Szélesség (180-1000)"),dialogControl=widgets and "MAFInput" or nil,disabled=function() return M.readOnly or InCombatLockdown() end,
                        get=function() local w=M:ControlSize();return tostring(w) end,
                        validate=function(_,v) local n=tonumber(v);return n and n%1==0 and n>=180 and n<=1000 and true or M:T("Enter a whole number from 180 to 1000.","180 és 1000 közötti egész szám szükséges.") end,
                        set=function(_,v) local _,h=M:ControlSize();M:SetControlSize(v,h);M:OptionsChanged() end},
                    height={type="input",order=3,name=name("Height (18-48)","Magasság (18-48)"),dialogControl=widgets and "MAFInput" or nil,disabled=function() return M.readOnly or InCombatLockdown() end,
                        get=function() local _,h=M:ControlSize();return tostring(h) end,
                        validate=function(_,v) local n=tonumber(v);return n and n%1==0 and n>=18 and n<=48 and true or M:T("Enter a whole number from 18 to 48.","18 és 48 közötti egész szám szükséges.") end,
                        set=function(_,v) local w=M:ControlSize();M:SetControlSize(w,v);M:OptionsChanged() end},
                    center={type="execute",order=4,name=name("Center control strip","Vezérlőcsík középre"),disabled=function() return M.readOnly or InCombatLockdown() end,func=function() M:CenterControlPanel() end},
                    reset={type="execute",order=5,name=name("Default strip size","Alap csíkméret"),disabled=function() return M.readOnly or InCombatLockdown() end,func=function() M:SetControlSize(360,24);M:OptionsChanged() end},
                    note={type="description",order=6,width="full",name=name("One thin strip with Pause/Resume, Stop and Restart icons. Default: 360 x 24 UI units. Drag its progress area outside combat, or use its own AutoFlood ElvUI mover. Right click the strip to return here. Stopped or paused: gray. Hide with /maf panel.","Egyetlen vékony csík Szünet/Folytatás, Leállítás és Újraindítás ikonokkal. Alapméret: 360 x 24 UI-egység. Harcon kívül húzható a folyamatjelző része, vagy használható a saját AutoFlood ElvUI movere. Jobb kattintás a csíkon ide hoz. Leállítva vagy szünetben szürke. Elrejtés: /maf panel.")}
                }),
                window=section("Window and theme","Ablak és téma",3,{
                    note={type="description",order=1,width="full",name=name("Native ElvUI profile fonts and skins. Gold sections, blue input focus and native caret. Drag the header outside combat or use the AutoFlood ElvUI mover.","Natív ElvUI profilfontok és skinek. Arany szakaszok, kék inputfókusz és natív kurzor. Harcon kívül húzható fejléc, illetve AutoFlood ElvUI mover.")},
                    reset={type="execute",order=2,name=name("Center workspace","Ablak középre"),disabled=function() return InCombatLockdown() end,func=function()
                        M:CreateUI();local mover=M.window and M.window.mover;if mover then mover:ClearAllPoints();mover:SetPoint("CENTER",UIParent,"CENTER",0,0);M.E:SaveMoverPosition("MortoizesAutoFloodMover") end
                    end},
                    size={type="execute",order=3,name=name("Default window size","Alap ablakméret"),disabled=function() return InCombatLockdown() or M.readOnly end,func=function()
                        M:CreateUI();M.char.uiWidth,M.char.uiHeight=620,648;M.window:SetSize(620,648)
                    end}
                })
            }},help=help
        }}
    end
    if not self.pluginRegistered then
        local plugin=LibStub("LibElvUIPlugin-1.0",true)
        if plugin then plugin:RegisterPlugin(self.name,install);self.pluginRegistered=true end
    end
    install()
end
function M:OpenConfiguration(page)
    page=page or "general"
    if InCombatLockdown() then self.pendingConfig=page;self:Print(self:Reason("COMBAT"));return end
    local E=self.E;local dialog=E.Libs and E.Libs.AceConfigDialog
    if not (dialog and dialog.OpenFrames and dialog.OpenFrames.ElvUI) then E:MortoizeOpenOptions() end
    self:InstallOptions();dialog=E.Libs and E.Libs.AceConfigDialog
    if dialog and dialog.SelectGroup then MortoizeSelectGroup(dialog, "ElvUI","mortoizesAutoFlood",page) end
end
