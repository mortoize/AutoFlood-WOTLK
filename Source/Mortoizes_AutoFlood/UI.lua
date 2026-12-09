local function __m(value) local L=_G["Mortoizes_AutoFlood_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesAutoFlood
local U={fonts={},surfaces={},inputs=setmetatable({},{__mode="k"})};M.UI=U
local function anchor(f,p,x,y,w,h)
    f:ClearAllPoints();f:SetPoint("TOPLEFT",p,"TOPLEFT",x,-y);if w then f:SetWidth(w) end;if h then f:SetHeight(h) end
end
function M:Font(f,kind)
    local g=self.E.db and self.E.db.general or {};local media=self.E.media or {}
    local path=media.normFont or STANDARD_TEXT_FONT;local size=(tonumber(g.fontSize) or 12)+(kind=="title" and 1 or 0)
    if f.FontTemplate then f:FontTemplate(path,size,g.fontStyle or "OUTLINE") else f:SetFont(path,size,g.fontStyle or "OUTLINE") end
    if kind=="gold" then f:SetTextColor(unpack(self.gold)) elseif kind=="blue" then f:SetTextColor(unpack(self.blue)) else f:SetTextColor(1,1,1) end
end
function M:Label(parent,kind)
    local f=parent:CreateFontString(nil,"OVERLAY");f:SetJustifyH("LEFT");f:SetJustifyV("TOP");f.mafKind=kind
    U.fonts[#U.fonts+1]=f;self:Font(f,kind);return f
end
function M:Skin(f,section)
    f:SetTemplate("Default");U.surfaces[#U.surfaces+1]=f;f.mafSection=section
    if section then f:SetBackdropColor(0,0,0,0);f:SetBackdropBorderColor(unpack(self.gold)) end
end
function M:Button(parent,text,w,callback)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate");b:SetSize(w or 100,24);b:SetText(text)
    b:EnableMouse(true);b:RegisterForClicks("LeftButtonUp");b:SetFrameStrata(parent:GetFrameStrata());b:SetFrameLevel(parent:GetFrameLevel()+3)
    self.E:GetModule("Skins"):HandleButton(b)
    local fs=b:GetFontString();if fs then self:Font(fs);U.fonts[#U.fonts+1]=fs end
    local L=_G["Mortoizes_AutoFlood_DocumentationLocale"];if L then L:FitButton(b)end
    b:SetScript("OnClick",callback);return b
end
function M:ButtonEnabled(button,on)
    if on then button:Enable() else button:Disable() end
    local text=button:GetFontString();if text then text:SetAlpha(on and 1 or .4) end
    if button.icon then button.icon:SetAlpha(on and 1 or .3) end
end
function M:InputFocus(edit,off)
    local r=U.inputs[edit];if not r then return end
    local active=not off and r.enabled~=false and edit:IsVisible() and edit:HasFocus() and (not r.owner or r.owner())
    if r.active and not active then
        r.painting=true;r.border:SetBackdropBorderColor(unpack(r.rest));r.painting=nil;r.active=nil;r.rest=nil
        if r.blink~=nil and edit.SetBlinkSpeed then edit:SetBlinkSpeed(r.blink) end;r.blink=nil
    elseif active then
        if not r.active then r.rest={r.border:GetBackdropBorderColor()};r.active=true;if edit.GetBlinkSpeed then r.blink=edit:GetBlinkSpeed() end end
        r.painting=true;r.border:SetBackdropBorderColor(unpack(self.blue));r.painting=nil
        if edit.SetBlinkSpeed then edit:SetBlinkSpeed(.5) end
    end
end
function M:StyleInput(edit,border,owner)
    local r=U.inputs[edit]
    if r and r.border~=border then self:InputFocus(edit,true) end
    if not r then r={};U.inputs[edit]=r end
    r.border=border;r.owner=owner;r.enabled=true
    if not r.hooked then
        r.hooked=true
        edit:HookScript("OnEditFocusGained",function() M:InputFocus(edit) end)
        edit:HookScript("OnEditFocusLost",function() M:InputFocus(edit,true) end)
        edit:HookScript("OnHide",function() edit:ClearFocus();M:InputFocus(edit,true) end)
        edit:HookScript("OnShow",function() M:InputFocus(edit) end)
        if hooksecurefunc then
            hooksecurefunc(edit,"EnableMouse",function(_,enabled) r.enabled=not not enabled;if not enabled then edit:ClearFocus() end;M:InputFocus(edit) end)
            hooksecurefunc(edit,"EnableKeyboard",function(_,enabled) r.enabled=not not enabled;if not enabled then edit:ClearFocus() end;M:InputFocus(edit) end)
        end
    end
    r.hookedBorders=r.hookedBorders or setmetatable({},{__mode="k"})
    if hooksecurefunc and not r.hookedBorders[border] then
        r.hookedBorders[border]=true
        hooksecurefunc(border,"SetBackdropBorderColor",function(_,a,b,c,d)
            if r.border==border and r.active and not r.painting then
                if a~=M.blue[1] or b~=M.blue[2] or c~=M.blue[3] then r.rest={a,b,c,d or 1} end
                M:InputFocus(edit)
            end
        end)
    end
    self:InputFocus(edit)
end
function M:ClearInputs(parent)
    for edit in pairs(U.inputs) do
        local p=edit
        while p and p~=parent do p=p:GetParent() end
        if p then edit:ClearFocus();self:InputFocus(edit,true) end
    end
end
function M:Editor(parent,name,multiline)
    local container=CreateFrame("Frame",nil,parent);container:EnableMouse(false);self:Skin(container)
    local edit=CreateFrame("EditBox",name,container);edit:SetAutoFocus(false);edit:SetMultiLine(not not multiline)
    edit:SetTextInsets(6,6,5,5);edit:SetAllPoints(container);edit:EnableMouse(true);edit:EnableKeyboard(true)
    self.E:GetModule("Skins"):HandleEditBox(edit)
    -- Native Ace3 hierarchy: backdrop parent, text/caret child. A child backdrop
    -- covering its own EditBox is unsafe in the original client's C renderer.
    local bg=edit.backdrop
    bg:SetParent(container);bg:ClearAllPoints();bg:SetAllPoints(container);bg:SetFrameLevel(container:GetFrameLevel());bg:EnableMouse(false)
    container:SetBackdropColor(0,0,0,0);edit:SetFrameLevel(container:GetFrameLevel()+2)
    self:Font(edit);U.fonts[#U.fonts+1]=edit;self:StyleInput(edit,bg)
    edit:SetScript("OnEscapePressed",function(e) e:ClearFocus() end)
    edit:SetScript("OnEnterPressed",function(e) e:ClearFocus() end)
    container.edit=edit;return container,edit
end
function M:Section(parent,text,icon)
    local f=CreateFrame("Frame",nil,parent);self:Skin(f,true);f:EnableMouse(false)
    f:SetFrameLevel(parent:GetFrameLevel()+1)
    f.caption=self:Label(f,"gold");f.mask=f:CreateTexture(nil,"BACKGROUND");f.icon=f:CreateTexture(nil,"OVERLAY")
    f.caption:SetText(text);f.icon:SetTexture(self.media..icon);f.mask:SetTexture(unpack(self.E.media.backdropcolor))
    anchor(f.icon,f,9,-7,16,16);anchor(f.caption,f,30,-6,350,18)
    anchor(f.mask,f,5,-8,math.min(420,f.caption:GetStringWidth()+47),20)
    return f
end
function M:CloseChoices()
    if self.choices then self.choices:Hide() end
    if self.quickMenu then self.quickMenu:Hide() end
end
function M:ChooseChannel()
    if self.readOnly then return end
    self:OpenChoices(self.window.channel,self:TargetChoices(),"channel",function(item) M:SetDraft("target",item.target);M:RefreshUI(true) end)
end
function M:ChooseTemplate()
    local items={};for _,entry in ipairs(self:TemplateList()) do items[#items+1]={id=entry.id,label=entry.name} end
    if #items==0 then return end
    self:OpenChoices(self.window.templateSelect,items,"template",function(item) M:SelectTemplate(item.id) end)
end
function M:OpenChoices(owner,items,mode,onSelect)
    if self.choices and self.choices:IsShown() and self.choices.owner==owner then self.choices:Hide();return end
    if not self.choices then
        local f=CreateFrame("Frame","MortoizesAutoFloodChannelChoices",UIParent);self.choices=f;self:Skin(f)
        f:SetFrameStrata("FULLSCREEN_DIALOG");f:SetClampedToScreen(true);f:EnableMouse(true);f:EnableMouseWheel(true);f.rows={}
        for i=1,8 do
            local row=self:Button(f,"",300,function(b)
                local c=b.choice;if not c then return end
                f:Hide();f.onSelect(c)
            end)
            row:GetFontString():SetJustifyH("LEFT");f.rows[i]=row
        end
        f.prev=self:Button(f,"<",32,function() f.offset=math.max(0,f.offset-8);M:PaintChoices() end)
        f.next=self:Button(f,">",32,function() f.offset=math.min(math.max(0,#f.items-8),f.offset+8);M:PaintChoices() end)
        f.page=self:Label(f)
        f:SetScript("OnMouseWheel",function(_,delta) f.offset=math.max(0,math.min(math.max(0,#f.items-8),f.offset-delta));M:PaintChoices() end)
        UISpecialFrames[#UISpecialFrames+1]=f:GetName()
    end
    local f=self.choices;f.items=items;f.offset=0;f.owner=owner;f.mode=mode;f.onSelect=onSelect
    f:SetWidth(owner:GetWidth());f:SetHeight(math.min(8,#f.items)*25+37);f:ClearAllPoints()
    local bottom=(owner:GetBottom() or 0)*owner:GetEffectiveScale()/UIParent:GetEffectiveScale()
    if bottom<f:GetHeight()+12 then f:SetPoint("BOTTOMLEFT",owner,"TOPLEFT",0,4) else f:SetPoint("TOPLEFT",owner,"BOTTOMLEFT",0,-4) end
    f:Show();self:PaintChoices()
end
function M:PaintChoices()
    local f=self.choices;local visible=math.min(8,#f.items);local w=f:GetWidth()-12
    for i,row in ipairs(f.rows) do
        local item=f.items[f.offset+i];row.choice=item
        if item then
            anchor(row,f,6,5+(i-1)*25,w,24);row:SetText(item.label..(item.reason and " *" or ""));row:Show()
            row:SetScript("OnEnter",function()
                if item.reason then GameTooltip:SetOwner(row,"ANCHOR_RIGHT");GameTooltip:SetText(item.label);GameTooltip:AddLine(item.reason,1,.8,.5,true);GameTooltip:Show() end
            end)
            row:SetScript("OnLeave",function() GameTooltip:Hide() end)
        else row:Hide() end
    end
    anchor(f.prev,f,6,visible*25+8,32,24);anchor(f.next,f,f:GetWidth()-38,visible*25+8,32,24);anchor(f.page,f,45,visible*25+12,w-80,18)
    f.page:SetText((f.offset+1).."-"..math.min(f.offset+8,#f.items).." / "..#f.items)
    if f.offset==0 then f.prev:Disable() else f.prev:Enable() end
    if f.offset+8>=#f.items then f.next:Disable() else f.next:Enable() end
end
function M:CreateUI()
    if self.window then return end
    if InCombatLockdown() then return end
    local f=CreateFrame("Frame","MortoizesAutoFloodWindow",UIParent);self.window=f
    local width=math.max(520,math.min(tonumber(self.char.uiWidth) or 620,UIParent:GetWidth()-24))
    local height=math.max(648,math.min(tonumber(self.char.uiHeight) or 648,UIParent:GetHeight()-24))
    f:SetSize(width,height);f:SetPoint("CENTER",UIParent,"CENTER",0,0);self:Skin(f);f:SetFrameStrata("DIALOG");f:SetClampedToScreen(true)
    f:EnableMouse(true)
    self.E:CreateMover(f,"MortoizesAutoFloodMover",self.title,nil,nil,nil,"ALL,GENERAL",nil,"mortoizesAutoFlood,appearance")
    local mover=f.mover;mover:SetMovable(true)
    f.header=CreateFrame("Frame",nil,f);anchor(f.header,f,0,0,620,35);f.header:EnableMouse(true);f.header:RegisterForDrag("LeftButton")
    f.header:SetScript("OnDragStart",function() if not InCombatLockdown() then M:CloseChoices();mover:StartMoving() end end)
    f.header:SetScript("OnDragStop",function() mover:StopMovingOrSizing();if not InCombatLockdown() then M.E:SaveMoverPosition("MortoizesAutoFloodMover") end end)
    f.logo=f:CreateTexture(nil,"OVERLAY");f.logo:SetTexture(self.media.."Launcher");anchor(f.logo,f,10,5,28,28)
    f.title=self:Label(f,"title");f.title:SetText(self.title);anchor(f.title,f,45,10,350,22)
    f.close=self:Button(f,"X",26,function() f:Hide() end);anchor(f.close,f,584,6,26,24)
    f.settings=self:Button(f,self:T("Settings","Beállítások"),100,function() M:OpenConfiguration("general") end);anchor(f.settings,f,476,6,100,24)
    f.templateSection=self:Section(f,self:T("Message templates","Üzenetsablonok"),"Message")
    f.templateSelect=self:Button(f,"",300,function() M:ChooseTemplate() end)
    f.templateLoad=self:Button(f,"",94,function() local ok,why=M:LoadTemplate();if not ok then M:Print(M:Reason(why)) end end)
    f.templateDelete=self:Button(f,"",100,function() local ok,why=M:DeleteTemplate();if not ok then M:Print(M:Reason(why)) end end)
    f.templateNameLabel=self:Label(f)
    f.templateNameHost,f.templateName=self:Editor(f,"MortoizesAutoFloodTemplateNameEditor");f.templateName:SetMaxLetters(64)
    f.templateName:SetScript("OnTextChanged",function(e) if not M.paintingUI then M.templateName=e:GetText();M.templateNotice=nil;M:Notify() end end)
    f.templateSave=self:Button(f,"",154,function() local ok,why=M:SaveTemplate(M.templateName);if not ok then M:Print(M:Reason(why)) end end)
    f.messageSection=self:Section(f,self:T("Message","Üzenet"),"Message");anchor(f.messageSection,f,14,50,592,158)
    f.editorHost,f.editor=self:Editor(f,"MortoizesAutoFloodMessageEditor",true);anchor(f.editorHost,f,25,66,570,50)
    f.editor:SetMaxLetters(4096)
    f.editor:SetScript("OnTextChanged",function(e) if not M.paintingUI then M:SetDraft("message",e:GetText(),true) end end)
    f.bytes=self:Label(f);anchor(f.bytes,f,25,122,570,20)
    f.preview=self:Label(f);anchor(f.preview,f,25,148,570,48)
    f.channelSection=self:Section(f,self:T("Target channel","Célcsatorna"),"Channel");anchor(f.channelSection,f,14,224,592,60)
    f.channel=self:Button(f,"",570,function() M:ChooseChannel() end);anchor(f.channel,f,25,242,570,26);f.channel:GetFontString():SetJustifyH("LEFT")
    f.timingSection=self:Section(f,self:T("Timing","Időzítés"),"Interval");anchor(f.timingSection,f,14,300,592,84)
    f.rateLabel=self:Label(f);anchor(f.rateLabel,f,25,317,100,22)
    f.rateHost,f.rate=self:Editor(f,"MortoizesAutoFloodIntervalEditor");anchor(f.rateHost,f,130,313,90,25);f.rate:SetMaxLetters(20)
    f.rate:SetScript("OnTextChanged",function(e) if not M.paintingUI then M:SetDraft("interval",e:GetText(),true) end end)
    f.rateSuffix=self:Label(f);anchor(f.rateSuffix,f,232,317,350,22)
    f.immediate=CreateFrame("CheckButton","MortoizesAutoFloodImmediate",f,"UICheckButtonTemplate");anchor(f.immediate,f,23,344,24,24)
    self.E:GetModule("Skins"):HandleCheckBox(f.immediate);f.immediate:RegisterForClicks("LeftButtonUp")
    f.immediate:SetScript("OnClick",function(b) local checked=b:GetChecked();M:SetDraft("immediate",checked~=nil and checked~=false and checked~=0) end)
    f.immediateText=self:Label(f);anchor(f.immediateText,f,53,349,530,22)
    f.status=self:Label(f,"blue");anchor(f.status,f,25,397,570,35)
    f.progress=CreateFrame("StatusBar",nil,f);f.progress:EnableMouse(false);f.progress:SetMinMaxValues(0,1)
    f.progress:SetStatusBarTexture(self.E.media.normTex or self.E.media.blankTex);self:Skin(f.progress)
    f.progressLabel=self:Label(f.progress);f.progressLabel:SetAllPoints(f.progress);f.progressLabel:SetJustifyH("CENTER");f.progressLabel:SetJustifyV("CENTER")
    f.start=self:Button(f,"",112,function() if M.running then M:Stop() else local ok,why=M:Start();if not ok then M:Print(M:Reason(why)) end end end);anchor(f.start,f,25,437,112,26)
    f.send=self:Button(f,"",134,function() local ok,why=M:SendNow();if not ok then M:Print(M:Reason(why)) end end);anchor(f.send,f,145,437,134,26)
    f.apply=self:Button(f,"",112,function() local ok,why=M:Apply();if not ok then M:Print(M:Reason(why)) end end);anchor(f.apply,f,287,437,112,26)
    f.help=self:Button(f,"",100,function() M:OpenConfiguration("help") end);anchor(f.help,f,407,437,100,26)
    f.receipt=self:Label(f);anchor(f.receipt,f,25,475,570,32)
    f:SetResizable(true);f:SetMinResize(520,648)
    f.resize=self:Button(f,"/",18,function() end);f.resize:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-2,2)
    f.resize:SetScript("OnMouseDown",function(_,button) if button=="LeftButton" and not InCombatLockdown() then M:CloseChoices();f:StartSizing("BOTTOMRIGHT") end end)
    f.resize:SetScript("OnMouseUp",function() f:StopMovingOrSizing();if not M.readOnly then M.char.uiWidth,M.char.uiHeight=f:GetWidth(),f:GetHeight() end end)
    f:HookScript("OnSizeChanged",function() M:CloseChoices();M:LayoutUI() end)
    f:SetScript("OnHide",function() M:CloseChoices();M:ClearInputs(f) end)
    f:SetScript("OnShow",function() M:RefreshTheme();M:RefreshUI(true) end)
    UISpecialFrames[#UISpecialFrames+1]=f:GetName()
    self:LayoutUI();f:Hide();self:InstallLinkHandler()
end
function M:UILayers()
    local f=self.window;if not f or not f.receipt then return end
    local base=f:GetFrameLevel();local strata=f:GetFrameStrata()
    f.header:SetFrameLevel(base+2)
    for _,section in ipairs({f.templateSection,f.messageSection,f.channelSection,f.timingSection}) do
        section:SetFrameStrata(strata);section:SetFrameLevel(base+1);section:EnableMouse(false)
        for _,border in ipairs({section.iborder,section.oborder}) do if border then border:EnableMouse(false) end end
    end
    -- Parent first, then its backdrop and native text/caret child. Keep every
    -- action above the drag header and noninteractive section decorations.
    for _,host in ipairs({f.editorHost,f.rateHost,f.templateNameHost}) do
        host:SetFrameStrata(strata);host:SetFrameLevel(base+4);host:EnableMouse(false)
        local edit=host.edit;edit.backdrop:SetFrameLevel(base+4);edit.backdrop:EnableMouse(false);edit:SetFrameStrata(strata);edit:SetFrameLevel(base+5)
    end
    for _,button in ipairs({f.close,f.settings,f.channel,f.start,f.send,f.apply,f.help,f.resize,f.immediate,f.templateSelect,f.templateLoad,f.templateDelete,f.templateSave}) do
        button:SetFrameStrata(strata);button:SetFrameLevel(base+6);button:EnableMouse(true)
    end
    if f.immediate.backdrop then f.immediate.backdrop:SetFrameLevel(base+5);f.immediate.backdrop:EnableMouse(false) end
    f.progress:SetFrameLevel(base+3)
end
function M:LayoutUI()
    local f=self.window;if not f or not f.receipt then return end
    local w,h=f:GetWidth(),f:GetHeight();local extra=h-648;local shift=104
    anchor(f.header,f,0,0,w,35);anchor(f.title,f,45,10,w-220,22);anchor(f.close,f,w-36,6,26,24);anchor(f.settings,f,w-144,6,100,24)
    anchor(f.templateSection,f,14,50,w-28,88);anchor(f.templateSelect,f,25,66,w-260,24);anchor(f.templateLoad,f,w-227,66,94,24);anchor(f.templateDelete,f,w-125,66,100,24)
    anchor(f.templateNameLabel,f,25,102,40,22);anchor(f.templateNameHost,f,69,98,w-256,25);anchor(f.templateSave,f,w-179,98,154,25)
    anchor(f.messageSection,f,14,50+shift,w-28,158+extra);anchor(f.editorHost,f,25,66+shift,w-50,50+extra)
    anchor(f.bytes,f,25,122+shift+extra,w-50,20);anchor(f.preview,f,25,148+shift+extra,w-50,48)
    anchor(f.channelSection,f,14,224+shift+extra,w-28,60);anchor(f.channel,f,25,242+shift+extra,w-50,26)
    anchor(f.timingSection,f,14,300+shift+extra,w-28,84);anchor(f.rateLabel,f,25,317+shift+extra,100,22);anchor(f.rateHost,f,130,313+shift+extra,90,25)
    anchor(f.rateSuffix,f,232,317+shift+extra,w-260,22);anchor(f.immediate,f,23,344+shift+extra,24,24);anchor(f.immediateText,f,53,349+shift+extra,w-78,22)
    anchor(f.status,f,25,397+shift+extra,w-50,35);anchor(f.progress,f,25,437+shift+extra,w-50,18)
    anchor(f.start,f,25,437+shift+extra+24,112,26);anchor(f.send,f,145,437+shift+extra+24,134,26)
    anchor(f.apply,f,287,437+shift+extra+24,112,26);anchor(f.help,f,407,437+shift+extra+24,100,26);anchor(f.receipt,f,25,475+shift+extra+24,w-50,32)
    self:UILayers()
end
function M:RefreshTheme()
    for _,f in ipairs(U.surfaces) do
        f:SetTemplate("Default")
        if f.mafSection then f:SetBackdropColor(0,0,0,0);f:SetBackdropBorderColor(unpack(self.gold));f.mask:SetTexture(unpack(self.E.media.backdropcolor)) end
    end
    for _,f in ipairs(U.fonts) do self:Font(f,f.mafKind) end
    self:UILayers()
    for edit in pairs(U.inputs) do self:InputFocus(edit) end
end
function M:RefreshUI(force)
    local f=self.window;if not f or not f:IsShown() then return end
    self.paintingUI=true
    local d=self.char.draft
    if force then f.editor:SetText(d.message);f.rate:SetText(tostring(d.interval));f.immediate:SetChecked(d.immediate~=false);f.templateName:SetText(self.templateName or "") end
    f.settings:SetText(self:T("Settings","Beállítások"));f.start:SetText(self.running and self:T("Stop","Leállítás") or self:T("Start","Indítás"))
    f.send:SetText(self:T("Send now","Küldés most"));f.apply:SetText(self:T("Apply","Alkalmazás"));f.help:SetText(self:T("Help","Súgó"))
    f.messageSection.caption:SetText(self:T("Message","Üzenet"));f.channelSection.caption:SetText(self:T("Target channel","Célcsatorna"));f.timingSection.caption:SetText(self:T("Timing","Időzítés"))
    f.templateSection.caption:SetText(self:T("Message templates","Üzenetsablonok"));f.templateNameLabel:SetText(self:T("Name:","Név:"))
    local selected=self:SelectedTemplate();f.templateSelect:SetText(selected and selected.name or self:T("Choose a template","Válassz sablont"))
    f.templateLoad:SetText(self:T("Load","Betöltés"));f.templateDelete:SetText(self:T("Delete","Törlés"))
    local overwrite=false;for _,entry in ipairs(self:TemplateList()) do if entry.name:lower()==(self.templateName or ""):lower() then overwrite=true end end
    f.templateSave:SetText(overwrite and self:T("Overwrite","Felülírás") or self:T("Save template","Sablon mentése"))
    for _,section in ipairs({f.templateSection,f.messageSection,f.channelSection,f.timingSection}) do section.mask:SetWidth(math.min(section:GetWidth()-10,section.caption:GetStringWidth()+47)) end
    f.rateLabel:SetText(self:T("Repeat every","Ismétlés"));f.rateSuffix:SetText(self:T("seconds (minimum 10)","másodpercenként (minimum 10)"));f.immediateText:SetText(self:T("Send immediately on Start","Első küldés indításkor"))
    local draft=self:Snapshot();local valid,why=self:Validate(draft);local resolved,targetWhy=self:ResolveTarget(draft.target)
    f.bytes:SetText(#d.message.." / "..self.maxBytes..self:T(" UTF-8 bytes"," UTF-8 bájt")..(not valid and __m(" |cffe9a091")..self:Reason(why)..__m("|r") or ""))
    f.preview:SetText(self:T("Draft preview: ","Vázlat előnézete: ")..d.message);f.channel:SetText(self:TargetLabel(d.target)..__m("  v"))
    local countdown=self.running and self.phase=="RUNNING" and math.max(0,math.ceil((self.nextAt or GetTime())-GetTime()))
    f.status:SetText(self:StatusText()..(countdown and "\n"..self:T("Next: ","Következő: ")..countdown.." s" or not self.running and not resolved and "\n"..self:Reason(targetWhy) or ""))
    local receipt=self.lastRequest
    local applied=self.applyNotice and (self.applyNotice=="active" and self:T("Active message applied","Aktív üzenet alkalmazva") or self:T("Draft applied; stopped","Vázlat alkalmazva; leállítva"))
    if self.templateNotice then
        local notes={saved={"Template saved","Sablon mentve"},loaded={"Template loaded to draft","Sablon betöltve a vázlatba"},deleted={"Template deleted","Sablon törölve"}}
        local note=notes[self.templateNotice];if note then applied=self:T(note[1],note[2]) end
    end
    f.receipt:SetText((self:IsDirty() and self:T("Draft not applied. ","A vázlat nincs alkalmazva. ") or "")..self:T("Requests: ","Kérések: ")..(self.requestCount or 0)..(applied and " | "..applied or receipt and (receipt.failed and self:T(" | Recent error"," | Friss hiba") or receipt.echo and self:T(" | Server echo observed"," | Szerver-visszajelzés megfigyelve") or self:T(" | Send requested"," | Küldés kérve")) or ""))
    self:ButtonEnabled(f.start,self.running or valid and resolved~=nil);self:ButtonEnabled(f.send,valid and resolved~=nil and (not self.running or self.phase=="RUNNING") and not self:AutomaticPauseReason());self:ButtonEnabled(f.apply,valid)
    local messageValid=self:ValidateMessage(d.message);local name=(self.templateName or ""):match("^%s*(.-)%s*$")
    self:ButtonEnabled(f.templateSelect,#self:TemplateList()>0);self:ButtonEnabled(f.templateLoad,selected~=nil and not self.readOnly)
    self:ButtonEnabled(f.templateDelete,selected~=nil and not self.templateReadOnly);self:ButtonEnabled(f.templateSave,messageValid and name~="" and #name<=64 and not self.templateReadOnly)
    if self.readOnly then f.editor:EnableMouse(false);f.editor:EnableKeyboard(false);f.rate:EnableMouse(false);f.rate:EnableKeyboard(false);f.channel:Disable();f.immediate:Disable() end
    self.paintingUI=nil
    self:RefreshProgress()
end
function M:PaintProgress(bar,label,compact)
    local narrow=compact and bar:GetWidth()<140
    if not self.running then
        if compact then bar:Show();bar:SetStatusBarColor(.18,.18,.18,1);bar:SetValue(1);label:SetText(narrow and __m("Stop") or self:T("AutoFlood | Stopped","AutoFlood | Leállítva")) else bar:Hide() end
        return
    end
    bar:Show()
    if self.phase~="RUNNING" or not self.nextAt or not self.active then
        bar:SetStatusBarColor(.35,.35,.35,1);bar:SetValue(compact and 1 or 0);label:SetText(self.phase=="PAUSED" and self:T("Paused","Szünet") or narrow and self:T("Wait","Vár") or self:T("Waiting","Várakozás"));return
    end
    local remaining=math.max(0,self.nextAt-GetTime());local ratio=1-remaining/self.active.interval
    bar:SetStatusBarColor(unpack(self.blue));bar:SetValue(math.max(0,math.min(1,ratio)))
    label:SetText((narrow and "" or compact and "AutoFlood | " or self:T("Next announcement: ","A következő közzétételig: "))..math.ceil(remaining)..__m(" s"))
end
function M:RefreshProgress()
    local f=self.window;if f and f:IsShown() then self:PaintProgress(f.progress,f.progressLabel) end
    f=self.controlPanel;if f and f:IsShown() then self:PaintProgress(f.progress,f.progressLabel,true) end
end
function M:ToggleUI(force)
    if not self.window then if InCombatLockdown() then self.pendingShow=true;return end;self:CreateUI() end
    if not force and self.window:IsShown() then self.window:Hide() else self.window:Show() end
end
function M:InstallLinkHandler()
    if self.linkHandler then return end
    -- Raw hook is needed to claim only our focused editor and keep the original
    -- return contract. All other calls delegate unchanged, including later hooks.
    local original=ChatEdit_InsertLink
    if type(original)~="function" then return end
    self.linkHandler=true
    ChatEdit_InsertLink=function(link,...)
        local e=M.window and M.window.editor
        if not M.readOnly and e and e:IsVisible() and e:HasFocus() and type(link)=="string" then
            -- Bound conservatively before Insert: never cut a hyperlink in half.
            if #e:GetText()+#link> M.maxBytes then M:Print(M:Reason("LONG"));return true end
            e:Insert(link);return true
        end
        return original(link,...)
    end
end
