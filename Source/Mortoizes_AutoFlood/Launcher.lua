local function __m(value) local L=_G["Mortoizes_AutoFlood_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesAutoFlood
local identity="Mortoizes_AutoFlood"
function M:LauncherTooltip(tip)
    tip:AddLine(self.title);tip:AddLine(self:StatusText(),1,1,1,true)
    if self.running and self.nextAt and self.phase=="RUNNING" then tip:AddLine(self:T("Next: ","Következő: ")..math.max(0,math.ceil(self.nextAt-GetTime()))..__m(" s"),.46,.72,.91) end
    tip:AddLine(self:T("Left: workspace | Right: settings","Bal: kezelőablak | Jobb: beállítások"),.84,.71,.43)
    tip:AddLine(self:T("Alt-left: settings | Drag: move","Alt-bal: beállítások | Húzás: mozgatás"),.84,.71,.43)
end
function M:RefreshBroker()
    if self.broker then self.broker.text=self:T("AutoFlood: ","AutoFlood: ")..self:StatusText() end
end
function M:LauncherClick(button,mouse)
    if button and (button.mafDragging or button.isMoving or GetTime()<(button.mafSuppressUntil or 0)) then return end
    local alt,shift,ctrl=IsAltKeyDown(),IsShiftKeyDown(),IsControlKeyDown()
    if shift or ctrl then return end
    if mouse=="LeftButton" then if alt then self:OpenConfiguration("general") else self:ToggleUI() end
    elseif mouse=="RightButton" and not alt then self:OpenConfiguration("general") end
end
function M:QuickMenu(owner)
    if self.quickMenu then self.quickMenu:Hide() end
    return self:OpenConfiguration("general")
end
function M:StyleLauncher(button)
    if not button or not button.icon then return end
    self.launcherButton=button;button:SetSize(32,32)
    for _,r in ipairs({button:GetRegions()}) do
        local path=r.GetTexture and r:GetTexture()
        if path=="Interface\\Minimap\\MiniMap-TrackingBorder" or path=="Interface\\Minimap\\UI-Minimap-Background" then r:Hide() end
    end
    button.icon:ClearAllPoints();button.icon:SetAllPoints(button);button.icon:SetSize(32,32);button.icon:SetTexture(self.media.."Launcher");button.icon:SetTexCoord(0,1,0,1)
    button:SetHighlightTexture(self.media.."Launcher","ADD");local glow=button:GetHighlightTexture();if glow then glow:SetAlpha(.18) end
    if not button.mafStyled then
        button.mafStyled=true
        button:HookScript("OnDragStart",function(b) b.mafDragging=true end)
        button:HookScript("OnMouseUp",function(b) b.icon:SetTexCoord(0,1,0,1) end)
        button:HookScript("OnDragStop",function(b) b.mafDragging=nil;b.mafSuppressUntil=GetTime()+.25;b.icon:SetTexCoord(0,1,0,1) end)
    end
end
function M:PositionFallback()
    local b=self.fallbackButton;if not b or b:GetParent()~=Minimap then return end
    local angle=math.rad(tonumber(self.char.minimap.minimapPos) or 220)
    b:ClearAllPoints();b:SetPoint("CENTER",Minimap,"CENTER",math.cos(angle)*(Minimap:GetWidth()/2+8),math.sin(angle)*(Minimap:GetHeight()/2+8))
end
function M:CreateFallback()
    if self.fallbackButton then return end
    local b=CreateFrame("Button","MortoizesAutoFloodMinimapButton",Minimap);self.fallbackButton=b
    b.icon=b:CreateTexture(nil,"ARTWORK");b:SetSize(32,32);b:RegisterForClicks("LeftButtonUp","RightButtonUp");b:RegisterForDrag("LeftButton")
    b:SetScript("OnClick",function(button,mouse) M:LauncherClick(button,mouse) end)
    b:SetScript("OnEnter",function(button) GameTooltip:SetOwner(button,"ANCHOR_LEFT");M:LauncherTooltip(GameTooltip);GameTooltip:Show() end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    b:SetScript("OnDragStart",function(button)
        if button:GetParent()~=Minimap then return end
        button.mafDragging=true;GameTooltip:Hide()
        button:SetScript("OnUpdate",function()
            if button:GetParent()~=Minimap then button:SetScript("OnUpdate",nil);return end
            local x,y=GetCursorPosition();local cx,cy=Minimap:GetCenter();local scale=Minimap:GetEffectiveScale()
            if cx and cy then M.char.minimap.minimapPos=math.deg(math.atan2(y/scale-cy,x/scale-cx));M:PositionFallback() end
        end)
    end)
    b:SetScript("OnDragStop",function(button) button:SetScript("OnUpdate",nil);button.mafDragging=nil;button.mafSuppressUntil=GetTime()+.25 end)
    self:StyleLauncher(b);self:PositionFallback()
end
function M:SetupLauncher()
    if not self.initialized or self.readOnly then return end
    local broker=LibStub("LibDataBroker-1.1",true)
    if broker and not self.broker then
        self.broker=broker:GetDataObjectByName(identity) or broker:NewDataObject(identity,{type="launcher",text="AutoFlood",icon=self.media.."Launcher"})
        self.broker.OnClick=function(b,mouse) M:LauncherClick(b,mouse) end;self.broker.OnTooltipShow=function(t) M:LauncherTooltip(t) end
    end
    local icons=LibStub("LibDBIcon-1.0",true)
    if icons and self.broker then
        if self.fallbackButton then self.fallbackButton:Hide() end
        if not self.launcherEnableHook and icons.EnableLibrary and hooksecurefunc then self.launcherEnableHook=true;hooksecurefunc(icons,"EnableLibrary",function() M:SetupLauncher() end) end
        if icons.disabled then return end
        if not icons:IsRegistered(identity) then icons:Register(identity,self.broker,self.char.minimap) end
        local b=icons.GetMinimapButton and icons:GetMinimapButton(identity) or icons.objects and icons.objects[identity]
        self:StyleLauncher(b)
        if self.char.minimap.hide then icons:Hide(identity) elseif b and b:GetParent()~=Minimap then b:Show() else icons:Show(identity) end
        b=icons.GetMinimapButton and icons:GetMinimapButton(identity) or icons.objects and icons.objects[identity]
        self:StyleLauncher(b)
    else
        self:CreateFallback();if self.char.minimap.hide then self.fallbackButton:Hide() else self.fallbackButton:Show() end
    end
    self:RefreshBroker()
end
function M:SetLauncherVisible(visible)
    if self.readOnly then return end
    self.char.minimap.hide=not visible;self:SetupLauncher()
end
