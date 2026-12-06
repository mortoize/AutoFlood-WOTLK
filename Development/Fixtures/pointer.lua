-- Offline original-client pointer/layer model. Native C dispatch is not executed.
-- Disabled controls still occupy their rectangle; scripts are never called through
-- an occluder. SetFrameLevel moves existing frame descendants by the same delta.
local sample=CreateFrame("Frame");local methods=getmetatable(sample).__index
local rawLevel=methods.SetFrameLevel
local frameKinds={Frame=true,Button=true,CheckButton=true,EditBox=true,Slider=true,ScrollFrame=true}
function methods:SetFrameLevel(value)
    local old=self:GetFrameLevel();local delta=value-old;local descendants={}
    local function collect(parent)
        for _,child in ipairs(parent.children) do
            if frameKinds[child.kind] then descendants[#descendants+1]={child,child:GetFrameLevel()} end
            collect(child)
        end
    end
    collect(self);rawLevel(self,value)
    for _,pair in ipairs(descendants) do rawLevel(pair[1],math.max(0,pair[2]+delta)) end
end
function methods:IsMouseEnabled()
    if self.mouseEnabled~=nil then return self.mouseEnabled end
    return self.kind=="Button" or self.kind=="CheckButton" or self.kind=="EditBox"
end
local strata={BACKGROUND=0,LOW=1,MEDIUM=2,HIGH=3,DIALOG=4,FULLSCREEN=5,FULLSCREEN_DIALOG=6,TOOLTIP=7}
function PointerHit(x,y)
    local best
    for _,f in ipairs(UIWidgets) do
        if frameKinds[f.kind] and f:IsVisible() and f:IsMouseEnabled() then
            local left,top,w,h=f:Bounds()
            if x>=left and x<=left+w and y>=top and y<=top+h then
                local s,l=strata[f:GetFrameStrata()] or 2,f:GetFrameLevel()
                if not best or s>best.strata or s==best.strata and (l>best.level or l==best.level and f.id>best.frame.id) then best={frame=f,strata=s,level=l} end
            end
        end
    end
    return best and best.frame
end
function PointerClick(expected,mouse)
    local x,y,w,h=expected:Bounds();local actual=PointerHit(x+w/2,y+h/2)
    if actual~=expected then return false,actual and (actual:GetName() or actual.kind..actual.id) or "none" end
    if expected.enabled==false or expected.enabled==0 then return false,"disabled" end
    mouse=mouse or "LeftButton"
    if expected.kind=="EditBox" then expected:SetFocus();return true end
    if expected.scripts.OnMouseDown then expected.scripts.OnMouseDown(expected,mouse) end
    if expected.scripts.OnMouseUp then expected.scripts.OnMouseUp(expected,mouse) end
    if expected.kind=="CheckButton" then
        local value=expected:GetChecked()
        if value and value~=0 then expected:SetChecked(nil) else expected:SetChecked(1) end
    end
    if expected.scripts.OnClick then expected.scripts.OnClick(expected,mouse) end
    return true
end
