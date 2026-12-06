local M=MortoizesAutoFlood
local moverName="MortoizesAutoFloodControlMover"
local function dimension(value,default,low,high)
    value=tonumber(value)
    if not value or value~=value then return default end
    return math.max(low,math.min(high,math.floor(value)))
end
function M:ControlSize()
    return dimension(self.char.controlWidth,360,180,1000),dimension(self.char.controlHeight,24,18,48)
end
function M:SetControlSize(width,height)
    if self.readOnly or InCombatLockdown() then return false end
    width,height=tonumber(width),tonumber(height)
    if not width or not height or width~=width or height~=height or width%1~=0 or height%1~=0 or width<180 or width>1000 or height<18 or height>48 then return false end
    self.char.controlWidth,self.char.controlHeight=width,height
    self:LayoutControlPanel();return true
end
function M:LayoutControlPanel()
    local f=self.controlPanel;if not f then return end
    local width,height=self:ControlSize();local size=height-4
    f:SetSize(width,height)
    if f.mover then f.mover:SetSize(width,height) end
    f.progress:ClearAllPoints();f.progress:SetPoint("TOPLEFT",f,"TOPLEFT",2,-2);f.progress:SetSize(width-3*(size+2)-6,height-4)
    for i,button in ipairs({f.pause,f.stop,f.restart}) do
        button:ClearAllPoints();button:SetPoint("TOPRIGHT",f,"TOPRIGHT",-2-(3-i)*(size+2),-2);button:SetSize(size,size)
        local iconSize=math.min(24,size);button.icon:SetSize(iconSize,iconSize)
        local glow=button:GetHighlightTexture();if glow then glow:ClearAllPoints();glow:SetPoint("CENTER",button,"CENTER",0,0);glow:SetSize(iconSize,iconSize) end
    end
end
function M:CenterControlPanel()
    if self.readOnly or InCombatLockdown() then return end
    self:CreateControlPanel();local mover=self.controlPanel and self.controlPanel.mover
    if mover then mover:ClearAllPoints();mover:SetPoint("CENTER",UIParent,"CENTER",0,-180);self.E:SaveMoverPosition(moverName) end
end
function M:ControlIcon(parent,texture,callback)
    -- Plain artwork on the strip: no title, extra row or button-sized panel.
    local b=CreateFrame("Button",nil,parent);b:EnableMouse(true);b:RegisterForClicks("LeftButtonUp")
    b:SetFrameStrata(parent:GetFrameStrata());b:SetFrameLevel(parent:GetFrameLevel()+3)
    b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetPoint("CENTER",b,"CENTER",0,0);b.icon:SetTexture(self.media..texture)
    b:SetHighlightTexture(self.media..texture,"ADD");local glow=b:GetHighlightTexture();if glow then glow:SetAlpha(.25) end
    b:SetScript("OnClick",callback)
    b:SetScript("OnEnter",function(button) GameTooltip:SetOwner(button,"ANCHOR_TOP");GameTooltip:SetText(button.mafTooltip or "");GameTooltip:Show() end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    return b
end
function M:CreateControlPanel()
    if self.controlPanel or InCombatLockdown() then return end
    local f=CreateFrame("Frame","MortoizesAutoFloodControlPanel",UIParent);self.controlPanel=f
    f:SetSize(self:ControlSize());f:SetPoint("TOPLEFT",UIParent,"TOPLEFT",32,-180);f:SetFrameStrata("DIALOG");f:EnableMouse(true);f:SetClampedToScreen(true);self:Skin(f)
    self.E:CreateMover(f,moverName,self:T("AutoFlood control strip","AutoFlood vezérlőcsík"),nil,nil,nil,"ALL,GENERAL",nil,"mortoizesAutoFlood,appearance")
    f.mover:SetMovable(true);f.mover:SetClampedToScreen(true);f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function() if not InCombatLockdown() then f.mafDragging=true;f.mover:StartMoving() end end)
    f:SetScript("OnDragStop",function() f.mover:StopMovingOrSizing();f.mafDragging=nil;if not InCombatLockdown() then M.E:SaveMoverPosition(moverName) end end)
    f:SetScript("OnMouseUp",function(_,button) if button=="RightButton" then M:OpenConfiguration("appearance") end end)
    f:SetScript("OnEnter",function()
        GameTooltip:SetOwner(f,"ANCHOR_TOP");GameTooltip:SetText(M.title);GameTooltip:AddLine(M:StatusText(),1,1,1,true)
        GameTooltip:AddLine(M:T("Drag: move. Right click: size and appearance.","Húzás: mozgatás. Jobb kattintás: méret és megjelenés."),unpack(M.blue));GameTooltip:Show()
    end)
    f:SetScript("OnLeave",function() GameTooltip:Hide() end)
    f.progress=CreateFrame("StatusBar",nil,f);f.progress:SetMinMaxValues(0,1);f.progress:SetStatusBarTexture(self.E.media.normTex or self.E.media.blankTex);f.progress:EnableMouse(false);f.progress:SetFrameLevel(f:GetFrameLevel()+1)
    f.progressLabel=self:Label(f.progress);f.progressLabel:SetAllPoints(f.progress);f.progressLabel:SetJustifyH("CENTER");f.progressLabel:SetJustifyV("CENTER")
    f.pause=self:ControlIcon(f,"Pause",function() local ok,why;if M.manualPaused then ok,why=M:Resume() else ok,why=M:Pause() end;if not ok then M:Print(M:Reason(why)) end end)
    f.stop=self:ControlIcon(f,"Stop",function() M:Stop() end)
    f.restart=self:ControlIcon(f,"Restart",function() local ok,why=M:Restart();if not ok then M:Print(M:Reason(why)) end end)
    self:LayoutControlPanel();self:RefreshControlPanel()
end
function M:ToggleControlPanel(visible)
    if self.readOnly then return end
    if visible==nil then visible=not self.char.showControlPanel end
    self.char.showControlPanel=not not visible
    if visible and not self.controlPanel then self:CreateControlPanel() end
    self:RefreshControlPanel()
end
function M:RefreshControlPanel()
    local f=self.controlPanel;if not f then return end
    if not self.char.showControlPanel then f:Hide();return end
    f:Show()
    local texture=self.manualPaused and "Play" or "Pause";f.pause.icon:SetTexture(self.media..texture);f.pause:SetHighlightTexture(self.media..texture,"ADD")
    local glow=f.pause:GetHighlightTexture();if glow then glow:SetAlpha(.25) end
    f.pause.mafTooltip=self.manualPaused and self:T("Resume","Folytatás") or self:T("Pause","Szünet")
    f.stop.mafTooltip=self:T("Stop","Leállítás");f.restart.mafTooltip=self:T("Restart","Újraindítás")
    self:ButtonEnabled(f.pause,self.running);self:ButtonEnabled(f.stop,self.running);self:ButtonEnabled(f.restart,self:Validate(self.active or self:Snapshot()))
    self:PaintProgress(f.progress,f.progressLabel,true)
end
