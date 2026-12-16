from pathlib import Path
from lupa.lua51 import LuaRuntime

ROOT=Path(__file__).resolve().parent.parent
SOURCE=ROOT/'Source/Mortoizes_AutoFlood'
CLIENT=Path(r'E:/world of warcraft 3.3.5a hd/Interface/AddOns')
LUA_FILES=['Core.lua','Channels.lua','Scheduler.lua','Templates.lua','Help.lua','UI.lua','ControlPanel.lua','Options.lua','Launcher.lua']

BOOTSTRAP=r'''
now=100; sent={}; printed={}; guild=true; party=4; raid=0; instanceType='none'; combat=false
zoneName='Dalaran'
function GetRealZoneText() return zoneName end
function GetZoneText() return zoneName end
joined={{2,'Trade'},{4,'World'}}; failSend=false;alt=false;shift=false;ctrl=false
SlashCmdList={};UISpecialFrames={};ElvUI={{Options={type='group',name='ElvUI',args={}},Libs={}}}
function GetTime() return now end
function InCombatLockdown() return combat end
function IsInGuild() return guild end
function GetNumPartyMembers() return party end
function GetNumRaidMembers() return raid end
function IsInInstance() return instanceType~='none',instanceType end
function UnitName() return 'Mortoize' end
function UnitGUID() return '0x0000000000000001' end
function GetRealmName() return 'ResearchRealm' end
function GetChannelList() local t={};for _,c in ipairs(joined) do t[#t+1]=c[1];t[#t+1]=c[2] end;return unpack(t) end
function GetChannelName(input) for _,c in ipairs(joined) do if c[1]==input or c[2]==input then return c[1],c[2] end end;return 0,nil end
function SendChatMessage(text,kind,language,id) if failSend then error('API failure') end;sent[#sent+1]={text=text,kind=kind,id=id} end
DEFAULT_CHAT_FRAME={AddMessage=function(_,text) printed[#printed+1]=text end}
function IsAltKeyDown() return alt end;function IsShiftKeyDown() return shift end;function IsControlKeyDown() return ctrl end
function GetCursorPosition() return 500,500 end
ERR_CHAT_THROTTLED='Chat throttled';ERR_NOT_IN_GUILD='Not in guild'
libs={};plugin={callbacks={}};function plugin:RegisterPlugin(name,fn) self.callbacks[name]=fn end
libs['LibElvUIPlugin-1.0']=plugin
function LibStub(name,silent) if libs[name] then return libs[name] end;if not silent then error('Missing library: '..name) end end
originalLinkCalls=0;function ChatEdit_InsertLink(text) originalLinkCalls=originalLinkCalls+1;return 'original',text end
function Advance(seconds) now=now+seconds;M:Tick() end
function Click(f) if f.enabled~=false then f.scripts.OnClick(f,'LeftButton') end end
'''

EXTRA=r'''
local sample=CreateFrame('EditBox');local mt=getmetatable(sample).__index
function mt:SetChecked(v) self.checked=v end
function mt:GetChecked() return self.checked end
function mt:SetCheckedTexture(v) self.checkedTexture=self.checkedTexture or self:CreateTexture();self.checkedTexture:SetTexture(v) end
function mt:GetCheckedTexture() return self.checkedTexture end
function mt:SetDisabledCheckedTexture(v) self.disabledCheckedTexture=self.disabledCheckedTexture or self:CreateTexture();self.disabledCheckedTexture:SetTexture(v) end
function mt:Insert(text) self:SetText(self:GetText()..text) end
function mt:SetInside(parent,x,y) self:SetAllPoints(parent or self:GetParent()) end
function mt:SetStatusBarTexture(path) self.statusTexture=path end
function mt:SetStatusBarColor(...) self.statusColor={...} end
function mt:GetPoint(index) return unpack(self.points[index or 1] or {}) end
Minimap=CreateFrame('Frame','Minimap',UIParent);Minimap:SetSize(140,140);Minimap:SetPoint('CENTER',UIParent,'CENTER',500,300)
GameTooltip=CreateFrame('Frame','GameTooltip',UIParent)
function GameTooltip:SetOwner(owner,point) self.owner=owner end
function GameTooltip:AddLine(text) self.textValue=(self.textValue or '')..'\n'..text end
nativeSkins=UIEnableSkins()
function nativeSkins:HandleCheckBox(f) f:SetTemplate('Default') end
local E=ElvUI[1];E.private={skins={checkBoxSkin=false}};E.Media={Textures={Melli='texture'}};E.texts={}
function E:CreateMover(parent,name)
 local f=CreateFrame('Button',name,UIParent);f:SetSize(parent:GetWidth(),parent:GetHeight());f:SetPoint('CENTER',UIParent,'CENTER',0,0)
 parent.mover=f;parent:ClearAllPoints();parent:SetPoint('TOPLEFT',f,'TOPLEFT',0,0);f:Hide()
end
function E:SaveMoverPosition(name) self.savedMover=name end
function E:UpdateMedia() end
function E:MortoizeOpenOptions() self.toggleCount=(self.toggleCount or 0)+1;self.Libs.AceConfigDialog={OpenFrames={ElvUI={}},SelectGroup=function(_,...) E.lastGroup={...} end} end
'''

def create_vm(source=SOURCE,initialize=True,native=False,pointer=False):
    lua=LuaRuntime(unpack_returned_tuples=True)
    lua.execute(BOOTSTRAP)
    def load_documentation(name):
        path=source.parent/str(name)/'GuideData.lua'
        if not path.is_file():return False,'MISSING'
        lua.execute(path.read_text('utf-8-sig'));return True
    lua.globals().LoadAddOn=load_documentation
    lua.execute((ROOT/'Development/Fixtures/widgets.lua').read_text(encoding='utf-8-sig'))
    lua.execute(EXTRA)
    if pointer:lua.execute((ROOT/'Development/Fixtures/pointer.lua').read_text(encoding='utf-8-sig'))
    if native:
        skins=(CLIENT/'ElvUI/Modules/Skins/Skins.lua').read_text(encoding='utf-8-sig')
        toolkit=(CLIENT/'ElvUI/Core/Toolkit.lua').read_text(encoding='utf-8-sig')
        start=toolkit.index('local function FontTemplate(');end=toolkit.index('\nlocal function StyleButton(',start)
        lua.execute('local E=ElvUI[1];'+toolkit[start:end]+'\nUIUseFontTemplate(FontTemplate)')
        lua.execute("ElvUI[1].db.general.font='PT Sans Narrow';nativeSkins.SetModifiedBackdrop=function() end;nativeSkins.SetOriginalBackdrop=function() end")
        for name in ('HandleButton','HandleEditBox','HandleCheckBox'):
            start=skins.index('function S:'+name+'(');end=skins.index('\nfunction S:',start+1)
            lua.execute('local S=nativeSkins;local E=ElvUI[1];local find=string.find;'+skins[start:end])
    toc=(source/'Mortoizes_AutoFlood.toc').read_text(encoding='utf-8-sig')
    for name in [line.strip() for line in toc.splitlines() if line.strip() and not line.startswith('#')]:
        lua.execute('assert(loadstring(...))("Mortoizes_AutoFlood",{})',(source/name).read_text(encoding='utf-8-sig'))
    lua.execute('M=MortoizesAutoFlood')
    if initialize:lua.execute('M:Initialize()')
    return lua
